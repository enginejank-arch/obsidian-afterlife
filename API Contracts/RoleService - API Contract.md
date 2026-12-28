Ruined Season — RoleService API Contract

Module: RoleService.lua
System: Multiplayer Foundation
Version: 1.1
Status: OD-060/OD-070 role composition and five-map mapping recorded; integration and verification pending
Depends on: MultiplayerConfig.lua, RoleHistoryStore.lua

---

1. Purpose

"RoleService" manages authoritative player role assignments for Ruined Season matches.

It is responsible for:

- Assigning one player-controlled threat.
- Assigning all remaining players as survivors.
- Fair threat selection.
- Preventing duplicate assignments.
- Tracking recent threat assignments.
- Maintaining session assignment history.
- Supporting persistent assignment history.
- Handling player disconnections during assignment.

The server is the sole authority for role selection.

Clients must never select or modify their own roles.

---

2. Supported Roles

The initial version supports:

Threat

Exactly one player per match.

The threat role is map-dependent:

- Hollow Forest: Warden.
- Forgotten Valley: Tempest (DisasterController role type).
- Rookery Fairgrounds: Bellman.
- Ashglass Foundry: Breaker.
- Cinderline Ridge: Wildfire (DisasterController role type).

Survivor

All remaining eligible players.

Expected match composition:

Match size| Threats| Survivors
2| 1| 1
12| 1| 11

The authoritative range is 2–12 total players. Exactly one human Threat Controller and 1–11 Survivors are required by OD-060. The service must reject invalid match sizes.

---

3. Ownership Boundaries

RoleService owns:

- Role selection.
- Assignment history.
- Assignment validation.
- Role assignment state.
- Assignment finalization.

MatchService owns:

- Match lifecycle.
- Match phases.
- Match completion.

RoleService and MatchService communicate only through documented public APIs. RoleService must not require MatchService, avoiding a circular module dependency.

RoleHistoryStore owns the dedicated persistent threat-fairness history and per-match selection record. It does not own general player profile data.

MatchCoordinator owns:

- Lobby-to-match transfer coordination.

RoleService must not:

- Create or destroy lobbies.
- Reserve match servers.
- Teleport players.
- Determine lobby membership.
- Trust client role requests.
- Award rewards.

---

4. Constructor

"RoleService.new(dependencies)"

Required dependencies:

- "Players"
- "Config"

Required dependencies:

- "HistoryStore" (RoleHistoryStore instance)

Optional dependencies:

- "Clock"
- "Random"
- "Clock"
- "Random"
- Logging callback.

Requirements:

- Validate dependencies.
- Use the approved shared multiplayer configuration.
- Validate the random-number generator dependency if supplied.
- Avoid creating duplicate assignment managers.
- Do not use "_G" for shared state.

---

5. Role Assignment

"AssignRoles(players, mapId, matchId, waitingSinceByUserId?)"

Assigns roles for a new match.

Requirements:

1. Validate the player collection.
2. Validate unique UserIds.
3. Validate that every player is eligible and connected.
4. Validate the match size is between 2 and 12.
5. Validate the map identifier.
6. Select exactly one threat.
7. Assign every remaining player as a survivor.
8. GroupId/PartyId is allocation metadata only. The complete final roster is the Threat-selection candidate set; a party member may be selected as Threat while the other party members are Survivors in the same match.
9. Validate the final assignments.
10. Commit the assignments atomically.
11. Record the assignment history.

The service must not partially finalize an invalid assignment.

Returns:

- Success with the authoritative role assignments.
- Failure with a documented reason.

---

6. Fair Threat Selection

Threat selection must use fair random rotation.

Selection priority:

1. Players who have never been assigned the threat role.
2. Players who have gone the longest without receiving the role.
3. Players with the longest waiting time.

The selection algorithm must avoid repeatedly selecting the same player when other eligible players have waited longer.

Random selection may be used to resolve equivalent priority candidates.

The algorithm must be deterministic under controlled test inputs.

---

7. Assignment History

The service must track:

- UserId.
- Number of threat assignments.
- Last threat assignment time.
- Last threat assignment match.
- Recent assignment history.

Session history must survive between matches within the same server session.

Long-term fairness history is persisted through RoleHistoryStore, separate from PlayerDataService profile data.

Current source requires HistoryStore to select the threat role. If persistent fairness history is unavailable, assignment fails/retries; do not fall back to untracked random selection.

---

8. Map-Specific Threat Assignment

The assigned threat role must correspond to the selected map.

RoleService obtains the controller role from the canonical MapCatalog.GetThreatRole(mapId); the selected map's ThreatArchetypeId remains the authoritative archetype identity:

| MapId | ThreatArchetypeId | RoleService ThreatRole |
|---|---|---|
| HollowForest | Warden | Warden |
| ForgottenValley | Tempest | DisasterController |
| RookeryFairgrounds | Bellman | Bellman |
| AshglassFoundry | Breaker | Breaker |
| CinderlineRidge | Wildfire | DisasterController |

The service must reject unsupported map identifiers. It must not maintain a duplicate partial map-to-role table.

Map-specific abilities belong to their respective gameplay services, not RoleService.

---

9. Assignment Finalization

Assignments must be finalized only after the authoritative roster is validated.

Once finalized:

- Each player has exactly one role.
- Exactly one player is the threat.
- Every other player is a survivor.
- Duplicate role assignments are rejected.
- Client requests cannot change assignments.

If a player disconnects before finalization, the service must remove that player from eligibility and revalidate the roster.

If a player disconnects after finalization, MatchService handles the match lifecycle decision.

---

10. Public API

Required functions:

"AssignRoles(players, mapId, matchId)"

Creates the complete role assignment.

"GetPlayerRole(player)"

Returns the player's current role or nil.

"GetAssignments(matchId)"

Returns a safe copy of finalized assignments.

"IsThreat(player)"

Returns whether the player has the threat role.

"IsSurvivor(player)"

Returns whether the player has the survivor role.

"ClearAssignments(matchId)"

Clears temporary assignments after the match is safely resolved.

"GetAssignmentHistory(userId)"

Returns a safe copy of the available assignment history.

"FinalizeMatch(matchId)"

Clears or archives the per-match fairness selection record through RoleHistoryStore after the match is safely resolved.

All returned tables must be protected against external mutation.

---

11. Security Requirements

- Role assignment is server-authoritative.
- Clients cannot choose their role.
- Clients cannot modify assignment history.
- Clients cannot promote themselves to threat.
- Clients cannot change another player's role.
- Match roster membership is validated.
- UserIds are validated.
- Duplicate assignments are rejected.
- Server-only assignment state is never trusted from client payloads.

---

12. Error Handling

Suggested internal reasons:

- "InvalidPlayers"
- "InvalidPlayer"
- "DuplicateUserId"
- "InvalidMatchSize"
- "InvalidMap"
- "InvalidMatchId"
- "PlayerNotEligible"
- "AssignmentAlreadyExists"
- "AssignmentConflict"
- "InvalidConfiguration"
- "InternalError"

Internal errors must not be exposed directly to clients.

---

13. Testing Requirements

Test at minimum:

- Two-player (1 Threat + 1 Survivor) assignment.
- Twelve-player (1 Threat + 11 Survivors) assignment.
- One-player and thirteen-player rejection.
- Exactly one threat.
- Correct survivor count.
- Duplicate UserId rejection.
- Disconnected player rejection.
- Invalid map rejection.
- Forgotten Valley role selection.
- Hollow Forest role selection.
- Never-assigned priority.
- Longest-waiting priority.
- Fair random tie-breaking.
- Duplicate assignment prevention.
- Assignment finalization.
- Session history tracking.
- Persistent history integration.
- Safe assignment snapshots.
- Client role manipulation rejection.
- Cleanup after match resolution.

---

14. Implementation Status

- [x] API contract documented.
- [ ] RoleService module authored.
- [ ] Assignment algorithm implemented.
- [ ] Fairness rules tested.
- [ ] Session history implemented.
- [ ] Persistent history integrated.
- [ ] MatchService integration completed.
- [ ] Map-specific roles tested.
- [ ] Multiplayer assignment tests completed.
- [ ] Approved for production.

Important: This document defines the intended API. It does not claim that RoleService.lua exists, works, or has passed Roblox Studio testing.

---

Ruined Season — Multiplayer Foundation

---

## Dedicated role-history store source reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

**Owner-decision boundary:** The 8–12 roster range and exactly-one-threat assignment described in this proposed contract reflect the current implementation/historical design assumptions only. They are not approved Ruined Season requirements. OD-060 leaves match size, participant/team structure, role distribution and player-controlled threat count Pending.

Current source RoleService.new requires dependencies.HistoryStore and delegates fairness to the separate RoleHistoryStore. It does not use PlayerDataService for role history. RoleHistoryStore owns AFTERLIFE_RoleHistory_v1 with per-user U_<UserId> and per-match M_<MatchId> records.

RoleService and RoleHistoryStore are separate from PlayerDataService's profile/receipt/reward ownership. Do not fold role fairness history into PlayerDataService unless an explicit schema migration and owner approval are recorded. See [[RoleHistoryStore - API Contract]] and [[../Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]].


---

## OD-070 party-independent role eligibility and five-map alignment — approved requirement

- RoleService receives the complete authoritative final roster. It does not accept PartyId/GroupId or a per-player SurvivorOnly exclusion map.
- Every roster member is a Threat candidate, including every member of an admitted party. Fairness/history policy selects exactly one; every other participant is a Survivor.
- Atomic party admission remains owned by matchmaking. This role rule does not split a party across matches or permit partial-group admission.
- The Threat controller role is obtained from the canonical MapCatalog for all five approved map/threat pairings. Disaster maps use the DisasterController role type while MapCatalog retains the exact Tempest/Wildfire archetype identity.
- Legacy queued Party records marked SurvivorOnly may be accepted as compatibility metadata, but must be normalized for initial role assignment. Active-match backfill remains Survivor-only under OD-067.
- The five map pairings and this role policy do not mark any map RuntimeReady or certify Studio/multiplayer behavior.
