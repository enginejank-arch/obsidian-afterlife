# Ruined Season — Cross-Platform Trend & Retention Evidence Refresh
**Research date:** 2026-12-26 | **Coverage:** 2018–2026 | **Status:** Evidence synthesis and design recommendations, not approved design changes.
**Boundary:** Documentation/research only. No testing, playtesting, Studio execution, source implementation or deployment.

## Executive synthesis
The strongest cross-platform pattern is participatory entertainment: audiences want to inhabit, customize, replay, discuss, remix and share a world—not only watch it. Ruined Season's opportunity is a cinematic co-op survival-horror match that produces legible high-stakes moments, social stories, distinctive threat signatures and reasons to return without monetizing competitive power.

Evidence labels: **Verified** = platform/company source; **Observed** = publicly visible behavior; **Inference** = design implication, not causal proof; **Unknown/private** = not recoverable from public popularity.

## Eight-year trend synthesis

| Era | Roblox / UGC | YouTube | TikTok / short-form | Design implication |
|---|---|---|---|---|
| 2018–2019 | Roleplay, simulators, tycoons, obbies, collection and avatar identity established formats. | Personality-led gameplay, tutorials, challenges, animation and long-form creator series. | Musical memes, edits and quick remix formats emerged as global short video expanded. | Make the fantasy instantly legible; give creators a repeatable premise. |
| 2020 | At-home social play accelerated; Roblox reported 75B YouTube video views for 2020. | YouTube Gaming reported 100B gaming watch hours and 40M+ active gaming channels. | Short-form entertainment and gaming clips benefited from at-home consumption; comparable Roblox retention data is not public. | Low-friction social entry and replayable sessions matter. |
| 2021 | Persistent social worlds, roleplay, avatar expression and user-made experiences grew. | Gaming expanded through challenges, lore, animation, roleplay and creator personalities. | Gaming crossover with anime, sports and sandbox recreation became visible in TikTok's trend reporting. | Build a world that supports direct play and fan interpretation. |
| 2022 | Roblox reported 54.1M DAU in Q1 2022; creator-made experiences and avatar culture were major surfaces. | Roblox-related video and creator ecosystems became major discovery channels. | TikTok reported 3T gaming-related video views in 2022. | Creator discovery is a distribution surface; create moments worth clipping. |
| 2023 | Social play, live events, creator economies and genre crossover matured. | Shorts, livestreams, long-form, podcasts and fandom formats coexist. | TikTok's Gaming Trend Report highlighted Actionable Entertainment, Making Space for Joy and Community-Built Ideals. | Make moments actionable and remixable, not merely spectacular. |
| 2024 | Roblox identified growth in horror, open-world action, social co-opetition, driving/racing and arcade sports. | Dress to Impress-related video titles generated 4B+ views in 2024. | Sound-led formats, aesthetic vlogs, throwbacks and reusable filming formats persisted. | Strong silhouettes, transformations, social comparison and distinctive audio travel well. |
| 2025 | Roblox reported 88.7B hours engaged, 50M+ daily searches and 274M daily avatar updates; one in five game-related TikTok videos in July/August mentioned Roblox globally. | Roblox-related videos surpassed 1T lifetime YouTube views. | Roblox became a major share of gaming short-form conversation in the cited summer window. | Avatar identity, social participation and creator-native hooks are core. |
| 2026 | Roblox reported 130M+ DAU, 90B+ hours, 476M daily avatar updates; horror searches rose 24% YoY; action, shooter and RPG playtime grew fastest. | YouTube year-end trend coverage continued to feature creator-built Roblox experiences and fandom. | Gaming remains creator/community culture; public evidence is strongest for remix, sound and challenge formats, not private retention. | Horror is timely; differentiation, co-play, mastery and durable return loops matter more than copying a viral theme. |

**Comparability warning:** Platform totals use different definitions, time windows and reporting methods. Do not graph them as one normalized series unless denominator and methodology match.

## Current platform evidence

### Roblox
1. 2026 Replay reports 130M+ DAU and 90B+ hours spent on platform; 476M avatar updates per day, up 45% year over year.
2. Horror was the seventh-most-searched query in 2026, up 24% YoY. Roblox reports 85% of users searching “shawarma” went on to play Scary Shawarma Kiosk: The ANOMALY. This is a specific search-to-play example, not a general conversion benchmark.
3. Brookhaven RP ranked first by total hours played in 2026; the top five also included Steal An Egg, 99 Nights in the Forest, Blox Fruits and Adopt Me!.
4. Action, shooter and RPG were the fastest-growing playtime genres. Players sampled about 18 new experiences and played around 26 games per month on average.
5. Players spent over 3B hours per month playing with friends; Roblox reports 83% of surveyed U.S. Gen Z players say socializing/hanging out is important to their community.
6. Roblox's June 2026 discovery update expanded Recommended For You from a 7-day view to a 28-day view to better measure long-term retention.

### YouTube
1. YouTube reported Roblox-related videos passed 1T lifetime views in August 2025 (global, lifetime).
2. YouTube's 2025 year-end trends included Roblox UGC hits such as Grow a Garden and Steal a Brainrot among top trending topics.
3. Creator-native franchises, Shorts, music discovery, livestreams, lore, challenges and fan edits create multiple entry points into an IP.
4. Views are reach, not unique players, conversion or in-game retention.

### TikTok
1. TikTok's 2023 Gaming Trend Report reported 3T gaming-related video views in 2022.
2. Durable themes: actionable entertainment, making space for joy, community-built ideals, game edits, cosplay/real-life crossover, fan challenges, speedruns and self-imposed replay rules.
3. TikTok's 2024 trend digest documented sound chains, music throwbacks, reusable visual formats and aesthetic vlogs; trends can return and evolve.
4. Use original/licensed sound and game-owned visual signatures. Do not build around an unlicensed trending song.

## Ruined Season design translation
Apply trends to the owner-approved five-map/two-pillar V1 scope: Hollow Forest/Warden, Rookery Fairgrounds/Bellman and Ashglass Foundry/Breaker for monster survival; Forgotten Valley/Tempest and Cinderline Ridge/Wildfire for disaster survival. Do not dilute the asymmetric survival-horror identity.

### Visual priorities
1. Readable threat silhouette at distance and on low graphics settings.
2. Distinct role color language reinforced by shape and iconography; never color alone.
3. Telegraph rings, directional environmental cues and clear safe/unsafe states.
4. Map landmarks visible through fog and weather without removing atmosphere.
5. Survivor silhouettes and carried-object readability.
6. Shelter damage states readable at a glance.
7. Objective progress represented in-world as well as in HUD.
8. Cinematic round-start reveal without delaying player control.
9. Spectator/replay-friendly framing for clutch rescues and escapes.
10. Cosmetics never obscure hitboxes, role recognition or threat cues.

### Audio priorities
1. Unique two-to-four-note identity for Ruined Season and each map.
2. Threat ability signature with warning → impact → aftermath structure.
3. Directional spatial audio for threat approach and danger, paired with visual indicators.
4. Dynamic ambience reacting to weather, shelter state and threat proximity.
5. Survivor communication cues distinguishable from UI and danger cues.
6. Material-specific footsteps with controlled variation and repetition limits.
7. Short objective-completion and rescue stingers.
8. Adaptive music intensity states with smooth transitions and deliberate silence.
9. Mobile-speaker and mono-compatible critical cues.
10. Creator-friendly original motifs recognizable in short clips.

### Creator/discovery moments
- Near-miss rescue with readable cause and consequence.
- Last-second shelter repair during a threat phase.
- Threat ability recognizable before impact.
- Role-specific clutch save or coordinated escape.
- Map event that changes tactics, not only scenery.
- Fair, funny social interactions between threat and survivors.
- Post-match recap that tells a story without shaming players.
- Shareable highlight with privacy-respecting defaults and no mandatory sharing.

## Player retention: measurement truth
Roblox Creator Hub defines cohort retention:
- **D1:** player returns the following day.
- **D7:** player returns after one week.
- **D30:** player returns after 30 days.

Track cohorts by acquisition source, device, party size, role, map, first-session completion and version. Keep organic Recommended For You cohorts separate from paid, friend, search and social traffic.

| Metric | Diagnosis | Ruined Season design lever |
|---|---|---|
| Play-through rate | Does the promise earn a start? | Accurate icon/title/thumbnail; clear role fantasy |
| First-play bounce | Do new users leave quickly? | Fast loading, role clarity, low-friction first match |
| D1 | Does first session create a return reason? | Complete core loop, fair match, clear next goal |
| D7 | Do progression/social reasons persist? | Role mastery, map knowledge, social continuity |
| D30 | Do endgame/live content sustain value? | Mastery goals, new scenarios, seasonal content |
| Play days/user | Frequency of meaningful return | Rotating but fair objectives and social plans |
| Session time | Depth and pacing, not “longer is always better” | Match pacing, meaningful downtime, satisfying endings |
| Funnel completion | Where players become confused | Onboarding and objective clarity |
| Payer conversion / ARPPU | Monetization quality | Optional cosmetic value, transparent offers |
| Party continuity | Multiplayer friction | Reliable rematch, party persistence, clear queue state |

### Retention rules
- Explain the two-sided fantasy and get players into meaningful action quickly.
- Teach the core loop through play, not a long forced tutorial.
- Threat counterplay must feel learnable and fair; unreadable surprise becomes frustration.
- Give both roles mastery and social recognition; avoid survivor-only progression.
- Match ending provides closure, rewards, recap and a clear next step.
- Keep the eight-player minimum as an approved constraint until owner changes it; queue-time mitigation remains a design question, not approved AI fill.
- A 2–4 week minor / 2–3 month major update cadence is a planning hypothesis from Roblox guidance, not a universal law.
- Monetization prioritizes cosmetics, identity and optional convenience; never sell competitive threat power or survival advantage.

## Public benchmark and inference policy
Do not invent universal D1/D7/D30 targets. Roblox Creator Analytics offers similar-experience percentile comparisons where eligible and recommends using the game's own cohorts. Public visits, CCU, favorites, likes, search volume, social views and update frequency are demand/discovery proxies—not retention. Private retention must be measured after instrumentation exists.

Every future claim should record: claim; metric; numerator; denominator; geography; period; source; source date; confidence; limitation.

## 2027 watchlist (hypotheses)
- Faster creator iteration and AI-assisted production.
- Stronger identity expression through avatar movement, emotes and fashion.
- Family/co-play and cross-generational social play.
- Music events and licensed/creator-owned sound as gathering points.
- Horror remains year-round with seasonal spikes.
- Cross-platform franchise loop: play → clip → creator remix → friend invitation → return.

## Sources
- Roblox, 2026 Replay (15 Dec 2026): https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox, 2025 Replay (16 Dec 2025): https://about.roblox.com/newsroom/2025/12/roblox-replay-decoded-search-style
- Roblox, Discovery: https://create.roblox.com/docs/discovery
- Roblox, Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Roblox, Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox, Analytics: https://create.roblox.com/docs/production/analytics
- Roblox, Engagement: https://create.roblox.com/docs/production/analytics/engagement
- Roblox, 2026 discovery update (15 Jun 2026): https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox, Genre Insights (18 Jul 2024): https://about.roblox.com/newsroom/2024/07/roblox-genre-insights-what-will-you-create-next
- YouTube, Roblox 1T views (7 Aug 2025): https://blog.youtube/culture-and-trends/roblox-1-trillion/
- YouTube, 2025 year-end trends (2 Dec 2025): https://blog.youtube/culture-and-trends/end-of-year-summary-2025/
- YouTube / Think with Google, 2025 trends: https://business.google.com/en-all/think/search-and-video/2025-youtube-trends/
- TikTok, What's Next Gaming Trend Report (13 Jul 2023): https://newsroom.tiktok.com/whats-next-gaming-2023?lang=en
- TikTok, Year on TikTok 2023: https://newsroom.tiktok.com/year-on-tiktok-2023?lang=en
- TikTok for Business, Throwbacks & Comebacks (25 Apr 2024): https://ads.tiktok.com/business/en-GB/blog/tiktok-trends-digest-throwbacks-and-comebacks

## Vault navigation
- [[README - Trend Intelligence Vault]]
- [[Research/2019-2026 Roblox YouTube TikTok Trend Intelligence]]
- [[Player Retention Intelligence - Metrics and Playbook]]
- [[1,000 Visual Design Ideas for Roblox Experiences]]
- [[1,000 Audio Design Ideas for Roblox Experiences]]
- [[2026 Research Expansion - Visual, Audio, Creator and Retention Signals]]


## Scope update — 2026-12-27

The two-map premise in this dated research was superseded by owner approvals OD-063/OD-064. The first two maps remain initial visual/design anchors, but the current V1 scope is five dedicated map/threat combinations and every map must support 1 Survivor + 1 human controller. OD-060 subsequently approved scale-up beyond that floor. Exact maximum population, Survivor/controller ratio, additional human-controller policy and scaling curve remain TBD.
