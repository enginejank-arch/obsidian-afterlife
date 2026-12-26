---
title: "AFTERLIFE Asset Generation Batch 015"
date: 2026-12-26
type: asset-specification-batch
project: AFTERLIFE
status: design-only
batch: 015
---

# AFTERLIFE Asset Generation Batch 015

Ten additional asset briefs focused on high-value readability and production reuse: shelter entrance identity, traversable obstruction clarity, modular damage dressing, environmental material aging, landmark recognition at thumbnail scale, character accessory restraint, interaction-state sound variants, UI progress communication, and presentation capture consistency.

## Scope and guardrails

- Written specifications only. This batch creates no meshes, textures, recordings, animations, VFX, implementation, imports, tests, or deployment.
- No brief authorizes a gameplay mechanic, new map route, objective, scoring rule, monetization decision, or release.
- Any state-driven presentation must reflect an already-approved authoritative state.
- Critical information must not rely on color, stereo, hearing, or high volume alone.
- Cosmetics must not change collision, actor concealment, role recognition, telegraph readability, objective information, or competitive advantage.
- Performance budgets and exact dimensions remain open until the owner supplies target devices, camera parameters, and approved map measurements.

## Related vault documents

- [[2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 008]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 010]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 012]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 013]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 014]]

---

## 1. ENV-SHEL-002 — Shelter Entrance Recognition and Approach Dressing

**Category:** Environment / landmark  
**Priority:** P1  
**Target maps:** All maps with approved shelter locations

### Intent
Create a repeatable visual identity for shelter approaches so entrances remain recognizable from the route without confusing decorative architecture with a usable entrance.

### Deliverable specification
- Define an entrance silhouette family using framing, threshold depth, and a restrained practical-light language.
- Provide near, mid, and far presentation variants while preserving the same recognizable outline.
- Specify approach-side and interior-side dressing as separate groups.
- Keep foliage, debris, and props outside the approved entrance clearance envelope.
- Provide a no-emissive fallback that retains recognition through shape and value contrast.

### Acceptance checks
- Entrance identity is recognizable in grayscale and at mobile camera scale.
- Decorative doorways elsewhere cannot be mistaken for shelter entrances.
- The approach remains visually clear during disaster atmosphere effects.
- No dressing changes traversal dimensions or blocks the approved route.

### Dependencies / risks
Requires approved shelter locations, entrance dimensions, and route blockout. This brief does not create new shelter functionality.

---

## 2. ENV-CLEAR-001 — Traversal Clearance and Non-Blocking Prop Language

**Category:** Environment / prop design  
**Priority:** P1  
**Target maps:** All

### Intent
Establish a visual grammar that distinguishes background dressing from props near traversable space, reducing ambiguity without changing collision or navigation rules.

### Deliverable specification
- Define prop placement classes: background-only, route-edge, approved interactable, and approved obstruction.
- Specify silhouette and grounding treatments for each class.
- Establish an art-review clearance overlay to compare prop bounds with owner-approved traversal envelopes.
- Provide simplified mobile variants that preserve the same clearance cues.
- Document prohibited placements around doors, narrow passages, objective stations, and camera-critical sightlines.

### Acceptance checks
- Background dressing does not visually imply a traversable gap where none exists.
- Route-edge props do not resemble approved interactables.
- Visual bounds and actual collision are reviewed together by implementation owners.
- No prop is described as blocking or traversable without authoritative collision data.

### Dependencies / risks
Requires map collision and traversal-envelope data. Art specifications alone cannot certify collision behavior.

---

## 3. ENV-DMG-001 — Modular Environmental Damage Dressing States

**Category:** Environment / disaster aftermath  
**Priority:** P1  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Specify reusable damage-dressing modules that support environmental storytelling and disaster aftermath while avoiding false gameplay signals.

### Deliverable specification
- Define damage families for cracked surfaces, displaced trim, bent non-critical fixtures, scattered fragments, and water staining.
- Separate static storytelling damage from any damage that might communicate a gameplay hazard.
- Create clean, lightly weathered, and heavily weathered art variants only where approved map chronology supports them.
- Keep damage away from objective indicators, route edges, and critical interactable silhouettes.
- Provide low-detail variants for distant dressing and mobile performance review.

### Acceptance checks
- Static damage cannot be mistaken for a live hazard or interactable state.
- All variants preserve route and objective readability.
- No damage module implies a structural collapse or map-state change that is not implemented.
- Repeated modules avoid obvious tiling and implausible mirrored patterns.

### Dependencies / risks
Requires owner-approved map story chronology and a list of surfaces that may carry damage dressing.

---

## 4. ENV-WEATH-001 — Material Weathering Gradient and Story Layer Set

**Category:** Environment / materials  
**Priority:** P2  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Create consistent weathering layers that connect props and architecture to their environment without turning material detail into visual clutter.

### Deliverable specification
- Define restrained material overlays for moisture, dust, mineral deposits, oxidation, faded paint, and organic residue.
- Specify where each layer is plausible by biome and exposure category.
- Separate base material identity from optional weathering overlays for reuse.
- Provide low-frequency and low-cost variants for mobile.
- Keep weathering contrast below the threshold needed to preserve role, route, and objective silhouettes.

### Acceptance checks
- Weathering reads at close range but does not create noisy patterns at gameplay distance.
- Biome identity remains understandable without hue.
- Overlays do not conceal labels, interaction marks, or critical geometry.
- Material variants remain consistent under approved lighting presets.

### Dependencies / risks
Requires the approved shared material palette and map exposure references. Numeric shader values await renderer and device targets.

---

## 5. ENV-THUMB-001 — Landmark Thumbnail Recognition Test Sheet

**Category:** Environment / visual validation aid  
**Priority:** P1  
**Target maps:** All

### Intent
Specify a reusable review sheet for testing whether key landmarks remain recognizable in loading previews, map cards, and reduced-size captures.

### Deliverable specification
- Define a standard set of thumbnail crops and scale tiers for each approved landmark.
- Include silhouette-only, grayscale, low-contrast, and mobile-size review variants.
- Record the minimum distinguishing shape features for each landmark.
- Include neighboring landmark comparisons to identify confusingly similar profiles.
- Keep this as a review artifact specification, not a replacement for in-world navigation testing.

### Acceptance checks
- Each approved landmark has a documented unique silhouette cue.
- Adjacent landmark families remain distinguishable at the smallest review size.
- Recognition does not depend on a unique color treatment or text label.
- The sheet records failures and required revisions without claiming player-recognition results.

### Dependencies / risks
Requires final landmark roster and approved preview camera framing.

---

## 6. CHAR-ACC-001 — Character Accessory Attachment and Silhouette Safety Kit

**Category:** Character / cosmetic  
**Priority:** P1  
**Target roles:** Survivor, Warden

### Intent
Define cosmetic attachment rules that preserve character silhouette, animation clearance, and role recognition.

### Deliverable specification
- Specify safe attachment zones and prohibited silhouette-critical zones for optional accessories.
- Define maximum visual extension as a proportion of the approved base silhouette, with exact values deferred to rig review.
- Require accessory pose checks across idle, locomotion, turn, and approved action animations.
- Provide visibility-safe fallback behavior where accessories intersect or obscure another character.
- Keep accessories free of lights, sounds, particles, or motion that could resemble gameplay telegraphs.

### Acceptance checks
- Role recognition remains unchanged with any approved cosmetic combination.
- Accessories do not obscure hands, face direction, or critical animation poses.
- No accessory changes collision, hitboxes, camera framing, or movement.
- Mobile and reduced-effects presentation preserves the same competitive information.

### Dependencies / risks
Requires approved base rigs, role silhouettes, and animation inventory. No cosmetic catalog or monetization is implied.

---

## 7. AUD-INT-002 — Interaction State Audio Variation and Confirmation Family

**Category:** Audio / interaction  
**Priority:** P1  
**Target maps:** All

### Intent
Extend the existing interaction cue family with controlled variations for focus, start, progress feedback where applicable, completion, and unavailable states.

### Deliverable specification
- Define a consistent timbral family with distinct short signatures for only the interaction states supported by the approved system.
- Keep focus feedback quiet and non-intrusive; reserve stronger confirmation for actual state changes.
- Specify cancellation and interruption behavior so incomplete interactions never play completion audio.
- Provide caption metadata and a visual equivalent for critical interaction transitions.
- Keep interaction sounds separate from objective completion and Warden telegraph identities.

### Acceptance checks
- Focus, activation, completion, and unavailable states are distinguishable without excessive loudness.
- Interrupted interactions do not emit a false success cue.
- Mono and low-volume playback preserve cue identity.
- Muted audio does not remove critical interaction information.

### Dependencies / risks
Requires authoritative interaction-state inventory and event ownership. Do not assume every listed state exists in the current game.

---

## 8. UI-PROG-001 — Progress and Hold-State Visual Feedback Family

**Category:** UI / interaction  
**Priority:** P1  
**Target surfaces:** Existing progress-based interactions only

### Intent
Specify a consistent visual language for communicating progress and hold states where the approved game already uses them.

### Deliverable specification
- Define idle, active, progressing, paused/interrupted, completed, and unavailable visual treatments as applicable to the real state model.
- Use shape, fill direction, text, and icon changes rather than color alone.
- Keep progress feedback anchored near the relevant interaction target without obscuring it.
- Define compact touch and controller-friendly variants.
- Specify reduced-motion and high-contrast alternatives.

### Acceptance checks
- Progress cannot be mistaken for completion.
- Interrupted or unavailable states have distinct non-color treatments.
- The target remains visible throughout the interaction.
- Visual progress is driven by authoritative state and does not invent timing or completion estimates.

### Dependencies / risks
Requires confirmation of which interactions expose progress and what the actual state model reports.

---

## 9. VFX-FOG-001 — Gameplay-Safe Fog and Haze Composition Presets

**Category:** VFX / atmosphere  
**Priority:** P2  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Define atmospheric fog and haze presets that support map mood while preserving long-range landmark, actor, and route recognition.

### Deliverable specification
- Specify qualitative presets for open exterior, dense forest edge, low-lying water area, and enclosed transition spaces where present.
- Define exclusion or attenuation rules around critical actors, objectives, shelter entrances, and telegraph zones.
- Provide reduced-effects and low-density alternatives.
- Keep color grading subordinate to value contrast and silhouette separation.
- Document camera-distance review points rather than assigning unsupported visibility distances.

### Acceptance checks
- Fog does not conceal critical actors or objective states.
- Reduced-effects mode preserves the same gameplay information.
- No preset produces sudden visibility changes that resemble a gameplay event.
- Mobile review confirms acceptable density and frame-time behavior before production values are approved.

### Dependencies / risks
Requires approved camera distances, map sightline tests, and rendering budget. This brief does not set gameplay visibility or stealth rules.

---

## 10. UI-CAPTURE-001 — Consistent Asset Review and Preview Capture Frame

**Category:** UI / production review  
**Priority:** P2  
**Target surfaces:** Internal asset review and vault documentation

### Intent
Standardize how proposed assets are previewed and compared so owner review is based on consistent framing rather than arbitrary screenshots.

### Deliverable specification
- Define a capture template for isolated asset, in-context placement, grayscale readability, mobile-scale crop, and reduced-effects comparison.
- Record asset ID, version, intended use, map context, camera distance, and known dependencies alongside each preview.
- Specify neutral lighting and background conditions for material and silhouette comparison.
- Keep review captures separate from claims of in-game validation or final production quality.
- Include a missing-preview state so written specifications remain usable before any asset is built.

### Acceptance checks
- Comparable assets use consistent framing and metadata.
- Previews are clearly labeled concept, blockout, implementation, or validated capture according to their actual status.
- No placeholder image is presented as a finished asset.
- Missing evidence is recorded explicitly rather than inferred.

### Dependencies / risks
Requires an owner-approved capture workflow and access to the eventual production environment. No screenshots or media are generated by this brief.

---

## Batch 015 production register

| ID | Asset family | Priority | Status |
|---|---|---:|---|
| ENV-SHEL-002 | Shelter entrance recognition | P1 | Specified |
| ENV-CLEAR-001 | Traversal clearance prop language | P1 | Specified |
| ENV-DMG-001 | Modular environmental damage dressing | P1 | Specified |
| ENV-WEATH-001 | Material weathering layer set | P2 | Specified |
| ENV-THUMB-001 | Landmark thumbnail recognition sheet | P1 | Specified |
| CHAR-ACC-001 | Cosmetic attachment and silhouette safety | P1 | Specified |
| AUD-INT-002 | Interaction state audio family | P1 | Specified |
| UI-PROG-001 | Progress and hold-state feedback | P1 | Specified |
| VFX-FOG-001 | Gameplay-safe fog and haze presets | P2 | Specified |
| UI-CAPTURE-001 | Asset review and preview capture frame | P2 | Specified |

## Delivery truth

- Written specifications in this file: **10**
- Finished production assets: **0**
- Imported assets: **0**
- Tested or validated assets: **0**
- Approved for implementation by this document: **0**
- Monetized or published assets: **0**

**Next gate:** owner review of asset priorities, dependencies, and approved state inventories. Production values remain open until map, rig, camera, rendering, and device constraints are supplied or approved.
