import 'dart:ui';

import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the selected UI locale, persisted across launches.
class LocaleController extends Notifier<Locale> {
  static const String _key = 'chromadice.locale';
  static const Set<String> _supported = {'en', 'ja', 'zh', 'ko'};

  @override
  Locale build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    if (saved != null && _supported.contains(saved)) return Locale(saved);
    final device = PlatformDispatcher.instance.locale.languageCode;
    return Locale(_supported.contains(device) ? device : 'en');
  }

  /// Switches the UI language and persists the choice.
  Future<void> setLanguage(AppLang lang) async {
    state = Locale(lang.name);
    await ref.read(sharedPreferencesProvider).setString(_key, lang.name);
  }
}

/// The selected UI locale.
final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);
