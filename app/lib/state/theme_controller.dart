import 'package:chromadice/state/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the selected [ThemeMode] (light / dark / system), persisted.
class ThemeController extends Notifier<ThemeMode> {
  static const String _key = 'chromadice.themeMode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  /// Flips between dark and light (system resolves to dark first).
  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    await ref.read(sharedPreferencesProvider).setString(_key, next.name);
  }
}

/// The selected theme mode.
final themeModeProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);
