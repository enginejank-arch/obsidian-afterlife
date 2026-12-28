# Five-Map Catalog and Manifest Projection Parity Research Delta

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Scope:** Game-repository YAML maps, Luau MapManifestCatalog, MapManifestCompiler, MapLoader and canonical Afterlife vault shared item/buildable/recipe catalog  
**Status:** Static cross-repository source comparison; no code generation, migration, tests or runtime execution performed  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

The current five-map work has **three non-identical content representations**:
1. Five game-repository YAML map manifests, including eleven numbered Survivor spawn IDs per map and item names using `MAT_*`, `SUPPLY_*`, `TOOL_*`, `KIT_*` and selected `ITEM_*`.
2. A Luau `MapManifestCatalog.lua` projection consumed by the typed MapManifestCompiler. It still contains only two named A/B Survivor spawn candidates per map and several `ITEM_*` names.
3. The canonical Obsidian vault catalog, which separates inventory `ItemId`, consumed placement `KitItemId`, world `BuildableId` and `RecipeId`.

These are not yet proven equivalent. The compiler compiles the Luau projection; it does not parse the YAML. The current compiler only validates that `SurvivorSpawnCandidates` is a non-empty, unique, dense array. It does not enforce exactly eleven candidates. The loader separately checks for eleven direct spawn BaseParts in the Roblox template, but the inspected path does not compare the template marker IDs against the compiled candidate list.

**This is a blocking content integrity issue.** A map could compile with a two-entry Luau candidate list while its YAML describes eleven markers and the template contains eleven different marker IDs. The loader can satisfy the raw folder count without proving manifest ↔ projection ↔ template identity parity.

## 2. Exact source snapshots inspected

### Game repository — PR #21 YAML authoring branch

Repository: `enginejank-arch/Afterlife`  
Branch: `codex/rs-three-map-manifest-authoring`

| File | Blob SHA | Observed |
|---|---|---|
| `Design/Maps/HollowForest.manifest.yaml` | `4637d5b50fbdc68fea0b4aa31ceb8344eacbe976` | 11 numbered Survivor spawn IDs; MAT/SUPPLY/KIT identifiers; Warden |
| `Design/Maps/ForgottenValley.manifest.yaml` | `c926dd04f4d158d76759472cffb00779fa3cc9fa` | 11 numbered Survivor spawn IDs; MAT/SUPPLY/KIT identifiers; ControllerAnchor |
| `Design/Maps/RookeryFairgrounds.manifest.yaml` | `d7af2057ce51806471eeae09ebcd7d38a6c790dc` | 11 numbered Survivor spawn IDs; incident ledger and fairground KIT candidates |
| `Design/Maps/AshglassFoundry.manifest.yaml` | `35f84329f654219ccff58e4a75f9be9ae90100be` | 11 numbered Survivor spawn IDs; shift record and industrial KIT candidates |
| `Design/Maps/CinderlineRidge.manifest.yaml` | `1cffdec0dd696dbd1220bb552592686bc3ebf5a4` | 11 numbered Survivor spawn IDs; water/fire/smoke KIT candidates; ControllerAnchor |
| `Design/Maps/SharedCatalog.manifest.yaml` | `67f0152b3075f225dc33bc1ca1015f4d4c9074a9` | Shared MAT/SUPPLY/TOOL and map-specific ID lists; still design-only |

### Game repository — PR #35 compiler integration branch

Branch: `codex/rs-matchplace-manifest-compiler-integration`

| File | Blob SHA | Observed |
|---|---|---|
| `src/server/Services/MapManifestCatalog.lua` | `1aeadc51c8e4835172742bb4f892d1775c455471` | Typed Luau projection; all five maps; two legacy A/B spawn candidates per map; uses ITEM_ resource names |
| `src/server/Services/MapManifestCompiler.lua` | `a800942d928b5d2eefe6496093cd48a417788b8b` | Compiles typed Luau projection; validates spawn candidates only as a non-empty unique array |
| `src/server/Services/MapLoader.lua` | `0b4ac16ac72a91d754ddeaf736ebd08722a1c472` | Template requires exactly 11 unique direct Survivor spawn BaseParts; does not prove template names equal compiled candidate array |

### Canonical Obsidian vault

Repository: `enginejank-arch/obsidian-afterlife`  
Branch: `production/ruined-season-map-gameplay-expansion`

| File | Blob SHA | Role |
|---|---|---|
| `Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1.yaml` | `9716521a1b2c1f352c164548942eac912c486cfd` | Canonical vault candidate catalog with distinct ItemId/KitItemId/BuildableId/RecipeId |
| `HollowForest.manifest.yaml` | `8b20c80b1c7ecdf8407e836e61a3ba9448d51556` | Vault map manifest |
| `ForgottenValley.manifest.yaml` | `57808a71965c1e2a1575c4671ff8a4abff4a5848` | Vault map manifest |
| `RookeryFairgrounds.manifest.yaml` | `047aa2204f48a9d005446e622dcd987616a0faaa` | Vault map manifest |
| `AshglassFoundry.manifest.yaml` | `a3cc5c8cbdbf864fa2b1025b0548c5489da599cd` | Vault map manifest |
| `CinderlineRidge.manifest.yaml` | `45740fd568199f8fb9d0c84f646fd916359beed1` | Vault map manifest |

All listed catalog/manifests remain design-only or unapproved. Hashes are branch snapshots and must be re-fetched before implementation.

## 3. Spawn projection mismatch

### YAML source

PR #21 YAML defines exactly eleven numbered IDs per map:
- `HF_SURVIVOR_SPAWN_01..11`
- `FV_SURVIVOR_SPAWN_01..11`
- `RF_SURVIVOR_SPAWN_01..11`
- `AF_SURVIVOR_SPAWN_01..11`
- `CR_SURVIVOR_SPAWN_01..11`

### Luau projection

The PR #35 `MapManifestCatalog.lua` still declares only:
- `HF_SURVIVOR_SPAWN_EDGE_A/B`
- `FV_SURVIVOR_SPAWN_TOWN_A/B`
- `RF_SURVIVOR_SPAWN_GATE_A/B`
- `AF_SURVIVOR_SPAWN_RECEIVING_A/B`
- `CR_SURVIVOR_SPAWN_RANGER_A/B`

### Compiler validation

The compiler calls `copyStringArray(manifest.SurvivorSpawnCandidates)` and rejects null, empty, non-dense, duplicate or invalid entries. It does not require a count of exactly eleven or compare candidates to the template marker names. The MapLoader separately checks the `SurvivorSpawns` folder has exactly eleven distinct direct BaseParts. This can allow a two-ID compiled candidate list and an eleven-part template to coexist without a parity failure.

**Required fix**
- Use the numbered eleven-ID list as the canonical manifest field after an approved versioned migration.
- Compiler enforces exactly eleven unique spawn candidates with the correct map prefix.
- MapLoader/manifest compile validates set equality between compiled SurvivorSpawnCandidates and actual server template spawn marker IDs.
- The generated spawn plan chooses N unique candidates without replacement; 1v1 rotates/varies across all eleven using a server-owned reproducible plan.
- Tests cover 1, 2, 6 and 11 Survivors; exact eleven marker names; duplicates; unknown names; missing marker; extra marker; deterministic seed; rejoin behavior.
- Preserve old A/B names as explicit migration aliases until the owner approves removal. Do not silently rename stable identifiers.

## 4. Shared material/supply item crosswalk

The following are **strong semantic candidate correspondences**, not approved ID renames. Confirm exact use, ownership, stack/metadata and persistence before migration.

| Game YAML ID | Vault candidate ItemId | Confidence | Note |
|---|---|---|---|
| `MAT_WOOD` | `ITEM_WOOD` | High semantic match | Same material concept |
| `MAT_SCRAP` | `ITEM_SCRAP` | High semantic match | Same material concept |
| `MAT_METAL` | `ITEM_METAL` | High semantic match | Same material concept |
| `MAT_CLOTH` | `ITEM_CLOTH` | High semantic match | Same material concept |
| `SUPPLY_FOOD` | `ITEM_FOOD` | High semantic match | Same basic supply concept |
| `SUPPLY_MEDICAL` | `ITEM_MEDICAL_SUPPLY` | High semantic match | Same medical supply concept |
| `MAT_ELECTRICAL` | `ITEM_ELECTRICAL_COMPONENT` | High semantic match | Same electrical repair material concept |
| `TOOL_REPAIR_KIT` | `ITEM_REPAIR_KIT` | High semantic match | Both described as repair tool |
| `SUPPLY_MEDKIT` | `ITEM_FIELD_MEDKIT` | Medium semantic match | Confirm same heal effect, charges and combat contract |
| `POWER_BACKUP_BATTERY` | `ITEM_BACKUP_BATTERY` | High semantic match | Same utility concept |
| `MAT_FUEL` | `ITEM_FUEL_CELL` | **Unresolved** | Game says Material; vault says Supply. Confirm whether fuel is an installable objective component or general material before mapping. |

Do not make the above pairs code aliases until the owner approves the field mapping and a versioned catalog migration is recorded.

## 5. Map-specific item and KIT conflicts

### 5.1 Hollow Forest

| Game YAML ID | Possible vault concept | Status |
|---|---|---|
| `ITEM_RESEARCH_SAMPLE` | `ITEM_RESEARCH_SAMPLE` | Direct name match; verify collectible metadata and optional/gatesExtraction=false |
| `ITEM_NOISE_DECOY` | `ITEM_NOISE_DECOY` | Direct name match; keep distinct from placeable emitter kit |
| `KIT_FACILITY_COMPONENT` | `ITEM_FACILITY_COMPONENT` | **Type collision.** Game uses KIT prefix; vault defines a material ItemId and flags an old kit category collision. Decide whether it is an installable component ItemId or a placeable KitItemId. |
| `KIT_NOISE_DAMPENER` | `ITEM_NOISE_MASKING_KIT` + `BUILDABLE_NOISE_MASKING_SCREEN` or `ITEM_NOISE_DAMPENING_SCREEN_KIT` + `BUILDABLE_NOISE_DAMPENING_SCREEN` | **Ambiguous.** Two vault buildable concepts exist; do not map without selecting one effect/BuildableId. |
| `KIT_NOISE_DECOY` | `ITEM_DECOY_EMITTER_KIT` + `BUILDABLE_DECOY_EMITTER` | Candidate only. Distinguish from the consumable `ITEM_NOISE_DECOY`. |
| `KIT_CONCEALED_SHELTER` | `ITEM_CONCEALED_SHELTER_KIT` + `BUILDABLE_CONCEALED_SHELTER` | Candidate correspondence; recipe name/version differs. |

### 5.2 Forgotten Valley

| Game YAML ID | Possible vault concept | Status |
|---|---|---|
| `KIT_FLOOD_BARRIER` | `ITEM_FLOOD_BARRIER_KIT` → `BUILDABLE_FLOOD_BARRIER` | Candidate; recipe name differs |
| `KIT_SIGNAL_BEACON` | `ITEM_SIGNAL_BEACON_KIT` → `BUILDABLE_SIGNAL_BEACON` | Candidate; confirm whether signal beacon is placeable utility or mandatory radio system |
| `KIT_EMERGENCY_LIGHT` | `ITEM_EMERGENCY_LIGHT_KIT` → `BUILDABLE_EMERGENCY_LIGHT` | Candidate; recipe name differs |
| `KIT_REINFORCED_SHELTER` | `ITEM_REINFORCED_SHELTER_KIT` → `BUILDABLE_REINFORCED_SHELTER` | Candidate; recipe name differs |

### 5.3 Rookery Fairgrounds

| Game YAML ID | Possible vault concept | Status |
|---|---|---|
| `ITEM_INCIDENT_LEDGER` | Optional incident-ledger interaction in the vault | **Type unresolved:** decide whether this is an inventory collectible or fixed world interaction/codex record. It is not a mandatory item. |
| `KIT_CROWD_BARRIER` | No exact vault BuildableId | Unresolved; do not assume it is `BUILDABLE_REINFORCED_COVER` or `BUILDABLE_NOISE_MASKING_SCREEN` |
| `KIT_FAIRGROUND_FUSE` | Perhaps `ITEM_ELECTRICAL_COMPONENT` | Unresolved; a special objective component may need a dedicated ItemId instead of generic repair material |
| `KIT_RESCUE_FLARE` | No exact vault item/buildable | Unresolved; determine if rescue signaling uses an item, a world interaction or a buildable before defining it |
| `KIT_EMERGENCY_LIGHT` / `KIT_REINFORCED_SHELTER` | Similar names exist in the Forgotten Valley vault buildable set | **Map ownership conflict:** code manifest permits them in Rookery, vault catalog currently assigns those BuildableIds to Forgotten Valley. Do not broaden allowedMaps without owner approval. |

### 5.4 Ashglass Foundry

| Game YAML ID | Possible vault concept | Status |
|---|---|---|
| `ITEM_SHIFT_RECORD` | Optional shift-record interaction | **Type unresolved:** inventory collectible vs fixed world interaction/codex record; keep optional |
| `KIT_COOLANT_LINE` | No exact vault BuildableId | Unresolved; likely a repair component/tool or a placed pipe system, not automatically a kit |
| `KIT_FIRE_SUPPRESSION` | Cinderline has `ITEM_FIRE_SUPPRESSION_KIT` | Do not assume cross-map ownership/effect equivalence; Furnace cooling and wildfire suppression are different mechanics |
| `KIT_WORKLIGHT` | Vault `BUILDABLE_PORTABLE_WORKLIGHT` is currently allowed for Rookery | Map ownership conflict. Do not move/buildable-share without approved catalog revision |
| `KIT_REINFORCED_SHELTER` | Vault definition allowed for Forgotten Valley only | Map ownership conflict |

### 5.5 Cinderline Ridge

| Game YAML ID | Possible vault concept | Status |
|---|---|---|
| `KIT_SMOKE_FILTER` | No exact vault ItemId/BuildableId | Unresolved; define as a personal filter tool, one-use consumable or placeable structure before mapping |
| `KIT_WATER_HOSE` | `ITEM_WATER_CANISTER` or water pump tools | **Not equivalent by name/semantics.** Decide whether a hose is a reusable tool, objective part or world interaction |
| `KIT_EMERGENCY_BEACON` | `ITEM_ROUTE_BEACON_KIT` → `BUILDABLE_ROUTE_BEACON` or `ITEM_SIGNAL_BEACON_KIT` | Ambiguous; distinguish navigation beacon from rescue signal |
| `KIT_FIREBREAK_TOOL` | `ITEM_REPAIR_KIT` + fixed firebreak segment interactions, or `ITEM_FIREBREAK_BARRIER_KIT` → `BUILDABLE_FIREBREAK_BARRIER` | **Type conflict:** the required firebreak is a fixed multi-segment objective; a placeable barrier cannot automatically substitute for its required clearance. |

## 6. Recipe namespace mismatch

The game code YAML uses map-specific recipe names such as:
- `RECIPE_FV_FLOOD_BARRIER`, `RECIPE_FV_SIGNAL_BEACON`, `RECIPE_FV_EMERGENCY_LIGHT`, `RECIPE_FV_REINFORCED_SHELTER`;
- `RECIPE_HF_FACILITY_COMPONENT`, `RECIPE_HF_NOISE_DECOY`, `RECIPE_HF_NOISE_DAMPENER`, `RECIPE_HF_CONCEALED_SHELTER`;
- Rookery `RECIPE_RF_CROWD_BARRIER`, `RECIPE_RF_FAIRGROUND_FUSE`, `RECIPE_RF_RESCUE_FLARE`;
- Ashglass `RECIPE_AF_COOLANT_LINE`, `RECIPE_AF_FIRE_SUPPRESSION`, `RECIPE_AF_WORKLIGHT`;
- Cinderline `RECIPE_CR_SMOKE_FILTER`, `RECIPE_CR_WATER_HOSE`, `RECIPE_CR_EMERGENCY_BEACON`, `RECIPE_CR_FIREBREAK_TOOL`.

The vault uses a canonical `RecipeId` set with kit-output recipes such as `RECIPE_FLOOD_BARRIER_KIT`, `RECIPE_SIGNAL_BEACON_KIT`, `RECIPE_CONCEALED_SHELTER_KIT`, etc. Those names are not identical. A recipe cannot be mapped from name similarity alone: compare exact input ItemIds, output ItemId/KitItemId, station, phase, role, craft duration and operation schema. All quantities/costs remain TBD.

## 7. Recommended authoritative projection architecture

Do not maintain three manually edited definitions.

Preferred pipeline:
1. Owner-approved Obsidian YAML map manifests + one canonical shared catalog remain design/content authoring authority.
2. A versioned generator produces the typed Luau `MapManifestCatalog.lua` data projection (or produces a machine-readable intermediate which Luau consumes).
3. A parity checker reads the source YAML and generated Luau projection and compares every field, not only MapId/Pillar/ThreatArchetypeId/ControllerMode.
4. ManifestCompiler validates schema and cross-references.
5. MapLoader validates the compiled manifest against actual template folders and exact marker IDs.
6. MatchContext pins MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, RecipeCatalogVersion, BuildableCatalogVersion and ThreatAbilityCatalogVersion.
7. Any source YAML, ID mapping, recipe output or allowed-map change increments the relevant content revision/version.

The generator must never turn TBD into a numeric default, empty collection or false flag. Production compilation remains fail-closed.

## 8. Mandatory parity validation matrix

- Each YAML MapId has exactly one code projection and one MapCatalog definition.
- Pillar, survival pillar, ThreatArchetypeId and ControllerMode are identical.
- Each map has exactly eleven spawn marker IDs in YAML, Luau projection and actual template; sorted sets match exactly.
- ThreatStartMarkerId is present only for EmbodiedHunter; ControllerAnchorMarkerId only for EnvironmentController.
- Every `ITEM_*`, `MAT_*`, `SUPPLY_*`, `TOOL_*`, `KIT_*`, `BuildableId`, `RecipeId` and `ResourceId` reference resolves to one approved type in the shared catalog.
- A BuildableId has exactly one KitItemId and RecipeId; recipe output is the same KitItemId and allowedMaps includes the current map.
- A mandatory objective input cannot be sourced only from an optional or random item node.
- Optional collectibles such as incident ledger and shift record have `gatesExtraction=false` or are implemented as non-inventory world interactions.
- Required tools and consumed inputs are distinct fields; Repair Kit is not consumed as if it were a one-use component unless explicitly designed so.
- No KIT prefix is treated as proof of BuildableKit type. Its domain type is explicit in the catalog.
- The compiler rejects unresolved IDs, duplicate IDs, type conflicts and missing definitions.

## 9. No automatic identifier merge recommendation

The semantic matches in this document are candidate crosswalks only. The source catalogs remain design-only, and no approved numeric stack limits, weight, recipe inputs, yields, buildable footprints, health/protection, costs or final unlock logic exists.

Before approving a migration, provide an owner-review table for every code ID:
- source ID and type;
- canonical vault ID and type;
- semantic purpose;
- map allowlist;
- objective dependencies;
- recipe inputs/outputs;
- resource source and fallback;
- whether it is an inventory item, reusable tool, one-use consumable, collectible, placement kit or world structure;
- migration/version plan;
- test/evidence status.

**Conclusion:** do not start production compile or map asset grants until the three content representations are reconciled, generated or parity-tested, and every ID is typed unambiguously.


## 10. Resource and shelter projection parity — additional source findings

A further comparison of the PR #21 YAML manifests and PR #35 Luau `MapManifestCatalog.lua` (blob `1aeadc51c8e4835172742bb4f892d1775c455471`) shows that the divergence also affects resource nodes and shelter zones. The code projection is not a complete field-level projection of the YAML content.

| Map | PR #35 Luau resource projection | PR #21 YAML resource nodes | Luau shelter zones | YAML shelter zones | Parity finding |
|---|---|---|---:|---:|---|
| Hollow Forest | wood, decoy materials, facility component, electrical | additional scrap, metal, cloth, medical, research sample nodes | 2 | 2 | Resource node IDs/item lists differ; YAML research sample has no corresponding Luau node |
| Forgotten Valley | residential supplies, civic medical, utility cache, flood salvage | individual wood/scrap/metal/cloth/food/medical/electrical/fuel nodes | 2 | 3 | Resource representation differs; Underground Shelter zone exists in YAML but is missing in Luau |
| Rookery Fairgrounds | midway salvage, medical cache, service electrical cache | additional node definitions for wood/scrap/metal/cloth/medical/electrical plus incident ledger | 1 | 2 | Ledger node exists only in YAML, placed in Mirror Pavilion; Service Yard shelter zone exists only in YAML |
| Ashglass Foundry | receiving salvage, furnace components, pump repair cache | additional wood/scrap/metal/cloth/medical/electrical/fuel nodes | 1 | 2 | Resource granularity differs; Control Loft shelter zone exists only in YAML |
| Cinderline Ridge | ranger supply, water-pump components, quarry salvage | individual wood/scrap/metal/cloth/food/medical/fuel/electrical nodes | 1 | 2 | Resource IDs/item groupings differ; Ranger Station shelter zone exists only in YAML |

Resource nodes may be aggregated into caches rather than one node per ItemId, but the semantics must still be equivalent:
- every mandatory ItemId has an approved source and deterministic fallback;
- optional collectibles are not silently treated as mandatory resource nodes;
- each node has stable ResourceId, map/region ownership, yield/respawn/claim policy and server interaction;
- the Luau projection and map YAML must describe the same availability and fallback graph.

Shelter zones are not just placement convenience. Differences in allowed BuildableIds/map allowlists can affect route obstruction, cover, safe-loop strength and disaster mitigation. Therefore a zone omitted from one projection is a gameplay change, not a harmless metadata omission.

### Specific missing/differing content

- **Hollow Forest:** Luau Resources includes HF_WOOD_CACHE, HF_DECOY_MATERIAL_CACHE, HF_FACILITY_COMPONENT_CACHE, HF_ELECTRICAL_CACHE; YAML adds separate scrap/metal/cloth/medical/research nodes. YAML research sample is at Facility Interior while the optional archive interaction is Underground Facility. This needs a deliberate item/interaction decision.
- **Forgotten Valley:** Luau shelters include High Ground Shelter A in High Ground and Shelter B in Residential. YAML adds an Underground Shelter zone. Decide whether it is a legal buildable placement zone or only a temporary refuge.
- **Rookery Fairgrounds:** Luau has only RF_FIRST_AID_SHELTER. YAML adds RF_SHELTER_SERVICE in Service Yard. The YAML Incident Ledger resource node is in Mirror Pavilion, while the vault optional-lore specification locates the ledger in the staff/first-aid side. Reconcile both.
- **Ashglass Foundry:** Luau only declares AF_BREAK_ROOM_SHELTER. YAML adds AF_SHELTER_CONTROL in Control Loft. Confirm whether the Control Loft is a valid placement zone; it could create a strong elevated safe-loop and conflicts with the vault placement inventory that only defines Break Room Cover.
- **Cinderline Ridge:** Luau only declares CR_CAMPGROUND_SHELTER. YAML adds CR_SHELTER_RANGER. Confirm Ranger Station is a legal shelter/buildable zone or remove it from the map YAML; a safe opening hub must not become a permanent fireproof camp.

### Objective-point mapping is a separate parity defect

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]] for exact mappings. Code YAML Rookery/Ashglass/Cinderline objectivePoints repeat the first ObjectiveId/RegionId across all six rows, while the Studio generator's hard-coded `objectiveRegions` table gives the expected map-specific assignments. This means the four sources differ:
1. Obsidian vault map/interaction blueprints;
2. PR #21 YAML map manifests;
3. PR #35 typed Luau projection;
4. PR #21 Studio generator's hard-coded objectiveRegions.

Do not rely on the generator's embedded table as proof that the authored YAML or Luau projection is correct.

## 11. Required content projection parity matrix

Before Production compile, compare the same canonical data fields across all sources:

- MapId, display name, Pillar, SurvivalPillar, ThreatArchetypeId, ThreatRole, ControllerMode;
- exactly 11 Survivor SpawnMarkerIds, ThreatSpawn or ControllerAnchor mode, all protected volume IDs;
- RegionIds, landmarks, physical route IDs/edges, hazard RegionIds;
- ObjectiveIds, types, dependencies, required/optional classification, gatesExtraction, requiredPlayers and final readiness semantics;
- every ObjectivePointId/InteractionPointId, ObjectiveId, RegionId and target marker;
- every InteractionId, StageId, role, phase, tool/consumed item semantics, range/LOS and idempotency metadata;
- ResourceIds, ItemIds, yields, respawn, fallback sources and deterministic fallback policy;
- Shelter/Placement ZoneIds, RegionIds, allowed KitItemIds/BuildableIds, footprints and protection profiles;
- ExtractionMarkerId and RegionId, required readiness ObjectiveId, EscapeCoordinator ownership;
- AbilityIds, controller mode, legal regions, effect definitions and tuning approval status;
- MapVersion, ContentRevision and every catalog/graph version.

The parity process must compare semantic values, not just names or array counts. Grouping multiple resource ItemIds into one cache is acceptable only if the resulting server resource catalog is explicitly equivalent and the source generator proves it.

