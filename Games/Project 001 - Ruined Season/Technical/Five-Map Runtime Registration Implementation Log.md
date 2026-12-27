# Five-Map Runtime Registration — Implementation Log

**Date:** 2026-12-27  
**Project:** Ruined Season  
**Status:** Partial source implementation committed to a feature branch; not runtime-verified.

## Owner-approved V1 scope

The five dedicated pairings remain unchanged:

| Map ID | Map | Threat |
|---|---|---|
| `HollowForest` | Hollow Forest | Warden |
| `ForgottenValley` | Forgotten Valley | Tempest |
| `RookeryFairgrounds` | Rookery Fairgrounds | Bellman |
| `AshglassFoundry` | Ashglass Foundry | Breaker |
| `CinderlineRidge` | Cinderline Ridge | Wildfire |

The three Monster pairings and two Disaster pairings remain mechanically distinct. Expansion threats are excluded.

## Source changes

Repository: `enginejank-arch/Afterlife`  
Branch: `implementation/five-map-runtime-registration`

The following source registries were expanded from two map IDs to all five:

- `src/server/Services/MapLoader.lua` — accepts all five map IDs.
- `src/server/Services/MatchService.lua` — accepts all five map IDs during match-record validation.
- `src/server/Services/ObjectiveService.lua` — permits objective initialization for all five map IDs.
- `src/server/Services/RoleService.lua` — maps each map to its dedicated threat identity: Warden, Tempest, Bellman, Breaker, Wildfire.

Commits on the feature branch:
- MapLoader: `1b3068f974915218259c31840f61b13072e437f5`
- MatchService: `453bb89bbc3091f7e3bde34179b0cf251bf32de6`
- ObjectiveService: `529cf376043f6c44d78032ffc6579619041cec3b`
- RoleService: `3165a87a10680004b1ebe388643ed9250c8f8bff`

## What this does not establish

This is registry and routing groundwork only. It does not make the maps playable and does not establish that their templates exist.

Still required:
1. MatchPlace composition of MatchService, MatchRuntimeService, MapLoader, ObjectiveService, RoleService, RewardService and their approved policy/dependency adapters.
2. Five authored server-owned map templates with the complete hierarchy expected by MapLoader.
3. Trusted objective/world interaction adapters and map-specific objective definitions.
4. Threat ability orchestration and server-authoritative character effects.
5. Disaster simulation for weather, water, fire, smoke, power and route state, with bounded warnings, counterplay and cleanup.
6. Survivor condition/participant state and individual extraction/outcome integration.
7. Verification in the target Roblox runtime and full match lifecycle checks.

## Critical constraints

- Do not fabricate missing policy decisions, numerical balance values, PlaceIds, map geometry or asset approvals.
- Every map must support exactly one Survivor against one human-controlled threat controller as the minimum playable configuration.
- Monster and Disaster remain separate gameplay pillars.
- Static source edits are not tests. No Studio execution, playtest, publish or deployment occurred during this wave.
- Preserve the source branch until dependency and runtime verification are complete; do not merge on the basis of registration changes alone.
