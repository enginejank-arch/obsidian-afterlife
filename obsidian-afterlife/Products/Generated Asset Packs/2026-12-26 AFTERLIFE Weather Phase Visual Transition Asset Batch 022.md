# AFTERLIFE — Weather Phase Visual Transition Asset Batch 022

**Date:** 26 December 2026  
**Batch:** 022  
**Status:** Vault-only written visual asset specifications; proposed and pending owner/art-direction review.  
**Selection basis:** V05 disaster-phase visual grammar, V16 restrained weather transitions, V23 controlled particle budgets and V24 accessibility contrast variants in [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]. Complements the existing floodwater surface and shoreline model family without duplicating its geometry.  
**Execution boundary:** Written specifications only. No images, textures, meshes, particle systems, Roblox instances, scripts, runtime behavior, imports, tests, publishing or deployment.

## 1. Purpose

Define a restrained, reusable visual asset family for weather-phase presentation across Forgotten Valley and Hollow Forest. The kit should make environmental atmosphere feel authored and coherent while preserving clear actors, routes, objectives, threat tells and map boundaries.

This is a presentation kit, not a weather simulation or disaster system. It does not define weather timing, probabilities, gameplay effects, visibility penalties, movement changes, damage, water level, audio behavior or authoritative phase transitions.

## 2. Non-negotiable design rules

- Weather visuals may reinforce an authoritative phase but must never determine or independently announce gameplay state.
- Keep critical actor silhouettes, Warden telegraphs, route openings, objective markers, exits and interaction prompts readable in every supported phase.
- Never use color alone to distinguish weather phases.
- Avoid dense fog, heavy rain streaks, bright lightning flashes, opaque overlays or particles that obscure player silhouettes or conceal approach lanes.
- Reduced-effects and low-graphics settings must retain equivalent gameplay information and a calm visual baseline.
- Atmospheric assets must be bounded, localizable, low-overdraw and removable independently.
- No continuous full-screen post-processing is required by this specification.
- Do not imply that rain, wind, fog or water has a gameplay effect unless a separate approved gameplay contract defines it.
- Reuse existing surface materials and water/shoreline models where relevant; do not create duplicate puddle, floodwater or sediment geometry families.
- Exact particle counts, emission rates, screen coverage, LOD thresholds, lighting values and device budgets remain TBD pending technical-art approval.

## 3. Asset register

| Proposed ID | Asset family | Map scope | Presentation role |
|---|---|---|---|
| WX-022-A | Layered storm-cloud silhouette plates | Forgotten Valley | Distant sky composition |
| WX-022-B | Rain streak and near-camera rain cards | Shared | Restrained precipitation layer |
| WX-022-C | Localized roof-edge drip and runoff accents | Shared | Close-range weather punctuation |
| WX-022-D | Ground-sheen and dampness material variants | Shared | Broad surface response |
| WX-022-E | Low-density mist bank silhouettes | Hollow Forest / Valley edges | Distant depth separation |
| WX-022-F | Wind-driven leaf and debris accents | Shared | Sparse environmental motion |
| WX-022-G | Lightning illumination presentation accents | Forgotten Valley | Optional brief storm punctuation |
| WX-022-H | Weather-phase contrast and fallback overlays | Shared | Accessibility and low-effects parity |

## 4. WX-022-A — Layered storm-cloud silhouette plates

**Purpose:** Give Forgotten Valley a recognizable storm ceiling without relying on heavy screen effects.

**Components**
- Broad distant cloud-mass silhouettes.
- Secondary low-contrast cloud layers.
- Sparse horizon break variants for map skyline readability.
- Static, non-animated composition alternatives.

**Art direction**
- Use broad value groupings and soft-edged forms rather than high-frequency cloud noise.
- Preserve the approved skyline landmarks and their negative space.
- Cloud forms should remain subordinate to playable-space composition.
- Keep horizon contrast sufficient to separate Warden, survivor and landmark silhouettes.

**Rules**
- No cloud layer may hide a threat silhouette or map boundary.
- Do not encode disaster intensity through color alone.
- No procedural cloud movement, weather timing or storm-state logic is included.

**Acceptance**
- Skyline landmarks remain identifiable in grayscale and at mobile scale.
- Cloud layers remain visually calm at low brightness.
- Distant layers simplify cleanly at reduced graphics settings.

## 5. WX-022-B — Rain streak and near-camera rain cards

**Purpose:** Supply restrained precipitation cues without turning rain into a visibility penalty.

**Components**
- Sparse distant rain streak field.
- Optional near-camera streak subset with bounded screen coverage.
- Short static rain-density presentation variants for owner review.
- A reduced-effects alternative with no near-camera layer.

**Art direction**
- Favor thin, low-contrast streaks with consistent directional language.
- Keep near-camera elements rare and brief.
- Do not use large translucent sheets or dense particle walls.
- Keep actor silhouettes and UI legible through the precipitation layer.

**Rules**
- Rain density does not determine player visibility, hearing, movement or detection.
- No camera droplets, lens distortion, screen blur or persistent full-screen overlay are required.
- Reduced-effects mode must not remove any gameplay information.

**Acceptance**
- Critical actors and prompts remain readable through the heaviest approved visual variant.
- Precipitation does not create false motion at the edge of the screen.
- Particle/overdraw cost is measured before production approval.

## 6. WX-022-C — Localized roof-edge drip and runoff accents

**Purpose:** Add close-range environmental evidence of rainfall around existing architecture.

**Components**
- Static drip-edge geometry accents.
- Optional short-lived localized drip presentation point.
- Simple gutter/downpipe outlet dressing.
- Surface contact accents authored separately from building collision.

**Art direction**
- Use only at existing roof edges, awnings, pipes and drainage features.
- Keep droplets small and low contrast.
- Reuse the existing building and frontage geometry; do not add new architectural structures.

**Rules**
- No continuous high-count particle emitters.
- No simulated water flow, fluid physics, slippery surfaces or gameplay hazard.
- Do not place effects over entrances, objective interactions or player camera focal zones.

**Acceptance**
- Accents read as environmental detail rather than interactable or hazard cues.
- Effects can be removed without leaving visual gaps in the architecture.
- Low-graphics mode retains the underlying geometry and route readability.

## 7. WX-022-D — Ground-sheen and dampness material variants

**Purpose:** Provide a consistent wet-weather surface appearance across existing materials.

**Components**
- Broad dampness material treatment for concrete, stone, timber and metal.
- Restrained roughness/value variants.
- Optional shallow puddle appearance only where the approved ground surface already supports it.
- Non-stateful edge darkening and water-mark overlays.

**Rules**
- Do not duplicate the floodwater surface, shoreline, sediment or puddle geometry already specified in Batch 020.
- Do not imply slippery physics, depth, current, hazard, safe passage or a change in collision.
- Avoid mirror-like reflections that reveal or conceal players differently.
- No dynamic reflection requirement is introduced.

**Acceptance**
- Material changes preserve surface identity and character contrast.
- Wetness is readable in grayscale through value/roughness treatment, not hue alone.
- No false water boundary or hazard edge appears.

## 8. WX-022-E — Low-density mist bank silhouettes

**Purpose:** Add distant atmospheric depth to Hollow Forest and selected Valley edges without obscuring playable space.

**Components**
- Distant low-opacity mist mass.
- Separate mid-distance mist silhouette option for owner review.
- Static fallback composition with no mist.
- Optional broad ground-hugging form restricted to background dressing.

**Rules**
- No mist volume may intersect critical route openings, objective approaches, exits or expected threat approach lanes.
- No density or opacity may reduce the readable distance of a player or Warden below the approved baseline.
- No localized mist may conceal a character, pickup, objective, hazard or map boundary.
- Do not use mist as a substitute for map geometry or a boundary wall.

**Acceptance**
- Actors remain distinguishable at all intended gameplay distances.
- The mist-free fallback preserves the same route and threat information.
- Fog does not create a false sense of concealment or safety.

## 9. WX-022-F — Wind-driven leaf and debris accents

**Purpose:** Add sparse environmental motion that reinforces exposure and weather direction.

**Components**
- Small leaf silhouette set.
- Broad paper/debris silhouette set for approved urban locations.
- Optional short motion path templates for later animation authoring.
- Static no-motion fallback.

**Rules**
- Motion is decorative only and must not imply a sound, tracking, noise or detection mechanic.
- Do not reuse shapes that resemble resource pickups, evidence, objective markers or Warden traces.
- Keep motion outside actor silhouettes and interaction surfaces.
- No continuous high-density particle field or uncontrolled physics simulation.

**Acceptance**
- Individual particles are not mistaken for gameplay objects.
- Motion remains subtle and does not distract from threat telegraphs.
- Reduced-motion mode uses static dressing or removes the accents entirely without loss of information.

## 10. WX-022-G — Lightning illumination presentation accents

**Purpose:** Explore a restrained storm-light punctuation that may reinforce an already-authoritative weather presentation.

**Components**
- Static lighting reference variants for review.
- Optional brief broad illumination cue specification.
- Neutral baseline lighting reference.
- No lightning bolt mesh or strike effect is required by this batch.

**Rules**
- Lightning must not function as a threat reveal, player reveal, objective reveal or timed warning.
- No rapid strobe, repeated high-contrast flash or full-screen whiteout.
- Any future illumination event must be optional, brief, rate-limited and disabled or softened under accessibility settings.
- It must not imply a strike location, damage event or gameplay phase transition unless a separate approved system owns that event.

**Acceptance**
- Character and objective readability is maintained before, during and after the cue.
- No flash creates discomfort or masks a critical visual event.
- Static and reduced-flash alternatives communicate the same non-gameplay atmosphere.

## 11. WX-022-H — Weather-phase contrast and fallback overlays

**Purpose:** Document visual parity variants for reduced effects, high contrast and low graphics settings.

**Components**
- Neutral baseline presentation reference.
- Reduced-particle presentation reference.
- Reduced-motion presentation reference.
- High-contrast actor/route preservation reference.
- Grayscale review reference.

**Rules**
- These are art-direction references, not gameplay HUD overlays or post-processing scripts.
- Never reveal hidden entities, expand outlines beyond approved rules or expose information unavailable in standard play.
- Do not reduce weather effects in a way that removes an authoritative warning cue; warnings must have separate, accessible presentation.
- Preserve the same actor, route, objective and threat information in every mode.

**Acceptance**
- Weather is optional atmosphere, never the only carrier of important information.
- Each fallback preserves equivalent gameplay readability.
- Accessibility review is completed before any effect is approved for production.

## 12. Phase presentation matrix

| Presentation context | Atmospheric intent | Visual limits | Gameplay authority |
|---|---|---|---|
| Clear / baseline | Establish map palette and silhouettes | No added obstruction | None |
| Approaching storm | Subtle cloud/value shift and sparse distant rain | Keep skyline and actors clear | Existing approved phase system, if any |
| Active rain | Localized precipitation and damp materials | No visibility penalty or dense overlays | Existing approved phase system, if any |
| Receding weather | Gradual return to baseline composition | No sudden exposure of hidden information | Existing approved phase system, if any |
| Forest mist ambience | Distant depth separation only | No playable-space concealment | None |
| Lightning accent | Brief atmospheric punctuation | No strobe, whiteout or threat reveal | Optional presentation event only |

This matrix is a visual direction proposal, not a definition of weather states, timing, triggers or gameplay transitions.

## 13. Shared technical-art handoff

Before production authoring, confirm:
1. Approved weather-phase vocabulary and whether each map actually uses each phase.
2. Baseline player/Warden visibility and objective readability requirements.
3. Particle, transparency, overdraw and lighting budgets on target mobile devices.
4. Accessibility behavior for reduced motion, reduced effects, high contrast and low brightness.
5. Existing water, shoreline, building and surface material ownership to avoid duplicate assets.
6. Any authoritative event source that may request an optional presentation change.
7. Original-work provenance and asset ownership.

No numeric budget or gameplay effect is inferred by this document.

## 14. Lifecycle status

| Stage | Status |
|---|---|
| Selection from existing curation | Complete |
| Written asset specification | Complete |
| Images / textures / meshes generated | Not created |
| Particle or lighting systems authored | Not created |
| Roblox import / asset IDs | None |
| Runtime or source integration | None |
| Mobile/accessibility tests | Not performed |
| Owner/art-direction approval | Pending |

## Related vault sources

- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Floodwater Surface and Shoreline Transition Model Batch 020]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Civic and Commercial Frontage Model Batch 021]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Surface Decal Atlas, Aging Variants and Character Material Readability Batch 011]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Architecture/Design Reconciliation and Owner Decisions]]
