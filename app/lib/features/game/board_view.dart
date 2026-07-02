import 'package:chromadice/features/game/die_payload.dart';
import 'package:chromadice/features/game/die_view.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The 4x4 board. Drag a tray die onto an empty cell to place it; drag a
/// pending (this-turn) die to move it, or tap it to return it to the tray.
class BoardView extends ConsumerWidget {
  /// Creates a board view for [session].
  const BoardView({required this.session, super.key});

  /// The current session.
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = session.game.board;
    final pending = session.game.pending;
    final controller = ref.read(gameControllerProvider.notifier);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            for (var r = 0; r < Board.size; r++)
              Expanded(
                child: Row(
                  children: [
                    for (var c = 0; c < Board.size; c++)
                      Expanded(
                        child: _cell(
                          controller,
                          Position(r, c),
                          board.dieAt(Position(r, c)),
                          pending: pending.contains(Position(r, c)),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(
    GameController controller,
    Position pos,
    Die? die, {
    required bool pending,
  }) {
    if (die == null) {
      return _EmptyCell(pos: pos, controller: controller);
    }
    if (pending) {
      return _PendingCell(pos: pos, die: die, controller: controller);
    }
    return Padding(
      padding: const EdgeInsets.all(5),
      child: DieView(die: die, state: DieState.locked),
    );
  }
}

class _EmptyCell extends StatelessWidget {
  const _EmptyCell({required this.pos, required this.controller});

  final Position pos;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return DragTarget<DiePayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        switch (details.data) {
          case TrayPayload(:final trayIndex):
            controller.placeTrayAt(trayIndex, pos);
          case BoardPayload(:final from):
            controller.movePending(from, pos);
        }
      },
      builder: (context, candidate, rejected) {
        final hot = candidate.isNotEmpty;
        return Padding(
          padding: const EdgeInsets.all(5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: hot
                  ? context.colors.accent.withValues(alpha: 0.18)
                  : context.colors.slot,
              borderRadius: BorderRadius.circular(14),
              border: hot
                  ? Border.all(color: context.colors.accent, width: 2)
                  : null,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _PendingCell extends StatelessWidget {
  const _PendingCell({
    required this.pos,
    required this.die,
    required this.controller,
  });

  final Position pos;
  final Die die;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Draggable<DiePayload>(
        data: BoardPayload(die, pos),
        feedback: DraggedDie(die: die),
        childWhenDragging: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.slot,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const SizedBox.expand(),
        ),
        child: GestureDetector(
          onTap: () => controller.returnToTray(pos),
          child: DieView(die: die, state: DieState.pending),
        ),
      ),
    );
  }
}
