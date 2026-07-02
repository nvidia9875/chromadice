import 'package:chromadice/theme/palette.dart';
import 'package:flutter/material.dart';

/// Builds the app theme for [brightness], carrying the [ChromaPalette] so
/// widgets can read colours via `context.colors`.
ThemeData buildTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark
      ? ChromaPalette.dark
      : ChromaPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: palette.accent,
    brightness: brightness,
  ).copyWith(surface: palette.surface);

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    extensions: [palette],
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    ),
  );
}
