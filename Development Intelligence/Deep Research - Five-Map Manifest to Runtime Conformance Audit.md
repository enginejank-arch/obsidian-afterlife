# Deep Research — Five-Map Manifest to Runtime Conformance Audit

**Date:** 2026-12-27  
**Status:** Static cross-repository conformance audit. No Roblox Studio generator, validator, test or playtest was executed. No game source was changed in this pass.  
**Authority:** OD-063/OD-064, V1 Map Portfolio, five map dossiers and their five design-only YAML manifests.  
**Repositories checked:** `enginejank-arch/obsidian-afterlife` and `enginejank-arch/Afterlife`.

## 1. Executive result

All five V1 design manifests and the shared catalog are present. Symbolic item/buildable references are largely cross-resolvable, but there are multiple schema and source-of-truth mismatches between the YAML manifests, `MapManifestCatalog.lua`, the greybox generator, the greybox validator and the runtime service contracts.

**No map is runtime-ready.** All five YAML manifests declare `runtimeReady: false`; map and catalog versions remain TBD. The greybox `MapCatalog.lua` also marks every map `RuntimeReady=false`, and MapLoader rejects a map before template loading when the catalog says it is not ready. This fail-closed behavior is correct and must remain.

### Static inventory

| Content | Count | Readiness interpretation |
|---|---:|---|
| V1 map manifests | 5 | Design-only |
| Shared catalog | 1 | Design-only |
| Objective nodes | 35 | 5 required + 2 optional per map |
| Map ability IDs | 21 | Candidate IDs; effect/timing binding incomplete |
| Named route records | 20 | Four per map; travel times TBD |
| Shared item definitions | 32 | Candidate/proposed, not fully balanced |
| Kit-item references | 16 | Present as catalog references |
| Buildable definitions | 16 | Candidate/proposed |
| Recipe definitions | 20 | Inputs/timing/caps still unresolved |

Cross-reference checks found no missing symbolic item references from the five maps against the shared ItemId/KitItemId set, no missing map BuildableId references, no missing BuildableId-to-RecipeId references, and no recipe output pointing to an undefined item/kit symbol. This is **identifier coverage only**; it does not validate quantities, costs, ownership status, recipe inputs, fallback availability or gameplay consumption.

## 2. Branch and source boundary

The most complete inspected authoring source is branch `implementation/five-map-greybox-authoring`. It contains:
- `MapManifestCatalog.lua`;
- five-map `MapCatalog.lua`;
- `MapLoader.lua`;
- `ObjectiveService.lua`, `ObjectiveInteractionAdapter.lua`, `EscapeCoordinator.lua`;
- monster/disaster controller and effect catalogs;
- `studio/BuildFiveMapGreyboxes.lua`;
- `studio/ValidateFiveMapGreyboxes.lua`;
- `Design/MapTemplateAuthoringContract.md`;
- a MapLoader readiness regression test.

The separate `implementation/five-map-runtime-registration` branch has a different MatchPlace composition root which constructs the gameplay graph and starts MatchRuntimeService before arrival admission. The inspected greybox-authoring branch's `src/match/MatchPlaceBootstrap.server.lua` still constructs MatchBackend, profile sessions, monetization and arrival only; it does not construct/start MapLoader, MatchService, ObjectiveService, RoleService, controller services or MatchRuntimeService.

These are divergent source states. Do not infer that the full runtime bootstrap is present on the greybox-authoring branch, or that the greybox branch's authoring tools are present on the runtime-registration branch. The earlier source-branch reconciliation remains authoritative for merge/divergence risk.

## 3. Confirmed conformance blockers

### P0-C01 — Multiple map-template folder names

Three different template-folder names appear across the inspected artifacts:

| Artifact | Folder name |
|---|---|
| `MapLoader.lua` on `implementation/five-map-greybox-authoring` | `ServerStorage/RuinedSeasonMaps` default |
| `MapLoader.lua` on `implementation/five-map-runtime-registration` | `ServerStorage/AfterlifeMaps` default |
| First two YAML manifests' `expectedTemplateFolder` | `RuinedSeasonMaps` |
| `Design/MapTemplateAuthoringContract.md` hierarchy | `ServerStorage/AfterlifeMaps` |
| Greybox generator's final warning | Says not to copy into `ServerStorage/AfterlifeMaps` |
| Greybox generator output | `Workspace/AfterlifeGreyboxMaps` |

The folder expectation is branch-dependent and internally inconsistent across the source branches and handoff docs. The first two YAML manifests specify `RuinedSeasonMaps`; the three newer map manifests omit the expected folder field. The two source branches do not share the same MapLoader default.

**Required correction:** choose one canonical production folder name, expose it through one configuration/schema constant, and make MapLoader, both manifests, authoring contract, generator instructions and tests agree. Do not manually move generated prototypes into either production folder; they are intentionally non-loadable.

### P0-C02 — Generated objective points do not satisfy the adapter contract

The runtime `ObjectiveInteractionAdapter` requires every non-final objective marker to provide:
- a BasePart;
- `ObjectiveId`;
- numeric `ProgressAmount`;
- numeric `InteractionCooldownSeconds`;
- a ProximityPrompt.

The greybox generator currently creates prototype objective markers with `ObjectiveId` and later adds `ObjectiveRegionId`; it does not add `ProgressAmount` or `InteractionCooldownSeconds`. The validator checks stable IDs/regions/prompt presence but does not require those two adapter attributes.

**Consequence:** a generated greybox copied into a production path would fail adapter initialization with `InvalidObjectivePointDefinition` even after other readiness gates were bypassed.

**Required correction:** make the manifest compiler emit a versioned ObjectivePoint contract with approved progress and cooldown values, and make the validator compare those attributes to the compiled manifest. Keep them unresolved/TBD until approved; never insert arbitrary numeric values just to satisfy the adapter.

### P0-C03 — Generated extraction markers use the wrong attribute names and lack cooldown

The greybox generator creates extraction markers with `ExtractionId`. The runtime `EscapeCoordinator` reads:
- `ExtractionMarkerId`;
- `InteractionCooldownSeconds`;
- a ProximityPrompt.

The generator's prototype extraction marker also lacks the required cooldown attribute. The validator checks that exactly one extraction BasePart exists, but not that its ID attribute and cooldown match EscapeCoordinator.

**Consequence:** EscapeCoordinator initialization would reject the generated marker as `InvalidExtractionMarkerDefinition`.

**Required correction:** align the YAML/compiler/generator/validator on one stable extraction marker schema, using the exact runtime attribute name and approved cooldown value. The final objective ID and extraction marker ID remain distinct identifiers.

### P0-C04 — Ability definitions are IDs only; controller services require complete bindings

The greybox generator emits ability Configuration instances with:
- `AbilityId`;
- `PrototypeOnly=true`;
- `AuthoringStatus=NeedsApprovedEffectAndNumericTuning`.

The controller services require complete map-specific definitions:
- `EffectDefinitionId` (except recognized Warden intel abilities);
- `CooldownSeconds`;
- `WarningSeconds`;
- `ActiveSeconds`;
- `AllowedPhases`;
- `AllowedRegionIds`;
- and Warden Pounce/Root Snare target movement parameters where applicable.

The greybox validator currently blocks missing fields, which is correct. However, neither the five YAML manifests nor `MapManifestCatalog.lua` currently provide a complete ability-to-effect binding table. The effect catalogs use archetype-level effect IDs such as `WARDEN_ROOT_SNARE`, `BELLMAN_FALSE_CALL`, `BREAKER_BREACH_CHARGE`, `TEMPEST_FLASH_FLOOD` and `WILDFIRE_SPOT_IGNITION`; the manifests use map-prefixed AbilityIds such as `HF_ROOT_SNARE`, `RF_TOLLING_BELL` and `CR_SPOT_FIRE`.

Additional mismatch: `MonsterControllerService.INTEL_ABILITIES` recognizes `WARDEN_SCENT_TRACE` and `WARDEN_ECHO_HOWL`, while the Hollow Forest manifest/generator use `HF_SCENT_TRACE` and `HF_ECHO_HOWL`. Without an explicit canonical mapping, those map-prefixed IDs are not recognized as intel actions and will be treated as effect-backed abilities.

The current effect catalog inventory is not a substitute for the ability mapping:
- Monster effects: 3 Warden, 2 Bellman, 2 Breaker.
- Disaster effects: 4 Tempest, 4 Wildfire.
- Each authored AbilityId must explicitly resolve to one supported effect, or be intentionally classified as an intel/controller action with its own validated contract.

**Required correction:** add a versioned ability catalog table with `AbilityId`, `EffectDefinitionId` or explicit intel/action type, map/pillar/controller mode, allowed regions/phases, warning/active/cooldown values, resource budget/cost where applicable, target rules and counterplay references. No implicit name-based guesswork. Resolve whether every planned ability has a real effect implementation; e.g. the Wildfire manifest's `CR_FALLING_TIMBER` does not currently have a same-named effect definition in the inspected DisasterEffectCatalog.

### P0-C05 — YAML objective requirements are not enforced by the current interaction adapter

The YAML manifests declare item requirements for objectives (for example electrical components, repair kits, fuel cells, wood, food and medical supplies) and deterministic fallback paths. The inspected `ObjectiveInteractionAdapter` does not read item requirements or fallback paths. It derives a progress amount from the world marker and calls `ObjectiveService:UpdateProgress()`; its dependencies do not include an inventory/resource transaction owner.

**Consequence:** if the current adapter were used unchanged, a player could progress an objective through its prompt without proving or consuming the listed required items. A simple pre-check in the adapter is not sufficient if item consumption and objective progress can fail separately.

**Required correction:** define a server-owned atomic gameplay operation that validates the player, objective, item quantities, fallback eligibility and operation ID, then commits item consumption and progress through the owning inventory/objective transaction design. Replay must not consume twice or advance progress twice. Fallback paths must be server-authored, deterministic, region-valid and independently testable.

### P0-C06 — Prototype objective definitions are not loadable ObjectiveService definitions

The greybox generator intentionally omits `RequiredProgress` from objective Configuration instances; the validator reports this as an unresolved blocker. The runtime `ObjectiveService` requires a finite positive `RequiredProgress`.

Separately, `MapManifestCatalog.lua`'s `node()` helper defaults `ObjectiveType` to `RequiredObjective`, but the inspected ObjectiveService whitelist accepts only:
- `Primary`;
- `Secondary`;
- `Preparation`;
- `FinalEscape`;
- `Threat`.

Only final-escape calls explicitly override the default to `FinalEscape`. If the code projection is consumed to create ObjectiveDefinitions as written, normal objective nodes will fail `InvalidObjectiveDefinition`.

The MapManifestCatalog file describes itself as a greybox authoring projection, not a production compiler, and the inspected greybox-branch MatchPlaceBootstrap does not wire it. This is a known future integration defect, not a claim that the currently running MatchPlace is failing.

**Required correction:** use one enumerated objective-type schema shared by the YAML schema, compiler, ObjectiveService and validator. Make the compiler reject unknown values and require `RequiredProgress` before emitting a production definition.

### P0-C07 — Greybox generator and validator are not faithful to two YAML optional dependencies

Two optional objective dependency differences were found:

| Map | Canonical YAML manifest | Generator | Validator expectation |
|---|---|---|---|
| Rookery Fairgrounds | `RF_RESTORE_PUBLIC_LIGHTS` depends on `RF_RESTORE_FAIR_POWER` | Empty dependency string | Empty dependency string |
| Ashglass Foundry | `AF_RESTORE_SAFETY_LIGHTS` depends on `AF_LOCATE_CONTROL_STATION` | Empty dependency string | Empty dependency string |

The validator duplicates the generator's empty dependencies rather than reading/compiling the YAML. It can therefore pass its own expected-value check while both generated and expected values disagree with the canonical manifest.

**Required correction:** validator expectations must come from the same canonical manifest compilation output as the generator. Do not keep an independent manually maintained dependency table. Optional objectives must preserve their authored prerequisites while remaining non-gating for extraction.

## 4. Secondary conformance risks

### 4.1 Four parallel copies of map content

Map identities/objective graphs/ability IDs appear in:
1. five YAML manifests;
2. `MapManifestCatalog.lua`;
3. the embedded `maps` table in `BuildFiveMapGreyboxes.lua`;
4. the embedded `expected` table in `ValidateFiveMapGreyboxes.lua`.

These are not generated from one source file. The RF/AF dependency discrepancies demonstrate real drift. A static validator that checks a separately hard-coded expected table is not validating the canonical design manifest.

**Target architecture:** YAML/typed manifest is the single content authority; one deterministic compiler emits typed runtime/authoring projection. The Studio validator consumes compiled expectations or a versioned hash of that same source. The source revision and compilation tool version are recorded in the generated prototype. Avoid two independently hand-maintained lists.

### 4.2 MapManifestCatalog is incomplete as a code projection

The inspected projection includes map identity, candidate objective nodes, ability ID lists, some hazard regions, resources and limited shelter zone references. It does not fully preserve the YAML's:
- named route records and route endpoints;
- objective item requirements;
- fallback paths and their item/region data;
- resource node counts/yields/respawn/claim behavior;
- shelter allowed buildables, footprints, limits and route exclusions;
- full ability effect bindings, numeric timings, phases, regions, warning and recovery;
- complete version bundle.

It therefore cannot be treated as a lossless projection or a production manifest compiler.

### 4.3 Map version fields intentionally disagree across prototype representations

- MapCatalog entries remain `TBD` and `RuntimeReady=false`.
- MapManifestCatalog uses `GREYBOX-1` as its local prototype revision.
- Generated greybox Model attributes use `MapVersion="TBD"`, `PrototypeOnly=true` and `RuntimeReady=false`.

This can be acceptable for prototype-only data, but the values must be clearly separated as `GreyboxRevision` versus production `MapVersion`. Never let a prototype revision satisfy the runtime catalog's approved version gate.

### 4.4 Required geometry and route validation is still absent

The greybox validator explicitly checks structure and stable IDs, not physical geometry, route traversal, balance, accessibility, performance or runtime integration. It checks graph metadata connectivity, but the YAML's four named routes per map, travel times and route semantics are not fully validated against physical paths.

A connected metadata graph does not prove:
- character-sized collision clearance;
- actual path connectivity;
- traversal time;
- line-of-sight fairness;
- spawn protection;
- shelter placement exclusions;
- route safety under each hazard state;
- extraction reachability after the threat has used its permitted effects.

Human Studio traversal and greybox telemetry remain required.

### 4.5 Prompt hardening and interaction authority

The adapter already validates match phase, survivor role, living character, distance, line of sight and a server-side cooldown before progress. This is directionally sound. Roblox's security guidance adds that client-triggered ProximityPrompt events must be treated like remotes: exploiters can trigger prompt events at arbitrary distances or when disabled, client properties can be modified, and unanchored prompt parents can be moved by client network ownership to bypass distance checks.

Before production:
- verify server-side prompt enablement and the exact objective state;
- ensure interaction marker parts are anchored/server-owned or otherwise protected against client-owned movement;
- retain the explicit server position and line-of-sight checks;
- rate-limit at the service boundary, not only through client UI;
- if a task uses a hold duration or minimum work time, enforce elapsed time server-side rather than trusting client prompt timing;
- bind each interaction to a stable server-generated OperationId and objective/map revision.

## 5. Template contract comparison

| Requirement | Runtime source contract | Greybox output | Result |
|---|---|---|---|
| Map template model | ServerStorage canonical map folder | Workspace.AfterlifeGreyboxMaps | Prototype-only; not a template |
| MapVersion | Non-empty and equal catalog version | TBD | Intentionally blocked |
| PrototypeOnly | Must not be true for production | true | Correctly rejected |
| ObjectiveDefinitions | Required attributes incl. positive RequiredProgress | RequiredProgress omitted | Blocked |
| ObjectivePoints | ObjectiveId, ProgressAmount, InteractionCooldownSeconds, ProximityPrompt | ObjectiveId/ObjectiveRegionId, prompt; no progress/cooldown | Adapter mismatch |
| ExtractionPoints | ExtractionMarkerId, InteractionCooldownSeconds, ProximityPrompt | ExtractionId, prompt; no cooldown | EscapeCoordinator mismatch |
| ThreatAbilityDefinitions | Effect binding, timings, phases, regions | AbilityId only | Controller startup mismatch |
| ResourceSpawns | Valid server-owned resource definition | ResourceKind/Yield TBD placeholders | Not production content |
| ShelterZones | Valid zones/buildable restrictions | TBD profile placeholders | Not production content |
| RuntimeReady | All required content/version/tests approved | false | Correctly blocked |

The generated prompts are disabled and all models are marked PrototypeOnly. Do not change those safeguards to make a prototype appear playable.

## 6. Corrective work order for Codex

1. **Choose the canonical map template folder name** and unify source, manifests, authoring docs and generator handoff.
2. **Make the YAML manifest the single source of truth.** Generate typed projection and validator expectations deterministically; remove manually duplicated map/objective tables.
3. **Unify the objective schema.** Align enum values, RequiredProgress, RequiredPlayers, dependencies, item requirements and final-escape semantics.
4. **Correct the RF/AF optional dependency drift** from the YAML; add automated conformance comparison.
5. **Define objective point/extraction point schemas** that satisfy ObjectiveInteractionAdapter/EscapeCoordinator exactly.
6. **Add an atomic objective item-consumption transaction** for item requirements and deterministic fallback paths.
7. **Define AbilityId-to-EffectDefinitionId bindings** and archetype intel aliases. Fail the compile if any ability lacks a supported effect or explicitly designed intel/controller path.
8. **Add complete numeric/controller envelopes** only after design approval: cooldown, warning, active, allowed phases/regions, costs/budgets, target rules, recovery and cleanup.
9. **Reconcile MatchPlace branch composition** with the selected integration branch. The greybox-authoring branch currently does not carry the full gameplay composition found on the separate runtime-registration branch.
10. **Run the generator and validator in verified Studio** only after target/place confirmation. Capture exact output and preserve PrototypeOnly.
11. **Physically traverse all five greyboxes** at 1 Survivor + 1 human controller; test route and ability interactions, map streaming, accessibility and performance.
12. **Create production templates separately** after design, asset provenance, numeric approvals and runtime tests pass; populate MapCatalog version bundle from the approved manifest release.

## 7. Roblox platform evidence applied

- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary): validate ProximityPrompt/ClickDetector/DragDetector events as client-triggered actions; verify prompt state, player state, distance, rate limits and anchored/server-owned interaction targets.
- [ProximityPrompt reference](https://create.roblox.com/docs/reference/engine/classes/ProximityPrompt): MaxActivationDistance and RequiresLineOfSight govern intended presentation/activation behavior but should not replace server validation.
- [Network ownership and security](https://create.roblox.com/docs/physics/network-ownership): clients may own nearby unanchored assemblies; the server cannot verify their physics calculations, and client-owned Touched events can be forged.
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming): Workspace content can load/unload dynamically; client code must tolerate missing streamed descendants.
- [Streaming techniques](https://create.roblox.com/docs/workspace/streaming/techniques): streamed instances and remote references can be absent/delayed client-side; interactions relying on client-present prompts require the target to be streamed or persistent.
- [Pathfinding and streaming compatibility](https://create.roblox.com/docs/characters/pathfinding): streaming can block/unblock paths and client pathfinding only sees streamed geometry; recompute blocked paths.
- [TestService](https://create.roblox.com/docs/reference/engine/classes/TestService): Luau tests can run during Play mode against live scripts, physics and replication; authored test files alone are not test execution.

## 8. Evidence and limits

Verified statically by GitHub retrieval:
- all five YAML map manifests and the SharedCatalog;
- identifier coverage for map item/buildable/recipe outputs;
- runtime service field requirements;
- generator and validator field construction/checks;
- two optional-objective dependency mismatches;
- template-folder-name conflict;
- the MapManifestCatalog objective-type default mismatch;
- ability ID/effect catalog naming and schema gaps;
- MatchPlaceBootstrap difference between the inspected feature branches.

Not verified:
- YAML parsing with a real schema validator;
- any generator/validator execution in Studio;
- Luau compilation or type analysis;
- physical route traversal, collisions, sightlines or accessibility;
- 1v1 match start, objectives, item consumption, Threat effects, extraction, results or cleanup;
- actual map performance or streaming behavior.

## 9. Cross-references

- [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[API Contracts/MapLoader - API Contract]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1]]


## 10. Additional route and dependency comparison result

A direct static comparison was run across the five YAML route records and the greybox generator's region-link graph:
- All 20 named YAML route endpoint pairs are connected in the generated undirected metadata graph.
- Greybox metadata graph edge counts in the inspected generator are 8 for Hollow Forest, 8 for Forgotten Valley, and 10 each for Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge.
- This does not prove physical path clearance, meaningful alternate-route separation, route travel time or hazard-safe traversal. Those remain Studio/human validation gates.

A second direct comparison of all 35 objective dependency lists found **exactly two mismatches** between YAML and generator:
1. Rookery Fairgrounds — RF_RESTORE_PUBLIC_LIGHTS: YAML requires RF_RESTORE_FAIR_POWER; generator uses no dependency.
2. Ashglass Foundry — AF_RESTORE_SAFETY_LIGHTS: YAML requires AF_LOCATE_CONTROL_STATION; generator uses no dependency.

The validator's own expected dependency entries also use the generator's empty values, confirming the validator is self-consistent with the generator but not yet authoritative against the YAML. These discrepancies must be fixed from the canonical manifest before any generated content is considered schema-conformant.

## 11. Corrected integration decision

The correct next technical artifact is not a manually expanded fifth copy of the map tables. It is a deterministic **manifest compilation contract** with:
- one versioned source manifest;
- schema validation and canonical normalized hash;
- typed map/objective/route/resource/shelter/ability records;
- generated Luau projection and generated Studio authoring input;
- validator expectations derived from the same compilation output;
- generated traceability showing each runtime attribute/instance back to its manifest field;
- a hard fail on unresolved required TBDs, missing effect mappings, missing item transactions or incompatible runtime schema.

This compilation contract is the prerequisite for safe Codex-driven batch generation across all five maps.

- [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]]


## 13. Follow-on deterministic compiler and version-gate research

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]] for the proposed implementation and verification contract.

New source findings:
- The inspected source branch contains no manifest compiler/schema, no Generated directory under Services and no `.github/workflows` directory.
- MapCatalog readiness requires nine values: MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion.
- MapLoader currently reads only the template's MapVersion attribute. It does not compare the other eight template version attributes against MapCatalog.GetVersionBundle. A same-MapVersion template with stale/mismatched content catalogs is therefore not rejected by this specific comparison. Add a full bundle check before clone/admission.
- Existing PR #14 and PR #16 are still open/draft and based on different branches. They overlap in six map-authoring/runtime files: GreyboxReviewChecklist, MapTemplateAuthoringContract, MapLoader, BuildFiveMapGreyboxes, studio README and ValidateFiveMapGreyboxes. GitHub's mergeable metadata is not proof of compatible integration or tests.
- The greybox generator keeps provisional region coordinates/landmark categories/route links embedded in Lua, while final coordinates remain unresolved in YAML. Move provisional layout into per-map GreyboxLayoutProfiles; do not silently treat blockout coordinates as approved gameplay geometry.
- Current MapManifestCatalog root table is shallow-frozen only; generated nested catalogs need recursive deep freezing or defensive copies.
- Existing Research/89 specifies earlier manifest compilation fields but is based on the older two-map MapLoader contract. Preserve it for transaction/interaction semantics; use the newer five-map template contract for EmbodiedHunter versus EnvironmentController.

Build decision:
- Implement one host-side deterministic compiler with Prototype and Production modes.
- Prototype mode preserves TBDs and emits Workspace-only greybox inputs with all production/runtime locks closed.
- Production mode rejects unresolved required values and emits version-pinned production data only after approval; compiler success must never set RuntimeReady itself.
- Generate server-only Luau data, Studio authoring data, validator expectations and a source/normalized hash lock from the same typed IR.
- Add GitHub Actions validation only after reconciling the README's "no automated test suite" policy statement with the existing test.project.json and test scripts.


## 14. Critical controller-mode source divergence

The current branch comparison establishes a direct contradiction between the five-map map contract and the greybox-authoring runtime source:

- The YAML manifests encode `environment-controller`.
- The greybox-authoring MapCatalog and MapManifestCatalog encode `EnvironmentalSystem`.
- That branch's MapLoader unconditionally requires ThreatSpawn and calls `place(threat, ThreatSpawn)`; it has no ControllerAnchor-aware branch. This is incompatible with Forgotten Valley/Tempest and Cinderline Ridge/Wildfire.
- The separately inspected runtime-registration branch uses `EnvironmentController` in MapCatalog and MapLoader, requires ControllerAnchor, forbids ThreatSpawn, and places a physical threat only for EmbodiedHunter.
- The runtime-registration DisasterControllerService also requires `EnvironmentController` and a valid ControllerAnchor.

This confirms that source branch reconciliation must select the **mode-aware** loader/controller implementation and normalize YAML's kebab-case `environment-controller` to one canonical code enum. Recommended internal enum is `EnvironmentController`, matching the mode-aware runtime-registration MapLoader, DisasterControllerService and its corresponding authoring contract. Do not normalize to `EnvironmentalSystem` unless every service/contract is deliberately migrated together.

The greybox-authoring branch's MapLoader must not be used as the five-map integrated loader until the mode split is implemented. This is a P0 runtime blocker, not a naming-only discrepancy.


## 15. Manifest metadata and readiness-test blind spot

The `compatibility` fields embedded in the YAML manifests are branch-relative code status, not map content. The first two map manifests declare `expectedTemplateFolder: RuinedSeasonMaps` and MapLoader recognition true; the later three use a false recognition value and omit that folder setting. These values vary with source branch and become stale as code changes. Move them to a branch/commit-stamped ManifestCompatibilityReport and define the template folder once at project/runtime config level. The `unresolvedRequiredValues` prose list is author guidance, not a reliable machine validation source; generate concrete unresolved field paths from the parsed IR.

The current MapLoaderRuntimeReadinessTest uses a MapCatalog where every map has RuntimeReady=false. MapLoader returns MapNotRuntimeReady before checking template hierarchy/controller mode. The test only proves fail-closed admission. It cannot validate successful template loading, the EnvironmentalController/EmbodiedHunter split or the full template bundle. Add a controlled/injected catalog and positive fixtures for both controller modes, while retaining the existing readiness rejection test.


## 17. Latest PR #21 source snapshot correction and ObjectivePoint audit — 27 December 2026

A fresh fetch of the current PR #21 head branch `codex/rs-three-map-manifest-authoring` (PR #21 head commit reported as `92efc7b42a6d92a02b9b9416400ab1e131758505`) was compared again against its current generator and validator source.

### 17.1 Optional dependency snapshot correction

Earlier sections of this audit recorded two optional-objective dependency mismatches (Rookery Public Lights and Ashglass Safety Lights). The latest fetched PR #21 Ashglass YAML now sets `AF_RESTORE_SAFETY_LIGHTS.dependencies: []`, matching the current generator and validator expectation. That older Ashglass dependency discrepancy is therefore a stale finding for this latest snapshot; preserve the historical note but do not treat it as a current PR #21 head defect.

The latest fetched PR #21 Rookery YAML still sets `RF_RESTORE_PUBLIC_LIGHTS.dependencies: [RF_RESTORE_FAIR_POWER]`, while the current generator and validator expect no dependency. This is the confirmed current optional dependency mismatch. Resolve it from the canonical map design rather than changing only one duplicate source.

### 17.2 Current ObjectivePoint integrity findings

The newly created [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]] records current point-to-objective and point-to-region defects:
- Rookery Fairgrounds: six points reuse RF_FIND_MAINTENANCE_ACCESS / RF_MAINTENANCE_TUNNEL.
- Ashglass Foundry: six points reuse AF_LOCATE_CONTROL_STATION / AF_CONTROL_LOFT; AF extraction marker region disagrees with the map-spec/generator route.
- Cinderline Ridge: six points reuse CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK.
- The Studio greybox validator checks Workspace-generated prototype instances against its own hard-coded expectation table. It does not read/parse the YAML manifests and therefore cannot detect a YAML ObjectivePoint mapping defect.
- The PR #21 YAML point schema and generator can agree separately or diverge separately; neither one alone proves runtime compiler parity.

### 17.3 Runtime compiler coverage omission

The separate PR #40 code-side MapManifestCatalog/MapManifestCompiler projection has no ObjectivePoints or Interactions arrays in the inspected compiled schema/output. It cannot validate the richer PR #21 YAML point/interaction crosswalk even if those YAML rows are corrected. The current branch stacks are also divergent.

The production path therefore needs one canonical typed manifest source that includes both Interactions and ObjectivePoints, a lossless compiler projection and strict one-to-one ID/region/dependency validation. See [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]] for the branch/runtime evidence.

**Status remains blocked:** no map is RuntimeReady; no PR #21 YAML or game source was modified by this audit; no validator/compiler/Studio test was executed.


## 16. Ability/controller experience and prompt security follow-on

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

The static ability crosswalk now covers all 21 manifest AbilityIds against the runtime branch's seven MonsterEffectCatalog keys, eight DisasterEffectCatalog keys and two Warden intel aliases. It identifies the missing/ambiguous mappings that prevent controller initialization. The mode-aware loader also leaves EnvironmentController player presentation/staging unresolved: MapLoader skips physical Threat placement and ControllerAnchor is validated/stored but not consumed by the inspected controller/client experience.

The ProximityPrompt server Enabled-state gap applies to both ObjectiveInteractionAdapter and EscapeCoordinator. Both callbacks should verify server Enabled state and exact active-map marker identity; both production point types should be anchored or protected by server-owned movement validation.


## 17. Five-manifest runtime ability/hazard field coverage check

A direct field scan of all five current YAML manifests confirms none currently includes:
- EffectDefinitionId;
- AllowedRegionIds;
- CooldownSeconds;
- WarningSeconds;
- ActiveSeconds;
- HazardWarnings or effect-specific target hierarchy (RootSnareTraps, FalseCallSound, ResonanceNodes, BreakableObstacles, ReinforcedBarriers, WindEffects, FloodSurface, PowerLights, StructuralWarnings, FuelNodes, SmokeEffects or EmberEffects).

The manifests currently describe telegraph, counterplay and hardLimit text, but not the exact runtime action/effect binding and asset contract. This confirms the ability definitions cannot be losslessly compiled into the current MonsterControllerService/DisasterControllerService schema without new approved catalog data.

For Cinderline Ridge, no manifest includes FuelLoad, SpreadDelaySeconds or ConnectedRegions. The source `WildfireSpreadService.Initialize` requires all three on every HazardZones region. The current greybox generator writes only RegionId/PrototypeOnly onto HazardZones containers and RegionVolume parts. MatchService explicitly initializes WildfireSpreadService for Cinderline before final match start; a production template copied from the current generator without extra authored values will return `InvalidWildfireRegion:<id>` during initialization.

This is a concrete source/schema blocker, not a tuning suggestion. Add a separate versioned WildfireRegionSet and effect asset registry to the canonical manifest compilation contract. Keep the fire-propagation graph distinct from ordinary player Routes.


## 17. Canonical manifest pipeline and generated extraction placement — 27 December 2026

A fresh head-to-head recheck of PR #21 and PR #35 confirms that the five YAML manifests, Studio greybox generator/validator and production Luau compiler are three separate content representations:

- PR #21 YAML carries Interactions and ObjectivePoints, but 15/18 point rows in Rookery, Ashglass and Cinderline currently repeat the first ObjectiveId and first RegionId.
- PR #21 BuildFiveMapGreyboxes.lua and ValidateFiveMapGreyboxes.lua use independent in-file tables. Neither script reads or parses YAML. A successful generated-prototype validation is not evidence of YAML conformance.
- PR #35 MapManifestCatalog is a hand-authored Luau projection. MapManifestCompiler consumes that projection, not the YAML, and omits Interactions, ObjectivePoints and ExtractionRegionId from both its input and compiled output.
- MapLoader stores the compiled manifest alongside template marker folders but does not perform a complete per-point parity comparison between those independent representations.

A second generator defect was confirmed: extraction marker position is assigned from the final entry of each map's ordered region array. This produces the wrong region for Forgotten Valley (FV_UNDERGROUND_SHELTER instead of FV_MOUNTAIN_EVAC_ROUTE) and Ashglass Foundry (AF_BREAK_ROOM_SHELTER instead of AF_SHIPPING_BAY). The validator only counts an extraction BasePart and does not compare the marker's ID/region to the canonical manifest. The Ashglass YAML also currently uses the incorrect Break Room Shelter region; the Forgotten Valley YAML uses the intended Mountain Evac Route region.

The Rookery optional dependency difference remains current: YAML RF_RESTORE_PUBLIC_LIGHTS depends on RF_RESTORE_FAIR_POWER while generator and validator expect no dependency. Ashglass AF_RESTORE_SAFETY_LIGHTS has an empty dependency list in the latest PR #21 head; older notes identifying an Ashglass dependency mismatch are stale.

See [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]] for exact source SHAs, full per-map point tables, ExtractionRegionId requirements, compiler assertions, CI/Studio test plan and Codex implementation order.

**Readiness impact:** all five maps remain DesignOnly / RuntimeReady=false. Static generator/validator success, compiler unit-test authoring, or a mergeable GitHub PR status is not proof of a lossless manifest pipeline or Studio runtime correctness.


## PR #21 follow-on branch cross-reference

See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

The separate PR #21 draft manifest branch is not merged. A full comparison of its five point tables against their interaction records and builder objectiveRegions lookup found 15 of 30 ObjectivePoints wrong across RookeryFairgrounds, AshglassFoundry and CinderlineRidge; HollowForest and ForgottenValley match. This is distinct from the current vault YAML/generator dependency mismatch: it is a newer alternate schema branch whose validator also lacks exact interaction/objective/region tuple checks. Do not mix the PR #21 point tables into the canonical vault manifests.


## 18. Branch-stack reconciliation and MatchPlace composition — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Branch Stack Reconciliation and MatchPlace Runtime Composition Audit 2026-12-27]] for the verified PR ancestry, blob SHA comparisons, safe integration strategy and exact module gaps.

The five-map source and runtime changes are not one linear PR stack:
- Map authoring: PR #16 → #21 → #33 → #34.
- MatchPlace/runtime: PR #24 → #25 → #26 → #27 → #28 → #29 → #30 → #31 → #32 → #35 → #36 → #37 → #40.

PR #40 is the candidate runtime integration base because it descends from PR #24's loader/controller contract and carries the #25–#37 runtime service work. PR #21 is a divergent content-authoring lineage; do not merge it wholesale. PR #34's MapManifestCompiler and MapManifestCatalog blobs are identical to those already present in PR #35/#40, so do not merge the compiler code twice. Port map YAML/SharedCatalog/Studio authoring deliverables selectively after the canonical pipeline is repaired. MapCatalog.lua is already byte-identical on the PR #21 and #40 heads; preserve the runtime copy.

New P0 composition finding:
- PR #40's MatchPlaceBootstrap calls the readiness gate and constructs/starts backend, player data, arrival, profile-session, monetization and shutdown services. It does not construct MatchService or MatchRuntimeService.
- MatchRuntimeService exists but its RosterCompleted/ProfileLoaded consumer is not started. MatchArrivalService is started without the gameplay runtime consumer.
- The readiness gate lists 43 required modules; 35 exist and eight are absent: RewardPolicy, ResultRetryScheduler, RewardRetryScheduler, ReturnRetryScheduler, DisconnectPolicy, SurvivorVictoryPolicy, MatchResultsStoreProvider and ReturnFailurePolicy.
- The gate checks module presence and map catalog readiness; it does not prove construction, dependency compatibility, or runtime composition.
- MatchService still uses the legacy Monster/Disaster controllers and their effect catalogs. It does not call the new ThreatService. ThreatService requires injected AbilityRuntime methods, but no AbilityRuntime module or bootstrap injection exists. The gate does not list AbilityRuntime.
- Both ObjectiveInteractionAdapter and TrustedInteractionAdapter exist and are required by the gate. MatchService uses ObjectiveInteractionAdapter. TrustedInteractionAdapter expects manifest.Interactions, which the current compiler does not emit, and is not wired into MatchService.

The candidate integration order is therefore: select #40 as base; repair/port only canonical map content; resolve one manifest and interaction schema; finish missing policies/store/schedulers; choose the Threat execution owner and implement AbilityRuntime; compose MatchService and MatchRuntimeService before MatchArrivalService starts; then run Studio and multiplayer tests. Keep all five maps RuntimeReady=false.


## PR #35 / PR #40 branch-specific loader and compiler update

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

The newer PR #35/40 MapLoader is not affected by the earlier MapVersion-only comparison issue: it validates the complete nine-field template/catalog version bundle and controller-mode-specific spawn contract, with positive/negative fixtures in source. Its compiler, however, still reads a hand-authored Luau MapManifestCatalog rather than YAML and omits Interactions, ObjectivePoints and ExtractionRegionId. The old marker/branch mismatches remain relevant as evidence, but the current blocker has moved to the missing compiled point/interaction crosswalk and runtime integration. Do not apply statements about the old greybox-authoring MapLoader to the PR #35/40 implementation without naming the branch.
