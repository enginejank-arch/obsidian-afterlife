# 2026-12-26 — Player Retention Data Ledger and Cohort Experiment Blueprint

**Status:** public platform data + measurement design. No private AFTERLIFE telemetry supplied.  
**Purpose:** make the vault's retention knowledge auditable and prevent public popularity proxies from being mislabeled as retention.

## 1. Verified public Roblox data ledger

| Publication / period | Metric | Value | Geography / scope | What it means | What it does NOT mean |
|---|---|---:|---|---|---|
| Roblox Replay, 15 Dec 2026 | Daily active users | 130M+ | Roblox platform | Platform scale in 2026 | AFTERLIFE DAU or retention |
| Roblox Replay, 15 Dec 2026 | Hours engaged | 90B+ | Roblox platform | Platform-wide annual engagement measure as reported | Average session length or D1/D7/D30 |
| Roblox Replay, 15 Dec 2026 | Daily avatar updates | 476M | Roblox platform | Scale of avatar expression activity | Cosmetic purchase conversion |
| Roblox Replay, 15 Dec 2026 | Horror search rank | 7th most searched | Roblox platform, 2026 | Horror category interest | Guaranteed demand for AFTERLIFE |
| Roblox Replay, 15 Dec 2026 | Horror search growth | +24% YoY | Roblox platform, compared with 2025 | Search-interest growth | Retention lift caused by horror visuals/audio |
| Creator Hub Analytics | Similar-game benchmark eligibility | 100+ DAU | Individual experience analytics | Similar-game scorecards become available at threshold | A universal retention target |
| Creator Hub Analytics | Benchmark presentation | 50th–90th percentile range | Comparable-game cohort | Contextual comparison | Ranking algorithm weights |
| Recommended For You update, 15 Jun 2026 | Measurement horizon | 7 days → 28 days | Home recommendation system | Longer-term return behavior is valued | A fixed public formula for all discovery |
| Creator Hub Retention | D1/D7/D30 | Cohort return rates | First-play-date cohorts | Return on the corresponding day after first play | Raw visits, CCU or session duration |

**Source note:** Roblox Replay values are first-party platform reporting. Creator Hub definitions are first-party documentation. Do not transfer platform totals into an AFTERLIFE forecast.

## 2. Retention metric definitions

- **D1:** share of a new-player first-play cohort that returns one day after first play.
- **D7:** share of that cohort returning seven days after first play.
- **D30:** share of that cohort returning thirty days after first play.
- **D2–7 play days:** active days in the second through seventh day window.
- **D8–28 play days:** active days in the eighth through twenty-eighth day window.
- **Play-through rate:** experience starts divided by eligible impressions for the selected surface.
- **First-play bounce:** short first sessions, reported in platform-defined bands.
- **Intentional co-play days:** days involving intentional play with friends, not simply sharing a server.
- **Qualified sessions:** sessions meeting Roblox's platform-defined meaningful-play filters.
- **Match completion:** completed matches divided by started matches.
- **Rematch rate:** eligible finishers who start another match.
- **Time to first meaningful action:** elapsed time from session start until a valid gameplay action.
- **FTUE completion:** share of eligible new users completing the defined onboarding funnel.

Do not substitute average session length, total hours, favorites, likes, visits, peak CCU, video views or creator coverage for cohort retention.

## 3. Cohort table template

| Cohort key | First-play window | Acquisition source | Platform | Experience version | FTUE version | Role / map | Eligible users | D1 returned | D1 % | D7 returned | D7 % | D30 returned | D30 % |
|---|---|---|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| YYYY-MM-DD / variant | Daily or weekly | RFY/search/friends/ads/social/direct/other | Mobile/desktop/console | semver/build | version | role/map | n | n | n/a | n | n/a | n | n/a |

Use n/a until each cohort matures. Store the numerator and denominator alongside every percentage. Do not compare a tiny cohort to a large cohort without uncertainty notes.

## 4. Required segmentation

- Acquisition source: RFY, search, friends, ads, social/video, direct/other.
- Device: mobile, desktop, console; OS where available and privacy appropriate.
- Version: game build, onboarding version, experiment variant.
- Gameplay: map, mode, assigned role, party size, queue wait, match outcome.
- Experience: first meaningful action, tutorial completion, match completion, disconnect, rematch.
- Social: intentional co-play, party creation/join, friend regrouping.
- Progression: milestone reached, unlock earned, mastery step, days since first play.

Do not create tiny segments that expose individuals. Aggregate and apply privacy controls.

## 5. Funnel diagnosis

| Pattern | Likely issue | First check |
|---|---|---|
| Low play-through | Store promise, thumbnail or audience mismatch | Compare icon/title promise with actual first minute |
| High first-play bounce | Spawn, controls, role comprehension or performance | Inspect first 60–180 seconds by device |
| Low time-to-first-action quality | Unclear first task | Count steps and seconds until a meaningful action |
| Good D1, weak D7 | No medium-term goal, poor mastery or role imbalance | Progression and role-specific cohort comparison |
| Good D7, weak D30 | Thin endgame, repetitive content or weak social continuity | Update cadence, map/mode variety and social return |
| Low intentional co-play | Party friction or low shared value | Party join, regroup and shared objective flow |
| Long sessions, weak return | Session may be compelling but lacks future goals, or contains idle/friction time | Completion, feedback, active time and next-session goal |
| Mobile underperforms | Input/UI/performance mismatch | Touch errors, frame time, memory and device-specific bounce |
| One role underperforms | Role fairness or onboarding issue | Role-specific first-session and return cohorts |

## 6. Experiment registry template

| Experiment ID | Hypothesis | Target cohort | Variant/control | Primary metric | Guardrails | Minimum window | Result | Confidence |
|---|---|---|---|---|---|---|---|---|
| RET-001 | Concise role intro improves comprehension | New players | A/B | FTUE completion, time-to-first-action | Match fairness, abandon rate | Pre-register | Not run | Unknown |
| RET-002 | Objective state grammar reduces confusion | All new users | A/B | Objective success | Mobile tap errors, clutter | Pre-register | Not run | Unknown |
| RET-003 | Clear result recap improves rematch | Match finishers | A/B | Rematch rate | Satisfaction, disconnects | Pre-register | Not run | Unknown |
| RET-004 | Party regroup improves intentional co-play | Party users | A/B | Co-play days | Solo completion, queue health | Pre-register | Not run | Unknown |
| RET-005 | Earnable mastery goals improve D7 | Mature new cohorts | A/B | D7 | Role parity, grind complaints | Mature D7 | Not run | Unknown |
| RET-006 | Performance optimization improves D1 | Low-end mobile cohort | A/B or staged rollout | D1, crash/disconnect | Visual clarity, input quality | Mature D1 | Not run | Unknown |

## 7. Causal inference rules

1. Buyers may already be more engaged before buying. Buyer/non-buyer retention differences are observational, not causal.
2. A launch event can change acquisition mix. Segment cohorts by source before attributing retention changes to the game update.
3. A change to the first session can affect cohort composition. Track the funnel and compare like-for-like cohorts.
4. If randomized experiments are not feasible, use matched cohorts or interrupted time-series cautiously and label assumptions.
5. Pre-register one primary metric, guardrails, sample-size approach, stopping rule and observation window.
6. Never stop an experiment early because a noisy metric briefly looks positive.
7. Do not improve session length by adding confusion, waiting, coercive streaks or artificial friction.
8. Report uncertainty and sample size; a directional result is not a statistically established win.

## 8. AFTERLIFE event schema minimum

Every event should include schema_version, event_time, pseudonymous user/session IDs, experience_version, place, device_class, acquisition_source when available and experiment_variant when applicable.

Core events:
- experience_start
- onboarding_step_shown / onboarding_step_completed / onboarding_abandoned
- first_meaningful_action
- lobby_ready
- match_assigned
- match_arrived
- match_started
- objective_transition
- resource_collected
- craft_completed
- shelter_state_changed
- threat_telegraph_seen
- player_down / player_revived
- escape_started / individual_escape
- match_completed
- rematch_started
- intentional_co_play
- progression_milestone
- disconnect_or_crash
- return_session

Do not log chat content or unnecessary personal data. Keep purchase and receipt events in a separate economy panel and do not blend revenue into the core retention definition.

## 9. Official source register

- Roblox Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox Analytics: https://create.roblox.com/docs/production/analytics
- Roblox Analytics Dashboard: https://create.roblox.com/docs/production/analytics/analytics-dashboard
- Roblox Onboarding: https://create.roblox.com/docs/production/game-design/onboarding
- Roblox Discovery: https://create.roblox.com/docs/discovery
- Roblox Discovery long-term retention update, 15 Jun 2026: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox Recommended For You signals, 15 Jun 2026: https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575
- Roblox Replay 2026, 15 Dec 2026: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

## 10. Data status

**Verified:** public platform facts and official metric definitions cited above.  
**Unknown/private:** AFTERLIFE D1/D7/D30, actual bounce, match completion, co-play, role retention, conversion, LTV and player satisfaction.  
**Not run:** all experiment rows in this file.  
**Next action:** once the experience has eligible live cohorts, export Creator Hub cohort data and populate the template without inventing missing values.


## 2026-12-26 official documentation refresh

Current Roblox Creator Hub guidance confirms that retention is measured using first-play cohorts for D1, D7 and D30. Daily cohorts can be tracked over the first 10 days and weekly cohorts over 10 weeks; recent D7/D30 values remain unavailable until the observation window matures. Use cohort-aligned comparisons for updates and campaigns.

**Diagnostic map:** D1 weakness points first to onboarding, core-loop clarity, time-to-fun, difficulty, stability and performance. D7 weakness points to progression, goals, content variety and pacing. D30 weakness points to endgame goals, social play and content depth. First-session retention and funnel completion should be inspected step by step, not inferred from average session time alone.

Roblox's analytics dashboard provides similar-game benchmark ranges and percentile tiers. These are context for comparison, not guaranteed targets or direct discovery-algorithm scores. Record the benchmark date and comparison cohort. Segment by platform, age group, country/language, acquisition source, role/team, party status and queue wait where the available analytics and privacy rules permit.

Use controlled experiments with one primary metric, guardrails, defined audience, duration and stopping rule. Do not claim a D7/D30 lift until cohorts mature. Roblox Experiments documents D1/D7, playtime and revenue-related metrics; for AFTERLIFE, non-monetary guardrails should include crash/error rates, first-session completion, queue abandonment, role-specific outcomes and accessibility regressions.

**No AFTERLIFE private retention data was supplied.** Do not fill D1/D7/D30 values with platform-wide numbers, public popularity signals, CCU, total hours or estimates. Keep actual project values blank until Creator Hub analytics or instrumented cohort data exists.

### Current official sources
- Retention cohorts and D1/D7/D30: https://create.roblox.com/docs/production/analytics/retention
- Analytics overview and metric interpretation: https://create.roblox.com/docs/production/analytics
- Analytics dashboard and benchmark percentiles: https://create.roblox.com/docs/production/analytics/analytics-dashboard
- Experiments and metric tracking: https://create.roblox.com/docs/production/experiments
- First-session retention and engagement: https://create.roblox.com/docs/production/analytics/engagement
