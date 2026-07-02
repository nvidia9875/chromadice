/// Chromadice pure-Dart rule engine.
///
/// This library is deliberately free of any Flutter or persistence
/// dependency so the game rules — board state, the 20 overlapping scoring
/// groups, prime-combo detection, clearing, and game-over — stay
/// deterministic and unit-testable.
library;

export 'src/board.dart';
export 'src/combo.dart';
export 'src/combo_detector.dart';
export 'src/die.dart';
export 'src/engine_info.dart';
export 'src/game_engine.dart';
export 'src/game_state.dart';
export 'src/move_result.dart';
export 'src/position.dart';
export 'src/prng.dart';
export 'src/score_config.dart';
export 'src/scoring_groups.dart';
