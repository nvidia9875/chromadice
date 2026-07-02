import 'dart:async';

import 'package:chromadice/features/game/game_screen.dart';
import 'package:chromadice/features/game/how_to_play.dart';
import 'package:chromadice/features/game/hud.dart' show formatNumber;
import 'package:chromadice/features/menu/chroma_logo.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/state/locale_controller.dart';
import 'package:chromadice/state/sound_controller.dart';
import 'package:chromadice/state/theme_controller.dart';
import 'package:chromadice/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The main menu: wordmark, best score, Start, how-to-play, and a language
/// switcher.
class HomeMenu extends ConsumerWidget {
  /// Creates the home menu.
  const HomeMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final best = ref.watch(
      gameControllerProvider.select((s) => s.bestScore),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final soundOn = ref.watch(soundOnProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () =>
                        ref.read(soundOnProvider.notifier).toggle(),
                    icon: Icon(
                      soundOn ? Icons.volume_up : Icons.volume_off,
                    ),
                    color: context.colors.inkSoft,
                  ),
                  IconButton(
                    onPressed: () =>
                        ref.read(themeModeProvider.notifier).toggle(),
                    icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                    color: context.colors.inkSoft,
                  ),
                ],
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _Wordmark(),
                    const SizedBox(height: 10),
                    Text(
                      '${strings.best}  ${formatNumber(best)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.colors.inkSoft,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 44),
                    SizedBox(
                      width: 240,
                      height: 60,
                      child: FilledButton(
                        onPressed: () {
                          ref.read(gameControllerProvider.notifier).newGame();
                          unawaited(
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const GameScreen(),
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: context.colors.accent,
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        child: Text(strings.start),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => showHowToPlay(context),
                      icon: Icon(
                        Icons.help_outline,
                        color: context.colors.inkSoft,
                      ),
                      label: Text(
                        strings.howToPlay,
                        style: TextStyle(color: context.colors.inkSoft),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Text(
                      strings.language,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: context.colors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final lang in AppLang.values)
                          _LangChip(
                            lang: lang,
                            selected: lang == strings.lang,
                            onTap: () => ref
                                .read(localeControllerProvider.notifier)
                                .setLanguage(lang),
                          ),
                      ],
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

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ChromaLogo(size: 84),
        const SizedBox(height: 16),
        Text(
          'Chromadice',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: context.colors.ink,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  final AppLang lang;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? context.colors.accent : context.colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? context.colors.accent : context.colors.slot,
            width: 1.5,
          ),
        ),
        child: Text(
          AppStrings.nameOf(lang),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : context.colors.ink,
          ),
        ),
      ),
    );
  }
}
