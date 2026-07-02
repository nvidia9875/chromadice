import 'package:chromadice/features/game/die_payload.dart';
import 'package:chromadice/features/game/die_view.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tray of dice waiting to be placed. Drag a die onto the board to place
/// it; drag a pending die back here to return it.
class TrayView extends ConsumerWidget {
  /// Creates a tray view for [session].
  const TrayView({required this.session, super.key});

  /// The current session.
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tray = session.game.tray;
    final controller = ref.read(gameControllerProvider.notifier);

    return DragTarget<DiePayload>(
      onWillAcceptWithDetails: (details) => details.data is BoardPayload,
      onAcceptWithDetails: (details) {
        final payload = details.data;
        if (payload is BoardPayload) controller.returnToTray(payload.from);
      },
      builder: (context, candidate, rejected) {
        return SizedBox(
          height: 78,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < tray.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Draggable<DiePayload>(
                    data: TrayPayload(tray[i], i),
                    feedback: DraggedDie(die: tray[i]),
                    childWhenDragging: const SizedBox(width: 64, height: 64),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: DieView(die: tray[i]),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
