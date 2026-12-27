> [!info] Preserved original snapshot  
> This is the complete original mixed-scope source captured before the OD-062 migration on 27 December 2026. It is retained unchanged for provenance and audit. The current split authorities are [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]]. The former source path is now a migration index.

---

# AFTERLIFE — Shared Material, Surface and Damage-State Library

**Date:** 2026-12-26  
**Status:** Vault-only visual specification; proposed library, pending owner approval.  
**Related:** [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]], [[Art/AFTERLIFE Wave A Individual Model Design Sheets]], [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]  
**Scope:** Reusable surface families, map-specific palettes, weathering language, and damage-state presentation rules for the proposed model catalog.

> This document specifies art direction only. It does not create textures, material instances, meshes, scripts, Roblox assets or runtime behavior. Exact PBR values, texture sizes, color codes, shader settings, LODs and performance budgets remain TBD.

## 1. Library principles

1. **Silhouette before surface.** Surface detail must never carry the only important recognition or gameplay signal.
2. **Value hierarchy before hue.** Major forms must remain separable in grayscale and at mobile scale.
3. **Map identity through controlled contrast.** Forgotten Valley is weathered, flood-marked and infrastructural; Hollow Forest is damp, overgrown and research-industrial.
4. **Reuse with authored variation.** Reuse a small material family with controlled roughness, stain and wear variants rather than making every prop unique.
5. **Damage is not gameplay state by itself.** A cracked or rusted surface does not imply low health, broken functionality or objective failure unless an authoritative state explicitly binds that appearance.
6. **Accessibility parity.** Critical states require shape, icon or text equivalents; never rely on color, glow, flicker or surface pattern alone.
7. **Performance restraint.** Prefer broad surface forms and reusable texture treatments over many tiny parts, layered transparency, high-frequency decals or expensive dynamic effects.

## 2. Shared material families

Each family defines an intended visual role and variant vocabulary. Exact numeric material parameters are not specified here.

### MAT-WOOD — Weathered timber

**Use:** Valley ranger station, shelter frames, crates, abandoned furniture, route dressing.  
**Base read:** Warm-to-neutral aged wood with broad grain and softened edges.  
**Variants:** Dry-worn, rain-darkened, water-stained, splintered edge, painted-over, moss-touched.  
**Detail hierarchy:** Large plank seams first; broad grain second; small scratches last.  
**Avoid:** Excessive unique grain on every plank, noisy normal detail at distance, or sharp splinters that imply collision hazards.

### MAT-METAL — Painted and bare industrial metal

**Use:** Flood gate, signal mast, outpost equipment, shelter braces, objective housings.  
**Base read:** Cool neutral metal with broad value separation between painted shell and exposed edges.  
**Variants:** Faded paint, edge wear, oxidized joint, brushed panel, dented panel, wet sheen.  
**Avoid:** Mirror-like reflections, dense micro-scratches, or emissive accents on static/non-objective landmarks.

### MAT-CONCRETE — Stained concrete and masonry

**Use:** Flood infrastructure, facility shells, foundations, retaining walls and route frames.  
**Base read:** Matte mineral surface with broad mottling and readable large cracks.  
**Variants:** Damp, sediment-stained, chipped edge, patched repair, moss seam.  
**Avoid:** Crack patterns that resemble route boundaries or hazard indicators; small noisy aggregate at gameplay distance.

### MAT-STONE — Wet natural stone

**Use:** Hollow Forest stone ring, rock shoulders, route framing and landscape dressing.  
**Base read:** Broad irregular planes, restrained cool value shifts and sparse moss.  
**Variants:** Wet face, dry sheltered face, moss seam, chipped corner, sediment deposit.  
**Avoid:** Uniform green coverage, glittering highlights or high-frequency detail that competes with player silhouettes.

### MAT-FABRIC — Canvas, cloth and insulation

**Use:** Evacuation bags, shelter lining, cloth bundles, field camp dressing and soft cases.  
**Base read:** Matte, broad folds, softened silhouette edges.  
**Variants:** Faded, damp, muddy hem, frayed seam, patched panel.  
**Avoid:** Thin transparent cloth layers, tiny stitch detail as the only identifier, or camouflage that hides players or entrances.

### MAT-GLASS — Window and instrument glass

**Use:** Ranger station windows, outpost observation windows and equipment covers.  
**Base read:** Low-reflection surface with restrained transparency.  
**Variants:** Clear/dim, dusty, rain-streaked, cracked-but-intact, opaque/broken dressing.  
**Avoid:** Strong reflections that hide occupants or threats, excessive transparency layers, and broken shards with unnecessary collision.

### MAT-POLYMER — Salvaged polymer and equipment casing

**Use:** Medical cases, batteries, field devices, research cases and utility housings.  
**Base read:** Matte or satin molded surface with large panel breaks.  
**Variants:** Scuffed, faded, stained, cracked casing, replacement panel.  
**Avoid:** Small labels as the only object-family cue; bright saturated color coding without a shape/icon counterpart.

### MAT-ORGANIC — Bark, roots and foliage

**Use:** Hollow Forest trunks, canopy clusters, fallen trees, root arches and foliage dressing.  
**Base read:** Strong trunk/root masses with simplified bark planes and controlled canopy values.  
**Variants:** Damp bark, moss patches, exposed pale break, leaf-litter base.  
**Avoid:** Dense alpha layers, tiny leaf geometry, excessive wind motion or foliage that masks threat/route readability.

### MAT-PAPER — Notices, labels and field records

**Use:** Water-damaged notices, evidence boards, crate labels and dressing-only documentation.  
**Base read:** Broad paper shapes and high-level layout; fine copy is optional flavor.  
**Variants:** Water-warped, torn edge, faded print, pinned corner, stained sheet.  
**Avoid:** Essential instructions in tiny texture text, realistic personal data, or text that impersonates a live UI prompt.

## 3. Map-specific palette direction

### Forgotten Valley

**Visual intent:** Flood-exposed infrastructure, storm-worn timber and salvageable municipal objects.

- Primary surfaces: MAT-WOOD, MAT-METAL and MAT-CONCRETE.
- Supporting surfaces: MAT-FABRIC, MAT-GLASS and MAT-PAPER.
- Environmental signatures: sediment bands, tide/water staining, rain-darkened lower surfaces, oxidized joints and worn painted warnings.
- Accent use: reserve stronger contrast for functional objective props and interaction affordances; static landmarks stay comparatively quiet.
- Lighting relationship: warm shelter interiors may contrast with cooler exposed storm spaces, but lighting must not imply invulnerability or conceal threats.

### Hollow Forest

**Visual intent:** Damp forest depth surrounding a compact, abandoned research-industrial footprint.

- Primary surfaces: MAT-ORGANIC, MAT-STONE and MAT-METAL.
- Supporting surfaces: MAT-CONCRETE, MAT-GLASS, MAT-POLYMER and MAT-FABRIC.
- Environmental signatures: moss seams, damp bark, wet stone faces, corroded fasteners, faded facility coatings and restrained research labels.
- Accent use: preserve clear separation between static equipment, active objectives and Warden/survivor silhouettes.
- Lighting relationship: cool ambient forest values with carefully bounded practical lights; no broad glow that flattens depth or gives unfair visibility.

## 4. Surface treatment vocabulary

Use these terms consistently in future per-model sheets.

| Treatment ID | Description | Suitable families | Notes |
|---|---|---|---|
| SURF-01 Broad wear | Large softened edge/handling wear | Wood, metal, polymer | Primary readable wear layer |
| SURF-02 Water stain | Uneven broad tide or runoff mark | Wood, concrete, paper | Narrative surface cue, not hazard state |
| SURF-03 Oxidation | Restrained corrosion around joints/edges | Metal | Avoid uniform orange coverage |
| SURF-04 Moss seam | Localized growth in cracks and sheltered joins | Stone, concrete, bark | Keep route and silhouette edges clear |
| SURF-05 Impact dent | One or two broad deformation cues | Metal, polymer | Do not alter collision unless separately approved |
| SURF-06 Surface crack | Large, controlled crack shape | Concrete, glass, polymer | Does not imply functional damage by itself |
| SURF-07 Fabric fray | Localized seam/edge wear | Fabric | Keep primary shape intact |
| SURF-08 Patch repair | Replacement plate, board or fabric patch | Wood, metal, fabric | Distinguish from active repair interaction |
| SURF-09 Mud/sediment | Broad low-frequency deposits | Stone, concrete, wood | Do not clutter walkable ground |
| SURF-10 Dust/pollen | Very restrained broad accumulation | Universal dressing | Avoid particles and high-frequency noise |

## 5. Damage-state presentation library

Damage states are presentation variants only. Health, interaction eligibility, objective progress and destruction rules remain owned by authoritative gameplay systems.

### DMG-00 — Clean / baseline

- The approved default surface treatment for the model.
- May still be weathered; "baseline" does not mean new or pristine.
- Use as the reference against which other states are reviewed.

### DMG-01 — Worn

- Broad edge wear, faded coating or softened surface treatment.
- No missing structural components.
- Must not imply reduced functionality.

### DMG-02 — Damaged

- One or more clearly visible dents, cracks, displaced panels or broken noncritical details.
- Primary silhouette remains stable unless a separately approved variant defines otherwise.
- Does not automatically mean an object is interactable, repairable or unsafe.

### DMG-03 — Critical visual damage

- Stronger deformation and clearly missing nonessential surface pieces.
- Reserve for systems that explicitly support a critical-damage state.
- Keep the object's identity and interaction location recognizable.
- Do not add sparks, smoke, flashing or loud visual noise by default.

### DMG-04 — Repaired / patched

- Visible replacement plate, timber patch, fabric patch or re-secured component.
- Should read as repaired rather than pristine.
- Only display when the authoritative object state confirms repair.

### DMG-05 — Disabled / inactive

- Reduce or remove active presentation elements; preserve core silhouette.
- No emissive/animated status treatment.
- Must be distinguishable from completed and from merely decorative/static objects through state icon/text where relevant.

### DMG-06 — Destroyed / nonfunctional dressing

- Optional non-interactive wreckage variant for authored environmental storytelling.
- Not a runtime destruction promise for every model.
- Requires explicit map clearance and collision review; no debris should obstruct routes or create unfair cover.

## 6. Model-to-material mapping

| Model family | Primary materials | Secondary treatments | Damage/state guidance |
|---|---|---|---|
| Valley landmarks | Wood, metal, concrete | Water stain, oxidation, broad wear | Fixed narrative variants unless bound to objective state |
| Forest landmarks | Organic, stone, metal, concrete | Moss seam, damp, faded coating | Powered appearance only when state-bound |
| Warden | Approved character surface family | Controlled wear, restrained roughness variation | Gameplay animation/state owns telegraph and recovery |
| Reinforced shelter | Wood, metal, fabric | Broad wear, patch repair, damp | Built/damaged/repaired presentation bound to shelter state |
| Concealed shelter | Organic, fabric, wood | Moss seam, damp, fabric fray | Camouflage cannot conceal player/entrance unfairly |
| Resource nodes | Wood, metal, fabric, polymer | Wear, stain, dust | Available/depleted/unavailable bound to node state |
| Pickups | Polymer, fabric, metal | Broad wear, restrained label | Availability and collection state are not inferred from surface |
| Valley objective props | Metal, concrete, polymer | Oxidation, water stain, impact dent | Locked/active/interrupted/completed per objective state |
| Forest objective props | Polymer, metal, glass, concrete | Damp, moss seam, broad wear | Powered/sample/decoy state per authoritative system |
| Story clusters | All map-appropriate families | Water stain, dust, fray, moss | Dressing-only by default |
| Route frames | Concrete, stone, organic, wood | Moss seam, broad wear, sediment | Must not signal unapproved traversal |
| Interaction affordances | Neutral UI surface treatment | High-contrast outline variant | State comes from shared interaction UI |

## 7. Color and non-color state semantics

- **Map palette is not state.** A green moss patch, orange rust patch or blue-gray wet surface never means available, damaged or dangerous.
- **Availability** uses the shared interaction frame plus icon/label; no material color alone.
- **Objective progress** uses the objective UI/state vocabulary, not an accumulating decal or unbounded emissive effect.
- **Damage** uses a shape/surface change and, where gameplay-relevant, an explicit status icon/text.
- **Hazards** use their approved warning language and remain distinct from weathering, stains and ordinary environmental accents.
- **Completion** uses the shared completion symbol/label and a state-bound model presentation where appropriate.
- **Reduced motion** removes continuous pulses and replaces them with static emphasis or a low-motion transition.
- **High contrast** preserves the same state information without revealing hidden targets or changing interaction range.

## 8. Reuse and variation rules

1. Each material family has one approved base treatment and a small named set of variants.
2. Variants should be assigned by model/map context, not random per-part noise.
3. Avoid placing two competing high-contrast accent surfaces next to one another unless one is a functional objective.
4. Keep labels, decals and warning stripes sparse; reserve consistent visual grammar for gameplay-critical objects.
5. Do not use unique texture detail to distinguish two resource types if their silhouettes can do the work.
6. Keep transparent surfaces exceptional and limited to necessary windows/covers.
7. Avoid runtime material cycling, flicker or animated surface effects unless a separate approved state design requires it.
8. Repaired/damaged variants must preserve stable attachment points and interaction locations unless the gameplay contract explicitly says otherwise.

## 9. Review checklist

- [ ] Model remains recognizable with all surface detail removed.
- [ ] Main value grouping survives grayscale and mobile-scale review.
- [ ] Surface treatment matches the map palette and material family.
- [ ] Weathering does not masquerade as objective, hazard, resource or interaction state.
- [ ] Damage variant does not imply unapproved gameplay consequences.
- [ ] Critical state has a shape/icon/text equivalent.
- [ ] Transparent, emissive and animated elements are justified and restrained.
- [ ] Decorative detail does not obscure routes, players, Warden, objectives or prompts.
- [ ] Collision and navigation remain separately specified.
- [ ] Numeric material, texture, LOD and performance values are still marked TBD until approved.

## 10. Next vault-only model work

1. Create a model-to-state matrix for every MOD-001 through MOD-009 asset, listing which surface/damage variants are actually needed.
2. Create a modular attachment and pivot convention for doors, panels, sockets, handles, lights and interaction anchors.
3. Prepare map-specific prop kits for ranger-station interiors and research-outpost interiors.
4. Only after owner approval, convert the design sheets into implementation-ready asset records; do not create binaries or runtime instances under this vault-only scope.

## Future ideas — queued

- A restrained decal atlas for flood-height storytelling, facility labeling and repair patches.
- A shared hardware micro-kit for bolts, hinges, handles, brackets and cable fittings.
- A surface-aging progression sheet for static environment storytelling.
- A dedicated readability comparison sheet for Warden/survivor silhouettes against every major map material.
