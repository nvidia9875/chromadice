import 'dart:async';
import 'dart:math';

import 'package:chromadice/features/game/die_view.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// A short launch animation: a few original dice tumble and settle while the
/// wordmark fades in, then [onDone] fires.
class LoadingScreen extends StatefulWidget {
  /// Creates the loading screen.
  const LoadingScreen({required this.onDone, super.key});

  /// Called once the animation finishes.
  final VoidCallback onDone;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1700),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onDone();
        });
    unawaited(_controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Die _rollingDie(int index, double raw) {
    final number = ((raw * 11 + index * 2).floor() % 4) + 1;
    final color = DieColor.values[(raw * 9 + index * 3).floor() % 4];
    return Die(number, color);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final raw = _controller.value;
            final settle = Curves.easeOutCubic.transform(raw);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 72,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 9),
                          child: Transform.rotate(
                            angle: (1 - settle) * (2 * pi * 2.5) + i * 0.5,
                            child: SizedBox(
                              width: 54,
                              height: 54,
                              child: DieView(die: _rollingDie(i, raw)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Opacity(
                  opacity: settle,
                  child: Text(
                    'Chromadice',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: context.colors.ink,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
