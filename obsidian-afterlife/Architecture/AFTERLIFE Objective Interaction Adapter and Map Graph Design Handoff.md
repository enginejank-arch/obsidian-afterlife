# AFTERLIFE — Objective Interaction Adapter and Map Graph Design Handoff

**Date:** 2026-12-26  
**Mode:** Static source/contract review and design-only continuation.

## Updated vault documents

- `Architecture/Map Manifest and Objective Graph Design.md` — candidate stable objective IDs, dependency edges and runtime schema alignment for both maps.
- `API Contracts/ObjectiveService - API Contract..md` — trusted interaction adapter ownership, phase/version requirements, interaction ledger capacity and duplicate-result semantics.

Companion source research: [Research/56 — ObjectiveService Source Alignment, Trusted Interaction Adapter and Candidate Map Graphs](https://github.com/enginejank-arch/Afterlife/blob/main/Research/56%20-%20AFTERLIFE%20ObjectiveService%20Source%20Alignment%20Trusted%20Interaction%20Adapter%20and%20Candidate%20Map%20Graphs.md).

## Important static findings

Current ObjectiveService source exposes `UpdateProgress(player, objectiveId, amount, interactionId, matchId)`, while the vault contract describes an `InteractWithObjective` API. The current source does not validate world distance, line of sight, MatchService phase, ProximityPrompt provenance, action cooldown/rate limit, or map graph version. These responsibilities must sit in a trusted server interaction adapter; client input and ProximityPrompt activation are intent, not authorization.

The source retains up to 256 interactions per player per objective and 1,024 per objective. Once full, further progress is rejected. These are fixed source constants, not approved content limits. Objective RequiredProgress must be constrained by the accepted operation budget or the idempotency design must be revised before implementation.

## Candidate graphs

Forgotten Valley:
- `FV_RESTORE_POWER` → `FV_RESTORE_COMMS`
- `FV_CLEAR_EVAC_ROUTE` runs in parallel
- both converge at `FV_STAGE_EVACUATION` → `FV_FINAL_EVAC`
- optional `FV_RESCUE_SURVIVORS` and `FV_RESTORE_BEACONS`

Hollow Forest:
- `HF_DISCOVER_ACCESS` → `HF_RESTORE_FACILITY` → `HF_PREPARE_EXTRACTION` → `HF_ACTIVATE_EXTRACTION` → `HF_FINAL_ESCAPE`
- optional `HF_RECOVER_RESEARCH` and `HF_ESTABLISH_SAFE_ROUTE`

These are candidate graphs. RequiredProgress quantities, objective narrative, extraction mechanism, map assets, coordinates, timings and final victory policy remain open content decisions.

## Official security sources

- Roblox client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Roblox security tactics: https://create.roblox.com/docs/scripting/security/security-tactics

## Status

No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete and not operational or monetized.
