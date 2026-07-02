# 0009. v1 collects no data (no crash/analytics SDK)

- Status: accepted
- Date: 2026-06-27

## Context

v1 is premium / ad-free and local-only. Adding Sentry/analytics would make the
app a data collector, requiring privacy-label disclosure, a data-safety entry,
and GDPR opt-out handling.

## Decision

v1 ships with **no** crash-reporting or analytics SDK → "Data not collected"
label on both stores. A privacy policy (still required by both stores) states
this. Crash reporting (Sentry with obfuscation + symbol upload + seed/move-log
context) is designed for post-v1 behind a flavor/flag.

## Consequences

- Simplest, fastest path through review; minimal legal surface.
- No production crash telemetry in v1 — rely on tests + beta feedback.
- A privacy policy URL and support contact are still mandatory.
