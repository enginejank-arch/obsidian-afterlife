# Ruined Season — P0-A MatchBackend, MatchRecordRepository and Transfer Contract Reconciliation

**Date:** 26 December 2026  
**Status:** Proposed contract reconciliation; owner approval pending  
**Source baseline:** `enginejank-arch/Afterlife` · `main`  
**Vault target:** `enginejank-arch/obsidian-afterlife` · `main`  
**Execution boundary:** Vault-only design/documentation. No game-source edits, tests, Studio execution, publishing, deployment or playtesting.

## 1. Decision summary

The source and Vault currently disagree about durable transfer persistence ownership.

**Proposed target boundary:**
- MatchBackend remains the stable public orchestration facade.
- MatchRecordRepository becomes the sole durable DataStore owner and writer.
- MatchCoordinator calls MatchBackend for preparation, launch, reconciliation and recovery.
- MatchArrivalService calls narrow MatchBackend methods for arrival recording and match-record lookup; it does not access the repository directly.
- MatchBackend does not construct DataStores, build keys, run GetAsync/UpdateAsync transforms or maintain a second persistence path after extraction.

This preserves the current source call graph and avoids two public paths to the same durable record. It is a proposal, not an owner-approved implementation decision.

## 2. Exact current source facts

Static inspection of `src/server/Services/MatchBackend.lua` confirms:

1. Constructor requires TeleportService, Players, HttpService, DataStoreService and Config.
2. MatchBackend directly opens `AFTERLIFE_MatchTransfers_v1`.
3. It builds the durable key as `L_<LobbyId>`.
4. Private `_read` calls GetAsync; private `_write` calls UpdateAsync directly.
5. No per-key FIFO queue or ordered retry wrapper exists in this module.
6. PrepareMatch generates MatchId and ReservedServerId, but the current record has no StartAttemptId or TransferId.
7. One mutable transfer record is retained per LobbyId; a later start can replace a previous terminal record.
8. TeleportInitFailed is connected with four callback parameters; the fifth TeleportOptions argument is ignored.
9. Failure correlation uses the process-local `_activeByUserId` map.
10. TeleportData currently contains MatchId and LobbyId only.
11. Launch state includes Prepared, LaunchRequested, Pending, Launched, NotLaunched and Completed.
12. A crash after LaunchRequested can leave an ambiguous launch state.
13. Aggregate all-failed handling may move the record to NotLaunched while a late arrival can still be possible.
14. RecordArrival performs its own UpdateAsync and accepts LaunchRequested, Launched or Pending.
15. MatchBackend exposes RecordArrival and GetMatchRecord; MatchArrivalService calls those facade methods.

These are static source observations. No runtime defect was reproduced and no test was run.

## 3. Contract/source conflict matrix

| Area | Current source | Current Vault contract/design | Reconciliation |
|---|---|---|---|
| Persistence owner | MatchBackend directly owns DataStore/key/transforms | MatchRecordRepository v1.0 is sole writer; MatchBackend v1.1 requires it | Keep facade; extract persistence behind repository |
| MatchArrival dependency | MatchArrivalService calls MatchBackend:RecordArrival/GetMatchRecord | MatchArrivalService v1.0 lists MatchRecordRepository dependency | Change contract to depend on MatchBackend facade only |
| Durable key | One `L_<LobbyId>` record in AFTERLIFE_MatchTransfers_v1 | Repository v1.0 describes attempt index plus MatchId record | Phase A preserves existing key/schema; Phase B is a separate migration |
| Prepared identity | MatchId + ReservedServerId; no StartAttemptId/TransferId | Contracts require StartAttemptId and TransferId | Add fields only through compatibility-preserving schema evolution; define deterministic/recoverable migration before source use |
| Launch state | LaunchRequested can mean claim made, call in flight, or crash before call | Research/85 proposes LaunchClaimed/LaunchUnknown | Use explicit ambiguity; never replay full launch automatically |
| Teleport failure | Four-arg callback; UserId map only | Research/85 requires exact attempt correlation from TeleportOptions | Add fifth event argument and match exact attempt IDs |
| TeleportData | MatchId + LobbyId | Contracts expect richer correlation fields | Add non-secret correlation only; never use TeleportData as authorization |
| Arrival/failure race | Aggregate failure may write NotLaunched; late arrival rejected | Research/85 requires monotonic arrival | Per-player arrival is monotonic; aggregate failure requires reconciliation barrier |
| Record history | New terminal record may be replaced on LobbyId reuse | Research/85 proposes immutable attempt history | Do not migrate keys in Phase A; Phase B requires separate owner approval |
| Retention | No final archival policy | Repository contract leaves duration open | Preserve unresolved records; no duration invented |

## 4. Phase A — compatibility-preserving single-writer extraction

This is the recommended first migration because it changes persistence ownership without changing current durable identity or caller-visible prepared-match shape.

### 4.1 Repository responsibilities

MatchRecordRepository owns:
- `AFTERLIFE_MatchTransfers_v1` acquisition;
- legacy key builder `L_<LobbyId>`;
- current record schema read/validation;
- deterministic UpdateAsync transforms;
- expected revision and monotonic RecordRevision where added compatibly;
- per-key FIFO queue;
- bounded retry with jitter inside the same queued operation;
- safe reads and post-error outcome reconciliation;
- schema compatibility and archive interface;
- all durable arrival/failure/launch mutations.

Repository does not own TeleportAsync, Player instances, lobby state, admission policy, MatchService or client communication.

### 4.2 MatchBackend responsibilities after extraction

MatchBackend remains responsible for:
- validating caller/player/config and authoritative lobby snapshot;
- generating proposed server identities once per start attempt;
- calling repository public methods;
- constructing TeleportOptions and invoking TeleportAsync;
- translating TeleportInitFailed into exact per-player repository operations;
- deriving aggregate transfer status from repository snapshots;
- returning stable status tuples to MatchCoordinator and MatchArrivalService.

It must not call DataStoreService or construct a record key.

### 4.3 MatchArrivalService responsibilities

MatchArrivalService:
- reads Player:GetJoinData() on the server;
- validates SourceGameId/SourcePlaceId, destination PlaceId and current reserved-server identity;
- validates correlation fields as untrusted lookup hints;
- calls MatchBackend:GetMatchRecord / RecordArrival (or a renamed narrow facade method) only;
- remains Pending when durable state is unavailable or uncertain;
- admits only after durable arrival acceptance;
- emits RosterCompleted only from the agreed durable roster completion condition.

It does not import MatchRecordRepository or mutate records directly.

### 4.4 No dual writer

The migration is an extraction, not a parallel rollout:
- one repository instance per server process;
- one configured store/key/schema;
- no MatchBackend direct DataStore calls after the extraction is integrated;
- no direct MatchArrivalService repository writes;
- no old/new dual writes;
- no shadow writer;
- no silent fallback to a second store.

The current source remains unchanged in this design-only phase.

## 5. Phase A record compatibility

Preserve:
- store name `AFTERLIFE_MatchTransfers_v1`;
- key format `L_<LobbyId>`;
- current record fields and existing values;
- existing MatchId and ReservedServerId;
- current MatchBackend public methods used by MatchCoordinator/MatchArrivalService.

A compatibility adapter may expose canonical repository snapshots without rewriting the durable record on read. Add optional schema/version/revision fields only through an explicitly compatible transform and preserve unknown fields.

Do not require StartAttemptId/TransferId in legacy records until a migration strategy exists. For new attempts, these fields can be introduced in a versioned record update after approval. Do not fabricate identifiers for old records unless a deterministic, collision-safe derivation is explicitly approved and documented.

## 6. Phase B — attempt history and indexed lookup (separate approval)

The existing Repository v1.0 contract describes a two-key attempt-index/match-record staged commit. Research/85 proposes immutable MatchId attempt records and a LobbyId pointer.

These are competing schema designs, not automatically interchangeable. They both require explicit recovery for non-atomic multi-key writes.

Candidate B1:
- immutable match attempt record keyed by MatchId;
- LobbyId pointer with CurrentMatchId, StartToken binding and PointerRevision;
- write attempt record first, then commit pointer;
- orphan Prepared attempt cannot launch until pointer is committed;
- old LobbyId record remains read-only until an approved migration cutoff.

Candidate B2:
- one LobbyId key containing bounded immutable attempt history;
- avoids multi-key pointer staging but risks record growth and compaction complexity.

Do not select B1 or B2 without owner approval, value-size analysis, migration/rollback plan, recovery enumeration and retention decision. Do not implement both.

## 7. Transfer identity and event correlation

### 7.1 Canonical identity proposal

For new schema:
- LobbyId: source lobby.
- StartToken: secret source-side authorization token; never persisted in plaintext or exposed to clients.
- StartAttemptId: stable start attempt identity.
- MatchId: match identity.
- TransferId: transfer operation identity.
- LaunchAttemptId: one group launch claim.
- PlayerTransferAttemptId: one player's initial/retry attempt.
- RecordRevision: monotonic durable revision.

StartAttemptId/MatchId/TransferId remain stable for the same `(LobbyId, StartToken)`. A new per-player retry gets a new PlayerTransferAttemptId but preserves MatchId, TransferId and ReservedServerId.

### 7.2 TeleportInitFailed

Roblox TeleportService documents TeleportInitFailed's TeleportOptions event argument and fires once per player when a group teleport fails. The event options object is a retry-populated object, not necessarily the same instance passed to TeleportAsync.

The source handler must use the fifth argument's GetTeleportData() and destination fields to correlate:
- exact Player instance/UserId;
- destination PlaceId;
- MatchId, LobbyId and non-secret StartAttemptId/TransferId;
- LaunchAttemptId and PlayerTransferAttemptId.

A stale/mismatched event is diagnostic-only and must not mutate the current attempt. Never correlate only by UserId or process-local active map.

### 7.3 TeleportData trust boundary

TeleportData is visible to clients and is not encrypted. It may carry non-secret correlation hints only. Destination authorization comes from durable repository state plus server-observed source place, current PlaceId, current PrivateServerId/ReservedServerId and roster membership. Never put StartToken, credentials, private keys or profile payloads in TeleportData.

## 8. Launch uncertainty state machine

Proposed aggregate lifecycle:
- Prepared
- LaunchClaimed
- LaunchUnknown
- Launched
- PartiallyArrived
- Completed
- FailedAll
- RecoveryRequired
- Cancelled (only through guarded pre-launch/approved recovery path)

Proposed per-player lifecycle:
- NotAttempted
- AttemptClaimed
- TeleportRequested
- ArrivalVerified
- InitFailed
- RetryEligible
- RetryClaimed
- RetryExhausted

Invariants:
1. Claim one LaunchAttemptId durably before invoking TeleportAsync.
2. Never assume a thrown call means no side effect.
3. LaunchUnknown/Pending is not permission to launch the group again.
4. Verified arrivals are monotonic facts.
5. A failure event only applies to its exact PlayerTransferAttemptId.
6. A late arrival cannot be rejected solely because an aggregate all-failed candidate was observed.
7. FailedAll requires a durable reconciliation barrier proving all exact current player attempts failed and no arrival was recorded.
8. Retry only a definitively failed player, with a new PlayerTransferAttemptId, same match/transfer/reserved server.
9. TeleportAsync success means request accepted, not every player arrived.
10. Completed requires the approved roster completion policy; partial arrival is never Completed.

The exact partial-roster policy, maximum wait/retry age, abort/individual-retry policy and operator escalation remain owner decisions.

## 9. Repository mutation semantics and exact tuples

All durable operations are serialized by key. Each operation has:
- stable operation identity;
- expected RecordRevision;
- canonical payload fingerprint;
- deterministic, non-yielding UpdateAsync transform;
- original outcome replay for duplicates;
- retry/backoff inside the same key queue;
- post-error verification when commit outcome is unknown.

Proposed repository result envelope:
`status, recordOrNil, reasonOrNil`

Statuses:
- Created / Existing — attempt creation success;
- Success / AlreadyApplied — idempotent transition success;
- Pending — staged/unknown outcome;
- Conflict — identity, revision or payload mismatch;
- Rejected — definitive policy/validation failure;
- NotFound — only after authoritative confirmed absence;
- Unavailable — service/budget unavailable;
- UnsupportedSchema — unsafe version.

A DataStore timeout or exception is not NotFound. A failed UpdateAsync response can leave write outcome unknown; verify the key without cache before deciding whether to replay. The UpdateAsync transform must not yield and may be invoked multiple times. Per-key retries must not overtake newer operations.

## 10. Official Roblox platform evidence

- TeleportAsync is server-only and supports group transfer with TeleportOptions: [TeleportService](https://create.roblox.com/docs/reference/engine/classes/TeleportService).
- ReservedServerId is a developer-supplied GUID; reuse routes later teleports to the same reserved server: [TeleportOptions](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions) and [Teleport between places](https://create.roblox.com/docs/projects/teleport).
- TeleportInitFailed supplies the failed player's TeleportOptions and fires once per player for group failures: [TeleportService](https://create.roblox.com/docs/reference/engine/classes/TeleportService).
- TeleportData is visible to clients and not encrypted; it is not a secure authorization channel: [Teleport between places](https://create.roblox.com/docs/projects/teleport).
- UpdateAsync transforms cannot yield and may be called repeatedly: [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) and [GlobalDataStore](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore).
- Per-key retries should remain ordered; transient retries need bounded exponential backoff with jitter: [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices).
- A failed write response does not prove the backend did not commit; a follow-up uncached read may be needed: [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits).
- Roblox's player-data example processes retries in order per key: [Implement player data and purchasing systems](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

## 11. Future ideas

- Transfer incident timeline from StartAttemptId through each player attempt, arrival, result and return.
- Read-only operator view for LaunchUnknown/Partial without secret token exposure.
- Compatibility adapter that projects legacy records into the canonical domain envelope.
- Record schema linter for required fields, status transitions and revision increments.
- Repository queue telemetry for depth, oldest age, retry count and unknown outcome count.
- Safe terminal archive with unresolved-transfer quarantine.
- Contract/source drift report comparing MatchBackend public methods with API contract signatures.

## 12. Owner decisions still open

- Confirm MatchBackend facade-only public boundary for MatchArrivalService.
- Approve Phase A extraction preserving current key/schema.
- Choose Phase B B1 attempt index/pointer or B2 bounded embedded history, or defer both.
- Approve schema migration and old-record compatibility window.
- Approve per-player retry versus whole-match abort policy.
- Approve partial-roster start/return behavior.
- Approve retry age, reconciliation horizon, queue capacity and retention/archive period.
- Approve operational escalation/owner support workflow.

No decision above is silently selected on the owner's behalf.

## 13. Status

- [x] Exact current MatchBackend persistence/key/callback behavior statically reviewed.
- [x] MatchArrivalService current facade call path recorded.
- [x] Vault contract/source dependency conflict identified.
- [x] Phase A facade-preserving single-writer extraction specified.
- [x] Phase B attempt-history alternatives separated from Phase A.
- [x] Attempt identity, event correlation and TeleportData trust boundary specified.
- [x] LaunchUnknown and monotonic per-player arrival semantics specified.
- [x] Official Roblox platform references refreshed.
- [ ] Owner approval of facade/repository boundary.
- [ ] Owner approval of migration phase and policy values.
- [x] MatchBackend, MatchRecordRepository and MatchArrivalService contract text aligned to the facade-only public boundary.
- [ ] Owner approval of those contracts and the migration phase/policy values.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No game source files were changed. No tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Exact tuple follow-on

See [[2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] for the detailed public result tuple proposal, current source return shapes, explicit Partial/LaunchUnknown state distinction, exact retry eligibility, arrival envelopes and MatchPlace event-order requirements. The current source is not yet aligned; no implementation was performed.


## Canonical Phase A source implementation update — 27 December 2026

The approved facade/repository boundary is now partially implemented in canonical source:
- Added `src/server/Services/MatchRecordRepository.lua` as a private dependency of MatchBackend.
- Both WaitingRoomBootstrap and MatchPlaceBootstrap construct/inject one repository instance and destroy it after MatchBackend.
- MatchRecordRepository owns `AFTERLIFE_MatchTransfers_v1`, the `L_<LobbyId>` key builder, GetAsync/UpdateAsync and same-LobbyId in-process FIFO serialization.
- MatchBackend no longer requires DataStoreService, constructs durable keys or calls DataStore directly. Public MatchBackend caller methods remain unchanged.
- Existing store name, key prefix and record schema are preserved; no dual-write or Phase B migration was introduced.

**Not yet complete:** MatchBackend still defines and passes UpdateAsync transform callbacks; repository named transition methods, ordered retry, stable RecordRevision, deterministic transform relocation, exact TeleportOptions attempt correlation, LaunchUnknown/Partial/FailedAll semantics and process-restart recovery remain open. The adapter's private constructor currently requires DataStoreService only; the broader proposed Config/Clock/metrics contract needs a separate source/contract reconciliation.

No Luau parser, tests, Studio session, live DataStore/TeleportService exercise or playtest was run.

## Third-pass platform behavior and test-mode correction — 27 December 2026

The transfer identity proposal in §7 already requires the fifth TeleportInitFailed argument and per-player attempt IDs. The current Roblox docs add these specific implementation constraints:

- TeleportInitFailed fires once for each player who failed in a group teleport, not once for the group. It supplies a retry-ready TeleportOptions object; this may be a new instance containing the exact destination route. The source coordinator must correlate each callback independently and inspect GetTeleportData plus route fields from that fifth argument.
- A synchronous TeleportAsync pcall failure and a later TeleportInitFailed event are separate failure surfaces. Both must enter the same attempt ledger without duplicate retrying.
- Only the failed player may be considered for per-player retry. Keep MatchId/TransferId/ReservedServerId and create a new PlayerTransferAttemptId. Do not re-send players with monotonic ArrivalVerified.
- Roblox's TeleportAsync maximum is 50 players per call; validate this in a reusable helper even though Afterlife's approved V1 roster is currently smaller.
- TeleportData is visible and unencrypted; use only permitted primitive/value/table data and non-secret correlation hints. Destination admission must consult the durable MatchRecord and exact roster, map/version, source place and attempt state.
- Only one routing field may be set in TeleportOptions. ReservedServerId, destination PrivateServerId, JobId, legacy ReservedServerAccessCode and VipServerId are different identifiers. Never substitute JobId for the reserved destination identity.
- Studio Test mode leaves JobId and PrivateServerId empty; Team Test makes every server appear private, even when testing a public route. ReservedServerId can differ from PrivateServerId in Team Test. Reuse the original ReservedServerId, not the Team Test PrivateServerId.
- Studio teleport testing supports TeleportAsync only and requires the source/destination places to share the same GameId. A Team Test result is not a production reserved-server verification.

Additional regression scenarios are listed in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17. Do not replace the current unknown-outcome/reconciliation rules with a generic retry loop.
