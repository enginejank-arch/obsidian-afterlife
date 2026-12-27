# 70 - AFTERLIFE Combat, Individual Escape, Threat Effect and Map Runtime Contract Deep Reconciliation

**Date:** 2026-12-26  
**Mode:** Static source audit, service-contract design and map schema reconciliation.  
**Execution boundary:** No Lua implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Scope

Advance P1 tasks 6–8:
- CombatService and SurvivorStateService ownership/API;
- individual extraction and match outcome;
- ThreatService effects through canonical combat/world owners;
- ObjectiveService trusted interaction and dependency failure behavior;
- map manifest/runtime projection.

The current game source has ObjectiveService and MapLoader but no CombatService, SurvivorStateService, EscapeCoordinator, ThreatService or map templates.

## 2. Fresh source facts

### ObjectiveService

Current source:
- owns objective graph, progress, contributors and dependency unlock;
- exposes UpdateProgress(player, objectiveId, amount, interactionId, matchId);
- validates Player identity, roster, role, objective state, finite positive progress and duplicate interaction ID;
- does not validate spatial distance, line of sight, phase, prompt provenance, required inventory or rate limit;
- has fixed interaction ceilings of 256 per player per objective and 1,024 per objective;
- marks FinalEscapeComplete when a FinalEscape objective completes through UpdateProgress or CompleteObjective;
- GetOutcomeSnapshot returns only SurvivorEscapeComplete;
- does not store escaped UserIds or an individual EscapeOperationId;
- FailObjective marks one objective Failed but does not propagate dependency failure.

RequiredProgress can be blocked by fixed interaction ceilings. RequiredPlayers counts distinct contributors across the objective lifetime, not simultaneous cooperation.

### MapLoader

Current source accepts only ForgottenValley and HollowForest. It expects:
- ServerStorage/AfterlifeMaps/<MapId> as a Model;
- SurvivorSpawns Folder with at least one direct BasePart;
- ThreatSpawn BasePart;
- ObjectiveDefinitions Folder;
- ResourceSpawns Folder;
- ShelterZones Folder.

It clones the map model into Workspace and removes those five server-only folders/markers from the clone, returning server-side references from the template. It does not yet load or pin a versioned manifest, validate resource/shelter marker contents or establish MapVersion/ObjectiveGraphVersion. No map templates are tracked in the source repository.

### MatchService

Current MatchService owns final match phase/outcome but maintains ActiveSurvivorCount and DisconnectedUserIds itself. It reads optional ActiveSurvivorCount from ObjectiveService, but ObjectiveService does not return it. It resolves SurvivorVictory from the team-level final escape boolean. This is not a canonical per-player participant model.

## 3. Canonical ownership

- CombatService: health, damage, status effects, downed/revive, combat effect idempotency.
- SurvivorStateService: per-user participation state, escape/elimination/disconnect/rejoin, canonical active/escaped/downed counts.
- ObjectiveService: objective graph, progress, dependency unlock/failure, extraction-system readiness only.
- TrustedObjectiveInteractionAdapter: validates generic world interactions and derives progress server-side.
- EscapeCoordinator: validates each player's final extraction action and records one individual escape.
- ThreatService: ability catalog, cooldowns, telegraphs, threat resources and activation orchestration.
- MapHazardAdapter: executes DisasterController environmental effects through CombatService/ShelterService/ObjectiveService.
- WardenEffectAdapter: executes Warden character effects through CombatService and trusted movement/character systems.
- ShelterService: structure damage and protection state; CombatService does not mutate shelter internals.
- MatchService: final winner and phase transition from one canonical SurvivorStateService snapshot.
- MatchResultsService: immutable per-participant outcome snapshot.

No service mutates another service's private state.

## 4. Exact CombatService API proposal

- Initialize(matchContext, roster, roleAssignments, combatConfig) -> success, readinessSnapshotOrNil, reason.
- GetCombatSnapshot(matchId, userId) -> combatSnapshotOrNil, reason.
- ApplyDamage(matchId, targetUserId, effectId, sourceContext, damageDescriptor) -> status, combatSnapshotOrNil, reason.
- ApplyStatusEffect(matchId, targetUserId, effectId, effectDescriptor) -> status, combatSnapshotOrNil, reason.
- BeginRevive(matchId, reviver, targetUserId, clientRequestId) -> status, reviveSnapshotOrNil, serverReviveOperationIdOrReason.
- CommitRevive(matchId, reviveOperationId) -> status, combatSnapshotOrNil, reason.
- CancelRevive(matchId, reviveOperationId, reasonCode) -> status, reviveSnapshotOrNil, reason.
- GetEffectStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.
- GetReadiness(matchId) -> readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> success, reason.
- Destroy() -> success.

Mutation status: Succeeded | AlreadyApplied | Rejected | Conflict | Pending | Unavailable. Same EffectId + same payload fingerprint returns original outcome; same ID + changed payload returns Conflict. Update health and effect ledger in one CombatService-owned critical section. Damage descriptors come only from a server-owned catalog.

Downed/revive is a feature policy, not a hidden assumption. If enabled, downed, bleed-out, interruption and revive semantics are versioned. If disabled, lethal damage transitions directly to Eliminated. No numeric health/damage/timing values are approved.

## 5. Exact SurvivorStateService API proposal

- Initialize(matchContext, roster, roleAssignments) -> success, readinessSnapshotOrNil, reason.
- GetParticipantSnapshot(matchId, userId) -> participantSnapshotOrNil, reason.
- GetOutcomeSnapshot(matchId) -> canonicalOutcomeSnapshotOrNil, reason.
- MarkDowned(matchId, userId, effectId) -> status, participantSnapshotOrNil, reason.
- MarkRevived(matchId, userId, reviveOperationId) -> status, participantSnapshotOrNil, reason.
- MarkEliminated(matchId, userId, reasonCode, operationId) -> status, participantSnapshotOrNil, reason.
- MarkEscaped(matchId, userId, escapeOperationId, extractionContext) -> status, participantSnapshotOrNil, reason.
- MarkDisconnected(matchId, userId, disconnectId) -> status, participantSnapshotOrNil, reason.
- ReconcileRejoin(matchId, player, transferIdentity) -> status, participantSnapshotOrNil, reason.
- GetReadiness(matchId) -> readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> success, reason.
- Destroy() -> success.

Outcome snapshot contains roster revision, participant state revision, sorted UserId/state records, EscapedUserIds, ActiveUserIds, DownedUserIds, EliminatedUserIds, DisconnectedPendingUserIds, DisconnectedTerminalUserIds and derived counts. MatchService consumes this snapshot; it does not maintain a competing survivor counter.

Terminal states Escaped and Eliminated cannot return to Active. Disconnected is pending until the approved reconnect policy resolves it. Rejoin validates the same MatchId/TransferId and saved participant revision; it cannot reset health, cooldowns, inventory, escape or elimination.

## 6. EscapeCoordinator exact API proposal

- Initialize(matchContext, mapContext, objectiveService, survivorStateService) -> success, readinessSnapshotOrNil, reason.
- AttemptEscape(player, extractionMarkerId, clientRequestId) -> status, escapeSnapshotOrNil, serverEscapeOperationIdOrReason.
- GetEscapeStatus(matchId, userId, escapeOperationId) -> status, escapeSnapshotOrNil, reason.
- GetReadiness(matchId) -> readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> success, reason.
- Destroy() -> success.

AttemptEscape validates:
- exact current Player and roster membership;
- Survivor role and Active/eligible participant state;
- current match phase and extraction readiness;
- marker ID against the pinned server map context;
- server-derived position, distance, line-of-sight and region membership;
- required objective state/items/conditions;
- rate limit and stable client request deduplication.

The client cannot submit UserId, escape success, objective completion, distance, final position or outcome. The server generates EscapeOperationId. SurvivorStateService records Escaped exactly once. A duplicate returns AlreadyApplied and the original escape result.

ObjectiveService final extraction activation is a team/system readiness fact. It is not proof that every survivor escaped.

## 7. ObjectiveService source alignment

### API compatibility

Current source signature:
UpdateProgress(player, objectiveId, amount, interactionId, matchId) -> boolean, safeObjectiveSnapshotOrNil, reason.

The current API contract must not claim that InteractWithObjective is implemented. Future contract revision should preserve the existing source signature until a deliberate versioned API change. DuplicateInteraction currently returns false plus the existing snapshot; future source semantics should normalize this to AlreadyApplied without incrementing progress.

### Trusted adapter

The adapter accepts only bounded client intent and an opaque nonce. It resolves objective markers using server-owned MatchId + MapId + MapVersion + marker ID. It validates role, phase, alive/admitted state, distance, line of sight, item requirements, cooldown, prompt state and server rate limits. It derives amount and namespaced InteractionId. Only then does it call UpdateProgress.

### Extraction readiness

Add a dedicated server-only extraction activation operation. It may mark the final objective graph node complete and set ExtractionReady. It must not set any participant to Escaped. GetOutcomeSnapshot returns ExtractionReady and graph revision, not a team-level SurvivorEscapeComplete boolean.

Generic UpdateProgress and generic CompleteObjective must reject FinalEscape nodes with DedicatedEscapePathRequired. Only the trusted extraction adapter may activate the final system after validation.

### Dependency failure

V1 graph dependencies are AND prerequisites. If a required prerequisite fails, dependent required objectives transition to Failed with DependencyFailed. Optional objectives are not prerequisites of the required escape chain; their failure remains isolated. Do not leave a required objective Locked forever behind a Failed dependency.

### Interaction ledger

The current 256/1,024 ceilings are implementation constants, not design-approved budgets. Replace the arbitrary hard stop with a bounded idempotency strategy and explicit maximum replay age, or constrain each objective to discrete meaningful interactions and document the budget. Never silently block legitimate progress after the cap.

## 8. ThreatService effect integration

ThreatService owns activation and telegraph orchestration, not the actual player/world mutation.

Exact API:
- Initialize(matchContext, mapContext, roleAssignments, abilityCatalog) -> success, readinessSnapshotOrNil, reason.
- RequestAbility(player, abilityId, clientRequestId, clientAimHint) -> status, abilityRequestSnapshotOrNil, serverAbilityRequestIdOrReason.
- CancelAbility(player, abilityRequestId, reasonCode) -> status, abilityRequestSnapshotOrNil, reason.
- GetAbilityRequestStatus(matchId, abilityRequestId) -> status, originalAbilityResultOrNil, reason.
- ApplyMatchPhase(matchId, phase, phaseRevision) -> success, snapshotOrNil, reason.
- GetReadiness(matchId) -> readinessSnapshotOrNil, reason.
- GetThreatSnapshot(matchId) -> safeSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> success, reason.
- Destroy() -> success.

Server validates role, phase revision, catalog/map version, cooldown, ability resource, targeting, range, occlusion, effect cap and request idempotency. It creates EffectId and payload fingerprint. The client aim is only a hint; server derives the target and effect result.

### Effect routing

Forgotten Valley:
- Pressure Front -> map hazard adapter; player status/damage through CombatService; environmental displacement must have safe movement bounds.
- Flash Flood -> map hazard adapter; damage/status through CombatService; shelter impact through ShelterService.
- Grid Blackout -> map lighting/power adapter and objective availability rules; never permanently lock a required objective.
- Structural Shock -> ShelterService for structure damage; CombatService only for participant effects.

Hollow Forest:
- Scent Trace -> broad recent-trail sector hint, not permanent exact survivor markers.
- Pounce -> Warden movement adapter plus CombatService damage after readable wind-up and server hit validation.
- Snare Root -> CombatService bounded movement/status effect with deterministic stacking and escape counterplay.
- Howl/Resonance -> broad temporary information/pressure cue; no exact wallhack.
- Veil -> threat concealment presentation/movement effect; no invulnerability or silent damage.

Every control effect has duration caps, overlap priorities, immunity/recovery windows and readable audio/visual cues. No permanent stun/slow lock or unavoidable global wipe.

## 9. Map manifest and runtime projection

Each map manifest pins:
- SchemaVersion, MapId, MapVersion, ContentRevision;
- ObjectiveGraphVersion, ResourceNodeSetVersion, ShelterRegionSetVersion;
- RecipeCatalogVersion, ThreatAbilityCatalogVersion;
- required service IDs and versions;
- spawn/marker/region IDs;
- objective nodes/edges and failure policy;
- resource nodes and respawn profiles;
- shelter regions/buildable tags;
- hazard regions and effect definitions;
- lighting/audio/accessibility/streaming profiles;
- cleanup ownership tags and asset budget class.

Manifest IDs must project to current runtime hierarchy:
- ServerStorage/AfterlifeMaps/ForgottenValley
- ServerStorage/AfterlifeMaps/HollowForest
- direct SurvivorSpawns Folder with at least one direct BasePart;
- direct ThreatSpawn BasePart;
- direct ObjectiveDefinitions Folder;
- direct ResourceSpawns Folder;
- direct ShelterZones Folder.

ObjectiveDefinitions children must be Folder or Configuration and expose current source attributes: ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies (comma-separated AND IDs), IsFinalEscape. The manifest may carry richer fields, but an explicit compiler/validator must ensure they map to runtime attributes and that no unsupported semantics are silently discarded.

The source currently has no manifest loader/version pinning. No map templates or assets are present. Do not claim either map is loadable or playable.

## 10. Candidate map objective graphs

Forgotten Valley required chain:
1. FV_RESTORE_POWER.
2. FV_RESTORE_COMMS (candidate dependency on power).
3. FV_CLEAR_EVAC_ROUTE (parallel with power/comms).
4. FV_STAGE_EVACUATION (requires communications and route).
5. FV_FINAL_EVAC (activates extraction readiness; individuals escape separately).

Optional: FV_RESCUE_SURVIVORS, FV_RESTORE_BEACONS.

Hollow Forest required chain:
1. HF_DISCOVER_ACCESS.
2. HF_RESTORE_FACILITY.
3. HF_PREPARE_EXTRACTION.
4. HF_ACTIVATE_EXTRACTION.
5. HF_FINAL_ESCAPE (activates extraction readiness; individuals escape separately).

Optional: HF_RECOVER_RESEARCH, HF_ESTABLISH_SAFE_ROUTE.

RequiredProgress, RequiredPlayers, items, map dimensions, node counts, objective timings and all numeric balance remain unapproved.

## 11. Roblox security evidence

Roblox's client-server security guidance requires server validation of permission, types, values, distance, player state and rate limits. ProximityPrompt and ClickDetector events must also be validated server-side; client-visible prompt properties do not establish authority. Sources:
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/security-tactics

## 12. Future ideas

- Participant timeline showing downed, revived, escaped and eliminated events.
- Per-player escape recap and rescue contribution.
- Threat telegraph/counterplay timeline with accessibility equivalents.
- Map manifest linter that compiles rich design data into exact server template attributes.
- Objective graph visualization with failure propagation and optional branches.
- Ability authoring validator joining cooldown, telegraph, animation, audio, effect and accessibility assets.
- Per-map runtime budget report for geometry, effects, streaming, audio and memory.

## 13. Owner decisions still open

- Downed/revive inclusion and solo recovery.
- Numeric health, damage, bleed-out, revive and status durations.
- Escape victory threshold and timeout policy.
- Survivor/threat reconnect grace behavior.
- Ability costs, cooldowns, ranges, durations and effect stacking.
- Objective graph dependency/failure and optional objective policy.
- Interaction ledger replay horizon and capacity strategy.
- Final map asset, marker, region and performance budgets.

## 14. Status truth

- [x] Current ObjectiveService and MapLoader source paths inspected.
- [x] Individual escape and canonical participant state ownership refined.
- [x] CombatService/SurvivorStateService exact API tuples proposed.
- [x] EscapeCoordinator API and trusted validation boundary proposed.
- [x] ThreatService exact API and effect routing aligned to domain owners.
- [x] Map manifest/runtime projection and objective failure semantics documented.
- [ ] Service contracts approved.
- [ ] Missing source modules/assets authored (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited).
- [ ] Operational V1.

No Lua implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
