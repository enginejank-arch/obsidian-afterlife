# 90 - AFTERLIFE Threat Ability, Combat Effect and Individual Escape Integration Contract

**Date:** 2026-12-26  
**Phase:** P1 design only.  
**Source baseline:** Current ThreatService, CombatService/SurvivorStateService, EscapeCoordinator and Map Manifest contracts; no gameplay source modules exist.  
**No implementation, tests, Studio/runtime execution or playtesting.**

## 1. Executive recommendation

ThreatService owns threat role authorization, ability eligibility, resource/cooldown reservation, telegraph lifecycle and effect orchestration. It must not directly mutate player health, participant state, shelter structure health, objective graph completion or map geometry.

Route each effect to one domain owner:
- Character health/damage/status/downed/revive: CombatService.
- Canonical participant states and revisions: SurvivorStateService.
- Structure health/protection: ShelterService.
- Environmental hazards, water, lighting, weather and temporary route state: proposed MapHazardService.
- Objective graph readiness: ObjectiveService.
- World interaction validation: TrustedInteractionAdapter.
- Individual extraction: EscapeCoordinator.
- Match phase and winner: MatchService/SurvivorVictoryPolicy.

This removes overlapping authority and gives every effect a stable idempotency boundary.

## 2. Current source and design baseline

No ThreatService, CombatService, SurvivorStateService, EscapeCoordinator or MapHazardService source module exists. These are design contracts only.

Existing vault designs:
- Threat catalog proposes Forgotten Valley: Pressure Front, Flash Flood, Grid Blackout, Structural Shock.
- Hollow Forest Warden: Scent Trace, Pounce, Root Snare, Echo Howl, Shadow Step.
- CombatService owns health/damage/downed/revive/effects; SurvivorStateService owns participant state.
- ObjectiveService owns graph/extraction readiness only; EscapeCoordinator owns individual escape.
- MatchService owns phase and final winner.

The current ObjectiveService's FinalEscapeComplete boolean is not an individual escape record. Do not let ThreatService or ObjectiveService mark every participant escaped.

## 3. Shared ability definition schema

Every immutable ability definition includes:
- AbilityId, ArchetypeId, DefinitionVersion, CatalogVersion;
- DisplayNameKey, DescriptionKey, InputActionKey;
- allowed role and MatchPhase list;
- targeting mode, server range/occlusion profile and region constraints;
- threat resource cost, cooldown profile and concurrency limit;
- telegraph profile (wind-up, active window, end cue, recovery);
- effect definition ID and target domain;
- counterplay action list and expected survivor information;
- animation/audio/VFX profile IDs;
- accessibility equivalents and low-effects behavior;
- spawn/extraction/objective exclusion tags;
- stacking, immunity and cleanup behavior;
- stable event schema and payload fingerprint rules.

Numeric costs, cooldowns, ranges, damage, duration, resource regeneration and asset references remain unapproved.

## 4. Ability request and activation lifecycle

### API
- RequestAbility(player, abilityId, clientRequestId, clientAimHint) -> status, abilityRequestSnapshotOrNil, serverAbilityRequestIdOrReason.
- GetAbilityRequestStatus(matchId, abilityRequestId) -> status, originalAbilityResultOrNil, reason.
- CancelAbility(player, abilityRequestId, reasonCode) -> status, abilitySnapshotOrNil, reason.
- GetThreatSnapshot(matchId) -> status, safeThreatSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.

ClientRequestId and clientAimHint are untrusted correlation/hint data. Server creates AbilityRequestId and EffectId, derives target/region and resolves the ability definition.

### Lifecycle
Requested -> Validated -> ResourceReserved -> Telegraphing -> EffectCommitted -> Applied | Rejected | Expired | RecoveryPending.

- Invalid role/phase/cooldown/resource/target returns Rejected before activation.
- Reserve resource before starting the telegraph.
- Commit resource and start cooldown at the approved activation point (proposed: telegraph begins).
- If validation or pre-telegraph setup definitively fails, release reservation.
- If effect application is Pending/Unavailable, preserve the same EffectId and reservation state; do not spend again or create a second effect.
- Once the telegraph begins, a miss/evade still consumes the activation unless an internal failure is proven before effect commitment.
- Cancel is allowed only in states explicitly declared cancellable by the ability definition.
- Every state transition increments AbilityRevision and is idempotent by AbilityRequestId.

## 5. Effect envelope and routing

Server-generated effect envelope:
- EffectId, AbilityRequestId, MatchId;
- SourceUserId/SourceRole and source AbilityId/DefinitionVersion;
- TargetDomain and TargetId (server resolved);
- MapId/MapVersion and phase revision;
- EffectDefinitionId/Version;
- created/expiry timestamps;
- canonical PayloadFingerprint;
- bounded context IDs.

No client damage amount, hit result, target UserId, range, line-of-sight, position, structure ID or objective completion is trusted.

Routing:
- Player damage/status/knockback -> CombatService.ApplyEffect.
- Structure damage -> ShelterService.ApplyStructureDamage.
- Environmental pressure -> MapHazardService.ApplyHazard.
- Objective pressure may change interaction availability only through a map hazard/interaction state; it cannot directly advance or complete an objective.
- Survivor state changes occur only through SurvivorStateService.
- Individual escape occurs only through EscapeCoordinator.

## 6. CombatService exact API

- Initialize(matchContext, roster, roleAssignments, combatConfig) -> status, readinessSnapshotOrNil, reason.
- GetCombatSnapshot(matchId, userId) -> status, combatSnapshotOrNil, reason.
- ApplyEffect(matchId, targetPlayer, effectEnvelope) -> status, combatSnapshotOrNil, reason.
- GetEffectStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.
- BeginRevive(matchId, reviverPlayer, targetPlayer, clientRequestId) -> status, reviveSnapshotOrNil, serverReviveOperationIdOrReason.
- CommitRevive(matchId, reviveOperationId) -> status, combatSnapshotOrNil, reason.
- CancelRevive(matchId, reviveOperationId, reasonCode) -> status, reviveSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

CombatService resolves damage/effect values from server-owned EffectDefinitionId and version. It owns health, damage, status effects, downed/revive mechanics and character-side effect application. It never accepts raw client-supplied damage.

For a lethal state transition, CombatService records the effect once and requests SurvivorStateService.MarkDowned/MarkEliminated with the same stable EffectId. If the state transition is Pending, the effect remains Pending and reconciliation reuses the same ID. No second damage application is allowed.

Downed/revive is recommended as a V1 cooperation feature only if the owner approves the extra state complexity. If disabled, lethal damage transitions directly to Eliminated. Exact health, bleed-out, revive duration, interruption, movement and revive limits remain unapproved.

## 7. SurvivorStateService exact API

- Initialize(matchContext, roster, roleAssignments) -> status, readinessSnapshotOrNil, reason.
- GetParticipantSnapshot(matchId, userId) -> status, participantSnapshotOrNil, reason.
- GetOutcomeSnapshot(matchId) -> status, canonicalRosterSnapshotOrNil, reason.
- MarkDowned(matchId, userId, effectId) -> status, participantSnapshotOrNil, reason.
- MarkRevived(matchId, userId, reviveOperationId) -> status, participantSnapshotOrNil, reason.
- MarkEliminated(matchId, userId, reasonCode, operationId) -> status, participantSnapshotOrNil, reason.
- MarkEscaped(matchId, userId, escapeOperationId, extractionContext) -> status, participantSnapshotOrNil, reason.
- MarkDisconnected(matchId, userId, disconnectId) -> status, participantSnapshotOrNil, reason.
- ReconcileRejoin(matchId, player, reconnectTicket) -> status, participantSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

Participant states are canonical and revisioned: Active, Downed, Revived, Escaped, Eliminated, DisconnectedPending, DisconnectedTerminal, ThreatDisconnectedPending, ThreatForfeited. State transitions are explicit and terminal states cannot be reversed by stale events.

GetOutcomeSnapshot returns one canonical roster revision and participant states sorted by UserId plus derived escaped/active/downed/eliminated/disconnected counts. MatchService must not maintain a second mutable ActiveSurvivorCount.

## 8. MapHazardService exact API (new missing domain)

- Initialize(matchContext, mapContext, hazardDefinitions) -> status, readinessSnapshotOrNil, reason.
- ApplyHazard(matchId, effectEnvelope) -> status, hazardSnapshotOrNil, reason.
- GetHazardStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.
- GetRegionHazardSnapshot(matchId, mapVersion, regionId) -> status, regionSnapshotOrNil, reason.
- ClearHazard(matchId, effectId, reasonCode) -> status, hazardSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

MapHazardService owns environmental state: weather region, water level, temporary route hazard, power/lighting interruption and cleanup. It does not own character health, shelter structure health, objective graph or participant outcome. It uses stable EffectId and MapVersion; hazard cannot permanently lock required objective/extraction routes.

## 9. ShelterService effect integration

ApplyStructureDamage(structureId, effectEnvelope) -> status, structureSnapshotOrNil, reason.

ShelterService validates exact StructureId/MapVersion, current structure revision, allowed effect definition and protection/resistance rules. Damage value comes from server effect catalog. ThreatService cannot call a generic arbitrary damage amount. Duplicate EffectId returns original result; changed fingerprint conflicts.

## 10. EscapeCoordinator exact API

- Initialize(matchContext, mapContext, objectiveService, survivorStateService) -> status, readinessSnapshotOrNil, reason.
- AttemptEscape(player, extractionMarkerId, clientRequestId) -> status, escapeSnapshotOrNil, serverEscapeOperationIdOrReason.
- GetEscapeStatus(matchId, userId, escapeOperationId) -> status, escapeSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

Validate exact Player, roster, Survivor role, Active participant state, current phase, ExtractionReady, pinned MapId/MapVersion, server-owned extraction marker, server-derived range/region/LOS, required conditions/items and cooldown. Generate stable EscapeOperationId and fingerprint. Only SurvivorStateService commits Escaped. ObjectiveService stays at extraction readiness.

## 11. Counterplay and accessibility constraints

Forgotten Valley:
- Pressure Front: forecast band, wind cue, relocation/cover/alternate route.
- Flash Flood: visible waterline/direction, high ground, flood barrier or alternate route.
- Grid Blackout: warning flicker/audio plus visual UI, backup light/secondary circuit.
- Structural Shock: creak/dust/marked zone, evacuate/reinforce/alternate route.

Hollow Forest:
- Scent Trace: broad recent-trail sector, never exact permanent location.
- Pounce: readable launch tell and recovery; sidestep/cover.
- Root Snare: visible/discoverable trap; spot/disarm/route around.
- Echo Howl: rough activity sector from noise; quiet/decoy/reposition.
- Shadow Step: distinct cue, no attack during concealment; attack tell on exit.

Global:
- No permanent stun/slow lock from stacked effects.
- No unavoidable global wipe.
- No hazard permanently removes every required route.
- No paid counterplay item.
- Critical cues have audio, visual and optional caption equivalents.
- Low-effects/mobile mode preserves hitbox, telegraph and warning readability.
- Cosmetics cannot alter silhouette, hitbox or effect cue.

## 12. Owner decisions

Ability catalog and versions; resource regeneration; cooldown/telegraph/active/recovery values; effect damage and status stacking; downed/revive inclusion and values; survivor reconnect; threat forfeit; MapHazardService scope; region/targeting and spawn/objective protection; whether any ability can alter objective availability; V1 AI fallback; effect ledger retention.

## 13. Acceptance criteria (not executed)

- ThreatService never mutates health, participant state, structure health or objective completion directly.
- All effects are server-generated, versioned and fingerprinted.
- Old/duplicate effect requests cannot apply twice.
- CombatService owns character health/effects; SurvivorStateService owns participant states.
- Structure damage goes through ShelterService; environmental hazards through MapHazardService.
- Individual escape goes only through EscapeCoordinator.
- MatchService derives winner from canonical participant snapshot.
- All abilities have telegraph, counterplay, recovery and accessibility equivalents.
- No ability permanently blocks required objective/extraction path.
- No numeric production values are invented.

## 14. Status

- [x] Threat and combat ownership split reconciled.
- [x] Exact effect/ability/participant/escape tuples drafted.
- [x] New MapHazardService boundary identified.
- [x] Map-specific ability telegraph/counterplay requirements consolidated.
- [x] Individual escape remains separate from extraction readiness.
- [ ] Owner approval of ability/downed/revive policy.
- [ ] API contract reconciliation.
- [ ] MapHazardService contract approval.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.

No implementation or tests occurred.
