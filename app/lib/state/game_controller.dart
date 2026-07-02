import 'dart:async';

import 'package:chromadice/state/providers.dart';
import 'package:chromadice/state/sound_controller.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base length of the time-combo window (ms); 3× the original feel.
const int kChainBaseWindowMs = 12000;

/// Floor for the (shrinking) time-combo window (ms).
const int kChainMinWindowMs = 3000;

/// Interval between revealed groups in the scoring reveal. Slightly longer than
/// the quick-popup lifetime (~380ms) so each "+N" + sound is a clean 1:1 step.
const Duration kTallyStep = Duration(milliseconds: 520);

/// Pause after the final group before the game-over modal appears.
const Duration kEndSettle = Duration(milliseconds: 900);

/// Pause after a mid-game reveal before the tray refills.
const Duration kPlaySettle = Duration(milliseconds: 350);

/// One revealed step of a scoring reveal (a near-miss group + its points).
@immutable
class TallyEntry {
  /// Creates a tally entry.
  const TallyEntry({required this.positions, required this.points});

  /// The cells that scored.
  final List<Position> positions;

  /// Points awarded by this group.
  final int points;
}

/// A scoring reveal (during play or at game over), shown one group at a time.
@immutable
class EndTally {
  /// Creates a reveal over [entries].
  const EndTally({required this.entries, this.revealed = 0});

  /// All groups to reveal.
  final List<TallyEntry> entries;

  /// How many have been revealed so far.
  final int revealed;

  /// Whether every group has been revealed.
  bool get isComplete => revealed >= entries.length;

  /// The most recently revealed group (for the board highlight).
  TallyEntry? get current => (revealed > 0 && revealed <= entries.length)
      ? entries[revealed - 1]
      : null;

  /// Returns a copy with [revealed] replaced.
  EndTally copyWith({int? revealed}) =>
      EndTally(entries: entries, revealed: revealed ?? this.revealed);
}

/// UI-facing game session: the engine [game], the selected tray die, and the
/// persisted best score.
@immutable
class GameSession {
  /// Creates a session.
  const GameSession({
    required this.game,
    required this.selectedTrayIndex,
    required this.bestScore,
    this.isPaused = false,
    this.chainCount = 0,
    this.chainDeadline,
    this.chainWindowMs = kChainBaseWindowMs,
    this.endTally,
  });

  /// The engine state.
  final GameState game;

  /// Index into [GameState.tray] of the die a cell-tap will place.
  final int selectedTrayIndex;

  /// The persisted local best score.
  final int bestScore;

  /// Whether the game is paused (a paused overlay is shown).
  final bool isPaused;

  /// The current time-combo chain level (0 = none). A clear within the window
  /// scores ×(chainCount + 1).
  final int chainCount;

  /// When the chain window expires; null when no chain is active.
  final DateTime? chainDeadline;

  /// Length (ms) of the current chain window, for the gauge.
  final int chainWindowMs;

  /// The end-of-game tally; non-null once the board fills.
  final EndTally? endTally;

  /// Score to show. Near-miss points are folded into the engine score as they
  /// are revealed, so this is just the engine score.
  int get displayScore => game.score;

  /// Whether a scoring reveal is in progress (board visible, no modal yet).
  bool get isTallying => endTally != null;

  /// Returns a copy with the given fields replaced. Pass [resetChain] to clear
  /// the chain, or [clearTally] to drop the tally.
  GameSession copyWith({
    GameState? game,
    int? selectedTrayIndex,
    int? bestScore,
    bool? isPaused,
    int? chainCount,
    DateTime? chainDeadline,
    int? chainWindowMs,
    EndTally? endTally,
    bool resetChain = false,
    bool clearTally = false,
    bool clearChainDeadline = false,
  }) => GameSession(
    game: game ?? this.game,
    selectedTrayIndex: selectedTrayIndex ?? this.selectedTrayIndex,
    bestScore: bestScore ?? this.bestScore,
    isPaused: isPaused ?? this.isPaused,
    chainCount: resetChain ? 0 : (chainCount ?? this.chainCount),
    chainDeadline: (resetChain || clearChainDeadline)
        ? null
        : (chainDeadline ?? this.chainDeadline),
    chainWindowMs: chainWindowMs ?? this.chainWindowMs,
    endTally: clearTally ? null : (endTally ?? this.endTally),
  );
}

/// Drives a Chromadice game: wraps the pure engine and persists high scores.
class GameController extends Notifier<GameSession> {
  Timer? _tallyTimer;
  Duration? _pausedChainRemaining;

  @override
  GameSession build() {
    ref.onDispose(() => _tallyTimer?.cancel());
    final game = GameEngine.newGame(seed: _newSeed());
    unawaited(_loadBest());
    return GameSession(game: game, selectedTrayIndex: 0, bestScore: 0);
  }

  /// The shrinking time-combo window for [chainLevel] (1-based): base 12s,
  /// 10% shorter per consecutive combo, floored.
  Duration _windowFor(int chainLevel) {
    var ms = kChainBaseWindowMs.toDouble();
    for (var i = 1; i < chainLevel; i++) {
      ms *= 0.9;
    }
    return Duration(
      milliseconds: ms.round().clamp(kChainMinWindowMs, kChainBaseWindowMs),
    );
  }

  int _newSeed() => DateTime.now().microsecondsSinceEpoch & 0x7fffffff;

  Future<void> _loadBest() async {
    final best = await ref.read(highScoreRepositoryProvider).bestScore();
    state = state.copyWith(bestScore: best);
  }

  /// Selects the tray die at [index].
  void selectTray(int index) {
    if (index < 0 || index >= state.game.tray.length) return;
    state = state.copyWith(selectedTrayIndex: index);
  }

  /// Handles a tap on cell [pos]: pick up a pending die, or place the selected
  /// tray die onto an empty cell. Taps on locked dice are ignored.
  void tapCell(Position pos) {
    final game = state.game;
    if (game.phase != GamePhase.placing || state.endTally != null) return;

    if (game.pending.contains(pos)) {
      final result = GameEngine.pickUp(game, pos: pos);
      if (result is MoveApplied) state = state.copyWith(game: result.state);
      return;
    }
    if (game.board.isOccupied(pos) || game.tray.isEmpty) return;

    final index = state.selectedTrayIndex.clamp(0, game.tray.length - 1);
    final result = GameEngine.place(game, trayIndex: index, pos: pos);
    if (result is! MoveApplied) return;
    state = state.copyWith(
      game: result.state,
      selectedTrayIndex: _clampSelection(result.state),
    );
    unawaited(ref.read(audioBusProvider).place());
  }

  /// Places the tray die at [trayIndex] onto empty cell [pos] (drag & drop).
  void placeTrayAt(int trayIndex, Position pos) {
    final game = state.game;
    if (game.phase != GamePhase.placing || state.endTally != null) return;
    final result = GameEngine.place(game, trayIndex: trayIndex, pos: pos);
    if (result is! MoveApplied) return;
    state = state.copyWith(
      game: result.state,
      selectedTrayIndex: _clampSelection(result.state),
    );
    unawaited(ref.read(audioBusProvider).place());
  }

  /// Moves a pending die from [from] to empty cell [to] (drag within board).
  void movePending(Position from, Position to) {
    final game = state.game;
    if (game.phase != GamePhase.placing || from == to) return;
    if (state.endTally != null) return;
    final picked = GameEngine.pickUp(game, pos: from);
    if (picked is! MoveApplied) return;
    final mid = picked.state;
    final placed = GameEngine.place(
      mid,
      trayIndex: mid.tray.length - 1,
      pos: to,
    );
    if (placed is! MoveApplied) return;
    state = state.copyWith(
      game: placed.state,
      selectedTrayIndex: _clampSelection(placed.state),
    );
    unawaited(ref.read(audioBusProvider).place());
  }

  /// Returns the pending die at [pos] to the tray (drag back to tray).
  void returnToTray(Position pos) {
    final game = state.game;
    if (game.phase != GamePhase.placing || state.endTally != null) return;
    final result = GameEngine.pickUp(game, pos: pos);
    if (result is MoveApplied) {
      state = state.copyWith(
        game: result.state,
        selectedTrayIndex: _clampSelection(result.state),
      );
    }
  }

  /// Locks the pending dice. Clears score immediately (with the chain
  /// multiplier); near-miss groups are then revealed one at a time — a line +
  /// a climbing score — before the tray refills (mid-game) or the game-over
  /// modal appears.
  void lock() {
    final game = state.game;
    if (!game.canLock || state.endTally != null) return;

    final now = DateTime.now();
    final deadline = state.chainDeadline;
    final chaining = deadline != null && now.isBefore(deadline);
    final multiplier = chaining ? state.chainCount + 1 : 1;

    final result = GameEngine.lock(
      game,
      chainMultiplier: multiplier,
      refill: false,
    );
    if (result is! MoveApplied) return;
    final next = result.state;
    final res = next.lastResolution!;
    final cleared = res.comboCount > 0;
    final window = cleared ? _windowFor(multiplier) : null;

    final audio = ref.read(audioBusProvider);
    if (cleared) {
      unawaited(audio.clear(multiplier));
    } else {
      unawaited(audio.lock());
    }

    state = state.copyWith(
      game: next,
      selectedTrayIndex: _clampSelection(next),
      chainCount: cleared ? multiplier : null,
      chainDeadline: window == null ? null : now.add(window),
      chainWindowMs: window?.inMilliseconds,
    );

    final groups = res.nearMissGroups;
    if (groups.isEmpty) {
      _finishLock();
      return;
    }
    final entries = [
      for (final group in groups)
        TallyEntry(positions: group, points: next.config.nearMiss),
    ];
    state = state.copyWith(endTally: EndTally(entries: entries));
    _tallyTimer?.cancel();
    _tallyTimer = Timer.periodic(kTallyStep, (_) => _revealNext());
  }

  void _revealNext() {
    final tally = state.endTally;
    if (tally == null || tally.isComplete) {
      _tallyTimer?.cancel();
      _tallyTimer = null;
      return;
    }
    final entry = tally.entries[tally.revealed];
    final next = tally.copyWith(revealed: tally.revealed + 1);
    state = state.copyWith(
      game: state.game.copyWith(score: state.game.score + entry.points),
      endTally: next,
    );
    unawaited(ref.read(audioBusProvider).clear(next.revealed));
    if (next.isComplete) {
      // Hold on the final group, then refill (mid-game) or show the modal.
      _tallyTimer?.cancel();
      final settle = state.game.phase == GamePhase.gameOver
          ? kEndSettle
          : kPlaySettle;
      _tallyTimer = Timer(settle, _finishLock);
    }
  }

  /// Deals a fresh batch of dice (mid-game) or records the final score (game
  /// over) once any near-miss reveal has finished — only then does the modal
  /// appear. New dice are dealt only once the current batch is fully placed.
  void _finishLock() {
    _tallyTimer?.cancel();
    _tallyTimer = null;
    final over = state.game.phase == GamePhase.gameOver;
    if (over) {
      state = state.copyWith(resetChain: true, clearTally: true);
      unawaited(_recordScore(state.game.score));
      return;
    }
    if (state.game.tray.isEmpty) {
      final refilled = GameEngine.refill(state.game);
      state = state.copyWith(
        game: refilled,
        selectedTrayIndex: _clampSelection(refilled),
        clearTally: true,
      );
    } else {
      state = state.copyWith(clearTally: true);
    }
  }

  /// Clears the chain once its window has elapsed (called by the gauge).
  void expireChain() {
    if (state.chainCount == 0) return;
    state = state.copyWith(resetChain: true);
  }

  int _clampSelection(GameState next) => next.tray.isEmpty
      ? 0
      : state.selectedTrayIndex.clamp(0, next.tray.length - 1);

  Future<void> _recordScore(int score) async {
    final repo = ref.read(highScoreRepositoryProvider);
    await repo.submit(score);
    final best = await repo.bestScore();
    state = state.copyWith(bestScore: best);
  }

  /// Toggles the paused overlay (ignored mid-tally). The time-combo window is
  /// frozen while paused so it doesn't expire (and the gauge stops draining).
  void togglePause() {
    if (state.isTallying) return;
    if (!state.isPaused) {
      // Pausing: remember the time left on the chain, then hide/stop the gauge.
      final deadline = state.chainDeadline;
      final remaining = deadline?.difference(DateTime.now());
      _pausedChainRemaining = (remaining != null && remaining > Duration.zero)
          ? remaining
          : null;
      state = state.copyWith(isPaused: true, clearChainDeadline: true);
    } else {
      // Resuming: restart the chain window from where it was frozen.
      final remaining = _pausedChainRemaining;
      _pausedChainRemaining = null;
      state = remaining != null
          ? state.copyWith(
              isPaused: false,
              chainDeadline: DateTime.now().add(remaining),
            )
          : state.copyWith(isPaused: false);
    }
  }

  /// Starts a fresh game, keeping the known best score. A [seed] may be passed
  /// for deterministic play (used by tests).
  void newGame({int? seed}) {
    _tallyTimer?.cancel();
    _tallyTimer = null;
    state = GameSession(
      game: GameEngine.newGame(seed: seed ?? _newSeed()),
      selectedTrayIndex: 0,
      bestScore: state.bestScore,
    );
    unawaited(ref.read(audioBusProvider).start());
  }
}

/// The game session provider.
final gameControllerProvider = NotifierProvider<GameController, GameSession>(
  GameController.new,
);
