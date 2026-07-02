import 'package:chromadice_engine/src/board.dart';
import 'package:chromadice_engine/src/combo.dart';
import 'package:chromadice_engine/src/die.dart';
import 'package:chromadice_engine/src/position.dart';
import 'package:chromadice_engine/src/scoring_groups.dart';

/// A clearing combo detected on a specific scoring group.
class ComboMatch {
  /// Creates a match of [combo] on [group].
  const ComboMatch(this.group, this.combo);

  /// The scoring group whose four cells formed the combo.
  final ScoringGroup group;

  /// The combo formed.
  final PrimeCombo combo;
}

/// Returns the combo formed by exactly four [dice], or null if they form no
/// clearing pattern.
///
/// A group clears only when **each axis is uniform or fully distinct**: the
/// colours are all the same or all four different, AND the numbers are all the
/// same or all four different. A "2-2" split on either axis never clears.
PrimeCombo? detectPrimeCombo(List<Die> dice) {
  assert(dice.length == 4, 'a combo is evaluated over exactly 4 dice');
  final colors = <DieColor>{for (final d in dice) d.color};
  final numbers = <int>{for (final d in dice) d.number};
  final sameColor = colors.length == 1;
  final distinctColors = colors.length == 4;
  final sameNumber = numbers.length == 1;
  final distinctNumbers = numbers.length == 4;

  if (!(sameColor || distinctColors) || !(sameNumber || distinctNumbers)) {
    return null;
  }
  if (sameColor && sameNumber) return PrimeCombo.sameColorSameNumber;
  if (sameColor && distinctNumbers) return PrimeCombo.sameColorRun;
  if (distinctColors && sameNumber) return PrimeCombo.sameNumberRainbow;
  return PrimeCombo.rainbowRun;
}

/// Whether four [dice] are "almost" a combo: exactly one axis is uniform or
/// fully distinct while the other is mixed. Such a group scores a small
/// consolation but does not clear.
bool isNearMiss(List<Die> dice) {
  assert(dice.length == 4, 'a near miss is evaluated over exactly 4 dice');
  final colors = <DieColor>{for (final d in dice) d.color};
  final numbers = <int>{for (final d in dice) d.number};
  final colorOk = colors.length == 1 || colors.length == 4;
  final numberOk = numbers.length == 1 || numbers.length == 4;
  return colorOk != numberOk;
}

/// Finds the full groups that are near misses *and* include a [pending] cell
/// (so each near miss is rewarded once, on the lock that completes it).
List<ScoringGroup> findNearMisses(Board board, Set<Position> pending) {
  final result = <ScoringGroup>[];
  for (final group in kScoringGroups) {
    if (!group.positions.any(pending.contains)) continue;
    final dice = <Die>[];
    for (final pos in group.positions) {
      final die = board.dieAt(pos);
      if (die == null) break;
      dice.add(die);
    }
    if (dice.length != 4) continue;
    if (detectPrimeCombo(dice) != null) continue;
    if (isNearMiss(dice)) result.add(group);
  }
  return result;
}

/// All full groups on [board] that are near misses, ignoring the pending
/// constraint. NOTE: NOT used for scoring — scoring uses [findNearMisses] so
/// each group is paid exactly once (on the lock that completes it). Using this
/// for a game-over sweep would double-count groups already paid during play.
/// Kept only as a board-analysis utility.
List<ScoringGroup> nearMissGroups(Board board) {
  final result = <ScoringGroup>[];
  for (final group in kScoringGroups) {
    final dice = <Die>[];
    for (final pos in group.positions) {
      final die = board.dieAt(pos);
      if (die == null) break;
      dice.add(die);
    }
    if (dice.length != 4) continue;
    if (detectPrimeCombo(dice) != null) continue;
    if (isNearMiss(dice)) result.add(group);
  }
  return result;
}

/// Finds every clearing combo across the full scoring groups on [board].
///
/// Only fully occupied groups are considered; partial groups never score.
List<ComboMatch> findCombos(Board board) {
  final matches = <ComboMatch>[];
  for (final group in kScoringGroups) {
    final dice = <Die>[];
    for (final pos in group.positions) {
      final die = board.dieAt(pos);
      if (die == null) break;
      dice.add(die);
    }
    if (dice.length != 4) continue;
    final combo = detectPrimeCombo(dice);
    if (combo != null) matches.add(ComboMatch(group, combo));
  }
  return matches;
}
