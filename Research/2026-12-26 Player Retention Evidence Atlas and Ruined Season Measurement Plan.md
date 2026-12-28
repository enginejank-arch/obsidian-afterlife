# 2026-12-26 — Player Retention Evidence Atlas and Ruined Season Measurement Plan

**Status:** public evidence synthesis + instrumentation specification. No private Ruined Season telemetry was supplied.  
**Purpose:** distinguish platform facts, comparable benchmarks, measurement design and testable retention hypotheses.

## Executive conclusions

1. Retention is cohort return behavior. Visits, peak CCU, total playtime, favorites, likes, video views and session length are not substitutes for D1/D7/D30.
2. Roblox officially defines D1, D7 and D30 using first-play cohorts. Cohort comparisons are the correct way to judge updates and acquisition campaigns.
3. Roblox recommends fixing first-session experience and core-loop clarity before spending heavily on acquisition.
4. Roblox Home Recommendation analytics emphasize play-through, first-play bounce, play days and playtime across D1, D2–7 and D8–28; intentional co-play and qualified sessions are additional signals.
5. Benchmarks are context, not targets. Roblox's similar-game benchmark cohorts depend on the game's comparison set and should be interpreted against the actual genre, device and audience.
6. Ruined Season must measure both individual retention and intentional group return. An asymmetric multiplayer game can look healthy on total hours while losing new users or one role.
7. No public source can tell us Ruined Season's retention until the experience has real eligible cohorts and its own analytics.

## Official metric definitions

| Metric | Definition | Operational note |
|---|---|---|
| D1 | Percentage of a new-player cohort returning one day after first play | Cohort by first-play date; keep timezone consistent |
| D7 | Percentage returning seven days after first play | Mature cohorts only |
| D30 | Percentage returning 30 days after first play | Mature cohorts only |
| D2–7 play days | Active days in days 2 through 7 | Useful for early habit formation |
| D8–28 play days | Active days in days 8 through 28 | Useful for longer-term repeat use |
| Play-through rate | Experience starts / eligible impressions | Segment by acquisition surface |
| First-play bounce | Very short first sessions | Roblox describes under-60s and 61–180s bands in RFY context |
| Playtime per user | Qualified time played per eligible user | State the cap/definition and use distributions |
| Intentional co-play days | Days users intentionally play with friends | Separate from merely being in same server |
| Qualified sessions | Sessions that pass platform-defined meaningful-play filters | Do not equate to raw joins |
| Match completion | Completed matches / started matches | Segment by mode, map, role and party size |
| Rematch rate | Players starting another match / eligible match finishers | Avoid rewarding endless queue waiting |
| Invite conversion | Invited users who start / valid invite recipients | Attribute the invite channel |
| Crash/disconnect rate | Affected sessions / total sessions | Segment by device, OS, region, version |
| Progression conversion | Users reaching step n / users reaching step n-1 | Identify grind walls and confusing steps |

## Public Roblox platform and benchmark facts

- Roblox Creator Hub describes D1/D7/D30 cohort retention and recommends examining new-player cohorts over time.
- Roblox recommends focusing on the core loop, first-time user experience and performance to improve D1.
- Roblox recommends progression goals, content variety and balanced difficulty to improve D7.
- Roblox recommends meaningful endgame, content updates and social mechanics for D30.
- Roblox's analytics dashboard says similar-game benchmarks are available when the experience has at least 100 DAU. Benchmark scorecards show 50th–90th percentile ranges and use comparable games.
- Roblox says benchmark comparisons are guidance for creators, not a direct input to the discovery algorithm.
- Roblox discovery analytics show play-through, first-play bounce, play days and playtime as key signals, with D1, D2–7 and D8–28 views. Additional signals include intentional co-play days, qualified sessions and spending metrics.
- Roblox's 2026 Q3 shareholder communication said its Recommended for You improvements were optimized toward longer-term retention and personalization, and described incorporating player behavior, social graph, cohort and co-play signals. These statements describe platform-level strategy, not a disclosed ranking formula.

**Do not invent a universal Roblox D1/D7/D30 target.** Similar-game benchmarks vary by category, audience, platform and acquisition source. Use the live Creator Hub benchmark for Ruined Season's actual comparable set after it has enough eligible data.

## Retention funnel for Ruined Season

1. **Impression → qualified start:** does the icon/title promise match the actual match?
2. **Start → first meaningful action:** does a player understand their role and what to do?
3. **First action → first match outcome:** can the player participate and understand why the round ended?
4. **Outcome → rematch:** was the round fair, readable and satisfying?
5. **Day 1 return:** is there a reason to return, and was the first session smooth?
6. **Day 7 return:** is there mastery, role variety, map variety or a social reason to return?
7. **Day 30 return:** is there a living experience with meaningful new content, social continuity and long-term goals?

## Ruined Season-specific event taxonomy

Every event should include a stable schema version, timestamp, anonymous user/session identifiers, place, game version, mode, map, device class and acquisition cohort where allowed. Minimize personal data and never log chat content.

| Event | Trigger | Required properties |
|---|---|---|
| experience_start | Player enters experience | source, place, device, version |
| lobby_ready | Player is ready for queue | party size, queue wait |
| match_assigned | Role and match assigned | mode, map, role, party size |
| match_arrived | Player reaches reserved server | expected roster, arrival delay |
| first_meaningful_action | First valid gameplay action | action category, elapsed time |
| objective_started | Objective interaction begins | objective id, phase |
| objective_completed | Objective resolves | objective id, elapsed time |
| resource_collected | Resource gained | resource type, source |
| craft_completed | Craft succeeds | recipe id, elapsed time |
| shelter_state_changed | Shelter built/damaged/repaired | region, state, material |
| threat_telegraph_seen | Telegraph presented | ability id, range band, cue version |
| threat_ability_resolved | Ability outcome resolves | ability id, hit/miss/counter |
| survivor_state_changed | Survivor state changes | state, cause |
| escape_attempted | Escape action begins | route/objective, state |
| player_escaped | Individual escape completes | elapsed time, party status |
| match_result_finalized | Immutable match outcome | result id, result, roster fingerprint |
| reward_grant_resolved | Durable reward is resolved | result id, grant status, idempotency key |
| match_returned | Player returns to hub | result, return latency |
| rematch_started | Player starts another match | time since finish, same/new party |
| invite_sent / invite_joined | Intentional invitation and join | channel, party id |
| session_end | Session closes | duration, exit reason, disconnect flag |
| client_error | Client reports actionable error | category, version, device |
| server_health_sample | Server health sampled | server job, frame time, memory band |

## Required cohort breakdowns

- First-play week and date.
- Acquisition: Home/RFY, search, friend, external social, direct/other where available.
- Device: phone/tablet, desktop, console.
- Region/country only at an appropriate aggregate level.
- Mode: Forgotten Valley / Hollow Forest.
- Role: threat / survivor.
- Party size: solo, duo, small group, full party.
- Map and map version.
- New versus returning player.
- Game version and experiment variant.
- Performance bucket: stable, degraded, severe.
- Match outcome: win, loss, escaped, disconnected, incomplete.

Never publish tiny cohort slices that could expose individual players. Follow Roblox privacy and data-retention requirements.

## Core Ruined Season dashboard

### Acquisition and first session
- Impressions, play-through rate, qualified starts.
- First meaningful action median and p90 time.
- Under-60-second bounce and 61–180-second bounce.
- Tutorial/role comprehension.
- First match completion.

### Match quality
- Match completion by role and mode.
- Median/p90 queue and match duration.
- Threat win rate and survivor outcome rate.
- Individual escape rate.
- Objective completion and abandonment.
- Disconnects, server errors and late arrivals.
- Rematch rate and post-match satisfaction.

### Retention and social return
- D1, D7, D30 by first-play cohort.
- D2–7 and D8–28 play days.
- Returning users per cohort.
- Intentional co-play days.
- Invite conversion.
- Return rate by mode, role, device and party size.

### Reliability and fairness guardrails
- Crash/disconnect rate.
- Server frame-time and memory bands.
- Ping/latency distribution where safely available.
- Role assignment frequency and repeat-threat streak distribution.
- Outcome rates by skill/experience cohort.
- Report rate, quit rate and early-leave rate.
- Accessibility setting usage and cue comprehension.

## Experiment protocol

1. Write one falsifiable hypothesis before changing anything.
2. Define one primary metric and two or more guardrails.
3. Randomize eligible users where practical; do not compare unrelated cohorts.
4. Segment by device, source, mode, role and party size.
5. Run long enough for the metric to mature (D7 and D30 cannot be read early).
6. Report sample size, confidence interval, observation window and exclusions.
7. Keep a control group for material changes when practical.
8. Roll back if reliability, fairness, accessibility or player trust degrades.
9. Record negative and neutral results; do not publish only winners.
10. Avoid shipping simultaneous changes that make causal interpretation impossible.

## Ruined Season hypotheses to test, not assume

| Hypothesis | Primary metric | Guardrail |
|---|---|---|
| Faster role clarity improves D1 | D1 by new-player cohort | Role comprehension / fairness |
| Shorter queue wait improves first-session completion | First-match completion | Match quality and server fill |
| Fair threat rotation increases role satisfaction | Return rate by role | Role assignment parity |
| More distinct map layouts increase D7 | D7 by map exposure | Navigation errors / objective completion |
| Better rescue and co-play systems increase return | Intentional co-play days | Solo viability |
| Better threat telegraphs improve rematch | Rematch rate | Threat/survivor win-rate balance |
| Meaningful mastery goals improve D7/D30 | D7/D30 | Grind friction and completion |
| A satisfying match ending improves next-session intent | Rematch and D1 | Match duration / rage quit |

## Evidence boundaries

- **Platform verified:** metric definitions and official platform guidance.
- **Public benchmark:** comparison bands available inside Creator Hub for eligible experiences.
- **Ruined Season instrumented:** only after events are implemented, validated and privacy-reviewed.
- **Ruined Season measured:** only after enough mature cohorts exist.
- **Unknown:** competitor private D1/D7/D30, lifetime value, exact recommendation weights and any Ruined Season outcome not measured.

A third-party estimate of visits, CCU or average session duration is not a substitute for private cohort retention. Label it as a proxy and keep it out of the D1/D7/D30 table.

## Sources

1. Roblox Creator Hub — Retention: https://create.roblox.com/docs/production/analytics/retention
2. Roblox Creator Hub — Analytics: https://create.roblox.com/docs/production/analytics
3. Roblox Creator Hub — Analytics dashboard and benchmarks: https://create.roblox.com/docs/production/analytics/analytics-dashboard
4. Roblox Creator Hub — Discovery: https://create.roblox.com/docs/discovery
5. Roblox Q3 2026 shareholder communication: https://www.sec.gov/Archives/edgar/data/1315098/000162828026068235/ex991-q32026earningsshar.htm
6. Roblox Q2 2026 shareholder communication: https://www.sec.gov/Archives/edgar/data/1315098/000162828026051059/ex991-robloxq22026earnin.htm
7. GameAnalytics — 2026 Mobile & PC Gaming Benchmarks (2025 data; broad mobile/PC sample, not Roblox-specific): https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks
8. GameAnalytics — 2025 Mobile Gaming Benchmarks: https://www.gameanalytics.com/reports/2025-mobile-gaming-benchmarks

## Related vault notes

- [[Retention Data Dictionary and Instrumentation Blueprint]]
- [[Research/2026-12-26 Player Retention Data and AFTERLIFE Instrumentation Plan]]
- [[2019-2026 Roblox Retention Benchmarks and Ruined Season Measurement]]
- [[Player Retention Intelligence - Metrics and Playbook]]
- [[2026-12-26 Cross-Platform Trend Deep Research - 2019 to 2026]]
- [[Development Intelligence/Portfolio Knowledge Map]]


## Published benchmark reference points (use cautiously)

### Roblox-native comparison
Roblox's official Analytics dashboard explains that similar-experience benchmarks are displayed as a 50th–90th percentile range. Its documentation gives an **illustrative example** in which a D1 benchmark range is 12.11%–18.73%: 50% of similar experiences are at or below the lower boundary, while 10% are at or above the upper boundary. This is an example of how to interpret the dashboard, **not a universal current Roblox D1 benchmark** and not an Ruined Season target. The correct comparison is the live, category-/audience-matched benchmark shown for Ruined Season once eligible.

Roblox says the similar-experience benchmark scorecards are available after an experience reaches 100+ DAU. Benchmark comparison pools and tiers can change; read the current dashboard definitions when reviewing the numbers.

### Cross-platform mobile context (not Roblox-specific)
GameAnalytics' 2026 Mobile & PC Gaming Benchmarks report uses 2025 data from 16,000+ mobile games across nine regions (with separate PC coverage). Its mobile summary reports median D1 around 22%, D7 just under 4%, and D30 roughly 0.7–0.8%; top 1% mobile games were substantially higher. This is a broad mobile-games comparison, not a Roblox-native benchmark, not a survival-horror segment and not directly comparable to Roblox's first-party RFY cohorts. Use it only as outside context for how difficult long-term retention is in mobile gaming.

| Benchmark source | Population / period | Published reference | Appropriate use |
|---|---|---|---|
| Roblox Creator Hub | Similar experiences; live dashboard, eligibility and cohort definitions apply | Illustrative D1 P50–P90 example: 12.11%–18.73% | Interpret the Roblox dashboard's percentile bands; do not adopt as a fixed target |
| GameAnalytics 2026 report | 16,000+ mobile games, nine regions; 2025 data | Median D1 ~22%, D7 just under 4%, D30 ~0.7–0.8% | Broad mobile context only; not a Roblox comparator |

**Do not average these two sources.** Their populations, acquisition channels, event definitions, cohort rules and platform contexts differ.


## December 2026 Roblox discovery and retention update

### What changed in 2026

Roblox's June 15, 2026 discovery update expanded the Recommended for You (RFY) algorithm's measurement horizon from 7 days to 28 days. Roblox describes the goal as better recognizing games that keep players returning, playing over time, bringing friends and choosing to spend. The public signal hierarchy places these signals at the center:

1. Play-through rate (PTR).
2. First-play bounce rate.
3. Play days per user.
4. Playtime per user.
5. Intentional co-play days per user.
6. Qualified play sessions per user.
7. Spend days per user and Robux spent per user.

Do not interpret this as a guaranteed formula or a fixed weighting table. Roblox says signals work together and their influence can evolve. For Ruined Season, retention and actual player value remain the design priority; do not build manipulative loops to chase an opaque ranking system.

### Measurement break: October 12, 2026

Roblox announced a change to how impressions, clicks and plays from Home, Search and Charts are recorded. The updated pipeline is intended to lose fewer events when the app closes or crashes. Roblox warned creators to expect higher recorded impressions/clicks/plays and a small decrease in play-through rate, with minimal expected effect on relative recommendation position.

**Analysis rule:** annotate October 12, 2026 as a platform-wide measurement break. Do not interpret a discontinuity around that date as a sudden change in Ruined Season quality without corroborating in-game metrics. Preserve source and acquisition channel in all event records.

### Retention definitions and operating interpretation

- D1: a new player returns on the next day after their first-play day.
- D7: the cohort returns seven days after first play.
- D30: the cohort returns thirty days after first play.
- Roblox cohort charts use the date of first play; recent D7/D30 cohorts are incomplete until enough time has elapsed.
- Compare like with like: platform, acquisition source, age cohort where available, geography/language where relevant, and comparable game category.
- Keep recommendation-acquired users separate from users acquired through friends, search, ads, social media, notifications or other sources when evaluating RFY-specific signals.

### Ruined Season instrumentation priorities

Record the minimum useful event set with timestamps and stable anonymous player identifiers:
- session_started, session_ended, session_duration
- tutorial_started, tutorial_step_completed, tutorial_abandoned, tutorial_completed
- first_core_action, first_round_started, first_round_completed
- objective_started, objective_completed, objective_failed
- progression_milestone_reached, reward_earned, unlock_earned
- party_created, party_joined, friend_joined, intentional_co_play_session
- disconnect, crash_or_unexpected_exit where measurable
- return_session and return_day cohort markers

Attach context fields where appropriate: experience version, platform/device class, acquisition source, party size, map/mode, tutorial version, and experiment variant. Avoid collecting unnecessary personal data.

### Diagnosis matrix

| Observed pattern | Likely area to inspect | First diagnostic |
|---|---|---|
| Low play-through rate | Store presentation or audience mismatch | Verify title, icon, thumbnail and promise match actual gameplay |
| High first-play bounce | First minute / onboarding | Watch new-player sessions; inspect spawn clarity, controls, first objective and time-to-fun |
| Healthy D1, weak D7 | Progression and medium-term goals | Check whether players see a meaningful next milestone after first sessions |
| Healthy D7, weak D30 | Endgame and social reasons to return | Inspect mastery, varied goals, events, groups and meaningful updates |
| Low co-play | Social friction or weak shared value | Test party join, friend regrouping, shared objectives and post-round social flow |
| Short sessions with high completion | Core loop may be too thin | Test meaningful next-round choices, not artificial delay |
| Long sessions but poor return | Session may be compelling but lack future goals | Inspect progression clarity, saved goals and next-session anticipation |

### Experiment discipline

- Change one major variable per experiment where feasible.
- Define the target cohort, primary metric, guardrail metrics and minimum observation window before shipping.
- Use D1 for early onboarding readouts; do not call D7/D30 until cohorts mature.
- Track session quality and player feedback alongside duration. Longer sessions alone do not prove enjoyment.
- Segment results; an average can hide a broken mobile experience or a mode-specific failure.
- Keep a control group when practical. If sample sizes are small, label findings directional rather than statistically conclusive.
- Roll back changes that increase playtime by adding friction, confusion, coercion or unfairness.

### Source register

- Roblox Creator Hub, Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox Creator Hub, Get started with analytics: https://create.roblox.com/docs/production/analytics/get-started
- Roblox Creator Hub, Discovery: https://create.roblox.com/docs/discovery
- Roblox Creator Hub, Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox Developer Forum, Recommended For You Algorithm Improvements That Better Value Long-Term Retention (June 15, 2026): https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575
- Roblox Developer Forum, Improved Discovery Measurement in Creator Analytics (October 12, 2026): https://devforum.roblox.com/t/improved-discovery-measurement-in-creator-analytics/4930122
- Roblox Newsroom, Optimizing Discovery: How Great Games Reach Millions of Players on Roblox (June 15, 2026): https://about.roblox.com/en-nz/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox

### Evidence boundary

This note contains public platform documentation and a proposed Ruined Season measurement plan. It does not contain Ruined Season's private analytics, observed retention rates, causal experiment results or guaranteed discovery weights. Those require actual game telemetry and mature cohorts.


## Current Creator Hub discovery interpretation — refreshed 26 December 2026

The current Roblox Discovery documentation distinguishes recommendation acquisition from other acquisition sources:

- Recommended for You ranking is based on behavior from players who organically joined through the Home Recommended for You surface.
- Engagement from ads, curation, friends, search, social media and other sources can help a game enter consideration, but those cohorts are not counted in the RFY ranking stage described by the documentation.
- The currently published signal list includes play-through rate, first-play bounce rate, play days per user (D1, D2–7 and D8–28 periods), playtime per user, intentional co-play days, qualified play sessions, spend days and Robux spent per user.
- Roblox says the signals work together and can change; the documentation does not publish a permanent fixed weighting formula.
- Similar-experience benchmark games are for comparison only and do not themselves affect RFY ranking.

### Ruined Season analytics implementation consequence

Every acquisition/retention report should preserve source attribution. Never combine all new users into one RFY cohort and then attribute the result to recommendation ranking. For every cohort, record first-play date, source, platform, experience version, first-session completion, return days, session quality, intentional co-play and progression milestones. Keep product conversion and spend metrics in a separate panel from the core retention panel.

### Product-to-retention evidence caution

A cosmetic buyer may already be more engaged before purchasing. A higher D7/D30 return rate among buyers is not proof that the cosmetic caused retention. Analyze purchasers and non-purchasers as separate observational segments, and use randomized exposure or a suitable controlled design when estimating causal effect. Never make essential play or competitive fairness conditional on purchase.

### Additional current official source
- Roblox Creator Hub, Discovery (current page): https://create.roblox.com/docs/discovery
- Roblox Creator Hub, Retention (current page): https://create.roblox.com/docs/production/analytics/retention


## Platform context addendum — Roblox Replay 2026 (15 December)

Roblox's official 2026 Replay reports 130M+ daily active users, 90B+ hours on-platform, 3B+ hours per month spent playing with friends, 476M avatar appearance updates per day (+45% YoY), and horror search interest up 24% YoY. It also reports players trying about 18 new experiences and playing around 26 games per month on average.

These are platform-wide activity and survey-context indicators, **not Ruined Season retention metrics**. They do not provide Ruined Season D1/D7/D30, competitor private retention, or causal evidence that a specific social, cosmetic or horror feature improves return behavior. Use them to inform hypotheses about discovery competition, co-play and identity expression only.

Source: Roblox, *The 2026 Roblox Replay: What Players Searched, Wore, and Watched, and What Comes Next*, published 15 December 2026:
https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

## Current Creator Hub source cross-check — 26 December 2026

The current Discovery page explicitly lists the primary Recommended for You signals as play-through rate, first-play bounce rate, play days per user and playtime per user. It lists intentional co-play days, qualified play sessions, spend days and Robux spent per user as additional important signals. Play days and playtime are shown for D1, D2–7 and D8–28 periods; the documented playtime signal has a 60-minute per-user/per-game/per-day cap.

These RFY signals are based on players who organically joined through the Home Recommended for You surface. Keep them separate from users acquired through friends, search, ads, social media and other sources. Roblox says signals work together and may change; do not infer a permanent fixed formula.

Source: Roblox Creator Hub, Discovery:
https://create.roblox.com/docs/discovery

**Measurement guardrail:** Do not confuse the D8–28 RFY signal window with D30 cohort retention. Preserve the official definitions and cohort maturity rules for D1/D7/D30. Record the October 2026 measurement-pipeline break already documented above when comparing historical discovery analytics.

For the cross-disciplinary visual, audio, adaptive-design and product implications, see [[2026-12-26 Ruined Season Replay and Creator Hub Research Delta]].


## GameAnalytics 2026 Roblox benchmark update — 26 December 2026

GameAnalytics' *2026 Roblox Benchmark Report*, last updated 1 September 2026, analyzes 500+ Roblox titles with at least 1 million monthly active users during 1 August 2025–31 July 2026. It reports median game-level D1 retention of 10.3%, D7 of 1.6%, D30 of 0.5%, and median session length of 9.8 minutes. Reported percentile ranges include D1 P25 8.4% to P99 22.2%, D7 P25 1.0% to P99 9.1%, and D30 P25 0.3% to P99 4.7%.

**Interpretation boundary:** this is a third-party sample of established, very large Roblox experiences, not a representative new-game sample, not specific to asymmetric horror, and not Ruined Season telemetry. It is contextual benchmarking only. Do not set guaranteed targets or average it with mobile/PC benchmarks that use different populations and definitions.

Source: GameAnalytics, *2026 Roblox Benchmark Report*, updated 1 September 2026: https://www.gameanalytics.com/reports/2026-roblox-report

## Current visual/audio/product research link — 26 December 2026

See [[2026-12-26 Visual Audio Product and Retention Deep Research Expansion]] for the current visual/audio design evidence, creator-culture context, mobile/performance/accessibility gates and the distinction between platform-scale avatar expression and game-specific retention. See [[Products/Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] for the 8 visual + 4 audio proposal shortlist. No actual Ruined Season retention data exists in this evidence update.


## Roblox-specific external benchmark — GameAnalytics 2026 report

**Source:** GameAnalytics, *2026 Roblox Benchmark Report*, last updated 1 September 2026.  
**Observation window:** 1 August 2025–31 July 2026.  
**Sample:** 500+ Roblox titles that reached at least 1 million monthly active users; 4.76 billion sessions in the sample.  
**Unit:** individual game-level benchmark distributions, not a pooled all-Roblox new-player cohort.

| Retention metric | P25 | P50 (median) | P99 |
|---|---:|---:|---:|
| D1 | 8.4% | 10.3% | 22.2% |
| D7 | 1.0% | 1.6% | 9.1% |
| D30 | 0.3% | 0.5% | 4.7% |

GameAnalytics also reports D1 P75 at 12.9% and P90 at 15.9%. Do not infer unpublished D7/D30 percentile values from the chart or interpolate missing percentiles.

**How to use this benchmark:**
- It is a Roblox-specific reference and is more relevant than a generic mobile-game benchmark for platform context.
- It is still a selected sample of large, established experiences (1M+ MAU), not a representative sample of new, small or pre-launch games.
- It is not a guaranteed target, an official Roblox benchmark, or an Ruined Season forecast.
- Percentiles are calculated independently for each metric; do not infer that a game at P90 D1 is also P90 D7 or D30.
- Roblox Creator Hub's own similar-experience dashboard remains the preferred live comparison when Ruined Season becomes eligible.
- Keep this dataset separate from GameAnalytics' 2026 Mobile & PC report and Roblox's illustrative Creator Hub P50–P90 D1 example. The populations and methods differ; do not average them.

Source: https://www.gameanalytics.com/reports/2026-roblox-report

**Ruined Season status:** actual D1/D7/D30 remains Unknown / not measured. The external benchmark informs context only; it does not populate the game's own dashboard.


## Visual/audio product-to-retention experiment bridge — 26 December 2026

The product portfolio now has 12 detailed specifications and 12 proposed experiments. See [[Products/Ruined Season Visual and Audio Product Specifications]] and [[Research/Ruined Season Visual Audio Product Experiment Plan]]. These are experiment designs, not results or authorization to run tests.

| Product | Experiment | Primary outcome | Critical guardrails |
|---|---|---|---|
| V-01 Map identity/landmarks | E-01 | Navigation errors per defined route task | Objective completion, visibility, frame time, streaming |
| V-02 Role silhouettes | E-02 | Correct role/state classification | Hidden-information leakage, color-vision parity |
| V-03 Threat telegraphs | E-03 | Pre-resolution threat/counterplay comprehension | Win-rate balance, damage distribution, role quits |
| V-04 Objective HUD | E-04 | First objective action latency | Match completion, touch errors, obstruction |
| V-05 Phase transitions | E-05 | Correct phase identification | Visibility, discomfort, frame time |
| V-06 Action feedback | E-06 | Correct action-outcome attribution | Obstruction, server/client mismatch, performance |
| V-07 Lobby/queue clarity | E-07 | Queue abandonment | Wait time, fill quality, transfer reliability |
| V-08 Result/reward presentation | E-08 | Rematch start among eligible finishers | Durable reward correctness, support incidents |
| A-01 Threat sound grammar | E-03 / E-09 | Cue comprehension / detection | Audio-off parity, fairness, loudness, masking |
| A-02 Map sonic identity | E-10 | Correct map identification | Critical cue detection, fatigue, audio disable rate |
| A-03 Movement/material palette | E-11 | Material classification accuracy | Stealth fairness, cue masking, concurrency |
| A-04 UI/objective/result cues | E-12 | Correct interaction-result attribution | Audio-off parity, cue confusion, loudness |

### Interpretation rules

- Comprehension tests are leading indicators, not retention outcomes.
- D1/D7/D30 are downstream cohort outcomes and require mature first-play cohorts; do not promise that a product will lift them.
- Use one pre-registered primary metric per experiment and report guardrails even when results are negative.
- Calculate sample size from Ruined Season baseline rates and a pre-agreed smallest effect worth shipping. No sample size or success threshold is fabricated here.
- For shared match state, randomize by match/server; for private UI, randomize by player; for parties, use party assignment when treatment consistency requires it.
- The current project dashboard still prohibits testing, playtesting, Studio execution, implementation and deployment. These experiment definitions remain dormant until the owner explicitly authorizes a bounded test.


## Official Creator Hub cohort refresh — 26 December 2026

See [[Research/2026-12-26 Ruined Season Visual Audio Retention Deep Research Delta]] for the full source register and current evidence synthesis.

Roblox's current retention documentation confirms that D1, D7 and D30 charts use the same first-play-date cohort basis. Its cohort table supports daily cohorts over 10 days and weekly cohorts over 10 weeks; newer cohort analysis also exposes cumulative 7D playtime per user and revenue/conversion measures where applicable. D7 and D30 remain unavailable until the cohort has matured. Roblox has also moved stickiness reporting toward DAU/MAU. Preserve the platform's definitions rather than inventing substitutes.

### Current data availability ledger

| Measure | Ruined Season status | Permitted interpretation |
|---|---|---|
| Actual D1 / D7 / D30 | **Unknown / not measured** | No eligible private cohort data was supplied. |
| Daily / weekly new-user cohorts | **Not supplied** | Populate only from authorized Creator Hub analytics after launch and cohort maturity. |
| 7D playtime per user | **Not supplied** | Do not infer from public CCU, visits or session-length anecdotes. |
| DAU / MAU stickiness | **Unknown / not measured** | Requires actual experience analytics. |
| Role/map/device/party retention splits | **Unknown / not measured** | Requires sufficiently large, privacy-safe cohorts. |
| Competitor private retention | **Unknown unless published with auditable methodology** | Popularity proxies are not retention. |

### First-session measurement refinement

Roblox's current onboarding and retention guidance supports a short, contextual first-time experience, step-level funnel instrumentation, first meaningful action timing and diagnosing the largest drop-off. Its retention guidance recommends getting to the fun in five minutes or less. Treat that as platform guidance, not an Ruined Season measured target. Preserve both step completion and failure/abandonment events; report median and p90 time-to-first-action.

### Acquisition and cohort separation

Retain acquisition source on first-play cohorts. Do not pool Home/Recommended for You traffic with friend, search, external, direct or paid acquisition when making discovery or causal claims. Use daily/weekly cohort maturity, sample size, timezone, numerator, denominator and version in every report.

**Execution gate:** current project dashboard still prohibits tests, playtests, Studio execution, implementation and deployment. This refresh is documentation only; no live data collection is claimed.


## Additional independent evidence — social coordination and match fairness (26 December 2026)

### Friend-party play is not automatically a retention win
A 2025 ICIS study using data from a commercial online multiplayer game found that teaming with friends could reduce performance and subsequent gameplay when coordination was difficult; engagement was higher where friend schedules and coordination were easier. This does not establish the same causal effect for Ruined Season, but it warns against treating party size or friend invites as a retention metric by themselves.

**Ruined Season implication:** measure party formation, party queue wait, role composition, failed joins, late arrivals, friend rejoin, match completion and rematch separately. Compare party and solo cohorts while controlling for acquisition source, device and player tenure. Optimize coordination friction, not just party adoption.

Source: https://aisel.aisnet.org/icis2025/hti/hti/33/

### Match quality and churn
A 2024 study of approximately six million matches and more than 262,000 players found churn increased when players were matched against stronger opponents in a competitive game. This is context-specific evidence, not a direct estimate for asymmetric horror.

**Ruined Season implication:** report role-specific win/loss, counterplay success, early exits, rematch and party retention. Do not use overall win rate alone; perceived fairness, role imbalance and matchmaking friction may be hidden in aggregate metrics.

Source: https://pmc.ncbi.nlm.nih.gov/articles/PMC10839887/

### External Roblox benchmark interpretation
GameAnalytics' 2026 report covers 500+ Roblox titles with at least 1M monthly active users during August 2025–July 2026. In that established-game sample, median game-level retention was D1 10.3%, D7 1.6%, D30 0.5%; D1 p25 was 8.4% and p99 22.2%; D7 p25 was 1.0% and p99 9.1%; D30 p25 was 0.3% and p99 4.7%. Median game-level session length was 9.8 minutes, p75 12.0 and p90 14.7.

These are not new-game targets and not Ruined Season results. The report's sample is deliberately restricted to large established games; compare Ruined Season primarily against its own mature cohorts and Creator Hub's eligible similar-experience benchmarks.

Source: https://www.gameanalytics.com/reports/2026-roblox-report


## 2026-12-27 addendum — progression, quests and earned-currency measurement

This addendum connects the new Salvage/XP/quest/prestige systems to the existing retention measurement plan. It does not claim that these systems improve retention; all effects remain hypotheses until mature cohorts are observed.

### Required event and cohort dimensions

Add the following product events to the event schema:
- QuestBoardViewed, DailyQuestProgressed, DailyQuestCompleted, WeeklyQuestProgressed, WeeklyBoardCompleted, ThreatSpecialistMilestoneCompleted.
- SalvageSourceGranted, SalvageSinkCommitted, SalvageBalanceSnapshot, CosmeticAcquiredWithSalvage, CosmeticAcquiredWithRobux.
- MatchXPGranted, CareerLevelIncreased, PrestigeAvailableViewed, PrestigeConfirmed, PrestigeCompleted, CareerMilestoneUnlocked.
- CosmeticCopyReserved, CosmeticCopyConsumedOnDeath, CosmeticCopyReturnedAfterEscape, CosmeticCopyTransferred, CosmeticCopyRecovered.

Every event should include a stable event/schema version, server timestamp, user cohort ID where allowed, transaction/MatchId/QuestId/CosmeticId references as applicable, role, map, platform/device, new-vs-returning cohort and party/solo dimensions where privacy rules permit. Avoid raw chat, voice or unnecessary personal data.

### Measures

Measure:
- Daily quest board view → first progress → completion → reward credited funnel.
- Weekly objective selection and completion distribution; which objectives are skipped.
- Threat specialist progress distribution and completion time; compare against actual role assignments.
- Salvage by source, sinks by SKU/category, earned balance distribution, spend velocity, time-to-first-purchase and time-between-copy acquisitions.
- Salvage purchase route versus Robux route by SKU/category, while keeping each route and actual Robux paid distinct.
- XP per valid match by role/map/party/device, level-up frequency, time-to-Level 25/50/75/100, first-prestige time, prestige adoption and share of players who continue above 100 without prestiging.
- Cosmetic-copy loss rate by death, return rate after survival/escape, duplicate-copy storage, trades/gifts and post-loss repurchase behaviour.
- D1/D7/D30 first-play cohort return and play days for players who view/complete quests, players who purchase with Salvage, players who purchase with Robux, and players who prestige.

### Interpretation guardrails

- Quest completion is an engagement diagnostic, not a retention result.
- Do not compare quest completers with non-completers as if the quest caused retention; high-intent players are more likely to complete quests. Use cohort/time controls or a properly designed experiment.
- Do not target higher session minutes at the expense of player satisfaction. Salvage time grants are intentionally capped and only accrue in active match roles, not idle lobby time.
- Do not require daily login streaks to receive core progression rewards.
- Report mature cohort sample size and uncertainty. D7/D30 results must not be declared before cohorts mature.
- Segment Threat/Suvivor outcomes; aggregate metrics can hide queue-role assignment and asymmetric match fairness effects.

For the detailed economy and reward policy, see [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] and [[Research/2026-12-27 Ruined Season Progression, Soft Currency and Quest Systems Research Delta]].
