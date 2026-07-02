# 0003. Monorepo via Dart pub workspace + melos

- Status: accepted
- Date: 2026-06-27

## Context

We want the rule engine physically separated from Flutter so "no Flutter in the
engine" is a compile error, not a code-review note. We also want unified
versioning and one command surface for analyze/test across packages.

## Decision

Single repo, three packages resolved by a Dart pub workspace (root `pubspec.yaml`
with `workspace:`; members declare `resolution: workspace`):
`packages/chromadice_engine` (pure Dart, zero deps), `packages/chromadice_persistence`,
and `app` (Flutter). `melos` orchestrates tasks.

## Consequences

- One shared lockfile → version consistency.
- The engine simply has no `flutter` dependency, so a stray import won't compile.
- Slightly more setup than a single package; justified by the testability win.
