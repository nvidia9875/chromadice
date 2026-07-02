# 0006. Flutter-first rendering (no Flame engine)

- Status: accepted
- Date: 2026-06-27

## Context

A 4x4 turn-based dice grid needs lush "juice" (particles, shake, score popups)
but is not a real-time action game. Flame adds a separate game-loop/component
model; plain Flutter gives free layout, hit-testing, and accessibility.

## Decision

Flutter-first hybrid: widget UI shell + a single `CustomPainter` "juice layer"
using batched `Canvas.drawRawAtlas` for pooled particles. No Flame. Effects live
behind an `EffectsDirector` so game state stays immutable and testable.

## Consequences

- One mental model; trivial integration with menus/HUD/store flows.
- Atlas-batched particles reach the performance we need without Flame.
- If a future mode becomes entity-heavy/real-time, revisit Flame then.
