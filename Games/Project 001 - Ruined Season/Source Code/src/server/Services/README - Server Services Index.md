# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | Lobby capacity, privacy, settings and start validation |
| LobbyService.lua | In-memory lobby membership, invitations, readiness and state transitions |
| MapLoader.lua | Server-owned map template loading and cleanup |
| MapVoteService.lua | Server-authoritative map votes and tie resolution |
| MatchArrivalService.lua | Admission against durable transfer records and reserved-server identity |
| MatchBackend.lua | Public transfer facade, reserved-server routing and reconciliation; delegates durable reads/writes to MatchRecordRepository |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy transfer records; same-LobbyId in-process FIFO |
| MatchCoordinator.lua | Start authorization, transfer orchestration and recovery |
| MatchRuntimeService.lua | Match start after roster admission and profile readiness; not currently wired into MatchPlaceBootstrap |
| MatchService.lua | Match phases, timers, outcomes and disconnect policy injection; consumes frozen queue role assignments when supplied |
| MonetizationCatalog.lua | Empty catalog placeholders pending real approved product IDs |
| MonetizationService.lua | Developer-product receipt processing and gamepass checks |
| MultiplayerConfig.lua | Centralized configuration and startup validation |
| ObjectiveService.lua | Server-owned objective graph and progress state |
| PlayerDataService.lua | Persistent profile, session lock, reward and purchase mutation |
| PlayerProfileSessionService.lua | Player profile load/release lifecycle |
| RewardService.lua | Match reward orchestration using injected RewardPolicy |
| RoleHistoryStore.lua | Persistent per-user role history and idempotent selection |
| RoleService.lua | Fair threat assignment, frozen-role validation/application and role snapshots |
| WaitingRoomServer.lua | Strict client request adapter, rate limits and notifications |
| MatchArrivalService.lua | Trusted source validation, durable queue arrival admission and MatchService-compatible frozen-roster record adapter |
| MatchBackend.lua | Shared transfer facade; validates and dispatches frozen queue parties to reserved match servers |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.


## Durable matchmaking queue

| Module | Primary responsibility |
|---|---|
| MatchmakingQueueRepository.lua | DataStore-backed party tickets, worker fencing, immutable destinations, frozen-roster arrival ledger and per-party dispatch outbox |
| MatchmakingQueueAdmissionService.lua | Converts a locked social-lobby party into an idempotent map-scoped queue ticket and supports safe queued cancellation |
| MatchmakingQueueWorker.lua | Polling worker with fenced leases, role-fairness selection, atomic roster reservation, destination binding and dispatch wake-ups |
| MatchmakingQueueDispatchService.lua | Source-server subscriber; validates the exact party lock and delegates whole-party reserved-server transfer to MatchBackend |

The queue worker, lobby admission path, source-server dispatch subscriber, MatchBackend transfer adapter and MatchPlace frozen-roster admission/MatchService record adapter are wired in source. GitHub Luau contract/Rojo CI passes (23/23 deterministic cases); Roblox engine/multi-server verification and full MatchPlace gameplay composition remain outstanding. See [[Architecture/Ruined Season Durable Global Matchmaking Queue and Reservation Implementation Record]].