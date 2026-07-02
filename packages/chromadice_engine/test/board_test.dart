import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Board', () {
    test('starts empty', () {
      final board = Board.empty();
      expect(board.emptyCount, Board.cellCount);
      expect(board.isFull, isFalse);
      expect(board.emptyPositions, hasLength(16));
    });

    test('place returns a new board and leaves the original unchanged', () {
      final board = Board.empty();
      const pos = Position(1, 2);
      const die = Die(3, DieColor.red);

      final placed = board.place(pos, die);

      expect(placed.dieAt(pos), die);
      expect(placed.emptyCount, Board.cellCount - 1);
      expect(board.dieAt(pos), isNull, reason: 'original is immutable');
    });

    test('clear removes dice and frees cells', () {
      const pos = Position(0, 0);
      final board = Board.empty().place(pos, const Die(1, DieColor.blue));

      final cleared = board.clear([pos]);

      expect(cleared.dieAt(pos), isNull);
      expect(cleared.emptyCount, Board.cellCount);
    });

    test('a fully placed board reports full', () {
      var board = Board.empty();
      for (var i = 0; i < Board.cellCount; i++) {
        board = board.place(Position.fromIndex(i), const Die(1, DieColor.blue));
      }
      expect(board.isFull, isTrue);
      expect(board.emptyPositions, isEmpty);
    });

    test('equal boards compare equal and share a hashCode', () {
      final a = Board.empty().place(
        const Position(0, 0),
        const Die(2, DieColor.green),
      );
      final b = Board.empty().place(
        const Position(0, 0),
        const Die(2, DieColor.green),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
