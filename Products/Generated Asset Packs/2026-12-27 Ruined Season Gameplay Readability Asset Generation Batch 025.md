# Ruined Season — Gameplay Readability Asset Generation Batch 025

**Date:** 27 December 2026  
**Batch:** 025  
**Status:** Vault-authored generation briefs and production prompts; proposed, owner/art-direction approval pending.  
**Selection basis:** Gameplay-readability-first ordering in OD-055; Wave 0 of the P2 production reconciliation; V02 three-value composition, V04 Warden silhouette language, V06 objective-state shape coding, V08 map landmarks, V09 mobile-safe focal hierarchy, V18 interaction affordances and V24 accessibility variants in [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]].  
**Execution boundary:** Vault-only written assets. This batch creates no image, mesh, texture, rig, animation, VFX, audio file, Roblox instance, source implementation, import, test, Studio execution, publishing or deployment.

## 1. Why these assets were selected

The highest-value work is the communication layer that lets players read the game fairly. Existing specifications already define the gameplay authority and broad asset families; this batch turns the strongest ideas into concrete, reusable generation briefs that can be handed to an artist or image-generation workflow without inventing mechanics.

Priority order:

1. Warden role silhouette and pose-readability board.
2. Critical threat cue and HUD/caption shape atlas.
3. Objective and interaction state icon family.
4. Two-map landmark identity and three-value composition board.
5. Accessibility comparison sheet covering grayscale, low brightness, mobile scale and reduced effects.

The first two are the immediate Wave 0 focus. Map identity and objective affordances follow as Wave 1. These are proposed production priorities, not an approval to implement or publish.

## 2. Shared visual art direction

- **Genre/read:** grounded cooperative survival horror; restrained, legible, weathered and practical rather than ornate or fantastical.
- **Visual hierarchy:** player actors and threat tells first; playable routes and objectives second; landmarks third; atmosphere and surface detail last.
- **Value design:** separate foreground actors, playable midground and distant background using luminance and contour, not hue alone.
- **Material language:** weathered charcoal, damp organic surfaces, muted teal edge response, oxidized metal, worn timber, concrete and restrained warm practical light where already specified.
- **Mobile-first:** strong primary shapes, low-frequency detail, clear negative space and no dependence on tiny labels.
- **Fairness:** presentation follows approved server-owned state. No visual may imply a hit, danger zone, objective completion, escape, reveal or interaction availability before the corresponding authoritative state.
- **Accessibility:** preserve meaning in grayscale, mono-independent visuals, low brightness, reduced motion and reduced effects. No strobe, full-screen flash, forced camera shake or hue-only state.
- **Originality:** do not imitate named games, existing characters, logos, copyrighted artwork or recognizable franchise silhouettes.

## 3. Asset register

| Local proposal key | Deliverable | Priority | Current lifecycle |
|---|---|---:|---|
| GEN-025-A | Warden silhouette and pose-readability concept board | P0 | Written prompt |
| GEN-025-B | Critical cue shape and caption-pairing atlas | P0 | Written prompt |
| GEN-025-C | Objective and interaction state icon family | P0 | Written prompt |
| GEN-025-D | Forgotten Valley / Hollow Forest landmark identity board | P1 | Written prompt |
| GEN-025-E | Accessibility and mobile-readability comparison sheet | P0 | Written prompt |

These keys are local cross-references for this written batch only. They are not registered asset IDs, Roblox IDs or proof that a binary exists. Check canonical registries before promotion.

---

## 4. GEN-025-A — Warden silhouette and pose-readability concept board

**Purpose:** establish a distinctive, stable Warden read that remains recognizable against both maps and across the already-defined action phases.

### Generation prompt

> Create a professional character-visual-development contact sheet for an original grounded survival-horror game antagonist called the Warden. Show the same approved character consistently in front, side, rear and three-quarter views, followed by a separate row of clean black silhouette studies. Preserve one coherent body plan and the established design; do not add anatomy, appendages, weapons, armor systems, powers or equipment that have not been specified.
>
> The silhouette should read through a memorable head/upper-body contour, separated shoulder and arm masses, a clear torso taper and readable leg spacing. The figure should feel imposing through proportion, posture and negative space rather than exaggerated fantasy anatomy. Use restrained weathered charcoal and damp organic-looking surface treatment with muted, non-emissive edge response. Avoid neon, glossy armor, glowing eyes, spikes, oversized weapons or decorative clutter.
>
> Include neutral reference poses for idle, locomotion, anticipation/wind-up, active action, recovery and interrupted/cancelled states. These are pose categories only: do not invent attack choreography, timing, range, hitbox, movement speed or ability effects. Keep the same body proportions and apparent reach in every pose.
>
> Present the sheet on a neutral light-gray studio background with consistent camera, scale and orthographic framing. Include small grayscale thumbnail tests and dark/light environment swatches inspired by a flooded rural town and a dense forest research outpost. Make the figure identifiable at phone-thumbnail size without relying on color or glow. Clean production-art presentation, clear labels, no UI mockups, no text-heavy lore, no extra characters.

### Required board panels

- Front / side / rear / three-quarter model views.
- Primary black silhouette at near, mid and far read sizes.
- Neutral, wind-up, active, recovery and interrupted pose silhouettes.
- Grayscale and low-brightness comparison.
- Forest canopy, open sky, wet ground and facility-wall contrast tests.

### Acceptance gate

- Same recognizable outline in every view and pose.
- Limbs remain separated in critical poses.
- No pose implies a new ability or changes apparent reach.
- No always-on glow or cosmetic detail is required for recognition.
- Warden remains distinct from branches, trees, rocks and structural debris.

**Authority/dependencies:** [[Products/Generated Asset Packs/2026-12-26 Ruined Season Core Threat Readability and Warden Silhouette Asset Pack Batch 017]], approved Warden model/rig references, existing threat ability and animation contracts. Any missing model reference remains unresolved; do not fill it with invented character lore.

---

## 5. GEN-025-B — Critical cue shape and caption-pairing atlas

**Purpose:** define a coherent visual grammar for already-authorized critical events, paired with concise text equivalents.

### Generation prompt

> Create a clean UI visual-design atlas for an original cooperative survival game. The atlas contains a small family of neutral, high-contrast symbols for existing state categories only: threat anticipation, active danger, recovery, objective state, environmental hazard warning and confirmed result. Do not invent new mechanics, countdowns, distances, directions, target markers or hidden-information indicators.
>
> Design each symbol from a distinct simple geometric silhouette that remains recognizable in grayscale and at small mobile size. Use shape, contour, fill and spacing as the primary differentiators; color may be a secondary accent only. Show each symbol in light, dark and monochrome variants, on both pale and dark neutral backgrounds. Pair each symbol with a short plain-language caption treatment in a separate column. Keep labels generic where exact approved event names are not supplied; visibly mark unknown semantic keys as TBD rather than fabricating identifiers.
>
> Use restrained, practical, low-noise visual language. Avoid glowing rings, giant alert banners, screen-wide overlays, flashing, strobing, forced camera shake, decorative hazard stripes that imply unapproved danger zones, and icons that resemble purchasable cosmetics. Present a tidy grid with consistent stroke weight, clear safe margins and scalable vector-like forms. This is a static design reference sheet, not a live HUD screenshot.

### Required cue-state studies

| Existing state category | Shape requirement | Caption intent |
|---|---|---|
| Threat anticipation | Distinct onset contour; no false area/direction | State that an approved threat action is preparing, only if the event contract exposes it |
| Active danger | Stable, unmistakable active-state mark | Identify the active state without inventing range or target |
| Recovery | Clearly different from active danger | Communicate that the active phase has ended when confirmed |
| Objective state | Separate locked / active / interrupted / completed forms | Describe only the state already present in the objective contract |
| Environmental hazard | Shape distinct from threat and objective symbols | Name the approved hazard state without implying an unapproved penalty |
| Confirmed result | Calm, unmistakable confirmation | Report only a server-confirmed outcome |

### Acceptance gate

- Every symbol is distinguishable in grayscale at phone scale.
- Caption and icon refer to the same semantic event and phase.
- No symbol implies a gameplay result before authoritative confirmation.
- No cue exposes hidden coordinates, player identity or unapproved strategic information.
- Enlarged text and mobile safe areas preserve the play space.

**Authority/dependencies:** [[Products/Generated Asset Packs/2026-12-26 Ruined Season Cross-Modal Critical Cue Asset Kit Batch 018]], client HUD and accessibility contracts, authoritative event inventory and caption/localization registry. Exact event keys, labels and placement remain TBD where no canonical source exists.

---

## 6. GEN-025-C — Objective and interaction state icon family

**Purpose:** improve recognition of existing objectives and interaction affordances without creating false affordances or new objective states.

### Generation prompt

> Create a production-ready icon-family exploration sheet for an original grounded survival game. Show a consistent set of simple, bold, geometric symbols for already-defined objective and interaction states: unavailable/locked, available where authorized, in progress, interrupted, completed and disabled. Use abstract, context-neutral forms that can be mapped to approved objective categories later. Do not depict new objects, new recipes, new objectives, new pickups, new routes or new interaction mechanics.
>
> The family should feel like practical field equipment markings and emergency-infrastructure signage that has been simplified for a modern mobile game interface. Use strong silhouettes, consistent optical weight, restrained corner radii and clear negative space. Include filled, outline and high-contrast monochrome versions. Test each icon at large, medium and small mobile sizes. Include a separate disabled-state treatment that cannot be confused with an available interaction.
>
> Do not rely on red/green alone, do not use tiny internal detail, and do not make decorative icons resemble actual world pickups or objective markers. Present the icons on a neutral grid with a short descriptive placeholder label, clearly noting that canonical names and semantic keys must come from the existing registry.

### Required variants

- Locked / unavailable.
- Available / interactable only when the approved contract says so.
- In progress.
- Interrupted / dependency failed, only where that state exists.
- Completed / confirmed.
- Disabled / not currently actionable.

### Acceptance gate

- State is recognizable without hue.
- Available and unavailable affordances cannot be confused.
- Icon does not imply a world object, route or reward that does not exist.
- Existing objective semantics and interaction ownership remain unchanged.
- Small-size variants remain distinct and legible.

**Authority/dependencies:** existing objective graph, interaction contracts, HUD symbol registry and [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]. Do not invent canonical objective names or IDs.

---

## 7. GEN-025-D — Two-map landmark identity and composition board

**Purpose:** create a coherent visual identity for the two existing maps while keeping the playable route and actor hierarchy clear.

### Generation prompt

> Create a paired environment-art direction board for two distinct original survival-horror maps. Left panel: Forgotten Valley, a storm-damaged rural town with flooded residential edges, civic/commercial frontage, emergency infrastructure and a distant mountain evacuation skyline. Right panel: Hollow Forest, a dense forest environment with a research outpost and underground facility context, layered canopy depth and a clearly readable playable midground.
>
> Treat both as the same game's world through consistent material restraint and grounded environmental storytelling, but give each map a distinctive skyline and landmark silhouette. Use broad three-value composition: foreground playable actors and immediate geometry read first, playable routes and landmarks second, distant atmosphere third. Frame routes with existing architectural and terrain masses rather than glowing trails, arrows or invented signage. Use weathered concrete, damp timber, oxidized metal, muted vegetation and restrained cool atmospheric values. Keep any warm practical light confined to already-authorized shelter/interior contexts.
>
> Show a wide establishing view, a mid-distance landmark crop and a small grayscale thumbnail for each map. Preserve generous negative space around actors and likely interaction points. Do not invent new objectives, extraction devices, routes, buildings, hazards, map boundaries or gameplay visibility penalties. Do not use recognizable real-world landmarks or imitate another game's map.

### Required board panels

- Forgotten Valley skyline and emergency-infrastructure silhouette.
- Hollow Forest canopy / research-outpost silhouette.
- Foreground / playable midground / distant background value separation.
- Route-opening and landmark readability crops.
- Grayscale and phone-thumbnail comparison.

### Acceptance gate

- Each map is distinguishable by silhouette without title text.
- Routes and playable openings remain obvious without artificial arrows.
- Actors, objectives, exits and threat tells remain higher contrast than set dressing.
- No decorative light implies an objective, safe zone or escape route.
- The board remains consistent with existing map specifications.

**Authority/dependencies:** current Forgotten Valley and Hollow Forest map specifications, [[Products/Generated Asset Packs/2026-12-26 Ruined Season Weather Phase Visual Transition Asset Batch 022]], existing landmark model catalog and map identity research. Any unconfirmed landmark stays out of the generated concept.

---

## 8. GEN-025-E — Accessibility and mobile-readability comparison sheet

**Purpose:** make accessibility a first-pass visual production criterion rather than a late cosmetic variant.

### Generation prompt

> Create a professional visual QA comparison sheet using the exact same representative game composition in six conditions: standard presentation, grayscale, low brightness, high contrast, reduced effects and simplified/mobile graphics. Keep actors, Warden pose, objective marker, route opening and cue symbol identical in all panels. Do not reveal extra information in any accessibility variant and do not remove essential information in any reduced-effects variant.
>
> Use clear side-by-side panels with matching camera, crop, scale and scene state. Highlight only whether the same gameplay information remains legible; do not add explanatory HUD elements or new outlines that would reveal hidden entities. The comparison should be calm and technical, suitable for art-direction and accessibility review. No strobe, flash, blur, screen shake, dense particles or color-only signal is allowed.

### Acceptance gate

- The same critical actors, routes, objectives and cue states are readable in all panels.
- Reduced effects removes decoration, not information.
- High contrast does not reveal hidden players or threat positions.
- Mobile scale preserves the primary contour and icon distinction.
- The standard presentation is not granted exclusive gameplay information.

---

## 9. Production handoff checklist

Before any of these prompts are used to create or commission binary assets:

- [ ] Confirm the current approved Warden model and rig reference.
- [ ] Confirm canonical event/state keys and caption labels.
- [ ] Check the existing visual, HUD, animation and model registries for duplicate IDs.
- [ ] Confirm the current map geometry and approved landmark list.
- [ ] Confirm target device tiers and mobile readability requirements.
- [ ] Review grayscale, low-brightness, reduced-effects and reduced-motion variants.
- [ ] Record the generator/artist, source prompt version and creation date.
- [ ] Record provenance, license/rights and editable source location.
- [ ] Obtain explicit owner/art-direction approval before promotion.
- [ ] Keep concept, approved source, imported asset and runtime-integrated state separate.

## 10. Lifecycle and truth statement

**Current result:** five written generation briefs created in this vault note.

**Not created:** image files, meshes, textures, rigs, animation clips, VFX, audio recordings, Roblox asset IDs, imported assets or runtime-integrated assets.

**Approval:** pending.  
**Rights/provenance:** not applicable to generated binaries because no binary was created; future output requires a source and rights record.  
**Production readiness:** not claimed. This batch is a structured prompt/specification handoff, not a finished asset pack.

## 11. Canonical references

- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Core Threat Readability and Warden Silhouette Asset Pack Batch 017]]
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Cross-Modal Critical Cue Asset Kit Batch 018]]
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Weather Phase Visual Transition Asset Batch 022]]
- [[Products/Generated Asset Packs/2026-12-26 Ruined Season Warm Shelter and Cold Exterior Lighting Asset Batch 023]]
- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]


---

## V1 five-map landmark board supersession — 2026-12-27

GEN-025-D's original two-panel Forgotten Valley/Hollow Forest pairing remains a useful initial pair, but does not cover OD-063's five-map V1 scope. A revised concept-board brief should use five distinct panels or five separate map sheets:
1. Forgotten Valley — storm/flood infrastructure and high-ground evacuation landmarking.
2. Hollow Forest — split-tree, research outpost, deep woodland and facility-entry silhouettes.
3. Rookery Fairgrounds — midway/carnival landmark hierarchy and misdirection cue readability.
4. Ashglass Foundry — furnace stack, casting floor and industrial cover landmarks.
5. Cinderline Ridge — ridge road, quarry bypass, water tank/creek, firebreak and lookout.

Preserve the original two-panel deliverable. The five-map revision is a candidate artwork requirement governed by the approved [[Art/Ruined Season Art Direction Bible]] (OD-061), with asset provenance and per-asset acceptance review still required.
