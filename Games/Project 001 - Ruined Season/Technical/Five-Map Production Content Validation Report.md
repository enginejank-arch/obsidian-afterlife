# Five-Map Production Content — Agent 3 Validation Report

**Date:** 2026-12-28  
**Owner:** Agent 3 — Map Content and World Systems  
**Current integration:** [PR #79](https://github.com/enginejank-arch/Afterlife/pull/79)  
**Source authoring:** [PR #63](https://github.com/enginejank-arch/Afterlife/pull/63)  
**Vault handoff:** [Obsidian PR #130](https://github.com/enginejank-arch/obsidian-afterlife/pull/130)  
**Status:** Canonical source identities reconciled; production content and physical verification incomplete.

## 1. Current canonical five-map register

All five V1 maps remain mandatory:
- HollowForest — Warden / Monster / EmbodiedHunter.
- ForgottenValley — Tempest / Disaster / EnvironmentController.
- RookeryFairgrounds — Bellman / Monster / EmbodiedHunter.
- AshglassFoundry — Breaker / Monster / EmbodiedHunter.
- CinderlineRidge — Wildfire / Disaster / EnvironmentController.

All five remain MapVersion=TBD, ManifestStatus=DesignOnly and RuntimeReady=false.

## 2. Source-level content delivered

Static source comparison confirms exact parity between MapManifestCatalog, all five YAML manifests and BuildFiveMapGreyboxes.lua for:
- MapId, version identity and ordered region IDs;
- eleven canonical Survivor spawn IDs per map;
- exact ResourceNodeIds per map;
- exact ShelterZones ZoneId/RegionId/CandidateAllowedBuildables (2/3/2/2/2 zones);
- two ProtectedVolumes IDs per map;
- Threat ability IDs and Threat/controller start anchors;
- extraction marker IDs;
- all 30 objective InteractionId/ObjectiveId/RegionId tuples.

The generator authors non-empty greybox region/landmark geometry and stable markers for spawns, objectives, extraction, resource nodes, shelter zones, hazard region volumes, ProtectedVolumes and Threat ability identities. It does not author production art or approved gameplay tuning.

## 3. Compiler and runtime contracts

- MapManifestCompiler compiles the Lua MapManifestCatalog; YAML remains the design-authoring crosswalk and no runtime YAML parser is wired.
- Compiler output includes ResourceNodeIds, CandidateAllowedBuildables, typed interactions and hazard definitions.
- Supported intent schemas: Objective, Resource, Craft, CraftBegin, CraftCommit, ShelterPlace, ShelterCommit and ShelterRepair.
- ShelterPlace requires a canonical ZoneId, matching Placement.ZoneId and a BuildableId in the zone candidate list during Authoring. Production requires approved AllowedBuildables and PlacementValidationImplemented=true.
- Resource groups require ResourceDefinitionStatus=Approved in Production.
- Hazard effects require approved EffectDefinitionId/Version and RuntimeEffectImplemented=true in Production; unapproved numeric/eligibility fields are stripped.
- MapLoader validates exact Survivor spawn names, ProtectedVolumes IDs, ResourceNodeIds, ShelterZones markers/candidate/approved lists, HazardZones RegionId folders/RegionVolume parts and ThreatAbilityDefinitions AbilityId sets.
- MapResourceDefinitionCompiler validates canonical NodeInstanceId membership and RegionId-to-ResourceId-group consistency.
- MapInteractionManifestResolver resolves Objective MarkerId references in the active clone, Resource NodeInstanceIds in the server-only resource folder, and ShelterPlace through server-only ZoneId markers.

## 4. Current test source coverage

| Suite | Authored cases | Execution state |
|---|---:|---|
| MapLoaderFiveMapTemplateContractTest | 33 | Not run by TestEZ |
| MapInteractionManifestResolverTest | 15 | Not run by TestEZ |
| MapResourceDefinitionCompilerTest | 13 | Not run by TestEZ |
| MapManifestCompilerTest | Assertion-based | Compiled by CI only on earlier revision |
| MapManifestCatalogIdentityTest | Assertion-based | Compiled by CI only on earlier revision |

PR head test.project.json has 67 unique paths; all paths exist in the current source branch. Earlier GitHub Actions run #348 passed 187 Luau file compilations, Rojo builds for default/match/test projects and validation of 78 merged-project test paths. That run predates the latest shelter-zone reconciliation and is not evidence for the current head. A fresh CI run is required. TestEZ is not executed by the existing workflow.

## 5. Cross-system deficiencies

### Resources
ResourceNodeIds are stable design identities only. NodeInstanceId=ManifestNodeId and NodeIdentityStatus=CanonicalDesignIdentityOnly. ResourceId and Quantity remain unset. Several node-to-ResourceId/RegionId mappings remain inconsistent. Resource yields, quantities, required tools, respawn policies and item catalog membership require owner approval. Rookery's ITEM_INCIDENT_LEDGER lacks an approved inventory/narrative collectible decision.

### Crafting
No complete map-authored CraftingStations identity set, station tags, recipe compatibility or approved craft durations exist. Intent schemas compile, but no physical stations or crafting interactions are fabricated.

### Shelters
Zone identities and CandidateAllowedBuildables now match YAML and generator. Candidate lists are not runtime permissions. GameplayCatalog compatibility remains incomplete, particularly Rookery, Ashglass and Cinderline. Approved AllowedBuildables, placement validation, footprint bounds, structure limits, structure health, repair amount/distance and route exclusions remain unresolved.

### Hazards
Hazard region folders and RegionVolume identities are exact and validated. HazardWarnings/HazardEffects assets and lifecycle definitions are missing. Wildfire FuelLoad, SpreadDelaySeconds and ConnectedRegions are absent/unapproved. Reversible cleanup and effect definition versions remain required.

### Threat
Threat ability identities are exact and validated. Approved per-map profiles, AllowedRegionIds, eligible targets/effects, telegraph assets/versions and numeric tuning remain Agent 2/catalog-owner work.

### Physical world
No committed RBXL/RBXMX, production meshes, textures or audio assets exist in the repository. The Studio generator/validator have not been run. Lighting/Atmosphere/Sky, collision groups, CanCollide/CanTouch/CanQuery, traversal, line-of-sight, streaming settings and mobile budgets remain unverified.

## 6. Roblox Studio and streaming boundary

The active map clone is loaded from ServerStorage into Workspace. Workspace.StreamingEnabled and ModelStreamingBehavior are Studio-only settings; no Roblox Studio integration is exposed in this session. No actual Studio configuration, generated template inspection, physical bounds, collision/traversal test, device profile or multiplayer playtest is claimed.

## 7. Required next work

1. Run a fresh CI validation on the current PR #79 head.
2. Execute the Studio generator and semantic validator through a real Studio integration.
3. Inspect every generated map's geometry, spawn orientation, traversal, objective/extraction corridors, hazard/shelter volumes, collision and line-of-sight.
4. Configure and profile Workspace streaming and collision groups in MatchPlace, including minimum supported devices.
5. Obtain owner approvals for resource mappings/tuning, crafting stations/recipes, shelter buildable allowlists/placement/repair, hazard effects/wildfire graph and Threat target/effect profiles.
6. Author/import production environment assets and Lighting/Atmosphere/Sky.
7. Run map-specific automated tests in TestEZ, solo 1v1, full-roster and multiplayer playtests; attach per-map evidence.
8. Keep all maps RuntimeReady=false until every required gate passes.

## 8. Launch decision

No map is complete because its manifest parses or its greybox generator exists. Runtime readiness requires physical template existence, version-pinned identities, complete interaction/resource/crafting/shelter/Threat/hazard references, approved tuning, automated tests, Studio inspection and playtest evidence.

**Current result:** Source identity parity substantially improved. All five maps remain DesignOnly, MapVersion=TBD and RuntimeReady=false.
