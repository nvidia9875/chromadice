import 'dart:convert';

import 'package:chromadice_persistence/src/repositories.dart';
import 'package:chromadice_persistence/src/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [HighScoreRepository] backed by [SharedPreferences] (works on all platforms,
/// including web via localStorage).
class PrefsHighScoreRepository implements HighScoreRepository {
  /// Creates a repository over an existing [SharedPreferences] instance.
  PrefsHighScoreRepository(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'chromadice.bestScore';

  @override
  Future<int> bestScore() async => _prefs.getInt(_key) ?? 0;

  @override
  Future<void> submit(int score) async {
    if (score > (_prefs.getInt(_key) ?? 0)) {
      await _prefs.setInt(_key, score);
    }
  }
}

/// [SettingsRepository] backed by [SharedPreferences]. Corrupt data degrades to
/// defaults rather than throwing.
class PrefsSettingsRepository implements SettingsRepository {
  /// Creates a repository over an existing [SharedPreferences] instance.
  PrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;
  static const String _key = 'chromadice.settings';

  @override
  Future<GameSettings> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return const GameSettings();
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return GameSettings.fromJson(json);
    } on FormatException {
      return const GameSettings();
    }
  }

  @override
  Future<void> save(GameSettings settings) async {
    await _prefs.setString(_key, jsonEncode(settings.toJson()));
  }
}
