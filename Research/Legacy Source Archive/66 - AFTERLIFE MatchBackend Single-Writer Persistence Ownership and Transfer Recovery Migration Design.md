# 66 - AFTERLIFE MatchBackend Single-Writer Persistence Ownership and Transfer Recovery Migration Design

**Date:** 2026-12-26  
**Mode:** Read-only source audit, API-contract reconciliation and migration design.  
**Execution boundary:** No Lua implementation, tests, playtests, Roblox Studio/runtime execution, publishing or deployment.

## 1. Scope

This note advances P0 task 2: reconcile MatchBackend with MatchRecordRepository, establish one durable writer, and define safe migration/recovery without losing existing transfer truth.

Inspected:
- src/server/Services/MatchBackend.lua
- src/server/Services/MatchArrivalService.lua
- src/match/MatchPlaceBootstrap.server.lua
- API Contracts/MatchBackend and MatchRecordRepository
- Research/55 and Research/59

## 2. Current source facts

### 2.1 MatchBackend is currently the durable writer

MatchBackend.new obtains AFTERLIFE_MatchTransfers_v1 directly from DataStoreService. recordKey(lobbyId) produces L_<lobbyId>. _read uses GetAsync and _write calls UpdateAsync directly. MatchBackend owns record creation, key construction, record mutation and reads.

There is no tracked MatchRecordRepository Lua module. The vault contract currently assigns durable storage ownership to MatchRecordRepository, so the source and contract disagree.

### 2.2 One record per lobby is the current canonical shape

PrepareMatch writes one record under the lobby key. It returns an existing record for the same LobbyId + StartToken. A different attempt can replace a previous record only when the previous record is Rejected, Cancelled or Completed. The stored record contains MatchId, ReservedServerId, MapId, roster, arrivals, failure/retry maps, launch attempt count, state and timestamps.

This preserves one current attempt per lobby but does not provide an independent durable history of every prior attempt. Replacing a terminal record removes that record from the active key unless another archive exists.

### 2.3 Destination lookup depends on untrusted correlation metadata

TeleportData carries LobbyId and MatchId. MatchArrivalService validates SourcePlaceId and SourceGameId, then passes the LobbyId/MatchId and actual game.PrivateServerId to MatchBackend. The backend reads the lobby key and checks MatchId and ReservedServerId before recording arrival. TeleportData is therefore a lookup hint, not authorization; durable state and actual server identity remain the authority.

The current lookup requires LobbyId to be supplied. There is no MatchId-to-record index in source.

### 2.4 Launch has a conservative Pending state but failure events need reconciliation

LaunchTransfer durably claims LaunchRequested before calling TeleportAsync. If the call throws, it writes Pending. If the call returns, it writes Launched. A process crash or write failure between the external teleport call and the final durable write can leave LaunchRequested/Pending even when some players moved.

RetryFailedPlayers uses per-player retry leases and a local in-flight guard, but no single repository-level per-key operation queue is present. Multiple handlers can call _write for the same lobby record.

_recordTeleportFailure can set NotLaunched after all roster members have failure flags and no arrivals are yet recorded. RecordArrival accepts only LaunchRequested, Launched or Pending. A delayed arrival write racing with the final failure transition could therefore observe NotLaunched and be rejected. The arrival/failure race must be resolved by a monotonic state machine, not by assuming event listener order.

### 2.5 DataStore writes have no application-level reconciliation wrapper

_write maps an exception to Pending but does not perform bounded retry, read-after-unknown reconciliation or ordered retry orchestration. The caller must preserve the same operation identity and avoid generating a new match/reserved server after an uncertain result.

## 3. Ownership recommendation

Recommended stable boundary:
- MatchBackend remains the public orchestration facade used by MatchCoordinator and MatchArrivalService.
- MatchRecordRepository becomes MatchBackend's private persistence dependency and the sole owner of DataStoreService, key construction, schema normalization, UpdateAsync transitions, per-key queues, retry/reconciliation and archival.
- MatchBackend retains validation of Roblox Player/TeleportService context, ReservedServerId routing, TeleportAsync invocation and event-to-domain translation.
- MatchArrivalService remains the destination admission coordinator and never writes durable records directly.
- No second service may write the same records or duplicate the schema.

This preserves current caller-facing MatchBackend methods while correcting the ownership boundary. It is a recommendation, not an owner-approved source change.

## 4. Existing-record compatibility

Current store/key:
- Store: AFTERLIFE_MatchTransfers_v1
- Key: L_<LobbyId>
- Record version: 1
- Attempt identity: LobbyId + StartToken
- Match identity: MatchId
- Transfer destination identity: PlaceId + ReservedServerId

Migration must not switch to a new store or key format while old MatchPlace servers still depend on the old writer. The first repository release should be a behavior-preserving extraction:
1. Read and validate the existing V1 record shape.
2. Preserve the current store and L_<LobbyId> key as the compatibility source of truth.
3. Move all reads/writes behind the repository API.
4. Add explicit schema validation and monotonic RecordRevision to future writes.
5. Add per-lobby serialized operations and unknown-write reconciliation.
6. Preserve all existing state fields and idempotency behavior.
7. Do not dual-write old and new stores.

A later schema/key migration can be designed after the extracted repository is the only writer and legacy servers are drained.

## 5. Future multi-key index design

The existing lobby-key record is sufficient for compatibility but limits destination lookup and historical attempt retention. If later requirements justify an AttemptId and MatchId index, use a staged commit protocol because DataStore does not provide an atomic transaction across keys.

Candidate identities:
- AttemptId: server-generated GUID, stable for one accepted start attempt.
- MatchId: server-generated GUID, stable for one reserved match.
- TransferId: server-generated GUID, stable for one roster transfer.
- Lobby pointer: identifies the current attempt for a lobby without making the lobby ID the attempt ID.

Candidate records:
- Lobby pointer key -> current AttemptId and pointer revision.
- Attempt record key -> LobbyId, StartToken, AttemptId, MatchId, TransferId, state, roster revision and schema.
- Match index key -> AttemptId and destination lookup status.

Staged protocol:
1. Write an attempt record in Preparing state with all generated identities.
2. Write/update the MatchId index as Pending, referencing AttemptId.
3. Finalize the attempt record as Prepared with a monotonic revision.
4. Mark the MatchId index Committed only after the attempt record is durably readable and consistent.
5. Advance the lobby pointer to the committed attempt.
6. Destination GetMatchForArrival returns Pending for any incomplete stage; it never admits based on an index alone.
7. Recovery enumerates staged records and completes or quarantines them idempotently.

Use bounded deterministic keys and keep secrets such as StartToken in the record value, not in a DataStore key. Do not assume a multi-key write is atomic. The exact index layout and archival strategy require a separate capacity/key-length review before approval.

## 6. Per-key ordering and repository API

All writes for one logical lobby/attempt must pass through one serialized queue. A queue slot includes UpdateAsync, retries, unknown-outcome reconciliation and publication of the resulting record snapshot.

Proposed repository API:
- CreateOrGetAttempt(lobbyId, startToken, proposedRecord) -> Created | Existing | Pending | Conflict | Rejected, record, reason.
- GetByAttempt(lobbyId, startToken) -> Found | Pending | NotFound | Conflict.
- GetByMatchId(matchId) -> Found | Pending | NotFound | Conflict.
- GetMatchForArrival(matchId, transferId, placeId, reservedServerId, userId) -> Accepted | Pending | Rejected.
- ClaimLaunch(matchId, transferId, expectedRevision, operationId) -> Claimed | AlreadyClaimed | Pending | Conflict.
- RecordPlayerTransferState(matchId, transferId, userId, state, operationId) -> Updated | AlreadyApplied | Pending | Conflict.
- RecordArrival(matchId, transferId, userId, destinationIdentity, sourcePlaceId, operationId) -> Accepted | AlreadyAccepted | Pending | Rejected.
- FinalizeTransfer(matchId, transferId, expectedRevision, completionPolicy) -> Completed | Partial | Pending | Conflict.
- GetRecoverableAttempts(cursor, pageSize) -> bounded page and cursor.
- ArchiveEligibleAttempt(attemptId, retentionPolicyVersion) -> Archived | Ineligible | Pending.

All UpdateAsync transforms must be deterministic, non-yielding and side-effect free. Use expected RecordRevision and stable operation IDs. Retry transient failures with bounded exponential backoff and jitter inside the same per-key queue. Unknown write outcomes remain Pending until reconciled.

## 7. Monotonic transfer state and arrival/failure race

The transfer record must preserve independent per-player facts:
- TransferRequested
- TeleportFailureObserved
- ArrivalAccepted
- RetryClaimed
- RetryInitiated
- TerminalFailure
- Returned/Recovered

A per-player arrival is monotonic and must never be erased by a later failure event. ArrivalAccepted is terminal for that user's transfer attempt. A failure event received after an accepted arrival is diagnostic only.

Do not transition the entire match to NotLaunched merely because all failure callbacks have been observed while arrival records may still be in flight. The transition requires a reconciliation barrier proving every roster member is terminally failed and no accepted/unknown transfer remains. Until that proof exists, keep the attempt Pending/Partial and preserve the reserved-server identity.

A later arrival must not be rejected solely because an aggregate failure callback raced ahead of its durable arrival write. The repository transition should accept a valid roster member for the same MatchId/TransferId/ReservedServerId unless the attempt has been safely and explicitly revoked under an approved policy.

## 8. TeleportAsync uncertainty and at-most-once policy

Exactly-once external teleport invocation cannot be guaranteed by a DataStore transaction. Durable state can coordinate intent, but it cannot atomically commit with TeleportService.

Recommended conservative model:
- Claim LaunchRequested with stable LaunchOperationId before invoking TeleportAsync.
- Invoke TeleportAsync at most once for that launch claim.
- If invocation outcome or the subsequent state write is unknown, retain Pending/LaunchUncertain.
- Reconcile through durable arrivals, per-player TeleportInitFailed evidence and server/operator recovery.
- Never allocate a new MatchId or ReservedServerId for an uncertain attempt.
- Retry only a player whose failure is definitively established and whose per-player retry claim is atomically acquired.
- A full new launch is permitted only after the prior attempt is proven NotLaunched under the approved recovery policy.

The source currently has a LaunchRequested/Pending distinction but does not fully encode LaunchUncertain or a durable launch operation identity.

## 9. Retention and audit

Keep active and uncertain records durable. Archive only after:
- every roster member has a terminal transfer disposition;
- no retry claim is active;
- destination admission and return obligations are resolved or handed to another durable record;
- the approved support/recovery retention horizon has elapsed;
- an archival record is durably confirmed.

Never delete an uncertain transfer because it is old. Keep reserved-server IDs and StartToken out of logs and client-facing responses.

## 10. Failure matrix

| Failure | Required behavior |
|---|---|
| Same PrepareMatch retried | Return same AttemptId/MatchId/TransferId |
| Different attempt arrives while old one is uncertain | Conflict/Pending; do not overwrite |
| DataStore write commits but response is lost | Reconcile same operation ID; no new identity |
| Process crashes after launch claim, before TeleportAsync | LaunchUncertain; no automatic duplicate launch |
| TeleportAsync invoked, final state write fails | Pending; reconcile arrivals and failure evidence |
| Arrival and failure callbacks race | Per-player arrival is monotonic; no late-arrival rejection from aggregate state |
| All failure callbacks observed, arrival write pending | Remain Pending until barrier proves no accepted/unknown arrival |
| Old terminal record replaced | Preserve archive/attempt history under approved retention |
| Old and new writer versions overlap | Rollout barrier; never dual-write |

## 11. Roblox platform evidence

- UpdateAsync callbacks cannot yield and may be invoked more than once; keep transforms deterministic: https://create.roblox.com/docs/cloud-services/data-stores
- DataStore best practices recommend ordered retries, bounded exponential backoff with jitter, UpdateAsync for concurrent mutation and accounting for unknown write outcomes: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- DataStore error guidance explains that a failed write response does not prove the backend did not commit: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- DataStore versioning/cache guidance explains cache-bypassing verification reads after ambiguous writes: https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching
- Roblox security guidance treats client/TeleportData inputs as untrusted and requires server validation: https://create.roblox.com/docs/scripting/security/client-server-boundary

## 12. Future ideas

- Transfer incident timeline: LobbyId -> AttemptId -> MatchId -> TransferId -> per-player transfer -> arrival -> result -> return.
- Operator view of LaunchUncertain and Partial states without exposing secret tokens.
- Automated recovery recommendations that never auto-repeat an uncertain full launch.
- Archived attempt history for support and abuse investigation.
- Per-map manifest/config revision pinned to the match record.
- Durable per-player return receipts linked to the same MatchId.
- A migration manifest that records which server build owns each schema version.

## 13. Owner decisions still open

- Partial-roster policy and minimum eligible start count.
- Maximum wait/retry age for transfer recovery.
- Whether a definitively failed player may retry individually or the whole match aborts.
- Match/attempt retention and archive horizon.
- Operator intervention and support escalation authority.
- Exact future multi-key index layout.
- Compatibility/maintenance window for writer extraction.

## 14. Status truth

- [x] Current MatchBackend DataStore ownership, key format and state transitions inspected.
- [x] Existing one-record-per-lobby history limitation documented.
- [x] MatchArrival lookup dependency and TeleportData trust boundary inspected.
- [x] Arrival/failure transition race identified for design resolution.
- [x] Stable MatchBackend facade + private single-writer repository recommendation recorded.
- [x] Compatibility-first migration and future staged-index design recorded.
- [ ] Owner approval.
- [ ] Contract tuple reconciliation.
- [ ] Source implementation (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited in this phase).
- [ ] Production approval.

**No Lua source was changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.**
