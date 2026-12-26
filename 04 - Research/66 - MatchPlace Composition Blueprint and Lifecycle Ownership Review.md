# AFTERLIFE MatchPlace Composition Blueprint and Lifecycle Ownership Review

Date: 2026-12-26
Wave: 49
Status: GitHub-only static source/API reconciliation
Scope: Exact MatchPlace constructor graph, event subscription order, readiness barriers, lifecycle ownership, compensation, teardown.

## 1. Source revisions reviewed

- MatchPlaceBootstrap.server.lua — 8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15
- MatchArrivalService.lua — d1b75d94b0f9542351466e307cba886d647515c4
- PlayerProfileSessionService.lua — 23253db096c548faabc447a7f26d6404f0d908e6
- MatchRuntimeService.lua — f5f758f3478aa0b71145fe420d28b94d79080246
- MatchService.lua — 81c9bb8f67cd159eed530d6d357f818d2c0f76f6
- MapLoader.lua — 2fa886737fa2f2d3658de8d5389171ae3b9bcc10
- ObjectiveService.lua — 6cf58331294e03b98fd484dea1b0fa542c2a438e
- RoleService.lua — 4066f18cebda284f7454a3d0e035ac3d2450052f
- RoleHistoryStore.lua — 7115464b6ed993e3a9017a5c3a8e4db6b6771857
- RewardService.lua — e0ff47e3291d6496f44963cdd706b6e1a11c5de7

## 2. Executive summary

The current MatchRuntimeService already provides an important barrier: it waits for a completed durable roster and loaded profiles before calling MatchService.InitializeMatch and StartMatch. MatchService itself coordinates map load, objective initialization, role assignment, and objective roster setup. These APIs should be preserved and reconciled rather than casually replaced.

The MatchPlace bootstrap does not construct or start MatchRuntimeService or its required dependencies. MatchRuntimeService's spawned startup worker has no owner-generation/cancellation check after yielding calls; Destroy disconnects events but cannot prevent an already-running worker from continuing into initialization/start. MatchArrivalService and PlayerProfileSessionService also spawn yielding workers and need exact worker ownership fencing. These concerns are tracked in earlier waves and bound here into one composition contract.

Even a correctly composed runtime would still fail until actual map templates and objective definitions exist. RewardPolicy and DisconnectPolicy are required constructor inputs and remain unresolved/unavailable.

## 3. Current constructor/API facts

### 3.1 MatchArrivalService
Requires Players, Backend, PrivateServerId, PlaceId, ExpectedPlaceId, ExpectedSourcePlaceId, ExpectedGameId, and optional retry settings. Publishes PlayerAdmitted and RosterCompleted. Owns PlayerAdded admission workers and a per-user admitting marker.

Composition requirement: downstream event consumers must be connected before Start, because Start subscribes to PlayerAdded and immediately enumerates existing players. An arrival can complete quickly and publish events. Either preserve this subscription order or add a replayable snapshot protocol before changing it.

### 3.2 PlayerProfileSessionService
Requires Players, PlayerDataService, Mode, and MatchArrivalService when Mode is Match. In Match mode it subscribes to PlayerAdmitted, loads the profile, publishes ProfileLoaded, and releases profiles on PlayerRemoving/Destroy.

Composition requirement: start it before MatchArrivalService. Its loading marker is keyed by UserId; stale worker ownership and reconnect fencing remain open.

### 3.3 MatchRuntimeService
Requires Players, MatchArrivalService, ProfileSessionService, MatchService, and optional Logger. Start subscribes to RosterCompleted, ProfileLoaded, and PlayerRemoving. Once the roster exists and all profiles are loaded, it spawns a worker that calls InitializeMatch then StartMatch. Some persistence/role-history errors are retried after a delay.

Critical lifecycle gap: the worker and delayed retry do not capture a generation. Destroy disconnects event connections but does not invalidate a task already past a yield. A stale worker could continue after owner teardown. This is a previously identified issue, not a newly implemented fix.

### 3.4 MatchService
Requires Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, and a DisconnectPolicy function. InitializeMatch validates the completed transfer record and exact roster, loads the map, initializes objectives, assigns roles, sets the objective roster, validates exactly one Threat, and creates the match snapshot in Lobby phase.

Initialization compensation currently calls cleanup operations in failure branches but does not consistently preserve/aggregate their outcomes. Terminal cleanup also suppresses several errors and marks cleanup complete early; this remains a release blocker.

### 3.5 MapLoader
Requires ServerStorage and Workspace. Expects each map template to contain SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns, and ShelterZones. It clones the map into Workspace and returns server-side references to template content.

The required structure is a content contract, not evidence that assets exist. README and Wave 48 confirm map assets are absent. Resource and shelter folders are required before those gameplay services exist.

### 3.6 ObjectiveService
Requires Players, MapLoader, RoleService, and optional Clock. Initializes from map ObjectiveDefinitions, validates IDs/dependencies/cycles, sets roster, accepts server-side progress, and publishes ObjectiveChanged.

The current graph validation does not prove final escape reachability or exact map-specific terminal cardinality. Trusted world interaction adapters remain absent. ObjectiveService depends on RoleService, while MatchService initializes objectives before role assignment; both objects must be constructed first, with initialization orchestrated in the existing documented order.

### 3.7 RoleHistoryStore and RoleService
RoleHistoryStore requires DataStoreService. RoleService requires Players, Config, and HistoryStore, with optional Clock/Random. RoleService commits assignments through the durable history store and exposes FinalizeMatch.

RoleHistoryStore must outlive RoleService; RoleService must outlive ObjectiveService and MatchService. Durable role selection/finalization failure must remain visible and recoverable.

### 3.8 RewardService
Requires PlayerDataService and RewardPolicy. MatchService requires RewardService. RewardPolicy is not approved/present, so the MatchService constructor graph cannot be completed honestly by inventing a policy.

## 4. Proposed construction order

Construct all dependencies without starting event-producing workers:
1. Validate environment and immutable config snapshot.
2. Construct MatchBackend.
3. Construct PlayerDataService.
4. Construct MatchArrivalService.
5. Construct Match ProfileSessionService.
6. Construct RoleHistoryStore.
7. Construct RoleService.
8. Construct MapLoader.
9. Construct ObjectiveService.
10. Load approved RewardPolicy and construct RewardService.
11. Load approved DisconnectPolicy.
12. Construct MatchService.
13. Construct MatchRuntimeService.
14. Construct approved map controllers/adapters when contracts and content exist.
15. Construct ShutdownCoordinator before releasing any worker.

## 5. Event-safe start order

1. Validate universe/place/source place/private server identity, config revision, and mandatory policies.
2. Start Match ProfileSessionService so it subscribes to PlayerAdmitted.
3. Start MatchRuntimeService so it subscribes to RosterCompleted and ProfileLoaded.
4. Start MatchArrivalService last; it subscribes to PlayerAdded and enumerates existing players.
5. Wait for the exact durable roster and all profile sessions.
6. Initialize map content/objectives/roles/participant policy through MatchService.
7. Publish Playable only after every mandatory dependency is ready.

The subscription order is important: starting arrival before profile/runtime consumers risks publishing an event before subscribers exist. If APIs later provide replayable state snapshots, an alternative ordering is acceptable only if the subscription/snapshot race is closed.

## 6. Lifecycle ownership matrix

| Component | Owner | Start condition | Stop/cleanup condition |
|---|---|---|---|
| MatchBackend | Composition root | Environment valid | After admission/recovery work stops |
| PlayerDataService | Composition root | Config ready | After profile sessions release exact leases |
| MatchArrivalService | Composition root | All consumers subscribed | Admission closed; workers fenced |
| ProfileSessionService | Composition root | Arrival source constructed | New loads stopped; leases released |
| RoleHistoryStore | Composition root | DataStore/config valid | After RoleService finalization |
| RoleService | Composition root | HistoryStore ready | After MatchService clears assignments |
| MapLoader | Composition root | Workspace/ServerStorage valid | After map controllers/objectives stop |
| ObjectiveService | Composition root | MapLoader and RoleService constructed | After outcome snapshot and interaction stop |
| RewardService | Composition root | PlayerData and approved RewardPolicy | After settlement frozen/reconciled |
| MatchService | Composition root | All domain dependencies constructed | After terminal disposition/teardown |
| MatchRuntimeService | Composition root | Admission/profile/match services constructed | Before dependency teardown; invalidate workers |
| Map adapters/controllers | Match runtime owner | Valid manifest and initialized match | Before cloned map destruction |
| ShutdownCoordinator | Composition root | Before workers start | Last authority to publish shutdown report |

Destroy in reverse dependency order only after domain-specific pending work is frozen or durably recorded. A naive reverse-constructor cleanup can destroy evidence needed for settlement/recovery.

## 7. Readiness barriers

- B0 Environment: expected universe/place/source place, reserved-server identity, config revision and policy availability.
- B1 Composition: mandatory services constructed; consumers subscribed; lifecycle and shutdown owners active.
- B2 Admission: exact roster admitted against durable transfer identity; no unadmitted player participates.
- B3 Profile: every frozen participant owns a current profile session tied to exact player/session generation.
- B4 Content: map manifest/assets, objective graph reachability and outcome semantics validate.
- B5 Roles/participants: durable role assignment committed; one Threat and approved Survivor roster; disconnect/rejoin policy available.
- B6 Gameplay/presentation: trusted interaction adapters, map-specific threat/survivor systems, EscapeSession, OutcomePolicy and client protocol ready.
- B7 Playable: MatchService initialization and phase transition succeed; one canonical Playable state is published.

Any mandatory barrier failure blocks Playable and produces a correlated, durable or recoverable non-playable disposition.

## 8. Lifecycle fencing

Every yielding worker captures OwnerGeneration, MatchId/OperationId, exact Player instance and UserId where applicable, plus durable claim/lease token and expected revision.

After every yield and before every side effect it verifies:
- Owner is alive and generation unchanged.
- MatchId/operation identity unchanged.
- Exact Player instance remains current and parented.
- Durable transfer/profile/role claim still belongs to this worker.
- No terminal outcome or shutdown superseded the operation.

Destroy increments generation before stopping event sources and dependencies. Delayed callbacks and spawned tasks become inert when generation changes. They cannot publish into destroyed events, kick players, mutate profiles, start timers, or touch a newer match.

## 9. Initialization compensation

Every acquired resource creates a cleanup receipt with owner and result:
- Map clone acquired → destroy exact clone; retain ownership reference until confirmed or record pending.
- Objective state acquired → clear exact MatchId and preserve failure evidence.
- Role assignment acquired → clear transient assignment and finalize durable selection only under RoleHistoryStore policy.
- Participant state acquired → persist terminal/rejoin/disconnect disposition.
- Reward settlement acquired → freeze immutable manifest; never recalculate on retry.
- Profile lease acquired → release exact lease token/generation; never clear a newer session.
- Platform callback attached → detach only if callback identity still matches.

Return primary initialization failure plus all compensation outcomes. Incomplete compensation leaves a non-playable recovery state; Kick-and-forget is insufficient for partially committed durable work.

## 10. Current blockers from constructor audit

- MatchPlaceBootstrap does not instantiate gameplay dependencies or MatchRuntimeService.
- RewardPolicy and DisconnectPolicy are mandatory but unresolved.
- MapLoader requires five content folders; actual map assets are absent.
- ObjectiveService/RoleService initialization order must be orchestrated deliberately.
- Runtime event consumers must subscribe before MatchArrivalService starts.
- MatchRuntimeService worker and delayed retry lack lifecycle generation fencing.
- MatchArrivalService admission workers need exact generation fencing after yields.
- PlayerProfileSessionService loading marker needs exact Player/token ownership.
- MatchService initialization compensation and terminal cleanup suppress or discard failures.
- Objective graph does not validate final escape reachability/cardinality.
- Trusted interactions, EscapeSession, map OutcomePolicy, participant lifecycle, gameplay controllers, and client presentation are absent.

## 11. Owner decisions and dependencies

RewardPolicy, DisconnectPolicy, canonical phase model, missing-arrival/rejoin/disconnect/cancellation disposition, map manifest schema, EscapeSession/OutcomePolicy, return destination, shutdown deadline, and profile/receipt ownership must be approved and versioned.

## 12. Next design sequence

1. Approve constructor contract and ownership matrix.
2. Close lifecycle generation contracts for MatchRuntime, MatchArrival, ProfileSession, MatchService, and map controllers.
3. Close initialization compensation and teardown report contracts.
4. Author immutable map manifests and actual content requirements.
5. Close DisconnectPolicy, RewardPolicy, EscapeSession and OutcomePolicy.
6. Produce one composition blueprint for normal startup and partial failure.
7. Implementation remains unauthorized by this document.

## 13. Explicit non-actions

No source files changed. No bootstrap composition, module implementation, map asset, UI, runtime adapter, test, Studio session, simulation, publishing, deployment, or playtesting occurred. This is a constructor/API and lifecycle design review only. V1 remains incomplete, operationally unverified, and not monetized.
