import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// The visual spec for a die color: a colour-vision-deficiency-distinguishable
/// hue plus a redundant [shape], so the game never depends on colour alone
/// (WCAG 1.4.1). Hues are drawn from the Okabe–Ito CVD-safe palette.
@immutable
class DieSpec {
  /// Creates a die spec.
  const DieSpec({required this.color, required this.shape, required this.name});

  /// Fill colour of the die face.
  final Color color;

  /// Redundant shape cue (shown alongside the number).
  final IconData shape;

  /// Accessible colour name.
  final String name;
}

/// CVD-safe spec for every [DieColor].
const Map<DieColor, DieSpec> dicePalette = {
  DieColor.blue: DieSpec(
    color: Color(0xFF0B6FB0),
    shape: Icons.circle,
    name: 'blue',
  ),
  DieColor.green: DieSpec(
    color: Color(0xFF0E8A63),
    shape: Icons.change_history,
    name: 'green',
  ),
  DieColor.red: DieSpec(
    color: Color(0xFFD2452B),
    shape: Icons.square_rounded,
    name: 'red',
  ),
  DieColor.yellow: DieSpec(
    color: Color(0xFFE39A00),
    shape: Icons.star_rounded,
    name: 'yellow',
  ),
};
