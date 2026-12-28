# Deep Research — PR #35 / PR #40 Manifest Compiler and Threat Runtime Integration Audit

**Review date:** 27 December 2026  
**Status:** Static source/branch audit only. No PR merged; no source changed; no test executed in Roblox Studio.  
**Source:** `enginejank-arch/Afterlife`, PR #35 head and PR #40 head.  
**Related:** [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]], [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]], [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

## 1. Executive result

PR #35 and PR #40 provide meaningful improvements over the older greybox-authoring/runtime-registration snapshots:

- PR #35 introduces a Luau-side `MapManifestCompiler`.
- Its MapLoader compares the full nine-field MapCatalog version bundle against template attributes.
- It enforces `EmbodiedHunter` versus `EnvironmentController` spawn rules.
- It requires eleven distinct Survivor spawn candidates.
- It includes positive/negative template fixtures for both controller modes, spawn cardinality and bundle mismatch.
- Its compiler checks objective dependency graphs, solo player requirements, positive progress and terminal FinalEscape semantics.
- PR #40 adds a map-scoped ThreatAbilityCatalog and ThreatService request/telegraph/recovery orchestrator.

These are useful candidate implementations, but they do **not** form a complete integrated five-map runtime.

The key distinction: PR #35's `MapManifestCompiler` is a **Luau catalog compiler**, not a YAML compiler. It loads hand-authored `MapManifestCatalog.lua`; it does not parse the five map YAML files or prove the Luau projection was generated from them. Its compiled output omits `Interactions`, `ObjectivePoints`, their point/objective/region crosswalk and `ExtractionRegionId`.

PR #40 is a direct descendant of PR #35's head in Git history (46 commits ahead, 0 behind), but the new ThreatService remains unconnected to MatchService and the MatchPlace bootstrap. MatchService still uses MonsterControllerService, DisasterControllerService and ObjectiveInteractionAdapter. ThreatService requires an injected six-method AbilityRuntime; no concrete implementation was found in the inspected service tree or bootstrap, and its test injects a fake runtime.

**Decision:** preserve the PR #35 mode-aware loader and version-bundle validation as improvements for reconciliation. Treat the compiler, interaction adapter and ThreatService as partial candidate subsystems until the source pipeline and composition root are connected. Do not treat PR mergeability, file presence or authored tests as proof of live runtime integration.

## 2. PR status, ancestry and branch boundary

Latest GitHub metadata read:
- **PR #35** — `feat(matchplace): gate map loading on production manifest compilation`
  - open, draft, unmerged;
  - base: `codex/rs-party-continuity-snapshot` @ `510bda2d865aefd7ba7022af30d57ab0e0520a05`;
  - head: `codex/rs-matchplace-manifest-compiler-integration` @ `90940915911d9ef73f5a4f4962f2d5cecd6c2d26`.
- **PR #40** — `feat(threat): add five-map ability catalog and orchestration`
  - open, draft, unmerged;
  - base: `codex/rs-combat-service` @ `7384d7f874d03d2813400ead599f5f7b53fca90b`;
  - head: `codex/rs-threat-service` @ `0574d9019cc7b221884a9c832127b9ee1dfd9abf`.

GitHub compare confirms PR #40 head is 46 commits ahead / 0 behind PR #35 head; PR #35 is the merge base. The PR metadata bases differ and neither PR is merged. A linear commit ancestry does not prove that the PRs are approved, tested, or production-integrated.

GitHub returned `updated_at` timestamps on 28 December 2026, later than this review date. Treat this as a metadata chronology anomaly; re-check timestamps before relying on them as evidence.

## 3. PR #35 compiler: useful projection validation, not a YAML pipeline

### 3.1 Input and provenance

`src/server/Services/MapManifestCompiler.lua` SHA: `a800942d928b5d2eefe6496093cd48a417788b8b`.

The compiler requires `MapManifestCatalog` and its compile entry point obtains the manifest via `MapManifestCatalog.Get(mapId)`. It does not load YAML, parse an external schema, compute source YAML hashes or prove which source file generated the Luau table.

`src/server/Services/MapManifestCatalog.lua` SHA: `1aeadc51c8e4835172742bb4f892d1775c455471`.

The catalog is a hand-maintained Luau projection. The five YAML manifests and this Luau table remain independent copies. It is appropriate to describe the current code as a **Luau manifest projection compiler**, not as an implemented deterministic YAML-to-runtime build pipeline.

### 3.2 Fields currently represented

The compiler processes:
- map identity, pillar, threat archetype and controller mode;
- region records;
- required/optional objective definitions and their dependency graph;
- hazard-zone records and region membership;
- resource records and item IDs;
- shelter-zone records;
- threat ability ID arrays;
- protected-volume IDs;
- Survivor spawn-candidate IDs;
- extraction marker ID and readiness objective ID;
- the MapCatalog version bundle.

It validates objective types internal to its own catalog, `RequiredPlayers=1`, positive integer `RequiredProgress`, acyclic dependencies, required objectives not depending on optional objectives, and one terminal FinalEscape node with prerequisites.

Authoring/Prototype compilation returns `PrototypeOnly=true` and `RuntimeReady=false`. Production compilation fails closed unless manifest status, readiness, numeric approval, MapVersion and MapCatalog version-bundle gates are all satisfied.

### 3.3 Fields omitted from compiler input/output

The compiler does not accept or return:
- `Interactions`;
- `ObjectivePoints`;
- PointId / InteractionId / ObjectiveId / RegionId crosswalk;
- point-to-world-instance binding;
- `ExtractionRegionId`;
- objective item requirements and deterministic fallback paths;
- full recipe inputs, outputs and acquisition closure;
- versioned WildfireRegionSet (FuelLoad, SpreadDelaySeconds, ConnectedRegions);
- EffectAssetContract records;
- a concrete AbilityId-to-existing-effect-handler mapping.

This is significant because PR #21's YAML contains Interactions and ObjectivePoints, and the current Studio generator separately creates point markers. PR #35's compiler cannot validate these relationships because they are not in its data model.

## 4. Objective runtime and TrustedInteractionAdapter are not yet connected

### 4.1 Separate objective schemas

The PR #35 Luau catalog helper uses compiler categories such as `RequiredObjective`, `OptionalObjective` and `FinalEscape`. The current ObjectiveService accepts `Primary`, `Secondary`, `Preparation`, `FinalEscape` and `Threat`, and it initializes from template `ObjectiveDefinitions`.

MatchService continues to initialize ObjectiveService from the loaded map/template definitions; it does not build ObjectiveService directly from the compiler's `Manifest.Objectives`.

This is a projection/ownership boundary, not a proven current live failure: the compiler categories are not currently passed directly to ObjectiveService. If compiled Objectives are intended to become the runtime source, Codex must define and test the explicit enum and attribute conversion. Do not send `RequiredObjective` directly into the current ObjectiveService enum.

### 4.2 TrustedInteractionAdapter exists, but compiler supplies no Interactions

`TrustedInteractionAdapter.Initialize` explicitly requires `manifest.Interactions` as a table and builds its server-side registry from those records. The PR #35 compiler and Luau MapManifestCatalog do not emit Interactions, so the adapter cannot receive a complete compiled manifest through the present compiler path.

The inspected PR #40 MatchService still depends on and initializes `ObjectiveInteractionAdapter`; it does not inject or initialize `TrustedInteractionAdapter`. MatchPlaceReadinessGate lists the TrustedInteractionAdapter module name, but a module-presence check is not construction, dependency injection, initialization or use.

### 4.3 The newer adapter still does not enforce manifest item costs

TrustedInteractionAdapter's Objective intent calls `ObjectiveService:UpdateProgress` using ObjectiveId and ProgressAmount. Its registry does not copy/enforce objective RequiredItems or atomically consume required inventory and advance objective progress. Resource, craft and shelter intents are separately dispatched.

Therefore the newer adapter is not, by itself, the atomic objective-item transaction required by the YAML itemRequirements/fallback design. Keep item-cost enforcement as an explicit domain transaction and test failure/replay/concurrency behavior.

## 5. PR #35 MapLoader improvements to preserve

`src/server/Services/MapLoader.lua` SHA: `0b4ac16ac72a91d754ddeaf736ebd08722a1c472`.

Compared with the earlier greybox-authoring branch, the PR #35/40 loader:
- compiles the map in Production mode before loading;
- rejects maps not marked runtime-ready;
- compares the template MapVersion to MapCatalog;
- compares all nine version-bundle fields against template attributes;
- rejects PrototypeOnly templates;
- requires eleven distinct Survivor spawn parts;
- requires EmbodiedHunter maps to have ThreatSpawn and no ControllerAnchor;
- requires EnvironmentController maps to have ControllerAnchor and no ThreatSpawn;
- requires the objective, objective-point, extraction, resource, shelter, hazard and ability folders;
- retains the compiled manifest and accepted version bundle in map data.

This corrects the earlier branch's unconditional ThreatSpawn requirement and MapVersion-only comparison. This improvement is specific to the PR #35/40 line; do not attribute it to main or to all branches.

However, the loader cannot verify point-to-interaction parity because its compiled manifest does not contain the point/interaction crosswalk. Folder presence is not semantic template validation.

### Tests authored, not executed

`tests/MapLoaderFiveMapTemplateContractTest.server.lua` includes positive/negative fixtures for both controller modes, eleven unique Survivor spawns, invalid spawn/controller combinations, MapVersion, PrototypeOnly and full version-bundle mismatch. The source contains a 9-case self-test message, but no Studio execution evidence was retrieved.

`tests/MapManifestCompilerTest.server.lua` tests compiler objective graphs/readiness, not YAML parsing or point/interaction crosswalks. These tests are source artifacts until actual test output tied to a Studio target/commit is recorded.

## 6. PR #40 ThreatAbilityCatalog and ThreatService

### 6.1 Catalog entries remain design-only placeholders

`src/server/Services/ThreatAbilityCatalog.lua` SHA: `fb0944716c0c81b284eaeffa0030ad07122d20b7`.

It contains the five-map ability ID inventory and catalog metadata, but emits `EffectDefinitionId = "EFFECT_" .. AbilityId` and leaves cooldown, range, resource, telegraph, animation, audio, VFX, accessibility and concurrency profiles as TBD. CatalogStatus is DesignOnly and NumericTuningApproved=false.

Those generated EffectDefinitionIds are generic placeholders, not verified entries in the existing MonsterEffectCatalog, DisasterEffectCatalog or CombatService effect registry. They do not resolve the earlier concrete effect-handler/asset crosswalk. A catalog listing an AbilityId is not proof its handler is implemented.

### 6.2 ThreatService is an orchestration service with an injected runtime

`src/server/Services/ThreatService.lua` SHA: `6cfe00211c3196e538b0e1dbd8a8e625c1e8a59b`.

ThreatService handles role/map/phase eligibility, idempotent request identity, ability reservation, telegraph, commit/recovery and cancellation. It requires an injected `AbilityRuntime` implementing:
- ValidateAndReserve;
- StartTelegraph;
- CommitEffect;
- ReleaseReservation;
- GetEffectStatus;
- CancelTelegraph.

No concrete implementation of this interface was found in the inspected `src/server/Services` inventory or MatchPlaceBootstrap. CombatService has an ApplyEffect API, and MapHazardService has Apply/Clear effect APIs, but neither implements that six-method AbilityRuntime contract. An explicit adapter is still required to route to CombatService, MapHazardService or other owners.

### 6.3 ThreatService is not wired into MatchService / MatchPlace bootstrap

In the inspected PR #40 source:
- MatchService still depends on MonsterControllerService, DisasterControllerService, ObjectiveInteractionAdapter and the existing escape/hazard services.
- MatchService has no ThreatService dependency or initialization.
- MatchPlaceBootstrap validates MatchPlaceReadinessGate, then constructs backend/profile/monetization/arrival/shutdown services; it does not construct ThreatService, AbilityRuntime, MatchService, MatchRuntimeService, MapLoader, ObjectiveService or TrustedInteractionAdapter.
- MatchPlaceReadinessGate lists ThreatService, ThreatAbilityCatalog and TrustedInteractionAdapter as required modules, but checks module presence only.
- MapCatalog still marks the five maps not runtime-ready, so the readiness gate deliberately blocks startup.

ThreatService tests inject a fake catalog, fake role owner and fake AbilityRuntime. They provide useful unit-contract evidence for request idempotency, telegraph phases and recovery against those stubs; they do not prove actual effect handlers or live MatchService integration.

## 7. Cinderline WildfireRegionSet remains incomplete

The inspected PR #40 `WildfireSpreadService.Initialize` requires every HazardZones child to have:
- RegionId;
- non-negative numeric FuelLoad;
- positive numeric SpreadDelaySeconds;
- non-empty ConnectedRegions;
- neighbor IDs resolving to other wildfire regions.

MatchService invokes WildfireSpreadService.Initialize for CinderlineRidge. The PR #35 Luau MapManifestCatalog only includes three coarse Cinderline hazard records (Ranger fuel, Quarry fuel, Ridge Firebreak); it does not provide a complete neighbor graph or SpreadDelaySeconds for every region. The compiler does not compile a WildfireRegionSet or populate these required attributes on the actual HazardZones instances.

Therefore a production Cinderline template without those attributes will be rejected by WildfireSpreadService during match initialization. The catalog's `FirebreakActive=true` value is just a Luau catalog field; runtime spread reads the region Instance attribute. No writer/transaction was found that copies this value onto the actual world region. Do not represent this as an operational firebreak.

Keep the separate firebreak clearance, optional barrier and water-suppression contracts described in [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

## 8. Correct implementation order

1. Preserve PR #35's mode-aware MapLoader and nine-field version comparison as candidate improvements.
2. Keep PR #40 ThreatAbilityCatalog/ThreatService design-only until its EffectDefinitionId values resolve to real approved handlers and an AbilityRuntime adapter exists.
3. Establish one canonical YAML authority and a deterministic host-side parser/compiler; generate the Luau MapManifestCatalog rather than maintaining it independently.
4. Extend the manifest and compiler schema with Interactions, ObjectivePoints, exact PointId/InteractionId/ObjectiveId/RegionId/WorldInstanceId tuples and ExtractionRegionId.
5. Make template validation compare actual server-owned point and extraction instances against the exact compiled crosswalk.
6. Integrate TrustedInteractionAdapter into the real MatchService composition only after the compiled Interactions exist; add atomic inventory/objective operations for item requirements/fallback paths.
7. Define and inject the real AbilityRuntime adapter. Map each AbilityId to one approved effect action and prove all effect assets exist; do not use generic `EFFECT_<AbilityId>` as proof.
8. Add a complete versioned WildfireRegionSet, authoritative FirebreakClearance owner, distinct barrier placement and water-suppression transactions.
9. Build the full MatchPlace dependency/startup graph; start gameplay runtime subscriptions before MatchArrivalService admission and add rollback/cleanup for every constructed service.
10. Execute compiler/MapLoader/Threat tests in verified Studio, then 1v1 end-to-end, physical traversal and device/performance tests. Preserve exact commit, manifest revision, Studio target and output evidence.
11. Keep all five maps RuntimeReady=false until authored content, approvals, runtime wiring and evidence pass.

## 9. Cross-references

- [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]]
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]]
- [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]]
- [[Development Intelligence/PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]]
- [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[API Contracts/MapLoader - API Contract]]

## 10. Evidence boundary

Verified by GitHub reads:
- PR #35/#40 are open draft/unmerged; PR #40 head is 46 commits ahead/0 behind PR #35 head.
- Compiler reads MapManifestCatalog Luau, not YAML; compiled schema omits Interactions/ObjectivePoints/ExtractionRegionId.
- PR #35/40 MapLoader checks full version bundle and controller-mode-specific spawn rules.
- MapLoader test source includes positive and negative fixtures.
- MatchService still uses legacy ObjectiveInteractionAdapter and Monster/Disaster controller services.
- TrustedInteractionAdapter exists but receives no compiled Interactions and is not injected by inspected MatchService.
- ThreatService requires a six-method AbilityRuntime; no concrete service/adapter found in the inspected service inventory/bootstrap.
- Threat catalog uses generic effect IDs and TBD profile values.
- Cinderline WildfireSpreadService requires fields missing from the current compiled manifest design.

Not verified:
- PR approval/merge;
- CI execution;
- Luau compilation/type checks;
- YAML parser/schema validation;
- Studio execution of authored tests;
- a concrete AbilityRuntime or complete Threat effect lifecycle;
- 1v1 end-to-end match;
- physical map traversal, accessibility or performance.

All five maps remain non-runtime-ready.


## 11. Interaction and startup-gate precision addendum

### TrustedInteractionAdapter positive controls

A further direct read of PR #40 `TrustedInteractionAdapter.lua` confirms it is **not** a ProximityPrompt Triggered callback adapter. It accepts a server-side interaction request envelope and:
- verifies the Player instance belongs to Players;
- resolves TargetStableId in its server registry and checks IntentType;
- rejects request-ID payload conflicts and replays the same recorded operation result for duplicate request IDs;
- verifies the target instance remains a descendant of the active map model;
- validates a BasePart target, server-observed distance and line of sight;
- calls injected request policy and active match context providers;
- validates allowed phases and roles;
- enforces a per-player/interaction cooldown;
- routes supported objective/resource/craft/shelter intents to server-owned services.

These are valuable trusted interaction controls and should be preserved. The gaps are narrower and separate:
- It requires `manifest.Interactions`, which the PR #35 compiler does not emit.
- It is not constructed/injected by the inspected MatchService/bootstrap.
- It does not verify the target BasePart is anchored or server-owned; map membership and server-observed position alone do not prevent client-owned unanchored target movement.
- Objective intent still calls ObjectiveService.UpdateProgress without consuming manifest-required items atomically.

The older ObjectiveInteractionAdapter and EscapeCoordinator remain ProximityPrompt-based and do not perform a server-side `prompt.Enabled` check in their callbacks. That prompt-specific issue applies to those legacy paths, not to TrustedInteractionAdapter, which receives a separate request envelope and has no prompt instance to query.

### Readiness gate is explicitly presence-only

The PR #40 `MatchPlaceReadinessGate` comment says structural module presence is necessary, not proof of runtime readiness. Its Validate method enumerates required child ModuleScripts with FindFirstChild and checks MapCatalog.IsRuntimeReady; it does not require/construct the modules, resolve their constructors or verify they are injected/started.

MatchPlaceBootstrap invokes that gate, then constructs backend/profile/monetization/arrival/shutdown services. It does not instantiate MatchService/MatchRuntimeService/MapLoader/ObjectiveService/TrustedInteractionAdapter/ThreatService/AbilityRuntime or start the gameplay composition. All five MapCatalog entries currently have RuntimeReady=false and the nine version strings remain TBD, so `NoRuntimeReadyMaps` intentionally blocks startup.

Do not equate:
1. a ModuleScript exists;
2. the gate finds it;
3. a service instance is constructed;
4. the service initializes for a particular match;
5. the service is started and bound to requests/events;
6. a live Studio match proves the end-to-end behavior.

Each is a separate proof stage.


## 12. ThreatService has no client-facing transition publisher in this branch

A further full-tree/source search of the PR #40 `codex/rs-threat-service` branch found:
- no `ThreatController.client.lua` or other Threat-specific client controller under the runtime client tree;
- no RemoteEvent creation/FireClient/FireAllClients path in ThreatService;
- no server-to-client transition event bridge for ability request, resource reservation, telegraph start/end, effect commit, recovery or cancellation.

ThreatService exposes server method results and status/snapshot queries (`RequestAbility`, `GetAbilityRequestStatus`, `GetAbilitySnapshot`, `GetThreatSnapshot`). Match-level revision is present, but no per-request transition EventId/RequestRevision or push publisher was found. Thus a future client would require an explicit polling contract or, preferably where approved, a server-owned transition event bridge with request identity/revision and stale-event rejection. The PR #21 Disaster Command Deck remains a proposal document, not a client implementation.

Do not claim the environmental-controller/Threat HUD is implemented by the presence of the catalog or service. Define the public snapshot/transition payload, bridge, client controller, input modes, accessibility, camera/staging and cleanup, then test them on desktop/touch/gamepad in Studio.


## 13. Follow-on PR landscape — do not combine branches by feature name

A further PR search found six related changes that must be tracked as separate candidate lines:

| PR | State / base → head | Changed scope | What it establishes |
|---|---|---|---|
| #34 — manifest compiler | Open draft; identity-parity base → manifest-compiler head | MapTemplateAuthoringContract, MapManifestCompiler, tests | Earlier compiler line. It is still the Luau catalog projection/compiler, not proof of YAML parsing. |
| #41 — ThreatService facade | Closed, unmerged draft | ThreatService, design doc and tests | Do not treat its facade as merged or active. PR #40 is a different ThreatService orchestration line. |
| #46 — policy/results stack | Open draft; PR #40 head → policy/results head | MatchRuntimeService, result/reward/disconnect/victory/return policies and tests | Adds significant lifecycle/policy modules. It does not change MatchPlaceBootstrap or MatchService in its file list; the new MatchRuntimeService has no composition root in that PR. |
| #50 — MatchPlace composition contract | Open draft; PR #46 head → contract-doc head | Design/MatchPlaceCompositionContract.md only | Valuable P0 implementation order/ownership contract, explicitly not runtime implementation. |
| #53 — all-map readiness | Open draft; separate disconnect-policy base → readiness-gate head | MatchPlaceReadinessGate and tests | Strengthens readiness to require all five maps ready, with test cases for 5/5, 4/5 and 0/5. It is a separate branch and is not the PR #46 bootstrap. |
| #54 — objective interaction | Open draft; main → interaction-adapter head | README, InventoryService, ObjectiveInteractionAdapter | Adds a hardened ProximityPrompt adapter and atomic match-local InventoryService. It is based on main, not the PR #35/40 five-map branch. |

### PR #46 and #50 composition boundary

PR #46's MatchRuntimeService waits for arrival roster completion/profile readiness and calls MatchService initialization/start. This is a useful lifecycle barrier, but PR #46 does not change MatchPlaceBootstrap or MatchService in its changed-file list. PR #50 documents the intended dependency/start order: construct all downstream service owners, MatchService and MatchRuntimeService, subscribe consumers, start MatchRuntimeService last, and only then admit arrivals. That contract is not implemented by adding the document alone.

### PR #53 readiness gate

PR #53 checks that all five MapCatalog entries are runtime-ready and fails with `NoRuntimeReadyMaps` when none are ready. This is a sensible all-five release gate for the requested V1 set. Its test file uses a fake readiness provider and validates 5/5, 4/5 and 0/5 outcomes. The test is authored source; no Studio execution evidence was observed. Because PR #53 uses a separate base, do not assume this stricter gate exists in PR #46 or PR #40 without an explicit merge/rebase.

### PR #54 objective adapter and InventoryService

PR #54 adds useful defenses to an alternate `main`-based implementation:
- objective markers must be anchored and queryable;
- the server callback checks `prompt.Enabled`;
- markers must remain descendants of the active map model and prompts descendants of the marker;
- phase, alive character, range and line of sight are checked;
- per-marker cooldown and per-player token-bucket rate limiting are enforced;
- marker IDs are unique and progress comes from server-authored attributes;
- `InventoryService.ApplyInventoryTransaction` supports multi-item input/output transactions, revision preconditions, operation fingerprints and idempotent per-player results.

However, the adapter explicitly rejects any marker with `AfterlifeRequiredItemId` using `RequiredItemAdapterNotIntegrated`. It does not inject/call InventoryService, and ObjectiveService.UpdateProgress is still a separate operation. InventoryService exists in the PR #54 source but README states it is not constructed by MatchPlaceBootstrap; no ResourceService, CraftingService or ShelterService exists in that branch. Therefore PR #54 is safer partial code, not the atomic objective-item transaction or five-map runtime.

This PR #54 security work should inform the eventual five-map adapter contract, but do not apply its `Afterlife*` marker attributes or module source to the PR #35/40 line by assumption. Reconcile marker schema, adapter ownership, MatchService injection, InventoryService operation IDs/revisions and objective progress as one integrated transaction.

### Source selection rule

The next integration branch must explicitly combine:
1. PR #35/40 mode-aware MapLoader/compiler candidate and Threat catalog/service;
2. PR #46 lifecycle/result/policy modules where approved;
3. PR #50 composition contract as the startup ownership plan;
4. PR #53 all-five readiness gate, if selected;
5. PR #54 marker validation and InventoryService transaction capabilities, after schema/ownership reconciliation.

No single inspected PR currently contains this complete combined stack.


## 14. PR #54 interaction controls and item-cost boundary

The PR #54 source snapshot demonstrates a better fail-closed ProximityPrompt adapter pattern than the older ObjectiveInteractionAdapter:
- checks server-side `prompt.Enabled`;
- verifies the target marker remains in the active map model and the prompt remains below that marker;
- requires Anchored=true and CanQuery=true;
- checks allowed match phase, living character, server-observed distance and raycast LOS;
- enforces per-marker cooldown and per-player token-bucket rate limiting;
- uses unique marker/action identity and server-authored progress amount.

Its marker schema is PR-specific (`AfterlifeObjectiveId`, `AfterlifeMarkerId`, `AfterlifeActionId`, `AfterlifeProgress`, `AfterlifeAllowedPhases`, `AfterlifeInteractionRadius`, `AfterlifeCooldownSeconds`). It is not automatically compatible with PR #35 compiler/template fields. Migrate schema deliberately and generate/validate it from the canonical manifest.

PR #54's adapter explicitly rejects required-item markers with `RequiredItemAdapterNotIntegrated`. The adjacent InventoryService exposes atomic input/output transactions with revision preconditions and idempotent per-player OperationId fingerprints, but the adapter does not depend on it and still calls ObjectiveService.UpdateProgress separately. Preserve the fail-closed rejection until one transaction coordinator atomically couples inventory consumption and objective progress; do not replace it with a standalone HasItem test or a sequence of separate mutation calls.


### 14.1 Inventory atomicity is local to InventoryService, not cross-domain

PR #54's `ApplyInventoryTransaction` commits the inventory item table/revision/ledger atomically inside InventoryService. ObjectiveService owns its own separate objective progress, contributor set and idempotency ledger. The adapter currently calls only ObjectiveService.UpdateProgress; it does not coordinate the two services.

Calling `ApplyInventoryTransaction` first and then `ObjectiveService.UpdateProgress` would still be two separate commits. A failure or rejection between them can consume items without objective progress; reversing the order can award progress without successful item consumption.

The required objective contract needs a transaction coordinator with an explicit two-domain commit protocol:
- validate current objective identity/state/phase/role/progress and required dependency;
- reserve or validate exact inventory revision/items under a stable OperationId;
- commit item consumption and objective progress under the same operation identity and deterministic completion result;
- define recovery/compensation if either owner rejects or the process interrupts;
- make duplicate and conflicting payloads idempotent across both ledgers.

A true atomic single-process operation can be achieved only if both state changes are owned by one serialized coordinator with no yield between validation and commit and both mutations expose prepare/commit semantics, or by an explicitly designed durable saga/outbox with reconciliation. Do not describe two sequential service calls as atomic merely because the inventory sub-call is atomic.

PR #54 changes no automated test file in its changed-file list. Its new adapter and InventoryService source are not accompanied by a new integration test proving the cross-domain objective/item transaction. No Studio run evidence was retrieved.


## 15. Earlier transaction/lifecycle branch and later admission fixes

The PR landscape contains another partial implementation line, separate from PR #35/#40:

### PR #24–#27 stacked transaction/results/shutdown line

| PR | Head branch / SHA | Source contribution | Boundary |
|---|---|---|---|
| #24 — five-map loader contract | `codex/rs-matchplace-five-map-loader-contract` / `48f7180a33a57348f7a525a8f268a910d59a6008` | MapCatalog/MapLoader mode-aware five-map schema and tests | Useful controller/loader foundation; still design-only and all maps fail closed |
| #25 — gameplay transaction port | `codex/rs-matchplace-gameplay-transaction-port` / `fb686ececf30b1514bf2a4aef5e22c64c6050a46` | InventoryService, ResourceService, CraftingService, ShelterService and TrustedInteractionAdapter | A port-status doc records these as foundations requiring MatchPlace composition. TrustedInteractionAdapter requires manifest interaction records, not yet supplied by the five-map compiler; Objective interactions still progress through ObjectiveService without item cost. |
| #26 — results/return port | `codex/rs-matchplace-results-return-port` / `504b9989f2fdfae0d75d906f788f72eafaa2e1d4` | MatchBackend/repositories, MatchResultsService, ReturnTransferBackend, ReturnToHubCoordinator, RequeueCoordinator and MatchService changes | Port-status doc calls out remaining composition/wiring. MatchService still uses the existing ObjectiveInteractionAdapter; MatchPlaceBootstrap is not among the changed files. |
| #27 — shutdown coordinator | `codex/rs-matchplace-shutdown-coordinator` / `8a223947db230cb75054d20fba9566d4f82dd5e6` | Single-owner bounded ShutdownCoordinator and tests | Adds lifecycle owner code but does not change MatchPlaceBootstrap; presence does not prove it is constructed or called. |

These PRs are open/draft/unmerged and are a distinct stack from PR #35/#40. Do not assume the services exist in the PR #35/40 branch or that the PR #24–27 stack contains the newer compiler/ThreatService code.

### PR #33 — identity parity is narrower than manifest parity

PR #33 (`codex/rs-map-manifest-identity-parity`) adds MapManifestCatalog identity fields and a test asserting:
- five exact MapIds exist;
- MapId, Pillar, SurvivalPillar, ThreatArchetypeId and ControllerMode match MapCatalog;
- every map remains DesignOnly/RuntimeReady=false.

This is useful identity parity, but it does not validate objective graphs, point/interaction tuples, extraction regions, item requirements, abilities, effects or numeric/catalog version bundles. It still describes MapManifestCatalog as a hand-maintained “code projection” of YAML; the test does not read the YAML. Do not call it full manifest parity.

### PR #36 and #37 — Survivor and Combat domain owners

PR #36 (`codex/rs-survivor-state-service`) adds SurvivorStateService and modifies RoleService with tests. PR #37 (`codex/rs-combat-service`) adds server-authoritative CombatService with effect/damage/revive lifecycle tests. PR #37's head is the base of PR #40, so CombatService is present in the PR #40 line.

These are useful domain-owner candidates. They do not by themselves create the ThreatService AbilityRuntime adapter or MatchPlace composition. CombatService.ApplyEffect is not the six-method AbilityRuntime required by PR #40 ThreatService; an adapter must resolve catalog definitions, validate targets/costs, call the actual effect owner, and manage telegraph/recovery/cleanup. Do not infer that an AbilityRuntime exists because CombatService exists.

### PR #51 — match admission departure race fix

PR #51 (`codex/rs-match-runtime-admission-race`) extends PR #50's composition-contract branch and changes MatchRuntimeService plus MatchStartRetryScheduler/tests. The code queues PlayerRemoving events that occur while InitializeMatch is yielding, reconciles those departures through MatchService.HandlePlayerRemoving before StartMatch, aborts if a player leaves before initialization, and schedules bounded retryable start failures.

This addresses an important roster race. However, it is a service-level change, not a composed server: PR #51 does not change MatchPlaceBootstrap. Its test files are authored code; no Studio execution evidence was observed.

### PR #52 — Threat disconnect retry ordering

PR #52 (`codex/rs-disconnect-policy-commit-order`) changes MatchService so it does not commit the Threat's DisconnectedUserIds idempotency marker until the disconnect policy returns a valid outcome. This allows a later PlayerRemoving delivery/retry to resolve a transient policy failure instead of being treated as already handled.

The fix is a valuable state-ordering correction. The changed-file list contains MatchService only; no new test script was added in PR #52. Test the policy throwing, returning invalid/nil, transient retry succeeding, duplicate PlayerRemoving, and resolution/cleanup paths before considering it verified. PR #52 is still on the PR #51 branch line and not a general update to all MatchService copies.

### PR #55 — matchmaking policy is separate

PR #55 (`feature/od069-population-first-matchmaking`) is based on main and adds OD-069 MatchmakingPolicy plus tests and documentation. It is a population-first matchmaking policy change, not a five-map compiler or MatchPlace gameplay integration. Do not assume it is in the PR #24–27 or PR #35–40 branches.

## 16. Current source-line comparison and integration decision

The repository now has at least these distinct partial implementation families:
1. **PR #21:** YAML/Studio manifest authoring, point-table defects and proposed Disaster Command Deck.
2. **PR #24–#27:** mode-aware MapLoader, gameplay transaction service modules, results/returns, MatchService changes and ShutdownCoordinator.
3. **PR #33–#35:** identity parity and Luau projection compiler plus full version-bundle MapLoader.
4. **PR #36–#37 / #40:** SurvivorStateService, CombatService, ThreatAbilityCatalog and ThreatService.
5. **PR #46–#53:** MatchRuntimeService/result/policy additions, composition contract, admission-race fix, disconnect retry fix and all-five readiness gate, but split across a chain with differing bases.
6. **PR #54:** main-based prompt hardening and InventoryService, with RequiredItemAdapterNotIntegrated fail-closed behavior.
7. **PR #55:** main-based OD-069 matchmaking policy, separate from the map/runtime stack.

No single reviewed PR/branch contains all these domains with one canonical YAML-to-Luau compiler, point/interaction/extraction crosswalk, atomic objective+inventory transaction, mode-aware map loading, complete five-map effect assets, concrete AbilityRuntime, client Threat event/UI path, Cinderline WildfireRegionSet, full MatchPlace service composition, bounded shutdown and all-five readiness gate.

**Codex must choose an explicit integration base and perform a full dependency graph/PR overlap review before porting.** File availability across the GitHub repository or PR ancestry is not proof that the services are in the same composition root.
