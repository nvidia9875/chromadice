import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

/// Fills the top row (row 0) with [dice].
Board _withTopRow(List<Die> dice) {
  var board = Board.empty();
  for (var c = 0; c < 4; c++) {
    board = board.place(Position(0, c), dice[c]);
  }
  return board;
}

void main() {
  group('detectPrimeCombo', () {
    test('same colour and same number', () {
      final dice = [for (var i = 0; i < 4; i++) const Die(2, DieColor.red)];
      expect(detectPrimeCombo(dice), PrimeCombo.sameColorSameNumber);
    });

    test('same colour with a 1-2-3-4 run', () {
      final dice = [for (var n = 1; n <= 4; n++) Die(n, DieColor.blue)];
      expect(detectPrimeCombo(dice), PrimeCombo.sameColorRun);
    });

    test('full set: all colours and all numbers different', () {
      const dice = [
        Die(1, DieColor.blue),
        Die(2, DieColor.green),
        Die(3, DieColor.red),
        Die(4, DieColor.yellow),
      ];
      expect(detectPrimeCombo(dice), PrimeCombo.rainbowRun);
    });

    test('same number, all colours different is a rainbow', () {
      const dice = [
        Die(3, DieColor.blue),
        Die(3, DieColor.green),
        Die(3, DieColor.red),
        Die(3, DieColor.yellow),
      ];
      expect(detectPrimeCombo(dice), PrimeCombo.sameNumberRainbow);
    });

    test('same number with a repeated colour does NOT clear', () {
      const dice = [
        Die(1, DieColor.yellow),
        Die(1, DieColor.blue),
        Die(1, DieColor.yellow),
        Die(1, DieColor.blue),
      ];
      expect(detectPrimeCombo(dice), isNull);
    });

    test('same colour but numbers not a run does NOT clear', () {
      const dice = [
        Die(1, DieColor.red),
        Die(1, DieColor.red),
        Die(2, DieColor.red),
        Die(3, DieColor.red),
      ];
      expect(detectPrimeCombo(dice), isNull);
    });

    test('a partial mix does NOT clear', () {
      const dice = [
        Die(1, DieColor.blue),
        Die(1, DieColor.green),
        Die(2, DieColor.red),
        Die(3, DieColor.yellow),
      ];
      expect(detectPrimeCombo(dice), isNull);
    });
  });

  group('PrimeCombo.baseScore', () {
    test('reads values from the config', () {
      const config = ScoreConfig.defaults;
      expect(PrimeCombo.sameColorSameNumber.baseScore(config), 100);
      expect(PrimeCombo.sameColorRun.baseScore(config), 75);
      expect(PrimeCombo.sameNumberRainbow.baseScore(config), 90);
      expect(PrimeCombo.rainbowRun.baseScore(config), 90);
    });
  });

  group('findCombos', () {
    test('finds nothing on an empty board', () {
      expect(findCombos(Board.empty()), isEmpty);
    });

    test('detects a same-colour run across a filled row', () {
      final board = _withTopRow([
        for (var n = 1; n <= 4; n++) Die(n, DieColor.green),
      ]);
      final matches = findCombos(board);
      expect(matches, hasLength(1));
      expect(matches.single.combo, PrimeCombo.sameColorRun);
      expect(matches.single.group.kind, GroupKind.row);
    });

    test('checks every group: an identical board clears all 20 at once', () {
      var board = Board.empty();
      for (var i = 0; i < Board.cellCount; i++) {
        board = board.place(Position.fromIndex(i), const Die(1, DieColor.blue));
      }
      final matches = findCombos(board);
      // Rows(4) + columns(4) + diagonals(2) + 2x2 squares(9, incl. centre) +
      // four-corners(1) = 20 groups, every one a same-colour-same-number combo.
      expect(matches, hasLength(20));
      final cleared = {for (final m in matches) ...m.group.positions};
      expect(cleared, hasLength(Board.cellCount));
    });

    test('ignores a same-number row with a repeated colour', () {
      final board = _withTopRow(const [
        Die(2, DieColor.blue),
        Die(2, DieColor.blue),
        Die(2, DieColor.red),
        Die(2, DieColor.yellow),
      ]);
      expect(findCombos(board), isEmpty);
    });
  });

  group('isNearMiss', () {
    test('same number but a repeated colour is a near miss', () {
      const dice = [
        Die(2, DieColor.blue),
        Die(2, DieColor.blue),
        Die(2, DieColor.red),
        Die(2, DieColor.yellow),
      ];
      expect(isNearMiss(dice), isTrue);
    });

    test('same colour but mixed numbers is a near miss', () {
      const dice = [
        Die(1, DieColor.red),
        Die(1, DieColor.red),
        Die(2, DieColor.red),
        Die(4, DieColor.red),
      ];
      expect(isNearMiss(dice), isTrue);
    });

    test('a clearing combo is not a near miss', () {
      final dice = [for (var n = 1; n <= 4; n++) Die(n, DieColor.blue)];
      expect(isNearMiss(dice), isFalse);
    });

    test('a total mix (both axes mixed) is not a near miss', () {
      const dice = [
        Die(1, DieColor.blue),
        Die(2, DieColor.blue),
        Die(1, DieColor.red),
        Die(3, DieColor.red),
      ];
      expect(isNearMiss(dice), isFalse);
    });
  });

  group('nearMissGroups', () {
    test('finds a full near-miss group (ignores pending)', () {
      final board = _withTopRow(const [
        Die(2, DieColor.blue),
        Die(2, DieColor.blue),
        Die(2, DieColor.red),
        Die(2, DieColor.yellow),
      ]);
      expect(nearMissGroups(board), isNotEmpty);
    });

    test('ignores a clearing combo', () {
      final board = _withTopRow([
        for (var n = 1; n <= 4; n++) Die(n, DieColor.blue),
      ]);
      expect(nearMissGroups(board), isEmpty);
    });

    test('ignores a total mix', () {
      final board = _withTopRow(const [
        Die(1, DieColor.blue),
        Die(2, DieColor.blue),
        Die(1, DieColor.red),
        Die(3, DieColor.red),
      ]);
      expect(nearMissGroups(board), isEmpty);
    });
  });
}
