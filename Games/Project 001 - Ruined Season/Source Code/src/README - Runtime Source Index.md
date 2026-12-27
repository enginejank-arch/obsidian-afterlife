# Ruined Season Runtime Source Index

**Scope:** imported Project 001 runtime-mapped source.  
**Canonical source authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Status:** source files are committed in the vault; runtime behavior remains unverified.

## Runtime entry points
- src/server/WaitingRoomBootstrap.server.lua — Waiting Room service composition, shop area, queue identity and shutdown.
- src/match/MatchPlaceBootstrap.server.lua — MatchPlace transfer admission/profile/monetization bootstrap.
- src/server/Services/ — service modules indexed below.

## Rojo mappings
- default.project.json — Waiting Room/server source mapping.
- match.project.json — MatchPlace mapping.
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Client runtime modules\n- src/client/ShopController.client.lua — Outfitter & Exchange catalog, detail/preview and purchase prompt UI; server remains authoritative for ownership and grants.\n\n## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | Separate 1–24 social lobby and 2–12 match validation; five-map identity validation. |
| LobbyService.lua | Local social-lobby lifecycle, queue snapshots, revision-fenced whole-group lock/release. |
| MapCatalog.lua | Five V1 MapIds and threat/controller pairing; all currently RuntimeReady=false. |
| MapLoader.lua | Server-owned map template loading and cleanup; template presence still required. |
| MapVoteService.lua | Five-map catalog-backed vote validation; final policy/readiness still requires validation. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| CatalogPublicationValidator.lua | Shop catalog publication validation. |\n| CosmeticCatalog.lua | Versioned cosmetic catalog; live catalog remains empty/unapproved. |\n| JunctionShopAreaService.lua | Junction Outfitter & Exchange area/counter lifecycle. |\n| MonetizationCatalog.lua | Empty/disabled commerce catalog pending approved real IDs and grants. |\n| PurchaseFingerprint.lua | Receipt idempotency fingerprint helper. |\n| ShopService.lua | Server-authoritative storefront catalog, ownership, equip and purchase adapters. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchmakingPolicy.lua | Pure deterministic whole-group 2–12 roster packing and 30-second fill policy. |
| MatchmakingQueueRepository.lua | Durable global queue, two-phase reservation, dispatch and unlock outboxes; worker integration pending. |
| MultiplayerConfig.lua | 1–24 social capacity, 2–12 match bounds, one Controller and 30-second fill. |
| ObjectiveService.lua | Objective graph validation and five-map identity checks; trusted interaction adapter missing. |
| PlayerDataService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | Fair threat assignment and map-specific controller-role resolution. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].


## OD-065/066 source tranche
The global queue repository and policy are present in the vault source snapshot. The source-local lock methods exist, but no MessagingService polling/dispatch worker or composite transfer facade is wired. See [[Games/Project 001 - Ruined Season/Source Code/Matchmaking Implementation Status]] and [source PR #8](https://github.com/enginejank-arch/Afterlife/pull/8).


## Shop and matchmaking synchronization
The LobbyPlace default project mapping now includes `ShopController.client.lua`. ShopService, CosmeticCatalog, CatalogPublicationValidator, JunctionShopAreaService, PurchaseFingerprint, MonetizationService and PlayerDataService are synchronized from the shop-area integration branch. OD-065 matchmaking source is also present; its worker and composite transfer remain incomplete. See [[Games/Project 001 - Ruined Season/Source Code/Matchmaking Implementation Status]].
