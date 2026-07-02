import 'package:chromadice/feel/feel_config.dart';
import 'package:flutter/material.dart';

/// A single burst particle. Mutable by design — pooled in a hot loop, which is
/// the deliberate exception to the project's immutability default.
class Particle {
  /// Creates a particle.
  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.lifetime,
  });

  /// Current position.
  Offset position;

  /// Current velocity (px/s).
  Offset velocity;

  /// Particle colour.
  final Color color;

  /// Base radius (px).
  final double size;

  /// Total lifetime (s).
  final double lifetime;

  /// Age in seconds.
  double age = 0;

  /// Normalised age in 0..1.
  double get progress => (age / lifetime).clamp(0, 1).toDouble();

  /// Whether the particle has expired.
  bool get isDead => age >= lifetime;

  /// Advances the particle by [dt] seconds.
  void update(double dt) {
    age += dt;
    velocity += Offset(0, FeelConfig.particleGravity * dt);
    position += velocity * dt;
  }
}
