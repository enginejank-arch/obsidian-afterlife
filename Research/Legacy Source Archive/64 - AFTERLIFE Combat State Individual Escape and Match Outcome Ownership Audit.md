# 64 - AFTERLIFE Combat State Individual Escape and Match Outcome Ownership Audit

**Date:** 2026-12-26  
**Mode:** Static source audit and combat/participant-state contract design.  
**Execution boundary:** No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Why this task is next

The threat ability and map objective designs require a single owner for damage, downed/revive, elimination and individual escape. Current source has MatchService and ObjectiveService but no tracked CombatService or SurvivorStateService. Without this layer, threat effects and objective completion cannot produce one canonical participant outcome state.

## 2. Static source findings

Inspected:
- `src/server/Services/MatchService.lua`
- `src/server/Services/ObjectiveService.lua`
- `src/server/Services/MatchRuntimeService.lua`

### 2.1 ObjectiveService final escape is a team-level boolean

Current ObjectiveService sets `FinalEscapeComplete = true` when an objective marked IsFinalEscape reaches Completed. Its `GetOutcomeSnapshot` returns only `SurvivorEscapeComplete`. It does not record individual escaped UserIds, escape operation IDs or per-player extraction state. The contract describes CompleteEscape(player), but current source does not implement it.

Current MatchService resolves SurvivorVictory when that boolean becomes true. This means the current source boundary treats final objective completion as team victory, not a validated per-player escape sequence.

### 2.2 Active survivor count has no single canonical owner

MatchService initializes ActiveSurvivorCount from role assignment and decrements it on survivor PlayerRemoving. It then optionally reads outcomeSnapshot.ActiveSurvivorCount, but current ObjectiveService does not return that field.

The active survivor count is therefore maintained as a mutable MatchService counter rather than derived from one participant-state owner. There is no CombatService to report downed, revived or eliminated participants.

### 2.3 Combat state is not represented

The inspected MatchService/ObjectiveService source does not provide health, damage, downed, revive, status-effect, individual escape or rejoin state ownership. ThreatService remains a contract-only design system. A direct Warden attack or environmental disaster effect therefore has no complete canonical participant-state boundary in the tracked source.

### 2.4 Reward resolution is still before immutable result finalization

MatchService currently calls RewardService:AwardMatchRewards with a mutable snapshot/outcome before setting the final Outcome and Results phase. Research/59 documents the missing immutable result/outbox boundary. This audit adds that participant-state snapshots must be finalized before result construction.

## 3. New proposed ownership contract

The vault now contains a new proposed `CombatService and SurvivorStateService` contract.

- CombatService owns health, damage, downed state, revive, status effects and combat resolution.
- SurvivorStateService owns per-player participation states: Admitted, Active, Downed, Revived, Escaped, Eliminated, Disconnected, ReconnectPending and MatchComplete.
- ObjectiveService owns graph progress and extraction-system readiness only.
- EscapeCoordinator validates the individual world extraction interaction and records the player as Escaped.
- ThreatService and map hazard adapters request damage/effects through CombatService.
- MatchService queries one canonical participant outcome snapshot and owns the final winner.
- MatchResultsService records each participant's immutable role/outcome from the canonical state snapshot.

No service edits another service's internal tables.

## 4. Individual escape model

The final extraction objective and individual survivor escape are separate facts.

1. ObjectiveService completes the final objective/extraction-system activation.
2. EscapeCoordinator validates player identity, roster membership, role, current phase, participant state, server-owned extraction region, distance/line-of-sight and required conditions.
3. SurvivorStateService records the same stable EscapeOperationId exactly once.
4. MatchService evaluates SurvivorVictoryPolicy using escaped, active, downed, eliminated and disconnected participant counts.
5. MatchResultsService snapshots each participant's own outcome.

The policy for whether one, all or a threshold of survivors must escape remains open. The contract defines an interface instead of inventing a winner rule.

## 5. Combat/effect transaction rules

- Every damage/status effect uses stable EffectId and canonical payload fingerprint.
- Same EffectId/same payload returns original outcome; changed payload conflicts.
- Only server-owned threat or map effect adapters may request damage.
- Validate MatchId, map version, phase, source identity, target state, range, occlusion, immunity, cooldown, effect stacking and spawn/extraction/objective protection.
- Clients cannot submit damage, hit result, target winner or status-effect outcome.
- Overlapping control effects require deterministic caps/priority; no permanent stun/slow lock.
- Downed/revive state, if included in V1, needs clear cues, bounded recovery, interruption semantics and no mandatory voice-chat dependency.
- Numeric health, damage, revive, bleed-out and status duration remain unapproved.

## 6. Disconnect and rejoin

Disconnect is not automatically the same as damage or elimination. SurvivorStateService records Disconnected; the approved policy decides whether the player is terminal, reconnectable or pending. Rejoin must use the same MatchId/TransferId and cannot restore a participant already Escaped or Eliminated. Threat disconnect remains governed by the approved DisconnectPolicy.

MatchService must derive active survivor counts from SurvivorStateService, not event listener order or duplicate mutable counters.

## 7. Current platform security relevance

Roblox's client-server boundary guidance requires server-side permission, type/value validation and rate limiting for every client-triggered interaction. This applies to attacks, revive prompts, extraction, traps, resource pickups and ProximityPrompts.

Source:
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/security-tactics

## 8. Remaining P0/P1 work

P0:
1. Complete profile lease fencing, ordered queue, durable reward outbox and shutdown drain.
2. Finalize MatchBackend/MatchRecordRepository single writer and transfer recovery.
3. Complete immutable result/reward/return API tuples and pre-start roster-loss policy.
4. Approve RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy.

P1:
1. Author CombatService and SurvivorStateService source designs/tuples.
2. Reconcile ThreatService ability effects with CombatService.
3. Reconcile ObjectiveService final extraction with EscapeCoordinator.
4. Define downed/revive/elimination and reconnect policy.
5. Complete map hazard effects, client combat HUD and accessibility cues.
6. Complete content catalogs and numeric balance.

## 9. Later ideas

- Participant timeline: active → downed → revived → escaped/eliminated.
- Rescue contribution recap that avoids rewarding intentional downing.
- Threat telegraph/counterplay timeline.
- Individual escape records and partial survivor victory policy.
- Reconnect recovery that preserves the original match identity.
- Spectator-safe health/status summaries.
- Accessibility equivalents for damage, downed and revive cues.

## 10. Status truth

Updated ObjectiveService and MatchService contracts and created a proposed CombatService/SurvivorStateService contract. Search of current game source returned no CombatService, SurvivorStateService or HealthService module. No Lua source changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
