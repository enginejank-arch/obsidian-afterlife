# Retention Data Dictionary and Instrumentation Blueprint
**Compiled:** 2026-12-26  
**Purpose:** Define the data required to measure actual player retention for a Roblox experience.  
**Important:** No private Ruined Season player telemetry was supplied in this research session. This document is an instrumentation specification and public benchmark reference, not a claim that the game's actual retention has been measured.

## 1. Executive model
Retention is the return behavior of a defined player cohort. Never substitute visits, peak concurrent users, average session length, favorites, likes, video views, or social impressions for cohort retention.

Measure the complete path: discovery impression → experience start → first meaningful action → first-session completion/abandonment → next-day return → weekly/monthly return → friend/party return → long-term mastery and community participation.

## 2. Metric dictionary

| Metric | Formula | Required dimensions | Interpretation |
|---|---|---|---|
| Play-through rate | attributed starts / eligible impressions | acquisition source, placement, creative | Promise and audience match |
| First-play bounce <60s | first-time users leaving within 60s / first-time starts | device, version, source | Immediate mismatch or friction |
| First-play bounce 61–180s | first-time users leaving in this interval / first-time starts | device, version, source | Weak early loop or unclear next step |
| D1 retention | cohort users active on day 1 / eligible first-time cohort | cohort date, source, device | Next-day return |
| D7 retention | cohort users active on day 7 / eligible first-time cohort | same | Weekly return |
| D28 retention | cohort users active on day 28 / eligible first-time cohort | same | Four-week return |
| D30 retention | cohort users active on day 30 / eligible first-time cohort | same | Standard monthly comparison |
| Play days/user | total distinct active days / cohort users | day window, source | Frequency |
| Playtime/user | total qualified playtime / cohort users | day window, source | Depth, subject to caps/definitions |
| Qualified session rate | qualified sessions / starts | source, device, session length | Filters accidental or instant exits |
| Match completion | completed matches / started matches | mode, map, party size | Pacing, fairness, disconnect friction |
| Rematch rate | players starting another round / players completing a round | map, result, role | Immediate satisfaction |
| Intentional co-play days | days with intentional friend joins / cohort users | party size, friend status | Social return behavior |
| Invite conversion | invited recipients who start / valid invites | inviter cohort, channel | Referral effectiveness |
| Progression step conversion | users reaching step n / users reaching step n-1 | step, cohort, role | Funnel friction |
| Crash/disconnect rate | affected sessions / total sessions | device, OS, version, region | Reliability |
| Purchase conversion | unique purchasers / eligible active users | cohort, offer, source | Optional monetization |
| Spend days/user | unique spend days / cohort users | cohort | Purchase frequency |
| Refund/complaint rate | refunds or complaints / purchases | offer, platform | Trust and offer quality |

**Denominator rule:** state the eligible population and time window beside every metric. A retention percentage without a cohort definition is incomplete.

## 3. Recommended event taxonomy

| Event | Trigger | Required properties |
|---|---|---|
| experience_session_started | player enters a live server | pseudonymous user ID, timestamp, source if available, device, version, server job |
| first_meaningful_action | first deliberate gameplay action | action type, seconds since start, role, tutorial state |
| tutorial_step_started | step becomes active | step ID, version |
| tutorial_step_completed | player completes step | step ID, elapsed time, attempts |
| tutorial_exited | player exits/skips tutorial | step ID, elapsed time, exit type |
| match_started | round starts | match ID, map, mode, team size, party size, role |
| match_objective_progressed | objective state changes | match ID, objective ID, progress stage |
| match_completed | round reaches an end state | match ID, result, duration, completion reason |
| match_abandoned | player leaves before match end | match ID, elapsed time, state, disconnect/leave classification |
| rematch_started | player joins next round | previous match ID, next match ID |
| party_created | party formed | party size, platform/device mix |
| friend_joined | intentional friend join occurs | party/session ID, join path |
| invite_sent | invite action succeeds | invite type, destination type |
| invite_accepted | recipient joins from invite | invite type, time to join |
| progression_unlocked | milestone is granted | milestone ID, time since first play |
| challenge_started/completed | optional challenge state changes | challenge ID, attempts, completion time |
| update_exposure | player sees update summary or new feature | update ID, exposure surface |
| update_feature_used | player interacts with new feature | update ID, feature ID |
| client_error | recoverable client issue | error category, device, version |
| disconnect | connection ends unexpectedly | reason category, session duration, region |
| moderation_report_submitted | report submitted | category, match context, target type; avoid free-text personal data |
| feedback_submitted | optional feedback submitted | prompt ID, rating, category |

**Privacy and minimization:** use pseudonymous identifiers, collect only data needed for product analytics and safety, respect Roblox platform requirements and applicable privacy rules, and avoid collecting sensitive personal information. Do not store raw chat, precise location, contact details or unnecessary identifiers in analytics events.

## 4. Cohort definitions
- First-time cohort: users whose first valid play begins during the cohort date.
- Returning cohort: users with a prior valid session before the cohort date.
- Organic Home recommendation cohort: users attributed to Recommended For You, when attribution is available.
- Search cohort: users attributed to Roblox search.
- Friend/social cohort: users entering through a friend join, invite or party.
- External creator cohort: users attributed through tracked creator campaign links where available.
- Device cohorts: mobile, tablet, PC, console and VR where supported.
- Gameplay cohorts: mode, map, role, team, party size and version.
- Reliability cohorts: performance band, crash/disconnect state and network condition where safely available.

Never combine all sources into one number when evaluating a product change. Acquisition mix can shift retention even if the game itself has not changed.

## 5. Dashboard layout
### Acquisition
- Impressions and starts by source.
- Play-through rate by source and creative.
- New vs returning starts.
- Creator/video referral starts where measurable.

### First session
- First meaningful action time.
- First tutorial step completion.
- Bounce under 60 seconds and 61–180 seconds.
- First match start and completion.
- Load time, crash and disconnect rates.

### Retention
- D1, D7, D28 and D30 cohort curves.
- Day 2–7 and Day 8–28 play days and playtime.
- Cohort size and uncertainty.
- New vs returning and source/device cuts.

### Social
- Party creation and average party size.
- Friend joins, invite sends and accepts.
- Intentional co-play days.
- Group return and rematch rates.

### Quality guardrails
- Match abandonment.
- Reports and moderation actions.
- Crash/disconnect rates.
- Loading time and frame-time bands.
- Accessibility setting use and issues.
- Player feedback and support complaints.

### Live operations
- Update exposure and feature use.
- Reactivation by update cohort.
- Old vs new content participation.
- Event participation and post-event return.

## 6. Analysis rules
1. Pre-register the hypothesis, primary metric, guardrails, cohort and test duration.
2. Establish baseline by acquisition source, device and version.
3. Change one major factor at a time where feasible.
4. Avoid comparing a holiday/creator-event cohort with a quiet baseline without adjustment.
5. Use confidence intervals or suitable statistical tests; do not over-interpret tiny cohorts.
6. Separate correlation from causation.
7. Report absolute percentage-point change and relative change.
8. Preserve negative results and rollbacks in the experiment log.
9. Do not optimize session length by adding idle waits, forced friction or manipulative loops.
10. Treat a retention gain as invalid if it comes with material increases in crashes, reports, unfairness or accessibility barriers.

## 7. Public benchmark context (not a target)
GameAnalytics' 2026 Roblox Benchmark Report describes a dataset of 500+ experiences with at least 1 million monthly active users over Aug 2025–July 2026 and reports median D1 10.3%, D7 1.6%, D30 0.5%. This sample of large established experiences may not represent new/small games, all genres or all acquisition channels. Use Roblox Creator Analytics' eligible similar-experience comparisons where available and prioritize own-cohort improvements.

Roblox's June 2026 discovery update uses a 28-day horizon and separates day 1, days 2–7 and days 8–28. Its public Discovery FAQ identifies play-through, first-play bounce, play days and playtime as high-priority signals, with intentional co-play, qualified sessions and spend signals also relevant. Definitions and weighting may evolve.

## 8. Platform context and research sources
- Roblox 2026 Replay (Dec 15, 2026): 130M+ DAU, 90B+ hours, 476M daily avatar updates; players try about 18 new experiences monthly and play about 26. https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox Optimizing Discovery (Jun 15, 2026): 28-day view and long-term retention focus. https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox Retention Analytics: https://create.roblox.com/docs/production/analytics/retention
- GameAnalytics 2026 Roblox Benchmark Report: https://www.gameanalytics.com/reports/2026-roblox-report
- Newzoo 2026 games market trends: https://new.newzoo.com/articles/games-market-2026-trends

## 9. Missing data for actual Ruined Season measurement
To populate this document with the game's actual data, export Roblox Creator Analytics cohort retention, acquisition, engagement and performance data after the experience has enough traffic. This session has no access to the game's private Creator Analytics dashboard or raw player event stream. Do not fabricate D1/D7/D28/D30 values.


## 10. Roblox 2026 benchmark percentile detail

GameAnalytics' *2026 Roblox Benchmark Report* (last updated 1 September 2026) analyzes 500+ Roblox titles with at least 1 million MAU over 1 August 2025–31 July 2026, covering 4.76 billion sessions.

| Metric | P25 | P50 | P75 | P90 | P99 |
|---|---:|---:|---:|---:|---:|
| D1 retention | 8.4% | 10.3% | 12.9% | 15.9% | 22.2% |
| D7 retention | 1.0% | 1.6% | Not stated here | Not stated here | 9.1% |
| D30 retention | 0.3% | 0.5% | Not stated here | Not stated here | 4.7% |

The report's prose states median D7 at 1.6%. Its percentile distributions are independently calculated per metric. The sample is deliberately restricted to large, established games and is not a universal Roblox target or a typical new-game baseline. Use Creator Hub's eligible similar-experience comparison when available, and compare Ruined Season to its own mature cohorts over time.

Source: https://www.gameanalytics.com/reports/2026-roblox-report


## 2026 benchmark and social-coordination update

### Public external benchmark reference
GameAnalytics' 2026 Roblox Benchmark Report analyzed 500+ Roblox titles with at least 1M monthly active users across August 2025–July 2026. Median game-level retention in this established-game sample was D1 10.3%, D7 1.6%, D30 0.5%. Reported ranges include D1 p25 8.4% to p99 22.2%, D7 p25 1.0% to p99 9.1%, and D30 p25 0.3% to p99 4.7%. Median session length was 9.8 minutes per game, with p75 12.0 and p90 14.7.

**Use:** contextual reference only. The sample is large, established experiences, not typical new releases and not an Ruined Season target. Preserve the report date, sample definition and metric unit in every comparison. Prefer Ruined Season's own cohort trends and Roblox's eligible similar-experience benchmarks.

Source: https://www.gameanalytics.com/reports/2026-roblox-report

### Social and matchmaking variables to capture
Party presence alone is insufficient. A 2025 ICIS study found that friend-team coordination difficulty could reduce performance and subsequent engagement in a commercial multiplayer game. A 2024 large-log study found churn increased when players were matched against stronger opponents in a competitive game. Both are contextual, not direct Ruined Season predictions.

Add/derive these dimensions where privacy review permits:
- solo_or_party; party_size; party_join_source; party_age_at_queue;
- queue_wait_seconds; party_wait_seconds; role_composition; late_party_arrival;
- party_join_success; party_rejoin_success; match_completion_by_party_status;
- rematch_with_same_party; friend_coordination_failure_category;
- role_specific_match_outcome; counterplay_success; early_exit_after_matchmaking;
- perceived_fairness survey response only if an approved, optional survey exists.

Do not collect raw chat or voice. Do not infer friend relationships beyond necessary platform-provided party context. Report sample sizes and uncertainty for party/solo comparisons; party players self-select and may differ before the match begins.

Sources:
- https://aisel.aisnet.org/icis2025/hti/hti/33/
- https://pmc.ncbi.nlm.nih.gov/articles/PMC10839887/

### Metric integrity reminder
Keep D1/D7/D30 as first-play cohort return metrics. Visits, concurrent users, session duration, party size, match wins, likes, favorites and video views are useful diagnostics or context, but none is a substitute for retention. D7/D30 cohorts must be fully mature before they are compared or declared improved.


## 2026-12-27 event extensions — Salvage, progression and quest measurement

The following product events are proposed additions. They must be generated server-side after the relevant durable transaction or from a validated server-owned view. They are not replacements for first-play cohort retention definitions.

| Event | Trigger | Required dimensions |
|---|---|---|
| SalvageSourceGranted | A durable Salvage source commits | SourceId, amount, new balance, transaction ID, role, match/quest/level reference |
| SalvageSinkCommitted | A cosmetic purchase with Salvage commits | CosmeticId, category, amount, new balance, catalog version, purchase route |
| CosmeticAcquiredWithRobux | Developer Product receipt commits | ProductId, CosmeticId, PurchaseId, actual Robux paid where available, grant version |
| MatchXPGranted | Finalized match XP transaction commits | MatchId, XP amount, role, map, contribution band, valid-result state |
| DailyQuestCompleted | Daily quest reward commits | QuestId, period key, completion duration, reward definition version |
| WeeklyBoardCompleted | Required 3-of-4 weekly objectives and completion bonus commit | Completed QuestIds, skipped QuestIds, period key, time to completion |
| ThreatSpecialistMilestoneCompleted | Every tenth valid Threat assignment contract cycle completes | cycle number, cumulative Threat matches, completion duration |
| CareerLevelIncreased | CareerLevel transition commits | old/new CareerLevel, CurrentLevel, PrestigeCount, XP delta |
| PrestigeCompleted | Optional Prestige mutation commits | prior/new PrestigeCount, pre-reset CurrentLevel, CareerLevel, reward IDs |
| CareerMilestoneUnlocked | One-time career or prestige reward commits | RewardId, milestone type, CareerLevel, PrestigeCount |
| CosmeticCopyConsumedOnDeath | Match authority consumes the reserved copy | CopyId, CosmeticId, role, MatchId, authoritative death reason |
| CosmeticCopyReturnedAfterEscape | Match authority returns reservation | CopyId, CosmeticId, MatchId, result version |
| CosmeticCopyTransferred | Durable gift/trade delivery commits | TransferId, CopyId, CosmeticId, transfer type, partner cohort if permitted |

### Economy source/sink dimensions

Use one currency identifier, Salvage. Log every positive amount as a source and every shop debit as a sink only after the profile commit succeeds. Categorize match, time, level, daily, weekly and specialist grants separately. Distinguish Salvage acquisition from Robux IAP; never aggregate them into a single currency-acquisition number.

Use Roblox AnalyticsService economy events for server-side sources/sinks in a published experience. Studio cannot emit Roblox economy/custom analytics events, so use a test sink in Studio and verify actual events in a published private test.

### Retention experiment design

For any quest/progression tuning experiment:
- define the first-play cohort and treatment period before launch;
- hold out or stagger a legitimate comparison cohort when sample size and ethics permit;
- compare D1/D7/D30 only when cohorts are mature;
- report role, platform, party and acquisition-source segments;
- monitor first-session bounce, match completion, early disconnect and player satisfaction as guardrails;
- never use more daily reward pressure as the default response to weak D7/D30.

See [[Research/2026-12-27 Ruined Season Progression, Soft Currency and Quest Systems Research Delta]] for the research synthesis and [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] for source/sink rates.
