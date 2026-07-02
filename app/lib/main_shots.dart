// App Store screenshot harness. NOT shipped — a dev-only entrypoint that
// renders the real widgets in fixed, hand-designed states to capture clean
// store screenshots on the simulator.
//
//   flutter run -t lib/main_shots.dart -d <simulator-udid>
//
// Cycles menu -> game -> game-over(new best) -> how-to-play, printing a
// ">>>SHOT=<name>" marker as each becomes active so a capture script can sync.
import 'dart:async';

import 'package:chromadice/features/game/game_screen.dart';
import 'package:chromadice/features/game/how_to_play.dart';
import 'package:chromadice/features/menu/home_menu.dart';
import 'package:chromadice/l10n/strings.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/state/providers.dart';
import 'package:chromadice/theme/app_theme.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const _ShotApp(),
    ),
  );
}

/// A [GameController] that ignores the engine and serves a fixed session.
class _FixedController extends GameController {
  _FixedController(this._fixed);

  final GameSession _fixed;

  @override
  GameSession build() => _fixed;
}

/// Root: light theme, English (primary store locale), cycling shots.
class _ShotApp extends StatelessWidget {
  const _ShotApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.light,
      locale: const Locale('en'),
      supportedLocales: kSupportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Pass --dart-define=SHOT=<name> to render one static shot
      // (deterministic); omit it to auto-cycle through all shots.
      home: _shot.isEmpty ? const _ShotCycler() : const _StaticShot(_shot),
    );
  }
}

const String _shot = String.fromEnvironment('SHOT');
const List<String> _shots = ['menu', 'game', 'gameover', 'howto'];
const Duration _hold = Duration(seconds: 5);

/// The widget tree for [shot], each with its own fixed game session.
Widget _shotWidget(String shot) => switch (shot) {
  'menu' => ProviderScope(
    overrides: [
      gameControllerProvider.overrideWith(
        () => _FixedController(_menuSession()),
      ),
    ],
    child: const HomeMenu(),
  ),
  'game' => ProviderScope(
    overrides: [
      gameControllerProvider.overrideWith(
        () => _FixedController(_gameSession()),
      ),
    ],
    child: const GameScreen(),
  ),
  'gameover' => ProviderScope(
    overrides: [
      gameControllerProvider.overrideWith(
        () => _FixedController(_gameOverSession()),
      ),
    ],
    child: const GameScreen(),
  ),
  _ => ProviderScope(
    overrides: [
      gameControllerProvider.overrideWith(
        () => _FixedController(_menuSession()),
      ),
    ],
    child: const _HowToShot(),
  ),
};

/// Renders a single shot forever and prints ">>>READY" once it is on screen, so
/// a capture script can screenshot with no cycling race.
class _StaticShot extends StatefulWidget {
  const _StaticShot(this.shot);

  final String shot;

  @override
  State<_StaticShot> createState() => _StaticShotState();
}

class _StaticShotState extends State<_StaticShot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => debugPrint('>>>READY=${widget.shot}'),
    );
  }

  @override
  Widget build(BuildContext context) => _shotWidget(widget.shot);
}

class _ShotCycler extends StatefulWidget {
  const _ShotCycler();

  @override
  State<_ShotCycler> createState() => _ShotCyclerState();
}

class _ShotCyclerState extends State<_ShotCycler> {
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
    _timer = Timer.periodic(_hold, (_) {
      setState(() => _i = (_i + 1) % _shots.length);
      WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
    });
  }

  void _announce() => debugPrint('>>>SHOT=${_shots[_i]}');

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: ValueKey(_i),
      child: _shotWidget(_shots[_i]),
    );
  }
}

/// How-to-play rendered inline (no dialog route) over the menu backdrop.
class _HowToShot extends StatelessWidget {
  const _HowToShot();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        HomeMenu(),
        ModalBarrier(color: Colors.black54, dismissible: false),
        Center(child: HowToPlaySheet()),
      ],
    );
  }
}

// --- Fixed states ---------------------------------------------------------

const int _bestScore = 8750;

GameState _base() => GameEngine.newGame(seed: 7);

GameSession _menuSession() => GameSession(
  game: _base(),
  selectedTrayIndex: 0,
  bestScore: _bestScore,
);

/// A rich, late-game board mid-turn: three pending dice, one tray die left,
/// the Lock button live.
GameSession _gameSession() {
  const b = DieColor.blue;
  const g = DieColor.green;
  const r = DieColor.red;
  const y = DieColor.yellow;
  final cells = <Die?>[
    const Die(3, b), const Die(1, y), const Die(3, r), const Die(4, r), // 0-3
    const Die(2, g), const Die(4, b), const Die(1, r), const Die(3, y), // 4-7
    const Die(2, y), const Die(2, b), const Die(3, g), const Die(1, b), // 8-11
    null, const Die(4, y), null, const Die(2, r), // 12-15
  ];
  final pending = <Position>{
    Position.fromIndex(2),
    Position.fromIndex(7),
    Position.fromIndex(9),
  };
  final game = _base().copyWith(
    board: Board(cells),
    tray: const [Die(4, g)],
    pending: pending,
    score: 3240,
  );
  return GameSession(
    game: game,
    selectedTrayIndex: 0,
    bestScore: _bestScore,
  );
}

/// Game over with a new personal best (celebratory overlay).
GameSession _gameOverSession() {
  const b = DieColor.blue;
  const g = DieColor.green;
  const r = DieColor.red;
  const y = DieColor.yellow;
  final cells = <Die?>[
    const Die(3, b),
    const Die(1, y),
    const Die(3, r),
    const Die(4, r),
    const Die(2, g),
    const Die(4, b),
    const Die(1, r),
    const Die(3, y),
    const Die(2, y),
    const Die(2, b),
    const Die(3, g),
    const Die(1, b),
    const Die(1, g),
    const Die(4, y),
    const Die(4, b),
    const Die(2, r),
  ];
  final game = _base().copyWith(
    board: Board(cells),
    tray: const [],
    pending: const <Position>{},
    score: _bestScore,
    phase: GamePhase.gameOver,
  );
  return GameSession(
    game: game,
    selectedTrayIndex: 0,
    bestScore: _bestScore,
  );
}
