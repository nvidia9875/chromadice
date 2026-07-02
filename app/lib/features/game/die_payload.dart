import 'package:chromadice_engine/chromadice_engine.dart';

/// A die being dragged, carrying enough context to complete the drop.
sealed class DiePayload {
  const DiePayload(this.die);

  /// The die being dragged.
  final Die die;
}

/// A die dragged out of the tray.
final class TrayPayload extends DiePayload {
  /// Creates a tray drag payload for the die at [trayIndex].
  const TrayPayload(super.die, this.trayIndex);

  /// Source index in the tray.
  final int trayIndex;
}

/// A pending die dragged from a board cell.
final class BoardPayload extends DiePayload {
  /// Creates a board drag payload originating at [from].
  const BoardPayload(super.die, this.from);

  /// Source cell.
  final Position from;
}
