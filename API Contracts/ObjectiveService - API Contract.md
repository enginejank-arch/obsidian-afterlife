Ruined Season — ObjectiveService API Contract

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

Ruined Season — Match Gameplay

---

## Trusted interaction adapter and source alignment — proposed revision 1.1

The API contract must distinguish objective state ownership from world interaction authorization.

### Implemented source entry point observed

Current source exposes `UpdateProgress(player, objectiveId, amount, interactionId, matchId)`. The contract's `InteractWithObjective` is a design-level interaction boundary, not a currently tracked source method.

### Authority split

- Trusted map interaction adapter owns client intent validation, stable marker resolution, distance/line-of-sight, player alive/admitted state, role, phase, cooldown and server rate limits.
- ObjectiveService owns graph state, dependency unlocking, progress, distinct-contributor tracking, duplicate interaction IDs and objective snapshots.
- MatchService owns final match outcome.
- A dedicated escape adapter owns final extraction eligibility and calls a narrow objective completion/escape API; generic progress requests cannot declare escape.

### Required request flow

1. Client sends a bounded intent and opaque nonce only.
2. Adapter resolves objective marker using server-owned MapId + MapVersion + marker ID.
3. Adapter validates player state, phase, role, spatial context, interaction type, cooldown, rate limit and item requirements.
4. Adapter derives progress amount and namespaced InteractionId on the server.
5. ObjectiveService applies one idempotent progress update.
6. Adapter returns the committed safe snapshot/status; duplicate request IDs return AlreadyApplied semantics and never add progress again.

### Interaction ledger capacity

Current source uses fixed caps of 256 interactions per player per objective and 1,024 interactions per objective. These are implementation constants, not approved game-design limits. The objective manifest must not define progress requirements that cannot be satisfied within the accepted interaction budget. Future source design should prefer a bounded idempotency retention scheme with explicit maximum replay age and operation closure over a permanent unbounded set or an arbitrary cap that silently blocks progress.

### Phase and manifest version

Every objective definition must include AllowedPhases, InteractionType, MapVersion and ObjectiveGraphVersion. The current ObjectiveService source does not consume these fields; the trusted adapter must enforce phase until the source contract is deliberately revised. A running match pins one immutable map/graph version.

**Status:** Proposed contract correction only. No source implementation or testing authorized.


---

## Individual escape and participant-state ownership addendum — proposed revision 1.2

Current ObjectiveService source sets `FinalEscapeComplete = true` when an objective marked IsFinalEscape completes. It does not store individual escaped UserIds, and the source does not implement the contract's `CompleteEscape(player)` method. Current `GetOutcomeSnapshot` returns only `SurvivorEscapeComplete`.

Required correction:
- ObjectiveService owns final objective graph state and extraction-system activation only.
- EscapeCoordinator validates the individual player's extraction interaction.
- SurvivorStateService owns per-player Escaped state and idempotent EscapeOperationId.
- MatchService evaluates SurvivorVictoryPolicy from the participant outcome snapshot, not merely the final objective's Completed state.
- Generic UpdateProgress/CompleteObjective cannot mark every survivor escaped.


---

## Extraction readiness and individual escape source alignment — proposed revision 1.3

Current source signature is UpdateProgress(player, objectiveId, amount, interactionId, matchId) -> boolean, safeObjectiveSnapshotOrNil, reason. The current source does not implement the contract's generic InteractWithObjective method. The trusted adapter owns world validation and derives amount/InteractionId server-side.

The final escape objective is only an extraction-system readiness fact:
- Generic UpdateProgress and generic CompleteObjective must reject a FinalEscape objective with DedicatedEscapePathRequired.
- A dedicated trusted extraction activation operation completes the final objective and sets ExtractionReady.
- GetOutcomeSnapshot returns ExtractionReady and graph revision; it must not return a team-level SurvivorEscapeComplete boolean.
- EscapeCoordinator validates each player's extraction interaction and SurvivorStateService records that UserId as Escaped exactly once.
- MatchService applies SurvivorVictoryPolicy to the canonical participant snapshot.

Required dependency failure behavior: current graph dependencies are AND prerequisites. If a required prerequisite fails, dependent required objectives fail with DependencyFailed rather than remaining Locked forever. Optional objectives must not gate the required escape chain.

Current fixed interaction caps (256 per player/objective, 1,024 per objective) are not approved design limits. Replace them with an explicit bounded idempotency/replay policy or constrain objectives to discrete actions with a documented budget.


---

## Trusted world interaction and domain-event boundary — proposed revision 1.4 — 2026-12-26

Source Research/89 and TrustedInteractionAdapter contract identify UpdateProgress as an internal progress mutation that lacks world proximity/line-of-sight/phase/map-instance proof. The new only-path contract is TrustedInteractionAdapter.HandleInteraction; it validates exact Player, active MapId/MapVersion, server-owned interaction instance, distance/LOS, role/state, phase, prerequisites and cooldown. It derives progress amount and ObjectiveId from the server map manifest.

ObjectiveService accepts ApplyTrustedProgress(player, actionEnvelope) and IngestDomainEvent(eventEnvelope) only from registered server sources. Approved domain events: ResourceCollected, CraftCommitted, ShelterPlaced, ShelterRepaired and RescueCommitted. Every event is MatchId/MapVersion scoped and fingerprinted.

Current 256-per-player and 1,024-per-objective interaction caps can block legitimate high-frequency progress; replace fixed caps as sole safety mechanism with action rate limits and unresolved-operation-aware retention. Individual escape remains owned by EscapeCoordinator/SurvivorStateService.


---

## Trusted progress and domain event ingestion — proposed revision 1.1

**Status:** OD-032/OD-033 objective dependency and RequiredPlayers semantics approved; TrustedInteractionAdapter method/event tuples and implementation remain open.

ObjectiveService must not accept arbitrary client/caller progress values as authoritative. The only interaction path is TrustedInteractionAdapter, which validates the exact server-owned world object, Player, MatchId/MapVersion/PhaseRevision, role, phase, server-derived range/LOS, cooldown and required item/tool.

Proposed public methods:
- ApplyTrustedProgress(player, actionEnvelope) -> status, objectiveSnapshotOrNil, reason.
- IngestDomainEvent(eventEnvelope) -> status, objectiveSnapshotOrNil, reason.
- GetObjectiveSnapshot(matchId, objectiveId) -> Found/NotFound/Pending/Unavailable, safeSnapshotOrNil, reason.
- GetOutcomeSnapshot(matchId) -> Found/Pending/Unavailable, canonicalObjectiveSnapshotOrNil, reason.

Accepted actionEnvelope is immutable and server-authored; it includes MatchId, MapId/MapVersion, ObjectiveId, InteractionId/Generation, server OperationId, source domain, server-derived progress semantics and canonical fingerprint. ObjectiveService revalidates prerequisites, role/phase, source allowlist and operation identity.

IngestDomainEvent accepts only registered committed source events (for example ResourceCollected, CraftCommitted, ShelterPlaced, ShelterRepaired and approved rescue events) with stable EventId and payload fingerprint. Same EventId/same fingerprint returns AlreadyApplied; changed payload returns Conflict. Pending/Unavailable does not advance progress.

Final objective completion means extraction readiness only. Individual escape is owned by EscapeCoordinator/SurvivorStateService and cannot be set through ApplyTrustedProgress.

See [[../Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]].


---

## Current source trust and graph failure audit — proposed revision 1.2

**Status:** Static source audit; source gaps documented, target remediation and implementation remain open.

Static source review of ObjectiveService.lua confirms:
- UpdateProgress(player, objectiveId, amount, interactionId, matchId) validates Player, roster, role, positive amount and duplicate interaction ID, but does not validate the actual world interaction, server-measured range/LOS, map version or current match phase. It must be treated as a legacy internal method, never exposed directly to a RemoteEvent/RemoteFunction.
- The future ApplyTrustedProgress(player, actionEnvelope) entry point must accept only immutable server-authored data from TrustedInteractionAdapter. It derives progress amount and OperationId on the server.
- CompleteObjective(matchId, objectiveId) has no Player/interaction proof; it is a server-internal state transition only and must be called by a trusted service after the exact prerequisites are satisfied.
- FailObjective currently marks only the requested objective Failed and emits Failed. It does not cascade DependencyFailed to required descendants, so dependents may remain Locked indefinitely. The target contract must define deterministic recursive dependency failure propagation; optional descendants remain isolated.
- RequiredPlayers currently counts distinct contributors accumulated over the objective lifetime, not simultaneous contributors. Preserve this meaning unless the owner approves a different cooperation rule.
- FinalEscapeComplete is a team-level final objective completion boolean. It must be renamed/projected as ExtractionReady in the future API; it is not proof that any individual participant escaped.
- Current per-player/per-objective interaction limits are 256 and per-objective limit is 1,024. These are source constants, not owner-approved content budgets; ledger capacity/retention must be reconciled with legitimate repeated interactions.

The current InitializeObjectives(mapId, matchId) does not pin MapVersion/ObjectiveGraphVersion. The future API must bind all objective state to the immutable MapContext version.


## Source reconciliation addendum — 2026-12-26 (P0-J)

Current source accepts a caller-supplied progress amount and interaction ID in UpdateProgress; the source comment expects a trusted adapter, but the API carries no InteractionProof or server-validated target context. RequiredPlayers counts distinct lifetime contributors. FailObjective does not cascade to dependents. FinalEscapeComplete is a single match boolean, not individual escape state.

Required contract alignment:
- Replace caller-authoritative progress amounts with a trusted server InteractionProof envelope bound to MatchId, MapVersion, ObjectiveId, TargetId, UserId, server timestamp, request nonce and canonical payload fingerprint.
- Client remotes may request an interaction but may not assert amount, target validity, range, required item, objective completion or escape.
- Define RequiredPlayers semantics per objective as lifetime contributors, simultaneous participants or a bounded quorum; do not use one ambiguous field for all three.
- Failure propagation must mark dependent objectives deterministically with causal reason and preserve the original failure source.
- Individual escape is a per-UserId ledger with distinct eligible/initiated/escaped/failed/disconnected states; team extraction readiness is separate.
- Emit immutable objective/escape evidence into the result builder; no client-originated event is sufficient proof.

The trusted adapter, individual escape module and durable result integration are not present in current source. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


## OD-063 / OD-064 objective coverage requirement — 27 December 2026

The canonical V1 objective scope covers all five approved MapIds: ForgottenValley, HollowForest, RookeryFairgrounds, AshglassFoundry and CinderlineRidge. Every map must support a match starting with exactly one Survivor and one human-controlled map Threat Controller. Every required objective, dependency chain, resource gate, shelter interaction and counterplay path must be completable by one Survivor; no required node may depend on simultaneous multi-player contribution.

The current ObjectiveService source accepts only ForgottenValley/HollowForest. It reads each definition's RequiredPlayers attribute (default 1) and counts distinct contributors; it does not prove the objective graph is actually solo-completable. Map templates/manifests are not present as production runtime assets in the reviewed source tree. The five-map/solo requirement is approved design scope; source integration and authored map evidence remain unverified.

For each versioned map manifest, validate that every required objective path is reachable and that any RequiredPlayers threshold is satisfiable by one Survivor. Optional cooperative bonuses may exist only when they do not block the required path. Do not change map objective definitions or source in this documentation reconciliation.
