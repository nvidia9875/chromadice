import 'package:chromadice_engine/src/board.dart';
import 'package:chromadice_engine/src/combo_detector.dart';
import 'package:chromadice_engine/src/die.dart';
import 'package:chromadice_engine/src/position.dart';
import 'package:chromadice_engine/src/prng.dart';
import 'package:chromadice_engine/src/score_config.dart';
import 'package:meta/meta.dart';

/// The phase of a game.
enum GamePhase {
  /// The player is placing dice and may lock.
  placing,

  /// The board is full with no legal move; the game is over.
  gameOver,
}

/// Outcome of a lock: which groups cleared and how many points were scored.
@immutable
class LockResolution {
  /// Creates a resolution record.
  const LockResolution({
    required this.clearedGroups,
    required this.clearedPositions,
    required this.clearedDice,
    required this.comboCount,
    required this.scoreDelta,
    this.nearMissCount = 0,
    this.nearMissPositions = const {},
    this.nearMissGroups = const [],
  });

  /// The combo matches that fired on this lock.
  final List<ComboMatch> clearedGroups;

  /// The distinct board positions cleared (deduplicated across groups).
  final Set<Position> clearedPositions;

  /// The dice removed, keyed by position — used to drive exit animations/juice.
  final Map<Position, Die> clearedDice;

  /// Number of combos formed; drives the score multiplier and the juice.
  final int comboCount;

  /// Points added to the score by this lock.
  final int scoreDelta;

  /// Number of near-miss groups rewarded this lock (these did not clear).
  final int nearMissCount;

  /// Cells of near-miss groups, for a small consolation popup.
  final Set<Position> nearMissPositions;

  /// The near-miss groups (each a list of cells), for the line-by-line reveal.
  final List<List<Position>> nearMissGroups;
}

/// An immutable snapshot of a Chromadice game.
///
/// The board holds committed (locked) dice plus this turn's [pending] dice. The
/// [tray] holds dice available to place (an endless supply). The game ends only
/// when the board is full with no legal move.
@immutable
class GameState {
  /// Creates a game state. Prefer `GameEngine.newGame` to start a fresh game.
  const GameState({
    required this.board,
    required this.tray,
    required this.pending,
    required this.prng,
    required this.score,
    required this.phase,
    required this.config,
    this.lastResolution,
  });

  /// The current board (locked + pending dice).
  final Board board;

  /// Dice available to place this turn.
  final List<Die> tray;

  /// Positions placed this turn but not yet locked (can be picked back up).
  final Set<Position> pending;

  /// The RNG state (carried so the game is reproducible and serializable).
  final Prng prng;

  /// The running score (never negative, non-decreasing).
  final int score;

  /// The current phase.
  final GamePhase phase;

  /// The active scoring configuration.
  final ScoreConfig config;

  /// The most recent lock resolution, or null if the last move was not a lock.
  final LockResolution? lastResolution;

  /// Whether the player has at least one pending die to lock.
  bool get canLock => pending.isNotEmpty;

  /// Returns a copy with the given fields replaced.
  GameState copyWith({
    Board? board,
    List<Die>? tray,
    Set<Position>? pending,
    Prng? prng,
    int? score,
    GamePhase? phase,
    ScoreConfig? config,
    LockResolution? lastResolution,
  }) => GameState(
    board: board ?? this.board,
    tray: tray ?? this.tray,
    pending: pending ?? this.pending,
    prng: prng ?? this.prng,
    score: score ?? this.score,
    phase: phase ?? this.phase,
    config: config ?? this.config,
    lastResolution: lastResolution ?? this.lastResolution,
  );
}
