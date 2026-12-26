# AFTERLIFE MatchPlace Composition, Startup Barrier, and Lifecycle Ownership Contract

Version: 1.0
Status: Proposed design contract — implementation not authorized
Wave: 49

## 1. Objective

Define MatchPlace composition root, dependency ownership, startup order, readiness barriers, lifecycle fencing, initialization compensation, and teardown reporting. This binds existing module APIs; it does not claim that runtime is composed or authorize source changes.

## 2. Existing constructor contracts

| Service | Required dependencies | Consumers |
|---|---|---|
| MatchBackend | DataStoreService, TeleportService, Players, Config, PrivateServerId, JobId | MatchArrivalService |
| PlayerDataService | DataStoreService, Players, lease/config dependencies | ProfileSessionService, RewardService, MonetizationService |
| MatchArrivalService | Players, Backend, PrivateServerId, PlaceId, ExpectedPlaceId, ExpectedSourcePlaceId, ExpectedGameId | ProfileSessionService, MatchRuntimeService |
| PlayerProfileSessionService (Match) | Players, PlayerDataService, Mode="Match", MatchArrivalService | MatchRuntimeService, RewardService, MonetizationService |
| RoleHistoryStore | DataStoreService | RoleService |
| RoleService | Players, Config, HistoryStore | ObjectiveService, MatchService |
| MapLoader | ServerStorage, Workspace, TemplateFolderName? | ObjectiveService, MatchService |
| ObjectiveService | Players, MapLoader, RoleService, Clock? | MatchService, trusted adapters |
| RewardService | PlayerDataService, RewardPolicy | MatchService |
| MatchService | Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, DisconnectPolicy, Clock? | MatchRuntimeService |
| MatchRuntimeService | Players, MatchArrivalService, ProfileSessionService, MatchService, Logger? | Composition root |
| ShutdownCoordinator (proposed) | Owned services, deadline, logger/report sink | Composition root |

Re-fetch constructor signatures immediately before any future implementation; this table is grounded in reviewed source revisions and can become stale.

## 3. Construction order

Construct without starting event-producing workers:
1. Environment/config validator.
2. MatchBackend.
3. PlayerDataService.
4. MatchArrivalService.
5. Match ProfileSessionService.
6. RoleHistoryStore.
7. RoleService.
8. MapLoader.
9. ObjectiveService.
10. Approved RewardPolicy and RewardService.
11. Approved DisconnectPolicy.
12. MatchService.
13. MatchRuntimeService.
14. Approved map controllers/adapters.
15. ShutdownCoordinator before worker release.

## 4. Start order

1. Validate universe, PlaceId, source PlaceId, PrivateServerId, config revision and mandatory policies.
2. Start Match ProfileSessionService to subscribe to PlayerAdmitted.
3. Start MatchRuntimeService to subscribe to RosterCompleted and ProfileLoaded.
4. Start MatchArrivalService last; it connects PlayerAdded and enumerates existing players.
5. Wait for exact durable roster and every profile.
6. Initialize map, objectives, roles, participants and gameplay under MatchService orchestration.
7. Publish Playable only after every mandatory barrier passes.

Event-only sequencing must preserve this order. An alternative requires a race-free subscribe-plus-snapshot contract.

## 5. Readiness barriers

B0 Environment; B1 Composition; B2 Durable Admission; B3 Profile; B4 Content; B5 Role/Participant; B6 Gameplay/Presentation; B7 Playable.

Each barrier records MatchId, CorrelationId, required service and policy/content revisions, start/completion timestamps, state, failure reason, owner generation, and compensation/recovery reference. A mandatory barrier failure blocks Playable.

## 6. Lifecycle generation contract

Every async worker captures owner generation and operation identity. After every yield it revalidates owner liveness, generation, MatchId/OperationId, exact Player instance, durable transfer/profile/role ownership, and absence of terminal/shutdown supersession.

Destroy increments generation before stopping events and dependencies. Delayed callbacks and spawned tasks must become inert after generation changes. They cannot publish into destroyed events or mutate a newer session.

## 7. Initialization and compensation

Each acquired resource creates a cleanup receipt. Compensation returns Success, Pending, or Failed. Ownership references are retained until cleanup is confirmed or a recovery case owns the pending resource. Primary failure and all compensation results are returned together. Incomplete compensation leaves the match non-playable and recoverable.

## 8. Teardown phases

1. Freeze new player commands and objective interactions.
2. Invalidate runtime generations and stop timers/workers.
3. Freeze outcome/settlement or persist a resumable pending disposition.
4. Stop map controllers and trusted adapters.
5. Clear objective state.
6. Clear transient roles and finalize durable role history under its own policy.
7. Destroy exact map clone.
8. Release participant/profile ownership and exact session leases.
9. Detach platform callbacks/events.
10. Destroy services in reverse dependency order.
11. Emit MatchTeardownReport and ShutdownReport with every result and recovery reference.

Domain settlement may require evidence to be frozen before map destruction. Do not apply blind reverse-constructor teardown.

## 9. Required reports

MatchStartupReport: MatchId, CorrelationId, config/content revisions, B0–B7 results, roster/profile status, role commit identity, objective/outcome revisions, primary failure and compensation receipts.

MatchTeardownReport: terminal disposition, pending settlement/role/profile references, per-service result, remaining worker generations, map cleanup state, RecoveryCase IDs and owner.

Reports redact secrets and unnecessary personal data.

## 10. Authority invariants

- TeleportData is a lookup hint, not admission proof.
- Client UI cannot publish roster, role, outcome, objective progress, escape, reward or profile totals.
- Global objective completion is not individual escape.
- Analytics cannot grant rewards or change outcomes.
- ProcessReceipt remains the sole developer-product grant authority.
- Source presence does not establish integration or operational readiness.

## 11. Unresolved policy inputs

RewardPolicy, DisconnectPolicy, MapContentManifest, EscapeSession, OutcomePolicy, participant lifecycle, return destination, missing arrival/rejoin policy, shutdown deadline, and profile/receipt ownership require owner approval.

## 12. Non-actions

Design only. No source code, bootstrap, module, asset, UI, runtime behavior, test, Studio execution, deployment, or playtesting was changed or performed.
