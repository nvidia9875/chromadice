# Chromadice 🎲

A satisfying dice & grid puzzle game for iOS and Android — a from-scratch
reimagining of the defunct *Lock 'n' Roll Pro*. Place four colored dice on a 4×4
grid; line up color × number combos across rows, columns, diagonals, 2×2 squares
and corners to clear them with maximal "juice".

> Status: **Phase 0** (foundations). Full plan: [`docs/PLAN.md`](docs/PLAN.md).
> Decisions: [`docs/adr/`](docs/adr/).

## Repository layout (Dart pub workspace + melos monorepo)

| Path | What |
|------|------|
| `packages/chromadice_engine` | Pure-Dart, zero-dependency rule engine (deterministic, unit-tested) |
| `packages/chromadice_persistence` | Repository interfaces (Drift + prefs impls in Phase 2) |
| `app` | Flutter app (iOS/Android ship; web/macOS for dev) |
| `docs/` | `PLAN.md` and architecture decision records (`adr/`) |

## Getting started

```bash
flutter pub get          # resolves the whole workspace from the repo root
dart analyze             # strict lints (very_good_analysis)
dart format --set-exit-if-changed .

# tests
( cd packages/chromadice_engine && dart test )
( cd app && flutter test )

# run the app (web is the fast dev loop; persistence/haptics degrade gracefully)
( cd app && flutter run -d chrome )
```

Optional task runner:

```bash
dart pub global activate melos
melos analyze && melos test
```

## Conventions

- Conventional Commits; PRs gated by CI (format + analyze + tests) and secret scan.
- The engine must never import `package:flutter` or the persistence package.
- Generated code is committed; CI verifies it is fresh.
