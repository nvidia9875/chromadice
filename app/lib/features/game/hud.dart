import 'package:chromadice/feel/animated_count.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:flutter/material.dart';

/// Formats an integer with thousands separators (locale-agnostic).
String formatNumber(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i != 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

TextStyle _labelStyle(BuildContext context) => TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  letterSpacing: 1.5,
  color: context.colors.inkSoft,
);

/// Top status bar: score (large, counts up) and best.
class Hud extends StatelessWidget {
  /// Creates a HUD for [session].
  const Hud({required this.session, super.key});

  /// The current session.
  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.score, style: _labelStyle(context)),
                AnimatedCount(
                  value: session.displayScore,
                  builder: (context, value) => Text(
                    formatNumber(value),
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w800,
                      color: colors.ink,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _Stat(label: strings.best, value: formatNumber(session.bestScore)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: _labelStyle(context)),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: context.colors.ink,
            height: 1,
          ),
        ),
      ],
    );
  }
}
