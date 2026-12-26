# AFTERLIFE — 3D Hollow Forest Underground Facility Structural and Utility Model Batch 015

**Date:** 26 December 2026  
**Status:** Vault-only model design specifications; proposed, not production-approved  
**Scope:** Modular structural shells, corridor transitions and nonfunctional utility dressing for the already-established Hollow Forest underground facility descent and interior.  
**Execution boundary:** Written specifications only. No meshes, textures, Roblox instances, scripts, tests, imports or runtime changes created.

## 1. Selection rationale

The Hollow Forest already has an underground descent concept, a research-outpost interior kit, shared hardware, doors/hatches and a defined but intentionally undecided extraction objective. The remaining useful visual layer is the structural language that connects those approved spaces: corridor wall/floor/ceiling modules, structural ribs, service recesses, threshold treatments and drainage details.

This batch expands the existing descent/interior vocabulary. It does not create another underground level, new locked-room progression, extraction machinery, a new route graph or any additional gameplay system.

## 2. Shared construction and readability rules

- Match the established facility language: damp painted metal, stained concrete, dark glass, salvaged polymer and restrained warning markings.
- Structural identity comes from large planes, repeated rhythm and clear openings, not dense cable clutter or tiny warning text.
- Keep door openings, sightlines, threat tells, objective markers and exit readability clear.
- A dark recess is visual depth only. It must not conceal a required interaction, threat telegraph or traversable opening.
- Utility dressing is nonfunctional unless separately registered and bound to an authoritative system state.
- No model establishes collision, climbability, cover value, traversal, access permissions or room connectivity.
- Reuse the existing shared material and damage-state library. DMG presentation does not independently assert gameplay state.
- Exact dimensions, coordinates, floor count, corridor lengths, mesh budgets, texture resolution and LOD distances remain unassigned.

## 3. HF-015-A — Structural corridor module family

### A01 — Straight corridor wall bay
**Role:** Repeatable wall segment for the already-established underground facility route.
- Broad concrete wall plane with a restrained lower service strip.
- Separate optional trim, seam and mounting rail components.
- Variants: clean baseline, damp lower edge, patched panel and damaged surface.
- Avoid decorative recesses that resemble doors or secret passages.

### A02 — Corridor corner and end cap
**Role:** Close and turn existing corridor runs without inventing new branches.
- Inner corner, outer corner and terminal wall cap.
- Maintain consistent wall thickness and trim language with A01.
- No route direction or navigability is implied until map assembly defines it.

### A03 — Ceiling beam and structural rib set
**Role:** Establish the facility's underground structural rhythm.
- Broad transverse beam, wall-to-ceiling rib and simplified junction cap.
- Provide a small family of repeatable silhouettes rather than many unique beam meshes.
- Keep ceiling profile visually calm; no low beam should imply a crouch mechanic.

### A04 — Floor transition and threshold strip
**Role:** Visually distinguish concrete floor zones and existing doorway thresholds.
- Straight transition strip, corner return and broad metal threshold plate.
- Use restrained wear and damp edge treatment.
- Surface treatment alone does not imply a step, trip hazard, movement penalty or locked boundary.

### A05 — Wall-to-floor service skirting
**Role:** Tie wall modules to the floor plane and conceal visual seams.
- Straight skirting, inner/outer corner and end cap.
- Optional broad access cover is a separate nonfunctional variant.
- Do not imply a working cable route or interactive access panel.

## 4. HF-015-B — Descent and vertical-transition dressing

### B01 — Stairwell sidewall and landing shell
**Role:** Structural dressing for the existing stairwell descent concept.
- Modular sidewall, landing face, upper/lower return and broad edge trim.
- Keep the stair opening and landing edges visually unambiguous.
- Stair geometry and collision remain part of map authoring, not this prop specification.

### B02 — Ramp retaining wall
**Role:** Side boundary dressing for an already-authored ramp option.
- Straight retaining wall, corner return and end cap.
- Broad concrete surfaces with controlled water staining.
- Does not authorize a ramp where the map has not selected one.

### B03 — Descent handrail family
**Role:** Visual safety language along existing stairs or ramps.
- Straight rail, wall bracket, corner return and terminal post.
- Reuse shared hardware conventions and avoid thin, noisy geometry.
- No climb, vault or fall-protection behavior is implied.

### B04 — Landing utility recess
**Role:** Shallow wall recess for nonfunctional utility dressing.
- Broad inset frame, blank service plate and optional sealed enclosure shell.
- Recess remains shallow and visually closed unless an approved panel is placed.
- Do not make it a new access point, hidden room or objective station.

### B05 — Stairwell light housing
**Role:** Repeatable architectural fixture shell.
- Protected wall fixture with broad lens and mounting plate.
- Default presentation static and non-emissive in the model specification.
- Any active illumination or state cue must follow the approved lighting/state contract and have a low-effects equivalent.

## 5. HF-015-C — Utility and drainage dressing

### C01 — Overhead conduit tray
**Role:** Organize existing facility conduit silhouettes above the route.
- Straight tray, elbow, junction and end cap.
- Keep the tray visually separate from structural beams.
- No electrical connectivity, power restoration or cable-routing mechanic is implied.

### C02 — Wall conduit bundle
**Role:** Secondary utility detail along approved wall bays.
- One broad main conduit with a limited number of parallel smaller runs.
- Use shared elbow and wall-entry language from the hardware kit.
- Avoid dense tangles and avoid crossing objective or interaction surfaces.

### C03 — Floor drain and channel cover
**Role:** Facility drainage identity and damp-floor storytelling.
- Rectangular drain frame, removable-looking grate as static dressing, and shallow channel transition.
- No opening, pickup, hazard, water-flow simulation or crawl access is implied.
- Grate openings remain visually shallow and low-detail.

### C04 — Seepage collection stain and pipe outlet
**Role:** Show long-term moisture without introducing a dynamic water system.
- Static stain/deposit surfaces and a simple pipe outlet shell.
- Keep any water-like material treatment static.
- No puddle physics, slippery floor behavior, sound cue or hazard boundary is implied.

### C05 — Utility junction cabinet shell
**Role:** Nonfunctional cabinet dressing for corridor walls and service alcoves.
- Compact wall/floor cabinet with broad door face, latch silhouette and cable entry.
- Screen, label and status areas remain blank or abstract.
- It must remain visually distinct from approved objective panels and the communications service console.

### C06 — Ventilation grille and duct transition
**Role:** Facility infrastructure detail and architectural repetition.
- Large wall grille, ceiling grille and short duct transition shell.
- Keep grille openings shallow and non-traversable in appearance.
- No airflow, sound propagation, scent, visibility or Warden-sensing gameplay is implied.

## 6. HF-015-D — Facility threshold and service-zone identity

### D01 — Institutional wall identity panel
**Role:** Establish research-facility authorship at selected existing thresholds.
- Broad blank panel, restrained border and reserved label area.
- Content must use approved fictional naming/localization keys.
- No new room names, facility lore reveals or objective instructions are established here.

### D02 — Hazard-marking band set
**Role:** Consistent nonfunctional graphic language for selected facility edges.
- Broad stripe panel, corner wrap and threshold strip.
- Use shape and text hierarchy as well as color; keep markings nonessential to navigation.
- Do not label an area hazardous unless the map/system contract defines that hazard.

### D03 — Service alcove shell dressing
**Role:** Shallow composition for existing wall recesses and service bays.
- Back wall, side return, base plinth and one blank equipment mounting plate.
- No new room volume, hidden route, storage inventory or interaction station.
- Keep the assembly removable from the base corridor kit.

### D04 — Observation glazing and frame
**Role:** Repeatable institutional window detail for existing interior walls.
- Thick frame, simplified mullions and dark glass plane.
- Variants: intact, fogged appearance, cracked surface dressing and opaque panel.
- No one-way vision, breakability, sound blocking or special threat visibility is implied.

### D05 — Sealed service hatch surround
**Role:** Architectural surround for the already-defined shared hatch family.
- Wall/floor surround, broad gasket lip and trim transition.
- Reuses existing door/hatch model family; this is not a new hatch leaf or access mechanic.
- Hatch state and access remain governed by its existing approved state contract.

## 7. State and material application matrix

| Model family | Primary materials | Candidate treatments | State boundary |
|---|---|---|---|
| Structural corridor | Concrete, metal | Damp seams, broad wear, patch repair | Damage appearance does not alter route geometry |
| Descent transition | Concrete, metal | Water stain, worn edge, oxidation | No climb/traversal behavior inferred |
| Utility dressing | Metal, polymer, concrete | Dust, oxidation, damp | No functional power/air/water claims |
| Threshold identity | Metal, glass, concrete, paper | Faded paint, fogged glass, abrasion | No access, hazard or objective semantics without approved binding |

## 8. Naming and assembly conventions

- Proposed family IDs: HF015_A01 through HF015_D05.
- Structural wall, floor, ceiling and trim modules remain separate reusable components.
- Keep utility dressing as optional overlays so mobile/low-detail variants can remove it without changing route identity.
- Preserve the same attachment/pivot vocabulary established in the shared hardware batch.
- Grouped corridor prefabs must not encode unapproved room connectivity or objective IDs.
- Any future functional panel, light, hatch or drain requires a separately approved catalog record and authoritative system binding.

## 9. Acceptance review checklist

- [ ] Corridor wall/ceiling/floor identity reads clearly with utility dressing removed.
- [ ] No module implies an unapproved floor, branch, room or locked-room progression.
- [ ] Stair/ramp dressing preserves the authored route opening and landing readability.
- [ ] Structural ribs do not create false crouch or traversal cues.
- [ ] Conduits and trays do not resemble active objective wiring.
- [ ] Drains, grilles and recesses do not imply passage, pickup or hazard behavior.
- [ ] Threat silhouettes, telegraphs, objective markers and exits remain readable.
- [ ] Low-effects and mobile variants retain the same essential spatial information.
- [ ] Material and damage variants match the shared library.
- [ ] Collision, dimensions, placement, LOD and performance budgets remain pending approval.

## 10. Deferred decisions

- Final underground floor plan, corridor lengths, room count and route connections.
- Whether each descent segment uses stairs, ramp or another already-approved transition.
- Exact facility naming, signage and lore text.
- Functional status and server ownership of any panel, light or utility object.
- Collision, visibility, sound, airflow, water and traversal behavior.
- Texture resolution, mesh/part budgets, LOD distances and device performance targets.

## 11. Status

- [x] Structural corridor modules specified.
- [x] Existing descent/vertical-transition dressing specified without creating new route geometry.
- [x] Utility and drainage dressing specified as nonfunctional.
- [x] Facility threshold/service-zone identity specified without deciding extraction fiction.
- [ ] Owner approval and map placement review.
- [ ] Technical-art scale, collision and streaming contracts approved.
- [ ] Production asset creation explicitly authorized.
- [ ] Mobile/accessibility/performance validation completed.

**This batch contains written model design specifications, not generated mesh or production asset files.**
