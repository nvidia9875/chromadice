# 0002. App name: Chromadice

- Status: accepted
- Date: 2026-06-27

## Context

This is a reimagining of the defunct iOS game "Lock 'n' Roll Pro". That name is
still in commerce (Canned Bananas LLC sells it on the Amazon Appstore), so
reusing it is a live trademark risk and the store bundle id is permanent.

## Decision

Ship under the original brand **Chromadice** ("chroma" + "dice" — the color ×
number mechanic). bundle id = `com.<studio>.chromadice` (studio TBD). Game
rules/mechanics are reimplemented (not copyrightable); all assets are original.

## Consequences

- Avoids trademark conflict / post-launch takedown.
- Before filing: run JPO (J-PlatPat) + USPTO clearance in classes 9 & 41 and
  reserve the name on both consoles plus `.app`/social handles the same day.
- Replace the `com.example` placeholder org once the studio name is chosen.
