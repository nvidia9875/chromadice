import 'package:meta/meta.dart';

/// User-tunable settings, persisted between sessions.
///
/// Effects default on; the accessibility toggles let players dial the juice
/// down (or off) — see the game-feel accessibility notes in PLAN §7.
@immutable
class GameSettings {
  /// Creates settings. Defaults are the recommended out-of-the-box experience.
  const GameSettings({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.reducedMotion = false,
    this.colorBlindMode = false,
    this.effectsIntensity = 1,
  });

  /// Rebuilds settings from persisted [json], tolerating missing keys.
  factory GameSettings.fromJson(Map<String, Object?> json) => GameSettings(
    soundEnabled: json['soundEnabled'] as bool? ?? true,
    hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
    reducedMotion: json['reducedMotion'] as bool? ?? false,
    colorBlindMode: json['colorBlindMode'] as bool? ?? false,
    effectsIntensity: (json['effectsIntensity'] as num? ?? 1).toDouble(),
  );

  /// Whether sound effects play.
  final bool soundEnabled;

  /// Whether haptic feedback fires (no-op on platforms without haptics).
  final bool hapticsEnabled;

  /// When true, motion-heavy juice (shake, slow-mo, particles) is suppressed.
  final bool reducedMotion;

  /// When true, dice render with shape/pattern cues in addition to color.
  final bool colorBlindMode;

  /// Master juice multiplier in 0..1.
  final double effectsIntensity;

  /// Returns a copy with the given fields replaced.
  GameSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? reducedMotion,
    bool? colorBlindMode,
    double? effectsIntensity,
  }) => GameSettings(
    soundEnabled: soundEnabled ?? this.soundEnabled,
    hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    colorBlindMode: colorBlindMode ?? this.colorBlindMode,
    effectsIntensity: effectsIntensity ?? this.effectsIntensity,
  );

  /// Serializes to a JSON-encodable map.
  Map<String, Object?> toJson() => {
    'soundEnabled': soundEnabled,
    'hapticsEnabled': hapticsEnabled,
    'reducedMotion': reducedMotion,
    'colorBlindMode': colorBlindMode,
    'effectsIntensity': effectsIntensity,
  };
}
