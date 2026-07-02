import 'package:chromadice_persistence/src/repositories.dart';
import 'package:chromadice_persistence/src/settings.dart';

/// In-memory [HighScoreRepository] for tests and ephemeral sessions.
class InMemoryHighScoreRepository implements HighScoreRepository {
  int _best = 0;

  @override
  Future<int> bestScore() async => _best;

  @override
  Future<void> submit(int score) async {
    if (score > _best) _best = score;
  }
}

/// In-memory [SettingsRepository] for tests and ephemeral sessions.
class InMemorySettingsRepository implements SettingsRepository {
  GameSettings _settings = const GameSettings();

  @override
  Future<GameSettings> load() async => _settings;

  @override
  Future<void> save(GameSettings settings) async => _settings = settings;
}
