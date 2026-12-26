# AFTERLIFE — 3D Hollow Forest Understory Flora and Forest Floor Model Batch 014

**Date:** 26 December 2026  
**Status:** Vault-only model design specifications; proposed, not production-approved  
**Scope:** Modular vegetation, forest-floor forms and non-interactive natural dressing for The Hollow Forest.  
**Execution boundary:** Written specifications only. No meshes, textures, Roblox instances, scripts, tests, imports or runtime changes created.

## 1. Selection rationale

The Hollow Forest already has canopy silhouettes, major tree/root route frames, stone landmarks, facility identity, Warden territory traces and environmental story clusters. The next useful visual layer is the understory: medium and small natural forms that make the forest feel dense and old while preserving player, threat, route and objective readability.

This batch does not repeat the distant canopy-wall silhouettes or the established fallen-tree/root-arch route frames. It does not add new traversal, concealment, tracking, resource harvesting, hazards or collectible plants.

## 2. Shared foliage construction rules

- Build each family from a strong low-detail silhouette, then add restrained secondary forms.
- Use MAT-ORGANIC, MAT-STONE, MAT-WOOD and MAT-FABRIC only where appropriate, with existing damp, moss seam, broad wear and sediment treatments.
- Keep foliage clumps visually porous. Avoid continuous opaque walls or dense alpha layers.
- Decorative foliage does not change player visibility, Warden visibility, collision, movement, noise, tracking or line of sight.
- Do not place dressing over objective markers, interaction anchors, spawn regions, exits or authored route openings.
- Keep gameplay-relevant ground edges and threat tells readable in grayscale, low brightness and mobile/low-graphics presentation.
- No botanical species canon, real-world ecological claim, numeric dimensions, density budgets, LOD distances or exact placement is fixed here.

## 3. HF-014-A — Understory plant families

### A01 — Broad-leaf understory clump
**Role:** Midground vegetation mass beneath the established canopy.
- Several large leaf planes with clear gaps between leaves.
- Distinct central base and outward leaf rhythm; avoid a flat circular bush silhouette.
- Variants: sparse clump, mature clump, rain-weighted droop.
- Keep the upper profile below nearby player and Warden silhouette zones where those silhouettes are expected.

### A02 — Fern fan cluster
**Role:** Low vegetation to soften forest-floor transitions.
- Reusable central crown with a small number of broad frond forms.
- Create short and tall silhouette variants without changing route clearance.
- Avoid thin frond geometry that creates visual noise or camera clipping.

### A03 — Reed and wet-ground tuft
**Role:** Localized plant group around authored damp ground and drainage edges.
- Small grouped stalks with a readable shared base.
- Use sparingly; do not imply water depth, current, hazard boundary or traversable marsh.
- No animated wind movement required in this model specification.

### A04 — Moss cushion and root-surface growth
**Role:** Surface dressing for stones, roots and sheltered tree bases.
- Broad low cushion forms and thin seam patches as separate reusable pieces.
- Use restrained value contrast so moss does not erase root/stone shape.
- Must not resemble resource nodes, traps, interaction highlights or Warden traces.

### A05 — Sapling pair and young tree cluster
**Role:** Intermediate vertical rhythm between ground plants and established tree trunks.
- One slim sapling, one forked sapling and a small paired cluster.
- Clear trunk/branch silhouette with sparse leaf masses.
- Decorative only; do not create a new blocking boundary or hidden player pocket.

### A06 — Thornless bramble mound
**Role:** Irregular low vegetation for visual texture at forest margins.
- Broad tangled branch masses with a controlled outer contour.
- No sharp protrusions, snagging geometry or implied damage.
- Keep the interior visually open enough that it cannot become a false hiding-volume promise.

## 4. HF-014-B — Forest-floor and root dressing

### B01 — Leaf-litter patch set
**Role:** Ground-surface variation beneath trees and along established paths.
- Broad irregular patch meshes with sparse leaf clusters.
- Three visual densities: edge scatter, sheltered patch and broad forest-floor patch.
- No sound/noise gameplay, slippery physics or tracking effect is implied.

### B02 — Exposed root plate
**Role:** Natural ground transition around large established trees.
- Broad root lobes radiating from a simplified trunk-base mass.
- Separate root surface dressing from the ground collision mesh.
- Keep roots outside route clearance unless the map already defines the ground contour.

### B03 — Root-and-stone pocket
**Role:** Compact natural composition at the base of a slope or tree.
- One large root arc, two or three rounded stone forms and restrained moss seams.
- Avoid creating a doorway, crawlspace, nest, safe zone or traversable tunnel silhouette.

### B04 — Fallen branch bundle
**Role:** Small forest-floor storytelling cluster.
- One primary branch with a few secondary limbs, simplified break ends and sparse leaf remnants.
- Place at authored perimeter locations, not in required paths.
- Must not read as a collectible wood node or a Warden territory trace.

### B05 — Damp soil and sediment mound
**Role:** Broad ground-form variation near roots and stones.
- Low smooth mounds with restrained layered edges.
- Keep shape language distinct from resource piles and hazard telegraphs.
- No unstable-ground or movement modifier is implied.

### B06 — Forest floor stone scatter
**Role:** Natural transition between leaf litter, exposed soil and larger rock forms.
- A small reusable set of rounded and angular stones.
- Prefer grouped silhouettes over many individual tiny pieces.
- Avoid high-contrast placement that resembles pickups or objective breadcrumbs.

## 5. HF-014-C — Tree-base and understory transition modules

### C01 — Mossy trunk-foot module
**Role:** Connect existing trunk models to forest-floor dressing.
- Broad trunk flare, exposed roots and limited moss seam pieces.
- Separate trunk geometry from optional moss overlays.
- No new large-tree silhouette is introduced.

### C02 — Bark-fall slab cluster
**Role:** Local environmental storytelling around mature trees.
- Two or three broad bark slabs with simplified layered edges.
- Surface reads as fallen bark, not metal scrap, wood resource or debris hazard.
- Keep placement sparse and nonblocking.

### C03 — Hollow stump dressing
**Role:** Low natural landmark and forest-age cue.
- Wide stump shell, readable cut surface and dark central recess.
- Recess is shallow visual dressing only; no collectible cavity, crawl opening or hiding mechanic.
- Variants: weathered cut, moss-edged and split rim.

### C04 — Root bridge silhouette dressing
**Role:** Visual connection between existing root forms on non-traversable ground edges.
- Two large root arcs and one secondary root crossing as a single authored composition.
- Must be placed outside the playable route unless separately designed and approved as traversal geometry.
- Do not imply climbing, vaulting or crossing.

### C05 — Understory depth clump
**Role:** Mid-distance vegetation layer that creates depth without occluding play.
- Reusable low/mid plant mass with visible negative-space windows.
- Pair with background canopy only after checking player/Warden contrast.
- A distant silhouette variant may simplify leaf masses but must not become an opaque wall.

## 6. HF-014-D — Non-interactive natural storytelling props

### D01 — Weathered trail marker remnant
**Role:** Static story dressing suggesting former woodland navigation.
- Broken post, faded blank plate and optional cloth remnant.
- No readable route direction or active navigation semantics unless separately approved.
- Distinct from the existing forest-edge trail sign family.

### D02 — Empty field planter and root intrusion
**Role:** Research-facility perimeter storytelling.
- Simple abandoned planter shell with roots overtaking one edge.
- No harvestable plant, seed, recipe or resource affordance.
- Keep away from objective interaction surfaces.

### D03 — Fallen canopy limb
**Role:** Large natural story element placed outside the authored route envelope.
- One broad limb with a few simplified branch stubs and restrained leaf remnants.
- Must not read as the existing fallen-tree route frame or a traversable log.
- No new collision, cover or obstruction behavior is implied.

### D04 — Rain-caught leaf and debris pocket
**Role:** Small sheltered accumulation near rocks, walls and tree roots.
- Broad leaf shapes, a few paper-like natural fragments and subtle sediment.
- Dressing-only, non-collectible and non-interactive.
- Avoid bright fragments or repeated shapes that resemble evidence pickups.

## 7. Model-to-material and variant matrix

| Family | Primary material | Surface treatments | Variant discipline |
|---|---|---|---|
| Understory plants | Organic | Damp, broad value variation | Silhouette/density only; no gameplay concealment |
| Forest floor | Organic, stone, wood | Moss seam, sediment, dust/pollen | Ground appearance only; no physics implication |
| Tree-base transitions | Organic, wood, stone | Damp bark, broad wear, moss seam | Must remain distinct from route frames |
| Story dressing | Organic, wood, paper/fabric accents | Weathering, fray, sediment | Static/non-interactive by default |

## 8. Assembly and naming conventions

- Proposed family IDs: HF014_A01 through HF014_D04.
- Keep plant crowns, stems, roots, ground patches and optional surface overlays as separable authored components where reuse benefits the catalog.
- A grouped dressing prefab must retain a stable identity and map-scope label.
- Do not create invisible collision or gameplay volumes as part of a foliage model.
- Any future functional promotion of a plant/prop requires a separate catalog record, approved gameplay contract and server-owned state.

## 9. Readability and performance acceptance checklist

- [ ] Every family remains identifiable after removal of small surface detail.
- [ ] Player and Warden silhouettes remain separable against each vegetation layer.
- [ ] Route openings, objective markers, interaction anchors and exits remain unobstructed.
- [ ] No foliage arrangement creates an implied concealment or tracking advantage.
- [ ] No plant or debris prop resembles a resource node, pickup, trap or hazard cue.
- [ ] Grayscale, low-brightness, mobile and low-graphics fallbacks preserve the same route information.
- [ ] Transparent foliage layers and tiny repeated parts are kept to a minimum.
- [ ] Ground dressing does not imply collision, slippery physics, noise or traversal.
- [ ] Material usage matches the shared surface library.
- [ ] Exact dimensions, density, placement, LOD and budgets remain pending approval.

## 10. Deferred decisions

- Canonical plant species, ecological lore and final map vegetation palette.
- Exact foliage density, placement coordinates and streaming regions.
- Collision, line-of-sight, concealment and navigation behavior.
- Wind animation, particles, audio and environmental interaction.
- Mesh/part counts, texture resolution, LOD distances and device budgets.
- Which optional dressing variants ship in the first release.

## 11. Status

- [x] Understory plant families specified.
- [x] Forest-floor and root dressing specified.
- [x] Tree-base transition modules specified without duplicating major route frames.
- [x] Non-interactive natural storytelling props specified.
- [ ] Owner approval and map placement review.
- [ ] Technical-art scale, collision and streaming contracts approved.
- [ ] Production asset creation explicitly authorized.
- [ ] Mobile/accessibility/performance validation completed.

**This batch contains written model design specifications, not generated mesh or production asset files.**
