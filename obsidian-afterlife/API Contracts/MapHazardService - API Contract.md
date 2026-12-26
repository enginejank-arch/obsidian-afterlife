# MapHazardService — API Contract

**Date:** 2026-12-26 | **Status:** Proposed missing domain; no source module exists.

## Responsibility
Own server-authoritative environmental state for a running map: weather regions, water levels, temporary route hazards, power/lighting interruptions and cleanup. Does not own character health, participant state, structure health, objective graph or match outcome.

## API
- Initialize(matchContext, mapContext, hazardDefinitions) -> status, readinessSnapshotOrNil, reason.
- ApplyHazard(matchId, effectEnvelope) -> status, hazardSnapshotOrNil, reason.
- GetHazardStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.
- GetRegionHazardSnapshot(matchId, mapVersion, regionId) -> status, regionSnapshotOrNil, reason.
- ClearHazard(matchId, effectId, reasonCode) -> status, hazardSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

Every effect is server-generated, versioned, fingerprinted and MapVersion-bound. Hazard cannot permanently block required objective or extraction routes. Telegraphed effects have start/end/recovery state and accessibility equivalents.
