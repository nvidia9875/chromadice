/// Persistence layer for Chromadice.
///
/// Exposes repository interfaces plus in-memory and shared_preferences-backed
/// implementations (all platforms, including web). The engine never depends on
/// this package. See docs/adr/0010 for why v1 uses shared_preferences, not Drift.
library;

export 'src/in_memory.dart';
export 'src/prefs_store.dart';
export 'src/repositories.dart';
export 'src/settings.dart';
