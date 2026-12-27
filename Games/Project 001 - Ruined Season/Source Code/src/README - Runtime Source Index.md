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
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| LobbyService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PartyMatchmakingPolicy.lua | Pure solo/party eligibility, candidate-tier ordering and valid one-Threat-plus-Survivor composition; no queue or persistence side effects. |
| MapLoader.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapVoteService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationCatalog.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MultiplayerConfig.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| ObjectiveService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerDataService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].


## OD-067 runtime source addition — 27 December 2026

PartyMatchmakingPolicy.lua is the 23rd runtime-mapped server service module. It is a pure policy kernel only. No PartyService, durable queue repository, PartyMatchmakingService, MatchAdmissionService or MatchContinuationService runtime module is present. Source presence is not integration or runtime proof.


## OD-069 population-first policy update — 27 December 2026

PartyMatchmakingPolicy now ranks eligible public candidates by two fixed tiers: active matches with explicit safe backfill first, then Forming/Open/Preparing matches. Provider order is preserved within each tier. This remains a pure eligibility/selection kernel; solo ticket orchestration, global queue persistence, candidate discovery, atomic claims, admission and teleport are not implemented.


OD-069 composition helpers:
- CanAcceptSolo validates a solo Survivor candidate.
- BuildNewMatchComposition validates solo/party queue units and returns a valid 2–12 roster proposal with exactly one solo Threat and 1–11 Survivors. It preserves input order, keeps parties intact, rejects duplicate identities and returns no composition if either role is missing. It does not claim tickets, persist or launch matches.
