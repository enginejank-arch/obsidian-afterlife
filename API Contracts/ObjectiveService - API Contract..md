AFTERLIFE — ObjectiveService API Contract

Module: ObjectiveService.lua
System: Match Gameplay
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: MatchService.lua, MultiplayerConfig.lua

---

1. Purpose

"ObjectiveService" manages all authoritative match objectives.

It controls:

- Objective creation and initialization.
- Objective availability.
- Objective progress.
- Objective completion.
- Objective failure.
- Survivor escape requirements.
- Objective state notifications.

The server is the sole authority over objective state and completion.

---

2. Core Responsibilities

ObjectiveService must:

- Load objectives for the selected map.
- Track objective state.
- Validate player interactions.
- Validate required resources and conditions.
- Track objective progress.
- Prevent unauthorized completion.
- Notify MatchService when a terminal objective condition is reached.
- Provide safe objective snapshots to other systems.

It must not independently declare the final match winner. MatchService owns match outcomes.

---

3. Objective Types

The system should support:

Primary Objectives

Required objectives that advance the main survivor escape plan.

Secondary Objectives

Optional objectives that provide additional resources, rewards, or advantages.

Preparation Objectives

Tasks available during the preparation phase.

Final Escape Objectives

The final objectives survivors must complete to escape successfully.

Threat Objectives

Map-specific tasks or conditions associated with the player-controlled threat.

Threat objectives must not allow the client to determine match outcomes.

---

4. Objective States

Every objective must have a validated state.

Initial states:

- "Locked"
- "Available"
- "InProgress"
- "Completed"
- "Failed"

Valid transitions:

- Locked → Available
- Available → InProgress
- InProgress → Completed
- InProgress → Failed
- Available → Failed

Terminal states must not return to active states unless a future objective design explicitly supports resetting.

---

5. Objective Data

Each objective should support:

- "ObjectiveId"
- "MapId"
- "Name"
- "Description"
- "ObjectiveType"
- "State"
- "RequiredProgress"
- "CurrentProgress"
- "RequiredItems"
- "RequiredPlayers"
- "Dependencies"
- "CreatedAt"
- "CompletedAt"

Objective definitions must be validated before initialization.

Server-owned objective definitions must not be directly mutable by clients.

---

6. Constructor

"ObjectiveService.new(dependencies)"

Required dependencies:

- "Players"
- "Config"
- "Clock"

Additional dependencies may include:

- InventoryService
- ResourceService
- MatchService
- Logging service

Requirements:

- Validate required dependencies.
- Validate objective configuration.
- Prevent duplicate initialization.
- Keep objective state server-authoritative.

Circular service dependencies must be avoided.

---

7. Initialization

"InitializeObjectives(mapId, matchId)"

Loads the objective definitions for the selected map.

Requirements:

1. Validate the map identifier.
2. Load the correct objective definitions.
3. Validate unique objective IDs.
4. Validate objective dependencies.
5. Validate required progress values.
6. Initialize objective states.
7. Resolve initially available objectives.
8. Reject invalid configurations.

The service must not load objectives for an unsupported map.

---

8. Objective Progress

"UpdateProgress(objectiveId, amount, player)"

Updates objective progress after validating the relevant server-side action.

Requirements:

- Objective must exist.
- Objective must be available or in progress.
- Amount must be valid.
- Player must be eligible.
- Required conditions must be satisfied.
- Progress must not exceed the required maximum.
- Duplicate interactions must not award duplicate progress.

Clients may request interactions, but only the server validates and applies progress.

---

9. Objective Interaction

"InteractWithObjective(player, objectiveId, interactionData)"

Processes a player's request to interact with an objective.

The service must validate:

- Player connection.
- Player eligibility.
- Objective existence.
- Objective availability.
- Distance from the objective.
- Interaction requirements.
- Required items or resources.
- Interaction cooldowns.
- Match phase.

The server must independently validate all important interaction data.

Never trust client-reported distance, inventory, progress, or completion.

---

10. Objective Completion

"CompleteObjective(objectiveId, player)"

Completes an objective after all requirements have been satisfied.

Requirements:

- Validate objective existence.
- Validate current objective state.
- Verify required progress.
- Verify required resources and conditions.
- Prevent duplicate completion.
- Record completion time.
- Unlock dependent objectives.
- Notify subscribed systems.

Completion must be idempotent.

---

11. Objective Failure

"FailObjective(objectiveId, reason)"

Marks an objective as failed when an authoritative failure condition occurs.

Requirements:

- Validate objective existence.
- Reject already terminal objectives.
- Record failure reason using approved internal values.
- Notify subscribed systems.
- Evaluate dependent objectives.

Failure of an optional objective must not automatically end the match.

---

12. Map-Specific Objectives

The Forgotten Valley

The objective system must support the survivor evacuation plan.

Possible objective categories:

- Restore critical infrastructure.
- Gather evacuation supplies.
- Repair evacuation equipment.
- Activate evacuation systems.
- Reach the evacuation area.
- Complete final evacuation.

Exact objective definitions remain subject to map design.

The Hollow Forest

The objective system must support the survivor escape plan.

Possible objective categories:

- Discover escape information.
- Gather required equipment.
- Restore damaged systems.
- Access restricted areas.
- Prepare the escape route.
- Complete final escape.

Exact objective definitions remain subject to map design.

---

13. Escape Validation

"CanSurvivorsEscape()"

Checks whether the required escape conditions have been satisfied.

Requirements:

- Validate the final objective.
- Validate required prerequisite objectives.
- Validate required resources.
- Validate the escape system.
- Validate eligible survivor participation.
- Return a clear success or failure result.

"CompleteEscape(player)"

Processes an eligible survivor's escape.

Requirements:

- Validate the player.
- Validate the final escape conditions.
- Prevent duplicate escape registration.
- Record the player's escape status.
- Notify MatchService when the survivor victory condition is satisfied.

The client cannot directly declare an escape successful.

---

14. Public API

Required functions:

- "InitializeObjectives(mapId, matchId)"
- "GetObjective(objectiveId)"
- "GetObjectiveSnapshot(objectiveId)"
- "GetAllObjectiveSnapshots()"
- "InteractWithObjective(player, objectiveId, interactionData)"
- "UpdateProgress(objectiveId, amount, player)"
- "CompleteObjective(objectiveId, player)"
- "FailObjective(objectiveId, reason)"
- "CanSurvivorsEscape()"
- "CompleteEscape(player)"
- "Destroy()"

Returned snapshots must be safe copies.

Internal objective tables must never be exposed for external mutation.

---

15. Notifications

The service should support notifications for:

- Objective unlocked.
- Objective started.
- Objective progress updated.
- Objective completed.
- Objective failed.
- Escape conditions satisfied.
- Survivor escaped.

Notifications must:

- Use server-authoritative data.
- Avoid exposing internal server objects.
- Use copied snapshots.
- Prevent duplicate completion notifications.
- Avoid yielding inside mutation callbacks.

---

16. Security Requirements

- Server owns objective definitions.
- Server owns objective progress.
- Server validates interactions.
- Server validates distance.
- Server validates inventory requirements.
- Server validates completion.
- Clients cannot change objective states.
- Clients cannot award themselves resources.
- Clients cannot bypass prerequisites.
- Clients cannot register false escapes.
- Duplicate requests must not duplicate rewards or progress.

---

17. Testing Requirements

Test at minimum:

- Valid objective initialization.
- Unsupported map rejection.
- Duplicate objective ID rejection.
- Invalid objective definition rejection.
- Invalid dependency rejection.
- Locked objective interaction rejection.
- Valid objective interaction.
- Invalid player rejection.
- Invalid distance rejection.
- Missing resource rejection.
- Objective progress updates.
- Progress maximum enforcement.
- Objective completion.
- Duplicate completion prevention.
- Objective failure.
- Dependency unlocking.
- Escape prerequisite validation.
- Successful survivor escape.
- Duplicate escape rejection.
- MatchService notification.
- Safe objective snapshots.
- Cleanup.

---

18. Implementation Status

- [x] API contract documented.
- [ ] ObjectiveService module authored.
- [ ] Objective definitions created.
- [ ] Forgotten Valley objectives implemented.
- [ ] Hollow Forest objectives implemented.
- [ ] Interaction validation implemented.
- [ ] Progress tracking implemented.
- [ ] Escape validation implemented.
- [ ] MatchService integration completed.
- [ ] Multiplayer tests completed.
- [ ] Approved for production.

Important: This is a proposed API contract. It does not claim that ObjectiveService.lua exists or has been implemented or tested.

---

AFTERLIFE — Match Gameplay