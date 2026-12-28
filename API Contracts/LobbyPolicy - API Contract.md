Ruined Season — LobbyPolicy API Contract

Module: LobbyPolicy.lua
System: Multiplayer Foundation
Version: 1.0
Status: OD-060/OD-065/OD-066 approved capacity rules recorded; source integration and runtime verification pending

---

1. Purpose

"LobbyPolicy" is a shared server-side rules module.

It defines valid lobby settings, player limits, privacy settings, lobby lifecycle states, and structural validation.

It does not create lobbies, teleport players, assign threat roles, or manage matchmaking.

---

2. Player Configuration

Setting| Value
Minimum players required to start| 2 (one Survivor + one human Threat Controller)
Preferred match size| 10 (provisional)
Maximum lobby capacity| 12 (provisional technical ceiling; final maximum TBD)
Threat players per match| 1 (current runtime behavior; additional-controller policy TBD)
Survivor players per match| At least 1; upper ratio TBD

Important distinctions:

- A lobby may contain fewer than 2 players while forming.
- A lobby must be able to start a V1 match with exactly 2 eligible players: one Survivor and one human-controlled Threat Controller.
- A lobby cannot exceed its configured capacity.
- The source currently retains a provisional 12-player ceiling; final maximum and role ratios remain TBD.
- Current runtime assigns one Threat Controller after the roster is locked; additional-controller policy remains TBD.

---

3. Constants

The module must expose:

- "MIN_PLAYERS = 2"
- "PREFERRED_PLAYERS = 10" (provisional)
- "MAX_PLAYERS = 12" (provisional technical ceiling)
- "MIN_CAPACITY = 2"
- "MAX_CAPACITY = 12" (provisional technical ceiling)

These values must be centralized rather than duplicated across modules.

---

4. Valid Lobby Settings

Only these settings are accepted:

Field| Type| Rules
Capacity| Number| Integer from 2 through the configured provisional ceiling (currently 12)
Privacy| String| "Public" or "Private"

Validation must reject:

- Missing required fields.
- Unknown fields.
- Invalid data types.
- Fractional capacities.
- Capacities below 2 or above the configured provisional ceiling.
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

Checks that capacity is an integer between 2 and the configured provisional ceiling.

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
- Capacity 12: accepted (provisional ceiling).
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


---

## OD-065 owner-approved population amendment — 27 December 2026

**Status:** Owner-approved; this section supersedes conflicting population values and examples earlier in this contract.

LobbyPolicy must distinguish waiting-room occupancy from match-start eligibility.

### Lobby occupancy

- `MIN_LOBBY_PLAYERS = 1`
- `MAX_LOBBY_PLAYERS = 24`
- `MIN_CAPACITY = 1`
- `MAX_CAPACITY = 24`

A lobby is a social waiting-room hub. One player may create and occupy it while waiting for friends or other public players. A one-player lobby is structurally valid and may remain Open.

### Match admission

- `MIN_MATCH_PLAYERS = 2`
- `MAX_MATCH_PLAYERS = 24` (inherited from the maximum originating lobby roster)
- A match must have at least one Monster or Disaster threat controller and at least one Survivor.
- One-player lobbies cannot start a match.
- `CanStart` must use the match minimum, not the lobby occupancy minimum.
- The roster cannot exceed either the lobby's configured capacity or the 24-player match ceiling.

### Required boundary tests

- Lobby capacity 1: accepted.
- Lobby capacity 24: accepted.
- Lobby capacity 0 or 25: rejected.
- Open lobby with one valid member: structurally valid, cannot start.
- Open lobby with two eligible members: may start only when role assignment can provide one threat controller and one Survivor and all other start conditions pass.
- Match roster with fewer than 2 or more than 24: rejected.
- Lobby roster above its configured capacity: rejected.

The current readiness-policy behavior remains independently provisional; OD-065 does not approve or change readiness policy.


## OD-066 owner-approved match ceiling amendment — 27 December 2026

Lobby capacity remains 1–24. Match start requires 2–12 eligible players. The match ceiling is independent of lobby capacity. A lobby can have 13–24 members, but a single match may contain no more than 12. Exactly one player receives the map's Monster or Disaster threat role; all other match participants are Survivors. At 12 players the composition is 1 threat + 11 Survivors. Do not treat 24-player lobby capacity as authorization to transfer a 24-player match roster.


---

## OD-060/OD-065/OD-066 final LobbyPolicy boundary — 27 December 2026

This section supersedes earlier single-capacity examples in this contract.

- `LobbyMinimumPlayers = 1` and `LobbyMaximumPlayers = 24` govern social lobby occupancy.
- `MatchMinimumPlayers = 2` and `MatchMaximumPlayers = 12` govern match-start capacity.
- A one-player lobby is valid as a social space but cannot start a match.
- A lobby containing 13–24 players must never be treated as one match roster.
- `PreferredPlayers = 12` and `MatchmakingFillSeconds = 30` are matchmaking policy values; LobbyPolicy does not own the fill timer.
- A valid full 12-player roster may start immediately. At the approximately 30-second fill-window expiry, the matchmaking owner may start a valid 2–11 roster. LobbyPolicy only validates capacity; MatchService/RoleService enforce exactly one human Threat Controller and the remaining Survivors.
- The exact AllReady/readiness rule remains unapproved and must not be inferred from this capacity amendment.
- Party groups remain atomic for admission. OD-070 makes party identity independent of initial Threat eligibility; active-match backfill remains Survivor-only.

**Implementation status:** PR #90 contains the separate LobbyPolicy bounds on its draft branch. The canonical main source is not yet integrated or Studio-verified. The PR #90/#102 MultiplayerConfig field-name mismatch is tracked in issue #113. Draft PR #115 aligns the #102 consumers to the explicit #90 names; PR #116 adds preferred/fill values to the #90 config. Integration and verification remain pending.
