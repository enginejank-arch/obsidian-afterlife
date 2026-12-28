# Ruined Season — Global Matchmaking Queue Dispatch and Match Client State Integration

**Date:** 2026-12-27  
**Status:** Static cross-repository source audit and design reconciliation. Recommendations are not new owner decisions.  
**Vault branch:** `production/ruined-season-model-animation-codex-pack`  
**Game source branch audited:** `codex/rs-enforce-five-map-runtime-readiness` in `enginejank-arch/Afterlife`  
**Execution boundary:** GitHub source and documentation inspection only. No game source was modified, no tests were executed, no Roblox Studio/MCP session was used, and no place was published or deployed.

## 1. Executive result

The reviewed source contains most of the **data and service primitives** for party-aware global matchmaking, but it does not yet contain an active end-to-end **queue worker / allocator / dispatch orchestrator**.

The current source path is:

`LobbyRequest → WaitingRoomServer → MatchmakingQueueAdmissionService → PartyService → MatchmakingQueueRepository`

That path can admit or cancel a queue group and persist its ticket. Separately, `MatchmakingQueueRepository` contains worker lease, reservation, party-lock, commit, dispatch-outbox, claim and acknowledgement operations. However:

- `WaitingRoomBootstrap` constructs the repository and admission service but no worker or allocator.
- The deterministic `MatchmakingPolicy.BuildRoster` exists but is not constructed or called by the reviewed bootstrap/admission path.
- The repository's dispatch outbox is not consumed by an active service in the reviewed bootstrap.
- The repository comments describe MessagingService as a wake-up mechanism, but no MessagingService dependency, subscription or publisher is wired in its constructor or the bootstrap.
- The existing `MatchCoordinator` is used by the separate lobby-host `StartLobby` pathway. Queue admission does not automatically enter that pathway.
- No integrated queue-to-MatchPlace transfer test is registered.

This is an implementation gap, not evidence that the existing queue repository is useless. Its fencing, revisions, immutable group snapshots and durable outbox are valuable building blocks. Codex must not infer that those building blocks constitute a running matchmaker.

**Current result: global queue admission is partially implemented; global roster selection and dispatch are not composed. MatchPlace gameplay admission and client experience remain separate blockers.**

## 2. Source evidence and immutable audit references

All SHAs below are file blob SHAs observed on the game source branch stated above.

| Source path | Blob SHA | Finding |
|---|---|---|
| `src/server/WaitingRoomBootstrap.server.lua` | `c1f35b6b7d2079a6eaede0016adfa99e1229fc1c` | Constructs QueueRepository and QueueAdmissionService; no queue worker/allocator. |
| `src/server/Services/WaitingRoomServer.lua` | `dab0e380f244b014e3a5ce12697d87c8cf5fb017` | Creates LobbyRequest/LobbyNotification; routes QueueGroup and UnqueueGroup. |
| `src/server/Services/MatchmakingQueueAdmissionService.lua` | `9e9a46fe123f1e98c40191ea56931fe43a6b8c33` | Bridges local PartyService group snapshots to durable enqueue/cancel. |
| `src/server/Services/MatchmakingQueueRepository.lua` | `5ad28b10d59e19e1ea035fada2b521c040cce267` | Durable queue, worker lease, reservation, lock acknowledgements and dispatch/unlock outboxes. |
| `src/server/Services/MatchmakingPolicy.lua` | `7aa6fa0c388096973013d35b0173d39ad7432c14` | Pure deterministic whole-party roster packing policy. |
| `src/server/Services/PartyService.lua` | `e8c54b90bfe926d6393150b7af80cce5b46ef516` | Party size, role eligibility, queue generation and map-readiness checks. |
| `src/server/Services/MapCatalog.lua` | `30b1ad8097acb4029c9a1c3d23f8025b1c340304` | Five approved MapIds; all five RuntimeReady=false. |
| `src/match/MatchPlaceBootstrap.server.lua` | `2bd1900fbaa771309c9845f87a38e5b60bd0e843` | Does not compose MatchRuntimeService or full gameplay graph. |
| `src/server/Services/MatchBackend.lua` | `d856fd885dcb0f5cb946e914f191cd64a5d948a9` | Uses MatchRecordRepository as the transfer-record persistence facade on this branch. |
| `default.project.json` | `1436d10b33edc9bb4f799c4f35589140fe2b436d` | Lobby project maps `src/client`; only ShopController is present there. |
| `match.project.json` | `7cd88310c7c29165c2269447cad3e75013c8bb50` | MatchPlace mapping includes server services and bootstrap only. |
| `src/client/ShopController.client.lua` | `2fff5840b8ab2b2ed290cfa0ad4530cc6055ff78` | Existing lobby-side client source; not a Match HUD or full client stack. |
| `test.project.json` | `e419f0b4adb61b309aba99931bf2c9f180bc625e` | Registers isolated matchmaking and game-service tests. |

The reviewed source branch is a separate development branch, not a merged production baseline. The existence of a file on this branch does not prove that its code is in `main`, published places or a live experience.

## 3. Exact source execution paths

### 3.1 Current queue admission path

1. Client sends an action through `ReplicatedStorage.AfterlifeRemotes.LobbyRequest`.
2. `WaitingRoomServer` validates the request shape/rate limit and routes `QueueGroup` or `UnqueueGroup`.
3. `MatchmakingQueueAdmissionService:Enqueue` finds an existing queued ticket or calls `PartyService:QueueGroup`.
4. `PartyService` captures the current lobby MapId, party generation/revision, group kind, role eligibility, member IDs/join order and source-server identity.
5. The admission service passes that immutable ticket to `MatchmakingQueueRepository:EnqueueGroup`.
6. The repository uses `UpdateAsync` to mutate its durable global queue state.
7. `WaitingRoomServer` sends sanitized lobby/party notifications. The queue action response can distinguish persistence pending from definitive rejection.

The admission service handles uncertain DataStore writes carefully: a timeout is not immediately treated as absence; it reads the durable record and preserves the same ticket identity on retry. That pattern should be preserved.

### 3.2 Separate legacy/manual lobby start path

The same `WaitingRoomServer` also exposes `StartLobby`. That route uses `LobbyService:StartLobby` and `MatchCoordinator`/ `MatchBackend` to prepare and transfer a host-authorized lobby.

This is a distinct path from global `QueueGroup`. Queue admission does not call `MatchCoordinator:AcceptStart` or `BeginTransfer`; the global queue repository's dispatch outbox has no active consumer in the reviewed bootstrap.

**Codex prohibition:** do not wire `QueueGroup` to `StartLobby` as a shortcut, do not treat a queued party as a host-started lobby, and do not dispatch a queue roster through client-supplied lobby snapshots. The two pathways have different authority, atomicity, grouping and recovery semantics. The owner-approved public matchmaking path needs its own explicit orchestration layer or an explicitly reviewed reuse adapter.

### 3.3 Queue worker lifecycle is data-only until a worker exists

The repository exposes the following worker-side protocol:

- `AcquireWorkerLease` / `RenewWorkerLease`: exclusive lease with fencing token.
- `BeginReservation`: selects specific group IDs for a single MapId and moves them from the queue into a reservation.
- `GetPendingLockRequests`: requests source-server party/lobby locks.
- `PartyService:LockQueueGroup` and `AcknowledgeGroupLock`: lock the exact generation/revisions/member list.
- `CommitReservation`: commits the complete locked roster and writes one dispatch-outbox record per source group.
- `GetPendingDispatches` / `ClaimDispatch`: claim dispatch work by worker fence and attempt identity.
- `AcknowledgeDispatch`: source JobId and attempt-fenced acknowledgement after transfer orchestration.
- abort/unlock outbox methods: release groups after recoverable reservation failure.

These APIs are meaningful, but a repository API is not a running worker. The source directory contains `MatchmakingPolicy`, `MatchmakingQueueAdmissionService` and `MatchmakingQueueRepository`; the current `WaitingRoomBootstrap` constructs only the last two. It has no worker object that calls the policy, acquires/renews a lease, performs locks, commits reservations, drains dispatches and recovers abandoned reservations/outbox claims.

The repository header says MessagingService is only a wake-up transport. Its constructor injects DataStoreService, Config, Clock and map-readiness validation; no MessagingService instance is injected. A wake-up transport, when added, must remain advisory: durable repository reads and lease fencing must recover missed, duplicate or delayed messages.

## 4. Party packing and exact role semantics

### 4.1 Current group model

The reviewed `PartyService` sets `MAX_PARTY_MEMBERS = 3`. Its matchmaking group model is:

- Premade Party: 2–3 members, `SurvivorOnly`.
- Solo: exactly one member, `ControllerOrSurvivor`.
- A group's MapId is captured from the current Lobby snapshot and its membership, generation and revisions are frozen into the ticket.
- Queueing a group fails with `MapNotRuntimeReady` when the selected map is not runtime-ready.

This matches the approved party-integrity direction: whole parties are selected or deferred; a party is not split to fill a roster.

### 4.2 Pure policy exists; composition does not

`MatchmakingPolicy.BuildRoster` validates the intended configuration:

- MinimumPlayers = 2.
- MaximumPlayers = 12.
- PreferredPlayers = 12.
- MatchmakingFillSeconds = 30.

It searches for a largest roster subset within the 12-player cap that contains at least one Controller-eligible solo group. It launches a full 12-player roster immediately, or a valid underfilled roster after the 30-second window. A Survivor-only set without a Controller candidate is not launchable.

The policy is pure: it computes a selection from a supplied set of group snapshots. It does not read the global queue, lock groups, assign the Threat role, create a MatchId/reserved server, invoke TeleportService or persist a reservation. It is not called by QueueAdmissionService or instantiated by WaitingRoomBootstrap.

### 4.3 Candidate eligibility is not role assignment

`MatchmakingQueueRepository:CommitReservation` verifies the selected source groups are locked and that at least one ControllerOrSurvivor candidate exists. The committed roster preserves group and role-eligibility fields. It does **not** assign exactly one human Threat Controller.

The final role partition must still be made once by the authoritative RoleService using approved fairness/history policy and the final roster. The worker must preserve candidate eligibility and party identity until this happens. It must never convert a party member into a Threat Controller when the party contract says SurvivorOnly, and it must never let a lobby UI selection bypass RoleService.

The queue policy guarantees a candidate is present; it is not a complete exactly-one-role assignment algorithm.

## 5. Map identity and readiness stop every current queue admission

The source MapCatalog has all five stable V1 identities:

- `HollowForest`
- `RookeryFairgrounds`
- `AshglassFoundry`
- `ForgottenValley`
- `CinderlineRidge`

All five are `RuntimeReady = false` and `ManifestStatus = "DesignOnly"`. MapVersion and content/version bundle values remain TBD or incomplete. This was confirmed directly in the audited `MapCatalog.lua` rather than inferred from UI presentation.

PartyService's `QueueGroup` and `LockQueueGroup` checks require `MapCatalog.IsRuntimeReady`. QueueRepository also rechecks map readiness in `BeginReservation`. Therefore a visible lobby card, a known MapId or a passing identity test cannot authorize queue admission. This is correct fail-closed behavior.

The existing group ticket pins a MapId at queue time. A future queue worker must reject a group if its captured map identity/version is stale, and reservation must pin a complete immutable version bundle—not just MapId. Required compatibility fields include MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion, matching MapCatalog's production gates.

The broader OD-067 specification allows a map vote/preference model but leaves tie/no-vote/rejoin details unresolved. The source path currently captures a lobby MapId into the queue ticket; it does not by itself define or execute a cross-lobby public map vote, a global map cohort selection algorithm or a preference/tie-break policy. Do not invent these missing rules.

## 6. Persistence topology and scale risk

The repository stores its entire active queue/reservation/worker/outbox state in one DataStore key:

- Store: `RUINED_SEASON_MatchmakingGlobal_v2`
- Key: `Q_GLOBAL`
- SchemaVersion: 2
- Queue hard caps in source: 128 groups, 32 reservations, 64 dispatch-outbox records, 64 unlock-outbox records.
- `_update` routes each mutation through `UpdateAsync(Q_GLOBAL, transform)`; `Read` uses `GetAsync(Q_GLOBAL)`.

This offers a straightforward single-writer state machine and strong atomic transitions at the aggregate key, but it concentrates every enqueue/cancel, worker lease, reservation, acknowledgement and recovery write on one hot key. It is a scale/load-test risk, not an automatic correctness failure. Measure request volume, serialized payload size, queue contention, DataStore budgets, p95/p99 latency and recovery behavior before production sizing.

Roblox's current guidance distinguishes persistent and temporary state:

- DataStores are for durable records that must survive sessions.
- MemoryStoreService is high-throughput/low-latency, cross-server and temporary; Roblox specifically lists matchmaking queues as an intended use.
- MemoryStore queues can process transient ordering/queue membership, while durable transfer/reservation/outcome records still require a persistence/recovery authority.
- DataStore UpdateAsync is appropriate for shared state transitions, but it consumes both read and write budgets. Roblox documents per-key throughput caps and recommends bounded exponential backoff with jitter for transient errors.
- MessagingService delivery is best effort, so it may wake workers but cannot be the only record of work or proof of dispatch.

**Architecture recommendation for evaluation, not an approved migration:** keep durable match reservation, party-lock acknowledgements, dispatch outcomes and transfer identity in a clearly owned persistent record; benchmark whether fast-changing queue discovery/cohort polling should move to MemoryStoreService or use a hybrid. Preserve idempotent ticket IDs, group generations, fencing, durable commit and recovery if a transient queue is introduced. Do not replace DataStore with MemoryStore wholesale; MemoryStore expiry makes it unsuitable as the only durable transfer/outcome ledger.

Official references are listed in §12. This is a platform-fit evaluation, not a blanket claim that the current implementation must be rewritten.

## 7. Lobby client and MatchPlace client source truth correction

An earlier vault audit said both Rojo mappings were server-only and there was no `src/client` tree. That statement is stale for the reviewed branch and is corrected here:

- `default.project.json` maps `src/client` into the lobby place. The only file in that directory on the audited branch is `ShopController.client.lua`.
- `match.project.json` maps MatchPlace server services and `MatchPlaceBootstrap.server.lua` only. It has no StarterPlayerScripts, client or shared mapping.
- `src/shared` is absent in the audited branch.
- There is no MatchPlace ClientBootstrap, MatchHUD controller, ObjectiveBoard, Threat controls UI, role reveal controller, inventory/crafting/shelter controller, result/reward/return UI or InputRouter in the reviewed source.
- WaitingRoomServer creates `LobbyRequest` (RemoteFunction) and `LobbyNotification` (RemoteEvent). These are lobby remotes. MatchIntent, MatchSnapshot, MatchNotification and MatchStatus request/response remain proposed protocol, not deployed RemoteInstances.

Therefore the accurate source status is **some lobby client source exists; the MatchPlace client experience is not implemented**. Vault UI/HUD architecture, screen concepts, asset requirements and remote protocol remain design-only.

## 8. MatchPlace admission and the client state barrier

The audited MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService, then starts MatchArrivalService after profile and monetization consumers. This protects the PlayerAdmitted subscription from starting too late, but no MatchRuntimeService, MatchService or gameplay/result/return graph is constructed. No complete-roster consumer is wired to `MatchArrivalService.RosterCompleted`.

MatchBackend on this branch uses MatchRecordRepository as its persistence facade, which is the correct single-writer direction in the current source branch. That does not solve runtime composition: a fully verified transfer record and complete arrival roster are still only an admission fact until a MatchRuntimeService subscriber waits for the exact roster and each profile lease, initializes map/objectives/roles/gameplay and commits readiness.

The client must consequently distinguish at least:

- Transfer / match admission pending.
- Server roster admission accepted.
- Profile session loading.
- All expected profile sessions ready.
- Map and manifest loading.
- Role assignment pending / confirmed.
- Gameplay initialization pending / active.
- Startup failed / abort-return pending.

A connected Player is not automatically an admitted player; an admitted player is not automatically gameplay-ready. Do not show the active HUD, enable actions, start match clocks or reveal role-specific cues until the server publishes the relevant authoritative milestone.

## 9. Exact remote and UI contract implications

The current vault protocol design remains the correct target boundary:

- Client RequestId is bounded transport correlation and is reused for retries of the same request.
- Server OperationId is generated by the authoritative service after validation; it identifies one logical mutation.
- `Accepted` means accepted for processing, not committed.
- `Succeeded` / `AlreadyApplied` require domain confirmation.
- `Pending` and `Unavailable` are unresolved states; retain the same IDs and reconcile.
- `Rejected` is definitive non-mutation; `Conflict` is an identity/revision conflict.
- Snapshot envelope binds ProtocolVersion, MatchId, MapId/MapVersion, MatchConfigVersion, Phase/PhaseRevision, DomainType/DomainRevision and a safe audience-specific payload.
- Client ignores lower revisions and mismatched MatchId/MapVersion. EventId deduplicates notifications. Reconnect/status recovery requests a fresh safe snapshot and queries existing OperationIds rather than generating replacement mutations.
- The server derives Player/UserId, role, phase, position, target instance, range/LOS, cost, inventory, progress, damage, objective completion, extraction/escape and final outcome.

A match-specific snapshot should include only the fields the current audience is authorized to see. Survivors must not receive hidden Threat location/telegraph-private data; the Threat Controller must not receive private survivor state or hidden objective conditions unless an approved ability/gameplay rule explicitly makes that information public. Never send reserved-server IDs, teleport credentials, profile lease tokens or internal DataStore/MatchRecord objects.

### Screen requirements remain 17 canonical screens

Use Research/95 and the canonical Client Experience Authority & Screen-State Map. Do not create duplicate screen IDs. The screen set remains Lobby, Match Loading/Admission, Role Reveal, Active HUD, Objective Board, Inventory, Crafting, Shelter Placement, Threat Ability Controls, Pings/Communication, conditional Downed/Revive, Final Objective/Extraction, Results, Reward Delivery, Return, Recovery Overlay and Settings/Accessibility.

For HUD implementation retain the established information hierarchy:

1. Immediate actionable Threat telegraph.
2. Current role and role-relevant participant state.
3. Current objective and next valid interaction.
4. Teammate condition/cooperation signals.
5. Match phase and world state.
6. Secondary inventory/status panels.

Maintain the restrained “quiet field instrument” visual language. Use shape/icon/text alongside color; avoid competing pulses, unnecessary panels, invented data, through-wall markers or false certainty. The HUD shows confirmed state rather than creating it.

### Cross-platform input

Use semantic actions, not duplicated per-device gameplay logic. Roblox InputAction/InputContext/InputBinding and UserInputService.PreferredInput provide the platform's current action/binding and preferred-input foundation. Update prompts and layouts when PreferredInput changes. Touch, gamepad and keyboard/mouse must reach the same authoritative operation with equivalent status feedback.

## 10. Codex implementation and misinterpretation controls

Codex must perform these checks before writing or modifying source:

1. Read `default.project.json` and `match.project.json` separately. Never assume lobby client mapping means MatchPlace has client scripts.
2. Enumerate the actual Rojo tree and source files. Do not infer that a vault contract, screen design, service name or test file has a runtime implementation.
3. Trace `QueueGroup` from LobbyRequest all the way to a durable queue ticket. Then trace every worker repository method to an actual caller. A method definition, unit test fixture or outbox schema is not a running worker.
4. Keep `QueueGroup` and manual `StartLobby` as separate authority paths until a reviewed adapter unifies their lifecycle without weakening owner/party/revision checks.
5. Do not claim that MatchmakingPolicy is integrated merely because its test suite passes. It must have an explicit worker caller and integration tests.
6. Treat the policy result as a selection proposal. The worker must acquire/fence, reserve, lock whole groups, validate exact member/revision/generation identity, commit once and drain dispatch outbox idempotently.
7. Keep the role invariant explicit: the final match contains exactly one human Threat Controller and at least one Survivor. Candidate eligibility is not role assignment. Use RoleService and its approved fairness policy.
8. Preserve map version bundle pinning from queue ticket through reservation, prepared MatchRecord, TeleportData lookup and MatchPlace admission. MapId alone is insufficient.
9. Do not remove fail-closed map checks to make the queue appear functional. All five maps remain RuntimeReady=false in this branch.
10. Do not route every global queue mutation through an unbounded polling loop on the single DataStore key. Worker lease renewal, reads and retries need explicit jitter, caps, lease fencing, metrics and a scale test.
11. Treat MessagingService as optional wake-up only. A missed message must not strand a durable queue record.
12. Do not let UI estimate remaining queue time from a local timer if server snapshot has authoritative cohort state. Do not show a launched/reserved badge until the server returns the matching state.
13. Implement audience-safe match snapshots, domain revisions, duplicate-event handling and reconnect synchronization before rendering role-specific HUD panels.
14. Keep Pending/Unavailable distinct from Rejected and Succeeded. Do not consume inventory, complete craft/placement, reveal a role or mark a return complete on a local optimistic animation.
15. Add real source callers and end-to-end tests before marking any integration row complete.

## 11. Required integration tests before implementation promotion

Existing registered isolated suites include:

- `MatchmakingPolicyTest`: full 12-player launch, valid underfilled 1v1 at the 30-second deadline, waiting before the deadline, whole-party preservation and no eligible Controller candidate.
- `MatchmakingQueueAdmissionServiceTest`: enqueue, cancellation, party changes and uncertain durable-write reconciliation using service doubles.
- `MatchmakingQueueRepositoryV2Test`: worker lease fencing, reservation lock replay, commit and dispatch outbox claim/ack behavior using an in-memory DataStore double.
- `MatchPlaceReadinessGateTest`, `MatchRuntimeServiceTest` and isolated domain service suites.

These registered cases are useful contract evidence. They are not evidence of live DataStore, MessagingService, TeleportService, Studio or multiplayer behavior. No test execution is claimed in this audit.

Add integrated suites before calling the queue path complete:

| Proposed suite | Mandatory scenario |
|---|---|
| `QueueAdmissionToWorkerIntegrationTest` | Player/party request → persisted ticket → worker selection → source lock → committed roster; no test-only direct calls that bypass bootstrap composition. |
| `QueueWorkerLeaseTakeoverIntegrationTest` | Worker crash/lease expiry before and after each lock, commit and dispatch step; replacement worker resumes without duplicate selection or lost outbox work. |
| `QueueDispatchToMatchCoordinatorIntegrationTest` | Every committed group dispatch reaches the correct source JobId/lobby and reuses stable MatchId/start identity; uncertain TeleportAsync does not duplicate or reopen roster. |
| `QueueRolePartitionIntegrationTest` | Exactly one Threat, 1–11 Survivors, no party split, ineligible party members never assigned Threat, fairness store failure blocks role commit. |
| `QueueMapVersionPinningIntegrationTest` | Map becomes disabled or version changes between enqueue, selection, reservation, transfer and arrival; stale context fails closed and unlock/recovery is idempotent. |
| `QueueNotificationRecoveryIntegrationTest` | Dropped/duplicate/delayed MessagingService wake-up does not lose tickets or cause double dispatch. |
| `MatchPlaceCompositionFaultInjectionTest` | Every bootstrap construction/start failure unwinds constructed services once, publishes no readiness and records abort/return obligations. |
| `MatchRemoteSchemaAndPrivacyTest` | Strict request envelope validation, payload size limits, rate limits, forbidden client fields and survivor/Threat audience filtering. |
| `ClientSnapshotRevisionRaceTest` | Older snapshots/events, duplicate EventId, mismatched MatchId/MapVersion and reconnect replay cannot roll UI backward or display false success. |
| `MatchHUDAuthorityStateTest` | Loading/admission/profile/role/gameplay states render separately; active HUD remains disabled before authoritative Active. |
| `MatchHUDDeviceParityTest` | Same semantic action on touch/gamepad/keyboard-mouse; correct PreferredInput label/state, focus navigation, safe-area and reduced-motion behavior. |

A service-double integration test should be complemented by isolated staging tests against separate non-production place IDs and DataStore names before live cross-server validation. Never enable Studio API access against production DataStores as a shortcut.

## 12. Official Roblox documentation cross-reference

Reviewed 27 December 2026:

- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores) — high-throughput, low-latency transient cross-server data; matchmaking is an explicit use case.
- [Memory store queue](https://create.roblox.com/docs/cloud-services/memory-stores/queue) — queue processing model and async failure handling.
- [Data stores versus memory stores](https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores) — persistent DataStore vs temporary MemoryStore service fit.
- [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) — UpdateAsync, retry order, exponential backoff with jitter, per-key throughput and hot-key considerations.
- [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits) — per-key throughput caps and UpdateAsync read/write budget consumption.
- [MessagingService](https://create.roblox.com/docs/reference/engine/classes/MessagingService) — cross-server delivery is best effort; never use it as the sole durable signal.
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary) — validate client context, permissions, types, values, ranges and server-side rate limits.
- [Input Action System](https://create.roblox.com/docs/input) — cross-platform semantic actions and preferred input behavior.
- [InputAction](https://create.roblox.com/docs/reference/engine/classes/InputAction) and [PreferredInput](https://create.roblox.com/docs/reference/engine/enums/PreferredInput) — action abstraction and device-aware presentation.

## 13. Ordered implementation gates

### P0 — Restore a truthful runnable queue path
1. Keep all five map readiness gates closed.
2. Decide the queue persistence topology only after a measured workload and failure-mode review; do not silently replace the current store.
3. Implement one explicit worker/allocator composition and lifecycle owner.
4. Connect the policy to the worker and implement fenced reservation, whole-party locks, commit, dispatch and unlock recovery.
5. Define durable queue wake-up/polling schedule, jitter, lease lifetime, retry caps, metrics and shutdown ownership.
6. Connect queue dispatch to MatchCoordinator/MatchBackend through a stable, idempotent transport contract.
7. Enforce exact one-Threat role assignment through RoleService after the final roster is validated.
8. Add the integration suites above and execute them in a controlled test environment.

### P0 — Complete MatchPlace before client gameplay UI
1. Compose MatchRuntimeService and canonical gameplay owners in MatchPlaceBootstrap.
2. Subscribe profile, roster, result/reward/return consumers before MatchArrivalService.Start.
3. Gate active gameplay on roster, all profile leases, map bundle, role assignment and gameplay initialization.
4. Resolve canonical participant/outcome policy, objective manifest parity, interaction routing and Threat effect ownership.
5. Preserve durable result/reward/return recovery through shutdown.

### P1 — Build the client from the approved contracts
1. Create an explicit MatchPlace client Rojo/shared mapping after protocol ownership is approved.
2. Implement ClientBootstrap, SnapshotStore, ScreenRouter, RemoteIntentGateway and semantic InputRouter.
3. Implement the 17 screens against exact snapshots/revisions and safe audience projections.
4. Implement HUD state hierarchy and device/accessibility parity.
5. Add remote-schema, privacy and snapshot-race tests before content polish.

## 14. Status ledger

- [x] WaitingRoom queue-admission path traced from remote to durable ticket.
- [x] Repository worker-side API and fencing/outbox protocol inspected.
- [x] Worker absence confirmed against bootstrap constructor graph and source-directory inventory.
- [x] Separate manual StartLobby path distinguished from global queue path.
- [x] Pure MatchmakingPolicy and its current test coverage inspected.
- [x] Five MapIds and all-five runtime readiness state verified.
- [x] MatchPlace source/client Rojo mapping corrected against current branch.
- [x] MatchPlace admission-to-runtime gap cross-referenced with composition contract.
- [x] Roblox storage, messaging, security and input guidance checked against official documentation.
- [ ] Queue worker/allocator composed.
- [ ] Durable dispatch path integrated with MatchCoordinator.
- [ ] Exactly-one Threat role assignment verified end-to-end.
- [ ] Map version bundle pinned across transfer.
- [ ] MatchPlace runtime and match client implemented.
- [ ] Integration tests executed.
- [ ] Studio, staging, multiplayer, performance and production verification.

**Release status remains NOT LAUNCH READY.**

---


---

## Additional map-vote source/spec reconciliation — 2026-12-27

A focused follow-up inspection found a per-lobby vote implementation that must be distinguished from the missing global queue worker:

| Source | SHA | Verified behavior |
|---|---|---|
| `src/server/Services/MapVoteService.lua` | `df2cde5fbd48376cd2a969bbb4276a79bc737d0b` | Per-lobby in-memory vote state; starts from LobbyService snapshot; clears prior map selection; counts all five MapCatalog identities. |
| `src/server/Services/WaitingRoomServer.lua` | `dab0e380f244b014e3a5ce12697d87c8cf5fb017` | Host-only StartMapVote, member CastMapVote, GetMapVote and a task.delay callback that calls FinalizeVote. |

Source-level vote behavior:
- StartMapVote is restricted to the lobby host.
- Vote duration validation is 5–120 seconds.
- CastMapVote requires a Player in the same lobby, a known MapId and an unexpired, active vote.
- Starting a vote clears the lobby's current map selection.
- FinalizeVote counts only players still present in the lobby snapshot.
- If there are no valid votes, FinalizeVote returns `NoVotes` and leaves SelectedMapId nil.
- If multiple maps share the highest count, the implementation selects a random winner among the tied MapIds.
- On a winner, MapVoteService calls LobbyService:SetMapSelection. PartyService later captures that Lobby MapId in the queue group ticket.

This is a **local lobby map vote**, not a global public matchmaking preference/vote across independent lobbies. It provides the current MapId input that queue admission pins to a party/solo group.

### Owner-approval conflict

The vault's OD-067 architecture still marks tie-break and no-vote behavior unresolved. The source implements random tie-break and a hard `NoVotes` result, but implementation alone does not make those semantics owner-approved. Resolve the spec/code mismatch before using those rules as the V1 contract. Do not silently change the architecture to fit the current code or silently change the source to a different tie/no-vote rule.

There is no dedicated MapVoteServiceTest registered in the current `test.project.json` inventory. Add tests for member eligibility, repeated vote replacement, start/clear behavior, no-vote result, random tie-break contract, non-tie winner, membership changes before finalization, duplicate delayed finalizer and lobby closure. Deterministic random selection should be injected in tests.

The complete matchmaking path remains incomplete even with local map voting: lobby MapId selection → queue ticket admission is implemented; global cohort selection → durable reservation → dispatch worker → transfer remains uncomposed.


---

## Branch-level queue worker correction — v5 worker exists, but is not compatible with party-aware schema v2 — 2026-12-27

The previous finding that no queue worker was present applies specifically to `codex/rs-enforce-five-map-runtime-readiness` and the PR #10/#15 party-aware source line. It is not true of every development branch.

A separate implementation exists on `codex/rs-durable-matchmaking-queue-v5` and has been inspected in the companion [[Production/Ruined Season Model and Animation Production/Research Addendum - Queue Worker Branch Reconciliation Party Eligibility Completion Outbox and Storage Scaling]].

- The v5 branch contains MatchmakingQueueWorker, MatchmakingQueueDispatchService, schema-v1 MatchmakingQueueRepository, queue-specific MatchBackend transport and queue-aware MatchArrivalService.
- Its WaitingRoomBootstrap constructs and starts both worker and dispatcher.
- Its GitHub Actions run #52173721526 passed 33 Luau compilations, 23 deterministic contract cases and all three Rojo project builds.
- It is an earlier divergent branch: its queue ticket treats the entire locked lobby as one party; its role selector considers all roster members; queue allowlist is only ForgottenValley/HollowForest; it does not satisfy PartyService's newer 2–3 member SurvivorOnly / Solo ControllerOrSurvivor group model.
- The v5 branch uses a different schema-v1 per-map repository and old queue/transfer interfaces. The newer PartyService/schema-v2 branch has explicit per-group lock acknowledgements and unlock outbox, but the worker/dispatch consumer is missing there.

Therefore the correct implementation finding is **worker implementation exists on a stale incompatible branch; the latest party-aware queue line still needs a worker/dispatch implementation written against schema v2**. Do not cherry-pick v5 wholesale or regress shop bootstrap, party eligibility, map versioning or newer MatchPlace contracts.

The v5 branch also reveals additional reliability gaps: same-AttemptId duplicate notifications can reach TeleportAsync again after the process-local in-flight guard clears, and the durable party-arrival record can complete before its best-effort PartyArrived source notification is processed. See the companion addendum for exact source SHAs, sequence, CI logs, official platform references and proposed v2 worker architecture.


---

## Newer OD-067 composite worker found; promotion blocked by role/dispatch/retry/retention defects — 27 December 2026

A newer branch, `codex/rs-od067-composite-matchmaking-worker-v1`, now composes the party-aware schema-v2 MatchmakingQueueService and MatchPlace gameplay consumer. The correct source status is no longer “newer queue line lacks worker”; it is “composite worker exists on a newer unaudited branch, but contains P0 defects and has no Actions run.”

The latest source cross-check proves that RoleService only returns assignments for ControllerOrSurvivor candidates, accidentally omitting every SurvivorOnly Party member from spawning and ObjectiveService. It also proves the global Dispatch topic lets any Lobby server claim an outbox lease before the code validates that server's SourceJobId. TeleportInitFailed is recorded per user but the composite branch has no retry consumer; dispatched reservations are also compaction-terminal after 24 hours despite partial/unknown composite transfers being unresolved.

Other gates: uncertain EnqueueGroup failures immediately roll back PartyService state; source group dispatch does not revalidate exact current PartyService reservation/token/generation; the frozen VersionBundle is recorded but is not fully checked by MatchService/MapLoader.

Do not merge or call this queue complete. Full details and correction order: [[Production/Ruined Season Model and Animation Production/Research Addendum - Composite Queue Service Cross Server Dispatch Role Assignment Partial Arrival and Map Version Gates]].
