# AFTERLIFE — Generated Asset Specification Batch 012
**Date:** 2026-12-26  
**Status:** Design-only specifications. No finished asset, implementation, import, test, approval, or release is claimed.  
**Selection basis:** Additive continuation of the curated visual/audio priorities and Batches 003–011. Focus: high-value reusable map kits, clear player feedback, and dependable audio/visual accessibility.

## Batch intent
This batch defines reusable asset families for established AFTERLIFE environments and presentation systems. It does not create new gameplay mechanics, hazards, objectives, or state meanings. All functional behavior and event mappings must be sourced from approved design and authoritative runtime state.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-FV-007 | Forgotten Valley bridge and crossing detail kit | Environment | P1 | Modular bridge/crossing art brief |
| ENV-HF-007 | Hollow Forest research perimeter kit | Environment | P1 | Outpost perimeter dressing family |
| ENV-SKY-001 | Map skyline and horizon composition atlas | Environment | P0 | Skyline silhouette rules |
| ENV-DECOR-001 | Background-only set dressing clusters | Environment | P2 | Non-interactive dressing library |
| UI-PROMPT-001 | Interaction prompt layout and input glyph family | UI | P0 | Responsive prompt system specification |
| UI-RESULT-002 | Match result information hierarchy | UI | P1 | Result screen layout and data rules |
| UI-ACCESS-001 | Accessible icon and label redundancy kit | UI / Accessibility | P0 | Shape, label, and value pairing guide |
| VFX-WATER-001 | Water surface response micro-effect family | VFX | P1 | Scalable water response briefs |
| ANIM-IDLE-001 | Character idle variation and reset briefs | Animation | P2 | Role-safe idle animation set |
| AUD-FOLEY-001 | Environmental foley detail family | Audio | P2 | Restrained map foley briefs |

## ENV-FV-007 — Forgotten Valley Bridge and Crossing Detail Kit
**Purpose:** Give established Valley crossings a coherent industrial identity while preserving their approved navigation silhouettes.

**Components:** Modular rail sections; expansion plates; support brackets; worn deck panels; drainage channels; and nonfunctional maintenance details.

**Rules:** Do not change crossing width, height, collision, or route connectivity. Decorative gaps must not appear traversable if blocked. Avoid high-contrast markings that resemble objective states or hazard boundaries. No detail may imply structural failure or safe/unsafe status unless explicitly defined by approved design.

**Acceptance checks:** Original crossing silhouette retained; collision/visual agreement; no false passage; mobile detail falloff; shared material reuse.

## ENV-HF-007 — Hollow Forest Research Perimeter Kit
**Purpose:** Strengthen the research-outpost identity through a consistent perimeter language.

**Components:** Weathered fence modules; nonfunctional cable supports; abstract warning-panel shells; ground anchor details; and vegetation transition pieces.

**Rules:** Do not imply an actual boundary, locked area, objective zone, or hazard perimeter unless the playable map and approved design define it. Fence gaps and openings must match actual navigation. Avoid readable text or lights that imply unapproved state.

**Acceptance checks:** Clear research-site identity; no false collision/access signal; route visibility; mobile performance; restrained detail density.

## ENV-SKY-001 — Map Skyline and Horizon Composition Atlas
**Purpose:** Establish recognizable map identity through distant silhouette composition.

**Deliverable:** Skyline layering guidance for near, middle, and far silhouettes; horizon placement; negative-space control; landmark spacing; and atmospheric contrast falloff.

**Rules:** Skyline elements must represent approved map geometry and must not imply inaccessible routes or false playable space. Keep high-contrast actor silhouettes distinct from distant shapes. Maintain visual identity under grayscale and low-quality rendering.

**Acceptance checks:** Map recognition at a glance; clear actor separation; stable horizon hierarchy; mobile readability; no misleading geometry.

## ENV-DECOR-001 — Background-Only Set Dressing Clusters
**Purpose:** Populate quiet background spaces efficiently with reusable nonfunctional dressing.

**Clusters:** Industrial maintenance remnants; forest research clutter; weathered shelter storage; distant utility structures; and abandoned transport traces.

**Rules:** All items remain decorative unless explicitly registered as functional. Do not resemble pickups, objective stations, interaction prompts, or route markers. Keep clutter outside movement/camera clearance and avoid blocking landmarks.

**Acceptance checks:** No false affordances; no navigation obstruction; consistent map identity; low unique asset and draw-call budget; mobile readability.

## UI-PROMPT-001 — Interaction Prompt Layout and Input Glyph Family
**Purpose:** Standardize prompts for approved interactions across touch, keyboard, and controller.

**Components:** Action label; input glyph slot; optional hold/progress presentation slot; focus state; and unavailable/interrupted state layout.

**Rules:** Populate only from approved interaction definitions and actual input mappings. Do not invent hold duration, progress, success, or availability. Prompt must match the real interactable and authoritative state. Touch targets must be appropriately sized and avoid conflicting with movement controls.

**Acceptance checks:** Input-device parity; no false prompt; state accuracy; text scaling/localization; mobile safe-area fit; grayscale readability.

## UI-RESULT-002 — Match Result Information Hierarchy
**Purpose:** Present confirmed match outcomes clearly and consistently.

**Hierarchy:** Confirmed outcome; map/match identity; approved participant summary; approved progression/reward information if any; and next-step controls.

**Rules:** Only display data returned by the authoritative match result. Do not invent rankings, rewards, stats, or progression. Distinguish confirmed values from loading or unavailable data. Avoid implying an unconfirmed win/loss state.

**Acceptance checks:** Data-source traceability; no premature outcome; clear hierarchy; localization and mobile layout; missing-data fallback.

## UI-ACCESS-001 — Accessible Icon and Label Redundancy Kit
**Purpose:** Ensure important UI symbols remain understandable without color or icon recognition alone.

**Components:** Icon plus text-label pairing; shape distinctions; optional pattern treatment; minimum contrast guidance; and fallback text-only presentation.

**Rules:** Do not make critical meaning depend solely on color, shape, animation, or a proprietary symbol. Pair critical icons with localized labels where space allows. Ensure user scaling and contrast settings are respected. Decorative icons must not imitate gameplay-critical symbols.

**Acceptance checks:** Meaning retained in grayscale; text fallback available; localization fit; contrast review; small-screen legibility.

## VFX-WATER-001 — Water Surface Response Micro-Effect Family
**Purpose:** Add subtle visual response to approved water surfaces without obscuring ground geometry or implying unsupported physics.

**Treatments:** Small localized ripples; restrained contact disturbance; gentle surface shimmer; and low-density edge response.

**Rules:** Effects are decorative unless a separately approved system assigns meaning. Do not imply water depth, current direction, damage, traversal safety, or hazard timing. Reduced-effects mode must retain all critical information without these effects. Keep reflections and particles lightweight.

**Acceptance checks:** Ground and route readability; no false depth/direction cue; low-end performance; reduced-effects parity; no excessive sparkle or visual noise.

## ANIM-IDLE-001 — Character Idle Variation and Reset Briefs
**Purpose:** Add restrained character life while preserving a stable readable neutral state.

**Briefs:** Subtle weight shift; small head/upper-body variation; role-specific neutral stance variation; and reliable return-to-idle after approved actions.

**Rules:** Idle motion cannot resemble gameplay telegraphs, hide role silhouettes, change apparent hitboxes, or imply a gameplay state. Keep root position and collision stable. Avoid loops that become distracting or imply emotion/personality beyond approved direction.

**Acceptance checks:** No role/telegraph confusion; stable root/collision; smooth reset; mobile silhouette readability; low animation complexity.

## AUD-FOLEY-001 — Environmental Foley Detail Family
**Purpose:** Add restrained environmental texture to maps without competing with critical gameplay audio.

**Families:** Distant structure creak; light foliage contact; sheltered fabric movement; occasional loose debris contact; and subtle rain-on-material layers.

**Rules:** Foley is noncritical unless specifically approved. Avoid sounds that imitate footsteps, Warden movement, objective cues, or disaster warnings. Use sparse scheduling and long cooldowns. Keep peaks controlled and ensure mono compatibility.

**Acceptance checks:** No critical-cue masking; no misleading source identity; controlled loudness; mono fold-down; comfortable mobile-speaker playback.

## Shared production gates
1. Confirm all functional meanings, input mappings, and result fields against approved design before implementation.
2. Use authoritative runtime state for prompts, match outcomes, and state-bound effects.
3. Preserve critical information with color removed, audio muted, effects reduced, and stereo collapsed to mono.
4. Keep all set dressing, water micro-effects, idle variation, and foley nonfunctional unless explicitly approved.
5. Maintain visual/collision agreement, skyline/actor separation, and route readability at mobile scale.
6. Use original or rights-cleared geometry, textures, fonts, sounds, and animation references.
7. Do not imply unsupported access, objective state, water depth, direction, hazard timing, rewards, or match outcomes.
8. Do not mark assets built, tested, imported, approved, monetized, or live without evidence and required owner approval.

## Status ledger
- New asset specifications authored in this batch: 10
- Finished production assets: 0
- Imported to Roblox: 0
- Tested/validated: 0
- Approved for implementation by this document: 0
- Monetized or published: 0

## Related vault sources
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 005]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 007]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 008]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 009]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 010]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 011]]
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
