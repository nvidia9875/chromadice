/// Tunable "juice" parameters, centralized for play-testing the feel.
abstract final class FeelConfig {
  /// Base particles spawned per cleared cell.
  static const int particlesPerCell = 18;

  /// Extra particles per cell for each combo above one.
  static const int particlesPerComboBonus = 8;

  /// Hard cap on simultaneous particles.
  static const int maxParticles = 320;

  /// Particle lifetime in seconds.
  static const double particleLifetime = 0.72;

  /// Base outward particle speed (px/s).
  static const double particleSpeed = 320;

  /// Downward acceleration on particles (px/s^2) — light, so shards float/evaporate.
  static const double particleGravity = 150;

  /// Upward velocity bias (px/s) so the burst rises and "evaporates".
  static const double particleUpwardBias = 80;

  /// Smallest particle radius (px).
  static const double particleSizeMin = 3;

  /// Largest particle radius (px).
  static const double particleSizeMax = 8;

  /// Shockwave ring lifetime (s).
  static const double shockwaveLifetime = 0.4;

  /// Shockwave ring max radius (px).
  static const double shockwaveMaxRadius = 52;

  /// Trauma added per combo (before clamping).
  static const double traumaPerCombo = 0.36;

  /// Maximum trauma.
  static const double traumaMax = 0.95;

  /// Trauma decay per second.
  static const double traumaDecayPerSec = 1.7;

  /// Maximum shake offset at full shake (px).
  static const double shakeMaxOffset = 18;

  /// Peak white-flash opacity.
  static const double flashPeak = 0.5;

  /// Flash decay per second.
  static const double flashDecayPerSec = 4.5;

  /// How far the score popup rises (px).
  static const double popupRise = 64;

  /// HUD score count-up duration (ms).
  static const int countUpMs = 450;
}
