import 'package:meta/meta.dart';

/// A cell coordinate on the 4x4 board. [row] and [col] are each 0..3.
@immutable
class Position {
  /// Creates a position; [row] and [col] must be 0..3.
  const Position(this.row, this.col)
    : assert(row >= 0 && row < 4, 'row must be 0..3'),
      assert(col >= 0 && col < 4, 'col must be 0..3');

  /// Builds a position from a row-major linear [index] in 0..15.
  factory Position.fromIndex(int index) {
    assert(index >= 0 && index < 16, 'index must be 0..15');
    return Position(index ~/ 4, index % 4);
  }

  /// Row, 0..3 (top to bottom).
  final int row;

  /// Column, 0..3 (left to right).
  final int col;

  /// The row-major linear index in 0..15.
  int get index => row * 4 + col;

  @override
  bool operator ==(Object other) =>
      other is Position && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'Position($row, $col)';
}
