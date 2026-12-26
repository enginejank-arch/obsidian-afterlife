# AFTERLIFE — Generated Asset Specification Batch 006
**Date:** 2026-12-26  
**Status:** Design-only specifications. No production, import, test, approval, or release is implied.  
**Selection basis:** Continuation of the vault's curated visual/audio priorities and asset batches 003–005. This batch targets landmark recognition, player-facing feedback, disaster readability, and scalable content variation.

## Batch intent
Build a coherent set of repeatable environmental and interface assets that improve callouts, navigation, and feedback without creating false gameplay information. All concepts remain subject to the approved design, owner decisions, and current design-only boundary.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-LM-001 | Landmark callout silhouette family | Environment | P0 | Map-specific distant landmark kit |
| ENV-SGN-001 | Non-interactive wayfinding language | Environment / signage | P1 | Sign shape and placement rules |
| ENV-FV-005 | Forgotten Valley flood debris clusters | Environment props | P1 | Modular debris set |
| ENV-HF-005 | Hollow Forest canopy gap landmarks | Environment | P1 | Controlled skyline gap kit |
| UI-FBK-001 | Interaction feedback micro-state family | UI / feedback | P0 | Confirm, deny, wait, and cancel feedback |
| UI-ICON-001 | Universal utility icon family | UI / iconography | P1 | Consistent non-objective icon set |
| VFX-WARN-001 | Disaster warning visual punctuation | VFX / UI | P0 | Staged, accessible warning treatment |
| ANIM-CHR-001 | Character locomotion silhouette polish briefs | Animation | P1 | Neutral movement readability set |
| AUD-WD-001 | Warden movement signature palette | Audio | P1 | Original, non-deceptive movement textures |
| AUD-UI-001 | UI interaction sound micro-family | Audio | P2 | Soft navigation and confirmation sounds |

## ENV-LM-001 — Landmark Callout Silhouette Family
**Purpose:** Make map locations recognizable in player conversation and navigation without requiring persistent labels.

**Forgotten Valley direction:** Floodgate control structure, elevated water tower, broken bridge profile, and industrial roofline.  
**Hollow Forest direction:** Research outpost antenna, split-canopy crown, distinctive root arch, and remote ridge profile.

**Design rules:** Each landmark gets one dominant silhouette feature and a secondary supporting feature. Keep landmarks distinguishable in grayscale, fog, and phone-size views. Do not use objective colors or threat-like shapes as the sole identity cue. Preserve skyline negative space around likely actor movement.

**Acceptance checks:** A landmark can be identified from multiple approach angles; no critical route or actor is hidden; distant proxy remains recognizable.

## ENV-SGN-001 — Non-Interactive Wayfinding Language
**Purpose:** Establish a consistent environmental sign vocabulary while avoiding unapproved navigation mechanics.

**Components:** Abstract district plates, weathered direction boards with non-critical text, building identifiers, and map-specific material frames.

**Rules:** Signage is decorative/contextual until actual destinations and route semantics are approved. Do not invent names, distances, exits, objective directions, emergency instructions, or live hazard warnings. Any future functional sign must match the authoritative map and localization source.

**Acceptance checks:** No false directions; no imitation of objective UI; no real-world emergency-service marks; legible hierarchy without implying unimplemented functionality.

## ENV-FV-005 — Forgotten Valley Flood Debris Clusters
**Purpose:** Add flood aftermath detail and map-specific material identity.

**Components:** Branch bundles, displaced timber, silted containers, bent lightweight fencing, water-worn fabric, and small debris caught at non-traversal edges.

**Rules:** Keep debris outside traversal, camera, and interaction clearances. No cluster may resemble a collectible, objective, or live hazard marker. Use a small modular set with shared materials and distant simplification.

**Acceptance checks:** Collision-free decorative placement; route visibility; controlled texture and instance count; no misleading hazard boundary.

## ENV-HF-005 — Hollow Forest Canopy Gap Landmarks
**Purpose:** Use controlled negative space in the canopy to create memorable orientation cues.

**Components:** A small family of open-sky windows, split branch crowns, asymmetrical arch gaps, and distant ridge silhouettes.

**Rules:** Canopy gaps are orientation landmarks, not guaranteed safe routes or objective indicators. Preserve consistent midground actor contrast. Avoid repeated identical silhouettes that collapse into visual noise. Reduced-density variants must retain the landmark's defining shape.

**Acceptance checks:** Distinguishable against changing sky values; no threat concealment; stable low-graphics composition; no color-only meaning.

## UI-FBK-001 — Interaction Feedback Micro-State Family
**Purpose:** Give immediate, consistent feedback for user input and interaction state.

**States:** Accepted; unavailable; waiting; canceled/interrupted. Progress and completion remain governed by the objective state atlas, not duplicated here.

**Visual treatment:** Compact icon-plus-label pattern, brief state transition, and consistent placement near the triggering control. Use shape and text first; color is supplementary.

**Rules:** Never imply success before the authoritative system confirms it. Unavailable/waiting feedback must not obscure objectives or actor movement. Provide non-animated and reduced-motion alternatives. Do not expose internal error codes to players.

**Acceptance checks:** State meaning survives grayscale and small screens; feedback appears only for the correct event; no false success; mobile safe-area compliant.

## UI-ICON-001 — Universal Utility Icon Family
**Purpose:** Standardize non-objective interface symbols such as settings, audio, captions, accessibility, and help.

**Design language:** Simple geometric silhouettes, consistent stroke weight, optical alignment, and predictable filled/outline states.

**Rules:** Keep utility icons visually distinct from objective and threat iconography. Pair ambiguous symbols with localized labels. Do not hide critical settings behind unlabeled icons. Provide scalable vector source in any future implementation package.

**Acceptance checks:** Recognizable at small size; distinct from gameplay-state atlas; high-contrast compatible; localization and touch-target requirements documented.

## VFX-WARN-001 — Disaster Warning Visual Punctuation
**Purpose:** Reinforce a real disaster warning with a clear staged visual treatment that does not replace explicit hazard UI.

**Stages:** Early warning; imminent transition; active phase; receding. Each stage must map one-to-one to authoritative game state and use a stable shape/motion grammar.

**Treatment:** Localized environmental shift, restrained warning accent, and clear state label/icon where needed. Avoid full-screen overlays, intense flashes, color-only changes, or sudden visibility reduction.

**Rules:** The warning must be fair and consistent across graphics settings. No visual may claim a hazard is active or safe before the game state says so. Reduced-effects mode retains equivalent warning information through stable UI/text cues.

**Acceptance checks:** All stages distinguishable without color; sufficient warning readability; no actor/route occlusion; no flashing; parity with reduced-effects settings.

## ANIM-CHR-001 — Character Locomotion Silhouette Polish Briefs
**Purpose:** Improve readability of neutral movement without changing speed, reach, collision, or gameplay timing.

**Briefs:** Idle-to-move transition; walk/run cycle silhouette pass; stop/deceleration pose; turn-in-place; carried-equipment stabilization. Exact movement values remain outside this asset brief.

**Rules:** Animation must follow approved movement state and must not alter root displacement or collision. Keep arms/legs distinguishable against common map backgrounds. Avoid excessive secondary motion and dangling accessories. Cosmetics cannot conceal role identity or telegraphs.

**Acceptance checks:** Readable at distance and low frame rate; no apparent speed mismatch; stable root/collision; reduced-motion alternative where supported.

## AUD-WD-001 — Warden Movement Signature Palette
**Purpose:** Give the Warden an original movement sound identity while avoiding misleading distance or timing information.

**Layers:** Restrained cloth/gear movement; surface-dependent foot contact; occasional low-level character-specific texture. Distinct ability wind-up/release/recovery cues remain separate and higher priority.

**Rules:** No exaggerated bass pulse, false directional cue, or proximity ping. Sound follows actual movement and contact material. Loudness remains consistent with survivor movement at equivalent context unless the approved gameplay design explicitly defines otherwise. Mono-safe and phone-speaker friendly.

**Acceptance checks:** Does not mask critical cues; no false timing/distance promise; bounded emitter count; mono fold-down; controlled variation.

## AUD-UI-001 — UI Interaction Sound Micro-Family
**Purpose:** Provide quiet, consistent auditory feedback for navigation and confirmed interface actions.

**Cue briefs:** Focus/move; select/confirm; unavailable; back/cancel. Use short, soft, loudness-matched sounds with clear timbral separation.

**Rules:** UI sounds are optional feedback and must respect mute/accessibility settings. Never use the same sound for a critical in-world warning. No sharp transient or repeated loud click. UI state remains fully understandable with audio disabled.

**Acceptance checks:** Comfortable at low and high volume; no clipping; distinct but unobtrusive; mute parity; no confusion with gameplay cues.

## Shared production gates
1. Confirm briefs against the approved Art Direction Bible, actual map layout, and owner decisions before implementation.
2. Do not invent functional destinations, warning semantics, objective states, or movement values.
3. Preserve actor, route, threat, objective, and hazard readability in grayscale, low brightness, mobile layouts, and reduced-effects modes.
4. Critical information must remain available without color, stereo, or audio.
5. All audio follows actual authoritative events and may not imply false distance, timing, success, or danger.
6. Decorative assets remain non-interactive unless separately approved and registered.
7. Use original or rights-cleared content and documented performance budgets.
8. No asset is marked built, tested, imported, approved, monetized, or live without evidence and required owner approval.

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
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
