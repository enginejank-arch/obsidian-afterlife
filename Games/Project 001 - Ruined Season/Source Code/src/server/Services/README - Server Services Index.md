# Ruined Season Server Services Index

**Source folder:** Project 001 / Source Code / src/server/Services  
**Status:** static source inventory only.

| Module | Primary responsibility |
|---|---|
| LobbyPolicy.lua | 1–24 social lobby capacity, solo queue eligibility and separate 2–12 match admission (permanent 12-player maximum; exactly 1 Threat + 1–11 Survivors) |
| LobbyService.lua | In-memory lobby membership, invitations, readiness, explicit queue state and revision-fenced local group reservation |
| MapLoader.lua | Server-owned map template loading and cleanup |
| MapVoteService.lua | Server-authoritative map votes and tie resolution |
| MatchArrivalService.lua | V1/V2 admission against durable transfer records and reserved-server identity |
| MatchBackend.lua | Public V1/V2 transfer facade, per-group composite dispatch, reserved-server routing and reconciliation; delegates durable reads/writes to MatchRecordRepository |
| MatchRecordRepository.lua | Private sole DataStore writer for legacy L_ and V2 M_ records; per-key in-process FIFO |
| MatchCoordinator.lua | V1/V2 start authorization, composite source-lobby lifecycle and transfer reconciliation |
| MatchmakingAllocator.lua | Pure group-aware roster planning; no reservation, transfer, or role ownership |
| CompositeMatchTransfer.lua | Pure V2 composite transfer schema validation and monotonic state transitions; not yet wired |
| MatchRuntimeService.lua | Match start after roster admission and profile readiness; not currently wired into MatchPlaceBootstrap |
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
| WaitingRoomServer.lua | Strict client request adapter, queue/unqueue actions, rate limits and notifications |

## Ownership warning
The table is a navigation aid, not an approval map. See [[API Contracts/README - API Contracts]], [[Architecture/README - Architecture]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for contracts, gaps and current design status.
