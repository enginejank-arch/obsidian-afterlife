# Roblox Retention Data: 2019–2026 Benchmarks and AFTERLIFE Measurement Rules

**Updated:** 26 December 2026  
**Purpose:** collect the best available public retention data, distinguish platform metrics from game-specific results, and define a safe measurement plan for AFTERLIFE.

## 1. What is actually measurable

Roblox Creator Hub defines retention as the share of users returning after their first play. The standard dashboard exposes D1, D7 and D30 cohorts. The cohort date is based on the user's first play date, so compare like-for-like first-play cohorts.

| Metric | Definition | What it diagnoses |
|---|---|---|
| D1 | Returned the day after first play | First-session promise, onboarding, first meaningful action |
| D7 | Returned seven days after first play | Progression, mastery, social continuity |
| D30 | Returned 30 days after first play | Long-term goals, community, content depth |
| D2–7 play days | Unique days active in days 2–7 | Early repeat habit |
| D8–28 play days | Unique days active in days 8–28 | Durable return behavior |
| First-play bounce | Very short first session | Misleading thumbnail, confusion, poor load, slow time-to-fun |
| Play-through rate | Play starts divided by relevant impressions | Store-page promise and audience fit |
| Playtime per user | Time spent by cohort | Session value; not a standalone quality score |
| Intentional co-play days | Return days playing with friends | Social durability and party continuity |
| Qualified play sessions | Meaningful sessions, excluding accidental clicks / quick bounces | Actual play quality |

Source: Roblox Creator Hub Retention and Discovery documentation.

## 2. Public Roblox game-level benchmarks

### 2026 GameAnalytics benchmark

GameAnalytics' 2026 Roblox Benchmark Report reports game-level median retention for a sample of 500+ established games with at least 1M monthly active users, observed August 2025–July 2026:

| Metric | Median (P50) | P90 | P99 |
|---|---:|---:|---:|
| D1 retention | 10.3% | 15.9% | 22.2% |
| D7 retention | 1.6% | Not stated in report excerpt | 9.1% |
| D30 retention | 0.5% | Not stated in report excerpt | 4.7% |
| Session length | 9.8 min | 14.7 min | 21.1 min |
| Sessions/user/day | 1.56 | 3.22 | 8.30 |

Important caveats:
- This is a selected sample of very large, established games, not all Roblox experiences.
- Percentiles are game-level, not a promise of player-level outcomes.
- The sample is not genre-matched specifically to asymmetric survival horror.
- D7/D30 P90 values are not stated in the cited report summary; do not fill them with guesses.
- The P50 is a reference point, not an AFTERLIFE launch target.

Source: https://www.gameanalytics.com/reports/2026-roblox-report

### 2025 GameAnalytics benchmark

The 2025 GameAnalytics report published game-level retention distributions by session-length group. For the 13–18 minute average-session group, the median values were D1 10.24%, D7 1.20%, D30 0.34%; the 90th percentile was D1 14.96%, D7 2.70%, D30 1.02%. For 25+ minute games, median D1 was 10.76%, D7 1.82%, D30 0.50%.

These are separate session-length segments, not a direct year-over-year comparison with the 2026 report. Different sample composition and segmentation can change the figures.

Source: https://www.gameanalytics.com/reports/2025-roblox-report

### What this says, and what it does not

- Roblox retention is highly front-loaded: a much smaller share returns after one week or one month.
- A large initial audience does not guarantee repeat play.
- Median retention across all Roblox games is not a fair target for a specific genre, game maturity or traffic source.
- Public CCU, visits, favorites, creator views and total hours are not D1/D7/D30.
- Do not infer competitor retention from popularity charts.

## 3. Roblox discovery changed in 2026

Roblox announced on June 15, 2026 that Recommended for You expanded its measurement horizon from 7 to 28 days. Roblox describes D1, D2–7 and D8–28 signals.

**Highest-priority published signals:**
1. Play-through rate.
2. First-play bounce rate, including under-60-second and 61–180-second bands.
3. Play days per user, across D1, D2–7 and D8–28.
4. Playtime per user, across those same periods.

**Additional important signals:**
- Intentional co-play days per user.
- Qualified play sessions per user.
- Spend days per user.
- Robux spent per user.

Attribution rule: Roblox states that RFY ranking signals are calculated for users organically acquired from the Home Recommended for You surface. Search, friends, external social, sponsored and other acquisition sources must not be mixed into RFY cohorts when diagnosing RFY performance.

Roblox's Discovery FAQ also says the system aims for lasting value, not merely quick clicks, and that genre tags do not directly determine ranking. Accurate metadata and an honest promise help avoid mismatched audiences and bounces.

Sources:
- https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- https://create.roblox.com/docs/discovery
- https://create.roblox.com/docs/discovery-faq

## 4. AFTERLIFE retention model

AFTERLIFE should track a funnel, not a single headline number.

| Stage | Target question | Core event / metric |
|---|---|---|
| Impression | Does the right player understand the promise? | Impressions, source, play-through |
| Join | Does the experience load reliably? | Join success, load duration, disconnect |
| 0–60 sec | Does the player understand what they are? | First action, bounce, guidance completion |
| 61–180 sec | Does the actual loop begin? | First objective, first useful interaction |
| First match | Does the game deliver its promise? | Match start, completion, role, map |
| End screen | Does the result feel fair and meaningful? | Match outcome, contribution recap, rematch |
| D1 | Is there a reason to return tomorrow? | Cohort return |
| D2–7 | Is there mastery or group continuity? | Play days, map mastery, intentional co-play |
| D8–28 | Is there durable depth? | Play days, repeat groups, varied match experiences |
| D30 | Does the world still offer value? | D30 return, community and progression activity |

## 5. AFTERLIFE hypotheses to test

These are not measured findings.

| Hypothesis | Mechanism | Guardrail |
|---|---|---|
| Fair role rotation improves trust | Players can anticipate eligibility and understand assignment | Avoid forced role assignment that ignores player constraints |
| Playing both sides increases curiosity | Survivor/Warden/Disaster Controller perspectives reveal different knowledge | Keep role balance and player agency |
| Friend-group stories increase return | Rescue, shared objectives and escape create memorable moments | Solo players must still have meaningful agency |
| Map mastery sustains replay | Routes, resource placement and objective variation reward learning | Avoid random unfairness or unreadable layouts |
| Match variation reduces repetition | Threat patterns and objectives create different stories | Variation must remain learnable and balanced |
| Short, reliable transitions protect sessions | Less waiting and fewer transfer failures preserve momentum | Never hide queue delays or fake activity |
| Clear endings create a next goal | Contribution recap, mastery and rematch options | No manipulative near-miss or grind padding |
| Safe-room contrast supports pacing | Calm preparation makes danger more impactful | Keep downtime short and purposeful |

## 6. Minimum instrumentation

Record server-authoritative events with stable IDs and timestamps. Collect only what is needed.

### Acquisition / first session
- `experience_joined`
- `first_session_started`
- `guidance_step_shown`
- `first_action_completed`
- `first_objective_interaction`
- `first_match_joined`
- `first_match_completed`
- `first_session_ended`

### Match lifecycle
- `lobby_joined`
- `party_joined`
- `ready_state_changed`
- `role_eligible`
- `role_assigned`
- `match_transfer_started`
- `match_arrival_confirmed`
- `match_phase_changed`
- `objective_state_changed`
- `player_down_or_rescued`
- `escape_started`
- `match_ended`
- `return_to_hub_completed`

### Social / progression
- `friend_invite_sent`
- `friend_joined`
- `same_party_rejoined`
- `rematch_started`
- `progression_awarded`
- `cosmetic_unlocked`

### Useful event properties
- Cohort first-play date.
- Acquisition source category.
- Device and input method.
- Privacy-safe region bucket.
- Party size and session/party key.
- Map ID and version.
- Role and match ID.
- Phase, objective ID and outcome.
- Build version.
- Latency/performance bucket.
- Leave/disconnect reason code.

Do not log chat contents, credentials, payment secrets or unnecessary sensitive data.

## 7. Required dashboards

1. **Acquisition:** impression → play → 60-second survival → first meaningful action.
2. **First session:** join → lobby → match → objective → match end.
3. **Retention:** D1, D7, D30, D2–7 play days, D8–28 play days.
4. **Session quality:** median, p25, p75, early exits, AFK and disconnects.
5. **Social:** party joins, friend joins, intentional co-play days, same-group return and rematches.
6. **Match quality:** match completion, role balance, objective completion and time by phase.
7. **Reliability:** load time, transfer failure, crash, server error and latency.
8. **Fairness:** role assignment eligibility, role repetition, quit-after-assignment, reports and match outcome by role.

Segment every chart by acquisition source, device, party size, role, map, new/returning/reactivated player and build version.

## 8. Experiment protocol

1. State a falsifiable hypothesis before changing the game.
2. Define the cohort, acquisition source and primary metric.
3. Record a baseline and guardrails.
4. Change one major variable where practical.
5. Compare like-for-like cohorts and account for seasonality, creator campaigns and traffic mix.
6. Inspect reliability, fairness, reports and accessibility alongside engagement.
7. Keep, revise or roll back, and record the decision.
8. Do not claim causation from a simple before/after comparison.

## 9. Explicit limitations

- AFTERLIFE has no live-player retention dataset in this document.
- The 2025 and 2026 benchmark samples are not directly interchangeable.
- Public competitor retention rates are generally unavailable.
- RFY analytics do not replace full game analytics.
- The goal is meaningful return, fair play and player trust, not AFK time or artificial friction.

## Sources

- Roblox Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox Analytics: https://create.roblox.com/docs/production/analytics/get-started
- Roblox Discovery: https://create.roblox.com/docs/discovery
- Roblox Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox June 2026 discovery update: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- GameAnalytics 2026 Roblox Benchmark: https://www.gameanalytics.com/reports/2026-roblox-report
- GameAnalytics 2025 Roblox Benchmark: https://www.gameanalytics.com/reports/2025-roblox-report


## 10. Platform-scale context: 2024–2026 (not retention rates)

These figures describe platform-wide activity, not the percentage of players returning to a particular experience. Keep them separate from D1/D7/D30.

| Period | Publicly reported figure | Correct interpretation |
|---|---:|---|
| 2024 | 82.9M average DAU; 73.5B annual hours engaged; ~2.4 hours per DAU per day; 21+ experiences explored per user per month | Roblox platform scale and breadth of game sampling |
| 2025 | 127M average DAU; 123.9B annual hours engaged; ~2.7 hours per DAU per day; 24+ experiences explored per user per month | Platform-wide growth and increased multi-experience browsing |
| 2026 Replay | 130M+ DAU and 90B+ hours cited in Roblox Replay; 476M avatar updates per day; average player tries ~18 new games and plays ~26 games per month | Replay snapshot and behavior signals; do not combine its hours figure with audited annual-report totals without checking period and methodology |

**Why this matters for retention strategy:** players sample many experiences. A high click or first-session count is not proof that a game earned a repeat-play slot. AFTERLIFE should measure first-session promise delivery, return behavior, and intentional co-play separately.

Sources:
- Roblox 2024 Form 10-K: https://www.sec.gov/Archives/edgar/data/1315098/000131509825000033/rblx-20241231.htm
- Roblox 2025 Form 10-K: https://www.sec.gov/Archives/edgar/data/1315098/000131509826000024/rblx-20251231.htm
- Roblox 2026 Replay (published Dec. 15, 2026): https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

## 11. Current measurement rules from Roblox Discovery documentation

The live Creator Hub documentation identifies play-through rate and first-play bounce as top-priority signals, followed by play days and playtime per user across D1, D2–7 and D8–28. Intentional co-play days and qualified play sessions are also important. These are recommendation signals, not a public universal retention target.

Operational rules:
1. Keep cohorts split by acquisition source; do not mix Home Recommended traffic with search, friends, sponsored or external social traffic when diagnosing Home recommendation performance.
2. Compare equivalent new-user cohorts and wait until D7/D30 windows mature before reading them.
3. Use genre- and maturity-matched benchmarks where possible. The 500+ established-game GameAnalytics sample is informative but not a direct forecast for a new asymmetric horror game.
4. Treat session length as diagnostic, not a target to maximize. A longer session can mean engagement or confusion.
5. Run one material change per experiment where possible, record the cohort start date, and preserve a control group if traffic permits.

Current primary documentation:
- Retention cohorts: https://create.roblox.com/docs/production/analytics/retention
- Discovery signals and source attribution: https://create.roblox.com/docs/discovery
- Roblox June 2026 discovery update: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox


## 12. Year-end 2026 retention and discovery update

Roblox's June 2026 announcement expanded Recommended for You measurement from a seven-day view to a 28-day view, including D1, D2–7 and D8–28 signals. Its Q3 2026 filing says recommendations were further refined with personalization and age-cohort signals; about 40% of weekly RFY top-100 games by impressions were created in the previous three months.

GameAnalytics' 2026 Roblox report covers 500+ games with at least 1M MAU over Aug 2025–July 2026. It reports median game-level D1 10.3%, D7 1.6%, D30 0.5%; D1 P25 8.4%, P90 15.9%, P99 22.2%; D7 P25 1.0%, P99 9.1%; D30 P25 0.3%, P99 4.7%; median session length 9.8 minutes, P90 14.7 and P99 21.1. Unreported percentiles are intentionally omitted. This is an established-game sample, not a new-game or asymmetric-horror-specific cohort.

Roblox's December 2026 Replay reports 130M+ DAU, 90B+ hours engaged, 476M daily avatar updates and average monthly activity across roughly 18 newly tried experiences and 26 total experiences. Roblox's Q3 2026 SEC filing separately reports 138M DAU for the quarter. Keep the Replay headline and SEC quarterly average distinct because they are different reporting constructs.

**Additional sources:**
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox Q3 2026 8-K: https://s27.q4cdn.com/984876518/files/doc_downloads/2026/11/RBLX-Q3-2026-8-K.pdf
- GameAnalytics 2026 Roblox Benchmark: https://www.gameanalytics.com/reports/2026-roblox-report
