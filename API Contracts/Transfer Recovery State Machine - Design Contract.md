# AFTERLIFE — Transfer Recovery State Machine Design Contract

Status: Proposed design. No runtime changes made. Derived from static review of MatchBackend and MatchCoordinator.

## Problem

MatchBackend durably records LaunchRequested before TeleportAsync. A process can stop between writing the claim and calling TeleportAsync, or after calling it but before persisting the result. Reconciliation cannot safely infer whether a second full-roster launch is safe. Current coordinator watchers are process-local and bounded.

## Invariants

1. One MatchId maps to one LobbyId, StartToken, PlaceId, ReservedServerId, and frozen roster.
2. No client-provided TeleportData field is authoritative; it is only a lookup hint.
3. Arrival is confirmed only by source PlaceId, source GameId, actual private server ID, durable roster membership, and MatchId validation.
4. Once any player has arrived, recovery must never send already-arrived players again.
5. Full-roster relaunch is forbidden after any arrival unless an explicit, owner-approved recovery state proves it safe.
6. Every retry is idempotent per player and bounded.
7. A server shutdown never marks a transfer complete merely because cleanup began.

## Proposed durable state model

- Prepared: immutable match and roster created; no launch claim.
- ClaimHeld: one JobId owns a time-bounded launch claim with monotonic ClaimGeneration.
- TeleportCallEntered: claim owner persisted intent immediately before TeleportAsync.
- TeleportCallReturned: call returned success or a classified failure; do not equate call return with player arrival.
- Launched: at least one authoritative arrival or a persisted successful launch response has been recorded.
- Partial: one or more arrivals exist and one or more roster members remain outstanding.
- RetryClaimed: per-user retry lease is held for a specific non-arrived roster member.
- Completed: every roster member has an authoritative arrival record.
- RecoveryRequired: safe automated recovery cannot determine whether launch was attempted.
- Abandoned: explicit terminal owner/operator action; never inferred from timeout alone.

## Durable record fields

- MatchId, LobbyId, StartToken, PlaceId, ReservedServerId, source universe/place IDs.
- Immutable roster and map ID.
- State, CreatedAt, UpdatedAt, schema version.
- ClaimOwnerJobId, ClaimGeneration, ClaimExpiresAt.
- TeleportCallEnteredAt, TeleportCallResult, TeleportFailureCode (allowlisted).
- Arrivals keyed by UserId with server ID and arrival time.
- Failures keyed by UserId with attempt count, reason code, and last attempt time.
- Retry leases keyed by UserId with owner JobId, lease expiry, and generation.
- Last reconciliation timestamp and operator-safe diagnostic state.

Never store or expose StartToken, private server identifiers, or other transfer secrets in public lobby snapshots, client attributes, analytics, or user-visible logs.

## Recovery rules

### No arrivals, claim expired, TeleportCallEntered absent
Candidate for a new claim generation after verifying no newer owner and no launch intent. This is the only state that may be considered safe for a full launch retry.

### No arrivals, TeleportCallEntered present, outcome unknown
Move to RecoveryRequired. Do not automatically full-relaunch. Reconcile reserved-server arrivals and transfer state conservatively; require operator escalation if evidence remains ambiguous.

### Partial arrivals
Keep existing arrivals immutable. Retry only known non-arrived players with active, eligible player instances and unexpired per-user retry claims. Do not change MatchId or ReservedServerId.

### All arrivals
Commit Completed only after the durable record contains every unique roster UserId exactly once.

### Retry exhaustion
Keep an explicit RecoveryRequired state and an actionable diagnostic; do not silently discard the match or mark it complete.

## Coordinator responsibilities

- Acquire/renew/release claim with compare-and-set semantics.
- Persist each launch milestone before moving to the next external side effect.
- Reconcile after uncertain API returns and on server startup.
- Use per-player retry leases to prevent duplicate retries across coordinators.
- Keep all watcher loops bounded in memory but make the durable record recoverable by a later server/authorized operator.
- Keep transfer state transitions monotonic except for explicit, documented retry substates.

## Operator recovery surface

Future operator tooling should display MatchId, lobby ID (redacted where appropriate), roster counts, arrival counts, failure reason codes, claim age, retry count, and recovery state. It must not reveal StartToken, reserved server IDs, raw teleport data, or private player information.

## No-testing / no-implementation boundary

This is a design artifact only. No source code, runtime behavior, tests, Studio settings, or deployment were changed.

## Static review delta — 2026-12-26 (research 23)

The existing proposed state machine already anticipates durable claim ownership, TeleportCallEntered, RecoveryRequired, per-user retry lease owner JobId/generation, and startup reconciliation. The current MatchBackend source does not yet implement these design fields. Research 23 adds a concrete finding: current per-player retry leases contain only LeaseUntil and Attempt, so an in-flight yielding TeleportAsync is not fenced when the lease expires (TRANSFER-002). Current LaunchRequested has no claim lease/owner and ReconcileTransfer remains Pending, with no startup enumerator or operator disposition (TRANSFER-003). TeleportInitFailed attribution uses a process-local UserId mapping without operation correlation (TRANSFER-004).

The design also needs a cross-service commitment rule: LobbyService permits LeaveLobby while Transferring, while the durable backend roster remains frozen (LOBBY-006). Add a separate owner-approved post-commit withdrawal policy; do not assume the transfer state machine alone defines the user's right to leave.

Current status remains Proposed design / Source-authored service / Static-reviewed / Not integrated into a durable recovery operator. No source implementation or tests were performed.
