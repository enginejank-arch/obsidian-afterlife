# Ruined Season — P1 Map Catalog Source Alignment and Authoring Crosswalk

**Date:** 26 December 2026  
**Status:** Static source/design reconciliation; proposed, owner/content approval pending  
**Source evidence:** Afterlife Research/91 and Design/Maps/*.manifest.yaml; current MapLoader/ObjectiveService; Vault item/resource/crafting/shelter/threat contracts  
**Execution boundary:** Vault-only design. No source edits, map assets, compiler, tests, Studio/runtime execution or playtesting.

## 1. Authoring sources reviewed

The current source repository contains three map content drafts:
- Design/Maps/ForgottenValley.manifest.yaml
- Design/Maps/HollowForest.manifest.yaml
- Design/Maps/SharedCatalog.manifest.yaml

All state schemaVersion 1, manifestStatus/catalogStatus design-only and runtimeReady=false. TBD values are intentional blockers. These files are not consumed by current MapLoader.

Canonical Vault references:
- [[Map Manifest and Objective Graph Design]]
- [[Architecture/Ruined Season Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]]
- [[ResourceService - API Contract]]
- [[InventoryService - API Contract]]
- [[CraftingService - API Contract]]
- [[ShelterService - API Contract]]
- [[ThreatService - API Contract]]

## 2. Current runtime projection

MapLoader requires a Model at ServerStorage/AfterlifeMaps/MapId with direct SurvivorSpawns Folder, ThreatSpawn BasePart, ObjectiveDefinitions Folder, ResourceSpawns Folder and ShelterZones Folder. It validates these classes, clones the map for Workspace, removes server-only marker folders from the clone and returns the original template marker references in its map context.

ObjectiveService reads direct Folder/Configuration children under ObjectiveDefinitions and the attributes ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape. Dependencies are comma-separated AND prerequisites.

Current source limitations:
- MapLoader.LoadMap accepts MapId + MatchId only; it does not accept/pin MapVersion.
- MapLoader's returned context does not carry MapVersion, ContentRevision or catalog versions.
- ObjectiveService.InitializeObjectives accepts MapId + MatchId and stores no ObjectiveGraphVersion.
- Current MapLoader does not parse InteractionDefinitions or ExtractionMarkers.
- Current ObjectiveService has no trusted world-interaction adapter and uses a team-level final escape boolean.
- Current ObjectiveService RequiredPlayers means distinct contributors over the objective lifetime, not simultaneous contributors.
- Current map templates/assets are absent from source.

The compiler contract therefore must validate rich YAML first and project a compatibility representation to current runtime folders only as a future, separately authorized implementation. It must not claim versioned manifest integration exists.

## 3. Existing stable candidate IDs and graph semantics

Keep the source Research/91 IDs as the candidate namespace unless the owner approves a versioned rename.

### Forgotten Valley
Required:
- FV_RESTORE_POWER
- FV_RESTORE_COMMS depends on FV_RESTORE_POWER
- FV_CLEAR_EVAC_ROUTE runs in parallel
- FV_STAGE_EVACUATION depends on FV_RESTORE_COMMS and FV_CLEAR_EVAC_ROUTE
- FV_FINAL_EVAC depends on FV_STAGE_EVACUATION; extraction readiness only

Optional:
- FV_RESCUE_SURVIVORS
- FV_RESTORE_BEACONS (depends on power)

Regions:
ResidentialDistrict, CivicEmergencyDistrict, UtilityDistrict, FloodCorridor, MountainEvacuationRoute, HighGroundShelterZones.

### Hollow Forest
Required:
- HF_DISCOVER_ACCESS
- HF_RESTORE_FACILITY depends on HF_DISCOVER_ACCESS
- HF_PREPARE_EXTRACTION depends on HF_RESTORE_FACILITY
- HF_ACTIVATE_EXTRACTION depends on HF_PREPARE_EXTRACTION
- HF_FINAL_ESCAPE depends on HF_ACTIVATE_EXTRACTION; extraction readiness only

Optional:
- HF_RECOVER_RESEARCH
- HF_ESTABLISH_SAFE_ROUTE (depends on HF_DISCOVER_ACCESS)

Regions:
ForestEdge, DeepWoodland, FacilityExterior, FacilityInterior, UndergroundFacility, ShelterClearings, ExtractionCorridor.

Individual escape is owned by EscapeCoordinator and recorded by SurvivorStateService. A final objective is not proof that any specific player escaped.

## 4. Candidate item/catalog crosswalk findings

The SharedCatalog draft currently defines shared item entries:
MAT_WOOD, MAT_SCRAP, MAT_METAL, MAT_CLOTH, SUPPLY_FOOD, SUPPLY_MEDICAL, MAT_ELECTRICAL, MAT_FUEL, TOOL_REPAIR_KIT, SUPPLY_MEDKIT and POWER_BACKUP_BATTERY.

The Hollow Forest manifest also references ITEM_RESEARCH_SAMPLE and ITEM_NOISE_DECOY. These appear in mapSpecificItems but do not have full item definitions in sharedItems. Their category, stackability, metadata, ownership/use behavior and output/consumer must be authored.

Ambiguous kit/buildable identifiers:
- KIT_FLOOD_BARRIER, KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER;
- KIT_FACILITY_COMPONENT, KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER.

The manifest lists KIT_* values as both map-specific items/buildable kits and ShelterZone.allowedBuildables. ShelterService expects BuildableId; InventoryService expects ItemId; CraftingService outputs item definitions. Define a crosswalk:
- BuildableId identifies the structure definition.
- KitItemId identifies the inventory item consumed to place it.
- RecipeId creates the KitItemId.
- ShelterService validates BuildableId + KitItemId mapping and commits placement.
Do not assume the strings are interchangeable just because the prefix is KIT_.

Additional ambiguity:
- ITEM_NOISE_DECOY and KIT_NOISE_DECOY both appear; decide whether one is a consumable decoy and the other a placeable structure kit, or remove one through owner review.
- KIT_FACILITY_COMPONENT appears as both a buildable kit candidate and a facility component/material concept; choose one category and consumer.
- RECIPE_FV_REPAIR_KIT and RECIPE_FV_BACKUP_BATTERY are listed in SharedCatalog.shared recipes despite the FV prefix. This may be intentional; do not rename IDs without a versioned migration.
- SUPPLY_MEDICAL and SUPPLY_MEDKIT are distinct candidate items; define whether medical supply is a crafting ingredient and medkit a consumable output.

## 5. Resource catalog gap

Map manifests currently list nodeId, itemId, regionId, yield and respawn. ResourceService definitions require more:
- ResourceId/DefinitionVersion;
- MapId/MapVersion;
- NodeType;
- SpawnRegionId and SpawnCount;
- RespawnPolicy/RespawnDelayProfile;
- CollectionDuration;
- InteractionRange;
- RequiredTool;
- MaximumConcurrentClaims;
- node revision and collection generation.

Each map node must reference one approved ResourceId and one ItemId. Stable node identity binds MatchId + MapVersion + NodeInstanceId + CollectionGeneration. A respawn creates a new generation; an old request cannot collect the new node.

## 6. Recipe catalog gap

SharedCatalog lists recipe IDs and a few required fields, but the full CraftingService contract needs:
- RecipeId, RecipeVersion, CatalogVersion;
- input ItemIds/quantities/metadata constraints;
- output ItemIds/quantities/server metadata;
- station/tag/region;
- allowed phase/role;
- duration/cancellation profile;
- per-player/team/match caps;
- objective prerequisites/unlock;
- visibility/discovery;
- operation schema version.

Every recipe input/output must resolve to the item catalog. Every BuildableKit output must map to exactly one BuildableId. CraftingService commits inputs/outputs atomically through InventoryService; it never places the world structure.

## 7. Buildable/shelter catalog gap

ShelterZone drafts currently include zoneId, regionId, footprintBounds, allowedBuildables and structureLimit. ShelterService requires:
- BuildableId/DefinitionVersion;
- KitItemId and recipe link;
- footprint/orientation/placement bounds;
- max health/material profile;
- repair recipe;
- protection/resistance tags;
- allowed shelter-zone tags;
- player/team/match structure limits;
- threat interaction tags;
- presentation asset key.

Zone validation must preserve spawn, objective, resource and extraction corridors. Exact footprints and coordinates remain TBD until map assets exist.

## 8. Threat ability catalog gap

Map drafts list ability IDs:
- Forgotten Valley: FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK.
- Hollow Forest: HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP.

Each ID requires a versioned ThreatService ability definition with archetype, phase allowlist, cooldown/resource cost profiles, targeting/range, telegraph/effect/recovery, domain effect route, animation/audio/VFX cue IDs, survivor counterplay and accessibility equivalents. The manifest's abilityCatalogVersion remains TBD and cannot be compiled as a production version.

## 9. Compiler and version pinning

The compiler must:
- validate unique stable IDs and catalog versions;
- reject missing/duplicate/cyclic objective dependencies;
- reject item/recipe/buildable/ability cross-reference gaps;
- project ObjectiveDefinitions into current Folder/Configuration attributes;
- deterministically serialize dependencies to the current comma-separated AND form;
- project server-only InteractionDefinitions/ExtractionMarkers for trusted adapters;
- preserve server-only marker folders outside the cloned client-visible map;
- validate required asset/marker presence and route obstruction;
- bind MapVersion and all catalog versions into immutable MatchContext and result;
- fail closed if any required value remains TBD;
- never hot-swap content in an active match.

## 10. Future ideas

- Item/Buildable ID crosswalk registry with automated duplicate/ambiguity detection.
- Resource node visualizer by region, generation and respawn policy.
- Recipe graph visualizer showing item sources/sinks and circular loops.
- Shelter zone obstruction checker over objective/resource/extraction corridors.
- Threat ability catalog preview linking telegraph, animation, audio, VFX and HUD.
- Map manifest compiler report showing exact projected Roblox folder/attribute tree.
- Catalog version diff and MatchId compatibility report.

## 11. Owner/content decisions still open

- Approve item/buildable ID namespace and kit crosswalk.
- Define ITEM_RESEARCH_SAMPLE, ITEM_NOISE_DECOY, KIT_NOISE_DECOY and KIT_FACILITY_COMPONENT semantics.
- Approve shared recipe ID naming and ownership.
- Approve resource nodes, yields, respawn, stack limits, weights and inventory capacity.
- Approve recipe quantities/costs/durations and output limits.
- Approve shelter footprints, health, limits, repair and protection.
- Approve threat costs/cooldowns/durations/effects and counterplay.
- Approve MapVersion/catalog migration and compatibility policy.
- Approve authored map assets/coordinates and extraction fiction.

## 12. Status

- [x] Source Research/91 YAML drafts reviewed.
- [x] Runtime MapLoader/ObjectiveService schema compared.
- [x] Candidate item/buildable identifier collisions recorded.
- [x] Resource/recipe/shelter/threat schema gaps recorded.
- [x] Versioned compiler boundary specified.
- [ ] Owner approval of catalog ID crosswalk.
- [ ] Numeric content values and map assets authored/approved.
- [ ] Compiler and runtime projection separately authorized.
- [ ] Verification separately authorized.

No source files, YAML drafts, map assets or tests were changed.


## Full candidate ID crosswalk

See [[../Research/2026-12-26 Ruined Season Map Catalog Crosswalk Table and Open Definitions]] for the full item/recipe/resource/shelter/threat/objective/interaction/extraction matrix. The source YAML remains design-only/runtimeReady=false.


## ObjectiveService source audit cross-reference

Objective graph compilation must preserve the current RequiredPlayers semantics (distinct contributors over the objective lifetime) until the owner approves a change, and must compile dependency failure propagation and ExtractionReady separately from individual escape. See [[../API Contracts/ObjectiveService - API Contract.]] revision 1.2.


---

## V1 five-map content expansion — 2026-12-27

OD-063 and OD-064 extend the authoring scope from the two historical map drafts to five approved V1 map/threat combinations and require each to support one Survivor plus one human controller. Current map specifications and design-only manifests are indexed in [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]].

The current V1 manifests preserve the existing Forgotten Valley and Hollow Forest objective IDs and add Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge. The new SharedCatalog.v1 draft retains distinct ItemId, KitItemId, BuildableId and RecipeId types, with proposed definitions for the three added maps.

The expansion does not resolve any previous runtime blocker:
- MapLoader still only recognizes ForgottenValley and HollowForest.
- No map templates or approved production geometry/markers are established by these documents.
- The rich manifests remain unconsumed by current MapLoader/ObjectiveService.
- MapVersion/catalog version pinning, trusted world interaction, environment-controller runtime context and individual escape are still required.
- Catalog numbers, asset IDs, coordinates and all balance values remain unresolved.

See [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] for the ordered source/contract/content work and [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]] for proposed greybox testing.

## Live Studio and integrated QA recheck — 2026-12-28

This continuation supersedes earlier notes that Studio access or execution was unavailable; it does not erase their historical evidence boundary. The source checkout observed later in this pass is `D:\Downloads\ruined season\ruined season`, branch `codex/ruin-season-integration-20261228`, HEAD `14ebfa97bad3f8a959d66350748c2ccc45838bcc`. Its shared sync advanced during this work, so the completed full QA run below was on earlier source HEAD `d6ea2f78b86e38dbb232c292d171e278ce531cdc`; the newer source head was not re-run here. Existing `.obsidian/` worktree data was left untouched.

### Five live authoring places

Studio Edit access was connected to all five cloud-persisted map places. Each has a matching map-specific `Greybox R1` under Workspace, a saved `VisualPass_PrototypeOnly` folder, and `RuntimeReady=false`, `ProductionArtApproved=false`, and `InteractionSystemsOperational=false`. No Studio content was edited or saved in this audit.

| Map | Greybox descendant count | SpawnCandidates children |
|---|---:|---|
| Hollow Forest / Warden | 297 | 2 Survivor, Warden start, extraction candidate |
| Forgotten Valley / Tempest | 204 | 2 Survivor, extraction candidate |
| Rookery Fairgrounds / Bellman | 269 | 2 Survivor, Bellman start, extraction candidate |
| Ashglass Foundry / Breaker | 243 | 2 Survivor, Breaker start, extraction candidate |
| Cinderline Ridge / Wildfire | 286 | 2 Survivor, extraction candidate |

This confirms a real divergence: the per-place R1 prototypes have human-readable candidate names and two Survivor candidates, while the source manifest/runtime identity contract and aggregate greybox authoring pipeline use eleven canonical `<prefix>_SURVIVOR_SPAWN_01..11` IDs. The per-place R1 models and aggregate generated package are distinct representations. Neither has been promoted to a production template. Reconcile the R1 authoring models with the canonical marker workflow before using them as templates; source parity alone does not close this physical identity gap.

The check was structural only. Collision, route traversal, protected-volume enforcement, objective interaction, solo/full-roster play, accessibility, streaming, performance, and controller behavior were not tested.

### Full QA on source HEAD d6ea2f78

Ran `npm run qa` with local pinned tool paths (Luau 0.751, Lune 0.11.2, `lune-test` 0.3.2, Rojo 7.8.1):

- Project and registration verification: PASS, 84/84 registered tests.
- Shop artwork: PASS, 18 catalog IDs and 36 SVG assets.
- Client contract checks: PASS.
- Luau syntax: PASS, 233 files.
- Rojo builds: PASS, default, MatchPlace and test projects.
- Lune test corpus: 44 passed, 23 failed, 17 blocked by Lune emulator limitations. Exact result JSON and per-suite logs were written under `.artifacts/qa/` at that checkout. Among map/world tests, map identity and manifest catalog identity passed; the five-map template contract was blocked by unsupported fake `Configuration`; hazard pause, interaction resolver, runtime readiness and resource definition compiler suites failed in the emulator. Do not treat any of these as Roblox Studio results or as proof of physical map readiness.

All five maps remain design/prototype content and `RuntimeReady=false`. This observation updates the crosswalk only; it does not approve missing catalog mappings, versions, numerical balance, assets, or production geometry.

### QA re-run at synchronized source HEAD c152326b

After the previous note, the source checkout advanced to `c152326ba99a8500732b6cd48ac2411b09d6cdce`. Re-ran the complete `npm run qa` against that head with the same pinned tools. Verification (84/84 registrations), shop artwork (18 IDs/36 assets), client checks, Luau compilation (233 files), and all three Rojo builds passed again. Lune returned the same 44 passed / 23 failed / 17 emulator-blocked totals. No source-map Studio instance was edited. This recheck supersedes the earlier d6ea2f78 QA result for the observed current source head; the two earlier result snapshots remain historical.
