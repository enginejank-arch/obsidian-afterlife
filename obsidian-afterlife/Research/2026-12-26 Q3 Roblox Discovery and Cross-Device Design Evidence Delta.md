# 2026-12-26 — Q3 Roblox Discovery and Cross-Device Design Evidence Delta

**Status:** Public-source research update and design implications; not a production approval.  
**Project:** AFTERLIFE, Roblox asymmetric multiplayer survival horror.

## 1. Executive delta

1. Roblox's Q3 2026 shareholder letter says its Home recommendation system was further personalized in Q3, including age-cohort data in algorithm weighting, after the Q2 shift toward long-term retention. The letter reports 138 million DAUs and says the changes improved platform retention and monetization in the quarter. This is platform-level reporting, not an AFTERLIFE forecast.
2. Roblox's August 2026 creator announcement says Home recommendations now better recognize long-term retention together with sustainable monetization. Roblox's own FAQ explains that RFY ranking signals are based on users who organically joined from the RFY Home sort. Do not mix RFY-acquired cohorts with search, friends, paid ads, external social or other acquisition sources when diagnosing RFY performance.
3. GameAnalytics' 2026 Roblox report adds cross-device and session context: among its broad pool of 17,000+ integrated Roblox games, 44.00% of players used both PC and mobile over the measured period, 40.76% PC only and 11.55% mobile only. In its separate 500+ games with 1M+ MAU sample, median game session length was 9.8 minutes and median sessions per player per day was 1.56. These are different populations/units and are not AFTERLIFE targets.
4. Roblox's current adaptive-design and hardware-testing guidance reinforces a visual/audio product requirement: adapt to changing input type, screen size and orientation; verify real phone touch targets; and test audio on phone speakers as well as headphones.

## 2. Verified public evidence

### 2.1 Recommendation-system changes

- **15 June 2026:** Roblox described extending Recommended for You measurement from a 7-day to a 28-day horizon, with first-day, days 2–7 and days 8–28 signals. Source: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- **6–20 August 2026:** Roblox announced and then rolled out a Home recommendation update that better recognizes long-term retention and sustainable monetization together. Roblox explicitly advises creators with low retention to focus on core gameplay first. Source: https://devforum.roblox.com/t/boost-your-discovery-by-building-games-people-want-to-play/4779042
- **Q3 2026:** Roblox's shareholder letter says Q3 recommendation refinements improved personalization, including incorporating age-cohort data into algorithm weighting; Roblox reported 138M DAUs and described platform-level improvements in retention and monetization. Source: https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf

**Interpretation:** discovery is not a static scorecard. Cohort mix and personalization can change even when the game itself does not. Keep dated release/version annotations and acquisition-source segmentation in every experiment readout. Do not attempt to infer or collect age data outside Roblox-approved analytics and applicable privacy requirements.

### 2.2 The organic RFY boundary

Roblox's Discovery FAQ states that the key RFY signals are based on users who organically joined from the RFY Home sort. It distinguishes those users from players first acquired through ads, curation, friends, search, social media and other sources. Source: https://create.roblox.com/docs/discovery-faq

**Operational rule:** preserve a mutually exclusive first-touch acquisition-source field, plus a separate subsequent-touch history if needed. Never attribute friend- or creator-acquired retention to RFY organic ranking.

### 2.3 Cross-device behavior and session context

GameAnalytics' 2026 Roblox Benchmark Report (updated 1 September 2026) covers:
- **Player/device mix:** full GameAnalytics pool of 17,000+ integrated Roblox games. 44.00% of players used both PC and mobile during the measured period; 40.76% PC only; 11.55% mobile only; console combinations accounted for 3.69%. This is player-level device coverage across the period, not the percentage of sessions on each device.
- **Game-level session length and frequency:** separate sample of 500+ titles with at least 1M MAU, observed August 2025–July 2026. Median session length 9.8 minutes; median 1.56 sessions per player per day.
- **Retention:** same large-established-title sample reports median D1 10.3%, D7 1.6%, D30 0.5%. These are context for large established games, not a new-game benchmark or AFTERLIFE target.

Source: https://www.gameanalytics.com/reports/2026-roblox-report

Do not combine the device-coverage denominator with the 1M+ MAU game-level benchmark denominator. Do not infer that longer sessions cause better retention.

## 3. Visual design implications

- Design the visual system for **input and display transitions**, not only a fixed device class. A player may switch from touch to gamepad or mouse/keyboard mid-session.
- Use responsive hierarchy: critical live-match information remains visible; secondary panels can collapse or reflow on narrow displays.
- Keep touch targets reachable and unoccluded by movement/action controls; validate on real low-end phones.
- Maintain contrast and legibility under changing camera distance, aspect ratio and graphics quality.
- Keep the same gameplay truth across all layouts. UI simplification may change presentation, never remove warnings or grant information advantage.

Roblox sources:
- Adaptive design: https://create.roblox.com/docs/production/publishing/adaptive-design
- Hardware testing: https://create.roblox.com/docs/performance-optimization/test-on-hardware
- Accessibility: https://create.roblox.com/docs/production/publishing/accessibility

## 4. Audio design implications

- The same player may switch between built-in phone speaker, headphones, Bluetooth output and mono-like playback. Critical cues must remain understandable without relying on wide stereo separation or sub-bass.
- Keep threat, objective, hazard and result information redundant in visual/text channels.
- Test voice/chat coexistence, volume controls and device speaker intelligibility on actual hardware.
- Optional lobby/result sound cosmetics remain separate from gameplay cues. Do not sell or replace critical warning, proximity, attack, objective, hazard, rescue or escape cues.

Roblox hardware-testing source: https://create.roblox.com/docs/performance-optimization/test-on-hardware

## 5. AFTERLIFE product portfolio crosswalk

| Product family | New requirement | Validation |
|---|---|---|
| V-04 Survivor Objective and Interaction HUD | Adapt to touch, gamepad, mouse/keyboard and orientation changes | Switch input during a live flow; verify prompts, focus and touch reach |
| V-07 Lobby and Match-Start Social Space | Party/queue controls remain understandable on narrow and wide layouts | Phone portrait/landscape, tablet, controller and desktop pass |
| V-08 Result and Reward Presentation | Result hierarchy and next action reflow without hiding outcome | Readability and navigation test across aspect ratios |
| A-01 Threat Warning and Counterplay | Core cue survives phone speaker, headphones and mono | Blind cue recognition at comfortable volume |
| A-02 Map Sonic Identity | Ambience must not mask voice, warning or objective cues on small speakers | Phone speaker + headphones + mono mix review |
| A-04 Objective/UI/Result Feedback | Essential meaning remains when muted or audio output changes | Audio-off and low-volume comprehension test |

These are acceptance-criteria refinements to existing product proposals, not new approved features.

## 6. Retention measurement updates

Add or preserve these fields in the cohort model:
- acquisition_source_first_touch with explicit values: rfy_home_organic, search, friends_party, external_creator_social, sponsored_ads, other, unknown.
- recommendation_measurement_epoch or dated platform-change annotation, including June 2026 28-day horizon, August 2026 rollout and Q3 2026 personalization update.
- device_at_session_start and input_type_at_event; allow device/input transitions within a session rather than assuming one immutable device.
- game_version, experiment_variant, map, role, party_size and cohort maturity status.
- Separate Roblox Creator Analytics platform metrics from custom in-game telemetry; document any denominator mismatch.

Privacy boundary: do not infer age, collect birth dates, or create sensitive demographic profiles for this dashboard. Use only appropriately aggregated, platform-provided reporting where permitted.

## 7. Research limitations and non-claims

- Public Roblox platform retention/monetization improvements do not establish that any particular visual/audio design caused those changes.
- GameAnalytics' benchmark population is selected for 1M+ MAU and its device mix comes from a different, broader pool.
- The 9.8-minute median is not a required session length for AFTERLIFE.
- The RFY system's public signal ordering is not a permanent formula or a guarantee of impressions.
- No AFTERLIFE player counts, D1/D7/D28/D30, retention lift, churn, LTV or conversion are available in this research. The correct state remains **Not measured** until mature first-party cohorts exist.

## 8. Sources

1. Roblox, Q3 2026 Shareholder Letter: https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf
2. Roblox Developer Forum, 6 August 2026 announcement / 20 August rollout: https://devforum.roblox.com/t/boost-your-discovery-by-building-games-people-want-to-play/4779042
3. Roblox Discovery FAQ: https://create.roblox.com/docs/discovery-faq
4. Roblox Adaptive Design: https://create.roblox.com/docs/production/publishing/adaptive-design
5. Roblox Test on Hardware: https://create.roblox.com/docs/performance-optimization/test-on-hardware
6. GameAnalytics, 2026 Roblox Benchmark Report: https://www.gameanalytics.com/reports/2026-roblox-report
