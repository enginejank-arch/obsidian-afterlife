# AFTERLIFE — 3D Resource, Crafting & Survivor Equipment Model Generation Batch 007

**Date:** 2026-12-26  
**Status:** Design-only model specification  
**Scope:** Resource-node visual families, collectible material presentation, crafting-station shells, and survivor equipment silhouettes.  
**Authority:** Existing ResourceService, InventoryService, CraftingService, ShelterService contracts and Map Manifest / Objective Graph design.  
**Production state:** No meshes, textures, Roblox instances, imports, scripts, item definitions, recipes, node manifests, or tests are created by this document.

---

## 0. Batch decision

Prioritize a coherent, readable world-interaction visual language before expanding into one-off props. The strongest next model family is a **modular field-work ecosystem**: resource nodes visibly belong to their environment; collectible materials remain legible when dropped or carried; crafting stations communicate their broad purpose without promising an unapproved recipe; and survivor equipment reads clearly at Roblox gameplay distance.

The source contracts establish inventory categories (Wood, Scrap, Metal, Cloth, Food, Medical Supplies, Electrical Components, Map-Specific Materials, Tools, Equipment, Consumables and Quest Items), but they do not define a complete ItemId catalog, exact resource-node catalog, station catalog, recipe list, tool requirements, or equipment abilities. Therefore this batch specifies visual archetypes and interchangeable shells, not new gameplay content. The named inventory categories below are category-level visual references only, not approved item IDs or spawn promises.

## 1. Shared visual and technical standards

### 1.1 Scale and readability
- Author a consistent human-scale reference using the approved Roblox character rig once that rig is supplied by the project; do not invent final stud dimensions here.
- Establish three read distances: close interaction, ordinary traversal, and distant silhouette. The primary interaction cue must remain readable at ordinary traversal distance.
- Favor broad silhouette, material contrast, and a small number of large forms over tiny bolts, labels, or dense surface noise.
- Keep collectible silhouettes distinct from fixed environmental dressing. A collectible must not be mistaken for a decorative duplicate.
- Avoid color-only identification. Use shape, surface treatment, icon/text support in the eventual UI, and optional nonessential highlights.
- Mobile quality tier may reduce micro-detail, secondary debris, and material complexity; it must preserve silhouette, interaction readability and accessibility contrast.

### 1.2 Modular construction
- Build reusable primary forms, attachment points and trim sets. Variants should be assembled from shared parts rather than independently sculpted near-duplicates.
- Keep collision intent separate from visual geometry. Collision should be simple, stable and appropriate to the interaction footprint.
- Keep pivot/origin conventions consistent within each family; define final coordinates only when the project asset conventions are confirmed.
- Use material IDs/slots consistently so environment art can recolor or weather variants without changing gameplay identity.
- Do not embed scripts, prompts, server state, asset IDs, item quantities, costs, or authoritative interaction logic in a model.

### 1.3 State presentation
- ResourceService owns node availability and collection state. InventoryService owns item quantities. CraftingService owns recipe transactions. ShelterService owns structure placement and condition.
- Visual state must be driven by authoritative system snapshots through a future approved presentation layer. A mesh must never infer or decide gameplay state.
- State variants are presentation options only: Available, Claimed, Depleted, Respawning and Disabled for nodes; Ready/used/maintenance presentation for stations only if a future station contract defines those states.
- No free-floating glow, loot beam, rarity color, or reward animation is implied by this batch.

---

## 2. Resource-node model families

### RN3D-001 — Timber source family
**Purpose:** Represent a harvestable wood source with a strong natural silhouette.  
**Visual kit:** Fallen trunk, cut-end variation, branch mass, restrained bark breakup, optional stump counterpart, and a separate collectible interaction marker socket.  
**Variants:** Intact/available; visibly harvested/depleted; respawn-ready dressing. These are alternate art states, not node logic.  
**Readability:** Large trunk profile and cut-face contrast; avoid tiny branch clutter around the interaction point.  
**Collision:** Simplified trunk hull; branches may be non-colliding unless the approved map collision standard says otherwise.  
**Map fit:** Natural forest and damaged residential-edge dressing can share the base kit with different dressing/material sets. Do not assign a specific map spawn region or node count.

### RN3D-002 — Salvage pile family
**Purpose:** Visualize a source of generic Scrap or Metal category materials without defining their exact ItemIds or yield.  
**Visual kit:** Layered sheet fragments, bent frame pieces, cable loops, compact hardware masses, and a stable readable base silhouette.  
**Variants:** Mixed salvage, sheet-dominant, frame-dominant, and compact industrial salvage.  
**Rules:** Do not make hazardous or sharp protrusions part of the collision hull. Do not imply that every visible component is separately collectible.  
**Map fit:** Utility/civic ruins and research-facility service areas can share the core geometry with different surface finishes.

### RN3D-003 — Electrical salvage source
**Purpose:** Communicate an electrical-components resource source in utility or facility dressing.  
**Visual kit:** Decommissioned equipment cabinet, cable harness, removable panel shapes, insulated connector bundles, and a readable service face.  
**Variants:** Weather-exposed utility version and cleaner institutional/facility version.  
**Rules:** No live sparking, dangerous exposed-contact gameplay, or power-restoration function is implied. Electrical Components is an InventoryService category; exact item definitions and collection rules remain unapproved.

### RN3D-004 — Fabric and supply cache source
**Purpose:** Present Cloth and general supply discovery as a distinct source silhouette.  
**Visual kit:** Folded fabric bundles, strapped crate/bag shell, tarp-wrapped cache, and optional shelf/container counterpart.  
**Variants:** Dry/stored, weathered/exposed, and disturbed/partially emptied dressing.  
**Rules:** The model does not establish whether Cloth, Food, Medical Supplies or another category is inside. Contents are resolved by a future approved node definition and server snapshot.

### RN3D-005 — Map-specific material source shell
**Purpose:** Provide a controlled visual slot for future map-specific materials without inventing material lore or item definitions.  
**Visual kit:** Neutral source plinth/container/organic mass with replaceable surface module and category-neutral collectible marker socket.  
**Variants:** Environment-specific outer shell only after the relevant manifest/catalog approves a material family.  
**Rules:** Do not create a named mineral, plant, research sample, relic, fuel, or rare resource from this placeholder. Keep the base kit visibly unfinished until an actual catalog entry exists.

---

## 3. Collectible material presentation kits

### MAT3D-001 — Wood bundle
A compact stack or strapped bundle with a recognizable grain/cut-end cue. Distinct from a full timber node. Optional carried prop and world pickup presentation share a consistent silhouette language. No quantity is encoded in geometry.

### MAT3D-002 — Scrap bundle
A safe, compact bundle of bent sheet and frame fragments. Keep sharp details visual-only and contained within a simple collision envelope. Avoid an identical silhouette to Metal bundle.

### MAT3D-003 — Metal stock bundle
A tidy group of rods, plates or standardized stock pieces, visually cleaner and more regular than mixed Scrap. This is a category-level visual distinction, not a promise that the inventory catalog contains separate stock ItemIds.

### MAT3D-004 — Cloth roll/bundle
Folded or rolled fabric with broad weave and seam cues. Use restrained color variation and strong volume separation so it remains visible in dark or wet scenes.

### MAT3D-005 — Food supply container
A sealed or covered ration/supply container. Do not depict a specific food type, spoilage rule, nutrition value, healing effect, or consumable behavior.

### MAT3D-006 — Medical supply case
A compact, clearly identifiable case using a cross/medical motif only if the project's approved iconography permits it. No medication branding, treatment promise, healing amount, or use animation is defined.

### MAT3D-007 — Electrical components case
A robust case with connector/cable cues and a distinctive rectangular silhouette. It must not be confused with the medical case at small screen size.

### MAT3D-008 — Quest/evidence container shell
A neutral document/sample container for future map-specific evidence or quest items. Contents, narrative, item ID and objective linkage remain undefined until authored in the catalog/manifest.

**Shared material kit requirements**
- Each category-level presentation needs a world pickup pose, optional carried pose, and inventory-icon camera framing brief.
- Use one primary silhouette cue and one secondary material cue per family.
- Provide a neutral lighting preview and a low-light preview; no color-only recognition.
- Do not encode stack quantity by visible bundle count unless a future approved UI rule explicitly maps the two.
- Do not attach objective completion, reward, rarity, or ownership logic to a prop.

---

## 4. Crafting-station model families

The CraftingService contract requires a server-authored recipe to declare a required station/tag, region, interaction range, allowed phases/roles and version. It does not currently provide an approved station catalog. Accordingly, these are **station-shell candidates**, not registered stations or functional gameplay objects.

### CST3D-001 — General field workbench shell
**Visual role:** Broad, neutral work surface for future recipes that explicitly reference a general station tag.  
**Kit:** Table frame, top surface, lower storage shelf, tool-hanging rail, replaceable side panel and optional weather cover.  
**Presentation:** Clear working face and uncluttered approach side.  
**Do not imply:** Any recipe, crafting speed, station capacity, upgrade, or automatic output.

### CST3D-002 — Utility service bench shell
**Visual role:** Industrial/electrical maintenance presentation for future map-authorized station use.  
**Kit:** Heavy bench, enclosed service panel, cable routing, protected component trays and status-light sockets (unlit by default).  
**Do not imply:** It restores power, repairs the map generator, or accepts a particular item until a recipe and objective definition say so.

### CST3D-003 — Research work surface shell
**Visual role:** Facility-themed work surface for future map-specific station definitions.  
**Kit:** Cleanable bench, modular storage, document/sample tray, equipment mount and replaceable backboard.  
**Do not imply:** A laboratory minigame, research unlock, extraction function, or named research recipe.

### CST3D-004 — Shelter assembly surface shell
**Visual role:** A staging surface that visually supports the shelter-building fantasy.  
**Kit:** Fold-out work surface, modular component rack, kit staging bay and simple alignment marks.  
**Critical boundary:** CraftingService produces a server-defined BuildableKit item; ShelterService validates and commits placement, consuming exactly one matching kit. The station must not visually suggest that a structure is placed merely by crafting at the bench, and it must not charge raw ingredients again during placement.

**Station-family rules**
- Station shells are inert art until an approved station definition, recipe catalog entry and server-owned interaction marker exist.
- Keep interaction face, approach clearance and likely camera framing readable, but exact footprints/ranges remain TBD.
- Do not add ProximityPrompts, scripts, recipe screens, or client-controlled station tags to the model.
- Any active/inactive indicator is decorative until driven by an approved authoritative snapshot.

---

## 5. Survivor equipment model families

InventoryService supports Tools and Equipment categories but does not define an equipment catalog or effects. The following are nonfunctional visual families. No combat, traversal, protection, healing, carrying-capacity or objective advantage is granted by appearance.

### EQ3D-001 — Utility hand-tool silhouette family
**Visuals:** Small hand-tool silhouettes with distinct head/handle profiles; shared grip scale and attachment conventions.  
**Use:** Inventory icon, carried prop and optional world dressing.  
**Boundary:** No specific tool requirement is assigned to a ResourceService node. RequiredTool remains a server-owned definition field.

### EQ3D-002 — Field pack family
**Visuals:** Compact day pack, utility pack and weather cover variants with clear silhouette differences.  
**Use:** Survivor character dressing and optional inventory presentation.  
**Boundary:** Pack size does not change inventory weight capacity, slots, speed, protection or item quantity.

### EQ3D-003 — Communications carry case
**Visuals:** Portable case/radio shell with antenna and control-face variations.  
**Use:** Emergency-equipment presentation and future map dressing.  
**Boundary:** Does not restore communications, transmit information, reveal player locations, or satisfy an objective without a registered item/interaction definition.

### EQ3D-004 — Protective clothing accessory set
**Visuals:** Gloves, simple eye protection, rain layer and workwear add-ons, designed as cosmetic character accessories with consistent attachment points.  
**Boundary:** No armor, hazard resistance, temperature protection, stealth, or gameplay stat change.

### EQ3D-005 — Medical carry pouch
**Visuals:** Compact pouch/case attachment with readable medical identity.  
**Boundary:** Does not heal, revive, increase medical capacity, or imply an approved consumable.

### EQ3D-006 — Objective equipment case
**Visuals:** Neutral rugged case with configurable label plate and sealed/unsealed art states.  
**Boundary:** No specific extraction device, vehicle component, facility key, or objective payload is defined. In particular, Hollow Forest's extraction mechanism remains undecided.

---

## 6. Cross-family integration and asset handoff

| Visual family | Authoritative owner | Required future data before gameplay binding |
|---|---|---|
| Resource node | ResourceService | ResourceId, ItemId, MapId, NodeType, SpawnRegionId, counts/policy, tool and definition version |
| Collectible material | InventoryService | Approved ItemId, category, stack/weight/icon/description/metadata |
| Crafting station | CraftingService + map context | Station ID/tag, server-owned marker, approved recipe catalog references, phase/role/range |
| Survivor equipment | InventoryService plus relevant effect owner | Approved ItemId and explicit use/effect contract, if functional |
| Buildable kit / shelter | CraftingService then ShelterService | Recipe output BuildableKit ID, BuildableId definition, map region/placement policy |

### Required future model package per asset
1. Primary mesh and named modular subparts.
2. Simplified collision proxy or documented non-collision intent.
3. Pivot/origin note and attachment socket list.
4. Material-slot list with neutral and map-variant examples.
5. Available/depleted/damaged/used presentation variants only where the owning service has that state.
6. Close, traversal-distance and low-light readability review.
7. Mobile reduced-detail review that preserves gameplay cues.
8. LOD guidance based on actual project performance budgets, which remain TBD.
9. Stable proposed asset key, explicitly not a live Roblox asset ID.
10. Traceability to the source contract and eventual approved manifest/catalog entry.

---

## 7. Acceptance checklist

- [ ] Every visual archetype is traceable to an existing service category or explicitly marked as a neutral shell.
- [ ] No unapproved ItemId, ResourceId, RecipeId, BuildableId, StationId, marker ID, spawn coordinate or numeric balance value is invented.
- [ ] Resource node art cannot override ResourceService state or grant items.
- [ ] Material props cannot define inventory quantity, ownership or item effects.
- [ ] Crafting station shells do not imply recipes or automatic crafting.
- [ ] BuildableKit-to-ShelterService handoff remains intact; no double charging is implied.
- [ ] Equipment is cosmetic/nonfunctional unless a later approved contract defines its effect.
- [ ] Hollow Forest extraction fiction remains unresolved.
- [ ] Collision, approach clearance, mobile readability and low-light readability are documented.
- [ ] Asset keys remain proposals and are not mistaken for production IDs.

## 8. Source alignment

- `API Contracts/ResourceService - API Contract.md` — resource definitions, node states, collection transaction, respawn and server authority.
- `API Contracts/InventoryService - API Contract.md` — supported item categories, item definitions, inventory ownership and atomic transaction boundary.
- `API Contracts/CraftingService - API Contract.md` — server-authored recipe schema, station requirements, craft transaction and BuildableKit output.
- `API Contracts/ShelterService - API Contract.md` — placement, structure ownership, repair and protection boundaries.
- `Architecture/Map Manifest and Objective Graph Design.md` — map regions, resource/shelter region configuration, objective graph and unresolved map-specific content.

The source contracts are proposed designs, not proof of implemented services or approved runtime catalogs.

## 9. Status ledger

- [x] Resource-node visual archetypes specified.
- [x] Inventory-category material presentation families specified.
- [x] Crafting-station shells specified as unregistered candidates.
- [x] Survivor equipment silhouettes specified as nonfunctional visuals.
- [x] Service ownership and transaction boundaries preserved.
- [ ] Exact item/resource/station/equipment catalogs approved.
- [ ] Map node and station markers authored in versioned manifests.
- [ ] Asset dimensions, pivots, collision and LOD budgets approved.
- [ ] Meshes authored.
- [ ] Roblox imports and asset hierarchy created.
- [ ] Studio validation, performance review and gameplay tests authorized and completed.
- [ ] Owner approval and production release.

**Final boundary:** This batch is a design specification only. It creates no meshes, Roblox assets, item definitions, recipes, station interactions, resource spawns or gameplay implementation.
