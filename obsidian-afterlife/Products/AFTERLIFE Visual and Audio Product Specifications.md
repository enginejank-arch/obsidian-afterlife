# AFTERLIFE Visual and Audio Product Specifications

**Date:** 2026-12-26  
**Status:** Detailed design proposals for owner review, not implementation authorization.  
**Execution boundary:** The project dashboard currently prohibits tests, playtests, Studio execution, source implementation and deployment.

## Shared quality gates

Every product must preserve fair counterplay; support mobile and lower-end devices; provide non-color and non-audio alternatives for critical information; avoid sensory fatigue; use original or properly licensed assets; have performance budgets and rollback paths; and be reviewed across device, map, role, party size and experience level. Cosmetic expression must never grant gameplay advantage.

# Visual specifications

## V-01 — Map Identity and Landmark Kit (P0)
**Player problem:** Players become disoriented or confuse map spaces.  
**Promise:** Players recognize their map, landmarks and useful routes without constant arrows.

**Scope**
- Distinct identity systems for The Forgotten Valley and The Hollow Forest, consistent with the Art Direction Bible.
- Restrained palette, skyline/negative-space silhouette, material family, lighting range and atmospheric signature per map.
- 3–5 candidate landmarks per map with distinct silhouettes and useful spatial placement.
- Landmark visibility rules for weather, phase, distance and streaming.
- Route framing through architecture, terrain, light and composition.

**Out of scope:** New map layouts, objectives, traversal mechanics or palette changes without approval.  
**Dependencies:** Art Direction Bible, map manifests, MapLoader/streaming, objective graph, accessibility settings.  
**Acceptance:** Players identify map and a landmark in a blinded task; orient toward a designated route; recognition holds at phone scale/low graphics; landmarks do not hide threats, objectives or exits; streaming never removes critical route information.  
**Telemetry:** map identification, route selection, navigation error and objective reach, segmented by map/device/role/new-player status.  
**Experiment:** E-01 landmark identity and route framing.  
**Risks:** visual noise, misleading landmarks, performance cost. Mitigate with limited landmark count, route validation, reuse/LOD/streaming.

## V-02 — Threat Silhouette and Role-Readability Kit (P0)
**Problem:** Role and state are difficult to identify in dark or cluttered scenes.  
**Promise:** Players identify threat, survivor and relevant states without relying on color.

**Scope:** silhouette/negative-space rules; posture and animation language; restrained distance-aware contrast; approved state shapes for idle, wind-up, active, recovery, injured/downed/rescued where applicable; monochrome and color-vision review.  
**Dependencies:** RoleService, threat ability catalog, rig/animation architecture, camera and lighting rules.  
**Acceptance:** correct role/state classification from screenshots and moving gameplay at mobile scale; no unauthorized information leakage; attack wind-up/recovery remain visible and align with authoritative timing.  
**Telemetry:** role identification response, state comprehension, misidentification.  
**Experiment:** E-02 role silhouette comprehension; pair with E-03 fairness checks.  
**Risk:** outlines reveal concealed players. Do not create through-wall/through-foliage information beyond approved rules.

## V-03 — Threat Telegraph Visual Grammar (P0)
**Problem:** Unreadable tells feel arbitrary; overlong tells remove tension.  
**Promise:** Players understand danger type/direction and can make a meaningful counterplay decision.

**Scope:** for each approved ability, specify anticipation, active danger footprint, outcome feedback and recovery; define timing, geometry, occlusion, camera distance, shape language and reduced-effects fallback. Client effects never redefine hitboxes or outcomes.  
**Dependencies:** ThreatService and ability catalog, server-authoritative timing, animation events, fairness policy, A-01.  
**Acceptance:** players identify ability family/direction and valid counterplay before resolution; cue timing matches authoritative windows; no stale or misleading safety signal; muted audio retains visual tell.  
**Telemetry:** telegraph presented, ability resolved, counter attempted/success, damage and comprehension.  
**Experiment:** E-03 paired telegraph/counterplay test.  
**Guardrails:** threat/survivor outcome, damage distribution, role-specific quits, audio-off parity.

## V-04 — Survivor Objective and Interaction HUD (P0)
**Problem:** New players do not know the next useful action or whether an interaction worked.  
**Promise:** Players identify and perform the next valid action without decoding a wall of text.

**Scope:** hierarchy for objective, contextual interaction, progress, teammate state and phase; input-aware mobile/controller/keyboard layouts; clear accepted/blocked states; icons plus text/shape; safe-area and touch-target rules. No new objectives or match rules.  
**Dependencies:** ObjectiveService IDs, interaction adapters, input abstraction, phase state, localization and UI architecture.  
**Acceptance:** first-time players identify next valid action; distinguish available/in-progress/completed/unavailable; touch targets do not overlap controls; UI never invents authoritative state.  
**Telemetry:** prompt shown, interaction attempted/rejected, objective start/complete, first meaningful action.  
**Experiment:** E-04 objective HUD clarity.  
**Guardrails:** match completion, screen obstruction, touch errors, early leave.

## V-05 — Match Phase and World-State Transitions (P1)
**Problem:** Players miss escalation or misunderstand world changes.  
**Promise:** Players feel and understand escalation without losing visibility.

**Scope:** phase-specific lighting/atmosphere per map; concise UI/audio pairing; bounded transition duration; no sudden exposure changes or unapproved tactical information.  
**Dependencies:** match phase contract, map manifests, lighting ownership, A-02, accessibility/performance budgets.  
**Acceptance:** correct phase comprehension; routes/objectives/threat tells remain visible; frame-time and memory remain within approved budgets.  
**Telemetry:** phase seen/comprehension and objective action latency after transition.  
**Experiment:** E-05 phase comprehension.  
**Guardrails:** navigation errors, discomfort, frame time, disconnects.

## V-06 — Impact and Damage Feedback Language (P1)
**Problem:** Actions feel unresponsive when outcomes are unclear.  
**Promise:** Players understand what happened without screen clutter.

**Scope:** localized feedback for hit/block/counter, damage, rescue, resource, craft, shelter and objective states where approved; separate attacker and target confirmation; reduced-motion/effects variants; reconcile prediction with server rejection.  
**Dependencies:** authoritative action results, animation/hit-confirm ownership, state contracts, A-04, accessibility.  
**Acceptance:** correct cause/outcome attribution; no effect conceals actors/telegraphs; reduced-effects preserves information; rejected actions do not leave false confirmation.  
**Telemetry:** feedback presented, result confirmed, interaction retry, action comprehension.  
**Experiment:** E-06 action feedback comprehension.  
**Guardrails:** mistaken-hit reports, obstruction, discomfort, performance.

## V-07 — Lobby and Match-Start Social Space (P1)
**Problem:** Players waiting for a match do not understand queue/party status or what comes next.  
**Promise:** Queue and party state are clear; waiting is purposeful but not longer.

**Scope:** honest queue state, party visibility, map/mode briefing, role basics, optional short briefing only if it does not affect eligibility or extend required wait; one signature social landmark.  
**Dependencies:** LobbyService/MatchCoordinator, party/invite system, queue state, privacy policy.  
**Acceptance:** queue/party comprehension; no added queue wait; cancellation follows policy; no false promise of imminent assignment.  
**Telemetry:** queue entered/status seen, party ready, match assigned, cancellation, wait duration.  
**Experiment:** E-07 queue-state clarity.  
**Guardrails:** abandonment, fill quality, late arrivals, transfer failures, party breakup.

## V-08 — Result and Reward Presentation (P1)
**Problem:** Players do not understand outcome, contribution, saved rewards or next step.  
**Promise:** Players understand result, contribution, earned reward and how to continue.

**Scope:** team outcome, role-specific contribution, truthful highlights, reward status only after durable server confirmation, return/rematch actions and pending-recovery state. No pressure timers or manipulative near-miss.  
**Dependencies:** immutable match result, RewardService idempotency, ReturnToHub, party/queue APIs, analytics.  
**Acceptance:** UI matches immutable server result; no reward claim before durable grant; duplicate delivery does not duplicate rewards; clear next step.  
**Telemetry:** result viewed, reward resolved, result action selected, rematch, return completed.  
**Experiment:** E-08 result/reward clarity.  
**Guardrails:** missing/duplicate rewards, support incidents, abandonment, rage quits.

# Audio specifications

## A-01 — Threat Warning and Counterplay Sound Grammar (P0)
**Problem:** Masked or indistinguishable audio cues make danger feel unfair.  
**Promise:** Meaningful cues communicate danger, while muted-audio players retain equivalent critical information.

**Scope:** per-ability warning/active/outcome/recovery family; distinguish rhythm/timbre/transient; distance/occlusion; concurrency priority; mix headroom; separate volume controls; visual equivalent; asset provenance.  
**Dependencies:** ThreatService timing/catalog, spatial audio, V-03, asset registry, accessibility.  
**Acceptance:** blind listeners identify cue family/direction above chance; intelligible on phone/mono; audio-off parity; no clipping/masking/fatigue; onset aligns with visual/server state.  
**Telemetry:** cue played, audio settings, counter attempt/success, comprehension.  
**Experiment:** E-03 paired with V-03; E-09 mix priority.  
**Guardrails:** fairness, audio-off parity, cue confusion, complaints.

## A-02 — Forgotten Valley / Hollow Forest Sonic Identity (P0)
**Problem:** Maps feel interchangeable or lack emotional identity.  
**Promise:** Each world is recognizable through original atmosphere without masking gameplay.

**Scope:** original short map motifs and ambience beds; localized 3D ambiences; restrained variation; phase-aware transitions; gameplay cues outrank ambience; independent ambience/music controls.  
**Dependencies:** map identity and phase states, asset registry, A-01, V-05, asset permissions.  
**Acceptance:** blind map identification; no masking; no loudness spikes; no excessive fatigue; rights documented.  
**Telemetry:** map audio profile, ambience setting, map identification, session end.  
**Experiment:** E-10 map sonic identity.  
**Guardrails:** critical cue detection, audio disable rate, fatigue, performance.

## A-03 — Movement and Material Sound Palette (P1)
**Problem:** Movement sounds weightless/repetitive or reveals too much.  
**Promise:** Movement feels grounded without leaking hidden player information.

**Scope:** material families for wood/stone/foliage/water/shelter where present; speed/state variants; controlled randomization; distance/occlusion; concurrency caps; listener rules explicitly aligned to stealth design.  
**Dependencies:** surface tags/map manifests, movement state, stealth rules, concurrency policy, V-01.  
**Acceptance:** material recognition in controlled listening; no unauthorized concealed-player detection; no harsh loops; balanced mono/mobile playback.  
**Telemetry:** movement profile, surface category, concurrency drops, approved stealth-detection event.  
**Experiment:** E-11 material sound/fairness.  
**Guardrails:** stealth fairness, fatigue, cue masking, performance.

## A-04 — Objective, UI and Match-Result Feedback Pack (P1)
**Problem:** Players miss successful interactions or hear UI noise with no stable meaning.  
**Promise:** Important interactions have brief, recognizable confirmation.

**Scope:** one-meaning-per-cue grammar for accepted/rejected interaction, objective progress/completion, rescue, crafting/resource success and match result; mix priority/ducking; visual/text alternatives; separate volume controls. Success sound only after authoritative confirmation.  
**Dependencies:** Objective/Inventory/Crafting/Reward contracts, immutable result, V-04/V-06/V-08, audio settings.  
**Acceptance:** cue meaning correctly identified; no success cue for rejected action; critical cue priority preserved; mute retains visual confirmation.  
**Telemetry:** UI cue played, interaction result, objective completion, result viewed.  
**Experiment:** E-12 feedback comprehension.  
**Guardrails:** cue confusion, repeated attempts, mute/volume changes, accessibility parity.

## Asset registry requirements

Before production, record stable asset key/version, owning product and invoking state, verified asset ID/ownership, creator/source/license, target platform/fallback, memory/streaming/concurrency budget, accessibility equivalent, review status and rollback version. Never invent IDs, permissions, timings or approvals.

## Dependency order

1. Resolve authoritative ability, phase, objective and result contracts.
2. V-02 + V-03 + A-01 as one fairness/readability system.
3. V-01 + A-02 as map identity systems.
4. V-04 + A-04 as first-session interaction feedback.
5. V-06 + A-03 as action/material feedback.
6. V-05 + V-07 + V-08 after lifecycle, queue and durable reward contracts stabilize.

All 12 specifications are proposals. Owner approval is required before any execution.


## New concept promotion batch — 26 December 2026

The focused research refresh in [[Research/2026-12-26 Visual Audio Deep Research Swarm - New Concepts and Evidence]] generated additional treatments and promoted the strongest into the existing product specifications. These are refinements to existing package IDs, not duplicate products.

### V-01 — Map Identity and Landmark Kit refinements
- Create a 3–5 landmark silhouette family per map, each readable at distance and in grayscale.
- Use architecture, terrain, negative space and restrained light to frame routes naturally.
- Define quiet-zone composition for safe rooms/social spaces: reduced visual motion, clear interaction zones and calmer contrast.
- Streaming/low-graphics validation: landmarks must not disappear when decorative details fail to load.

### V-02 / V-03 — Role and Threat Readability refinements
- Threat-first composition grid: threat, counterplay route and objective compete for a deliberately limited visual attention budget.
- Test silhouettes at thumbnail, phone, normal gameplay and spectator distances.
- Critical role/threat/objective states must remain distinguishable in grayscale; combine shape, value, icon and motion rather than color alone.
- Reserve strong animation for state change and confirmation; suppress decorative pulses during high-stakes decisions.

### V-04 — Survivor Objective and Interaction HUD refinements
- Contextual HUD attention budget: surface only information relevant to current role, phase, location and held item.
- Input-aware prompt skin: touch, gamepad and keyboard labels/icons must reflect the active input immediately.
- Responsive safe-area layout and user-respecting text/UI scaling.
- Measure first meaningful action latency, first objective action latency, rejected interactions and comprehension, not subjective neatness alone.

### V-08 — Result and Reward Presentation refinements
- Add a match-memory card treatment: map identity, team result, truthful contribution summary and clear next action.
- Share-safe layout must avoid exposing private identifiers or implying a false achievement.
- Reward display remains contingent on durable grant confirmation; no manipulative near-miss or misleading rarity presentation.

### A-01 — Threat Warning and Counterplay Sound Grammar refinements
- Every cue requires a semantic contract: meaning, source, priority, audible range, distance behavior, concurrency cap, repetition/rate limit and visual equivalent.
- Critical cue mix priority must pre-empt noncritical ambience/music without painful peaks.
- Audio-off parity: essential threat/counterplay information remains available visually and is not reduced by muting.

### A-02 — Map Sonic Identity refinements
- Use a stable 2D soundbed plus localized 3D spot ambiences, with map-specific motifs and controlled phase transitions.
- Adaptive music stems are P1 and may change mood/intensity only after threat cue priority is validated.
- Add source-position/range/clipping visualization to internal audio QA; not a player-facing feature.

### A-03 / A-04 — Movement and Feedback refinements
- Add expressive but short character-action signatures and controlled material acoustic zones.
- Maintain recognizable movement feedback in mono and on phone speakers; randomization must preserve semantic identity.
- Add audio fatigue controls: concurrency limits, variation pools, repetition limits, separate mix controls and clipping ceilings.
- Essential cues need visual/text equivalents; cosmetic audio cannot modify gameplay information.

**Promotion status:** research-selected refinements only. Product IDs, owners, implementation approval, Studio validation and release authorization remain unchanged and are not granted by this document update.
