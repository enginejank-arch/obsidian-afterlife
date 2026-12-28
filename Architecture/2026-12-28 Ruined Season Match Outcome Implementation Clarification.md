# Ruined Season — Match Outcome Implementation Note

**Date:** 28 December 2026  
**Record type:** Implementation status and provisional technical option; **not an owner decision**.  
**Authority:** Canonical owner-decision register only: OD-001 through OD-069 are approved. This note does not amend that register or approve any open policy parameter.

> **Correction / supersession:** An earlier version of this note described AtLeastOneEscaped as the selected V1 team victory rule and attributed that selection to the broad Agent 2 implementation instruction. That attribution was incorrect. The instruction to use creative judgement does not select an OD-020 victory threshold. The earlier selection language is withdrawn and must not be treated as owner approval.

## Current approved boundaries

- **OD-020:** Record individual escapes separately and evaluate the team outcome from a canonical participant snapshot. The specific threshold (including AtLeastOneEscaped versus a threshold-based rule) remains unselected.
- **OD-021:** A Survivor disconnect is not automatically an escape or elimination; pending state must resolve through policy/deadline.
- **OD-022:** A Threat disconnect uses an explicit grace/pause and a policy-defined forfeit outcome; no AI replacement is the V1 default.
- **OD-023:** Rejoin requires a new verified MatchReconnect admission and fresh profile lease; terminal participant states remain terminal.
- **OD-024:** Downed/revive remains optional/unapproved until the full combat/revive policy is separately resolved.
- **OD-025:** Threat cooldown/resource charge must use one explicit lifecycle point across both archetypes; the exact point comes from approved configuration.
- **OD-067:** Premade parties of 2–3 are intact Survivor groups. A Threat Controller may be assigned from a solo candidate; a premade party must not contain the Threat Controller. OD-070 is not present in the canonical register.

## Provisional implementation option — not production enabled

The Agent 2 source currently contains an **AtLeastOneEscaped candidate algorithm** for test and interface development. It models a useful policy option:

- Only a successful, server-validated per-player extraction committed by EscapeCoordinator → SurvivorStateService counts as an individual escape.
- ExtractionReady is shared objective readiness, not an escape record.
- Other players retain their actual participant states if one Survivor escapes.
- Pending disconnect/reconnect, downed-state resolution (if enabled), infrastructure recovery and unresolved domain operations block outcome finalization.
- A configured timeout with no escaped Survivor could produce ThreatVictory; a configured Threat forfeit could produce SurvivorVictory.
- A pre-start abort is AbortedNoContest, not a normal match win/loss.

These are implementation/test semantics for the candidate, **not an approved V1 victory rule**. The production policy provider must reject the candidate version. MatchPlace must remain fail-closed until the owner-approved versioned SurvivorVictoryPolicy and DisconnectPolicy values are supplied.

## Pause and disconnect implementation boundary

The Agent 2 source includes a coordinated pause interface for ThreatService, ThreatAbilityRuntime, embodied movement, objective mutations, individual extraction, combat/revive timers, MapHazardService expiries, and Wildfire spread scheduling. It preserves remaining phase/effect durations on resume and exposes failed propagation as pending recovery.

This source structure does not approve a numeric grace duration or prove that the entire service graph is constructed by MatchPlace. MatchPlace composition remains Agent 1 ownership. Production use still requires:
- approved policy versions and numeric grace configuration;
- complete service construction/injection for the same MatchId / MapVersion / RosterRevision;
- runtime and retry reconciliation tests;
- Roblox Studio / multi-client verification.

## Result and reward facts

The result builder derives immutable individual/team outcome facts and contribution summaries from server-owned participant, objective-contributor and committed Threat-operation snapshots. It does not own the winner or invent reward amounts.

RewardPolicy must receive an explicitly approved definition of role/outcome bonuses, contribution weights, eligibility criteria and caps. Test fixtures use visibly test-only values and are not production balance recommendations. AFK/meaningful-participation rules, exact contribution weights and grant amounts remain unapproved. Incomplete or unconfigured reward facts must block durable result/reward finalization rather than create a guessed RewardPlan.

## Ownership and integration

- **MatchService:** sole phase and final winner authority.
- **MatchOutcomeCoordinator:** reads canonical participant/objective snapshots and calls versioned policies.
- **SurvivorStateService:** sole per-participant state and revision owner.
- **EscapeCoordinator:** validates individual extraction and requests the participant-state transition.
- **ThreatService / ThreatAbilityRuntime:** server-authoritative Threat ability lifecycle; no direct winner or participant-state writes.
- **CombatService:** character effects and revive operations, subject to OD-024.
- **MapHazardService / ShelterService:** domain-specific environmental and structure state.
- **MatchResultsService / MatchResultsRepository:** immutable Result, RewardPlan, grant-delivery and return obligations.
- **Agent 1:** MatchPlace composition and lifecycle wiring.
- **Agent 3:** five-map content, canonical references and templates.
- **Agent 4:** Survivor warning/counterplay, escape and outcome presentation.

## Verification status

Source modules and regression test files are present on the Agent 2 draft branch. Tests have been authored and registered but have **not** been executed in this pass. No Luau parser/type check, Rojo build, Roblox Studio, multiplayer, DataStore, TeleportService, publish or deployment pass is claimed.

All five maps remain gated by their actual authored templates, approved version bundles, effect regions, approved tuning and Studio verification. Keep every map RuntimeReady=false until its full checklist is evidenced.

## Disconnect recovery implementation update — 28 December 2026

The current Agent 2 draft branch now contains a replayable disconnect transition rather than a duplicate-event short-circuit.

- MatchService retains one pending request per disconnected participant until the canonical outcome coordinator and SurvivorStateService accept the pending transition.
- The request preserves its server-generated DisconnectId, occurrence timestamp, pinned policy revision and grace deadline across retries.
- The duplicate-disconnect marker is only committed after canonical state acceptance.
- Bounded per-match recovery processes pending participant transitions, Threat pause propagation, unscheduled expiry timers and pending grace-expiry terminalization.
- Scheduler exhaustion leaves state visible and preserves an explicit `RetryPendingDisconnects()` recovery entry point. No fixed polling loop, hidden retry ceiling or fabricated grace duration is added.
- Early grace-timer delivery is re-armed with the original DisconnectId and deadline; it is not treated as terminal completion.
- A successful grace-expiry policy decision commits the exact participant terminal transition before MatchService reevaluates or resolves the team outcome.

The injected scheduler contract is `ScheduleDisconnectRecoveryRetry(key, attempt, callback)`, using the existing bounded retry configuration. Agent 1 must provide it through the per-match MatchService composition root. The MatchPlace lifecycle owner is unchanged.

This is implementation work against OD-021/022/023 semantics, not approval of the candidate DisconnectPolicy or a numeric grace interval. The production provider must continue rejecting `RS_DISCONNECT_CANDIDATE_V1`.

The Agent 2 branch now registers 52 server test suites, including pending-disconnect retry, scheduler exhaustion/manual recovery, grace-expiry retry and early-timer re-arm. Tests are authored and registered only; no TestEZ execution has been verified. GitHub Actions run [#52269965975](https://github.com/enginejank-arch/Afterlife/actions/runs/52269965975) passed the pinned Luau CLI 0.751 compilation, all three Rojo 7.8.1 project builds, and unique registration/path validation for 52 suites at source head `3ad48fd9dccfc9e99867a709488d562201ab1022`. This is static/build validation, not Roblox Studio or gameplay testing.


## Owner ratification — authored match outcome design direction (28 December 2026)

The Project Owner's blanket approval of the current authored Ruined Season V1 documentation applies to this document's design choices and unresolved V1 policy selections. Codex is authorized to select and document the coherent V1 Survivor victory threshold, disconnect grace/pause values, revive policy, cooldown lifecycle and reward policy values where the source documents leave alternatives/TBD, while preserving explicit OD constraints and server authority. Candidate/test-only values are not automatically production values; the selected production policy must be versioned, configured and covered by tests. This approval does not certify implementation or verification. See [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]].
