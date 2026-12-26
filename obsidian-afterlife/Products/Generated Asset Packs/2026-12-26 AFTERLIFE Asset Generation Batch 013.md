---
title: "AFTERLIFE Asset Generation Batch 013"
date: 2026-12-26
type: asset-specification-batch
project: AFTERLIFE
status: design-only
batch: 013
---

# AFTERLIFE Asset Generation Batch 013

A focused additive batch of ten production-ready asset briefs. These extend the existing visual/audio candidate work into more specific implementation-facing specifications without treating any concept as approved or built.

## Scope and authority

- **Deliverable:** written asset specifications only.
- **Not delivered:** meshes, textures, audio recordings, animations, VFX, UI implementation, imports, tests, or deployment.
- **Approval:** implementation, monetization, and release remain owner-controlled decisions.
- **Gameplay integrity:** critical information must never rely on color, stereo position, hearing, or high volume alone. Cosmetic assets must not alter collision, conceal actors, change role recognition, weaken telegraphs, or grant competitive advantage.
- **Accessibility:** provide mobile-safe composition, readable reduced-effects alternatives, captions or text equivalents for critical audio information, and non-color state distinctions.

## Batch rationale

This batch targets gaps adjacent to, but not duplicating, the previous packs: vegetation silhouette grammar, distance-tiered audio cue authoring, debris readability under reduced effects, controller focus behavior, safe-area resilience, character-specific surface foley, map-zone audio transitions, LOD budgeting, and post-match staging. It is a design expansion, not evidence of retention or popularity gains.

Related source documents:
- [[2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 009]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 010]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 011]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 012]]

---

## 1. ENV-VEG-001 — Biome Vegetation Silhouette Grammar

**Category:** Environment / foliage  
**Priority:** P1  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Create a coherent family of background and boundary vegetation silhouettes that strengthens map identity while preserving sightlines, route readability, and actor recognition.

### Deliverable specification
- Define distinct silhouette families for canopy, mid-height clusters, ground cover, deadfall, and isolated landmark plants.
- Establish three density tiers: open route edge, transitional cover, and distant backdrop.
- Give each biome a recognizable leaf mass, branch rhythm, and vertical profile without relying on hue alone.
- Keep critical traversal edges, objective stations, shelter entrances, and actor silhouettes visually unobstructed.
- Provide low-cost silhouette variants for repeated placement and controlled variation to avoid obvious tiling.

### Acceptance checks
- A grayscale thumbnail pass still distinguishes the two biome families.
- Foliage does not merge visually with Survivor or Warden silhouettes at expected gameplay camera distances.
- Mobile composition retains clear route openings.
- Background-only variants cannot be mistaken for interactable objects.

### Dependencies / risks
Requires approved map blockout and camera-distance references before final dimensions or placement rules are fixed.

---

## 2. AUD-PROX-001 — Warden Proximity Cue Authoring Set

**Category:** Audio / gameplay cues  
**Priority:** P1  
**Target maps:** All

### Intent
Specify a restrained, learnable audio language for communicating changing Warden proximity without promising exact distance measurement or replacing visual awareness.

### Deliverable specification
- Author a small set of intensity variants with consistent timbral identity and controlled loudness.
- Define transition rules for approaching, nearby, receding, and unavailable/occluded states only if those states are supported by the eventual gameplay system.
- Prevent rapid oscillation between variants through authored transition envelopes and a proposed hysteresis requirement for implementation review.
- Provide caption labels and a non-audio gameplay equivalent for any proximity information deemed critical.
- Reserve clear spectral and temporal space for attack wind-up, release, and recovery cues.

### Acceptance checks
- Variants remain distinguishable at matched perceived loudness.
- Mono playback preserves the cue identity.
- The set remains legible under ambience and music ducking.
- No authored cue implies a calibrated number of studs or a guaranteed line-of-sight state.

### Dependencies / risks
Requires gameplay owner confirmation of what proximity states actually exist. Do not implement inferred distance bands from this brief alone.

---

## 3. VFX-DEB-001 — Disaster Debris Readability and Reduced-Effects Set

**Category:** VFX / disaster response  
**Priority:** P1  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Define debris, dust, and particulate treatments that communicate environmental change while keeping player silhouettes, hazards, objectives, and exits readable.

### Deliverable specification
- Separate foreground accent particles from large-scale environmental aftermath.
- Specify short-lived impact dust, low-density settling particles, and static aftermath dressing as distinct families.
- Establish maximum screen-coverage guidance and exclusion zones around critical gameplay information.
- Provide reduced-effects equivalents using static decals, simplified geometry, or brief low-density accents.
- Avoid flashing, high-frequency strobing, and persistent opaque clouds.

### Acceptance checks
- Critical actors and interaction targets remain readable during and after effects.
- Reduced-effects mode retains the same gameplay information.
- Effects do not obscure telegraphs or create false hazard silhouettes.
- Performance review includes a crowded mobile scene.

### Dependencies / risks
Final density and timing depend on approved disaster timing and device performance budgets.

---

## 4. UI-FOCUS-001 — Controller and Keyboard Focus Navigation Skin

**Category:** UI / interaction  
**Priority:** P1  
**Target surfaces:** Menus, lobby, settings, match results

### Intent
Create a consistent visible focus language for controller and keyboard navigation, complementary to touch interaction rather than a separate visual design system.

### Deliverable specification
- Define default, focused, pressed, disabled, selected, and unavailable appearances.
- Use shape, outline, spacing, and icon treatment in addition to color.
- Specify predictable focus order for common menu patterns and modal dialogs.
- Define focus restoration when a modal closes or a screen changes.
- Keep focus decoration outside text glyphs and essential icon details.

### Acceptance checks
- Every actionable control has a visible focus state.
- Focus is distinguishable from selected and pressed states.
- Focus order can be traversed without a pointer.
- Small-screen layouts do not clip focus outlines at safe-area boundaries.

### Dependencies / risks
Requires the final navigation tree and input abstraction. This brief defines visual behavior, not the navigation implementation.

---

## 5. UI-SAFE-001 — Device Safe-Area and Responsive Anchor Rules

**Category:** UI / layout  
**Priority:** P1  
**Target surfaces:** HUD, prompts, menus, results

### Intent
Specify a reusable layout rule set that protects essential information from notches, rounded corners, system overlays, and varying aspect ratios.

### Deliverable specification
- Define safe-area-aware anchor zones for persistent HUD, transient alerts, prompts, and modal content.
- Establish compact, standard, and wide-screen layout behaviors.
- Prioritize gameplay-critical information when vertical space is constrained.
- Specify collision avoidance between prompts, captions, objective indicators, and touch controls.
- Include a narrow-screen fallback hierarchy and maximum text wrapping rules.

### Acceptance checks
- No critical text or control is placed outside the usable safe area.
- Essential controls remain reachable on narrow devices.
- Transient alerts do not cover the primary interaction target.
- Layout remains understandable in both portrait-adjacent aspect extremes and standard landscape play, subject to the game's supported orientations.

### Dependencies / risks
Requires device support targets and final HUD inventory before pixel values are locked.

---

## 6. AUD-FOOT-002 — Role-Readable Footstep Foley Variants

**Category:** Audio / character foley  
**Priority:** P2  
**Target roles:** Survivor, Warden

### Intent
Extend the surface-footstep palette with restrained role-specific performance variations while preserving fair loudness and surface recognition.

### Deliverable specification
- Create role variants for the same approved surface families, using rhythm, transient character, and material response rather than exaggerated volume.
- Keep the surface identity recognizable across roles.
- Specify consistent loop boundaries and transition handling for walk, run, stop, and direction change states if those movement states are supported.
- Avoid using role footsteps as a hidden competitive locator unless explicitly approved as gameplay information.
- Provide caption metadata only where the sound communicates a critical event.

### Acceptance checks
- Matched playback levels do not create a misleading loudness advantage.
- Surface identity remains recognizable in mono.
- Repeated steps do not produce obvious identical-sample patterns.
- Role variants do not mask Warden telegraphs or objective cues.

### Dependencies / risks
Requires the existing movement-state inventory and approved surface taxonomy.

---

## 7. AUD-ZONE-001 — Interior / Exterior Acoustic Boundary Transitions

**Category:** Audio / map ambience  
**Priority:** P2  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Define subtle acoustic transitions between exposed outdoor spaces, covered routes, research interiors, and shelters.

### Deliverable specification
- Specify transition profiles for open air, dense canopy, enclosed rooms, covered thresholds, and shelter interiors where present in approved map layouts.
- Use gradual ambience and reverberation changes rather than abrupt scene cuts.
- Keep critical gameplay cues on a stable priority path across every zone.
- Define fallback behavior for rapid boundary crossings and overlapping zone triggers.
- Provide a quiet/low-intensity mix variant without removing critical information.

### Acceptance checks
- Boundary crossings do not cause audible clicks, abrupt loudness jumps, or cue dropouts.
- Critical cues remain intelligible in every zone profile.
- Mono and headphone checks preserve the intended transition.
- The transition does not imply a gameplay-safe state unless the game rules actually support it.

### Dependencies / risks
Requires final room volumes and zone ownership. Do not infer safe/unsafe gameplay rules from acoustic treatment.

---

## 8. ENV-LOD-001 — Landmark and Set-Dressing LOD Budget Guide

**Category:** Environment / optimization specification  
**Priority:** P1  
**Target maps:** All

### Intent
Define a consistent art-side level-of-detail policy so distinctive landmarks remain recognizable while secondary dressing scales down predictably.

### Deliverable specification
- Classify assets as critical landmark, route-supporting, biome identity, or decorative background.
- For each class, define silhouette-preservation requirements across near, mid, and far presentation tiers.
- Identify which details may collapse into a simpler shape, material grouping, or billboard-like representation.
- Define rules for preserving landmark negative space and avoiding silhouette mergers.
- Record texture/material complexity considerations as review fields rather than inventing device-specific budgets.

### Acceptance checks
- Critical landmark identity survives the far tier.
- Route-supporting forms do not disappear before their associated junction becomes relevant.
- Decorative details can reduce without changing route or objective information.
- Mobile performance review can map each asset class to measurable budgets later.

### Dependencies / risks
Requires target device tiers, camera FOV, streaming behavior, and map scale before numeric thresholds are assigned.

---

## 9. AUD-MIX-002 — Map Ambience and Critical-Cue Mix Profiles

**Category:** Audio / mix design  
**Priority:** P1  
**Target maps:** Forgotten Valley, Hollow Forest

### Intent
Create map-specific ambience profiles that retain distinct atmosphere without competing with critical gameplay cues.

### Deliverable specification
- Define separate ambience layers for environmental bed, localized detail, and occasional accent events.
- Specify ducking relationships for approved critical cue classes, using priority categories rather than arbitrary fixed decibel values.
- Keep ambience variation bounded so the same critical cue remains perceptually consistent across map states.
- Define silence windows and low-density variants to prevent continuous sonic clutter.
- Include mono fold-down and low-volume listening in the mix review checklist.

### Acceptance checks
- Critical cues remain perceptually prominent at low listening volume.
- Map identity survives reduced ambience density.
- No single ambience accent resembles an unapproved gameplay warning.
- Mono fold-down does not cancel or bury essential information.

### Dependencies / risks
Requires the approved critical-cue inventory and eventual mix-bus architecture before implementation values are set.

---

## 10. UI-POST-001 — Post-Match Role and Outcome Staging Kit

**Category:** UI / presentation  
**Priority:** P2  
**Target surfaces:** Match-end and results flow

### Intent
Define a compact visual staging system for presenting match outcome and role context without obscuring result information or implying unsupported performance judgments.

### Deliverable specification
- Establish a neutral results composition with clear outcome, role, and next-action hierarchy.
- Define optional background framing that can adapt to map identity without changing information order.
- Specify compact and expanded layouts for narrow and wide screens.
- Reserve a consistent area for accessibility labels and localized text expansion.
- Keep celebratory accents brief and subordinate to the result itself.

### Acceptance checks
- Outcome and role remain understandable without color.
- The primary next action is visually unambiguous.
- No unverified score, rank, award, or player-performance claim is introduced by decorative framing.
- Reduced-effects mode preserves the same hierarchy and timing-independent information.

### Dependencies / risks
Requires the final results data model and owner-approved post-match flow.

---

## Batch 013 production register

| ID | Asset family | Priority | Status |
|---|---|---:|---|
| ENV-VEG-001 | Biome vegetation silhouette grammar | P1 | Specified |
| AUD-PROX-001 | Warden proximity cue authoring set | P1 | Specified |
| VFX-DEB-001 | Disaster debris readability set | P1 | Specified |
| UI-FOCUS-001 | Controller and keyboard focus skin | P1 | Specified |
| UI-SAFE-001 | Safe-area and responsive anchors | P1 | Specified |
| AUD-FOOT-002 | Role-readable footstep variants | P2 | Specified |
| AUD-ZONE-001 | Interior/exterior acoustic transitions | P2 | Specified |
| ENV-LOD-001 | Landmark and set-dressing LOD guide | P1 | Specified |
| AUD-MIX-002 | Map ambience and critical-cue mix profiles | P1 | Specified |
| UI-POST-001 | Post-match staging kit | P2 | Specified |

## Delivery truth

- Written specifications in this file: **10**
- Finished production assets: **0**
- Imported assets: **0**
- Tested or validated assets: **0**
- Approved for implementation by this document: **0**
- Monetized or published assets: **0**

**Next gate:** owner review of priorities and dependencies, followed by explicit implementation authorization. Numeric budgets, gameplay state assumptions, and final platform constraints must be supplied or approved before production values are locked.
