Ruined Season — MatchService API Contract

Module: MatchService.lua
System: Multiplayer Foundation
Version: 1.1
Status: Proposed contract — aligned with MatchPlace arrival and bootstrap design; implementation pending
Depends on: MultiplayerConfig.lua, RoleService.lua, MapLoader.lua

---

1. Purpose

"MatchService" manages the authoritative lifecycle of a Ruined Season match.

It controls:

- Match initialization.
- Match phases.
- Preparation countdown.
- Active survival phase.
- Escalation.
- Final objectives.
- Match timers.
- Win/loss evaluation.
- Results.
- Match cleanup.

The server is the sole authority over match state and outcomes.

MatchService does not own lobby transfer state or destination admission. MatchPlaceBootstrap and MatchArrivalService must validate the roster and durable transfer completion before MatchService initializes.

---

2. Match Phases

The initial match lifecycle is:

"Lobby → LoadingMap → Preparation → Active → Escalation → FinalObjective → Results → Returning"

Lobby

- Players arrive in the reserved match server.
- Incoming transfers are validated.
- The authoritative roster is assembled.

Preparation

- Initial match setup occurs.
- Players receive time to prepare.
- Initial duration: 60–90 seconds.

Active

- Survivors gather resources.
- Players explore and complete objectives.
- The threat uses its abilities.
- Day/night and environmental systems operate.

Escalation

- Danger increases.
- Threat pressure increases.
- Environmental hazards may intensify.
- Players receive stronger survival challenges.

FinalObjective

- Survivors attempt the final escape objective.
- The threat attempts to prevent completion.

Results

- Determine and record the match outcome.
- Calculate eligible rewards.
- Display results.

Returning

- Coordinate players returning to the Waiting Room.
- Clean up temporary match state.

---

3. Match Duration

Initial balancing targets:

Setting| Initial target
Preparation| 60–90 seconds
Main match| 15–22 minutes

Exact phase transitions and timer values must be configurable.

Timers must use server-authoritative time.

Client countdown displays are informational only.

Clients must never determine when a phase ends.

---

4. Match Ownership

MatchService owns:

- Match state.
- Match phases.
- Match timers.
- Match transitions.
- Match outcome evaluation.
- Match lifecycle coordination.

Other services own their respective gameplay systems.

RoleService owns role assignments.

InventoryService owns inventory.

ResourceService owns resource collection.

ObjectiveService owns objectives.

RewardService owns reward calculations and delivery.

ThreatService coordinates threat-specific gameplay.

MatchService must not duplicate those systems' responsibilities.

---

5. Constructor

"MatchService.new(dependencies)"

Required dependencies:

- "Players"
- "Config"
- "RoleService"
- "MapLoader"

Additional gameplay services may be injected as implementation progresses.

Requirements:

- Validate dependencies.
- Validate configuration.
- Use server-authoritative time.
- Prevent duplicate match initialization.
- Avoid global state through "_G".

---

6. Match Initialization

"InitializeMatch(matchData)"

Initializes a match after incoming players and transfer information have been validated.

Required information:

- MatchId.
- TransferId.
- MapId.
- Authoritative roster of admitted Player instances and UserIds.
- Durable transfer-completion confirmation.
- Supported schema/configuration version.

Role assignments are generated and validated through RoleService after the admitted roster is accepted; callers must not supply client-controlled roles.

Requirements:

1. Validate match data and durable transfer-completion confirmation.
2. Validate that every roster Player is connected and was admitted by MatchArrivalService.
3. Validate the approved minimum composition: at least one Survivor and one human-controlled map Threat Controller. For larger rosters, apply only a separately approved role-distribution policy; do not treat legacy 8–12 bounds as approved.
4. Validate unique UserIds.
5. Validate the map identifier.
6. Call RoleService:AssignRoles(players, mapId, matchId).
7. Validate the returned assignments satisfy the approved role-distribution policy. The 1+1 floor requires one Survivor and one human-controlled controller; larger-roster role counts remain unspecified until separately approved.
8. Reject initialization if RoleService returns an incomplete, duplicate or conflicting assignment.
9. Initialize match state and timers.
10. Enter the Lobby phase.

The match must not begin with an incomplete or invalid roster.

---

7. Phase Transitions

"SetPhase(nextPhase)"

Changes the authoritative match phase.

Requirements:

- Validate the current phase.
- Validate the requested next phase.
- Reject invalid transitions.
- Prevent duplicate transition effects.
- Record transition time.
- Notify subscribed server systems.

The phase sequence must not be controlled by client requests.

---

8. Match Start

"StartMatch()"

Begins map loading and then the Preparation phase.

Requirements:

- Match initialization must have succeeded.
- Required players must be present and admitted.
- Role assignments must be finalized.
- The selected map must be loaded through the shared MapLoader contract.
- Required map systems must report ready.
- Match timers must be initialized.

The phase transitions from Lobby to LoadingMap, then to Preparation only after successful map readiness. Preparation transitions to Active when its server timer expires.

MapLoader's API is defined in [[MapLoader - API Contract]].

---

9. Match Timers

The service must support:

- Preparation timer.
- Active survival timer.
- Escalation timer.
- Final objective timer.

Requirements:

- Server-authoritative timing.
- No client-controlled timer changes.
- Safe handling of delayed callbacks.
- No duplicate phase transitions.
- Timer cleanup on match termination.

Exact phase durations remain configurable and subject to playtesting.

---

10. Win and Loss Conditions

Survivor Victory

Survivors win by completing the map's final escape objective.

Examples:

- Forgotten Valley: Complete evacuation.
- Hollow Forest: Complete the forest escape objective.

Threat Victory

The threat wins by preventing successful escape before the match ends or when all survivors become incapacitated.

Eliminating every survivor is not required if the objective or timer has already established a threat victory.

Draw or Invalid Match

A separate outcome may be required for server failure, invalid match initialization, or other exceptional conditions.

These cases must not be misreported as normal survivor or threat victories.

---

11. Outcome Evaluation

"EvaluateMatchOutcome()"

Determines whether a match has reached a terminal condition.

Requirements:

- Use authoritative server state.
- Verify objective completion.
- Verify remaining survivor eligibility.
- Verify timer expiration.
- Prevent contradictory outcomes.
- Prevent duplicate results.

Only one terminal outcome may be committed.

---

12. Results

"ResolveMatch(outcome)"

Finalizes the match.

Requirements:

- Validate the outcome.
- Stop active timers.
- Prevent further normal gameplay actions.
- Notify RewardService.
- Record match results.
- Enter Results phase.
- Begin return coordination when appropriate.

Reward calculation must not be duplicated by MatchService.

---

13. Disconnect Handling

MatchService must account for:

- Threat disconnection.
- Survivor disconnection.
- Multiple survivor disconnections.
- Temporary network interruption.
- Match server shutdown.

The exact replacement, AI fallback, or match termination policy must be separately finalized.

The initial design prioritizes player-controlled threats. AI threat fallback remains an optional future feature pending a final design decision.

A disconnected player must not remain eligible for an outcome calculation unless the match rules explicitly allow it.

---

14. Public API

Required functions:

- "InitializeMatch(matchData)"
- "StartMatch()"
- "SetPhase(nextPhase)"
- "GetPhase()"
- "GetMatchSnapshot()"
- "EvaluateMatchOutcome()"
- "ResolveMatch(outcome)"
- "HandlePlayerRemoving(player)"
- "Destroy()"

Returned snapshots must be safe copies.

Internal match state must not be exposed for external mutation.

---

15. Security Requirements

- Server owns all match state.
- Server owns all timers.
- Server determines phase transitions.
- Server determines outcomes.
- Clients cannot declare victory.
- Clients cannot alter match duration.
- Clients cannot change roles.
- Clients cannot complete objectives through unvalidated requests.
- Duplicate result submission must be rejected.

---

16. Testing Requirements

Test at minimum:

- Valid match initialization.
- Invalid roster rejection.
- Invalid map rejection.
- Missing threat rejection.
- Multiple threat rejection.
- Preparation start.
- Preparation timer expiration.
- Active phase transition.
- Escalation transition.
- Final objective transition.
- Survivor victory.
- Threat victory.
- Timer expiration.
- All survivors incapacitated.
- Duplicate outcome prevention.
- Threat disconnect.
- Survivor disconnect.
- Match cleanup.
- Safe match snapshots.
- Timer cleanup.
- Invalid phase transition rejection.

---

17. Implementation Status

- [x] API contract documented.
- [x] Destination admission/transfer-completion preconditions aligned.
- [x] RoleService ownership and circular dependency removed.
- [x] MapLoader dependency and phase integration specified.
- [ ] MatchService module authored.
- [ ] Match state machine implemented.
- [ ] Phase timers implemented.
- [ ] ObjectiveService integration completed.
- [ ] RoleService integration completed.
- [ ] Disconnect policy finalized.
- [ ] Victory conditions implemented.
- [ ] Results integration completed.
- [ ] Multiplayer tests completed.
- [ ] Approved for production.

Important: This is a proposed API contract. It does not claim that MatchService.lua exists or has been implemented or tested.

---

Ruined Season — Multiplayer Foundation

---

## Readiness integration addendum — proposed contract 1.2

MatchService is the sole owner of the match phase state machine and must consume the shared protocol in [[Match Gameplay Integration and Readiness Contract]].

Before transitioning from LoadingMap to Preparation, MatchService must:
1. Freeze the admitted roster revision and construct the immutable server-only match context.
2. Require MapLoader Ready for the exact MatchId, MapId, MapVersion and context revision.
3. Require RoleService finalization for the exact roster revision and approved role policy; enforce the 1+1 minimum and do not hardcode a larger-roster controller count.
4. Require each required domain service to acknowledge Ready for the same context revision.
5. Reject stale, missing, malformed or conflicting readiness snapshots.
6. Keep Pending initialization in LoadingMap; route definitive failure to the abort/recovery path.
7. Record the readiness summary and stable failure reason in the match incident context.

MatchService must not directly mutate service-owned tables to force readiness. A client response, successful map clone, or elapsed timeout is not a readiness acknowledgement.

Results must be immutable once terminally committed. RewardService consumes the finalized result through its public API; MatchService does not directly grant persistent currency or paid entitlements.

No source implementation or verification was performed.


---

## Combat and individual participant outcome source alignment — proposed revision 1.3

Static source review shows the current MatchService maintains ActiveSurvivorCount as a mutable counter and decrements it on PlayerRemoving. Current ObjectiveService:GetOutcomeSnapshot returns only SurvivorEscapeComplete; it does not provide ActiveSurvivorCount or per-player escaped/eliminated state. The source therefore has no single participant-state owner.

Required dependency:
- Inject SurvivorStateService for roster-scoped Active/Escaped/Eliminated/Disconnected state; Downed is an optional deferred extension under OD-024/042, not a V1 state requirement.
- Inject CombatService for server-authoritative health/damage/status effects; downed/revive remains optional/unapproved under OD-024/042 and is not a V1 requirement.
- MatchService queries one canonical participant outcome snapshot and derives terminal conditions; it does not duplicate active survivor counts.
- ThreatService and map hazard adapters request effects through CombatService.
- ObjectiveService only reports objective graph/extraction readiness.
- EscapeCoordinator records individual escapes; the final objective completing does not itself award all survivors a win.

The current source resolves SurvivorVictory when ObjectiveService reports FinalEscapeComplete. That must be reconciled with individual escape registration and the approved SurvivorVictoryPolicy before V1 integration.

No numeric health/damage/revive values or one/all/threshold escape policy are approved here.


---

## Exact policy dependencies and terminal outcome tuple — proposed revision 1.4 — 2026-12-26

MatchService must receive explicit versioned SurvivorVictoryPolicy and DisconnectPolicy. It must not embed hidden thresholds or duplicate participant state. MatchService owns phase and final outcome authority; SurvivorStateService owns participant states; EscapeCoordinator records individual escape; ObjectiveService only reports extraction readiness.

Policy tuple:
- SurvivorVictoryPolicy.Evaluate(snapshot, policyVersion) -> decision, reason, policyVersion.
- DisconnectPolicy.Evaluate(snapshot, disconnectEvent, policyVersion) -> action, participantState, matchState, graceDeadlineOrNil, reason.

Decision statuses: Continue, SurvivorVictory, ThreatVictory, Pending, AbortedNoContest. Pending disconnect or infrastructure recovery blocks finalization. AtLeastOneEscaped is provisional; first escape does not mark others escaped. Finalize only when remaining participants are terminal, deadline resolves or threat forfeit occurs.


---

## Immutable result finalization source alignment — proposed revision 1.5 — 2026-12-26

Current ResolveMatch calls AwardMatchRewards before setting Outcome or transitioning to Results, using a mutable snapshot. Research/88 replaces this with:
1. canonical participant snapshot and policy decision;
2. MatchResultsService builds immutable Result + versioned RewardPlan;
3. MatchResultsRepository atomically finalizes Result + RewardPlan;
4. only Finalized/AlreadyFinalized allows MatchService to commit Outcome and enter Results;
5. RewardService applies grants asynchronously from the durable ledger;
6. ReturnToHubCoordinator creates per-player durable return obligations.

MatchService must not wait for profile balance application before result durability, and must not enter Results while Result/RewardPlan is only Pending. It must not grant currency directly or recalculate a mutable snapshot on retries.


---

## MatchPlace constructor and policy-shape source reconciliation — proposed revision 1.6

**Status:** High-level policy approved under OD-020–OD-024 and OD-012–OD-017; exact interface/phase tuple remains open.

Current source MatchService.new requires Players, Config, RoleService, MapLoader, ObjectiveService, RewardService and a DisconnectPolicy function. Later contract revisions describe versioned DisconnectPolicy and SurvivorVictoryPolicy objects. The function and object shapes are incompatible and must not be mixed or silently adapted.

Before implementation, approve one exact policy interface and update source/contract together. MatchService remains the sole match phase and winner authority; SurvivorStateService owns per-player state; EscapeCoordinator owns individual escape recording; ObjectiveService reports extraction readiness only.

The current MatchService constructor also has no direct CombatService, ThreatService, InventoryService, ResourceService, CraftingService or ShelterService dependencies. Those systems must be integrated through explicit public APIs/readiness adapters, not by adding duplicate mutable state inside MatchService.

Current source ResolveMatch calls legacy RewardService.AwardMatchRewards with a mutable MatchService snapshot. The immutable Result + RewardPlan + durable outbox flow in later contracts is a separate target design and is not implemented by the current method.


---

## Immutable result finalization source reconciliation — proposed revision 1.7

**Status:** Result/reward durability policy approved under OD-012–017; exact Finalizing phase exposure and interface tuple remain open.

Current source ResolveMatch calls legacy AwardMatchRewards before committing Outcome/Results. The target contract is:
- Freeze one terminal candidate and locked roster revision.
- Call MatchResultsService.FinalizeResult(candidate, rewardDefinitionVersion).
- Commit Match.Outcome and transition to Results only after Finalized/AlreadyFinalized.
- Pending/Unavailable remains in a recoverable Finalizing state and retries the same ResultId/fingerprint.
- Conflict/Invalid enters RecoveryRequired; never invent a new outcome or ResultId.
- RewardService drains the durable GrantDeliveryLedger asynchronously after Result + RewardPlan is durable.

Whether Finalizing is a public MatchService phase or an internal substate requires owner approval. MatchService remains the only phase/winner authority.

See [[../Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]].


---

## Canonical participant outcome and policy input — proposed revision 1.8

**Status:** High-level participant outcome/disconnect policy approved under OD-020–024/042; exact team threshold, deadline values and policy interface tuple remain open.

MatchService must consume SurvivorStateService.GetOutcomeSnapshot as the canonical roster participant state. It must not maintain a duplicate ActiveSurvivorCount or infer all survivor escapes from ObjectiveService.FinalEscapeComplete.

SurvivorVictoryPolicy.Evaluate(snapshot, policyVersion) and DisconnectPolicy.Evaluate(snapshot, disconnectEvent, policyVersion) are explicit versioned dependencies. Pending disconnect/infrastructure recovery blocks result finalization. OD-020/021 approve separate individual escape and canonical participant-snapshot team evaluation; disconnected Survivors remain Pending rather than automatically Escaped/Eliminated. OD-022/023 approve Threat Controller grace/forfeit and fresh Survivor MatchReconnect. Exact team threshold/deadline values remain TBD.

See [[../Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]].


---

## Source reconciliation addendum — 2026-12-26 (static review)

This addendum records the current `enginejank-arch/Afterlife` source behavior. It does not mark the module implemented to the complete target contract, tested, or production-ready.

### Exact constructor dependencies

Current source requires:
- Players
- Config
- RoleService
- MapLoader
- ObjectiveService
- RewardService
- DisconnectPolicy (required function; no approved implementation is tracked)
- optional Clock

The constructor subscribes to ObjectiveService.ObjectiveChanged and validates Config before returning.

### Exact initialization contract

`InitializeMatch(matchRecord)` currently requires State=`Completed`, MatchId, MapId, RosterUserIds and Roster. Each roster entry requires unique UserId and positive integer JoinedAt. Every player must already be present in Players. The method loads the map, initializes objectives, assigns roles, sets the objective roster and validates exactly one threat before storing the runtime match in phase `Lobby`.

Map loading is performed before the in-memory phase graph begins; there is no source `LoadingMap` phase. The MapLoader call is currently `LoadMap(MapId, MatchId)` without MapVersion.

### Exact phase graph

`Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning → Closed`, with direct Results transitions allowed from Lobby, Preparation, Active, Escalation and FinalObjective. Timers use a generation counter to ignore stale callbacks.

### Result and reward ownership boundary

Current source calls `RewardService:AwardMatchRewards(MatchId, Outcome, mutableSnapshot)` before setting Outcome and entering Results. It retries using Config.RewardRecovery and emits RewardRecoveryExhausted after the configured attempts, leaving the match unresolved. This is legacy source behavior, not the target V1 durability design.

Target V1 contract: commit one immutable result and versioned reward plan through MatchResultsRepository before asynchronous per-player grant delivery. MatchService must not own durable grant retries or use a mutable snapshot as the durable reward authority. GrantDeliveryLedger and ReturnLedger remain owned by the canonical result aggregate.

### Disconnect and cleanup behavior

- Threat PlayerRemoving invokes the required DisconnectPolicy with MatchId, UserId and current Phase; missing/throwing/invalid policy returns ThreatDisconnectPolicyFailed.
- Survivor PlayerRemoving immediately decrements ActiveSurvivorCount and reevaluates outcome; this module has no reconnect restoration path.
- Normal Closed cleanup clears objectives, clears assignments, finalizes role history and destroys the map.
- Destroy during an active match clears objectives/assignments and destroys the map but deliberately does not finalize role history. Interrupted-match classification and fairness-history recovery remain unspecified; no source implementation is present.
- Returning is a timed phase only; per-player return transport and lobby-side arrival verification belong to ReturnTransferBackend and ReturnArrivalService.

### Approved policy boundaries and remaining parameters

OD-020/021 approve separate individual escape and canonical participant-snapshot team evaluation; disconnected Survivors remain Pending rather than automatically Escaped/Eliminated. OD-022/023 approve Threat Controller grace/pause then explicit forfeit without AI replacement, and fresh server-verified Survivor MatchReconnect under a valid profile lease with terminal outcomes irreversible. OD-024/042 keep downed/revive optional/unapproved until a full state machine is designed and its UI hidden/disabled. OD-012–017 approve durable reward/result/return ownership and independent per-player returns. Interrupted-match classification, fairness-history recovery, exact reward eligibility/amounts, result retention, fallback destination and numeric retry/grace values remain unspecified.

### Required dependency order

MatchPlaceBootstrap must construct and subscribe the profile-session, reward-dispatch and runtime lifecycle consumers before MatchArrivalService starts. MatchService may initialize only after verified roster admission, profile readiness and a validated immutable map/content context. Result persistence and return transport are separate dependencies, not responsibilities inferred from this module's current timer phases.

**Status:** Source behavior documented; high-level policy approved under OD-012–017/020–024/042/060/064. Target V1 integration, exact tuple/parameter reconciliation and verification remain outstanding. No source code or tests changed.


## OD policy crosswalk — approved match outcome and result boundary — 27 December 2026

OD-013–OD-014 and OD-020–OD-023/OD-042 approve the match outcome boundaries: individual Survivor escape is separately recorded; team victory is evaluated from the canonical participant snapshot under an explicit team rule; disconnect does not automatically imply escape or elimination; Survivor rejoin requires fresh server-verified admission and a valid lease; Threat Controller disconnect follows grace then explicit forfeit without automatic AI replacement; OD-024/042 keep downed/revive optional/unapproved until a full state machine is designed and keep its UI hidden/disabled. Result + complete RewardPlan + per-player return obligations are durably owned by MatchResultsRepository; return can proceed without waiting for every grant to apply. Exact phase/API tuple and participant deadline values remain contract/design work; downed/revive is not a V1 requirement and remains deferred.
