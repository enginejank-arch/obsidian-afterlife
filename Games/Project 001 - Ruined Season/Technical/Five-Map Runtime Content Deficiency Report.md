# Five-Map Runtime Content Deficiency Report

**Audit date:** 2026-12-28  
**Owner:** Agent 3 — Map Content and World Systems  
**Status:** Source audit complete; production content incomplete  
**Scope:** HollowForest, ForgottenValley, RookeryFairgrounds, AshglassFoundry, CinderlineRidge

## Executive summary

The repository now contains a non-empty procedural greybox authoring pipeline, five canonical map manifests, a five-map Lua manifest catalog, exact Survivor spawn identities, objective interaction markers, extraction markers, region volumes, hazard region folders, resource-node design markers, shelter-zone markers, and stable ProtectedVolumes identities.

That is not equivalent to five production maps. No Studio generation or inspection has been executed in this environment, no production model/mesh/texture/audio assets are present in the repository tree, and every map remains MapVersion=TBD, ManifestStatus=DesignOnly, RuntimeReady=false.

Runtime compilation currently consumes the Lua MapManifestCatalog. The five YAML manifests remain the design-authoring crosswalk; no YAML parser is wired into Roblox runtime. Static parity checks are therefore required to prevent the YAML and Lua projections from drifting.

The highest remaining world-system blockers are:
1. Resource nodes have canonical design IDs, but no approved ResourceId mapping or Quantity; the node-to-resource-group and region crosswalk is incomplete.
2. No map has an authored CraftingStations registry or approved station/recipe compatibility.
3. Shelter zones exist as prototype markers, but buildable IDs are not reconciled with GameplayCatalog and no approved placement/health/repair definitions exist.
4. Hazard identities and region volumes exist, but physical effect folders, wildfire connectivity/fuel tuning, and approved effect profiles are missing.
5. Threat ability lists exist, but no approved per-map ability profiles, target-region eligibility or telegraph/effect profiles are supplied.
6. Lighting/atmosphere and physical traversal/collision require actual Studio inspection.

## Shared implementation facts

### Map identity and interactions
- MapCatalog, MapManifestCatalog, YAML manifests and generated greyboxes use MapVersion=TBD. The compiler rejects mismatches.
- Each map has exactly eleven canonical Survivor spawn names, one Threat/controller start identity, six objective interactions, and one extraction marker identity.
- Each map has two stable ProtectedVolumes IDs. Their current geometry is prototype-only and GameplayProtectionImplemented=false.
- MapLoader validates that HazardZones contains the exact manifest Regions set, with one anchored positive-size RegionVolume per region folder.
- MapLoader validates the exact ThreatAbilities set against one Configuration child per AbilityId in the server-only ThreatAbilityDefinitions folder.
- Static source parity confirms the generator's region tuple lists exactly match MapManifestCatalog for all five maps (7, 7, 8, 8 and 8 regions respectively).
- Static source parity also confirms exact ResourceNodeIds, ThreatAbilities, ProtectedVolumes, Threat/controller start IDs, extraction marker IDs, and all 30 objective InteractionId/ObjectiveId/RegionId tuples between MapManifestCatalog and BuildFiveMapGreyboxes.lua.
- ShelterZones have now been reconciled: MapManifestCatalog, YAML and generator agree on 2/3/2/2/2 exact ZoneId/RegionId/CandidateAllowedBuildables records. No candidate list is treated as an approved runtime allowlist.
- The active map clone is loaded into Workspace from a ServerStorage template. Workspace.StreamingEnabled and ModelStreamingBehavior remain Studio-only settings and have not been inspected; collision groups and CanCollide/CanTouch/CanQuery behavior are also unverified.
- MapManifestCompiler emits a frozen objective Interactions dictionary and supports Objective, Resource, Craft/CraftBegin/CraftCommit, ShelterPlace/ShelterCommit/ShelterRepair intent schemas. Only objective interactions are currently authored in the five maps.
- RequiredProgress, ProgressAmount, MaxDistance and CooldownSeconds remain unset. Production compilation rejects missing tuning.
- ResourceNodeIds are now explicit in MapManifestCatalog and compiled manifests. Greybox ResourceSpawns carry NodeInstanceId equal to ManifestNodeId, tagged CanonicalDesignIdentityOnly. ResourceId and Quantity remain absent.

### Resource compiler contract
MapResourceDefinitionCompiler requires:
- a NodeInstanceId present in the map's canonical ResourceNodeIds set;
- a ResourceId present in the map's Resources registry;
- an ItemId allowed by that ResourceId;
- a positive integer Quantity;
- an anchored physical BasePart;
- the physical RegionId to match the ResourceId group's RegionId.

The current greybox intentionally leaves ResourceId and Quantity unset. The compiler now rejects unregistered node IDs and resource-region mismatches. ResourceService cannot initialize from the current map markers.

### Crafting contract
CraftingService requires an approved recipe catalog and a server station-validation callback. GameplayCatalog.CompileRecipeCatalog is fail-closed while GameplayCatalog is Draft, RuntimeReady=false and NumericTuningApproved=false. No YAML manifest, MapManifestCatalog entry or greybox generator currently authors a CraftingStations folder or station marker identity. No station-tag/recipe compatibility is approved. Objective landmarks such as a furnace or control station are not silently reclassified as crafting stations.

### Shelter contract
ShelterService requires an approved buildable catalog plus placement, damage and repair validation callbacks. GameplayCatalog.CompileBuildableDefinitions requires approved recipe definitions, buildable token/repair token items, DefinitionVersion, MaximumHealth and RepairAmount. Those values are not approved. The map compiler now keeps ShelterZones prototype-only and rejects Production compilation unless each zone has approved AllowedBuildables and PlacementValidationImplemented=true.

### Hazard contract
MapManifestCatalog contains HazardId, RegionId and HazardType. MapHazardService can resolve the region folders and RegionVolume markers generated by the greybox script, and MapLoader now rejects missing, duplicate, unexpected or unbounded region volumes. However:
- DisasterEffectCatalog expects authored HazardWarnings and HazardEffects children (emitters/lights/fire/smoke) that the generator does not create.
- WildfireSpreadService requires FuelLoad, SpreadDelaySeconds and ConnectedRegions on region instances; these are not authored as an approved per-region graph.
- The map compiler preserves HazardType but strips unapproved FuelLoad, FloodEligible and FirebreakActive fields. Production compilation rejects missing EffectDefinitionId, EffectDefinitionVersion and RuntimeEffectImplemented=true.

### Threat contract
The generator retains ThreatAbilityDefinitions source folders with stable AbilityId references, and MapLoader validates the exact per-map AbilityId set. This proves identity parity only. ThreatAbilityConfigProvider requires approved per-map profiles and resource policies, including MapVersion, catalog/definition versions, cooldown/resource/telegraph/active/range/target tuning, AllowedRegionIds and telegraph effect definition/version. No approved profiles or resource policies are present. The current map catalog lists ability IDs but does not provide approved per-ability target-region eligibility.

## Map-by-map canonical reference and deficiency ledger

### HollowForest
- Threat: EmbodiedHunter; start marker HF_WARDEN_START_DEN.
- Survivor spawns: HF_SURVIVOR_SPAWN_01–11.
- Extraction: HF_EXTRACTION_MARKER_01.
- ProtectedVolumes: HF_SPAWN_PROTECTION_VOLUME; HF_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interactions: INT_HF_FACILITY_ACCESS, INT_HF_FACILITY_SYSTEM, INT_HF_EXTRACTION_PREP, INT_HF_EXTRACTION_ACTIVATE, INT_HF_RESEARCH_CACHE, INT_HF_SAFE_ROUTE.
- Resource node IDs: HF_NODE_WOOD_01, HF_NODE_SCRAP_01, HF_NODE_METAL_01, HF_NODE_CLOTH_01, HF_NODE_MEDICAL_01, HF_NODE_ELECTRICAL_01, HF_NODE_RESEARCH_01.
- Resource groups: HF_WOOD_CACHE (HF_FOREST_EDGE / ITEM_WOOD), HF_DECOY_MATERIAL_CACHE (HF_DEEP_WOODLAND / ITEM_SCRAP), HF_FACILITY_COMPONENT_CACHE (HF_FACILITY_EXTERIOR / ITEM_FACILITY_COMPONENT), HF_ELECTRICAL_CACHE (HF_FACILITY_INTERIOR / ITEM_ELECTRICAL_COMPONENT).
- Shelter zones: HF_SHELTER_FOREST_EDGE, HF_SHELTER_CLEARING. Greybox allowlist includes KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER.
- Hazards: HF_WARDEN_TERRITORY (MonsterTerritory), HF_ROOT_SNARE_FIELD (TrapField).
- Threat abilities: HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP.
- Resource mismatch examples: HF_NODE_SCRAP_01 is placed in HF_FACILITY_EXTERIOR while its catalog group is HF_DEEP_WOODLAND; HF_NODE_METAL_01 has MAT_METAL in HF_UNDERGROUND_FACILITY but no matching ResourceId/item group; HF_NODE_RESEARCH_01 has no matching resource group.
- Shelter mismatch: KIT_NOISE_DECOY is not a GameplayCatalog buildable candidate; ITEM_NOISE_DECOY exists as an item candidate, not the same buildable ID.
- No CraftingStations or approved station tags.

### ForgottenValley
- Threat: EnvironmentController; anchor FV_CONTROLLER_ANCHOR.
- Survivor spawns: FV_SURVIVOR_SPAWN_01–11.
- Extraction: FV_EXTRACTION_MARKER_01.
- ProtectedVolumes: FV_SPAWN_PROTECTION_VOLUME; FV_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interactions: INT_FV_POWER_PANEL, INT_FV_COMMS_CONSOLE, INT_FV_ROUTE_DEBRIS, INT_FV_EVAC_STAGING, INT_FV_RESCUE, INT_FV_BEACON.
- Resource node IDs: FV_NODE_WOOD_01, FV_NODE_SCRAP_01, FV_NODE_METAL_01, FV_NODE_CLOTH_01, FV_NODE_FOOD_01, FV_NODE_MEDICAL_01, FV_NODE_ELECTRICAL_01, FV_NODE_FUEL_01.
- Resource groups: FV_RESIDENTIAL_SUPPLIES (FV_RESIDENTIAL_DISTRICT / ITEM_WOOD, ITEM_CLOTH, ITEM_FOOD), FV_CIVIC_MEDICAL_CACHE (FV_CIVIC_EMERGENCY_DISTRICT / ITEM_MEDICAL_SUPPLY), FV_UTILITY_CACHE (FV_UTILITY_DISTRICT / ITEM_ELECTRICAL_COMPONENT, ITEM_METAL, ITEM_FUEL), FV_FLOOD_CORRIDOR_SALVAGE (FV_FLOOD_CORRIDOR / ITEM_WOOD, ITEM_SCRAP).
- Shelter zones: FV_SHELTER_RESIDENTIAL, FV_SHELTER_HIGH_GROUND, FV_SHELTER_UNDERGROUND. Greybox allowlist uses KIT_FLOOD_BARRIER, KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER; these identities exist as Draft candidates for ForgottenValley only.
- Hazards: FV_FLOOD_CORRIDOR (FloodZone), FV_CIVIC_STORM_FRONT (StormZone), FV_UTILITY_GRID_ZONE (PowerGridZone).
- Threat abilities: FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK.
- Resource mismatch examples: FV_NODE_FOOD_01 is placed in FV_CIVIC_EMERGENCY_DISTRICT while its catalog group is FV_RESIDENTIAL_DISTRICT; FV_NODE_SCRAP_01 is placed in FV_RESIDENTIAL_DISTRICT while its group is FV_FLOOD_CORRIDOR, and no node is authored in that corridor.
- Buildable identities are only Draft candidates; no recipes, station tags, health or repair values are approved.

### RookeryFairgrounds
- Threat: EmbodiedHunter; start marker RF_BELLMAN_START_SERVICE.
- Survivor spawns: RF_SURVIVOR_SPAWN_01–11.
- Extraction: RF_EXTRACTION_MARKER_01.
- ProtectedVolumes: RF_SPAWN_PROTECTION_VOLUME; RF_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interactions: INT_RF_MAINTENANCE_ACCESS, INT_RF_POWER_CONTROL, INT_RF_PERIMETER_RELEASE, INT_RF_RESCUE_SIGNAL, INT_RF_INCIDENT_LEDGER, INT_RF_PUBLIC_LIGHTS.
- Resource node IDs: RF_NODE_WOOD_01, RF_NODE_SCRAP_01, RF_NODE_METAL_01, RF_NODE_CLOTH_01, RF_NODE_MEDICAL_01, RF_NODE_ELECTRICAL_01, RF_NODE_LEDGER_01.
- Resource groups: RF_MIDWAY_SALVAGE (RF_MIDWAY / ITEM_SCRAP, ITEM_CLOTH), RF_MEDICAL_CACHE (RF_FIRST_AID_PAVILION / ITEM_MEDICAL_SUPPLY), RF_SERVICE_ELECTRICAL_CACHE (RF_SERVICE_YARD / ITEM_ELECTRICAL_COMPONENT, ITEM_METAL).
- Shelter zones: RF_SHELTER_MAIN, RF_SHELTER_SERVICE. Greybox allowlist uses KIT_CROWD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER; none are approved RF buildable candidates.
- Hazards: RF_RESONANCE_MIDWAY (SoundField), RF_MIRROR_LURE_FIELD (DecoyField).
- Threat abilities: RF_TOLLING_BELL, RF_MIRROR_LURE, RF_RIDE_REVERSAL, RF_SHOWTIME.
- Resource mismatch examples: RF_NODE_LEDGER_01 uses ITEM_INCIDENT_LEDGER in RF_MIRROR_PAVILION; no ResourceId group or GameplayCatalog item candidate exists. RF_NODE_SCRAP_01 is in RF_MAINTENANCE_TUNNEL while RF_MIDWAY_SALVAGE is in RF_MIDWAY.
- No RF buildable candidates, CraftingStations or approved station tags.

### AshglassFoundry
- Threat: EmbodiedHunter; start marker AF_BREAKER_START_FURNACE.
- Survivor spawns: AF_SURVIVOR_SPAWN_01–11.
- Extraction: AF_EXTRACTION_MARKER_01.
- ProtectedVolumes: AF_SPAWN_PROTECTION_VOLUME; AF_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interactions: INT_AF_CONTROL_STATION, INT_AF_FURNACE_STABILIZE, INT_AF_CLEAR_SHIPPING, INT_AF_SHIPPING_GATE, INT_AF_SAFETY_LIGHTS, INT_AF_SHIFT_RECORDS.
- Resource node IDs: AF_NODE_WOOD_01, AF_NODE_SCRAP_01, AF_NODE_METAL_01, AF_NODE_CLOTH_01, AF_NODE_MEDICAL_01, AF_NODE_ELECTRICAL_01, AF_NODE_FUEL_01.
- Resource groups: AF_RECEIVING_SALVAGE (AF_RECEIVING_YARD / ITEM_SCRAP, ITEM_METAL), AF_FURNACE_COMPONENT_CACHE (AF_FURNACE_HALL / ITEM_ELECTRICAL_COMPONENT, ITEM_FUEL), AF_PUMP_REPAIR_CACHE (AF_PUMP_COOLING_PLANT / ITEM_REPAIR_KIT, ITEM_METAL).
- Shelter zones: AF_SHELTER_BREAKROOM, AF_SHELTER_CONTROL. Greybox allowlist uses KIT_COOLANT_LINE, KIT_WORKLIGHT, KIT_REINFORCED_SHELTER, KIT_FIRE_SUPPRESSION; none are approved AF buildable candidates.
- Hazards: AF_FURNACE_PERIMETER (IndustrialHazard), AF_SHIPPING_BREACH_FIELD (DestructibleRoute).
- Threat abilities: AF_GROUNDING_BLOW, AF_RIPPER_CHARGE, AF_FORGE_LOCK, AF_TEMPERED_HIDE.
- Resource mismatch examples: AF_NODE_ELECTRICAL_01 is in AF_CONTROL_LOFT while its group is AF_FURNACE_HALL; AF_NODE_FUEL_01 is in AF_PUMP_COOLING_PLANT while its group is AF_FURNACE_HALL; AF_NODE_METAL_01 is in AF_CASTING_FLOOR, not either catalog group region.
- No AF buildable candidates, CraftingStations or approved station tags.

### CinderlineRidge
- Threat: EnvironmentController; anchor CR_CONTROLLER_ANCHOR.
- Survivor spawns: CR_SURVIVOR_SPAWN_01–11.
- Extraction: CR_EXTRACTION_MARKER_01.
- ProtectedVolumes: CR_SPAWN_PROTECTION_VOLUME; CR_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interactions: INT_CR_WATER_PUMP, INT_CR_FIREBREAK, INT_CR_RIDGE_ROUTE, INT_CR_EVAC_SIGNAL, INT_CR_RESCUE_CAMPERS, INT_CR_LOOKOUT_BEACON.
- Resource node IDs: CR_NODE_WOOD_01, CR_NODE_SCRAP_01, CR_NODE_METAL_01, CR_NODE_CLOTH_01, CR_NODE_FOOD_01, CR_NODE_MEDICAL_01, CR_NODE_FUEL_01, CR_NODE_ELECTRICAL_01.
- Resource groups: CR_RANGER_SUPPLY_CACHE (CR_RANGER_STATION / ITEM_FOOD, ITEM_CLOTH, ITEM_REPAIR_KIT), CR_WATER_PUMP_COMPONENTS (CR_WATER_TANK_CREEK / ITEM_ELECTRICAL_COMPONENT, ITEM_METAL), CR_QUARRY_SALVAGE (CR_QUARRY / ITEM_WOOD, ITEM_SCRAP, ITEM_METAL).
- Shelter zones: CR_SHELTER_CAMPGROUND, CR_SHELTER_RANGER. Greybox allowlist uses KIT_SMOKE_FILTER, KIT_WATER_HOSE, KIT_REINFORCED_SHELTER, KIT_EMERGENCY_BEACON; none are approved CR buildable candidates.
- Hazards: CR_RANGER_FUEL_ZONE (FuelRegion), CR_QUARRY_FUEL_ZONE (FuelRegion), CR_RIDGE_FIREBREAK (Firebreak).
- Threat abilities: CR_WIND_SHIFT, CR_SPOT_FIRE, CR_SMOKE_SURGE, CR_FALLING_TIMBER.
- Resource mismatch examples: CR_NODE_FOOD_01 is in CR_CAMPGROUND_SHELTER while its group is CR_RANGER_STATION; CR_NODE_METAL_01 is in CR_QUARRY while its group is CR_WATER_TANK_CREEK; CR_NODE_SCRAP_01 is in CR_RANGER_STATION while its group is CR_QUARRY.
- No CR buildable candidates, CraftingStations or approved station tags.

## Cross-map readiness gates

| Requirement | Source state | Runtime-ready |
|---|---|---|
| Physical template | Greybox generator exists; not run in Studio | No |
| Version pin | MapVersion=TBD | No |
| Survivor/Threat spawns | Stable IDs authored; physical Studio verification absent | No |
| Objectives/interactions | 30 objective definitions compile; numeric tuning unset | No |
| Extraction | Stable marker IDs authored; no physical verification | No |
| ProtectedVolumes | Exact IDs; prototype-only geometry/effect | No |
| Resources | NodeInstanceId design identities; ResourceId/Quantity and group mapping incomplete | No |
| Crafting | No station markers or approved recipe/station compatibility | No |
| Shelter | Zone markers exist; buildable mappings/placement/health/repair unapproved | No |
| Hazards | Hazard IDs/types and exact region volumes; effect assets and lifecycle data missing | No |
| Threat targeting | Ability IDs exist; approved profiles/target regions/effect definitions missing | No |
| Lighting/atmosphere | Visual pass only; no approved Lighting/Atmosphere/Sky profile | No |
| Streaming/collision | Studio-only Workspace streaming settings and physical collision groups not inspected | No |
| Collision/traversal | Static bounds checks only; Studio/nav/playtest absent | No |
| Cleanup/restoration | Runtime services exist; map-specific physical effect restore not verified | No |
| RuntimeReady | False | No |

## Required next work order

1. Reconcile ResourceId/ItemId/RegionId mapping for every resource node with the map design owner and GameplayCatalog; do not create quantities or yields.
2. Add approved CraftingStations identities and recipe station tags only after the crafting owner approves station/recipe compatibility.
3. Reconcile each shelter zone's AllowedBuildables against GameplayCatalog; add missing map-specific buildable candidates only through shared catalog ownership and owner approval.
4. Supply approved buildable recipes, structure health, repair amounts, placement bounds, limits and repair-distance rules.
5. Supply hazard effect definitions/assets and wildfire FuelLoad, SpreadDelaySeconds and ConnectedRegions through Agent 2/owner approval.
6. Supply per-map Threat ability profiles, AllowedRegionIds, target/effect eligibility and telegraph effect definitions through Agent 2.
7. Author map-specific Lighting/Atmosphere/Sky settings from approved art direction.
8. Execute the Studio generator and semantic validator; configure and inspect Workspace.StreamingEnabled/ModelStreamingBehavior; profile mobile streaming; inspect physical assets, collision groups, CanCollide/CanTouch/CanQuery, routes and 1v1/multiplayer behavior.

No item quantities, resource yields, recipes, crafting durations, structure health, placement limits, repair distances, wildfire spread delays or ability tuning are invented by this report.


## Shelter-zone reconciliation — 2026-12-28

The initial audit found stale ShelterZones entries in MapManifestCatalog that did not match the five YAML design manifests or the procedural generator. The catalog is now reconciled to the YAML/generator definitions: HollowForest 2 zones, ForgottenValley 3, RookeryFairgrounds 2, AshglassFoundry 2 and CinderlineRidge 2. Each carries CandidateAllowedBuildables only.

MapManifestCompiler preserves CandidateAllowedBuildables and requires ShelterPlace interactions to target a canonical ZoneId and select a buildable in that zone's candidate set. MapLoader validates the exact physical ZoneId/RegionId/candidate list. MapInteractionManifestResolver resolves ShelterPlace by ZoneId and checks region/buildable eligibility. Production still requires approved AllowedBuildables and PlacementValidationImplemented=true; all current zones remain PrototypeOnly.


## Runtime reference and physical authoring reconciliation — 2026-12-28

### Shelter-zone active-world references

A source review found that MapLoader validated ShelterZones in the immutable ServerStorage template, then removed that folder from the active Workspace clone while leaving mapData.ShelterZones pointing at the source template. This conflicted with TrustedInteractionAdapter's active-map ancestry check for resolved ShelterPlace targets.

The loader now retains ShelterZones in the active map clone and hides each anchor (Transparency=1, CanCollide=false, CanTouch=false) while keeping CanQuery=true for server raycast/spatial validation. mapData.ShelterZones now points to the active clone. The immutable template remains the source of truth for manifest compilation. ResourceSpawns, ProtectedVolumes, SurvivorSpawns, ThreatAbilityDefinitions and other server-only definition folders remain server-only.

MapManifestCompiler now:
- requires non-empty CandidateAllowedBuildables for every shelter zone;
- rejects empty or out-of-candidate-set AllowedBuildables;
- validates the PlacementValidationImplemented flag type;
- requires positive PlacementBounds (CFrame + Vector3 size) and positive integer StructureLimit for Production;
- requires each ShelterPlace interaction's region and Placement.ZoneId to match its canonical zone;
- checks its BuildableId against the candidate list for Authoring and approved list for Production.

MapInteractionManifestResolver independently requires Placement.ZoneId to equal the resolved ZoneId. It also verifies that approved PlacementBounds.CFrame/Size and StructureLimit match the physical active-clone marker's CFrame/Size and StructureLimit attribute. MapLoader applies the same physical/manifest parity check. Resolver and loader tests assert active-clone ancestry and hidden/non-colliding/non-touching/queryable anchor behavior.

**Remaining:** No ShelterPlace interaction is currently authored in the five canonical map manifests. Candidate buildables remain unapproved; no physical footprint bounds, structure limits or placement validation implementation exist. The hidden anchors are identity/range targets, not approved build volumes.

### Studio authoring automation

Five Studio scripts are now authored:
- `InstallFiveMapGreyboxesAsTemplates.lua`: guarded, idempotent install of the five design-only greyboxes under ServerStorage.RuinedSeasonMaps. It refuses to overwrite templates not marked as AfterlifeGreybox prototypes and preserves all design-only readiness flags.
- `ValidateFiveMapTemplateRegistration.lua`: validates the five installed model identities, required non-empty folders, eleven Survivor spawn markers, two ProtectedVolumes, six objective markers and one extraction marker per map.
- `ValidateFiveMapTraversalPaths.lua`: checks every Survivor spawn to each objective and extraction marker, plus embodied Threat spawn to each objective, using PathfindingService defaults. This is a navigation-connectivity baseline, not production agent-fit evidence.
- `ValidateMapStreamingConfiguration.lua`: read-only inspection of Workspace streaming settings, radii, model streaming behavior and Persistent model counts.
- `ValidateMapCollisionAndQueryFlags.lua`: read-only audit of anchoring, CanCollide/CanTouch/CanQuery, interaction-target queryability, active shelter anchors, prototype decoration and collision-group usage.

These scripts have not been executed. No Roblox Studio integration is available in the current connected tool set, so no ServerStorage templates, generated geometry, navigation mesh, collision-group matrix, Workspace streaming configuration, mobile performance profile or playtest result is claimed.

### Collision, raycast and streaming authoring changes

The greybox generator now disables CanTouch on static generated geometry, keeps normal world geometry queryable, and explicitly enables CanQuery on objective and extraction interaction markers so server raycasts can resolve intended targets. The visual dressing pass disables touch and query on non-interactive decorations. Active ShelterZones anchors are hidden and queryable.

The generator's semantic placement check still uses GetPartBoundsInBox with OverlapParams.RespectCanCollide and Include/Exclude filters. Roblox documents that GetPartBoundsInBox tests part bounding boxes, not exact occupied mesh geometry; this remains a conservative prototype check, not mesh-collision certification. Exact geometry checks should use GetPartsInPart only where the extra cost is justified.

The Studio navigation probe uses default PathfindingService agent parameters. Production validation must repeat with approved Survivor and Threat AgentRadius/AgentHeight/jump/climb settings, inspect Navigation Mesh and modifiers, and retest after any dynamic route/hazard modification.

### Newly created source artifacts

- `studio/InstallFiveMapGreyboxesAsTemplates.lua`
- `studio/ValidateFiveMapTemplateRegistration.lua`
- `studio/ValidateFiveMapTraversalPaths.lua`
- `studio/ValidateMapStreamingConfiguration.lua`
- `studio/ValidateMapCollisionAndQueryFlags.lua`

All five are source artifacts only. Their execution evidence remains pending.

## Cross-agent runtime interaction contract

- Exact active clone/server-only interaction resolver semantics and the ShelterPlace schema are documented in [MapInteractionManifestContract.md](MapInteractionManifestContract.md).


## Obsidian map-manifest parity audit — 2026-12-28

The five Obsidian map manifests were re-fetched and reconciled against the current MapManifestCatalog and repository design YAML while preserving their existing route, objective, fallback and resource-group design detail.

Verified parity for all five:
- Correct map-specific MapId in each Obsidian map specification.
- Eleven exact Survivor spawn candidate identities.
- Exact ResourceNodeIds (7/8/7/7/8 by map); per-node item/region definitions are retained and each ResourceGroupId remains TBD pending owner crosswalk.
- Exact ShelterZoneId/RegionId/CandidateAllowedBuildables sets (2/3/2/2/2 zones).
- Exact HazardId/RegionId/HazardType sets (2/3/2/2/3 hazards).
- Six exact objective InteractionIds and six objective point IDs with objective/region bindings.
- Exact Threat ability identities and region lists.

The vault compatibility flags now reflect source implementation: MapLoader recognizes all five IDs and pins MapVersion/version bundle; ObjectiveInteractionAdapter supports trusted objective interactions; EscapeCoordinator commits individual escapes; MapManifestCompiler exists for the Lua catalog. The authored YAML remains a design source and is not directly consumed by MapManifestCompiler (`yamlManifestConsumedByCompiler=false`).

All five vault manifests continue to state MapVersion=TBD and RuntimeReady=false. No resource group crosswalk, quantity/yield/respawn, shelter approval/bounds/limits, hazard numeric tuning, or physical Studio verification is inferred from this parity audit.


## GameplayCatalog shelter candidate crosswalk — 2026-12-28

A direct cross-reference against `GameplayCatalog.GetBuildableIds(MapId)` found that several shelter candidate IDs are not currently registered for their intended maps. MapManifestCompiler now retains authoring diagnostics per shelter zone (`CandidateBuildableCatalogComplete`, `CandidateBuildableCatalogStatus`, `UnresolvedCandidateBuildables`, `GameplayCatalogStatus`) rather than silently treating the candidates as valid. Production requires GameplayCatalog.Status=Approved, RuntimeReady=true, NumericTuningApproved=true, all candidate identities resolved for the map, approved AllowedBuildables, physical bounds and a positive StructureLimit.

| Map | Candidate crosswalk result |
|---|---|
| HollowForest | `KIT_NOISE_DECOY` is unresolved; GameplayCatalog has `ITEM_NOISE_DECOY` instead. Owner must decide whether this is a rename or a distinct item. `KIT_NOISE_DAMPENER` and `KIT_CONCEALED_SHELTER` exist but remain Draft. |
| ForgottenValley | `KIT_FLOOD_BARRIER`, `KIT_SIGNAL_BEACON`, `KIT_EMERGENCY_LIGHT`, `KIT_REINFORCED_SHELTER` all exist and are map-allowed, but remain Draft/OwnerReviewRequired. |
| RookeryFairgrounds | `KIT_CROWD_BARRIER` is unregistered; `KIT_EMERGENCY_LIGHT` and `KIT_REINFORCED_SHELTER` are registered only for ForgottenValley. |
| AshglassFoundry | `KIT_COOLANT_LINE` and `KIT_WORKLIGHT` are unregistered; `KIT_REINFORCED_SHELTER` is registered only for ForgottenValley. |
| CinderlineRidge | `KIT_SMOKE_FILTER`, `KIT_WATER_HOSE`, `KIT_EMERGENCY_BEACON` are unregistered; `KIT_REINFORCED_SHELTER` is registered only for ForgottenValley. |

No GameplayCatalog entries were invented or changed by Agent 3. These exact candidates remain in the design register with owner-review diagnostics; no ShelterPlace interaction or production allowlist is authored.
