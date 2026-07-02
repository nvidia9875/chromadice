import 'dart:async';

import 'package:chromadice/feel/clearing_die.dart';
import 'package:chromadice/feel/effects_controller.dart';
import 'package:chromadice/feel/feel_config.dart';
import 'package:chromadice/feel/score_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Renders the ticker-driven juice (particles + flash), the clearing-die
/// ghosts, and the floating score popups. Non-interactive (lets taps fall
/// through to the board beneath).
class EffectsOverlay extends StatefulWidget {
  /// Creates an overlay bound to [controller].
  const EffectsOverlay({required this.controller, super.key});

  /// The effects controller to render.
  final EffectsController controller;

  @override
  State<EffectsOverlay> createState() => _EffectsOverlayState();
}

class _EffectsOverlayState extends State<EffectsOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    unawaited(_ticker.start());
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    widget.controller.update(dt.clamp(0, 0.05).toDouble());
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _ParticlePainter(controller)),
              ),
              for (final ghost in controller.ghosts)
                Positioned.fromRect(
                  rect: ghost.rect,
                  child: ClearingDie(
                    key: ValueKey('ghost-${ghost.id}'),
                    spec: ghost,
                    onDone: () => controller.removeGhost(ghost.id),
                  ),
                ),
              for (final popup in controller.popups)
                Positioned(
                  left: popup.center.dx - 80,
                  top: popup.center.dy - 24,
                  width: 160,
                  child: Center(
                    child: ScorePopup(
                      key: ValueKey('popup-${popup.id}'),
                      spec: popup,
                      onDone: () => controller.removePopup(popup.id),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.controller) : super(repaint: controller);

  final EffectsController controller;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.flash > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.white.withValues(alpha: controller.flash),
      );
    }
    // Expanding "pop" shockwave rings.
    for (final w in controller.waves) {
      final t = w.progress;
      canvas.drawCircle(
        w.center,
        t * FeelConfig.shockwaveMaxRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * (1 - t)
          ..color = w.color.withValues(alpha: (1 - t) * 0.7),
      );
    }
    // Normal alpha blend (not additive): the board is light, so additive
    // particles would wash out to invisible on white.
    final paint = Paint();
    for (final p in controller.particles) {
      final alpha = (1 - p.progress).clamp(0, 1).toDouble();
      paint.color = p.color.withValues(alpha: alpha);
      canvas.drawCircle(p.position, p.size * (1 - p.progress * 0.4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => false;
}
