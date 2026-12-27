Ruined Season — LobbyPolicy API Contract

Module: LobbyPolicy.lua
System: Multiplayer Foundation
Version: 1.0
Status: OD-060 permanent 12-player maximum and single-controller composition recorded; runtime verification remains open

---

1. Purpose

"LobbyPolicy" is a shared server-side rules module.

It defines valid lobby settings, player limits, privacy settings, lobby lifecycle states, and structural validation.

It does not create lobbies, teleport players, assign threat roles, or manage matchmaking.

---

2. Player Configuration

Setting| Value
Minimum players required to start| 2 (one Survivor + one human Threat Controller)
Preferred match size| 10 (provisional; never a start gate)
Maximum social lobby capacity| 24 (owner-approved; distinct from match maximum)
Threat players per match| Exactly 1 (OD-060)
Survivor players per match| 1–11 (OD-060; 12 total maximum)

Important distinctions:

- A lobby may contain fewer than 2 players while forming.
- A lobby must be able to start a V1 match with exactly 2 eligible players: one Survivor and one human-controlled Threat Controller.
- A lobby cannot exceed its configured capacity.
- The match roster has a permanent 12-player maximum: exactly one Threat Controller and up to 11 Survivors; social lobby capacity is separately 1–24.
- Standard V1 runtime assigns exactly one Threat Controller after the roster is locked.

---

3. Constants

The module must expose:

- "MIN_PLAYERS = 2"
- "PREFERRED_PLAYERS = 10" (provisional)
- "MAX_PLAYERS = 12" (permanent owner-approved match maximum)
- "MIN_CAPACITY = 1"
- "MAX_CAPACITY = 24" (social lobby ceiling; match maximum is 12)

These values must be centralized rather than duplicated across modules.

---

4. Valid Lobby Settings

Only these settings are accepted:

Field| Type| Rules
Capacity| Number| Integer from 1 through the owner-approved social lobby maximum (24)
Privacy| String| "Public" or "Private"

Validation must reject:

- Missing required fields.
- Unknown fields.
- Invalid data types.
- Fractional capacities.
- Capacities below 1 or above the owner-approved social lobby maximum.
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

Checks that social lobby capacity is an integer between 1 and the owner-approved lobby maximum of 24.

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
- Player count is at least 2 and includes one Survivor plus one human-controlled Threat Controller.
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

- Capacity 2: accepted.
- Capacity 10: accepted (provisional).
- Capacity 12: accepted (within the owner-approved 1–24 social lobby range).
- Capacity 1: rejected.
- Capacity 13: rejected.
- Fractional capacity: rejected.
- Public privacy: accepted.
- Private privacy: accepted.
- Unsupported privacy: rejected.
- Unknown settings field: rejected.
- Open lobby with 7 players: cannot start.
- Open lobby with exactly 2 eligible players (one Survivor + one human Threat Controller): may start if all other conditions pass.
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

Ruined Season — Multiplayer Foundation

---

## Source signature and readiness policy reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current source signature is LobbyPolicy.CanStart(lobby, readinessPolicy), not CanStart(lobby). The readinessPolicy argument is required and currently accepts only "AllReady"; nil/unknown policy returns ReadinessPolicyRequired. All members must be ready and connected, the roster must meet the minimum and not exceed capacity, and the host must be valid.

MultiplayerConfig currently marks ReadinessPolicyStatus="Provisional". The implementation passes ReadinessPolicy from config, but this is not owner approval. The contract must preserve the provisional status until the owner explicitly approves AllReady or an alternative.


## OD-065 queue-versus-start source update — 27 December 2026

LobbyPolicy now distinguishes `CanQueue(lobby, readinessPolicy, allowQueued?)` from `CanStart(lobby, readinessPolicy, allowQueued?)`. Queue eligibility permits one ready, connected player with a selected map; match start continues to enforce the shared two-player minimum. The `Queued` lifecycle state is recognized. The preferred matchmaking target remains provisional; the permanent 12-player match maximum and one-controller composition are owner-approved under OD-060.


## OD-065 queue eligibility source update — 27 December 2026

`CanQueue` is separate from `CanStart`: queue requires one or more ready, connected members, valid host, selected map at LobbyService boundary, and capacity compliance; it does not authorize a one-player match. `CanStart` continues to require the configured two-player minimum. Queued is a valid lobby lifecycle state.


## OD-065 defensive queue/start validation correction — 27 December 2026

Both CanQueue and CanStart now fail closed on malformed Members tables or invalid capacity values. CanQueue remains separate from CanStart and permits a single connected ready member to wait; CanStart retains the configured two-player minimum.


## OD-066 lobby/match capacity separation — 27 December 2026

- Lobby capacity validation: 1–24 players.
- Queue eligibility: 1–24 ready/connected members; a solo player may wait but cannot start a match alone.
- Match start: minimum 2 and no more than the permanent owner-approved match maximum (12).
- A queued group larger than match maximum remains intact and is deferred; local group reservation rejects it with GroupExceedsMatchMaximum.

This separates social staging from match admission. The 12-player ceiling is provisional, not a permanent product decision.


## OD-060 owner composition amendment — 27 December 2026

The permanent standard V1 match maximum is 12 total players. Every standard match has exactly one human Threat Controller and 1–11 Survivors. Additional human Threat Controllers are not supported in this standard composition. The preferred matchmaking population remains provisional and must never delay a valid 1 Survivor + 1 Threat Controller start. Social lobby capacity remains independently 1–24.
