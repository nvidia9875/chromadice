import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dimmed overlay shown while the game is paused. Blocks board input and offers
/// resume / new game.
class PausedOverlay extends ConsumerWidget {
  /// Creates the paused overlay.
  const PausedOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final controller = ref.read(gameControllerProvider.notifier);

    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 20),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pause_circle_filled,
                size: 48,
                color: context.colors.accent,
              ),
              const SizedBox(height: 8),
              Text(
                strings.paused,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: context.colors.ink,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: controller.togglePause,
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 14,
                  ),
                ),
                child: Text(strings.resume),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: controller.newGame,
                child: Text(
                  strings.newGame,
                  style: TextStyle(color: context.colors.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
