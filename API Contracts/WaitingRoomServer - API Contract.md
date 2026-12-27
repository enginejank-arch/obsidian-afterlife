Ruined Season — WaitingRoomServer API Contract

Module: WaitingRoomServer.lua
System: Multiplayer Foundation
Version: 1.1
Status: Proposed contract — reconciled with MatchCoordinator 1.1; implementation pending
Depends on: Players, ReplicatedStorage, LobbyService.lua, MatchCoordinator.lua, LobbyPolicy.lua, MapVoteService.lua, PlayerProfileSessionService.lua

---

1. Purpose

"WaitingRoomServer" is the server-side adapter between Roblox clients and the authoritative lobby system.

It manages:

- Client RemoteEvents and RemoteFunctions.
- Lobby creation and membership requests.
- Lobby settings and readiness requests.
- Private lobby invitations.
- Start and cancellation requests.
- Client-facing lobby snapshots.
- Rate limiting and request validation.
- Lobby notifications.
- Player removal cleanup.
- Initial match transfer invocation.

It must never trust client-provided lobby state, membership, host identity, readiness, or match-start authorization.

---

2. Ownership Boundaries

WaitingRoomServer owns:

- Client communication.
- Remote creation and registration.
- Remote request validation.
- Rate limiting.
- Client-visible response formatting.
- Notification delivery.
- Adapter-level request handling.
- Initial transfer invocation after accepted starts.

LobbyService owns:

- Lobby records.
- Membership.
- Host ownership.
- Lobby settings.
- Readiness.
- Invitations.
- Revisions.
- Start authorization.
- Transfer lifecycle.

MatchCoordinator owns:

- Match preparation coordination.
- Start reconciliation.
- Transfer orchestration.
- Transfer reconciliation.
- Completion coordination.

Bootstrap owns:

- Construction of shared service instances.
- Dependency injection.
- Initialization order.
- Shutdown order.
- Explicit destruction of shared services.

WaitingRoomServer does not own or destroy the shared LobbyService or MatchCoordinator.

---

3. Constructor

"WaitingRoomServer.new(dependencies)"

Required dependencies:

- "Players"
- "ReplicatedStorage"
- "LobbyService"
- "MatchCoordinator"

Optional dependencies:

- "Clock"
- "Config"
- Logging callback.

Requirements:

- Validate dependencies before initialization.
- Require the shared LobbyService instance.
- Require the shared MatchCoordinator instance.
- Reject missing or invalid dependencies.
- Validate the clock if supplied.
- Do not construct duplicate service instances.
- Do not use "_G" for dependency sharing.

The constructor must not silently create a second lobby system.

---

4. Remote Communication

The adapter owns the client-facing remote interface.

All remote names and payload schemas must be documented before implementation.

Remote requests must:

- Validate argument types.
- Validate argument counts.
- Validate string lengths.
- Reject unexpected fields.
- Validate Player instances.
- Enforce rate limits.
- Use server-derived player identity.
- Avoid exposing internal service objects.

Clients must never receive:

- StartToken.
- ReservedServerId or any reserved-server routing metadata.
- Internal backend records.
- Server-only Player references.
- Private operational state.

Only sanitized lobby snapshots may be sent to clients.

---

5. Required Client Operations

The adapter must support the following operations.

CreateLobby

Calls:

"LobbyService:CreateLobby(player, settings)"

The server derives "player" from the Roblox remote caller.

The client may request only supported settings.

JoinLobby

Calls:

"LobbyService:JoinLobby(player, lobbyId)"

The server validates the requested lobby identifier.

JoinPrivateLobby

Calls:

"LobbyService:JoinPrivateLobby(player, lobbyId)"

The service verifies a valid invitation.

The client cannot manufacture or grant its own invitation.

LeaveLobby

Calls:

"LobbyService:LeaveLobby(player)"

The service remains authoritative for membership removal and host reassignment.

UpdateLobbySettings

Calls:

"LobbyService:UpdateLobbySettings(player, settings)"

Only the host may update supported settings.

The adapter must not implement its own host authorization.

SetReady

Calls:

"LobbyService:SetReady(player, ready)"

The value must be a boolean.

The service validates membership and lobby state.

GrantPrivateInvite

Calls:

"LobbyService:GrantPrivateInvite(player, targetPlayer)"

Only an authorized private-lobby host may issue an invitation.

The adapter must validate the target Player instance.

StartLobby

Calls:

"LobbyService:StartLobby(player)"

The adapter must validate the service result tuple strictly.

On successful start authorization:

1. Receive the authoritative snapshot and secret start token.
2. Keep the token server-side.
3. Call "MatchCoordinator:AcceptStart(player, snapshot, startToken)".
4. Require the strict result tuple:
   - "Accepted", preparedMatch, nil
   - "Rejected", nil, reason
   - "Pending", nil, reason
5. On Accepted only, immediately call "MatchCoordinator:BeginTransfer(snapshot.Id, startToken, preparedMatch, snapshot)".
6. Never call BeginTransfer without the validated preparedMatch.
7. Do not defer the initial transfer attempt to an untracked asynchronous task.
8. Return only sanitized, client-safe information.

If the coordinator reports a definitive rejection, use revision-protected cancellation only when safe.

If the coordinator reports an uncertain outcome, preserve the start for reconciliation.

Never cancel a potentially transferring lobby merely because an operation timed out.

CancelStart

Calls:

"LobbyService:CancelStart(player, expectedRevision)"

Requirements:

- Validate expectedRevision as a non-secret revision value.
- Never accept a StartToken from the client.
- Reject stale revisions.
- Never cancel an already Transferring lobby.
- Do not clear coordinator state if cancellation fails.
- Preserve uncertain transfer records.

---

6. MatchCoordinator Integration

The adapter must use the shared coordinator instance.

The initial start flow must have one owner.

After successful "AcceptStart", the adapter immediately invokes:

"BeginTransfer(lobbyId, startToken, preparedMatch, snapshot)"

The coordinator must own transfer reconciliation and backend launch idempotency.

The adapter must not independently launch transfers or create reserved servers.

It must not retry uncertain backend operations without coordinator authorization.

It must not create a second MatchCoordinator.

---

7. Player Removal

"PlayerRemoving(player)"

When a player leaves:

1. Request authoritative cleanup through LobbyService.
2. Do not access LobbyService internal tables.
3. Do not read "LobbyService.PlayerToLobby".
4. Use public APIs only.
5. Keep cleanup idempotent.
6. Retry transient cleanup failures using bounded retries.
7. Avoid infinite loops.
8. Avoid blocking unrelated player removal callbacks.

If necessary, use:

"LobbyService:GetPlayerLobbyId(player)"

or an idempotent "LobbyService:PlayerRemoving(player)" call.

The adapter must never modify the service's private membership records directly.

---

8. Lobby Notifications

The adapter must listen to the service's documented lobby-change notification mechanism.

Requirements:

- Accept copied snapshots only.
- Do not mutate service-owned records.
- Serialize notification delivery.
- Avoid yielding inside service notification callbacks.
- Queue notification work separately.
- Sanitize snapshots before client delivery.
- Avoid exposing StartToken or backend credentials.
- Handle departed players safely.

A notification callback must not block a lobby mutation.

---

9. Public Lobby Listings

The adapter may expose public lobby listings using:

"LobbyService:GetPublicSnapshots()"

Requirements:

- Only Open/Public lobbies are visible.
- Never expose private lobby membership information to unauthorized clients.
- Validate service return tuples.
- Sanitize every snapshot.
- Do not expose server-only fields.

The service remains responsible for filtering and ordering public snapshots.

---

10. Client-Visible Error Allowlist

Internal service and backend error strings must never be passed directly to clients.

The adapter must translate known errors into a fixed allowlist.

Suggested client-visible reasons:

- "InvalidRequest"
- "NotInLobby"
- "LobbyNotFound"
- "LobbyFull"
- "NotHost"
- "LobbyNotOpen"
- "InvalidSettings"
- "InvalidCapacity"
- "InvalidPrivacy"
- "NotReady"
- "NotEnoughPlayers"
- "StartRejected"
- "StartPending"
- "TransferPending"
- "StaleRevision"
- "InvitationRequired"
- "RateLimited"
- "InternalError"

Unknown internal reasons map to:

"InternalError"

The allowlist must be finalized before implementation approval. No tests are authorized during the current design-only phase.

---

11. Rate Limiting and Security

Every client-requested operation must have appropriate rate limits.

Requirements:

- Per-player request limits.
- Stricter limits for expensive operations.
- Validation before service invocation.
- No client-controlled user identity.
- No client-controlled host identity.
- No client-controlled start authorization.
- No client-controlled transfer credentials.
- No arbitrary RemoteEvent payload forwarding.
- No trust in client UI state.
- Server-authoritative lobby state.

Rate-limit rejection must not mutate lobby state.

---

12. Initialization and Shutdown

"Start()"

Registers remotes, listeners, and service notification subscriptions.

Requirements:

- Safe against duplicate initialization.
- Validate required remotes.
- Avoid duplicate event connections.
- Fail clearly on invalid dependencies.

"Destroy()"

Stops accepting new requests and disconnects owned connections.

Requirements:

- Disconnect Roblox event listeners.
- Stop notification delivery.
- Stop adapter-owned queued work safely.
- Preserve pending transfer state.
- Do not destroy the shared LobbyService.
- Do not destroy the shared MatchCoordinator.
- Do not falsely mark transfers completed.

Bootstrap is responsible for destroying shared services in the correct order.

---

13. Required Testing

Test at minimum:

- Constructor dependency validation.
- Duplicate initialization rejection.
- Remote registration.
- Invalid payload rejection.
- Invalid Player rejection.
- Rate limiting.
- Create lobby request.
- Join lobby request.
- Private invitation validation.
- Leave lobby request.
- Settings authorization.
- Readiness validation.
- Start request success.
- Start request rejection.
- Pending start preservation.
- Immediate initial transfer invocation.
- No duplicate initial transfer.
- Revision-protected cancellation.
- Stale cancellation rejection.
- No cancellation during transfer.
- Client snapshot sanitization.
- No StartToken leakage.
- No access credential leakage.
- Public lobby filtering.
- PlayerRemoving cleanup.
- Bounded cleanup retries.
- No direct PlayerToLobby access.
- Notification serialization.
- Unknown error mapping.
- Shutdown with pending transfers.
- Shared service lifecycle preservation.

---

14. Implementation Status

- [x] API contract documented.
- [x] AcceptStart result tuple and preparedMatch handoff aligned with MatchCoordinator 1.1.
- [ ] Remote names finalized.
- [ ] Remote payload schemas finalized.
- [ ] Error allowlist finalized.
- [ ] WaitingRoomServer module authored.
- [ ] MatchCoordinator integration implemented.
- [ ] Player removal cleanup tested.
- [ ] Notification delivery tested.
- [ ] Rate limits tested.
- [ ] Client security tested.
- [ ] Bootstrap integration tested.
- [ ] Approved for use.

Important: This document defines the intended API and responsibilities. It does not claim that WaitingRoomServer.lua has been implemented or tested.

---

Ruined Season — Multiplayer Foundation

---

## MapVoteService/ProfileSession source dependency reconciliation — proposed revision 1.2

**Status:** Proposed; owner approval pending.

Current WaitingRoomServer.new requires MapVoteService and ProfileSessionService in addition to Players, ReplicatedStorage, LobbyService and MatchCoordinator. The contract dependency list must include both.

Current request actions include StartMapVote, CastMapVote and GetMapVote. StartMapVote checks HostUserId in the adapter; CastMapVote/GetMapVote require current lobby membership. MapVoteService remains server-owned and returns safe vote snapshots only.

MapVoteService is a separate service and must have its own API contract. WaitingRoomServer delayed vote finalization must carry VoteId/VoteRevision to prevent stale timer finalizing a later vote. See [[MapVoteService - API Contract]] and [[../Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]].


## Dependency header reconciliation — proposed revision 1.3

The dependency header now includes MapVoteService and PlayerProfileSessionService, matching the current constructor/source reconciliation. The adapter remains a proposed API contract; this does not certify the full lobby or match experience as production-ready.


---

## OD-069 public lobby social routing and unified queue amendment — proposed contract revision 1.2

The public lobby is a social Waiting Room. It is not a match roster and not the global queue.

### Additional client operations

- JoinFriendLobby(friendUserId) — resolves the friend's current public lobby through a server-authoritative cross-server presence directory, verifies friend eligibility, and revalidates target lobby state/capacity before joining.
- InviteFriendToPublicLobby(targetUserId) — issues a public lobby invitation through the authorized presence/invitation path. This is distinct from GrantPrivateInvite.
- QueueSolo(roleIntent) — creates one solo queue ticket with role intent Survivor or ThreatController.
- QueueParty(partyId, expectedPartyRevision) — queues the complete 2- or 3-member party as Survivors; never accepts a client-supplied roster.
- GetQueueStatus(ticketId) — returns only the caller-authorized ticket/group status.
- CancelQueue(ticketId, expectedRevision) — idempotently cancels before placement commitment.

Party create/invite/join/leave operations delegate to PartyService. Lobby joining does not automatically create party membership.

### Ownership and security

- Cross-server friend presence and public invite routing belong to LobbyPresenceDirectory or an equivalent server-authoritative service, not process-local LobbyService tables.
- The adapter derives caller UserId from the remote Player and validates friend relationship, target lobby privacy/state/capacity and ticket ownership server-side.
- Queue operations delegate to PartyMatchmakingService. The adapter never selects candidates, creates rosters, assigns Threat or teleports.
- A lobby of 13–24 players is not transferred or automatically split. Each solo or complete party explicitly queues.
- Private lobby invitations remain subject to existing private invitation authorization and are not weakened by public invite support.

### Public StartLobby deprecation

The current StartLobby remote starts a host-authorized transfer using the entire lobby snapshot. That operation must not remain the public matchmaking action after OD-069 integration. Replace the public client entry with QueueSolo/QueueParty and a queue-status/cancel surface. MatchCoordinator/MatchBackend require a separate placement-driven contract before a ticket-assembled roster can be launched. Preserve the legacy LobbyId/StartToken store/key/schema until a separately approved migration; never use it as the global queue store.

### Implementation status

The current WaitingRoomServer source has no JoinFriendLobby, InviteFriendToPublicLobby, QueueSolo, QueueParty, GetQueueStatus or CancelQueue actions. Current public listing/join is same-server only; current invite path is private-lobby only. This amendment is a target contract, not evidence of runtime implementation.
