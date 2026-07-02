# 0008. Commit generated code; CI verifies freshness

- Status: accepted
- Date: 2026-06-27

## Context

freezed, json_serializable, riverpod_generator, and drift emit `*.g.dart` /
`*.freezed.dart`. Stale generated files are the most common Dart-monorepo CI
failure.

## Decision

Generated files are committed (not gitignored). CI runs
`dart run build_runner build --delete-conflicting-outputs` then
`git diff --exit-code` to fail on drift. Generation order: engine → persistence
→ app.

## Consequences

- Clean checkouts build without a codegen step; diffs are reviewable.
- CI guarantees committed generated code matches source.
