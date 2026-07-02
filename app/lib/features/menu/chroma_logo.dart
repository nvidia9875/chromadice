import 'package:chromadice/theme/dice_palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// The Chromadice mark: a 2x2 of the four brand dice colours, rounded.
class ChromaLogo extends StatelessWidget {
  /// Creates the logo at the given [size].
  const ChromaLogo({this.size = 76, super.key});

  /// Edge length of the square mark.
  final double size;

  @override
  Widget build(BuildContext context) {
    const order = [
      DieColor.blue,
      DieColor.green,
      DieColor.red,
      DieColor.yellow,
    ];
    final gap = size * 0.07;
    final cell = (size - gap) / 2;
    return SizedBox(
      width: size,
      height: size,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final color in order)
            Container(
              width: cell,
              height: cell,
              decoration: BoxDecoration(
                color: dicePalette[color]!.color,
                borderRadius: BorderRadius.circular(cell * 0.3),
                boxShadow: [
                  BoxShadow(
                    color: dicePalette[color]!.color.withValues(alpha: 0.3),
                    blurRadius: cell * 0.18,
                    offset: Offset(0, cell * 0.08),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
