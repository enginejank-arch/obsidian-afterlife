# Deep Research — Deterministic Five-Map Manifest Compiler and Build Gate Contract

**Date:** 2026-12-27  
**Status:** Engineering design and source audit. No compiler, workflow, Luau code or Studio asset was implemented in this pass.  
**Scope:** Convert the five approved V1 map YAML manifests plus SharedCatalog into consistent, version-pinned authoring and runtime inputs without allowing prototype data into production.  
**Primary references:** [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]], [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]], [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]], source-repo Research/89 and Research/91.

## 1. Executive decision

Implement a **host-side deterministic compiler** that validates the YAML and emits a typed intermediate representation (IR), generated server-only Luau data, Studio greybox authoring input, validator expectations and a lock/report file.

Do not parse YAML in Roblox runtime code. Do not manually synchronize map tables in Lua, the Studio generator and the validator. The compiler consumes the YAML once; every generated representation is tied to the same canonical manifest revision.

The compiler must support two explicit modes:

- **Prototype mode:** permits designated unresolved design values, emits only greybox/authoring artifacts, preserves unresolved fields as unresolved, and forces PrototypeOnly=true, RuntimeReady=false, production prompts disabled and all production admission paths closed.
- **Production mode:** rejects every unresolved required value, incomplete item/fallback/effect reference, missing approved asset/provenance record, invalid version or missing approval gate. It can emit production data artifacts, but it must never set MapCatalog.RuntimeReady=true or authorize publishing.

This split is mandatory. A single fail-on-TBD mode would prevent design-only greybox generation; a permissive mode would risk silently promoting provisional values. One compiler with two non-interchangeable policies avoids both failure classes.

## 2. Fresh source audit

### 2.1 Current five-map source state

The inspected branch `implementation/five-map-greybox-authoring` currently contains:
- Five-map MapCatalog and MapManifestCatalog.
- MapLoader, ObjectiveService, ObjectiveInteractionAdapter and EscapeCoordinator.
- Monster/Disaster controller and effect catalogs.
- Studio greybox generator and validator.
- `default.project.json`, `match.project.json`, `test.project.json`.
- Three mapped test scripts, including MapLoaderRuntimeReadinessTest.

It does **not** contain:
- A YAML parser/compiler or schema file for the map manifest.
- A generated-data directory under `src/server/Services`.
- A CI workflow directory (`.github/workflows`) on either the inspected default `main` or the greybox-authoring branch.
- A manifest compiler conformance test suite.

The root `default.project.json` maps `src/server` and `src/client`; `match.project.json` maps `src/server/Services` and the MatchPlace bootstrap. A generated server module placed under `src/server/Services/Generated` would therefore be in both current service mappings, subject to the selected branch's final integration mapping. No `src/shared` mapping is present in the inspected project files.

The existing `test.project.json` maps MapLoaderRuntimeReadinessTest plus two matchmaking test scripts. MapLoaderRuntimeReadinessTest checks that five map IDs exist but remain unready and are rejected with MapNotRuntimeReady. It does not compile YAML or verify adapter schema conformance. The test is authored source; it was not executed in Studio in this audit.

**Documentation conflict:** the feature-branch README says no automated test suite or test-first workflow is being added under the project directive, while that same branch contains `test.project.json` and three server test scripts. Resolve this policy conflict explicitly before Codex assumes it may add/run a broader test workflow. Do not quietly delete test sources or claim they were executed.

### 2.2 MapCatalog and MapLoader do not currently pin the same version bundle

MapCatalog exposes a nine-field readiness bundle:
- MapVersion
- ContentRevision
- ObjectiveGraphVersion
- ItemCatalogVersion
- ResourceNodeSetVersion
- RecipeCatalogVersion
- ShelterRegionSetVersion
- ThreatAbilityCatalogVersion
- AccessibilityProfileVersion

Its IsVersionBundleReady requires RuntimeReady=true and every value to be a non-empty, non-TBD string.

However, the inspected five-map MapLoader reads only the template's `MapVersion` attribute. The inspected implementation contains no call to `MapCatalog.GetVersionBundle` and does not compare the other eight template attributes against the active catalog version bundle. It also returns only MapVersion in its mapData snapshot.

**Consequence:** the catalog can be ready while a ServerStorage template with a matching MapVersion but stale/mismatched item, recipe, objective, shelter, threat or accessibility catalog versions is loaded. The current readiness test never exercises this mismatch because all maps are intentionally unready.

**P0 correction:** MapLoader must compare the full immutable template bundle to the selected MapCatalog bundle before cloning/admission. On any missing/mismatched field, reject with a specific stable reason (for example `MapVersionBundleMismatch:<field>`). The loaded map context and match record must retain the exact accepted bundle and manifest digest. Test each field independently, not only a successful all-fields match.

### 2.3 PR branch state and integration overlap

GitHub currently reports:
- PR #14 `[Draft] Integrate five-map match runtime and threat effects`: open, draft, base `main`, head `implementation/five-map-runtime-registration`, not merged.
- PR #16 `[Draft] Add five-map greybox authoring workflow`: open, draft, base `codex/rs-od065-queue-shop-integration-v3`, head `implementation/five-map-greybox-authoring`, not merged.

Both PR metadata responses report mergeable=true, but that does not mean the change sets are integrated, tested or semantically compatible. Their base branches differ.

The PRs overlap in six files:
1. `Design/GreyboxReviewChecklist.md`
2. `Design/MapTemplateAuthoringContract.md`
3. `src/server/Services/MapLoader.lua`
4. `studio/BuildFiveMapGreyboxes.lua`
5. `studio/README.md`
6. `studio/ValidateFiveMapGreyboxes.lua`

PR #16 is stacked on a matchmaking/shop feature branch; PR #14 is based on main. Keep the previously recorded branch divergence and do not merge or cherry-pick the map files independently without a deliberate integrated base and exact diff review.

## 3. Compiler architecture

### 3.1 Stages

1. **Input inventory:** discover and load the exact five MapIds and one SharedCatalog from the expected project root. Fail on missing, duplicate or unexpected map files.
2. **Strict YAML parse:** parse as YAML 1.2; reject duplicate mapping keys, custom constructors/tags, non-string IDs and malformed scalar types. Quoted ID strings stay strings. Do not silently coerce strings such as `TBD`, IDs, booleans or numeric values.
3. **Structural schema validation:** validate each document against a pinned JSON Schema 2020-12 dialect. Use closed objects where fields are not intentionally extensible; require mandatory fields and explicit enums; use conditional schemas for EmbodiedHunter versus EnvironmentController.
4. **Semantic validation:** resolve cross-file references, unique IDs, objective DAGs, route graph, solo objective requirements, map/controller pairing, shared catalog links, item transactions, deterministic fallback paths, ability/effect mappings, marker types and protected-volume exclusions.
5. **Normalize to typed IR:** convert YAML input into a single normalized, typed in-memory representation. Preserve authored order where order has gameplay meaning. Sort set-like collections by stable ID. Never use filesystem enumeration order.
6. **Canonicalize and hash:** serialize the normalized IR into an invariant canonical JSON form. Use a reviewed canonicalization implementation (RFC 8785 JCS is a documented option) and SHA-256 for reproducible integrity. Hash inputs must exclude generated timestamps, local paths and the digest field itself.
7. **Emit artifacts:** generate every downstream representation from the exact same IR.
8. **Verify outputs:** compile twice in clean runs and compare byte-for-byte output, validate the generated artifacts against runtime schemas, and fail if checked-in generated outputs differ from the compiler result.
9. **Produce report and lock:** emit a machine-readable build report with errors/warnings and a lock file containing exact source paths, source hashes, schema/compiler versions, map/catalog version bundle, normalized manifest digest and generated artifact digests.

### 3.2 Structural schema is not semantic validation

JSON Schema 2020-12 should enforce document shape, types, required keys, patterns, numeric bounds and enumerated values. It should reject unknown fields for closed objects. It is not sufficient for graph reachability, cycle detection, cross-file references, fallback completeness or compatibility with Luau instance readers. Those require a second semantic validation stage.

Use structured diagnostics with:
- `code` (stable machine-readable code);
- `severity` (error, warning, info);
- `sourceFile`;
- `jsonPointer` or stable manifest path;
- `mapId` and affected stable ID when applicable;
- `message`;
- `blockingMode` (prototype, production or both).

Do not make Codex interpret free-form validator prose as the only machine interface.

## 4. Source-of-truth boundaries

The current duplicated tables prove that “one YAML file” alone is not enough if generator/validator values are manually copied elsewhere.

### Canonical content authorities

| Domain | Canonical authority | Generated consumers |
|---|---|---|
| Map identity, pillar, threat and controller mode | Map manifest | MapCatalog, MapLoader validation, Studio authoring |
| Objective IDs, type, dependencies, item requirements and fallback paths | Map manifest | ObjectiveService definitions, ObjectivePoints, validator |
| Resource IDs, item outputs, region and collection policy | Map manifest + shared catalog | ResourceService registry, ResourceSpawns, validator |
| Buildable, KitItemId and RecipeId crosswalk | SharedCatalog | Crafting/Shelter registries, validator |
| AbilityId, EffectDefinitionId/action kind, regions/phases, telegraph/counterplay and numeric envelope | Map manifest + approved ability catalog | Monster/Disaster Controller definitions and validators |
| Runtime version bundle | Approved release manifest/catalog | MapCatalog, template attributes, match snapshot and lock |
| Provisional region transforms, blockout dimensions and geometry layout | Separate GreyboxLayoutProfile per map | Greybox generator and greybox validator |
| Final geometry, model/animation/audio/VFX assets and provenance | Approved Studio asset/template authority | ServerStorage production templates and asset audit |

### GreyboxLayoutProfile separation

The current YAML manifests deliberately leave final dimensions/coordinates/travel times unresolved. The current `BuildFiveMapGreyboxes.lua` embeds provisional region coordinates, region archetypes, route links, objective placements and shelter/resource candidate positions in one large Lua table.

Do not silently copy those provisional coordinates into the final gameplay manifest or treat them as owner-approved tuning. Create a separate, versioned `GreyboxLayoutProfile` for each map with:
- MapId and GreyboxRevision;
- source manifest digest;
- every RegionId exactly once;
- provisional region center/transform and blockout footprint;
- landmark/blockout category and visual label;
- provisional link geometry or route anchors;
- objective marker placement RegionId and offset;
- provisional spawn/extraction/shelter/resource candidate positions;
- authoring notes and explicit `PrototypeOnly=true`.

This separates semantic map design from temporary geometric layout. The generator consumes both the compiled semantic manifest and the matching GreyboxLayoutProfile. A production template is authored/promoted separately and does not inherit prototype geometry as approved final geometry.

## 5. Required typed IR and semantic gates

### 5.1 Map identity and controller mode

For each of the five approved MapIds, require exactly one:
- `MapId`, `DisplayName`, `Pillar`, `ThreatArchetypeId`;
- `ControllerMode` from the approved enum;
- controller start reference and candidate Survivor spawns;
- protected volumes and named Regions/Routes;
- objective, resource, shelter, extraction and ability catalogs;
- manifest schema version and all nine map/catalog version fields.

Conditional controller rules:
- **EmbodiedHunter:** require a physical ThreatSpawn BasePart reference; reject ControllerAnchor.
- **EnvironmentController:** require ControllerAnchor; reject ThreatSpawn; never create or teleport a humanoid Threat rig for Tempest/Wildfire.

The manifest compiler must enforce the five fixed pairings, not infer the Threat from display text or map names.

### 5.2 Objective graph

Require:
- globally unique ObjectiveId within the map;
- ObjectiveType exactly one of ObjectiveService's accepted values: Primary, Secondary, Preparation, FinalEscape, Threat (subject to a deliberate versioned enum migration);
- finite positive RequiredProgress in production;
- RequiredPlayers=1 for each required objective under the 1v1 minimum;
- every dependency exists, no self-edge and no cycle;
- one valid terminal FinalEscape/readiness node with prerequisite(s);
- no required objective depends on an optional objective;
- optional objectives never gate extraction;
- every final readiness objective is distinct from the physical extraction marker and from each participant's individual escape outcome.

### 5.3 Objective and extraction point contracts

Generated `ObjectivePoints` must exactly satisfy ObjectiveInteractionAdapter's current server reader:
- ObjectiveId;
- ObjectiveRegionId resolving to the active version's Region;
- approved finite positive ProgressAmount;
- approved finite InteractionCooldownSeconds;
- server-authored ProximityPrompt;
- the correct objective definition and non-final role/state/phase permission.

Generated `ExtractionPoints` must exactly satisfy EscapeCoordinator:
- ExtractionMarkerId (not ExtractionId);
- InteractionCooldownSeconds;
- ProximityPrompt;
- unique stable marker and valid region;
- marker target linked to the map's readiness objective.

Compiler conformance tests must compare generated marker field names and values with the actual adapter code contract. Do not assume that names which “look equivalent” are compatible.

### 5.4 Items, recipes and fallback transactions

For every required objective:
- resolve every item ID through SharedCatalog;
- verify quantity requirements are positive and satisfiable;
- verify the item can be acquired through the declared resource/crafting graph;
- verify every fallback path has an existing map region, deterministic source, compatible output and quantities;
- verify fallback paths do not depend on the resource/objective they are meant to replace;
- verify one Survivor can obtain and carry the required items within the authored path.

Do not generate an ObjectivePoint that directly advances progress while ignoring required item consumption. Objective interactions must ultimately call the approved atomic inventory/objective transaction boundary with a stable operation identity. If the production transaction is unavailable, do not claim the item requirement is implemented; block the production artifact or explicitly disable that objective/map slice.

### 5.5 Threat and disaster abilities

Every manifest AbilityId must map explicitly to exactly one:
- effect-backed ability with EffectDefinitionId; or
- separately typed intel/controller action with its own server contract.

Resolve ability IDs to the actual MonsterEffectCatalog/DisasterEffectCatalog symbols. Never infer by prefix or similar spelling. Validate:
- allowed controller mode and map;
- allowed phases and RegionIds;
- warning, active, recovery/expiry and cooldown;
- target/effect parameters and server budget/cost where applicable;
- telegraph, counterplay and accessible visual/text/audio alternatives;
- cleanup/rollback and no permanent blockage of required routes.

Compile fails if any AbilityId lacks a mapping. Preserve the documented Warden intel ID alias issue until resolved; do not silently alias IDs at runtime.

## 6. Version, hashing and runtime admission

### 6.1 Separate different version meanings

Do not overload one value as all of these:
- `ManifestSchemaVersion`: parser/schema contract version;
- `CompilerVersion`: compiler implementation/version;
- `MapVersion`: owner-approved production map revision;
- `ContentRevision`: approved content package revision;
- domain versions: objective graph, item catalog, resource node set, recipe catalog, shelter region set, threat ability catalog and accessibility profile;
- `ManifestDigest`: canonical source-data digest;
- `GreyboxRevision`: prototype layout revision, never a production MapVersion.

The digest cannot be used as a replacement for the owner's version semantics or approval.

### 6.2 Digest rules

- Compute a per-map digest over normalized map content and a shared-catalog digest over shared catalog data.
- Compute a build/lock digest over the complete ordered input set and compiler/schema identity.
- Canonicalization must be deterministic; no timestamps, developer workstation paths, random IDs or unstable iteration order.
- Any semantic input change must change the appropriate digest.
- A comment/format-only change may leave the normalized content digest unchanged, while the source file Git SHA changes. Preserve both identities in the lock file.
- Keep the full SHA-256 in the server-only lock/generated module. If the experience uses Roblox's documented server-authority attribute replication model, its attribute constraints include a maximum 50-character string value; do not place a 64-character digest into a replicated attribute. Use a short approved revision token as an optional model attribute and retain the full digest server-side.

### 6.3 MapLoader full bundle validation

At load time compare:
- MapCatalog's complete approved version bundle;
- every corresponding template attribute/version field;
- generated manifest digest/release identity expected by the server;
- map ID, threat archetype and controller mode;
- actual template folder hierarchy and controller spawn/anchor exclusivity.

Reject missing, stale or mixed-version templates before cloning or creating any gameplay service context. Include the exact mismatched field in a stable non-sensitive reason code. Do not load a template simply because MapVersion alone matches.

The loaded map context and immutable match snapshot retain the accepted bundle, so objective/resource/ability/extraction operations can prove they use the same MapVersion and catalog revisions.

### 6.4 Do not replicate server-only manifests

Generated runtime registry/manifest data belongs under server-owned code (candidate path: `src/server/Services/Generated/MapManifestData.lua`). The default project and MatchPlace project both currently include the server Services subtree. Do not place required item conditions, hidden threat tuning, private fallback logic or unapproved internal metadata into ReplicatedStorage or client-visible Workspace attributes.

Roblox replicates server-authored instance properties/attributes to clients and does not guarantee replication order across distinct instance/property changes. Client UI should use server-authored public snapshots, wait for expected instances and tolerate delayed streamed content; it must never decide gameplay state from a manifest copy replicated to the client.

### 6.5 Deep immutability in Luau

Generated catalogs are nested tables. `table.freeze()` is shallow: freezing the outer catalog does not freeze nested map/objective/ability arrays. Generate or call one reviewed recursive deepFreeze routine, and test that nested map records, arrays and child catalog records are also frozen. Returning a shallow clone of the root table is not a defensive boundary if callers still receive mutable nested tables.

## 7. Recommended generated artifacts

Build output should be predictable and committed or reproducibly produced as part of the build:

1. `src/server/Services/Generated/MapManifestData.lua` — server-only typed immutable map/catalog IR.
2. `studio/generated/FiveMapGreyboxInput.lua` (or an equivalent data artifact) — semantic IDs/regions/routes and approved prototype layout input.
3. `studio/generated/FiveMapValidatorExpectations.lua` — validator expectations from the same IR.
4. `build/map-manifest.lock.json` — source paths/hashes, canonical digests, schema/compiler versions and all map version bundles.
5. `build/map-manifest-report.json` — structured diagnostics, output checks and unresolved TBDs per mode.

If the Studio tool cannot import an external module from the current authoring workflow, have the compiler emit a complete pasteable generated authoring script or have the Studio MCP authoring adapter import the generated data. Do not manually retype a generated table into a new script.

Generated files must be clearly marked; never edit them by hand. Hand-authored logic templates and domain services remain separate from generated data.

## 8. CI and verification design

The inspected branches currently have no `.github/workflows` directory. GitHub Actions supports pull-request, push and manual workflow events; a future map validation workflow can run without publishing a Roblox experience.

Proposed non-deployment job stages:
1. Confirm repository/branch and expected manifest file inventory.
2. Strict YAML parse and JSON Schema 2020-12 validation.
3. Semantic graph/cross-reference/solo/fallback/controller/ability validation.
4. Prototype compiler run for all five maps and comparison of deterministic output hashes.
5. Production compiler validation in fail-closed mode (expected to report current TBD/approval blockers, not to emit a RuntimeReady artifact).
6. Generated-output freshness check: regenerate twice and fail on byte differences or dirty generated files.
7. Luau parse/type/static checks and Rojo builds for default and MatchPlace project mappings.
8. Source contract tests proving MapLoader, ObjectiveInteractionAdapter, EscapeCoordinator and controllers accept generated production fixtures and reject malformed/stale fixtures.

Use pinned toolchain/compiler/dependency versions and a lock file. Roblox's Rojo guidance specifically recommends consistent tool versions via a toolchain manager; Git/CI can build from the project files. Keep publishing/deploy permissions and secrets out of this workflow.

### Studio-only execution gate

Pure compiler tests and Rojo builds do not prove Roblox engine runtime behavior. Once the merged integration branch and correct isolated Studio place are confirmed:
- run the generated prototypes in Studio;
- inspect hierarchy and each marker attribute;
- run semantic validation;
- run TestService/Test tab tests against live DataModel/physics/replication;
- execute 1v1 flow and physical routes;
- profile the target device classes and streaming states;
- capture build SHA, manifest hashes, Studio target identity, test output and video/log evidence.

The current `test.project.json` readiness test is useful for fail-closed admission but is not a compiler test and was not run in this audit.

## 9. Required compiler test matrix

| Test family | Positive cases | Negative cases |
|---|---|---|
| YAML parser | Five current map files, SharedCatalog, quoted IDs | Duplicate mapping key, malformed scalar, unsupported tag/alias, wrong YAML version |
| JSON Schema | Required fields/types/enums, prototype TBD form | Missing required field, extra key, wrong type, invalid enum, malformed ID |
| Unique IDs | All current IDs resolve once | Duplicate ObjectiveId/AbilityId/ResourceId/marker/route ID |
| Objective graph | All five graph shapes; one Survivor path | Cycle, missing dependency, optional node gates required node, RequiredPlayers != 1 |
| Controller mode | 3 EmbodiedHunter + 2 EnvironmentController | Missing ThreatSpawn, extra ControllerAnchor, missing ControllerAnchor, Env mode with ThreatSpawn |
| Route graph | All 20 named route endpoint pairs resolve | Missing region, unreachable required objective/extraction, duplicate edge where prohibited |
| Resource/item graph | All references resolve to SharedCatalog | Unknown ItemId/KitItemId/BuildableId/RecipeId, missing fallback source, impossible quantity |
| Ability mapping | Every AbilityId maps exactly once | Missing/duplicate EffectDefinitionId, illegal phase/region, no counterplay/cleanup, intel alias mismatch |
| Marker output | ObjectivePoint/ExtractionPoint match adapter contracts | Missing progress, cooldown, ID, prompt, region, duplicate marker, FinalEscape generic point |
| Version bundle | Exact nine-field template/catalog match | Mutate each field separately; reject stale or mixed revision |
| Determinism | Two clean runs produce identical bytes/hashes | Unstable map enumeration, timestamp/path leakage, unordered array mutation |
| Immutability | Generated nested data frozen | Nested map/objective/ability mutation must fail |
| Projection integration | Generated definition passes service schema | ObjectiveType enum, wrong marker attribute, stale template, missing version |
| Prototype/production isolation | Prototype output remains isolated/unloadable | Prototype output reaches production mapping/admission or sets RuntimeReady |
| Studio runtime | Verified 1v1 tests for each controller mode | Prompt exploit, missing streamed marker, stale template, controller cleanup leak |

Tests should not be tuned only to mirror the compiler implementation. Include independent fixtures authored against the written schema and exact runtime readers.

## 10. Implementation order

1. Freeze the canonical input inventory and resolve all schema questions without inventing gameplay values.
2. Publish the structural JSON Schema and YAML parser rules.
3. Build the strict parser + typed IR + structured diagnostics only.
4. Add semantic validators and fixture tests.
5. Define per-map GreyboxLayoutProfiles for provisional geometry separate from gameplay manifest.
6. Generate the server-only Luau projection and Studio authoring/validator inputs.
7. Add deterministic lock/report and reproducibility checks.
8. Update MapLoader to compare the full version bundle and immutable manifest identity.
9. Align ObjectiveInteractionAdapter, EscapeCoordinator and controller services to generated marker/ability contracts.
10. Add non-deployment GitHub Actions workflow after resolving the README test-policy conflict.
11. Reconcile PR #14 and #16 plus the matchmaking/shop base into one explicitly selected integration branch; resolve six overlapping files before validating.
12. Run Studio generation and the authorized 1v1 test matrix only after target verification and separate execution approval.
13. Keep all maps RuntimeReady=false until content approval, version lock, runtime tests and owner attestation pass.

## 11. Cross-referenced source and platform evidence

### Existing project research
- `enginejank-arch/Afterlife/Research/89 - AFTERLIFE Gameplay Transaction Tuple and Trusted Interaction Boundary Reconciliation.md`: current transaction-boundary design and earlier map compiler fields. It describes the older MapLoader baseline and must be read with the newer five-map contract; it does not replace five-map EmbodiedHunter/EnvironmentController rules.
- `Research/91 - AFTERLIFE Forgotten Valley and Hollow Forest Versioned Map Manifest Drafts.md`: first two map draft semantics and distinction between extraction readiness and individual escape.
- `Research/90 - AFTERLIFE Threat Ability, Combat Effect and Individual Escape Integration Contract.md`: ability/effect domain ownership and separate escape semantics.
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]: current five-manifest field mismatch inventory.
- [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]]: current branch divergence and runtime composition boundary.

### Platform documents
- [Roblox Creator Hub — Rojo](https://create.roblox.com/docs/projects/rojo): Git/source-of-truth and CI workflow options; partial management keeps place assets/Studio editing on Roblox while Git manages code. Rojo is a community tool and not maintained by Roblox.
- [Roblox Creator Hub — Luau type checking](https://create.roblox.com/docs/luau/type-checking): strict type-checking modes and static diagnostics.
- [Roblox Creator Hub — Luau tables](https://create.roblox.com/docs/luau/tables): nested tables are mutable unless recursively frozen; `table.freeze` is shallow.
- [Roblox Creator Hub — TestService](https://create.roblox.com/docs/reference/engine/classes/TestService): tests can run inside live playtest against actual scripts, physics and replication.
- [Roblox Creator Hub — Attributes](https://create.roblox.com/docs/scripting/attributes): server-authored properties/attributes replicate; replication ordering is not globally guaranteed.
- [Roblox Creator Hub — Server authority model](https://create.roblox.com/docs/projects/server-authority): server is source of truth; attribute string length limits apply when using that model.
- [JSON Schema specification](https://json-schema.org/specification): current JSON Schema release is 2020-12, with separate Core and Validation specifications.
- [YAML 1.2.2 specification](https://yaml.org/spec/1.2/): mapping keys are unique; strict parser validation should reject duplicate keys rather than accept ambiguous input.
- [RFC 8785 — JSON Canonicalization Scheme](https://datatracker.ietf.org/doc/html/rfc8785): an invariant JSON representation with deterministic property sorting can support repeatable hashing; the RFC is informational, not an Internet Standards Track standard.
- [GitHub Actions workflows](https://docs.github.com/en/actions/concepts/workflows-and-actions/workflows): repository workflows live in `.github/workflows` and can validate pull requests without deploying.

## 12. Evidence boundary

Verified by current GitHub reads and static cross-repository review:
- the current five-map source branch contains no compiler, generated directory or .github/workflows directory;
- MapCatalog validates nine version-bundle strings;
- MapLoader reads the template MapVersion attribute only and does not compare the full bundle;
- current project Rojo mappings and three mapped test scripts;
- open, draft PR #14 and #16 base/head/overlap status;
- Research/89 already specifies a versioned map manifest compiler and trusted interaction constraints, but its baseline predates current five-map controller-mode contracts;
- current map YAML and generator data duplication, provisional coordinate data location and current version readiness blockers.

Not verified:
- any compiler implementation or JSON Schema exists in the repository;
- CI workflows execute;
- YAML files pass a real parser/schema today;
- generated outputs build or are deterministic;
- Luau compilation/type checks pass;
- Studio/MCP is connected;
- any greybox was generated, inspected or traversed;
- MapLoader or controller services run end-to-end;
- RuntimeReady, publishing, deployment or production behavior.

**Status remains:** design/authoring groundwork only; every map is non-runtime-ready.


## 13. Additional P0 controller-mode branch incompatibility

A fresh direct source comparison found a more severe mismatch than the earlier folder/version findings:

| Artifact | Environmental map mode |
|---|---|
| YAML manifests | `environment-controller` |
| `MapCatalog.lua` on greybox-authoring branch | `EnvironmentalSystem` |
| `MapManifestCatalog.lua` on greybox-authoring branch | `EnvironmentalSystem` |
| `MapLoader.lua` on greybox-authoring branch | Requires `ThreatSpawn` and unconditionally places the Threat model there |
| `MapCatalog.lua` on runtime-registration branch | `EnvironmentController` |
| `MapLoader.lua` on runtime-registration branch | Requires ControllerAnchor and forbids ThreatSpawn for EnvironmentController |
| `DisasterControllerService.lua` on runtime-registration branch | Requires `EnvironmentController` and a ControllerAnchor |
| `Design/MapTemplateAuthoringContract.md` on runtime-registration branch | Uses `EnvironmentController` |

Consequences:
- The greybox-authoring branch cannot correctly load Forgotten Valley or Cinderline Ridge under its current MapLoader implementation: it requires a physical ThreatSpawn for every map and places a Threat character there.
- The same branch's catalog uses `EnvironmentalSystem`, which is not the enum expected by the runtime-registration branch's MapLoader/DisasterControllerService.
- The YAML's kebab-case `environment-controller` is not explicitly normalized by a compiler; code-facing enum mapping is currently branch-dependent.

**P0 correction:** choose one internal runtime enum, recommended `EnvironmentController` to align with the mode-aware runtime-registration MapLoader, DisasterControllerService and its matching authoring contract. The compiler should explicitly normalize the YAML `environment-controller` value to this code enum. Use `EmbodiedHunter` for the other mode. Add cross-branch tests proving:
- HollowForest/RookeryFairgrounds/AshglassFoundry require ThreatSpawn and forbid ControllerAnchor.
- ForgottenValley/CinderlineRidge require ControllerAnchor and forbid ThreatSpawn.
- Only EmbodiedHunter mode places a physical Threat character.
- EnvironmentController startup consumes ControllerAnchor and does not clone, teleport or require a monster rig.

Do not accept the greybox-authoring MapLoader as the integrated runtime mode contract. Reconcile it with the mode-aware runtime-registration implementation before selecting the final source branch.


## 14. Manifest status metadata and positive loader-test coverage

### 14.1 Runtime compatibility fields are not map content

The five YAML manifests contain `compatibility` fields such as:
- `expectedTemplateFolder`;
- `currentMapLoaderRecognizesMapId`;
- `currentObjectiveServiceSupportsTrustedInteraction`;
- `currentRuntimePinsMapVersion`;
- `currentEscapeIsPerPlayer`;
- `manifestCompilerImplemented`.

These are branch-/commit-dependent implementation status observations, not durable map design. They are inconsistent across the five manifest files: the first two include a `RuinedSeasonMaps` expected folder and mark MapLoader recognition true, while the newer three report false and omit the same folder field. The statement "current MapLoader recognizes this MapId" changes depending on whether the reader means main, runtime-registration or greybox-authoring branch.

**Correction:** move compatibility facts into a generated `ManifestCompatibilityReport` with explicit source repository, branch, commit SHA, audit time and checked module contract. Remove `expectedTemplateFolder` from per-map content; keep one project-level template-folder configuration. The compiler must not hash branch-local compatibility status into the canonical map-content digest or treat it as gameplay semantics.

The current `unresolvedRequiredValues` is also free-form explanatory text. It can assist authors but must not be the compiler's validation source. Generate a field-path list of unresolved placeholders from the typed IR and schema validation itself. Never parse the prose to determine whether production can build.

### 14.2 Current readiness test cannot exercise the successful loader path

The existing MapLoaderRuntimeReadinessTest uses the real MapCatalog, whose five maps are all RuntimeReady=false. MapLoader checks IsRuntimeReady before inspecting the template hierarchy. Thus the test's MapNotRuntimeReady result is expected before it reaches:
- ThreatSpawn versus ControllerAnchor conditions;
- full template version-bundle comparison;
- ObjectivePoint/ExtractionPoint schemas;
- resource/shelter/hazard folder validation;
- controller placement behavior.

The test is valid fail-closed regression coverage, but it is not positive MapLoader contract coverage and cannot expose the current greybox branch's unconditional ThreatSpawn requirement.

**Correction:** split loader tests into:
1. readiness rejection tests (retain current behavior);
2. injected/fake catalog tests with an approved fixture version bundle and synthetic templates for both controller modes;
3. full bundle mismatch tests (mutate each field with MapVersion held constant);
4. marker/ability adapter contract tests;
5. mode-specific threat placement tests.

Consider injecting MapCatalog (or an explicit readiness/version provider) into MapLoader so tests can supply controlled map definitions without changing production catalog state. If a module replacement approach is used, isolate it in the test mapping and prove the production mapping cannot load test fixtures.


## 15. Ability coverage and environmental-controller player experience

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

The five manifests contain 21 AbilityIds. The inspected runtime branch contains seven MonsterEffectCatalog effect keys, eight DisasterEffectCatalog effect keys and two Warden intel action aliases. Current map generator records carry AbilityId only; the controller services require explicit action/effect mapping, phase/region eligibility and timing fields. Several concepts are unmatched or semantically ambiguous (Rookery Ride Reversal/Showtime, Breaker ability-to-two-effect mapping, and Wildfire Falling Timber versus Emberfall). Do not create guessed aliases. Add a versioned AbilityCatalog and fail production compilation unless every AbilityId maps to one approved action/effect definition.

The EnvironmentalController branch has another incomplete contract: MapLoader.SpawnPlayers skips physical Threat placement in that mode, but does not stage the Threat player elsewhere. DisasterControllerService validates/stores ControllerAnchor but does not use it further in the inspected file; ThreatController.client.lua renders a fixed HUD and does not consume the anchor. The map authoring contract already says separate staging/presentation is outstanding. The compiler can validate anchor existence and mode, but must not imply player presentation is solved. Require an owner decision for remote console, overview operator or in-world station and a matching presentation/camera/staging policy.

Finally, ObjectiveInteractionAdapter does not check server-side `prompt.Enabled` inside the Triggered callback. Roblox security guidance explicitly says ProximityPrompt events can fire while server-disabled and recommends an enabled-state check, player-state checks, rate limiting and anchored/server-owned targets. Add this to the generated/production adapter conformance gate. Fixed objective/extraction marker parts should be anchored or carry equivalent server-owned movement validation.


The detailed ability ID/effect-handler crosswalk, EnvironmentalController staging gap and prompt-security comparison for both objective and extraction callbacks are now in [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]]. Include both ObjectiveInteractionAdapter and EscapeCoordinator in the generated template/interaction conformance suite; checking only the objective adapter is incomplete.


## 16. Effect-specific map assets are part of the compiled runtime contract

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

The current effect handlers call `findRequired` for concrete target descendants inside HazardZones. The generator currently authors only RegionId/RegionVolume for each hazard region. MapLoader, MapHazardService, the controller services and the current validator do not preflight all required effect asset descendants, so an ability can fail only when first activated.

Add a versioned EffectAssetContract registry keyed by EffectDefinitionId, including exact target descendants/classes/counts/attributes, required shared HazardWarnings, anchoring/server ownership, cleanup behavior and provenance. Compile this registry into validator expectations and fail production template validation before match admission if any target is missing or empty.

Cinderline Ridge requires a separate WildfireRegionSet: every HazardZones child must include non-negative FuelLoad, positive SpreadDelaySeconds and non-empty ConnectedRegions whose IDs exist. The current YAML does not fully specify that fire-spread graph; the greybox generator creates only RegionId, so WildfireSpreadService initialization will reject these prototype zone records. Do not infer ConnectedRegions from ordinary player traversal routes. Fire spread adjacency is a separate gameplay graph.


## 17. Effect action semantics and mitigation-state ownership

The effect asset registry is not enough by itself. See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

The inspected Tempest/Wildfire effect handlers currently mutate ParticleEmitter/light/surface properties and a wildfire region spread ledger. They do not implement all implied gameplay consequences such as wind force, flood flow, Survivor heat/burn exposure, smoke visibility effects, structure damage or ember collision. Each ability therefore needs a separate approved GameplayConsequenceContract. Do not infer these from telegraph/counterplay prose.

A concrete ownership gap exists for Cinderline firebreaks: DisasterControllerService and WildfireSpreadService read `FirebreakActive`, but no writer appears in the inspected runtime/map modules. The current objective adapter only increments objective progress. Add a server-owned firebreak/buildable transaction service that creates the state consumed by both ignition validation and spread. It must reserve/consume resources atomically and support rollback/cleanup. A completed objective must not be treated as proof that a firebreak exists.


## 18. Cinderline fireline objective/catalog split

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

The Cinderline design dossier and catalogs describe three related but distinct systems:
- Required `CR_ESTABLISH_FIREBREAK` objective: dossier says cleared ground/water/approved tools; YAML requires Wood + RepairKit with a Quarry fallback; generator places its prototype interaction in CR_NORTH_FIREBREAK.
- Candidate `BUILDABLE_FIREBREAK_BARRIER`: SharedCatalog status proposed, with proposed `ITEM_FIREBREAK_BARRIER_KIT` and `RECIPE_FIREBREAK_BARRIER_KIT`; the required objective does not require this kit.
- Proposed `ITEM_WATER_CANISTER` and `ITEM_FIRE_SUPPRESSION_KIT`: neither is listed in current Cinderline resource output nodes, despite the dossier's deterministic water/suppression source/refill intent.

Do not combine these into one `FirebreakActive` toggle. The compiler schema must model FirebreakClearance, FirebreakBarrier and WaterSuppression as distinct domain operations/states until an explicit owner decision says otherwise. One authoritative FirebreakRegionState should define the cleared line/regions that block wildfire spread; an optional barrier has a separate placement transaction; water suppression has a distinct acquisition/refill and active-effect transaction. Both ignition validation and neighbor propagation must query the same state owner.

The compiler must also validate acquisition closure for every resource used as required objective cost or necessary counterplay. A valid ItemId in SharedCatalog is not enough: a map must have at least one deterministic acquisition/refill path, including fallback, or explicitly document that it is supplied by a world interaction/service rather than inventory.


## 19. PR #21 draft-manifest conformance finding

See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

PR #21's new Cinderline manifest declares correct distinct interaction/objective IDs but incorrectly assigns all six ObjectivePoints to `CR_RESTORE_WATER_PUMP` in `CR_WATER_TANK_CREEK`. The builder has its own correct objective-to-region lookup table, and the validator only checks that point ObjectiveIds and regions exist in the same map. This proves existence checks and a duplicate hard-coded table are insufficient.

Compiler semantic validation must compare each ObjectivePoint to the exact canonical interaction contract:
- PointId/InteractionId;
- ObjectiveId;
- RegionId;
- target marker type and world instance reference;
- required role/phase and item/action rule.

Add negative tests where a point is changed to another valid ObjectiveId or valid RegionId. The compiler must reject it.

PR #21 also adds a separate `SharedCatalog.manifest.yaml` using identifiers like MAT_WOOD, TOOL_REPAIR_KIT and KIT_WATER_HOSE, while the vault's current SharedCatalog.v1 uses ITEM_WOOD, ITEM_REPAIR_KIT and other distinct names. Choose one canonical vocabulary and a formal migration/crosswalk before porting either catalog. Do not alias by string similarity.

The PR's Disaster Controller Command Deck is a proposal (bounded ControllerAnchor camera) rather than implemented client code. It is a candidate design direction that still needs owner approval and implementation.


## 20. PR #21 five-map ObjectivePoint binding result

The full comparison is in [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

A direct join of the PR #21 map manifests' Interaction records and ObjectivePoints against the PR #21 generator's expected objectiveRegions table found:
- HollowForest: 6/6 point tuples correct.
- ForgottenValley: 6/6 correct.
- RookeryFairgrounds: 1/6 correct, 5 misbound.
- AshglassFoundry: 1/6 correct, 5 misbound.
- CinderlineRidge: 1/6 correct, 5 misbound.

15/30 ObjectivePoints are semantically wrong. All individual referenced IDs still exist, so the current validator's uniqueness/definition/known-region checks are insufficient. The validator must join PointId to its Interaction record and compare exact ObjectiveId, RegionId, WorldInstanceId and prompt contract. Add a negative fixture for every field, including substitutions to another valid ObjectiveId or valid RegionId.


## 21. PR #21 objective graph fields still diverge from the generator

The PR #21 audit in [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]] found:
- RF_RESTORE_PUBLIC_LIGHTS has a dependency on RF_RESTORE_FAIR_POWER in both the vault and PR #21 YAML, but PR #21's generator and validator encode no dependency.
- The current PR #21 AF_RESTORE_SAFETY_LIGHTS YAML, generator and validator all encode an empty dependency, while the vault-canonical Ashglass manifest retains AF_LOCATE_CONTROL_STATION. This is a cross-authority design migration discrepancy, not an internal PR #21 generator mismatch.
- The validator duplicates the generator's expected table, so it is not an independent manifest comparison.

Compile the objective graph from one source and compare generated output against the exact normalized YAML dependencies. Optional status does not permit dropping a dependency; it only means the node does not gate extraction. Require an owner-approved migration before accepting the PR #21 Ashglass change.

Every PR #21 manifest also leaves `RequiredPlayers` as `TBD_POSITIVE_INTEGER`. This conflicts with the approved one-Survivor completion floor. Require RequiredPlayers=1 on every required node in Production and Prototype semantic validation; do not relax this into a guessed value because the solo rule is already approved. RequiredProgress and other numerical tuning remain separate TBD blockers.


## 22. PR #35 / PR #40 implementation status — branch-specific correction

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

The inspected PR #35/40 source line now has genuine improvements that should be preserved:
- MapLoader performs full nine-field template/catalog version-bundle comparison.
- It enforces eleven distinct Survivor spawns and the correct EmbodiedHunter/EnvironmentController spawn exclusivity.
- MapLoader positive/negative template fixtures cover both controller modes and version-bundle mismatch.
- The Luau MapManifestCompiler validates objective DAGs, RequiredPlayers=1, positive progress and final-extraction readiness.
- PR #40 adds a 21-entry ThreatAbilityCatalog and a ThreatService request/telegraph/recovery orchestration API.

These do **not** complete the canonical pipeline or runtime:
- The compiler reads hand-maintained Luau MapManifestCatalog, not YAML. It does not parse or hash the actual YAML inputs.
- Compiled output omits Interactions, ObjectivePoints, exact point/objective/region/world-instance tuples and ExtractionRegionId.
- TrustedInteractionAdapter exists but needs manifest.Interactions, which the compiler does not emit; MatchService still injects/uses ObjectiveInteractionAdapter instead.
- Objective interaction progress still lacks the required atomic inventory-cost transaction.
- ThreatService is not wired to MatchService or MatchPlaceBootstrap; it requires a six-method AbilityRuntime adapter that is not implemented in the inspected service tree. Its tests inject a fake runtime.
- ThreatAbilityCatalog uses generic EFFECT_<AbilityId> strings and TBD profiles, not approved EffectDefinitionIds resolved to actual Monster/Disaster/Combat handlers.
- Cinderline WildfireSpreadService requires FuelLoad, SpreadDelaySeconds and ConnectedRegions on every hazard region; these are not fully represented in MapManifestCatalog/compiler output or applied to the region instances.

Do not say the newer loader still checks MapVersion only: that defect belongs to the earlier branches. For PR #35/40, full bundle comparison is present. It remains an unmerged candidate and has no Studio test execution evidence in this audit.


## 23. Extraction marker region and builder ordering defect

The PR #21 greybox generator places all extraction markers in the last entry of the map's ordered Regions array rather than the explicit YAML `extraction.regionId`. This happens to coincide for HollowForest, RookeryFairgrounds and CinderlineRidge, but not ForgottenValley. PR #21's Ashglass YAML and generator both use AF_BREAK_ROOM_SHELTER, while the canonical Ashglass dossier and vault manifest identify AF_SHIPPING_BAY as the extraction approach.

Add `ExtractionRegionId` to the canonical typed IR and required template point crosswalk. Generator and validator must consume it; ordered region position is never a semantic selector. Validate exact marker ID, region ID, world instance and relation to the FinalEscape readiness objective. A positive count of one extraction part is not sufficient.
