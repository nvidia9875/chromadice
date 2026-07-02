import 'package:chromadice_engine/src/position.dart';

/// The kind of a scoring group. Used for UI highlighting and possible future
/// per-kind weighting; v1 scoring treats all kinds equally.
enum GroupKind {
  /// A horizontal row of four.
  row,

  /// A vertical column of four.
  column,

  /// One of the two main diagonals.
  diagonal,

  /// An overlapping 2x2 square.
  square,

  /// The four board corners.
  corners,
}

/// Four board positions evaluated together for a prime combo.
class ScoringGroup {
  /// Creates a group of exactly four [positions] of the given [kind].
  const ScoringGroup(this.kind, this.positions)
    : assert(positions.length == 4, 'a scoring group has 4 positions');

  /// The kind of this group.
  final GroupKind kind;

  /// The four member positions.
  final List<Position> positions;
}

/// All 20 overlapping scoring groups: 4 rows, 4 columns, 2 diagonals, 9
/// overlapping 2x2 squares, and the four-corners group.
///
/// Because squares overlap, a single cell can belong to up to seven groups.
final List<ScoringGroup> kScoringGroups = _buildScoringGroups();

List<ScoringGroup> _buildScoringGroups() {
  final groups = <ScoringGroup>[];

  for (var r = 0; r < 4; r++) {
    groups.add(
      ScoringGroup(GroupKind.row, [for (var c = 0; c < 4; c++) Position(r, c)]),
    );
  }
  for (var c = 0; c < 4; c++) {
    groups.add(
      ScoringGroup(
        GroupKind.column,
        [for (var r = 0; r < 4; r++) Position(r, c)],
      ),
    );
  }

  groups
    ..add(
      ScoringGroup(
        GroupKind.diagonal,
        [for (var i = 0; i < 4; i++) Position(i, i)],
      ),
    )
    ..add(
      ScoringGroup(
        GroupKind.diagonal,
        [for (var i = 0; i < 4; i++) Position(i, 3 - i)],
      ),
    );

  for (var r = 0; r < 3; r++) {
    for (var c = 0; c < 3; c++) {
      groups.add(
        ScoringGroup(GroupKind.square, [
          Position(r, c),
          Position(r, c + 1),
          Position(r + 1, c),
          Position(r + 1, c + 1),
        ]),
      );
    }
  }

  groups.add(
    ScoringGroup(GroupKind.corners, const [
      Position(0, 0),
      Position(0, 3),
      Position(3, 0),
      Position(3, 3),
    ]),
  );

  return List.unmodifiable(groups);
}
