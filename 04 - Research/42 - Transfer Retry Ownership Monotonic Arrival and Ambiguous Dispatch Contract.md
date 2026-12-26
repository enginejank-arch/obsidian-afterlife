# AFTERLIFE — Transfer Retry Ownership, Monotonic Arrival, and Ambiguous Dispatch Contract

Date: 2026-12-26  
Review mode: GitHub-only static source/design review  
Game source: `enginejank-arch/Afterlife`, `main` at `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`  
Reviewed source blobs: MatchBackend `d4d8e581b1ebe3cde596a06b159c9cc747c73732`; MatchCoordinator `f920868092cd3fde3b323773463f258792b4d814`; MatchArrivalService `d1b75d94b0f9542351466e307cba886d647515c4`  
Status: Design-only recovery contract; no source changes, tests, or runtime evidence.

## 1. Executive findings

The transfer foundation already has meaningful durable controls: immutable roster snapshots, start tokens, reserved-server identity checks, TeleportData treated only as a lookup hint, and durable per-user arrival evidence.

This review deepens known TRANSFER-002/003/006 and adds one distinct monotonicity issue:

- Retry leases identify a user/expiry/attempt but lack unique claim ownership and stale-worker fencing.
- LaunchRequested is intentionally ambiguous, but no durable owner/lease/recovery queue resolves a process crash around TeleportAsync.
- Verified arrival clears failure/retry evidence, but a later failure callback can re-add failure for an already-arrived user.
- **TRANSFER-007 (new):** TeleportAsync error handling can write the overall transfer State back to Pending when the same StartToken still exists, without checking whether the record has already advanced to Completed. A late failure path can therefore regress terminal evidence.

## 2. Current source behavior

### Full-roster launch
LaunchTransfer claims Prepared/NotLaunched as LaunchRequested in UpdateAsync, then calls TeleportAsync. The code correctly treats an existing LaunchRequested state as ambiguous and refuses to launch again automatically. If a required player is missing before TeleportAsync, it resets to NotLaunched and decrements the launch-attempt count; this is explicitly before the side effect.

However, the TeleportAsync exception path updates the record when StartToken matches and sets State = Pending without validating the current State or checking whether all arrivals have already been recorded. The durable transform should never downgrade Completed.

### Per-player retry
RetryFailedPlayers reads the record, builds candidate Players from FailedUserIds excluding known arrivals, captures `now` before UpdateAsync, and claims expired retry leases. The lease contains LeaseUntil and Attempt only. After the claim, the code proceeds toward TeleportAsync without re-reading exact lease ownership or checking whether arrival has superseded the retry. The exception path likewise writes State = Pending based only on StartToken.

### Arrival and failure callbacks
RecordArrival validates MatchId, reserved server ID, and roster membership. It records Arrivals[userId] = true, clears FailedUserIds and RetryingUserIds for that user, and treats arrival as proof that launch occurred.

The asynchronous TeleportInitFailed callback uses a process-local mapping and later writes FailedUserIds[userId] = true when StartToken matches. It does not first preserve the authoritative Arrivals[userId] = true state. This is the existing TRANSFER-006 race.

### Coordinator recovery
MatchCoordinator uses bounded local watchers. Destroy clears local maps but preserves durable backend records. This is correct not to falsely mark pending transfers complete, but local watcher exhaustion is not durable recovery enumeration. A new process needs a durable discovery path and operator disposition.

## 3. TRANSFER-007 — terminal transfer state can be regressed by late dispatch failure

**Root cause:** failure transforms are keyed by StartToken but do not enforce legal state transitions or terminal-state monotonicity.

**Risk:** a delayed TeleportAsync error handler may observe a record whose arrivals have already completed the roster, then replace State = Completed with Pending. That creates contradictory terminal and retry state, undermines reconciliation, and can cause a completed transfer to appear unresolved.

**Required correction:**
1. Completed is terminal and monotonic for a given MatchId/StartToken. No failure, retry, or watcher callback may move it backward.
2. Every transform must check exact MatchId, LobbyId, StartToken, attempt identity, and current State.
3. If every roster member has verified Arrivals evidence, derive Completed inside the transform and clear stale Failed/Retrying entries.
4. A TeleportAsync error is an attempt-level observation, not permission to reset the entire transfer record.
5. Store per-attempt dispatch result separately: Requested, APIReturned, APIError, ArrivalObserved, Ambiguous, or ManualReview.
6. Preserve arrival as stronger evidence than a delayed failure callback for the same user and transfer identity.
7. If an error arrives after Completed, record a bounded diagnostic only; do not mutate participant or transfer terminal state.

This is a source-ordering risk, not a reproduced runtime defect.

## 4. Durable per-user transfer state

Replace independent boolean maps as the long-term source of truth with a per-user state record (legacy maps may remain as derived indexes during a migration):

| State | Meaning |
|---|---|
| NotRequested | No transfer attempt dispatched for this participant. |
| LaunchRequested | A full-roster launch intent is durably claimed. |
| Dispatching | Exact attempt token owns the dispatch boundary. |
| DispatchAmbiguous | API outcome is unknown; no automatic duplicate dispatch. |
| Failed | Correlated failure observed and no verified arrival exists. |
| RetryClaimed | A specific worker owns one retry generation. |
| Arrived | Verified MatchId + reserved server + roster identity. |
| ManualReview | Automatic recovery is exhausted or contradictory evidence exists. |
| Completed | Whole roster arrived; terminal match-transfer state. |

Legal transitions must be encoded inside UpdateAsync transforms. Arrived cannot transition to Failed or RetryClaimed. Completed cannot transition backward. ManualReview requires an explicit operator resolution record before any retry authorization.

## 5. Retry claim ownership

Each per-user retry claim should contain:
- ClaimToken: unique opaque token for this attempt;
- ClaimGeneration: monotonic integer;
- AttemptId: stable dispatch-attempt identity;
- OwnerJobId: diagnostic ownership only, not the fencing primitive;
- LeaseUntil and UpdatedAt;
- State and bounded FailureCode.

The worker must:
1. claim via compare-and-swap in UpdateAsync;
2. retain returned ClaimToken/Generation;
3. re-read/validate exact token, generation, StartToken, MatchId, and Arrivals immediately before TeleportAsync;
4. after any yield, verify it still owns the claim before another durable mutation;
5. write result only if the exact token/generation still matches;
6. never clear a successor's lease;
7. treat arrival as superseding retry ownership;
8. treat lease expiry as permission to attempt reconciliation/claim only after the old dispatch ambiguity is resolved—not proof that the old worker stopped.

A stale worker with an expired token must not dispatch or write results. The claim token, not JobId or UserId, is the authority.

## 6. Ambiguous TeleportAsync semantics

A thrown call or timeout is not sufficient proof that no teleport side effect occurred. A safe recovery contract distinguishes:
- definitely not dispatched (failure before invocation);
- invocation attempted, outcome unknown;
- API returned without error;
- one or more verified arrivals;
- all roster members verified arrived;
- terminally rejected/cancelled by explicit policy.

No automatic full-roster relaunch is permitted from DispatchAmbiguous based only on age or watcher exhaustion. Reconcile durable arrivals and any platform-observable evidence first. If the outcome remains unknown, preserve ManualReview rather than creating duplicate teleport operations.

For a per-user retry, a new generation can only be claimed after the previous attempt is conclusively non-active or explicitly resolved. A lease timeout alone is not enough when TeleportAsync may still be in flight.

## 7. Durable recovery and operator queue

A durable recovery record must be discoverable independently of MatchCoordinator's local watcher maps. It should include:
- LobbyId, MatchId, StartToken (or protected reference);
- immutable roster fingerprint;
- transfer State and state version;
- per-user state and latest attempt generation;
- arrival evidence;
- failure evidence and source/correlation identity;
- retry exhaustion and watcher exhaustion reason;
- next eligible recovery action;
- operator disposition, actor, timestamp, and reason.

The queue is a discovery mechanism; the transfer record is authoritative. Reconciliation must be idempotent and repair missing/stale index entries. Do not place secrets, raw teleport payloads, or unnecessary player data in operator-facing diagnostics.

## 8. Arrival precedence

Verified arrival is authoritative only for the exact MatchId, LobbyId, reserved server ID, and roster UserId. Once established:
- clear stale failure and retry claims for that user;
- reject later failure callbacks as state mutations;
- allow idempotent duplicate arrival reads to return the existing Arrived disposition;
- do not let a stale callback for an older StartToken affect a newer transfer;
- if identity evidence conflicts, move to ManualReview rather than overwriting either record.

## 9. Clock and worker lifecycle

- Obtain current time inside each UpdateAsync transform invocation when calculating lease expiry.
- Use monotonic ClaimGeneration and tokens for ownership; timestamps are not locks.
- Give MatchBackend and MatchCoordinator service generations. Destroy invalidates local workers.
- After each yield, recheck service generation, exact Player instance, current transfer state, and claim token before publishing events or initiating another side effect.
- An in-flight TeleportAsync cannot be claimed cancelled merely because Destroy ran. Preserve durable ambiguity for reconciliation.

## 10. Acceptance criteria for future authorized implementation

- Completed cannot be downgraded by any failure/retry/late callback path.
- Arrived cannot coexist with an active retry claim or actionable failure for the same exact transfer identity.
- A stale retry worker cannot dispatch or mutate after a successor generation claims ownership.
- An expired lease does not automatically authorize a duplicate teleport while the previous side effect is ambiguous.
- Every ambiguous launch and exhausted retry remains durably discoverable after coordinator/server restart.
- Every operator resolution is explicit, auditable, and token-bound.
- No new retry or launch is authorized solely because a local watcher ended.
- Admission workers cannot publish Accepted after service destruction or Player replacement.

These are design criteria only and do not authorize test creation or execution.

## 11. Status

No game source was edited. No tests, Studio sessions, runtime simulations, telemetry rollout, human playtesting, publishing, or deployment occurred. Transfer and arrival modules remain source-authored but not operationally verified. V1 remains incomplete and not monetized.
