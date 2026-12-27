Ruined Season — RoleService API Contract

Module: RoleService.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed contract — implementation pending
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

At least one human-controlled Threat Controller is required for the approved 1+1 minimum start on every V1 map. The number of controllers and Survivor/controller ratio for larger rosters are unspecified under OD-060; do not infer a maximum or additional-controller policy from current source.

The threat role is map-dependent:

- The Forgotten Valley: Disaster Controller.
- The Hollow Forest: Warden.

Survivor

At least one Survivor is required for the approved 1+1 start. Additional participants receive roles according to the separately approved scale-up distribution; do not assume every additional player is a Survivor until that policy is approved.

Historical source/design composition (8–12 players, one threat) is not an approved V1 population envelope. OD-060/064 require every map to support exactly one Survivor plus one human-controlled Threat Controller at minimum and scale up to larger populations. Maximum roster, role ratio and additional-controller policy remain unspecified. The service must validate only approved population/role policy; do not hardcode the historical table as product policy.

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
4. Validate the approved minimum composition and any separately approved scale-up policy; reject only against explicitly approved bounds.
5. Validate the map identifier and controller mode.
6. Select the human-controlled Threat Controller required for the 1+1 minimum; for larger rosters, apply only the approved role-distribution policy.
7. Assign remaining players according to that approved policy.
8. Validate the final assignments.
9. Commit the assignments atomically.
10. Record the assignment history.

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

Forgotten Valley

- Threat archetype: Tempest.
- Controller mode: EnvironmentController.
- Player role: Threat Controller.

Hollow Forest

- Threat archetype: Warden.
- Controller mode: EmbodiedHunter.
- Player role: Threat Controller.

Rookery Fairgrounds

- Threat archetype: Bellman.
- Controller mode: EmbodiedHunter.
- Player role: Threat Controller.

Ashglass Foundry

- Threat archetype: Breaker.
- Controller mode: EmbodiedHunter.
- Player role: Threat Controller.

Cinderline Ridge

- Threat archetype: Wildfire.
- Controller mode: EnvironmentController.
- Player role: Threat Controller.

The service must reject unsupported map identifiers. The source currently maps only ForgottenValley→DisasterController and HollowForest→Warden; the other three mappings and explicit controller-mode interface are target contract requirements, not implemented source.

Map-specific abilities belong to their respective gameplay services, not RoleService.

---

9. Assignment Finalization

Assignments must be finalized only after the authoritative roster is validated.

Once finalized:

- Each player has exactly one authoritative role.
- The assignment satisfies the approved population/role policy for the match.
- The minimum supported match contains one Survivor and one human-controlled Threat Controller.
- Larger-roster controller count and Survivor ratio remain unspecified until separately approved.
- Duplicate or conflicting role assignments are rejected.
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

- Eight-player assignment.
- Ten-player assignment.
- Twelve-player assignment.
- Seven-player rejection.
- Thirteen-player rejection.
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

**Owner-decision boundary:** The 8–12 roster range and exactly-one-threat assignment described in this proposed contract reflect the current implementation/historical design assumptions only. They are not approved Ruined Season requirements. OD-060 approves a 1+1 minimum and scale-up to larger populations. Maximum population, role ratio and additional-controller policy remain unspecified; the source's one-threat/8–12 model is not an approved limit.

Current source RoleService.new requires dependencies.HistoryStore and delegates fairness to the separate RoleHistoryStore. It does not use PlayerDataService for role history. RoleHistoryStore owns AFTERLIFE_RoleHistory_v1 with per-user U_<UserId> and per-match M_<MatchId> records.

RoleService and RoleHistoryStore are separate from PlayerDataService's profile/receipt/reward ownership. Do not fold role fairness history into PlayerDataService unless an explicit schema migration and owner approval are recorded. See [[RoleHistoryStore - API Contract]] and [[../Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]].
