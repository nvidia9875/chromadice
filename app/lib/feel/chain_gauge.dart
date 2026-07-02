import 'dart:async';

import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time-combo gauge: while a chain is live it shows the next multiplier and
/// a draining timer bar. Clearing again before it empties grows the multiplier.
class ChainGauge extends ConsumerStatefulWidget {
  /// Creates the chain gauge.
  const ChainGauge({super.key});

  @override
  ConsumerState<ChainGauge> createState() => _ChainGaugeState();
}

class _ChainGaugeState extends ConsumerState<ChainGauge>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
    });
    unawaited(_ticker.start());
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameControllerProvider);
    final count = session.chainCount;
    final deadline = session.chainDeadline;
    const height = 26.0;

    if (count < 1 || deadline == null) return const SizedBox(height: height);

    final remaining = deadline.difference(DateTime.now()).inMilliseconds;
    final total = session.chainWindowMs;
    final fraction = (remaining / total).clamp(0.0, 1.0);

    if (fraction <= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(gameControllerProvider.notifier).expireChain();
      });
    }

    final nextMultiplier = count + 1;
    final tier = nextMultiplier >= 4
        ? const Color(0xFFFF3B30)
        : nextMultiplier == 3
        ? const Color(0xFFFF8A00)
        : context.colors.accent;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tier,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                child: Text(
                  '×$nextMultiplier',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Stack(
                  children: [
                    Container(height: 10, color: context.colors.slot),
                    FractionallySizedBox(
                      widthFactor: fraction,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [tier.withValues(alpha: 0.7), tier],
                          ),
                        ),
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
