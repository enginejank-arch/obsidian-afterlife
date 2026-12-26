# AFTERLIFE — Retry Lease Clock Semantics and Recovery Ownership Static Review

Audit date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`.
Reviewed modules: MatchBackend, MatchCoordinator, MatchArrivalService.
Method: GitHub-only static source review. No tests, Studio, runtime simulation, playtesting, deployment, or source edits.

## Finding

### TRANSFER-005 — Retry lease expiry is computed from a timestamp captured before UpdateAsync

Evidence: `RetryFailedPlayers` assigns `local now = self:_now()` before entering `_write`, then the UpdateAsync transform compares existing `LeaseUntil` against that captured value and writes new `LeaseUntil = now + RetryLeaseSeconds`. UpdateAsync transforms may be invoked more than once and may run after contention or delay. A retried transform therefore reuses an older timestamp rather than deriving lease expiry from the invocation that actually commits.

Impact: A newly committed retry lease can have less remaining lifetime than configured, or already be expired if the update is delayed long enough. That can allow another server to claim the same player's retry while the original TeleportAsync operation is still unresolved. This compounds TRANSFER-002: the record also lacks a unique claim owner/fencing token, so an expired lease cannot distinguish a stale worker from a legitimate successor.

Design: Read the clock inside each UpdateAsync transform invocation and derive both expiry comparison and new expiry from that invocation's timestamp. Persist a unique claim token and monotonic generation per user/attempt. Every post-yield result update must compare the exact claim token/generation and transfer identity before mutating the record. Lease renewal and expiry must account for ambiguous external side effects; expiration alone is not proof that TeleportAsync did not occur. Keep the retry attempt counter monotonic and make arrival evidence dominate stale failure/retry updates.

Status: Static source finding; no behavior changed.

## Related lifecycle observations

- RetryFailedPlayers first reads a record, gathers process-local Player objects, then atomically claims eligible failed users. The durable claim is the boundary that must fence the later TeleportAsync side effect.
- If a claimed Player disappears before the teleport list is built, the claim remains until lease expiry; a future recovery worker can retry after expiry. This is bounded delay, but needs explicit status/diagnostics.
- A TeleportAsync exception changes the overall record to Pending while the per-user retry leases remain. Recovery must preserve those leases and reconcile arrivals before reclaiming.
- MatchCoordinator watchers are bounded and process-local. Destroy clears watcher maps but does not cancel already-running workers inside yielding calls; existing MATCH-003 and TRANSFER-001 cover lifecycle/restart concerns.
- MatchArrivalService retries Pending admission with delayed callbacks. Its existing ARRIVAL-002 design needs per-player worker generations so a stale delayed callback cannot outlive service destruction or a newer admission attempt.

## Design requirements to carry forward

1. Compute lease time inside each UpdateAsync transform invocation.
2. Add per-user claim token + generation; compare them on every completion/failure/renewal mutation.
3. Define whether a TeleportAsync call is merely invoked, returned, or independently evidenced by arrival; do not conflate these milestones.
4. Keep verified arrival as authoritative and prevent stale failure callbacks from reintroducing retry eligibility for an arrived user.
5. Add durable restart enumeration and an operator-visible queue for unresolved claims, expired leases, retry exhaustion, and ambiguous teleport outcomes.
6. Keep transfer identity immutable across LobbyId, StartToken, MatchId, reserved server, destination PlaceId, roster, and attempt generation.
7. Specify cleanup behavior for claimed users who disconnect before the side effect begins.

## Explicit non-claims

- No tests, Studio, runtime simulations, or human playtests were run.
- No game source code was changed.
- No transfer behavior was implemented or altered.
- No deployment or publishing occurred.
- V1 remains incomplete, operationally unverified, and not monetized.
