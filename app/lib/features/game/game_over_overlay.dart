import 'package:chromadice/features/game/hud.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/dice_palette.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dimmed overlay shown when the game ends. A new personal best gets a richer,
/// celebratory treatment (confetti, trophy, glow); otherwise it stays clean.
class GameOverOverlay extends ConsumerWidget {
  /// Creates the overlay for [session].
  const GameOverOverlay({required this.session, super.key});

  /// The finished session.
  final GameSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final colors = context.colors;
    final score = session.displayScore;
    final isBest = score > 0 && score >= session.bestScore;

    final card = Container(
      margin: const EdgeInsets.all(32),
      padding: const EdgeInsets.fromLTRB(32, 26, 32, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(26),
        border: isBest
            ? Border.all(color: colors.accent.withValues(alpha: 0.6), width: 2)
            : null,
        boxShadow: isBest
            ? [
                BoxShadow(
                  color: colors.accent.withValues(alpha: 0.4),
                  blurRadius: 36,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isBest)
            _BestHeader(strings: strings, accent: colors.accent)
          else
            Text(
              strings.gameOver,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
                color: colors.inkSoft,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            formatNumber(score),
            style: TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w800,
              color: isBest ? colors.accent : colors.ink,
              height: 1,
            ),
          ).animate().scaleXY(
            begin: 0.6,
            end: 1,
            duration: 360.ms,
            curve: Curves.easeOutBack,
          ),
          const SizedBox(height: 6),
          if (!isBest)
            Text(
              '${strings.best} ${formatNumber(session.bestScore)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.inkSoft,
              ),
            ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: ref.read(gameControllerProvider.notifier).newGame,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            child: Text(strings.newGame),
          ),
        ],
      ),
    );

    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: card.animate().scaleXY(
          begin: 0.85,
          end: 1,
          duration: 280.ms,
          curve: Curves.easeOutBack,
        ),
      ),
    );
  }
}

/// The celebratory header for a new best: confetti burst, trophy, and a
/// shimmering "new best" label.
class _BestHeader extends StatelessWidget {
  const _BestHeader({required this.strings, required this.accent});

  final AppStrings strings;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ConfettiBurst(),
        Icon(Icons.emoji_events_rounded, size: 56, color: accent)
            .animate()
            .scaleXY(
              begin: 0.2,
              end: 1,
              duration: 420.ms,
              curve: Curves.easeOutBack,
            )
            .shimmer(delay: 420.ms, duration: 1200.ms, color: Colors.white),
        const SizedBox(height: 6),
        Text(
              strings.newBest,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
                color: accent,
              ),
            )
            .animate()
            .fadeIn(delay: 150.ms, duration: 300.ms)
            .shimmer(delay: 600.ms, duration: 1400.ms, color: Colors.white),
      ],
    );
  }
}

class _ConfettiBurst extends StatelessWidget {
  const _ConfettiBurst();

  static const int _count = 16;
  static const List<DieColor> _order = [
    DieColor.blue,
    DieColor.green,
    DieColor.red,
    DieColor.yellow,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      height: 64,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          for (var i = 0; i < _count; i++)
            _ConfettiBit(
              color: dicePalette[_order[i % 4]]!.color,
              end: Offset(
                (i.isEven ? 1 : -1) * (18.0 + (i % 5) * 20),
                -(26.0 + (i % 4) * 14),
              ),
              size: 6.0 + (i % 3) * 2,
              delayMs: i * 16,
            ),
        ],
      ),
    );
  }
}

class _ConfettiBit extends StatelessWidget {
  const _ConfettiBit({
    required this.color,
    required this.end,
    required this.size,
    required this.delayMs,
  });

  final Color color;
  final Offset end;
  final double size;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        )
        .animate()
        .move(
          begin: Offset.zero,
          end: end,
          duration: 750.ms,
          delay: delayMs.ms,
          curve: Curves.easeOutQuart,
        )
        .rotate(begin: 0, end: end.dx > 0 ? 0.7 : -0.7, duration: 750.ms)
        .fadeOut(delay: (delayMs + 480).ms, duration: 270.ms);
  }
}
