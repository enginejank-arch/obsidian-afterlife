# AFTERLIFE — Visual/Audio Product Validation and Retention Experiment Plan

**Date:** 2026-12-26  
**Status:** Measurement and experiment plan; no live telemetry or experiment results supplied.  
**Companion:** [[AFTERLIFE Visual and Audio Product Specification Pack]] and [[2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]].

## Purpose

Convert the 12 proposed visual/audio products into controlled, falsifiable tests. The goal is to improve player understanding, fairness, comfort, reliable match completion and voluntary return. Do not optimize raw session length at the expense of player welfare or game quality.

## Evidence labels

- **Platform fact:** official Roblox metric definition or documented platform behavior.
- **External benchmark:** public third-party comparison, not a Roblox-specific target.
- **AFTERLIFE hypothesis:** plausible mechanism that requires testing.
- **AFTERLIFE result:** only a measured result from instrumented, eligible cohorts.
- **Unknown:** no valid data yet.

Current status: AFTERLIFE-specific D1/D7/D30, product lift, user preference and experiment outcomes are **unknown** until telemetry is implemented, privacy-reviewed and cohorts mature.

## Experiment governance

1. Register the hypothesis, primary metric, guardrails, eligibility and analysis window before exposure.
2. Prefer randomized player-level or server-level assignment with stable assignment throughout a session.
3. Do not split players in a way that breaks party play or causes different teammates to see contradictory critical cues. For social/competitive features, randomize by server or party cluster where feasible.
4. Change one coherent product package at a time. If two packages must ship together because they form one cue grammar, treat them as one bundled treatment.
5. Stratify or report by device class, acquisition source, map, role, party size and new/returning status.
6. Use mature cohorts for D1/D7/D30. Never label incomplete cohorts as final.
7. Report denominator, sample size, confidence interval, exposure window, exclusions, missing events and build version.
8. Keep a holdout/control when practical. Record neutral and negative results.
9. Stop or roll back for fairness, accessibility, privacy, reliability or performance regressions even if engagement rises.
10. Do not use third-party visits, CCU or estimated session length as a substitute for retention cohorts.

## Shared event contract

Every event should include schema_version, event_timestamp, anonymous_user_id, session_id, place_id, game_version, experiment_id/variant when applicable, device_class, acquisition_source when available, map_id, role, party_size and server_region at an appropriately aggregated level. Use only fields needed for analysis. Never log chat contents or unnecessary personal information.

Minimum events:
- experience_start, session_end, first_meaningful_action
- map_loaded, objective_prompt_shown, interaction_attempted, interaction_confirmed
- role_state_presented, telegraph_presented, ability_resolved
- audio_cue_played, feedback_presented, match_phase_changed
- match_assigned, match_started, match_completed, match_abandoned
- reward_grant_resolved, match_result_presented, rematch_started, return_to_hub
- party_created, party_joined, friend_joined, intentional_co_play_session
- client_error, disconnect, server_health_sample

Events must be idempotent where retry is possible. Server-authoritative outcomes should be the source for match, objective and reward truth. Client events may describe presentation/exposure, not prove a grant or gameplay result.

## Experiment register

| ID | Product / treatment | Primary metric | Guardrails | Core question |
|---|---|---|---|---|
| EXP-V01 | Landmark kit, one map slice | Navigation error rate / objective arrival time | Frame time, memory, route visibility, match completion | Do landmarks improve orientation? |
| EXP-V02 | Role silhouette grammar | Role/state recognition accuracy | Telegraph readability, fairness reports, performance | Can players identify role/state quickly? |
| EXP-V03 | Telegraph visual grammar | Telegraph comprehension and valid counterplay rate | Win-rate balance, false cue reports, accessibility | Are warnings clear and truthful? |
| EXP-V04 | Objective HUD hierarchy | First meaningful action time and invalid interaction rate | Objective completion, HUD obstruction, mobile usability | Does the HUD make next action obvious? |
| EXP-V05 | Phase transition treatment | Phase comprehension | Visibility, frame time, memory, abandonment | Do players notice phase changes without losing clarity? |
| EXP-V06 | Impact feedback language | Outcome comprehension | Comfort reports, frame time, false hit perception | Does feedback explain action outcomes? |
| EXP-V07 | Lobby clarity/social space | Ready-to-match conversion | Queue wait, cancellation, transfer failure, solo parity | Does lobby clarity reduce friction? |
| EXP-V08 | Result/reward presentation | Result comprehension and rematch rate | Reward correctness, duplicate grants, post-match exits | Do players trust outcomes and understand next steps? |
| EXP-A01 | Threat warning sound grammar | Audio cue comprehension / counterplay response | Muted-audio parity, mono/mobile clarity, cue masking | Does sound help without becoming required? |
| EXP-A02 | Map sonic identity | Blind map identification accuracy | Cue masking, fatigue, memory, performance | Can players distinguish maps by sound? |
| EXP-A03 | Movement/material palette | Material identification accuracy | Unfair tracking reports, noise fatigue, mono/mobile | Does movement sound add texture without revealing too much? |
| EXP-A04 | Objective/UI/result cue pack | Cue meaning accuracy | Alert fatigue, reward correctness, masking | Are short sounds clear and semantically consistent? |

## Detailed test cards

### EXP-V01 — Map Identity and Landmark Kit
**Hypothesis:** Clear, distinct landmarks reduce navigation errors and time to first objective without obscuring routes.  
**Population:** New and returning players, stratified by device and map exposure.  
**Treatment:** One bounded map slice with landmark hierarchy and route framing.  
**Control:** Existing map presentation.  
**Primary:** navigation errors per eligible route and objective arrival time.  
**Guardrails:** objective completion, first-session completion, frame time, memory, occlusion reports.  
**Method:** blind orientation task plus live controlled exposure.  
**Decision:** advance only if navigation improves and no guardrail regresses materially. Expand to second map only after first map passes.

### EXP-V02 — Threat Silhouette and Role-Readability
**Hypothesis:** Shape/posture/value hierarchy improves role and state recognition in grayscale and on mobile.  
**Primary:** correct role/state classification.  
**Guardrails:** attack wind-up visibility, fairness reports, combat outcome balance, performance.  
**Method:** randomized still/clip comprehension test, then live playtest.  
**Decision:** reject any treatment that obscures actual attack motion or exposes hidden information.

### EXP-V03 — Threat Telegraph Visual Grammar
**Hypothesis:** Consistent anticipation/action/recovery cues improve valid counterplay comprehension.  
**Primary:** correct action/direction comprehension and response errors.  
**Guardrails:** actual hitbox/timing parity, false warning rate, counter fairness by skill/device.  
**Method:** controlled scenario clips with known ground truth, followed by matched live rounds.  
**Decision:** cue must map exactly to approved authoritative action state; any misleading cue is a stop condition.

### EXP-V04 — Survivor Objective and Interaction HUD
**Hypothesis:** A prioritized HUD shortens time to first meaningful action and reduces invalid interactions.  
**Primary:** median/p90 time to first meaningful action.  
**Guardrails:** first-match completion, objective completion, touch-target errors, HUD obstruction.  
**Method:** first-session usability test plus randomized live treatment.  
**Decision:** ship candidate to next gate only if comprehension improves across touch and non-touch inputs.

### EXP-V05 — Match Phase and World-State Transitions
**Hypothesis:** Restrained world changes improve phase recognition without performance or visibility cost.  
**Primary:** phase recognition accuracy.  
**Guardrails:** route visibility, combat readability, frame time, memory, disconnects.  
**Method:** clip recognition and low-end device live test.  
**Decision:** retain only low-cost layers with measurable recognition benefit.

### EXP-V06 — Impact and Damage Feedback
**Hypothesis:** Cause-specific feedback improves correct understanding of hit, block, rescue and objective outcomes.  
**Primary:** outcome comprehension.  
**Guardrails:** comfort, photosensitivity review, frame time, false-hit perception.  
**Method:** randomized outcome clips and in-game task test.  
**Decision:** remove effects that increase intensity without improving comprehension.

### EXP-V07 — Lobby and Match-Start Social Space
**Hypothesis:** Clear queue/party/role status improves ready-to-match conversion and intentional co-play.  
**Primary:** ready-to-match conversion.  
**Guardrails:** queue wait, cancel rate, transfer failures, solo-player parity.  
**Method:** server/party-cluster experiment to avoid inconsistent group state.  
**Decision:** no extra social interaction may be required to enter a match.

### EXP-V08 — Result and Reward Presentation
**Hypothesis:** Clear immutable result and confirmed reward presentation improves result comprehension and voluntary rematch.  
**Primary:** result comprehension; secondary rematch rate.  
**Guardrails:** reward ledger correctness, duplicate grants, return failures, misleading contribution interpretation.  
**Method:** test against finalized result/reward records; fault-injection tests for pending/failed grants.  
**Decision:** never display success before durable reward confirmation.

### EXP-A01 — Threat Warning Sound Grammar
**Hypothesis:** Short, distinct audio motifs improve threat action/direction recognition.  
**Primary:** cue comprehension and response accuracy.  
**Guardrails:** muted-audio parity, mono/phone clarity, cue masking, fairness.  
**Method:** blind audio test in stereo, mono and phone speaker conditions; then matched live test.  
**Decision:** critical gameplay information must remain accessible without audio.

### EXP-A02 — Map Sonic Identity
**Hypothesis:** Distinct ambience/motif families increase blind map recognition.  
**Primary:** correct map identification.  
**Guardrails:** fatigue, cue masking, loop repetition, memory/frame time.  
**Method:** blind listening at low volume and on phone speakers; extended-session fatigue check.  
**Decision:** use few memorable layers rather than adding continuous sound density.

### EXP-A03 — Movement and Material Sound
**Hypothesis:** Surface-specific movement sounds improve material recognition without revealing hidden players unfairly.  
**Primary:** material identification.  
**Guardrails:** detection-rule parity, unfair reveal reports, noise fatigue, mono clarity.  
**Method:** controlled samples and live stealth scenarios.  
**Decision:** sound range/attenuation must match approved stealth rules; no asset-level balance exploits.

### EXP-A04 — Objective/UI/Result Sound Pack
**Hypothesis:** Semantic short cues improve action confirmation and result understanding.  
**Primary:** cue meaning accuracy.  
**Guardrails:** alert fatigue, reward correctness, masking, mute parity.  
**Method:** randomized cue mapping test plus live interaction test.  
**Decision:** each cue has one meaning; confirmed reward sound fires only after durable grant resolution.

## Retention interpretation

Use the existing Retention Evidence Atlas definitions:
- D1, D7 and D30 by first-play cohort.
- D2–7 and D8–28 active play days.
- Play-through and first-play bounce by acquisition source.
- Match completion, rematch and abandonment.
- Intentional co-play and invite conversion.
- Role, map, device, party-size and new/returning segments.

A feature experiment can show improved comprehension without enough time or sample to establish D7/D30 lift. Report those separately. Do not claim causality from before/after comparisons if acquisition mix, platform measurement, seasonality or other releases changed.

## Minimum reporting template

- Experiment ID and preregistration date:
- Hypothesis:
- Build and content version:
- Eligible population and exclusions:
- Randomization unit and assignment method:
- Exposure start/end:
- Sample size per arm:
- Primary metric definition and result:
- Confidence interval / uncertainty:
- Guardrails and results:
- Segment results:
- Missing events / instrumentation quality:
- Player feedback themes:
- Negative and neutral findings:
- Decision: stop / iterate / advance:
- Owner and review date:

## Current status and next gate

All 12 experiments are **designed, not running**. There is no claim of retention lift. Next gate is owner approval of instrumentation and a bounded V-02/V-03/V-04/A-01 readability prototype, after confirming no conflict with existing source-of-truth architecture and current P0 correctness work.
