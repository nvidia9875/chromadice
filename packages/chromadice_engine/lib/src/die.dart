import 'package:meta/meta.dart';

/// The four dice colors.
///
/// Color is part of the scoring mechanic, so the UI pairs each color with a
/// distinct shape/pattern for color-blind safety (see PLAN/ADR). The engine
/// only cares about color *identity*, not its rendered hue.
enum DieColor {
  /// Color slot 0.
  blue,

  /// Color slot 1.
  green,

  /// Color slot 2.
  red,

  /// Color slot 3.
  yellow,
}

/// A single die: a [number] in 1..4 and a [color]. Immutable value type.
@immutable
class Die {
  /// Creates a die. [number] must be in the inclusive range 1..4.
  const Die(this.number, this.color)
    : assert(number >= 1 && number <= 4, 'number must be in 1..4');

  /// The face value, 1..4.
  final int number;

  /// The die color.
  final DieColor color;

  @override
  bool operator ==(Object other) =>
      other is Die && other.number == number && other.color == color;

  @override
  int get hashCode => Object.hash(number, color);

  @override
  String toString() => 'Die($number, ${color.name})';
}
