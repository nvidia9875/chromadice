import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Plays the game's short SFX. Clears use a rising pitch ladder so combos and
/// chains feel like they escalate. Players are created lazily and all failures
/// are swallowed, so it is a no-op where audio is unavailable (tests, web
/// autoplay gating).
class AudioBus {
  /// Creates an audio bus.
  AudioBus();

  final Map<String, AudioPlayer> _players = {};

  /// Whether sound is enabled.
  bool enabled = true;

  /// Number of pitched clear samples bundled (clear1..clear6).
  static const int _clearSteps = 6;

  /// Plays the cheerful start jingle (on a new game).
  Future<void> start() => _fire('start', 'sfx/start.wav', 0.7);

  /// Plays the soft "place" tick.
  Future<void> place() => _fire('place', 'sfx/place.wav', 0.6);

  /// Plays the "lock" confirmation thunk.
  Future<void> lock() => _fire('lock', 'sfx/lock.wav', 0.7);

  /// Plays the bright clear bell at a pitch that rises with [step] (1-based).
  Future<void> clear(int step) {
    final index = step.clamp(1, _clearSteps);
    return _fire('clear', 'sfx/clear$index.wav', 0.7);
  }

  Future<void> _fire(String channel, String asset, double volume) async {
    if (!enabled) return;
    try {
      final player = _players.putIfAbsent(
        channel,
        () => AudioPlayer(playerId: 'cd_$channel'),
      );
      await player.stop();
      await player.play(AssetSource(asset), volume: volume);
    } on Exception {
      // Audio is non-essential: ignore (no plugin in tests, web gating, etc.).
    }
  }

  /// Releases the players.
  void dispose() {
    for (final player in _players.values) {
      unawaited(player.dispose());
    }
    _players.clear();
  }
}
