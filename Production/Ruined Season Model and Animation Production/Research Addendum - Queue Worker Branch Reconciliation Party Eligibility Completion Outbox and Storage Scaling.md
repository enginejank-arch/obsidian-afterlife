# Ruined Season — Queue Worker Branch Reconciliation, Party Eligibility, Completion Outbox and Storage Scaling

**Date:** 27 December 2026  
**Status:** Static cross-branch implementation audit; design reconciliation and CI evidence inspection. No new owner decisions are made.  
**Vault branch:** \`production/ruined-season-model-animation-codex-pack\`  
**Repositories:** \`enginejank-arch/Afterlife\` (runtime source), \`enginejank-arch/obsidian-afterlife\` (canonical documentation)  
**Execution boundary:** GitHub source, pull-request, workflow and official Roblox documentation inspection. No game code was modified. No Studio session, live DataStore, MemoryStore, MessagingService, TeleportService or multiplayer test was executed.

## 1. Critical correction to the previous queue-worker audit

The previous addendum correctly found no composed queue worker on \`codex/rs-enforce-five-map-runtime-readiness\`. It must not be generalized to every development branch.

A separate branch, \`codex/rs-durable-matchmaking-queue-v5\`, contains a real \`MatchmakingQueueWorker\`, a source-server \`MatchmakingQueueDispatchService\`, a durable per-map queue repository, queue arrival integration and registered test suites. Its latest audited commit is:

- Commit: \`eaa12202ccd3fd1b84db6e72a7a48549d8c6a59c\`
- Branch: \`codex/rs-durable-matchmaking-queue-v5\`
- Compare to \`main\`: 64 commits ahead, 5 behind; divergent.
- The branch does not form part of the current open PR #10 → PR #15 party-aware queue stack.
- No pull request associated with this v5 branch was identified in the inspected pull-request search.

The correction is not that the new party-aware public matchmaker is complete. The correction is:

> A complete early queue worker/dispatch prototype exists on v5, while the newer PartyService + schema-v2 queue branch contains the later approved group semantics but no worker/dispatch composition. The two implementations have incompatible identities, repository schemas, transfer contracts and bootstrap assumptions.

Do not describe the worker as universally absent. Do not describe v5 as the implementation of the current party-aware queue. Both statements would be inaccurate.

## 2. Branch and pull-request reconciliation

| Source | Current purpose | Matchmaking worker | Queue admission model | Repository / dispatch | Status |
|---|---|---:|---|---|---|
| \`codex/rs-durable-matchmaking-queue-v5\` | Earlier end-to-end queue prototype | Present | One locked lobby snapshot becomes one ticket | Queue schema v1, worker, per-source dispatch, queue-specific arrival | Standalone divergent branch; CI green for deterministic/source builds; runtime not verified |
| \`codex/rs-party-queue-admission\` | Newer party-aware public queue admission | Absent | PartyService groups of 2–3 SurvivorOnly; solo is one ControllerOrSurvivor candidate | Queue schema v2; worker/dispatch consumer absent | Draft PR #15 head; 11 new tests authored but not executed |
| \`codex/rs-enforce-five-map-runtime-readiness\` | Later gameplay/map/MatchPlace readiness reconciliation built from the party-aware source line | Absent | Retains the newer party-group contract | Queue schema v2; no composed queue worker/dispatch caller | Divergent source branch; MatchPlace readiness remains fail-closed |
| \`codex/rs-od065-queue-shop-integration-v3\` | Shop-compatible durable queue foundation | Absent | Whole lobby treated as one queue group | Dispatch outbox present but not consumed | Draft PR #10 base for PR #15; explicitly lists worker, dispatch and party subgroups as remaining |
| \`main\` | Current default source branch | Not established by this audit as a complete queue worker | Do not infer from a development branch | No promotion implied | No merge or release claim |

### GitHub branch comparisons

- \`codex/rs-party-queue-admission\` compared with \`codex/rs-durable-matchmaking-queue-v5\`: divergent; v5 is 65 commits ahead and 202 behind.
- \`codex/rs-od065-queue-shop-integration-v3\` compared with v5: divergent; v5 is 65 ahead and 194 behind.
- \`codex/rs-enforce-five-map-runtime-readiness\` compared with \`codex/rs-party-queue-admission\`: 229 commits ahead, 0 behind.
- PR #10 is draft/open and targets the shop-area branch; it explicitly says worker/dispatch is not composed and the queue is not operational end-to-end.
- PR #15 is draft/open on top of PR #10; it adds party-scoped QueueGroup/UnqueueGroup admission and explicitly leaves global worker selection/dispatch and full MatchPlace composition incomplete.

Links:
- [PR #10 — shop-compatible durable queue foundation](https://github.com/enginejank-arch/Afterlife/pull/10)
- [PR #15 — party-scoped queue admission](https://github.com/enginejank-arch/Afterlife/pull/15)
- [v5 queue worker source branch](https://github.com/enginejank-arch/Afterlife/tree/codex/rs-durable-matchmaking-queue-v5)
- [newer party-admission source branch](https://github.com/enginejank-arch/Afterlife/tree/codex/rs-party-queue-admission)
- [later runtime-readiness source branch](https://github.com/enginejank-arch/Afterlife/tree/codex/rs-enforce-five-map-runtime-readiness)

## 3. What the v5 worker actually implements

### 3.1 Worker source

\`src/server/Services/MatchmakingQueueWorker.lua\`  
Blob SHA: \`fe7c72355c500cf039c9076e7f4d347f7655927d\`

The worker is constructed with Repository, RoleService, Players, MessagingService, HttpService, Config, WorkerId, QueueIds, a clock, interval and lease duration.

For every configured map queue, \`ProcessQueue\`:

1. Acquires a DataStore worker lease with a fencing token.
2. Reads the queue and its reservations.
3. Recovers reservations that committed before a reserved-server destination was bound.
4. Calls the deterministic MatchmakingPolicy to find a launchable whole-ticket roster.
5. Calls RoleService to select the Threat user and map-specific Threat role.
6. Commits one frozen reservation using deterministic IDs anchored to the first selected ticket.
7. Binds one generated ReservedServerId and MatchPlace PlaceId.
8. Checks for source-server recovery/rebinding where all not-yet-arrived ticket members are together in a new source server.
9. Claims each pending per-ticket dispatch outbox item and publishes a wake-up to the relevant source JobId topic.

All Waiting Room servers construct a worker and poll. The DataStore lease/fence chooses one active owner for a queue; the MessagingService topic is a wake-up, not the queue state authority.

### 3.2 Dispatch source

\`src/server/Services/MatchmakingQueueDispatchService.lua\`  
Blob SHA: \`f63caea33db9a9961960cc29ad0c60e10e22bb36\`

The source-server dispatcher:

- Subscribes to \`RS_MQ_D_<SourceServerId>\` and \`RS_MQ_C_<SourceServerId>\`.
- Re-reads the durable pending outbox and requires exact OutboxId, AttemptId, ReservationId, MatchId, TicketId and SourceServerId agreement.
- Reads the frozen reservation and verifies the reserved destination.
- Resolves every not-yet-arrived ticket member to a Player in the local source server.
- For a normal dispatch, validates the private lobby StartToken and exact pending membership, then marks the lobby Transferring.
- Calls MatchBackend.DispatchQueueParty with the frozen reservation, outbox, pending Players, attempt and source identity.
- Does not acknowledge completion just because TeleportAsync was invoked or returned.
- Calls LobbyService.CompleteTransfer only when it receives the PartyArrived completion message.

The per-ticket unit is not silently split. If any remaining member is absent, the dispatcher defers the entire ticket. On source-server death, the worker can rebind only when all remaining members of that ticket reconvene in one new source server. Multi-server party reconstitution is not implemented.

### 3.3 Durable repository

\`src/server/Services/MatchmakingQueueRepository.lua\`  
Blob SHA: \`ab133a58625d4ab481fe0fd3a72ef611d15a333e\`

The v5 repository uses:

- DataStore: \`RUINED_SEASON_GlobalMatchmaking_v1\`
- One key per map queue: \`Q_<QueueId>\`
- SchemaVersion 1
- Queue tickets, reservations, worker lease/fence, selected/frozen roster, immutable ReservedServerId, per-ticket dispatch outbox and per-user arrival ledger.

Relevant API surface:

| API | Purpose |
|---|---|
| \`EnqueueParty\` / \`CancelTicket\` | Idempotent ticket creation and queued-only cancellation |
| \`AcquireWorkerLease\` / \`RenewWorkerLease\` | Exclusive worker ownership and stale-worker fencing |
| \`CommitReservation\` | Frozen roster, roles and one outbox item per selected ticket |
| \`SetReservationDestination\` | Immutable reserved destination binding |
| \`GetPendingDispatches\` / \`ClaimDispatch\` | Durable source dispatch claims and attempt identity |
| \`RebindDispatchSource\` | Fenced source-server replacement for a reconvened whole ticket |
| \`RecordArrival\` | MatchPlace destination identity, frozen roster, ticket and source validation |
| \`CompleteReservation\` | Result-commit-gated reservation completion, permitting a later requeue |
| \`ReleaseReservation\` | Pre-dispatch rollback only |

The v5 schema and methods do not match the schema-v2 repository contract used by the newer PartyService branch. Treating these two repository implementations as interchangeable would be a data-contract error.

### 3.4 v5 WaitingRoom composition

\`src/server/WaitingRoomBootstrap.server.lua\`  
Blob SHA: \`87d3de9af57eea0be65b3cd606f108914e89e59c\`

The bootstrap constructs RoleHistoryStore/RoleService, MatchmakingQueueRepository, MatchmakingQueueAdmissionService, MatchmakingQueueDispatchService and MatchmakingQueueWorker. It starts the source dispatch subscriber before starting the worker, then starts WaitingRoomServer.

This proves the v5 queue worker is composed in that branch. It does not prove the worker is composed in PR #10, PR #15, the newer party-aware branch or \`main\`.

## 4. Why v5 is not a drop-in implementation for the current party-aware design

### 4.1 The queue unit is wrong

v5 \`MatchmakingQueueAdmissionService:EnqueueLockedLobby\` receives a locked LobbyService snapshot and serializes every member into one ticket. The ticket's PartyId is the LobbyId, not a separately maintained party identity.

This is not the current approved OD-067 topology:

- A social Waiting Room may hold 1–24 members.
- It may contain multiple independent parties and solo players.
- A premade party is 2–3 members and SurvivorOnly.
- Solo tickets are the only ControllerOrSurvivor candidates.
- A 24-member lobby must never be transferred as one match roster.

v5 rejects a whole-lobby ticket if it exceeds the match maximum of 12, but that does not solve the topology. It cannot select several intact parties and eligible solos from one 24-member social lobby, nor can it retain party identity separately from lobby identity.

### 4.2 Candidate eligibility and role assignment conflict

The v5 MatchmakingPolicy accepts tickets without a RoleEligibility discriminator. The v5 RoleService selects the Threat from all roster UserIds.

Therefore, a member of a premade party can be selected as Threat. The newer PartyService branch explicitly labels premade party groups SurvivorOnly and solo tickets ControllerOrSurvivor. A worker port must preserve that eligibility through roster packing, source lock, role-history selection and reservation commit.

The presence of a one-Threat assignment in v5 is not proof that it satisfies the new policy. It satisfies a weaker one-Threat cardinality rule over the wrong candidate set.

### 4.3 Repository schema and lock protocol differ

v5 uses a per-map schema-v1 repository:

- \`EnqueueParty(queueId,ticket)\`
- \`CommitReservation(queueId,workerId,fence,reservation)\`
- \`RecordArrival(queueId,reservationId,matchId,userId,privateServerId,ticketId,sourceServerId)\`

The newer party-aware repository uses a global schema-v2 state:

- \`EnqueueGroup(group)\`
- \`BeginReservation(workerId,fence,{ReservationId,MatchId,MapId,GroupIds})\`
- \`GetPendingLockRequests(workerId,fence)\`
- \`AcknowledgeGroupLock(workerId,fence,reservationId,groupId,lock)\`
- \`CommitReservation(workerId,fence,reservationId,roster)\`
- Durable abort/unlock outbox APIs.

The v2 design uses explicit two-phase source-group locks and durable acknowledgements before roster commitment. The v5 worker commits a frozen roster from queue tickets that do not represent the same new PartyService state machine. Its dispatcher validates an older lobby-level lock token; it does not implement the newer PartyService group-generation/revision lock protocol.

Do not cherry-pick v5 worker files and merely rename methods. The worker's selection input, reservation protocol, source lock and arrival schema all need deliberate reconciliation.

### 4.4 Transfer facade is not the same integration

v5 MatchBackend contains \`DispatchQueueParty\`, a separate queue-specific transport method. It validates the queue reservation and outbox attempt and sends pending ticket members to the reservation's immutable destination.

The newer runtime-readiness branch has MatchBackend using MatchRecordRepository behind the legacy manual-start transfer facade. It does not yet contain the same queue-dispatch API. It also carries the later five-map catalog, source lock model and PlayerProfile/MatchPlace work that the v5 branch predates.

A target integration needs an explicit boundary between:
- Durable queue reservation/outbox/arrival state.
- MatchBackend's transport execution and TeleportInitFailed correlation.
- MatchRecordRepository's existing lobby-start transfer records.
- MatchResultsRepository's later result/reward/return aggregate.

Do not allow two components to become independent writers for the same transfer identity. Decide whether queue reservations remain the sole queue-to-match admission authority and how the existing MatchRecordRepository facade relates to that route. Keep the two identities and recovery paths explicit.

### 4.5 Two maps only, with no complete version bundle

v5 config, MapVoteService and RoleService support only:

- \`ForgottenValley\` → \`DisasterController\`
- \`HollowForest\` → \`Warden\`

The remaining approved maps are not implemented in that worker branch. The newer source MapCatalog contains all five stable IDs but each remains RuntimeReady=false, with incomplete/TBD content version bundle values.

v5 reservations pin QueueId/MapId, but not the full content version bundle required by the newer production map contract. A future worker must carry the immutable MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion from admission through destination verification. Do not enable the maps or weaken readiness checks to make the worker appear complete.

### 4.6 Shop/bootstrap ancestry is different

PR #10 was explicitly based on the latest shop-area branch so it could preserve ShopService, CosmeticCatalog, MonetizationService, ShopController, JunctionShopAreaService, catalog validation and bootstrap initialization order. PR #15 stacks party admission on top.

The v5 branch's WaitingRoomBootstrap has the queue worker but does not carry the full newer shop-area bootstrap composition. A direct branch merge/cherry-pick risks regressing the shop and catalog wiring. Port the worker responsibilities into the newest PartyService/v2 queue architecture, not the older bootstrap.

## 5. v5 GitHub Actions evidence — verified directly

Latest v5 head: \`eaa12202ccd3fd1b84db6e72a7a48549d8c6a59c\`.

Workflow run: [Ruined Season Matchmaking Validation #52173721526](https://github.com/enginejank-arch/Afterlife/actions/runs/52173721526).

The run was queried from GitHub Actions and its job summary and logs inspected:

- Status: completed / success.
- Job: \`source-validation\`, success.
- Compiled 33 Luau runtime/test files using Luau compiler 0.751.
- Executed six deterministic contract-test scripts:
  - MatchmakingPolicy: 5/5.
  - MatchmakingQueueRepository: 7/7.
  - MatchmakingQueueWorker: 1/1.
  - MatchmakingQueueDispatchService: 1/1.
  - RoleService frozen assignments: 6/6.
  - MatchArrival record adapter: 3/3.
  - Total: 23/23 deterministic test cases.
- Built all three Rojo projects:
  - Waiting Room \`default.project.json\`.
  - MatchPlace \`match.project.json\`.
  - Isolated \`test.project.json\`.

This is real CI evidence for v5's Luau parsing/compilation, service-double contract behavior and Rojo mapping. It is not Roblox-engine execution. It does not establish correct behavior with live DataStore contention, MessagingService delivery, TeleportService, reserved-server arrival, source-server shutdown, Studio or multiple live servers.

The test coverage is narrow around worker and dispatch:
- Worker suite has one happy-path service-double test.
- Dispatch suite has one happy-path service-double test.
- The dispatch test publishes one valid message and verifies one whole-party backend call.
- No registered dispatch duplicate-message/idempotency test exists in the inspected v5 project.
- No fault-injection suite covers lost PartyArrived notification or source lobby cleanup recovery.
- No end-to-end test composes the current PartyService/v2 queue path with v5 worker, because those branches are not integrated.

CI success must not be promoted to live platform readiness.

## 6. New reliability findings in the v5 path

### 6.1 Party completion wake-up has no durable delivery outbox

At MatchPlace, \`MatchmakingQueueRepository:RecordArrival\` writes the per-user arrival ledger and marks the corresponding party dispatch outbox Completed after every member of that ticket arrives.

Then \`MatchArrivalService\` attempts to publish \`PartyArrived\` to \`RS_MQ_C_<SourceServerId>\` up to three times. The source \`MatchmakingQueueDispatchService\` listens for that message and calls \`LobbyService:CompleteTransfer\`.

The durable queue record and the source lobby cleanup are therefore two different state transitions. The durable record can become complete while the completion wake-up is not delivered.

Roblox documents MessagingService delivery as best-effort and not guaranteed. Three successful PublishAsync calls do not establish that the source subscriber received or processed the event.

The inspected source has no durable completion-notification outbox or source-side polling/reconciliation path that scans the already-Completed arrival records and replays the lobby cleanup. \`GetPendingDispatches\` returns Pending/Dispatching; it does not return Completed arrival records as a source cleanup work queue.

**Required design:** persist a source-completion obligation with stable completion ID after full-party arrival. The source server must be able to reconcile that obligation from durable state after missed messages, restart or delayed subscriber recovery. MessagingService should wake the source handler; the durable completion record must remain the truth until the handler acknowledges the exact completion. \`LobbyService:CompleteTransfer\` must remain idempotent for the same StartToken.

### 6.2 Same-attempt duplicate dispatch can repeat TeleportAsync

The v5 dispatch service stores an in-memory \`_inFlight[QueueId:OutboxId:AttemptId]\` guard. It clears that guard after its callback completes.

The durable outbox remains State=\`Dispatching\` with the same AttemptId until MatchPlace records arrival. \`GetPendingDispatches\` includes Dispatching items. The handler accepts a notification when the durable outbox still contains the same AttemptId and SourceServerId. The MatchBackend validates the same attempt fields, but it does not persist a separate “TeleportAsync already submitted for this attempt” claim/response state.

Consequently, after the first handler finishes and clears its in-memory guard, a duplicate delivery of the same still-current message can pass the same checks and call TeleportAsync again before destination arrival updates the durable ledger. The existing dispatch test sends one notification once, so it does not test this sequence.

This is a concrete idempotency gap in the prototype. It should not be confused with the necessary retry of an expired attempt after a confirmed failure. Duplicate same-attempt delivery and new post-expiry attempt are different cases.

**Required design:** make dispatch submission idempotent at the source boundary. A durable attempt lifecycle should distinguish NotSubmitted, SubmissionUnknown, ConfirmedArrival and RetryableFailure. The handler must not call TeleportAsync twice for one attempt identity merely because MessagingService redelivered the notification. A timeout/unknown return must reconcile against the arrival ledger and correlated TeleportInitFailed/transfer evidence before a new AttemptId is issued. Never mark success just because TeleportAsync returned.

### 6.3 TeleportInitFailed is logged, not durably correlated for queue attempts

The v5 MatchBackend keeps queue attempt data in an in-memory \`_queueActiveByUserId\` map. On TeleportInitFailed it clears that map entry and writes a log event; it does not update a durable queue-attempt failure state or send an idempotent failed-attempt acknowledgement to the queue repository.

The durable dispatch lease will eventually permit a later worker attempt, but the queue source does not have a durable record that this specific attempt failed. An engine failure may therefore be indistinguishable in repository state from a lost completion message or an uncertain submission.

**Required design:** persist the classified failure outcome with the exact ReservationId, OutboxId, AttemptId, SourceServerId and UserId, or make the subsequent arrival/reconciliation state sufficient to safely distinguish a retryable failure. Preserve the original ReservedServerId. A new attempt must not silently create a second match destination or alter the frozen roster.

### 6.4 Reservation result completion remains disconnected

v5 implements \`CompleteReservation(queueId,reservationId,matchId,resultCommitId)\`. It requires the reservation to be fully Arrived and an exact durable result commit ID. It is idempotent for the same result commit and prevents a different commit from overwriting a completed reservation.

However, v5 MatchPlaceBootstrap does not construct MatchRuntimeService or MatchService, and no result-commit caller invokes CompleteReservation. This means the reservation method is implemented/tested in isolation but the match lifecycle does not complete it. Direct Results-to-Requeue is not thereby live.

The newer MatchResultsRepository/MatchResultsService result aggregate must be reconciled with this queue reservation completion boundary. A durable result commit should be the only event that closes a successfully arrived queue reservation and releases its UserIds for requeue. MatchService phase transition alone, a UI result screen or a return teleport is not a result commit.

### 6.5 RosterCompleted has no consumer in v5 MatchPlace bootstrap

v5 MatchArrivalService adapts the fully arrived queue reservation into a MatchService-compatible record with frozen RoleAssignments and fires RosterCompleted. The v5 MatchPlace bootstrap shown above constructs MatchArrivalService and PlayerProfileSessionService, starts profile sessions and monetization, and starts arrivals.

It does not construct or subscribe MatchRuntimeService, MatchService, MapLoader, ObjectiveService, EscapeCoordinator or the gameplay composition. The queue can therefore complete trusted queue arrival in v5 without turning the roster into a playable match. The missing consumer is a separate P0 gate from the source queue worker.

## 7. Storage and wake-up topology: v5 versus schema v2

| Design | v5 schema 1 | Newer schema 2 |
|---|---|---|
| DataStore | \`RUINED_SEASON_GlobalMatchmaking_v1\` | \`RUINED_SEASON_MatchmakingGlobal_v2\` |
| Key layout | One key per map: \`Q_<MapId>\` | One global key: \`Q_GLOBAL\` |
| Queue group model | One ticket is the entire locked lobby | Separate Party / Solo group tickets |
| Role eligibility | Not encoded in ticket or policy | SurvivorOnly vs ControllerOrSurvivor |
| Source lock | Lobby-level StartToken check at dispatch | Durable per-group lock/ack and unlock outbox |
| Worker | Present | Absent from inspected bootstrap |
| Dispatch | Per-source notification + source service | Durable dispatch/unlock primitives; no consumer |
| Arrival | QueueRepo arrival ledger | MatchBackend MatchRecord arrival in current source; queue bridge not composed |

### Per-map versus global hot key

v5 has one persistent DataStore key per map queue. This reduces cross-map contention compared with a single global state key, but it still serializes all tickets, reservations, worker lease changes and per-ticket outbox updates within each map key.

The schema-v2 branch uses one key for all map queue state. That makes every map contend on the same mutable state key and increases the risk of hot-key throttling as maps or server count grow.

Neither layout is production-approved based only on code inspection. The v5 implementation also runs worker polling on each Waiting Room server. Every polling server attempts to acquire/renew a worker lease for each configured map; lease losers still generate DataStore requests. As population and lobby server count grow, this can become a material request-budget cost even when only one worker wins.

A sizing model for the v5 polling loop is:

- \(S\): active Waiting Room server count.
- \(Q\): map queue count.
- \(I\): worker polling interval in seconds.
- Lease-acquisition attempts per minute across all servers = \(S \times Q \times 60/I\).
- At \(Q=2\), \(I=5\), this is \(24S\) acquisition attempts/minute across the two queue keys, with approximately \(12S\) attempts/minute hitting each queue key if every server scans both queues.

This is a request-count estimate, not a benchmark or a claim about current production traffic. It excludes queue reads, dispatch reads/claims, reservation writes, renewal writes, player arrival writes and profile traffic. Measure request budgets, serialized payload sizes, p95/p99 latency, lease churn and throttling with representative server counts before choosing production polling cadence.

### MemoryStore evaluation

Roblox's current official documentation identifies MemoryStore queues as a suitable primitive for ephemeral, high-throughput matchmaking queue data. MemoryStore queue items can use invisibility timeouts to reduce concurrent processing; if an item is not removed before the invisibility timeout expires, it becomes visible again. The default invisibility timeout is 30 seconds.

A hybrid is worth evaluating:
- MemoryStore queue or sorted-map structures for transient queue discovery, wait order, cohort selection and worker scheduling.
- DataStore for durable ticket identity where it must survive, committed reservations, worker fences if required by the chosen protocol, immutable reserved destination, party/outbox identities, arrivals, completion records, results and requeue gating.
- MessagingService only as an acceleration/wake-up layer.
- Recovery scans against durable reservation/outbox state after missed notifications, worker restart or server shutdown.

Do not make MemoryStore the sole authority for a committed match, reserved destination, arrival or result. Its ephemeral lifetime is not a substitute for durable transfer/recovery records. Do not redesign the storage topology without comparing the operational costs and failure semantics of the two existing implementations.

## 8. Recommended integration target: worker around schema v2, not a v5 branch merge

The next implementation candidate should start from the newest PartyService/schema-v2 branch, preserving the 2–3 SurvivorOnly Party model, Solo ControllerOrSurvivor model, shop-compatible bootstrap and current MatchRecordRepository ownership.

A worker/dispatch implementation must be designed against the v2 API, not copied verbatim from the v5 schema-v1 implementation.

### Stage 0 — immutable compatibility contract

Before coding, publish one shared queue contract that includes:

- QueueId / MapId and a versioned MapCatalog compatibility bundle.
- TicketId or GroupId, GroupGeneration, GroupRevision, LobbyRevision.
- PartyId or Solo identity, exact UserIds, JoinOrder, JoinedAt and role eligibility.
- Source PlaceId and Source JobId.
- ReservationId, MatchId, worker OwnerId/Fence.
- Source lock request/ack identity and exact StartToken.
- Immutable ReservedServerId and MatchPlaceId.
- Dispatch OutboxId, AttemptId, source identity and lease.
- Arrival identity tied to actual reserved server and exact frozen group.
- ResultCommitId for reservation completion.
- Stable conflict/pending/retryable/final reason codes.

Never mix v5 TicketId/PartyId semantics with v2 GroupId/GroupGeneration semantics without a versioned translation boundary.

### Stage 1 — v2 global worker and whole-group lock coordinator

1. Construct one v2 MatchmakingQueueRepository in WaitingRoomBootstrap.
2. Start an explicit worker with one unique JobId/worker identity and injected scheduler/clock/config.
3. Read validated queued group snapshots and feed the existing v2 MatchmakingPolicy.
4. Reserve by stable ReservationId/MatchId and selected GroupIds using BeginReservation; retries must replay that same reservation identity.
5. Consume GetPendingLockRequests and deliver each request to the correct source JobId.
6. On the correct source server, a source-lock handler resolves PartyService and calls LockQueueGroup with the exact expected LobbyRevision, GroupRevision and GroupGeneration.
7. Acknowledge the exact returned lock snapshot to the durable v2 repository. Duplicate lock requests must be idempotent for that reservation/group identity.
8. Commit only after every selected group lock is acknowledged and the frozen roster matches the repository's canonical member set.
9. If a group cannot be locked or a reservation is aborted, process the durable unlock outbox with exact expected revisions/generations; do not silently requeue a changed party.
10. A worker lease takeover must re-read/replay unacknowledged lock work under the newer fencing token and preserve already-committed group state.

The source-lock subscriber and the post-commit dispatch subscriber are separate logical stages. A dispatch notification cannot replace the pre-commit lock/ack barrier.

### Stage 2 — candidate eligibility and fair Threat selection

- Feed only solo \`ControllerOrSurvivor\` members into RoleService candidate selection.
- Premade Party members labelled \`SurvivorOnly\` must never be considered even when a solo candidate is unavailable.
- Use one canonical reservation/match identity for RoleHistoryStore compare-and-commit so a worker crash cannot advance fairness twice for the same match.
- Persist a complete frozen one-Threat / 1–11 Survivor role partition into the reservation.
- If RoleHistoryStore cannot establish a durable selection, keep reservation Pending/Aborting according to the chosen protocol; do not invent a Threat or silently promote a party member.

### Stage 3 — dispatch and transport

- Create one durable dispatch outbox item per locked party/solo group.
- Claim with worker fence, source identity, outbox ID and AttemptId.
- Source server validates the exact group lock, expected members still present and exact reservation/map/version.
- Source server makes a durable attempt submission claim before invoking TeleportAsync. Duplicate messages for the same AttemptId must return the original attempt state rather than call TeleportAsync again.
- MatchBackend queue dispatch validates the exact frozen group, current destination, place, AttemptId, Source JobId and still-pending players.
- Use the same immutable ReservedServerId for partial transfer recovery.
- A player who has already arrived is not teleported again; the rest of the party remains a whole pending unit.
- TeleportAsync return means submission initiated, not match admission. TeleportInitFailed and the durable arrival ledger must reconcile the attempt.
- Keep the legacy manual StartLobby route intact. Do not invoke it as a queue shortcut.

### Stage 4 — destination arrival and durable source completion

- MatchArrivalService validates SourcePlaceId/GameId, actual PrivateServerId, ReservationId, MatchId, QueueId/MapId, GroupId/TicketId, Source JobId and exact UserId membership.
- Apply role/map/join-time state from the frozen reservation only.
- Persist each accepted arrival idempotently.
- Emit PartyArrived and RosterCompleted only after the corresponding durable ledger conditions.
- Persist a separate completion notification obligation for the source lobby. MessagingService wakes it; the source must poll or replay from the durable completion record until \`LobbyService:CompleteTransfer\` is acknowledged.
- RosterCompleted must have a subscribed MatchRuntimeService consumer before MatchArrivalService.Start; profile readiness and runtime activation remain a separate barrier.
- CompleteReservation must be called exactly once with the durable MatchResults commit ID after result persistence. Requeue cannot bypass result persistence.

### Stage 5 — version pins and all-five readiness

- Reservation must pin the entire MapCatalog content/version bundle, not MapId alone.
- Destination checks must verify the same MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion.
- Keep all five current RuntimeReady=false gates closed until manifest/template/content and runtime test evidence exist.
- Preserve the separate five-map identity, manifest, objective parity, threat runtime and gameplay transaction gates from the MatchPlace addenda.

## 9. Required integration/fault-injection test matrix

The v5 23/23 CI cases are useful but not enough. The next party-aware v2 worker needs integrated tests across these boundaries.

| Suite | Mandatory cases |
|---|---|
| \`QueueV2WorkerCompositionTest\` | WaitingRoom bootstrap constructs one worker; dependency graph and start/stop order; no duplicate queue worker in one server |
| \`QueueV2LeaseTakeoverTest\` | Lease lost before reservation, after BeginReservation, during source locks, after all acknowledgements, after commit, while dispatching |
| \`QueueV2SourceLockProtocolTest\` | Correct source JobId handles request; stale lobby/group revision, group generation change, member departure, duplicate lock and delayed acknowledgement |
| \`QueueV2RoleEligibilityTest\` | Party members never Threat; eligible solo candidate selection; fairness commit replay uses same ReservationId; one Threat, 1–11 Survivors |
| \`QueueV2ReservationCommitTest\` | Only exact acknowledged groups commit; same ReservationId replay returns existing reservation; changed roster conflicts; unknown UpdateAsync outcome reconciled |
| \`QueueV2DispatchIdempotencyTest\` | Duplicate same message concurrently and sequentially; same AttemptId never causes a second TeleportAsync submission |
| \`QueueV2DispatchRetryTest\` | expired attempt, TeleportInitFailed, delayed arrival, partial party arrival, source restart and same reserved destination reuse |
| \`QueueV2ArrivalAndCompletionOutboxTest\` | duplicate arrivals, lost PartyArrived message, source lobby alive, source lobby restart, notification retries and durable acknowledgement |
| \`QueueV2SourceRebindTest\` | all remaining members reconnect to one server; members split across multiple servers remain pending and unsplit |
| \`QueueV2MapVersionPinningTest\` | version changes between enqueue, reserve, dispatch and arrival; stale bundle always fails closed |
| \`QueueV2ResultsRequeueTest\` | reservation cannot complete without fully Arrived roster and exact ResultCommitId; same result replay; conflicting result blocked |
| \`QueueV2MatchPlaceCompositionTest\` | all roster/profile consumers subscribe before arrival; MatchRuntime initializes once; failure rollback preserves reservation and result obligations |
| \`QueueV2ShopBootstrapRegressionTest\` | worker integration preserves JunctionShopAreaService, ShopService, MonetizationService and source project mappings |
| \`QueueV2PrivacyAndRemoteTest\` | client cannot submit roles, roster, MapVersion, ReservedServerId, attempt state or source identity as authority |

Service-double tests should be complemented by Roblox staging place tests with separate DataStore names and live MessagingService/TeleportService. Studio API access must not be pointed at production data stores for convenience.

## 10. Release gates and implementation truth

| Gate | v5 prototype | Newest party-aware v2 branch | Combined target |
|---|---|---|---|
| Durable queue records | Implemented; CI contract tests | Implemented; tests registered | Reconcile one schema/version |
| Worker lease/fence | Implemented; CI tests | Repository primitives only | Implement worker on v2 |
| Party group model | Whole lobby is one ticket | 2–3 SurvivorOnly, solo ControllerOrSurvivor | Must preserve v2 model |
| Threat candidate filter | No SurvivorOnly party protection | Eligibility encoded, no worker caller | Only eligible solos |
| Source lock protocol | Lobby-level lock validation | Durable per-group lock/ack/unlock primitives | Source lock coordinator |
| Per-group dispatch | Implemented | Outbox primitives only | V2 dispatch + MatchBackend adapter |
| Duplicate AttemptId protection | Not demonstrated; in-flight guard is process-local | Not implemented | Durable source attempt idempotency |
| Completion wake-up recovery | Three publish attempts, no durable source-completion outbox | Unlock outbox exists, no party-arrival completion route | Durable arrival-to-source completion record |
| Five-map role/readiness | Only two queues; five maps not ready | Five IDs exist; all five not ready | Maintain fail-closed state |
| Version bundle | MapId only | MapCatalog version fields exist but TBD | Pin complete bundle |
| MatchPlace admission | Queue RecordArrival exists | Legacy MatchBackend arrival exists | Unify explicit queue/legacy admission facade |
| RosterCompleted consumer | Missing | Missing | Compose MatchRuntimeService first |
| Result/return completion | CompleteReservation API, no caller | Results/reward/return stack separate/incomplete | Wire to ResultCommitId |
| CI | 33 files; 23/23 contracts; three Rojo builds green | PR #15 added tests not executed; readiness branch does not have worker | New CI matrix on v2 |
| Roblox live verification | Not performed | Not performed | Mandatory staging and Studio tests |

**Current global matchmaking verdict: NOT COMPLETE / NOT LAUNCH READY.**

The v5 worker is a valuable implementation reference and its CI evidence is real. It is not a safe merge candidate for the latest party-aware design without a versioned migration/reimplementation of its state machine around the schema-v2 group contracts. The newest party-aware branch is the correct semantics base, not the current worker implementation. Do not weaken party role eligibility, map readiness, or MatchPlace startup barriers to close the gap.

## 11. Official Roblox platform references

Reviewed 27 December 2026:

- [MemoryStore queue](https://create.roblox.com/docs/cloud-services/memory-stores/queue) — FIFO/priority queue, invisibility timeout, and processing/reappearance after timeout.
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores) — ephemeral, high-throughput cross-server data; matchmaking is an intended use case; use DataStores for durable records.
- [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) — UpdateAsync, unknown outcomes, ordered retries, exponential backoff, jitter, hot-key and polling considerations.
- [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits) — per-key read/write throughput limits and DataStore throttling.
- [MessagingService](https://create.roblox.com/docs/reference/engine/classes/MessagingService) — topic-based server communication; delivery is best effort and not guaranteed; limits apply to messages and subscriptions.
- [Teleport between places](https://create.roblox.com/docs/projects/teleport) — TeleportAsync, TeleportInitFailed and retry behavior.
- [TeleportService](https://create.roblox.com/docs/reference/engine/classes/TeleportService) — TeleportAsync and TeleportInitFailed API contract.
- [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers) — reserved IDs should be generated server-side and persisted/reused when the same reserved destination must be recovered.

## 12. Status and provenance

- [x] Located queue worker v1–v5 branches and the newer party-aware branches.
- [x] Compared v5 against the latest party admission and shop-compatible queue branches.
- [x] Read worker, dispatch, queue repository, MatchBackend, MatchArrivalService and both v5 bootstraps.
- [x] Verified v5 branch head commit and branch ancestry.
- [x] Verified GitHub Actions run #52173721526 status, job steps and test logs.
- [x] Confirmed 33 compiled Luau files, 23 deterministic cases and three Rojo builds on v5.
- [x] Identified whole-lobby/party role eligibility incompatibility.
- [x] Identified v1/v2 repository and source-lock API mismatch.
- [x] Identified missing durable source completion notification reconciliation.
- [x] Identified sequential duplicate same-AttemptId dispatch gap in v5.
- [x] Confirmed v5 MatchPlaceBootstrap still lacks RosterCompleted gameplay consumer.
- [x] Cross-referenced official MemoryStore, DataStore, MessagingService and TeleportService documentation.
- [ ] Port or reimplement worker lifecycle against schema v2.
- [ ] Implement v2 source lock request/ack coordinator.
- [ ] Implement attempt-idempotent dispatch and durable completion notification outbox.
- [ ] Pin five-map content bundle through transfer and arrival after maps become ready.
- [ ] Compose MatchPlace runtime and durable result completion.
- [ ] Add and execute v2 queue integration/fault-injection tests.
- [ ] Execute Studio, staging, live cross-server, performance and multiplayer verification.

Related vault references:
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]
- [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]
- [[Architecture/MatchPlace Composition and Lifecycle Design]]
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]

Ruined Season — preserve party identity, reserve once, admit from durable truth, and never mistake a notification for a completed transfer.


---

## Additional worker cadence and startup-gate audit — 2026-12-27

### Fixed polling cadence and lease pressure

The v5 `MultiplayerConfig.lua` source has:

- `MatchmakingQueueIds = { "ForgottenValley", "HollowForest" }`
- `MatchmakingWorkerIntervalSeconds = 5`
- `MatchmakingWorkerLeaseSeconds = 30`

The Worker constructor defaults to a five-second interval and starts an unjittered loop with `task.wait(self._interval)`. Every Waiting Room server starts a worker. Each worker cycle iterates both configured QueueIds and attempts AcquireWorkerLease for each one.

That means each active Waiting Room server generates approximately 12 lease-acquisition calls per minute per configured map queue, before queue reads, pending-dispatch reads, renewals and claims. With S source servers and Q configured map queues, a first-order request estimate is:

`S × Q × (60 / intervalSeconds)`

For the current v5 interval and two maps this is `24 × S` lease attempts per minute across the two queue keys. This is an estimate based on the source loop, not measured traffic.

There is no randomized initial start delay or bounded poll jitter in the inspected worker. Lobby servers that start together can therefore converge on the same polling cadence. DataStore guidance recommends staggering recurring reads and adding random jitter to retries/polling; the v5 worker should be stress-tested and adjusted before production scale. A dedicated scheduled worker service, smaller worker pool or transient MemoryStore queue may reduce contention, but those are architecture options requiring capacity and operational review—not changes to make without approval.

The v5 worker renews its lease as part of dispatch claiming, and repository methods reject stale fences. Preserve that fence check. Do not treat a local worker loop or local `_running` flag as ownership.

### The v5 source configuration cannot start as published

The audited v5 `src/server/Services/MultiplayerConfig.lua` blob is `8f90bd9d7d3ad535b602fee2a96d95f85773305e`. It intentionally declares:

- `LobbyPlaceId = 0`
- `MatchPlaceId = 0`

The source comments state these are invalid sentinels until the experience is published. `Config.Validate` rejects PlaceIds less than or equal to zero, and both WaitingRoomBootstrap and MatchPlaceBootstrap call Config.Validate before constructing the runtime. Therefore the green CI build does not demonstrate that the worker bootstrap can start in a live published experience. Actual published PlaceIds and a correctly configured multi-place experience remain startup gates.

This is separate from map readiness. Even after PlaceIds are supplied, v5 is still limited to two queue IDs and its older whole-lobby ticket/role model.

### Test suite scope and missing failure cases

The v5 workflow runs six scripts, but the Worker and Dispatch suites each contain one happy-path test. The inspected Dispatch test invokes one valid notification once, then asserts one backend call. It does not cover a second sequential delivery of the same AttemptId after the local `_inFlight` entry is cleared.

Add these tests to the v2 implementation before promotion:

1. All lobby workers start at the same time: verify bounded jitter prevents synchronized lease acquisition.
2. Worker lease expires during role selection and before commit: stale worker cannot mutate after lease loss; replacement worker replays the same reservation identity and fair Threat selection.
3. Worker lease lost between commit, destination binding and outbox claim: replacement worker recovers the same destination, never creates another one.
4. MessagingService delivers the same dispatch message concurrently and sequentially: exactly one TeleportAsync submission occurs for one AttemptId.
5. TeleportAsync returns, then duplicate message arrives before any player joins: it does not create a second source-side dispatch.
6. TeleportInitFailed fires for one player: exact attempt and user outcome becomes durable; remaining party members are not duplicated or silently dropped.
7. MatchPlace commits the final party arrival, but PartyArrived messages fail all three publication attempts: source-side reconciliation still completes the lobby from the durable completion obligation.
8. Source lobby server restarts after durable party completion but before LobbyService:CompleteTransfer: a replacement handler can reconcile without the old in-memory service object.
9. PlaceIds remain zero: both bootstraps fail before exposing queue/arrival remotes or accepting players.
10. Queue config contains a non-approved map: config validation rejects it; no worker polls or creates a reservation for that map.

---

## Official documentation follow-up — MemoryStore and messaging constraints

The live Roblox Creator Hub pages inspected for this pass clarify several implementation choices:

- MemoryStoreQueue is a temporary, cross-server queue and exposes an invisibility timeout. Roblox's default is 30 seconds; an item not removed before expiry becomes visible to another processor. This is useful for transient queue work but requires stable item IDs and idempotent durable commit.
- MemoryStoreService is intended for high-throughput, low-latency ephemeral data. Roblox explicitly identifies matchmaking queues as a use case and directs durable cross-session records to DataStores.
- DataStore best practices recommend UpdateAsync for shared mutable state, ordered retries, exponential backoff with random jitter, and reducing unnecessary polling/hot-key traffic.
- DataStore per-key limits include 25 MB/minute reads and 4 MB/minute writes; these are byte-throughput limits over a rolling window, not safe request-count targets.
- MessagingService delivery is best-effort and not guaranteed. The v5 PartyArrived notification cannot be the only source-lobby completion signal.
- TeleportAsync can initiate a transfer that then fails without throwing; TeleportInitFailed is a required reconciliation input. It does not prove arrival.

References:
- https://create.roblox.com/docs/cloud-services/memory-stores/queue
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/reference/engine/classes/MessagingService
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/reference/engine/classes/TeleportService


---

## Newer OD-067 composite QueueService branch found — source implementation exists, but P0 defects block promotion — 27 December 2026

The previous branch reconciliation identified an older v5 worker and a newer party-aware schema-v2 queue without a composed worker. A still newer branch is now audited: `codex/rs-od067-composite-matchmaking-worker-v1`. It contains a party-aware MatchmakingQueueService, schema-v2 QueueRepository, source group locks, composite MatchBackend, per-player arrival records and a full MatchPlace gameplay consumer. Do not continue to state that no newer worker exists.

This candidate is not ready for promotion. The latest audit found:
1. **P0 role omission:** RoleService filters Threat candidates to ControllerOrSurvivor, but then only creates assignments for those eligible users. SurvivorOnly premade Party members receive no Survivor assignment, are not spawned by MapLoader and are omitted from the objective survivor roster. MatchService later fails its full-roster role-count check.
2. **P0 wrong-server dispatch claim:** every lobby server subscribes to the same global Dispatch topic. _handleDispatch claims the durable outbox before checking the returned SourceJobId/SourcePlaceId. An unrelated server can consume the 30-second dispatch lease and prevent the actual source server from claiming until expiry.
3. **P0 failed-player retry missing:** MatchBackend records per-user InitFailed and successful arrivals, but no composite retry method consumes InitFailed. Queue dispatch outbox can be completed once TeleportAsync is initiated even while individual group members remain in the source server. The full MatchPlace roster cannot become admitted.
4. **P0 retention contradiction:** QueueRepository reservationActive treats Dispatched as active, but compactTerminalRecords treats Dispatched as terminal and compacts it after 24 hours. Dispatched only means group dispatch calls were initiated; the composite transfer may still be partial/unknown. This can erase the durable participant-exclusion and reconciliation reference.
5. **P1 uncertain enqueue rollback:** QueueService immediately unqueues PartyService when EnqueueGroup returns false, including PersistencePending/unknown outcome. The durable enqueue may have succeeded despite the lost response.
6. **P1 last-mile source lock:** MatchCoordinator checks lobby state/revision and membership, but does not ask PartyService to validate exact current group ReservationId/StartToken/Generation/LockedGroupRevision before transport.
7. **P1 version bundle enforcement:** composite record stores the full VersionBundle, but MatchService validates only MapVersion and MatchConfigVersion. MapLoader receives only MapId/MatchId and does not compare template/catalog versions against the frozen bundle.

The candidate includes a correctly ordered MatchPlace consumer startup: MatchRuntimeService subscribes before MatchArrivalService.Start. That is a positive correction to earlier MatchPlace event-ordering concerns.

See [[Production/Ruined Season Model and Animation Production/Research Addendum - Composite Queue Service Cross Server Dispatch Role Assignment Partial Arrival and Map Version Gates]] for source SHAs, exact sequences, correction requirements and mandatory tests. This branch has no Actions run or associated PR found; it has not been executed in Studio or live multi-server Roblox.
