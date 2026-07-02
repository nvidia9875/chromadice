# 0004. Pure-Dart engine with an injected, platform-stable PRNG

- Status: accepted
- Date: 2026-06-27

## Context

The game must be deterministic (replay, crash repro, future anti-cheat). Dart's
`dart:math Random(seed)` is not guaranteed stable across Dart versions or on web
(JS 53-bit ints differ from native 64-bit).

## Decision

The engine is pure Dart and never calls `Random()` directly. It implements a
small documented PRNG (xorshift128+/PCG) seeded via injection, with golden
sequence tests. A versioned move-log/replay format (seed + ordered moves) is
defined from v1.

## Consequences

- Reproducible games across platforms and SDK upgrades.
- Replay/seed can be attached to crash reports and shared (daily challenge).
- We own a tiny RNG implementation (covered by tests).
