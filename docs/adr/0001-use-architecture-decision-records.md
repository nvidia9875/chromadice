# 0001. Record architecture decisions

- Status: accepted
- Date: 2026-06-27

## Context

Chromadice is built with a "solid, no-omissions" methodology. Significant,
hard-to-reverse decisions (state management, rendering, persistence, naming)
need a durable rationale so future contributors understand *why*, not just what.

## Decision

We keep lightweight MADR-style ADRs in `docs/adr/`, one file per decision,
numbered sequentially. Each records context, decision, and consequences.

## Consequences

- Cheap, high-signal history of intent.
- New decisions add a file; reversals mark the old ADR "superseded".
