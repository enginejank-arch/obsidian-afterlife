# MatchPlace Bootstrap Composition and Shutdown Contract Design

Date: 2026-12-26
Wave: 30
Status: Architecture/design only; no source implementation authorized
Game source: `enginejank-arch/Afterlife` — `main`
Vault branch: `research/phase-1-foundation`
Related: [[V1 Runtime Composition and Release Dependency Design]], [[MatchService Lifecycle, Settlement, and Runtime Ownership Review]], [[MatchService - API Contract..]]

---

## 1. Purpose

Wave 28 identified the missing MatchPlace runtime composition. Wave 29 reconciled MatchService and its collaborators. Wave 30 turns those findings into a constructor-accurate composition and shutdown contract for MatchPlaceBootstrap.

The goal is not to add every service to a bootstrap immediately. The goal is to ensure every required constructor, owner, startup dependency, event subscription, failure path, and teardown dependency is known before an implementation change is authorized.

## 2. Current bootstrap boundary

Current MatchPlaceBootstrap constructs:
- MatchBackend
- PlayerDataService
- MatchArrivalService
- PlayerProfileSessionService in Match mode
- MonetizationService

It starts profile sessions, starts monetization receipt processing, then starts MatchArrivalService. It binds one cleanup function to BindToClose and uses that same function for startup rollback.

It does not currently construct:
- RoleHistoryStore
- RoleService
- MapLoader
- ObjectiveService
- RewardService
- MatchService
- MatchRuntimeService

No MatchPlace gameplay lifecycle is therefore started by this bootstrap.

## 3. Constructor inventory — source-backed

| Service | Required constructor inputs from current source | Upstream dependencies |
|---|---|---|
| MatchBackend | TeleportService, Players, HttpService, DataStoreService, Config, Clock | Roblox services/config |
| PlayerDataService | Players, DataStoreService, Clock | Roblox services |
| MatchArrivalService | Players, Backend, PrivateServerId, PlaceId, ExpectedPlaceId, ExpectedSourcePlaceId, ExpectedGameId, retry settings | MatchBackend |
| PlayerProfileSessionService | Players, PlayerDataService, Mode="Match", MatchArrivalService | PlayerData + arrival |
| MonetizationService | MarketplaceService, Players, PlayerDataService, ProfileSessionService, ProductCatalog, GamePassCatalog | Profile/data/catalog |
| RoleHistoryStore | DataStoreService, Clock | DataStore |
| RoleService | Players, Config, HistoryStore, Clock | RoleHistoryStore |
| MapLoader | ServerStorage, Workspace, optional TemplateFolderName | Roblox storage/world |
| ObjectiveService | Players, MapLoader, RoleService, Clock | MapLoader + RoleService |
| RewardService | PlayerDataService, RewardPolicy | PlayerData + policy |
| MatchService | Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, DisconnectPolicy, Clock | All match domain services |
| MatchRuntimeService | Players, MatchArrivalService, ProfileSessionService, MatchService, optional Logger | Admission/profile/match |

The final two dependencies are not presently satisfiable from tracked production modules:
- RewardPolicy is injected but no approved policy module exists.
- DisconnectPolicy is injected as a function but no approved policy implementation/module exists.

Do not invent reward amounts, progression, disconnect winners, or rejoin semantics merely to make constructors succeed.

## 4. Proposed dependency construction order

The following is a dependency order, not an implementation instruction:

1. Validate MultiplayerConfig and reserved MatchPlace identity.
2. Acquire the MatchPlace runtime lock.
3. Construct MatchBackend.
4. Construct PlayerDataService.
5. Construct MatchArrivalService.
6. Construct PlayerProfileSessionService.
7. Construct MonetizationService.
8. Construct RoleHistoryStore.
9. Construct RoleService.
10. Construct MapLoader.
11. Construct ObjectiveService.
12. Construct RewardService only after RewardPolicy is approved and authored.
13. Construct MatchService only after RewardService and DisconnectPolicy are available.
14. Construct MatchRuntimeService after MatchArrivalService, PlayerProfileSessionService, and MatchService exist.

Construction should be transactional: if any required dependency cannot be created, startup must fail closed and rollback only the resources that were successfully acquired.

## 5. Startup ordering and event-subscription race prevention

Current event ownership creates a strict startup dependency:

- PlayerProfileSessionService:Start subscribes to MatchArrivalService.PlayerAdmitted.
- MatchRuntimeService:Start subscribes to MatchArrivalService.RosterCompleted and PlayerProfileSessionService.ProfileLoaded.
- MatchArrivalService:Start begins player admission and can synchronously emit RosterCompleted/PlayerAdmitted within its admission flow.

Therefore the proposed start order is:

1. PlayerProfileSessionService:Start.
2. MonetizationService:Start.
3. MatchRuntimeService:Start.
4. MatchArrivalService:Start last.

This order ensures both profile and match-runtime listeners exist before admission begins. Starting MatchArrivalService first risks missing one-shot BindableEvent notifications for players already present when the listener is attached.

The runtime must tolerate RosterCompleted arriving before every profile finishes loading: it should retain the immutable match record and retry startup when ProfileLoaded events arrive. The existing MatchRuntimeService does this through its _tryStart path, but its in-flight worker still needs generation fencing (MATCH-012).

## 6. Proposed reverse-order teardown ownership

Dependency-safe teardown should reverse the composition graph:

1. MatchRuntimeService — stop startup orchestration and disconnect event listeners.
2. MatchService — stop phase timers and invalidate match operations; report unresolved settlement.
3. ObjectiveService — disconnect/destroy objective event resources and clear match projections.
4. RoleService — clear local role assignment projections.
5. RoleHistoryStore — close local store ownership after role-service work has stopped.
6. MapLoader — release loaded map instances after MatchService/ObjectiveService no longer reference them.
7. RewardService — stop new settlement work only after MatchService has handed off durable pending settlement.
8. MonetizationService — relinquish ProcessReceipt only if its callback is still the owned callback.
9. PlayerProfileSessionService — disconnect admission listeners and release profile sessions.
10. MatchArrivalService — disconnect PlayerAdded and destroy PlayerAdmitted/RosterCompleted events.
11. PlayerDataService — final profile persistence/session release owner.
12. MatchBackend — release local transfer coordinator resources without falsifying durable transfer state.
13. Runtime lock — release only after cleanup outcomes are recorded.

Some services are independent siblings; exact relative order can be refined, but no dependency may be destroyed while an upstream consumer can still call it.

Important: settlement work may still be in flight when shutdown begins. A simple reverse Destroy order does not solve MATCH-009/MATCH-016. The bootstrap needs a global deadline and a durable settlement handoff contract before claiming shutdown safety.

## 7. Required bootstrap contract

The future composition root should provide:

- One idempotent startup operation.
- One explicit owned-resource registry.
- One shared shutdown deadline.
- A distinct stop-new-work phase before resource destruction.
- Per-service cleanup outcomes: attempted, succeeded, retryable failure, unresolved/pending.
- Startup rollback using the same ownership registry.
- No swallowed pcall errors; record service identity and sanitized error category.
- No release of runtime lock while owned cleanup outcomes remain unreported.
- Durable transfer and reward records remain authoritative even when local services are destroyed.
- No claim of successful shutdown when a service cleanup is merely attempted.

The runtime lock protects duplicate local composition; it is not a distributed lock or proof that durable work has completed.

## 8. Blocking prerequisites

| Blocker | Evidence | Required resolution |
|---|---|---|
| PlaceIds | MultiplayerConfig uses zero sentinels and Validate rejects them | Owner supplies published distinct LobbyPlaceId/MatchPlaceId |
| RewardPolicy | RewardService requires CalculateMatchReward; no approved policy module | Approve outcome/role/contribution formula, caps, versioning, and grant schema |
| DisconnectPolicy | MatchService requires an injected function; no approved implementation | Approve per-role/per-phase disconnect, rejoin, draw, and invalid-match behavior |
| Map assets | MapLoader requires ServerStorage.AfterlifeMaps templates | Author both versioned maps and complete manifests |
| Objective adapters | ObjectiveService exposes progress APIs but trusted world adapters are not integrated | Design server-owned prompt/interaction adapters and phase authorization |
| Gameplay domains | Shared Survivor and map-specific Threat systems remain design-only | Approve service APIs, state ownership, abilities, and balance |
| Settlement recovery | MatchService retry state is in memory | Durable immutable outcome and per-user settlement recovery |
| Startup fencing | MatchRuntimeService worker can outlive Destroy | Runtime generation/operation token and post-yield checks |
| Shutdown observability | Bootstrap cleanup suppresses pcall errors | Structured per-service outcome reporting and shared budget |

## 9. Proposed dependency graph

```mermaid
flowchart TD
  B[MatchPlaceBootstrap] --> CFG[Config + Runtime Lock]
  CFG --> MB[MatchBackend]
  CFG --> PD[PlayerDataService]
  MB --> ARR[MatchArrivalService]
  ARR --> PS[ProfileSessionService]
  PD --> PS
  PD --> MON[MonetizationService]
  PS --> MON
  RH[RoleHistoryStore] --> ROLE[RoleService]
  MAP[MapLoader] --> OBJ[ObjectiveService]
  ROLE --> OBJ
  ROLE --> MATCH[MatchService]
  MAP --> MATCH
  OBJ --> MATCH
  REWARD[RewardService] --> MATCH
  PD --> REWARD
  POLICY[Approved RewardPolicy] --> REWARD
  DISC[Approved DisconnectPolicy] --> MATCH
  ARR --> RT[MatchRuntimeService]
  PS --> RT
  MATCH --> RT
```

## 10. Future implementation sequence — not authorized

1. Approve RewardPolicy and DisconnectPolicy contracts.
2. Complete MatchService and MatchRuntimeService generation fencing.
3. Complete durable outcome/settlement and cleanup outcome contracts.
4. Finalize map manifest and required assets.
5. Define trusted objective interaction adapters and phase matrix.
6. Create the MatchPlace composition contract with exact dependency ownership.
7. Only after owner authorization, update MatchPlaceBootstrap source.
8. Keep source-authored, integrated, platform-configured, operationally observed, and verified statuses separate.

## 11. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or human playtesting occurred. This document is a constructor/ownership design only. V1 remains incomplete, not integrated, operationally unverified, and not monetized.
