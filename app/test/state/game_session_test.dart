import 'package:chromadice/feel/audio_bus.dart';
import 'package:chromadice/state/game_controller.dart';
import 'package:chromadice/state/providers.dart';
import 'package:chromadice/state/sound_controller.dart';
import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const entries = [
    TallyEntry(positions: [Position(0, 0)], points: 10),
    TallyEntry(positions: [Position(0, 1)], points: 10),
  ];

  group('EndTally', () {
    test('starts unrevealed and incomplete', () {
      const tally = EndTally(entries: entries);
      expect(tally.revealed, 0);
      expect(tally.isComplete, isFalse);
      expect(tally.current, isNull);
    });

    test('current is the last revealed entry', () {
      const tally = EndTally(entries: entries, revealed: 1);
      expect(tally.current, entries[0]);
      expect(tally.isComplete, isFalse);
    });

    test('isComplete once every entry is revealed', () {
      const tally = EndTally(entries: entries, revealed: 2);
      expect(tally.isComplete, isTrue);
      expect(tally.current, entries[1]);
    });

    test('copyWith replaces revealed, keeps entries', () {
      const tally = EndTally(entries: entries);
      final next = tally.copyWith(revealed: 1);
      expect(next.revealed, 1);
      expect(next.entries, entries);
    });
  });

  group('GameSession', () {
    GameSession session({EndTally? tally}) => GameSession(
      game: GameEngine.newGame(seed: 1),
      selectedTrayIndex: 0,
      bestScore: 0,
      endTally: tally,
    );

    test('displayScore is the engine score', () {
      expect(session().displayScore, session().game.score);
    });

    test('isTallying whenever a reveal is set', () {
      expect(session().isTallying, isFalse);
      expect(session(tally: const EndTally(entries: entries)).isTallying, true);
      final done = session(
        tally: const EndTally(entries: entries, revealed: 2),
      );
      expect(done.isTallying, isTrue);
    });

    test('defaults to the base chain window', () {
      expect(session().chainWindowMs, kChainBaseWindowMs);
    });
  });

  group('GameController', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioBusProvider.overrideWithValue(AudioBus()..enabled = false),
        ],
      );
      addTearDown(container.dispose);
    });

    test('starts a fresh, non-tallying, non-paused game', () {
      final session = container.read(gameControllerProvider);
      expect(session.game.score, 0);
      expect(session.endTally, isNull);
      expect(session.isTallying, isFalse);
      expect(session.isPaused, isFalse);
      expect(session.chainWindowMs, kChainBaseWindowMs);
    });

    test('newGame clears the board and chain', () {
      container.read(gameControllerProvider.notifier)
        ..togglePause()
        ..newGame();
      final session = container.read(gameControllerProvider);
      expect(session.game.board.emptyCount, Board.cellCount);
      expect(session.isPaused, isFalse);
      expect(session.chainCount, 0);
    });

    test('a lock never leaves input locked: can place again after locking', () {
      final notifier = container.read(gameControllerProvider.notifier)
        ..newGame()
        ..placeTrayAt(0, const Position(0, 0));
      expect(
        container.read(gameControllerProvider).game.pending,
        contains(const Position(0, 0)),
      );

      notifier.lock();
      final afterLock = container.read(gameControllerProvider);
      // A single isolated die forms no full group, so there is no reveal that
      // could leave [endTally] set and block input.
      expect(afterLock.endTally, isNull);
      expect(afterLock.game.board.isOccupied(const Position(0, 0)), isTrue);

      // Placing the next die must work (input not stuck).
      notifier.placeTrayAt(0, const Position(2, 2));
      expect(
        container.read(gameControllerProvider).game.pending,
        contains(const Position(2, 2)),
      );
    });

    test('new dice are dealt only once the batch of 4 is fully placed', () {
      final notifier = container.read(gameControllerProvider.notifier)
        ..newGame();
      expect(container.read(gameControllerProvider).game.tray.length, 4);

      // Place 1 of 4 and lock → no refill (batch not exhausted).
      notifier
        ..placeTrayAt(0, const Position(0, 0))
        ..lock();
      expect(container.read(gameControllerProvider).game.tray.length, 3);

      // Place the remaining 3 and lock → tray emptied → a fresh batch is dealt.
      // Positions are chosen so no scoring group is ever completed (which would
      // start an async reveal and make the synchronous assertion flaky).
      notifier
        ..placeTrayAt(0, const Position(0, 2))
        ..placeTrayAt(0, const Position(2, 0))
        ..placeTrayAt(0, const Position(2, 2))
        ..lock();
      expect(container.read(gameControllerProvider).game.tray.length, 4);
    });

    test(
      'a completed near-miss adds exactly its points (counted once)',
      () async {
        final notifier = container.read(gameControllerProvider.notifier);
        // Find a seed whose first four tray dice form a near miss in a row.
        var seed = 0;
        while (true) {
          notifier.newGame(seed: seed);
          final row = List.of(container.read(gameControllerProvider).game.tray);
          if (detectPrimeCombo(row) == null && isNearMiss(row)) break;
          if (++seed > 400) fail('no near-miss seed found');
        }
        notifier
          ..placeTrayAt(0, const Position(0, 0))
          ..placeTrayAt(0, const Position(0, 1))
          ..placeTrayAt(0, const Position(0, 2))
          ..placeTrayAt(0, const Position(0, 3));
        final before = container.read(gameControllerProvider).game.score;

        notifier.lock();
        // Let the one-group reveal + settle run (real timers).
        await Future<void>.delayed(const Duration(milliseconds: 1800));

        final after = container.read(gameControllerProvider).game.score;
        expect(after - before, ScoreConfig.defaults.nearMiss);
        // Reveal finished → input is freed and the score is recorded.
        expect(container.read(gameControllerProvider).endTally, isNull);
      },
    );
  });
}
