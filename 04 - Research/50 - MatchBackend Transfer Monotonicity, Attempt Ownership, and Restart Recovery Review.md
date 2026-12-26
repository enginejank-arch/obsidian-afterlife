# MatchBackend Transfer Monotonicity, Attempt Ownership, and Restart Recovery Review

Date: 2026-12-26
Wave: 33
Status: GitHub-only static source/design review
Game repository: `enginejank-arch/Afterlife` — `main`
Vault branch: `research/phase-1-foundation`
Reviewed source:
- MatchBackend blob `d4d8e581b1ebe3cde596a06b159c9cc747c73732`
- MatchCoordinator blob `f920868092cd3fde3b323773463f258792b4d814`
- MatchArrivalService blob `d1b75d94b0f9542351466e307cba886d647515c4`
Related: [[Transfer Recovery State Machine Contract]], [[Transfer Retry Ownership and Monotonic Recovery Static Review]], [[MatchPlace Bootstrap Composition and Shutdown Contract Design]], [[Lobby Lifecycle Retention and Shutdown Notification Design]]

---

## 1. Executive summary

MatchBackend already has valuable source-authored controls: durable transfer records, stable StartToken/MatchId checks, roster validation, reserved-server identity checks on arrival, arrival-authoritative completion, retry limits, and a distinction between Prepared, LaunchRequested, Launched, Pending, NotLaunched, and Completed states.

The remaining issue is not absence of a transfer state machine. It is the lack of a durable identity for each launch/retry attempt and the absence of strict monotonic transition rules at every write boundary.

Wave 33 adds/refines:
- TRANSFER-008: full-launch exception path can downgrade Completed to Pending.
- TRANSFER-009: retry-launch exception path can downgrade Completed to Pending.
- TRANSFER-010: TeleportInitFailed is attributed by UserId + StartToken, not an exact attempt identity.
- TRANSFER-011: retry claims use LeaseUntil/Attempt without a unique claim token/generation.
- TRANSFER-012: MatchBackend and MatchCoordinator operations can continue after Destroy and perform post-yield side effects.
- TRANSFER-013: process-local reconciliation watchers are not durable recovery discovery.
- TRANSFER-014: unknown or ambiguous transfer outcomes lack an operator disposition and bounded terminal status.

Existing TRANSFER-002/003/004/005/006/007 findings remain the canonical parent findings where applicable. These new IDs identify exact source paths/refinements, not replacements.

## 2. Current transfer lifecycle from source

1. MatchCoordinator validates the lobby's StartToken and authoritative snapshot.
2. MatchBackend.PrepareMatch writes a durable Prepared record containing MatchId, reserved-server identity, map, roster, and initial arrival/retry maps.
3. MatchCoordinator marks the lobby Transferring and calls MatchBackend.LaunchTransfer.
4. MatchBackend atomically claims Prepared/NotLaunched by writing LaunchRequested and incrementing LaunchAttempts.
5. It selects roster members not already recorded as arrived.
6. It calls TeleportAsync using the persisted reserved-server identity.
7. It writes Launched after a successful call, or Pending after a caught exception.
8. MatchArrivalService validates teleport source metadata and asks MatchBackend.RecordArrival to verify MatchId, reserved server, and roster membership against the durable record.
9. Each verified arrival updates Arrivals; all arrivals move the record to Completed.
10. MatchCoordinator watchers reconcile Launched/Pending/NotLaunched and may retry failed players.
11. MatchPlace retrieves the durable match record after full arrival.

This is intended source flow. No runtime behavior was observed.

## 3. Findings

### TRANSFER-008 — Full launch exception can downgrade a completed transfer

**Evidence:** In LaunchTransfer, the TeleportAsync exception branch calls UpdateAsync and changes State to Pending whenever StartToken matches. It does not require the current State to remain LaunchRequested and does not preserve Completed.

**Race:** A reserved-server arrival can be durably recorded while the original TeleportAsync call is still yielding or before its exception is handled. RecordArrival can move the record to Completed. The later exception branch can then overwrite Completed with Pending.

**Impact:** A terminal success record is made nonterminal. Reconciliation may attempt retries or report an ambiguous transfer despite the entire roster already arriving.

**Design:** Define a monotonic transition relation. Completed is absorbing. Exception handlers may only transition the exact attempt from LaunchRequested to Pending when the attempt identity still matches. Every UpdateAsync transform must preserve terminal states and reject stale attempt tokens. A returned write must be reconciled before any retry.

### TRANSFER-009 — Retry launch exception can downgrade a completed transfer

**Evidence:** RetryFailedPlayers catches TeleportAsync failure and writes State = Pending whenever StartToken matches. It does not check current state, MatchId, retry attempt identity, or whether all arrivals already completed.

**Impact:** A late retry exception can regress a completed match transfer or overwrite a newer attempt's status.

**Design:** Use the same monotonic state-transition helper/contract as full launch. The exception transition is valid only for the exact retry claim and only while the record remains in a nonterminal state owned by that claim. Completed and Cancelled/Rejected states are absorbing.

### TRANSFER-010 — TeleportInitFailed has no exact attempt correlation

**Evidence:** MatchBackend stores _activeByUserId[userId] = { LobbyId, StartToken[, MatchId] }. The TeleportInitFailed callback looks up only by UserId and records a failure using LobbyId + StartToken + UserId. It does not carry or verify a unique full-launch/retry attempt ID. A later attempt can overwrite the local map before an earlier failure event is processed.

**Impact:** A stale failure callback can be attributed to a newer retry attempt for the same player and match. It can set FailedUserIds or change the aggregate transfer state even though the current attempt has a different outcome.

**Design:** Introduce durable AttemptId and per-user AttemptGeneration. Because the platform failure event does not carry the application's attempt token, local correlation must be conservative: prohibit overlapping teleport attempts for one Player, retain the exact Player instance and active attempt record, and refuse to attribute an event when more than one attempt is plausible. Ambiguous events produce an operator-visible pending state rather than mutating a newer attempt.

### TRANSFER-011 — Retry claim lease is not fenced by a unique owner token

**Evidence:** RetryFailedPlayers stores RetryLeaseUntil and Attempt in RetryingUserIds. It does not store a unique claim token or generation. A delayed process can continue after its lease expires and still execute TeleportAsync; a newer process may have claimed a later attempt for the same user.

**Impact:** Lease expiry alone does not fence the old worker's external side effect. Two processes can initiate overlapping retries, and a stale completion/failure callback can mutate current attempt state.

**Design:** Persist RetryClaimToken, RetryClaimGeneration, AttemptId, ClaimedAt, LeaseUntil, and dispatch state. Before the external teleport call, atomically revalidate exact claim ownership and write Dispatching. After the yield, update only if the same claim/attempt still owns the record. Lease expiry makes the attempt recoverable but does not prove the old external call did not occur; it must move to Ambiguous/NeedsReconciliation, not automatically to retryable.

### TRANSFER-012 — Backend/coordinator workers can outlive Destroy

**Evidence:** MatchBackend checks _destroyed at method entry, but yielding PrepareMatch/LaunchTransfer/RetryFailedPlayers/RecordArrival operations do not consistently revalidate service generation after persistence calls or TeleportAsync. MatchCoordinator checks availability at watcher-loop boundaries, but AcceptStart and BeginTransfer can yield through lobby/backend operations and continue after Destroy. Destroy clears watcher maps without invalidating worker generations or awaiting/reporting in-flight operations.

**Impact:** A worker can perform a durable state write, call TeleportAsync, start a watcher, or complete lobby state after its owner was destroyed. Clearing a local watcher map does not cancel the spawned task.

**Design:** Add service-generation and per-operation tokens. Destroy first transitions to Stopping and invalidates all generations. Every continuation after a yield revalidates ownership before new side effects. External calls already dispatched remain ambiguous until durable reconciliation; do not assume local cancellation can undo them. Return structured in-flight operation outcomes to the bootstrap shutdown owner.

### TRANSFER-013 — Restart recovery is not discoverable from process-local watchers

**Evidence:** MatchCoordinator stores _prepared, _snapshots, _watchingStart, and _watchingTransfer only in memory. MatchBackend reads/writes records by known LobbyId, but the current service has no durable index/enumerator that discovers all nonterminal transfer records after a process restart.

**Impact:** A new Waiting Room server cannot automatically resume all pending LaunchRequested, Pending, partial Launched, retry-lease, or ambiguous records unless an external caller already knows the lobby/start identity.

**Design:** Create a durable recovery index or partitioned work queue keyed by a stable transfer identity. Every state transition atomically updates the record and its recovery discoverability metadata. Recovery workers claim indexed work with unique tokens, inspect the canonical record, and reconcile before dispatch. The index is a discovery hint; the transfer record remains the source of truth.

### TRANSFER-014 — Ambiguous outcomes lack a terminal operator disposition

**Evidence:** LaunchRequested can persist across a process crash between claim and TeleportAsync; Pending can mean a caught exception, unknown result, or failed state write. Retry limit handling can stop watchers without a durable operator queue. ReconcileTransfer maps all unrecognized states to Pending.

**Impact:** A transfer can remain indefinitely ambiguous or become invisible after retry-window exhaustion. A retry-limit result is not the same as a resolved transfer.

**Design:** Separate technical state from recovery disposition. Add NeedsReconciliation, RetryExhausted, CancelledByOwner, and ManuallyResolved dispositions with actor/reason/timestamp and immutable history. Never convert ambiguous LaunchRequested to NotLaunched solely because a lease expired. Require arrival evidence, a definitive platform result, or explicit operator resolution before another full launch is allowed.

## 4. Monotonic state transition contract

Proposed terminal states:
- Completed — absorbing; all required roster arrivals are durably recorded.
- Rejected — absorbing; transfer identity or policy invalid.
- Cancelled — absorbing only after an authorized cancellation policy and proof no dispatch remains possible.
- ManuallyResolved — terminal administrative disposition with actor/reason evidence.

Proposed nonterminal states:
- Prepared
- LaunchClaimed
- LaunchDispatching
- LaunchAmbiguous
- Launched
- Partial
- RetryClaimed
- RetryDispatching
- RetryAmbiguous
- PendingRecovery

Rules:
1. Completed can never transition backward.
2. Arrival evidence dominates stale dispatch/failure callbacks.
3. A callback must identify the exact AttemptId and claim generation it is allowed to mutate.
4. No transition may be based only on StartToken when multiple attempts exist.
5. Lease expiry permits recovery inspection, not automatic replay of an external side effect.
6. Every ambiguous state remains durably discoverable.
7. Retry exhaustion creates an operator queue item; it does not erase recovery ownership.
8. UpdateAsync callbacks remain deterministic and safe for repeated invocation.

## 5. Proposed durable record envelope

```lua
TransferRecord = {
  SchemaVersion = number,
  LobbyId = string,
  StartToken = string,
  MatchId = string,
  ReservedServerId = string,
  Roster = {},
  Arrivals = {},
  State = string,
  RecoveryDisposition = string,
  FullLaunch = {
    AttemptId = string,
    ClaimToken = string,
    ClaimGeneration = number,
    DispatchState = string,
  },
  PlayerAttempts = {
    [userIdString] = {
      AttemptId = string,
      ClaimToken = string,
      ClaimGeneration = number,
      Attempt = number,
      LeaseUntil = number,
      DispatchState = string,
    }
  },
  Revision = number,
  CreatedAt = number,
  UpdatedAt = number,
  RecoveryIndexPartition = string,
}
```

This is a proposal. It is not the current persisted schema and must be migrated without losing existing transfer records.

## 6. Recovery algorithm design

1. Enumerate durable recovery-index partitions.
2. Claim one candidate using a unique recovery claim token/generation.
3. Read canonical transfer record and verify the index points to the current revision.
4. If Completed/Rejected/Cancelled/ManuallyResolved, close the stale index item.
5. If LaunchDispatching/RetryDispatching lease is active, wait; do not duplicate the external call.
6. If dispatch lease expired, mark Ambiguous and reconcile arrivals/platform evidence.
7. If any roster arrival exists, treat dispatch as having occurred and reconcile only missing players under per-player attempt ownership.
8. If no arrival exists, do not assume no teleport occurred. Apply an explicit owner-approved ambiguity policy.
9. If retry budget is exhausted, create operator work item and preserve the canonical record.
10. Release recovery claim only after a durable disposition update.

## 7. MatchCoordinator and LobbyService boundary

- MatchCoordinator owns orchestration and local watcher lifecycle.
- MatchBackend owns durable transfer truth and attempt/claim identities.
- LobbyService owns in-memory lobby membership and voting state only.
- MatchArrivalService validates trusted teleport source and asks MatchBackend to record arrival.
- Bootstrap owns service construction and shutdown budget.
- No local coordinator map is authoritative for transfer completion.
- A destroyed LobbyService record must not reverse a durable Completed transfer.

## 8. Required future verification gates (not authorized)

When verification is later authorized, evidence should cover:
- Arrival commits Completed while full launch exception handler is delayed.
- Arrival commits Completed while retry exception handler is delayed.
- Old TeleportInitFailed event arrives after a new per-user retry is claimed.
- Retry claim expires while the original TeleportAsync call is still unresolved.
- MatchBackend Destroy occurs during UpdateAsync and TeleportAsync yields.
- MatchCoordinator Destroy occurs during AcceptStart and BeginTransfer.
- Restart recovery discovers every nonterminal transfer record.
- Unknown schema/state is quarantined rather than silently treated as retryable.
- Retry exhaustion remains operator-visible and durable.

No tests were run or added in this wave.

## 9. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. This is static source review and architecture design only.
