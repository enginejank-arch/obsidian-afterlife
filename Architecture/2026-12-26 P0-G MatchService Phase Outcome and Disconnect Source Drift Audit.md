# 2026-12-26 Ruined Season P0-G MatchService Phase, Outcome and Disconnect Source Drift Audit

**Status:** Static source-to-contract reconciliation; design only  
**Canonical vault source:** `Games/Project 001 - Ruined Season/Source Code/src/server/Services/MatchService.lua`. The former `enginejank-arch/Afterlife` path is historical import provenance, not current source authority.  
**Vault contract:** `API Contracts/MatchService - API Contract..`  
**Execution boundary:** No tests, implementation, Studio execution, playtests or deployment.

## 1. Current source behavior

### Construction and initialization

- Constructor requires Players, Config, RoleService, MapLoader, ObjectiveService, RewardService and a DisconnectPolicy function.
- It subscribes to ObjectiveService.ObjectiveChanged and calls EvaluateMatchOutcome when an objective is completed for the active MatchId.
- It validates Config during construction.
- InitializeMatch accepts a durable record with State=`Completed`, MapId in `ForgottenValley`/`HollowForest`, MatchId, RosterUserIds and Roster.
- It verifies exact roster uniqueness, current Player presence, and an 8–12 player bound. This is a source-level guard only; it is not owner-approved match size. OD-060 now approves a 1+1 start floor and scale-up; exact maximum and role distribution remain TBD.
- It loads the map, initializes objectives, assigns roles, sets the objective roster, validates exactly one threat and N-1 survivors, then stores the match in phase `Lobby`. This is the current source's one-threat implementation, not proof of the approved 1+1 minimum or larger-population scale-up requirement; exact role distribution remains TBD under OD-060.
- Partial initialization performs best-effort cleanup of objectives, role assignments and map clone. There is no single rollback coordinator or lifecycle-generation guard in this service.

### Phase state machine

Source transitions are:
- Lobby → Preparation or Results
- Preparation → Active or Results
- Active → Escalation or Results
- Escalation → FinalObjective or Results
- FinalObjective → Results
- Results → Returning
- Returning → Closed

The source has no explicit LoadingMap phase. Map loading happens inside InitializeMatch before the in-memory match is committed in Lobby. Phase timers use a generation counter to ignore stale delayed callbacks.

### Outcome and reward ordering

- EvaluateMatchOutcome resolves SurvivorVictory when ObjectiveService reports SurvivorEscapeComplete.
- It resolves ThreatVictory when ActiveSurvivorCount reaches zero.
- ResolveMatch calls RewardService.AwardMatchRewards before setting Outcome and transitioning to Results.
- Failed reward calls are retried using configured RewardRecovery.MaxAttempts and IntervalSeconds.
- On retry exhaustion, a RewardRecoveryExhausted phase event is fired; the match remains unresolved and does not transition to Results.
- MatchService passes its current mutable snapshot to RewardService; the durable immutable result/reward aggregate is not owned here.

### Disconnect handling

- HandlePlayerRemoving is idempotent per user in DisconnectedUserIds.
- Threat departure calls injected DisconnectPolicy(MatchId, UserId, Phase) and resolves the returned valid outcome.
- If the policy throws or returns an invalid outcome, the call returns ThreatDisconnectPolicyFailed.
- Survivor departure decrements ActiveSurvivorCount and reevaluates the match.
- There is no reconnect/rejoin restoration path in this module.
- The current source repository does not include an approved DisconnectPolicy implementation.

### Cleanup and shutdown

- Closed phase cleanup clears objectives, clears assignments, finalizes RoleService history and destroys the loaded map.
- Destroy during a non-Closed active match clears objectives/assignments and destroys the map but deliberately does not call RoleService.FinalizeMatch; the comment says to preserve durable selection if shutdown interrupts an active match.
- Destroy does not itself persist an immutable result, issue per-player return transfers or resolve outstanding reward obligations.

## 2. Contract drift and design consequences

1. **LoadingMap vocabulary mismatch.** The Vault contract lists LoadingMap in the phase sequence, but source loads the map before storing Lobby. Choose one lifecycle vocabulary and specify whether map load is a pre-match admission gate or a visible phase. Do not claim LoadingMap is implemented.
2. **Constructor dependency mismatch.** The contract's older dependency list is incomplete: source requires ObjectiveService, RewardService and DisconnectPolicy in addition to Players, Config, RoleService and MapLoader.
3. **Initialization input shape.** Source requires a completed MatchRecord with roster arrays and JoinedAt values. The contract must align exact field names and distinguish the durable transfer record from runtime match context.
4. **Partial rollback.** Source has per-step cleanup but no transaction/saga object, cleanup ledger or cancellation generation. Re-entrant shutdown during asynchronous dependencies is not coordinated here.
5. **Reward-before-results dependency.** The service does not enter Results until RewardService confirms. A durable result aggregate should be committed independently of transient grant delivery; otherwise reward outages can strand the phase machine. Align with the canonical MatchResultsRepository design: immutable result and reward plan first, then asynchronous per-player grant delivery.
6. **Mutable snapshot risk.** AwardMatchRewards receives a mutable current snapshot. The target design must freeze the outcome inputs and fingerprint the reward plan before any retries.
7. **Retry exhaustion is terminally ambiguous.** RewardRecoveryExhausted is emitted but no recovery state/owner is attached. The durable aggregate should carry retryable delivery state; MatchService should not own the long-term grant retry loop.
8. **Outcome authority is incomplete.** SurvivorVictory currently depends on a team-level ObjectiveService flag, not individual EscapeCoordinator completion. ThreatVictory uses active survivor count. Individual escaped/dead/disconnected participant states and result eligibility must be resolved by their owning domains before MatchService freezes the result.
9. **Disconnect policy is an external hard dependency.** The source cannot construct without it, but the implementation is absent and policy remains owner-pending. No default threat victory, draw, AI takeover, grace timer or reconnect policy is approved by this audit.
10. **Survivor disconnect semantics are immediate.** A survivor disconnect reduces active count immediately; no grace/reconnect or per-player eligibility policy is implemented here. The owner must choose the policy before implementation.
11. **Cleanup semantics differ by exit path.** Closed finalization commits role history; Destroy during active play preserves it. Specify how an interrupted match is classified and how fairness history is committed or left pending after durable recovery.
12. **Return lifecycle is external.** Returning is only a timed phase followed by Closed; no per-player transfer or return arrival verification is performed in MatchService.

## 3. Required target contract alignment

- Preserve a single canonical phase graph and explicitly label pre-initialization map loading.
- Document exact constructor dependency names and required methods.
- Define an immutable RuntimeMatchContext derived from the verified transfer record, including MapId, MapVersion, roster revision, threat assignment and server-generated MatchId.
- Separate outcome commitment, durable result creation, reward-plan creation, grant delivery and per-player return state.
- Require a pure versioned RewardPolicy and MatchResultsRepository aggregate; MatchService must not own reward persistence retries.
- Define participant terminal states: Active, Downed, Dead, Escaped, DisconnectedPendingPolicy, DisconnectedFinal and Ineligible, with ownership assigned to SurvivorStateService/EscapeCoordinator/DisconnectPolicy.
- Define exactly when role history is committed for normal completion, aborted initialization, interrupted shutdown and invalid match.
- Keep DisconnectPolicy and reconnection policy as explicit owner decisions; do not fabricate a default.

## 4. New ideas for later

- A durable MatchLifecycleJournal can record initialization milestones and cleanup obligations so a server shutdown between map load and active phase is recoverable.
- Freeze a MatchOutcomeEnvelope containing result reason, participant state revision, map version, role assignment revision and terminal roster before reward calculation.
- Keep MatchService focused on phase/outcome orchestration; delegate result durability, grant retries and return transfers to their dedicated services.
- Emit one terminal state event per participant and derive match outcome from that authoritative roster, not a single team-level extraction boolean.
- Add a structured Interrupted/Aborted result reason distinct from Draw and InvalidMatch, only after owner approval and result policy review.

## 5. Ordered follow-up

1. Reconcile the MatchService API contract with the exact source constructor, phase graph and initialization tuple.
2. Align MatchService with MatchResultsRepository and remove reward delivery retry ownership from the phase machine in the target design.
3. Resolve participant terminal-state and individual escape handoff with SurvivorStateService/EscapeCoordinator.
4. Obtain owner policy for threat/survivor disconnect, reconnect grace and interrupted-match fairness history.
5. Align MatchPlaceBootstrap readiness and cleanup ordering with the required MatchService dependencies.
6. Continue the remaining service-by-service static source/API drift audit.

## 6. Status

- [x] Read complete MatchService source and existing Vault contract.
- [x] Record phase graph and constructor drift.
- [x] Record reward-before-results and retry-exhaustion behavior.
- [x] Record disconnect and shutdown semantics.
- [x] Update canonical MatchService contract and ordered continuation checkpoint after synthesis.
- [ ] Owner approval of disconnect/reconnect/interrupted-match policies.

**No source files were changed. No tests or runtime execution were performed.**


## Owner-approved outcome and disconnect policy correction — 27 December 2026

The prior owner-pending statement is superseded by approved OD-020–OD-023 and OD-042:
- Individual Survivor escape is recorded separately; team victory uses the canonical participant snapshot and explicit team rule.
- Survivor disconnect does not automatically mean escape or elimination; reconnect uses fresh server-verified MatchReconnect admission and a valid profile lease; terminal outcomes cannot be reversed.
- Threat Controller disconnect receives a grace period, then explicit forfeit if the controller does not return; no automatic AI takeover in V1.
- Downed/revive is included in V1 and requires a server-authoritative lifecycle, with exact mechanics and balance still to be designed.

OD-060 separately approves the two-player start floor and scale-up beyond it. The current source's 8–12 guard, one-threat/N-1 assignment and existing disconnect behavior remain implementation facts, not compliance evidence. The exact source/API phase tuples and runtime lifecycle remain to be reconciled and tested.


## Match outcome and disconnect branch follow-on — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

The five-map PR #14 branch still has three issues requiring reconciliation: RewardRecoveryExhausted is published through PhaseChanged; reward delivery happens before Outcome/Results is committed; and DisconnectedUserIds is marked before Threat DisconnectPolicy succeeds. Draft PR #52 fixes the latter marker ordering on a separate admission-race branch and is not merged into PR #14/main. The result/reward/return path from PR #18/#19/#26 remains separately stacked; MatchService must commit one immutable result/plan through the canonical MatchResultsRepository before asynchronous per-player grant delivery.
