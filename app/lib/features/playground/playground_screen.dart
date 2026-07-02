import 'package:chromadice/feel/effects_controller.dart';
import 'package:chromadice/feel/effects_overlay.dart';
import 'package:chromadice/theme/dice_palette.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// A developer "juice playground" (reachable via `?playground` on web) to fire
/// the clear choreography on demand and tune the feel in isolation.
class PlaygroundScreen extends StatefulWidget {
  /// Creates the playground.
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  final EffectsController _effects = EffectsController();
  static const double _stage = 320;

  @override
  void dispose() {
    _effects.dispose();
    super.dispose();
  }

  void _fire(int comboCount) {
    const colors = DieColor.values;
    const center = Offset(_stage / 2, _stage / 2);
    const spread = 52.0;
    final offsets = [
      const Offset(-spread, -spread),
      const Offset(spread, -spread),
      const Offset(-spread, spread),
      const Offset(spread, spread),
    ];
    final cells = <ClearedCell>[];
    for (var i = 0; i < offsets.length; i++) {
      final c = center + offsets[i];
      final rect = Rect.fromCenter(center: c, width: 56, height: 56);
      cells.add(
        ClearedCell(
          center: c,
          rect: rect,
          color: dicePalette[colors[i]]!.color,
          die: Die(i + 1, colors[i]),
        ),
      );
    }
    _effects.playClear(
      cells,
      comboCount: comboCount,
      scoreDelta: 50 * comboCount * comboCount,
      centroid: center,
      intensity: 1,
      reducedMotion: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Juice playground')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 12,
              children: [
                FilledButton(
                  onPressed: () => _fire(1),
                  child: const Text('Clear ×1'),
                ),
                FilledButton(
                  onPressed: () => _fire(2),
                  child: const Text('Combo ×2'),
                ),
                FilledButton(
                  onPressed: () => _fire(4),
                  child: const Text('Combo ×4'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: SizedBox(
                width: _stage,
                height: _stage,
                child: EffectsOverlay(controller: _effects),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
