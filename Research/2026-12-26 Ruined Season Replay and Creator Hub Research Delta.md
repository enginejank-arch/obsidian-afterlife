# Ruined Season — Roblox Replay and Creator Hub Research Delta

**Research date:** 26 December 2026  
**Status:** Public-source research addendum and design implications; not an approved design change.  
**Project scope:** Ruined Season, Roblox asymmetric multiplayer survival horror; The Forgotten Valley and The Hollow Forest.  
**Execution boundary:** Documentation only. No Studio execution, testing, playtesting, implementation, asset upload or deployment.

## 1. Why this delta exists

The vault already contains four 1,000-entry visual/audio idea banks, two 1,000-entry ranked audits, a 12-candidate product proposal catalog and a retention measurement atlas. This note adds the latest official Roblox Replay and Creator Hub guidance, clarifies how those sources should affect Ruined Season, and records what cannot be inferred from public data.

## 2. Verified Roblox platform context: 2026 Replay

Roblox's December 15, 2026 Replay reports:
- More than 130 million daily active users and more than 90 billion hours spent on Roblox during 2026.
- More than 3 billion hours per month spent playing with friends.
- 476 million avatar appearance updates per day, up 45% year over year.
- Horror was the seventh-most-searched query on Roblox in 2026, up 24% year over year.
- Players tried about 18 new experiences per month and played around 26 games per month on average.
- Action, shooter and RPG playtime were the fastest-growing genres across the platform.
- Roblox reported that 83% of surveyed U.S. Gen Z players say socializing and hanging out is important to their community; 84% of U.S. players surveyed said self-expression is a big part of what community means to them.

**Interpretation limits:** These are platform-wide totals or survey findings with their own populations and methods. They are not Ruined Season player counts, retention rates, conversion rates, market-size estimates for survival horror, or evidence that any specific feature causes retention. The reported search-to-play example for one horror experience is an individual case, not a general conversion benchmark.

### Ruined Season implications (inference, not measured outcome)

1. Make the premise legible immediately. Players sample many experiences, so the title, icon, first screen and first meaningful action should communicate asymmetric survival horror without a long explanation.
2. Make co-play intentional. Parties, regrouping, rescue coordination and shared match stories should create value without making solo entrants helpless.
3. Give identity room without competitive distortion. Role-safe silhouettes, profile presentation and optional social expression fit the platform context; threat, objective and hazard readability remain non-negotiable.
4. Treat horror as an opportunity, not a template. Preserve Ruined Season's own disaster-survival and player-controlled-threat premise; do not clone a trending kiosk, mascot or analog-horror format.
5. Design for repeat play through mastery, fair role rotation, map/match variation and meaningful social continuity, not artificial waiting or grind.

## 3. Current Creator Hub discovery signals

The current Roblox Discovery documentation describes the following Recommended for You signal priorities:
- Most important: play-through rate, first-play bounce rate, play days per user and playtime per user.
- Additional important signals: intentional co-play days per user, qualified play sessions per user, spend days per user and Robux spent per user.
- Play days and playtime are shown across D1, D2–7 and D8–28 periods. The documentation describes a maximum of 60 minutes per user, per game, per day for the playtime signal.
- These signals are based on users who organically joined from the Home Recommended for You surface. Engagement from users first acquired through ads, friends, search, social media and other sources is not counted in the RFY ranking stage described by the documentation.
- Roblox says signals work together and may change. It does not publish a permanent fixed weighting formula.

**Measurement consequence:** Preserve acquisition-source attribution. Do not combine all traffic into one cohort and call it an RFY result. Keep platform discovery signals distinct from first-party D1/D7/D30 cohort retention and from product analytics.

## 4. Visual design requirements reinforced by current Creator Hub guidance

Roblox's adaptive-design documentation emphasizes:
- Input fluidity across touch, gamepad, keyboard/mouse and supported input modes.
- Responsive layouts across screen sizes and orientations.
- Dynamic sizing and text/content wrapping.
- Legibility, high contrast and clear hierarchy at small-screen and distant-TV viewing sizes.
- Input-aware prompts and accessible focus/navigation behavior.

Roblox's performance guidance emphasizes designing for low-end devices early, monitoring memory and frame rate, using streaming appropriately, reusing assets/materials and controlling expensive rendering work.

### Ruined Season application

- Preserve the approved midnight-blue, charcoal, storm-grey, muted-teal, weathered-green and ash-grey foundation with restrained ember/amber accents.
- Keep survivor, Warden and disaster-threat silhouettes readable in monochrome and at distance.
- Use shape, icon and value contrast as well as color; never encode critical role or danger state by color alone.
- Make objectives, interactables, hazards, shelter state and threat telegraphs visually distinct from decorative lore.
- Ensure atmospheric fog, weather, particles and lighting do not hide routes or telegraphs at lower quality levels.
- Keep HUD, prompts, captions and interaction targets responsive to device and input.
- Reserve spectacle for moments that do not obscure player control or competitive information.

These are design requirements and future verification criteria. They do not authorize testing during the current design-only phase.

## 5. Audio design requirements reinforced by the historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established)

The approved direction calls for environmental ambience, wind, rain, thunder, distant creature sounds, shelter ambience, exploration music, disaster warnings, combat/damage sounds and character interactions. It requires tension without exhaustion, distinctive creature sound and original identity.

### Ruined Season application

- Give each map a recognizable original motif family, while keeping essential gameplay cues consistent and learnable.
- Structure threat abilities as warning, impact and aftermath; pair essential audio with visual/text information.
- Keep direction and distance cues useful on headphones, phone speakers and mono playback.
- Use dynamic ambience and controlled silence rather than constant loudness.
- Vary repeated movement and environmental loops without making sound patterns ambiguous.
- Protect voice/chat intelligibility and provide volume, caption and reduced-intensity options.
- Keep paid/personal audio expression outside the competitive information mix. Critical threat, objective, hazard and accessibility cues remain universal.

## 6. Retention evidence: what can and cannot be filled in today

The vault contains public retention guidance and an Ruined Season instrumentation plan. No private Ruined Season telemetry or mature player cohorts were supplied. Therefore:
- Actual Ruined Season D1, D7 and D30 values remain **Unknown / not measured**.
- Public platform DAU, total hours, visits, CCU, searches, avatar updates, video views and average session duration are not substitutes for Ruined Season cohort retention.
- Competitor private retention and lifetime value remain unknown unless a developer publishes auditable cohort data.
- Roblox RFY discovery signals are not the same thing as the game's own D1/D7/D30 dashboard.
- A longer session is not automatically a better session; diagnose confusion, forced waiting and performance problems rather than optimizing duration alone.

### Minimum Ruined Season cohort dimensions

First-play cohort/date, acquisition source, platform/device class, game version, map/mode, role, party size, first-session completion, match completion, first meaningful action, intentional co-play, disconnect/performance status and experiment variant. Aggregate or suppress small cohorts to protect privacy.

### Core retention and experience measures

- D1, D7 and D30 cohort return rates, only after each cohort has matured.
- D2–7 and D8–28 active play days.
- First-play bounce and time to first meaningful action.
- First-match start/completion and match abandonment.
- Rematch and return-to-hub behavior.
- Intentional co-play days, party regrouping and invite conversion.
- Role/mode/device-specific return rates.
- Disconnects, crashes, server health and early exits.
- Progression milestones and earned unlocks, including evidence of grind friction.

### Experiment rules

Pre-register one falsifiable hypothesis, one primary metric and guardrails. Randomize where practical, segment by source/device/role/mode/party size, wait for mature cohorts, report sample size and uncertainty, record neutral/negative results, and roll back changes that harm fairness, accessibility, reliability or player trust. Do not treat observational purchaser differences as causal product retention lift.

## 7. Maximum research workstream register

This is a coordinated multi-workstream research synthesis, not a claim that independent human researchers or external agents were deployed.

| Workstream | Evidence base | Output / status |
|---|---|---|
| Platform and genre trends | Roblox filings, Replay, official discovery guidance | Trend atlas + this current-source delta |
| Visual design breadth | 1,000 canonical prompts + 1,000 distinct generated concepts | Complete idea banks |
| Visual prioritization | 1,000-entry Ruined Season heuristic audit | Complete; editorial ranking only |
| Audio design breadth | 1,000 canonical prompts + 1,000 distinct generated concepts | Complete idea banks |
| Audio prioritization | 1,000-entry Ruined Season heuristic audit | Complete; editorial ranking only |
| Retention intelligence | Roblox cohort definitions, RFY signals, benchmark context, event taxonomy | Retention evidence atlas; no private Ruined Season telemetry |
| Product translation | Cross-filter visual/audio ideas through map identity, product fit and fairness gates | 8 visual + 4 audio candidate proposals; not approved or live |
| Cross-check and synthesis | Compare project direction, platform evidence, mobile/performance, accessibility and evidence limits | Swarm synthesis and this delta |

## 8. Product pipeline status

The primary feature destination is [[Ruined Season Visual and Audio Product Portfolio]], which contains 8 visual and 4 audio feature packages with P0/P1 priorities, outcomes, scope and acceptance checks. These are concrete experience products, not automatically paid items.

A separate [[Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] contains 8 visual-forward and 4 audio-forward optional cosmetic/presentation proposals. It is a distinct monetization proposal layer, not the main feature portfolio and not a live Roblox shop.

The highest-ranked raw ideas are not automatically products: many are core UI feedback, movement, warning or navigation cues that must remain free and universal. Both product layers require owner approval before implementation; the cosmetic catalog additionally requires explicit monetization approval. No product IDs, prices, uploaded assets, purchase grants or publication were created.

## 9. Source register

1. Roblox, *The 2026 Roblox Replay: What Players Searched, Wore, and Watched, and What Comes Next*, 15 December 2026: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
2. Roblox Creator Hub, Discovery (current documentation): https://create.roblox.com/docs/discovery
3. Roblox Creator Hub, Retention: https://create.roblox.com/docs/production/analytics/retention
4. Roblox Creator Hub, Adaptive design guidelines: https://create.roblox.com/docs/production/publishing/adaptive-design
5. Roblox Creator Hub, Design for performance: https://create.roblox.com/docs/performance-optimization/design
6. Roblox Creator Hub, Analytics dashboard: https://create.roblox.com/docs/production/analytics/analytics-dashboard
7. Historical reference only: [[Games/Project 001 - AFTERLIFE/Legacy/Art Direction Bible v1.0]]
8. Ruined Season [[2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan]]
9. Ruined Season [[Ruined Season Visual Design Audit - All 1000 Ranked]] and [[Ruined Season Audio Design Audit - All 1000 Ranked]]

## 10. Truth and approval boundary

- **Verified:** official public platform facts and published Creator Hub guidance.
- **Inferred:** design implications for Ruined Season.
- **Hypothesis:** proposed features or experiments that need later validation.
- **Unknown/private:** actual Ruined Season retention, private competitor analytics and unreported causal effects.
- **Proposed:** product candidates awaiting explicit owner approval.
- **Owner-approved:** only what the vault's approved design documents and direct owner decisions explicitly approve.

Research does not silently change the approved game, authorize monetization, or override the project's design-only execution boundary.


## Roblox-specific retention benchmark cross-reference

The retention atlas and data dictionary now include GameAnalytics' 2026 Roblox Benchmark Report: 500+ established titles with 1M+ MAU, observed 1 August 2025–31 July 2026, covering 4.76B sessions. Reported median D1/D7/D30 is 10.3% / 1.6% / 0.5%. D1 P75/P90/P99 is 12.9% / 15.9% / 22.2%; D7 P25/P99 is 1.0% / 9.1%; D30 P25/P99 is 0.3% / 4.7%.

This is a large-game selected sample, not a new-game target, official Roblox target or Ruined Season forecast. Percentiles are independently calculated per metric. Actual Ruined Season retention remains Unknown / not measured.

Source: GameAnalytics, *2026 Roblox Benchmark Report* (last updated 1 September 2026): https://www.gameanalytics.com/reports/2026-roblox-report


## Six-file idea-bank inventory clarification

This document's reference to four principal visual/audio libraries names the canonical Roblox visual/audio prompt banks and the Ruined Season-specific generated visual/audio concept banks. The full Research Authority and Evidence Map and Research Library Index also enumerate two additional, separately indexed research-generated distinct-concept files: [[Research/1,000 Distinct Visual Design Concepts - Research Generated]] and [[Research/1,000 Distinct Audio Design Concepts - Research Generated]]. The complete file-level inventory is six separate 1,000-entry files. The two additional files are not silently merged into the four principal libraries, and file-level separation does not establish item-level semantic uniqueness. Preserve all six; do not claim 6,000 unique ideas without an item-level comparison.
