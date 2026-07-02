import 'package:meta/meta.dart';

/// A small, deterministic, platform-stable pseudo-random number generator.
///
/// Implements Mulberry32 using 32-bit-safe arithmetic so the sequence is
/// byte-for-byte identical on native (64-bit ints) and web (JS numbers). It is
/// immutable: [next] returns a *new* generator alongside the drawn value, which
/// keeps the engine pure and lets game state (and replays) carry the RNG state.
@immutable
class Prng {
  /// Creates a generator with an explicit 32-bit [state].
  const Prng(this.state);

  /// Creates a generator from an arbitrary [seed] (normalized to 32 bits).
  factory Prng.seeded(int seed) => Prng(seed & _mask32);

  /// The current 32-bit internal state.
  final int state;

  static const int _mask32 = 0xFFFFFFFF;

  /// Advances the generator, returning the next generator and a 32-bit value.
  (Prng, int) next() {
    final a = (state + 0x6D2B79F5) & _mask32;
    var t = _imul(a ^ (a >>> 15), 1 | a) & _mask32;
    t = ((t + _imul(t ^ (t >>> 7), 61 | t)) ^ t) & _mask32;
    final value = (t ^ (t >>> 14)) & _mask32;
    return (Prng(a), value);
  }

  /// Returns a new generator and an integer in `[0, max)`.
  ///
  /// [max] must be positive. Uses modulo; the tiny bias is irrelevant for a
  /// 4-sided die.
  (Prng, int) nextInt(int max) {
    assert(max > 0, 'max must be positive');
    final (advanced, value) = next();
    return (advanced, value % max);
  }

  /// 32-bit integer multiply (emulates JS `Math.imul`), web-precision-safe.
  static int _imul(int a, int b) {
    final aLo = a & 0xFFFF;
    final aHi = (a >>> 16) & 0xFFFF;
    final bLo = b & 0xFFFF;
    final bHi = (b >>> 16) & 0xFFFF;
    return (aLo * bLo + (((aHi * bLo + aLo * bHi) & 0xFFFF) << 16)) & _mask32;
  }

  @override
  bool operator ==(Object other) => other is Prng && other.state == state;

  @override
  int get hashCode => state.hashCode;

  @override
  String toString() => 'Prng($state)';
}
