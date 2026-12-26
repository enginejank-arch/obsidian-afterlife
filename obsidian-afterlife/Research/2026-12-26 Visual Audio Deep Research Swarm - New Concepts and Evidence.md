# Visual + Audio Deep Research Swarm — New Concepts and Evidence

**Date:** 26 December 2026  
**Scope:** AFTERLIFE, Roblox cross-device asymmetric survival horror.  
**Status:** Research synthesis and product recommendations only. No Studio execution, implementation, playtesting, deployment or owner approval is claimed.  
**Research method:** Parallel workstreams for visual cognition/UI, environment/character art, audio/soundscape, retention/social behavior and product/measurement translation. Existing vault banks and ranked audits were reviewed to avoid inventing duplicate idea counts.

## Executive result

The vault already has 1,000 visual ideas and 1,000 audio ideas, each individually ranked in AFTERLIFE-specific heuristic audits. This refresh does **not** create a redundant 1,000-item bank. It generates a focused set of additional treatments from new evidence and maps the strongest treatments into the existing 12 product packages (V-01–V-08, A-01–A-04).

**Highest-value conclusion:** AFTERLIFE should make every sensory detail do a job. Visuals should reveal identity, route, state and choice. Audio should communicate character, material, space and emotional phase without masking gameplay. Retention work should optimize first-session comprehension and reliable match completion before decorative expansion, then add progression and social return reasons.

## Workstream 1 — Visual cognition, UI and visual appeal

### Evidence

1. Roblox UI/UX guidance describes UI as both artistic design and information design. It recommends prioritization, attention, consistent visual language and contextual information rather than permanent clutter.  
   https://create.roblox.com/docs/production/game-design/ui-ux-design
2. Roblox adaptive design calls for input fluidity, responsive layouts, dynamic sizing and legibility across touch, gamepad, keyboard/mouse and different displays.  
   https://create.roblox.com/docs/production/publishing/adaptive-design
3. Roblox design guidance recommends mobile-first UX and consistent familiar icons/conventions; performance guidance recommends profiling on a low-end baseline device throughout development.  
   https://create.roblox.com/docs/production/game-design/design-for-roblox  
   https://create.roblox.com/docs/performance-optimization/design
4. A 2024 eye-tracking study with 32 participants found attention was drawn first to obstacles and avatars, then score and text areas; experienced/high-performing players shifted attention more effectively from avatar to obstacles. This supports prioritizing world threats/obstacles and avatar readability over decorative text. It is a small study, not a universal UI law.  
   https://doi.org/10.1109/ACCESS.2024.3454756
5. A 2026 review/case-study paper argues that excessive visual complexity can overload players, while over-simplification can reduce emotional meaning. The useful design target is controlled richness: strong hierarchy with enough atmosphere and identity.  
   https://doi.org/10.54254/2753-7064/2026.32673

### New visual concepts generated

| ID | Concept | Player-facing value | Product home | Priority |
|---|---|---|---|---|
| V-N01 | Threat-first composition grid | Keep threat silhouette and escape route legible in every encounter camera | V-02 / V-03 | P0 |
| V-N02 | Contextual HUD attention budget | Show only role-, phase- and interaction-relevant information | V-04 | P0 |
| V-N03 | Landmark silhouette family | Give each map 3–5 memorable skyline/shape anchors | V-01 | P0 |
| V-N04 | Input-aware prompt skin | Prompt language/icon changes immediately with touch/gamepad/keyboard | V-04 | P0 |
| V-N05 | Value-only readability pass | Critical roles, threats and objectives remain distinct in grayscale | V-02 / V-03 | P0 |
| V-N06 | Phase transition visual grammar | One consistent visual transition language for lobby, match, danger, extraction and results | V-05 | P1 |
| V-N07 | Quiet-zone composition | Safe rooms and social spaces use reduced motion, calmer contrast and clear interaction zones | V-01 / V-07 | P1 |
| V-N08 | Evidence-board visual codex | Collected clues become a readable, persistent map/lore memory without interrupting play | Future scope; owner review | P2 |
| V-N09 | Match-memory result card | Summarize map, team outcome and personal contribution in a shareable visual frame | V-08 | P1 |
| V-N10 | Cosmetic camera-distance QA | Review every cosmetic at thumbnail, phone, normal gameplay and spectator distance | Cosmetic catalog QA | P0 |

### Visual rules to promote

- Establish one semantic visual language: shape + value + icon + motion, not color alone.
- Keep the strongest focal point on the threat, route, objective or player's current choice.
- Use motion sparingly. Reserve animation for state change, urgency and confirmation.
- Build safe-area and touch-target requirements into the first layout pass.
- Preserve visual richness in environment art while simplifying the player's information layer.
- Use streaming-aware landmarks and avoid critical navigation depending on tiny decals or fine texture.
- Measure comprehension and error rates, not "looks cool" alone.

## Workstream 2 — Audio perception, spatial sound and emotional identity

### Evidence

1. Roblox's current modular audio system separates audio producers, emitters, modifiers and routing. 3D audio is directional and distance-sensitive; 2D audio is non-directional. Roblox discourages legacy Sound/SoundGroup/SoundEffect objects in favor of the newer audio-object workflow.  
   https://create.roblox.com/docs/audio/objects
2. Roblox's Beyond the Dark sound-design case study describes a 2D omnipresent soundbed plus localized 3D spot ambiences, with a custom mix hierarchy that dynamically lowers/raises sound groups. This is a useful architecture reference for map identity.  
   https://create.roblox.com/docs/resources/beyond-the-dark/sound-design
3. A 2024 two-experiment study (N=32 and N=32) found character sounds significantly affected immersion, avatar identification and fun in the second experiment; ambient sound effects were more context-dependent. This supports investing in meaningful character/action sounds rather than assuming more ambient layers automatically improve experience.  
   https://doi.org/10.3390/app14020583
4. Roblox audio objects support effects such as EQ, compression and reverb. Use them for controlled material/space identity, while protecting critical cue intelligibility.  
   https://create.roblox.com/docs/audio/objects

### New audio concepts generated

| ID | Concept | Player-facing value | Product home | Priority |
|---|---|---|---|---|
| A-N01 | Character action signature | Short, recognizable sound identity for movement/action families | A-03 | P0 |
| A-N02 | Two-layer map soundscape | Stable 2D bed plus localized 3D discoveries | A-02 | P0 |
| A-N03 | Acoustic material zones | Wood, stone, foliage, water and interior spaces each have controlled acoustic signatures | A-03 / A-02 | P1 |
| A-N04 | Threat cue semantic contract | Every threat cue has one meaning, priority, distance rule and visual equivalent | A-01 | P0 |
| A-N05 | Mix-priority ladder | Critical cues pre-empt ambience/music through documented priority and ducking rules | A-01 / A-04 | P0 |
| A-N06 | Adaptive music stems | Music layers change with match phase while leaving threat cues untouched | A-02 | P1 |
| A-N07 | Audio fatigue budget | Rate limits, variation pools and silence windows prevent repeated cues becoming noise | A-03 / A-04 | P1 |
| A-N08 | Mono-safe movement identity | Footsteps/actions remain distinct on phone speakers and mono downmix | A-03 | P0 |
| A-N09 | Sound-source debug map | Internal visualization of emitter locations, ranges and clipping during Studio QA | A-02 / production QA | P1 |
| A-N10 | Critical cue caption/ping pair | Optional captions/visual ping for essential cues without revealing extra information | A-01 / V-03 | P0 |

### Audio rules to promote

- Use 2D sound for global identity/state; use 3D sound for source localization and spatial discovery.
- Give every critical cue a semantic definition, priority, range, concurrency cap, repetition policy and accessibility equivalent.
- Avoid competitive information advantages from paid or cosmetic sound changes.
- Mix at realistic phone-speaker and mono constraints, not only headphones.
- Keep character action feedback expressive; keep ambient beds controlled and non-fatiguing.
- Use silence intentionally, but never remove essential information during a silent interval.
- Check clipping and overlapping emitters in Studio's audio visualization tools.

## Workstream 3 — Player retention and social behavior

### New evidence

- Roblox defines retention by first-play cohorts returning at D1, D7 and D30. D7/D30 values for recent cohorts are not available until the observation window matures.  
  https://create.roblox.com/docs/production/analytics/retention
- Roblox Experiments support controlled in-game and matchmaking A/B tests and track D1, D7, playtime and revenue metrics; custom metrics can explain why an aggregate metric moved or stayed flat.  
  https://create.roblox.com/docs/production/experiments
- GameAnalytics' 2026 Roblox report analyzes 500+ games with at least 1M monthly active users during Aug 2025–July 2026. In that large-established-game sample, median game-level D1/D7/D30 retention was 10.3% / 1.6% / 0.5%. The sample is not representative of new/small games and is not an AFTERLIFE target.  
  https://www.gameanalytics.com/reports/2026-roblox-report
- The same report shows median game-level session length of 9.8 minutes, p75 12.0 and p90 14.7. These are established-game reference values, not a mandate to lengthen AFTERLIFE matches.
- A 2025 ICIS study of a commercial online multiplayer game found that teaming with friends did not automatically improve engagement: coordination difficulty could reduce performance and subsequent gameplay. The practical implication is to make party coordination easy, not merely add a party button.  
  https://aisel.aisnet.org/icis2025/hti/hti/33/
- A 2024 study using 42 days of logs, approximately six million matches and over 262,000 players found churn increased when players were matched against stronger opponents in a competitive game. It supports measuring fairness/perceived match quality, but the game context differs from AFTERLIFE.  
  https://pmc.ncbi.nlm.nih.gov/articles/PMC10839887/

### AFTERLIFE retention interpretation

**D1:** Sell the fantasy quickly, get players to a meaningful first action, explain role and objective, make the first match stable and understandable.  
**D7:** Give players visible mastery, short/long goals, map/role variety and reasons to return with friends.  
**D30:** Add durable social rituals, meaningful collection/mastery, evolving content and a reason to remember the world.  
**Every day:** Protect queue health, role fairness, performance, party continuity and match completion.

### Important multiplayer nuance

Measure solo and party cohorts separately. For parties, record party formation, queue time, role composition, failed joins, late arrivals, rematches and friend-coordination friction. Don't assume friend play is always positive; design coordination that is easy to understand and does not create role imbalance.

## Workstream 4 — Product promotion decisions

The new concepts above should refine existing product packages rather than create duplicate product IDs.

### Promote now into existing product specifications

1. **V-04 contextual HUD:** contextual attention budget, input-aware prompts, accessible scaling and safe-area layouts.
2. **V-02/V-03 threat readability:** threat-first composition, value-only/monochrome checks, silhouette distance QA and consistent state grammar.
3. **V-01 map identity:** landmark silhouette family, streaming-aware visibility and quiet-zone composition.
4. **V-08 result presentation:** match-memory result card with truthful outcome/contribution and share-safe layout.
5. **A-01 threat grammar:** semantic cue contract, priority ladder, rate limits, visual/caption fallback and fairness parity.
6. **A-02 map sonic identity:** two-layer soundscape, localized 3D spot ambiences, adaptive phase layers and source-debug map.
7. **A-03 movement palette:** character action signatures, acoustic material zones and mono-safe variations.
8. **A-04 UI/result feedback:** fatigue budget, independent mix controls, clipping limits and non-critical cosmetic audio boundary.

### Hold for later owner review

- V-N08 Evidence-board codex: depends on approved lore/progression and persistence scope.
- A-N06 adaptive music stems: prototype only after threat cue priority/mix behavior is stable.
- A-N09 source debug map: internal production tool, not a player-facing product.
- Any cosmetic sound/visual product: separate owner approval and no gameplay information advantage.

## Product acceptance additions

All product packages must include:
- role/threat/objective comprehension test at phone size and low graphics;
- grayscale and color-vision review for critical visual states;
- touch/gamepad/keyboard prompt correctness;
- low-end device frame-time/memory budget;
- audio headphones, phone speaker, mono, low-volume and muted checks;
- critical cue semantic/priority/range/concurrency documentation;
- visual equivalent for essential audio information;
- no monetized information advantage;
- analytics event mapping and pre-registered experiment plan;
- rollback condition if clarity, fairness, accessibility or reliability worsens.

## Maximum-swarm workboard

| Stream | Research question | Deliverable | Gate |
|---|---|---|---|
| Visual cognition | What attracts attention during high-stakes play? | V-N01/V-N02/V-N05 | Comprehension test |
| Environment art | What makes maps memorable without visual clutter? | V-N03/V-N07 | Landmark recognition |
| UI/adaptivity | Does UI adapt cleanly across device/input? | V-N04 | Cross-device QA |
| Character/audio | Which action sounds strengthen character feedback? | A-N01/A-N08 | Controlled listening test |
| Spatial sound | How do 2D beds and 3D spot ambiences divide roles? | A-N02/A-N03 | Blind map/audio test |
| Audio systems | How are critical cues protected from mix competition? | A-N04/A-N05/A-N10 | Cue comprehension and mute parity |
| Retention | Where does the first-session funnel lose new players? | Cohort/funnel dashboard | Mature cohort data |
| Social systems | Does party coordination reduce or add friction? | Party cohort report | Party/solo segmented analysis |
| Product | Which refinements belong in current packages? | Product spec updates | Owner approval |
| Validation | What evidence is needed before shipping? | Experiment protocol | Pre-registration |

## Evidence boundaries

- Roblox documentation describes platform capabilities and recommendations; it does not prove a specific AFTERLIFE treatment will improve retention.
- The cited visual/audio/player-behavior studies have limited contexts and sample populations. Treat them as hypotheses and design constraints, not universal laws.
- GameAnalytics' 2026 retention values are from a sample of large established titles (1M+ MAU), not a baseline for a new game.
- No private AFTERLIFE telemetry, user testing, Studio performance captures or experiment results were supplied. Do not fabricate them.
- Existing 1,000-entry banks and heuristic audits remain creative inventory and editorial prioritization, not measured preference.

## Source register

- Roblox UI/UX: https://create.roblox.com/docs/production/game-design/ui-ux-design
- Roblox adaptive design: https://create.roblox.com/docs/production/publishing/adaptive-design
- Roblox design for Roblox: https://create.roblox.com/docs/production/game-design/design-for-roblox
- Roblox performance: https://create.roblox.com/docs/performance-optimization/design
- Roblox audio objects: https://create.roblox.com/docs/audio/objects
- Roblox Beyond the Dark sound design: https://create.roblox.com/docs/resources/beyond-the-dark/sound-design
- Roblox retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox experiments: https://create.roblox.com/docs/production/experiments
- GameAnalytics 2026 Roblox Benchmark: https://www.gameanalytics.com/reports/2026-roblox-report
- Visual attention study: https://doi.org/10.1109/ACCESS.2024.3454756
- Visual complexity study: https://doi.org/10.54254/2753-7064/2026.32673
- Ambient and character sound study: https://doi.org/10.3390/app14020583
- Friend teaming and retention study: https://aisel.aisnet.org/icis2025/hti/hti/33/
- Matchmaking and churn study: https://pmc.ncbi.nlm.nih.gov/articles/PMC10839887/
