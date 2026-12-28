# Ruined Season — P1 Threat, Combat, Survivor State and Escape Exact Contract Reconciliation

**Date:** 26 December 2026  
**Status:** Proposed exact contract reconciliation; owner approval pending  
**Source baseline:** Research/90, ThreatService, CombatService/SurvivorStateService, EscapeCoordinator, MatchService and MapHazardService contracts  
**Execution boundary:** Vault-only design/documentation. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current source truth

Current source has RoleService, ObjectiveService and MatchService, but no ThreatService, CombatService, SurvivorStateService or EscapeCoordinator modules. ObjectiveService currently marks a team-level FinalEscapeComplete boolean; MatchService maintains ActiveSurvivorCount and decrements it on PlayerRemoving. There is no canonical per-participant state owner.

The current MatchService outcome path can treat final objective completion as survivor victory. This is insufficient for individual escape, disconnect/rejoin, downed/eliminated states and participant-level result records.

## 2. Canonical ownership

| Domain | Sole owner | Boundary |
|---|---|---|
| Match phase and final winner | MatchService | Consumes canonical snapshots and approved policies |
| Ability request/cooldown/resource/telegraph lifecycle | ThreatService | Orchestrates ability, does not own character/structure/hazard state |
| Character health, damage, status effects, down/revive | CombatService | Applies only server-defined effect envelopes |
| Canonical roster participant state/revision | SurvivorStateService | Active, Downed, Revived, Escaped, Eliminated, Disconnected, ReconnectPending |
| Individual extraction | EscapeCoordinator | Validates marker interaction; asks SurvivorStateService to commit Escaped |
| Objective graph/extraction readiness | ObjectiveService | Final objective means ExtractionReady only |
| Environmental weather/water/route/power state | MapHazardService | Sole environmental state owner |
| Shelter structure health/protection | ShelterService | Sole structure owner |
| Immutable participant outcome record | MatchResultsService/Repository | Freezes final per-player snapshot |

ThreatService routes:
- character effects → CombatService;
- environmental effects → MapHazardService;
- structure effects → ShelterService;
- extraction intent → EscapeCoordinator;
- it never writes ObjectiveService or MatchService private state.

## 3. ThreatService exact tuple

RequestAbility(player, abilityId, clientRequestId, clientAimHint):
- status, abilityRequestSnapshotOrNil, reason.

The snapshot contains server-generated AbilityRequestId, EffectId, AbilityId, catalog version, phase revision, target/region resolution, state and operation fingerprint. The third field is always reason/nil, never a union with the server ID.

GetAbilityRequestStatus(matchId, abilityRequestId):
- status, originalAbilityResultOrNil, reason.

Shared mutation statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable.

Ability lifecycle:
Requested → Validated → ResourceReserved → Telegraphing → EffectCommitted → Applied/Rejected/Expired/RecoveryPending.

Rules:
- ClientAimHint is only a hint; server derives target/region, range, LOS and eligibility.
- AbilityRequestId/EffectId are server-generated and stable.
- Same ID/same fingerprint returns original result; changed payload returns Conflict.
- Resource/cooldown charge commits at one documented lifecycle point; exact point is owner-approved configuration.
- Pending/Unavailable preserves reservation and reconciles the same EffectId; no duplicate charge/effect.
- Cancellation is allowed only before EffectCommitted; after commit, reconcile the original effect.
- Telegraphed effects have start/end/recovery and counterplay.
- ThreatService does not apply character damage, shelter damage or environmental state directly.

## 4. CombatService exact tuple

ApplyEffect(matchId, targetPlayer, effectEnvelope):
- status, combatSnapshotOrNil, reason.

Effect envelope includes:
- server-generated EffectId;
- source service/AbilityId;
- target Player resolved server-side;
- effect definition ID/version;
- canonical payload fingerprint;
- match/map/phase revision;
- bounded related context.

GetEffectStatus(matchId, effectId):
- status, originalEffectResultOrNil, reason.

ApplyEffect resolves damage/status values from a server-owned EffectDefinition; client-supplied damage amount, target UserId or result is never trusted. Same EffectId/same fingerprint returns AlreadyApplied; changed fingerprint returns Conflict.

CombatService owns:
- health/integrity;
- damage and damage types;
- temporary status effects;
- downed/eliminated transitions requested through SurvivorStateService;
- revive operation lifecycle;
- effect idempotency.

A lethal effect is committed once. If SurvivorStateService transition is Pending, CombatService reconciles the same EffectId/participant transition and never reapplies damage.

### Revive tuple

- BeginRevive(matchId, reviver, targetUserId, clientRequestId) -> status, reviveSnapshotOrNil, reason.
- CommitRevive(matchId, reviveOperationId) -> status, combatSnapshotOrNil, reason.
- CancelRevive(matchId, reviveOperationId, reasonCode) -> status, reviveSnapshotOrNil, reason.

ReviveOperationId is server-generated and stored in the snapshot. Downed/revive mechanics remain owner-approved; if disabled, lethal damage transitions directly to Eliminated. No timer, health, bleed-out or revive values are invented.

## 5. SurvivorStateService exact tuple

Read:
- GetParticipantSnapshot(matchId, userId) -> Found/NotFound/Pending/Unavailable, safeSnapshotOrNil, reason.
- GetRosterSnapshot(matchId) -> Found/Pending/Unavailable, canonicalRosterSnapshotOrNil, reason.
- GetOutcomeSnapshot(matchId) -> Found/Pending/Unavailable, canonicalOutcomeSnapshotOrNil, reason.

Mutations:
- MarkDowned(matchId, userId, effectId) -> status, participantSnapshotOrNil, reason.
- MarkEliminated(matchId, userId, effectId, reasonCode) -> status, participantSnapshotOrNil, reason.
- MarkRevived(matchId, userId, reviveOperationId) -> status, participantSnapshotOrNil, reason.
- MarkEscaped(matchId, userId, escapeOperationId, extractionContext) -> status, participantSnapshotOrNil, reason.
- MarkDisconnected(matchId, userId, disconnectId) -> status, participantSnapshotOrNil, reason.
- ReconcileRejoin(matchId, player, transferIdentity) -> status, participantSnapshotOrNil, reason.

Participant states:
- Active;
- Downed (only if approved);
- Revived (may be represented as Active plus a revisioned revive event; exact model approval required);
- Escaped;
- Eliminated;
- Disconnected;
- ReconnectPending.

Escaped and Eliminated are terminal for active gameplay. Disconnected is not automatically Eliminated or Escaped. A rejoin cannot restore a terminal participant and must prove same MatchId/TransferId under a new verified admission/profile lease.

Every transition increments ParticipantRevision exactly once and is idempotent by EffectId/ReviveOperationId/EscapeOperationId/DisconnectId.

## 6. EscapeCoordinator exact tuple

AttemptEscape(player, extractionMarkerId, clientRequestId):
- status, escapeSnapshotOrNil, reason.

GetEscapeStatus(matchId, userId, escapeOperationId):
- status, escapeSnapshotOrNil, reason.

The server generates EscapeOperationId and includes it in escapeSnapshot. The third tuple field is always reason/nil.

Validation:
- exact connected/admitted Player and locked roster membership;
- Survivor role and Active participant state;
- current MatchId/MapId/MapVersion/PhaseRevision;
- ObjectiveService ExtractionReady;
- exact server-authored extraction marker and map version;
- server-derived region/range/LOS and any required item/condition;
- current match phase and cooldown/rate limits.

After validation, EscapeCoordinator calls SurvivorStateService.MarkEscaped with the same stable EscapeOperationId. Only SurvivorStateService commits the individual Escaped state. ObjectiveService remains at ExtractionReady and does not mark the whole roster escaped.

Same request/payload returns original outcome; changed marker/participant context under same ID returns Conflict. Pending/Unavailable never triggers a second escape operation.

## 7. MatchService outcome and policy boundary

MatchService receives:
- canonical SurvivorStateService.GetOutcomeSnapshot;
- ObjectiveService extraction/objective snapshot;
- ThreatService terminal/forfeit summary;
- versioned SurvivorVictoryPolicy and DisconnectPolicy.

It does not maintain a competing ActiveSurvivorCount or infer individual escapes from one objective boolean.

Policy tuples:
- SurvivorVictoryPolicy.Evaluate(snapshot, policyVersion) -> decision, decisionSnapshotOrNil, reason.
- DisconnectPolicy.Evaluate(snapshot, disconnectEvent, policyVersion) -> action, participantState, matchState, graceDeadlineOrNil, reason.

Possible decision values include Continue, SurvivorVictory, ThreatVictory, Pending and AbortedNoContest. Pending disconnect or infrastructure recovery blocks result finalization.

Current provisional AtLeastOneEscaped recommendation is not owner-approved. The first survivor escape must not rewrite other participant outcomes. Finalization occurs only when the approved terminal roster/deadline/forfeit policy resolves all remaining participants.

## 8. Effect domain routing and fairness

- Warden attack → ThreatService telegraph → CombatService ApplyEffect.
- DisasterController hazard → ThreatService telegraph → MapHazardService ApplyHazard; character impact to CombatService; structure impact to ShelterService.
- Structure collapse/damage → ShelterService only.
- Escape action → EscapeCoordinator → SurvivorStateService.
- Objective readiness → ObjectiveService only.
- Match result/winner → MatchService only.

Every ability defines wind-up, active effect, recovery, counterplay and accessible visual/caption/audio cues. No paid item changes damage, health, cooldown, shelter integrity, resource yield or escape eligibility.

## 9. Owner decisions still open

- Whether downed/revive exists in V1.
- Health/effect/damage/status model and numeric balance.
- SurvivorVictoryPolicy and exact escaped-player threshold.
- DisconnectPolicy, grace deadlines and threat-forfeit behavior.
- Rejoin support and new admission/transfer identity.
- Threat cooldown/resource charge lifecycle and retry limits.
- Ability catalog and map-specific counterplay.
- Result behavior for infrastructure failure/no contest.

## 10. Future ideas

- Participant timeline: Active → Downed → Revived/Eliminated/Escaped/Disconnected.
- Threat ability replay/telegraph inspector with animation/audio/HUD sync.
- Post-match individual escape and rescue contribution receipt.
- Counterplay coverage matrix for every ability.
- Policy simulation over roster/escape/disconnect permutations once separately authorized.
- Read-only support timeline from EffectId → participant revision → ResultId.

## 11. Status

- [x] Current source gaps and canonical ownership recorded.
- [x] Threat ability/effect tuple normalized.
- [x] Combat effect and revive tuples normalized.
- [x] Survivor participant state transitions normalized.
- [x] Individual escape tuple and validation boundary normalized.
- [x] MatchService policy dependency and winner ownership clarified.
- [x] MapHazardService/ShelterService/CombatService effect routing clarified.
- [ ] Owner approval of combat/downed/revive/escape/disconnect policies.
- [ ] API contract revisions approved.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Domain event publication and recipient projection — 27 December 2026

See [[../API Contracts/Match Event and Presentation Delivery - API Contract]] and [[../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

The event publisher is downstream of domain ownership: ThreatService owns ability lifecycle, effect owner owns applied effect, SurvivorStateService owns participant transition and ObjectiveService owns objective graph. EventId records a committed fact; EffectId/OperationId identify the cause; CueId selects presentation. Revisions fence stale delivery. Role-specific client payloads are built after audience filtering, and client notifications never mutate the owning domain.
