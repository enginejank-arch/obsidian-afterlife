# Player Retention Intelligence - Metrics and Playbook

> **Lifecycle:** Supporting historical playbook. Use [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] for canonical current metric definitions and measurement design, [[Research/2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]] for public evidence ledger entries, and [[Research/Retention Data Dictionary and Instrumentation Blueprint]] for event/data fields.

**Scope:** Roblox player retention, public signals, measurement, and design levers.

## 1. What retention means
Retention is the share of a new-player cohort that returns after a defined interval. Roblox Creator Hub defines D1, D7, and D30 retention using the cohort's first-play date:
- **D1:** returned the following day.
- **D7:** returned after one week.
- **D30:** returned after 30 days.

Retention is a cohort metric, not total visits, concurrent users, favorites, or average session time.

## 2. The public/private data boundary

| Signal | Publicly observable? | What it can tell us | What it cannot prove |
|---|---|---|---|
| Current concurrent users | Often yes | Current demand and time-of-day patterns | Cohort retention or satisfaction |
| Peak concurrent users | Often yes | Maximum event/viral scale | Durable audience |
| Total visits | Usually yes | Accumulated traffic | Unique players or return frequency |
| Favorites / likes | Usually yes | Some degree of intent or approval | D1/D7/D30 |
| Like-to-dislike ratio | Often yes | Broad sentiment proxy | Why players churn |
| Update dates / changelog | Often yes | Live-ops cadence | Update effectiveness |
| Search trends | Sometimes | Discovery intent | Actual play conversion |
| YouTube/TikTok views | Yes, where public | Creator attention and cultural reach | Game retention |
| D1 / D7 / D30 | Generally private to owner | Actual cohort return behavior | Cannot be inferred accurately from visits |
| Average session time | Private dashboard metric | Depth of session engagement | Return behavior alone |
| Payer conversion / ARPPU / LTV | Private dashboard metrics | Monetization quality | Not reliably inferred from shop prices |
| Funnel completion | Private dashboard metric | Where players leave onboarding/progression | Requires analytics instrumentation |

**Important:** Never label an estimated value as observed retention. Public proxies should be explicitly labeled as proxies.

## 3. Roblox discovery signals
Roblox's public Discovery documentation describes the Recommended for You system as prioritizing long-term player value. Publicly documented high-priority signals include:
1. Play-through rate: whether users start after seeing the experience recommended.
2. First-play bounce: whether new users leave after a very short session.
3. Play days per user.
4. Playtime per user.

Other factors and their weighting can change. Do not attempt to game one metric. Improve the player experience and measure organic cohorts separately from paid, social, search, or other acquisition sources.

## 4. Roblox Creator Analytics metrics to track

| Metric | Definition / use | Diagnostic question |
|---|---|---|
| D1 / D7 / D30 retention | Cohort return rate | Are first-time players coming back? |
| Average session time | Time per session | Is the session satisfying or confusingly long? |
| Play-through rate | Click/impression to play | Does the title, icon, and promise convert? |
| First-play bounce | Early exits | Does the first minute deliver the promise? |
| Play days per user | Unique days active | Is there a reason to return across the week? |
| Funnel completion | Step-to-step progression | Which onboarding or objective step loses players? |
| Payer conversion | Share of users who pay | Is the offer valuable and well-timed? |
| ARPPU | Average revenue per paying user | Are purchases valuable without being coercive? |
| Revenue per user | Monetization across audience | Is the economy healthy at scale? |
| Refunds / complaints | Trust and product quality | Is the offer clear and delivered correctly? |

Roblox's Creator Hub says developers can use retention cohorts and recommends focusing D1 on the core loop, first-time user experience, and performance. For D30, it highlights an ending system, more content, and social mechanics. It gives a common cadence example of small updates every 2–4 weeks and larger feature updates every 2–3 months. This is guidance, not a universal law.

## 5. Retention design levers

### D1: First-session return
- Show the actual game fantasy immediately.
- Minimize lobby friction, loading, confusing menus, and forced tutorials.
- Deliver a meaningful first success quickly.
- Make the core loop obvious and satisfying.
- Avoid early difficulty spikes, performance problems, and unclear controls.
- End the first session with a clear next objective.

### D7: Weekly return
- Add a reason to return that is not merely a login chore.
- Rotate optional challenges, maps, modifiers, or events.
- Give groups a reason to coordinate.
- Use visible progression and mastery goals.
- Make updates understandable to returning players.
- Avoid punishing missed days with unrecoverable progression.

### D30: Long-term return
- Provide an endgame after the main progression is complete.
- Expand mastery, collection, creative projects, or competitive depth.
- Add social systems: parties, trading, guilds, PvP, tournaments, leaderboards.
- Keep a sustainable release rhythm.
- Preserve fairness and catch-up routes.
- Make old content remain useful where possible.

## 6. Retention by core-loop family

| Loop family | Primary return driver | Failure mode | Best diagnostic |
|---|---|---|---|
| Pet/item collection | Completion, rarity, trading, evolution | Grind without meaningful decisions | Collection completion and return cohorts |
| Roleplay/social sandbox | Friends, identity, new social scenarios | Empty servers, no activities | Play days/user, party joins, friend return |
| Round-based competitive | Skill mastery, rank, rematches | Imbalance, stale maps, toxic play | Match completion, rematch rate, D7 |
| Horror/co-op survival | New threats, teamwork, discovery | Repetition, unfair deaths, long downtime | Run completion, group return, D7 |
| Tycoon/building | Expansion, creativity, showcase | Slow early progress, repetitive chores | Progression funnel, project completion |
| Fishing/exploration | Discovery, rare finds, completion index | Idle grind, unclear odds | Zone progression, collection completion |
| Meme/social competition | Novelty, rivalry, clips, events | Trend decay, shallow loop | Return cohorts after viral acquisition |
| Fashion/identity | Self-expression, themes, collection | Paywall fatigue, weak voting quality | Play days, outfit creation, repeat participation |

## 7. Observable retention proxies for competitor research
Use a proxy panel, not a fake retention score:
- CCU stability across weekdays and weekends.
- CCU after major update windows.
- Peak-to-baseline decline after viral events.
- Monthly visit trend and search interest.
- Favorites gained relative to visit growth (directional only).
- Update frequency and whether updates bring visible activity.
- Creator coverage persistence, not just one viral clip.
- Social features: parties, trading, groups, guilds, co-op roles, private servers.
- Collection/progression depth visible to a new player.
- Player sentiment from public comments and community discussions.

Suggested classification:
- **Durable signal:** activity remains meaningful months after the launch/update spike.
- **Event signal:** activity repeatedly rises around scheduled events.
- **Viral spike:** huge short-lived peak followed by steep decline.
- **Creator-dependent:** activity appears tightly coupled to a few creator pushes.
- **Socially durable:** recurring friend/group behavior is visible across time.

## 8. Competitor retention evidence: examples
- **Brookhaven:** long-running social sandbox; its persistent roleplay space and low-friction re-entry are plausible retention strengths. Roblox reported it led 2026 by total hours played.
- **Adopt Me!:** long-running pet collection, trading, and event cycles are plausible repeat-play drivers; Roblox identified it as a durable favorite in 2026.
- **Murder Mystery 2:** short repeatable rounds plus collection/trading support longevity; Roblox also identified it as a durable favorite.
- **Blox Fruits:** long progression, mastery, collection, and PvP create long-term goals; it remained a top-five 2026 title by hours played.
- **Grow a Garden / Steal a Brainrot:** strong 2025 viral scale demonstrates discovery power, while reported normalization after peak illustrates why peak CCU is not a retention metric.
- **99 Nights in the Forest:** escalating co-op survival creates replayable run structures and group dependency; it was among top titles in 2026.

These are design inferences from public patterns, not measured retention rates.

## 9. A/B test and update evaluation template
For every update:
1. Write the hypothesis before shipping.
2. Define the target cohort and acquisition source.
3. Record baseline D1, D7, D30, session time, funnel completion, and performance.
4. Change one major variable where possible.
5. Compare like-for-like cohorts and account for seasonality.
6. Check negative side effects: bounce, crashes, reports, refunds, sentiment, and economy inflation.
7. Keep, revise, or roll back based on evidence.
8. Document the result and the next experiment.

### Experiment log
| Date | Change | Hypothesis | Cohort | D1 | D7 | D30 | Session time | Funnel | Revenue/user | Decision |
|---|---|---|---|---|---|---|---|---|---|---|
| YYYY-MM-DD |  |  |  |  |  |  |  |  |  |  |

## 10. Practical target setting
Do not apply universal D1/D7/D30 benchmarks without genre, platform, acquisition source, and cohort context. Use Roblox Creator Analytics' similar-experience benchmarks when eligible (Roblox documents scorecards for experiences with 100+ DAU). Set targets against the game's own baseline and comparable cohorts. A small improvement that persists across cohorts is more meaningful than a single launch-day spike.

## 11. Source links
- Roblox Creator Hub: Retention — https://create.roblox.com/docs/production/analytics/retention
- Roblox Creator Hub: Analytics — https://create.roblox.com/docs/production/analytics
- Roblox Creator Hub: Discovery — https://create.roblox.com/docs/discovery
- Roblox Creator Hub: Discovery FAQ — https://create.roblox.com/docs/discovery-faq


## 12. December 2026 benchmark and discovery update

### Roblox discovery signals: 28-day horizon
Roblox announced in June 2026 that Recommended For You expanded from a 7-day proxy view to a 28-day view. The published signal framework distinguishes:
- Day 1 retention.
- Days 2–7 retention.
- Days 8–28 retention.
- Play-through behavior and first-play bounce.
- Session quality, including playtime and play days.
- Intentional co-play.
- Spend days and Robux spent per user.

Roblox lists play-through rate, first-play bounce, play days per user and playtime per user among its highest-priority public signals. Co-play, qualified sessions and spend are additional signals. The exact weighting can evolve. Optimize for genuine player value rather than trying to manipulate one metric.

### Public benchmark: GameAnalytics 2026
GameAnalytics' 2026 Roblox Benchmark Report analyzes 500+ experiences with at least 1 million monthly active users, covering Aug 2025–July 2026. It reports:
- Median D1 retention: **10.3%**.
- Median D7 retention: **1.6%**.
- Median D30 retention: **0.5%**.
- Median player opens Roblox about three times daily.
- 44% of players in its dataset used both mobile and PC.

**Interpretation warning:** these are benchmarks among large established experiences, not a target for every new game and not necessarily representative of small launches or every genre. Use genre and acquisition-source cohorts before comparing.

### Platform-scale context: Roblox 2026 Replay
Roblox's Dec. 15, 2026 Replay reported:
- More than 130 million daily active users and over 90 billion hours on-platform in 2026.
- Brookhaven RP led 2026 by total hours played.
- Steal An Egg peaked above 14 million concurrent users in September after launching in July.
- Players explored about 18 new experiences monthly and played around 26 total experiences monthly.
- More than 3 billion hours per month were spent playing with friends.
- Players made 476 million avatar appearance updates daily.

These platform-wide values describe scale and discovery behavior; they are not retention rates for an individual experience.

### 2025 viral scale and decay
Newzoo's March 2026 analysis, using RoMonitor Stats data, reported Grow a Garden at 12.3 billion quarterly visits in Q2 2025 and Steal a Brainrot at 26.4 billion in Q3. It also documented rapid post-peak normalization: Grow a Garden fell out of the top 10 by December and Steal a Brainrot monthly visits declined about 30% from August to December. This is a useful warning: peak CCU and visits prove reach, not durable retention.

### Practical measurement protocol
1. Split cohorts by first-play date, acquisition source, device, region, and new/returning status.
2. Record D1, D7, D28 (and D30 for continuity with common benchmarks), play days, session length, bounce, and first-session funnel completion.
3. Track friend joins, party sessions, intentional co-play days, rematches, group return, and trade completion where relevant.
4. Compare pre-update and post-update cohorts only after accounting for acquisition mix, seasonality, platform changes and major creator campaigns.
5. Track monetization separately: payer conversion, spend days, revenue per user, ARPPU, refunds and purchase complaints.
6. Pair quantitative results with crash rate, load time, device performance, moderation reports and player feedback.
7. Record the hypothesis and the result for every major update. Never claim causation from a simple before/after correlation.

### Source links for this update
- Roblox, Optimizing Discovery (June 15, 2026): https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- GameAnalytics, 2026 Roblox Benchmark Report: https://www.gameanalytics.com/reports/2026-roblox-report
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Newzoo, Bigger, faster, more concentrated: the top Roblox experiences of 2025 (March 4, 2026): https://new.newzoo.com/articles/top-roblox-experiences-2025


## 13. Verified December 26, 2026 Creator Hub signal definitions

The current Roblox Discovery documentation provides more detail than the older shorthand list. For organic users acquired through the Recommended for You Home sort, it describes these signals and time windows:

| Priority grouping | Signal | What to measure |
|---|---|---|
| Highest | Play-through rate | Share of recommendation impressions that result in a play |
| Highest | First-play bounce | Early exits, segmented into under 60 seconds and 61–180 seconds |
| Highest | Play days per user | Day 1, Days 2–7, and Days 8–28 |
| Highest | Playtime per user | Day 1, Days 2–7, and Days 8–28; documented cap of 60 minutes per user, per game, per day for this signal |
| Important | Intentional co-play days per user | Return days with friends via join, invites, or private servers |
| Important | Qualified play sessions per user | Meaningful sessions from Home recommendations, filtering accidental clicks and quick bounces |
| Important | Spend days per user | Unique days a player spends Robux in the experience |
| Important | Robux spent per user | Average Robux spend for the relevant organic cohort |

**Acquisition-source caveat:** Roblox states that ranking-stage engagement, monetization and retention are based on users who organically joined from Recommended for You. Users first acquired from ads, curation, search, charts, friends, teleport, notifications, or social sharing are treated differently in that ranking stage. Keep acquisition sources separate in your own analytics rather than blending all traffic into one number.

**Operational implication:** diagnose in this order: (1) does the promise earn a play, (2) does the first session avoid a fast bounce, (3) do players return across days, (4) do sessions remain meaningful, and then (5) do friends and optional purchases add durable value? A high spend signal cannot compensate for a weak first session or poor return behavior.

### Official source
- Roblox Creator Hub, Discovery, accessed 2026-12-26: https://create.roblox.com/docs/discovery
- Roblox Creator Hub, Discovery FAQ, accessed 2026-12-26: https://create.roblox.com/docs/discovery-faq
- Roblox Creator Hub, Retention, accessed 2026-12-26: https://create.roblox.com/docs/production/analytics/retention


## 2026 discovery and lifecycle update
Roblox's June 15, 2026 discovery update expanded Recommended For You from a 7-day view to a 28-day view. Roblox describes early signals for day 1, days 2–7 and days 8–28, alongside more granular play-through, session-quality and spending signals. This reinforces the need to optimize for long-term player value, not just an attractive thumbnail or launch spike.

### Practical lifecycle map
| Stage | Player need | Product intervention | Primary measurement |
|---|---|---|---|
| 0–10 sec | Understand the promise | Start in the playable loop; communicate controls | First-play bounce |
| 10–60 sec | Experience the promise | Fast first action and clear payoff | Play-through; early bounce |
| First session | Find a reason to continue | Short goal arc, visible progress, fair reward | Qualified sessions; session quality |
| Day 1 | Remember and return | Meaningful continuation and social connection | D1 return |
| Days 2–7 | Discover depth | Mastery, varied goals, friend play | D2–7 return; play days |
| Days 8–28 | Form a habit | Sustainable updates, identity, community rituals | D8–28 return; playtime; co-play |
| Re-entry | Trust the update | Honest patch notes and immediate new activity | Reactivation cohort |

### 2026 signal interpretation
- Roblox describes signals including play-through, first-play bounce, play days, playtime, intentional co-play, qualified sessions, spend days and Robux spent. Use Creator Analytics for your own experience.
- Recommended For You ranking-stage signals are not a universal public leaderboard. Acquisition-source boundaries matter; do not assume traffic from ads, search, social shares or friends is measured identically to organic Recommended For You traffic.
- The public 2026 Replay says players try about 18 new experiences and play around 26 total monthly. This indicates fierce attention competition and multi-game behavior, not a guaranteed churn rate for any individual experience.
- GameAnalytics' 2026 report benchmark previously captured in this playbook reports median D1 10.3%, D7 1.6%, D30 0.5% among 500+ experiences with at least 1M MAU (Aug 2025–Jul 2026). This is an established-experience sample and must not be used as a launch target or universal Roblox benchmark.

### New sources
- Roblox discovery update: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next


## Roblox retention evidence: platform signals vs experience cohorts

Roblox's current Recommended For You documentation names play-through rate, first-play bounce, play days per user and playtime per user among the most important signals. Intentional co-play days, qualified play sessions, spend days and Robux spent are also used. These are platform recommendation signals derived from users who organically joined from the RFY surface, not a public per-game leaderboard and not a substitute for the developer's complete analytics.

### Official discovery interpretation
- Roblox expanded RFY from a 7-day proxy view to a 28-day view in June 2026, covering day 1, days 2–7 and days 8–28.
- Roblox explicitly says no single metric determines ranking. The signals work together.
- A temporary drop in play-through can occur when impressions expand to new audiences; diagnose acquisition source and cohort mix before concluding the game regressed.
- Creator Analytics is the correct place to inspect experience-specific retention and acquisition.

### 2026 platform context
Roblox's Dec 15, 2026 Replay reports more than 130M daily active users and 90B hours on-platform, 476M daily avatar updates, and average monthly exploration of about 18 new experiences and 26 total experiences per player. These figures underline the scale and attention competition, but do not imply a single experience should expect those user counts.

### Retention measurement guardrails
1. Report D1, D7 and D30 by first-play cohort and define timezone/day boundaries.
2. Segment organic RFY, search, direct links, sponsored ads, friends and external creator traffic.
3. Separate new, returning and reactivated users.
4. Track device class, geography, party size and session length.
5. Pair retention with first-session funnel metrics: first action, first reward, first social interaction, first failure and first return intent.
6. Audit survivorship bias: a stable DAU can hide a shrinking new-player cohort or churn masked by acquisition.
7. Do not optimize for time-on-platform through forced waits, AFK rewards or confusing friction. Measure qualified play and player satisfaction alongside minutes.

### Official source links
- Roblox discovery update: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Creator Hub Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
