# Ruined Season — Material Palette and Damage-State Mapping

**Project:** Ruined Season (Project 001)  
**Authority:** Ruined Season Art Direction Bible v1.0; OD-061  
**Scope:** Five-map material assignments, weathering language and project-specific visual mapping.  
**Status:** Governing project mapping; exact numeric color/PBR/texture values and per-asset assignments remain TBD.

> Reusable family definitions, surface treatment IDs, damage-state vocabulary and non-color semantics live in [[Shared Systems/Material Surface and Damage-State Standards]]. This document contains only Ruined Season-specific assignments.

## 1. Project-wide rules

- Use value hierarchy before hue; preserve grayscale and mobile-scale separation.
- Map palette is not gameplay state. No surface color alone communicates availability, objective progress, damage, danger or completion.
- Keep actor, objective, route, hazard and Threat silhouettes legible against every map material.
- Use controlled variants from the shared standards; do not create random per-part noise.
- Surface damage is visual only unless an authoritative gameplay state explicitly binds it.
- All exact color codes, roughness/metalness values, texture resolutions, shader settings, LODs and performance budgets remain TBD pending production evidence.

## 2. Five-map material assignments

### The Forgotten Valley — Tempest

**Visual intent:** flood-exposed settlement and municipal infrastructure, storm-worn timber and salvageable civic objects.

- Primary families: timber, metal, concrete.
- Supporting families: fabric, glass, paper and stone.
- Surface vocabulary: broad waterline staining, sediment bands, rain-darkened lower surfaces, restrained oxidation and worn painted warnings.
- Accent policy: stronger contrast is reserved for functional objectives and interaction affordances; static landmarks remain comparatively quiet.
- Lighting relationship: warm shelter practicals may contrast with cooler exposed storm spaces; lighting must not imply invulnerability or conceal actors.

### The Hollow Forest — Warden

**Visual intent:** damp forest depth around a compact abandoned research-industrial footprint.

- Primary families: organic/foliage, stone and metal.
- Supporting families: concrete, glass, polymer and fabric.
- Surface vocabulary: localized moss seams, damp bark, wet stone faces, corroded fasteners, faded facility coatings and restrained research labels.
- Accent policy: separate static equipment, active objectives and Warden/Survivor silhouettes without broad glow.
- Lighting relationship: cool ambient forest values with bounded practical lights; preserve sight corridors and encounter readability.

### Rookery Fairgrounds — Bellman

**Visual intent:** abandoned fairground with faded attraction color and weathered midway infrastructure.

- Primary families: painted metal, timber and fabric/canvas.
- Supporting families: concrete, glass, polymer and paper/signage.
- Surface vocabulary: faded paint, restrained oxidation, weathered canvas, broad handling wear, dust and localized water staining.
- Accent policy: preserve recognizable fairground remnants while reserving clear, consistent contrast for objectives, interaction affordances and Bellman telegraphs.
- Readability: decorative ride frames, bunting, signage and hanging elements must not imitate player silhouettes or threat tells.

### Ashglass Foundry — Breaker

**Visual intent:** heavy industrial foundry shaped by heat, machinery, ash and glass-like industrial surfaces.

- Primary families: metal, concrete and glass.
- Supporting families: stone, polymer and limited fabric.
- Surface vocabulary: heat-worn coating, soot/ash deposits, broad impact dents, restrained oxidation and controlled surface cracking.
- Accent policy: warm furnace/heat accents are bounded focal elements, not a global emissive wash; preserve cooler value separation for actors and routes.
- Readability: pipes, stacks, machinery, smoke and bright furnace surfaces must not obscure Breaker silhouette or attack lanes.

### Cinderline Ridge — Wildfire

**Visual intent:** fire-affected ridgeline with dry terrain, authored firebreaks and visible environmental transitions.

- Primary families: stone, concrete, weathered/charred timber and metal.
- Supporting families: organic/foliage, fabric and paper.
- Surface vocabulary: ash deposits, dry-weather wear, restrained charring, sediment and localized oxidation.
- Accent policy: ember and hazard accents must be distinguishable from ordinary warm lighting, rust and sunset tones.
- Readability: smoke, wind, fire fronts and safe/unsafe transitions require explicit non-color warning grammar and visual equivalents.

## 3. Model-to-material mapping

| Model family | Ruined Season assignment | State/presentation boundary |
|---|---|---|
| Forgotten Valley landmarks | Timber, metal, concrete; water stain, sediment, oxidation | Fixed narrative variants unless explicitly state-bound |
| Hollow Forest landmarks | Organic, stone, metal, concrete; damp and moss seam | Powered appearance only when authoritative state-bound |
| Rookery Fairgrounds landmarks | Painted metal, timber, canvas, paper; faded paint and weathering | Decoration cannot imitate objective or Bellman state |
| Ashglass Foundry landmarks | Metal, concrete, glass; soot, ash and heat-worn finish | Furnace glow cannot imply hazard range without hazard state |
| Cinderline Ridge landmarks | Stone, timber, metal, organic; ash and restrained charring | Charring alone does not indicate current fire or safe route |
| Warden | Threat-specific character material family | Gameplay animation/state owns telegraph and recovery |
| Bellman | Threat-specific character material family | Costume/accessories cannot obscure movement or threat state |
| Breaker | Threat-specific character material family | Surface damage cannot imply ability cooldown or vulnerability |
| Tempest presentation | Environmental weather/hazard layers | Direction, escalation and affected space follow authoritative disaster state |
| Wildfire presentation | Smoke, flame and environmental hazard layers | Direction, escalation and affected space follow authoritative disaster state |
| Shelters | Map-appropriate timber, metal, fabric and concrete | Built/damaged/repaired appearance bound to shelter state |
| Resource nodes and pickups | Map-appropriate polymer, timber, metal, fabric | Availability/depletion/collection bound to authoritative state |
| Objective props | Map-appropriate metal, concrete, polymer, glass | Locked/active/interrupted/completed follows objective state |

## 4. Damage-state application

Use DMG-00 through DMG-06 from the shared standards only where the owning model/system needs the variant. Not every model requires every damage state.

- No cracked/rusted/burned surface automatically reduces health or functionality.
- Repaired visuals appear only after authoritative repair state.
- Disabled/completed/destroyed states must remain distinct.
- Wreckage requires collision and route-clearance review.
- Threat and disaster visual changes must never create false tells or imply unapproved counterplay.

## 5. Production review checklist

- [ ] Map identity remains recognizable in grayscale and at mobile scale.
- [ ] Threat and Survivor silhouettes remain distinct against all assigned materials.
- [ ] Objective, route, hazard and interaction states do not depend on color alone.
- [ ] Weathering and damage do not imply unapproved gameplay state.
- [ ] Reduced-effects and low-graphics fallbacks preserve critical information.
- [ ] Material reuse and variant assignments are documented per asset.
- [ ] Numeric values and device budgets are supported by production evidence.
- [ ] Rights/provenance and asset lifecycle are recorded.

**Boundary:** this mapping is an art-direction specification. It does not create assets, textures, meshes, Roblox instances, scripts or runtime behavior.
