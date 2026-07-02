/// Tunable scoring parameters, centralized so play-testing can adjust values
/// without touching combo-detection logic.
///
/// A group clears only when each axis (colour, number) is uniform or fully
/// distinct. Values are provisional (see PLAN §2).
class ScoreConfig {
  /// Creates a scoring configuration. Defaults are the provisional v1 values.
  const ScoreConfig({
    this.sameColorSameNumber = 100,
    this.sameColorRun = 75,
    this.sameNumberRainbow = 90,
    this.rainbowRun = 90,
    this.nearMiss = 10,
  });

  /// Same colour and same number (four identical — rarest).
  final int sameColorSameNumber;

  /// Same colour, all four numbers different (a 1-2-3-4 run).
  final int sameColorRun;

  /// All four colours different, same number (a rainbow of one number).
  final int sameNumberRainbow;

  /// All four colours different AND all four numbers different (a full set).
  final int rainbowRun;

  /// Consolation points for a "near miss": a full group with one axis aligned
  /// (same/all-different) but the other mixed — it does not clear.
  final int nearMiss;

  /// The default provisional configuration.
  static const ScoreConfig defaults = ScoreConfig();
}
