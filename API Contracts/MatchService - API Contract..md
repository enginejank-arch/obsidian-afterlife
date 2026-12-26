AFTERLIFE — MatchService API Contract

Module: MatchService.lua
System: Multiplayer Foundation
Version: 1.0
Status: Source-authored module exists; static review in progress; MatchPlace integration incomplete
Depends on: MultiplayerConfig.lua, RoleService.lua, MapLoader.lua, ObjectiveService.lua, RewardService.lua, DisconnectPolicy (injected function), Players

---

1. Purpose

"MatchService" manages the authoritative lifecycle of an AFTERLIFE match.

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

---

2. Match Phases

The initial match lifecycle is:

"Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning"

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

Required dependencies in the current source:

- "Players"
- "Config"
- "RoleService"
- "MapLoader"
- "ObjectiveService"
- "RewardService"
- "DisconnectPolicy" (function)

Optional dependency:
- "Clock" (defaults to os.time)

RoleHistoryStore is injected into RoleService; it is not directly injected into MatchService.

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
- MapId.
- Authoritative roster.
- Prepared match information.
- Valid role assignments.

Requirements:

1. Validate match data.
2. Validate roster size.
3. Validate unique UserIds.
4. Validate map identifier.
5. Confirm exactly one threat.
6. Confirm all remaining players are survivors.
7. Initialize match state.
8. Initialize timers.
9. Enter the Lobby phase.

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

Begins the Preparation phase.

Requirements:

- Match initialization must have succeeded.
- Required players must be present.
- Role assignments must be finalized.
- Required map systems must be ready.
- Match timers must be initialized.

Preparation must transition to Active when its server timer expires.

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
- [x] MatchService source module authored (not runtime-verified).
- [x] Match phase state machine source-authored (integration and policy reconciliation incomplete).
- [x] Phase timer source-authored (operational behavior unverified).
- [~] ObjectiveService source integration exists; trusted interaction adapters and phase gates remain incomplete.
- [~] RoleService source integration exists; durable claim recovery and MatchPlace composition remain incomplete.
- [ ] Disconnect policy finalized.
- [~] Basic escape and survivor-count outcome paths source-authored; incapacitation and full map outcome policies remain incomplete.
- [~] RewardService call path source-authored; durable settlement recovery and return flow remain incomplete.
- [ ] Future verification gate — not authorized or performed.
- [ ] Approved for production.

Important: MatchService.lua exists as committed source. This contract does not claim runtime integration, Studio execution, operational readiness, or production verification. No tests were run.

---

AFTERLIFE — Multiplayer Foundation

## 18. Source reconciliation and lifecycle hardening — Wave 29 (2026-12-26)

Reviewed current game main source:
- MatchService.lua blob `81c9bb8f67cd159eed530d6d357f818d2c0f76f6`
- MatchRuntimeService.lua blob `f5f758f3478aa0b71145fe420d28b94d79080246`
- RoleService.lua blob `4066f18cebda284f7454a3d0e035ac3d2450052f`
- RoleHistoryStore.lua blob `7115464b6ed993e3a9017a5c3a8e4db6b6771857`
- MapLoader.lua blob `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`
- ObjectiveService.lua blob `6cf58331294e03b98fd484dea1b0fa542c2a438e`
- RewardService.lua blob `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`
- MultiplayerConfig.lua blob `3cacff933d2cc41a58e73092adb052ab102d9a58`

### Implemented source behavior (not operationally verified)

MatchService source validates a Completed transfer record, roster size, unique roster identities, and live Player presence; loads map content; initializes objectives; obtains persistent fair role selection; sets objective roster; requires exactly one Threat; owns phase timers; evaluates escape/survivor-count outcomes; calls RewardService before Results; and cleans objectives, roles, role-history selection, and map state on normal closure.

The previous contract understated source status. MatchService is authored and has direct source integrations with RoleService, MapLoader, ObjectiveService, and RewardService. Those source-level integrations do not mean MatchPlaceBootstrap composes the graph or that it has been operationally verified.

### New/refined findings

**MATCH-008 — InitializeMatch continuation after Destroy.** RoleService:AssignRoles can yield during persistent reads, claim writes, and retry waits. MatchService checks _destroyed only at method entry. Destroy during that yield does not invalidate the continuation, which can still write self._match after teardown. Require service-generation and operation-token fencing plus post-yield ownership checks.

**MATCH-009 — ResolveMatch post-yield settlement ownership.** ResolveMatch yields through AwardMatchRewards and then writes Outcome/phase without revalidating the service generation and exact match aggregate. Destroy clears self._match. Capture MatchId, aggregate reference, and generation before settlement; revalidate after return; keep durable settlement state outside the in-memory aggregate.

**MATCH-010 / MATCH-018 — Public phase bypass and missing terminal cause.** SetPhase is public and the transition table allows direct Results transitions from nonterminal phases. This bypasses ResolveMatch and RewardService, with no outcome/reason envelope. Ordinary advancement should be internal; all terminal transitions should use one typed outcome/abort command.

**MATCH-011 / MATCH-017 — Cleanup false-completion.** _cleanupMatch sets _cleaned before confirming ObjectiveService clear, local role clear, durable role-selection finalization, and map destruction. pcall results are discarded, so a failed operation is hidden and subsequent cleanup is suppressed. Use per-resource idempotent outcomes and retry ownership; report unresolved cleanup explicitly.

**MATCH-012 — Runtime startup worker outlives Destroy.** MatchRuntimeService spawns an asynchronous worker. Destroy disconnects listeners but does not invalidate the worker; after a yielding InitializeMatch/StartMatch it can still mutate flags, schedule retries, or reject players. Add a runtime generation and revalidate after every yielding call and before every side effect.

**MATCH-013 — Setup-time roster disconnect gap.** MatchRuntimeService forwards PlayerRemoving only after _started. RoleService validates Player instances before persistent selection yields but does not revalidate exact instance/parent membership afterward. Define setup roster fencing and owner-approved abort/rejoin behavior before Preparation.

**MATCH-014 — Objective mutations lack a phase gate.** ObjectiveService validates player, roster, role, objective state, interaction ID, and progress but does not enforce match phase. Add server-owned phase/action policy at the service or trusted adapter boundary; never rely on client UI visibility.

**MATCH-015 — Outcome participant-state contract is incomplete.** MatchService optionally reads ActiveSurvivorCount from ObjectiveService:GetOutcomeSnapshot, but ObjectiveService currently returns only SurvivorEscapeComplete. MatchService's local count changes on Survivor PlayerRemoving; no integrated PlayerCondition/incapacitation source updates it. Define one authoritative participant model for Connected, Disconnected, Downed, Eliminated, Escaped, and Rejoining.

**MATCH-016 — Reward retry exhaustion has no durable owner.** Reward failures stop the phase timer and retry in memory. At MaxAttempts the service emits RewardRecoveryExhausted but leaves the pending outcome unresolved. Process shutdown loses the retry owner. Persist an immutable outcome/settlement manifest and discover pending per-user grants through a recovery worker.

### Cross-service invariants

1. Stale operations never mutate a destroyed or superseded match aggregate.
2. Every dependency operation is fenced by MatchId and service generation.
3. Only one terminal outcome envelope is committed for a MatchId.
4. Reward settlement is separate from outcome determination and phase timers.
5. Every per-user grant is idempotent and bound to a canonical immutable grant payload/revision.
6. Pending settlement remains discoverable after process restart.
7. Cleanup reports local resource release separately from durable finalization.
8. Objective progress is legal only in explicitly allowed authoritative phases.
9. Player departure during setup is resolved before Preparation.
10. Role-history finalization is distinct from clearing in-memory role maps.
11. Shutdown reports pending settlement and cleanup obligations truthfully.
12. Client notifications and snapshots are projections, never authority.

### Proposed aggregate state model

```mermaid
stateDiagram-v2
  [*] --> Admitting
  Admitting --> Initializing: roster + profiles complete
  Initializing --> Ready: map + objectives + roles committed
  Initializing --> Aborting: setup failure or roster invalidated
  Ready --> Preparation: StartMatch
  Preparation --> Active
  Active --> Escalation
  Escalation --> FinalObjective
  FinalObjective --> OutcomePending
  Active --> OutcomePending: terminal condition
  Escalation --> OutcomePending: terminal condition
  OutcomePending --> Settling
  Settling --> Results: all required grants confirmed
  Settling --> SettlementPending: retry/deadline exhausted
  SettlementPending --> Settling: recovery resumes
  Results --> Returning
  Returning --> Closed
  Aborting --> CleanupPending
  Closed --> CleanupPending
  CleanupPending --> Cleaned
```

This is proposed architecture, not current implementation. Owner decisions remain required for draw/invalid match, disconnect/rejoin, shutdown during active play, reward deadlines, and return-to-lobby failure.

### Proposed future API surface (design only)

- `InitializeMatch(matchRecord, operationToken)`
- `StartMatch(expectedMatchId, expectedGeneration)`
- `AdvancePhase(expectedMatchId, expectedGeneration, phaseCause)` — internal-only.
- `CommitOutcome(expectedMatchId, expectedGeneration, outcomeEnvelope)`
- `GetMatchSnapshot()` — immutable, versioned safe snapshot.
- `GetSettlementStatus(matchId)` — operator-safe status without player secrets.
- `BeginShutdown(deadline, reason)` — stop new work and return structured cleanup/settlement status.
- `Destroy()` — idempotent local release; never claims durable recovery succeeded unless confirmed.

These names are proposals, not existing APIs.

### Future verification gates (not authorized)

When verification is later authorized, release evidence should cover stale initialization and reward continuations, duplicate terminal commits, public phase bypass, partial cleanup failures, setup-time disconnects, objective phase gating, retry exhaustion/restart recovery, and idempotent role-history finalization. No tests were run or added in this wave.

No game source changed. No implementation, Studio execution, runtime simulation, publishing, deployment, or human playtesting occurred. V1 remains incomplete, not integrated, operationally unverified, and not monetized.
