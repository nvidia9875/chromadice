import 'package:chromadice/features/menu/root_flow.dart';
import 'package:chromadice/features/playground/playground_screen.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/locale_controller.dart';
import 'package:chromadice/state/theme_controller.dart';
import 'package:chromadice/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The root widget of the Chromadice app.
class ChromadiceApp extends ConsumerWidget {
  /// Creates the root app widget.
  const ChromadiceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final showPlayground = Uri.base.queryParameters.containsKey('playground');

    return MaterialApp(
      title: 'Chromadice',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: kSupportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: showPlayground ? const PlaygroundScreen() : const RootFlow(),
    );
  }
}
