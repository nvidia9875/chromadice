import 'package:chromadice/feel/feel_config.dart';
import 'package:flutter/material.dart';

/// Counts up to [value] (odometer feel) whenever it changes.
class AnimatedCount extends StatelessWidget {
  /// Creates an animated counter rendered via [builder].
  const AnimatedCount({required this.value, required this.builder, super.key});

  /// The target value.
  final int value;

  /// Renders the (animating) integer.
  final Widget Function(BuildContext context, int value) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      duration: const Duration(milliseconds: FeelConfig.countUpMs),
      curve: Curves.easeOutCubic,
      tween: IntTween(begin: 0, end: value),
      builder: (context, animated, _) => builder(context, animated),
    );
  }
}
