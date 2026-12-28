# Ruined Season — MapManifestCompiler and Catalog Registry API Contract

**Version:** 1.0  
**Status:** Proposed contract — owner approval pending; partial source implementation in draft PR #79  
**System:** Versioned Map Content / Runtime Projection / Catalog Validation  
**Execution boundary:** The contract remains design-only and owner approval is pending. Partial source implementation exists in Afterlife PR #79; no Studio execution, physical asset verification, Luau test execution, publishing or deployment is claimed.

## 1. Purpose

MapManifestCompiler validates the canonical Lua MapManifestCatalog runtime projection and compiles it into server-owned structures consumed by MapLoader, ObjectiveService, ResourceService, CraftingService, ShelterService, ThreatService and trusted interaction adapters. The five YAML manifests remain the design-authoring crosswalk; no YAML parser is currently wired into the Roblox runtime, so static parity must be maintained.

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
- ResourceNodeSetVersion, exact ResourceNodeIds and resource definitions;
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


## 2026-12-28 implementation evidence addendum — Agent 3 resolver

This addendum records a draft source implementation; it does not change this contract's Proposed / owner-approval-pending status.

Afterlife PR #69 requires an explicit ResolveInteractionManifest(mapData, manifest) factory binding. Agent 3 has implemented the resolver in draft child PR #70:
- Source module: src/server/Services/MapInteractionManifestResolver.lua.
- Contract: Design/MapInteractionManifestResolverContract.md.
- Entry point: MapInteractionManifestResolver.Resolve(mapData, compiledManifest).

The resolver returns a dictionary keyed by InteractionId, with each definition carrying the fields consumed by TrustedInteractionAdapter. It binds active world instances by unique MarkerId attributes, not by names. Resource interactions are checked against server-only NodeInstanceId source markers and are later resolved to active instances by ResourceService.

**Outstanding:** MapManifestCompiler / MapManifestCatalog still need to emit the nonempty compiled Interactions dictionary. Numeric progress/range/cooldown values and recipe/buildable/station references remain owner-approved inputs, not Agent 3 defaults. No production interaction manifest or RuntimeReady grant is implied.


## 2026-12-28 implementation evidence addendum — compiled interactions

This addendum records draft source implementation only; the contract remains Proposed / owner approval pending.

Agent 3's draft PR #72 now extends MapManifestCatalog and MapManifestCompiler to emit the keyed Interactions dictionary consumed by TrustedInteractionAdapter and MapInteractionManifestResolver. It includes six objective interaction identities per map, exact target/objective/region references, role/phase allowlists and strict objective coverage. Agent 3's draft PR #70 provides the stable MarkerId-to-instance resolver.

The compiler deliberately does not invent RequiredProgress, ProgressAmount, MaxDistance or CooldownSeconds. These fields remain unset in authoring manifests and are required for Production compilation. Resource, Crafting and Shelter interaction targets still require their respective approved definitions and physical marker references; the current six-per-map projection covers objective interactions only.

No source PR or passing unit test constitutes approval of this API contract or RuntimeReady status.


## 2026-12-28 current-head integration correction

The current source implementation is consolidated in Afterlife PR #79. It now includes the stable interaction resolver, compiled objective Interactions dictionary, exact canonical spawn and ProtectedVolumes checks, and the five-map authoring pipeline.

The previous addendum's statement that MapManifestCompiler / MapManifestCatalog still needed to emit Interactions is superseded: draft PR #79 supplies that projection. Numeric objective/interaction tuning remains unset and production compilation rejects missing values. Resource/Crafting/Shelter interactions still require approved catalog definitions and physical marker references.

MapVersion is now consistently TBD across MapCatalog, MapManifestCatalog, YAML manifests and generated greybox templates. The compiler rejects manifest/runtime MapVersion mismatches even in authoring mode. This is not a production version pin and does not change the Proposed / owner-approval-pending status of this API contract.


## 2026-12-28 implementation state — resource identity, typed interactions and fail-closed world gates

Draft PR #79 now implements the following source contracts:

- `ResourceNodeIds` is an exact per-map identity set shared by YAML, MapManifestCatalog, the compiled manifest and MapLoader. Each generated ResourceSpawns BasePart has `Name = ManifestNodeId = NodeInstanceId` and `NodeIdentityStatus=CanonicalDesignIdentityOnly`. ResourceId and Quantity remain unset.
- MapResourceDefinitionCompiler rejects NodeInstanceIds outside the canonical set and rejects a physical node RegionId that does not match its ResourceId group's RegionId.
- The compiled interaction schema supports Objective, Resource, Craft, CraftBegin, CraftCommit, ShelterPlace, ShelterCommit and ShelterRepair. The five maps currently author only the six objective interactions per map; resource/crafting/shelter interactions are not fabricated.
- Hazard compilation preserves HazardId, RegionId and HazardType but strips unapproved FuelLoad, FloodEligible and FirebreakActive fields. Production requires an effect definition ID/version and RuntimeEffectImplemented=true.
- Shelter zones remain PrototypeOnly until AllowedBuildables and PlacementValidationImplemented=true are authored and approved.
- Resource groups remain PrototypeOnly until ResourceDefinitionStatus=Approved. Production compilation fails closed on missing resource approval, hazard effects or shelter placement definitions.
- MapVersion is TBD consistently across MapCatalog, MapManifestCatalog, YAML and generated templates. Compiler equality is enforced even in authoring mode.

The per-map source/content gaps are recorded in [Five-Map Runtime Content Deficiency Report](https://github.com/enginejank-arch/Afterlife/blob/agent3/map-content-runtime-integration-20261228/Design/FiveMapRuntimeContentDeficiencyReport.md). The API contract remains Proposed and no map is RuntimeReady.


## Hazard region volume runtime contract — 2026-12-28

MapLoader now validates the exact compiled manifest Regions set against the physical HazardZones hierarchy. Every region must resolve to one uniquely named child folder whose RegionId attribute matches and which contains an anchored, positive-size RegionVolume BasePart. This rejects missing, duplicate, unexpected and unbounded region references before the template is admitted.

This is spatial reference validation only. It does not imply HazardWarnings/HazardEffects exist or that disaster/wildfire effects can run. Production hazard readiness still requires approved effect definition IDs/versions, runtime effect implementation and wildfire connectivity/tuning where applicable.


## Threat ability identity validation — 2026-12-28

MapLoader now validates that the server-only ThreatAbilityDefinitions folder contains exactly one Configuration for every compiled manifest ThreatAbilities entry. Name must equal the AbilityId attribute; missing, duplicate and unexpected ability identities reject the template.

This does not imply target eligibility or effect implementation. AllowedRegionIds, approved per-map ability profiles, telegraph/effect definition IDs and numeric ability tuning remain Agent 2/catalog-owner requirements.


## Objective interaction marker identity — 2026-12-28

The generated ObjectivePoints marker for each compiled Objective interaction must have MarkerId=TargetStableId and matching ObjectiveId and RegionId. The resolver verifies unique stable marker identity in the active map clone. Static source parity confirms all 30 Objective interaction ID/objective/region tuples match the five greybox generator definitions.


## Streaming and collision verification boundary — 2026-12-28

The active map clone is loaded into Workspace from a ServerStorage template. Workspace.StreamingEnabled is a Studio-only property and cannot be set from an ordinary Script. ModelStreamingBehavior, streaming radii/integrity, model decomposition and device performance must be verified in the actual MatchPlace.

Collision, touch and query behavior are independent: CanCollide, CanTouch and CanQuery must be audited separately. Server-side spatial checks must use bounded query parameters and stable IDs; client Touched/ProximityPrompt signals are not authoritative. No Workspace streaming configuration, collision-group setup or physical traversal verification is claimed by the source-only PR.


## Shelter zone candidate and resolver contract — 2026-12-28

The five canonical map ShelterZones records are now reconciled across MapManifestCatalog, YAML and the procedural generator: HollowForest 2, ForgottenValley 3, RookeryFairgrounds 2, AshglassFoundry 2 and CinderlineRidge 2. Each record includes ZoneId, RegionId and CandidateAllowedBuildables.

CandidateAllowedBuildables is design metadata only. It is not a gameplay permission. MapManifestCompiler copies the candidate list, requires ShelterPlace.TargetStableId to match a canonical ZoneId, requires Placement.ZoneId to match the target and verifies BuildableId belongs to the zone's candidate list during Authoring. Production requires a separately approved AllowedBuildables list and PlacementValidationImplemented=true.

MapLoader validates exact physical ShelterZones markers (Name/ZoneId, RegionId, candidate list, approved list when present). MapInteractionManifestResolver resolves ShelterPlace by ZoneId and checks the same region/buildable constraints. The physical marker stores CandidateAllowedBuildables; the Approved AllowedBuildables attribute must remain absent until owner approval.


## Shelter active-clone reference and placement-bound contract — 2026-12-28

MapLoader now retains ShelterZones in the active map clone, hides the marker parts, disables collision/touch and keeps CanQuery enabled. mapData.ShelterZones points to the active clone so ShelterPlace targets satisfy active-map ancestry validation. ResourceSpawns and ProtectedVolumes remain server-only template references.

MapManifestCompiler requires:
- non-empty CandidateAllowedBuildables;
- any Approved AllowedBuildables list to be non-empty and a subset of the candidate list;
- a boolean PlacementValidationImplemented flag;
- for Production, approved AllowedBuildables, PlacementValidationImplemented=true, PlacementBounds={CFrame=CFrame, Size=Vector3 with positive finite components}, and StructureLimit as a positive integer;
- ShelterPlace target ZoneId and Placement.ZoneId equality, and interaction RegionId equality with the zone.

MapInteractionManifestResolver independently checks Placement.ZoneId against the canonical ZoneId. CandidateAllowedBuildables remains design metadata and does not grant placement permission. No current map has an authored ShelterPlace intent or production-approved footprint bounds/limits.


## Full active-world interaction schema

The repository contract is maintained at [Design/MapInteractionManifestContract.md](https://github.com/enginejank-arch/Afterlife/blob/agent3/map-content-runtime-integration-20261228/Design/MapInteractionManifestContract.md). It specifies the MapData active-clone/server-only reference split, compiled ShelterZones schema, ShelterPlace schema, Objective/Resource/Craft target resolution, and the Agent 1 client ZoneId fencing requirement. The map-specific interaction catalog currently authors only six Objective interactions per map; no ShelterPlace/Craft/Resource intent is approved.


Physical ShelterZones parity is also fail-closed: when PlacementBounds is approved, the active marker BasePart.CFrame and Size must exactly equal PlacementBounds.CFrame/Size; the marker StructureLimit attribute must equal the compiled StructureLimit. MapLoader and MapInteractionManifestResolver independently validate this. Current prototype markers have no approved bounds/limit and remain identity/range anchors only.


The five Obsidian map manifests have also been reconciled to the current source register. They preserve design-only objective/route/resource group detail while carrying exact spawn, resource node, shelter, hazard, interaction and objective-point identity sets. ResourceGroupId remains TBD. The YAML design files are not compiler input; the implemented MapManifestCompiler consumes the server-side Lua MapManifestCatalog.


Shelter candidate crosswalk diagnostics: `MapManifestCompiler` resolves CandidateAllowedBuildables against `GameplayCatalog.GetBuildableIds(MapId)`. Compiled zones expose CandidateBuildableCatalogComplete, CandidateBuildableCatalogStatus, UnresolvedCandidateBuildables and GameplayCatalogStatus. Production requires the GameplayCatalog itself to be Approved, RuntimeReady and NumericTuningApproved, all candidate IDs to resolve for the map, approved AllowedBuildables to be a subset of both candidates and map catalog IDs, and valid physical bounds/limits. Unknown candidate IDs remain visible in Authoring diagnostics but never become runtime permissions.
