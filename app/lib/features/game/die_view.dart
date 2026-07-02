import 'package:chromadice/theme/dice_palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// How a die is rendered, depending on where it sits.
enum DieState {
  /// In the tray (or being dragged): raised and bright — "pickable".
  tray,

  /// Placed this turn but not locked: raised, still movable.
  pending,

  /// Committed by Lock: pressed into the board, darker, with a lock badge.
  locked,
}

/// Renders a single die: a coloured rounded face with its number and a
/// redundant shape cue (always shown, for colour-blind safety). [state]
/// controls whether it looks raised (tray/pending) or locked-in.
class DieView extends StatelessWidget {
  /// Creates a die view for [die].
  const DieView({required this.die, this.state = DieState.tray, super.key});

  /// The die to render.
  final Die die;

  /// The visual state of the die.
  final DieState state;

  @override
  Widget build(BuildContext context) {
    final spec = dicePalette[die.color]!;
    final locked = state == DieState.locked;
    return Semantics(
      label: '${die.number} ${spec.name}${locked ? ', locked' : ''}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;
          final radius = BorderRadius.circular(size * 0.22);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: spec.color,
              borderRadius: radius,
              // Raised drop shadow for tray/pending; locked sits flat & inset.
              boxShadow: locked
                  ? null
                  : [
                      BoxShadow(
                        color: spec.color.withValues(alpha: 0.35),
                        blurRadius: size * 0.14,
                        offset: Offset(0, size * 0.06),
                      ),
                    ],
              border: locked
                  ? Border.all(
                      color: Colors.black.withValues(alpha: 0.22),
                      width: size * 0.045,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                // Locked dice get a faint dark scrim so they read as "settled".
                if (locked)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        color: Colors.black.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                Positioned(
                  top: size * 0.09,
                  left: size * 0.09,
                  child: Icon(
                    spec.shape,
                    size: size * 0.2,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                if (locked)
                  Positioned(
                    top: size * 0.08,
                    right: size * 0.08,
                    child: Icon(
                      Icons.lock,
                      size: size * 0.2,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                Center(
                  child: Text(
                    '${die.number}',
                    style: TextStyle(
                      fontSize: size * 0.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The die rendered under the pointer while dragging (fixed size, on a
/// transparent [Material] so text/shadows render correctly in the overlay).
class DraggedDie extends StatelessWidget {
  /// Creates a drag-feedback die for [die].
  const DraggedDie({required this.die, super.key});

  /// The die being dragged.
  final Die die;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SizedBox(width: 64, height: 64, child: DieView(die: die)),
    );
  }
}
