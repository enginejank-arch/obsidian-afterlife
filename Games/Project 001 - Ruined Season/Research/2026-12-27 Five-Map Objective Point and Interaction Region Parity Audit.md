# Five-Map Objective Point and Interaction Region Parity Audit

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Scope:** Five game-repository YAML objective graphs, objectivePoints, interactions, resource nodes, extraction markers and comparison to canonical vault map blueprints/registries  
**Status:** Static source cross-reference; no code correction, Studio execution, interaction or map runtime test performed  
**Game source:** `enginejank-arch/Afterlife` · branch `codex/rs-three-map-manifest-authoring` (PR #21 child of #16)  
**Vault source:** `enginejank-arch/obsidian-afterlife` · branch `production/ruined-season-map-gameplay-expansion`

---

## 1. Executive findings

The five game-repository YAML maps have broadly consistent **objective dependency graphs** with the vault's required objective design, but the separate `objectivePoints` projection contains serious map-specific defects.

- **Hollow Forest:** all six non-final objective point mappings are internally plausible. One region question remains: the code YAML assigns `HF_PREPARE_EXTRACTION` to `HF_FACILITY_EXTERIOR`, while the vault blueprint describes field-relay cable/antenna work with reference to the facility Radio Room. Confirm whether the antenna exterior interaction and radio-room relay should be separate points or whether the objective's owning region should be Interior.
- **Forgotten Valley:** all six objective point mappings match their intended objective and region in the vault blueprint.
- **Rookery Fairgrounds:** all six objective points incorrectly assign `RF_FIND_MAINTENANCE_ACCESS` and `RF_MAINTENANCE_TUNNEL`, regardless of their actual point ID. Power, gate, rescue, ledger and public-light interactions are therefore not mapped to their owning objective/region.
- **Ashglass Foundry:** all six objective points incorrectly assign `AF_LOCATE_CONTROL_STATION` and `AF_CONTROL_LOFT`. Furnace, shipping, optional safety lights and shift records all appear mapped to the control-station objective/region.
- **Cinderline Ridge:** all six objective points incorrectly assign `CR_RESTORE_WATER_PUMP` and `CR_WATER_TANK_CREEK`. Firebreak, route clearance, evacuation signal, campground rescue and lookout beacon all appear mapped to the pump objective/region.
- Every game YAML objective point currently has `promptEnabled: false`; that is intentional for design-only content and must not be mistaken for a working prompt.
- The Rookery incident ledger resource node is authored in `RF_MIRROR_PAVILION`, while the vault's optional narrative brief places the staff ledger in the staff/first-aid side of the midway. Confirm whether the item is a physical collectible in the mirror pavilion or the staff office/first-aid region.
- The generator's objective point repositioning reads `map.objectiveRegions` and is correct for its own hard-coded table; it does not consume the malformed YAML point mappings. Therefore the YAML projection and the Studio prototype generator currently encode different point placements. A field-level parity check would catch this, but none is proven.

**This is a content integrity blocker.** Do not compile or author production prompts from the affected YAML objectivePoints until point IDs, ObjectiveIds, InteractionIds and RegionIds are reconciled.

## 2. Source files inspected

### Game-repository YAML — PR #21 branch `codex/rs-three-map-manifest-authoring`

| File | Blob SHA |
|---|---|
| `Design/Maps/HollowForest.manifest.yaml` | `4637d5b50fbdc68fea0b4aa31ceb8344eacbe976` |
| `Design/Maps/ForgottenValley.manifest.yaml` | `c926dd04f4d158d76759472cffb00779fa3cc9fa` |
| `Design/Maps/RookeryFairgrounds.manifest.yaml` | `d7af2057ce51806471eeae09ebcd7d38a6c790dc` |
| `Design/Maps/AshglassFoundry.manifest.yaml` | `35f84329f654219ccff58e4a75f9be9ae90100be` |
| `Design/Maps/CinderlineRidge.manifest.yaml` | `1cffdec0dd696dbd1220bb552592686bc3ebf5a4` |

### Vault comparison authorities

- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/01 - The Hollow Forest Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/02 - The Forgotten Valley Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/03 - Rookery Fairgrounds Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/04 - Ashglass Foundry Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/05 - Cinderline Ridge Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]

## 3. Objective graph comparison

The following required objective sequences are aligned in both the game YAML objective definitions and vault blueprints:

| Map | Required graph | Result |
|---|---|---|
| Hollow Forest | HF_DISCOVER_ACCESS → HF_RESTORE_FACILITY → HF_PREPARE_EXTRACTION → HF_ACTIVATE_EXTRACTION → HF_FINAL_ESCAPE | Aligned |
| Forgotten Valley | FV_RESTORE_POWER → FV_RESTORE_COMMS; FV_CLEAR_EVAC_ROUTE is parallel; both feed FV_STAGE_EVACUATION → FV_FINAL_EVAC | Aligned |
| Rookery Fairgrounds | RF_FIND_MAINTENANCE_ACCESS → RF_RESTORE_FAIR_POWER → RF_RELEASE_PERIMETER_GATE → RF_ACTIVATE_RESCUE_SIGNAL → RF_EXTRACTION_READY | Aligned |
| Ashglass Foundry | AF_LOCATE_CONTROL_STATION → [AF_STABILIZE_FURNACE and AF_CLEAR_SHIPPING_ROUTE in parallel] → AF_RELEASE_SHIPPING_GATE → AF_EXTRACTION_READY | Aligned |
| Cinderline Ridge | CR_RESTORE_WATER_PUMP → [CR_ESTABLISH_FIREBREAK and CR_CLEAR_RIDGE_ROUTE in parallel] → CR_SIGNAL_EVACUATION → CR_EXTRACTION_READY | Aligned |

The optional objectives are named consistently and remain outside the required extraction dependency:
- HF_RECOVER_RESEARCH, HF_ESTABLISH_SAFE_ROUTE
- FV_RESCUE_SURVIVORS, FV_RESTORE_BEACONS
- RF_RECOVER_INCIDENT_LEDGER, RF_RESTORE_PUBLIC_LIGHTS
- AF_RESTORE_SAFETY_LIGHTS, AF_RECOVER_SHIFT_RECORDS
- CR_RESCUE_CAMPERS, CR_ACTIVATE_LOOKOUT_BEACON

Do not conflate objective DAG parity with point/interaction mapping parity. The graph may be correct while every physical interaction point is assigned to the wrong owner.

## 4. Objective point mappings — exact source defects

The code YAML has an `objectivePoints` array separate from the `objectives` graph and `interactions` definitions. It must map each point to the right ObjectiveId and RegionId.

### 4.1 Hollow Forest

| PointId | Source ObjectiveId | Source RegionId | Assessment |
|---|---|---|---|
| INT_HF_FACILITY_ACCESS | HF_DISCOVER_ACCESS | HF_FOREST_EDGE | Aligned |
| INT_HF_FACILITY_SYSTEM | HF_RESTORE_FACILITY | HF_FACILITY_INTERIOR | Aligned |
| INT_HF_EXTRACTION_PREP | HF_PREPARE_EXTRACTION | HF_FACILITY_EXTERIOR | Region needs confirmation against Radio Room/antenna interaction split |
| INT_HF_EXTRACTION_ACTIVATE | HF_ACTIVATE_EXTRACTION | HF_EXTRACTION_CORRIDOR | Aligned with exterior beacon activation concept |
| INT_HF_RESEARCH_CACHE | HF_RECOVER_RESEARCH | HF_UNDERGROUND_FACILITY | Aligned |
| INT_HF_SAFE_ROUTE | HF_ESTABLISH_SAFE_ROUTE | HF_SHELTER_CLEARINGS | Aligned |

**Region decision required:** the current blueprint discusses relay cable/antenna/calibration with the Radio Room inside the facility. The game YAML places the preparation point in Facility Exterior. The map can support an outside antenna and interior relay console as separate point interactions, but the current one-point representation does not say so. Either split into two registered InteractionIds/stages with explicit regions, or place the controlling point in the correct facility room. Do not move it by guess.

### 4.2 Forgotten Valley

| PointId | Source ObjectiveId | Source RegionId | Assessment |
|---|---|---|---|
| INT_FV_POWER_PANEL | FV_RESTORE_POWER | FV_UTILITY_DISTRICT | Aligned |
| INT_FV_COMMS_CONSOLE | FV_RESTORE_COMMS | FV_CIVIC_EMERGENCY_DISTRICT | Aligned |
| INT_FV_ROUTE_DEBRIS | FV_CLEAR_EVAC_ROUTE | FV_MOUNTAIN_EVAC_ROUTE | Aligned |
| INT_FV_EVAC_STAGING | FV_STAGE_EVACUATION | FV_MOUNTAIN_EVAC_ROUTE | Aligned |
| INT_FV_RESCUE | FV_RESCUE_SURVIVORS | FV_RESIDENTIAL_DISTRICT | Aligned with fixed shelter-status panels in residential/civic shelter area; exact sublocation still content review |
| INT_FV_BEACON | FV_RESTORE_BEACONS | FV_CIVIC_EMERGENCY_DISTRICT | Plausible; confirm whether high-ground beacon chain needs separate per-beacon points |

### 4.3 Rookery Fairgrounds — six points wrong

| PointId | Source ObjectiveId | Source RegionId | Required mapping target |
|---|---|---|---|
| INT_RF_MAINTENANCE_ACCESS | RF_FIND_MAINTENANCE_ACCESS | RF_MAINTENANCE_TUNNEL | Needs split/clarify: staff board begins at RF_MAIN_GATE; service hatch/tunnel point can be RF_MAINTENANCE_TUNNEL |
| INT_RF_POWER_CONTROL | **RF_FIND_MAINTENANCE_ACCESS (wrong)** | **RF_MAINTENANCE_TUNNEL (wrong)** | RF_RESTORE_FAIR_POWER / RF_SERVICE_YARD |
| INT_RF_PERIMETER_RELEASE | **RF_FIND_MAINTENANCE_ACCESS (wrong)** | **RF_MAINTENANCE_TUNNEL (wrong)** | RF_RELEASE_PERIMETER_GATE / RF_PERIMETER_GATE |
| INT_RF_RESCUE_SIGNAL | **RF_FIND_MAINTENANCE_ACCESS (wrong)** | **RF_MAINTENANCE_TUNNEL (wrong)** | RF_ACTIVATE_RESCUE_SIGNAL / RF_PERIMETER_GATE |
| INT_RF_INCIDENT_LEDGER | **RF_FIND_MAINTENANCE_ACCESS (wrong)** | **RF_MAINTENANCE_TUNNEL (wrong)** | RF_RECOVER_INCIDENT_LEDGER / intended staff/first-aid region; exact point needs approval |
| INT_RF_PUBLIC_LIGHTS | **RF_FIND_MAINTENANCE_ACCESS (wrong)** | **RF_MAINTENANCE_TUNNEL (wrong)** | RF_RESTORE_PUBLIC_LIGHTS / RF_MIDWAY |

The source data repeats the first point's objective and region for all six entries. Do not build all six prompts in the maintenance tunnel.

**Additional mismatch:** `RF_NODE_LEDGER_01` in the same game YAML places ITEM_INCIDENT_LEDGER in `RF_MIRROR_PAVILION`, while the vault optional activity puts the ledger cabinet in the staff/first-aid side of the midway. Choose one exact location and align both the resource node and interaction point.

### 4.4 Ashglass Foundry — five of six points wrong

| PointId | Source ObjectiveId | Source RegionId | Required mapping target |
|---|---|---|---|
| INT_AF_CONTROL_STATION | AF_LOCATE_CONTROL_STATION | AF_CONTROL_LOFT | Region is plausible for station; clue begins at Scale Office in Receiving Yard; decide whether a clue point and station point are separate |
| INT_AF_FURNACE_STABILIZE | **AF_LOCATE_CONTROL_STATION (wrong)** | **AF_CONTROL_LOFT (wrong)** | AF_STABILIZE_FURNACE / AF_FURNACE_HALL |
| INT_AF_CLEAR_SHIPPING | **AF_LOCATE_CONTROL_STATION (wrong)** | **AF_CONTROL_LOFT (wrong)** | AF_CLEAR_SHIPPING_ROUTE / AF_SHIPPING_BAY |
| INT_AF_SHIPPING_GATE | **AF_LOCATE_CONTROL_STATION (wrong)** | **AF_CONTROL_LOFT (wrong)** | AF_RELEASE_SHIPPING_GATE / AF_SHIPPING_BAY |
| INT_AF_SAFETY_LIGHTS | **AF_LOCATE_CONTROL_STATION (wrong)** | **AF_CONTROL_LOFT (possibly wrong)** | AF_RESTORE_SAFETY_LIGHTS / candidate Control Loft or Receiving electrical cabinet; approve exact point |
| INT_AF_SHIFT_RECORDS | **AF_LOCATE_CONTROL_STATION (wrong)** | **AF_CONTROL_LOFT (wrong)** | AF_RECOVER_SHIFT_RECORDS / candidate Break Room or Scale Office; approve exact point |

All six entries currently carry the control-station objective and Control Loft region. Only the control-station point's owning objective/region is internally plausible.

### 4.5 Cinderline Ridge — five of six points wrong

| PointId | Source ObjectiveId | Source RegionId | Required mapping target |
|---|---|---|---|
| INT_CR_WATER_PUMP | CR_RESTORE_WATER_PUMP | CR_WATER_TANK_CREEK | Aligned |
| INT_CR_FIREBREAK | **CR_RESTORE_WATER_PUMP (wrong)** | **CR_WATER_TANK_CREEK (wrong)** | CR_ESTABLISH_FIREBREAK / CR_NORTH_FIREBREAK |
| INT_CR_RIDGE_ROUTE | **CR_RESTORE_WATER_PUMP (wrong)** | **CR_WATER_TANK_CREEK (wrong)** | CR_CLEAR_RIDGE_ROUTE / CR_RIDGE_ROAD |
| INT_CR_EVAC_SIGNAL | **CR_RESTORE_WATER_PUMP (wrong)** | **CR_WATER_TANK_CREEK (wrong)** | CR_SIGNAL_EVACUATION / CR_EVAC_STAGING |
| INT_CR_RESCUE_CAMPERS | **CR_RESTORE_WATER_PUMP (wrong)** | **CR_WATER_TANK_CREEK (wrong)** | CR_RESCUE_CAMPERS / CR_CAMPGROUND_SHELTER |
| INT_CR_LOOKOUT_BEACON | **CR_RESTORE_WATER_PUMP (wrong)** | **CR_WATER_TANK_CREEK (wrong)** | CR_ACTIVATE_LOOKOUT_BEACON / CR_LOOKOUT |

All six entries currently point to the pump objective and water tank/creek region. Only the pump point is internally plausible.

## 5. Resource and shelter cross-check notes

The resource node regions are generally plausible, but require further content-specific validation:
- Hollow Forest places the research sample node at Facility Interior while the optional archive interaction is in Underground Facility. This may be two distinct evidence sources, but current item and optional task definitions do not explain the distinction.
- Rookery places the ledger item node in Mirror Pavilion while the optional activity places its cabinet in the staff/first-aid side of the midway. Align the resource and interaction point or split the lore record from the inventory item.
- Forgotten Valley has plausible resources in Residential, Civic and Utility districts; ensure all required items still have deterministic fallback sources.
- Ashglass has plausible materials in Receiving, Casting, Break Room, Control Loft and Cooling Plant. Check that the break-room resources remain optional and don't force a route through the shelter.
- Cinderline has plausible materials in Ranger, Campground, Quarry and Water Tank/Creek. Verify that the water/suppression fallback nodes remain accessible if Quarry/Ranger are the only sources.

Shelter placement conflicts also need an explicit crosswalk:
- Hollow Forest game YAML has a Forest Edge shelter zone as well as Shelter Clearings; the vault placement registry currently defines Shelter Clearings plus a Deep Woodland utility zone. Decide whether Forest Edge is an additional approved legal placement region or a stale candidate.
- Rookery Fairgrounds game YAML has First Aid Pavilion and Service Yard shelter zones; the vault registry's primary placement zone is First Aid Pavilion. Decide whether Service Yard is an additional utility zone, and keep the gate/service traffic lanes clear.
- Ashglass Foundry game YAML allows Break Room and Control Loft shelter zones; the vault shared placement zone only defines Break Room Cover. Approve the Control Loft as a legal structure zone or remove it from the game YAML. A high-level control perch must not become a dominant safe loop.
- Forgotten Valley Residential, High Ground and Underground shelter candidates are consistent with the broad blueprint; validate flood envelope and avoid making the Underground shelter a required or only safe route.
- Cinderline Ranger Station and Campground shelter zones appear in game YAML; vault placements currently focus on Campground, Water Cache, Firebreak Utility and Lookout Beacon. Approve the Ranger Station zone or remove it from the game YAML.

## 6. Interaction identity and point identity are conflated in the current schema

The game YAML uses point IDs such as `INT_RF_POWER_CONTROL` as both `pointId` and `interactionId`. The vault interaction registry uses more granular names such as:
- `RF_INT_GENERATOR_DIAGNOSE`
- `RF_INT_GENERATOR_COMPONENT`
- `RF_INT_GENERATOR_REPAIR`
- `RF_INT_GENERATOR_START`

A single physical objective point may host multiple sequential interaction stages. One InteractionId per objective point is insufficient if the interaction is staged. The schema should distinguish:
- `InteractionPointId`: stable authored world marker;
- `InteractionId`: discrete server intent/action;
- `ObjectiveId`: progress owner;
- `RegionId`: map region;
- `StageId` (or a versioned sequence): order/commit boundary;
- `TargetMarkerId`: server target resolution;
- required tool vs consumed input semantics;
- progress contribution/cap and cancellation policy.

Codex must not create one giant remote interaction that advances several unvalidated stages or let client-supplied progress deltas select the stage.

## 7. Required YAML corrections and validator expansion

Before compiling any game-repository map YAML:
1. Fix all Rookery, Ashglass and Cinderline objectivePoint `objectiveId` and `regionId` values according to the map's approved objective/interaction registry.
2. Review Hollow Forest preparation point region; split Radio Room and external antenna if required.
3. Align Rookery Incident Ledger resource and interaction location.
4. Reconcile all shelter zone IDs/region/buildable allowlists with the vault placement-zone registry.
5. Add exact parity tests: each point ID has one owning ObjectiveId and RegionId; point's owning objective equals the interaction's owning objective; expected region matches the blueprint/approved design; no multiple point rows accidentally copy the same first objective.
6. Compare YAML objective points, code MapManifestCatalog point projection and generator-created marker attributes field-by-field.
7. Require the validator to reject mismatched `pointId` → `ObjectiveId` → `RegionId` links.
8. Retain the current promptEnabled=false for design-only manifests; do not make prompts live until the trusted interaction adapter/runtime exists.
9. Enforce extraction marker region equality with FinalEscape objective region.
10. Require optional objectives to remain explicitly `gatesExtraction=false`.

No automatic mass rewrite should be applied without a versioned migration and review of each physical point, especially those with multiple interaction stages.

## 8. Related research and implementation documents

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]]
- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]

**Limitations:** YAML files and vault design documents were statically inspected. The source has not been migrated, compiled or executed. World coordinates, authored part references and physical interaction positions are TBD.


## 9. Generator hard-coded point-region table compared with malformed YAML

A further inspection of `studio/BuildFiveMapGreyboxes.lua` on PR #21 shows it has a separate `map.objectiveRegions` table and uses that table to place each generated `ObjectivePoints` marker. For Rookery, Ashglass and Cinderline, this table contains the intended per-objective region assignments even though the corresponding YAML `objectivePoints` arrays are malformed.

This means the four representations currently disagree:
1. vault blueprint/interaction registries;
2. game-repository YAML `objectivePoints`;
3. code-side Luau `MapManifestCatalog` (which has no full InteractionPoint/ObjectivePoint projection);
4. Studio generator's hard-coded `objectiveRegions` mapping.

**Important:** the generator's embedded table is not proof that the YAML is correct or that the final template marker is approved. It is a separate prototype implementation. Codex must not simply copy its table into YAML without comparing it to the vault's approved point/stage registry and resolving the documented region ambiguities.

Recommended workflow:
- make the new [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]] the reviewed point/stage source;
- generate YAML objectivePoints and Studio prototype marker attributes from that data;
- project the same field into Luau MapManifestCatalog;
- compile and validate exact set/value equality across all four representations;
- do not hand-maintain a second `objectiveRegions` map in the generator once generated point metadata is available.

