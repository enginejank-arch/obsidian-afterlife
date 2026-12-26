# Player Retention Data and AFTERLIFE Instrumentation Plan

> **Lifecycle:** Earlier instrumentation synthesis retained for provenance. Canonical metric definitions and AFTERLIFE measurement route are in [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]]; use [[Research/Retention Data Dictionary and Instrumentation Blueprint]] for the event dictionary and [[Research/2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]] for public evidence records.

**Date:** 26 December 2026  
**Scope:** Roblox retention definitions, discovery signals, public benchmarks, competitor proxies, AFTERLIFE measurement plan.  
**Status:** analytics specification and hypotheses only. No AFTERLIFE player data exists in this document.

## 1. Executive conclusions

- Retention is a cohort measure of return behavior, not visits, CCU, favorites, playtime or creator views.
- Roblox Creator Hub defines D1, D7 and D30 using a player's first-play cohort.
- In June 2026, Roblox expanded its Recommended for You (RFY) view from 7 to 28 days and published more detailed signal priorities.
- The RFY ranking signals apply to players organically acquired from the Home Recommended for You surface. Do not mix those cohorts with paid, friend, search, social or other acquisition.
- Public competitor data can describe demand and activity patterns, but cannot reveal private D1/D7/D30, payer conversion or lifetime value.
- AFTERLIFE should measure both individual return and intentional group return, and should diagnose the full journey from impression to first match to return.

## 2. Retention definitions

| Metric | Meaning | Measurement rule |
|---|---|---|
| D1 | Share of new-player cohort returning one day after first play | Cohort by first-play date; define timezone consistently |
| D7 | Share returning after one week | Same first-play cohort |
| D30 | Share returning after 30 days | Same first-play cohort |
| D2–7 play days | Unique active days during days 2–7 | Report by cohort |
| D8–28 play days | Unique active days during days 8–28 | Report by cohort |
| Session time | Play time divided by sessions, or per-session distribution | Report median and percentiles, not only mean |
| Play days/user | Frequency of active days | Segment new, returning and reactivated |
| Co-play days | Return days playing with friends | Track intentional joins/invites/private-server sessions |
| First-play bounce | Very short first session exits | Diagnose under 60 sec and 61–180 sec |
| Play-through rate | Share of relevant impressions that become plays | Use matching acquisition surface |
| Qualified play session | Meaningful session, excluding accidental clicks and quick bounces | Follow Roblox's current dashboard definition |
| Payer conversion | Share of players who purchase | Cohort and acquisition segmented |
| ARPPU | Average revenue per paying user | Separate from average revenue per user |
| Revenue/user | Revenue normalized by all users | Report net/gross and refund handling clearly |
| LTV | Estimated future value of a cohort | State model, time horizon and assumptions |

## 3. Roblox official discovery signals, current 26 Dec 2026

Roblox Creator Hub describes RFY signals with relative priorities:

### Highest priority
1. **Play-through rate:** whether a user starts after seeing the experience in RFY.
2. **First-play bounce:** short first sessions, with under-60-second and 61–180-second bands.
3. **Play days per user:** day 1, days 2–7 and days 8–28.
4. **Playtime per user:** day 1, days 2–7 and days 8–28; Roblox documents a 60-minute-per-user-per-game-per-day cap for this signal.

### Important additional signals
5. **Intentional co-play days per user:** return days with friends through joins, invites or private servers.
6. **Qualified play sessions per user:** meaningful sessions from RFY traffic, filtering accidental clicks and quick bounces.
7. **Spend days per user.**
8. **Robux spent per user.**

### Attribution boundary
The ranking-stage signals are based on users who organically joined from RFY Home recommendations. Roblox states that users first acquired through ads, curation, search, charts, friends, teleport, notifications or external social sharing are treated differently at the ranking stage. Keep source cohorts separate.

**Important:** Roblox says the signals work together and can evolve. Do not optimize one metric in isolation or assume a public exact weighting.

## 4. External benchmark: use with caution

The existing vault cites GameAnalytics' 2026 Roblox Benchmark Report:
- Median D1: 10.3%.
- Median D7: 1.6%.
- Median D30: 0.5%.
- Sample: 500+ experiences with at least 1 million monthly active users, period Aug 2025–Jul 2026.

Interpretation:
- This is a selected large-experience sample, not a representative census of new Roblox games.
- It is not necessarily genre-matched to asymmetric horror.
- It is not a launch target.
- It does not predict AFTERLIFE outcomes.
- Use AFTERLIFE's own cohort baseline and eligible Roblox similar-experience scorecards when available.

Source: https://www.gameanalytics.com/reports/2026-roblox-report

## 5. Public competitor evidence: what it can and cannot say

| Public signal | Useful inference | Not evidence of |
|---|---|---|
| Peak CCU | Ability to attract a synchronized crowd | D1/D7/D30 |
| Current CCU | Current activity at a point in time | Unique active users or cohort return |
| Visits | Accumulated play starts | Unique users or session quality |
| Favorites | Some expressed intent | Actual return |
| Update frequency | Live-ops activity | Update effectiveness |
| Creator video views | Reach and audience interest | Game conversion or retention |
| Search volume | Discovery intent | Satisfied gameplay |
| Social/private-server features | Potential group return mechanism | Actual intentional co-play rate |
| Shop catalog | Monetization design surface | Payer conversion or ARPPU |

Competitor classification should use:
- **Durable:** meaningful activity persists beyond launch/update spikes.
- **Event-driven:** activity repeatedly rises around events.
- **Viral spike:** sharp peak followed by normalization.
- **Creator-dependent:** coverage is concentrated in a small number of channels.
- **Socially durable:** repeated group behavior is visible in public evidence.

Do not publish guessed competitor retention percentages.

## 6. AFTERLIFE retention hypotheses

These are product hypotheses to test after the game is operational, not results.

| Hypothesis | Mechanism | Evidence to collect |
|---|---|---|
| Players return to experience both sides of the asymmetry | Warden / Disaster Controller role curiosity | Role preference, role assignment, repeat role requests, role-specific D1/D7 |
| Fair role rotation improves trust | Players believe threat selection is predictable and fair | Eligible-player pool, assignment history, role satisfaction, abandon after assignment |
| Friends return together | Shared escape/failure stories and party continuity | Party joins, same-group return, intentional co-play days |
| Map mastery sustains replay | Routes, resource placement and objective knowledge create skill | Repeat map sessions, route choice, objective completion, map-specific return |
| Run variation reduces repetition | Threat tactics, objective graph, hazards and resource layout create meaningful variation | Match composition, repeated-sequence frequency, post-match feedback |
| Short downtime protects session quality | Queue, transfer and post-match phases preserve momentum | Lobby wait, teleport duration, full-roster wait, early exit by phase |
| Fair cosmetics support long-term identity | Expression without paid survival advantage | Cosmetic use, purchase complaints, gameplay parity |
| A clear ending creates a next goal | Outcome, contribution, progress and rematch affordance | End-screen completion, rematch rate, next-match start, return cohort |

## 7. Required event schema

Instrument events with stable IDs and server-authoritative timestamps. Avoid collecting unnecessary personal data.

### Acquisition and first session
- `experience_impression` (where available from platform analytics)
- `experience_joined`
- `first_session_started`
- `tutorial_or_guidance_step_shown`
- `first_action_completed`
- `first_objective_interaction`
- `first_social_interaction`
- `first_match_joined`
- `first_match_completed`
- `first_session_ended`

### Lobby and match lifecycle
- `lobby_joined`
- `party_joined`
- `ready_state_changed`
- `role_eligible`
- `role_assigned`
- `match_transfer_started`
- `match_arrival_confirmed`
- `roster_admission_completed`
- `match_phase_changed`
- `objective_state_changed`
- `player_down_or_rescued`
- `escape_started`
- `match_ended`
- `return_to_hub_started`
- `return_to_hub_completed`

### Social, progression and monetization
- `friend_invite_sent`
- `friend_joined`
- `same_party_rejoined`
- `rematch_started`
- `progression_awarded`
- `cosmetic_unlocked`
- `purchase_prompt_shown`
- `purchase_completed`
- `purchase_failed`
- `refund_or_complaint_recorded`

### Event properties
Use only necessary, documented fields:
- anonymous player key / internal user ID where permitted
- cohort first-play date
- acquisition source category
- device class and input method
- region bucket where privacy-safe
- party size and stable party/session key
- map ID and map version
- role
- match ID
- phase and event timestamp
- objective ID and outcome
- server version / build
- latency and performance bucket
- reason code for leave/disconnect

Never log chat contents, credentials, payment secrets or unnecessary sensitive data.

## 8. Dashboard and cohort segmentation

Minimum dimensions:
- first-play date / cohort
- acquisition source: RFY, search, sponsored, friends, external creator, direct, other
- device: mobile, desktop, console, tablet
- input method
- region bucket
- party size: solo, duo, small group, full group
- role: survivor, Warden, Disaster Controller
- map
- new, returning, reactivated
- match completion / disconnect status
- server build and map version

Minimum dashboard panels:
1. Acquisition funnel: impression → play → 60-second survival → first meaningful action.
2. First-session funnel: join → lobby → match → first objective → match end.
3. Retention cohorts: D1, D7, D30 and D2–7 / D8–28 play days.
4. Session quality: median, p25, p75, early exits, AFK and disconnects.
5. Social: party joins, friend joins, co-play days, same-group return and rematches.
6. Match quality: match completion, role balance, objective completion, time by phase.
7. Monetization: payer conversion, spend days, revenue/user, ARPPU, refunds and complaints.
8. Reliability: load time, transfer failure, crash, server error and latency.

## 9. AFTERLIFE lifecycle diagnostics

| Stage | Question | First metric to inspect |
|---|---|---|
| Impression | Does the game promise attract the right players? | Play-through rate / source-specific click-to-play |
| 0–60 sec | Does the player understand and stay? | First-play bounce under 60 sec |
| 61–180 sec | Does the actual loop begin? | First meaningful action and early bounce |
| First match | Does the game deliver the promise? | Match start/completion and first objective |
| D1 | Is there a reason to return tomorrow? | D1 cohort return |
| D2–7 | Is there mastery or social continuity? | Play days and intentional co-play |
| D8–28 | Is there durable depth? | Play days, playtime and group return |
| D30 | Is the game still valuable? | D30 cohort return and repeat group activity |
| Re-entry | Does an update provide a credible reason to return? | Reactivation cohort and update exposure |

## 10. Experiment protocol

For each major change:
1. Write the hypothesis before implementation.
2. Define the target cohort and acquisition source.
3. Capture baseline D1/D7/D30, play days, session quality, funnel completion, reliability and social behavior.
4. Change one major variable where practical.
5. Compare like-for-like cohorts and account for seasonality, creator campaigns, acquisition mix and platform changes.
6. Inspect guardrails: crashes, latency, reports, refunds, fairness complaints, role imbalance and economy inflation.
7. Decide keep / revise / roll back and document why.
8. Do not claim causation from a simple before/after correlation.

No automated testing or playtesting policy is changed by this document. The event schema is a future measurement design, not authorization to begin testing.

## 11. Sources
- Roblox Creator Hub Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox Creator Hub Analytics: https://create.roblox.com/docs/production/analytics
- Roblox Creator Hub Discovery: https://create.roblox.com/docs/discovery
- Roblox Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox June 2026 discovery announcement: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- GameAnalytics 2026 Roblox benchmark: https://www.gameanalytics.com/reports/2026-roblox-report
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Newzoo 2025 Roblox experiences analysis: https://new.newzoo.com/articles/top-roblox-experiences-2025

## 12. Explicit data limitations
- AFTERLIFE has no measured live-player retention in this document.
- Competitor D1/D7/D30 is not inferred from public popularity.
- Third-party benchmark populations are not necessarily comparable to AFTERLIFE.
- Roblox RFY metrics are not a complete substitute for the game's full analytics.
- Do not optimize for forced time, AFK accumulation, confusing friction or artificial delays. Measure meaningful play, fairness and player trust alongside time.
