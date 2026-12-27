Ruined Season — LobbyPolicy API Contract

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
Minimum players required to start| 2 (one Survivor + one human controller)
Preferred match size| TBD
Maximum lobby capacity| TBD — scale-up required; no numeric cap approved
Minimum Survivors| 1
Minimum Threat Controllers| 1; larger-roster count TBD

Important distinctions:

- A lobby may contain fewer than 2 players while forming.
- A lobby cannot start until at least one Survivor and one human-controlled Threat Controller can be assigned.
- Matchmaking/lobby composition must scale to larger populations.
- The maximum population, role ratio and additional-controller policy remain unspecified; do not inherit the legacy 8–12/one-threat source values.

---

3. Constants

The module must expose:

- "MIN_PLAYERS = 2"
- "PREFERRED_PLAYERS = TBD"
- "MAX_PLAYERS = TBD"
- "MIN_CAPACITY = 2"
- "MAX_CAPACITY = approved configured maximum only"

These values must be centralized rather than duplicated across modules.

---

4. Valid Lobby Settings

Only these settings are accepted:

Field| Type| Rules
Capacity| Number| Integer at least 2 and no greater than a separately approved/configured maximum
Privacy| String| "Public" or "Private"

Validation must reject:

- Missing required fields.
- Unknown fields.
- Invalid data types.
- Fractional capacities.
- Capacities below 2.
- Capacities above a separately approved/configured maximum; no numeric maximum is currently approved.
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

"CanStart(lobby, readinessPolicy)"

Checks whether a lobby satisfies the conditions for starting a match.

Checks:

- Lobby exists.
- Lobby state is Open.
- At least two eligible players are present and the approved 1+1 role minimum can be satisfied.
- Player count does not exceed the configured capacity.
- Larger-roster role distribution follows separately approved policy; do not hardcode a fixed one-threat ratio.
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

- Capacity 2: accepted.
- Capacity 1: rejected.
- Capacity above a configured approved maximum: rejected; no numeric maximum is currently approved.
- Fractional capacity: rejected.
- Public privacy: accepted.
- Private privacy: accepted.
- Unsupported privacy: rejected.
- Unknown settings field: rejected.
- Open lobby with one Survivor + one human controller: may start if all other approved conditions pass.
- Open lobby with one player: cannot start.
- Larger roster: accepted only under configured/approved population and role policy.
- Lobby exceeding capacity: rejected.
- Invalid host membership: rejected.
- Empty Open lobby: rejected.
- Empty Transferring lobby with no host: structurally valid.

---

10. Implementation Status

- [x] API contract documented.
- [x] Current Lua module exists and was statically inspected.
- [ ] Source updated to the approved 1+1 floor and scale-up policy.
- [ ] Syntax checked.
- [ ] Unit tests completed.
- [ ] Integration tested with LobbyService.
- [ ] Approved for use.

Important: This is an API contract, not executable Lua source code. Implementation and testing are separate milestones.

---

Ruined Season — Multiplayer Foundation

---

## Source signature and readiness policy reconciliation — proposed revision 1.1

**Status:** OD-060/064 population policy approved; readiness policy remains provisional; source implementation is not compliant.

Current source signature is LobbyPolicy.CanStart(lobby, readinessPolicy), not CanStart(lobby). The readinessPolicy argument is required and currently accepts only "AllReady"; nil/unknown policy returns ReadinessPolicyRequired. Current source AllReady behavior requires every member ready and connected, the legacy eight-player minimum and capacity bound, and a valid host. The approved target must retain explicit readiness policy injection, but AllReady remains provisional until selected; the target 1+1 minimum and scale-up direction supersede the legacy 8–12 source bound.

MultiplayerConfig currently marks ReadinessPolicyStatus="Provisional". The implementation passes ReadinessPolicy from config, but this is not owner approval. The contract must preserve the provisional status until the owner explicitly approves AllReady or an alternative.
