# AFTERLIFE — 3D Environment Landmark Model Generation Batch 005

**Date:** 2026-12-26  
**Status:** Design-only 3D model specifications. No meshes, textures, rigs, Roblox instances, imports, tests, or publication were created.  
**Destination:** Obsidian vault → Products/Generated Asset Packs  
**Selection basis:** Existing vault candidate queue in Character Model Generation Batch 004; ENV-FV-001 and ENV-HF-001 in Generated Asset Specification Batch 003; V01, V07, V08, V13, V14, and V15 in the Visual and Audio Top-Candidate Curation; approved Art Direction Bible.  
**Execution boundary:** Documentation only. The dashboard's design-only restriction remains in force.

## Selection rationale

The next explicit environment-model candidates in the prior model batch are the Forgotten Valley flood-control landmark and Hollow Forest research outpost. Both already have approved-direction concept briefs at the asset-specification level. This batch advances those existing concepts into concrete 3D model-family production briefs without replacing their source requirements or inventing gameplay interactions.

## Model register

| ID | Model family | Priority | Map | Deliverable |
|---|---|---:|---|---|
| ENV3D-FV-001 | Floodgate Control House | P0 | Forgotten Valley | Modular landmark model family and LOD plan |
| ENV3D-HF-001 | Hollow Forest Research Outpost | P0 | Hollow Forest | Modular landmark model family and LOD plan |

---

## ENV3D-FV-001 — Floodgate Control House

**Source asset:** ENV-FV-001 — Floodgate Control House  
**Purpose:** A recognizable skyline anchor that communicates flood infrastructure, environmental history, and location identity.

### Primary silhouette

- Compact industrial base with a raised control-room volume.
- Strong roofline readable against storm clouds from multiple approach directions.
- Exterior maintenance stair and platform create a clear secondary silhouette without suggesting a traversable route unless collision and map layout explicitly support it.
- Gate machinery reads as heavy fixed infrastructure; moving parts are not required by this model brief.
- Flood gauge markings form a recognizable vertical detail, subordinate to the building silhouette.

### Modular mesh breakdown

1. **Foundation kit:** concrete footing sections, retaining-wall segments, corner caps, and non-repeating damage variants.
2. **Main structure:** wall panels, structural corner posts, door/window frames, and roof-support beams.
3. **Raised control room:** compact room shell, reinforced window frames, roof cap, and interior silhouette blockout.
4. **Access kit:** stair flights, landings, handrails, ladders only where the approved map traversal supports them.
5. **Flood machinery:** static gate housing, wheel/gear silhouette, guide rails, and pipe runs. These are decorative geometry unless separately authorized as gameplay interactables.
6. **Flood-history details:** gauge plates, waterline bands, faded industrial labels, silt deposits, and restrained debris clusters.
7. **Lighting props:** static fixture meshes with restrained amber material treatment. Do not imply powered state or objective status.

### Material and texture language

- Weathered concrete with broad value variation rather than dense noisy surface detail.
- Oxidized metal on exposed structural elements.
- Faded industrial paint used sparingly for panel separation.
- Damp lower-wall treatment and silt accumulation concentrated near plausible historical water levels.
- Amber accents remain small and must not resemble objective, exit, hazard, or interaction indicators.

### Model variants and LOD

- **LOD 0:** Full landmark silhouette, windows, stairs/rails, machinery forms, and selected close-range wear.
- **LOD 1:** Reduced structural bevels and simplified machinery; preserve roof, raised control room, and stair silhouette.
- **LOD 2:** Low-cost skyline proxy preserving the building's unique outer contour and major value blocks.
- **Collision:** Separate simple collision volumes aligned to actual approved traversal; decorative machinery and damage detail must not create snag points.
- **Streaming:** Landmark identity must survive distance reduction. Do not remove a critical navigation silhouette while the landmark is intended to be visible.

### Placement and readability constraints

- Maintain the route and sightline windows defined by the map layout.
- Do not obstruct threat/survivor silhouettes or objective visibility.
- Decorative flood marks must never be interpreted as a live hazard boundary.
- No false doors, ladders, stairs, or walkable platforms.
- Keep the landmark distinguishable in grayscale, low brightness, and small-screen views.

### Acceptance checklist

- [ ] Primary silhouette is identifiable from multiple map approach directions.
- [ ] Roofline and raised control room remain readable in LOD 2.
- [ ] Collision corresponds only to approved traversal surfaces.
- [ ] Flood-history details do not mimic objective or hazard information.
- [ ] Material count, texture memory, and triangle budgets are recorded before production.
- [ ] Landmark preserves sightlines and actor readability in both map lighting extremes.
- [ ] No decorative component is represented as an implemented interactable.

---

## ENV3D-HF-001 — Hollow Forest Research Outpost

**Source asset:** ENV-HF-001 — Research Outpost Silhouette Kit  
**Purpose:** A human-made landmark contrasting with the forest's organic canopy while remaining recognizable through foliage.

### Primary silhouette

- Compact field-research station with a distinct roof profile.
- Weathered timber wall masses contrasted by dark metal framing.
- Reinforced window groupings create a recognizable midground rhythm without relying on emissive glow.
- Antenna cluster forms a secondary skyline signature.
- Covered entry is visually legible but does not promise traversal unless the approved map layout includes it.

### Modular mesh breakdown

1. **Foundation kit:** raised footings, support posts, ground-contact skirts, and terrain-transition pieces.
2. **Wall kit:** solid wall modules, framed window modules, reinforced corner pieces, and trim.
3. **Roof kit:** primary roof planes, ridge cap, eaves, and a small number of damaged/weathered variants.
4. **Entry kit:** canopy supports, canopy roof, threshold frame, and non-interactive door treatment.
5. **Antenna kit:** mast segments, brackets, compact dish/panel forms, and cable runs with bounded geometry.
6. **Exterior equipment:** storage rack, sealed cases, utility boxes, and field-research props. Decorative unless separately registered as interactables.
7. **Evidence dressing:** restrained paper/label panels and field markers that do not imitate objective prompts or readable instructions.

### Material and texture language

- Weathered timber with broad grain direction and restrained edge wear.
- Darkened metal framing with muted specular response.
- Reinforced glass kept low contrast enough to avoid bright false focal points.
- Damp moss/lichen treatment localized to plausible surfaces, never as high-frequency visual noise.
- Moonlit edge accents should remain consistent with the approved forest palette and must not become artificial route arrows.

### Model variants and LOD

- **LOD 0:** Full wall/roof modules, window frames, antenna, entry canopy, and selected close-range equipment.
- **LOD 1:** Simplified window and equipment geometry; preserve roofline, antenna cluster, and entry read.
- **LOD 2:** Compact outpost silhouette proxy with only the defining roof, massing, and antenna profile.
- **Collision:** Simple, stable building collision; decorative cables, small equipment, and foliage attachments do not create snag geometry.
- **Streaming:** Preserve enough of the roof and antenna profile to identify the landmark through the intended foliage composition.

### Placement and readability constraints

- Foliage may frame the outpost but must not conceal critical gameplay actors or playable routes.
- Do not use glowing windows, beacons, or bright equipment lights as route/objective signals.
- Do not imply that decorative equipment is usable.
- Maintain clear midground separation between building, forest depth layers, and moving actors.
- Preserve visibility at low graphics settings and with reduced visual effects.

### Acceptance checklist

- [ ] Roofline and antenna profile remain recognizable through the intended canopy layers.
- [ ] Entry is visually clear without implying unsupported traversal.
- [ ] Decorative equipment cannot be confused with interactables.
- [ ] LOD transitions preserve the landmark's identity.
- [ ] Building collision is simple and matches approved map traversal.
- [ ] Actor and route readability survive low graphics and low brightness.
- [ ] Material, texture, geometry, and streaming budgets are recorded before production.

---

## Shared technical-art production gates

1. **Authority:** These briefs elaborate existing ENV-FV-001 and ENV-HF-001 directions. They do not authorize implementation or change approved map/gameplay rules.
2. **Art direction:** Match the approved premium cinematic stylized survival-horror identity and map-specific palettes.
3. **Gameplay neutrality:** Landmark geometry cannot create unapproved objectives, interactions, safe zones, hazards, or traversal routes.
4. **Readability:** Check grayscale, low brightness, mobile framing, actor contrast, and all relevant map lighting states.
5. **Performance:** Record actual triangle, material, texture-memory, collision-part, and streaming budgets before asset production. Numerical budgets remain unassigned until the project owner or technical-art constraints establish them.
6. **Originality:** Use original geometry and rights-cleared materials only.
7. **Evidence status:** A model brief is not a mesh, imported asset, tested result, or owner approval.

## Status ledger

| Model ID | Brief written | Mesh created | Collision authored | Imported to Roblox | Tested | Owner approval |
|---|---:|---:|---:|---:|---:|---:|
| ENV3D-FV-001 Floodgate Control House | Yes | No | No | No | No | Pending |
| ENV3D-HF-001 Research Outpost | Yes | No | No | No | No | Pending |

## Next candidates already recorded in the vault

- Shelter module and repair-state model family, subject to ShelterService and catalog alignment.
- Objective prop model family, subject to ObjectiveService and map-manifest alignment.

These remain queued, not silently approved. Continue from the vault's existing service contracts, map manifests, and owner-decision register before detailing them.

## Related vault sources

- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Character Model Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 004]]
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[03 - Architecture/Untitled 1]]
- [[AFTERLIFE - Project Dashboard]]
