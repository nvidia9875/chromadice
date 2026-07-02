import 'package:chromadice_persistence/chromadice_persistence.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the resolved [SharedPreferences]; overridden in `main`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// Local best-score repository (prefs-backed; works on all platforms).
final highScoreRepositoryProvider = Provider<HighScoreRepository>(
  (ref) => PrefsHighScoreRepository(ref.watch(sharedPreferencesProvider)),
);

/// Settings repository (prefs-backed).
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => PrefsSettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/// The persisted best score (for the main menu).
final bestScoreProvider = FutureProvider<int>(
  (ref) => ref.watch(highScoreRepositoryProvider).bestScore(),
);
