# AFTERLIFE — MatchBackend Transfer Recovery API Contract v1

Status: Current MatchBackend provides durable preparation, launch, arrival, and retry primitives. This document specifies required recovery semantics; no implementation is included.

## Current public operations
- `PrepareMatch(player, snapshot, startToken)`
- `ReconcileStart(lobbyId, startToken)`
- `LaunchTransfer(lobbyId, startToken, prepared, snapshot)`
- `RecordArrival(lobbyId, matchId, player, privateServerId)`
- `GetMatchRecord(lobbyId, matchId, privateServerId)`
- `RetryFailedPlayers(lobbyId, startToken, prepared)`
- `ReconcileTransfer(lobbyId, startToken)`
- `Destroy()`

## Required identities
- LobbyId, MatchId, StartToken, immutable roster fingerprint;
- exact per-user AttemptId;
- ClaimToken and monotonic ClaimGeneration for each retry claim;
- reserved server ID and destination PlaceId.

## Required state invariants
1. Completed is terminal and cannot regress to Pending, Launched, Failed, or RetryClaimed.
2. Verified Arrived evidence supersedes delayed failure/retry callbacks for the same transfer identity.
3. Failure/dispatch observations are attempt-level records, not unconditional global State rewrites.
4. Every retry claim is token/generation-fenced in UpdateAsync and before/after yielding side effects.
5. Lease expiry alone does not prove a previous TeleportAsync side effect stopped.
6. Ambiguous dispatch is not automatically relaunched; reconcile arrivals and require explicit disposition if uncertainty remains.
7. Durable recovery discovery survives MatchCoordinator Destroy and server replacement.
8. Arrival and terminal state transitions are idempotent and monotonic.

## Per-user states
NotRequested, LaunchRequested, Dispatching, DispatchAmbiguous, Failed, RetryClaimed, Arrived, ManualReview. Whole-transfer Completed is terminal.

## Recovery evidence
Persist attempt ID, generation, state version, lease, failure category, arrival evidence, exhaustion reason, and operator disposition. Do not expose raw tokens in logs.

## Current known gaps
TRANSFER-002: retry lease has no unique token/generation.  
TRANSFER-003: LaunchRequested ambiguity has no durable recovery owner/queue.  
TRANSFER-005: retry time is captured before UpdateAsync transform.  
TRANSFER-006: late failure can contradict verified arrival.  
TRANSFER-007: TeleportAsync error handling can regress Completed to Pending.  
ARRIVAL-002: delayed admission worker can publish after Destroy without post-yield ownership check.

See `04 - Research/42 - Transfer Retry Ownership Monotonic Arrival and Ambiguous Dispatch Contract.md`.
