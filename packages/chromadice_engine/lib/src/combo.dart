import 'package:chromadice_engine/src/score_config.dart';

/// A clearing match on a group of four dice.
///
/// A group clears only when **each axis is uniform or fully distinct**: the
/// four colours are all the same or all different, AND the four numbers are all
/// the same or all different. A "2-2" split on either axis never clears.
enum PrimeCombo {
  /// Same colour and same number (four identical dice — rarest).
  sameColorSameNumber,

  /// Same colour, all four numbers different (a 1-2-3-4 run).
  sameColorRun,

  /// All four colours different, same number (a rainbow of one number).
  sameNumberRainbow,

  /// All four colours different AND all four numbers different (a full set).
  rainbowRun,
}

/// Maps a [PrimeCombo] to its configured base score.
extension PrimeComboScore on PrimeCombo {
  /// The base points this combo is worth under [config].
  int baseScore(ScoreConfig config) => switch (this) {
    PrimeCombo.sameColorSameNumber => config.sameColorSameNumber,
    PrimeCombo.sameColorRun => config.sameColorRun,
    PrimeCombo.sameNumberRainbow => config.sameNumberRainbow,
    PrimeCombo.rainbowRun => config.rainbowRun,
  };
}
