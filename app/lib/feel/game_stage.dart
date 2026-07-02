import 'dart:async';

import 'package:chromadice/features/game/board_view.dart';
import 'package:chromadice/feel/effects_controller.dart';
import 'package:chromadice/feel/effects_overlay.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/dice_palette.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Wraps the board with the juice layer: applies screen-shake to the board and
/// fires the clear choreography whenever the engine reports a scoring lock.
class GameStage extends ConsumerStatefulWidget {
  /// Creates a game stage for [session].
  const GameStage({required this.session, super.key});

  /// The current session (the board it renders).
  final GameSession session;

  @override
  ConsumerState<GameStage> createState() => _GameStageState();
}

class _GameStageState extends ConsumerState<GameStage> {
  final EffectsController _effects = EffectsController();
  LockResolution? _lastHandled;
  int _lastTallyRevealed = 0;
  double _size = 1;

  static const double _boardPad = 10;
  static const double _cellPad = 5;

  @override
  void dispose() {
    _effects.dispose();
    super.dispose();
  }

  void _maybeTrigger(GameSession next) {
    final res = next.game.lastResolution;
    if (res == null || identical(res, _lastHandled)) return;
    _lastHandled = res;
    // Clears burst here; near-miss groups are revealed by _maybeTallyPop.
    if (res.clearedPositions.isNotEmpty) _trigger(res);
  }

  void _maybeTallyPop(GameSession next) {
    final tally = next.endTally;
    if (tally == null) {
      _lastTallyRevealed = 0;
      return;
    }
    // One pop per revealed index, ever — robust to any duplicate listener fire.
    if (tally.revealed <= _lastTallyRevealed) return;
    _lastTallyRevealed = tally.revealed;
    final current = tally.current;
    if (current == null) return;
    final cellSize = (_size - _boardPad * 2) / 4;
    var sumX = 0.0;
    var sumY = 0.0;
    for (final pos in current.positions) {
      sumX += _boardPad + cellSize * (pos.col + 0.5);
      sumY += _boardPad + cellSize * (pos.row + 0.5);
    }
    final count = current.positions.length;
    _effects.playScorePop(Offset(sumX / count, sumY / count), current.points);
  }

  void _trigger(LockResolution res) {
    final cellSize = (_size - _boardPad * 2) / 4;
    final cells = <ClearedCell>[];
    var sumX = 0.0;
    var sumY = 0.0;
    res.clearedDice.forEach((pos, die) {
      final left = _boardPad + cellSize * pos.col + _cellPad;
      final top = _boardPad + cellSize * pos.row + _cellPad;
      final rect = Rect.fromLTWH(
        left,
        top,
        cellSize - _cellPad * 2,
        cellSize - _cellPad * 2,
      );
      sumX += rect.center.dx;
      sumY += rect.center.dy;
      cells.add(
        ClearedCell(
          center: rect.center,
          rect: rect,
          color: dicePalette[die.color]!.color,
          die: die,
        ),
      );
    });
    if (cells.isEmpty) return;
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _effects.playClear(
      cells,
      comboCount: res.comboCount,
      scoreDelta: res.scoreDelta,
      centroid: Offset(sumX / cells.length, sumY / cells.length),
      intensity: 1,
      reducedMotion: reduced,
    );
    // Crisp haptic transient synced to the clear (no-op where unsupported).
    unawaited(
      res.comboCount >= 3
          ? HapticFeedback.heavyImpact()
          : HapticFeedback.mediumImpact(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameControllerProvider, (prev, next) {
      _maybeTrigger(next);
      _maybeTallyPop(next);
    });
    final current = widget.session.endTally?.current;
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _size = constraints.maxWidth;
          return Stack(
            children: [
              AnimatedBuilder(
                animation: _effects,
                builder: (context, child) => Transform.translate(
                  offset: _effects.shakeOffset(),
                  child: child,
                ),
                child: BoardView(session: widget.session),
              ),
              // Always present (paints nothing when idle) so the Stack child
              // count never changes — toggling it would shift indices and make
              // Flutter rebuild the EffectsOverlay, restarting in-flight
              // popups (the "+N flickers and shows twice" bug). Sits below the
              // popups so the "+N" stays visible.
              Positioned.fill(
                // IgnorePointer so the full-board overlay never steals taps
                // from the board's drag targets underneath.
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _TallyHighlightPainter(
                      positions: current?.positions ?? const <Position>[],
                      cellSize: (_size - _boardPad * 2) / 4,
                      boardPad: _boardPad,
                      cellPad: _cellPad,
                      color: context.colors.accent,
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: EffectsOverlay(controller: _effects)),
            ],
          );
        },
      ),
    );
  }
}

/// Draws a glowing rounded border around the cells of the group currently
/// being revealed in the end-of-game tally.
class _TallyHighlightPainter extends CustomPainter {
  _TallyHighlightPainter({
    required this.positions,
    required this.cellSize,
    required this.boardPad,
    required this.cellPad,
    required this.color,
  });

  final List<Position> positions;
  final double cellSize;
  final double boardPad;
  final double cellPad;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..color = color.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color;
    final dieSize = cellSize - cellPad * 2;
    // Match the die's own rounded corners (DieView uses size * 0.22) so the
    // outline hugs the die with no gap.
    final radius = Radius.circular(dieSize * 0.22);
    for (final pos in positions) {
      final left = boardPad + cellSize * pos.col + cellPad;
      final top = boardPad + cellSize * pos.row + cellPad;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, dieSize, dieSize),
        radius,
      );
      canvas
        ..drawRRect(rect, glow)
        ..drawRRect(rect, stroke);
    }
  }

  @override
  bool shouldRepaint(_TallyHighlightPainter oldDelegate) =>
      oldDelegate.positions != positions || oldDelegate.color != color;
}
