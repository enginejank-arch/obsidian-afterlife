# AFTERLIFE — Visual, Audio and Retention Deep Research Delta

**Research date:** 26 December 2026  
**Status:** Public-source research synthesis and product refinement. Not an approved implementation change.  
**Scope:** AFTERLIFE, Roblox asymmetric multiplayer survival horror.  
**Execution boundary:** Documentation only. The project dashboard explicitly prohibits tests, playtests, Studio execution, implementation and deployment during the current design-only phase. No such work is authorized or claimed here.

## Executive findings

This update adds a current Creator Hub evidence pass to the existing 1,000-entry visual bank, 1,000-entry audio bank, ranked audits, 12 proposed product packages, retention atlas and validation workboard. It does not create duplicate idea counts.

1. Roblox's UI/UX guidance treats interface design as information design: hierarchy, attention, visual language, conventions and consistency. Contextual UI should surface only information relevant to the player's current role, location and held items. This strongly supports refining V-04 rather than adding more permanent HUD elements.
2. Roblox's adaptive-design guidance requires fluid input changes, responsive layouts, dynamic sizing and legibility across touch, gamepad, keyboard/mouse and different displays. This makes input-aware prompts and safe-area layout part of core visual product quality, not optional polish.
3. Roblox's onboarding guidance identifies D1 retention and onboarding-goal completion as FTUE success measures. Its retention guidance recommends getting players to the core loop quickly, using brief contextual guidance, tracking every funnel step and fixing the largest drop-offs. It recommends reaching the fun in five minutes or less.
4. Roblox's performance guidance explicitly connects smooth frame rate, memory and join time to player experience and retention. Visual ambition must be budgeted against low-end hardware, streaming, load time and stable frame pacing.
5. Roblox's official sound-design case study describes a layered mix using a 2D ambient bed, localized 3D spot ambiences, dialogue, music and scripted events under a dynamic mix hierarchy. This supports A-02 and A-01 as one coordinated soundscape, rather than a pile of independent loops.
6. Roblox currently discourages SoundGroup in favor of the newer audio-object functionality. Audio architecture should be checked against current engine documentation before implementation; older examples should not be copied blindly.
7. Roblox retention analytics now supports same-first-play-date cohort interpretation, daily and weekly cohort tables, and down-funnel cohort measures. D7/D30 values remain unavailable until cohorts mature.
8. No public platform statistic, benchmark, competitor popularity number or generated concept can fill AFTERLIFE's private D1/D7/D30. Those values remain **Unknown / not measured** until the experience has eligible cohorts and authorized Creator Hub analytics access.

## Visual design research — new evidence translated into product requirements

### Evidence-backed design rules

| Finding | Source class | AFTERLIFE product consequence |
|---|---|---|
| UI hierarchy should surface the most important information first; context changes with role, location and held items. | Official Roblox guidance | V-04 should use contextual HUD states, not a permanently crowded HUD. |
| Consistent icon, shape, color and text language reduces relearning and confusion. | Official Roblox guidance | Define one shared state grammar for objective, interaction, hazard and role information. |
| Attention tools such as color, size, space, proximity and motion work, but excessive animation/brightness overwhelms. | Official Roblox guidance | Reserve high-attention motion for one actionable state at a time; keep atmosphere subordinate. |
| Input fluidity, responsive layout, dynamic sizing and legibility are cross-device requirements. | Official Roblox guidance | Add explicit touch/gamepad/keyboard prompt variants and responsive HUD rules to V-04. |
| Low-end mobile devices face memory constraints; instance streaming can improve join time, memory and frame rate. | Official Roblox guidance | V-01/V-05 must specify streaming-aware landmark LOD, restrained effects and memory-conscious asset reuse. |
| Real hardware differs from Studio emulation in memory pressure, thermal throttling and input latency. | Official Roblox guidance | A future approved validation gate must include physical target devices; emulator-only signoff is insufficient. |

### Visual concepts worth promoting as refinements to existing products

These are refinements to existing product IDs, not duplicate products:

- **V-04 / Contextual information budget:** define the one primary action, one immediate risk and one relevant team-state item shown for each role/phase. Everything else is secondary or on demand.
- **V-04 / Input-aware prompt grammar:** prompts change to the active input method; focus order and controller navigation are specified alongside touch target sizes.
- **V-04 / Adaptive safe-area layout:** critical controls avoid Roblox core UI, notches and thumb occlusion; text wraps and scales without clipping.
- **V-03 / Attention budget:** no simultaneous competing threat pulses, objective pulses and ambient spectacle. The highest-priority actionable signal wins.
- **V-01 / Streaming-aware landmark tiers:** primary route landmarks survive low detail; secondary dressing can stream out without breaking orientation.
- **V-05 / Readability-preserving atmosphere:** fog, weather, exposure and particles are constrained by critical route, threat and objective visibility.

## Audio design research — new evidence translated into product requirements

### Evidence-backed design rules

| Finding | Source class | AFTERLIFE product consequence |
|---|---|---|
| Roblox's Beyond the Dark case study combines a 2D soundbed with localized 3D spot ambiences to create a coherent space with directional points of interest. | Official Roblox case study | A-02 should define ambient bed, localized emitters, map transitions and mix hierarchy as one authored system. |
| The case study uses dynamic mix hierarchy to raise/lower groups as sound context changes. | Official Roblox case study | A-01/A-04 need priority and ducking rules so warnings, interaction feedback and dialogue remain intelligible. |
| SoundGroup is discouraged in favor of audio objects in current Roblox documentation. | Official API guidance | Do not base a new audio implementation on deprecated/discouraged patterns; verify the current Audio Objects workflow. |
| Essential interface/gameplay information needs consistent semantics across sound and visual channels. | Product fairness/accessibility requirement | Every critical cue has a visual/text equivalent; audio can enrich but never gate counterplay. |

### Audio concepts worth promoting as refinements to existing products

- **A-01 / Semantic cue contract:** every critical cue has a unique event meaning, priority, allowed repetition rate, duration envelope and visual equivalent.
- **A-01 / Priority ducking:** critical threat warnings briefly reduce non-critical ambience/music; do not duck so aggressively that the world becomes silent or the warning startles.
- **A-02 / Two-layer world model:** continuous low-density map bed plus sparse localized 3D spot ambiences; map identity comes from motif, texture and spatial placement, not sheer loudness.
- **A-02 / Dynamic transition states:** shelter, exterior, chase and match-phase states change the mix gradually and only when the underlying game state changes.
- **A-03 / Fairness boundary:** footsteps and environmental traces must obey approved detection rules; no cosmetic sound may create false exact-location information.
- **A-04 / Accessibility and comfort:** independent ambience/music/effects/voice controls, caption or text equivalents for critical events, loudness ceilings and repetition cooldowns.

## Product promotion decision

The existing 12 products remain the correct product destination. The evidence supports tightening these four first:

| Rank | Existing product | Research refinement | Why first |
|---:|---|---|---|
| 1 | V-04 Survivor Objective and Interaction HUD | Contextual, adaptive, input-aware information hierarchy | Directly addresses first-session confusion and mobile interaction friction. |
| 2 | V-03 Threat Telegraph Visual Grammar | Attention budget and consistent state semantics | Fairness-critical information during the core asymmetric loop. |
| 3 | A-01 Threat Warning and Counterplay Sound Grammar | Priority mix, cue contract, visual equivalents | Makes threat information learnable without audio dependence. |
| 4 | A-02 Map Sonic Identity | 2D bed + 3D spot ambience + state-aware mix | Builds recognizable atmosphere while preserving critical cue space. |

This is a research priority, not an implementation approval or measured retention ranking. V-02 remains paired with V-03 as the role-readability foundation.

## Player retention data — refreshed definitions and evidence status

### Official platform measurements to capture

| Data field | Definition / interpretation | AFTERLIFE availability |
|---|---|---|
| D1 retention | First-play cohort returns one day after first play. | Unknown / not measured |
| D7 retention | Same cohort returns seven days after first play. | Unknown / not measured |
| D30 retention | Same cohort returns 30 days after first play. | Unknown / not measured |
| Daily new-user cohorts | Cohort return tracked over the first 10 days. | Not supplied |
| Weekly new-user cohorts | Cohort return tracked over 10 weeks. | Not supplied |
| 7D playtime per user | Cumulative playtime for each acquisition cohort's first seven days. | Not supplied |
| 7D payer conversion / revenue per user | Platform cohort measures where applicable. | Not supplied; not a core design success criterion |
| 30D revenue per user | Platform cohort measure where applicable. | Not supplied; not a core design success criterion |
| DAU/MAU stickiness | Daily active users relative to monthly active users. | Unknown / not measured |
| Acquisition-source play-through | Starts relative to eligible impressions by source. | Unknown / not measured |
| First-play bounce | Short first sessions / eligible first plays, interpreted by platform's own bands. | Unknown / not measured |

Roblox's retention documentation aligns D1, D7 and D30 to the same first-play cohort date. Newer cohort tables include daily and weekly views; recent D7/D30 rows must remain blank until the cohort has matured. Do not fill missing rows with estimates.

### AFTERLIFE-specific event requirements

The existing retention atlas event taxonomy remains the base. Add these properties to the event contract before implementation is ever authorized:

- **Attribution:** acquisition source and campaign/share-link attribution where available; never mix organic Home traffic with friend, search, external or paid sources in one causal claim.
- **First-session funnel:** ordered onboarding step IDs, step started/completed/failed, time to first meaningful action, first role comprehension and first match completion.
- **Asymmetric balance:** role assigned, role played, role rotation history, threat/survivor outcome, individual escape, role-specific disconnect and role-specific return cohort.
- **Group return:** party size at first play, intentional invite/join, same-party rematch and co-play days; distinguish deliberate party play from merely sharing a server.
- **Reliability:** client version, device class, join latency, disconnect category, crash/error category and server-health band.
- **Experiment:** experiment ID, variant, assignment timestamp and exposure version. Record only after a valid exposure.
- **Privacy:** anonymous stable identifiers only where permitted; no chat content, precise location or unnecessary personal data. Aggregate or suppress small cohorts.

### Retention reporting rules

1. Report cohort numerator, denominator, cohort date range, timezone, maturity and data source.
2. Never report D7/D30 for immature cohorts as zero.
3. Segment at minimum by acquisition source, device, map/mode, role, party size and version when sample sizes permit.
4. Report median and p90 time-to-first-action and join time, not just averages.
5. Pair retention with fairness, accessibility, performance, disconnect and match-completion guardrails.
6. Do not optimize session length by creating queues, forced waiting, grind or confusing loops.
7. Do not infer causality from before/after comparisons when acquisition mix, updates or seasonality changed.
8. Roblox similar-experience benchmarks are contextual; use the live comparable-game cohort when the experience qualifies. Do not turn a public benchmark range into a universal target.

## Maximum swarm execution model

This is the maximum safe research coordination possible within the current design-only boundary. It defines independent review lanes and their outputs; it does **not** claim that autonomous agents, human researchers, playtests or implementation jobs were launched.

| Lane | Review assignment | Required artifact |
|---|---|---|
| Visual hierarchy | V-01 to V-08; hierarchy, silhouette, contrast, crop and clutter | Product-by-product critique and unresolved risks |
| Adaptive UI | Touch/gamepad/keyboard, responsive layout, safe areas, scaling | V-04 input/layout matrix |
| Horror art direction | Forgotten Valley vs Hollow Forest identity, atmosphere and route readability | Map identity comparison sheet |
| Visual performance | LOD, streaming, memory, effects and low-end constraints | Visual budget checklist |
| Audio semantics | Threat, objective, interaction and result cue meanings | Canonical cue dictionary |
| Audio spatial design | Ambient bed, 3D spot ambience, attenuation and map acoustics | Map soundscape plan |
| Audio mix/accessibility | Ducking, loudness, mono/mobile, captions and fatigue | Mix-priority and accessibility matrix |
| FTUE/funnel | First five minutes, step completion, time-to-fun | Instrumented onboarding funnel spec |
| Retention/cohorts | D1/D7/D30, daily/weekly cohorts, acquisition attribution | Cohort dictionary and dashboard spec |
| Multiplayer fairness | Role parity, counterplay, information leakage, queue and outcomes | Fairness guardrail matrix |
| Reliability/performance | Join time, client/server health, disconnects and device cohorts | Reliability metric contract |
| Evidence governance | Source quality, confidence, conflicts, privacy and owner gates | Dated evidence ledger |

### Wave order

- **Wave 0:** source-of-truth and authority check. Dashboard and approved architecture outrank this research.
- **Wave 1:** V-02 + V-03 + V-04 + A-01 as one critical-information system.
- **Wave 2:** V-01 + A-02 as one spatial identity system.
- **Wave 3:** V-06 + A-04 + V-08 for authoritative feedback and match closure.
- **Wave 4:** V-05 + A-03 for atmosphere and movement after core readability is solved.

### Hard stops

No implementation, Studio execution, test, playtest, publishing, deployment, paid product or new gameplay rule is authorized by this research. No player telemetry is fabricated. No idea count is treated as independent evidence. Any conflict with approved game design, architecture or owner instructions stops promotion pending owner decision.

## Source register

All sources below are official Roblox Creator Hub documentation or official Roblox case-study material, accessed 26 December 2026:

1. UI and UX design: https://create.roblox.com/docs/production/game-design/ui-ux-design
2. Adaptive design guidelines: https://create.roblox.com/docs/production/publishing/adaptive-design
3. Onboarding: https://create.roblox.com/docs/production/game-design/onboarding
4. Retention: https://create.roblox.com/docs/production/analytics/retention
5. Analytics overview: https://create.roblox.com/docs/production/analytics
6. Analytics dashboard and benchmark context: https://create.roblox.com/docs/production/analytics/analytics-dashboard
7. Design for performance: https://create.roblox.com/docs/performance-optimization/design
8. Performance optimization: https://create.roblox.com/docs/performance-optimization
9. Test on hardware: https://create.roblox.com/docs/performance-optimization/test-on-hardware
10. Instance streaming: https://create.roblox.com/docs/workspace/streaming
11. Sound design case study, Beyond the Dark: https://create.roblox.com/docs/resources/beyond-the-dark/sound-design
12. Sound groups and current audio-object guidance: https://create.roblox.com/docs/sound/groups
13. Experiments: https://create.roblox.com/docs/production/experiments

## Final evidence status

- Visual concept bank: existing 1,000-entry bank; creative coverage, not proof of performance.
- Audio concept bank: existing 1,000-entry bank; creative coverage, not proof of performance.
- Ranked audits: existing; prioritization heuristics, not player preference data.
- Product portfolio: 12 proposed packages; not implementation approval.
- Product specifications: 12 detailed specs; owner approval required.
- Retention atlas: public platform evidence + event/measurement design.
- AFTERLIFE actual D1/D7/D30 and player cohorts: **Unknown / not measured**.
- Autonomous swarm agents launched: **No**.
- Studio execution, testing, playtesting, implementation or deployment: **Not performed and not authorized by this document**.
