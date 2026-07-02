import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

void main() {
  group('kScoringGroups', () {
    test('contains exactly 20 groups', () {
      expect(kScoringGroups, hasLength(20));
    });

    test('every group has four positions', () {
      for (final group in kScoringGroups) {
        expect(group.positions, hasLength(4));
      }
    });

    test('has the expected breakdown by kind', () {
      int count(GroupKind kind) =>
          kScoringGroups.where((g) => g.kind == kind).length;
      expect(count(GroupKind.row), 4);
      expect(count(GroupKind.column), 4);
      expect(count(GroupKind.diagonal), 2);
      expect(count(GroupKind.square), 9);
      expect(count(GroupKind.corners), 1);
    });

    test('caps cell membership at 7 (center cells hit exactly 7)', () {
      final membership = List<int>.filled(16, 0);
      for (final group in kScoringGroups) {
        for (final pos in group.positions) {
          membership[pos.index]++;
        }
      }
      expect(membership.every((c) => c <= 7), isTrue);
      expect(membership.reduce((a, b) => a > b ? a : b), 7);
      for (final pos in const [
        Position(1, 1),
        Position(1, 2),
        Position(2, 1),
        Position(2, 2),
      ]) {
        expect(membership[pos.index], 7, reason: 'center cell $pos');
      }
    });

    test('all positions are within the 4x4 board', () {
      for (final group in kScoringGroups) {
        for (final pos in group.positions) {
          expect(pos.row, inInclusiveRange(0, 3));
          expect(pos.col, inInclusiveRange(0, 3));
        }
      }
    });
  });
}
