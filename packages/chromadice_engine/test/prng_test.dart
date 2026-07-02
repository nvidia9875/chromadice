import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

List<int> _drawInts(int seed, int count, int max) {
  var rng = Prng.seeded(seed);
  final out = <int>[];
  for (var i = 0; i < count; i++) {
    final (next, value) = rng.nextInt(max);
    rng = next;
    out.add(value);
  }
  return out;
}

void main() {
  group('Prng', () {
    test('is deterministic: same seed yields the same sequence', () {
      expect(_drawInts(12345, 50, 4), equals(_drawInts(12345, 50, 4)));
    });

    test('different seeds yield different sequences', () {
      expect(_drawInts(1, 50, 4), isNot(equals(_drawInts(2, 50, 4))));
    });

    test('nextInt(max) stays within [0, max)', () {
      for (final value in _drawInts(99, 1000, 4)) {
        expect(value, inInclusiveRange(0, 3));
      }
    });

    test('advancing returns a new immutable generator', () {
      const rng = Prng(42);
      final (advanced, _) = rng.next();
      expect(rng.state, 42, reason: 'original is unchanged');
      expect(advanced.state, isNot(42));
    });

    test('produces a stable golden sequence (replay/web regression guard)', () {
      // Frozen on first green run. Must stay identical across Dart versions and
      // native/web so seeded replays and daily challenges stay reproducible.
      expect(
        _drawInts(2026, 12, 4),
        equals(const [3, 2, 2, 0, 1, 2, 0, 1, 2, 0, 3, 3]),
      );
    });

    test('has value equality and a readable string form', () {
      expect(const Prng(5), const Prng(5));
      expect(const Prng(5).hashCode, const Prng(5).hashCode);
      expect(const Prng(5), isNot(const Prng(6)));
      expect(const Prng(5).toString(), 'Prng(5)');
    });
  });
}
