Ruined Season — MatchBackend API Contract

Module: MatchBackend.lua
System: Multiplayer Foundation
Version: 1.1
Status: Proposed contract — platform compatibility revision; implementation pending
Depends on: Roblox TeleportService, MatchCoordinator.lua, MatchRecordRepository.lua, MemoryStoreService

---

1. Purpose

"MatchBackend" connects the Waiting Room multiplayer system to reserved match servers.

It is responsible for:

- Preparing a reserved match destination.
- Generating match and transfer identifiers.
- Recording match preparation and transfer state.
- Initiating server-authoritative group teleports.
- Reconciling uncertain transfers.
- Recording per-player arrival state.
- Preventing duplicate preparation and launch operations.
- Maintaining durable authoritative transfer records.

It must not own lobby membership, host authorization, or client-facing communication.

Platform compatibility note: new design must use TeleportService:TeleportAsync() with TeleportOptions.ReservedServerId. Do not design new work around deprecated ReserveServer(), ReserveServerAsync(), ReservedServerAccessCode, TeleportToPrivateServer(), or TeleportOptions.ShouldReserveServer.

---

2. Ownership Boundaries

MatchBackend owns:

- Match destination identity.
- Match preparation records.
- ReservedServerId assignment.
- Transfer launch operations.
- Backend idempotency.
- Per-player transfer and arrival records.
- Transfer reconciliation.
- Backend operational status.

MatchCoordinator owns:

- Start coordination.
- Transfer orchestration.
- Calling backend operations.
- Completion coordination.

LobbyService owns:

- Lobby records.
- Membership.
- Start authorization.
- Start tokens.
- Lobby transfer state.

WaitingRoomServer owns:

- Client requests.
- Client responses.
- RemoteEvents and RemoteFunctions.

MatchPlace server systems own:

- Destination-side arrival validation.
- Match roster admission.
- Match lifecycle after arrival.
- Reporting authoritative arrival state through the approved backend interface.

---

3. Constructor

"MatchBackend.new(dependencies)"

Required dependencies:

- "TeleportService"
- "Players"
- "HttpService"
- "MatchRecordRepository"

Optional dependencies:

- "MemoryStoreService"
- "MessagingService"
- "Clock"
- "Config"
- Logging callback.

Requirements:

- Validate dependencies.
- Validate configuration.
- Reject invalid PlaceIds.
- Validate the clock if supplied.
- Keep routing identifiers and internal transfer records server-side.
- Do not silently substitute missing dependencies.
- The backend must not create another LobbyService or MatchCoordinator.

DataStoreService is the durable record layer. MemoryStoreService may provide temporary leases, queueing, and short-lived coordination. MemoryStore records alone must not be treated as durable match-completion history. MessagingService may provide best-effort notifications only.

---

4. Match Preparation

"PrepareMatch(player, snapshot, startToken)"

Prepares a reserved match destination for an authorized lobby start.

Requirements:

1. Validate the lobby identifier.
2. Validate the server-side start token.
3. Validate the authoritative locked roster.
4. Validate player eligibility.
5. Validate match capacity.
6. Validate the selected map and approved destination PlaceId.
7. Generate a server-side unique StartAttemptId and MatchId.
8. Generate a server-side TransferId and ReservedServerId using HttpService:GenerateGUID(false).
9. Persist the prepared match record through MatchRecordRepository before launch is permitted.
10. Return the canonical prepared match.

The backend must use the authoritative server-side roster, not client-provided player lists.

Current Roblox routing design:

- Create a TeleportOptions instance.
- Set TeleportOptions.ReservedServerId to the generated ReservedServerId.
- Initiate the group transfer with TeleportService:TeleportAsync(destinationPlaceId, authoritativePlayers, teleportOptions).
- Do not call a deprecated reserve-server API first.
- Reuse the same ReservedServerId only for retries or continuation of the exact same MatchId and start attempt.

Idempotency

Every preparation must use the exact key:

"(lobbyId, startToken)"

Repeated requests with the same key must recover the original preparation result rather than generate a second StartAttemptId, MatchId, TransferId or ReservedServerId.

Different start tokens must be treated as different start attempts.

The durable preparation record must be created with concurrency-safe semantics. A conflicting writer must recover the canonical existing record rather than overwrite it with a second destination.

---

5. Prepared Match Schema

A successful preparation returns a validated prepared-match object.

Required fields:

Field| Type| Purpose
"MatchId"| string| Unique match identifier
"LobbyId"| string| Source lobby identifier
"StartAttemptId"| string| Server-side start-attempt correlation identifier
"TransferId"| string| Unique transfer operation identifier
"PlaceId"| integer| Approved destination Roblox PlaceId
"ReservedServerId"| string| Server-generated reserved destination identifier
"MapId"| string| Selected map identifier
"RosterUserIds"| array| Authoritative ordered player roster
"SchemaVersion"| integer| Durable record schema version
"PreparedAt"| number| Server timestamp

All required fields must be validated. The roster must contain unique UserIds. The prepared match must correspond to the exact lobby and start token.

"ReservedServerId" replaces the legacy "AccessCode" and "PrivateServerId" fields in this prepared-match contract. The value is a server-side routing identifier, not a client-facing field. Never expose it in lobby snapshots, RemoteEvents, client logs, or public listings.

---

6. Durable Transfer Record

The durable match record is authoritative for preparation, transfer, arrival and completion.

Minimum logical record:

- SchemaVersion
- MatchId
- LobbyId
- StartAttemptId
- TransferId
- PlaceId
- ReservedServerId
- MapId
- RosterUserIds
- PreparationState
- LaunchState
- PerPlayerTransferState keyed by UserId
- PerPlayerArrivalState keyed by UserId
- CreatedAt
- UpdatedAt
- CompletedAt, when completed
- RecordRevision

All state transitions must be concurrency-safe and idempotent. Use DataStore UpdateAsync-style compare/validate/commit semantics for shared durable records; never use an unguarded overwrite for a transition that could race with another server.

The exact key format, record retention interval, partitioning, and archival policy require a separately approved persistence specification. Do not invent a retention period.

---

7. Start Reconciliation

"ReconcileStart(lobbyId, startToken)"

Determines whether an earlier preparation request was accepted.

Supported outcomes:

- "Accepted"
- "Rejected"
- "Pending"

Required return contract:

Accepted:
"Accepted", preparedMatch, nil

Rejected:
"Rejected", nil, reason

Pending:
"Pending", nil, reason

Requirements:

- Accepted must include a valid prepared match.
- Rejected must be authoritative and definitive.
- Pending must preserve the original operation.
- Unknown results must be treated as Pending.
- Exceptions must be treated as Pending.
- Reconciliation must never create an unrelated second match.

---

8. Transfer Launch

"LaunchTransfer(lobbyId, startToken, preparedMatch, snapshot)"

Initiates transfer to the prepared reserved match.

Requirements:

1. Validate the lobby and start token.
2. Validate the prepared match against its durable record.
3. Verify the exact roster and current connected Player instances.
4. Verify the approved destination PlaceId and ReservedServerId.
5. Verify that the same transfer has not already been launched.
6. Atomically claim or transition the launch state.
7. Construct TeleportOptions with only the approved ReservedServerId.
8. Call TeleportService:TeleportAsync() from the server with the authoritative player list.
9. Persist the launch outcome and per-player status.
10. Preserve the transfer result for reconciliation.

The operation must use the same idempotency key:

"(lobbyId, startToken)"

Duplicate requests must not create conflicting launches or a second reserved destination.

A successful TeleportAsync invocation is evidence that the teleport request was initiated, not proof that every player arrived.

TeleportService.TeleportInitFailed must be handled on the source server. It identifies a player whose teleport failed to start or complete and must update that player's transfer state without incorrectly marking the entire roster as completed.

A player-level retry, if authorized by the coordinator, must reuse the same MatchId, TransferId and ReservedServerId. It must not silently create a new match.

---

9. Transfer Reconciliation

"ReconcileTransfer(lobbyId, startToken)"

Determines the authoritative status of an earlier transfer.

Supported outcomes:

Outcome| Meaning
"Completed"| All required roster arrivals are authoritatively confirmed and the transfer is finalized
"Launched"| Teleport was initiated; full arrival is not confirmed
"NotLaunched"| Durable evidence proves no launch was initiated
"Partial"| Some roster members arrived; others remain unresolved or failed
"Pending"| Outcome remains uncertain

Required behavior:

Completed
- Return Completed.
- Never launch again.

Launched
- Return Launched.
- Continue reconciliation.
- Never relaunch the entire roster.

Partial
- Return Partial with per-player status.
- Preserve the same match and destination.
- Do not mark the lobby transfer complete.
- Coordinator follows the separately approved partial-roster recovery policy.

NotLaunched
- Return NotLaunched only when authoritative durable state proves no launch began.
- Permit the coordinator to authorize a launch attempt.

Pending
- Return Pending.
- Preserve all transfer records.
- Do not launch again.

Exceptions, timeouts, malformed responses, conflicting revisions, and unknown states must be treated as Pending.

Only an authoritative NotLaunched result permits a new full launch attempt.

---

10. Transfer Completion

The backend must distinguish between:

- Transfer prepared.
- Transfer launch claimed.
- Teleport request initiated.
- Per-player teleport failure.
- Per-player destination arrival.
- Roster transfer completed.
- Match accepted for active play.

A successful TeleportAsync request is not automatically a completed match transfer.

Completion is based on destination-side server validation and durable per-player arrival records for the required roster, according to the approved partial-arrival policy.

The backend must provide sufficient information for MatchCoordinator to safely call:

"LobbyService:CompleteTransfer(lobbyId, startToken)"

Completion records must be idempotent. Duplicate completion requests must not create duplicate side effects.

---

11. Reserved Server and Teleport Data Security

Requirements:

- ReservedServerId is generated on the server.
- Never send ReservedServerId to lobby clients.
- Never trust client-supplied destination information.
- Never allow clients to select arbitrary PlaceIds.
- Never expose internal backend records.
- Validate all teleport destinations against server configuration.
- Validate roster membership before launch.
- Keep StartToken and all internal credentials server-only.

TeleportData is not an authorization credential. Roblox documents that teleport data can be spoofed by exploiters. It may carry non-secret correlation hints such as SchemaVersion, MatchId and TransferId, but the destination must independently verify the player, destination server identity, roster membership and active transfer against authoritative server-side records.

Never use client-side GetLocalPlayerTeleportData output as proof of identity, currency, roster membership or permission.

The destination server must verify that its server-side game.PrivateServerId matches the ReservedServerId recorded for the match. It must also validate the joining Player.UserId against the authoritative roster and mark arrival idempotently.

---

12. Match Arrival Validation

The MatchPlace must validate:

- Expected MatchId and TransferId.
- Expected PlaceId.
- Expected ReservedServerId against the current server's server-side identity.
- Expected player UserId.
- Expected roster membership.
- Active and unexpired-by-policy transfer state.
- Duplicate arrival attempts.
- Match state still accepting arrivals.

Unrecognized players must not be admitted to an active reserved match through an invalid transfer.

TeleportData is only a lookup hint. Durable server-side records are authoritative.

A valid arrival must be recorded exactly once. Duplicate PlayerAdded, retry or reconciliation paths must not create duplicate roster entries or rewards.

---

13. Cross-Server Messaging

MessagingService may be used to accelerate reconciliation notifications, such as "arrival recorded" or "match state changed".

MessagingService delivery is best-effort and not guaranteed. Therefore:

- A message never proves a transfer completed.
- A missing message never proves a transfer failed.
- A message payload never replaces durable record validation.
- Consumers must be idempotent.
- Periodic or event-triggered reconciliation must be able to recover without a message.

The durable transfer record remains authoritative.

---

14. Failure Handling

The backend must distinguish:

- Definitive preparation rejection.
- Temporary preparation failure.
- Teleport request failure.
- Per-player teleport initialization failure.
- Confirmed launch.
- Partial arrival.
- Confirmed completion.
- Uncertain transfer outcome.

A timeout must never automatically mean NotLaunched.

A thrown exception must never automatically mean NotLaunched.

Unknown backend states must remain Pending.

Internal backend errors must not be exposed directly to clients.

A partial roster must not be silently converted into a successful full transfer. The recovery action for missing players, departed players and a partially populated match requires an explicit MatchCoordinator/MatchPlace policy.

---

15. Persistence and Recovery

Transfer records must survive individual server process restarts.

Requirements:

- Persist preparation records.
- Persist launch claims and outcomes.
- Persist per-player arrival records.
- Persist completion records.
- Support reconciliation after server restart.
- Prevent duplicate reservations.
- Prevent duplicate launches.
- Handle concurrent reconciliation requests.
- Handle expired records safely.
- Preserve enough information to investigate partial arrivals without exposing secrets.

MemoryStoreService may support short-lived locks, leases, queues or caches. Its entries expire and it must not be the only record of match completion.

MatchRecordRepository is the durable cross-server record layer. All durable state transitions require concurrency-safe semantics and explicit error handling. MatchBackend must call repository APIs rather than writing directly to DataStoreService.

The final storage keys, retention intervals, record-size budgets, and cleanup policy require a separately approved persistence specification.

---

16. Roblox Integration

The design must use current server-side Roblox APIs:

- TeleportService:TeleportAsync()
- TeleportOptions.ReservedServerId
- TeleportService.TeleportInitFailed
- HttpService:GenerateGUID(false)
- DataStoreService
- MemoryStoreService, for ephemeral coordination only
- MessagingService, for best-effort notifications only
- Players.PlayerAdded / PlayerRemoving, as appropriate for source and destination lifecycle

The design must account for Roblox teleport failures, player disconnections, reserved-server behavior, partial arrivals and asynchronous destination startup.

Platform references:
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers
- https://create.roblox.com/docs/reference/engine/classes/TeleportService
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/cross-server-messaging

---

17. Testing Requirements

The existing project test requirements remain release requirements, but no tests are authorized or performed during the current design-only phase.

---

18. Implementation Status

- [x] API contract documented.
- [x] Current teleport API design specified.
- [x] Durable versus ephemeral storage boundaries specified.
- [x] MatchRecordRepository dependency specified.
- [x] TeleportData trust boundary specified.
- [x] Partial-arrival state represented in the contract.
- [ ] Constructor implemented.
- [ ] Prepared-match schema implemented.
- [ ] Reserved destination preparation implemented.
- [ ] Idempotency implemented.
- [ ] Start reconciliation implemented.
- [ ] Transfer launch implemented.
- [ ] Transfer reconciliation implemented.
- [ ] Durable transfer records implemented.
- [ ] Arrival validation integrated.
- [ ] Roblox teleport behavior verified.
- [ ] Multiplayer integration verified.
- [ ] Approved for production.

This is the target API contract. A compatibility-preserving Phase A repository adapter is now present in canonical source; full contract conformance, runtime verification and production readiness remain open.

---

Ruined Season — Multiplayer Foundation


---

## Current-source single-writer and transfer-attempt audit — 2026-12-26

Historical baseline: MatchBackend directly constructed AFTERLIFE_MatchTransfers_v1 and owned L_{LobbyId}, GetAsync and UpdateAsync. The canonical source now injects MatchRecordRepository; the repository owns the store, key builder, GetAsync/UpdateAsync calls and per-LobbyId in-process FIFO. MatchBackend still supplies record-transform callbacks, so the stricter target that moves all transform semantics into repository methods is not yet complete.

Required first migration phase: keep MatchBackend public API stable, extract all DataStore/key/UpdateAsync/queue/retry logic into MatchRecordRepository as the sole writer, preserve existing L_ schema, and do not dual-write. Later MatchId-keyed immutable attempts and LobbyId pointer require staged multi-key recovery and owner approval.

Also required: per-key ordered queue; stable RecordRevision; attempt-scoped TeleportInitFailed correlation using TeleportOptions; per-player arrival/failure monotonicity; LaunchUnknown state; partial-arrival recovery; no blind full relaunch.


---

## Contract reconciliation addendum — private repository and compatibility-preserving extraction (proposed 1.2)

**Status:** Proposed clarification; owner approval pending.

MatchBackend remains the stable public orchestration facade. MatchRecordRepository is injected as a private dependency and is the sole owner of durable DataStore access.

After the separately authorized extraction:
- MatchBackend must not call DataStoreService:GetDataStore, GetAsync or UpdateAsync directly.
- MatchBackend must not construct durable record keys; this is now satisfied.
- MatchBackend must not implement record transforms; this remains a target requirement because current Phase A passes transform callbacks to the repository adapter.
- MatchBackend delegates durable reads/writes to MatchRecordRepository; orchestration and transform definitions remain in MatchBackend for compatibility in this first extraction.
- MatchCoordinator and MatchArrivalService continue to call MatchBackend public methods; neither receives repository access.
- The repository serializes same-LobbyId reads/writes in one process. Ordered retry, RecordRevision checks, transform relocation and unknown-write reconciliation remain outstanding; cross-server atomicity continues to rely on DataStore UpdateAsync.

### Phase A compatibility requirement

The first extraction preserves `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and the current record shape. No dual-writes, second store, shadow repository or destructive key migration. Existing MatchBackend public method signatures remain stable unless a separate API version is approved.

### Phase B remains separate

The attempt-index/MatchId-record design in MatchRecordRepository v1.0 is not part of Phase A. It requires separate owner approval, a staged-write recovery plan, legacy compatibility, rollback and retention decisions.

### Launch uncertainty and event correlation

- Introduce a durable LaunchAttemptId before invoking TeleportAsync.
- Correlate TeleportInitFailed using its TeleportOptions argument and the exact per-player attempt identity.
- A thrown TeleportAsync or failed DataStore response is an unknown outcome unless authoritative evidence proves otherwise.
- LaunchUnknown/Pending never permits an automatic full-group relaunch.
- ArrivalVerified is monotonic; aggregate failure requires a durable reconciliation barrier.
- Per-player retry preserves MatchId, TransferId and ReservedServerId while assigning a new PlayerTransferAttemptId.

For legacy records that lack StartAttemptId/TransferId, do not invent a destructive migration. Preserve and read them through the compatibility layer until an approved migration plan exists.

No source implementation, tests or runtime verification are implied.


---

## Exact transfer tuple and state addendum — proposed 1.3

**Status:** Proposed; owner approval pending.

The public facade must distinguish the following aggregate outcomes: Prepared, LaunchClaimed, LaunchUnknown, Launched, Partial, Completed, FailedAll and RecoveryRequired. Existing source states are not equivalent to this full vocabulary.

ReconcileTransfer returns a strict status/snapshot/reason tuple:
- Completed, snapshot, nil
- NotLaunched, snapshot, nil — only when durable evidence proves no launch claim/invocation could have occurred
- Launched, snapshot, nil
- Partial, snapshot, nil
- Pending, snapshotOrNil, reason — includes LaunchUnknown and unresolved recovery
- FailedAll, snapshot, nil — only after a durable all-current-attempts-failed barrier

RetryFailedPlayers may retry only a player with a durable definitive failure for the exact current PlayerTransferAttemptId and no ArrivalVerified fact. Aggregate Pending/LaunchUnknown is never sufficient retry evidence. Per-player retry preserves MatchId, TransferId and ReservedServerId and creates a new PlayerTransferAttemptId.

RecordArrival persists an attempt-scoped arrival envelope and returns Accepted/DuplicateAccepted/Pending/Rejected. ArrivalVerified is monotonic. GetMatchRecord returns a sanitized authoritative snapshot and distinguishes Pending, confirmed NotFound, Conflict and UnsupportedSchema.

TeleportInitFailed must be correlated with its TeleportOptions argument and exact per-player attempt identity. Stale events are diagnostic-only. A thrown TeleportAsync or failed DataStore response remains uncertain until durable evidence resolves it.

See [[../Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] for the full tuple proposal and source gaps.


---

## Source reconciliation addendum — 2026-12-26

Current source stores one transfer record per LobbyId in AFTERLIFE_MatchTransfers_v1 (L_<LobbyId>) with schema Version=1, MatchId, StartToken, ReservedServerId, MapId, roster, arrivals, failures, retry leases and launch attempts. Launch claims Prepared/NotLaunched as LaunchRequested before TeleportAsync. ReconcileTransfer treats LaunchRequested as Pending; RetryFailedPlayers only accepts Launched/Pending. There is no lease/owner-generation protocol to recover a crashed LaunchRequested claimant safely. Do not reset this state on timeout alone because transport may already have occurred. This is a blocking recovery gap.

Additional source gaps: no schema migration dispatch, MapVersion/content hash, immutable attempt history, durable retry owner fencing, global pending-record index, or explicit terminal per-player transfer states. TeleportInitFailed correlation is process-local through _activeByUserId. RetryLimitReached can leave other participants unresolved. A post-TeleportAsync persistence failure can also leave LaunchRequested ambiguous.

Target design requires a safe transport invocation journal, durable startup reconciliation, per-player transfer ledger, owner/generation-fenced leases, and explicit partial/retry-exhaustion/operator-resolution policies. Preserve the current record schema until migration is approved; do not invent a timeout recovery.


## Owner approval reconciliation — OD-001–OD-007 and OD-060 — 27 December 2026

The owner-approved transfer policy is governed by OD-001–OD-007 and OD-060. MatchBackend is the only public transfer-persistence facade; MatchRecordRepository is its private sole durable writer. Phase A preserves the existing `AFTERLIFE_MatchTransfers_v1` store, `L_<LobbyId>` key and caller behavior, with no dual writer or unapproved schema migration. LaunchUnknown is never treated as NotLaunched without authoritative evidence; automatic duplicate group relaunch is prohibited. Preserve the exact intended roster, retry only the exact player attempt with definitive eligible failure evidence, preserve unresolved records, and support the 1+1 start floor plus scale-up beyond it. Exact method tuples, facade return-shape compatibility and source conformance remain to be reconciled; maximum population, role ratio, additional-controller policy and numeric retry/retention values remain TBD.


## OD policy crosswalk — approved transfer baseline — 27 December 2026

OD-001–OD-007 and OD-060 approve the transfer policy baseline. MatchBackend is the only public transfer-persistence facade; MatchRecordRepository is its private sole durable writer. Phase A preserves the existing `AFTERLIFE_MatchTransfers_v1` store, `L_<LobbyId>` key and caller behavior, with no dual writer or unapproved schema migration. LaunchUnknown is never treated as NotLaunched without authoritative evidence; automatic duplicate group relaunch is prohibited. Preserve the exact intended roster, retry only the exact player attempt with definitive eligible failure evidence, preserve unresolved records, and support the 1+1 start floor plus scale-up beyond it. Exact method tuples, facade return-shape compatibility and source conformance remain to be reconciled; maximum population, role ratio, additional-controller policy and numeric retry/retention values remain TBD.


## Canonical source Phase A extraction update — 27 December 2026

The canonical vault source now contains `src/server/Services/MatchRecordRepository.lua`. Both WaitingRoomBootstrap and MatchPlaceBootstrap construct one repository instance and inject it into MatchBackend. MatchBackend no longer accepts DataStoreService, constructs the transfer store/key, or calls GetAsync/UpdateAsync directly. It delegates `_read` and `_write` to repository `Read(lobbyId)` and `Update(lobbyId, transform)` methods.

The repository preserves `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and the existing record schema. It serializes reads/writes per LobbyId within each server process. It does not add a second store, dual-write, attempt-index migration or MatchId-keyed records.

**Remaining Phase A gaps:** MatchBackend still defines the transform callbacks; the full repository operation API, ordered retry, stable RecordRevision, deterministic transform relocation, unknown-write recovery and exact attempt-correlated TeleportInitFailed semantics are not complete. No Luau parsing, automated tests, Studio execution, live DataStore/TeleportService exercise or playtest was run.


## OD-065 V2 composite facade source update — 27 December 2026

MatchBackend now requires the repository's private `ReadMatch`/`UpdateMatch` methods and the pure `CompositeMatchTransfer` helper. Added facade methods: `PrepareCompositeMatch`, `ClaimCompositeGroup`, `MarkCompositeGroupLaunched`, `MarkCompositeLaunchUnknown`, `LaunchCompositeGroup`, `RecordCompositeArrival`, `RecordCompositeDefinitiveFailure`, and `GetCompositeMatchRecord`.

`LaunchCompositeGroup` validates the durable source-group identity against the supplied Transferring snapshot, claims the exact group and per-player attempt IDs before TeleportAsync, sends MatchId/GroupId/attempt correlation data, and marks uncertain outcomes LaunchUnknown rather than replaying the whole group. MatchArrivalService calls only MatchBackend for composite admission.

**Integration boundary:** there is not yet a durable global queue/outbox that creates these complete allocations and invokes each source server. MatchCoordinator does not yet drive composite completion back into every source LobbyService. This code is source-present, not end-to-end operational or verified. Legacy V1 methods remain unchanged.


## OD-065 composite facade and dispatch addendum — 27 December 2026

The current source methods include `PrepareCompositeMatch`, `ClaimCompositeGroup`, `MarkCompositeGroupLaunched`, `MarkCompositeLaunchUnknown`, `LaunchCompositeGroup`, `RecordCompositeArrival`, `RecordCompositeDefinitiveFailure`, `ReconcileCompositeTransfer` and `GetCompositeMatchRecord`. `LaunchCompositeGroup` is fenced to the current LobbyPlace/JobId, validates exact source lobby revision, StartToken, map and full ready member snapshot, then persists exact player attempts before TeleportAsync. TeleportInitFailed uses its documented fifth `teleportOptions` argument and `GetTeleportData()` to correlate the exact attempt. Uncertain results remain LaunchUnknown. MatchCoordinator completes each local source lobby only after the composite record reaches Completed.

The global durable queue/outbox worker and MatchPlace gameplay runtime remain missing. No runtime or Studio verification has been performed.
