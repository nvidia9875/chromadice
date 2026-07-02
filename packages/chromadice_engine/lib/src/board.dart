import 'package:chromadice_engine/src/die.dart';
import 'package:chromadice_engine/src/position.dart';
import 'package:meta/meta.dart';

/// The 4x4 Chromadice board. Immutable — every mutator returns a new [Board].
@immutable
class Board {
  /// Creates a board from 16 row-major [cells] (null = empty); copies them.
  Board(List<Die?> cells)
    : assert(cells.length == cellCount, 'board needs $cellCount cells'),
      _cells = List<Die?>.unmodifiable(cells);

  /// Creates an empty board.
  factory Board.empty() => Board(List<Die?>.filled(cellCount, null));

  /// Grid edge length.
  static const int size = 4;

  /// Total number of cells (size * size).
  static const int cellCount = size * size;

  final List<Die?> _cells;

  /// The die at [pos], or null if the cell is empty.
  Die? dieAt(Position pos) => _cells[pos.index];

  /// Whether [pos] currently holds a die.
  bool isOccupied(Position pos) => _cells[pos.index] != null;

  /// The number of empty cells.
  int get emptyCount {
    var count = 0;
    for (final cell in _cells) {
      if (cell == null) count++;
    }
    return count;
  }

  /// Whether every cell is filled.
  bool get isFull => emptyCount == 0;

  /// All empty positions in row-major order.
  List<Position> get emptyPositions => [
    for (var i = 0; i < cellCount; i++)
      if (_cells[i] == null) Position.fromIndex(i),
  ];

  /// Returns a new board with [die] placed at the (empty) cell [pos].
  Board place(Position pos, Die die) {
    assert(!isOccupied(pos), 'cell $pos is already occupied');
    return Board(List<Die?>.of(_cells)..[pos.index] = die);
  }

  /// Returns a new board with the dice at [positions] removed.
  Board clear(Iterable<Position> positions) {
    final next = List<Die?>.of(_cells);
    for (final pos in positions) {
      next[pos.index] = null;
    }
    return Board(next);
  }

  @override
  bool operator ==(Object other) =>
      other is Board && _cellsEqual(other._cells, _cells);

  @override
  int get hashCode => Object.hashAll(_cells);

  static bool _cellsEqual(List<Die?> a, List<Die?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
