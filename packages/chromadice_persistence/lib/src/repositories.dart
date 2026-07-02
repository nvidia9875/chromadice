import 'package:chromadice_persistence/src/settings.dart';

/// Stores and retrieves the local best score.
abstract interface class HighScoreRepository {
  /// The best score recorded on this device (0 if none yet).
  Future<int> bestScore();

  /// Records [score] if it beats the current best.
  Future<void> submit(int score);
}

/// Loads and saves [GameSettings].
abstract interface class SettingsRepository {
  /// Loads settings, returning defaults if none are stored.
  Future<GameSettings> load();

  /// Persists [settings].
  Future<void> save(GameSettings settings);
}
