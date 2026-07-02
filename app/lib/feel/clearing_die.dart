import 'package:chromadice/features/game/die_view.dart';
import 'package:chromadice/feel/effects_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A cleared die that **bursts then evaporates**: it punches outward, then
/// spins and shrinks to nothing while blurring and fading — over the particle
/// burst and shockwave at the cell it left.
class ClearingDie extends StatelessWidget {
  /// Creates a clearing-die animation for [spec].
  const ClearingDie({required this.spec, required this.onDone, super.key});

  /// Which die, and where.
  final GhostSpec spec;

  /// Called when the animation completes.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return DieView(die: spec.die)
        .animate(onComplete: (_) => onDone())
        .scaleXY(
          begin: 1,
          end: 1.38,
          duration: 110.ms,
          curve: Curves.easeOutBack,
        )
        .then()
        .scaleXY(end: 0, duration: 240.ms, curve: Curves.easeInBack)
        .rotate(end: 0.12, duration: 240.ms)
        .blur(end: const Offset(10, 10), duration: 240.ms)
        .fadeOut(duration: 240.ms);
  }
}
