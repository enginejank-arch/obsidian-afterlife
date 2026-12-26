# MatchBackend — Transfer Attempt Ownership and Monotonic Recovery Contract

Version: 1.0
Status: Proposed source-reconciled contract — implementation not authorized
Module: `src/server/Services/MatchBackend.lua`
Related: [[MatchBackend Transfer Monotonicity, Attempt Ownership, and Restart Recovery Review]], [[Transfer Recovery State Machine Contract]], [[MatchPlaceBootstrap - Composition and Shutdown Contract]]

---

## 1. Ownership

- MatchBackend owns durable transfer records, attempt identities, arrival evidence, retry claims, and recovery disposition.
- MatchCoordinator owns orchestration, local watchers, and lobby transition requests.
- LobbyService owns in-memory lobby state and voting only.
- MatchArrivalService validates teleport provenance and submits arrival evidence.
- Bootstrap owns service generation lifecycle and shared shutdown deadline.

## 2. Identity model

Every transfer is identified by LobbyId + StartToken + MatchId.

Every full launch and per-player retry additionally has:
- AttemptId
- ClaimToken
- ClaimGeneration
- DispatchState
- ClaimedAt
- LeaseUntil

StartToken identifies a start operation, not a particular teleport attempt. It must never be used as the only fence for attempt-specific callbacks.

## 3. Monotonic state rules

- Completed is absorbing.
- Rejected is absorbing.
- Cancelled requires an authorized cancellation disposition and proof no dispatch remains possible.
- Arrival evidence dominates stale failure callbacks.
- Stale claim/attempt callbacks cannot mutate a newer attempt.
- Lease expiry permits inspection/recovery, not automatic duplicate dispatch.
- Unknown states fail closed into NeedsReconciliation and remain indexed.

## 4. Full launch protocol

1. Validate immutable prepared match and authoritative roster.
2. Atomically claim a new AttemptId/ClaimToken/ClaimGeneration.
3. Revalidate exact claim inside the durable transform immediately before dispatch.
4. Persist Dispatching before calling TeleportAsync.
5. Do not treat a successful TeleportAsync return as proof of arrival.
6. After return/error, update only the exact current attempt and preserve any terminal state.
7. If the result is ambiguous, persist NeedsReconciliation and retain recovery ownership.
8. A later recovery worker must inspect arrival evidence before any new full launch.

## 5. Per-player retry protocol

- Each player attempt has independent AttemptId and claim generation.
- Retry claims cannot be stolen solely because LeaseUntil expired while an external teleport may still be in flight.
- An expired dispatch lease moves to Ambiguous/NeedsReconciliation.
- TeleportInitFailed must be correlated to the exact local Player instance and attempt. If the platform event cannot identify one unambiguous attempt, do not mutate a newer attempt.
- Retry budget exhaustion creates durable operator work, not silent completion.

## 6. Durable recovery discovery

Every nonterminal transfer must be discoverable after process restart through a durable index/work queue. The canonical transfer record remains the source of truth. Recovery index updates must be idempotent and revision-aware.

## 7. Lifecycle

MatchBackend and MatchCoordinator use Running → Stopping → Destroyed plus lifecycle generation. Destruction invalidates workers before disconnecting signals. Every post-yield continuation revalidates its generation. Already-dispatched platform teleports remain ambiguous until reconciled; local cancellation cannot undo them.

## 8. Shutdown report

Proposed aggregate fields:
- ActiveOperationCount
- InvalidatedWorkerCount
- ExternalDispatchInFlightCount
- DurablePendingTransferCount
- NeedsReconciliationCount
- RetryExhaustedCount
- SanitizedFailureCodes

No raw access codes, player secrets, or full teleport metadata are exposed to clients.

## 9. Status

Design only. Current source has durable transfer records and roster-arrival verification, but no unique per-attempt durable claim identity, no strict absorbing-terminal guard on every exception write, no durable restart discovery index, and no complete post-yield generation fence. No source implementation or verification is authorized.
