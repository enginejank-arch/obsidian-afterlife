# Ruined Season — MapManifestCompiler and Catalog Registry API Contract

**Version:** 1.0  
**Status:** Proposed contract — owner approval pending; implementation pending  
**System:** Versioned Map Content / Runtime Projection / Catalog Validation  
**Execution boundary:** Design only. No compiler, source implementation, map assets, tests, Studio/runtime execution, publishing or deployment.

## 1. Purpose

MapManifestCompiler validates the authored versioned YAML map manifests and compiles them into the exact server-owned runtime structures and catalog snapshots consumed by MapLoader, ObjectiveService, ResourceService, CraftingService, ShelterService, ThreatService and trusted interaction adapters.

The compiler is the only projection boundary between rich authoring manifests and current Roblox runtime templates. A manifest is not runtime-ready merely because it parses.

## 2. Ownership

- MapManifestCompiler owns schema validation, cross-reference validation and deterministic runtime projection.
- MapLoader owns server map template loading/cloning/cleanup.
- ObjectiveService owns runtime objective progress.
- ResourceService owns resource node state.
- InventoryService owns item quantities and atomic inventory transactions.
- CraftingService owns recipe eligibility and craft transactions.
- ShelterService owns structure placement/health/protection.
- ThreatService owns ability activation/telegraph/effect orchestration.
- EscapeCoordinator owns individual extraction.
- MatchService owns match phase and outcome.
- MatchResultsRepository owns immutable result aggregate, not map content.
- ContentCatalogRegistry (logical registry) owns immutable item/recipe/buildable/ability definition snapshots and versions; no client can mutate them.

No content compiler may execute arbitrary scripts embedded in YAML or accept client-supplied definitions.

## 3. Manifest envelope

Required:
- SchemaVersion;
- ManifestStatus;
- RuntimeReady;
- MapId;
- MapVersion;
- ContentRevision;
- DisplayName/theme keys;
- ThreatArchetypeId;
- MapModelName;
- required runtime folder/class declarations;
- spawn marker IDs;
- regions;
- ObjectiveGraphVersion and objective definitions;
- ResourceNodeSetVersion and resource definitions;
- ShelterRegionSetVersion and buildable/zone references;
- RecipeCatalogVersion;
- ItemCatalogVersion;
- ThreatAbilityCatalogVersion;
- interaction definitions;
- extraction markers;
- accessibility/audio/lighting/performance profiles;
- unresolved/TBD register.

A design draft with RuntimeReady=false or any unresolved required field must fail production compilation. TBD tokens are never coerced to 0, 1, false, empty string, free, unlimited or disabled.

## 4. Runtime projection to current MapLoader/ObjectiveService

Current MapLoader expects ServerStorage/AfterlifeMaps/MapId Model with direct:
- SurvivorSpawns Folder with at least one direct BasePart;
- ThreatSpawn BasePart;
- ObjectiveDefinitions Folder;
- ResourceSpawns Folder;
- ShelterZones Folder.

Current ObjectiveService expects direct Folder/Configuration children under ObjectiveDefinitions with:
- ObjectiveId;
- Name;
- Description;
- ObjectiveType;
- RequiredProgress;
- RequiredPlayers;
- Dependencies as comma-separated AND prerequisite IDs;
- IsFinalEscape.

The compiler must validate the full rich manifest first, then project these compatibility fields. It must reject unresolved references, duplicate IDs, unsupported types and graph cycles before producing any runtime projection.

Current MapLoader only accepts MapId + MatchId and returns no MapVersion in its MapContext. Current ObjectiveService initializes with MapId + MatchId and does not bind ObjectiveGraphVersion. Future source changes must pass the exact MapVersion/ContentRevision/catalog versions through MapLoader and ObjectiveService. This is a documented integration gap, not an implemented feature.

## 5. Manifest version pinning

Every prepared match must pin:
- MapId;
- MapVersion;
- ContentRevision;
- ObjectiveGraphVersion;
- ItemCatalogVersion;
- ResourceNodeSetVersion;
- RecipeCatalogVersion;
- ShelterRegionSetVersion;
- ThreatAbilityCatalogVersion;
- MatchConfigVersion.

All gameplay services receive the same immutable versioned MatchContext. They reject context mismatch and stale revisions. A running match never hot-swaps manifest or catalogs. New content applies only to future matches.

## 6. Item catalog schema

Each item definition:
- ItemId;
- DefinitionVersion;
- CatalogVersion;
- Category;
- DisplayNameKey/DescriptionKey;
- IconAssetKey (not a raw client-supplied asset ID);
- StackLimit and Weight;
- MetadataSchemaVersion and allowed metadata keys;
- ItemUseBehaviorId where applicable;
- Consumable/unique/stackable classification;
- AllowedMaps/AllowedRoles;
- Trade/transfer restrictions;
- Source/Sink classification.

Quantities, weights, stack limits and capacity remain owner/content inputs. InventoryService owns actual quantities. ResourceService and CraftingService refer to ItemIds; they never create ad hoc item definitions.

## 7. Resource node schema

Each resource definition:
- ResourceId and DefinitionVersion;
- MapId/MapVersion;
- NodeType;
- SpawnRegionId;
- NodeInstanceId/SpawnMarkerId;
- SpawnCount;
- ItemId and Yield;
- RespawnPolicy/RespawnDelayProfile;
- CollectionDurationProfile;
- InteractionRangeProfile and LOS policy;
- RequiredToolItemId;
- MaximumConcurrentClaims;
- CollectionGeneration rules.

Map-specific node instances reference the resource definition and authored server marker. ResourceService owns claim/depletion/respawn; InventoryService owns the atomic item grant. The stable collection identity binds MatchId + MapVersion + NodeInstanceId + CollectionGeneration + UserId.

## 8. Recipe catalog schema

Each recipe:
- RecipeId, RecipeVersion, CatalogVersion;
- input ItemIds/quantities/metadata constraints;
- output ItemIds/quantities/server metadata;
- required station/tag and region;
- allowed phases/roles;
- craft duration/cancellation profile;
- per-player/team/match limits;
- objective prerequisites/unlock policy;
- visibility/discovery policy;
- operation schema version.

CraftingService resolves recipes only from the pinned catalog and commits all inputs/outputs through InventoryService.ApplyInventoryTransaction. BeginCraft is non-consuming. No recipe output is created without all required inputs being consumed atomically.

## 9. Buildable and shelter catalog schema

Each buildable:
- BuildableId and DefinitionVersion;
- KitItemId (the inventory item consumed for placement);
- RecipeId/RecipeVersion that crafts the kit;
- footprint/placement bounds/orientation;
- max health/material profile;
- repair RecipeId;
- protection tags/resistance profile;
- allowed shelter-zone tags;
- per-player/team/match structure limits;
- threat interaction tags;
- presentation asset key.

Separate ItemId from BuildableId. A kit item is consumed by ShelterService placement; a BuildableId defines the world structure. Do not overload one identifier for both roles unless an explicit versioned mapping defines the relationship.

Each shelter zone:
- ZoneId, RegionId, footprint bounds and placement rules;
- allowed BuildableIds;
- structure limits;
- excluded spawn/objective/resource/extraction corridors;
- map version and zone-set version.

## 10. Threat ability catalog schema

Each ability:
- AbilityId, ArchetypeId, DefinitionVersion, CatalogVersion;
- display/input localization keys;
- cooldown/resource cost profiles;
- activation phase allowlist;
- targeting/range/occlusion profile;
- telegraph/effect/recovery profiles;
- CombatService/MapHazard/ShelterService effect route;
- animation/audio/VFX cue IDs;
- survivor counterplay;
- accessibility equivalents and reduced-effects behavior;
- cleanup/expiry owner.

ThreatService orchestrates the ability. It does not directly mutate character health, shelter health, objective state or MatchService outcome.

## 11. Interaction and extraction schema

Each interaction:
- InteractionId;
- ActionType;
- ObjectiveId or domain entity reference;
- server-authored world instance/marker ID;
- allowed roles/phases;
- required item/tool rules;
- server-derived range/LOS/cooldown profile;
- progress/action mapping;
- source domain service;
- schema/version.

Each extraction marker:
- MarkerId;
- RegionId;
- server-authored world instance ID;
- prerequisite objective ID;
- EscapeCoordinator handler;
- allowed participant state/role/phase.

Final objective completion means extraction readiness only. Individual escape is a separate EscapeCoordinator/SurvivorStateService transaction. Generic ObjectiveService progress cannot mark a participant escaped.

## 12. Catalog consistency rules

- Every resource output ItemId exists in the pinned item catalog.
- Every recipe input/output ItemId exists.
- Every recipe BuildableKit output maps to exactly one BuildableId.
- Every buildable references a valid recipe and kit item.
- Every shelter zone allows only existing BuildableIds.
- Every threat ability exists in the pinned ability catalog and matches the map's ThreatArchetypeId.
- Every objective InteractionId resolves to exactly one interaction definition.
- Every extraction marker resolves to an authored server instance and final objective.
- No required objective depends on a paid item, single random node or optional objective.
- No shelter/hazard placement can permanently block spawn, objective, resource or extraction routes.
- No catalog or manifest changes during an active match.

## 13. Compiler API proposal

- MapManifestCompiler.new(dependencies)
- ValidateManifest(manifest) -> Valid | Invalid | UnsupportedSchema, validationReport, reason
- ValidateCatalogs(manifest, catalogs) -> Valid | Invalid | UnsupportedVersion, validationReport, reason
- CompileRuntimeProjection(manifest, catalogs) -> Compiled | Invalid | Pending | Unavailable, projectionOrNil, reason
- GetCompiledSnapshot(mapId, mapVersion) -> Found | NotFound | Pending | Unavailable, snapshotOrNil, reason
- GetReadiness(mapId, mapVersion) -> Ready | Pending | Failed, readinessSnapshot, reason
- Destroy()

Compiler output is deterministic and version-pinned. It must not create Roblox Instances in a client process. Runtime projection/asset materialization belongs to a separately authorized source/Studio implementation phase.

## 14. Existing draft crosswalk gaps

The current source YAML drafts are design-only/runtimeReady=false. They contain stable candidate objective IDs, regions, resource node IDs, shelter zones, interactions, extraction markers and threat ability IDs. The following gaps must be reconciled before compilation:
- SharedCatalog lists KIT_* IDs as map-specific items while manifests also use them as BuildableIds; separate KitItemId from BuildableId.
- ITEM_RESEARCH_SAMPLE and ITEM_NOISE_DECOY are referenced by Hollow Forest but are not fully defined in the sharedItems block.
- KIT_NOISE_DECOY and ITEM_NOISE_DECOY both appear; decide whether one is a crafted kit, one is an inventory consumable, or remove the duplicate concept through owner review.
- KIT_FACILITY_COMPONENT is a buildable kit candidate but also described as a material/component; define one canonical category and consumer.
- Shared recipe names RECIPE_FV_REPAIR_KIT and RECIPE_FV_BACKUP_BATTERY are listed under shared recipes; rename only through versioned ID migration if owner approves.
- Map resource node entries omit full ResourceService definition fields such as SpawnCount, NodeType, RespawnDelayProfile, CollectionDuration, InteractionRange, RequiredTool and MaximumConcurrentClaims.
- Shelter zones omit full BuildableDefinition fields such as KitItemId, health/material, repair recipe and protection tags.
- InteractionDefinitions and ExtractionMarkers are richer design folders; current MapLoader does not parse them.
- Objective graph dependencies in YAML arrays must compile to the current comma-separated AND attribute; the compiler must preserve deterministic order and reject missing/cyclic IDs.
- RequiredProgress/RequiredPlayers must be approved and checked against objective interaction/ledger budgets.
- Current ObjectiveService RequiredPlayers means distinct contributors over the objective lifetime, not simultaneous cooperation.
- Current MapLoader/ObjectiveService do not pin MapVersion/ObjectiveGraphVersion.

## 15. Future ideas

- Manifest compiler/linter with exact runtime projection preview.
- Catalog cross-reference graph and duplicate/ambiguous item/buildable ID detector.
- Map route-obstruction validator for shelter footprints and hazard volumes.
- Content revision diff tool with compatibility and rollback report.
- Objective graph failure-propagation visualization.
- Resource/recipe/buildable economy loop and softlock analyzer.
- Catalog schema migration manifest tied to MatchId MapVersion.
- Asset provenance/rights and performance budget validator.

## 16. Owner decisions

- Approve stable item/buildable ID namespace and kit mapping.
- Approve missing Hollow Forest item definitions.
- Finalize resource/item/recipe/buildable/threat catalogs.
- Finalize numeric balance and objective progress/cooperation semantics.
- Approve MapVersion/ContentRevision compatibility and migration policy.
- Approve map coordinates/assets/marker hierarchy and mobile budgets.
- Decide exact extraction fiction and optional content.
- Decide whether persistent personal housing is V1 or later.

## 17. Status

- [x] Existing YAML drafts reviewed against source MapLoader/ObjectiveService.
- [x] Item/resource/recipe/buildable/threat schemas proposed.
- [x] Version pinning and runtime projection boundary defined.
- [x] Candidate catalog identifier collisions/ambiguities recorded.
- [x] Numeric and asset unknowns preserved.
- [ ] Owner approval of catalog ID mapping and map graphs.
- [ ] Catalog definitions and numeric balance authored/approved.
- [ ] Map templates/assets and marker instances authored.
- [ ] Compiler and source runtime integration separately authorized.
- [ ] Verification separately authorized.

No source files, map assets, compiler code or tests were created.


## Streaming-safe interaction and asset ownership research delta — 27 December 2026

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].

**Contract implications — proposed until owner-approved schema migration**
- Add stable InteractionId-to-server-marker resolution and prohibit client-supplied target Instances or hierarchy paths.
- Add interaction role/phase/state, server range/LOS, work-time, rate-limit and operation-idempotency metadata.
- Add interaction presentation/streaming lifecycle metadata: client prompt may stream out, server objective state must not.
- Add collision authority, physics ownership policy, state authority and streaming policy to authored gameplay asset metadata.
- Define reliable state-revision/snapshot recovery for objective, route, hazard, inventory and individual escape state; transient VFX may be unreliable.
- Add a versioned accessibility profile that maps to PreferredTextSize, PreferredTransparency, ReducedMotionEnabled and audio category controls.

This note does not automatically amend API Version 1.0 to an approved implementation contract. A schema change requires a versioned proposal, migration/compatibility report and owner acceptance before Codex implements it.


## Current compiler-source correction — 27 December 2026

The compiler described above as a proposed contract now has a typed Luau implementation in draft PR #34 and a MatchPlace port in draft PR #35. It compiles the in-code `MapManifestCatalog` projection; it is not a YAML parser. Production compile remains fail-closed because all current map manifests/catalog versions are design-only or unresolved.

The next contract change should therefore specify how canonical Obsidian YAML is generated into or checked against the Luau catalog, with full field parity and versioned migration. Do not introduce two independent manually maintained authorities. The PR stack, current source hashes and remaining requirements are recorded in [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]].
