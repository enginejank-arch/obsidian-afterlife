# Ruined Season — Five-Map Branch Stack Reconciliation and MatchPlace Runtime Composition Audit

**Review date:** 27 December 2026  
**Scope:** Current Afterlife PR ancestry, five-map manifest/compiler lineages, MatchPlace runtime composition, Threat integration, readiness gates and available CI evidence.  
**Status:** Branch topology and runtime composition gaps confirmed by GitHub source inspection. No game-source branches or PRs were modified by this audit.

## Executive decision

Use the existing PR #40 head (codex/rs-threat-service) as the **candidate runtime integration base**, because its ancestry already contains the PR #24 MatchPlace loader/controller contract and the PR #25–#37 party, results, compiler, Survivor-state and Combat service chain. Do not merge PR #21 wholesale into this branch: the map-authoring and runtime branches have diverged substantially. Port the map content/authoring deliverables as a reviewed, content-focused integration onto the PR #40 lineage after the manifest contract is repaired.

Do not merge PR #34 separately into the PR #40 lineage. PR #34's MapManifestCompiler and MapManifestCatalog blobs are byte-identical to the compiler and catalog already present in the PR #35/#40 runtime lineage. PR #35 is the branch that integrates that compiler into MapLoader and the MatchPlace readiness gate. PR #34 remains useful as the map-authoring/compiler contract lineage, but merging its code again would duplicate changes and create unnecessary branch reconciliation work.

This is not a release recommendation. The PR #40 stack still has unresolved startup composition, missing required modules, a missing AbilityRuntime implementation, a split interaction architecture, and no completed Studio runtime verification.

## 1. Verified PR ancestry

### 1.1 Map-authoring lineage

| PR | Parent/base | Head branch | Head SHA | State |
|---|---|---|---|---|
| #16 | codex/rs-od065-queue-shop-integration-v3 | implementation/five-map-greybox-authoring | 01930339c25ceb065c74e8f9c4bc3eceb51b83c3 | Open, draft |
| #21 | PR #16 head | codex/rs-three-map-manifest-authoring | 92efc7b42a6d92a02b9b9416400ab1e131758505 | Open, draft |
| #33 | PR #21 head | codex/rs-map-manifest-identity-parity | 5e11b06599b690d5a9113f6acf5846fbb7500a69 | Open, draft |
| #34 | PR #33 head | codex/rs-map-manifest-compiler | 95582912191cf7ca8bd25ced071fdff4eece3921 | Open, draft |

PR #21 adds the five YAML map manifests, SharedCatalog, greybox generator, visual dressing pass, Studio validator, identity contract test and map design documents. PR #33 follows PR #21 to align the identity projection. PR #34 adds the MapManifestCompiler and its tests on top of that authoring lineage.

### 1.2 MatchPlace/runtime lineage

| PR | Parent/base | Head branch | Head SHA | State |
|---|---|---|---|---|
| #24 | codex/rs-matchplace-runtime-composition | codex/rs-matchplace-five-map-loader-contract | 48f7180a33a57348f7a525a8f268a910d59a6008 | Open, draft |
| #25 | PR #24 head | codex/rs-matchplace-gameplay-transaction-port | fb686ececf30b1514bf2a4aef5e22c64c6050a46 | Open, draft |
| #26 | PR #25 head | codex/rs-matchplace-results-return-port | 504b9989f2fdfae0d75d906f788f72eafaa2e1d4 | Open, draft |
| #27 | PR #26 head | codex/rs-matchplace-shutdown-coordinator | 8a223947db230cb75054d20fba9566d4f82dd5e6 | Open, draft |
| #28 | PR #27 head | codex/rs-centralized-shutdown-wiring | 26b47ed71fc8e5fc718c9a75b31292468aa00d2d | Open, draft |
| #29 | PR #28 head | codex/rs-profile-shutdown-failure-propagation | c9cc5a23631dacf6e961026bf64d2715260e19b4 | Open, draft |
| #30 | PR #29 head | codex/rs-result-builder-validator | 3bddafcd8563a1a035c170ed0497cd07a6568b48 | Open, draft |
| #31 | PR #30 head | codex/rs-return-destination-policy | 874b35b86c0ddb2922689d86fcd0ad2b9dcf469b | Open, draft |
| #32 | PR #31 head | codex/rs-party-continuity-snapshot | 510bda2d865aefd7ba7022af30d57ab0e0520a05 | Open, draft |
| #35 | PR #32 head | codex/rs-matchplace-manifest-compiler-integration | 90940915911d9ef73f5a4f4962f2d5cecd6c2d26 | Open, draft |
| #36 | PR #35 head | codex/rs-survivor-state-service | a93fea9eb24a2997329bb31028bc765a9e127cdc | Open, draft |
| #37 | PR #36 head | codex/rs-combat-service | 7384d7f874d03d2813400ead599f5f7b53fca90b | Open, draft |
| #40 | PR #37 head | codex/rs-threat-service | 0574d9019cc7b221884a9c832127b9ee1dfd9abf | Open, draft |

The comparison results establish that PR #35 descends from PR #24's head: codex/rs-matchplace-five-map-loader-contract is an ancestor of codex/rs-matchplace-manifest-compiler-integration. PR #40 descends from PR #35 through #36 and #37. This is one connected runtime stack, not a second unrelated loader branch.

### 1.3 Compiler-lineage relationship

PR #34 and PR #35/#40 contain the exact same file blobs:
- MapManifestCompiler.lua: a800942d928b5d2eefe6496093cd48a417788b8b
- MapManifestCatalog.lua: 1aeadc51c8e4835172742bb4f892d1775c455471

PR #34's purpose is compiler authoring on the map branch. PR #35 carries the compiler on the runtime stack and modifies MapLoader to invoke production compilation before template loading. The module code is identical; the integration context is not.

The compiler remains a hand-maintained Luau projection. MapManifestCompiler requires MapManifestCatalog.Get(mapId). It does not parse the five YAML files. Its projection still omits Interactions, ObjectivePoints and ExtractionRegionId. The fact that the file is named a manifest compiler does not prove it compiles the authored YAML source.

## 2. Commit ancestry and safe integration interpretation

GitHub compare results captured during this review:

| Base → Head | Status | Ahead | Behind | Interpretation |
|---|---:|---:|---:|---|
| implementation/five-map-greybox-authoring → codex/rs-three-map-manifest-authoring | ahead | 48 | 0 | PR #21 is a direct child of PR #16 |
| codex/rs-three-map-manifest-authoring → codex/rs-map-manifest-compiler | ahead | 11 | 0 | PR #34 extends the map-authoring branch through PR #33 |
| codex/rs-matchplace-five-map-loader-contract → codex/rs-matchplace-manifest-compiler-integration | ahead | 102 | 0 | PR #35 includes PR #24's loader contract plus its later runtime-stack changes |
| codex/rs-combat-service → codex/rs-threat-service | ahead | 27 | 0 | PR #40 is a direct child of PR #37 |
| codex/rs-three-map-manifest-authoring → codex/rs-threat-service | diverged | 176 | 76 | Map-authoring and runtime heads have different histories |
| codex/rs-three-map-manifest-authoring → codex/rs-matchplace-five-map-loader-contract | diverged | 28 | 76 | PR #21 and PR #24 branches require selective integration |
| codex/rs-map-manifest-compiler → codex/rs-matchplace-manifest-compiler-integration | diverged | 130 | 87 | PR #34 and PR #35 surrounding branches are not merge-compatible by ancestry |

The map-authoring branch and PR #40 branch share merge base 6f631d3f7e237c0cd708a228ef3ba51d862580fc; they are not one linear branch. Do not take the full PR #21 branch and merge it into PR #40 as if it were a small map-content patch. That operation would import a large divergent history and overlapping source edits.

A useful exact-content exception: MapCatalog.lua is byte-identical on the PR #21 and PR #40 heads (blob SHA 30b1ad8097acb4029c9a1c3d23f8025b1c340304). Do not overwrite the PR #40 copy with the PR #21 version. MapManifestCatalog.lua is not identical: the PR #21 head has SHA 501a7f829dda09c6f71484fcca6854a2a209de5b, while the PR #35/#40 lineage uses the PR #33 identity-parity projection SHA 1aeadc51c8e4835172742bb4f892d1775c455471. Preserve the runtime-lineage file during selective map-content integration, then extend its schema from canonical source rather than replacing it with the older projection.

## 3. Recommended integration strategy

Use a temporary integration branch created from the current PR #40 head once the owner authorizes source changes. The branch should preserve the #24 → #32 → #35 → #36 → #37 → #40 runtime stack as its base.

Port only the map-authoring deliverables from PR #21 after fixing and validating their data:
- Five YAML map manifests and SharedCatalog.
- Map experience dossiers and Disaster Controller proposal.
- Greybox generator, visual pass, Studio README and validator.
- MapTemplateAuthoringContract content after reconciling its current runtime/compiler terms.
- The five map specifications already maintained in the vault remain design authority.

Do not blindly port:
- MapCatalog.lua: exact blob already matches PR #40.
- MapManifestCatalog.lua: current PR #35/#40 projection is the newer identity-parity version, although it still needs to become generated from canonical YAML.
- MapManifestCompiler.lua: exact blob already exists in PR #35/#40.
- MapLoader.lua: preserve PR #35's compiler gate, 11-spawn contract and mode-aware controller validation.
- test.project.json: the project files serve different target mappings and have accumulated distinct test registrations; reconcile mappings and test lists deliberately.
- FiveMapIdentityContractTest.server.lua: verify the current branch's file and mapping before copying; PR #24 already changed/registered this test.

PR #34 should not be merged separately into PR #40. Its compiler code is already present in PR #35. Bring across only any non-duplicated design documentation or tests that are missing after file-level comparison.

Before creating the integration branch, complete the canonical YAML → normalized model → generated Luau/Studio pipeline specified in [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]]. The current YAML point and extraction defects remain P0 blockers.

## 4. New P0 — MatchPlace bootstrap does not compose the gameplay runtime

The current PR #40 MatchPlaceBootstrap source was fetched at SHA 2bd1900fbaa771309c9845f87a38e5b60bd0e843.

It:
1. Validates MultiplayerConfig, PlaceId and reserved-server context.
2. Calls MatchPlaceReadinessGate.Validate and halts on failure.
3. Constructs ShutdownCoordinator, MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService.
4. Starts profile sessions, monetization and MatchArrivalService.

It does not construct or start MatchService or MatchRuntimeService. It also does not instantiate MapLoader, ObjectiveService, RoleService, ThreatService, ObjectiveInteractionAdapter, TrustedInteractionAdapter or EscapeCoordinator. MatchRuntimeService exists at SHA f5f758f3478aa0b71145fe420d28b94d79080246, but it is not wired by this bootstrap.

MatchRuntimeService is the consumer that subscribes to MatchArrivalService.RosterCompleted, ProfileSessionService.ProfileLoaded and Players.PlayerRemoving. When the roster and profiles are ready, it calls MatchService.InitializeMatch and StartMatch. Starting MatchArrivalService without first constructing/starting MatchRuntimeService leaves the producer events without the gameplay consumer.

**Required composition order:** construct the gameplay dependency graph, MatchService, then MatchRuntimeService; subscribe MatchRuntimeService before MatchArrivalService can emit RosterCompleted/ProfileLoaded. Only start the arrival producer after all consumers are registered and startup rollback/shutdown ownership is established. Preserve the explicit event-order analysis in the lifecycle architecture; do not solve the issue by moving the producer earlier.

## 5. Readiness gate is structural, not full runtime proof

The current PR #40 MatchPlaceReadinessGate has SHA 2a6cb6277c5216aaa6dbb50940e347ecd7c50065. Its REQUIRED_MODULES array contains 43 names. The exact PR #40 service directory contains 61 ModuleScripts. Only 35 of the 43 required modules are present. Eight are missing:

- RewardPolicy
- ResultRetryScheduler
- RewardRetryScheduler
- ReturnRetryScheduler
- DisconnectPolicy
- SurvivorVictoryPolicy
- MatchResultsStoreProvider
- ReturnFailurePolicy

The gate checks required module presence and MapCatalog runtime readiness; it does not construct every dependency, assert all constructor contracts, prove that the full service graph is wired, or exercise any runtime transitions. The five MapCatalog entries remain RuntimeReady=false, so the current gate is intentionally fail-closed even before module completeness.

The gate requires both MonsterControllerService / DisasterControllerService and ThreatService. MatchService in this branch directly uses the legacy Monster/Disaster controllers and their effect catalogs; the inspected MatchService does not call ThreatService. This is an unresolved double architecture. Choose one canonical execution owner or document and implement an explicit adapter/migration boundary. Requiring both module families by presence does not connect them.

The gate does not list AbilityRuntime, yet ThreatService.new requires an AbilityRuntime dependency implementing ValidateAndReserve, StartTelegraph, CommitEffect, ReleaseReservation, GetEffectStatus and CancelTelegraph. No AbilityRuntime.lua exists in the PR #40 Services directory, and the MatchPlace bootstrap does not construct/inject an AbilityRuntime object or start ThreatService. The ThreatService and ThreatAbilityCatalog are currently disconnected modules, not a functioning Threat ability path.

## 6. Duplicate interaction adapter paths

The PR #40 Services directory contains both ObjectiveInteractionAdapter and TrustedInteractionAdapter, and the readiness gate requires both.

### Active MatchService path

MatchService stores and initializes ObjectiveInteractionAdapter and EscapeCoordinator. ObjectiveInteractionAdapter requires BasePart ObjectivePoints with:
- ObjectiveId;
- finite positive ProgressAmount;
- non-negative InteractionCooldownSeconds;
- ProximityPrompt.

At trigger time it checks match phase, Survivor role, live character, server-side distance, server raycast line of sight and per-player/objective cooldown before calling ObjectiveService.UpdateProgress. It does not use InteractionId or RegionId, reconcile a point against an InteractionDefinition, or validate MapVersion/ObjectiveGraphVersion parity. It uses prompt callbacks and a generated GUID as its interaction operation ID.

### Alternate TrustedInteractionAdapter path

TrustedInteractionAdapter (SHA 08444f42bd05ca750ffb53249d58f1a799173cf5) is a distinct intent-envelope service. It registers stable target IDs and IntentType from manifest.Interactions, binds server-owned Instances inside the active map model, uses RequestId/fingerprints/idempotency, checks server world range and line of sight, delegates per-player policy/rate checks, validates roster/MapVersion/phase/role and dispatches objective/resource/craft/shelter operations.

However:
- MatchService does not reference TrustedInteractionAdapter in its inspected constructor or startup path.
- The current MapManifestCatalog and MapManifestCompiler do not emit an Interactions collection.
- The YAML Interactions schema (interactionId/actionType/objectiveId/allowedRoles/allowedPhases/range/cooldown/requiredItems) is not the same shape as TrustedInteractionAdapter's compiled dictionary (TargetStableId/IntentType/Instance/ProgressAmount/MaxDistance/etc).
- TrustedInteractionAdapter does not replace EscapeCoordinator's individual escape path.

This should be resolved as an explicit owner decision. Avoid maintaining two production-authority paths that consume different definitions. If TrustedInteractionAdapter becomes canonical, specify the deterministic transformation from authored YAML to its runtime schema, resource/item transaction semantics, server target bindings, and extraction exception. If ObjectiveInteractionAdapter remains canonical, extend the compiled point contract to prove the richer ObjectivePoint ↔ InteractionId ↔ ObjectiveId ↔ RegionId mapping, and ensure all progress/resource requirements are authoritatively enforced.

## 7. Threat execution architecture is still unconnected

PR #40 adds the 21-ID ThreatAbilityCatalog and ThreatService, but the active MatchService path still initializes MonsterControllerService or DisasterControllerService using legacy MonsterEffectCatalog / DisasterEffectCatalog definitions. MatchService does not invoke ThreatService. The readiness gate requires the new Threat modules and the legacy controller modules simultaneously.

ThreatService requires an injected AbilityRuntime with six methods. No implementation module, bootstrap construction or service injection was found in the current PR #40 service tree. ThreatAbilityCatalog entries remain DesignOnly, NumericTuningApproved=false, EffectDefinitionId placeholders and TBD audio/profile references. A module-presence gate for ThreatService does not prove ability activation, effect application, recovery or cleanup.

The next implementation needs an explicit migration boundary:
1. Decide whether ThreatService replaces the legacy controller activation path or coordinates through a documented adapter.
2. Implement AbilityRuntime against approved effect owners and strict server-side target validation.
3. Map all 21 catalog AbilityIds to real effect/intel routes and assets; do not infer missing owners.
4. Compose ThreatService and AbilityRuntime into the per-match service lifecycle.
5. Add sanitized, revisioned client event delivery for telegraph, commit/applied, recovery, cancellation and state snapshots. Do not broadcast raw GetThreatSnapshot data containing private player/request state.
6. Add ability runtime integration tests on the selected composed branch.

## 8. Validation and CI evidence

GitHub commit check-runs endpoint returned total_count=0 for the inspected PR #21, #35 and #40 head SHAs. The commit-status endpoint for PR #40 returned state pending with total_count=0 and an empty status list. Treat this as no check-run evidence exposed for those exact commits, not proof that no local tests have ever been run.

The PR descriptions state static/source validation and that tests were authored/registered, not executed in Roblox Studio. Keep these evidence classes separate:
- GitHub commit/check status;
- static source and schema validation;
- Luau/TestService tests run in Studio Play/Run or Team Test;
- Studio multi-client simulations;
- physical traversal, accessibility, performance and device validation.

A green readiness-module presence result would still not prove service composition or map readiness. The current MapCatalog RuntimeReady=false gate is correctly blocking match startup.

## 9. Closed alternative policy drafts

PR #38 (codex/rs-outcome-policy-foundation) and PR #39 (codex/rs-outcome-policy-on-combat) are closed and unmerged. They are not ancestors of the current PR #40 head. Their subjects indicate alternative disconnect/outcome-policy work, but do not assume their implementations are present in the active stack. The current PR #40 readiness gate still lacks DisconnectPolicy and SurvivorVictoryPolicy; any policy proposal from the closed drafts must be reviewed against current MatchService, SurvivorStateService and result semantics before porting.

## 10. Codex implementation order

1. Freeze PR #40 as the candidate integration base; no wholesale merge of the divergent PR #21 or PR #34 histories.
2. Repair the map YAML point/extraction defects and finalize the schema, including ExtractionRegionId, InteractionId and all point/interaction fields.
3. Generate the normalized Luau manifest and Studio authoring inputs from canonical YAML; preserve provenance/hash and fail CI on drift.
4. Keep the PR #35 MapLoader/compiler integration, but extend compiler input/output and template parity checks to cover points, interactions, extraction region and all version IDs.
5. Make the interaction owner decision: one canonical adapter path and one compiled runtime contract.
6. Resolve the 8 missing readiness dependencies and the ThreatService/legacy controller split. Add AbilityRuntime and explicitly compose it.
7. Construct all MatchPlace gameplay dependencies and MatchService. Construct/start MatchRuntimeService and its event subscriptions before MatchArrivalService starts.
8. Add lifecycle teardown, failure rollback and idempotency tests for the full dependency graph.
9. Add CI check-runs and record Studio TestService Play/Run and multiplayer evidence; test the physical 1v1 routes only after static contracts pass.
10. Keep all five maps DesignOnly / RuntimeReady=false until the entire map, effect, service and Studio readiness contract is satisfied.

## 11. Current conclusion

The PR graph now has a defensible candidate integration base: PR #40 contains the PR #24 controller/loader contract and the runtime service lineage through PR #35–#37. The map-authoring lineage PR #21→#33→#34 should be selectively integrated, not wholesale merged. PR #34's compiler code is already duplicated exactly in PR #35/#40.

The largest readiness risks are no longer merely map ID drift. The active bootstrap does not compose MatchService/MatchRuntimeService; eight required modules are missing; ThreatService lacks AbilityRuntime and is not called by MatchService; legacy controller services and the new Threat service are both required with no single owner; and two interaction adapters expose incompatible schemas while only one is wired into MatchService.

No map is RuntimeReady, no Studio runtime test is confirmed, and no production code was changed by this research pass.

Related documents:
- [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]]
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
