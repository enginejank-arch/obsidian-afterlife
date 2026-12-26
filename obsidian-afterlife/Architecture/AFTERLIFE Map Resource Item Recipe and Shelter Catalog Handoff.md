# AFTERLIFE — Map Resource, Item, Recipe and Shelter Catalog Handoff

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
