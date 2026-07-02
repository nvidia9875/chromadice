import 'package:flutter/material.dart';

/// The themeable Chromadice UI palette (light + dark), exposed as a
/// [ThemeExtension] so widgets read colours from the active theme.
@immutable
class ChromaPalette extends ThemeExtension<ChromaPalette> {
  /// Creates a palette.
  const ChromaPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.slot,
  });

  /// Page background.
  final Color background;

  /// Raised surface (board, cards, tray dice background).
  final Color surface;

  /// Primary text / ink.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Brand accent.
  final Color accent;

  /// Empty board-cell fill.
  final Color slot;

  /// The light "paper + ink" palette.
  static const ChromaPalette light = ChromaPalette(
    background: Color(0xFFF4F1EA),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1B1B1F),
    inkSoft: Color(0xFF6E6E77),
    accent: Color(0xFF4C5BD4),
    slot: Color(0xFFE7E2D7),
  );

  /// The dark palette.
  static const ChromaPalette dark = ChromaPalette(
    background: Color(0xFF14141A),
    surface: Color(0xFF20212C),
    ink: Color(0xFFF1F1F5),
    inkSoft: Color(0xFF9B9BA8),
    accent: Color(0xFF7B88FF),
    slot: Color(0xFF2C2D3A),
  );

  @override
  ChromaPalette copyWith({
    Color? background,
    Color? surface,
    Color? ink,
    Color? inkSoft,
    Color? accent,
    Color? slot,
  }) => ChromaPalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    accent: accent ?? this.accent,
    slot: slot ?? this.slot,
  );

  @override
  ChromaPalette lerp(ChromaPalette? other, double t) {
    if (other == null) return this;
    return ChromaPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      slot: Color.lerp(slot, other.slot, t)!,
    );
  }
}

/// Convenient access to the active [ChromaPalette].
extension PaletteContext on BuildContext {
  /// The current theme's Chromadice palette.
  ChromaPalette get colors =>
      Theme.of(this).extension<ChromaPalette>() ?? ChromaPalette.light;
}
