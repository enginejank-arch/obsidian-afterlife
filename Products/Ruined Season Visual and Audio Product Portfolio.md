# Ruined Season Visual and Audio Product Portfolio

**Created:** 2026-12-26  
**Status:** Research-selected product candidates; not approved implementation, monetization, or release commitments.  
**Source of truth:** Existing Ruined Season design documents and the vault's 1,000-item visual/audio banks, distinct generated concept libraries, and ranked audits.

## Purpose

This folder is the destination for concepts promoted out of research and into product planning. "Product" here means a concrete experience feature or asset package, not automatically a paid item. No Robux price, Developer Product ID, Game Pass, entitlement, or monetization decision is implied. Keep the approved design and owner decisions authoritative.

## Selection method

Candidates were promoted using the vault's existing Ruined Season-specific heuristic audits:
- Visual: fit 30%, clarity 25%, mobile suitability 20%, build efficiency 15%, shareability 10%.
- Audio: fit 30%, cue clarity 25%, mobile/mono suitability 20%, build efficiency 15%, shareability 10%.

P0/P1 means "prototype priority", not proven player preference. Every candidate needs a defined prototype, owner review, target-device check, accessibility review, performance review, and playtest evidence before it becomes an approved product requirement.

## Visual product candidates

### V-01 — Map Identity and Landmark Kit
**Priority:** P0  
**Product outcome:** Give The Forgotten Valley and The Hollow Forest unmistakable visual identities and navigable spatial signatures.  
**Includes:** biome palette rules, 3–5 signature landmarks per map, distinct skyline silhouettes, route-framing architecture, and landmark state variants for changing match phases.  
**Why promoted:** Strong map identity supports orientation, memory, social storytelling and creator-readable footage.  
**Acceptance checks:** New players can name the map and point toward a major route after a short exposure; landmarks remain identifiable at phone scale and low graphics; routes remain visible in combat.

### V-02 — Threat Silhouette and Role-Readability Kit
**Priority:** P0  
**Product outcome:** Make the player-controlled threat immediately distinguishable from survivors and environmental clutter.  
**Includes:** threat silhouette rules, readable locomotion profiles, role-specific outline/value hierarchy, and state shapes that do not rely on color alone.  
**Acceptance checks:** Players identify role and threat state in monochrome screenshots; no silhouette treatment hides attack wind-up or hitbox-relevant motion.

### V-03 — Threat Telegraph Visual Grammar
**Priority:** P0  
**Product outcome:** Communicate warning, active danger, and aftermath consistently so threat encounters feel tense but fair.  
**Includes:** anticipation pose, directional/environmental warning, active-state indicator, impact confirmation, and recovery/aftermath state.  
**Acceptance checks:** Survivors can distinguish threat actions and understand counterplay; indicators are readable without obscuring actors or objectives; visual and audio cues agree.

### V-04 — Survivor Objective and Interaction HUD
**Priority:** P0  
**Product outcome:** Make the next useful action obvious without a wall of tutorial text.  
**Includes:** objective hierarchy, contextual interaction prompts, progress states, teammate-relevant status, and mobile-safe touch targets.  
**Acceptance checks:** First-time players locate the next action quickly; key information is not color-only; HUD does not cover combat or the central play space.

### V-05 — Match Phase and World-State Transitions
**Priority:** P1  
**Product outcome:** Make escalating match phases legible and cinematic across both maps.  
**Includes:** restrained lighting shifts, weather/atmosphere changes, environmental state transitions, and concise UI/scene transition language.  
**Acceptance checks:** Players can infer phase changes without relying on a text announcement; effects preserve visibility and low-end device performance.

### V-06 — Impact and Damage Feedback Language
**Priority:** P1  
**Product outcome:** Make hits, damage, rescue, resource use, and objective progress feel responsive and understandable.  
**Includes:** localized hit flashes, restrained particles, state-specific animation reactions, damage feedback, and reward/progress confirmation.  
**Acceptance checks:** Feedback communicates cause and result; no excessive screen shake, persistent particles, or effects that conceal nearby threats.

### V-07 — Lobby and Match-Start Social Space
**Priority:** P1  
**Product outcome:** Give players a recognizable place to gather, understand roles, and form parties before a match.  
**Includes:** clear queue/match status, map identity preview, role explanation, party visibility, and one memorable social/photo landmark.  
**Acceptance checks:** Players understand what is happening and what to do next; the space does not add avoidable queue friction.

### V-08 — Result and Reward Presentation
**Priority:** P1  
**Product outcome:** Make match outcomes, individual contribution, and earned progression understandable and satisfying.  
**Includes:** readable result hierarchy, team outcome, contribution recap, earned reward confirmation, and a clear next-step/rematch route.  
**Acceptance checks:** Rewards are shown only after durable grant confirmation; contribution does not falsely imply a different win condition; no manipulative near-miss presentation.

## Audio product candidates

### A-01 — Threat Warning and Counterplay Sound Grammar
**Priority:** P0  
**Product outcome:** Give each major threat action a consistent warning → action → aftermath sonic sequence.  
**Includes:** distinct warning motif families, distance-aware spatial cues, impact signatures, recovery tails, and visual equivalents.  
**Acceptance checks:** Survivors can infer direction/timing in a controlled listening test; critical information remains available with audio muted; cues remain intelligible on phone speakers and in crowded servers.

### A-02 — Forgotten Valley / Hollow Forest Sonic Identity
**Priority:** P0  
**Product outcome:** Make each map recognizable through a small, original family of ambience and musical motifs.  
**Includes:** 2D ambient bed, localized 3D spot ambiences, map-specific motif, controlled variation, and phase-aware transitions.  
**Acceptance checks:** Players distinguish maps in a blind audio test; ambience does not mask threats, objectives, voice/chat or UI; transitions avoid abrupt cuts and repetitive loops.

### A-03 — Movement and Material Sound Palette
**Priority:** P1  
**Product outcome:** Make movement communicate surface, distance, and state without creating noise fatigue.  
**Includes:** material families for wood, stone, foliage, water and shelter surfaces; speed/state variants; distance attenuation; randomized but recognizable variations.  
**Acceptance checks:** Surface identity is distinguishable in mono and on mobile; footsteps do not reveal information unfairly or drown out threat cues.

### A-04 — Objective, UI, and Match-Result Feedback Pack
**Priority:** P1  
**Product outcome:** Create a consistent sonic language for interaction, progress, success, failure, rescue and match completion.  
**Includes:** short UI confirmations, objective-state cues, progress milestones, rescue confirmation, result stings, and mix-priority rules.  
**Acceptance checks:** Each cue has one clear meaning; no alert fatigue; critical audio is never the sole source of gameplay information; all assets have documented usage rights.

## Promotion and approval gates

1. **Research candidate:** appears in the idea bank or ranked audit.
2. **Product candidate:** listed here with an outcome, scope, priority and acceptance checks.
3. **Prototype approved:** owner approves a bounded test; no implementation is implied by this document.
4. **Validated:** test evidence is recorded with build/version, device, sample, method, results and known limitations.
5. **Production approved:** owner explicitly approves scope, dependencies, performance budget and release criteria.

Do not skip gates or silently convert research into requirements. Do not add paid pricing or monetization mechanics without an explicit owner decision.

## Research and source links

- [[Research/1,000 Distinct Visual Design Concepts - Research Generated]]
- [[Research/1,000 Distinct Audio Design Concepts - Research Generated]]
- [[Research/Ruined Season Visual Design Audit - All 1000 Ranked]]
- [[Research/Ruined Season Audio Design Audit - All 1000 Ranked]]
- [[Research/2026-12-26 Visual Design Research and Ruined Season Priority Index]]
- [[Research/2026-12-26 Audio Design Research and Ruined Season Priority Index]]
- [[Research/2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan]]
- Roblox Creator Hub: [UI and UX design](https://create.roblox.com/docs/production/game-design/ui-ux-design), [Onboarding techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques), [Audio](https://create.roblox.com/docs/audio), [Sound design case study](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design).

## Retention measurement connection

These products should be evaluated against player comprehension and meaningful behavior, not aesthetic preference alone. For each controlled change, record:
- first meaningful action time and onboarding step completion;
- match start, completion, abandonment, rematch and party return;
- objective comprehension/errors and role/map segments;
- D1, D7 and D30 cohort return when cohorts mature;
- device, OS, acquisition source, map, role and party size;
- performance, crash/disconnect and audio/visual accessibility outcomes.

Use the separate retention atlas for event definitions, cohort rules, public benchmark caveats and experiment design. Public popularity signals are not private retention data.

## Decision status

All 12 candidates are **proposed**. None is an approved change to the game, source code, asset pipeline, paid catalog, or release plan.


## Latest research alignment — 26 December 2026

The portfolio remains the destination for concrete visual/audio feature packages promoted from research. The December 2026 Roblox Replay and current Creator Hub guidance reinforce several reasons to prioritize these packages, without proving that any individual feature improves retention:

- Roblox reported 3B+ hours per month of play with friends and 476M daily avatar appearance updates in 2026. These are platform-wide activity indicators, not Ruined Season demand or conversion data.
- Roblox's current adaptive-design guidance emphasizes input fluidity, responsive layouts, dynamic sizing and legibility across devices.
- Roblox's current performance guidance emphasizes low-end device memory/frame-rate constraints, streaming and efficient asset reuse.
- Current Recommended for You signals emphasize play-through, first-play bounce, play days and playtime, with co-play and qualified-session signals also relevant. Preserve acquisition-source cohorts and do not treat these signals as a fixed public formula.

### Portfolio priority interpretation

P0 candidates V-01 through V-04 and A-01 through A-02 are foundational readability/identity systems. They should be considered before decorative polish because they communicate map identity, role, threat counterplay and the next useful action. P1 candidates add phase presentation, feedback polish, social space, result clarity, movement texture and objective/UI sound. This ordering is a design-risk recommendation, not a claim about player preference or measured retention.

### Explicit separation from cosmetic monetization

This feature portfolio is not a paid product catalog. A separate cosmetic monetization proposal, [[Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]], contains optional presentation-only ideas and its own owner approval gates. Do not conflate:
- core visual/audio systems in this portfolio;
- optional cosmetic product concepts;
- actual Roblox passes/developer products or live entitlements.

Critical warning, threat, objective, interaction and accessibility information stays universal and free. No price, paid entitlement, product ID, implementation or publication is approved by this research update.

See [[Research/2026-12-26 Ruined Season Replay and Creator Hub Research Delta]] for the full current-source evidence and limitations.


## December 2026 research cross-link

See [[Research/2026-12-26 Visual Audio Product and Retention Deep Research Expansion]] for the latest cross-disciplinary source review, visual/audio QA gates, mobile/performance/accessibility constraints and the updated retention evidence boundaries. This feature portfolio remains separate from [[Products/Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]]: core experience systems are not paid products, and critical gameplay information remains available to every player.


## Specification and validation handoff — 26 December 2026

The 12 candidates now have detailed product specifications, including player problem, hypothesis, scope, production brief, dependencies, acceptance tests, analytics, accessibility/performance constraints and rollback conditions:

- [[Products/Ruined Season Visual and Audio Product Specification Pack]]
- [[Research/Ruined Season Visual Audio Validation and Retention Experiment Plan]]
- [[Research/Ruined Season Product Validation Swarm Workboard]]

**Current gate:** specification-ready only. No candidate has been approved for implementation by this update. The recommended first bounded prototype is V-02 + V-03 + V-04 + A-01 as one coordinated readability system. Check existing source-of-truth architecture and P0 correctness work before implementation.


## Detailed specifications and experiment linkage — 26 December 2026

- [[Products/Ruined Season Visual and Audio Product Specifications]] — detailed scope, player problem/promise, dependencies, acceptance criteria, telemetry, risks and product sequencing for all 12 candidates.
- [[Research/Ruined Season Visual Audio Product Experiment Plan]] — E-01 through E-12 with hypotheses, variants, assignment unit, primary metrics, guardrails, prerequisites and analysis requirements.

**Status:** all 12 candidates now have detailed design specifications and proposed experiment mappings. This does not lift the design-only restriction. No test, Studio session, implementation or deployment occurred.


## Creator Hub deep research refinement — 26 December 2026

New official Roblox research is consolidated in [[Research/2026-12-26 Ruined Season Visual Audio Retention Deep Research Delta]]. It strengthens the existing portfolio rather than adding duplicate candidates:

- **V-04:** contextual role/phase HUD, input-aware prompts, responsive safe-area layout and accessible dynamic sizing.
- **V-03:** attention budget and consistent threat-state semantics; avoid competing pulses and decorative effects during critical decisions.
- **V-01 / V-05:** streaming-aware landmark tiers and atmosphere constrained by route, threat and objective visibility.
- **A-01:** semantic cue contract, priority mix/ducking, rate limits and visual equivalents.
- **A-02:** coherent 2D ambient bed plus localized 3D spot ambiences and state-aware transitions.
- **A-04:** independent mix controls, captions/text equivalents for critical events, loudness ceilings and fatigue controls.

**Product decision:** retain the existing 12 product IDs and promote these as acceptance-criteria refinements, not duplicate product entries. V-04, V-03, A-01 and A-02 are the strongest research-backed refinement order. This is not a retention-lift claim or implementation authorization.


## New visual/audio concept promotion — 26 December 2026

The new research workstream generated additional treatments and promoted the strongest into the existing product packages. No duplicate product IDs were created. Detailed evidence and all 20 generated concepts are in [[Research/2026-12-26 Visual Audio Deep Research Swarm - New Concepts and Evidence]].

**Visual refinements promoted:** threat-first composition, contextual HUD attention budget, map landmark silhouette family, input-aware prompts, grayscale/value-only readability, phase-transition grammar, quiet-zone composition, match-memory result card and cosmetic camera-distance QA. These refine V-01, V-02, V-03, V-04 and V-08.

**Audio refinements promoted:** expressive character-action signatures, 2D bed + localized 3D spot ambience, acoustic material zones, semantic threat-cue contracts, priority mix ladder, adaptive music stems, audio fatigue budget, mono-safe movement identity and critical-cue caption/visual pairing. These refine A-01 through A-04.

**Priority order:** V-04/V-03/A-01 first (immediate player comprehension and counterplay), then V-01/A-02 (map identity), then A-03/A-04 and V-08 (feedback, social memory and polish). This is an editorial risk-based order, not a measured player preference ranking.

**Status:** specification refinement only. No implementation, experiment, Studio validation or production approval is implied. The current design-only restriction remains in force.


## Audio, animation and cross-modal technical acceptance — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

The audio portfolio must be implemented against a reviewed Audio API graph; the legacy vault AudioController is not accepted as production code. Each product/asset brief must include CueId, EventId source, audio/visual/caption equivalent, mono/mobile behavior, reduced-motion/low-effects mode, localization keys, asset loading tier, and gameplay-information/privacy classification. Animation markers are sync points for presentation and cannot establish the underlying gameplay effect.
