Ruined Season — MatchRecordRepository API Contract

Module: MatchRecordRepository.lua
System: Shared durable match records
Version: 1.0
Status: Phase A private adapter implemented; full target contract and runtime verification pending
Depends on: Roblox DataStoreService

**Current source boundary:** MatchRecordRepository is a private persistence dependency of MatchBackend. Both bootstraps construct/inject it; MatchCoordinator and MatchArrivalService call the MatchBackend facade and do not access this repository directly. The repository now owns the legacy transfer store, L_<LobbyId> key, GetAsync/UpdateAsync calls and same-LobbyId in-process FIFO. Full repository-owned transform semantics and retry/revision recovery remain incomplete.

---

1. Purpose

"MatchRecordRepository" is the sole persistence boundary for durable match preparation, transfer, arrival and completion records shared by LobbyPlace and MatchPlace.

It provides a stable API over DataStoreService behind MatchBackend so no caller independently defines record keys, schemas or mutation semantics. MatchArrivalService and MatchCoordinator use MatchBackend's public facade; only MatchBackend calls this repository.

It owns durable record storage and concurrency-safe transitions. It does not own teleport initiation, lobby membership, player admission policy, gameplay state, rewards or client communication.

---

2. Ownership

MatchRecordRepository owns:

- DataStore names and configured scopes.
- Durable record key construction.
- Match record schema and version.
- Attempt-to-match index.
- Concurrency-safe record transitions.
- Per-player transfer and arrival state.
- Durable recovery enumeration.
- Record migration and retention interfaces.

MatchBackend owns:

- Preparation orchestration.
- Transfer launch orchestration.
- Transfer reconciliation decisions.
- Calling repository methods.
- Deriving roster-level transfer status.

MatchArrivalService owns:

- Validating destination joins.
- Requesting durable arrival validation and recording.
- Returning sanitized admission decisions.

No other module may directly mutate match records.

---

3. Constructor

"MatchRecordRepository.new(dependencies)"

Required dependencies:

- "DataStoreService"
- "Config"
- "Clock"

Optional dependencies:

- "Logger"
- "Metrics"

Requirements:

- Validate the configured DataStore name and scope.
- Validate schema version.
- Validate the key builder.
- Validate the clock.
- Reject missing or incompatible configuration.
- Do not silently fall back to MemoryStore as the durable store.
- Do not store credentials or player profile payloads in match records.
- Never log raw StartToken values or internal key material.

The same logical schema and key configuration must be used by LobbyPlace and MatchPlace.

---

4. Durable Record Model

A match record must contain:

Field| Type| Purpose
"SchemaVersion"| integer| Record schema version
"MatchId"| string| Unique match identifier
"LobbyId"| string| Origin lobby identifier
"AttemptKey"| string| Opaque server-only idempotency index
"StartAttemptId"| string| Unique start-attempt correlation identifier
"TransferId"| string| Unique transfer operation identifier
"PlaceId"| integer| Approved destination place
"ReservedServerId"| string| Server-generated reserved destination ID
"MapId"| string| Approved map identifier
"RosterUserIds"| array| Locked authoritative roster
"PreparationState"| string| Preparation lifecycle
"LaunchState"| string| Transfer launch lifecycle
"PlayerStates"| dictionary| Per-UserId transfer/arrival state
"RecordRevision"| integer| Monotonically increasing record revision
"CreatedAt"| number| Creation timestamp
"UpdatedAt"| number| Last committed update timestamp
"CompletedAt"| number or nil| Completion timestamp, if finalized

Do not store Player instances, RemoteEvent references, functions, client payloads, StartToken plaintext, reserved access codes or profile data in the record.

The AttemptKey must be deterministic for the exact (LobbyId, StartToken) pair, collision-safe, valid for configured DataStore key constraints, and never truncated in a way that can merge two attempts. It is server-only and must never be logged or sent to clients.

---

5. Attempt Index and Match Record Consistency

The repository must support both source-side idempotency lookup by (LobbyId, StartToken) and destination-side lookup by MatchId.

These are two lookup paths and DataStore does not provide a transaction spanning multiple keys. The repository must therefore use an explicit recoverable staged-commit protocol.

Required conceptual sequence:

1. Derive the opaque AttemptKey from LobbyId and StartToken.
2. Create or recover the attempt index using concurrency-safe UpdateAsync semantics.
3. The attempt index stores the canonical StartAttemptId, MatchId, TransferId, schema version, and a recoverable preparation seed. MatchBackend generates StartAttemptId for the first attempt; the repository preserves that canonical value on retries.
4. Create or recover the match record keyed by MatchId.
5. Validate that the match record exactly matches the attempt index.
6. Mark the attempt index Committed.
7. Only a Committed attempt index plus a valid match record is considered Prepared and eligible for transfer launch or destination admission.

Recovery rules:

- If the attempt index is Preparing and the match record is missing, a retry repairs the same MatchId using the stored preparation seed.
- If the match record exists but the attempt index is not Committed, reconcile and commit the same attempt; never create a second MatchId.
- If either side conflicts, return Conflict/Pending and preserve both records for operator investigation.
- Destination arrival lookup must return Pending while the index/record pair is incomplete.
- A malformed or mismatched index must never authorize launch or admission.

This is a logical consistency protocol, not a claim that Roblox DataStore provides a multi-key transaction.

---

6. Public API

"CreateOrGetAttempt(lobbyId, startToken, proposedRecord)"

Creates or recovers the canonical attempt and its match record.

Returns:

- "Created", record, nil
- "Existing", record, nil
- "Pending", nil, reason
- "Conflict", nil, reason
- "Rejected", nil, reason

The same lobby/start-token pair must always resolve to the same MatchId and TransferId.

"GetByAttempt(lobbyId, startToken)"

Returns the canonical record for source-side reconciliation.

"GetByMatchId(matchId)"

Returns the canonical record for trusted internal lookup.

"GetMatchForArrival(matchId, transferId)"

Returns the canonical record only when the attempt index is Committed, the match record is valid, and MatchId/TransferId match exactly. It must return Pending while the staged commit is incomplete and Conflict for mismatched identifiers. This is the destination admission lookup used by MatchArrivalService.

"ClaimLaunch(matchId, transferId, expectedRevision)"

Atomically claims the launch transition only when the record and transfer identifiers match and the state permits launch.

"RecordPlayerTransferState(matchId, transferId, userId, playerState, metadata)"

Records a source-side per-player transfer state idempotently.

"RecordArrival(matchId, transferId, userId, destinationIdentity, sourcePlaceId)"

Atomically records an arrival only when:
- MatchId and TransferId match.
- UserId is in the authoritative roster.
- Destination PlaceId and ReservedServerId match.
- SourcePlaceId is approved.
- The transfer state permits arrival.

"FinalizeTransfer(matchId, transferId, expectedRevision, completionPolicy)"

Finalizes the roster transfer only when the approved completion policy is satisfied.

"GetRecoverableAttempts(cursor, pageSize)"

Provides bounded enumeration of recoverable attempt records for coordinator/backend restart reconciliation. It must use a durable index and cursor semantics; it must not rely on MemoryStore-only discovery.

"Destroy()"

Releases repository-owned resources. It must not delete durable records.

---

7. Concurrency and Update Semantics

All durable state transitions must use concurrency-safe DataStore update semantics.

Requirements:

- Use UpdateAsync-style compare/validate/commit behavior for shared records.
- Update callbacks must be deterministic and side-effect free because Roblox may re-run them.
- Never yield, call external services, fire events, or mutate unrelated state inside a DataStore transform callback.
- Validate expected RecordRevision and current state before mutation.
- Increment RecordRevision exactly once per committed logical transition.
- Rejected transitions must not partially mutate the record.
- Duplicate same-state operations must return the existing result idempotently.
- Conflicting transitions must return a stable conflict/pending result.
- Transient service errors remain Pending/Unavailable, never definitive absence.
- Apply bounded retry and exponential backoff outside the transform callback.

---

8. State Transition Constraints

Preparation:
- Preparing → Prepared
- Preparing → Rejected only on definitive rejection
- Unknown outcomes remain Preparing/Pending

Launch:
- NotLaunched → LaunchClaimed → Initiated
- Initiated must not revert to NotLaunched because of timeout or exception.
- Per-player failure is recorded independently.
- A retry must reuse the same MatchId, TransferId and ReservedServerId.

Arrival:
- Unseen → Accepted
- Unseen → PendingRepository
- Unseen → Rejected
- Accepted → Accepted is idempotent
- Accepted must not be silently reassigned to a different MatchId/TransferId.

Completion:
- Prepared/Initiated/Partial → Completed only when the approved roster completion policy is satisfied.
- Completed is terminal for arrival/launch purposes.
- A timeout alone cannot produce Completed or NotLaunched.

The exact allowed partial-roster policy remains a project-owner decision.

---

9. DataStore and MemoryStore Boundary

DataStoreService is the durable record layer.

MemoryStoreService may be used by MatchBackend for:
- Short-lived reconciliation leases.
- Queue coordination.
- Temporary indexes.
- Work scheduling hints.

MemoryStore entries expire. They must never be the only evidence of preparation, launch, arrival or completion.

MessagingService may notify servers that a record changed, but the repository must always reread authoritative DataStore state before accepting a state transition. Message delivery is not guaranteed.

---

10. Schema Evolution

Every record has a SchemaVersion.

The repository must define:
- Supported current schema.
- Explicit migration functions.
- Backward-compatible read behavior where possible.
- Safe write behavior during migration.
- Unknown-version handling.
- Recovery for partially migrated records.

Unknown or malformed schema versions must fail closed for launch and admission. Do not silently reinterpret old records using new field meanings.

---

11. Retention, Cleanup and Privacy

DataStore records do not receive an automatic TTL equivalent to MemoryStore entries.

The repository must support an explicitly approved retention and archival policy for:
- Completed match records.
- Rejected preparations.
- Abandoned/uncertain transfers.
- Security and reconciliation history.

No retention duration is approved in this contract.

Cleanup must never delete an unresolved or partially arrived transfer record. Deletion requires a terminal state, retention eligibility and a recoverable audit decision.

Store only the minimum player identifiers and state needed for transfer integrity and support. Do not store chat, inventory, currency or unrelated profile data in match records.

---

12. Error Model

Stable repository outcomes:

- "NotFound" — definitive absence after authoritative lookup.
- "Pending" — transient service issue or staged record not yet committed.
- "Conflict" — mismatched attempt/index/record state.
- "Invalid" — malformed caller input.
- "UnsupportedSchema" — record schema cannot be safely interpreted.
- "Unavailable" — service or budget failure.
- "Success" — validated operation completed.

A DataStore timeout or exception must not be mapped to NotFound.

Internal details and raw DataStore errors must not be passed to clients.

---

13. Required Future Verification

Release requirements must eventually cover:

- Idempotent attempt creation.
- Concurrent duplicate attempt creation.
- Recovery between staged index and record writes.
- MatchId lookup from destination.
- Concurrent RecordRevision updates.
- Duplicate arrival writes.
- Conflicting arrival writes.
- Partial transfer state preservation.
- Restart recovery enumeration.
- Unsupported schema rejection.
- DataStore outage behavior.
- MemoryStore expiry without loss of durable truth.
- No secret leakage.
- Retention cleanup preserving unresolved records.

No tests were run during this design-only session.

---

14. Implementation Status

- [x] Repository ownership and API boundary designed.
- [x] Durable record schema proposed.
- [x] Attempt-index staged-commit recovery designed.
- [x] Concurrency and idempotency requirements documented.
- [x] MemoryStore/DataStore boundary documented.
- [x] Retention policy explicitly left for approval.
- [x] MatchBackend dependency updated to this contract.
- [x] MatchArrivalService has no direct MatchRecordRepository dependency; it calls MatchBackend facade methods.
- [x] Repository GetMatchForArrival/RecordArrival methods are internal to MatchBackend.
- [x] Phase A MatchRecordRepository Lua adapter authored and injected into both place bootstraps.
- [x] Existing store/key/schema preserved; MatchBackend no longer calls DataStoreService directly.
- [x] Same-LobbyId read/write FIFO added within each server process.
- [ ] Full repository operation API, transform ownership, ordered retry and revision/recovery semantics completed.
- [ ] Verification completed.
- [ ] Approved for production.

---

Ruined Season — Durable Match Records


---

## Source ownership reconciliation addendum — 2026-12-26 (historical pre-extraction finding)

The canonical Ruined Season Source Code snapshot inside the Obsidian vault does not contain a MatchRecordRepository module. MatchBackend currently constructs the `AFTERLIFE_MatchTransfers_v1` DataStore and owns record key construction, reads and UpdateAsync state transitions. This conflicts with the proposed contract above, which assigns durable storage ownership to MatchRecordRepository.

Exactly one durable record writer must exist. Proposed options for owner review:
- Keep MatchBackend as the current public orchestration API and introduce MatchRecordRepository as its private persistence dependency; or
- Narrow this contract and formally keep storage ownership inside MatchBackend.

Do not allow both modules to mutate the same keys or maintain separate schemas. If storage ownership is extracted, define schema/key migration, staged multi-key recovery and compatibility before source authoring. MatchResults and per-player return state must have an explicit relationship to transfer records without assuming cross-key DataStore transactions.

**Status:** Ownership decision open. This addendum records a source/contract mismatch; it does not silently change the approved contract or authorize implementation.


---

## Persistence ownership recommendation — 2026-12-26

Recommended architecture for owner approval: keep MatchBackend as the stable public orchestration facade used by MatchCoordinator and MatchArrivalService; make MatchRecordRepository its sole private persistence dependency and sole writer for the existing `AFTERLIFE_MatchTransfers_v1` records. Preserve the current schema/key contract until an explicit migration plan is approved.

This retains the existing caller-facing MatchBackend API while bringing durable record ownership into one repository boundary. MatchBackend may validate/coordinate/route, but it must not independently construct the DataStore, keys or UpdateAsync transitions once extraction is authorized. Do not dual-write, maintain parallel schemas or switch writers during an uncertain transfer. A migration must cover current record reads, staged-write recovery, revisions, restart recovery and compatibility.

This is a recommendation, not an owner-approved implementation decision. No source was changed.


---

## Source-aligned ownership and teleport attempt correlation — proposed revision 1.3 (2026-12-26)

Source Research/85 re-audits current MatchBackend and identifies:
- MatchBackend directly owns AFTERLIFE_MatchTransfers_v1, key L_{LobbyId} and UpdateAsync transitions despite this contract assigning persistence to MatchRecordRepository.
- MatchBackend has no per-key FIFO queue or ordered retry wrapper.
- One record per LobbyId can replace a previous terminal attempt.
- TeleportInitFailed connection ignores the documented TeleportOptions argument and correlates only through _activeByUserId[UserId].
- TeleportData currently includes MatchId/LobbyId only, not StartToken/LaunchAttemptId/PlayerTransferAttemptId.
- _recordTeleportFailure can set NotLaunched when all roster users appear failed; RecordArrival rejects NotLaunched, creating a late-arrival race.
- A process crash after LaunchRequested can leave unresolved Pending/LaunchRequested; RetryFailedPlayers accepts only Launched/Pending.

Recommendation remains: MatchBackend is the stable public facade; MatchRecordRepository is the sole private persistence writer. Phase A extracts existing L_ schema without behavior changes or dual-write. Phase B may migrate to MatchId attempt records plus LobbyId pointer through a staged protocol.

Per-player arrival/failure facts must be monotonic and scoped to exact attempt IDs. LaunchUnknown must never trigger blind full-group replay. TeleportInitFailed's TeleportOptions argument is the correlation source for the exact failed destination attempt; retry only that player using the same ReservedServerId and a new PlayerTransferAttemptId.

Official docs:
- https://create.roblox.com/docs/reference/engine/classes/TeleportService
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers

No implementation or testing performed.


---

## Contract reconciliation addendum — Phase A extraction and private API (proposed 1.1)

**Status:** Proposed clarification; owner approval pending.

MatchRecordRepository is a private persistence dependency of MatchBackend. It is not a public dependency of MatchCoordinator or MatchArrivalService.

### Phase A

- Preserve the existing `AFTERLIFE_MatchTransfers_v1` store, `L_<LobbyId>` key and legacy record shape.
- Extract existing read/modify/write behavior behind repository methods before introducing a new record-key scheme.
- Add a per-key FIFO queue and keep transient retries within the same queued operation.
- Keep UpdateAsync transforms deterministic, side-effect-free and non-yielding.
- Preserve unknown fields and legacy values on compatible updates.
- Do not create an attempt-index key, MatchId key or lobby pointer in this phase.
- Do not dual-write or migrate unresolved/partial records.

### Facade and consumer boundary

- MatchBackend is the only public facade for durable transfer operations.
- MatchBackend delegates to MatchRecordRepository.
- MatchArrivalService calls MatchBackend facade methods; it does not call the repository directly.
- MatchRecordRepository methods such as GetMatchForArrival/RecordArrival are internal to the facade boundary.

### Phase B

The existing staged attempt-index/match-record protocol remains a future schema option only. It must be reconciled with source Research/85's MatchId immutable attempt record plus LobbyId pointer alternative. Select one migration shape only after owner approval, size/recovery analysis and rollback planning.

### Record semantics

A durable record mutation must use an expected revision and stable operation identity. Duplicate same-payload operations return the original outcome; same identity with a changed payload returns Conflict. ArrivalVerified is monotonic and cannot be erased by a failure callback. Unknown write outcomes remain Pending until verified.

No source module, tests or runtime verification are implied.


---

## Exact attempt/arrival transition addendum — proposed 1.2

**Status:** Proposed; owner approval pending.

The repository's internal transition results must preserve per-player attempt identity and monotonic arrival facts.

- Every launch claim has LaunchAttemptId.
- Every player's initial/retry transfer has PlayerTransferAttemptId.
- Every accepted arrival has ArrivalAttemptId and actual destination identity.
- Every durable mutation validates expected RecordRevision and canonical operation payload.
- ArrivalVerified is monotonic and never erased by InitFailed.
- InitFailed applies only to the exact current PlayerTransferAttemptId.
- FailedAll requires a durable reconciliation barrier confirming every exact current player attempt failed and no arrival exists.
- LaunchUnknown cannot be silently rewritten to NotLaunched.
- Retry of one player preserves MatchId, TransferId and ReservedServerId and uses a new PlayerTransferAttemptId.

Repository internal aggregate results must distinguish Partial from Pending/LaunchUnknown and FailedAll. MatchBackend translates these into its public facade tuple. MatchArrivalService and MatchCoordinator do not call the repository directly.

See [[../Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]].


## Owner approval reconciliation — OD-001–OD-007 — 27 December 2026

OD-001–OD-007 approve the ownership and safety principles for this repository: MatchRecordRepository is MatchBackend's private sole durable writer; Phase A preserves the existing store/key/schema and caller behavior; no dual writer or unapproved migration; LaunchUnknown remains unresolved until exact attempt/arrival reconciliation; only exact current player attempts with definitive eligible failure may be retried; and unresolved records are retained until verified terminal reconciliation. This does not authorize direct repository access by MatchCoordinator or MatchArrivalService, nor does it approve an exact new schema/API tuple beyond the compatibility requirements. Contract signatures and source alignment remain open.


## OD policy crosswalk — approved repository boundary — 27 December 2026

OD-001–OD-007 approve the ownership and safety principles: MatchRecordRepository is MatchBackend's private sole durable writer; Phase A preserves the existing store/key/schema and caller behavior; no dual writer or unapproved migration; LaunchUnknown remains unresolved until exact attempt/arrival reconciliation; only exact current player attempts with definitive eligible failure may be retried; and unresolved records are retained until verified terminal reconciliation. This does not authorize direct repository access by MatchCoordinator or MatchArrivalService, nor does it approve an exact new schema/API tuple beyond compatibility requirements. Contract signatures and source alignment remain open.


## Canonical source Phase A implementation addendum — 27 December 2026

**Implemented source adapter:** `MatchRecordRepository.lua` is now a private MatchBackend dependency. Its current private Phase A API is:
- `Read(lobbyId) -> record, reason`
- `Update(lobbyId, transform) -> record, reason`

The repository acquires the existing `AFTERLIFE_MatchTransfers_v1` DataStore, constructs `L_<LobbyId>`, serializes reads/writes for that key within the process, and owns the actual GetAsync/UpdateAsync calls. WaitingRoomBootstrap and MatchPlaceBootstrap each construct and destroy the repository around MatchBackend. No other module receives repository access.

This is deliberately a compatibility extraction, not implementation of the full proposed attempt-index/MatchId record model. The existing schema/key/caller behavior is retained; no second store, dual-write, or destructive migration was introduced.

**Known gaps:** MatchBackend still supplies transformation callbacks; repository does not yet own named state-transition methods, RecordRevision, retry/backoff, attempt-specific teleport correlation or unknown-write recovery. The current local FIFO does not replace cross-server UpdateAsync atomicity and is not a shutdown drain coordinator. No tests, parser, Studio or live platform execution were run.


## Canonical Phase A repository source re-audit — 27 December 2026 (RS-PERSISTENCE-RESEARCH-008)

The vault source's Phase A extraction is present: MatchBackend receives MatchRecordRepository and no longer constructs the transfer DataStore directly. The repository preserves AFTERLIFE_MatchTransfers_v1, L_<LobbyId> and the legacy record shape. It serializes by LobbyId inside one server process, while UpdateAsync remains the cross-server atomic boundary.

Remaining implementation gaps are material: MatchBackend still supplies transform callbacks and domain transitions; repository operations do not yet provide the full named transition API, stable RecordRevision/expected-revision conflict contract, bounded ordered retries, cache-bypassing verification of unknown write outcomes, or durable attempt-specific teleport correlation. The local FIFO is not a cross-server lease and does not establish a shutdown drain.

Do not move direct durable writes to another service or add a second writer. Preserve Phase A storage identity while extracting repository-owned transition methods. MatchBackend remains the public facade; MatchRecordRepository remains its sole private durable writer; MatchCoordinator and MatchArrivalService call the facade only.

See [[Research/2026-12-27 Ruined Season Profile Lease Fencing Transfer Attempt Correlation and Cross-Repository Drift Audit]] for full detail.
