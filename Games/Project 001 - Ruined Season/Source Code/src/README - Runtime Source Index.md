# Ruined Season Runtime Source Index

**Scope:** imported Project 001 runtime-mapped source.  
**Canonical source authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Status:** source files are committed in the vault; runtime behavior remains unverified.

## Runtime entry points
- src/server/WaitingRoomBootstrap.server.lua — Waiting Room, Outfitter & Exchange and source identity composition.
- src/match/MatchPlaceBootstrap.server.lua — MatchPlace transfer admission/profile/monetization bootstrap.
- src/server/Services/ — service modules indexed below.

## Rojo mappings
- default.project.json — Waiting Room/server source mapping.
- match.project.json — MatchPlace mapping.
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Client runtime modules\n- src/client/ShopController.client.lua — Outfitter & Exchange catalog, detail/preview and purchase prompt UI; server owns grants and ownership.\n\n## Party and social group runtime\n- src/server/Services/PartyService.lua — 2–3-member Survivor-only parties, independent solo groups, party invites, group snapshots and lock/unlock fencing.\n\n## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | 1–24 social and 2–12 match bounds; five-map identity validation. |
| LobbyService.lua | 1–24 social lobby membership/readiness/invites/map selection; no whole-lobby queue or match start. |
| MapCatalog.lua | Five V1 MapIds and controller pairing; all RuntimeReady=false. |\n| MapLoader.lua | Server-owned map template loading; authored templates still required. |
| MapVoteService.lua | Five-map catalog-backed vote validation; tie/no-vote hardening remains open. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| CatalogPublicationValidator.lua | Shop catalog publication validation. |\n| CosmeticCatalog.lua | Versioned cosmetic catalog; no live catalog approval. |\n| JunctionShopAreaService.lua | Junction Outfitter & Exchange area/counter lifecycle. |\n| MonetizationCatalog.lua | Empty/disabled commerce catalog pending approved IDs/grants. |\n| PurchaseFingerprint.lua | Receipt idempotency fingerprint helper. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PartyService.lua | Party/solo group snapshots, group generation/revision, lock/unlock; queue admission blocked until maps are runtime-ready. |\n| MatchmakingPolicy.lua | Best-fit party/solo 2–12 packing, solo-only Controller candidate, 30-second fill. |\n| MatchmakingQueueRepository.lua | Durable global queue with party metadata and two-phase reservation/outbox; worker integration pending. |\n| MultiplayerConfig.lua | 1–24 social, 2–12 match, 12-player target and 30-second fill. |
| ObjectiveService.lua | Objective graph/progress and five-map identity checks; trusted interaction adapter remains missing. |
| PlayerDataService.lua | Profile, session, reward and purchase mutation. |\n| ShopService.lua | Server-authoritative storefront catalog, ownership, equip and purchase adapters. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | Fair threat assignment and map-specific Controller role resolution. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].


## Current shop and matchmaking source
The LobbyPlace project mapping includes the production `ShopController.client.lua`; ShopService and JunctionShopAreaService are composed by WaitingRoomBootstrap. The OD-065 queue modules are present but not composed into a worker. The whole-lobby queue snapshot still needs party subgroup support. See [[Games/Project 001 - Ruined Season/Source Code/Matchmaking Implementation Status]].
