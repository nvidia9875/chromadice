import 'package:chromadice_engine/src/game_state.dart';

/// Why a placement / pick-up / lock was rejected.
enum IllegalMoveReason {
  /// The game is not in the placing phase.
  wrongPhase,

  /// The target cell already holds a die.
  cellOccupied,

  /// The tray index is out of range.
  invalidTrayIndex,

  /// Pick-up targeted a cell that is not a pending (this-turn) placement.
  notPending,

  /// Lock was attempted with no pending placements.
  nothingToLock,
}

/// The result of attempting a placement, pick-up, or lock.
sealed class MoveResult {
  const MoveResult();
}

/// The move was illegal; the game state is unchanged.
final class IllegalMove extends MoveResult {
  /// Creates an illegal-move result with [reason].
  const IllegalMove(this.reason);

  /// Why the move was rejected.
  final IllegalMoveReason reason;
}

/// The move succeeded, yielding [state].
final class MoveApplied extends MoveResult {
  /// Creates an applied-move result. [resolution] is non-null only for a lock.
  const MoveApplied(this.state, {this.resolution});

  /// The new game state.
  final GameState state;

  /// The lock resolution, or null for placements / pick-ups.
  final LockResolution? resolution;
}
