# AFTERLIFE — Transfer Arrival Precedence and Recovery Exhaustion Static Review

Date: 2026-12-26  
Review mode: GitHub-only static source review  
Game source baseline: `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`  
Implementation status: Static-reviewed; design follow-up only.

## Scope

Reviewed:

- `MatchBackend.lua`: `RecordArrival`, `_recordTeleportFailure`, `LaunchTransfer`, and `RetryFailedPlayers`.
- `MatchCoordinator.lua`: start and transfer reconciliation watchers, `BeginTransfer`, and `RecoverTransfer`.
- `MatchArrivalService.lua`: admission retry worker and post-arrival event publication.
- `LobbyService.lua`: transfer state and completion.
- `MatchService.lua`: disconnect outcome and cleanup boundaries.

This pass does not reproduce failures. It records source-level ordering and state-integrity risks.

## TRANSFER-006 — Late teleport-failure callback can reintroduce failure evidence after verified arrival

**Status:** Static-reviewed; state-monotonicity design required.

### Evidence

`MatchBackend:RecordArrival` marks a roster member as arrived, removes that member from `FailedUserIds`, and clears their retry lease in the same durable record update.

The separate `_recordTeleportFailure` path later copies `FailedUserIds` and unconditionally sets the user's failure flag when the StartToken matches. It does not check whether the same user's durable `Arrivals` entry is already true, and it does not clear or reconcile the failure flag against arrival evidence.

The failure event is dispatched asynchronously from `TeleportInitFailed`. The arrival and failure callbacks can therefore race. A late failure callback can leave a record in which the same participant is both Arrived and Failed. The retry candidate scan excludes arrived users, so this does not directly authorize a retry for that user, but it creates contradictory durable evidence and can mislead operations or later recovery code.

### Design requirements

1. Treat verified arrival as monotonic, authoritative evidence for the exact MatchId, reserved server, and roster user.
2. In every failure-record transform, if `Arrivals[userId] == true`, do not set `FailedUserIds[userId]`; clear any stale failure/retry entries instead.
3. Define an explicit per-user transfer state rather than relying on independent boolean maps: Pending, LaunchRequested, Failed, RetryClaimed, Arrived, and terminal Conflict/ManualReview as needed.
4. Enforce legal state transitions inside every durable transform; no late callback may move Arrived back to Failed or RetryClaimed.
5. Include an event/attempt identity in diagnostics so operators can distinguish late callback ordering without logging secrets.
6. Preserve idempotency when callbacks are delivered more than once or in a different order.

## TRANSFER-001 / TRANSFER-005 / TRANSFER-002 — Recovery worker lifetime and lease details reconfirmed

These are not new root-cause IDs, but this review confirms the operational interaction:

- MatchCoordinator watchers run for configured bounded attempts and then clear their process-local watcher flag. Exhaustion is logged, but no durable operator queue or restart enumeration is created by the watcher itself.
- RetryFailedPlayers reads a timestamp before the UpdateAsync transform and writes lease expiry from that captured timestamp. This preserves the previously recorded TRANSFER-005 stale-clock concern if the transform is delayed or retried.
- Retry leases identify a participant and expiry/attempt count but do not carry a unique claim token/generation. A worker that resumes after lease expiry cannot prove that it still owns that participant's retry.
- Arrival clears the retry lease, but a worker already past the claim step can continue toward TeleportAsync without a post-yield ownership check.

### Design requirements

1. Persist retry claim token, generation, and exact transfer identity per user.
2. Read the authoritative clock inside each UpdateAsync transform.
3. Before TeleportAsync and after every yield, verify that the exact claim token/generation is still current and that no arrival has superseded it.
4. Reconcile every expired or exhausted operation through a durable queue/index that survives coordinator shutdown and server replacement.
5. Distinguish bounded automatic retry exhaustion from terminal transfer failure; expose operator disposition and safe manual recovery actions.
6. Do not infer launch success from a local watcher or TeleportAsync invocation alone; use durable per-user arrival evidence.

## ARRIVAL-002 refinement — Admission retry must not publish after teardown

`MatchArrivalService:Start` schedules delayed retries for Pending admissions. The retry closure checks `_destroyed` before beginning, but `HandlePlayerAdded` itself can yield during backoff. After it returns, the local `admit` worker clears its in-flight marker and may publish Accepted attributes and fire `PlayerAdmitted` without a second destroyed/player-instance check.

The earlier ARRIVAL-002 finding already covers admission workers resuming after Destroy. This review narrows the required fence: after every yielding admission attempt, before setting attributes, firing events, or kicking, recheck service generation, exact Player instance, and parent membership. Destroy should invalidate the generation and prevent post-destroy publication.

## TRANSFER / LOBBY / SHUTDOWN operational design

A complete recovery contract should make the following durable and inspectable:

- Match/lobby/start-token identity and immutable roster.
- Per-user launch attempt identity and lease ownership.
- Per-user arrival as authoritative terminal evidence.
- Per-user failure and retry history with timestamps and reason categories.
- Coordinator watcher state and exhaustion reason.
- A durable operator queue for ambiguous launch, retry, or admission outcomes.
- An audit trail for operator resolution and any manual re-teleport authorization.

Do not mark a lobby complete solely because a local worker ended. Do not reset an ambiguous launch to NotLaunched without proving no teleport was issued. Do not automatically retry a participant whose durable arrival is already recorded.

## Status and constraints

- Game source files were not changed.
- No tests, Studio sessions, runtime simulations, playtesting, publishing, or deployment were performed.
- These are static source observations and design requirements, not runtime-confirmed defects.
- V1 remains incomplete, operationally unverified, and not monetized.
