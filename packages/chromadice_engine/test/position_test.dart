import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Position', () {
    test('round-trips through its linear index', () {
      for (var i = 0; i < 16; i++) {
        expect(Position.fromIndex(i).index, i);
      }
    });

    test('maps row/col to a row-major index', () {
      expect(const Position(0, 0).index, 0);
      expect(const Position(1, 0).index, 4);
      expect(const Position(3, 3).index, 15);
    });

    test('compares by value', () {
      expect(const Position(2, 1), const Position(2, 1));
      expect(const Position(2, 1), isNot(const Position(1, 2)));
    });

    test('rejects out-of-range coordinates', () {
      Position make(int r, int c) => Position(r, c);
      expect(() => make(-1, 0), throwsA(isA<AssertionError>()));
      expect(() => make(0, 4), throwsA(isA<AssertionError>()));
    });

    test('has a readable string form', () {
      expect(const Position(1, 2).toString(), 'Position(1, 2)');
    });
  });
}
