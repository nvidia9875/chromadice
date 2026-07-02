import 'dart:math';

import 'package:chromadice/feel/feel_config.dart';
import 'package:chromadice/feel/particle.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// A cell that just cleared: where it was, what colour, and which die.
class ClearedCell {
  /// Creates a cleared-cell descriptor.
  const ClearedCell({
    required this.center,
    required this.rect,
    required this.color,
    required this.die,
  });

  /// Screen-space centre of the cell (board-local).
  final Offset center;

  /// Screen-space rect of the die within the cell (board-local).
  final Rect rect;

  /// The die's display colour.
  final Color color;

  /// The cleared die.
  final Die die;
}

/// A floating score popup.
class PopupSpec {
  /// Creates a popup spec.
  const PopupSpec({
    required this.id,
    required this.center,
    required this.value,
    required this.comboCount,
    this.quick = false,
  });

  /// Unique id.
  final int id;

  /// Spawn centre (board-local).
  final Offset center;

  /// Points to show.
  final int value;

  /// Combos in this clear (drives tier/size).
  final int comboCount;

  /// A short, non-overlapping popup (used for the one-at-a-time tally reveal).
  final bool quick;
}

/// A clearing die "ghost" that bursts then evaporates.
class GhostSpec {
  /// Creates a ghost spec.
  const GhostSpec({required this.id, required this.rect, required this.die});

  /// Unique id.
  final int id;

  /// Where to draw it (board-local).
  final Rect rect;

  /// The die to render.
  final Die die;
}

/// An expanding "pop" shockwave ring at a cleared cell.
class Shockwave {
  /// Creates a shockwave centred at [center] in [color].
  Shockwave({required this.center, required this.color});

  /// Centre (board-local).
  final Offset center;

  /// Ring colour.
  final Color color;

  /// Age in seconds.
  double age = 0;

  /// Normalised age 0..1.
  double get progress =>
      (age / FeelConfig.shockwaveLifetime).clamp(0, 1).toDouble();

  /// Whether the ring has expired.
  bool get isDead => age >= FeelConfig.shockwaveLifetime;
}

/// Owns and orchestrates all transient juice: particles, shockwave rings,
/// screen-shake trauma, the flash, score popups, and clearing-die ghosts.
///
/// The game's immutable state emits a clear event into [playClear]; this is the
/// single place "feel" lives, keeping the rest of the app pure and testable.
class EffectsController extends ChangeNotifier {
  /// Active particles (pooled, mutated in place).
  final List<Particle> particles = [];

  /// Active shockwave rings.
  final List<Shockwave> waves = [];

  /// Active score popups.
  final List<PopupSpec> popups = [];

  /// Active clearing-die ghosts.
  final List<GhostSpec> ghosts = [];

  /// Screen-shake trauma in 0..1.
  double trauma = 0;

  /// White-flash opacity in 0..1.
  double flash = 0;

  double _time = 0;
  int _nextId = 0;
  final Random _rng = Random(7);

  /// Whether the ticker-driven layers need updating.
  bool get isActive =>
      particles.isNotEmpty || waves.isNotEmpty || trauma > 0 || flash > 0;

  /// Advances ticker-driven effects by [dt] seconds.
  void update(double dt) {
    if (!isActive) return;
    _time += dt;
    for (final p in particles) {
      p.update(dt);
    }
    particles.removeWhere((p) => p.isDead);
    for (final w in waves) {
      w.age += dt;
    }
    waves.removeWhere((w) => w.isDead);
    trauma = (trauma - FeelConfig.traumaDecayPerSec * dt)
        .clamp(0, 1)
        .toDouble();
    flash = (flash - FeelConfig.flashDecayPerSec * dt).clamp(0, 1).toDouble();
    notifyListeners();
  }

  /// Plays the full clear choreography for [cells].
  void playClear(
    List<ClearedCell> cells, {
    required int comboCount,
    required int scoreDelta,
    required Offset centroid,
    required double intensity,
    required bool reducedMotion,
  }) {
    popups.add(
      PopupSpec(
        id: _nextId++,
        center: centroid,
        value: scoreDelta,
        comboCount: comboCount,
      ),
    );
    for (final cell in cells) {
      ghosts.add(GhostSpec(id: _nextId++, rect: cell.rect, die: cell.die));
    }

    if (!reducedMotion) {
      flash = (FeelConfig.flashPeak * intensity).clamp(0, 0.7).toDouble();
      trauma = (trauma + FeelConfig.traumaPerCombo * comboCount * intensity)
          .clamp(0, FeelConfig.traumaMax)
          .toDouble();
      final perCell =
          FeelConfig.particlesPerCell +
          FeelConfig.particlesPerComboBonus * (comboCount - 1);
      for (final cell in cells) {
        waves.add(Shockwave(center: cell.center, color: cell.color));
        _spawnBurst(cell.center, cell.color, perCell.clamp(6, 40), intensity);
      }
    }
    notifyListeners();
  }

  /// Plays a small standalone score popup (e.g., a near-miss consolation),
  /// with no burst, shake or flash.
  void playScorePop(Offset center, int value) {
    popups.add(
      PopupSpec(
        id: _nextId++,
        center: center,
        value: value,
        comboCount: 0,
        quick: true,
      ),
    );
    notifyListeners();
  }

  void _spawnBurst(Offset center, Color color, int count, double intensity) {
    for (var i = 0; i < count; i++) {
      if (particles.length >= FeelConfig.maxParticles) break;
      final angle = _rng.nextDouble() * 2 * pi;
      final speed =
          FeelConfig.particleSpeed *
          (0.45 + _rng.nextDouble() * 0.75) *
          intensity;
      final size =
          FeelConfig.particleSizeMin +
          (FeelConfig.particleSizeMax - FeelConfig.particleSizeMin) *
              _rng.nextDouble();
      particles.add(
        Particle(
          position: center,
          // Outward burst with an upward bias so shards rise and evaporate.
          velocity: Offset(
            cos(angle) * speed,
            sin(angle) * speed - FeelConfig.particleUpwardBias,
          ),
          color: color,
          size: size,
          lifetime:
              FeelConfig.particleLifetime * (0.7 + _rng.nextDouble() * 0.6),
        ),
      );
    }
  }

  /// Current shake offset for the board (zero when settled).
  Offset shakeOffset() {
    if (trauma <= 0) return Offset.zero;
    final s = trauma * trauma;
    return Offset(
      FeelConfig.shakeMaxOffset * s * _noise(_time * 22, 0),
      FeelConfig.shakeMaxOffset * s * _noise(_time * 22, 53),
    );
  }

  double _noise(double t, double seed) =>
      sin(t + seed) * 0.6 + sin(t * 2.13 + seed * 1.7) * 0.4;

  /// Removes a finished popup.
  void removePopup(int id) {
    popups.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  /// Removes a finished ghost.
  void removeGhost(int id) {
    ghosts.removeWhere((g) => g.id == id);
    notifyListeners();
  }
}
