# 0005. Riverpod 3 for state management and DI

- Status: accepted
- Date: 2026-06-27

## Context

The app has heavily derived state (combos, cleared dice, score deltas) and needs
fast, BuildContext-free tests. We also want one composition mechanism, not two.

## Decision

Use Riverpod 3 for both state and dependency injection (no `get_it`). RNG and
clock are injected as providers (overridable in tests for determinism).
Riverpod 3's default provider auto-retry is disabled for engine/game providers.

## Consequences

- `ProviderContainer` + overrides give deterministic unit tests with no widgets.
- Notifiers only orchestrate; all rules stay in the pure engine.
- Codegen (`riverpod_generator`) must be committed and CI-checked for staleness.
