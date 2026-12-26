# 2026-12-26 — Visual, Audio and Player Retention Deep Research Swarm: Evidence-to-Production Update

**Research cut-off:** 26 December 2026  
**Repository:** `enginejank-arch/obsidian-afterlife`  
**Scope:** Roblox visual craft, audio craft, accessibility, mobile performance, platform discovery, player retention, productization and AFTERLIFE translation.  
**Status:** Research and product proposals only. No AFTERLIFE private analytics, player tests, asset uploads, live products or production implementation were performed.

## Executive decision

The vault already contains four large visual/audio collections: 1,000 canonical visual prompts, 1,000 canonical audio prompts, 1,000 generated visual concepts and 1,000 generated audio concepts. Existing full-bank audits and priority indexes are preserved. This update does not inflate those counts or pretend prompts are proven winners.

The highest-value next move is not another unfiltered thousand-item dump. It is to connect the idea banks to evidence, explicit production briefs, accessibility/performance gates and experiments. The strongest ideas should graduate through: **idea → evidence → design brief → prototype → player evaluation → approved product/backlog item**.

## Parallel research workstreams

| Workstream | Research focus | Evidence status | AFTERLIFE consequence |
|---|---|---|---|
| V1 Visual cognition | Hierarchy, silhouette, contrast, visual complexity, state communication | Roblox official guidance + recent design research | Readability before ornament; use visual hierarchy that works on phone screens |
| V2 Map art direction | Horror atmosphere, map identity, landmark navigation, light/fog | Platform examples + design inference | Forgotten Valley and Hollow Forest need distinct visual grammars |
| V3 Avatar/product art | Avatar expression, cosmetic visibility, safe silhouette variation | Roblox Replay 2026 + owner constraints | Cosmetics may express identity but must not disguise role, hitbox or threat tells |
| V4 Mobile/performance | Low-end rendering, particles, draw calls, adaptive UI | Roblox official performance/adaptive design guidance | Art budget and phone readability are first-class design constraints |
| A1 Spatial audio | Direction, distance, occlusion, threat perception | Peer-reviewed/academic study, small listening sample | Only use spatial cues where localization is reliable; never imply exactness falsely |
| A2 Audio feedback | Juicy feedback, timing, timbre, consistency | CHI PLAY 2024 designer interviews + Roblox docs | Match action feedback to a consistent sound grammar |
| A3 Horror sound | Silence, ambience, anticipation, threat stingers | Academic horror audio research + Roblox Beyond the Dark case study | Use dynamic contrast, not constant loudness |
| A4 Accessibility/mix | Sound non-reliance, volume groups, captions, mono/mobile | Roblox accessibility and audio docs | Critical gameplay cues need non-audio counterparts and independent volume control |
| R1 Cohort retention | D1/D7/D30, maturity, cohort attribution | Roblox official analytics docs | No retention claim without a mature first-play cohort |
| R2 Discovery | Home recommendations and long-window engagement | Roblox June 2026 disclosure + current docs | Optimize genuine return and intentional co-play; do not chase a guessed algorithm |
| R3 Onboarding | First meaningful action, funnel leakage, time-to-understanding | Roblox FTUE guidance | Instrument each onboarding step and fix confusing first minutes |
| R4 Motivation/social | Competence, autonomy, mastery, social return | Longitudinal online-game study + design hypotheses | Fair mastery, meaningful choices and opt-in social play; avoid coercive streaks |
| R5 Experimentation | A/B tests, guardrails, segmentation, causal inference | Measurement methodology | Separate observational correlation from causal retention lift |

## Visual design findings

### Findings with strongest support

1. **Mobile-first legibility is not optional.** Roblox's design guidance notes the majority of Roblox users play on mobile and recommends intuitive, visual UI. Adaptive design guidance emphasizes responsive layout, dynamic sizing, input fluidity and legibility.
2. **Visual accessibility must not depend on color alone.** Roblox accessibility guidance recommends symbols alongside color, high contrast, and accommodating preferred transparency, text size and reduced motion.
3. **Visual complexity needs a purpose.** A 2026 review argues that over-visualization can create cognitive overload, while excessive simplification can remove emotional investment. The practical goal is coherent hierarchy, not maximal detail or minimalism for its own sake.
4. **Performance is part of the art direction.** Roblox warns that lower-end mobile devices have severe memory limits. Choose a baseline device early and profile cluttered scenes instead of treating optimization as a final polish phase.
5. **Avatar expression is culturally significant, not proof of cosmetic sales.** Roblox Replay 2026 reports 476 million daily avatar updates. This supports the importance of expression at platform scale; it does not prove a particular AFTERLIFE cosmetic will convert or improve retention.

### Visual production rules

- Define the gameplay focal point before adding decorative detail.
- Test threat, survivor, objective and hazard silhouettes in grayscale and at phone-size.
- Give each map a distinct shape, material, lighting and landmark language.
- Never let fog, bloom, particles, cosmetics or camera effects hide attack tells, hitboxes, objectives or escape routes.
- Use redundant state signals: shape + icon + motion or text, not color alone.
- Design UI for touch safe areas, small screens, changing aspect ratios and gamepad focus.
- Establish a low-end visual preset; use restrained particles, LOD and bounded transparency/overdraw.
- Keep cosmetic variants silhouette-safe and gameplay-state-neutral.
- Test screenshot and vertical-video crops, but do not let creator framing compromise normal play.

### High-priority AFTERLIFE visual concepts to prototype

| ID | Concept | Implementation brief | Acceptance test |
|---|---|---|---|
| V-01 | Threat silhouette grammar | Three unmistakable Warden poses: idle, wind-up, recovery; same outline language across skins | New player identifies each state from a small grayscale capture |
| V-02 | Objective state grammar | One icon/shape system for available, active, blocked, interrupted, complete | Players classify all five states without reading a tutorial |
| V-03 | Landmark compass | Distinct skyline/structure landmarks in Forgotten Valley; corridor/clearing silhouettes in Hollow Forest | Players can point toward a named landmark after brief exploration |
| V-04 | Safe-to-danger lighting transition | Warm preparation-zone light shifts as match pressure rises, without darkening critical paths | Critical path remains visible at lowest graphics |
| V-05 | Hazard boundary language | Floor pattern, silhouette and icon identify hazard independently of hue | Grayscale/color-vision test remains unambiguous |
| V-06 | Role-safe cosmetics | Outfit/material variants preserve faction and threat recognition | No measurable increase in role-identification errors |
| V-07 | Vertical-safe result tableau | Group, decisive event and outcome fit a vertical crop | Viewer can identify who escaped and why without audio |
| V-08 | Layered lore props | Optional story clues placed off the critical route | Lore discovery never blocks objective comprehension |
| V-09 | Adaptive UI layout | Touch/gamepad/keyboard layout with dynamic sizing and safe areas | No clipped controls across target aspect ratios |
| V-10 | Performance-aware VFX | Event-driven, capped particles and bounded transparency | Baseline device maintains target frame-time budget in worst scene |

## Audio design findings

### Findings with strongest support

1. **Spatial audio changes perceived threat and localization.** Semionov and McGregor's listening study used 35 participants and found different spatial systems affected perceived threat, stealth, realism and position estimation. This is useful but small and context-specific, not a universal rule.
2. **Audio should reinforce a coherent action.** CHI PLAY 2024 interviews with 12 audio designers describe “juicy audio” through emphasis/augmentation, coherence and synesthesia. Sound feedback should feel causally connected to the action.
3. **Sound and image must agree.** A 2025 horror-game study reports combined audio/visual scare cues produced stronger immediate reactions in its experiment. Do not generalize this into “make everything louder”; the cue must fit the visual event and game's tone.
4. **Layered 2D beds plus localized 3D details are a practical pattern.** Roblox's Beyond the Dark sound-design case study describes an omnipresent bed combined with spatial spot ambiences and dynamic group mixing.
5. **Audio controls and redundancy matter.** Roblox accessibility guidance warns that sound-only events exclude players who are deaf/hard of hearing or play muted. It recommends visual equivalents and separate volume groups.

### Audio production rules

- Prioritize gameplay information over decorative ambience.
- Use distinct, learnable signatures for attack wind-up, release, recovery, objective transitions and hazards.
- Spatialize only when distance/direction remain reliable across supported devices; otherwise use honest broad distance bands.
- Preserve headroom and dynamic contrast. Do not use surprise peaks as a substitute for tension.
- Build a 2D ambience bed plus carefully selected 3D emitters; avoid uncontrolled emitter density.
- Give players separate ambience, music, effects and voice controls where applicable.
- Add captions or visual indicators for critical spoken/sonic information.
- Test phone speakers, headphones, mono output and low-volume play.
- Randomize only within a coherent family, with cooldowns to avoid repetition and false warnings.
- Track asset provenance and usage rights; use original, commissioned or properly licensed audio.

### High-priority AFTERLIFE audio concepts to prototype

| ID | Concept | Implementation brief | Acceptance test |
|---|---|---|---|
| A-01 | Warden attack grammar | Short pre-impact wind-up, release and recovery signatures | Players distinguish phases reliably at low volume |
| A-02 | Honest proximity bands | Broad near/mid/far ambience layers without fake exact bearing | Direction confidence matches actual spatial precision |
| A-03 | Objective transition set | Start/progress/interrupted/completed cues with distinct rhythm/timbre | Muted players still identify state via UI |
| A-04 | Map sonic identities | Valley: storm, power, water; Forest: canopy, leaves, research facility hum | Players identify map from a short ambience sample |
| A-05 | Threat silence transition | Controlled reduction in non-critical ambience at a real threat-state transition | Players notice tension shift without losing essential cues |
| A-06 | Material footsteps | Wet ground, gravel, wood, metal with consistent loudness envelope | Surface cue is distinguishable on phone speaker and mono |
| A-07 | Shelter acoustic refuge | Exterior storm filtered on entry; calmer interior reflections | Transition feels clear but not startling |
| A-08 | Critical cue ducking | Ambience/music ducks around attack/objective warning | Critical cue remains audible without clipping |
| A-09 | Captioned radio fragments | Optional lore voice with caption and replay control | Story remains accessible muted |
| A-10 | Social/result sound palette | Optional lobby/result/emote audio, separate from match-critical channel | Muting cosmetic audio never removes gameplay information |

## Retention evidence: what is data and what is not

### Verified platform definitions

Roblox defines D1, D7 and D30 using first-play cohorts. The same cohort is followed until its return window matures. Recent D7/D30 dates are legitimately blank until enough days pass. Roblox also exposes cohort down-funnel metrics such as cumulative 7-day playtime, conversion and revenue.

Roblox's analytics guidance recommends optimizing retention and engagement before acquisition. It identifies D1 and average session time as early focus metrics, then D7/D30, and recommends comparing against similar-game benchmarks when eligible. Roblox states similar-game benchmark comparisons are available when the experience has 100+ DAU; benchmarks are comparisons, not direct discovery ranking inputs.

Roblox's June 15, 2026 Recommended For You update expanded its measurement view from 7 to 28 days to better value longer-term return behavior, co-play and spending. Current Creator Hub documentation describes signals including play-through, first-play bounce, play days over D1/D2–7/D8–28, playtime, intentional co-play, qualified sessions and spending. Do not invent fixed weights; the published system is multi-signal and can change.

Roblox's 2026 Replay, published December 15, 2026, reports 130M+ daily active users, 90B+ hours engaged, 476M daily avatar updates and horror as the seventh-most-searched query, up 24% year over year. These are platform-scale facts, not AFTERLIFE retention rates and not causal evidence that horror art/audio causes retention.

### Never mislabel proxies

- Visits, peak CCU, total hours, favorites, likes, video views and average session length are not D1/D7/D30.
- A public game's popularity does not reveal its private retention.
- Purchasers returning more often does not prove purchases caused return.
- A long session may reflect fun, confusion, idle time or social waiting; interpret with completion, feedback and return cohorts.
- Do not compare cohorts with different acquisition sources, platforms or onboarding versions without segmentation.

### AFTERLIFE retention funnel

1. Impression → qualified start: does title/icon promise match actual asymmetric survival horror?
2. Start → role comprehension: can a new player understand the assigned role and immediate goal?
3. Role comprehension → first meaningful action: how long until the player performs a valid, purposeful action?
4. First action → first match outcome: can they participate and understand the result?
5. Outcome → rematch: was the match fair, readable and satisfying?
6. Day 1 return: was first-session friction low and is the core loop worth revisiting?
7. Day 7 return: is there fair mastery, role variety, map variety and social reason to return?
8. Day 30 return: is there meaningful long-term content, social continuity and reliable updates?

### Required cohort dimensions

First-play date/week, acquisition source (RFY, search, friends, ads, social/video, direct/other), device class, OS, experience version, onboarding version, map, mode, role, party size, region only at a privacy-safe aggregate level, and experiment variant. Preserve source attribution end-to-end.

### Minimum event set

| Event | Trigger | Core properties |
|---|---|---|
| experience_start | Session starts | source, device, version |
| onboarding_step | Step shown/completed/abandoned | step_id, elapsed_ms, variant |
| first_meaningful_action | First valid gameplay action | action_type, elapsed_ms |
| lobby_ready | Player ready | party_size, queue_wait_ms |
| match_assigned | Role/map assigned | role, map, mode |
| match_arrived | Player reaches match | arrival_delay_ms |
| match_started | Server starts match | roster_size, map, mode |
| objective_transition | Objective changes state | objective_id, from_state, to_state |
| match_completed | Match resolves | outcome, duration, completion_reason |
| rematch_started | Eligible player queues again | elapsed_since_result_ms |
| intentional_co_play | Friend/party play occurs | party_size, source |
| progression_milestone | Earnable milestone reached | milestone_id, elapsed_days |
| disconnect_or_crash | Unexpected exit/disconnect | platform, phase, reason_class |
| return_session | Player returns after prior session | days_since_first_play, cohort_id |

Use stable schema versions, pseudonymous IDs and data minimization. Never log chat content or unnecessary personal data.

### Experiment backlog

| Test | Hypothesis | Primary metric | Guardrails |
|---|---|---|---|
| E-01 Role intro card vs current intro | Concise role clarity improves first meaningful action | FTUE completion / time-to-first-action | Match fairness, tutorial abandon |
| E-02 Objective state icons | Redundant state cues reduce confusion | Objective interaction success | UI clutter, mobile tap errors |
| E-03 First-match contextual hint | Contextual hint outperforms full tutorial | First-match completion | Skip rate, frustration feedback |
| E-04 Map landmark readability | Better landmarks reduce navigation friction | Time-to-objective / failed navigation | Threat fairness, frame time |
| E-05 Audio cue + visual counterpart | Redundant cues improve state recognition | Correct state identification | Audio fatigue, accessibility |
| E-06 Party regroup flow | Easier regrouping improves intentional co-play | Co-play days / party rejoin | Solo completion and queue health |
| E-07 Match result explanation | Clear outcome recap increases informed rematch | Rematch rate | Session quality, rage-quit feedback |
| E-08 Earnable mastery goals | Clear fair goals improve D7 return | Mature D7 cohort | Role parity, grind complaints |
| E-09 Small content variation | Map/objective variety supports repeat sessions | D7 and repeat-match diversity | Match duration, balance |
| E-10 Performance pass | Fewer hitches reduce first-session exits | Crash/disconnect and D1 | Visual quality, device parity |

Pre-register cohort, variant, primary metric, guardrails, observation window and decision threshold. Use a control where practical. Do not call D7 or D30 before cohorts mature. With small samples, label results directional. Roll back changes that increase duration through friction, confusion or coercion.

## Productization bridge

The existing 12-item proposal catalog in `Products/AFTERLIFE Proposed Cosmetic Product Catalog - Visual and Audio Shortlist.md` remains the product candidate layer. This update adds no live Roblox products and does not approve monetization. Candidate items should move forward only when:
1. owner approves the product scope;
2. concept art/audio is produced from the asset brief;
3. role/attack/objective readability remains unchanged;
4. mobile, mono, caption and low-graphics checks pass;
5. asset rights are documented;
6. entitlement, restore and receipt behavior are implemented and tested;
7. product conversion is measured separately from causal retention.

The safest first concept prototypes are profile frames/postcards, lobby/social emotes, role-safe outfit concepts, and lobby-only original audio. Warden appearance and animation concepts require stricter fairness tests. No paid gameplay advantage or paid critical information.

## Research limitations and open work

- No private AFTERLIFE D1/D7/D30 data exists in this repository.
- Roblox public benchmarks depend on eligible analytics and comparable-game cohorts; no universal target should be fabricated.
- Academic audio studies are context-specific and often small; replicate on the actual target device mix.
- Public trend reports are not randomized experiments.
- Generated idea counts and heuristic ranks are not evidence of preference.
- Next research pass should add repeated competitor store/update captures, creator sample windows and real AFTERLIFE telemetry after launch.

## Source register

**Roblox platform / retention / discovery**
- Retention: https://create.roblox.com/docs/production/analytics/retention
- Analytics overview: https://create.roblox.com/docs/production/analytics
- Analytics dashboard and benchmark notes: https://create.roblox.com/docs/production/analytics/analytics-dashboard
- Onboarding / FTUE: https://create.roblox.com/docs/production/game-design/onboarding
- Core loops: https://create.roblox.com/docs/production/game-design/core-loops
- Discovery: https://create.roblox.com/docs/discovery
- June 15, 2026 discovery update: https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- June 15, 2026 developer disclosure: https://devforum.roblox.com/t/recommended-for-you-algorithm-improvements-that-better-value-long-term-retention/4684575
- 2026 Roblox Replay, Dec 15 2026: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

**Visual / accessibility / performance**
- Design for Roblox: https://create.roblox.com/docs/production/game-design/design-for-roblox
- Adaptive design: https://create.roblox.com/docs/production/publishing/adaptive-design
- Accessibility: https://create.roblox.com/docs/production/publishing/accessibility
- Performance design: https://create.roblox.com/docs/performance-optimization/design
- 2026 visual complexity and information presentation review: https://chr.ewaoa.com/article/view/32673

**Audio**
- Roblox Audio: https://create.roblox.com/docs/audio
- Audio effects: https://create.roblox.com/docs/audio/effects
- Roblox Beyond the Dark sound design: https://create.roblox.com/docs/resources/beyond-the-dark/sound-design
- Semionov & McGregor, spatial auditory cues and perceived threat: https://napier-repository.worktribe.com/output/2708198/effect-of-various-spatial-auditory-cues-on-the-perception-of-threat-in-a-first-person-shooter-video-game
- Hicks et al., Juicy Audio, CHI PLAY 2024 presentation: https://www.youtube.com/watch?v=6-5WaYdLKk4
- IEEE 2025 danger cue study: https://ieeexplore.ieee.org/abstract/document/10989351

**Motivation / continued use**
- Online game design elements, satisfaction and continued use study (N=546 plus replications): https://www.sciencedirect.com/science/article/pii/S0268401223001135

## Decision summary

**Prototype first:** role/attack/objective readability, mobile-first onboarding, map landmark identity, layered but controlled map ambience, redundant threat cues, result clarity and party regrouping.

**Keep as product candidates:** low-risk profile identity, lobby/social expression, role-safe cosmetics and lobby-only audio.

**Do not do:** bulk-implement idea banks, sell tactical advantages, hide critical cues in audio, infer retention from popularity, or call a heuristic score a proven top-1000 ranking.


## Official documentation refresh — 26 December 2026

### Visual design implementation checks
Roblox UI/UX guidance treats interface design as communication as well as art: prioritize the information needed for the player's immediate decision and use consistent shape, color, size, spacing, proximity and restrained motion. Adaptive-design guidance calls for responsive layouts, dynamic sizing, input fluidity and legibility across screen sizes, orientations and input types. Roblox recommends mobile-first design and performance profiling on a low-end baseline device.

AFTERLIFE acceptance checks: role and threat silhouettes remain readable at gameplay distance; cosmetics never obscure threat tells, hit reactions, objectives or interaction prompts; essential meaning is not conveyed by color alone; mobile layouts remain legible; high-density scenes retain a low-cost rendering path.

### Audio design implementation checks
Roblox's current audio documentation describes positional and non-positional audio as tools for immersion, feedback and directing attention. 3D audio changes with emitter/listener distance and orientation. The newer modular audio-object system provides producers, emitters, modifiers and routing; Roblox states that legacy Sound, SoundGroup and SoundEffect objects are discouraged in favor of newer audio objects.

AFTERLIFE acceptance checks: mix critical gameplay cues above ambience/music without painful peaks; use EQ, compression and ducking carefully; test headphones, speakers, mono, low volume and muted play; provide visual equivalents for essential cues where feasible. Cosmetic audio may decorate emotes or lobby identity only. It must never replace, mask, alter or grant earlier access to combat, threat, objective, proximity, role or hazard information. Critical cues remain identical and free for all players.

### Updated retention interpretation
Roblox's current documentation confirms first-play cohort measurement for D1, D7 and D30, with daily cohorts followed across 10 days and weekly cohorts across 10 weeks. Recent D7/D30 cohorts remain incomplete until their windows mature. Diagnose D1 through onboarding/core-loop clarity and performance; D7 through progression/goals/content variety; D30 through endgame/social depth. Use similar-game benchmark ranges as context, not guaranteed targets or direct discovery ranking signals. Run controlled experiments with one primary metric, guardrails, audience, duration and stopping rule.

### Current official sources
- Retention: https://create.roblox.com/docs/production/analytics/retention
- Analytics: https://create.roblox.com/docs/production/analytics
- Analytics dashboard and benchmarks: https://create.roblox.com/docs/production/analytics/analytics-dashboard
- Experiments: https://create.roblox.com/docs/production/experiments
- UI/UX design: https://create.roblox.com/docs/production/game-design/ui-ux-design
- Adaptive design: https://create.roblox.com/docs/production/publishing/adaptive-design
- Design for performance: https://create.roblox.com/docs/performance-optimization/design
- Audio overview: https://create.roblox.com/docs/audio
- Audio objects: https://create.roblox.com/docs/audio/objects
- Audio effects: https://create.roblox.com/docs/audio/effects
- 3D audio: https://create.roblox.com/docs/tutorials/use-case-tutorials/audio/add-3D-audio
- Accessibility: https://create.roblox.com/docs/production/publishing/accessibility
- Design for Roblox: https://create.roblox.com/docs/production/game-design/design-for-roblox

These are platform implementation recommendations, not evidence that any particular AFTERLIFE visual/audio concept has improved retention. The 1,000-item libraries and ranked audits remain creative inventories/editorial heuristics, not experimentally validated popularity rankings. No private AFTERLIFE analytics or playtest results were available.

## Ranking integrity and product promotion re-audit — 26 December 2026

See [[2026-12-26 Visual Audio Ranking Integrity and Product Promotion Re-Audit]] for the spot-check of templated P0 rankings, constraints-first promotion gates, core-feature versus cosmetic-product separation, and the retention data truth boundary. The existing 1,000-item libraries and historical audit scores remain intact.


## Six-file idea-bank inventory clarification

This document's reference to four principal visual/audio libraries names the canonical Roblox visual/audio prompt banks and the AFTERLIFE-specific generated visual/audio concept banks. The full Research Authority and Evidence Map and Research Library Index also enumerate two additional, separately indexed research-generated distinct-concept files: [[Research/1,000 Distinct Visual Design Concepts - Research Generated]] and [[Research/1,000 Distinct Audio Design Concepts - Research Generated]]. The complete file-level inventory is six separate 1,000-entry files. The two additional files are not silently merged into the four principal libraries, and file-level separation does not establish item-level semantic uniqueness. Preserve all six; do not claim 6,000 unique ideas without an item-level comparison.
