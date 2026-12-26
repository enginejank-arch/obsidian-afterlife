# AFTERLIFE — MatchService API Contract v1.1

Status: Initial phase-machine source committed; gameplay dependencies and runtime integration pending.

## Ownership

MatchService owns authoritative match phases, phase timers, terminal outcome commitment, and disconnect policy routing. RoleService, MapLoader, ObjectiveService, and RewardService retain their own responsibilities.

## Phases

Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning → Closed

- Preparation timer: 75 seconds (provisional).
- Active timer: 720 seconds (provisional).
- Escalation timer: 180 seconds (provisional).
- FinalObjective timer: 180 seconds (provisional).
- Results: 15 seconds (provisional).
- Returning: 10 seconds (provisional).

The initial main-match target is approximately 18 minutes excluding preparation/results/return. All values are centralized in MultiplayerConfig and remain provisional until approved.

## Initialization requirements

InitializeMatch accepts a durable completed MatchBackend record. It validates exact roster equality, unique UserIds, selected map, all connected Players, and verified JoinedAt/JoinOrder metadata. It then:
1. Loads the server-owned map through MapLoader.
2. Initializes ObjectiveService.
3. Assigns roles through RoleService and atomic RoleHistoryStore.
4. Validates exactly one threat and all other players as survivors.
5. Creates the authoritative match state.

Any initialization failure must clean up already-created map/objective/role state.

## Timer rules

- Timers are server-owned.
- Each timer captures a generation token and MatchId.
- A stale delayed callback cannot transition a later phase.
- Timers are invalidated on phase change and match destruction.
- Client countdowns are informational only.

## Outcome rules

- SurvivorVictory requires ObjectiveService to report authoritative escape completion.
- ThreatVictory occurs when no active survivors remain or the final objective timer expires.
- Draw and InvalidMatch are exceptional outcomes.
- RewardService must durably acknowledge an idempotent reward grant before Results is entered.
- One pending outcome is locked while reward persistence is retried.
- Reward retries are bounded by MultiplayerConfig.RewardRecovery.
- A terminal outcome cannot be replaced by a conflicting outcome.

## Disconnect policy

Threat disconnect behavior remains an owner decision. MatchService requires a DisconnectPolicy dependency and does not silently choose AI replacement, survivor victory, threat victory, or draw. Survivor disconnects reduce active survivor count.

## Required API

- InitializeMatch(matchRecord)
- StartMatch()
- SetPhase(nextPhase)
- GetPhase()
- GetMatchSnapshot()
- EvaluateMatchOutcome()
- ResolveMatch(outcome)
- HandlePlayerRemoving(player)
- Destroy()

## Current implementation

src/server/Services/MatchService.lua contains the initial state machine, timers, outcome provider interface, and required disconnect-policy injection.

## Remaining production dependencies

- ObjectiveService with GetOutcomeSnapshot and ClearObjectives.
- RewardService with idempotent AwardMatchRewards.
- Actual map templates and map-specific objective definitions.
- MatchPlace bootstrap integration after all arrivals are durably admitted.
- Approved threat disconnect policy.
- Return-to-Lobby transfer flow.


## Static review addendum — 2026-12-26

The current source records a UserId as disconnected before DisconnectPolicy/outcome evaluation succeeds. If policy or evaluation fails, later calls can be suppressed as duplicates. The design must separate Observed from Applied/FailedRetryable and make survivor-count mutation idempotent. See `04 - Research/20 - Match Outcome and Cleanup Integrity Static Review.md` (MATCH-001).

The current `_cleanupMatch` marks `_cleaned` before confirming subsystem cleanup and discards all pcall results. A failed durable RoleService:FinalizeMatch can therefore be hidden and cannot be retried through the same cleanup path. Design per-subsystem cleanup states and durable recovery visibility. See MATCH-002.

No tests or implementation are authorized by this addendum. Source remains static-reviewed only; MatchPlace runtime integration and operational behavior remain unverified.


## Initialization cancellation addendum — static review 2026-12-26 (research 24)

`InitializeMatch` checks `_destroyed` only at entry, then yields through MapLoader, ObjectiveService, and RoleService before publishing `_match`. `Destroy` cannot cancel that suspended worker. Require a lifecycle generation captured at entry, checked after every yielding dependency call and before publishing state, plus generation-scoped compensating cleanup for resources acquired by stale initialization. See MATCH-003 in `04 - Research/24 - Match Initialization and Shutdown Fencing Static Review.md`.

No source implementation or tests were performed.


## Post-yield settlement ownership addendum — static review 2026-12-26 (research 38)

`ResolveMatch` yields while RewardService awards participants, then writes `self._match.Outcome` and transitions phase without rechecking `_destroyed`, the captured MatchId, or match-object identity. `Destroy` can clear `_match` during that yield. Require a captured match reference/operation generation, post-yield ownership checks, and an explicit bounded-wait versus durable-reconciliation shutdown policy. Do not let a stale settlement continuation publish Results or schedule retries after teardown. See MATCH-005 in `04 - Research/38 - MatchPlace Composition and Post-Yield Ownership Fencing Review.md`.

The current MatchPlace bootstrap also does not construct MatchRuntimeService or its gameplay dependencies; admission/profile loading is not a playable match composition.

No source implementation or testing was performed.
