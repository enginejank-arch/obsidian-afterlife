# AFTERLIFE — Player Retention Data Pack and Cohort Operating Model
**Date:** 2026-12-26 | **Status:** Public evidence synthesis and measurement design.  
**Important:** No AFTERLIFE live-player telemetry was supplied or found in the reviewed vault. This is not a report of measured game performance.

## 1. Data truth statement
There are currently **no verified AFTERLIFE D1, D7, D28 or D30 results** in the reviewed vault. The experience is in a design/contract phase and no eligible live cohort export is present. The correct value is **Not measured**, not zero and not an estimate. This pack consolidates existing platform evidence and defines the data needed later. It does not invent player counts, retention, churn, revenue, session duration or causal uplift.

## 2. Metric reference

| Metric | Definition | Interpretation | AFTERLIFE status |
|---|---|---|---|
| D1 | Cohort active on day 1 ÷ eligible first-play cohort | Next-day return | Not measured |
| D7 | Cohort active on day 7 ÷ eligible first-play cohort | Weekly return | Not measured |
| D28 | Cohort active on day 28 ÷ eligible first-play cohort | Roblox 8–28 day discovery context | Not measured |
| D30 | Cohort active on day 30 ÷ eligible first-play cohort | Monthly return | Not measured |
| D2–7 play days | Distinct active days in days 2–7 per eligible user | Early repeat frequency | Not measured |
| D8–28 play days | Distinct active days in days 8–28 per eligible user | Longer-term repeat frequency | Not measured |
| Play-through rate | Attributed starts ÷ eligible impressions | Promise/audience match | Not measured |
| First-play bounce | First-time players leaving in defined short-session band ÷ starts | First-session friction | Not measured |
| Qualified sessions/user | Platform-qualified sessions ÷ eligible users | Meaningful play | Not measured |
| Intentional co-play days | Days with intentional friend/party play ÷ users | Social return | Not measured |
| Match completion | Completed player-matches ÷ started player-matches | Match quality/reliability | Not measured |
| Rematch rate | Eligible finishers starting another match ÷ eligible finishers | Immediate satisfaction | Not measured |
| Invite conversion | Valid invite recipients who start ÷ valid recipients | Social acquisition | Not measured |
| Disconnect rate | Unexpectedly disconnected sessions ÷ eligible sessions | Reliability | Not measured |
| Purchase conversion | Unique purchasers ÷ eligible active users | Optional product behavior, not retention | Not measured |

Every percentage must state cohort, denominator, time window, source attribution, sample size and exclusions.

## 3. Public benchmark context already recorded in the vault

**Roblox-native:** The existing vault records Creator Hub's illustrative D1 50th–90th percentile example of **12.11%–18.73%**. This explains a percentile band. It is not a universal Roblox target, not a survival-horror benchmark and not an AFTERLIFE forecast. The vault records similar-experience scorecards becoming available at 100+ DAU; use AFTERLIFE's actual live comparable cohort when eligible.

**Cross-platform mobile, not Roblox-specific:** The vault records GameAnalytics' 2026 Mobile & PC Benchmarks using 2025 data from 16,000+ mobile games across nine regions: median D1 around **22%**, D7 just under **4%**, D30 roughly **0.7–0.8%**. This is not Roblox-native, not survival-horror-specific and not directly comparable.

**Never average these sources.** Populations, acquisition, definitions, eligibility and platform contexts differ.

## 4. Roblox discovery evidence recorded in the vault
- June 15, 2026 discovery update expanded Recommended for You measurement horizon from 7 to 28 days.
- Publicly described signals include play-through, first-play bounce, play days, playtime, intentional co-play days, qualified sessions and spending signals.
- Roblox does not publish a permanent fixed weighting formula. Do not claim guaranteed weights.
- October 12, 2026 measurement-pipeline change is a platform-wide measurement break. The vault records Roblox's warning that recorded impressions/clicks/plays may rise and play-through may shift slightly.
- Keep RFY-acquired users separate from friends, search, external social, ads, curation and other sources when analyzing RFY-specific behavior.

## 5. AFTERLIFE journey model

| Stage | Signal | First diagnostic |
|---|---|---|
| Impression → start | Low play-through | Does icon/title/thumbnail promise match the first minute? |
| Start → role clarity | High first-play bounce | Is survivor vs threat role understandable? |
| Role clarity → first action | Long time to first meaningful action | Are controls, objective and next action clear? |
| First action → match finish | Abandonment/low completion | Queue, transfer, spawn, objectives, fairness or disconnect? |
| Result → rematch | Low rematch | Was the round fair, readable and satisfying? |
| Day 1 | Weak D1 | Loading, onboarding, controls and first match quality |
| Days 2–7 | Weak D7 / few play days | Role rotation, map variety, mastery and social flow |
| Days 8–28 / D30 | Weak long-term return | Meaningful updates, group continuity, content exhaustion |

## 6. Required cohort dimensions
First-play date/week; acquisition source (RFY/Home, search, friends/party, external creator/social, ads/other); device class; map/mode; role; party size; new/returning; game version; experiment variant; match outcome; performance bucket; tutorial version. Region only at suitable aggregate granularity. Suppress tiny cohorts. Do not collect raw chat, contact details or precise location for retention analytics.

## 7. Minimum event contract

| Event | Required context | Purpose |
|---|---|---|
| experience_session_started | pseudonymous user/session, source, device, version, place | Starts and cohorts |
| first_meaningful_action | role, action category, elapsed seconds | Time-to-fun |
| tutorial_step_started/completed/exited | step ID, version, elapsed, exit type | Onboarding friction |
| lobby_ready / match_assigned | party size, queue wait, role, map | Queue friction |
| match_arrived | expected roster, delay, admission result | Transfer friction |
| match_started | mode, map, role, team/party size | Match exposure |
| objective_started/progressed/completed/failed | objective ID, phase, elapsed | Objective clarity |
| threat_telegraph_seen / ability_resolved | ability ID, cue version, outcome | Fair warning/counterplay |
| player_escaped / survivor_state_changed | state, cause, phase | Role outcomes |
| match_result_finalized | immutable result ID, result, duration | Canonical outcome |
| match_completed / match_abandoned | reason, elapsed, disconnect flag | Completion vs friction |
| rematch_started | prior result, elapsed, same/new party | Satisfaction |
| party_created / friend_joined / invite_sent / invite_accepted | party ID, join channel, size | Social return |
| progression_unlocked | milestone ID, role, time since first play | Mastery |
| update_exposure / update_feature_used | update ID, feature ID, surface | Update participation |
| session_ended / disconnect / client_error | duration, exit category, version, device | Reliability |

Use pseudonymous identifiers, minimum necessary properties and privacy-reviewed retention periods. Do not store raw chat.

## 8. Dashboard specification
**Acquisition/first session:** impressions, starts, source-specific play-through, time-to-first-action median/p90, under-60s and 61–180s bounce, tutorial completion, first match completion.

**Match quality:** queue wait median/p90, transfer/admission success and latency, match completion/abandonment, threat win rate, survivor outcomes, individual escape rate, objective completion, disconnects, rematch and feedback.

**Retention/social:** D1/D7/D28/D30 by mature cohort, D2–7/D8–28 play days, intentional co-play, invite conversion, return by source/device/map/role/party size.

**Guardrails:** role assignment frequency and repeat-threat streaks, outcome balance, reports/quit/early leave, crash/disconnect, server health, cue comprehension, accessibility issues and mobile performance.

Keep product conversion/spend separate. Purchasers may already be more engaged; buyer/non-buyer differences are observational, not proof a product caused retention.

## 9. Experiment rules
1. State one falsifiable hypothesis before a change.
2. Define one primary metric and at least two guardrails.
3. Randomize eligible users where practical.
4. Segment by source, device, map, role and party size.
5. Wait for cohort maturity; do not call D7/D30 early.
6. Report sample size, window, exclusions and uncertainty.
7. Keep a control group for material changes when practical.
8. Record negative and neutral results.
9. Roll back fairness, accessibility, reliability or trust regressions.
10. Never optimize time played by adding friction, forced waiting, coercion or grind.

## 10. AFTERLIFE hypothesis queue

| Hypothesis (not fact) | Primary metric | Guardrails |
|---|---|---|
| Faster role clarity improves D1 | D1 by first-play cohort | Role comprehension, fairness |
| Shorter queue wait improves first-match completion | First-match completion | Match quality, server fill |
| Fair threat rotation improves role satisfaction | Return by role | Role frequency parity |
| Distinct map layouts support D7 | D7 by map exposure | Navigation errors, objective completion |
| Rescue/co-play systems improve social return | Intentional co-play days | Solo viability |
| Clearer threat telegraphs improve rematch | Rematch | Threat/survivor outcome balance |
| Mastery goals support D7/D30 | D7/D30 | Grind friction |
| Better mobile loading improves completion | Completion by device | Crash rate and fidelity |
| Optional cosmetics support expression | Voluntary equip/use | No advantage, complaints/refunds |

## 11. First real data intake template

| Field | Value |
|---|---|
| Export date / timezone | Not supplied |
| Experience version | Not supplied |
| First-play cohort window | Not supplied |
| Acquisition source / device | Not supplied |
| Eligible cohort size (N) | Not measured |
| D1 numerator / rate | Not measured |
| D7 numerator / rate | Not measured |
| D28 numerator / rate | Not measured |
| D30 numerator / rate | Not measured |
| D2–7 / D8–28 play days | Not measured |
| Bounce bands | Not measured |
| Match completion / rematch | Not measured |
| Intentional co-play days | Not measured |
| Disconnect / crash rate | Not measured |
| Exclusions / caveats | Not supplied |

## 12. Canonical sources and related notes
This pack consolidates references already recorded in the vault. Preserve source URLs, dates and caveats in:
- [[2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]]
- [[Retention Data Dictionary and Instrumentation Blueprint]]
- [[2019-2026 Roblox Retention Benchmarks and AFTERLIFE Measurement]]
- [[Player Retention Intelligence - Metrics and Playbook]]
- [[2026-12-26 Player Retention Data and AFTERLIFE Instrumentation Plan]]
- [[2026-12-26 Maximum Research Swarm Synthesis]]

No AFTERLIFE retention outcome, private competitor D1/D7/D30, LTV, causal product effect or guaranteed discovery weighting is known from the reviewed vault.


## 13. Q3 2026 discovery and cross-device evidence refresh

See [[2026-12-26 Q3 Roblox Discovery and Cross-Device Design Evidence Delta]] for the full dated source register and design crosswalk.

New verified context:
- Roblox's August 2026 Home recommendation rollout emphasizes long-term retention together with sustainable monetization; Roblox's Q3 2026 shareholder letter says Q3 personalization also incorporated age-cohort data into recommendation weighting.
- Roblox's Discovery FAQ says RFY ranking signals are based on users organically acquired from the RFY Home sort. Keep RFY organic cohorts separate from search, friends/party, sponsored ads, external creators/social and other sources.
- GameAnalytics' 2026 Roblox report: 44.00% of players in its broad 17,000+ integrated-game pool used both PC and mobile over the measured period; 40.76% PC only; 11.55% mobile only. Its separate 500+ games with 1M+ MAU sample reports median 9.8-minute sessions and 1.56 sessions per player per day. Do not merge these denominators or treat them as AFTERLIFE targets.
- Roblox's adaptive design and hardware-testing guidance reinforces tracking device at session start and input type at event time, because input/device can change mid-session.

**Schema refinement:** add mutually exclusive first-touch source, platform measurement epoch, device-at-session-start, and input-type-at-event. Keep platform Creator Analytics metrics distinct from custom event telemetry. Do not infer or collect age; use only appropriately aggregated platform-provided reporting where permitted.

**Truth status unchanged:** AFTERLIFE D1/D7/D28/D30 and all private cohort outcomes remain **Not measured**. Public benchmark data is context, not project telemetry.
