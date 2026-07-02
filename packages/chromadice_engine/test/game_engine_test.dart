import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

GameState _placing({
  required Board board,
  required List<Die> tray,
  Set<Position> pending = const <Position>{},
}) => GameState(
  board: board,
  tray: tray,
  pending: pending,
  prng: const Prng(1),
  score: 0,
  phase: GamePhase.placing,
  config: ScoreConfig.defaults,
);

/// A non-clearing checkerboard die for cell [i]: colours alternate by (row+col)
/// parity, numbers by row parity — so no group ever shares colour-run/quad or a
/// full set. A whole board of these has zero combos.
Die _patternDie(int i) {
  final pos = Position.fromIndex(i);
  final color = (pos.row + pos.col).isEven ? DieColor.blue : DieColor.green;
  final number = pos.row.isEven ? 1 : 2;
  return Die(number, color);
}

void main() {
  group('GameEngine.newGame', () {
    test('deals a full tray, empty board, zero score', () {
      final s = GameEngine.newGame(seed: 1);
      expect(s.tray, hasLength(GameEngine.traySize));
      expect(s.pending, isEmpty);
      expect(s.board.emptyCount, Board.cellCount);
      expect(s.score, 0);
      expect(s.phase, GamePhase.placing);
    });

    test('is deterministic for a given seed', () {
      expect(
        GameEngine.newGame(seed: 7).tray,
        GameEngine.newGame(seed: 7).tray,
      );
    });
  });

  group('GameEngine.place / pickUp', () {
    test('place adds a pending die without scoring', () {
      final s = GameEngine.newGame(seed: 5);
      final r =
          GameEngine.place(s, trayIndex: 0, pos: const Position(1, 1))
              as MoveApplied;
      expect(r.resolution, isNull);
      expect(r.state.pending, contains(const Position(1, 1)));
      expect(r.state.canLock, isTrue);
      expect(r.state.tray, hasLength(GameEngine.traySize - 1));
    });

    test('pickUp returns a pending die to the tray', () {
      final s = GameEngine.newGame(seed: 5);
      final placed =
          GameEngine.place(s, trayIndex: 0, pos: const Position(1, 1))
              as MoveApplied;
      final picked =
          GameEngine.pickUp(placed.state, pos: const Position(1, 1))
              as MoveApplied;
      expect(picked.state.pending, isEmpty);
      expect(picked.state.tray, hasLength(GameEngine.traySize));
      expect(picked.state.board.isOccupied(const Position(1, 1)), isFalse);
    });

    test('rejects placing on an occupied cell', () {
      final s = GameEngine.newGame(seed: 5);
      final placed =
          GameEngine.place(s, trayIndex: 0, pos: const Position(0, 0))
              as MoveApplied;
      final r = GameEngine.place(
        placed.state,
        trayIndex: 0,
        pos: const Position(0, 0),
      );
      expect((r as IllegalMove).reason, IllegalMoveReason.cellOccupied);
    });

    test('rejects an out-of-range tray index', () {
      final s = GameEngine.newGame(seed: 5);
      final r = GameEngine.place(s, trayIndex: 9, pos: const Position(0, 0));
      expect((r as IllegalMove).reason, IllegalMoveReason.invalidTrayIndex);
    });

    test('rejects picking up a non-pending cell', () {
      final s = GameEngine.newGame(seed: 5);
      final r = GameEngine.pickUp(s, pos: const Position(0, 0));
      expect((r as IllegalMove).reason, IllegalMoveReason.notPending);
    });
  });

  group('GameEngine.lock', () {
    test('rejects locking with nothing pending', () {
      final s = GameEngine.newGame(seed: 5);
      expect(
        (GameEngine.lock(s) as IllegalMove).reason,
        IllegalMoveReason.nothingToLock,
      );
    });

    test('scores and clears a same-colour run, then refills', () {
      final board = Board.empty()
          .place(const Position(0, 0), const Die(1, DieColor.blue))
          .place(const Position(0, 1), const Die(2, DieColor.blue))
          .place(const Position(0, 2), const Die(3, DieColor.blue));
      final placed =
          GameEngine.place(
                _placing(
                  board: board,
                  tray: const [Die(4, DieColor.blue), Die(2, DieColor.green)],
                ),
                trayIndex: 0,
                pos: const Position(0, 3),
              )
              as MoveApplied;

      final locked = GameEngine.lock(placed.state) as MoveApplied;
      final res = locked.resolution!;

      expect(res.comboCount, 1);
      expect(res.scoreDelta, 75);
      expect(res.clearedPositions, hasLength(4));
      expect(
        res.clearedDice[const Position(0, 3)],
        const Die(4, DieColor.blue),
      );
      expect(locked.state.score, 75);
      for (var c = 0; c < 4; c++) {
        expect(locked.state.board.isOccupied(Position(0, c)), isFalse);
      }
      expect(locked.state.pending, isEmpty);
      expect(locked.state.tray, hasLength(GameEngine.traySize));
    });

    test('chainMultiplier multiplies the score', () {
      final board = Board.empty()
          .place(const Position(0, 0), const Die(1, DieColor.blue))
          .place(const Position(0, 1), const Die(2, DieColor.blue))
          .place(const Position(0, 2), const Die(3, DieColor.blue));
      final placed =
          GameEngine.place(
                _placing(board: board, tray: const [Die(4, DieColor.blue)]),
                trayIndex: 0,
                pos: const Position(0, 3),
              )
              as MoveApplied;

      final locked =
          GameEngine.lock(placed.state, chainMultiplier: 3) as MoveApplied;

      expect(locked.resolution!.scoreDelta, 225); // 75 * 3
      expect(locked.state.score, 225);
    });

    test('awards consolation points for a near miss without clearing', () {
      // Row 0 = same number, repeated colour → a near miss (does not clear).
      final board = Board.empty()
          .place(const Position(0, 0), const Die(2, DieColor.blue))
          .place(const Position(0, 1), const Die(2, DieColor.blue))
          .place(const Position(0, 2), const Die(2, DieColor.red));
      final placed =
          GameEngine.place(
                _placing(board: board, tray: const [Die(2, DieColor.yellow)]),
                trayIndex: 0,
                pos: const Position(0, 3),
              )
              as MoveApplied;

      final locked = GameEngine.lock(placed.state) as MoveApplied;
      final res = locked.resolution!;

      expect(res.comboCount, 0);
      expect(res.clearedPositions, isEmpty);
      expect(res.nearMissCount, greaterThanOrEqualTo(1));
      expect(res.nearMissGroups, isNotEmpty);
      expect(locked.state.score, 0); // near-miss points are added by the UI
      expect(locked.state.board.isOccupied(const Position(0, 0)), isTrue);
    });

    test('lock(refill: false) defers the tray refill until refill()', () {
      final placed =
          GameEngine.place(
                _placing(
                  board: Board.empty(),
                  tray: const [Die(1, DieColor.blue), Die(2, DieColor.red)],
                ),
                trayIndex: 0,
                pos: const Position(1, 1),
              )
              as MoveApplied;
      final locked =
          GameEngine.lock(placed.state, refill: false) as MoveApplied;
      expect(locked.state.tray.length, 1);
      expect(locked.state.board.isOccupied(const Position(1, 1)), isTrue);

      final refilled = GameEngine.refill(locked.state);
      expect(refilled.tray.length, GameEngine.traySize);
    });

    test('GameState.copyWith replaces only the given fields', () {
      final state = GameEngine.newGame(seed: 1);
      final copy = state.copyWith(score: 42);
      expect(copy.score, 42);
      expect(copy.board, state.board);
      expect(copy.tray, state.tray);
      expect(copy.phase, state.phase);
    });

    test('a near miss overlapping a cleared combo is not scored', () {
      // Row 0 clears (four blue 2s). The 2x2 square at (0,2) shares two cells
      // with that row and is a near miss on the pre-clear board — but those
      // cells clear, so post-clear it is no longer full and must NOT score or
      // highlight on the now-empty cells.
      final board = Board.empty()
          .place(const Position(0, 0), const Die(2, DieColor.blue))
          .place(const Position(0, 1), const Die(2, DieColor.blue))
          .place(const Position(0, 2), const Die(2, DieColor.blue))
          .place(const Position(1, 2), const Die(2, DieColor.red))
          .place(const Position(1, 3), const Die(2, DieColor.green));
      final placed =
          GameEngine.place(
                _placing(
                  board: board,
                  tray: const [Die(2, DieColor.blue)],
                ),
                trayIndex: 0,
                pos: const Position(0, 3),
              )
              as MoveApplied;
      final locked =
          GameEngine.lock(placed.state, refill: false) as MoveApplied;
      final res = locked.resolution!;

      expect(res.comboCount, greaterThanOrEqualTo(1)); // row 0 cleared
      expect(res.clearedPositions, contains(const Position(0, 3)));
      expect(res.nearMissGroups, isEmpty); // overlapping square excluded
    });

    test('a single placed die can be locked (no combo)', () {
      final placed =
          GameEngine.place(
                _placing(
                  board: Board.empty(),
                  tray: const [Die(3, DieColor.red)],
                ),
                trayIndex: 0,
                pos: const Position(2, 2),
              )
              as MoveApplied;
      final locked = GameEngine.lock(placed.state) as MoveApplied;
      expect(locked.resolution!.comboCount, 0);
      expect(locked.state.score, 0);
    });

    test('ends the game when the board fills with no clear', () {
      // 15 non-clearing cells; place the last and lock → board full → over.
      var board = Board.empty();
      for (var i = 0; i < Board.cellCount - 1; i++) {
        board = board.place(Position.fromIndex(i), _patternDie(i));
      }
      final last = Position.fromIndex(Board.cellCount - 1);
      final placed =
          GameEngine.place(
                _placing(
                  board: board,
                  tray: [_patternDie(Board.cellCount - 1)],
                ),
                trayIndex: 0,
                pos: last,
              )
              as MoveApplied;

      final locked = GameEngine.lock(placed.state) as MoveApplied;

      expect(locked.resolution!.comboCount, 0);
      expect(locked.state.board.isFull, isTrue);
      expect(locked.state.phase, GamePhase.gameOver);
    });

    test('rejects every move once the game is over', () {
      final over = GameState(
        board: Board.empty(),
        tray: const [],
        pending: const <Position>{},
        prng: const Prng(1),
        score: 0,
        phase: GamePhase.gameOver,
        config: ScoreConfig.defaults,
      );
      expect(
        (GameEngine.place(over, trayIndex: 0, pos: const Position(0, 0))
                as IllegalMove)
            .reason,
        IllegalMoveReason.wrongPhase,
      );
      expect(
        (GameEngine.lock(over) as IllegalMove).reason,
        IllegalMoveReason.wrongPhase,
      );
      expect(
        (GameEngine.pickUp(over, pos: const Position(0, 0)) as IllegalMove)
            .reason,
        IllegalMoveReason.wrongPhase,
      );
    });
  });
}
