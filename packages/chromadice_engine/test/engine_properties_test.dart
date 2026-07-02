import 'dart:math';

import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

/// Greedy auto-player: fill empty cells from the tray; when the tray is empty
/// or the board is full, lock. Repeat to game over. Throws past [maxMoves].
GameState _playOut(int seed, {int maxMoves = 100000}) {
  var state = GameEngine.newGame(seed: seed);
  var moves = 0;
  while (state.phase == GamePhase.placing) {
    if (moves++ > maxMoves) {
      throw StateError('game did not terminate for seed $seed');
    }
    if (state.tray.isNotEmpty && state.board.emptyCount > 0) {
      final pos = state.board.emptyPositions.first;
      state = (GameEngine.place(state, trayIndex: 0, pos: pos) as MoveApplied)
          .state;
    } else if (state.pending.isNotEmpty) {
      state = (GameEngine.lock(state) as MoveApplied).state;
    } else {
      break; // can neither place nor lock (safety)
    }
  }
  return state;
}

void main() {
  group('engine invariants (property-style over many seeds)', () {
    test('every game terminates in game over', () {
      for (var seed = 0; seed < 200; seed++) {
        expect(_playOut(seed).phase, GamePhase.gameOver, reason: 'seed $seed');
      }
    });

    test('final score is non-negative', () {
      for (var seed = 0; seed < 200; seed++) {
        expect(
          _playOut(seed).score,
          greaterThanOrEqualTo(0),
          reason: 'seed $seed',
        );
      }
    });

    test('replaying the same seed yields an identical game', () {
      final picker = Random(20260627);
      for (var i = 0; i < 50; i++) {
        final seed = picker.nextInt(1 << 30);
        final a = _playOut(seed);
        final b = _playOut(seed);
        expect(a.score, b.score, reason: 'seed $seed score');
        expect(a.board, b.board, reason: 'seed $seed board');
        expect(a.prng.state, b.prng.state, reason: 'seed $seed prng');
      }
    });

    test('score is monotonic non-decreasing across the whole game', () {
      for (var seed = 0; seed < 60; seed++) {
        var state = GameEngine.newGame(seed: seed);
        var last = state.score;
        var moves = 0;
        while (state.phase == GamePhase.placing && moves++ < 100000) {
          if (state.tray.isNotEmpty && state.board.emptyCount > 0) {
            final pos = state.board.emptyPositions.first;
            state =
                (GameEngine.place(state, trayIndex: 0, pos: pos) as MoveApplied)
                    .state;
          } else if (state.pending.isNotEmpty) {
            state = (GameEngine.lock(state) as MoveApplied).state;
            expect(
              state.score,
              greaterThanOrEqualTo(last),
              reason: 'seed $seed',
            );
            last = state.score;
          } else {
            break;
          }
        }
      }
    });

    test('every dealt die is valid', () {
      for (var seed = 0; seed < 100; seed++) {
        var state = GameEngine.newGame(seed: seed);
        var moves = 0;
        while (state.phase == GamePhase.placing && moves++ < 100000) {
          for (final die in state.tray) {
            expect(die.number, inInclusiveRange(1, 4));
            expect(DieColor.values, contains(die.color));
          }
          if (state.tray.isNotEmpty && state.board.emptyCount > 0) {
            final pos = state.board.emptyPositions.first;
            state =
                (GameEngine.place(state, trayIndex: 0, pos: pos) as MoveApplied)
                    .state;
          } else if (state.pending.isNotEmpty) {
            state = (GameEngine.lock(state) as MoveApplied).state;
          } else {
            break;
          }
        }
      }
    });
  });
}
