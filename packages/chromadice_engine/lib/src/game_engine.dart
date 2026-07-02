import 'package:chromadice_engine/src/board.dart';
import 'package:chromadice_engine/src/combo.dart';
import 'package:chromadice_engine/src/combo_detector.dart';
import 'package:chromadice_engine/src/die.dart';
import 'package:chromadice_engine/src/game_state.dart';
import 'package:chromadice_engine/src/move_result.dart';
import 'package:chromadice_engine/src/position.dart';
import 'package:chromadice_engine/src/prng.dart';
import 'package:chromadice_engine/src/score_config.dart';

/// Deterministic, pure rules engine for Chromadice.
///
/// Flow: place 1–4 dice from the tray onto the board (each is "pending" and can
/// be [pickUp]'d), then [lock] to commit them — locking scores and clears any
/// combos on the whole board and refills the tray (an endless supply, capped by
/// the empty cells that remain). The game ends only when the board is full.
///
/// Every transition is a pure function of (state, move); randomness is carried
/// in [GameState.prng], so a game is fully reproducible from its seed + moves.
abstract final class GameEngine {
  /// Dice the tray is refilled toward each lock.
  static const int traySize = 4;

  /// Starts a new game seeded with [seed].
  static GameState newGame({
    required int seed,
    ScoreConfig config = ScoreConfig.defaults,
  }) {
    final (prng, tray) = _roll(Prng.seeded(seed), traySize);
    return GameState(
      board: Board.empty(),
      tray: tray,
      pending: const <Position>{},
      prng: prng,
      score: 0,
      phase: GamePhase.placing,
      config: config,
    );
  }

  /// Places the tray die at [trayIndex] onto empty cell [pos] (as pending).
  static MoveResult place(
    GameState state, {
    required int trayIndex,
    required Position pos,
  }) {
    if (state.phase != GamePhase.placing) {
      return const IllegalMove(IllegalMoveReason.wrongPhase);
    }
    if (trayIndex < 0 || trayIndex >= state.tray.length) {
      return const IllegalMove(IllegalMoveReason.invalidTrayIndex);
    }
    if (state.board.isOccupied(pos)) {
      return const IllegalMove(IllegalMoveReason.cellOccupied);
    }

    final die = state.tray[trayIndex];
    return MoveApplied(
      _with(
        state,
        board: state.board.place(pos, die),
        tray: [...state.tray]..removeAt(trayIndex),
        pending: {...state.pending, pos},
      ),
    );
  }

  /// Returns the pending die at [pos] to the tray (undo before locking).
  static MoveResult pickUp(GameState state, {required Position pos}) {
    if (state.phase != GamePhase.placing) {
      return const IllegalMove(IllegalMoveReason.wrongPhase);
    }
    final die = state.board.dieAt(pos);
    if (die == null || !state.pending.contains(pos)) {
      return const IllegalMove(IllegalMoveReason.notPending);
    }
    return MoveApplied(
      _with(
        state,
        board: state.board.clear([pos]),
        tray: [...state.tray, die],
        pending: {...state.pending}..remove(pos),
      ),
    );
  }

  /// Commits the pending dice: scores and clears combos across the whole board,
  /// multiplying clear points by [chainMultiplier]. Near-miss groups are
  /// reported (not scored here) so the UI can reveal them one at a time; their
  /// points are applied by the controller during that reveal. Pass
  /// [refill] = false to defer refilling the tray until after the reveal.
  /// Requires ≥1 pending die.
  static MoveResult lock(
    GameState state, {
    int chainMultiplier = 1,
    bool refill = true,
  }) {
    if (state.phase != GamePhase.placing) {
      return const IllegalMove(IllegalMoveReason.wrongPhase);
    }
    if (state.pending.isEmpty) {
      return const IllegalMove(IllegalMoveReason.nothingToLock);
    }

    final matches = findCombos(state.board);
    final clearedPositions = <Position>{};
    var baseSum = 0;
    for (final match in matches) {
      baseSum += match.combo.baseScore(state.config);
      clearedPositions.addAll(match.group.positions);
    }
    final comboCount = matches.length;
    final groupMultiplier = comboCount > 0 ? comboCount : 1;

    final clearedDice = <Position, Die>{};
    for (final pos in clearedPositions) {
      final die = state.board.dieAt(pos);
      if (die != null) clearedDice[pos] = die;
    }

    final board = state.board.clear(clearedPositions);
    final over = board.emptyCount == 0;

    // Score the near-miss groups THIS lock completed (a pending cell fills the
    // last empty cell), once ever. Evaluated on the POST-clear board so a group
    // that lost a cell to a combo isn't "full" — not scored, and not
    // highlighted on now-empty cells.
    final nearMissList = findNearMisses(board, state.pending);
    final nearMissPositions = <Position>{};
    final nearMissGroupsList = <List<Position>>[];
    for (final group in nearMissList) {
      nearMissPositions.addAll(group.positions);
      nearMissGroupsList.add(group.positions);
    }

    // Clears score immediately (the burst); near-miss points are revealed.
    final scoreDelta = baseSum * groupMultiplier * chainMultiplier;
    final score = state.score + scoreDelta;

    final Prng prng;
    final List<Die> tray;
    if (refill) {
      final (next, refilled) = _refill(state.prng, board, state.tray);
      prng = next;
      tray = refilled;
    } else {
      prng = state.prng;
      tray = state.tray;
    }

    final resolution = LockResolution(
      clearedGroups: matches,
      clearedPositions: clearedPositions,
      clearedDice: clearedDice,
      comboCount: comboCount,
      scoreDelta: scoreDelta,
      nearMissCount: nearMissList.length,
      nearMissPositions: nearMissPositions,
      nearMissGroups: nearMissGroupsList,
    );

    return MoveApplied(
      GameState(
        board: board,
        tray: tray,
        pending: const <Position>{},
        prng: prng,
        score: score,
        phase: over ? GamePhase.gameOver : GamePhase.placing,
        config: state.config,
        lastResolution: resolution,
      ),
      resolution: resolution,
    );
  }

  /// Refills the tray toward [traySize] (never beyond the remaining empty
  /// cells). Used by the controller after the near-miss reveal completes.
  static GameState refill(GameState state) {
    final (prng, tray) = _refill(state.prng, state.board, state.tray);
    return state.copyWith(prng: prng, tray: tray);
  }

  static (Prng, List<Die>) _refill(Prng prng, Board board, List<Die> tray) {
    final cap = board.emptyCount < traySize ? board.emptyCount : traySize;
    final need = cap - tray.length;
    final (next, drawn) = _roll(prng, need > 0 ? need : 0);
    return (next, [...tray, ...drawn]);
  }

  static GameState _with(
    GameState state, {
    required Board board,
    required List<Die> tray,
    required Set<Position> pending,
  }) => GameState(
    board: board,
    tray: tray,
    pending: pending,
    prng: state.prng,
    score: state.score,
    phase: state.phase,
    config: state.config,
  );

  /// Rolls [count] fresh dice, returning the advanced RNG and the dice.
  static (Prng, List<Die>) _roll(Prng prng, int count) {
    const colors = DieColor.values;
    var rng = prng;
    final dice = <Die>[];
    for (var i = 0; i < count; i++) {
      final (afterNumber, number) = rng.nextInt(4);
      final (afterColor, colorIndex) = afterNumber.nextInt(colors.length);
      rng = afterColor;
      dice.add(Die(number + 1, colors[colorIndex]));
    }
    return (rng, dice);
  }
}
