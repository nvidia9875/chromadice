import 'package:chromadice/features/game/game_over_overlay.dart';
import 'package:chromadice/features/game/how_to_play.dart';
import 'package:chromadice/features/game/hud.dart';
import 'package:chromadice/features/game/paused_overlay.dart';
import 'package:chromadice/features/game/tray_view.dart';
import 'package:chromadice/feel/chain_gauge.dart';
import 'package:chromadice/feel/game_stage.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Max width of the game content, so tablets/large screens stay comfortable.
const double kMaxContentWidth = 560;

/// The main game screen: top bar, HUD, board (with juice), tray, and Lock.
class GameScreen extends ConsumerWidget {
  /// Creates the game screen.
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final strings = AppStrings.of(context);
    final isOver =
        session.game.phase == GamePhase.gameOver && !session.isTallying;
    final progressed =
        session.game.score > 0 ||
        session.game.pending.isNotEmpty ||
        session.game.board.emptyCount < Board.cellCount;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth < kMaxContentWidth
                    ? constraints.maxWidth
                    : kMaxContentWidth;

                // While a scoring reveal is running, the top-bar controls are
                // disabled so a tap can't interrupt the final tally before the
                // score is recorded.
                final busy = session.isTallying;
                final topBar = Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: busy
                            ? null
                            : () => _confirmBack(context, ref, progressed),
                        icon: const Icon(Icons.arrow_back),
                        color: context.colors.inkSoft,
                      ),
                      Text(
                        strings.appTitle,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: context.colors.ink,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: busy ? null : controller.togglePause,
                        icon: const Icon(Icons.pause),
                        tooltip: strings.paused,
                        color: context.colors.inkSoft,
                      ),
                      IconButton(
                        onPressed: () => showHowToPlay(context),
                        icon: const Icon(Icons.help_outline),
                        tooltip: strings.howToPlay,
                        color: context.colors.inkSoft,
                      ),
                      IconButton(
                        onPressed: (progressed && !busy)
                            ? controller.newGame
                            : null,
                        icon: const Icon(Icons.refresh),
                        tooltip: strings.newGame,
                        color: context.colors.inkSoft,
                      ),
                    ],
                  ),
                );

                final footer = <Widget>[
                  Text(
                    strings.pickHint,
                    style: TextStyle(
                      color: context.colors.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TrayView(session: session),
                  const SizedBox(height: 12),
                  _LockButton(
                    enabled: session.game.canLock,
                    label: strings.lock,
                    onPressed: controller.lock,
                  ),
                  const SizedBox(height: 20),
                ];

                final board = GameStage(session: session);

                // Tall screens: board fills the centre (spacious). Short ones:
                // scroll with a clamped board so it never collapses.
                if (constraints.maxHeight >= 560) {
                  return Center(
                    child: SizedBox(
                      width: width,
                      height: constraints.maxHeight,
                      child: Column(
                        children: [
                          topBar,
                          Hud(session: session),
                          const ChainGauge(),
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: board,
                              ),
                            ),
                          ),
                          ...footer,
                        ],
                      ),
                    ),
                  );
                }

                final byWidth = width - 40;
                final byHeight = constraints.maxHeight * 0.7;
                final boardSize = (byWidth < byHeight ? byWidth : byHeight)
                    .clamp(180.0, 480.0);
                return Center(
                  child: SizedBox(
                    width: width,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          topBar,
                          Hud(session: session),
                          const ChainGauge(),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: boardSize,
                            height: boardSize,
                            child: board,
                          ),
                          const SizedBox(height: 8),
                          ...footer,
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            if (isOver)
              Positioned.fill(child: GameOverOverlay(session: session))
            else if (session.isPaused)
              const Positioned.fill(child: PausedOverlay()),
          ],
        ),
      ),
    );
  }
}

class _LockButton extends StatelessWidget {
  const _LockButton({
    required this.enabled,
    required this.label,
    required this.onPressed,
  });

  final bool enabled;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 54,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.accent,
          disabledBackgroundColor: context.colors.slot,
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Confirms leaving a game in progress (the result is not saved), then clears
/// the game and returns to the menu.
Future<void> _confirmBack(
  BuildContext context,
  WidgetRef ref,
  bool progressed,
) async {
  if (!progressed) {
    Navigator.of(context).pop();
    return;
  }
  final strings = AppStrings.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(strings.quitTitle),
      content: Text(strings.quitBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(backgroundColor: context.colors.accent),
          child: Text(strings.quit),
        ),
      ],
    ),
  );
  if ((confirmed ?? false) && context.mounted) {
    ref.read(gameControllerProvider.notifier).newGame();
    Navigator.of(context).pop();
  }
}
