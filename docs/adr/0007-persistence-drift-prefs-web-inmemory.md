# 0007. Persistence: Drift + shared_preferences; web is dev-only (in-memory)

- Status: accepted
- Date: 2026-06-27

## Context

We need durable high scores, autosave snapshots, and settings. Core dev iterates
on Flutter web for hot reload, but `sqlite3_flutter_libs` is native-only (web
needs separate WASM artifacts).

## Decision

Native (iOS/Android/macOS): Drift (SQLite) for high scores + autosave snapshot,
`shared_preferences` for settings, behind repository interfaces. Web is a
dev/preview target only and uses an in-memory repository (haptics disabled too).
Ship targets are iOS + Android.

## Consequences

- Real persistence validated on native; web stays a fast iteration surface.
- Repository interfaces keep storage swappable; web fallback is explicit.
- Drift `MigrationStrategy` + `schemaVersion` exist from v1; migrations tested.
