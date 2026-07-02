import 'package:chromadice/features/game/die_view.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';

/// Shows the illustrated "how to play" sheet.
Future<void> showHowToPlay(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const HowToPlaySheet(),
);

/// An illustrated rules sheet that shows, with real dice, which four-of-a-kind
/// patterns clear (and which don't) and where lines count.
class HowToPlaySheet extends StatelessWidget {
  /// Creates the help sheet.
  const HowToPlaySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final maxHeight = MediaQuery.of(context).size.height * 0.86;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: context.colors.surface,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 4),
              child: Row(
                children: [
                  Text(
                    s.howToPlay,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: context.colors.ink,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: context.colors.inkSoft,
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.helpIntro,
                      style: TextStyle(
                        height: 1.5,
                        color: context.colors.ink,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Section(s.helpClearsTitle),
                    _ComboRow(
                      label: s.comboSameColorRun,
                      points: 75,
                      dice: const [
                        Die(1, DieColor.green),
                        Die(2, DieColor.green),
                        Die(3, DieColor.green),
                        Die(4, DieColor.green),
                      ],
                    ),
                    _ComboRow(
                      label: s.comboRainbow,
                      points: 90,
                      dice: const [
                        Die(2, DieColor.blue),
                        Die(2, DieColor.green),
                        Die(2, DieColor.red),
                        Die(2, DieColor.yellow),
                      ],
                    ),
                    _ComboRow(
                      label: s.comboFullSet,
                      points: 90,
                      dice: const [
                        Die(1, DieColor.blue),
                        Die(2, DieColor.green),
                        Die(3, DieColor.red),
                        Die(4, DieColor.yellow),
                      ],
                    ),
                    _ComboRow(
                      label: s.comboSameColorNumber,
                      points: 100,
                      dice: const [
                        Die(3, DieColor.red),
                        Die(3, DieColor.red),
                        Die(3, DieColor.red),
                        Die(3, DieColor.red),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _Section(s.helpNearMissTitle),
                    _ComboRow(
                      label: s.comboSameNumberDiff,
                      points: 10,
                      dice: const [
                        Die(2, DieColor.blue),
                        Die(2, DieColor.blue),
                        Die(2, DieColor.red),
                        Die(2, DieColor.yellow),
                      ],
                    ),
                    _ComboRow(
                      label: s.comboSameColorMixed,
                      points: 10,
                      dice: const [
                        Die(1, DieColor.blue),
                        Die(1, DieColor.blue),
                        Die(2, DieColor.blue),
                        Die(3, DieColor.blue),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _Section(s.helpNoClearTitle),
                    _ComboRow(
                      label: s.comboMix,
                      points: null,
                      dice: const [
                        Die(1, DieColor.blue),
                        Die(2, DieColor.blue),
                        Die(1, DieColor.red),
                        Die(3, DieColor.red),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _Section(s.helpGroupsTitle),
                    Text(
                      s.helpGroupsBody,
                      style: TextStyle(
                        height: 1.5,
                        color: context.colors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: context.colors.ink,
        ),
      ),
    );
  }
}

class _ComboRow extends StatelessWidget {
  const _ComboRow({
    required this.label,
    required this.dice,
    required this.points,
  });

  final String label;
  final List<Die> dice;
  final int? points;

  @override
  Widget build(BuildContext context) {
    final pts = points;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          for (final d in dice)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: SizedBox(width: 30, height: 30, child: DieView(die: d)),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: context.colors.ink,
              ),
            ),
          ),
          if (pts != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.colors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+$pts',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: context.colors.accent,
                ),
              ),
            )
          else
            Icon(Icons.block, size: 18, color: context.colors.inkSoft),
        ],
      ),
    );
  }
}
