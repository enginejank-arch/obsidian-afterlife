# AFTERLIFE — Transfer Recovery, Lease Ownership, and Lobby Commitment Static Review

Audit date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`, tree `5f756b938e37bebaab95fc9e590323c38f7ff552`.
Method: GitHub-only static review of MatchBackend, MatchCoordinator, MatchArrivalService, LobbyService, MapVoteService, WaitingRoomServer, LobbyPolicy, and MultiplayerConfig.
Boundary: no tests, Studio, runtime simulation, playtesting, deployment, publishing, or source edits.

## Findings

### TRANSFER-002 — Per-player retry leases have expiry but no unique owner/fencing token
Evidence: RetryFailedPlayers writes `RetryingUserIds[userId] = { LeaseUntil, Attempt }` in UpdateAsync, then performs a yielding TeleportAsync outside the transform. The lease contains no worker/operation owner token. If the teleport call remains unresolved beyond RetryLeaseSeconds, another server can claim the same player's expired lease while the original worker is still active.
Impact: Two recovery workers can attempt to teleport the same player concurrently after lease expiry. The in-process `_inFlight` map prevents overlap only within one MatchBackend instance and cannot fence a second server or a stale worker.
Design: Persist a unique retry claim token and attempt generation per player. The claim owner must re-read/validate ownership before side effects and before writing results. Define a lease renewal/heartbeat or an explicit maximum side-effect window; expiry alone must not authorize a second teleport while the first operation's outcome is ambiguous. Preserve monotonic attempt count and make arrival/failure updates conditional on the current claim generation.
Status: Static source finding.

### TRANSFER-003 — LaunchRequested is an ambiguous durable state without a claim lease or operator disposition
Evidence: LaunchTransfer atomically changes Prepared/NotLaunched to LaunchRequested before TeleportAsync. The code explicitly treats LaunchRequested as potentially claimed by another server or crashed between claim and TeleportAsync, and therefore refuses to launch again. ReconcileTransfer returns Pending for this state. There is no persisted claim owner, lease expiry, launch-intent nonce lifecycle, restart enumerator, or operator disposition in the inspected source.
Impact: A crash after the durable claim but before the teleport call can leave a transfer permanently Pending. This avoids duplicate full-roster teleport attempts but has no deterministic safe recovery path. Bounded MatchCoordinator watchers can eventually exhaust their window and stop watching.
Design: Add a durable launch claim identity and explicit phases that distinguish claim acquired, side effect initiated, side effect acknowledged, and arrival observed. Because TeleportAsync outcome can be uncertain, recovery must reconcile actual arrivals and platform signals before deciding whether another launch is safe. Provide an operator-visible unresolved state and owner-approved terminal disposition; do not blindly relaunch.
Status: Static source finding; overlaps existing TRANSFER-001 and LOBBY-005 recovery-queue concerns.

### LOBBY-006 — LeaveLobby remains available after transfer commitment, while backend roster is frozen
Evidence: LobbyService:LeaveLobby rejects Closed but otherwise removes the member. A departure while Locked invalidates the start token and reopens the lobby; a departure while Transferring does not invalidate the token or change the transfer state. MatchBackend's prepared roster is durable and remains unchanged. WaitingRoomServer exposes LeaveLobby without an explicit Transferring-state policy.
Impact: A member can leave the in-memory lobby after transfer commitment even though the durable transfer still expects that member. The product behavior is undefined: the user may believe they withdrew while the backend continues to regard them as part of the match roster. PlayerRemoving during transfer has the same frozen-roster mismatch.
Design: Obtain an explicit owner decision for the transfer commitment boundary. Options to evaluate: disallow voluntary leave after commitment and explain the locked state; support an explicit durable withdrawal that updates backend roster under a safe protocol; or treat post-commit departure as a transfer failure with a defined cancellation/rejoin/refund path. Never mutate the durable roster implicitly from the in-memory lobby service.
Status: Static source finding; owner policy unresolved.

### TRANSFER-004 — Teleport failure attribution is process-local and keyed only by UserId
Evidence: TeleportInitFailed looks up the current `_activeByUserId[player.UserId]` entry and asynchronously records a failure for that entry's LobbyId/StartToken. The event handler receives player, result, message, and destination PlaceId, but the local mapping has no event-correlated operation identity. The retry path stores MatchId, while the initial full launch mapping stores only LobbyId and StartToken.
Impact: The service cannot prove from the event payload alone that a delayed failure notification belongs to the currently mapped transfer operation if a player has overlapping/replaced attempts to the same destination. The local mapping is also lost on process restart, so failure attribution depends on the live process that initiated the teleport.
Design: Define one active transfer operation per player and destination, with explicit generation and lifecycle. Prevent overlapping operations; clear mappings conditionally by generation; record attempt identity and expected destination durably before dispatch. Treat uncorrelated failure notifications as diagnostics requiring reconciliation, not permission to mutate an arbitrary current operation.
Status: Attribution limitation/design risk; no claim that Roblox emits out-of-order notifications in this exact scenario.

## Existing positive controls
- Backend UpdateAsync claims are atomic within the durable record and start tokens bind lobby start attempts.
- RecordArrival verifies MatchId, actual private-server ID, and roster membership before accepting a player.
- TeleportData is treated as a lookup hint, not proof of admission.
- RetryFailedPlayers uses per-player leases and cumulative attempt counters; the missing piece is cross-process lease ownership/fencing.
- LobbyService invalidates a Locked start attempt when a member leaves before transfer commitment.
- WaitingRoomServer applies exact-key request schemas, per-action token buckets, profile-loaded gating, and host checks for starting a vote.

## Required contract and backlog updates
1. MatchBackend: durable retry claim owner token/generation and stale-worker fencing.
2. MatchBackend: explicit recovery design for LaunchRequested ambiguity and an operator queue.
3. LobbyService/MatchCoordinator: owner-approved post-commit departure policy and roster reconciliation.
4. MatchBackend: transfer attempt identity and conditional TeleportInitFailed attribution.
5. MatchCoordinator: durable recovery enumeration across process restarts; local watcher windows are not a durable queue.

## Explicit non-claims
- No tests, Studio, runtime simulations, or human playtests were run.
- No game source code was changed.
- No transfer or lobby behavior was implemented or altered.
- No deployment or publishing occurred.
- V1 is not complete, operationally verified, or monetized.