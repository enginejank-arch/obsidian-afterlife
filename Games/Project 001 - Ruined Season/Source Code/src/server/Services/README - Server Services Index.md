# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | Lobby capacity, privacy, settings and start validation |
| LobbyService.lua | In-memory lobby membership, invitations, readiness and state transitions; queue-party start validation |
| MapLoader.lua | Server-owned map template loading and cleanup |
| MapVoteService.lua | Server-authoritative map votes and tie resolution |
| MatchArrivalService.lua | Admission against durable queue reservations and reserved-server identity; MatchService-compatible frozen-roster record adapter |
| MatchBackend.lua | Public transfer facade, reserved-server routing and reconciliation; dispatches exact frozen queue parties |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy transfer records; same-LobbyId in-process FIFO |
| MatchCoordinator.lua | Start authorization, transfer orchestration and recovery |
| MatchRuntimeService.lua | Match start after roster admission and profile readiness; not currently wired into MatchPlaceBootstrap |
| MatchService.lua | Match phases, timers, outcomes and disconnect policy injection; applies frozen queue roles without reselection |
| MonetizationCatalog.lua | Empty catalog placeholders pending real approved product IDs |
| MonetizationService.lua | Developer-product receipt processing and gamepass checks |
| MultiplayerConfig.lua | Centralized configuration and startup validation |
| ObjectiveService.lua | Server-owned objective graph and progress state |
| MatchmakingPolicy.lua | Whole-party queue packing, stable join order and 2–12 player roster rules |
| MatchmakingQueueRepository.lua | Durable party tickets, fenced leases, immutable reservations, dispatch outbox, arrival ledger and result-commit completion |
| MatchmakingQueueWorker.lua | Global queue polling, roster freezing, role assignment, destination reservation and dispatch publication |
| MatchmakingQueueAdmissionService.lua | Host start/cancel and lobby-to-queue admission adapter |
| MatchmakingQueueDispatchService.lua | Source-server dispatch subscriber and whole-party transfer orchestration |
| EscapeCoordinator.lua | Server-validated per-Survivor extraction and all-survivor victory aggregation; not yet wired into MatchPlace bootstrap |
| PlayerDataService.lua | Persistent profile, session lock, reward and purchase mutation |
| PlayerProfileSessionService.lua | Player profile load/release lifecycle |
| RewardService.lua | Match reward orchestration using injected RewardPolicy |
| RoleHistoryStore.lua | Persistent per-user role history and idempotent selection |
| RoleService.lua | Fair threat assignment, frozen-role validation/application and role snapshots |
| WaitingRoomServer.lua | Strict client request adapter, rate limits and notifications |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.
