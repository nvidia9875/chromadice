import 'package:chromadice_persistence/chromadice_persistence.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InMemoryHighScoreRepository', () {
    test('keeps the maximum submitted score', () async {
      final repo = InMemoryHighScoreRepository();
      expect(await repo.bestScore(), 0);

      await repo.submit(120);
      await repo.submit(90);
      await repo.submit(200);

      expect(await repo.bestScore(), 200);
    });
  });

  group('PrefsHighScoreRepository', () {
    test('persists the best score', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsHighScoreRepository(prefs);

      await repo.submit(150);
      await repo.submit(80);

      expect(await repo.bestScore(), 150);
    });
  });

  group('PrefsSettingsRepository', () {
    test('round-trips settings and falls back on corrupt data', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = PrefsSettingsRepository(prefs);

      expect((await repo.load()).soundEnabled, isTrue);

      await repo.save(
        const GameSettings(soundEnabled: false, reducedMotion: true),
      );
      final loaded = await repo.load();
      expect(loaded.soundEnabled, isFalse);
      expect(loaded.reducedMotion, isTrue);

      await prefs.setString('chromadice.settings', 'not json');
      expect(
        (await repo.load()).soundEnabled,
        isTrue,
        reason: 'degrades safely',
      );
    });
  });
}
