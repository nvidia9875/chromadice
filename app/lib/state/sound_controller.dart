import 'package:chromadice/feel/audio_bus.dart';
import 'package:chromadice/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The shared SFX bus.
final audioBusProvider = Provider<AudioBus>((ref) {
  final bus = AudioBus()..enabled = ref.read(soundOnProvider);
  ref.onDispose(bus.dispose);
  return bus;
});

/// Whether SFX are enabled, persisted across launches.
class SoundController extends Notifier<bool> {
  static const String _key = 'chromadice.sound';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  /// Toggles sound on/off.
  Future<void> toggle() async {
    final next = !state;
    state = next;
    ref.read(audioBusProvider).enabled = next;
    await ref.read(sharedPreferencesProvider).setBool(_key, next);
  }
}

/// Sound-enabled provider.
final soundOnProvider = NotifierProvider<SoundController, bool>(
  SoundController.new,
);
