# Ruined Season — Implementation Increment 01: Five-Map Registry and Studio Greybox Foundation

**Date:** 27 December 2026  
**Canonical source:** `Games/Project 001 - Ruined Season/Source Code/src/`  
**Branch:** `feature/ruined-season-gameplay-foundation-20261227`  
**Status:** Source implementation committed to an isolated branch; review and runtime verification pending.

## Scope implemented

1. Added `MapCatalog.lua` as the shared registry for HollowForest/Warden, RookeryFairgrounds/Bellman, AshglassFoundry/Breaker, ForgottenValley/Tempest and CinderlineRidge/Wildfire.
2. Added `MapManifestCatalog.lua` as a deliberately limited projection input for Studio greybox generation. It preserves the five authored objective DAGs and stable marker IDs but does not claim to compile the YAML manifests.
3. Routed LobbyPolicy, LobbyService, MapVoteService, RoleService, MatchService, ObjectiveService and MatchBackend through the shared map registry.
4. Replaced two-map vote tallies with catalog-driven tallies and deterministic sorted tie candidates.
5. Added VoteId generation and expected-VoteId checking to MapVoteService. WaitingRoomServer passes the captured VoteId to its delayed finalizer, preventing an old timer from finalizing a newer vote for the same lobby.
6. Reworked MapLoader to validate embodied monster spawn markers separately from environmental controller anchors. It returns ControllerMode, ThreatRole, ThreatSpawn and ControllerAnchor in MapContext.
7. Restricted non-runtime-ready greybox loading and voting to Roblox Studio. Production map selection returns no runtime-ready map until a map receives an explicit readiness grant.
8. Updated MatchPlaceBootstrap to generate missing greybox templates in Studio only.

## Important readiness boundary

All five map catalog entries remain `RuntimeReady = false`. The authored YAML manifests retain unresolved version identifiers, progress/balance values, item quantities, resource yields, shelter footprints, hazard tuning, assets and rights approvals. The greybox projection uses placeholder interaction progress solely to build a Studio geometry and objective graph scaffold. It is not a production manifest compiler and must not be enabled in a production server.

## Static inspection performed

- Confirmed all five map IDs and their intended threat/controller pairings in the canonical registry.
- Checked the 24 runtime Lua/Luau files under the current Project 001 `src/` tree for direct sibling `script.Parent` module imports; the inspected imports resolve to tracked modules.
- Rechecked map vote generation, map tally construction, map loader controller-mode branching and the map readiness gate after implementation.
- No Luau parser was available in the execution environment.
- No automated test suite was added or run, consistent with the current project development directive.
- No Roblox Studio session, live DataStore/TeleportService test, multiplayer run, publish, deployment or playtest occurred.

## Remaining P0/P1 blockers

- MatchPlaceBootstrap still does not compose MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService and RewardService into a complete admission-to-gameplay graph.
- RewardPolicy and DisconnectPolicy are not available as approved runtime implementations.
- Durable immutable match results, reward plans, grant delivery and return transfer are not integrated.
- Profile lease token/generation fencing and per-user serialized mutation remain incomplete.
- No trusted world interaction adapter, inventory/resource/crafting/shelter runtime, threat ability service, per-player escape coordinator or production client runtime is integrated.
- The five map manifests are design-only; map geometry is greybox, not approved final content.
- LobbyPlaceId and MatchPlaceId remain zero sentinels until actual published Roblox place IDs are supplied.

## Release disposition

This increment improves source consistency and provides a Studio-only map foundation. It does not establish that Ruined Season is playable end-to-end, production-ready, monetized, published or launch-ready.