# AFTERLIFE — Combat State, Individual Escape and Match Outcome Handoff

**Date:** 2026-12-26  
**Mode:** Static source review and design-only contract update.

Updated:
- `API Contracts/ObjectiveService - API Contract..md`
- `API Contracts/MatchService - API Contract..md`
- Created `API Contracts/CombatService and SurvivorStateService - API Contract.md`

Source companion: [Research/64 — Combat State, Individual Escape and Match Outcome Ownership Audit](https://github.com/enginejank-arch/Afterlife/blob/main/Research/64%20-%20AFTERLIFE%20Combat%20State%20Individual%20Escape%20and%20Match%20Outcome%20Ownership%20Audit.md).

## Confirmed source gaps

- ObjectiveService stores final escape as one boolean and does not track individual escaped UserIds.
- MatchService resolves SurvivorVictory from that boolean.
- MatchService maintains ActiveSurvivorCount itself; ObjectiveService does not return the optional ActiveSurvivorCount field MatchService reads.
- No CombatService, SurvivorStateService or HealthService module was found in current source search.
- There is no complete health/downed/revive/elimination/individual escape state owner.

## Required design

ObjectiveService completes the final extraction system. EscapeCoordinator validates an individual extraction. SurvivorStateService records each player's escaped/eliminated/disconnected state. CombatService owns damage/downed/revive. MatchService evaluates the winner from one canonical participant outcome snapshot. MatchResultsService snapshots each participant's outcome.

The one/all/threshold escape victory policy, downed/revive values and reconnect policy remain owner decisions; no winner rule or numeric balance was fabricated.

No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.
