# Five-Map Runtime Content Crosswalk — Agent 3

**Date:** 2026-12-28  
**Status:** Source identity contracts reconciled; owner approvals and physical verification remain open.  
**Scope:** Canonical map identities, YAML/Lua/generator parity, resource/shelter/hazard/Threat references, and runtime service handoff.  
**Rule:** This document does not change shared gameplay services or invent unapproved numeric tuning.

## 1. Canonical source boundary

The five YAML manifests are the design-authoring crosswalk. Runtime compilation currently consumes the Lua `MapManifestCatalog`; no YAML parser is wired into Roblox runtime. Static parity checks are therefore required to prevent drift.

All maps remain `MapVersion=TBD`, `ManifestStatus=DesignOnly`, `RuntimeReady=false`. The version equality checks are enforced even in Authoring compilation; no map is production-ready.

## 2. Confirmed five-map identity parity

Static source comparison confirms exact MapManifestCatalog ↔ YAML ↔ BuildFiveMapGreyboxes.lua parity for the following identities:

| MapId | Regions | Survivor spawns | ResourceNodeIds | ShelterZones | ProtectedVolumes | Objective interactions |
|---|---:|---:|---:|---:|---:|---:|
| HollowForest | 7 | 11 | 7 | 2 | 2 | 6 |
| ForgottenValley | 7 | 11 | 8 | 3 | 2 | 6 |
| RookeryFairgrounds | 8 | 11 | 7 | 2 | 2 | 6 |
| AshglassFoundry | 8 | 11 | 7 | 2 | 2 | 6 |
| CinderlineRidge | 8 | 11 | 8 | 2 | 2 | 6 |

Exact parity also holds for Threat ability IDs, Threat/controller start or controller-anchor IDs, extraction marker IDs, and all 30 Objective InteractionId/ObjectiveId/RegionId tuples.

### Canonical resource node identities

- HollowForest: HF_NODE_WOOD_01, HF_NODE_SCRAP_01, HF_NODE_METAL_01, HF_NODE_CLOTH_01, HF_NODE_MEDICAL_01, HF_NODE_ELECTRICAL_01, HF_NODE_RESEARCH_01.
- ForgottenValley: FV_NODE_WOOD_01, FV_NODE_SCRAP_01, FV_NODE_METAL_01, FV_NODE_CLOTH_01, FV_NODE_FOOD_01, FV_NODE_MEDICAL_01, FV_NODE_ELECTRICAL_01, FV_NODE_FUEL_01.
- RookeryFairgrounds: RF_NODE_WOOD_01, RF_NODE_SCRAP_01, RF_NODE_METAL_01, RF_NODE_CLOTH_01, RF_NODE_MEDICAL_01, RF_NODE_ELECTRICAL_01, RF_NODE_LEDGER_01.
- AshglassFoundry: AF_NODE_WOOD_01, AF_NODE_SCRAP_01, AF_NODE_METAL_01, AF_NODE_CLOTH_01, AF_NODE_MEDICAL_01, AF_NODE_ELECTRICAL_01, AF_NODE_FUEL_01.
- CinderlineRidge: CR_NODE_WOOD_01, CR_NODE_SCRAP_01, CR_NODE_METAL_01, CR_NODE_CLOTH_01, CR_NODE_FOOD_01, CR_NODE_MEDICAL_01, CR_NODE_FUEL_01, CR_NODE_ELECTRICAL_01.

The generator writes `NodeInstanceId=ManifestNodeId` and `NodeIdentityStatus=CanonicalDesignIdentityOnly`. This is stable identity only, not a resource definition. `ResourceId` and `Quantity` remain unset.

## 3. Shelter zone registry — mismatch resolved

The initial audit found stale ShelterZones in MapManifestCatalog. The catalog is now reconciled to the YAML and generator definitions:

| MapId | ZoneId | RegionId | CandidateAllowedBuildables |
|---|---|---|---|
| HollowForest | HF_SHELTER_FOREST_EDGE | HF_FOREST_EDGE | KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER |
| HollowForest | HF_SHELTER_CLEARING | HF_SHELTER_CLEARINGS | KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER |
| ForgottenValley | FV_SHELTER_RESIDENTIAL | FV_RESIDENTIAL_DISTRICT | KIT_FLOOD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| ForgottenValley | FV_SHELTER_HIGH_GROUND | FV_HIGH_GROUND_SHELTER_ZONES | KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| ForgottenValley | FV_SHELTER_UNDERGROUND | FV_UNDERGROUND_SHELTER | KIT_FLOOD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| RookeryFairgrounds | RF_SHELTER_MAIN | RF_FIRST_AID_PAVILION | KIT_CROWD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| RookeryFairgrounds | RF_SHELTER_SERVICE | RF_SERVICE_YARD | KIT_CROWD_BARRIER, KIT_EMERGENCY_LIGHT |
| AshglassFoundry | AF_SHELTER_BREAKROOM | AF_BREAK_ROOM_SHELTER | KIT_COOLANT_LINE, KIT_WORKLIGHT, KIT_REINFORCED_SHELTER |
| AshglassFoundry | AF_SHELTER_CONTROL | AF_CONTROL_LOFT | KIT_FIRE_SUPPRESSION, KIT_WORKLIGHT |
| CinderlineRidge | CR_SHELTER_CAMPGROUND | CR_CAMPGROUND_SHELTER | KIT_SMOKE_FILTER, KIT_WATER_HOSE, KIT_REINFORCED_SHELTER |
| CinderlineRidge | CR_SHELTER_RANGER | CR_RANGER_STATION | KIT_SMOKE_FILTER, KIT_EMERGENCY_BEACON |

`CandidateAllowedBuildables` are design candidates, not runtime permissions. The generator writes that attribute separately from `AllowedBuildables`; approved allowlists remain absent.

MapManifestCompiler now preserves candidate lists, requires `ShelterPlace.TargetStableId` to reference a canonical ZoneId, requires `Placement.ZoneId` to match, and validates BuildableId against the candidate list during Authoring. Production requires approved `AllowedBuildables` and `PlacementValidationImplemented=true`.

MapLoader validates the exact physical ShelterZones set, including ZoneId, RegionId, candidate list and approved-list parity. MapInteractionManifestResolver resolves ShelterPlace by ZoneId and validates region/buildable eligibility.

## 4. Resource service handoff — identities complete, definitions incomplete

MapResourceDefinitionCompiler validates canonical NodeInstanceId membership and rejects physical RegionId values that differ from the selected ResourceId group's RegionId.

Unresolved resource work:
- Map each physical NodeInstanceId to an approved ResourceId group.
- Resolve region mismatches between node markers and resource groups.
- Confirm item normalization and GameplayCatalog membership.
- Approve resource yields, quantities, required tools, respawn policies and definition versions.
- Rookery's ITEM_INCIDENT_LEDGER still lacks an approved inventory/narrative collectible decision.

No ResourceId or Quantity is silently assigned. Current resource markers are identity-only; ResourceService cannot initialize them as production resources.

## 5. Crafting handoff — no authored stations

No map currently has a complete CraftingStations identity set. There are no approved station tags, station-to-recipe compatibility records, recipe versions, craft durations or interaction tuning. Craft/CraftBegin/CraftCommit intent schemas compile, but no map crafting interaction or physical station is fabricated.

Required owner work: approve station IDs/tags, recipe compatibility, inventory costs, duration/cooldown, interruption and completion rules.

## 6. Shelter/buildable handoff — candidate lists only

The zone identity and candidate buildable crosswalk is now exact. Still unresolved:
- Candidate IDs must be reconciled with GameplayCatalog; Rookery, Ashglass and Cinderline candidates are not all present as approved catalog entries.
- Approved `AllowedBuildables` lists and `PlacementValidationImplemented=true`.
- Physical footprint bounds and spatial placement exclusions.
- Structure limits, structure health, repair amount, repair distance, decay and ownership rules.
- Objective/extraction corridor protection and collision validation.

No candidate is promoted to an approved permission.

## 7. Hazard and Threat handoff

### Hazards
MapLoader validates the exact manifest Regions set against HazardZones region folders with anchored positive-size RegionVolume parts. Generator region tuples match MapManifestCatalog exactly.

HazardId/RegionId/HazardType compile, but HazardWarnings/HazardEffects assets and lifecycle definitions are missing. Wildfire FuelLoad, SpreadDelaySeconds and ConnectedRegions are unapproved and absent. Map-specific cleanup/reversal and effect definition versions remain required.

### Threat
Threat ability identities match across catalog, YAML and generator. MapLoader validates exactly one server-only Configuration per compiled AbilityId. This is identity parity only.

Still required: approved per-map ability profiles, AllowedRegionIds, eligible target/effect definitions, telegraph/effect asset IDs and versions, numeric tuning, and reversible world-state cleanup. Agent 2 owns these gameplay decisions.

## 8. Runtime template contract

MapLoader requires:
- `ServerStorage/AfterlifeMaps/<MapId>`;
- exactly eleven unique Survivor BaseParts in `SurvivorSpawns`;
- the canonical ThreatSpawn or ControllerAnchor for the map's ControllerMode;
- `ObjectiveDefinitions`, `ObjectivePoints`, `ExtractionPoints`, `ResourceSpawns`, `ShelterZones`, `HazardZones`, `ThreatAbilityDefinitions` and `ProtectedVolumes`;
- exact Survivor spawn, ProtectedVolumes, ResourceNodeIds, ShelterZones, HazardZones region volumes and ThreatAbilityDefinitions identity sets.

MapInteractionManifestResolver resolves objective MarkerId references in the active map clone, resource NodeInstanceIds in the server-only resource source folder, and ShelterPlace targets through the server-only ShelterZones folder.

## 9. Physical content, streaming and verification boundary

The Studio generator creates procedural greybox geometry and stable markers, not production art. The repository contains no RBXL/RBXMX or production mesh/texture/audio asset set. No Studio generation, physical inspection, traversal/LOS test or playtest has been executed.

Workspace.StreamingEnabled and ModelStreamingBehavior are Studio-only settings and remain unverified. Collision groups, CanCollide/CanTouch/CanQuery, mobile streaming budgets, lighting/atmosphere and physical routes require MatchPlace inspection. Roblox research and official references are indexed in the Afterlife vault research note.

## 10. Verification

PR #79 GitHub Actions run #348 passed for the earlier source revision: 187 Luau files compiled, Rojo built default/match/test projects, and 78 merged-project test paths were validated. Subsequent shelter reconciliation changes require a fresh CI run. The workflow does not execute TestEZ.

Current source test definitions: MapLoaderFiveMapTemplateContractTest 33 cases, MapInteractionManifestResolverTest 15 cases, MapResourceDefinitionCompilerTest 13 cases. These counts describe source cases, not executed tests.

## 11. Coordination references

- PR #63 — Agent 3 five-map authoring/content source branch.
- PR #79 — consolidated current-head map/runtime integration branch.
- PR #59 — resource compiler/service integration; resource owner must confirm physical node → ResourceId mapping and Rookery ledger identity.
- PR #60 — crafting and shelter service stack; catalog owner must approve buildables, recipes, placement and repair tuning.
- Agent 1 owns runtime factory/composition and map admission.
- Agent 2 owns Threat target/effect eligibility and match gameplay.
- Agent 4 owns presentation and client-side map feedback.

**Readiness decision:** All five maps remain DesignOnly, MapVersion=TBD and RuntimeReady=false. Source identity parity is substantially improved; production world content and physical verification remain incomplete.
