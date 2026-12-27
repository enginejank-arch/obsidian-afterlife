Ruined Season — LobbyService API Contract

Module: LobbyService.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: LobbyPolicy.lua

---

1. Purpose

"LobbyService" is the authoritative server-side manager for Waiting Room lobbies.

It owns:

- Lobby creation and destruction.
- Player membership.
- Host ownership.
- Lobby settings.
- Player readiness.
- Private invitations.
- Lobby revisions.
- Match-start authorization.
- Transfer lifecycle.
- Lobby snapshots and notifications.

It is the only module authorized to mutate lobby records.

"MatchCoordinator" must use the public LobbyService API rather than accessing internal tables.

---

2. Player Configuration

The service must follow the approved multiplayer configuration:

Setting| Value
Minimum players to start| 2 (one Survivor + one human Threat Controller)
Preferred match size| 10 (provisional)
Maximum players| 12 (provisional technical ceiling; final maximum TBD)
Threat players| 1
Survivors| At least 1; upper ratio TBD

A forming lobby may contain fewer than 2 players.

A match cannot start until at least 2 eligible connected players are present: one Survivor and one human-controlled Threat Controller.

---

3. Lobby Structure

Every lobby record must contain:

Field| Purpose
Id| Unique lobby identifier
HostUserId| Current host's UserId
Privacy| Public or Private
Capacity| Maximum lobby membership
State| Current lifecycle state
Revision| Monotonically increasing revision
Members| Authoritative member records
CreatedAt| Lobby creation timestamp
UpdatedAt| Last successful mutation timestamp

Each member record must contain:

- UserId.
- Player reference.
- JoinOrder.
- Ready.

The Player reference is server-side only.

Snapshots must not expose internal Player references or secret transfer tokens.

The canonical lobby identifier field is "Id", not "LobbyId".

---

4. Lifecycle States

The service recognizes four states:

Open

- Players may join when permitted.
- Authorized settings changes are allowed.
- Readiness may change.
- The host may initiate a match start.

Locked

- The roster is frozen for the current start attempt.
- Normal membership and settings mutations are rejected.
- The start attempt is being coordinated.

Transferring

- The match handoff has been committed.
- The lobby must not reopen automatically.
- Failed or uncertain transfers require reconciliation.
- A completed transfer must be finalized through the trusted completion API.

Closed

- The lobby is permanently closed.
- No new members or mutations are accepted.

Allowed lifecycle progression:

"Open → Locked → Transferring → Closed"

A definitively rejected start may return a matching Locked attempt to Open through authorized cancellation.

An uncertain transfer must never be treated as a definitive rejection.

---

5. Constructor

"LobbyService.new(dependencies)"

Required dependencies:

- "Players"
- "HttpService"

Optional dependencies:

- "Clock"
- "IdGenerator"
- "OnLobbyChanged"
- "InviteTtlSeconds"

The service must validate its dependencies during construction.

"Clock" must be consistent and non-yielding.

The same service instance must be shared by the server bootstrap, WaitingRoomServer adapter, and MatchCoordinator.

Multiple independent LobbyService instances must not manage the same Waiting Room.

---

6. Read API

"GetSnapshot(lobbyId)"

Returns:

- "snapshot, nil" when found.
- "nil, reason" when unavailable.

The snapshot must be a safe copy.

It must not expose:

- StartToken.
- Internal Player references.
- Internal mutation locks.
- Private implementation tables.

"GetPlayerLobbyId(player)"

Returns the player's current lobby identifier, or nil.

This is the public replacement for directly reading "PlayerToLobby".

Other modules must never access "PlayerToLobby" directly.

"GetPublicSnapshots()"

Returns:

- "true, snapshots, nil" on success.
- "false, nil, reason" on failure.

Only Open and Public lobbies may be included.

Snapshots must be safe copies sorted deterministically by lobby Id.

Private lobbies and secret tokens must never appear in public listings.

---

7. Lobby Creation and Membership

"CreateLobby(player, settings)"

Creates a lobby for a connected player.

Requirements:

- Player must be valid and connected.
- Player must not already belong to another lobby.
- Settings must pass LobbyPolicy validation.
- Creator becomes host.
- Creator is the first member.
- Initial state is Open.
- Initial revision is valid and documented.

Returns:

- "true, snapshot, nil" on success.
- "false, nil, reason" on failure.

"JoinLobby(player, lobbyId)"

Joins an eligible player to an Open Public lobby.

Reject:

- Invalid or disconnected players.
- Existing membership.
- Private lobbies.
- Full lobbies.
- Non-Open lobbies.

"JoinPrivateLobby(player, lobbyId)"

Joins an eligible player to an Open Private lobby only when valid authorization exists.

Private invitations must be checked server-side.

Both join methods must update membership, readiness, revision, and notifications consistently.

"LeaveLobby(player)"

Removes the player from their current lobby.

Host succession must be deterministic:

1. Select the eligible remaining member with the earliest JoinOrder.
2. Use UserId as the deterministic tie-breaker.

If the lobby becomes empty while Open, it is closed.

If the lobby becomes empty while Transferring, it must remain Transferring with "HostUserId = nil" until trusted transfer completion.

"PlayerRemoving(player)"

Performs the same authoritative cleanup when Roblox reports a player leaving.

The operation must be safe to retry.

It must not depend on the WaitingRoomServer directly accessing internal membership tables.

---

8. Settings and Readiness

"UpdateLobbySettings(player, settings)"

Updates the settings of the player's current lobby.

Requirements:

- Caller must be connected.
- Caller must be a current member.
- Caller must be host.
- Lobby must be Open.
- Settings must pass LobbyPolicy validation.
- New capacity cannot be lower than current membership.
- Privacy must be Public or Private.

"SetReady(player, ready)"

Updates the caller's readiness.

Requirements:

- Caller must be connected and a member.
- Lobby must be Open.
- Ready must be a boolean.

A successful change increments the revision and publishes an updated snapshot.

---

9. Private Invitations

"GrantPrivateInvite(player, targetPlayer)"

Allows an authorized host to invite a connected target player to a Private lobby.

Requirements:

- Caller must be the current host.
- Lobby must be Private and Open.
- Target must be connected.
- Target must not already belong to a lobby.
- Invitation must expire.
- Invitation must be associated with the correct lobby and target.

Invitations must not be transferable to another UserId.

The service must validate invitations when the target joins.

Invitation expiration

Expired invitations must be rejected and cleaned up safely.

Invitation expiration must not modify unrelated lobbies.

---

10. Match Start

"StartLobby(player)"

Begins an authorized match-start attempt.

Requirements:

- Caller is connected.
- Caller is the current host.
- Lobby is Open.
- At least 2 eligible connected players are present, forming one Survivor + one human-controlled Threat Controller.
- Player count does not exceed configured capacity or the current provisional technical ceiling of 12; the final maximum remains TBD.
- All required readiness conditions are satisfied.
- The roster is validated and frozen.
- A new revision is committed.
- A unique secret StartToken is generated.

Returns:

- "true, snapshot, startToken, nil" on success.
- "false, nil, nil, reason" on failure.

The StartToken is a trusted server-to-server credential.

It must never appear in client snapshots, RemoteEvent responses, public listings, or client logs.

Repeated or concurrent start requests must not create multiple active start attempts.

---

11. Start Cancellation

"CancelStart(player, expectedRevision)"

Cancels a start attempt only when all conditions match:

- Caller is connected.
- Caller is the current host.
- Lobby is Locked.
- ExpectedRevision matches the current Locked revision.
- The attempt has not entered Transferring.

A stale cancellation must be rejected.

This protects a later start attempt from delayed cancellation requests belonging to an earlier attempt.

Cancellation must never reopen a Transferring lobby.

---

12. Transfer Lifecycle

These methods are trusted server-only APIs.

They must not be exposed directly to clients through RemoteEvents.

"MarkTransferring(lobbyId, startToken)"

Authenticates the active start attempt using the exact lobby identifier and secret token.

Requirements:

- Lobby exists.
- StartToken matches.
- Current attempt is valid.

If the lobby is Locked, it may transition to Transferring.

If it is already Transferring with the same valid token, the operation must succeed idempotently.

A different token must be rejected.

"CompleteTransfer(lobbyId, startToken)"

Finalizes a transfer after authoritative backend confirmation.

Requirements:

- Lobby exists.
- Token matches the active transfer.
- Backend confirms completion.
- Completion cannot be duplicated.

The service must not independently assume that a teleport succeeded.

Completion must be idempotent for the same transfer.

The completion record must prevent duplicate processing within the service's supported lifetime.

The coordinator/backend must provide the durable reconciliation mechanism required to recover from server restarts.

---

13. Revisions and Mutation Safety

Every successful lobby mutation must increment Revision.

Rejected operations must not partially mutate lobby state.

Mutations must be atomic from the perspective of other server operations.

Concurrent operations must not produce:

- Duplicate membership.
- Multiple hosts.
- Invalid capacity.
- Duplicate starts.
- Stale cancellations.
- Conflicting transfer states.

Internal mutation guards must be cleared on every exit path, including errors.

All validation required for a mutation must happen before committing its state changes.

---

14. Notifications

"LobbyChanged"

The service exposes a server-side BindableEvent named "LobbyChanged".

Event arguments:

"changeType, lobbyId, snapshot"

An optional "OnLobbyChanged" dependency may also receive notifications.

Notification callbacks must:

- Receive copied snapshots.
- Never mutate lobby records.
- Never yield while holding mutation locks.
- Only enqueue work for serialized delivery.

Notification delivery must not become part of the authoritative mutation transaction.

A final Closed snapshot may be published internally even when there is no remaining client to receive it.

---

15. Error Handling

All public methods must use consistent return shapes.

Mutation methods:

"success, snapshot, reason"

Read methods must follow their individually documented return contracts.

Errors must be predictable and safe.

Do not expose:

- Stack traces.
- Secret tokens.
- Internal table contents.
- Backend credentials.
- Arbitrary exception messages to clients.

The WaitingRoomServer adapter must map internal reasons to a fixed client-visible allowlist.

---

16. Destruction

"Destroy(shutdownAuthorized)"

Shuts down the service.

Requirements:

- Reject new mutations.
- Prevent new invitations and starts.
- Disconnect internal event connections.
- Destroy owned BindableEvents.
- Clear resources safely.

Shutdown must not falsely mark an uncertain transfer as completed.

Pending transfer state must be handled by the coordinator/backend reconciliation process.

The bootstrap owns the shared service lifecycle and must explicitly shut down the service.

---

17. Dependencies and Ownership Boundaries

"LobbyService" owns lobby state.

It does not:

- Reserve match servers.
- Teleport players.
- Assign threat roles.
- Load maps.
- Determine match outcomes.
- Award match rewards.
- Trust client-reported transfer success.

"MatchCoordinator" owns start reconciliation and transfer coordination.

"WaitingRoomServer" owns RemoteEvent integration, client-facing responses, rate limits, and notification delivery.

The server bootstrap constructs and shares the service instance.

---

18. Testing Requirements

Test at minimum:

- Public lobby creation.
- Private lobby creation.
- Invalid settings rejection.
- Duplicate membership rejection.
- Public join.
- Unauthorized private join.
- Authorized private join.
- Full lobby rejection.
- Host settings validation.
- Capacity below current membership rejection.
- Readiness validation.
- Deterministic host succession.
- Empty Open lobby closure.
- Empty Transferring lobby preservation.
- Minimum 2-player (1 Survivor + 1 human Threat Controller) start floor.
- Maximum 12-player enforcement.
- Concurrent start rejection.
- Secret token isolation.
- Stale cancellation rejection.
- Valid cancellation.
- Cancellation rejection after Transferring.
- Correct token authentication.
- Idempotent MarkTransferring.
- Idempotent completion.
- Mutation guard cleanup after errors.
- Notification callback isolation.
- PlayerRemoving retry safety.
- Shutdown with pending transfers.

---

19. Implementation Status

- [x] API contract documented.
- [ ] Lua module authored.
- [ ] Constructor and dependency validation tested.
- [ ] Membership operations tested.
- [ ] Host succession tested.
- [ ] Start and cancellation tested.
- [ ] Transfer lifecycle tested.
- [ ] Notification behavior tested.
- [ ] Integration tested with MatchCoordinator.
- [ ] Integration tested with WaitingRoomServer.
- [ ] Approved for use.

Important: This document defines the intended API. It does not claim that LobbyService.lua already exists or that any implementation has passed Roblox Studio testing.

---

Ruined Season — Multiplayer Foundation

---

## Source constructor/readiness/map-selection reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current LobbyService constructor accepts ReadinessPolicy and validates it as nil or "AllReady". StartLobby requires:
- invoking player is current host;
- MapId is already selected;
- LobbyPolicy.CanStart(lobby, injected ReadinessPolicy) succeeds;
- all roster Player instances are connected;
- at least two eligible players are ready, including one Survivor and one human-controlled Threat Controller.

The source returns StartToken to the server-side caller only. WaitingRoomServer must never return it to the client.

The current ReadinessPolicy is marked Provisional in MultiplayerConfig. It is not owner-approved. A no-vote result leaves MapId nil and StartLobby returns MapSelectionRequired; no default map is selected automatically.


---

## Source reconciliation addendum — 2026-12-26

Current source implements in-memory lobby membership, host succession, invitations, readiness, map selection, StartToken locking, transfer marking and backend-confirmed completion. The contract must explicitly distinguish process-local CompleteTransfer idempotency from durable MatchBackend state. Most lobby mutations do not accept expected LobbyRevision; only CancelStart uses an exact expected revision. Invitations are keyed by target UserId, so a new invite replaces the prior invite; expiry cleanup is lazy. StartToken has no local expiry. PlayerRemoving during Transferring removes local membership while the durable frozen roster remains unchanged. Destroy is shutdown-only and does not reconstruct lobbies after process restart.

Target contract follow-up: define optimistic concurrency for settings/readiness/map mutations, single-pending-invite semantics, stale token recovery, and local lobby loss after server restart. Do not claim lobby persistence exists.


---

## OD-064 minimum match-start requirement — 2026-12-27

The earlier 8–12 values are historical source/contract behavior and are not approved V1 bounds. MultiplayerConfig and LobbyPolicy now implement the approved two-player floor, which LobbyService consumes. The 10-player preferred size and 12-player ceiling remain provisional, not owner-approved.

OD-064 requires every V1 map to support a match beginning with one Survivor and one human-controlled controller. Before runtime compliance can be claimed:
- LobbyPolicy capacity/readiness and LobbyService start admission must accept the minimum 1+1 configuration.
- MultiplayerConfig validation and any lobby UI/remote snapshots must express the revised population floor.
- Match admission/transfer roster validation, RoleService assignment and MatchRuntime startup must accept one participant in each role without waiting for additional players.
- Larger maximum population/role ratios remain unresolved under OD-060 and must not be guessed from legacy 8–12 constants.

This contract addendum records the requirement and source delta; no LobbyPolicy/LobbyService source changes or tests were performed.


## OD-060 owner requirement amendment — 27 December 2026

Every V1 map must support an initial match composition of exactly one Survivor and one human-controlled map Threat Controller (two players). Matchmaking/lobby composition must be designed to scale up to larger player populations. The maximum population, Survivor-to-controller ratio, additional human-controller policy and exact scaling rules are not yet specified; do not infer them from legacy 8–12 constants. No AI takeover or simultaneous multi-threat requirement is implied. The source admission floor is now aligned; full contract conformance and runtime/Studio verification remain unverified.


---

## OD-069 public lobby and queue ownership amendment — proposed contract revision

The public Waiting Room is a social instance, not a global matchmaking queue. LobbyService owns only the current server's lobby membership and lifecycle.

### Existing source limitation

The current LobbyService implementation is process-local:
- GetPublicSnapshots lists only Open/Public lobbies held by this service instance.
- JoinLobby joins a lobby in the same Waiting Room server.
- GrantPrivateInvite / JoinPrivateLobby are private-lobby invitation operations.
- No cross-server friend presence lookup or public friend invitation route is implemented.

### Required public friend operations

Cross-server friend join and public lobby invitations require a LobbyPresenceDirectory or equivalent server-authoritative routing service. It must resolve a friend's current public lobby instance, verify friend/invite authorization, revalidate lobby state/capacity at destination and prevent duplicate membership. Public invitations must not be implemented by weakening private invitation checks. Joining a lobby does not silently create a Party.

### Queue ownership

LobbyService must not own or proxy the global matchmaking queue. QueueSolo, QueueParty, GetQueueStatus and CancelQueue are owned by PartyMatchmakingService and use durable cross-server ticket state. LobbyService may notify the adapter of local membership changes but may not decide match candidates or create match rosters.

### Public StartLobby migration

The current StartLobby/host-start route freezes and transfers the current lobby roster through MatchCoordinator using LobbyId/StartToken. This route is not the public matchmaking flow under OD-069. Public match rosters must be built from explicitly queued solo and party units, never from the entire lobby membership snapshot. Do not transfer a 13–24 player social lobby as one match.

The legacy LobbyId/StartToken transfer record and its existing storage schema remain preserved for compatibility during migration. Do not reuse that aggregate as the durable global queue or new placement repository, and do not create dual writers. A separate placement/MatchId aggregate and admission contract are required before the new queue path can launch matches.

The old host-start action must be removed from or disabled in the public client flow when QueueSolo/QueueParty is integrated. This contract amendment does not claim that the source migration has occurred.
