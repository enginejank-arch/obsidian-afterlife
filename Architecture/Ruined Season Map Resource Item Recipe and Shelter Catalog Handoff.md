# Ruined Season — Map Resource, Item, Recipe and Shelter Catalog Handoff

**Date:** 2026-12-26  
**Status:** Candidate V1 catalog design; quantities and balance pending.

Source companion: [Research/63 — Map Resource, Item, Recipe and Shelter Catalog Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/63%20-%20AFTERLIFE%20Map%20Resource%20Item%20Recipe%20and%20Shelter%20Catalog%20Design.md).

## Candidate catalogs

- Shared items: wood, scrap, metal, cloth, food, medical supplies, electrical components, fuel cells, repair kits, field medkits and backup batteries.
- Forgotten Valley items/buildables: flood barrier kit, signal beacon kit, reinforced shelter and emergency light.
- Hollow Forest items/buildables: facility components, research samples, noise decoy, noise-dampening kit and concealed shelter.
- Shared recipes: field medkit, repair kit and backup battery; map-specific flood barrier, signal beacon, noise decoy, noise dampener and facility power pack.

The document maps the candidate resource regions to the existing objective graphs and sets rules that no required objective depends on paid items, a single random drop or an inaccessible resource. All quantities, weights, stack limits, node yields, respawn, structure health and costs remain unapproved.

No source modules, map assets, tests or runtime work were performed.


---

## Versioned map manifest draft set — 2026-12-26

Source Research/91 and three source-side YAML design drafts were added:
- Design/Maps/ForgottenValley.manifest.yaml
- Design/Maps/HollowForest.manifest.yaml
- Design/Maps/SharedCatalog.manifest.yaml

Both map drafts pin candidate objective IDs/dependencies, regions, resources, shelter zones, interactions, extraction markers and threat catalog IDs. SharedCatalog lists candidate item/buildable/recipe IDs. Every unresolved numeric or asset value remains explicit TBD. All files are marked design-only/runtimeReady=false and are not consumed by MapLoader.


## Catalog identifier and runtime schema reconciliation — 26 December 2026

See [[2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] for source Research/91 findings. Candidate catalog IDs require a strict separation between ItemId, KitItemId, BuildableId and RecipeId. ITEM_RESEARCH_SAMPLE/ITEM_NOISE_DECOY lack complete item definitions; KIT_NOISE_DECOY/KIT_FACILITY_COMPONENT have category ambiguity. ResourceService, CraftingService and ShelterService require richer definition fields than the current YAML projections. No IDs are renamed and no numeric values are invented here.


## 2026-12-28 implementation reconciliation — identities are not approved definitions

Agent 3 has now registered exact ResourceNodeIds for all five maps and authored matching NodeInstanceId attributes in the greybox generator. These are design identities only. ResourceId and Quantity remain unset. MapResourceDefinitionCompiler now requires NodeInstanceId membership in the canonical map set and checks that the physical node RegionId matches the selected ResourceId group's RegionId.

The map-by-map crosswalk exposed unresolved differences between the generator's node RegionIds/items and the current Resources group definitions. Examples:
- HollowForest: HF_NODE_SCRAP_01 is in HF_FACILITY_EXTERIOR while HF_DECOY_MATERIAL_CACHE is in HF_DEEP_WOODLAND; HF_NODE_METAL_01 and HF_NODE_RESEARCH_01 have no matching ResourceId group.
- ForgottenValley: FV_NODE_FOOD_01 is in FV_CIVIC_EMERGENCY_DISTRICT while FV_RESIDENTIAL_SUPPLIES is in FV_RESIDENTIAL_DISTRICT; FV_NODE_SCRAP_01 is in the residential district while its group is the flood corridor.
- RookeryFairgrounds: RF_NODE_LEDGER_01 has ITEM_INCIDENT_LEDGER with no ResourceId group or GameplayCatalog item candidate; the scrap and electrical node regions do not match their catalog groups.
- AshglassFoundry: the electrical and fuel node regions do not match AF_FURNACE_COMPONENT_CACHE; the metal node does not match either relevant group.
- CinderlineRidge: food, metal and scrap node regions do not match their resource group regions.

No ResourceId or region is silently reassigned. These discrepancies require map/content owner review before ResourceService initialization.

Crafting remains unapproved: no map-authored CraftingStations folder or station identities exist, and no station-tag/recipe compatibility is approved. Shelter zone IDs exist, but the generator's allowed buildable IDs do not fully match GameplayCatalog candidates; Rookery, Ashglass and Cinderline have no approved buildable candidates. Structure health, repair amount, placement bounds/limits and repair distance remain unapproved.

GameplayCatalog remains Draft / RuntimeReady=false / NumericTuningApproved=false. Resource yields, quantities, recipes, craft durations, structure health, repair amounts, placement limits and repair distances remain unset. The five-map deficiency ledger is [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Content Deficiency Report]].


### Shelter zone registry reconciliation — 2026-12-28

The audit found stale ShelterZones entries in MapManifestCatalog. The runtime catalog has now been reconciled to the five YAML manifests and generator:
- HollowForest: HF_SHELTER_FOREST_EDGE, HF_SHELTER_CLEARING.
- ForgottenValley: FV_SHELTER_RESIDENTIAL, FV_SHELTER_HIGH_GROUND, FV_SHELTER_UNDERGROUND.
- RookeryFairgrounds: RF_SHELTER_MAIN, RF_SHELTER_SERVICE.
- AshglassFoundry: AF_SHELTER_BREAKROOM, AF_SHELTER_CONTROL.
- CinderlineRidge: CR_SHELTER_CAMPGROUND, CR_SHELTER_RANGER.

Each zone now carries CandidateAllowedBuildables in the manifest. These are not approved buildable permissions. MapLoader validates exact ZoneId/RegionId/candidate-list markers, and MapInteractionManifestResolver resolves ShelterPlace by ZoneId and checks BuildableId against the candidate list. Production still requires an owner-approved AllowedBuildables list and PlacementValidationImplemented=true; those fields remain absent.
