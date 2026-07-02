# 0010. v1 persistence uses shared_preferences (Drift deferred)

- Status: accepted (supersedes the v1 storage choice in ADR-0007)
- Date: 2026-06-27

## Context

ADR-0007 chose Drift, but Drift on web needs separate WASM artifacts, and v1's
local needs are tiny (a best score + a handful of settings). The core dev loop
and Playwright visual checks run on web.

## Decision

v1 persists via `shared_preferences`, which works on all platforms including web
(localStorage). Repository interfaces (`HighScoreRepository`,
`SettingsRepository`) live in `chromadice_persistence` with in-memory and
prefs-backed implementations. Drift remains the documented path for when richer
local history / leaderboard sync is needed (post-v1).

## Consequences

- One storage mechanism that works everywhere — no web WASM setup, no native/web
  split for v1.
- Autosave of full game snapshots and rich score history are deferred with Drift.
- Corrupt stored data degrades to defaults rather than crashing.
