# AFTERLIFE — Generated Asset Specification Batch 008
**Date:** 2026-12-26  
**Status:** Design-only asset specifications. No finished asset, implementation, import, test, approval, or release is claimed.  
**Selection basis:** Additive continuation of the vault's curated visual/audio priorities and Batches 003–007. This batch concentrates on reusable environment modules, readable HUD composition, and critical-cue production discipline.

## Batch intent
Create reusable presentation building blocks that improve consistency without adding or changing gameplay rules. All state meanings, interaction mappings, timings, and functional behaviors must be supplied by approved design before implementation.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-MOD-001 | Modular shelter interior dressing kit | Environment | P1 | Reusable shelter dressing modules |
| ENV-DOOR-001 | Doorway and threshold visual language | Environment | P0 | Consistent entry/exit visual family |
| ENV-LGT-001 | Map lighting zone reference set | Lighting | P0 | Lighting composition and value targets |
| UI-HUD-001 | HUD information grouping and spacing kit | UI | P0 | Responsive HUD layout rules |
| UI-OBJ-003 | Objective station visual module family | UI / Environment | P0 | Approved-state-ready station presentation |
| UI-ALERT-001 | Alert severity hierarchy template | UI / Accessibility | P0 | Severity presentation specification |
| VFX-RED-001 | Reduced-effects parity treatment set | VFX / Accessibility | P0 | Stable low-effects alternatives |
| ANIM-TURN-001 | Character turn and facing transition briefs | Animation | P1 | Readable turn transition set |
| AUD-PRI-001 | Critical cue priority and ducking matrix | Audio | P0 | Mix-priority specification |
| AUD-LOC-001 | Audio localization and mono-compatibility test brief | Audio | P0 | Spatial/mono validation plan |

## ENV-MOD-001 — Modular Shelter Interior Dressing Kit
**Purpose:** Give shelter interiors a coherent, reusable visual identity while preserving clear movement and interaction space.

**Modules:** Wall-mounted utility panels; restrained storage forms; bench variants; ceiling supports; floor edge trims; nonfunctional notice frames; and low-detail service clutter clusters.

**Rules:** Dressing remains decorative unless an approved interaction explicitly assigns function. Preserve entry, exit, camera, and movement clearance. Do not place props where they resemble an objective, pickup, or usable station. Reuse shared materials and avoid dense high-frequency clutter.

**Acceptance checks:** Clear circulation space; no false interactables; consistent shelter identity; mobile performance budget documented; silhouette and contrast hierarchy preserved.

## ENV-DOOR-001 — Doorway and Threshold Visual Language
**Purpose:** Make thresholds and passages visually legible without implying unsupported access rules.

**Components:** Frame profiles; lintel and jamb variations; threshold strips; sheltered-to-exposed material transitions; and approved-state-neutral trim accents.

**Rules:** Geometry must agree with actual collision and access behavior. Do not use color alone to indicate access. A decorative frame cannot imply a door is open, locked, safe, or interactive. Any state-specific treatment must consume an approved authoritative state.

**Acceptance checks:** Visual/collision agreement; passage width remains clear; no false access signal; readable in grayscale and at mobile scale.

## ENV-LGT-001 — Map Lighting Zone Reference Set
**Purpose:** Establish consistent lighting composition across maps while preserving actor, objective, and route readability.

**Reference zones:** Exterior open space; dense forest canopy; industrial interior; shelter interior; covered passage; and transition between exposed and enclosed spaces.

**Guidance:** Specify target value relationships, shadow softness ranges, exposure stability, and practical-light restraint for each zone. Treat warm-safe/cold-danger as a broad atmospheric motif only where consistent with the approved visual direction, never as the sole source of gameplay information.

**Rules:** No lighting treatment may hide actors, objectives, hazards, or route cues. Avoid abrupt exposure pumping, intense bloom, high-contrast flicker, and mobile-hostile shadow dependence. Reduced graphics must retain essential value separation.

**Acceptance checks:** Grayscale readability; stable exposure transitions; low-graphics parity; no critical information conveyed by hue alone; performance budget documented.

## UI-HUD-001 — HUD Information Grouping and Spacing Kit
**Purpose:** Create a predictable hierarchy for HUD information across supported screen sizes.

**Deliverable:** Layout rules for grouping related information, spacing tokens, alignment, minimum touch-safe regions, text scaling, and safe-area behavior.

**Rules:** Do not invent new HUD fields or gameplay information. Use only approved information sources and labels. Keep critical information visually distinct from decorative/status flavor. Avoid covering central play space or important actor silhouettes. Mobile layout must preserve the same information and interaction capability as larger screens.

**Acceptance checks:** Small-screen legibility; text scaling; safe-area compliance; no overlap with critical play space; consistent hierarchy in landscape and supported aspect ratios.

## UI-OBJ-003 — Objective Station Visual Module Family
**Purpose:** Provide a consistent presentation shell for objective stations whose exact function and states are defined elsewhere.

**Modules:** Neutral station base; label plate; interaction focus region; progress display slot; completed-state display slot; and unavailable-state display slot.

**Rules:** This specification defines presentation slots only, not objective mechanics or state meanings. Populate state slots only from approved authoritative data. Do not add progress, urgency, completion, or availability cues unless those states exist in the approved design. Ensure world presentation and HUD presentation use the same state identifier.

**Acceptance checks:** No invented state; consistent world/HUD state; interaction region agrees with actual affordance; accessible shape/value alternatives; readable at mobile scale.

## UI-ALERT-001 — Alert Severity Hierarchy Template
**Purpose:** Establish a reusable hierarchy for approved alerts so urgent information is distinguishable without relying on color or audio.

**Template levels:** Critical; important; informational. These are presentation categories only and must be mapped to approved event classes before use.

**Rules:** Do not assign events to severity levels without owner-approved design. Use shape, label, icon, and restrained motion as redundant channels. Avoid flashing, screen shake, and persistent obstruction. Define interruption and stacking behavior before implementation. Never show an alert before the authoritative event.

**Acceptance checks:** Severity distinguishable in grayscale; readable with audio muted; no unsupported urgency; stacking and interruption behavior specified; reduced-motion support.

## VFX-RED-001 — Reduced-Effects Parity Treatment Set
**Purpose:** Ensure reduced-effects settings preserve essential event meaning and timing.

**Treatments:** Stable shape/value accents; simplified non-flashing impact markers; static telegraph support; and restrained transition markers for already-approved events.

**Rules:** Reduced-effects alternatives must not remove critical information or change its timing. Avoid rapid luminance changes, persistent camera motion, full-screen overlays, and effects that obscure actors. User settings must be respected consistently across all supported effects.

**Acceptance checks:** Critical meaning retained; no timing mismatch; no flashing; actor visibility maintained; low-end/mobile performance documented.

## ANIM-TURN-001 — Character Turn and Facing Transition Briefs
**Purpose:** Improve facing readability while keeping character motion consistent with authoritative movement and animation state.

**Briefs:** Idle-to-turn; locomotion direction change; turn-in-place settle; interrupted turn recovery; and turn-to-neutral.

**Rules:** Do not imply movement speed, attack wind-up, invulnerability, or control lock that is not present in approved gameplay. Keep root motion and collision consistent with the movement system. Preserve distinct Warden and survivor silhouettes without changing role recognition or competitive readability.

**Acceptance checks:** No apparent gameplay timing change; no root/collision mismatch; clear silhouette at distance; blend and rig constraints documented.

## AUD-PRI-001 — Critical Cue Priority and Ducking Matrix
**Purpose:** Protect the intelligibility of critical audio cues when multiple sounds overlap.

**Deliverable:** A proposed mix matrix template covering critical gameplay cues, character movement, objective cues, disaster ambience, map ambience, shelter ambience, and UI feedback. Actual priority assignments must be approved against the game's authoritative cue taxonomy.

**Rules:** Do not invent or reorder gameplay cue priority. Ambience and decorative audio must never mask critical cues. Ducking must be smooth, bounded, and free of pumping artifacts. Preserve cue onset and release information. Provide captions or equivalent visual information for critical events as specified by the approved accessibility mapping.

**Acceptance checks:** Critical cue audibility under dense mixes; no clipped peaks; no audible pumping; phone-speaker intelligibility; mono fold-down; priority table reviewed before implementation.

## AUD-LOC-001 — Audio Localization and Mono-Compatibility Test Brief
**Purpose:** Validate that spatial audio remains useful without making essential gameplay information dependent on stereo perception.

**Test cases:** Stereo headphones; mono phone speaker; low-volume playback; left/right channel collapse; overlapping sources; and user-selected audio accessibility settings.

**Rules:** Spatial direction may enhance awareness but cannot be the only channel for critical information. Do not claim calibrated distance or direction unless the runtime system supports it. Keep essential cues distinguishable in mono and at comfortable listening levels. Document platform-specific limitations rather than silently weakening cue meaning.

**Acceptance checks:** Critical cue recognition in mono; no phase cancellation of essential sounds; comfortable peak levels; captions/visual counterparts verified; limitations documented.

## Shared production gates
1. Reconcile all functional meanings and state mappings with approved design before implementation.
2. Maintain one authoritative source for each gameplay state and event.
3. Preserve critical information with color removed, audio muted, effects reduced, and stereo collapsed to mono.
4. Keep environment dressing decorative unless explicitly approved as functional.
5. Maintain visual/collision agreement and actor/objective/route readability at mobile scale.
6. Use original or rights-cleared materials, sounds, and motion references.
7. Do not imply unsupported direction, distance, timing, hazard, objective, access, or urgency information.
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
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
