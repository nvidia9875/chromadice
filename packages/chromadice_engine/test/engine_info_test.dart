import 'package:chromadice_engine/chromadice_engine.dart';
import 'package:test/test.dart';

void main() {
  group('engineVersion', () {
    test('is a non-empty version string', () {
      expect(engineVersion, isNotEmpty);
    });
  });
}
