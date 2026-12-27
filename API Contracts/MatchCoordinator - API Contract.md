Ruined Season — MatchCoordinator API Contract

Module: MatchCoordinator.lua
System: Multiplayer Foundation
Version: 1.1
Status: Proposed contract — reconciled with MatchBackend 1.1; implementation pending
Depends on: LobbyService.lua, MatchBackend.lua

---

1. Purpose

"MatchCoordinator" manages the transition from an authorized Waiting Room lobby start to a reserved match server.

It coordinates:

- Start authorization.
- Match-server preparation.
- Transfer initiation.
- Transfer reconciliation.
- Backend communication.
- Completion confirmation.
- Duplicate-operation prevention.
- Recovery from uncertain outcomes.

It does not own lobby membership or directly mutate LobbyService internal tables.

---

2. Ownership Boundaries

LobbyService owns:

- Lobby records.
- Membership.
- Host ownership.
- Lobby revisions.
- Start authorization.
- Start tokens.
- Lobby lifecycle transitions.
- Transfer completion records.

MatchCoordinator owns:

- Start coordination.
- Match preparation requests.
- Transfer orchestration.
- Reconciliation.
- In-progress operation guards.
- Coordinator-local operational state.

MatchBackend owns:

- Reserved match-server preparation.
- Backend-side idempotency.
- Transfer launch operations.
- Authoritative transfer status.
- Durable reconciliation records.

WaitingRoomServer owns:

- Client RemoteEvents.
- Rate limiting.
- Client-facing responses.
- Initial transfer invocation after acceptance.
- Serialized notification delivery.

The server bootstrap constructs and shares the same service and coordinator instances.

---

3. Dependencies

The coordinator requires:

- "LobbyService"
- "Backend"

Optional dependencies may include:

- "Clock"
- Logging callbacks.
- Operational configuration.

Dependencies must be validated during construction.

The coordinator must not create another LobbyService instance.

---

4. Canonical Lobby Snapshot

The canonical lobby identifier field is:

"Id"

The coordinator must use:

"snapshot.Id"

It must not assume that the snapshot contains "LobbyId".

The snapshot must be validated before it is used.

The coordinator must not trust client-provided snapshots.

The secret StartToken is passed separately and must never be included in a public snapshot.

---

5. Public API

"AcceptStart(player, snapshot, startToken)"

Accepts a start attempt for coordination.

Requirements:

- Caller must be a valid server-side Player.
- Snapshot must be valid.
- Snapshot.Id must be present.
- StartToken must be present and valid.
- The lobby must have an authorized Locked start.
- The coordinator must prevent duplicate acceptance of the same transfer.
- Match preparation must be validated.

The coordinator must not accept arbitrary client-supplied lobby data.

Returns a strict status tuple:

- "Accepted", preparedMatch, nil — backend preparation is durably accepted and preparedMatch passes the MatchBackend 1.1 schema.
- "Rejected", nil, reason — definitive rejection only.
- "Pending", nil, reason — outcome is uncertain and must be reconciled.

The adapter must never infer acceptance from a boolean alone or call BeginTransfer without the validated preparedMatch.

The adapter must distinguish definitive rejection from uncertainty.

A definitive rejection may be eligible for revision-protected cancellation.

An uncertain result must not automatically cancel the start.

Initial transfer requirement

After "AcceptStart" succeeds, WaitingRoomServer must immediately invoke:

"BeginTransfer(lobbyId, startToken, preparedMatch, snapshot)"

The adapter must not silently defer the initial attempt indefinitely.

There must be one clearly designated owner of the initial transfer invocation.

The initial transfer must not be duplicated by both the adapter and coordinator.

---

6. Match Preparation

"Backend:PrepareMatch(player, snapshot, startToken)"

Requests preparation of a reserved match server.

The backend must make this operation idempotent for the exact pair:

"(lobbyId, startToken)"

A retry must not create another reserved match for the same start attempt.

The backend must not trust a client-provided snapshot or client-reported player roster.

Preparation must use the authoritative server-side locked roster.

Required result contract

Success:

"true, preparedMatch, nil"

Definitive failure:

"false, nil, reason"

Uncertain result:

The coordinator must treat exceptions, timeouts, malformed responses, and unknown outcomes as pending until reconciled.

The implementation must not interpret an arbitrary non-nil return value as a valid prepared match.

Prepared match validation

A prepared match must be a strictly validated server-side structure.

It must identify the correct match and reserved destination.

The implementation must define and validate the exact required fields before integration approval.

The exact schema is defined by MatchBackend API Contract 1.1 and must account for:

- MatchId.
- LobbyId.
- StartAttemptId.
- TransferId.
- PlaceId.
- ReservedServerId.
- MapId.
- RosterUserIds.
- SchemaVersion.
- PreparedAt.

ReservedServerId is a server-generated routing identifier. Keep it server-side and never include it in client snapshots, public RemoteEvents or client-facing logs. The new design does not use deprecated ReservedServerAccessCode APIs.

The exact schema and Roblox place configuration must be finalized before the backend is considered production-ready.

---

7. Start Reconciliation

"Backend:ReconcileStart(lobbyId, startToken)"

Determines the authoritative status of an earlier preparation attempt.

Supported outcomes:

Outcome| Meaning
Accepted| Backend confirms that the start was accepted.
Rejected| Backend definitively confirms that the start was rejected.
Pending| Backend cannot yet determine the final outcome.

The callback must return a documented, strictly validated result structure.

Accepted result

An Accepted result must provide a valid prepared match or enough authoritative information to recover it.

If the backend reports Accepted but does not provide the prepared match:

1. Attempt an authoritative recovery or idempotent preparation operation.
2. Validate the recovered result.
3. Continue only when a valid prepared match is available.
4. Otherwise remain Pending.

Never report a usable accepted start without a valid prepared match.

Rejected result

Only a definitive backend rejection permits the adapter to consider revision-protected cancellation.

Pending result

The start remains unresolved.

Do not:

- Cancel the start.
- Reopen the lobby.
- Create a second start attempt.
- Assume preparation failed.

---

8. Transfer Initiation

"BeginTransfer(lobbyId, startToken, preparedMatch, snapshot)"

Initiates the transfer process.

This is the canonical four-argument signature.

Required sequence:

1. Validate coordinator state.
2. Validate lobby identifier and token.
3. Validate the prepared match.
4. Validate the snapshot.
5. Claim the per-transfer in-progress guard.
6. Perform any yielding backend or service operations.
7. Authenticate and mark the lobby Transferring.
8. Reconcile previous backend transfer activity.
9. Launch only when authoritative status permits.
10. Confirm completion only after authoritative backend confirmation.

Concurrency protection

The per-transfer in-progress guard must be claimed before the first operation that can yield.

The guard must prevent concurrent calls for the same:

"(lobbyId, startToken)"

It must be cleared on every exit path, including errors and exceptions.

Do not place the guard after "MarkTransferring", backend reconciliation, or another yielding operation.

---

9. Lobby Transfer State

"LobbyService:MarkTransferring(lobbyId, startToken)"

Must authenticate the exact active token.

It must support idempotent success when the same valid transfer has already entered Transferring.

A different token must be rejected.

The coordinator must not treat an unauthenticated state change as successful.

Once Transferring is committed, the lobby must not automatically reopen.

---

10. Transfer Reconciliation

"Backend:ReconcileTransfer(lobbyId, startToken)"

Determines the authoritative status of a transfer.

Supported outcomes:

Outcome| Meaning
Completed| All required arrivals are authoritatively confirmed and transfer is finalized.
Launched| Teleport was initiated; full arrival is not confirmed.
Partial| Some roster members arrived; others remain unresolved or failed.
NotLaunched| Durable evidence proves no launch was initiated.
Pending| Transfer outcome remains uncertain.

The backend must persist transfer state durably.

The exact "(lobbyId, startToken)" pair is the idempotency key.

Required behavior

Completed

- Do not launch again.
- Proceed to authoritative lobby completion.

Launched

- Do not launch again.
- Continue reconciliation until completion or a documented recovery decision.

NotLaunched

- A launch attempt is permitted.
- Invoke the backend launch operation idempotently.

Partial

- Do not relaunch the entire roster.
- Preserve per-player arrival and failure state.
- Do not mark transfer complete.
- Follow the approved partial-roster recovery policy.

Pending

- Do not launch again.
- Preserve the Transferring state.
- Retry reconciliation according to bounded retry policy.

Exceptions and malformed results must be treated as Pending.

Only an authoritative NotLaunched result permits a new launch operation.

---

11. Transfer Launch

"Backend:LaunchTransfer(lobbyId, startToken, preparedMatch, snapshot)"

Requests transfer to the prepared reserved match.

The exact four-argument signature must be preserved.

Requirements:

- Backend validates the active start.
- Backend validates the prepared match.
- Backend uses the same idempotency key.
- Duplicate launch requests must not create conflicting transfers.
- ReservedServerId and all routing metadata remain server-side.
- Backend initiates TeleportService:TeleportAsync() with TeleportOptions.ReservedServerId.
- TeleportInitFailed is reconciled per player.
- The authoritative roster is used.
- TeleportData is correlation-only and is not authorization.
- The destination validates arrivals against durable records.
- The operation returns a documented result.

The coordinator must not interpret a successful request submission as proof that all players arrived.

A launch response that cannot establish the final outcome requires reconciliation.

---

12. Transfer Completion

The coordinator must not mark a transfer completed merely because:

- A teleport request was issued.
- A backend request returned without throwing.
- A player disconnected.
- A timeout expired.

The backend must provide authoritative completion confirmation based on destination-side validation and durable per-player arrival records. A Partial result is not completion.

Only after that confirmation may the coordinator invoke:

"LobbyService:CompleteTransfer(lobbyId, startToken)"

The coordinator's local "_completed" state must be set only after "CompleteTransfer" succeeds.

If LobbyService completion fails, the coordinator must preserve the ability to retry safely.

Duplicate completion requests must not produce duplicate side effects.

---

13. State Management

The coordinator may maintain operational state such as:

- Prepared match information.
- Pending starts.
- In-progress transfers.
- Completed transfers.
- Reconciliation status.

State must be associated with the exact lobby and start token.

The coordinator must not allow one start attempt to overwrite another.

Local state is not a substitute for durable backend records.

Backend reconciliation is authoritative after process or server restarts.

---

14. Error Handling

All backend callback results must be validated strictly.

Unknown return values must never be interpreted as success.

Unknown outcomes must remain pending.

The coordinator must distinguish:

- Definitive rejection.
- Temporary backend failure.
- Malformed backend response.
- Uncertain transfer outcome.
- Confirmed completion.

Internal error messages must not be exposed directly to clients.

WaitingRoomServer must translate internal reasons through a fixed client-visible allowlist.

---

15. Shutdown

"Destroy()"

Stops accepting new coordination work.

Requirements:

- Mark the coordinator as destroyed.
- Prevent new start and transfer operations.
- Preserve pending transfer state.
- Preserve completion and reconciliation information.
- Do not falsely mark pending transfers completed.
- Do not clear active guards while operations are still running in a way that permits duplicate launches.

Pending transfers must remain recoverable through backend reconciliation.

The server bootstrap coordinates shutdown with the adapter and shared LobbyService.

---

16. Testing Requirements

Test at minimum:

- Valid start acceptance.
- Invalid snapshot rejection.
- Canonical snapshot Id usage.
- Missing token rejection.
- Duplicate start rejection.
- Backend preparation success.
- Definitive preparation rejection.
- Backend exception handling.
- Malformed prepared-match rejection.
- Accepted reconciliation with prepared match.
- Accepted reconciliation without prepared match.
- Recovery after Accepted reconciliation.
- Pending start preservation.
- Definitive rejection cancellation eligibility.
- Initial transfer invocation.
- Concurrent BeginTransfer calls.
- Guard claimed before yielding.
- Guard cleared on every exit.
- Idempotent MarkTransferring.
- Completed transfer reconciliation.
- Launched transfer reconciliation.
- NotLaunched transfer launch permission.
- Pending transfer preservation.
- Unknown outcome handling.
- No duplicate launch.
- Backend completion followed by LobbyService completion.
- LobbyService completion failure and retry.
- Shutdown with pending transfers.
- Recovery after coordinator restart.

---

17. Implementation Status

- [x] API contract documented.
- [x] AcceptStart result tuple aligned with prepared-match handoff.
- [x] Prepared-match schema aligned with MatchBackend 1.1.
- [x] Partial-arrival reconciliation represented.
- [ ] Coordinator module authored.
- [ ] Backend interface finalized.
- [ ] Prepared-match schema finalized.
- [ ] Start reconciliation tested.
- [ ] Transfer reconciliation tested.
- [ ] Concurrency protection tested.
- [ ] Completion idempotency tested.
- [ ] WaitingRoomServer integration tested.
- [ ] Bootstrap lifecycle tested.
- [ ] Approved for use.

Important: This is a proposed API contract. It does not claim that MatchCoordinator or its backend already exists, works, or has passed Roblox Studio testing.

---

Ruined Season — Multiplayer Foundation

---

## Exact transfer reconciliation addendum — proposed 1.2

**Status:** Proposed; owner approval pending.

MatchCoordinator must explicitly handle Completed, NotLaunched, Launched, Partial, Pending/LaunchUnknown, FailedAll, RetryLimitReached and RecoveryRequired. Unknown/malformed statuses are Pending.

- Completed: finalize LobbyService only after durable backend confirmation; set local completion only after LobbyService confirms.
- NotLaunched: one guarded full launch is permitted only when durable evidence proves no launch began.
- Launched: continue reconciliation; no full-group relaunch.
- Partial: preserve verified arrivals; retry only exact definitive per-player failures under approved policy.
- Pending/LaunchUnknown: preserve uncertainty; no full-group relaunch and no retry based solely on aggregate Pending.
- FailedAll/RecoveryRequired/RetryLimitReached: use the approved recovery/abort path; do not allocate a new MatchId automatically.

RetryFailedPlayers must be invoked only when the backend snapshot includes eligible per-player definitive failure identities. MatchCoordinator must not infer those identities from local state.

The current source does not return Partial from ReconcileTransfer, despite the existing contract vocabulary. The exact proposal is in [[../Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]].


---

## Source reconciliation addendum — 2026-12-26

Current source runs bounded start and transfer watchers. On watcher exhaustion it logs and clears local watcher state; no durable escalation or startup recovery scan is implemented. RetryLimitReached is treated as resolved, potentially leaving LobbyService in Transferring without a terminal completion/abort. Coordinator Destroy clears local prepared/snapshot/watcher caches while preserving backend records. A replacement coordinator has no source-established pending-record enumeration/recovery path. A NotLaunched status without local prepared cache can stop the watcher rather than reconstructing the prepared match. Watcher cleanup uses operation keys but lacks per-watcher generation fencing.

Target contract must define durable recovery ownership, server-restart enumeration, terminal partial-transfer policy, and operator escalation. Do not claim bounded watchers provide durable recovery.


## Owner approval reconciliation — OD-001, OD-004–OD-007 — 27 December 2026

Owner-approved transfer policy: MatchCoordinator uses MatchBackend as its only public transfer persistence boundary; it never writes MatchRecordRepository directly. LaunchUnknown cannot trigger automatic duplicate group relaunch. The exact intended roster is preserved; missing arrival is not definitive failure; only a player with exact current PlayerTransferAttemptId and definitive retry-eligible failure may be retried; unresolved records survive for reconciliation. Coordinator restart/recovery and exact tuple/source conformance remain implementation-preparation gaps, not newly approved behavior.


## OD policy crosswalk — approved transfer coordinator rules — 27 December 2026

OD-001 and OD-004–OD-007 approve the transfer coordinator policy: MatchCoordinator uses MatchBackend as its only public transfer persistence boundary; it never writes MatchRecordRepository directly. LaunchUnknown cannot trigger automatic duplicate group relaunch. The exact intended roster is preserved; missing arrival is not definitive failure; only a player with exact current PlayerTransferAttemptId and definitive retry-eligible failure may be retried; unresolved records survive for reconciliation. Coordinator restart/recovery and exact tuple/source conformance remain implementation-preparation gaps, not newly approved behavior.


---

## OD-065 group-aware matchmaking integration boundary — 27 December 2026

MatchCoordinator remains the single-lobby transfer coordinator until a versioned composite transfer design is implemented. The new MatchmakingAllocator plans whole-group rosters, but it does not mutate LobbyService, reserve players, create durable records, or transfer players.

Multi-group match plans must not be passed to the current MatchBackend single-LobbyId / single-start-token record by inference. Before multi-party integration, define and migrate a versioned composite record that preserves each source lobby/group ID, source revision, complete roster, allocation attempt identity, and exact per-player transfer state while preserving the legacy store/key/schema and avoiding dual writers. MatchCoordinator consumes only a fully committed authoritative allocation snapshot through its public transfer facade. It does not own group membership or role assignment.

A 12-player group is transferred as one roster under the current configured 12-player technical ceiling. RoleService may select one of its members as Threat; this must not alter the committed group roster. Composite transfer integration, recovery, and MatchPlace admission remain incomplete.


## OD-065 composite transfer source update — 27 December 2026

MatchCoordinator now exposes `BeginCompositeTransfer(matchId, groupId, sourceJobId, lobbyId, startToken)` for a source-server queue/outbox worker. It validates the exact local StartToken, moves the source lobby from Locked to Transferring, delegates group teleport to MatchBackend, and runs a bounded reconciliation watcher. The source lobby is closed only after MatchBackend reports the entire composite roster Completed. LaunchUnknown/Partial/Dispatching remain unresolved; the coordinator does not blindly relaunch a group. The durable queue/outbox worker that calls this method is still missing.


## OD-065 composite coordinator source correction — 27 December 2026

`BeginCompositeTransfer` is now fenced to the current LobbyPlace and actual source JobId before mutating local lobby state. It reconciles an already-completed composite record before any dispatch attempt, moves only the matching locked lobby to Transferring, delegates exact group dispatch to MatchBackend, and runs a bounded watcher. The watcher closes the source lobby only after the complete M_ roster is Completed. Unknown/partial outcomes remain pending; no full-party relaunch occurs from the watcher.
