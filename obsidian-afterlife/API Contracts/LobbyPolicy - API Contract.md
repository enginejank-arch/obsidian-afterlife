AFTERLIFE — LobbyPolicy API Contract

Module: LobbyPolicy.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed contract — implementation pending

---

1. Purpose

"LobbyPolicy" is a shared server-side rules module.

It defines valid lobby settings, player limits, privacy settings, lobby lifecycle states, and structural validation.

It does not create lobbies, teleport players, assign threat roles, or manage matchmaking.

---

2. Player Configuration

Setting| Value
Minimum players required to start| 8
Preferred match size| 10
Maximum lobby capacity| 12
Threat players per match| 1
Survivor players per match| 7–11

Important distinctions:

- A lobby may contain fewer than 8 players while forming.
- A lobby cannot start a match with fewer than 8 players.
- A lobby cannot exceed its configured capacity.
- Capacity must never exceed 12.
- Exactly one threat is assigned after the roster is locked.

---

3. Constants

The module must expose:

- "MIN_PLAYERS = 8"
- "PREFERRED_PLAYERS = 10"
- "MAX_PLAYERS = 12"
- "MIN_CAPACITY = 8"
- "MAX_CAPACITY = 12"

These values must be centralized rather than duplicated across modules.

---

4. Valid Lobby Settings

Only these settings are accepted:

Field| Type| Rules
Capacity| Number| Integer from 8 through 12
Privacy| String| "Public" or "Private"

Validation must reject:

- Missing required fields.
- Unknown fields.
- Invalid data types.
- Fractional capacities.
- Capacities below 8 or above 12.
- Unsupported privacy values.
- Malformed settings tables.

The settings validator must not silently accept extra configuration fields.

---

5. Lobby Lifecycle States

The initial lobby service uses these states:

State| Meaning
Open| Players may join and lobby settings may change when authorized.
Locked| The roster and start attempt are being finalized.
Transferring| The match transfer has been committed and is being completed or reconciled.
Closed| The lobby is permanently closed.

State transitions must be controlled by "LobbyService".

A Transferring lobby must never automatically return to Open because of a timeout or uncertain teleport result.

---

6. Required Functions

"ValidateSettings(settings)"

Validates the complete settings table.

Returns:

- "true" when valid.
- "false, reason" when invalid.

"ValidateCapacity(capacity)"

Checks that capacity is an integer between 8 and 12.

Returns:

- "true" when valid.
- "false, reason" when invalid.

"ValidatePrivacy(privacy)"

Checks that privacy is exactly "Public" or "Private".

Returns:

- "true" when valid.
- "false, reason" when invalid.

"ValidateLobby(lobby)"

Validates the structural integrity of a lobby record.

Checks:

- Lobby identifier.
- Capacity.
- Privacy.
- Lifecycle state.
- Member structure.
- Host membership.
- Player count.
- Revision.
- Readiness data.

An empty lobby is valid only when it is Transferring and its HostUserId is nil.

Returns:

- "true" when valid.
- "false, reason" when invalid.

"CanStart(lobby)"

Checks whether a lobby satisfies the conditions for starting a match.

Checks:

- Lobby exists.
- Lobby state is Open.
- Player count is at least 8.
- Player count does not exceed capacity.
- Player count does not exceed 12.
- Host is a current member.
- Every member is eligible and connected.
- Required readiness conditions are satisfied.

Returns:

- "true" when eligible.
- "false, reason" otherwise.

The service must still independently validate all player and lobby conditions before committing a start.

---

7. Security Requirements

- This module must not trust client-provided lobby data.
- Validation must be deterministic.
- Invalid structures must fail safely.
- LobbyPolicy must not yield during validation.
- LobbyPolicy must not mutate lobby records.
- LobbyPolicy must not access DataStoreService or TeleportService.
- All authoritative lobby mutations belong to LobbyService.

---

8. Dependencies

"LobbyPolicy.lua" must not depend on:

- LobbyService.
- MatchCoordinator.
- WaitingRoomServer.
- Client scripts.
- RemoteEvents.

It should remain a small, independently testable rules module.

---

9. Testing Requirements

Before approval, test:

- Capacity 8: accepted.
- Capacity 10: accepted.
- Capacity 12: accepted.
- Capacity 7: rejected.
- Capacity 13: rejected.
- Fractional capacity: rejected.
- Public privacy: accepted.
- Private privacy: accepted.
- Unsupported privacy: rejected.
- Unknown settings field: rejected.
- Open lobby with 7 players: cannot start.
- Open lobby with 8 players: may start if all other conditions pass.
- Lobby exceeding capacity: rejected.
- Invalid host membership: rejected.
- Empty Open lobby: rejected.
- Empty Transferring lobby with no host: structurally valid.

---

10. Implementation Status

- [x] API contract documented.
- [ ] Lua module authored.
- [ ] Syntax checked.
- [ ] Unit tests completed.
- [ ] Integration tested with LobbyService.
- [ ] Approved for use.

Important: This is an API contract, not executable Lua source code. Implementation and testing are separate milestones.

---

AFTERLIFE — Multiplayer Foundation

---

## Source signature and readiness policy reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current source signature is LobbyPolicy.CanStart(lobby, readinessPolicy), not CanStart(lobby). The readinessPolicy argument is required and currently accepts only "AllReady"; nil/unknown policy returns ReadinessPolicyRequired. All members must be ready and connected, the roster must meet the minimum and not exceed capacity, and the host must be valid.

MultiplayerConfig currently marks ReadinessPolicyStatus="Provisional". The implementation passes ReadinessPolicy from config, but this is not owner approval. The contract must preserve the provisional status until the owner explicitly approves AllReady or an alternative.
