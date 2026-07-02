import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Die', () {
    test('compares by structural equality', () {
      expect(const Die(3, DieColor.red), const Die(3, DieColor.red));
      expect(const Die(3, DieColor.red), isNot(const Die(3, DieColor.blue)));
      expect(const Die(3, DieColor.red), isNot(const Die(2, DieColor.red)));
    });

    test('equal dice share a hashCode', () {
      expect(
        const Die(1, DieColor.green).hashCode,
        const Die(1, DieColor.green).hashCode,
      );
    });

    test('rejects numbers outside 1..4', () {
      Die make(int n) => Die(n, DieColor.red);
      expect(() => make(0), throwsA(isA<AssertionError>()));
      expect(() => make(5), throwsA(isA<AssertionError>()));
    });

    test('has a readable string form', () {
      expect(const Die(2, DieColor.red).toString(), 'Die(2, red)');
    });
  });
}
