# AFTERLIFE — Generated Asset Specification Batch 010
**Date:** 2026-12-26  
**Status:** Design-only specifications. No finished asset, implementation, import, test, approval, or release is claimed.  
**Selection basis:** Additive continuation of the curated visual/audio priorities and Batches 003–009. This batch targets landmark readability, disaster atmosphere, interaction clarity, and character/audio signature consistency.

## Batch intent
Define production-ready briefs for reusable asset families without inventing gameplay rules. Functional meanings, event timing, interaction behavior, and state mappings must be supplied by approved design and authoritative runtime systems.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-LAND-001 | Landmark silhouette distance tiers | Environment | P0 | Near/mid/far landmark profile rules |
| ENV-WTH-001 | Weather exposure dressing family | Environment | P1 | Weather-worn prop and surface treatments |
| ENV-WTR-001 | Flooded-surface visual response library | Environment | P1 | Waterline and wet-surface art rules |
| ENV-DEC-001 | Reusable environmental decal atlas brief | Environment | P2 | Controlled decal family specification |
| UI-ROUTE-001 | Route and landmark map legend family | UI | P1 | Accessible map-symbol language |
| UI-LOAD-002 | Loading-screen composition and fallback kit | UI | P1 | Responsive loading layout states |
| VFX-ATM-001 | Disaster atmosphere density layers | VFX | P0 | Scalable atmosphere layer specification |
| VFX-OBJ-001 | Objective state transition accent family | VFX | P0 | State-bound, non-obscuring accents |
| ANIM-WD-001 | Warden anticipation and recovery pose briefs | Animation | P0 | Silhouette-first animation direction |
| AUD-FOOT-001 | Footstep surface transition continuity set | Audio | P1 | Surface-change transition briefs |

## ENV-LAND-001 — Landmark Silhouette Distance Tiers
**Purpose:** Keep major landmarks recognizable at multiple viewing distances and device quality levels.

**Deliverable:** A three-tier profile guide for near, mid, and far views, covering silhouette, value grouping, detail reduction, and skyline placement. Apply to established landmark families such as floodgate structures, bridges, water towers, forest outposts, and canopy gaps.

**Rules:** Preserve each landmark's approved overall silhouette. Do not add high-contrast detail that competes with actors or critical interactables. Far-tier recognition must survive grayscale conversion and reduced texture quality. Avoid using landmark lighting as a hazard or objective indicator.

**Acceptance checks:** Recognition at intended camera distances; silhouette consistency across tiers; grayscale separation; mobile/low-graphics legibility; no false gameplay signal.

## ENV-WTH-001 — Weather Exposure Dressing Family
**Purpose:** Give exposed and sheltered locations a consistent weather-worn material language.

**Components:** Rain-streaked trim; wind-scoured paint; softened timber edges; oxidized fasteners; damp fabric covers; and restrained debris accumulation.

**Rules:** These treatments are decorative and static unless separately approved. Do not imply wind direction, safe shelter, exposure damage, or hazard intensity. Keep material variation within the shared palette and avoid noisy surface detail.

**Acceptance checks:** Consistent weather identity; no unsupported gameplay implication; shared material reuse; decal/texture budget; readable under varied lighting.

## ENV-WTR-001 — Flooded-Surface Visual Response Library
**Purpose:** Create a coherent visual vocabulary for wet ground and flood-affected surfaces in established map areas.

**Treatments:** Shallow reflective patches; matte dampness; waterline residue; silt deposits; softened edge transitions; and restrained puddle silhouettes.

**Rules:** Visual wetness must not falsely communicate actual water depth, traversal permission, damage, or hazard timing. Reflective response must not obscure floor geometry or route edges. Use conservative reflections on mobile and reduced graphics.

**Acceptance checks:** Ground boundaries remain clear; no false depth cue; stable performance; grayscale readability; consistent waterline treatment.

## ENV-DEC-001 — Reusable Environmental Decal Atlas Brief
**Purpose:** Reduce one-off texture creation by defining a compact, reusable decal vocabulary.

**Families:** Paint wear; mineral residue; water staining; dirt accumulation; paper remnants; non-legible maintenance marks; and surface abrasion.

**Rules:** Avoid readable text that implies lore or functional instructions unless approved. Control repetition, rotation, scale, and density to prevent obvious tiling. Do not place decals over collision boundaries or critical interactable surfaces in ways that confuse affordances.

**Acceptance checks:** Reuse across map materials; no visible repetition pattern at normal play distance; atlas memory budget; no false signage or objective marking.

## UI-ROUTE-001 — Route and Landmark Map Legend Family
**Purpose:** Establish a consistent legend for map information that is explicitly approved for player display.

**Components:** Landmark symbol; route segment key; named-location marker; player-position marker; and neutral map annotation style.

**Rules:** This is a visual vocabulary only. Include only map data and labels approved for the actual map UI. Do not invent safe-route, danger, objective, or teammate information. Symbols must remain distinguishable without color and support localization and screen scaling.

**Acceptance checks:** Grayscale distinction; symbol-label pairing; mobile legibility; localization fit; no unapproved strategic information.

## UI-LOAD-002 — Loading-Screen Composition and Fallback Kit
**Purpose:** Keep loading presentation visually coherent while ensuring system status remains understandable.

**Layouts:** Wide landscape composition; compact mobile composition; text-light fallback; and neutral error/timeout handoff layout.

**Rules:** Loading art must not imply that a match has started or that a gameplay state is active. Required progress, error, and retry information takes precedence over decoration. Avoid flashing, dense motion, and small text. Use approved map identity content only.

**Acceptance checks:** Responsive safe areas; clear system status; readable typography; graceful missing-art fallback; reduced-motion behavior.

## VFX-ATM-001 — Disaster Atmosphere Density Layers
**Purpose:** Provide scalable atmosphere that reinforces already-approved disaster phases without obscuring gameplay.

**Layers:** Distant sky tone; horizon haze; local particulate; environmental motion accents; and low-frequency visual density variation.

**Rules:** Layer activation and timing must follow approved phase state. Atmosphere is not a substitute for warning UI or telegraphs. Preserve actor, route, objective, and hazard visibility. Reduced-effects mode must retain critical information through stable shape/value cues rather than decorative particles.

**Acceptance checks:** Critical silhouette visibility; no false phase timing; adjustable density; mobile performance; reduced-effects parity; stable exposure.

## VFX-OBJ-001 — Objective State Transition Accent Family
**Purpose:** Give approved objective state changes a restrained and consistent visual punctuation.

**Treatments:** Brief localized accent; neutral settle; completed-state confirmation treatment; and interruption/reversal settle where those states exist in approved design.

**Rules:** Trigger only from authoritative state transitions. Do not add progress stages, urgency, completion, or failure states not present in approved design. Never cover the objective interaction region or communicate success before server-authoritative confirmation. Provide a non-color state distinction.

**Acceptance checks:** State-to-effect mapping verified; no false success; no obstruction; reduced-effects equivalent; timing follows authoritative event.

## ANIM-WD-001 — Warden Anticipation and Recovery Pose Briefs
**Purpose:** Improve readability of existing Warden action phases through consistent silhouette and pose design.

**Briefs:** Approved anticipation pose; action-release pose; recovery pose; interrupted-action return; and neutral locomotion re-entry. Exact action mapping and timing must come from approved gameplay specifications.

**Rules:** Do not invent attacks, ranges, hitboxes, wind-up duration, recovery duration, or control restrictions. Preserve Warden role recognition and readable separation from survivor silhouettes. Avoid pose shapes that conceal the character or imply a different action.

**Acceptance checks:** Pose phases distinguishable at distance; no apparent timing mismatch; role silhouette preserved; no hitbox/root mismatch; mobile readability.

## AUD-FOOT-001 — Footstep Surface Transition Continuity Set
**Purpose:** Make movement sound coherent when characters cross between established surface materials.

**Transitions:** Concrete-to-metal; soil-to-leaf litter; timber-to-concrete; wet stone-to-dry ground; and shallow debris-to-solid floor, subject to actual surface taxonomy.

**Rules:** Surface mapping must use the approved material/surface system. Do not imply exact distance, direction, speed, or identity beyond what the audio system reliably communicates. Avoid abrupt loudness jumps and excessive transient overlap. Footsteps must remain subordinate to critical Warden, hazard, and objective cues.

**Acceptance checks:** Smooth transition between surface sets; consistent loudness; mono compatibility; phone-speaker clarity; no masking of critical cues.

## Shared production gates
1. Reconcile every functional meaning, phase mapping, and event trigger with approved design before implementation.
2. Use authoritative runtime state for objective, disaster, and character action presentation.
3. Preserve critical information with color removed, audio muted, effects reduced, and stereo collapsed to mono.
4. Keep weather dressing, decals, and atmospheric details nonfunctional unless explicitly approved.
5. Maintain landmark, actor, route, objective, and collision readability at mobile scale.
6. Use original or rights-cleared textures, sounds, fonts, and animation references.
7. Do not imply unsupported depth, direction, distance, timing, hazard, objective, or route safety.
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
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
