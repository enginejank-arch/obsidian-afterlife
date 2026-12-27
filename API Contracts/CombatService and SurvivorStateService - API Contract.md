# Ruined Season — CombatService and SurvivorStateService API Contract

**Version:** 0.1  
**Status:** Proposed architecture contract — implementation pending  
**System:** Match Gameplay / Health / Downed / Escape / Match Outcomes  
**Boundary:** Design only; no source modules, tests or runtime execution.

## 1. Ownership

- MatchService owns match phase and final winner.
- RoleService owns role assignment.
- CombatService owns health, damage, downed state, revive progress, status effects and combat resolution.
- SurvivorStateService owns roster-scoped participation state: Active, Escaped, Eliminated, Disconnected and ReconnectPending. Downed/Revived are optional/unapproved extensions under OD-024/042.
- ThreatService requests approved threat effects; it does not directly mutate health or declare eliminations.
- Map hazard adapters request environmental damage through CombatService.
- ObjectiveService owns objective graph/progress, not player health or individual escape outcome.
- EscapeCoordinator validates the final world interaction and records an individual escape through SurvivorStateService.
- MatchResultsService records participant outcomes from immutable snapshots.

## 2. Player state model

Each participant is scoped by MatchId + UserId and has:
- Role, roster revision, participation state and state revision.
- Health state owned by CombatService.
- Current action state and movement restrictions.
- Downed/bleed-out or recovery state if that mechanic is approved.
- Escape/elimination/disconnect timestamps and reason codes.
- Rejoin eligibility and last acknowledged state revision.

Proposed participation states:
- Admitted
- Active
- Downed
- Revived
- Escaped
- Eliminated
- Disconnected
- ReconnectPending
- MatchComplete

Transitions must be explicit and revisioned. Escaped and Eliminated are terminal for active gameplay. Disconnected is not automatically identical to Eliminated if a reconnect policy is approved; otherwise the policy must transition it to an explicit terminal state.

## 3. CombatService API proposal

- CombatService.new(dependencies)
- Initialize(matchContext, roster, roleAssignments, combatConfig)
- GetCombatSnapshot(matchId, userId)
- ApplyDamage(matchId, targetUserId, effectId, sourceContext, damageDescriptor)
- ApplyStatusEffect(matchId, targetUserId, effectId, effectDescriptor)
- BeginRevive(matchId, reviver, targetUserId, requestId)
- CancelRevive(matchId, requestId, reason)
- CommitRevive(matchId, requestId)
- GetEffectStatus(matchId, effectId)
- GetReadiness(matchId)
- DestroyMatch(matchId, reason)
- Destroy()

All damage/effect requests are server-only. Exact return tuples and numeric health/bleed-out/revive values remain unapproved.

## 4. SurvivorStateService API proposal

- SurvivorStateService.new(dependencies)
- Initialize(matchContext, roster, roleAssignments)
- GetParticipantSnapshot(matchId, userId)
- GetOutcomeSnapshot(matchId)
- MarkDowned(matchId, userId, effectId)
- MarkRevived(matchId, userId, reviveOperationId)
- MarkEliminated(matchId, userId, reasonCode, operationId)
- MarkEscaped(matchId, userId, escapeOperationId, extractionContext)
- MarkDisconnected(matchId, userId, disconnectId)
- ReconcileRejoin(matchId, player, transferIdentity)
- GetReadiness(matchId)
- DestroyMatch(matchId, reason)
- Destroy()

The service is the authoritative source for active survivor counts and per-player terminal participation states. MatchService must not maintain a second conflicting count.

## 5. Damage/effect transaction semantics

Every effect has a stable EffectId and canonical payload fingerprint. Duplicate same-ID/same-payload returns the original outcome; same-ID/different-payload returns Conflict. Damage is finite, bounded and defined by a server-owned effect catalog.

Validation includes:
- Current MatchId and map version.
- Source service and authorized effect identity.
- Target is admitted and in a damageable state.
- Current phase permits the effect.
- Targeting/range/line-of-sight/occlusion and collision.
- Immunity, cooldown, resistance and stacking rules.
- Spawn, extraction and objective interaction protections.

ThreatService never supplies client-reported damage, hit results or target UserIds as authoritative facts.

## 6. Revive and cooperation rules

If downed/revive exists in V1:
- Downed state has a clear visual/audio cue and server-owned expiry policy.
- Revive requires an eligible survivor, range, line of sight, action state and server-side progress.
- Revive interruption and duplicate request handling are explicit.
- A successful revive commits once and returns the participant to Active/Revived.
- A player cannot be revived after Escaped or Eliminated.
- Revive cannot become an infinite loop or mandatory voice-chat mechanic.

Whether downed state exists, whether solo self-recovery is possible, and exact bleed-out/revive timings remain design decisions. The initial contract does not invent numeric values.

## 7. Individual escape and match outcome

Final objective completion and individual survivor escape are separate facts.

- ObjectiveService reports that the final extraction system is unlocked/activated.
- EscapeCoordinator validates the player at the server-owned extraction marker, role, phase, life state, objective graph and any required items.
- SurvivorStateService records that specific UserId as Escaped exactly once.
- MatchService queries the canonical participant outcome snapshot and applies the approved SurvivorVictoryPolicy.
- A completed FinalEscape objective alone cannot automatically mark every survivor as escaped or determine the winner.
- The SurvivorVictoryPolicy must explicitly define whether one, all, a threshold or a role-specific condition is required. No threshold is approved in this contract.

## 8. Disconnect and rejoin

Disconnect policy is separate from damage/elimination:
- Threat departure is resolved by approved DisconnectPolicy.
- Survivor departure records Disconnected and updates the outcome snapshot.
- Rejoin, if supported, must validate the same MatchId/TransferId and current match state; it cannot restore an already Escaped/Eliminated participant.
- If rejoin is not supported in V1, disconnect becomes a policy-defined terminal participation state.
- MatchService derives active survivor counts from SurvivorStateService, not event listener order or duplicated mutable counters.

## 9. Events

Immutable events:
- DamageApplied, PlayerDowned, PlayerRevived, PlayerEliminated.
- EscapeStarted, PlayerEscaped, PlayerDisconnected, PlayerRejoined.
- EffectRejected, EffectPending, EffectResolved.

Every event includes MatchId, UserId(s), EffectId/OperationId, state revision, phase revision, map version, stable reason code and timestamp. No private profile data or hidden position data is included in public payloads.

## 10. Status and future ideas

No CombatService or SurvivorStateService source modules are currently present. OD-020–OD-024/042 approve high-level escape/disconnect/rejoin boundaries and defer downed/revive; exact team threshold, deadlines, numeric combat balance and implementation remain unspecified.

Future ideas:
- Distinct rescue contribution and revive assist recap.
- Role-specific damage/counterplay tutorial.
- Threat effect timeline with warning/counterplay windows.
- Solo queue recovery that does not require voice chat.
- Spectator-safe participant state summary.


---

## Exact status tuples and canonical outcome revision — proposed 0.2

All combat and participant mutations return status, safeSnapshotOrNil, reason. Shared status values are Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. The same EffectId/EscapeOperationId/ReviveOperationId with the same payload returns the original result; a changed payload returns Conflict.

CombatService exact mutation tuples:
- ApplyDamage(matchId, targetUserId, effectId, sourceContext, damageDescriptor) -> status, combatSnapshotOrNil, reason.
- ApplyStatusEffect(matchId, targetUserId, effectId, effectDescriptor) -> status, combatSnapshotOrNil, reason.
- BeginRevive(matchId, reviver, targetUserId, clientRequestId) -> status, reviveSnapshotOrNil, serverReviveOperationIdOrReason.
- CommitRevive(matchId, reviveOperationId) -> status, combatSnapshotOrNil, reason.
- CancelRevive(matchId, reviveOperationId, reasonCode) -> status, reviveSnapshotOrNil, reason.
- GetEffectStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.

SurvivorStateService mutations use status, participantSnapshotOrNil, reason. GetOutcomeSnapshot returns one canonical roster-revisioned participant snapshot with sorted participant states and derived escaped/active/downed/eliminated/disconnected counts. MatchService must not maintain a second mutable ActiveSurvivorCount.

OD-024/042 defer downed/revive as optional/unapproved until a complete state machine is designed. Until then, lethal damage transitions directly to Eliminated and downed/revive UI remains hidden/disabled. No numeric combat values are approved.


---

## Disconnect and individual outcome policy reconciliation — proposed revision 1.1 — 2026-12-26

Source Research/87 and Match Outcome Policies define exact pure policy tuples:
- DisconnectPolicy.Evaluate(snapshot, disconnectEvent, policyVersion) -> action, participantState, matchState, graceDeadlineOrNil, reason.
- SurvivorVictoryPolicy.Evaluate(snapshot, policyVersion) -> decision, reason, policyVersion.

Recommended defaults: survivor disconnect becomes DisconnectedPending, not Escaped/Eliminated; threat disconnect pauses the entire simulation during grace and becomes SurvivorVictory by forfeit after expiry; no AI replacement in V1. Infrastructure failure remains RecoveryPending. Reconnect requires a new verified MatchReconnect admission path and fresh profile lease; current MatchArrivalService rejects same-MatchPlace rejoin.

AtLeastOneEscaped is provisional, but the first escape does not rewrite other participant outcomes. Continue extraction while active survivors remain; finalize at terminal roster/deadline/forfeit. No individual escape can be inferred from objective completion.


---

## Exact combat effect and participant state tuples — proposed revision 1.2 — 2026-12-26

Source Research/90 refines ApplyDamage into ApplyEffect(matchId, targetPlayer, effectEnvelope) -> status, combatSnapshotOrNil, reason. Damage values resolve from server-owned EffectDefinitionId/version; no client-supplied amount. Stable EffectId + canonical fingerprint provides idempotency.

CombatService owns health/damage/status and character effects. Downed/revive remains optional/unapproved under OD-024/042. SurvivorStateService owns canonical participant states/revisions; downed/revive transitions are not required for V1. A lethal effect records once and requests MarkDowned/MarkEliminated with the same EffectId; Pending state transition is reconciled without reapplying damage. MatchService reads canonical roster snapshot and does not maintain a duplicate ActiveSurvivorCount.

OD-024/042 keep downed/revive optional and unapproved until a complete combat/revive state machine is designed; the downed/revive UI remains hidden/disabled. This is not a V1 implementation requirement. Numeric values remain unspecified.


---

## Canonical effect and participant tuple reconciliation — proposed revision 1.3

**Status:** OD-024/042 defer downed/revive as optional/unapproved until full state-machine design; exact combat/effect tuples and numeric values remain design work.

- CombatService.ApplyEffect(matchId, targetPlayer, effectEnvelope) -> status, combatSnapshotOrNil, reason.
- CombatService.GetEffectStatus(matchId, effectId) -> status, originalEffectResultOrNil, reason.
- BeginRevive/CommitRevive/CancelRevive use status, safeSnapshotOrNil, reason; server-generated ReviveOperationId is in the snapshot.
- SurvivorStateService participant reads return Found/NotFound/Pending/Unavailable, safeSnapshotOrNil, reason.
- SurvivorStateService V1 mutations (MarkEliminated/MarkEscaped/MarkDisconnected/ReconcileRejoin) return status, participantSnapshotOrNil, reason. MarkDowned/MarkRevived are optional extensions only after OD-024 state-machine design is completed.

EffectId/ReviveOperationId and canonical payload fingerprints provide idempotency. Same ID/different payload returns Conflict. ParticipantRevision increments once per committed transition. Escaped/Eliminated are terminal. Under OD-020/021 a disconnected Survivor remains Pending rather than automatically Escaped/Eliminated; OD-022 defines Threat Controller grace/pause then forfeit without AI replacement; OD-023 permits only fresh server-verified Survivor MatchReconnect under a valid profile lease. Downed/revive transitions remain deferred under OD-024/042.

MatchService consumes GetOutcomeSnapshot and does not maintain a duplicate ActiveSurvivorCount. See [[../Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]].
