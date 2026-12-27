# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | Separate 1–24 social lobby and 2–12 match capacity, privacy, settings and start validation |
| LobbyService.lua | In-memory 1–24 social lobby lifecycle, membership, readiness, invites and map selection; no whole-lobby queue state |
| PartyService.lua | Independent 2–3-member Survivor parties, solo groups, invites, generation/revision, queue snapshots and per-group lock/unlock fencing |\n| MapCatalog.lua | Canonical five-map V1 identity, pillar and controller-role catalog; all entries RuntimeReady=false |\n| MapLoader.lua | Server-owned map template loading and cleanup using MapCatalog |
| MapVoteService.lua | Server-authoritative voting over the five-map catalog; tie/no-vote hardening remains open |
| MatchArrivalService.lua | Admission against durable transfer records and reserved-server identity |
| MatchBackend.lua | Public transfer facade, reserved-server routing and reconciliation; delegates durable reads/writes to MatchRecordRepository |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy transfer records; same-LobbyId in-process FIFO |
| MatchCoordinator.lua | Start authorization, transfer orchestration and recovery |
| MatchRuntimeService.lua | Match start after roster admission and profile readiness; not currently wired into MatchPlaceBootstrap |
| MatchService.lua | Match phases, timers, outcomes and disconnect policy injection |
| CatalogPublicationValidator.lua | Rejects unpublished/invalid cosmetic catalog records before shop startup |\n| CosmeticCatalog.lua | Versioned cosmetic catalog and public preview metadata |\n| JunctionShopAreaService.lua | Junction Outfitter & Exchange area and counter binding |\n| MonetizationCatalog.lua | Empty/disabled catalog pending approved real product IDs and grants |\n| PurchaseFingerprint.lua | Stable receipt idempotency fingerprint helper |
| MonetizationService.lua | Developer-product receipt processing and gamepass checks |
| MatchmakingPolicy.lua | Deterministic best-fit party/solo 2–12 packing, solo Controller eligibility and 30-second fill policy |\n| MatchmakingQueueRepository.lua | Durable global queue ledger with independent GroupId/LobbyId, party generation/revision, role eligibility, worker fencing, two-phase group reservations and dispatch/unlock outboxes |\n| MultiplayerConfig.lua | Centralized configuration; separate 1–24 social and 2–12 match bounds |
| ObjectiveService.lua | Server-owned objective graph/progress and five-map identity validation |
| PlayerDataService.lua | Persistent profile, session lock, reward and purchase mutation |\n| ShopService.lua | Server-authoritative storefront catalog, ownership/equip and purchase adapters |\n| MapGreyboxFactory.lua | Deterministic greybox geometry helpers; not final authored map content |
| PlayerProfileSessionService.lua | Player profile load/release lifecycle |
| RewardService.lua | Match reward orchestration using injected RewardPolicy |
| RoleHistoryStore.lua | Persistent per-user role history and idempotent selection |
| RoleService.lua | Fair threat assignment and MapCatalog-backed per-map Controller role resolution |
| WaitingRoomServer.lua | Strict client request adapter, rate limits and notifications; queue actions not yet wired |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.
