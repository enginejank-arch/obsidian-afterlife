# Ruined Season Runtime Source Index

**Scope:** imported Project 001 runtime-mapped source.  
**Canonical source authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Status:** source files are committed in the vault; runtime behavior remains unverified.

## Runtime entry points
- src/server/WaitingRoomBootstrap.server.lua — Waiting Room service composition and shutdown.
- src/match/MatchPlaceBootstrap.server.lua — MatchPlace transfer admission/profile/monetization bootstrap.
- src/server/Services/ — service modules indexed below.

## Rojo mappings
- default.project.json — Waiting Room/server source mapping.
- match.project.json — MatchPlace mapping.
- test.project.json — test mapping; currently includes the one existing MatchmakingQueueServiceTest script.
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| LobbyService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapCatalog.lua | Canonical five-map identity, controller mode and production-readiness registry. |
| MapManifestCatalog.lua | Minimal Studio greybox projection inputs; not a production manifest compiler. |
| MapGreyboxFactory.lua | Generates five server-authored Studio greybox templates; not final art or runtime-ready content. |
| MapLoader.lua | Catalog-driven map loading with embodied-hunter and environmental-controller marker validation; greybox gated to Studio. |
| MapVoteService.lua | Catalog-driven map voting, dynamic tallies and VoteId-fenced finalization. |
| MatchmakingQueueService.lua | Partial worker/lock/dispatch orchestration; blocked on missing QueueRepository, PartyService, MatchmakingAllocator, MatchmakingPolicy, composite backend/coordinator/repository APIs and bootstrap wiring. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationCatalog.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MultiplayerConfig.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| ObjectiveService.lua | Server-owned objective DAG, progress and readiness state; ExtractionReady is distinct from individual escape. |
| ObjectiveInteractionService.lua | Studio-only ProximityPrompt adapter with server role, phase, range, line-of-sight and nonce validation. Not production-ready. |
| PlayerDataService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].
