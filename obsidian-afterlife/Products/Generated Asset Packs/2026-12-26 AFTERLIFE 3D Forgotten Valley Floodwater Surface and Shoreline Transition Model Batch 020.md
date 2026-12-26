# AFTERLIFE — 3D Forgotten Valley Floodwater Surface and Shoreline Transition Model Batch 020

**Date:** 26 December 2026  
**Batch:** 020  
**Status:** Vault-only model specifications; proposed, owner approval pending.  
**Selection basis:** Continue the Forgotten Valley environment kit after Batch 013 emergency infrastructure, Batch 016 mountain evacuation vista and Batch 019 flooded residential shells. Focus on the missing visual transitions between water, land, built edges and static debris.  
**Execution boundary:** Written specifications only. No meshes, textures, binary assets, Roblox instances, source implementation, tests, Studio execution, imports, publishing or deployment.

## 1. Purpose

Create a reusable visual kit that makes the flooded Valley feel like one coherent place instead of separate buildings placed beside a flat water plane. The kit covers shoreline silhouettes, water-to-ground transitions, broad floating debris and static flood residue.

The pack is strictly environmental presentation. It does not define water simulation, current flow, swimming, drowning, buoyancy, damage, resource collection, navigation, map boundaries or traversal. Those remain separate gameplay and map-authoring decisions.

## 2. Shared design rules

- Preserve the established three-value hierarchy: actors and critical cues first, playable routes second, background dressing third.
- Water must not camouflage survivors, the Warden, objective props, interaction prompts or escape-route edges.
- Use large readable forms and restrained surface variation; avoid dense high-frequency ripples, tiny debris and excessive transparency.
- Keep water surface, shoreline shell, decorative debris and collision/navigation geometry separate.
- Static waterline stains are historical environmental storytelling only. They never communicate current water depth, hazard status or safe/unsafe state.
- Floating-looking props are static visual dressing unless a separately approved simulation contract exists.
- Do not imply that a submerged object is collectible, usable, climbable or buoyant.
- Reuse the shared material and surface library. Do not invent a competing global palette.
- Exact dimensions, texture resolution, LOD distances, part counts, physics settings and performance budgets remain TBD pending approved technical-art constraints.
- All identifiers below are proposed design IDs, not registered production IDs or Roblox asset IDs.

## 3. Asset register

| Proposed ID | Model family | Map scope | Role | Priority |
|---|---|---|---|---|
| VAL-WTR-020-A | Shoreline transition modules | ForgottenValley | Water/ground visual boundary | A2 |
| VAL-WTR-020-B | Flooded street edge kit | ForgottenValley | Static environmental dressing | A2 |
| VAL-WTR-020-C | Broad floating debris clusters | ForgottenValley | Non-interactive dressing | B1 |
| VAL-WTR-020-D | Waterlogged vegetation clusters | ForgottenValley | Shoreline dressing | B1 |
| VAL-WTR-020-E | Flood residue and sediment decal set | ForgottenValley | Static surface storytelling | B1 |
| VAL-WTR-020-F | Water-surface breakup plates | ForgottenValley | Visual surface variation | B1 |
| VAL-WTR-020-G | Drainage and culvert exterior shells | ForgottenValley | Architectural dressing | B1 |

## 4. VAL-WTR-020-A — Shoreline transition modules

**Purpose:** Make the boundary between flooded ground and exposed land visually coherent at coves, road cuts, building edges and natural banks.

**Model family**
- Broad shallow-bank transition.
- Stepped stone-and-silt edge.
- Muddy timber-bank transition.
- Broken concrete edge.
- Low rock-and-reed transition.
- Small exposed-ground island rim.

**Construction**
- Separate ground substrate from water presentation surface.
- Use broad geometry changes to communicate the shoreline contour.
- Keep the water-facing edge visually clean enough to read at mobile distance.
- Provide mirrored and rotated variants only where they do not create visible tiling repetition.
- Keep all collision and route boundaries outside the decorative shell.

**Acceptance**
- Water/ground boundary remains readable in grayscale and low graphics.
- The edge does not appear to be a ledge, climb prompt or guaranteed safe route.
- No decorative piece narrows a validated player route or hides an actor.

## 5. VAL-WTR-020-B — Flooded street edge kit

**Purpose:** Extend the visual language of flooded streets around the residential shells and emergency infrastructure.

**Model family**
- Broken asphalt lip with sediment buildup.
- Submerged curb segment with visible upper edge.
- Roadside gravel and silt fan.
- Damaged sidewalk corner.
- Flooded driveway threshold shell.
- Broad storm-drain surround.

**Rules**
- These models do not establish road height, water depth or walkability.
- A submerged curb must not be the only route boundary cue.
- Keep road markings abstract or fictional; no real municipal identifiers or legible personal data.
- Drain openings are closed visual surfaces, not entrances or interaction points.

**Acceptance**
- Street edges remain distinct from open water.
- No prop creates an accidental jump, climb or traversal affordance.
- Decorative marks do not resemble objective, resource or hazard indicators.

## 6. VAL-WTR-020-C — Broad floating debris clusters

**Purpose:** Add scale and environmental history to the flooded settlement without turning debris into gameplay objects.

**Model family**
- Joined timber plank cluster.
- Empty overturned crate shell.
- Broad branch-and-leaf raft silhouette.
- Damaged barrel shell, closed and empty.
- Large broken fence panel.
- Bundled waterlogged household material.

**Presentation**
- Each cluster is a single grouped visual unit where practical.
- Use a small number of large shapes rather than many loose fragments.
- Provide a subdued and a high-contrast silhouette variant for lighting review.
- Keep clusters outside route clearance, objective approaches, spawn areas and likely actor silhouettes.

**Rules**
- No physics, bobbing, drift, pickup, inventory identity, resource yield or prompt anchor is implied.
- Do not use resource-node silhouettes or the approved pickup outline grammar.
- Do not position debris to suggest a traversable bridge or stepping-stone route.

**Acceptance**
- Every cluster reads as inert environmental dressing.
- No cluster is mistaken for wood, scrap, fuel, food, medical or electrical resources.
- Static presentation remains legible without particle effects or motion.

## 7. VAL-WTR-020-D — Waterlogged vegetation clusters

**Purpose:** Break up long shoreline runs and visually connect the flooded Valley to its surrounding wetland ecology.

**Model family**
- Broad reed-bed clump.
- Low marsh-grass island.
- Root-exposed bank shrub.
- Sparse floating-leaf surface cluster.
- Fallen branch with attached vegetation.
- Small willow-like shoreline silhouette.

**Rules**
- Vegetation is not a concealment or stealth guarantee.
- Do not use dense opaque clumps to create unreviewed hiding places or occlusion.
- Keep leaf cards and thin stems conservative for mobile rendering.
- Plant placement must not obscure objective props, routes, prompts or threat telegraphs.
- No procedural growth or wind simulation is specified.

**Acceptance**
- Large plant masses remain readable at target camera distance.
- Low-graphics fallback preserves the shoreline silhouette.
- Vegetation does not create false collision or navigable boundaries.

## 8. VAL-WTR-020-E — Flood residue and sediment decal set

**Purpose:** Provide consistent evidence of historical flooding across building bases, walls, road edges and fixed props.

**Decal family**
- Broad horizontal water-stain band.
- Irregular sediment tide mark.
- Mud splash cluster.
- Mineral residue patch.
- Faded algae-like edge stain.
- Water-damaged paint boundary.

**Rules**
- Decals are static art and must not be treated as a live water-level meter.
- Avoid precise numeric marks, dates, coordinates or claims about current conditions.
- Use restrained opacity and broad shapes; avoid visual noise on surfaces near actors.
- Keep decal variants consistent with the shared aging and damage-state library.

**Acceptance**
- Stains read as past exposure rather than active hazard status.
- Surface variation remains subordinate to actor and interaction readability.
- No decal resembles a route arrow, objective marker or resource icon.

## 9. VAL-WTR-020-F — Water-surface breakup plates

**Purpose:** Reduce the appearance of a single uninterrupted flat plane while preserving a calm, readable water surface.

**Visual family**
- Broad low-contrast reflection breakup.
- Soft shoreline ripple patch.
- Muted wake-shaped surface mark, static only.
- Subtle dark-water patch.
- Sparse floating-leaf grouping.
- Reflected-light region mask.

**Rules**
- This is a visual material/texture brief, not a water shader implementation.
- Do not create animated flow, current direction, buoyancy, wave force or gameplay-affecting transparency.
- Avoid mirror-like reflections that hide characters or produce distracting highlights.
- Do not encode danger, depth or route direction through color alone.
- Any future animated surface must have a reduced-effects fallback with equivalent gameplay information.

**Acceptance**
- Surface detail does not reduce character contrast.
- The water remains visually calm enough for threat and route reading.
- Low graphics and reduced-effects conditions retain the same gameplay meaning.

## 10. VAL-WTR-020-G — Drainage and culvert exterior shells

**Purpose:** Add believable flood infrastructure at road edges and settlement transitions.

**Model family**
- Closed concrete culvert mouth.
- Broad storm-drain grate shell.
- Retaining-wall outlet surround.
- Broken drainage-channel segment.
- Embankment pipe exterior.
- Sediment fan at outlet base.

**Rules**
- Every opening is visually closed or backed by an opaque surface unless a separately approved map route exists.
- No model implies a crawlspace, shortcut, loot cache, interaction or water hazard.
- Keep grate geometry broad and simple; avoid small collision gaps.
- Do not use a drain as a hidden threat entrance or player escape route.

**Acceptance**
- Drainage props read as infrastructure dressing, not interactables.
- Openings do not contradict collision or navigation data.
- Geometry remains simple and does not create snag points.

## 11. Assembly and metadata convention

Each eventual model follows the existing logical hierarchy:

- **Geometry:** visible shell and material-grouped components.
- **Collision:** omitted for pure dressing; simple proxy only when separately approved.
- **Attachments:** none by default.
- **Presentation:** static material/decal variants only.
- **Metadata:** proposed design ID and schema version at the eventual approved data boundary.

No scripts, remotes, gameplay authority, physics controllers, interaction permissions, item IDs or server state are embedded in these models.

## 12. Material direction

Use existing shared surface families:
- Wet stone and concrete for banks and street edges.
- Weathered timber for debris and old shoreline structures.
- Oxidized metal for fixed drainage hardware.
- Mud, silt and damp earth for transition surfaces.
- Restrained vegetation materials for reeds and marsh plants.
- Muted water surface materials with controlled reflectivity.

Final color, roughness, transparency, emission and texture values remain owned by the shared material library and later review. No new global palette is introduced.

## 13. Dependencies

- Forgotten Valley approved map blockout and route graph.
- Existing residential-shell and emergency-infrastructure model batches.
- Shared material, decal and damage-state libraries.
- Player camera/FOV and character-scale references.
- Streaming, LOD and target-device performance classes.
- Map collision/navigation and visual-occlusion review.

## 14. Explicit exclusions

- Water physics, swimming, drowning, damage or movement modifiers.
- Dynamic water-level or current simulation.
- Collectibles, resources, pickups, loot or crafting ingredients.
- New objectives, hazards, shelters, safe zones or escape routes.
- Traversable culverts, drains, bridges or floating platforms.
- Runtime scripts, remotes, source implementation or client effects.
- Paid cosmetics or gameplay advantages.
- Real-world readable signage, personal information or unapproved lore.

## 15. Acceptance review

- [ ] Shoreline transitions remain readable on mobile and in grayscale.
- [ ] Water surface never obscures actors, objectives, threat tells or route edges.
- [ ] Static flood residue is not mistaken for live hazard information.
- [ ] Debris cannot be mistaken for resource nodes or pickups.
- [ ] Vegetation does not create unreviewed hiding or occlusion geometry.
- [ ] Drainage openings do not imply traversability or interaction.
- [ ] Decorative geometry is separate from collision/navigation geometry.
- [ ] Low-graphics and reduced-effects variants preserve gameplay meaning.
- [ ] Model families reuse shared materials and do not duplicate existing kits.
- [ ] Original-work provenance will be recorded before binary asset creation.
- [ ] Technical-art dimensions, LOD and performance budgets remain TBD.
- [ ] Owner approval remains pending.

## 16. Lifecycle truth

| Stage | Status |
|---|---|
| Idea / selection | Candidate direction derived from existing Forgotten Valley identity |
| Written specification | Complete for this batch |
| Binary mesh/texture creation | Not created |
| Roblox import / asset IDs | None |
| Source integration | None |
| Tests / Studio verification | Not performed |
| Owner approval | Pending |

## Related vault sources

- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Emergency Infrastructure and Evacuation Route Model Batch 013]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Mountain Evacuation Vista Terrain and Skyline Model Batch 016]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Flooded Residential Shells and Domestic Salvage Model Batch 019]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
