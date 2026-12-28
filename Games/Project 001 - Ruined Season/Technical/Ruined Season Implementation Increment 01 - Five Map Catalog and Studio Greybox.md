# Ruined Season — Implementation Increment 01: Five-Map Registry and Studio Greybox Foundation

**Date:** 27 December 2026  
**Canonical source:** `Games/Project 001 - Ruined Season/Source Code/src/`  
**Branch:** `feature/ruined-season-gameplay-foundation-rebased-20261227`  
**Status:** Source implementation committed to an isolated branch; review and runtime verification pending.

## Scope implemented

1. Added `MapCatalog.lua` as the shared registry for HollowForest/Warden, RookeryFairgrounds/Bellman, AshglassFoundry/Breaker, ForgottenValley/Tempest and CinderlineRidge/Wildfire.
2. Added `MapManifestCatalog.lua` as a deliberately limited projection input for Studio greybox generation. It preserves the five authored objective DAGs and stable marker IDs but does not claim to compile the YAML manifests.
3. Routed LobbyPolicy, LobbyService, MapVoteService, RoleService, MatchService, ObjectiveService and MatchBackend through the shared map registry. LobbyService and MatchBackend enforce the production selection gate.
4. Replaced two-map vote tallies with catalog-driven tallies and deterministic sorted tie candidates.
5. Added VoteId generation and expected-VoteId checking to MapVoteService. WaitingRoomServer passes the captured VoteId to its delayed finalizer, preventing an old timer from finalizing a newer vote for the same lobby.
6. Reworked MapLoader to validate embodied monster spawn markers separately from environmental controller anchors. It returns ControllerMode, ThreatRole, ThreatSpawn and ControllerAnchor in MapContext.
7. Restricted non-runtime-ready greybox loading and voting to Roblox Studio. Generated templates are tagged `GreyboxOnly`; MapLoader independently rejects greybox and unapproved templates in production. Production map selection returns no runtime-ready map until a map receives an explicit readiness grant.
8. Updated MatchPlaceBootstrap to generate missing greybox templates in Studio only.
9. Extended MapLoader's MapContext with validated protected volumes, extraction markers and environmental hazard-region references; it cross-checks controller marker IDs between the two registries.
10. Added server-authored objective interaction markers and a Studio-only ObjectiveInteractionService. MatchService binds/unbinds it with the match/map lifecycle; prompts are phase/objective-state aware and validate player identity, Survivor role, living character, range, line of sight, marker ownership and server-generated interaction nonce.

## Important readiness boundary

All five map catalog entries remain `RuntimeReady = false` and each projection manifest is `DesignOnly`. Production readiness requires an `Approved` manifest plus all nine version pins (MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and MatchConfigVersion), the map readiness flag and an approved production template. MapLoader carries those pins into MapContext. The authored YAML manifests retain unresolved version identifiers, progress/balance values, item quantities, resource yields, shelter footprints, hazard tuning, assets and rights approvals. The greybox projection uses placeholder interaction progress solely to build a Studio geometry and objective graph scaffold. It is not a production manifest compiler and must not be enabled in a production server.

## Source integration defects found and corrected

- MapGreyboxFactory referenced MapCatalog and MapManifestCatalog APIs that were absent from canonical source; the required modules, `TemplateName`, `GetIds` and deterministic five-map metadata are now present.
- The initial greybox projection used an objective type not accepted by ObjectiveService. The runtime type registry now accepts `ExtractionReady` as readiness only, and the projection does not set the team-wide FinalEscapeComplete flag.
- Multiple services contained two-map allowlists or fixed two-map vote counts; these now use MapCatalog.
- Delayed map-vote callbacks lacked an immutable vote identity; VoteId now fences stale finalizers.
- MapLoader previously required a physical ThreatSpawn for every map and did not expose environmental hazard/extraction/protection marker context; it now validates controller-mode-specific markers and returns the server-owned context.

## Static inspection performed

- Confirmed all five map IDs and their intended threat/controller pairings in the canonical registry.
- Checked the runtime source for direct sibling `script.Parent` imports and stale two-map allowlists; the inspected imports resolve to tracked modules and no hard-coded two-map gate remains. Current main additionally contains MatchmakingQueueService and one test script; the test project had 11 nonexistent mappings, which this branch removes.
- Rechecked map vote generation, map tally construction, map loader controller-mode branching and the map readiness gate after implementation.
- No Luau parser was available in the execution environment.
- Current main contains `test.project.json` and one `MatchmakingQueueServiceTest.server.lua`; the 11 nonexistent test mappings were removed. No test runner was available or executed.
- No Roblox Studio session, live DataStore/TeleportService test, multiplayer run, publish, deployment or playtest occurred.

## Remaining P0/P1 blockers

- MatchPlaceBootstrap still does not compose MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService and RewardService into a complete admission-to-gameplay graph.
- MatchmakingQueueService exists on main but is not wired into WaitingRoomBootstrap and depends on missing QueueRepository, PartyService, MatchmakingAllocator, MatchmakingPolicy and composite MatchBackend/MatchCoordinator/MatchRecordRepository APIs.
- RewardPolicy and DisconnectPolicy are not available as approved runtime implementations.
- Durable immutable match results, reward plans, grant delivery and return transfer are not integrated.
- Profile lease token/generation fencing and per-user serialized mutation remain incomplete.
- The Studio-only greybox prompt adapter is not the approved production trusted interaction system and does not enforce item requirements. Inventory/resource/crafting/shelter runtime, threat ability service, per-player escape coordinator and production client runtime remain absent.
- The five map manifests are design-only; map geometry is greybox, not approved final content.
- ExtractionReady marks team objective readiness only. It does not commit an individual player's escape or a Survivor victory.
- LobbyPlaceId and MatchPlaceId remain zero sentinels until actual published Roblox place IDs are supplied.

## Release disposition

This increment improves source consistency and provides a Studio-only map foundation. It does not establish that Ruined Season is playable end-to-end, production-ready, monetized, published or launch-ready.