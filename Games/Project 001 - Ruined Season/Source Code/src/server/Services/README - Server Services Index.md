# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | Lobby capacity, privacy, settings and start validation |
| LobbyService.lua | In-memory lobby membership, invitations, readiness, five-map selection and revision-fenced whole-group queue locks |
| MapCatalog.lua | Canonical five-map V1 identity, pillar and threat-role catalog; does not imply runtime readiness |
| MapLoader.lua | Server-owned map template loading and cleanup |
| MapVoteService.lua | Server-authoritative votes over the five-map catalog and tie resolution |
| MatchArrivalService.lua | Admission against durable transfer records and reserved-server identity |
| MatchBackend.lua | Public transfer facade, reserved-server routing and reconciliation; delegates durable reads/writes to MatchRecordRepository |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy transfer records; same-LobbyId in-process FIFO |
| MatchCoordinator.lua | Start authorization, transfer orchestration and recovery |
| MatchRuntimeService.lua | Match start after roster admission and profile readiness; not currently wired into MatchPlaceBootstrap |
| MatchService.lua | Match phases, timers, outcomes and disconnect policy injection |
| MonetizationCatalog.lua | Empty catalog placeholders pending real approved product IDs |
| MonetizationService.lua | Developer-product receipt processing and gamepass checks |
| MatchmakingPolicy.lua | Deterministic whole-group roster packing and 30-second fill decision |
| MatchmakingQueueRepository.lua | Durable global queue ledger, worker fencing, two-phase group reservations and dispatch/unlock outboxes |
| CatalogPublicationValidator.lua | Rejects unpublished/invalid cosmetic catalog records before shop startup |
| CosmeticCatalog.lua | Versioned cosmetic catalog and public preview metadata |
| JunctionShopAreaService.lua | Authored/generated Outfitter & Exchange area and counter binding |
| PurchaseFingerprint.lua | Stable receipt fingerprint helper for idempotent purchase handling |
| ShopService.lua | Server-authoritative shop catalog, preview, ownership, equip and purchase adapter |
| MultiplayerConfig.lua | Centralized configuration and startup validation; separates 1–24 social and 2–12 match bounds |
| ObjectiveService.lua | Server-owned objective graph and progress state |
| PlayerDataService.lua | Persistent profile, session lock, reward and purchase mutation |
| PlayerProfileSessionService.lua | Player profile load/release lifecycle |
| RewardService.lua | Match reward orchestration using injected RewardPolicy |
| RoleHistoryStore.lua | Persistent per-user role history and idempotent selection |
| RoleService.lua | Fair threat assignment and role snapshots |
| WaitingRoomServer.lua | Strict client request adapter, rate limits and notifications |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.
