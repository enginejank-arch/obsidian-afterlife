# AFTERLIFE Visual/Audio Product Experiment Plan

> **Lifecycle:** Compact experiment register and summary. The detailed test-card authority is [[Research/AFTERLIFE Visual Audio Validation and Retention Experiment Plan]]. ID crosswalk: E-01–E-08 correspond to EXP-V01–EXP-V08; E-09–E-12 correspond to EXP-A01–EXP-A04. No experiment is approved or run by either document.


**Date:** 2026-12-26  
**Status:** Proposed only. No experiment has been authorized or run.  
**Related:** [[Products/AFTERLIFE Visual and Audio Product Portfolio]], [[Products/AFTERLIFE Visual and Audio Product Specifications]], [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]]

## Non-negotiable rules

1. Do not run experiments until the owner explicitly lifts the dashboard's design-only restriction and approves exact scope.
2. Freeze unrelated gameplay, matchmaking, balance and acquisition changes where practical.
3. Randomize at player level with assignment persisted across sessions; use party/server assignment when shared state requires it.
4. Pre-register one primary metric, at least two guardrails, practical effect threshold, power/sample-size plan, observation window and stopping rule.
5. Segment by device, acquisition source, map, role, party size and new/returning status where sample sizes support valid analysis.
6. D1/D7/D30 require mature first-play cohorts. Visits, CCU, favorites, session length and video views are not retention substitutes.
7. Report neutral/negative results. Do not ship if primary fails or guardrails degrade.
8. Use confidence intervals and practical effect thresholds; avoid unplanned subgroup claims and repeated peeking.
9. Use live Creator Hub similar-experience benchmarks only when eligible/current. No universal Roblox retention target.
10. Never log chat or raw voice; minimize personal data and complete privacy review.

## Metrics

- **First meaningful action latency:** seconds from eligible first start to first valid gameplay action.
- **First objective action latency:** seconds from match arrival to first valid objective interaction.
- **Objective/threat/audio comprehension:** correct responses in predefined tasks.
- **Navigation errors:** predefined wrong turns, backtracks or failed route selections.
- **Match completion:** completed eligible matches / started eligible matches, segmented by role/map/device/party.
- **Rematch rate:** eligible finishers starting another match within a predeclared window / eligible finishers.
- **Queue abandonment:** queue leavers before assignment / queue entrants.
- **Fairness:** threat/survivor outcomes, counter success, role-specific quits, early leave and reports.
- **Reliability:** crash/disconnect, late arrival, server errors, frame-time/memory bands.
- **Retention:** D1/D7/D30 cohort return and D2–7/D8–28 play days only when mature.

## Proposed event additions

Reuse existing retention-atlas events; do not create semantic duplicates. Candidate additions, subject to schema/privacy review:
- product_experiment_assignment: experiment_id, variant, assignment_unit, assignment_version.
- map_route_selected: map_id, route_id, first_time_flag.
- navigation_error: map_id, error_category, task_id.
- role_identification_response: presented_role_state, selected_response, response_latency_ms.
- threat_state_comprehension: ability_id, selected_state, selected_counter, response_latency_ms.
- objective_prompt_shown: objective_id, prompt_variant, input_device.
- interaction_rejected: interaction_id, rejection_category.
- phase_comprehension: phase_id, selected_phase, response_latency_ms.
- action_comprehension: action_category, selected_outcome.
- queue_status_seen: queue_state, party_size.
- audio_cue_comprehension: cue_id, selected_meaning, playback_device_class, audio_mode.
- audio_concurrency_drop: sound_category, concurrency_bucket.
- match_result_viewed: result_id, result_view_version.
- result_action_selected: action, party_state.
- ambience_setting: category, setting_state.
- movement_audio_profile: surface_category, movement_state, listener_rule_version.

All events require schema version, timestamp, anonymous session/player identifiers and relevant version/place context per the retention atlas.

## Experiment register

### E-01 — Landmark identity and route framing (V-01)
**Hypothesis:** distinct landmarks and consistent route framing reduce navigation errors versus current approved baseline.  
**Variants:** A current presentation; B candidate landmark kit, with no layout/objective changes. **Assignment:** player-level.  
**Primary:** navigation errors per predefined route task. **Secondary:** route completion time, map/landmark identification.  
**Guardrails:** objective completion, threat visibility, frame time, streaming failures, fairness reports.  
**Method:** controlled comprehension task first; live cohort test only after separate approval.

### E-02 — Role silhouette comprehension (V-02)
**Hypothesis:** shape/posture/value coding improves correct role/state classification, including monochrome and mobile scale.  
**Variants:** current vs candidate silhouette treatment. **Assignment:** randomized task stimulus; no live visibility change initially.  
**Primary:** correct role/state classification. **Secondary:** response latency and confidence calibration.  
**Guardrails:** hidden-information leakage, false threat identification, color-vision parity.

### E-03 — Threat telegraph fairness (V-03 + A-01)
**Hypothesis:** paired warning/action/recovery grammar improves pre-resolution comprehension and valid counter attempts.  
**Variants:** current tell vs paired visual/audio grammar; audio-off treatment must retain visual parity. **Assignment:** controlled encounter first; party/server-level for later live tests.  
**Primary:** correct pre-resolution threat/counterplay comprehension. **Secondary:** valid counter-attempt rate and response latency.  
**Guardrails:** threat/survivor outcome, damage distribution, role-specific quits, cue masking and audio-off parity.  
**Decision:** reject if clarity comes at the cost of intended balance or trivially avoidable attacks.

### E-04 — Objective HUD clarity (V-04)
**Hypothesis:** contextual prompts and state hierarchy reduce first-objective-action latency and rejected interactions.  
**Variants:** current HUD vs candidate. **Assignment:** persistent player-level.  
**Primary:** first objective action latency. **Secondary:** comprehension and rejected interaction rate.  
**Guardrails:** match completion, screen obstruction, touch errors, early leave.  
**Window:** first-session funnel, then mature D1/D7 cohorts if approved.

### E-05 — Phase transition comprehension (V-05)
**Hypothesis:** environmental + concise UI/audio cues improve phase identification without reducing visibility.  
**Variants:** current vs candidate transitions. **Assignment:** match/server-level.  
**Primary:** correct phase identification. **Secondary:** objective action latency after transition.  
**Guardrails:** route/threat visibility, frame time, motion discomfort, disconnects.

### E-06 — Action feedback comprehension (V-06)
**Hypothesis:** localized cause-specific feedback reduces mistaken outcome attribution and repeated interaction attempts.  
**Variants:** current vs candidate feedback. **Assignment:** player-level for UI; match-level for shared effects.  
**Primary:** correct action-outcome attribution. **Secondary:** repeated attempts and perceived responsiveness.  
**Guardrails:** obstruction, motion discomfort, client/server mismatch, frame time.

### E-07 — Lobby queue-state clarity (V-07)
**Hypothesis:** honest queue status and concise map/role briefing reduce confusion/cancellation without extending wait.  
**Variants:** current queue UI vs candidate. **Assignment:** party-level.  
**Primary:** queue abandonment. **Secondary:** status comprehension and time to assignment.  
**Guardrails:** queue wait, fill quality, late arrivals, transfer failures, party breakup.

### E-08 — Match result and reward clarity (V-08)
**Hypothesis:** clear outcome, contribution context and durable reward status increase informed rematch selection.  
**Variants:** current vs candidate result presentation. **Assignment:** match-level.  
**Primary:** rematch start within predeclared window among eligible finishers. **Secondary:** result comprehension and return completion.  
**Guardrails:** duplicate/missing rewards, support incidents, premature reward claims, rage quits.  
**Prerequisite:** immutable results, reward durability and return flow stable.

### E-09 — Critical audio mix priority (A-01)
**Hypothesis:** defined concurrency/priority policy improves critical cue recognition without excessive loudness.  
**Variants:** current mix vs proposed priority/ducking. **Assignment:** controlled playback.  
**Primary:** critical cue detection accuracy. **Secondary:** false alarms and fatigue rating.  
**Guardrails:** clipping, voice/chat intelligibility, mobile/mono, accessibility settings.

### E-10 — Map sonic identity (A-02)
**Hypothesis:** original map-specific ambience/motifs improve map recognition without masking critical cues.  
**Variants:** neutral/control ambience vs map-specific soundscape. **Assignment:** randomized blind audio clips first.  
**Primary:** correct map identification. **Secondary:** atmosphere rating and delayed motif recognition.  
**Guardrails:** critical cue detection, audio-disable rate, fatigue and loudness.

### E-11 — Movement/material sound fairness (A-03)
**Hypothesis:** restrained surface sounds improve material recognition without revealing concealed players beyond intended rules.  
**Variants:** current movement audio vs material palette. **Assignment:** controlled playback with identical source/listener geometry.  
**Primary:** material classification accuracy. **Secondary:** repetition/fatigue rating.  
**Guardrails:** unintended concealed-player detection, stealth outcomes, cue masking, concurrency.

### E-12 — Objective/UI/result audio feedback (A-04)
**Hypothesis:** one-meaning-per-cue grammar improves interaction-result comprehension without alert fatigue.  
**Variants:** current audio vs proposed cue grammar. **Assignment:** player-level UI; match-level shared events.  
**Primary:** correct interaction-result attribution. **Secondary:** repeat attempts and recognition after repetition.  
**Guardrails:** audio-off visual parity, cue confusion, mute/volume changes, loudness.

## Sequence

1. V-02 + V-03 + A-01: core role/threat readability and fairness.
2. V-01 + A-02: map identity and orientation.
3. V-04 + A-04: first meaningful action and interaction confirmation.
4. V-06 + A-03: responsive action and movement feedback.
5. V-05: phase comprehension after lifecycle is stable.
6. V-07: queue clarity after matchmaking is stable.
7. V-08: result clarity after immutable results/reward durability are stable.

## Statistical requirements

- Define the smallest effect worth shipping with the owner before power analysis.
- Calculate sample size from actual baseline event rates and variance; do not invent a fixed number before data exists.
- For binary outcomes report absolute percentage-point and relative changes with confidence intervals.
- For latency report median and p90; inspect tails and device segments.
- Correct for multiple comparisons or keep one primary outcome per experiment.
- Set duration/stopping rules before launch. Stop early only for safety/reliability harm or a pre-specified sequential design.
- Insufficient samples mean inconclusive, not no effect.
- Retention uses first-play cohorts, mature windows, consistent timezone and acquisition-source segmentation.
- Annotate Roblox's October 12, 2026 discovery analytics measurement break in platform-sourced analysis.

## Decision record

For each future experiment: ID/owner/approval/build; hypothesis/primary metric; variants/randomization; eligibility/exclusions/power; window/stopping rule; primary result/confidence interval; guardrails; device/map/role/party/source segments; reliability/accessibility; ship/revise/reject/inconclusive; rollback version and follow-up owner.

## Current state

E-01–E-12 are proposed designs only. No assignments, telemetry, tests, playtests, Studio sessions, implementation or deployment have occurred. The dashboard's design-only restriction remains in force.
