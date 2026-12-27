# 85 - AFTERLIFE MatchBackend Single-Writer Repository, Teleport Attempt Correlation and Partial-Arrival Recovery Design

**Date:** 2026-12-26  
**Phase:** P0 architecture/design only.  
**Source baseline:** Current main branch MatchBackend.lua, MatchCoordinator.lua, MatchArrivalService.lua and current MatchRecordRepository contract.  
**No implementation, testing, Studio/runtime execution or playtesting.**

## 1. Executive recommendation

Retain MatchBackend as the stable public orchestration facade used by MatchCoordinator and MatchArrivalService. Make MatchRecordRepository its sole private durable persistence dependency and sole writer for transfer records. Phase A extracts the existing DataStore/key/record behavior without changing caller-facing APIs or running two writers. Phase B migrates to immutable per-MatchId attempt records with a lobby pointer and staged recovery, only after owner approval and compatibility planning.

The transfer state machine must become attempt-correlated and monotonic at the per-player level. Every launch and per-player retry gets a unique attempt ID included in TeleportData and correlated from TeleportInitFailed's TeleportOptions. A failure event from an old attempt must never mutate a newer attempt. Verified arrivals are monotonic facts and must not be rejected because an aggregate state was prematurely set to NotLaunched.

## 2. Current source facts

MatchBackend currently:
- constructs DataStore AFTERLIFE_MatchTransfers_v1 itself;
- creates key L_ + LobbyId;
- owns GetAsync and UpdateAsync transforms;
- has no per-key FIFO queue or ordered retry wrapper;
- stores one current transfer record per lobby;
- replaces a prior terminal record with a new Prepared record when a later start reuses the LobbyId;
- generates MatchId and ReservedServerId at PrepareMatch;
- claims LaunchRequested before calling TeleportAsync;
- sets Pending on a thrown TeleportAsync call, Launched after pcall success;
- records arrivals and failures in mutable maps keyed by UserId;
- connects TeleportInitFailed using player, result, message and placeId only, ignoring the documented fifth TeleportOptions argument;
- correlates failures through a local _activeByUserId map, not a durable per-player attempt ID;
- writes TeleportData with MatchId and LobbyId only;
- RetryFailedPlayers claims per-user retry leases and increments retry counters;
- RecordArrival accepts LaunchRequested, Launched or Pending, but not NotLaunched.

The vault MatchRecordRepository contract currently says the repository owns durable record storage. No source module exists, so this is a source/contract mismatch.

## 3. Official TeleportService constraints

Roblox Creator Hub documents:
- TeleportAsync is the server-side group teleport API and can throw on invalid input or network/platform errors.
- TeleportInitFailed fires when a teleport fails to start and the player remains in the current server.
- For group teleports, TeleportInitFailed fires once per player.
- The event includes the TeleportOptions used for the failed attempt; those options contain the exact destination routing data and can be reused for retry.
- Reusing the same ReservedServerId routes subsequent players to the same reserved server.
- A reserved server ID is distinct from JobId; JobId changes on server restart while the reserved server identity persists.
- TeleportAsync returning successfully does not mean every player has arrived; per-player arrival reconciliation remains necessary.

Sources:
- https://create.roblox.com/docs/reference/engine/classes/TeleportService
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers
- https://create.roblox.com/docs/reference/engine/classes/TeleportOptions
- https://create.roblox.com/docs/reference/engine/classes/TeleportAsyncResult
- https://create.roblox.com/docs/reference/engine/classes/DataModel

## 4. Current defects and race windows

### 4.1 TeleportInitFailed correlation is insufficient
The current event connection ignores the fifth TeleportOptions argument and looks up only _activeByUserId[player.UserId]. If a delayed failure event from an earlier launch/retry arrives after the same player has a newer active attempt, it can be associated with the newer transfer. The event is per player, so correlation must include exact match and attempt identity.

Required:
- include MatchId, LobbyId, StartToken, LaunchAttemptId and PlayerTransferAttemptId in server-created TeleportData;
- read the event's TeleportOptions and its TeleportData;
- compare event PlaceId, Player identity, MatchId, StartToken, LaunchAttemptId and PlayerTransferAttemptId against the durable record;
- reject stale/mismatched events as diagnostics only;
- never rely on a UserId-only active map as the durable event identity.

### 4.2 Arrival/failure aggregate race
Current _recordTeleportFailure may mark the whole record NotLaunched when every roster member appears in FailedUserIds and no Arrivals are currently recorded. RecordArrival only accepts LaunchRequested, Launched or Pending. A late arrival racing after the aggregate NotLaunched transition is rejected, even though it may be a valid member of the same reserved-server attempt.

Required:
- per-player Arrival facts are monotonic and cannot be removed by failure processing;
- a failure event is valid only for the exact current per-player attempt;
- aggregate "all failed" must not erase or invalidate an arrival;
- RecordArrival for a valid current attempt remains acceptable while reconciliation is unresolved, even if an aggregate failure candidate was observed;
- transition to terminal FailedAll only after a durable reconciliation barrier proves every roster member's exact current attempt failed and no arrival was recorded;
- if an arrival appears after a failure candidate but before terminal commit, arrival wins and aggregate state becomes Launched/Partial/Completed.

### 4.3 Process crash after LaunchRequested
Current LaunchRequested can mean:
- a server claimed the launch and is about to call TeleportAsync;
- TeleportAsync was invoked but the process crashed before writing Launched;
- another server has claimed the launch.

ReconcileTransfer returns Pending for LaunchRequested. RetryFailedPlayers accepts only Launched or Pending, so a process crash between claim and TeleportAsync may remain pending indefinitely. Blindly reissuing the full group teleport can duplicate or split a match.

Required:
- explicit LaunchUnknown state or equivalent durable ambiguity marker;
- no automatic full launch replay from LaunchUnknown;
- arrival facts may resolve the attempt to Launched/Partial/Completed;
- per-player matching TeleportInitFailed facts may resolve individual failures;
- if no facts resolve before a bounded reconciliation horizon, hand to explicit operator/recovery policy or safely abort with a durable audit record; do not fabricate NotLaunched.

### 4.4 Record history overwritten
PrepareMatch may replace a terminal record under the same LobbyId. Current schema does not guarantee an append-only attempt history. A lobby retry/reuse can overwrite evidence needed for support, recovery and duplicate-arrival diagnosis.

Required:
- stable MatchId/AttemptId identity;
- immutable attempt record and monotonic RecordRevision;
- retain terminal and uncertain attempts under an explicit archive/retention policy;
- never delete a partial or unresolved transfer;
- do not invent a retention period.

### 4.5 Persistence ordering and unknown outcomes
MatchBackend:_write wraps one UpdateAsync in pcall and returns Pending on error. It has no per-key queue/retry lifecycle. An older retry can run after a newer state transition; an UpdateAsync error may also have an unknown commit outcome.

Required:
- one per-key FIFO queue for all read/modify/write operations that depend on ordered transitions;
- retries stay inside the queue item;
- stable operation IDs and expected RecordRevision;
- after uncertain write, verify with a cache-bypassing read before replaying;
- use explicit Pending/Conflict/NotFound/Unavailable statuses;
- keep UpdateAsync transforms deterministic and non-yielding.

## 5. Recommended repository ownership and migration

### Phase A — facade-preserving extraction
1. MatchBackend remains the public facade and retains its current methods.
2. Introduce MatchRecordRepository as a private dependency and sole owner of AFTERLIFE_MatchTransfers_v1.
3. Repository owns DataStore acquisition, key construction, UpdateAsync transforms, per-key queue, retries, revision checks and safe reads.
4. Preserve existing L_{LobbyId} key and current record shape for the first extraction step.
5. Do not dual-write and do not leave direct DataStore calls in MatchBackend after extraction.
6. MatchArrivalService continues to call MatchBackend; no caller should access repository directly.
7. Add repository compatibility reads for existing records; no destructive migration in this phase.

This is the lowest-risk first ownership change because it preserves existing durable data and caller behavior.

### Phase B — attempt-history schema migration
After Phase A is stable and owner-approved:
- canonical immutable transfer record key: M_{MatchId};
- lobby pointer key: L_{LobbyId}, containing CurrentMatchId, StartToken and PointerRevision;
- destination admission resolves by MatchId and validates LobbyId, ReservedServerId, PlaceId and source identity;
- create attempt record first, then update pointer with expected revision/start token;
- if pointer update fails, attempt record remains an orphan Prepared record and must not launch; reconciliation can inspect it;
- only one repository writer may update both keys;
- staged multi-key state is explicit (PreparedRecordWritten, LobbyPointerCommitted, LaunchClaimed);
- legacy L_{LobbyId} records remain read-only until approved drain/migration cutoff;
- no dual-write to old and new writers.

Alternative: keep one key and embed bounded attempt history in it. This avoids a pointer but risks unbounded value growth and needs archive/compaction. Owner approval required.

## 6. Durable transfer attempt schema

Proposed fields:
- SchemaVersion;
- RecordRevision;
- LobbyId;
- StartToken;
- MatchId;
- AttemptId;
- PlaceId;
- ReservedServerId;
- MapId;
- immutable Roster and RosterUserIds;
- State;
- CreatedAt/UpdatedAt;
- LaunchAttemptId;
- LaunchClaimedAt;
- LaunchOutcomeUnknown boolean/state;
- LaunchAttempts;
- Arrivals map by UserId with ArrivalAttemptId, ServerId/ReservedServerId and ArrivedAt;
- PlayerTransferAttempts map by UserId with AttemptId, Count, LeaseUntil, Status;
- FailedAttempts history keyed by PlayerTransferAttemptId;
- ReconciliationRevision/LastReconciledAt;
- terminal reason and operator recovery reference.

Do not store profile inventory/currency or unrelated personal data in transfer records.

## 7. State machine

### Aggregate attempt
- Prepared
- LaunchClaimed
- LaunchUnknown
- Launched
- PartiallyArrived
- Completed
- FailedAll
- Cancelled
- RecoveryRequired

### Per-player transfer
- NotAttempted
- Claimed
- TeleportRequested
- ArrivalVerified
- InitFailed
- RetryEligible
- RetryClaimed
- RetryExhausted

Monotonic rules:
- ArrivalVerified is terminal success for that participant and never regresses.
- InitFailed is scoped to exact PlayerTransferAttemptId and cannot overwrite a later attempt.
- A newer retry has a new PlayerTransferAttemptId.
- Aggregate Completed when every roster participant is ArrivalVerified.
- Aggregate PartiallyArrived when at least one is ArrivalVerified and at least one remains unresolved/failed.
- Aggregate FailedAll only when every exact current participant attempt is confirmed failed and no arrival exists.
- LaunchUnknown cannot be silently converted to Prepared/NotLaunched.
- Cancelled only before any valid launch/arrival evidence or through explicit recovery policy.

## 8. Launch and retry protocol

1. Validate authoritative LobbyService snapshot and immutable roster.
2. Create/confirm Prepared attempt idempotently.
3. Mark LobbyService Transferring with same StartToken.
4. Repository atomically claims LaunchAttemptId and state LaunchClaimed.
5. Build TeleportOptions with the same durable ReservedServerId and TeleportData containing MatchId, LobbyId, StartToken, LaunchAttemptId and per-player attempt ID where supported.
6. Call TeleportAsync once for the claimed group.
7. If call returns successfully, record request accepted, not all players arrived; state becomes Launched unless arrivals already advanced it.
8. If call throws, record LaunchUnknown until matching per-player failure/arrival evidence resolves it; a thrown call is not assumed to mean no side effect.
9. On TeleportInitFailed, use the documented TeleportOptions event argument to identify exact failed attempt; persist only that player's failure.
10. Retry only the failed player using the same ReservedServerId and a new PlayerTransferAttemptId; respect per-player retry lease and bounded attempt policy.
11. MatchArrivalService verifies TeleportData, reserved-server identity, expected place/source, MatchId and roster membership before repository records arrival.
12. When all roster arrivals are durable, mark Completed; only then may lobby transfer be finalized.

TeleportData is untrusted client-carried context at arrival; durable repository identity and server-observed reserved-server/place context remain authoritative.

## 9. Recovery and operator policy

- Start reconciliation: Prepared + no launch claim can be safely continued only with the same StartToken and authoritative lobby snapshot.
- LaunchClaimed/LaunchUnknown: never full-relaunch automatically; wait for arrival/failure facts and then require explicit recovery policy if unresolved.
- Partial arrival: keep verified arrivals; retry only participants with matching failure records; do not reset the whole group.
- Retry lease expiry: permits a new retry claim only for that UserId and same MatchId, with new attempt ID.
- All arrivals: mark Completed idempotently.
- Terminal record retention: keep immutable evidence for support and duplicate/replay prevention.
- If the lobby server restarts, durable backend truth remains authoritative; absence of an in-memory lobby must not trigger a second launch.

No policy should silently remove a roster member or fabricate a successful transfer.

## 10. Required API surface

MatchRecordRepository (internal sole writer):
- CreatePreparedAttempt(envelope)
- GetAttemptByLobby(lobbyId, startToken)
- GetAttemptByMatch(matchId)
- ClaimLaunchAttempt(matchId, startToken, attemptId)
- RecordTeleportAccepted(matchId, launchAttemptId)
- RecordPlayerInitFailure(matchId, playerTransferAttemptId, errorClass)
- ClaimPlayerRetry(matchId, userId, retryAttemptId)
- RecordArrival(matchId, userId, arrivalEnvelope)
- ReconcileAttempt(matchId)
- MarkRecoveryRequired(matchId, reason)
- ArchiveTerminalAttempt(matchId, archiveRef)

MatchBackend remains public facade:
- PrepareMatch
- ReconcileStart
- LaunchTransfer
- RetryFailedPlayers
- RecordArrival
- GetMatchRecord
- ReconcileTransfer

Exact signatures and statuses must be reconciled against current callers before any implementation.

## 11. Owner decisions

- Approve MatchBackend facade + private MatchRecordRepository writer.
- Approve Phase A extraction preserving L_{LobbyId} schema.
- Approve Phase B MatchId record/pointer migration or bounded history alternative.
- Decide LaunchUnknown reconciliation horizon and operator/manual resolution.
- Approve per-player retry count, lease, queue and timeouts.
- Approve whether partial roster can proceed (default recommendation: no silent reduction).
- Approve terminal retention/archive horizon.
- Approve whether transfer recovery can return to lobby after partial arrival or must finish the locked roster.
- Approve support tooling and access controls.

## 12. Acceptance criteria (not executed)

- Exactly one repository writer exists.
- MatchBackend contains no direct DataStore calls after extraction.
- Existing L_ records remain readable through migration.
- Duplicate Prepare/Launch/Arrival calls are idempotent.
- Old TeleportInitFailed events cannot mutate new transfer attempts.
- Arrival is monotonic and cannot be invalidated by aggregate failure.
- LaunchUnknown never triggers blind full relaunch.
- Partial transfers preserve verified arrivals and retry only exact failed players.
- Restart reconciliation cannot launch a duplicate match.
- Terminal records and unresolved attempts remain recoverable.
- DataStore retries are ordered per key and unknown outcomes are verified.

No tests were executed. These are design acceptance criteria only.

## 13. Status

- [x] Current MatchBackend/MatchCoordinator/MatchArrival source re-read.
- [x] Repository contract/source ownership mismatch confirmed.
- [x] TeleportInitFailed event correlation gap identified.
- [x] Late arrival vs FailedAll race documented.
- [x] LaunchUnknown crash recovery gap documented.
- [x] Attempt-history overwrite behavior documented.
- [x] Official TeleportService semantics researched.
- [x] Phase A/Phase B migration and state machine specified.
- [ ] Owner approval.
- [ ] API signatures reconciled.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.
