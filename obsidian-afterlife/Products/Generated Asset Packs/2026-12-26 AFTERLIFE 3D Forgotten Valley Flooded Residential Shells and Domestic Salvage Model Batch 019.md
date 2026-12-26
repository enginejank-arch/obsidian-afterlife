# AFTERLIFE — 3D Forgotten Valley Flooded Residential Shells and Domestic Salvage Model Batch 019

**Date:** 26 December 2026  
**Batch:** 019  
**Status:** Vault-only model specifications; proposed, owner approval pending.  
**Selection basis:** Existing Forgotten Valley floodplain and abandoned-settlement direction; MOD-001 landmark grammar; MOD-007 environmental-story boundaries; P2 model/scene readability and mobile constraints.  
**Execution boundary:** Written specifications only. No meshes, textures, binary assets, Roblox instances, source implementation, tests, Studio execution, imports, publishing or deployment.

## 1. Purpose and scope

Extend Forgotten Valley's residential identity with a coherent kit of partially abandoned, flood-exposed building shells and large domestic salvage forms. The kit fills a structural environment gap between the already-specified skyline landmarks, emergency infrastructure, ranger-station interiors and small environmental-story clusters.

The kit is architectural/set-dressing geometry only. It does not introduce new objectives, resource nodes, pickups, shelter buildables, navigable interiors, hazards, lore revelations or gameplay rules. Any future traversable interior, lootable object or interaction requires a separate approved design and authoritative gameplay contract.

## 2. Shared construction rules

- Preserve the three-value hierarchy: actors and critical cues first, playable space second, background third.
- Primary building silhouettes must remain identifiable at mobile viewing size and in grayscale.
- Keep shell geometry, decorative dressing and collision/navigation geometry separate.
- Do not imply that a window, roof, porch, stair, ladder or breach is traversable unless map geometry separately confirms it.
- Avoid narrow protrusions, loose collision fragments, invisible walls and camera-catching overhangs.
- Flood staining and debris are narrative evidence only; they never encode a live water level or hazard state.
- Use reusable modules and material variants rather than unique high-density meshes for every building.
- No dimensions, part counts, polygon budgets, texture resolutions, LOD distances or placement coordinates are invented here. They remain TBD pending approved scale and technical-art budgets.
- All IDs are proposed descriptive identifiers, not registered production IDs or Roblox asset IDs.

## 3. Asset register

| Proposed ID | Model family | Map scope | Role | Priority |
|---|---|---|---|---|
| VAL-RES-019-A | Small residential shell | ForgottenValley | Far/mid architectural dressing | B1 |
| VAL-RES-019-B | Two-storey residence shell | ForgottenValley | Mid/far skyline and street wall | B1 |
| VAL-RES-019-C | Porch and veranda module | ForgottenValley | Architectural attachment | B1 |
| VAL-RES-019-D | Roofline and storm-damage kit | ForgottenValley | Silhouette variation | B1 |
| VAL-RES-019-E | Flood-exposed domestic salvage | ForgottenValley | Non-interactive set dressing | B1 |
| VAL-RES-019-F | Residential threshold and window kit | ForgottenValley | Non-traversable façade detail | B1 |
| VAL-RES-019-G | Street-edge foundation and retaining wall kit | ForgottenValley | Boundary/architecture dressing | B1 |

## 4. VAL-RES-019-A — Small residential shell

**Purpose:** Establish the scale and visual rhythm of a former settlement without competing with the ranger station or major landmarks.

**Primary silhouette:** Compact single-storey rectangular volume with a pitched roof and one clearly recessed entrance zone.

**Components**
- Main wall shell with large, readable wall planes.
- Separate roof planes and ridge cap.
- Doorway recess with nonfunctional door slab option.
- One or two broad window openings with fixed, non-traversable glazing or boarded variants.
- Foundation skirt with visible flood-stain band.
- Optional detached chimney silhouette, kept low-detail.

**Material direction:** Weathered timber siding, faded paint, damp masonry foundation, dark roof material and restrained rusted fasteners.

**Variants:** Intact-abandoned, storm-worn and partially boarded façade. Variants are visual only and do not imply access, structural health or shelter protection.

**Acceptance:** Reads as a small residence from far and mid range; remains distinct from the ranger station; no opening falsely advertises a traversable route.

## 5. VAL-RES-019-B — Two-storey residence shell

**Purpose:** Create varied street-wall and settlement skyline composition using a larger residential mass.

**Primary silhouette:** Two stacked volumes with an offset upper floor and a simple roofline. Avoid ornate detail that collapses at distance.

**Components**
- Ground-floor shell.
- Upper-floor shell with slight footprint offset.
- Roof assembly with optional dormer-shaped silhouette, permanently closed.
- Broad window-frame modules.
- Exterior trim and downpipe dressing.
- Separate foundation and non-traversable stair silhouette option.

**Readability constraints:** The upper-floor offset must remain visible in grayscale. Window interiors remain dark or abstract; no detailed figures, readable text or false interactable lights.

**Acceptance:** Distinguishable from industrial structures and the ranger station; no roof edge, stair or balcony suggests a usable traversal path unless separately authorized.

## 6. VAL-RES-019-C — Porch and veranda module

**Purpose:** Add recognizable domestic scale cues and break up repeated façade masses.

**Components**
- Porch deck shell.
- Two or more broad support-post variants.
- Roof awning/canopy.
- Simple railing segments with missing-section dressing variants.
- One fixed step silhouette.
- Optional bench-shaped dressing prop, non-interactive.

**Rules:** The porch deck is decorative unless the map's collision/navigation plan explicitly marks it traversable. Rail gaps must not imply a route through a blocked boundary. Do not place the module across an escape corridor, objective approach or spawn.

**Acceptance:** Porch reads clearly at mid distance; support posts do not create excessive visual clutter or collision snag points.

## 7. VAL-RES-019-D — Roofline and storm-damage kit

**Purpose:** Provide controlled variation across residential shells without creating a new building family for every damage pattern.

**Components**
- Intact pitched roof segment.
- Missing-shingle/large-panel visual variant.
- Bent gutter section.
- Broken fascia segment.
- Detached roof debris cluster.
- Broad tarp patch, fixed and non-animated.

**State integrity:** These are static historical damage variants. They do not represent current structural integrity, active storm damage or a live hazard. Any actual hazard state must be separately signaled by authoritative gameplay state.

**Acceptance:** Damage reads from large shape changes, not tiny texture noise. No debris blocks routes or hides a threat silhouette.

## 8. VAL-RES-019-E — Flood-exposed domestic salvage

**Purpose:** Add settlement-specific story texture while remaining clearly separate from resource nodes and pickups.

**Model family**
- Overturned domestic table shell.
- Water-damaged cabinet shell.
- Empty shelving unit.
- Large broken furniture silhouette.
- Bundled, waterlogged household fabric.
- Empty storage trunk with fixed lid.
- Non-readable framed wall-art silhouette.

**Rules:** No salvage item contains resource quantities, item labels, loot affordances, prompt anchors or collectible behavior. Do not reuse the resource-node silhouettes from MOD-005. Keep loose components grouped into stable clusters to reduce part and collision complexity.

**Acceptance:** Every prop reads as inert background dressing; none resembles a wood, scrap, cloth, food, medical or electrical resource node.

## 9. VAL-RES-019-F — Residential threshold and window kit

**Purpose:** Standardize doors and windows across the residential shells without implying access.

**Components**
- Fixed closed door assembly.
- Boarded door assembly.
- Broad fixed window frame.
- Opaque/dirty glazing insert.
- Boarded window insert.
- Sill and lintel modules.

**Rules:** Door/window states are static art variants, not access permissions. Do not create prompts, locks, handles that imply an interaction, interior camera portals or transparent sightlines that reveal hidden player/threat positions. A future functional doorway must be a separately designed, server-authorized map route.

**Acceptance:** Openings remain visually distinct from walkable openings; no decorative state can contradict collision or navigation.

## 10. VAL-RES-019-G — Street-edge foundation and retaining wall kit

**Purpose:** Connect residential shells to the flooded street environment and create readable elevation transitions.

**Components**
- Broad masonry foundation segment.
- Retaining-wall straight section.
- Retaining-wall corner.
- Broken wall-end dressing.
- Large drainage grate shell, fixed.
- Sediment and water-stain material variants.

**Rules:** The grate is not an entrance, drain interaction or hazard trigger. Retaining-wall height and walkability remain map-geometry decisions. Do not use waterline marks as the sole indication of an active flood state.

**Acceptance:** Street edges and building bases read clearly without obscuring route boundaries or creating accidental climb/jump cues.

## 11. Shared assembly and hierarchy

Each eventual model uses the established logical hierarchy:
- **Geometry:** visible shell and material-grouped components.
- **Collision:** omitted for pure dressing or supplied as a simple proxy only where separately approved.
- **Attachments:** none by default; no prompt/effect attachment is created by this batch.
- **Presentation:** optional static decals/material variants only.
- **Metadata:** proposed stable design ID and schema version at the eventual approved data boundary.

No scripts, remotes, gameplay authority, interaction permissions, item IDs, asset paths or server state are embedded in these models.

## 12. Material and aging direction

Reuse the canonical shared material/surface/damage-state library. Suggested applications:
- Painted timber: faded, rain-darkened and locally peeled variants.
- Masonry: damp lower courses, mineral staining and restrained edge wear.
- Roofing: muted weathered panels with large readable damage breaks.
- Glass: opaque, dirty or boarded; avoid reflective surfaces that obscure actors.
- Domestic fabric: broad folds and darkened water exposure, with no tiny high-frequency patterns.
- Salvage metal: restrained oxidation and broad dents.

Do not invent a new global palette. Final color, roughness, emission and texture values remain owned by the material library and later review.

## 13. Dependencies and exclusions

**Dependencies**
- Forgotten Valley approved map blockout and route graph.
- Player camera/FOV and character scale references.
- Shared material and damage-state library.
- Map streaming/LOD classes and approved device performance tiers.
- Existing environmental-story and collision/route authoring rules.

**Explicit exclusions**
- Loot, pickups, resource nodes, crafting recipes or inventory items.
- Enterable interiors, climbable roofs, ladders, stairs or balconies.
- New objectives, hazards, shelters, safe zones or escape routes.
- Active flood simulation or water-level indicators.
- Real-world readable signage, personal data or unapproved lore.
- Paid/cosmetic product claims.

## 14. Acceptance review

- [ ] All seven model families use unique proposed IDs and do not duplicate existing catalog families.
- [ ] Residential silhouettes remain distinct from industrial landmarks and ranger/research facilities.
- [ ] Props cannot be mistaken for resource nodes, pickups, objectives or interactables.
- [ ] Door/window/roof/porch geometry does not falsely imply traversal.
- [ ] Flood damage is not mistaken for a live hazard state.
- [ ] Actor, route, objective, shelter and threat readability remain dominant.
- [ ] Collision is separate from decorative geometry.
- [ ] Mobile, grayscale and low-graphics review variants are specified.
- [ ] Provenance and original-work review will be recorded before any binary asset creation.
- [ ] Technical-art dimensions, LOD and performance budgets remain TBD until approved.
- [ ] Owner approval remains pending.

## 15. Lifecycle status

| Stage | Status |
|---|---|
| Idea / selection | Candidate direction derived from existing map identity |
| Written specification | Complete for this batch |
| Binary mesh/texture creation | Not created |
| Roblox import / asset IDs | None |
| Source integration | None |
| Tests / Studio verification | Not performed |
| Owner approval | Pending |

## Related vault sources

- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Emergency Infrastructure and Evacuation Route Model Batch 013]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Interior Modular Prop and Hardware Model Generation Batch 010]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
