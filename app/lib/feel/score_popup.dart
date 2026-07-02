import 'package:chromadice/feel/effects_controller.dart';
import 'package:chromadice/feel/feel_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A floating "+score" pill that pops in, rises, and fades — the headline of
/// the dice-clear moment. It's a solid coloured pill with white text so it
/// stays readable on any board colour, in light or dark theme.
class ScorePopup extends StatelessWidget {
  /// Creates a popup for [spec]; calls [onDone] when its animation finishes.
  const ScorePopup({required this.spec, required this.onDone, super.key});

  /// What and where to show.
  final PopupSpec spec;

  /// Called once the animation completes (so the controller can recycle it).
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final tier = _tierFor(spec.comboCount, spec.value);
    final label = spec.comboCount > 1
        ? '+${spec.value}  ×${spec.comboCount}'
        : '+${spec.value}';
    final quick = spec.quick;

    return Container(
          padding: EdgeInsets.symmetric(
            horizontal: tier.size * 0.55,
            vertical: tier.size * 0.26,
          ),
          decoration: BoxDecoration(
            color: tier.color,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: tier.size,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1,
              letterSpacing: 0.5,
            ),
          ),
        )
        .animate(onComplete: (_) => onDone())
        .fadeIn(duration: (quick ? 60 : 90).ms)
        .scaleXY(
          begin: 0.5,
          end: quick ? 1.0 : 1.1,
          duration: (quick ? 110 : 160).ms,
          curve: Curves.easeOutBack,
        )
        .moveY(
          begin: 10,
          end: quick ? -26 : -FeelConfig.popupRise,
          duration: (quick ? 380 : 820).ms,
          curve: Curves.easeOutQuart,
        )
        .fadeOut(
          delay: (quick ? 250 : 520).ms,
          duration: (quick ? 130 : 300).ms,
        );
  }
}

({double size, Color color}) _tierFor(int comboCount, int value) {
  if (comboCount >= 3 || value >= 200) {
    return (size: 30, color: const Color(0xFFE0322B)); // big — red
  }
  if (comboCount == 2 || value >= 90) {
    return (size: 26, color: const Color(0xFFEF7A00)); // good — orange
  }
  return (size: 22, color: const Color(0xFF2E9E6B)); // small/near-miss — green
}
