# AFTERLIFE — Map Catalog Crosswalk Table and Open Definitions

**Date:** 26 December 2026  
**Status:** Static authoring crosswalk; all values remain design-only/TBD  
**Source:** Afterlife Design/Maps/ForgottenValley.manifest.yaml, HollowForest.manifest.yaml and SharedCatalog.manifest.yaml  
**Execution boundary:** Vault research/design only. No source/YAML edits, map assets, tests, Studio execution or playtesting.

## 1. Source draft status

All three source YAML files declare schemaVersion 1, design-only and runtimeReady=false. They are not consumed by MapLoader. All quantities, weights, costs, yields, respawn policies, craft durations, structure health, placement limits and protection values are TBD.

This note is a crosswalk only; it does not approve catalog definitions or rename IDs.

## 2. Shared candidate item catalog

| ItemId | Current draft category | Referenced by | Definition status |
|---|---|---|---|
| MAT_WOOD | Material | FV + HF resource nodes; likely recipes TBD | Candidate only; stack/weight TBD |
| MAT_SCRAP | Material | FV + HF resource nodes; likely recipes TBD | Candidate only |
| MAT_METAL | Material | FV + HF resource nodes | Candidate only |
| MAT_CLOTH | Material | FV + HF resource nodes | Candidate only |
| SUPPLY_FOOD | Supply | FV resource node | Candidate only |
| SUPPLY_MEDICAL | Supply | FV + HF resource nodes | Candidate only |
| MAT_ELECTRICAL | Material | FV + HF resource nodes | Candidate only |
| MAT_FUEL | Material | FV resource node | Candidate only |
| TOOL_REPAIR_KIT | Tool | Shared catalog only; no resource node reference in current map drafts | Candidate; recipe/consumer TBD |
| SUPPLY_MEDKIT | Consumable | Shared catalog only; no resource node reference in current map drafts | Candidate; use-effect contract not approved |
| POWER_BACKUP_BATTERY | Utility | Shared catalog + RECIPE_FV_BACKUP_BATTERY name | Candidate; output/input mapping TBD |

## 3. Map-specific candidate item IDs

### Forgotten Valley
- KIT_FLOOD_BARRIER
- KIT_SIGNAL_BEACON
- KIT_EMERGENCY_LIGHT
- KIT_REINFORCED_SHELTER

All four appear in ShelterZone.allowedBuildables. They are listed as map-specific items/buildable kits in SharedCatalog, but no full ItemDefinition or BuildableDefinition exists. They must be separated into ItemId/KitItemId and BuildableId through an explicit mapping.

### Hollow Forest
- ITEM_RESEARCH_SAMPLE
- ITEM_NOISE_DECOY
- KIT_FACILITY_COMPONENT
- KIT_NOISE_DAMPENER
- KIT_CONCEALED_SHELTER

Ambiguities:
- ITEM_RESEARCH_SAMPLE is referenced by HF_NODE_RESEARCH_01 but has no full ItemDefinition.
- ITEM_NOISE_DECOY appears as a map-specific item but is not a resource-node output in the current manifest.
- KIT_NOISE_DECOY appears in ShelterZone.allowedBuildables but is not listed in SharedCatalog.mapSpecificItems; it is a likely missing entry or identifier mismatch.
- KIT_FACILITY_COMPONENT is described as a kit but its name/consumer could imply a facility component material; define exactly one category and allowed consumer.
- KIT_NOISE_DAMPENER and KIT_CONCEALED_SHELTER are allowed buildables but no BuildableDefinition exists.

## 4. Candidate recipes

| RecipeId | Draft grouping | Likely relation from name only | Required definition still missing |
|---|---|---|---|
| RECIPE_FV_REPAIR_KIT | shared | TOOL_REPAIR_KIT or repair kit | Exact inputs, output ItemId, station, role/phase |
| RECIPE_FV_BACKUP_BATTERY | shared | POWER_BACKUP_BATTERY | Exact inputs, output, station, role/phase |
| RECIPE_FV_FLOOD_BARRIER | ForgottenValley | KIT_FLOOD_BARRIER | Inputs, output kit ItemId, BuildableId mapping |
| RECIPE_FV_SIGNAL_BEACON | ForgottenValley | KIT_SIGNAL_BEACON | Inputs, output kit ItemId, BuildableId mapping |
| RECIPE_FV_EMERGENCY_LIGHT | ForgottenValley | KIT_EMERGENCY_LIGHT | Inputs, output kit ItemId, BuildableId mapping |
| RECIPE_FV_REINFORCED_SHELTER | ForgottenValley | KIT_REINFORCED_SHELTER | Inputs, output kit ItemId, BuildableId mapping |
| RECIPE_HF_FACILITY_COMPONENT | HollowForest | KIT_FACILITY_COMPONENT or a component material | Category and output mapping unresolved |
| RECIPE_HF_NOISE_DECOY | HollowForest | ITEM_NOISE_DECOY or KIT_NOISE_DECOY | Consumable vs placeable distinction unresolved |
| RECIPE_HF_NOISE_DAMPENER | HollowForest | KIT_NOISE_DAMPENER | Inputs, output kit ItemId, BuildableId mapping |
| RECIPE_HF_CONCEALED_SHELTER | HollowForest | KIT_CONCEALED_SHELTER | Inputs, output kit ItemId, BuildableId mapping |

The name is not a reliable recipe output definition. No input/output mapping is approved by this table.

## 5. Resource node crosswalk

### Forgotten Valley

| NodeInstanceId | ItemId | RegionId | Yield | Respawn |
|---|---|---|---|---|
| FV_NODE_WOOD_01 | MAT_WOOD | ResidentialDistrict | TBD | TBD |
| FV_NODE_SCRAP_01 | MAT_SCRAP | ResidentialDistrict | TBD | TBD |
| FV_NODE_METAL_01 | MAT_METAL | UtilityDistrict | TBD | TBD |
| FV_NODE_CLOTH_01 | MAT_CLOTH | ResidentialDistrict | TBD | TBD |
| FV_NODE_FOOD_01 | SUPPLY_FOOD | CivicEmergencyDistrict | TBD | TBD |
| FV_NODE_MEDICAL_01 | SUPPLY_MEDICAL | CivicEmergencyDistrict | TBD | TBD |
| FV_NODE_ELECTRICAL_01 | MAT_ELECTRICAL | UtilityDistrict | TBD | TBD |
| FV_NODE_FUEL_01 | MAT_FUEL | UtilityDistrict | TBD | TBD |

### Hollow Forest

| NodeInstanceId | ItemId | RegionId | Yield | Respawn |
|---|---|---|---|---|
| HF_NODE_WOOD_01 | MAT_WOOD | ForestEdge | TBD | TBD |
| HF_NODE_SCRAP_01 | MAT_SCRAP | FacilityExterior | TBD | TBD |
| HF_NODE_METAL_01 | MAT_METAL | UndergroundFacility | TBD | TBD |
| HF_NODE_CLOTH_01 | MAT_CLOTH | FacilityInterior | TBD | TBD |
| HF_NODE_MEDICAL_01 | SUPPLY_MEDICAL | FacilityInterior | TBD | TBD |
| HF_NODE_ELECTRICAL_01 | MAT_ELECTRICAL | UndergroundFacility | TBD | TBD |
| HF_NODE_RESEARCH_01 | ITEM_RESEARCH_SAMPLE | FacilityInterior | TBD | TBD |

Each node still needs ResourceId/DefinitionVersion, NodeType, SpawnCount, RespawnDelayProfile, CollectionDuration, InteractionRange, RequiredTool and MaximumConcurrentClaims.

## 6. Buildable mapping

Current ShelterZone.allowedBuildables references:
- FV_SHELTER_RESIDENTIAL: KIT_FLOOD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER.
- FV_SHELTER_HIGH_GROUND: KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER.
- HF_SHELTER_FOREST_EDGE: KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER.
- HF_SHELTER_CLEARING: KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER.

No full BuildableDefinition exists. For every allowed structure, the catalog must define:
- BuildableId;
- KitItemId;
- RecipeId/RecipeVersion;
- footprint/orientation;
- health/material profile;
- repair recipe;
- protection/resistance tags;
- allowed zones;
- per-player/team/match limits;
- effect routing and presentation asset key.

Do not use the KitItemId as BuildableId without an explicit approved crosswalk.

## 7. Threat ability crosswalk

| Map | AbilityId | Required owner definition |
|---|---|---|
| Forgotten Valley | FV_PRESSURE_FRONT | DisasterController ability, telegraph, hazard/effect route, counterplay |
| Forgotten Valley | FV_FLASH_FLOOD | DisasterController ability, water-level route, warning/recovery |
| Forgotten Valley | FV_GRID_BLACKOUT | DisasterController ability, power/lighting route, backup recovery |
| Forgotten Valley | FV_STRUCTURAL_SHOCK | DisasterController ability, structure/character effect route |
| Hollow Forest | HF_SCENT_TRACE | Warden information ability; no permanent exact survivor location |
| Hollow Forest | HF_POUNCE | Warden attack; wind-up/recovery/counterplay |
| Hollow Forest | HF_ROOT_SNARE | Warden trap; discover/disarm/route counterplay |
| Hollow Forest | HF_ECHO_HOWL | Warden information ability; coarse/directional cue |
| Hollow Forest | HF_SHADOW_STEP | Warden movement/concealment; exit cue and no hidden attack |

All abilities need AbilityDefinitionVersion, CatalogVersion, phase allowlist, cooldown/resource cost, target/range/occlusion, telegraph/effect/recovery, CombatService/MapHazardService/ShelterService route, animation/audio/VFX cue IDs and accessibility equivalent.

## 8. Objective, interaction and extraction crosswalk

### Forgotten Valley
- Required: FV_RESTORE_POWER → FV_RESTORE_COMMS; FV_CLEAR_EVAC_ROUTE parallel; FV_STAGE_EVACUATION depends on communications + route; FV_FINAL_EVAC means extraction readiness.
- Optional: FV_RESCUE_SURVIVORS, FV_RESTORE_BEACONS.
- Interaction IDs: INT_FV_POWER_PANEL, INT_FV_COMMS_CONSOLE, INT_FV_ROUTE_DEBRIS, INT_FV_EVAC_STAGING, INT_FV_FINAL_EVAC.
- Extraction marker: FV_EXTRACTION_MARKER_01.

### Hollow Forest
- Required: HF_DISCOVER_ACCESS → HF_RESTORE_FACILITY → HF_PREPARE_EXTRACTION → HF_ACTIVATE_EXTRACTION → HF_FINAL_ESCAPE readiness.
- Optional: HF_RECOVER_RESEARCH, HF_ESTABLISH_SAFE_ROUTE.
- Interaction IDs: INT_HF_FACILITY_ACCESS, INT_HF_FACILITY_SYSTEM, INT_HF_EXTRACTION_PREP, INT_HF_EXTRACTION_ACTIVATE, INT_HF_FINAL_ESCAPE.
- Extraction marker: HF_EXTRACTION_MARKER_01.

All interaction progress/range/cooldown/required-item rules remain TBD. Individual escape is EscapeCoordinator + SurvivorStateService, never a generic ObjectiveService progress delta.

## 9. Catalog compiler acceptance rules

Before any map can become runtimeReady:
1. Every referenced ItemId has exactly one versioned ItemDefinition.
2. Every recipe has exact input/output ItemIds and a station/role/phase policy.
3. Every BuildableId maps to one KitItemId and one recipe output.
4. Every ShelterZone.allowedBuildables resolves to a BuildableDefinition.
5. Every ResourceNode references a versioned ResourceId and valid item output.
6. Every ThreatAbilityId resolves to an ability definition for the map archetype.
7. Every objective/interaction/extraction marker resolves to a server-authored world instance.
8. Every required objective graph is acyclic and all failure propagation is defined.
9. No required route is permanently blocked by shelter/hazard placement.
10. MatchContext pins all map/catalog versions.

## 10. Future ideas

- Crosswalk table generated from YAML with unresolved references highlighted.
- Buildable preview gallery linked to kit recipes and shelter zones.
- Resource-to-recipe-to-buildable dependency graph.
- Catalog cost/sink analysis once values are approved.
- Threat ability/telegraph/counterplay matrix.
- Compiler report that blocks RuntimeReady until every required reference resolves.

## 11. Status

- [x] All current shared/map-specific item IDs enumerated.
- [x] All current recipe IDs enumerated.
- [x] All current resource nodes enumerated.
- [x] All current shelter zone/buildable references enumerated.
- [x] All current threat ability IDs enumerated.
- [x] Objective/interaction/extraction IDs mapped.
- [x] Missing definitions and ID ambiguities recorded.
- [ ] Owner approval of ItemId/KitItemId/BuildableId mapping.
- [ ] Exact recipe inputs/outputs and resource/shelter/threat numeric values authored.
- [ ] Full catalogs and maps approved.
- [ ] Compiler/source implementation separately authorized.
- [ ] Verification separately authorized.

No source/YAML files or assets were modified.
