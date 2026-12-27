# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | Lobby capacity, privacy, settings and start validation |
| LobbyService.lua | In-memory lobby membership, invitations, readiness and state transitions |
| MatchmakingPolicy.lua | Pure deterministic 2–12 player roster packing; preserves whole parties and applies the 30-second fill rule |
| MapLoader.lua | Server-owned map template loading and cleanup |
| MapVoteService.lua | Server-authoritative map votes and tie resolution |
| MatchArrivalService.lua | Admission against durable transfer records and reserved-server identity |
| MatchBackend.lua | Public transfer facade, reserved-server routing and reconciliation; delegates durable reads/writes to MatchRecordRepository |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy transfer records; same-LobbyId in-process FIFO |
| MatchCoordinator.lua | Start authorization, transfer orchestration and recovery |
| MatchRuntimeService.lua | Match start after roster admission/profile readiness; now records and blocks pre-start roster loss, but remains unwired into MatchPlaceBootstrap |
| MatchService.lua | Match phases, timers, outcomes and disconnect policy injection |
| MonetizationCatalog.lua | Empty catalog placeholders pending real approved product IDs |
| MonetizationService.lua | Developer-product receipt processing and gamepass checks |
| MultiplayerConfig.lua | Centralized configuration and startup validation |
| ObjectiveService.lua | Server-owned objective graph and progress state |
| PlayerDataService.lua | Persistent profile, session lock, reward and purchase mutation |
| PlayerProfileSessionService.lua | Player profile load/release lifecycle |
| RewardService.lua | Match reward orchestration using injected RewardPolicy |
| RoleHistoryStore.lua | Persistent per-user role history and idempotent selection |
| RoleService.lua | Fair threat assignment and role snapshots |
| WaitingRoomServer.lua | Strict client request adapter, rate limits and notifications |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.


## Durable matchmaking queue implementation

| Module | Primary responsibility |
|---|---|
| MatchmakingQueueRepository.lua | DataStore-backed party tickets, worker lease fencing, frozen match reservations, per-source-server dispatch outbox, acknowledgement and guarded rollback |

The repository is not yet wired into a queue worker or transfer subscriber. See [[Architecture/Ruined Season Durable Global Matchmaking Queue and Reservation Implementation Record]] for the implementation boundary and remaining integration work.