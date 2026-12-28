# Codex Start Prompt — Five-Map Runtime Conformance and Implementation

**Project:** Ruined Season / AFTERLIFE  
**Status:** Reusable engineering handoff. It does not grant permission to publish, deploy, bypass readiness gates or alter unapproved game rules.  
**Primary evidence:** [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]] and [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]].

## Mission

Reconcile and implement the five approved V1 map contracts so Codex can safely author, validate and integrate them through Roblox Studio MCP. Build from the canonical vault specifications into one versioned manifest pipeline and one integrated runtime source branch.

Do not start by editing five separate map definitions. First establish which source branch is authoritative for the current task, resolve the duplicated data sources, and create a deterministic manifest-to-runtime projection.

## Hard invariants

1. V1 has exactly five map/threat combinations:
   - HollowForest — Warden — EmbodiedHunter.
   - RookeryFairgrounds — Bellman — EmbodiedHunter.
   - AshglassFoundry — Breaker — EmbodiedHunter.
   - ForgottenValley — Tempest — EnvironmentController.
   - CinderlineRidge — Wildfire — EnvironmentController.
2. Every map must support one Survivor against one human-controlled controller (1v1) as its minimum playable match. Every required objective is sequentially completable by one Survivor.
3. Tempest and Wildfire are controller-only environmental systems. Do not create a monster avatar, melee ThreatSpawn or invisible humanoid fallback for them.
4. Keep all maps non-runtime-ready while required manifest/catalog versions, numeric values, assets, rights/provenance, adapter dependencies or test evidence are unresolved.
5. Never replace TBD with guessed dimensions, coordinates, progress, cooldowns, yields, costs, spread rules, asset IDs, PlaceIds or other tuning.
6. Extraction readiness is not individual escape. Each Survivor's escape is separately validated and recorded server-side.
7. Optional objectives never gate extraction. Required resources must have deterministic fallback paths.
8. Do not equate a source edit, test file, validator result or successful MCP call with runtime correctness.

## Required context — load progressively

**Always load first:**
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[API Contracts/MapLoader - API Contract]]
- [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]]
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]

**For the active map only, load:**
- Its YAML manifest from [[Games/Project 001 - Ruined Season/Design/Maps/Manifests]]
- Its map specification under [[Games/Project 001 - Ruined Season/Design/Maps]]
- Its controller art/ability bible.
- The specific objective, resource, shelter, hazard or controller API contracts the task touches.

Do not bulk-load unrelated cosmetic candidates, shop briefs or all 105 shop asset prompts during a map task. Preserve all applicable cross-cutting invariants.

## Phase 0 — read-only repository and Studio preflight

Before any write:
1. Inspect the exact `enginejank-arch/Afterlife` branch, head SHA, open PRs and parent/base relationship.
2. Compare `main`, `implementation/five-map-runtime-registration` and `implementation/five-map-greybox-authoring`. They are distinct, diverged source states; do not assume their file contents are combined.
3. Fetch the actual current versions of MapLoader, MapCatalog, MapManifestCatalog, ObjectiveService, ObjectiveInteractionAdapter, EscapeCoordinator, both controller services/effect catalogs, MatchPlaceBootstrap, MatchRuntimeService, generator and validator.
4. Record which branch supplies each service and identify overlapping edits before creating an integration branch.
5. Verify the current Studio MCP instance, `studio_id`, universe/place identity, test environment, active DataModel, Rojo mapping and repository commit. Reacquire identifiers after Studio reopen.
6. If Roblox Studio MCP is not connected, continue with static research and code only; do not claim Studio execution.

## Phase 1 — establish one canonical manifest pipeline

The YAML manifests are the design content authority. The following are currently duplicated sources and must not be independently edited as competing truth:
- Five YAML manifests and SharedCatalog.
- MapManifestCatalog.lua.
- Embedded map data in BuildFiveMapGreyboxes.lua.
- Embedded expected data in ValidateFiveMapGreyboxes.lua.

Implement or specify a deterministic build-time compiler which:
- Parses and schema-validates all five YAML manifests plus SharedCatalog.
- Validates unique IDs and every cross-reference.
- Validates objective DAGs, required/optional separation, final extraction readiness, solo semantics and failure propagation.
- Validates named route endpoints, region adjacency, objective-region assignments and extraction connectivity.
- Validates item/kit/buildable/recipe/resource references and deterministic fallback paths.
- Validates ability/action/effect mappings, allowed phases/regions, warnings, active/recovery timing and cleanup.
- Emits a canonical normalized manifest hash and version bundle.
- Generates the Luau projection and Studio authoring input from the same parsed object.
- Generates validator expectations from that same compiled object, not from manually copied tables.
- Fails closed on missing/duplicate IDs, invalid enums, unresolved required TBDs, incomplete effect mappings or unapproved numeric values.

Record compiler version, input manifest hashes and output hashes. Do not call MapManifestCatalog a production compiler until it proves lossless coverage of the required schema.

## Phase 2 — close confirmed field-level mismatches

The current static audit records these issues. Re-fetch the current source before fixing; do not assume an older line is unchanged.

1. **Template folder:** greybox-authoring MapLoader defaults to `RuinedSeasonMaps`; runtime-registration MapLoader defaults to `AfterlifeMaps`; manifests/authoring contract/generator instructions disagree. Select one canonical folder value and apply it through the integration branch, source config, authoring docs and tests.
2. **ObjectiveType:** MapManifestCatalog.node defaults to `RequiredObjective`, which ObjectiveService does not accept. Use a shared enum: Primary, Secondary, Preparation, FinalEscape, Threat (or a separately approved versioned migration).
3. **RequiredProgress:** production ObjectiveDefinitions require a finite positive value; do not use the generator's omitted/TBD placeholder as production content.
4. **ObjectivePoint:** runtime adapter requires ObjectiveId, server-resolved region, approved ProgressAmount, approved InteractionCooldownSeconds and ProximityPrompt. Generator output currently lacks progress/cooldown attributes.
5. **ExtractionPoint:** EscapeCoordinator requires ExtractionMarkerId, InteractionCooldownSeconds and ProximityPrompt. Generator output currently uses ExtractionId and lacks cooldown.
6. **Ability definition:** controller services require AbilityId, EffectDefinitionId (except recognized intel actions), CooldownSeconds, WarningSeconds, ActiveSeconds, AllowedPhases and AllowedRegionIds. Warden Pounce/Root Snare also require their approved target movement value.
7. **Ability ID binding:** map-prefixed IDs must explicitly map to archetype effect IDs or intel/action types. WARDEN_SCENT_TRACE/WARDEN_ECHO_HOWL aliases do not currently match HF_SCENT_TRACE/HF_ECHO_HOWL. Do not infer names.
8. **Objective items:** current ObjectiveInteractionAdapter advances objective progress without enforcing YAML itemRequirements/fallbackPaths. Define an authoritative atomic operation joining inventory consumption and progress, keyed by a stable OperationId.
9. **Objective dependency drift:** fix the YAML/generator/validator mismatches:
   - RF_RESTORE_PUBLIC_LIGHTS depends on RF_RESTORE_FAIR_POWER in YAML, not empty.
   - AF_RESTORE_SAFETY_LIGHTS depends on AF_LOCATE_CONTROL_STATION in YAML, not empty.
10. **Branch composition:** the inspected greybox-authoring MatchPlaceBootstrap does not contain the gameplay composition present on the separate runtime-registration branch. Reconcile the full graph explicitly; do not mix partial source states.
11. **Map version:** generated prototype revisions are not approved MapVersion/catalog versions. Keep RuntimeReady=false and all production version fields TBD until approved.

## Phase 3 — build a narrow end-to-end vertical slice

Do not generate five production maps simultaneously. First prove one map per controller mode:
- One embodied hunter slice, beginning with the map and Threat selected by the owner/implementation backlog.
- One environmental controller slice, beginning with the corresponding disaster map.

Each vertical slice must prove:
- match admission at 1 Survivor + 1 correct human controller;
- profile/session readiness before match start;
- map template/version validation and correct spawn/controller mode;
- objective definitions and every objective point resolve;
- item requirements and fallbacks work atomically;
- ability/effect definitions initialize, validate region and phase, warn, apply, recover and clean up;
- individual escape works independently from extraction readiness;
- match result, reward/return and disconnect cleanup remain consistent;
- client HUD/controller UI represents authoritative snapshots without claiming uncommitted success.

Only after independent review of both controller modes should five-map batch authoring begin.

## Phase 4 — Studio generation and physical review

Greybox scripts write prototype models to Workspace and intentionally keep them PrototypeOnly/RuntimeReady=false. Run them only after:
- correct Studio instance and isolated test place are confirmed;
- the generator revision/commit is recorded;
- a safe backup/rollback path is available;
- the task is read-only until owner-approved authoring execution.

After generation:
- run the semantic validator;
- inspect the model hierarchy and exact marker attributes;
- walk all main and alternate routes with real Survivor and controller rigs;
- test spawn/first-objective protection and spawn separation;
- test shelter placement exclusions;
- inspect objective/escape prompts on client and server;
- test smoke/rain/fog/fire/flood and Threat telegraphs for route/UI visibility;
- profile frame time, memory, network and streaming on representative devices;
- record screenshots/video and raw logs.

A connected metadata graph is not physical traversal proof. A passing semantic validator is not playability proof.

## Phase 5 — branch integration and release gates

- Create one integration branch from the approved current base.
- Port the chosen change sets in dependency order; resolve overlapping MapLoader/MatchService/ObjectiveService/RoleService/MatchPlaceBootstrap edits.
- Verify startup constructs all gameplay services before MatchArrivalService begins admission.
- Verify reverse-order cleanup on failed startup and shutdown.
- Keep Studio generator tooling and tests out of production Rojo mappings unless deliberately required.
- Do not merge a branch merely because GitHub labels it mergeable.
- Do not change MapCatalog RuntimeReady or version fields until all authored content and runtime gates pass.
- Do not publish or deploy without explicit owner approval.

## Required deliverables for each Codex work slice

1. Branch/head SHA and comparison against integration base.
2. Exact files changed and owning modules.
3. Manifest IDs and version fields affected.
4. Schema/conformance report (including unresolved IDs/TBDs).
5. Runtime dependency graph and server/client ownership notes.
6. Test commands and executed results (separate source-written from Studio-executed).
7. Studio target identity and evidence, if Studio tests ran.
8. Open blockers and owner decisions; never mark unknown as passed.

**Definition of done:** source and generated data match one canonical manifest revision; schema checks fail closed; runtime integration is composed; one-Survivor progression and controller counterplay are verified in Studio; no required values remain TBD; physical geometry and device/performance criteria pass; and release evidence is independently reviewable.

Until then, maps remain design/prototype content and non-runtime-ready.


## Compiler pipeline requirements (mandatory)

Before generating or hand-editing map data, read [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

The compiler is not present in the inspected source tree. Treat the document as the required design target, not as an already implemented tool.

Codex must:
- Use one host-side strict YAML parser + JSON Schema 2020-12 structural validation + separate semantic validation; do not parse YAML in live Roblox runtime.
- Add explicit Prototype and Production build modes. Prototype mode may preserve TBDs but must emit only PrototypeOnly/RuntimeReady=false greybox artifacts and must not fabricate RequiredProgress/cooldowns/yields/costs. Production mode rejects all unresolved required values.
- Create per-map GreyboxLayoutProfiles for provisional region transforms/landmark/blockout geometry; do not hide provisional coordinates in the generator or promote them into final map balance values.
- Generate Luau data, Studio authoring input, validator expectations and lock/report artifacts from one typed IR.
- Keep full digests/version locks server-side; do not place full SHA-256 strings in replicated attributes. Recursively deep-freeze generated nested Luau tables.
- Change MapLoader to compare the complete nine-field template/catalog version bundle, not MapVersion alone.
- Reconcile the current PR #14 and #16 bases/overlapping files before selecting a branch integration head.
- Reconcile the README testing-policy conflict before adding CI workflow files.

## Current branch preflight delta

PR #14 and PR #16 remain open draft PRs on different bases (main versus codex/rs-od065-queue-shop-integration-v3) and overlap in six map-authoring/runtime files. Neither has been merged. The inspected branch has no map compiler, schema, generated data directory or GitHub Actions workflow. Do not report otherwise.


## Controller-mode branch blocker

The current `implementation/five-map-greybox-authoring` MapLoader is not a valid five-map runtime loader: it requires ThreatSpawn for every map and unconditionally places a physical Threat there. This contradicts the two environmental-controller maps.

Use the mode-aware implementation as the basis for integration:
- Internal enum: `EmbodiedHunter` or `EnvironmentController`.
- YAML `environment-controller` must be explicitly normalized to `EnvironmentController`.
- EmbodiedHunter: require ThreatSpawn; reject ControllerAnchor; physical Threat placement is allowed.
- EnvironmentController: require ControllerAnchor; reject ThreatSpawn; never place a monster Threat rig.
- Align MapCatalog, MapManifestCatalog/generated IR, MapLoader, DisasterControllerService, authoring contract, template validator and MatchPlace composition on this one enum.

Do not merge the current greybox-authoring MapLoader as-is. The mode-aware loader still needs the complete nine-field template/catalog version-bundle comparison described above.


## Manifest-status and loader-test rules

- Do not treat YAML `compatibility` fields as map design. Move branch-relative status into a compatibility report keyed by exact branch/commit. Keep one project-level template-folder config.
- Do not parse `unresolvedRequiredValues` prose to decide Production readiness. Compute unresolved typed field paths from the normalized IR.
- The current MapLoaderRuntimeReadinessTest returns at the RuntimeReady gate and proves only fail-closed behavior. Add controlled-catalog positive fixtures for both EmbodiedHunter and EnvironmentController, plus one-field-at-a-time full version-bundle mismatch tests. Preserve the existing fail-closed test.


## New branch-stack and ObjectivePoint compiler blockers — mandatory Codex preflight

Before porting or implementing the five-map runtime, read:
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]

The current draft source is split:
- PR #21 / codex/rs-three-map-manifest-authoring contains the five-map YAML and Studio authoring branch.
- PR #35 / codex/rs-matchplace-manifest-compiler-integration and PR #40 / codex/rs-threat-service contain a separate MatchPlace/ThreatService stack.
- These branch stacks are divergent. Establish an explicit integration base, source head and port/merge plan before changing code. Do not assume that PR #21 YAML is in PR #40's compiler input.

The current PR #21 draft YAML has ObjectivePoint-to-ObjectiveId/RegionId defects in Rookery, Ashglass and Cinderline. Its Studio greybox validator inspects generated Workspace prototypes against a hard-coded expected table; it does not parse/validate the YAML files. A green prototype validator is not YAML manifest conformance evidence.

The PR #40 code-side MapManifestCatalog and MapManifestCompiler omit the YAML Interactions and ObjectivePoints collections. Add these to the canonical typed source/projection and compiler output; enforce:
- ObjectivePoint ↔ InteractionDefinition ↔ ObjectiveId exact identity.
- canonical ObjectiveRegionId equality and map region membership.
- required/optional objective classification.
- extraction marker region consistency.
- stable MapVersion/ObjectiveGraphVersion and deterministic compiled crosswalk/hash.
No runtime adapter or audio event should infer IDs from part names, labels or a separately maintained table.

The PR #40 ThreatAbilityCatalog contains 21 IDs but all entries remain DesignOnly with TBD AudioProfileIds and EffectDefinitionId placeholders. Its ThreatService requires an injected AbilityRuntime, has no client event publisher and lacks per-request transition EventId/RequestRevision. Do not wire actual effects or sound until the runtime implementation, event bridge and approved profiles exist. EffectCommitted is not proof that CommitEffect succeeded.

PR #21 latest-head dependency snapshot: RF_RESTORE_PUBLIC_LIGHTS currently depends on RF_RESTORE_FAIR_POWER in YAML while the generator/validator expect no dependency. AF_RESTORE_SAFETY_LIGHTS now has no dependency in the latest fetched YAML and matches its expected table; older audit notes about an AF dependency are stale for this snapshot. Resolve the remaining Rookery difference from canonical design.

Keep all five maps RuntimeReady=false until the selected integrated branch validates the full manifest, server templates, controller modes, objective/interaction crosswalk, ability implementations, asset profiles and runtime behavior.


## Threat ability and environment-controller experience gates

Read [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

- There are 21 manifest AbilityIds, but current source effect catalogs/aliases do not yet provide a complete approved one-to-one/action crosswalk. Do not map by similar strings or invent a missing ability effect. Create a versioned approved AbilityCatalog with explicit action/effect key, timing, phases, allowed regions, cost/budget, counterplay and cleanup; fail compilation when any ability is unresolved.
- The current greybox generator emits ability IDs only. The runtime controllers require full effect-backed definitions; generated prototypes must remain non-runnable until these are approved.
- EnvironmentalController's player presentation remains unresolved. MapLoader does not physically place the controller player; ControllerAnchor is validated/stored but not operationally consumed in the inspected controller module; the client only creates a fixed panel. Require an owner-approved staging/camera/presentation policy before declaring Tempest/Wildfire complete.
- ObjectiveInteractionAdapter must check server-side ProximityPrompt.Enabled in the callback (or explicitly prove it is always enabled and domain-gated), independently verify marker/map identity, use server-side attempt rate limiting and require anchored/server-owned interaction markers.


## Effect asset hierarchy and WildfireRegionSet

Before generating effect definitions or hazard zones, read the asset hierarchy section of [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

Every EffectDefinitionId must have a versioned EffectAssetContract declaring required HazardZone descendants, class/count/attribute requirements, anchoring, warning assets and cleanup behavior. The current generator outputs RegionVolume only, but runtime effect handlers require concrete target folders/objects such as HazardWarnings, RootSnareTraps, FalseCallSound, ResonanceNodes, BreakableObstacles, ReinforcedBarriers, WindEffects, FloodSurface, PowerLights, StructuralWarnings, FuelNodes, SmokeEffects and EmberEffects. Validate them before match admission, not when a user first activates the ability.

For Cinderline Ridge, add a distinct WildfireRegionSet with FuelLoad, SpreadDelaySeconds and ConnectedRegions on every hazard region. This fire-spread graph is not the same as the normal traversal route graph. Never infer fire spread edges from route adjacency without approved design.


## Gameplay consequence and mitigation ownership

Read the gameplay consequence and firebreak sections of [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

- Do not equate particle emitters, sound playback or map attributes with a complete gameplay ability. For each Tempest/Wildfire ability, require a server-owned GameplayConsequenceContract specifying actual movement/physics/route/condition/objective impact, warning, counterplay, safe-route bound, expiry and cleanup. Any direct damage, wind force, water flow, smoke visibility effect, structural damage or falling-object collision requires approved rules; do not invent it.
- Cinderline SpreadService and DisasterControllerService read FirebreakActive but no writer is present in the inspected runtime/map source. Implement an authoritative firebreak placement/activation domain owner that atomically handles resource/kit consumption and region state. Do not set FirebreakActive from ObjectiveInteractionAdapter progress or client requests.


## Canonical manifest pipeline and extraction-region blockers — mandatory preflight

Before editing any five-map runtime, read [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]].

The current source is not one pipeline:
- PR #21 YAML manifests contain the authored Interactions and ObjectivePoints.
- PR #21 Studio generator and validator use independent hard-coded map/objective/region tables and do not parse the YAML.
- PR #35 MapManifestCatalog/MapManifestCompiler is another hand-authored Luau projection. It omits Interactions, ObjectivePoints and ExtractionRegionId.
- MapLoader retains template marker folders separately from compiled manifest data and does not establish complete template-to-manifest point parity.

Verified current-head state:
1. Rookery, Ashglass and Cinderline have 15/18 ObjectivePoint rows with the wrong ObjectiveId and RegionId. Their InteractionDefinition ObjectiveIds are individually correct; the points are the incorrect side of the crosswalk.
2. Generated objective markers are built from the generator's table, not the YAML. The validator tests those generated objects against its own expected table, not the YAML.
3. The extraction generator uses the last region in the ordered region array. Forgotten Valley therefore places the marker in FV_UNDERGROUND_SHELTER instead of FV_MOUNTAIN_EVAC_ROUTE. Ashglass places it in AF_BREAK_ROOM_SHELTER instead of AF_SHIPPING_BAY. Its YAML extraction region is also currently wrong. The validator only counts extraction BaseParts.
4. Rookery RF_RESTORE_PUBLIC_LIGHTS currently has a YAML dependency on RF_RESTORE_FAIR_POWER while the generator and validator expect no dependency. Latest Ashglass AF_RESTORE_SAFETY_LIGHTS dependency is empty and matches the generator/validator; do not reuse stale earlier claims about AF dependency drift.

Required Codex behavior:
- Treat the vault YAML manifests and SharedCatalog as the authored source unless an explicit owner decision changes this.
- Build one strict parser/schema validation step in CI/build tooling, then generate a normalized typed manifest and its Luau/Studio projections from the same parsed data. Do not assume runtime Luau should parse YAML.
- Carry source revision, schema version and normalized content hash into generated artifacts. CI must fail if generated Luau or Studio inputs drift from YAML.
- Add explicit ExtractionRegionId to the schema and compiler. Never derive extraction semantics from the last ordered region.
- Compile Interactions, ObjectivePoints and ExtractionRegionId into immutable output. Validate PointId, InteractionId, ObjectiveId, RegionId, required/optional classification, and exact point-to-interaction-to-objective identity.
- Validate every ServerStorage marker against the compiled output, including marker names/attributes, world instance identity, progress/cooldown fields, and extraction identity/region.
- Add negative tests that mutate point ObjectiveId, RegionId, InteractionId and ExtractionRegionId independently and prove rejection.
- Run TestService checks in Studio Play/Run or Team Test, not Edit mode. Use StudioTestService when scripted multi-client tests are needed. Record test mode, place identity, source commit and output.
- Treat ProximityPrompt as UI/input only. Server validates permission, phase, active map/version, marker identity, distance, cooldown, rate, ownership/anchoring and required resource transaction.
- Distinguish static parser/compiler/validator evidence from Roblox Studio runtime and physical traversal evidence.

Do not fix the source by making only the validator's expected table agree with the generator. Remove duplicated semantic tables or generate them from the canonical normalized manifest. Keep all five maps DesignOnly / RuntimeReady=false until compiler, generated templates, runtime adapters and Studio tests agree.


## Runtime marker adapter cross-check — do not stop at attribute presence

Also inspect the current runtime-registration source branch before creating or binding markers:
- ObjectiveInteractionAdapter.lua SHA f0f1616e4bcdbf9642706bf63173d886c9df991e
- EscapeCoordinator.lua SHA 7ab7b4fd24ffffd80f7ad99dc4f0c60312ca0d1b

The adapter currently requires ObjectiveId, positive finite ProgressAmount, non-negative InteractionCooldownSeconds and a ProximityPrompt for every non-final ObjectivePoint. It rejects points on FinalEscape objectives and requires every non-final objective to be represented by at least one point. It then checks match phase, Survivor role, living character, distance, server raycast line of sight and cooldown before progress is committed.

However, this adapter does not consume InteractionId or RegionId from the point, compare it against an InteractionDefinition, verify template MapVersion, or explicitly validate marker anchoring/server ownership. It cannot prove a point is the correct authored interaction in the correct map region. The server-side range/raycast checks are valuable but not a replacement for the compiler's complete ID/region authorization.

EscapeCoordinator requires ExtractionMarkerId, InteractionCooldownSeconds and a ProximityPrompt; it validates role, match, phase, readiness, marker ID, distance, raycast LOS and cooldown. It does not compare extraction RegionId/ExtractionRegionId to the canonical map contract. PR #21 generator currently writes ExtractionId and omits the required cooldown, which is incompatible with this runtime adapter.

Do not rely on ProximityPrompt.Enabled as the security gate. Roblox documents that exploiters can fire prompt events even when server Enabled is false and can manipulate client-visible properties. Preserve independent server state, permission, distance, line-of-sight, phase and cooldown validation; additionally enforce exact point/interaction/map/version identity, marker ownership/anchoring and bounded request rates.

Keep runtime-required ProgressAmount and InteractionCooldownSeconds unresolved until approved. Attribute presence is not numeric approval and must not be fabricated to make Initialize succeed.


## Cinderline firebreak and suppression must not be conflated

Before implementing Cinderline, read section 12 of [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

Keep these domains separate unless the owner explicitly approves a combined operation:
- Required CR_ESTABLISH_FIREBREAK clearance objective (YAML costs Wood + RepairKit; fallback from Quarry; dossier describes cleared ground/water/approved tools).
- Proposed BUILDABLE_FIREBREAK_BARRIER (separate proposed BuildableId, BarrierKit and recipe).
- Proposed ITEM_WATER_CANISTER and ITEM_FIRE_SUPPRESSION_KIT (not currently emitted by any Cinderline resource node in the YAML).

Do not set FirebreakActive merely because the objective progress reaches its threshold. Define the authoritative clearance operation and region state, then have both SpotIgnition and WildfireSpreadService query it. Treat optional barrier placement and water suppression as separate resource/effect transactions with deterministic acquisition/refill paths. No change to objective inventory requirements or proposed catalog approval status without a deliberate owner decision.


## PR #21 draft review gate

Read [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]] before porting any PR #21 map manifest or controller-design content.

- PR #21 is an open draft on a separate branch, not the integrated runtime source.
- Its Cinderline manifest maps all six ObjectivePoints to CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK even though the objective and interaction definitions are distinct and its generator has a correct objective-region lookup. Do not copy this manifest or rely on the current validator; correct each point's ObjectiveId and RegionId, then add exact interaction-to-point-to-objective-region validation.
- PR #21 introduces an alternate SharedCatalog namespace (MAT_WOOD/TOOL_REPAIR_KIT/KIT_WATER_HOSE etc.). Reconcile this with the vault's ITEM_/BUILDABLE_/RECIPE_ schema through an explicit migration decision; do not mix both catalogs.
- The Disaster Controller Strategic Command Deck is a proposal, not an implemented camera/UI. It can be considered as a design candidate; do not claim Tempest/Wildfire presentation is complete until approved, implemented and Studio-tested.
- Keep PR #21 unmerged until the point defect, catalog namespace, wildfire region schema, controller UI implementation and branch overlap are resolved.


**Updated PR #21 point-table blocker:** the full audit found 15/30 ObjectivePoints wrong in three of five manifests: RookeryFairgrounds, AshglassFoundry and CinderlineRidge (five misbound points each). HollowForest and ForgottenValley currently match. Do not patch Cinderline only. Correct every point against its matching Interaction/Objectives/expected Region and add an exact tuple validator across all five maps. The current PR validator can pass these wrong records because it checks only whether the referenced objective and region exist.


**Additional PR #21 objective graph blocker (latest-head correction):** Rookery `RF_RESTORE_PUBLIC_LIGHTS` retains `RF_RESTORE_FAIR_POWER` in the PR #21 YAML, but the generator and validator set it empty. Ashglass `AF_RESTORE_SAFETY_LIGHTS` is empty in the current PR #21 YAML, generator and validator, while the vault-canonical manifest still specifies `AF_LOCATE_CONTROL_STATION`. Treat Rookery as an internal PR mismatch and Ashglass as an unresolved cross-authority design change. Resolve both from the canonical dossier/owner decision; do not describe the current Ashglass PR YAML as having a dependency it no longer contains.

The PR #21 manifests still use `RequiredPlayers: TBD_POSITIVE_INTEGER` on required objectives. Normalize the approved V1 1v1 rule to `RequiredPlayers=1` for every required objective. Do not invent RequiredProgress or other numeric tuning.


## Branch-stack and MatchPlace composition preflight — mandatory

Read [[Development Intelligence/Deep Research - Five-Map Branch Stack Reconciliation and MatchPlace Runtime Composition Audit 2026-12-27]] before creating an integration branch or editing bootstrap code.

Use the PR #40 head lineage as the candidate runtime base: PR #24 → #25 → #26 → #27 → #28 → #29 → #30 → #31 → #32 → #35 → #36 → #37 → #40. The map-authoring lineage PR #16 → #21 → #33 → #34 is divergent. Do not merge PR #21 wholesale into #40. Port only map YAML/SharedCatalog, Studio authoring tooling and non-duplicated design documents after repairing their schema/content. Preserve PR #40's MapLoader/compiler integration. PR #34's compiler/catalog blobs are identical to PR #35/#40; do not merge them twice. MapCatalog.lua is byte-identical between PR #21 and #40.

Current bootstrap/runtime blockers:
- PR #40 MatchPlaceBootstrap calls the readiness gate and starts admission/profile/monetization/shutdown services, but does not construct or start MatchService or MatchRuntimeService.
- MatchRuntimeService exists but is not listening to RosterCompleted/ProfileLoaded. Construct and start all runtime consumers before MatchArrivalService can emit admission events.
- MatchPlaceReadinessGate requires 43 modules; 8 are missing: RewardPolicy, ResultRetryScheduler, RewardRetryScheduler, ReturnRetryScheduler, DisconnectPolicy, SurvivorVictoryPolicy, MatchResultsStoreProvider and ReturnFailurePolicy.
- The gate only checks ModuleScript presence and MapCatalog runtime readiness; it does not prove that dependencies are constructed or the runtime graph is operational.
- MatchService uses MonsterControllerService/DisasterControllerService and their legacy effect catalogs. It does not invoke ThreatService.
- ThreatService requires an AbilityRuntime dependency exposing six methods, but no AbilityRuntime module or bootstrap injection exists. The readiness gate does not list AbilityRuntime.
- ObjectiveInteractionAdapter and TrustedInteractionAdapter are both present/required. MatchService wires ObjectiveInteractionAdapter; TrustedInteractionAdapter's manifest.Interactions contract is not emitted by the current MapManifestCompiler and it is not wired to MatchService. Choose one canonical interaction route before implementing more prompts or clients.

Required implementation sequence:
1. Freeze the PR #40 candidate base and produce a selective content integration from #21; preserve the newer #33/#35 code projection until it is generated from canonical YAML.
2. Complete YAML schema, ObjectivePoint/Interaction/ExtractionRegionId compiler parity and deterministic generated outputs.
3. Select and implement one interaction adapter contract; include map/version/region identity, safe request IDs, permissions, rate controls and objective/resource transaction semantics.
4. Select one Threat execution owner or explicit migration adapter; implement AbilityRuntime and connect ThreatService to MatchService/runtime lifecycle.
5. Supply and test all eight missing readiness dependencies.
6. Construct MatchService and MatchRuntimeService. Start MatchRuntimeService subscriptions before MatchArrivalService starts. Add bounded rollback and shutdown ownership for every constructed service.
7. Run parser/compiler/static tests, then Studio TestService Play/Run and multi-client tests, then physical map traversal/accessibility/device tests. Do not infer runtime correctness from PR mergeability or file presence.

Do not promote any map or start a live match from the current source snapshot. The maps remain DesignOnly / RuntimeReady=false and the readiness gate is intentionally blocking.


## PR #35 / PR #40 implementation reality — re-check before source edits

Read [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

Preserve these verified candidate improvements from the newer PR line:
- MapLoader compares all nine catalog/template version-bundle fields.
- It enforces eleven unique Survivor starts and mode-specific ThreatSpawn/ControllerAnchor exclusivity.
- MapLoaderFiveMapTemplateContractTest has positive/negative fixtures for both modes and version-bundle mismatches.
- Luau MapManifestCompiler validates objective graph/solo/final escape semantics.

But do not overstate integration:
- MapManifestCompiler reads the manually authored Luau MapManifestCatalog, not YAML, and does not emit Interactions, ObjectivePoints or ExtractionRegionId.
- TrustedInteractionAdapter exists but is not injected by MatchService; the active MatchService still uses ObjectiveInteractionAdapter.
- No atomic item-consumption + objective-progress transaction is provided by the current interaction path.
- PR #40 ThreatService is not wired into MatchService/MatchPlaceBootstrap and needs a concrete six-method AbilityRuntime implementation. Its test uses a fake runtime.
- ThreatAbilityCatalog's EFFECT_<AbilityId> values and TBD profile data are placeholders, not approved handler bindings.
- Cinderline WildfireSpreadService expects FuelLoad, SpreadDelaySeconds and ConnectedRegions on every hazard-region instance; manifest compilation currently does not project this graph.

Do not generalize older MapVersion-only MapLoader findings to the PR #35/40 branch. Its full version-bundle check is present, but the PRs remain unmerged/draft and are not Studio-verified.


**Extraction placement blocker:** PR #21's builder places every extraction marker using the last element of `map.regions`, not the manifest's `extraction.regionId`. This misplaces Forgotten Valley in FV_UNDERGROUND_SHELTER instead of FV_MOUNTAIN_EVAC_ROUTE. Ashglass PR #21 YAML/builder place it in AF_BREAK_ROOM_SHELTER, while canonical map dossier/vault manifest specify AF_SHIPPING_BAY. Compile explicit ExtractionRegionId, make the builder consume it, and validate marker ID/region/world instance/readiness objective parity. A one-part extraction count is not validation.


**Threat presentation transport gate:** PR #40's ThreatService exposes request/status/snapshot methods, but the inspected source tree has no Threat-specific client controller or RemoteEvent publisher for ability transitions. Do not treat the server catalog/orchestrator as a completed HUD. Define a versioned server snapshot/transition payload with match/map version, request/event identity and revision ordering; implement the bridge and client controller, including recovery/polling, keyboard/gamepad/touch, accessibility, camera/staging and cleanup. The PR #21 command-deck proposal is not client implementation.


## Related PR branch isolation

Before borrowing new source, read section 13 of [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

- PR #46 extends PR #40 with MatchRuntimeService/results/reward/disconnect policies but does not change MatchPlaceBootstrap; the composition root remains open.
- PR #50 is a composition contract document only.
- PR #53 changes the all-five-map readiness gate on a separate base; do not assume it is in PR #46/#40.
- PR #54 is main-based and adds an anchored/queryable/Enabled/rate-limited ObjectiveInteractionAdapter plus atomic InventoryService. It deliberately rejects required-item markers until a transaction adapter is composed, does not inject InventoryService and does not atomically commit ObjectiveService progress.
- PR #41 is closed/unmerged and is not an active integration target.

Build one explicit integration branch. Preserve PR #54's fail-closed interaction security principles, but reconcile its Afterlife* marker schema and transaction API with the canonical five-map manifest/compiler before porting.


## PR #54 objective prompt hardening — preserve controls, do not overstate completion

The main-based PR #54 adapter provides useful candidate controls. Preserve these when reconciling the five-map implementation:
- server checks `prompt.Enabled == true`;
- target marker remains under active map model and ProximityPrompt remains a child of that marker;
- fixed target BasePart is Anchored and CanQuery;
- allowed match phase, living character, server-measured range and server raycast line of sight;
- per-marker cooldown and per-player token-bucket rate limiting;
- unique marker IDs and server-authored progress/action values.

But PR #54 explicitly returns `RequiredItemAdapterNotIntegrated` when a marker contains `AfterlifeRequiredItemId`. Its ObjectiveInteractionAdapter does not inject/call its new InventoryService, and objective progress remains a separate ObjectiveService call. Do not simply remove that fail-closed rejection or add a separate HasItem check followed by inventory consumption and progress update. Implement one transaction coordinator with a stable OperationId and expected inventory revision that atomically coordinates item consumption and objective progress/rollback, then wire it into the actual MatchService and MatchPlace composition.

PR #54 is based on main and must be reconciled with the PR #35/40 five-map compiler/MapLoader schema. Do not copy its `Afterlife*` marker attributes into the five-map template without a deliberate schema migration and generated validator update.


**Atomicity clarification:** PR #54's InventoryService transaction is atomic only for its own inventory state/revision/ledger. ObjectiveService has a separate state owner and progress ledger. Two sequential calls (consume inventory, then update objective, or vice versa) are not an atomic Objective+Inventory transaction. Implement a transaction coordinator with shared stable OperationId, prepare/commit semantics or a documented durable saga/reconciliation protocol. It must handle either domain rejecting, retry, duplicate/conflicting payload, interruption and rollback/compensation. The PR #54 changed-file list contains no new integration test for that cross-domain operation.


## Additional implementation branches found after PR #54

Read section 15–16 of [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]] before selecting source.

- PR #24–#27 form a separate stack: PR #24 mode-aware loader, PR #25 Inventory/Resource/Crafting/Shelter/TrustedInteraction modules, PR #26 results/return/MatchService changes, PR #27 ShutdownCoordinator. These PRs do not change MatchPlaceBootstrap; module ports still require composition. The PR #25 TrustedInteractionAdapter requires manifest interactions and its objective action still does not atomically consume RequiredItems.
- PR #33 adds identity-only MapManifestCatalog parity (MapId/Pillar/SurvivalPillar/Threat/ControllerMode) while leaving runtime unready; it does not prove YAML/content/point parity.
- PR #36 adds SurvivorStateService; PR #37 adds CombatService and is on the PR #40 ThreatService lineage. CombatService is not the six-method AbilityRuntime interface. Do not infer that ThreatService can run merely because CombatService is present.
- PR #51 improves MatchRuntimeService's PlayerRemoving race handling during initialization and adds a bounded retry scheduler/tests; it does not compose MatchPlaceBootstrap.
- PR #52 delays Threat-disconnect idempotency marking until the disconnect policy returns a valid outcome; it adds no test file in its changed-file list. Add explicit policy-failure/retry/duplicate tests.
- PR #55 is a separate main-based OD-069 matchmaking policy; do not assume it is integrated with the map/runtime branch.

No reviewed branch currently contains the full combined stack. Select one integration base and deliberately port/resolve overlapping files; never infer composition from Git history alone.
