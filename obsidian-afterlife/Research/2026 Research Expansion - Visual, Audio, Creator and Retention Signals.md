# 2026 Research Expansion - Visual, Audio, Creator and Retention Signals
**Research cut-off:** 26 December 2026  
**Purpose:** add dated late-2026 evidence and turn the 2,000-item visual/audio libraries into testable design research.  
**Evidence labels:** Verified = platform/company/research publication; Observed = publicly visible; Hypothesis = design inference to test.

## 1. Late-2026 market evidence

| Platform / signal | Reported result | Window / source | Interpretation limit |
|---|---:|---|---|
| Roblox daily active users | 130M+ | 2026 Replay, Dec 15 2026 | Platform scale, not a single game's audience |
| Roblox hours played | 90B+ | 2026 Replay, 2026 | Aggregate time, not retention rate |
| Avatar updates | 476M per day | 2026 Replay, 2026 | Strong identity/expression activity; not unique users |
| New experiences tried | ~18 per player/month | 2026 Replay | Discovery is competitive; not proof each player sampled 18 distinct genres |
| Total experiences played | ~26 per player/month | 2026 Replay | Suggests multi-game behavior and frequent switching |
| Top game by hours | Brookhaven RP | 2026 Replay | Hours ranking differs from CCU, visits and revenue |
| TikTok Live gaming hours | 2.5B | H1 2026, Stream Hatchet / GameSquare | Third-party estimate; Live only |
| TikTok Live gaming hours growth | +96% YoY | H1 2026 | Market growth, not Roblox-only growth |
| TikTok gaming short-form views | 5.0T | H1 2026, third-party report | View definition/platform coverage may differ from platform-native reporting |
| Roblox TikTok Live watch hours | 613M | H1 2026, third-party report | Watch-time share is not in-game playtime or retention |
| YouTube Gaming watch hours | 8.8B | Full-year 2025, Stream Hatchet / GameSquare | Live-stream watch hours, not total YouTube video views |
| YouTube Gaming growth | +12% YoY | Full-year 2025 | Third-party market estimate |
| Gaming Shorts uploads | 67.2M | 2025, Stream Hatchet / GameSquare report coverage | Upload count does not equal unique creators or audience reach |

### What changed in 2026
1. **Roblox discovery is more explicitly long-horizon.** The Recommended For You system expanded from a 7-day view to 28 days, with day 1, days 2–7 and days 8–28 signals. Design for return value, not just click-through.
2. **Roblox behaves like a multi-experience entertainment network.** The average player samples many experiences monthly. The first session must quickly prove the promise, while the game needs a distinct reason to be chosen again.
3. **Short-form and livestream are complementary.** Short clips can demonstrate a moment; live content can sustain shared suspense, creator interaction and community events. Build moments that work in both formats, but do not assume video views convert to players.
4. **Identity remains a major surface.** Daily avatar updates are an aggregate action count, not unique people, but reinforce the value of readable, expressive and socially visible identity systems.
5. **Breakout scale can arrive quickly.** Roblox reports Steal An Egg exceeded 14M concurrent users around eight weeks after launch. This is an exceptional outlier, not a planning baseline.

## 2. Visual design research: principles behind the 1,000-item library

Roblox Creator Hub documents global lighting, local light sources, Atmosphere, dynamic Clouds and post-processing effects. Use these as production controls, not decoration for its own sake:
- **Readability before spectacle:** player, hazard, objective and route must remain separable at phone size and low graphics quality.
- **Value hierarchy:** use brightness and contrast to distinguish interactive objects from scenery. A beautiful environment that hides the next action is a usability failure.
- **Color semantics:** assign stable meanings to colors; never make color the only carrier of critical information. Pair with icon, shape, text or animation.
- **Landmark navigation:** repeat a small set of distinctive silhouettes and landmarks so players can orient without a minimap.
- **Controlled atmosphere:** fog, bloom, depth of field and color grading should reinforce mood while preserving edge contrast and target visibility.
- **Motion budget:** reserve high-frequency motion and particles for meaningful events; constant motion competes with gameplay and increases device cost.
- **Identity as social proof:** avatars, emotes, cosmetics and personal spaces should read clearly at common camera distances and in compressed video.
- **Thumbnail-to-game continuity:** the first playable area should deliver the visual promise made by the icon and thumbnail. Avoid misleading visual bait.
- **Performance is part of art direction:** establish budgets for transparency, particles, lights, texture detail and post effects on low-end phones.
- **A/B test visual changes:** compare first-action time, objective comprehension, wrong turns, frame rate, play-through and cohort return; do not judge only by developer taste.

### Visual prototype scorecard
Rate each from 1–5, then test with real players:
1. 1-second recognition: can a new player identify the main subject?
2. 5-second comprehension: can they locate the objective and next action?
3. Silhouette uniqueness: is the subject recognizable without color?
4. Mobile legibility: does it survive a small screen and low quality?
5. Gameplay contrast: are threats, teammates, pickups and routes distinguishable?
6. Social/video value: does it read in a screenshot or compressed vertical clip?
7. Accessibility: does it avoid color-only communication and excessive flashes?
8. Performance: does it preserve frame time on low-end hardware?
9. Production sustainability: can the team create consistent content at this quality?
10. Brand coherence: does it strengthen a recognizable visual identity?

## 3. Audio design research: principles behind the 1,000-item library

Roblox Creator Hub audio documentation supports spatial/2D audio routing and non-destructive effects including equalization, compression, reverb and chorus. These are useful tools when applied with intent:
- **Information hierarchy:** essential gameplay cues must cut through ambience and music without becoming painfully loud.
- **Distinct cue grammar:** assign consistent sonic signatures to confirm, warn, fail, reward, progress and social interaction.
- **Spatial truth:** use 3D positioning and attenuation for world sources; use 2D/UI audio for interface information that must remain clear regardless of camera position.
- **Contextual acoustics:** reverb can communicate room size; EQ can muffle underwater audio; compression can reduce extreme level differences. Avoid using effects just because they are available.
- **Dynamic music:** transition by gameplay state, intensity or location. Use clean loop points and avoid abrupt, fatiguing restarts.
- **Mix translation:** test phone speakers, headphones, mono playback, crowded servers and low-volume settings.
- **Accessibility parity:** never make a critical warning audible-only. Pair it with a visual or haptic-equivalent cue where possible; provide volume controls and avoid excessive strobing/audio spikes.
- **Fatigue control:** limit repeated high-frequency UI pings, randomized variation within a recognizable family, and provide quiet zones or ambience reduction.
- **Creator-ready sound moments:** distinctive but original sounds can make a clip recognizable; avoid copying trending songs or sounds without rights.
- **Performance and licensing:** use original, commissioned or properly licensed audio; stream and preload selectively; audit asset permissions before release.

### Audio prototype scorecard
Rate each from 1–5:
1. Meaning clarity: can players infer what happened?
2. Priority: does the cue survive a busy mix?
3. Emotional fit: does it match the event and game identity?
4. Spatial plausibility: does distance/direction feel correct?
5. Mix translation: does it work on phone speakers and headphones?
6. Fatigue: does repetition remain tolerable over 20 minutes?
7. Accessibility: is essential information also visual?
8. Dynamic range: are peaks controlled without flattening impact?
9. Performance: are streaming and playback costs acceptable?
10. Rights safety: are ownership and usage permissions documented?

## 4. Creator distribution: design for three content lengths

| Format | Job | Strong game ingredients | Avoid |
|---|---|---|---|
| 5–15 second Short/TikTok | Stop scroll; explain one moment | Immediate visual change, readable stakes, surprising outcome, recognizable cue | Slow setup, tiny UI, context-dependent jokes |
| 30–90 second clip | Show a mini-story | Escalation, near miss, reveal, transformation, social reaction | Repetitive footage without a payoff |
| 10–30 minute video / livestream | Sustain a session narrative | Goals, player stories, progression, community events, viewer challenges | Empty downtime, unclear rules, pay-to-win pressure |

**Creator-format test:** for every major update, record (a) a 7-second cold open, (b) a 30-second story arc, and (c) a 10-minute session with a clear goal. If the feature only works after a long explanation, simplify its presentation.

## 5. Retention: translate discovery signals into product tests

Roblox's June 2026 discovery update describes a 28-day measurement window and distinct signals covering early retention, later retention, play-through, session quality, intentional co-play and spend. Use the Creator Analytics dashboard for actual experience-level values. Public CCU, visits and video views cannot substitute for cohort retention.

| Lifecycle | Player question | Design response | Measure |
|---|---|---|---|
| First 10 seconds | What is this and what can I do? | Show the core action immediately; avoid mandatory exposition | First-play bounce; time to first action |
| First 60 seconds | Did the promise deliver? | One complete, understandable action/payoff | Play-through; early exit |
| First session | What is my next goal? | Short arc, visible progress, fair reward | Session quality; qualified play |
| Day 1 | Why return tomorrow? | Unfinished meaningful goal, new content, social continuity | D1 cohort return |
| Days 2–7 | Is there depth? | Skill mastery, varied goals, friend play, fair progression | D2–7 return; play days |
| Days 8–28 | Is this a habit/community? | Sustainable cadence, identity, social rituals, long-term goals | D8–28 return; playtime; co-play |
| Re-engagement | Is the update worth my time? | Specific, honest update notes and immediate new activity | Reactivation cohort; update exposure |

### Experiment rules
- Change one major variable per experiment where possible.
- Define the target cohort and observation window before shipping.
- Track guardrails: crash rate, latency, session quality, fairness, reports, and spending complaints.
- Segment new vs returning players, device class, acquisition source and party size.
- Do not celebrate a session-time increase if it comes from confusing UI, forced waiting or AFK farming.
- Do not claim causal lift from a before/after comparison without controlling for seasonality, acquisition mix and concurrent updates.

## 6. Sources added in this expansion
- Roblox, **The 2026 Roblox Replay**, 15 Dec 2026: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox, **Optimizing Discovery**, 15 Jun 2026: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- Roblox Creator Hub, **Lighting and effects**: https://create.roblox.com/docs/environment
- Roblox Creator Hub, **Audio effects**: https://create.roblox.com/docs/audio/effects
- TikTok, **TikTok Next 2026**: https://newsroom.tiktok.com/introducing-tiktok-next-2026-our-trend-forecast-for-marketers-for-the-year-ahead
- TikTok / Stream Hatchet, **State of TikTok Live for Gaming H1 2026** (reported 13 Nov 2026): https://www.nasdaq.com/press-release/gamesquares-hatchet-publishes-tiktok-live-gaming-h1-2026-report-2026-11-13
- GameSquare / Stream Hatchet, **2025 YouTube Gaming Trends Report** (5 Mar 2026): https://investors.gamesquare.com/news/news-details/2026/GameSquares-Stream-Hatchet-Publishes-2025-YouTube-Gaming-Trends-Report/default.aspx
- YouTube, **The year on YouTube: topics, creators, music and podcasts that defined 2025**: https://blog.youtube/culture-and-trends/end-of-year-summary-2025/

## 7. Confidence and caveats
- Roblox first-party Replay and discovery documentation are primary sources for Roblox platform metrics and recommendation signals.
- Stream Hatchet/GameSquare figures are third-party estimates; TikTok Live and YouTube Gaming scopes are not interchangeable.
- The 2,000 visual/audio concepts remain a curated creative library, not 2,000 independently validated interventions. Use the scorecards and experiments above to discover which ideas work in a specific game and audience.
- Public creator coverage and visible game activity are discovery proxies. Private cohort retention, conversion and LTV require owner analytics access.
