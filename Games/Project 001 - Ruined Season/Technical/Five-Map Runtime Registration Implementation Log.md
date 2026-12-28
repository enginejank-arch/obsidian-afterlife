# Five-Map Runtime Registration — Implementation Log

**Date:** 2026-12-27  
**Project:** Ruined Season  
**Status:** Partial source implementation committed to a feature branch; not runtime-verified.

## Owner-approved V1 scope

The five dedicated pairings remain unchanged:

| Map ID | Map | Threat |
|---|---|---|
| `HollowForest` | Hollow Forest | Warden |
| `ForgottenValley` | Forgotten Valley | Tempest |
| `RookeryFairgrounds` | Rookery Fairgrounds | Bellman |
| `AshglassFoundry` | Ashglass Foundry | Breaker |
| `CinderlineRidge` | Cinderline Ridge | Wildfire |

The three Monster pairings and two Disaster pairings remain mechanically distinct. Expansion threats are excluded.

## Source changes

Repository: `enginejank-arch/Afterlife`  
Branch: `implementation/five-map-runtime-registration`

The following source registries were expanded from two map IDs to all five:

- `src/server/Services/MapLoader.lua` — accepts all five map IDs.
- `src/server/Services/MatchService.lua` — accepts all five map IDs during match-record validation.
- `src/server/Services/ObjectiveService.lua` — permits objective initialization for all five map IDs.
- `src/server/Services/RoleService.lua` — maps each map to its dedicated threat identity: Warden, Tempest, Bellman, Breaker, Wildfire.

Commits on the feature branch:
- MapLoader: `1b3068f974915218259c31840f61b13072e437f5`
- MatchService: `453bb89bbc3091f7e3bde34179b0cf251bf32de6`
- ObjectiveService: `529cf376043f6c44d78032ffc6579619041cec3b`
- RoleService: `3165a87a10680004b1ebe388643ed9250c8f8bff`

## What this does not establish

This is registry and routing groundwork only. It does not make the maps playable and does not establish that their templates exist.

Still required:
1. MatchPlace composition of MatchService, MatchRuntimeService, MapLoader, ObjectiveService, RoleService, RewardService and their approved policy/dependency adapters.
2. Five authored server-owned map templates with the complete hierarchy expected by MapLoader.
3. Trusted objective/world interaction adapters and map-specific objective definitions.
4. Threat ability orchestration and server-authoritative character effects.
5. Disaster simulation for weather, water, fire, smoke, power and route state, with bounded warnings, counterplay and cleanup.
6. Survivor condition/participant state and individual extraction/outcome integration.
7. Verification in the target Roblox runtime and full match lifecycle checks.

## Critical constraints

- Do not fabricate missing policy decisions, numerical balance values, PlaceIds, map geometry or asset approvals.
- Every map must support exactly one Survivor against one human-controlled threat controller as the minimum playable configuration.
- Monster and Disaster remain separate gameplay pillars.
- Static source edits are not tests. No Studio execution, playtest, publish or deployment occurred during this wave.
- Preserve the source branch until dependency and runtime verification are complete; do not merge on the basis of registration changes alone.


## Implementation wave 2 — shared MatchPlace runtime and gameplay adapters

**Branch:** `implementation/five-map-runtime-registration`  
**Status:** Source implementation expanded; static source retrieval checks only. Not Studio-verified or playable yet.

### Shared match/runtime work

- Added `MapCatalog.lua` as the canonical five-pairing registry. MapLoader, MatchService, ObjectiveService and RoleService use it.
- Corrected the standard match roster bounds to minimum 2, preferred 12, maximum 12. This enables the approved 1 Survivor + 1 Controller minimum while retaining the 12-player cap.
- Added server-authoritative roster spawning from the map's ThreatSpawn and SurvivorSpawns. Spawn placement waits for a complete character rig and fails safely if there are too few Survivor spawn markers.
- MatchPlace now constructs MapLoader, MapHazardService, WildfireSpreadService, RoleService, ObjectiveService, RewardService, MatchService, MonsterControllerService, DisasterControllerService, ObjectiveInteractionAdapter and EscapeCoordinator before opening arrival/admission.
- MatchRuntimeService starts before MatchArrivalService; arrival starts last so roster events cannot race service construction.
- RoleService publishes and clears `AfterlifeRole` and `AfterlifeThreatRole` player attributes.

### Objective and extraction work

- Added `ObjectiveInteractionAdapter.lua`: server-owned ProximityPrompt triggers validate player role, match phase, living character, distance and line of sight before generating a server interaction ID and calling ObjectiveService.
- Generic objective progress and completion now reject FinalEscape nodes with `DedicatedEscapePathRequired`.
- ObjectiveService now requires exactly one prerequisite-gated FinalEscape node, exposes ExtractionReady, propagates prerequisite failures to locked dependents, and records individual survivor escapes idempotently.
- Added `EscapeCoordinator.lua`: each survivor's extraction prompt is independently validated; the team only earns SurvivorVictory after every admitted Survivor has an escape record.
- Match snapshots now include extraction readiness and escaped user IDs. Disconnect handling does not count an already-escaped survivor as a new loss.

### Monster effect implementation

- Added `MonsterEffectCatalog.lua` and `MonsterControllerService.lua`.
- Warden adapters include Root Snare movement slow, Pounce movement slow, Shadow Step character concealment, and coarse region activity hints for Scent Trace/Echo Howl.
- Bellman adapters include server-played False Call audio and Resonance Pulse audio/visual nodes.
- Breaker adapters include temporary breach of breakable obstacles and reinforced barriers.
- All effects use server-owned definitions, warning stages, cooldowns, match/role validation, idempotent effect IDs and restoration on expiry/cleanup.
- These adapters do not yet implement health damage, downed/revive, or elimination. Those still require CombatService/SurvivorStateService and owner-approved combat tuning.

### Disaster simulation implementation

- Added `MapHazardService.lua`: version-pinned regions, effect fingerprint validation, duplicate/conflict handling, replicated warning/active state, expiry and reversible cleanup.
- Added `DisasterEffectCatalog.lua` and `DisasterControllerService.lua`.
- Tempest effects include pressure-front wind visuals, rising/draining flood surface (map-authored rise parameters), power-light blackout and structural warning cues.
- Wildfire effects include wind visuals, ignition, smoke and ember cues.
- Added `WildfireSpreadService.lua`: deterministic spread over authored ConnectedRegions, gated by fuel, spread delay and FirebreakActive state. Burned regions cannot be reignited during that match.
- Disaster and Monster clients still need their controller UI/input presentation to use the new RemoteEvents. No client-side implementation or asset binding has been added.

### Required map-template contract

MapLoader now requires every template in `ServerStorage/AfterlifeMaps` to provide:

- `MapVersion` attribute.
- `SurvivorSpawns`, `ThreatSpawn`, `ObjectiveDefinitions`, `ObjectivePoints`, `ExtractionPoints`, `ResourceSpawns`, `ShelterZones`, `HazardZones`, and `ThreatAbilityDefinitions`.

Additional authored content/tuning required:

- All regions need stable RegionId values and a RegionVolume.
- Disaster regions need HazardWarnings plus the corresponding WindEffects, FloodSurface, PowerLights, StructuralWarnings, FuelNodes, SmokeEffects and EmberEffects nodes.
- FloodSurface needs FloodRiseStuds and FloodRiseSeconds.
- Cinderline regions need ConnectedRegions, FuelLoad and SpreadDelaySeconds; FirebreakActive is the survivor counterplay state.
- ThreatAbilityDefinitions need AbilityId, EffectDefinitionId (except Warden intel abilities), CooldownSeconds, WarningSeconds, ActiveSeconds, AllowedPhases and AllowedRegionIds. Warden Pounce/Root Snare additionally need TargetWalkSpeed.
- Monster effect regions need RootSnareTraps, HazardWarnings, ResonanceNodes, FalseCallSound, BreakableObstacles and ReinforcedBarriers as appropriate.

### Remaining hard blockers

1. **No five authored map templates are present in the source repository.** MapLoader now fails closed until the complete template contract is met. No production geometry or map art was fabricated.
2. **RewardPolicy and DisconnectPolicy ModuleScripts are still absent.** MatchPlace explicitly requires these approved policies; it will not start admission with invented result/reward semantics.
3. **Place IDs remain zero sentinels** in MultiplayerConfig and must be configured before MatchPlace startup validation passes.
4. Ability and environmental tuning values remain map-authored inputs; none were invented in source defaults.
5. No client UI/input scripts exist for the new monster/disaster RemoteEvents.
6. CombatService, SurvivorStateService, damage/elimination, shelter damage, complete resource interactions and map-specific counterplay/objective assets remain unfinished.
7. No Roblox Studio execution, automated Luau tests, multiplayer playtest, publish or deployment was performed.

### Verification truth

The feature branch files were fetched back after writes and checked for expected integration anchors. This is source-presence verification only; it is not syntax validation, unit testing, runtime validation or acceptance testing. Keep the branch unmerged until the missing policies, five map templates, client input, combat/participant services and Studio multiplayer tests are completed.


## Implementation wave 3 — explicit controller-mode and map-template boundary

**Date:** 2026-12-27  
**Source branch:** `implementation/five-map-runtime-registration`  
**Status:** Source edits committed; static retrieval/contract checks only. Not Studio-verified.

### Implemented

- Added `ControllerMode` to all five MapCatalog definitions:
  - HollowForest / Warden, RookeryFairgrounds / Bellman, AshglassFoundry / Breaker: `EmbodiedMonster`.
  - ForgottenValley / Tempest, CinderlineRidge / Wildfire: `EnvironmentController`.
- Updated MapLoader validation and spawn routing:
  - Monster maps require a `ThreatSpawn` BasePart and reject a `ControllerAnchor`.
  - Disaster maps reject `ThreatSpawn` and require a `ControllerAnchor` BasePart.
  - The controller anchor is removed from the replicated map clone and retained only in server map context.
  - Only embodied monster threats are teleported to `ThreatSpawn`; environment controllers are not treated as physical monster characters.
- Updated DisasterControllerService to reject non-disaster controller modes and require the server-owned `ControllerAnchor` in its map context.
- Updated MonsterControllerService to reject non-monster modes and require a valid server-owned `ThreatSpawn`.
- Added `Design/MapTemplateAuthoringContract.md` to the source repository with the five-map matrix, required hierarchy, marker ownership, stable-ID rules, solo objective constraints, and runtime readiness gates.

### Design evidence checked

The canonical Obsidian map portfolio and individual map specifications confirm the two distinct controller models:
- Monster maps use an embodied hunter and a physical monster start marker.
- Forgotten Valley and Cinderline Ridge use command-only environment controllers with a server-owned `ControllerAnchor`; the controller is not a melee monster avatar.
- The portfolio requires one Survivor to complete all required objective work sequentially, optional objectives to remain non-blocking, and the final objective to represent extraction readiness rather than an individual escape.

### Remaining boundary

- The controller anchor is now validated and retained in server context, but a complete player-facing controller staging/presentation policy and accessible client command UI are not yet implemented.
- No authored map templates, final geometry, resource/shelter content, or approved numeric tuning were added. Existing map specifications still contain TBD values and proposed content.
- This wave does not make any map RuntimeReady. RewardPolicy, DisconnectPolicy, PlaceIds, CombatService/SurvivorStateService, client ability controls, Studio testing and multiplayer verification remain blockers.

### Verification

- Re-fetched the changed MapCatalog, MapLoader, DisasterControllerService, MonsterControllerService and authoring contract from the feature branch.
- Static source assertions confirmed both controller modes, disaster ThreatSpawn exclusion, controller-anchor requirement, conditional monster spawning and matching controller-service validation.
- No Luau compiler/type checker, automated Luau tests, Roblox Studio execution, publish or deployment was run.


## Implementation wave 4 — controller catalog remotes and MatchPlace client controls

**Date:** 2026-12-27  
**Source branch:** `implementation/five-map-runtime-registration`  
**Status:** Server/client source and Rojo mapping committed; static checks only. Not device- or Studio-verified.

### Implemented

- Added a role-authorized catalog query RemoteFunction to each controller service:
  - `AfterlifeMonsterCatalogRequest`
  - `AfterlifeDisasterCatalogRequest`
- Catalog responses are derived from the server-initialized match context and contain only the current map/version, controller mode, ability IDs, allowed region IDs, allowed phases and authored timing values. They do not expose Instances or accept client-authored ability definitions.
- Added `src/match/client/ThreatController.client.lua`, a role-gated control surface that:
  - appears only for the assigned Threat player;
  - selects the correct monster/disaster catalog from the server-authored `AfterlifeControllerMode`;
  - displays server-published abilities and each ability's allowed regions;
  - sends only AbilityId, an allowed-region selection and an opaque request nonce;
  - displays the server's Accepted/Rejected response;
  - uses Activated buttons and selectable controls for mouse/touch/gamepad navigation.
- RoleService now publishes `AfterlifeControllerMode` and includes the mode in role assignment snapshots. MatchService includes it in match snapshots.
- Updated `match.project.json` to map the MatchPlace controller client into StarterPlayerScripts.

### Security boundary

The client does not choose cooldowns, warning duration, active duration, target Instances, effect IDs, damage, progress or outcomes. The existing server controller services remain responsible for role, map, phase, allowed-region, cooldown, idempotency and effect validation.

### Remaining blockers

- Client UI is a functional first control surface, not a final HUD or accessibility/device acceptance pass.
- No Studio execution or touch/gamepad/keyboard device test has been performed.
- No five authored map templates exist yet, so the server catalogs cannot initialize in a real map until map-authored ability definitions and hazard regions are present.
- Controller presentation/staging policy, CombatService/SurvivorStateService, damage/elimination, shelter damage, approved RewardPolicy/DisconnectPolicy and PlaceIds remain outstanding.
- No Luau syntax/type validation, automated Luau test execution, publish or deployment occurred.

### Verification

Static GitHub source assertions passed for:
- valid `match.project.json` JSON and MatchPlace client mapping;
- both catalog RemoteFunctions and role-authorized catalog access;
- role/mode-gated client presentation and Activated control input;
- intent-only client requests;
- server result listener cleanup when the UI is replaced or removed;
- RoleService and MatchService controller-mode propagation.

These checks establish source presence and selected structural invariants only. They do not prove Luau compilation or runtime behavior.


## Implementation wave 5 — per-map authoring crosswalk

**Date:** 2026-12-27  
**Source branch:** `implementation/five-map-runtime-registration`  
**Status:** Design-to-source authoring crosswalk committed; no map geometry or numeric tuning invented.

Expanded `Design/MapTemplateAuthoringContract.md` with map-specific stable authoring candidates transcribed from the canonical Obsidian map specifications:

- All five maps' region IDs and candidate spawn/controller/extraction marker IDs.
- Required objective IDs and dependency branches.
- Optional objective IDs, explicitly kept outside the extraction prerequisite chain.
- The Warden, Tempest, Bellman, Breaker and Wildfire ability ID sets.
- Crosswalk validation rules requiring each region, ability, objective and interaction marker to resolve to exactly one server-owned authored definition.

The crosswalk preserves the approved one-Survivor sequential-completion requirement. It does not fabricate dimensions, coordinates, progress thresholds, cooldowns, warning/active durations, resource yields, health, costs, or asset IDs. Those remain TBD and prevent RuntimeReady until authored and tested.



## Implementation wave 6 — objective marker completeness hardening

The source branch now makes ObjectiveInteractionAdapter fail closed when:
- an ObjectivePoints child is not a BasePart;
- a marker lacks a matching objective definition, ProximityPrompt, positive progress amount or valid interaction cooldown;
- a FinalEscape objective is incorrectly exposed through generic ObjectivePoints;
- any non-FinalEscape objective definition has no bound ObjectivePoint.

Initialization now disconnects any already-created prompt connections when validation fails, avoiding partial adapter registration leaks. Definitions marked `IsFinalEscape=true` are classified as final escape even if their ObjectiveType is a non-final category, keeping them on the dedicated EscapeCoordinator path.

This hardening prevents a map from entering a match with a required objective that has no trusted interaction point. It is source-only and remains untested in Roblox Studio.


## Implementation wave 7 — catalog version bundle and runtime-ready gate

- Added the version-bundle fields expected by the broader map-content contract to every V1 catalog entry: MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion.
- Every entry remains explicitly `RuntimeReady=false` and `ManifestStatus=DesignOnly`; all unresolved version values remain `TBD`.
- Added the shared MapCatalog readiness/version APIs (`IsRuntimeReady`, `IsVersionBundleReady`, `GetVersionBundle`, `GetAll`, `GetIds`) so the match branch can be reconciled with the newer matchmaking/map-readiness work without discarding that contract.
- MatchService now rejects any map that is not catalog-runtime-ready before map loading. All five pairings therefore remain deliberately blocked from live match start.
- MapLoader compares the authored template MapVersion against the canonical catalog MapVersion. Loaded map context and match snapshots carry the version bundle.

This closes a fail-open gap where a map could be admitted merely because its ID was recognized. Identity is not readiness. No map has been marked RuntimeReady, and no version/TBD values were fabricated.


## Integration stack warning — 27 December 2026

PR #14 is still based directly on `main`. The active matchmaking/shop branch for PR #10 is `codex/rs-od065-queue-shop-integration-v3`, and the lobby-client branch for PR #13 is `codex/rs-production-lobby-client-runtime`. GitHub compare reports the five-map MatchPlace branch as diverged from both (99 commits ahead / 194 behind PR #10 head; 99 ahead / 211 behind PR #13 head at the current check).

The PR #10 MapCatalog contains the runtime-readiness/version-bundle contract. The MatchPlace branch has now added compatible readiness/version API names and keeps all five maps unready, but this does not resolve the broader source divergence. Do not merge PR #14 directly over these branches. Reconcile/stack the implementation on the latest shop/matchmaking base and preserve the lobby client work before integration.


## Implementation wave 8 — five-map Studio greybox generator

**Date:** 2026-12-28  
**Branch:** `implementation/five-map-runtime-registration`  
**Status:** Generator and semantic validator committed; Studio execution pending.

Added:
- `studio/BuildFiveMapGreyboxes.lua`: manual Roblox Studio Command Bar generator for all five V1 map prototypes.
- `studio/ValidateFiveMapGreyboxes.lua`: semantic structure/ID/graph validator.
- `studio/README.md`: execution instructions and production boundary.
- `Design/GreyboxReviewChecklist.md`: map-specific route, solo traversal, spawn, hazard, shelter, accessibility and counterplay acceptance gates.

The generator creates a distinct blockout composition for each map and includes:
- All 38 canonical region identities and explicit provisional route-link graphs.
- Region and hazard volumes.
- Map-specific landmark blockouts (forest/research facility, valley civic/utility blocks, fairground attractions, foundry machinery, ridge/ranger/water/quarry landmarks).
- Survivor spawn candidates and the correct embodied ThreatSpawn versus command-only ControllerAnchor.
- Objective definition stubs preserving all five canonical objective graphs, optional nodes and dependency branches.
- Objective interaction markers, dedicated extraction markers, disabled prototype prompts, resource candidates, shelter candidates and threat ability-definition stubs.

All generated models are marked `PrototypeOnly=true`, `RuntimeReady=false`, `MapVersion="TBD"` and `NumericTuningApproved=false`. The output is created only in `Workspace/AfterlifeGreyboxMaps`; it is not mapped by runtime Rojo projects and is not a production ServerStorage template. MapLoader now also rejects non-runtime-ready catalog entries and any PrototypeOnly template.

The validator checks stable IDs, semantic folders, controller markers, objective/ability presence, non-final objective markers, dedicated final escape, dependency references and objective graph acyclicity. It intentionally reports missing numeric tuning, ability effect definitions, approved version bundle and human geometry/traversal review as blockers.

**Execution status:** Source and static assertions were checked from GitHub. The scripts have not been run in Roblox Studio, and no generated Workspace models have been inspected or playtested. This wave creates the repeatable authoring tool, not verified map geometry.


## Implementation wave 9 — matchmaking-stack authoring port

**Date:** 2026-12-28  
**Branch:** `implementation/five-map-greybox-authoring`  
**Draft PR:** [#16 — Add five-map greybox authoring workflow](https://github.com/enginejank-arch/Afterlife/pull/16)

The Studio greybox generator, semantic validator, authoring checklist and map template contract were ported to a new branch created directly from the current PR #10 matchmaking/shop head (`codex/rs-od065-queue-shop-integration-v3`, base SHA `6f631d3f7e237c0cd708a228ef3ba51d862580fc)). This avoids overwriting the newer matchmaking/shop implementations with the older backend snapshots carried by PR #14.

The port also aligns prototype controller-mode labels with the PR #10 MapCatalog (`EmbodiedHunter` / `EnvironmentalSystem`) and adds a second fail-closed MapLoader boundary: catalog entries must be runtime-ready and a template marked `PrototypeOnly` cannot load.

**Stack verification:** GitHub compare reports PR #16's branch as 9 commits ahead and 0 behind its declared PR #10 head base, with six changed files. Static assertions pass for all five prototype map definitions, representative IDs across the 38-region set, explicit map-specific route graphs, objective-region assignments, controller-mode alignment, prototype/readiness flags, Studio-only execution, semantic objective-DAG validation and runtime project exclusion.

**Merge status:** PR #16 remains draft. GitHub's PR metadata currently reports `mergeable=false` even though the compare endpoint reports 0 commits behind; do not assume merge readiness until GitHub recalculates and the PR is reviewed.

PR #14 remains the separate five-map runtime integration branch based on `main`; it is not reconciled with PR #10/PR #13 and must not be merged directly. PR #13's lobby-client work remains a separate integration dependency.

**Execution boundary:** The generator has still not been executed in Roblox Studio. No generated models exist in a verified Studio session, and no geometry, traversal, performance, multiplayer or device test is claimed.


## Implementation wave 10 — graph and topology validation hardening

The Studio authoring validator now checks more than presence:
- Each generated route part records its `FromRegionId` and `ToRegionId`.
- The validator constructs the region adjacency graph and verifies every region is connected to the prototype graph.
- Every objective's exact dependency string is checked against the canonical map-specific dependency table, not merely checked for valid references.
- Objective marker region IDs must resolve to a region in the same map.
- Unknown objective marker references are rejected.
- The objective graph must remain acyclic, and FinalEscape remains separate from generic objective interaction markers.

These checks validate authored metadata and graph connectivity only. They cannot certify that physical geometry is traversable, that routes are fair, or that hazards/counterplay are balanced. Studio execution and human traversal review remain mandatory.



## Implementation wave 11 — opening protection and map-boundary blockout

The greybox generator now adds four provisional boundary walls and two opening review volumes per map:
- `SurvivorOpeningPocket`
- `FirstObjectiveInteraction`

Both review volumes carry `GameplayProtectionImplemented=false` so they cannot be mistaken for active hazard immunity or a runtime safety system. The validator checks that both exist, reference valid map regions, and retain the non-enforcement flag. The greybox review checklist now explicitly requires human verification of these volumes against the approved opening rules.

These are layout aids only. Actual spawn exclusion, protected opening phases, hazard filtering and ability targeting remain server-runtime work and must be implemented from approved design rules.


## Implementation wave 12 — MapLoader readiness regression test

Added `tests/MapLoaderRuntimeReadinessTest.server.lua` and mapped it in `test.project.json`. The test asserts:
- all five V1 MapCatalog entries remain not runtime-ready;
- MapLoader rejects each of those five IDs with `MapNotRuntimeReady` before looking for production templates;
- unknown map IDs fail with `InvalidMap`;
- no map data is returned for rejected requests.

The test source and Rojo test-project JSON were fetched back and inspected; the JSON parses successfully. The test has **not** been executed in Roblox Studio. This is an authored regression test, not a passing runtime test report.


## Implementation wave 13 — complete provisional version metadata

The generated model root now carries all shared map version-bundle keys:
`MapVersion`, `ContentRevision`, `ObjectiveGraphVersion`, `ItemCatalogVersion`, `ResourceNodeSetVersion`, `RecipeCatalogVersion`, `ShelterRegionSetVersion`, `ThreatAbilityCatalogVersion` and `AccessibilityProfileVersion`.

Every value is explicitly `TBD`; the prototype also records its survival pillar and threat archetype identity while remaining `RuntimeReady=false`, `ManifestStatus=DesignOnly` and `NumericTuningApproved=false`. The Studio validator now checks that every version-bundle field remains TBD. This makes the authoring output compatible with the shape of the manifest contract without claiming content/version approval.


## Implementation wave 14 — map-specific landmark blockout pass

Expanded the generator beyond generic region pads with map-specific greybox landmark families:
- Hollow Forest: research facility interior, underground access/lab block, clearing shelter and extraction corridor.
- Forgotten Valley: flood channel, mountain evacuation road, elevated shelter platform/ramp and underground refuge entrance.
- Rookery Fairgrounds: main/perimeter gate arches, carousel/grandstand, maintenance tunnel and first-aid pavilion.
- Ashglass Foundry: receiving/shipping docks, maintenance tunnel, control loft with access ramp and break-room shelter.
- Cinderline Ridge: firebreak clearing, ridge road/guardrails, campground shelter and evacuation staging.

Every region now receives a distinct named floor and landmark base tagged with its RegionId and LandmarkKind. The Studio validator requires those region-to-landmark references alongside the hazard volumes. All generated dimensions and placements remain provisional, and visual inspection/traversal has not occurred.


## Implementation wave 15 — branch stack and PR status reconciliation

Latest GitHub state:
- **PR #16 — greybox authoring:** draft/open, branch `implementation/five-map-greybox-authoring`, based directly on PR #10's current head. Compare is 28 commits ahead / 0 behind; GitHub reports mergeable. Eight files changed. This is the clean authoring-tool stack and preserves PR #10's newer matchmaking/shop source.
- **PR #14 — five-map runtime integration:** draft/open, branch `implementation/five-map-runtime-registration`, based on `main`. GitHub reports mergeable at the latest PR metadata read, but compare shows it diverged from PR #10 (110 ahead / 194 behind) and PR #13 (110 ahead / 211 behind). It must not be merged directly over those active branches; port/reconcile backend changes deliberately.
- PR #16 contains the Studio generator, validator, map authoring contract, review checklist, MapLoader readiness guard and readiness regression test. The generator remains unexecuted in Studio.
- PR #14 contains the server-side controller/effect/objective/match runtime integration. It remains untested in Roblox Studio.

The two PRs are intentionally separate: PR #16 is stacked on the matchmaking/shop line for safe authoring workflow integration; PR #14 remains a standalone runtime integration branch awaiting a deliberate multi-branch reconciliation. Neither is production completion.


## Final source audit — implementation wave 16

**Checked:** 2026-12-28  
**Authoring branch:** `implementation/five-map-greybox-authoring`  
**Draft PR:** [#16](https://github.com/enginejank-arch/Afterlife/pull/16)  
**Head:** `01930339c25ceb065c74e8f9c4bc3eceb51b83c3`

All 15 selected source assertions passed:
- five map definitions;
- all 38 region IDs;
- all 35 objective IDs;
- all 21 threat ability IDs;
- connected route metadata graphs for all maps (7/7/8/8/8 nodes);
- exact objective dependency strings for all five graphs;
- all landmark kinds implemented and each region mapped to its own named floor/landmark/hazard volume;
- opening review volumes and all four boundary walls;
- complete all-TBD version bundle;
- MapLoader readiness/prototype rejection;
- readiness regression test source and test-project mapping;
- valid runtime/test Rojo JSON and Studio tooling excluded from runtime projects.

GitHub compare confirms PR #16 is 28 commits ahead / 0 behind its PR #10 base head; GitHub reports the draft PR mergeable. PR #14 remains a separate draft runtime branch and is still diverged from the PR #10 and PR #13 lines.

**Important:** These are source/static checks. The generator, semantic validator and regression test have not been executed in Roblox Studio. No generated map has been physically inspected or traversed; no Luau compilation, multiplayer/device test, publish or deployment is claimed.


## Agent 3 ownership transfer — production content workstream

**Date:** 2026-12-28  
**Source repository branch:** `enginejank-arch/Afterlife:agent3/five-map-production-content`  
**Runtime integration base:** PR #53 head `4859bfeec80ea7dc915451d33913e00634fceddc` (descends from PR #35 head `90940915911d9ef73f5a4f4962f2d5cecd6c2d26`).  
**Status:** Ownership branch created; initial source-contract reconciliation committed. Physical production environments and Studio execution remain outstanding.

### Inherited PR state

The six inherited PRs were refreshed on GitHub and remain open draft work:
- #16 greybox authoring workflow — `implementation/five-map-greybox-authoring` at `01930339c25ceb065c74e8f9c4bc3eceb51b83c3`.
- #21 five-map manifest authoring — `codex/rs-three-map-manifest-authoring` at `92efc7b42a6d92a02b9b9416400ab1e131758505`.
- #33 manifest identity parity — `codex/rs-map-manifest-identity-parity` at `5e11b06599b690d5a9113f6acf5846fbb7500a69`.
- #34 manifest compiler — `codex/rs-map-manifest-compiler` at `95582912191cf7ca8bd25ced071fdff4eece3921`.
- #35 MatchPlace compiler integration — `codex/rs-matchplace-manifest-compiler-integration` at `90940915911d9ef73f5a4f4962f2d5cecd6c2d26`.
- #53 five-map runtime-readiness enforcement — `codex/rs-enforce-five-map-runtime-readiness` at `4859bfeec80ea7dc915451d33913e00634fceddc`.

PR #16 → #21 → #33 → #34 is a separate authoring/compiler stack. PR #35 and #53 are the runtime integration stack. Do not merge these stacks blindly or overwrite runtime-owned services with the parallel compiler projection.

### Agent 3 branch and source changes

Branch: `agent3/five-map-production-content`, based on PR #53 head `4859bfeec80ea7dc915451d33913e00634fceddc`.

Commits:
- `145518797f7b71a46c73dbb78abbbf4e869c3ae5` — runtime manifest catalog now enumerates the canonical eleven Survivor spawn IDs for each map:
  - Hollow Forest: `HF_SURVIVOR_SPAWN_01` … `HF_SURVIVOR_SPAWN_11`
  - Forgotten Valley: `FV_SURVIVOR_SPAWN_01` … `FV_SURVIVOR_SPAWN_11`
  - Rookery Fairgrounds: `RF_SURVIVOR_SPAWN_01` … `RF_SURVIVOR_SPAWN_11`
  - Ashglass Foundry: `AF_SURVIVOR_SPAWN_01` … `AF_SURVIVOR_SPAWN_11`
  - Cinderline Ridge: `CR_SURVIVOR_SPAWN_01` … `CR_SURVIVOR_SPAWN_11`
- `9d18156480419657855e4a623bc1962ff8089826` — MapLoader default template folder changed to `ServerStorage/AfterlifeMaps`, matching the authoring contract.
- `51d764c0fbd070800eedf8bc64a0d25d90b6ce47` — template-contract test now uses the canonical folder and verifies the default rather than passing an override.
- `39d3b0e53a4ef82e406ddf196996e6085351fbec` — manifest identity test asserts exactly eleven canonical, ordered spawn IDs for all five maps.

### Discrepancies resolved in source; still require runtime verification

1. The runtime catalog previously listed only two provisional Survivor spawn candidates per map, while MapLoader required exactly eleven unique BaseParts and the authoring manifests defined eleven canonical IDs. The runtime catalog now matches the eleven canonical IDs.
2. MapLoader defaulted to `RuinedSeasonMaps`, while the authoring contract specifies `AfterlifeMaps`. The default and contract test now use `AfterlifeMaps`.

The changes are committed but no Luau/TestEZ or Studio execution has been recorded in this wave. These changes do not make any map RuntimeReady.

### Asset inventory and production boundary

The Afterlife repository tree contains source code and test files but no committed Roblox model packages, meshes, textures, images, or audio binaries. The Obsidian generated-asset-pack records inspected for landmark models, Hollow Forest underground structures, Forgotten Valley emergency infrastructure, floodwater transitions, and hazard/threat effects are written model specifications only. Their own execution boundaries explicitly state that no meshes, textures, Roblox instances, imports, tests, or published assets were created.

The existing Studio generator and visual dressing scripts are greybox/prototype tools, not production environments. They must not be represented as completed maps or copied into ServerStorage as production assets without actual authoring and review.

### Outstanding Agent 3 work

- Reconcile all five current YAML manifests and the shared authoring contract with the active runtime compiler projection without replacing the runtime owner’s services.
- Update the authoring contract’s stale two-candidate prose to reference the eleven canonical spawn IDs and the single `AfterlifeMaps` folder contract.
- Build actual production map geometry, region/route volumes, 11 validated spawn markers, correct Monster ThreatSpawn or Disaster ControllerAnchor, objective points, extraction points, resource spawns, shelters, hazard zones, and ability-definition bindings for all five maps.
- Replace placeholder objective/resource/ability definitions with approved, fully resolved values and cross-reference the existing owner-managed item, recipe, shelter, Threat, disaster, combat, objective, and extraction services.
- Import or create approved art assets; asset-pack documents are not binary deliverables.
- Validate solo critical-path completion, deterministic resource fallbacks, opening safety, eleven-Survivor spawn coverage, route preservation, counterplay, accessibility, streaming, and device performance in Roblox Studio.
- Record Studio evidence and authorized human multiplayer evidence for each map.
- Keep every map and the MatchPlace five-map gate fail-closed until all production requirements genuinely pass.

**Evidence classification:** Branch created; source changes committed; tests authored/updated; tests not executed; production maps not delivered; Studio evidence none; human playtest evidence none; no map marked RuntimeReady.


## Agent 3 follow-up — authoring artifacts and validation report

**Source branch head at this update:** `agent3/five-map-production-content`  
**Validation report:** `Design/FiveMapProductionContentValidationReport.md` in the Afterlife repository.  
**Evidence state remains:** source authored/committed; no Studio execution, production map delivery, runtime pass or human playtest.

### Carried-forward authoring artifacts

The Agent 3 branch now carries the five latest PR #21 design-only YAML manifests, the map template authoring contract, the greybox review checklist, and the existing Studio greybox generator, semantic validator, visual pass and README. The YAML files are not runtime-loaded by the current MatchPlace compiler; they remain authoring source documents and must be reconciled with the active runtime catalog projection.

The authoring contract prose was corrected to list the eleven canonical spawn IDs per map rather than the two stale example candidates. Its server template hierarchy uses `ServerStorage/AfterlifeMaps`.

### Additional validation improvement

The Studio greybox validator now checks the exact canonical spawn-name set for every map, not merely eleven unique BaseParts. It reports noncanonical, duplicate, or missing spawn markers. This validator has been authored but has not been executed in Roblox Studio.

### Updated source commit history

In addition to the four source-contract commits listed above:
- `db11ece21c256cc11e61172db0e33c3e1c0f8b6a` — carry forward the latest Hollow Forest manifest.
- `c535f7f3fb6b9b001847e1a10bfef9550d373856` — carry forward the latest Forgotten Valley manifest.
- `215520762e29d7f7215cad6658dfee579d098624` — add the latest Rookery Fairgrounds manifest.
- `67044dfb93c89fb987203dfcc5e62ca7eca07858` — add the latest Ashglass Foundry manifest.
- `cf9a3e56d714a4dd235e1d82beb79e53e4771ef9` — add the latest Cinderline Ridge manifest.
- `66d92903af7af3d8c89502463c98bb0653adedd2` — carry forward and correct the map authoring contract.
- `0f88348d0d46257f281a39964efc6b9af5f3e11e` — carry forward the greybox review checklist.
- `16823a1d1514940c4d6d344e1c51ef682b1ad23f` — carry forward the greybox generator.
- `ec10eafab1233d8612fed507f9fb5c187ab03fd3` — carry forward the semantic validator.
- `29bb484ecea04949ca32007f28c2f7f217ca951e` — carry forward the visual dressing pass.
- `b87d32e9fcebf0e0ab7b18ad9faa4335d75cb331` — carry forward the Studio workflow README.
- `d5ab44d18e00b1e4902d092ae9c784bc29c1836a` — add exact canonical spawn-name validation to the Studio validator.
- `9d6a702fb7697c5b37f72f83ae5719548bca607a` — add the source validation report and explicit blocker register.

### Asset evidence clarification

The refreshed Obsidian repository tree contains no binary model, texture, image, or audio assets (`.rbxm`, `.rbxmx`, `.fbx`, `.obj`, `.blend`, `.glb`, `.gltf`, image or audio files). The named generated asset-pack records are documentation/specifications, not delivered Studio assets. No production model pack can currently be imported from the inspected repositories.

### Remaining owner actions

The next implementation tranche is actual Studio geometry and gameplay binding, followed by in-Studio physical traversal and 1v1/full-roster validation. Geometry, objective values, resource recovery, shelter placement, hazard envelopes, audio/visual assets and version bundles remain unapproved or unresolved. Keep every map fail-closed until Studio evidence and the relevant shared-service owners' approvals are recorded.


### Review and coordination references

- Agent 3 source draft PR: [Afterlife PR #63](https://github.com/enginejank-arch/Afterlife/pull/63), based on PR #53's branch.
- Shared MapLoader integration owner notified in [PR #35 conversation](https://github.com/enginejank-arch/Afterlife/pull/35#issuecomment-8143850585) of the canonical spawn and template-folder corrections. The comment explicitly requests notice of any conflicting shared contract.
- Agent 3 source branch head for this review tranche: `9d6a702fb7697c5b37f72f83ae5719548bca607a`.
- No inherited PR has been merged by this workstream. No readiness flag has been promoted.


### Resource and shelter crosswalk — owner review pending

A deeper manifest/service audit found additional shared-contract discrepancies; Agent 3 has not changed the shared services.

- YAML resource entries use per-instance `nodeId` with item, region, yield and respawn fields. The active runtime catalog uses grouped `ResourceId` entries. PR #59's MapResourceDefinitionCompiler requires physical ResourceSpawns parts to provide `NodeInstanceId`, `ResourceId`, `ItemId` and positive `Quantity`. The `nodeId` → `NodeInstanceId` mapping and each physical node's `ResourceId` mapping need ResourceService owner approval.
- YAML shelter zone IDs differ from the runtime catalog IDs on all five maps. Footprint bounds, allowed buildables and structure limits are unresolved; ShelterService delegates placement validation to an injected adapter. The shelter owner must confirm canonical IDs and marker/adapter requirements.
- Rookery YAML references `ITEM_INCIDENT_LEDGER`, absent from the inspected PR #59 GameplayCatalog candidates/aliases.
- The inspected GameplayCatalog candidate set does not yet contain the proposed Rookery, Ashglass and Cinderline buildable candidates.

Crosswalk: `Design/FiveMapRuntimeContentCrosswalk.md` in Afterlife. Findings were posted to PR #59 comment 8143903209 and PR #60 comment 8143904784. No shared resource, inventory, crafting, shelter or shop catalog code was changed by Agent 3.

The updated source validation report is at source commit `161e45ea67f1d54e409056e57b31c2d15b67178b`. Source PR #63 now includes this crosswalk/blocker update. The source branch remains a draft and no map is RuntimeReady.


### Runtime canonical spawn enforcement

A further runtime gap was found: MapLoader previously required eleven distinct BaseParts but did not verify their names against the compiled manifest's SurvivorSpawnCandidates. Agent 3 has now added fail-closed exact-name validation in MapLoader and updated the template contract test to use canonical names, including rejection coverage for eleven unique but noncanonical names.

- MapLoader exact-name enforcement: `94c4461b1a30df8c9e7e6eb761f8eb2e7a03a079`.
- Test canonical names and rejection case: `89a7e3e729bd7771e9e9a93234af8d5fa4a46afe`.
- Test output count correction (10 cases): `625f739d20021abf199d8a0974843f75e901e34a`.
- PR #35 owner notified in comment 8143930355.

These tests are authored and statically inspected, not executed. The updated source validation report is at `d5ec9e3f8c2234f1fb8f09608c6db702f422a63e`; the source PR #63 includes this change. No map is RuntimeReady.


### Canonical resource and shelter prototype markers

The inherited greybox generator previously emitted generic resource/shelter candidates. Agent 3 has changed it to emit one named prototype marker for every resource `nodeId` and shelter `zoneId` from the five YAML manifests. The Studio validator checks exact per-map sets, known region bindings, prototype-only state, and that unapproved ResourceId/NodeInstanceId/Quantity attributes are absent.

Static source comparison passed: all five maps' YAML resource-node sets match the generator and validator (7/8 nodes per map), and all shelter-zone sets match (2/3 zones per map). This has not been executed in Roblox Studio.

Relevant source commits:
- Generator canonical markers: `35b2443b8851569d0aace02e926996694dac4ba6`.
- Validator exact IDs and prototype safeguards: `1f228d60271fb58f17138c9ba10441d96c609ac2`.
- Malformed marker nil-safe validation: `0ecbdda1f5776959434f63b75f849b6965a2da65`.
- Per-map validator identity-array correction: `224c925edd788212676754a142f42a564f2afb36`.
- Studio README/authoring contract/review checklist: `9b9ccfc02020d9bcd4ce28e62f1bc57a34ca5c18`, `c02b15ff4bd77efb64009694684746d9b02f6eb4`, `06ad2688ea60e5d5745cff411abda633daf07e54`.
- Updated source validation report: `65527b4383661c9aa9e647ae507a671cb1475a4d`.

Markers remain prototype-only. Resource markers deliberately omit runtime NodeInstanceId, ResourceId and Quantity pending PR #59 owner approval. Shelter markers do not represent approved footprint volumes; PR #60 owner approval remains pending. No production resource or shelter runtime bindings are claimed.


### Objective interaction point authoring and manifest corrections

The PR #21 YAML objectivePoints sections contained copy/paste errors: five of six point records on each of Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge pointed to the first objective/region instead of the corresponding interaction. Agent 3 corrected all fifteen records to match the corresponding interactionId, objectiveId and map objective-region assignment.

The greybox generator now authors six ObjectivePoints markers per map. Markers carry canonical pointId/MarkerId/InteractionId, ObjectiveId, RegionId, ActionType, AllowedRoles and AllowedPhases, and include a disabled ProximityPrompt. The ObjectiveInteractionAdapter's numeric ProgressAmount, MaxInteractionDistance and InteractionCooldownSeconds remain intentionally absent until owner-approved server-catalog values exist. FinalEscape remains represented by ExtractionPoints and owned by EscapeCoordinator.

Static source comparison passed for all five maps: six YAML interactions, six objective points and six generated markers per map, with matching point IDs, objective IDs, regions, actions, roles and phases. This has not been executed in Roblox Studio.

Source commits:
- Rookery YAML correction: `1b68a6b4f42bf8ed2e69e61f587e62a5a4810c19`.
- Ashglass YAML correction: `bcc1f746f4e03aa1dda296224d05b9bb1d63a148`.
- Cinderline YAML correction: `ea6edf4096a730399ca51295319a8e6d41f32c64`.
- Generator interaction points: `cd1b7a921367cd53ad79b2775ea69886363c537c`.
- Studio validator interaction checks: `59221dd87a6228d95cf2a9978d91e570b8ddb8ed`.
- Crosswalk update: `5921f667e9a8efdc5838974c3c818508c0ac184a`.
- README/authoring contract/review checklist: `864bf88bace903929ed47ad57907d01c27ad14db`, `e46c6915d661d50e25259d65c68a3061153ea62a`, `032e5ff3882f3d0fb2a690fe3b21557d6a4aea7b`.
- Updated source validation report: `9ea69bbf0397c15eb3b2a02a890caf26e977aeae`.

PR #21 authoring owner was notified in comment 8144083105. PR #59 interaction adapter owner was asked to confirm pointId → MarkerId in comment 8144083725. No owner approval or Studio evidence is recorded. Source PR #63 remains draft; no map is RuntimeReady.


### Map-specific 3D asset coverage audit

The Generated Asset Packs index describes its 56 pack documents as written briefs/generation prompts, not automatically generated or imported assets.

Inspected map-specific briefs exist for:
- Hollow Forest: understory/forest floor (Batch 014), underground facility/utility structures (015), extraction preparation equipment (017), research evidence artifacts (018).
- Forgotten Valley: emergency infrastructure/evacuation routes (013), mountain evacuation terrain/vista (016), flooded residential shells/salvage (019), floodwater/shoreline transitions (020), civic/commercial frontage (021).
- Shared kits: landmarks (005), shelter/objective props (006), resource/crafting/survivor equipment (007), hazard/threat effects (008), environmental storytelling/route framing (009), door/gate/hatch components (012/022), plus shared materials, decals, lighting, weather and audio.

No dedicated map-specific 3D environment pack documents were found for Rookery Fairgrounds, Ashglass Foundry or Cinderline Ridge in the current pack index. These maps have design specifications and generic shared kits, but need approved map-specific model briefs and actual asset deliverables.

No binary meshes, textures, Roblox model files, images or audio assets were found in either repository. SVG animation prototypes are not environment geometry. There are no generated models available to import into Studio. The source validation report now records this gap at commit `7661300c553282ba22dd1040eccd0f1717805b1c`.


### Missing map-specific environment asset briefs added

The asset inventory found no map-specific 3D environment briefs for Rookery Fairgrounds, Ashglass Foundry or Cinderline Ridge. Agent 3 added three written asset specifications to close the design-brief gap and indexed them in the Generated Asset Packs README:

- Rookery Fairgrounds — 3D Environment Model Batch 027: gate/perimeter, midway, mirror pavilion, static carousel/grandstand, service yard, maintenance tunnel and first-aid pavilion.
- Ashglass Foundry — 3D Environment Model Batch 028: receiving yard, furnace hall, casting floor, pump/cooling plant, maintenance tunnel, control loft, shipping bay and break-room shelter.
- Cinderline Ridge — 3D Environment Model Batch 029: ranger station, water tank/creek, firebreak, quarry, ridge road, lookout, campground shelter and evacuation staging.

These are written model specifications only. They do not create meshes, textures, Roblox instances, imports or production assets. Dimensions, pivots, collision, LOD, part budgets and technical-art approval remain pending. The README now records 59 pack documents / 102 Markdown files.

Vault commits:
- Rookery brief: `08230e45a7d0b3e2e78f9951846a909b940a62ae`.
- Ashglass brief: `0bc651d872b219839a3b46828a3450ffbff96787`.
- Cinderline brief: `9921030f6c068e07b1c0d11b216f619b0ac26236`.
- Generated Asset Packs README index/count: `077ba55215f02c86b3879b57d88ce43ef99ade75`.

No actual model binaries exist yet. A 3D asset-generation integration will be needed to turn these briefs into model deliverables; a Roblox Studio execution path is also still required for import and validation.


### Current review snapshot

- Afterlife Agent 3 branch: `agent3/five-map-production-content`.
- Current Afterlife branch head: `745a10a5b5c25bc6b0e26e041d371201fbe92974`.
- Source review: [Afterlife PR #63](https://github.com/enginejank-arch/Afterlife/pull/63), open draft, based on PR #53 branch. GitHub compare reports 44 commits ahead and 0 behind the selected base; mergeability is currently recalculating/unknown.
- Obsidian branch: `agent3/five-map-production-content-log`.
- Current Obsidian branch head: `434f10de949a2d76b834778e84633ea847265179`.
- Vault review: [Obsidian PR #130](https://github.com/enginejank-arch/obsidian-afterlife/pull/130), open draft, based on `main`.
- Source validation report: `Design/FiveMapProductionContentValidationReport.md` at source commit `745a10a5b5c25bc6b0e26e041d371201fbe92974`.

Both PRs remain drafts. No inherited PR was merged. No Roblox Studio execution, production map delivery, imported binary asset, solo pass, full-roster pass, or human multiplayer evidence is claimed.


### Extraction-region and Threat-start identity audit

A placement audit found that the inherited generator placed all extraction markers in the last listed region. That did not match the YAML extraction region on Forgotten Valley, Rookery Fairgrounds and Cinderline Ridge. The generator now uses an explicit per-map extractionRegion copied from each YAML extraction block and binds the extraction marker to the correct required final objective. The Studio validator checks exact extraction ID, objective ID, region ID, canonical Threat start/controller-anchor ID, ThreatId and SurvivalPillar.

Source commits:
- `77880fe32623db45c9b483c04ac6c6dbfc7bb7ce` — initial extraction placement correction.
- `c0b7d4ae6e3206a64f3b59115251ad82f0768668` — explicit extraction region per map.
- `8d6dc649a00fa884e2e26a559fcd839f23e6eea3` — Threat/controller and extraction identity validation.
- `9fc374bd0b3f7b31974c35f539cd45358c80508e` — exact validator extraction-region mapping.
- `4fa8cdf93366807035443bdd9213950dd2dbf602` — updated source validation report.

Static source comparison passed for all five extraction region/required-objective pairs. No Studio execution or physical route review is claimed. The five maps remain prototype-only and RuntimeReady=false.


### Threat/controller and extraction marker identity validation

A follow-up Studio validator tranche adds explicit checks for:
- exact ThreatId and SurvivalPillar identity on every map;
- Monster maps' ThreatSpawn MarkerId and SpawnRole;
- Disaster maps' ControllerAnchorId and EnvironmentController mode;
- exact extraction marker ID, required final objective and extraction region.

The extraction region is intentionally not always the final objective interaction region. Current canonical YAML/generator/validator parity is:
- Hollow Forest: HF_EXTRACTION_CORRIDOR → HF_FINAL_ESCAPE.
- Forgotten Valley: FV_MOUNTAIN_EVAC_ROUTE → FV_FINAL_EVAC.
- Rookery Fairgrounds: RF_MIDWAY → RF_EXTRACTION_READY.
- Ashglass Foundry: AF_BREAK_ROOM_SHELTER → AF_EXTRACTION_READY.
- Cinderline Ridge: CR_LOOKOUT → CR_EXTRACTION_READY.

The generator now uses explicit per-map extractionRegion values and places the extraction marker there; the validator checks the exact identity/objective/region tuple. Static source comparison passed for all five maps. This has not been run in Studio.

Source commits:
- Initial final-objective extraction-region placement correction: `77880fe32623db45c9b483c04ac6c6dbfc7bb7ce`.
- Explicit YAML extraction-region bindings: `c0b7d4ae6e3206a64f3b59115251ad82f0768668`.
- Threat/controller and extraction identity validator: `8d6dc649a00fa884e2e26a559fcd839f23e6eea3`.
- Validator extraction-region parity: `9fc374bd0b3f7b31974c35f539cd45358c80508e`.
- Updated source validation report: `4fa8cdf93366807035443bdd9213950dd2dbf602`.

The latest source PR #63 head is `4fa8cdf93366807035443bdd9213950dd2dbf602`. All maps remain RuntimeReady=false.


The validator's fail-closed report was expanded to list the remaining production blockers explicitly: missing/unverified production models, textures and audio; unapproved objective/resource/shelter/hazard runtime bindings; unverified Threat/EnvironmentController effects; unexecuted solo critical path; unexecuted eleven-Survivor/full-roster spawn/traversal; missing Studio/human multiplayer evidence; and unresolved map-version/runtime approval. Commits: `3953ed8a0edb63cf2c5a45ac2e9533f6da51f8b8` (validator) and `65c65b5ba64aa4e5a62ca9d6c7aa95cf14e93f8c` (Studio README). These blockers remain open and the validator cannot promote RuntimeReady.


### Latest verified review state — 2026-12-28

- Afterlife source branch head: `3129435cded0ef095580eaeedf79fd30653fa5a8`.
- Afterlife source PR: [#63](https://github.com/enginejank-arch/Afterlife/pull/63), open draft, base `codex/rs-enforce-five-map-runtime-readiness`, 52 commits ahead / 0 behind, GitHub mergeability `clean`. This is a reviewable source branch, not a merged production delivery.
- Source validation report: `Design/FiveMapProductionContentValidationReport.md` on that branch.
- Obsidian log/asset-brief PR: [#130](https://github.com/enginejank-arch/obsidian-afterlife/pull/130), open draft, base `main`.

The current Studio validator now reports explicit blockers for production model/texture/audio import, objective/resource/shelter/hazard runtime bindings, Threat/EnvironmentController execution, solo completion, eleven-Survivor/full-roster traversal and Studio/human multiplayer evidence. Passing its semantic checks would still not certify RuntimeReady.

No inherited PR was merged. No production environment, imported binary asset, Studio execution, solo pass, eleven-Survivor pass or human multiplayer evidence is verified. All five maps remain mandatory and fail-closed.


### Consolidated static source cross-check

A fresh source-only cross-check compared all five YAML manifests with MapManifestCatalog, MapLoader, BuildFiveMapGreyboxes and ValidateFiveMapGreyboxes.

| Map | Survivor spawns | Resource nodes | Shelter zones | Objective interactions | Route graph |
|---|---:|---:|---:|---:|---|
| Hollow Forest | 11/11 | 7/7 | 2/2 | 6/6 | 7 regions / 8 links, connected |
| Forgotten Valley | 11/11 | 8/8 | 3/3 | 6/6 | 7 regions / 8 links, connected |
| Rookery Fairgrounds | 11/11 | 7/7 | 2/2 | 6/6 | 8 regions / 10 links, connected |
| Ashglass Foundry | 11/11 | 7/7 | 2/2 | 6/6 | 8 regions / 10 links, connected |
| Cinderline Ridge | 11/11 | 8/8 | 2/2 | 6/6 | 8 regions / 10 links, connected |

All listed IDs match exactly between YAML, generator and validator; Survivor spawn IDs also match the runtime catalog. Extraction region/required-objective pairs match across YAML, generator and validator. MapLoader uses the canonical AfterlifeMaps folder and checks compiled spawn candidate names.

The source report was updated in commit `3ecdc05acc46c9bda199abe7eefc780d3b2dc5ae`. This is not executed test evidence. Studio traversal/collision, hazard behavior, objective playability, solo completion, eleven-Survivor/full-roster matches and human playtesting remain outstanding.


## Implementation wave 8 — spatially separated five-map semantic markers

**Date:** 2026-12-28  
**Source branch:** `agent3/five-map-production-content`  
**Status:** Source authoring logic updated; Studio execution outstanding.

The previous greybox generator placed multiple objective prompts at their region center. In some regions, objectives and extraction therefore shared identical coordinates. Fixed resource marker offsets could also approach the eleven-player Survivor spawn ring.

The updated generator now:
- allocates all eleven Survivor spawn positions and each map's ThreatSpawn or EnvironmentController anchor using a deterministic 72-candidate perimeter search;
- rejects candidate locations whose 8×6×8-stud placement volume overlaps collidable greybox geometry;
- enforces at least 10 studs between semantic markers within a region;
- sorts objective points by canonical marker ID before allocation, followed by extraction, resource and shelter markers;
- fails generation rather than silently stacking a marker when no free candidate remains.

The Studio validator independently verifies RegionVolume containment, geometry clearance and cross-category marker separation. This advances the prototype authoring workflow; it does not certify production maps.

**Verification:** source changes and static structural checks only. The generator and validator were not executed in Roblox Studio. Avatar collision, traversal, prompt accessibility, solo completion, eleven-Survivor multiplayer, imported production assets and human playtesting remain outstanding. All five maps remain `RuntimeReady=false`.


## Implementation wave 9 — scope and precision of the spatial query

The generator and independent validator now set `OverlapParams.IncludeInstances = {model}` and `ExcludeInstances = {floorTile, ground}`, preserving `RespectCanCollide = true`. This scopes candidate queries to the current map and avoids unrelated Workspace content.

The marker status was renamed from `CollisionCheckedPrototype` to `BoundsCheckedPrototype`. Roblox Creator Hub documents `GetPartBoundsInBox` as a bounding-box query rather than an exact occupied-geometry test; `GetPartsInPart` is the exact-volume alternative. The current allocator therefore performs a conservative bounding-box screen only. No exact character collision, traversal or production-mesh claim is made.

References:
- https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams
- https://create.roblox.com/docs/reference/engine/classes/WorldRoot

All five maps remain prototype-only and `RuntimeReady=false`; Studio execution and human playtesting remain outstanding.


## Implementation wave 10 — denser spawn/marker candidate perimeter

The deterministic perimeter search was increased from 24 samples to 72 evenly spaced samples while keeping the same 32×28-stud ellipse, 8×6×8-stud bounds query and 10-stud minimum center separation. This provides more alternate clear slots for the eleven Survivor spawn points and later semantic markers when landmark or route bounding boxes block sections of the perimeter. Candidate density does not guarantee usable player spawns; Studio execution and avatar review are still mandatory.


## Implementation wave 11 — one-time per-region candidate cache

The generator now computes the 72 bounds-clear perimeter candidates once per region, caches that list, and performs subsequent 10-stud spacing selection against the growing set of reserved markers. This prevents the same static greybox bounds queries from being repeated for every semantic marker in a region while keeping deterministic selection and fail-closed exhaustion behavior.


## Implementation wave 12 — explicit opening-objective spawn orientation

**Date:** 2026-12-28  
**Source branch:** `agent3/five-map-production-content`  
**Status:** Prototype orientation authoring implemented; sightline and gameplay validation outstanding.

The eleven Survivor spawn markers in each map are now oriented toward the region containing the first required objective. Canonical targets:
- Hollow Forest: `HF_DISCOVER_ACCESS` in `HF_FOREST_EDGE`.
- Forgotten Valley: `FV_RESTORE_POWER` in `FV_UTILITY_DISTRICT`.
- Rookery Fairgrounds: `RF_FIND_MAINTENANCE_ACCESS` in `RF_MAINTENANCE_TUNNEL`.
- Ashglass Foundry: `AF_LOCATE_CONTROL_STATION` in `AF_CONTROL_LOFT`.
- Cinderline Ridge: `CR_RESTORE_WATER_PUMP` in `CR_WATER_TANK_CREEK`.

Each marker stores `FacingObjectiveId`, `FacingRegionId`, and `SpawnFacingStatus=PrototypeFacing`; the validator checks those values and the spawn's horizontal LookVector dot product against the target region center (minimum 0.98). This proves only deterministic orientation metadata and source math, not visibility, safe arrival, concealment or counterplay.

All maps remain prototype-only; sightline review, solo critical-path tests and 11-Survivor multiplayer evidence remain outstanding.


## Implementation wave 13 — 56-cell opening-region placement grid

**Date:** 2026-12-28  
**Source branch:** `agent3/five-map-production-content`  
**Status:** Source capacity correction implemented; Studio generation still required.

A deterministic capacity calculation found the earlier 72-point perimeter ring could hold at most 16 semantic markers under the 10-stud minimum center separation. That leaves no capacity margin for two opening regions whose authored marker sets already total 16 before geometry filtering:
- Forgotten Valley residential opening: 11 Survivor starts, one rescue interaction, three resource candidates and one shelter marker.
- Cinderline Ridge ranger-station opening: 11 Survivor starts, four resource candidates and one shelter marker.

The allocator now caches bounds-clear candidates from a fixed 8×7 grid (56 positions) across each 78×68-stud region floor. X offsets are `-35,-25,-15,-5,5,15,25,35`; Z offsets are `-30,-20,-10,0,10,20,30`. Each 8×6×8-stud query volume remains inside the floor footprint; grid centers are at least 10 studs apart. The allocator still selects the candidate with greatest clearance from reserved markers and fails closed if no free position remains.

**Static geometry arithmetic:** 56 grid centers, minimum separation 10 studs, query half-extents 4 studs, maximum X query extent 39 studs inside the 39-stud floor half-width, maximum Z query extent 34 studs inside the 34-stud floor half-depth. Actual map geometry may reject candidates; this was not run in Studio.


## Implementation wave 14 — capacity diagnostics and target-contract checks

The generator now reports ClearCandidates and Reserved counts in a marker-allocation failure, allowing Studio operators to see whether a region lacks geometry-clear cells or exhausts its capacity after prior allocations.

The validator now checks that the opening objective ID is exactly the first objective in that map expected objective graph and that its opening target region belongs to the map canonical region list. This protects the spawn-facing rule from drift between the builder per-map manifest mapping and the validator expected map contract.

These are diagnostic/static contract checks. No actual candidate-clearance count has been observed in Studio.


## Implementation wave 15 — MapLoader spawn-facing transform test seam

The source trace confirmed `MapLoader:SpawnPlayers` selects canonical Survivor spawn parts and applies `character:PivotTo(spawnPart.CFrame * CFrame.new(0, 3, 0))`. This carries the CFrame rotation authored by the map generator into the character placement transform.

That expression is now factored into `MapLoader.ComputeCharacterSpawnPivot(spawnPart)`, and the actual placement path calls this helper. `MapLoaderRuntimeReadinessTest.server.lua` adds a deterministic third case using a rotated Roblox Part; it verifies the expected offset position plus preservation of the marker's forward and up axes.

This test does not create a Player or call the private `SpawnPlayers` pipeline; it validates the exact transform function used by that pipeline. It is authored but not executed here. Full Studio match placement remains outstanding.


## Implementation wave 16 — ProtectedVolumes and interaction resolver handoff

**Date:** 2026-12-28  
**Afterlife source branch:** agent3/five-map-production-content  
**Runtime integration child PR:** https://github.com/enginejank-arch/Afterlife/pull/70  
**Status:** Source implementation committed; all physical/runtime readiness gates remain closed.

### ProtectedVolumes contract closure

The five-map greybox generator previously created two opening-protection prototype regions without the exact stable IDs required by Agent 1 PR #69. The generator now authors a ProtectedVolumes folder with the exact catalog IDs:

| Map | Volume IDs |
|---|---|
| HollowForest | HF_SPAWN_PROTECTION_VOLUME, HF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| ForgottenValley | FV_SPAWN_PROTECTION_VOLUME, FV_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| RookeryFairgrounds | RF_SPAWN_PROTECTION_VOLUME, RF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| AshglassFoundry | AF_SPAWN_PROTECTION_VOLUME, AF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| CinderlineRidge | CR_SPAWN_PROTECTION_VOLUME, CR_FIRST_OBJECTIVE_PROTECTION_VOLUME |

Each prototype volume has a VolumeId, RegionId, PrototypeOnly=true and GameplayProtectionImplemented=false. The existing greybox bounds remain provisional. The change does not claim that production safe zones or gameplay protection have been implemented.

MapLoader now rejects a missing folder, missing/duplicate/unexpected volume ID, retains the source folder in server map context and removes it from the active Workspace clone. The Studio semantic validator checks the exact per-map ID set and prototype safeguards.

Source commits:
- Generator stable ProtectedVolumes: 83311457130f63216b58ab3249a82340d631bc95.
- Studio validator exact identity checks: b76696eb395e5e56356b799a442101716f7601fb.
- MapLoader runtime template enforcement: d3a3f91be6f84adcad8253d59a7f0bfd121836cc.
- MapLoader rejection tests: f5f30bfdf6a20fb2c1998578edb623b1dedd9c36.
- Authoring contract and validation report: b781bdb0689d9a145b1dff49116bd5e4df1a7394, 22c5469b5f6ad77d3720698541d3e770a2299147.

### Stable interaction resolver

Agent 1 PR #69 conflict C3 identified that GameplayRuntimeFactory requires an explicit ResolveInteractionManifest binding, while the compiler did not emit runtime-resolved Instances. Draft child PR #70 adds MapInteractionManifestResolver.Resolve(mapData, compiledManifest).

The resolver:
- requires exact MapId and MapVersion;
- resolves world targets only by unique MarkerId attributes;
- constrains Objective targets to the active map's ObjectivePoints folder;
- verifies Resource node identities against server-only ResourceSpawns.NodeInstanceId values;
- converts role/phase allowlists to the boolean sets consumed by TrustedInteractionAdapter;
- rejects stale, missing, duplicate and incomplete references without inventing progress, distance, cooldown, recipe or buildable values.

Agent 1 can bind ResolveInteractionManifest = MapInteractionManifestResolver.Resolve. The compiled manifest must still provide a nonempty approved Interactions dictionary. Existing YAML tuning remains TBD, so production resolution remains fail-closed.

### Roblox platform research

Added [[Games/Project 001 - Ruined Season/Research/2026-12-28 Roblox Map Streaming Collision and Spatial Validation]] and indexed it in the Project 001 Research Index. It cross-references official Creator Hub guidance on instance streaming, model streaming modes, Workspace performance, collision/query semantics, spatial queries and client-server authority against MapLoader, ThreatMovementService and TrustedInteractionAdapter.

### Verification ledger

| Gate | State |
|---|---|
| Canonical five-map source IDs | Authored; source-only |
| ProtectedVolumes IDs and folder | Authored; generator/validator not executed |
| MapLoader exact volume-ID validation | Authored; tests not executed |
| Interaction resolver source | Authored in draft PR #70; tests not executed |
| Compiled Interactions projection | Outstanding; catalog/compiler must supply approved records |
| Production physical templates/assets | Not delivered or Studio-inspected |
| Collision/traversal/accessibility/performance | Not physically verified |
| Threat/hazard lifecycle and cleanup | Requires integrated runtime/Studio verification |
| Version-pinned production bundles | Not approved |
| Human multiplayer/playtest evidence | None |
| RuntimeReady | False for all five maps |

This wave is source implementation and research only. It does not close physical map content, owner approvals, Studio verification or runtime readiness.


## Implementation wave 17 — canonical compiler and interaction projection

**Date:** 2026-12-28  
**Afterlife PRs:** #70 resolver; #72 compiler/catalog integration  
**Status:** Draft source handoff; physical map and Studio verification remain blocked.

### Compiler/catalog changes
- Canonical MapManifestCatalog now carries all five maps, exact eleven Survivor spawn identities per map, and the two stable ProtectedVolumes identities per map.
- Each map now has six authored objective interactions (30 total) with TargetStableId, ObjectiveId, RegionId, ActionType, AllowedRoles and AllowedPhases.
- MapManifestCompiler emits a frozen Interactions dictionary keyed by InteractionId and InteractionCount.
- The compiler verifies that every non-FinalEscape objective has at least one interaction, that references resolve to known objectives/regions, and that target IDs are unique.
- The compiler no longer uses RequiredProgress=1 as a greybox placeholder. RequiredProgress, ProgressAmount, MaxDistance and CooldownSeconds remain unset until owner approval. Authoring compilation preserves this absence; production compilation rejects missing values.
- MapLoader now validates the exact canonical eleven spawn names against the compiled manifest, in addition to exact ProtectedVolumes IDs.

### Draft PR handoff
- [PR #70 — stable interaction manifest resolver](https://github.com/enginejank-arch/Afterlife/pull/70).
- [PR #72 — canonical five-map compiler/catalog integration](https://github.com/enginejank-arch/Afterlife/pull/72), stacked on PR #70.
- Agent 1 PR #69 was notified of both handoffs and the dependency on the PR #68 exact catalog/readiness stack.

### Static source checks
- Five canonical MapManifestCatalog entries.
- Five eleven-entry SurvivorSpawnCandidates arrays.
- Five ProtectedVolumes arrays.
- Thirty objective interaction definitions (six per map).
- Compiler output includes Interactions and InteractionCount.
- MapLoader checks exact spawn identity and stable protected-volume identity.
- MapManifestCompilerTest, MapManifestCatalogIdentityTest, MapLoaderFiveMapTemplateContractTest and MapInteractionManifestResolverTest are all registered.

These are static source inspections only. The Luau suites have not been run. The Studio generator/validator have not been executed. No physical map, collision/traversal, asset import, streaming profile, solo match or multiplayer test is verified.

### Tooling and physical-content blocker

The connected tool inventory contains no Roblox Studio MCP or live Studio inspection action. GitHub and the Afterlife Obsidian repository are accessible, but there is no authenticated Studio session exposed in this execution environment. Therefore no Studio generation, asset import, physical inspection, publish or deployment is claimed.

The repository still has no verified production map models/meshes/textures/audio. Existing Studio scripts generate prototype greyboxes only. All five manifests remain DesignOnly, RuntimeReady=false; all production readiness gates remain closed.


## Implementation wave 18 — current-head integration consolidation

**Date:** 2026-12-28  
**Consolidated runtime handoff:** https://github.com/enginejank-arch/Afterlife/pull/79  
**Status:** Draft, based on Agent 1 current runtime-factory branch.

PR #79 consolidates the Agent 3 resolver, canonical catalog/compiler, five YAML map manifests, Studio greybox generator/visual pass/validator/runbook, exact MapLoader spawn and ProtectedVolumes validation, and the updated test registrations directly against the current Agent 1 branch. Earlier split resolver/compiler draft PRs #70, #72 and #77 were closed as superseded to avoid overlapping branches. Original Agent 3 map-content PR #63 remains the authoring/source workstream.

### Version identity correction
The MapCatalog and generated greybox template use MapVersion=TBD. The Lua MapManifestCatalog previously used GREYBOX-1, which created a manifest/template version mismatch. Agent 3 changed all five manifest catalog versions to TBD, added unconditional compiler MapVersion equality checks against MapCatalog, and added stale-version regression coverage. This is a consistent design-only placeholder, not a production version pin. Production readiness remains false until a real approved version and complete version bundle exist.

### Current static checks
- 5 canonical maps.
- 11 exact Survivor spawn identities per map.
- 2 ProtectedVolumes identities per map.
- 6 objective interactions per map; 30 total.
- All objective interactions resolve to an authored non-final objective and a known region.
- 67 test paths are registered in test.project.json and all referenced test paths exist in the branch.
- Repository tree contains no RBXL/RBXLX/RBXM/RBXMX, FBX/OBJ/GLTF, texture or audio asset files.

### Verification boundary
No Luau/TestEZ suite was executed. No Roblox Studio integration was available in the connected tool inventory, so the generator and validator were not run. No physical map geometry, asset import, streaming, collision/traversal, accessibility, 1v1 or multiplayer verification is claimed. All five maps remain DesignOnly, MapVersion=TBD, RuntimeReady=false.


## Implementation wave 19 — stable resource node identity and fail-closed world definitions

**Date:** 2026-12-28  
**Source handoff:** Afterlife draft PR #79  
**Status:** Source contracts advanced; resources/crafting/shelter/hazard runtime still blocked.

### Resource identity implementation
- Added exact ResourceNodeIds arrays to all five MapManifestCatalog entries and all five YAML manifests.
- Greybox ResourceSpawns now set NodeInstanceId equal to ManifestNodeId and mark NodeIdentityStatus=CanonicalDesignIdentityOnly. ResourceId and Quantity remain absent.
- MapManifestCompiler emits ResourceNodeIds and validates the map manifest version.
- MapLoader rejects a template unless ResourceSpawns contains the exact canonical NodeInstanceId set.
- Studio validator checks NodeInstanceId, ManifestNodeId and identity-only status.
- MapResourceDefinitionCompiler now rejects NodeInstanceIds outside the map register and rejects physical RegionId values that differ from the selected ResourceId group's RegionId.
- MapResourceDefinitionCompiler tests use MapVersion=TBD and canonical HF_NODE_WOOD_01 identity; tests cover unknown node IDs and region mismatch.

### Typed interaction compilation
MapManifestCompiler now preserves and validates the supported intent schemas: Objective, Resource, Craft, CraftBegin, CraftCommit, ShelterPlace, ShelterCommit and ShelterRepair. Objective coverage remains six interactions per map; no Resource/Crafting/Shelter interaction records are invented. Compiler tests cover ResourceNodeId equality, RecipeId/StationContext requirements and ShelterPlace BuildableId requirements. Resolver tests cover CraftBegin and ShelterPlace stable marker resolution and missing required fields.

### Production fail-closed rules
- Resource groups compile as PrototypeOnly in Authoring and require ResourceDefinitionStatus=Approved for Production.
- Hazard records preserve HazardId/RegionId/HazardType but do not pass through unapproved FuelLoad/FloodEligible/FirebreakActive values. Production requires EffectDefinitionId, EffectDefinitionVersion and RuntimeEffectImplemented=true.
- Shelter zones compile as PrototypeOnly until AllowedBuildables and PlacementValidationImplemented=true; Production rejects missing zone definitions.
- MapVersion is TBD across MapCatalog, MapManifestCatalog, YAML and generated templates; mismatches fail even in Authoring.

### Newly documented cross-map blockers
- Resource node-to-ResourceId/RegionId mapping is inconsistent in multiple maps; Rookery's ITEM_INCIDENT_LEDGER lacks a catalog candidate.
- CraftingStations identities and station/recipe compatibility are absent.
- Shelter buildable allowlists exceed or mismatch GameplayCatalog; Rookery, Ashglass and Cinderline have no approved buildable candidates.
- Hazard effect folders and wildfire per-region FuelLoad/SpreadDelaySeconds/ConnectedRegions are absent.
- Threat ability target-region profiles and telegraph/effect definitions are unapproved.
- Visual pass has no Lighting/Atmosphere/Sky profile.
- No Studio generation, physical traversal/collision inspection or playtest evidence exists.

The full map-by-map ledger is [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Content Deficiency Report]]. All maps remain DesignOnly, MapVersion=TBD and RuntimeReady=false.


## Implementation wave 20 — exact hazard region volume validation

**Date:** 2026-12-28  
**Source handoff:** Afterlife draft PR #79

MapLoader now validates HazardZones against the exact compiled manifest Regions set:
- every expected RegionId has exactly one child Folder;
- child folder Name and RegionId attribute must match;
- every region folder contains an anchored, positive-size RegionVolume BasePart;
- missing, duplicate, unexpected or unbounded region volumes reject the template.

The Studio generator already creates the region folders and RegionVolume markers. The MapLoader contract test now includes 23 cases, including five hazard-region failure cases. The same validation was ported to Agent 3 source PR #63.

This validates spatial region references only. It does not create HazardWarnings/HazardEffects, implement disaster effect lifecycles, or provide WildfireSpreadService's FuelLoad/SpreadDelaySeconds/ConnectedRegions. Hazard effect assets and numeric lifecycle tuning remain unapproved and production readiness remains false.


## Implementation wave 21 — region source parity

Static cross-reference of the five map region tuples in BuildFiveMapGreyboxes.lua against MapManifestCatalog.Regions now confirms exact ordered parity for all five maps: HollowForest 7/7, ForgottenValley 7/7, RookeryFairgrounds 8/8, AshglassFoundry 8/8 and CinderlineRidge 8/8.

Combined with MapLoader's exact HazardZones/RegionVolume check, the spatial region identity chain is now source-consistent from catalog to generator to loader. This remains static source verification; no generated Studio instances or physical bounds have been inspected.


## Implementation wave 22 — exact map Threat ability identity validation

**Date:** 2026-12-28  
**Source handoff:** Afterlife draft PR #79

MapLoader now requires the server-only ThreatAbilityDefinitions folder to contain exactly one Configuration per compiled manifest ThreatAbilities ID. Each Configuration must have Name=AbilityId; missing, duplicate and unexpected IDs reject the map template.

The procedural generator already creates one Configuration per map ability ID. The MapLoader contract suite now contains 33 cases: 14 original, 4 resource identity, 5 hazard region, 4 Threat ability identity and 6 shelter-zone identity/placement cases. This identity check gives Agent 2 a deterministic map-to-ability reference boundary.

Target-region eligibility, approved AllowedRegionIds, ability profile versions, resource/cooldown policy, telegraph/effect definitions and numeric tuning remain unapproved and are not inferred from these identity markers.


## Implementation wave 23 — full source identity crosswalk

Static comparison between MapManifestCatalog and BuildFiveMapGreyboxes.lua now confirms exact per-map parity for:
- ResourceNodeIds;
- ThreatAbilities;
- Regions;
- ProtectedVolumes;
- Threat/controller start or controller-anchor identity;
- extraction marker identity;
- all six objective InteractionId/ObjectiveId/RegionId tuples per map (30 total).

The generator's ObjectivePoints markers use MarkerId=InteractionId and carry the corresponding ObjectiveId/RegionId. MapInteractionManifestResolver resolves these IDs in the active map clone. This is source-level parity only; physical marker placement and visibility still require Studio inspection.


## Implementation wave 24 — Roblox streaming, collision and network-ownership research

**Date:** 2026-12-28  
**Evidence:** Current Roblox Creator Hub documentation cross-referenced against Afterlife source.

- Instance streaming applies to Workspace descendants; Workspace.StreamingEnabled is Studio-only. The MatchPlace must be inspected and configured in Studio.
- Roblox recommends ModelStreamingBehavior.Improved for eligible models, spatial/logical decomposition and minimizing Persistent models. Do not mark a full map Persistent.
- CanCollide, CanTouch and CanQuery are separate controls. Disable CanTouch on static parts that do not need touch events; audit CanQuery for spatial-query targets.
- OverlapParams supports Include/Exclude filters, CollisionGroup and MaxParts. Avoid BruteForceAllSlow in live loops.
- Client network ownership can influence unanchored physics and Touched behavior. Gameplay-critical environmental state and interaction eligibility remain server-owned; prompts/touch/client requests are untrusted inputs.
- Afterlife's ServerStorage template → Workspace active clone model is compatible with streaming, provided clients tolerate streamed-out descendants and server code resolves stable IDs.
- The actual Workspace streaming settings, collision groups, model decomposition, mobile budgets and traversal/LOS remain unverified because no Roblox Studio integration is available in this session.

Official references are indexed in [[Games/Project 001 - Ruined Season/Research/2026-12-28 Roblox Map Streaming Collision and Spatial Validation]].


## Implementation wave 25 — merged PR source validation

**Date:** 2026-12-28  
**Evidence:** [Afterlife GitHub Actions run #348](https://github.com/enginejank-arch/Afterlife/actions/runs/52275995691)

The merged PR #79 build passed:
- 187 Luau source/test files compiled with Luau CLI 0.751;
- Rojo successfully built default.project.json, match.project.json and test.project.json;
- 78 unique registered test paths were validated in the merged PR build.

The PR head's own test.project.json contains 67 unique paths; the merged build includes 11 additional base-branch tests. The workflow does not execute TestEZ. No Roblox Studio generation, physical inspection, collision/streaming profile or multiplayer playtest was run.


## Implementation wave 26 — active shelter anchors, placement compiler and Studio authoring pipeline

**Date:** 2026-12-28  
**Repository branch:** `agent3/map-content-runtime-integration-20261228`

Implemented in source:
- MapLoader retains the validated ShelterZones folder in the active Workspace clone; mapData.ShelterZones now resolves to that clone rather than the immutable ServerStorage template.
- Active shelter anchors are hidden, non-colliding, non-touching and queryable. This satisfies the active-map ancestry requirement used by TrustedInteractionAdapter while keeping prototype anchors out of traversal.
- MapInteractionManifestResolver requires ShelterPlace Placement.ZoneId to match the canonical zone.
- MapManifestCompiler now validates candidate/approved buildable separation, allowed-buildable subset membership, PlacementValidationImplemented type, positive CFrame/Vector3 placement bounds, positive integer StructureLimit, zone/region equality and interaction Placement.ZoneId equality.
- Compiler/resolver/loader tests cover region mismatch, cross-zone placement, candidate buildable rejection, active clone ancestry and query/touch/collision flags.
- The resolver test's expected buildable ID was corrected to the actual candidate `KIT_NOISE_DECOY`.

Studio authoring scripts added:
- `studio/InstallFiveMapGreyboxesAsTemplates.lua` — guarded prototype-only installation to ServerStorage/RuinedSeasonMaps; refuses to overwrite non-greybox templates.
- `studio/ValidateFiveMapTemplateRegistration.lua` — verifies the canonical five model registrations and required content folders/marker counts.
- `studio/ValidateFiveMapTraversalPaths.lua` — baseline path connectivity for all Survivor spawn→objective/extraction pairs and embodied Threat spawn→objective pairs.

The greybox generator now disables touch on static geometry and explicitly keeps objective/extraction marker targets queryable. The visual dressing pass disables touch/query on non-interactive decorations.

**Verification boundary:** Source files and tests have been committed to the Agent 3 branch. No Studio integration is available in the connected tool set; none of the three new Studio scripts has been executed. The five physical ServerStorage templates, navigation mesh, collisions, streaming settings and multiplayer traversal remain unverified. Every map remains DesignOnly, MapVersion=TBD and RuntimeReady=false.

Roblox research is indexed in [[Games/Project 001 - Ruined Season/Research/2026-12-28 Roblox Map Streaming Collision and Spatial Validation]], including the AABB-versus-exact-volume distinction, CanQuery/CanTouch/CanCollide separation, PathfindingService navmesh validation and low-end performance guidance.


## Implementation wave 26 — canonical shelter zone reconciliation and resolver integration

**Date:** 2026-12-28  
**Source handoff:** Afterlife draft PR #79

The audit found stale ShelterZones entries in MapManifestCatalog that did not match the canonical YAML manifests or the greybox generator. Reconciled the Lua catalog to the exact authored definitions:
- HollowForest: 2 zones;
- ForgottenValley: 3 zones;
- RookeryFairgrounds: 2 zones;
- AshglassFoundry: 2 zones;
- CinderlineRidge: 2 zones.

Each zone now carries CandidateAllowedBuildables. This field is explicitly not an approved permission. The generator writes CandidateAllowedBuildables as a separate attribute and the Studio validator rejects a premature AllowedBuildables attribute.

MapManifestCompiler now:
- compiles CandidateAllowedBuildables while preserving the approved AllowedBuildables field separately;
- requires ShelterPlace.TargetStableId to reference a canonical ZoneId;
- requires Placement.ZoneId to match TargetStableId;
- requires BuildableId to be in the zone candidate list during Authoring, and the approved list during Production.

MapLoader validates exact physical ShelterZones marker names, ZoneId, RegionId, CandidateAllowedBuildables and approved list parity. MapInteractionManifestResolver indexes server-only shelter zone markers by ZoneId and resolves ShelterPlace interactions with region/buildable checks.

Static comparison confirms exact shelter zone/region/candidate-list parity across MapManifestCatalog, all five YAML manifests and BuildFiveMapGreyboxes.lua. Test suites now contain 33 MapLoader contract cases and 19 interaction resolver cases; these source tests have not been executed by TestEZ.

All shelter zones remain PrototypeOnly. GameplayCatalog compatibility, approved AllowedBuildables, placement validation, footprint bounds, structure limits/health, repair metadata and repair distances remain owner approval gates.


## Implementation wave 27 — exact cross-agent interaction contract

**Date:** 2026-12-28

Added `Design/MapInteractionManifestContract.md` to the Afterlife repository and synced it to the Agent 3 production-content branch. It documents:
- Exact MapData references: active Workspace clone versus immutable ServerStorage source folders.
- The ShelterZones exception: hidden active-clone anchors are used for stable ShelterPlace target ancestry; resource and protected-volume definitions remain server-only.
- Compiled ShelterZones fields, approved versus candidate buildables, placement bounds and structure limits.
- ShelterPlace target ZoneId, RegionId and Placement.ZoneId equality requirements.
- Objective marker resolution by MarkerId, Resource resolution by NodeInstanceId, and Craft station context.
- Agent 1's remaining requirement to pin client-supplied Placement.ZoneId to the server-authored definition.

Cross-agent handoffs were posted to PR #69 (Agent 1) and PR #66 (Agent 2). The adapter's client ZoneId override is a security follow-up for Agent 1; no ShelterPlace interactions are currently authored, so this remains a future integration gate.


## Implementation wave 28 — physical shelter bounds parity

**Date:** 2026-12-28

MapLoader and MapInteractionManifestResolver now independently compare any approved shelter PlacementBounds.CFrame/Size against the actual active-clone ShelterZones BasePart CFrame/Size and compare the marker StructureLimit attribute against the compiled StructureLimit. An unexpected physical StructureLimit when the manifest has none is rejected. This prevents a version-pinned manifest from authorizing a different physical placement region or limit.

The current five map prototypes have no approved PlacementBounds or StructureLimit, so this path remains a future Production gate. Resolver tests now cover mismatched physical bounds and structure limits. Test source has 19 resolver cases; execution remains pending.


## Implementation wave 29 — five-map Obsidian manifest reconciliation

**Date:** 2026-12-28

Re-fetched all five Obsidian map manifests and specifications and reconciled them against the current Afterlife MapManifestCatalog and repository YAML without discarding existing objective, route, fallback or resource-group design detail.

Verified all five:
- Each map specification now records its correct MapId (the prior appended evidence line incorrectly used CinderlineRidge for all five; corrected).
- Exactly eleven current Survivor spawn IDs.
- Exact ResourceNodeIds (7/8/7/7/8); per-node item/region data is present, but ResourceGroupId remains `TBD_OWNER_CROSSWALK`.
- Exact ShelterZone IDs, RegionIds and CandidateAllowedBuildables (2/3/2/2/2).
- Exact Hazard IDs, RegionIds and HazardTypes (2/3/2/2/3).
- Six objective interaction IDs and six objective point IDs per map.
- Exact Threat ability identities and region lists.

The vault compatibility section now accurately distinguishes implementation from consumption: MapLoader recognizes canonical MapIds and enforces MapVersion/version bundles; ObjectiveInteractionAdapter supports trusted objective interaction; EscapeCoordinator handles individual escapes; MapManifestCompiler exists for the Lua catalog; the authored YAML itself is not directly consumed (`yamlManifestConsumedByCompiler=false`).

All five map manifests remain MapVersion=TBD and RuntimeReady=false. This was a source/document parity correction only; no production values, resource-group mappings, quantities/yields, shelter approvals, hazard tuning or Studio verification were invented.


## Implementation wave 30 — Studio streaming and collision audit tools

**Date:** 2026-12-28

Added two read-only Studio validation scripts:
- `studio/ValidateMapStreamingConfiguration.lua` reports Workspace.StreamingEnabled, ModelStreamingBehavior, streaming radii and Persistent model usage. It does not modify Studio-only settings.
- `studio/ValidateMapCollisionAndQueryFlags.lua` audits anchoring, CanCollide/CanTouch/CanQuery, interaction target queryability, active ShelterZones flags, visual decoration flags, server-only volume/resource flags and collision-group usage.

Both scripts are synchronized to the map-content PR #63 and runtime integration PR #79 branches. The Studio README and deficiency report now include both checks. They remain unexecuted because no Roblox Studio integration is connected; the MatchPlace streaming configuration and physical collision matrix are still unverified.


## Implementation wave 31 — GameplayCatalog shelter candidate crosswalk

**Date:** 2026-12-28

MapManifestCompiler now cross-references every ShelterZone CandidateAllowedBuildables entry against `GameplayCatalog.GetBuildableIds(MapId)`. Authoring compilation retains explicit `CandidateBuildableCatalogComplete`, `CandidateBuildableCatalogStatus`, `UnresolvedCandidateBuildables` and `GameplayCatalogStatus` diagnostics. Production requires an approved/runtime-ready/numeric-tuning-approved GameplayCatalog, map-resolved candidate IDs, an approved AllowedBuildables subset, physical PlacementBounds and a positive StructureLimit. Approved IDs outside the candidate list, GameplayCatalog map allowlist or malformed/empty lists fail closed.

Crosswalk result:
- HollowForest: `KIT_NOISE_DECOY` unresolved; catalog has `ITEM_NOISE_DECOY` instead. Naming/identity decision belongs to the GameplayCatalog owner. Other candidates are present but Draft.
- ForgottenValley: all four candidates exist and are map-allowed; all remain Draft/OwnerReviewRequired.
- RookeryFairgrounds: `KIT_CROWD_BARRIER` unregistered; `KIT_EMERGENCY_LIGHT` and `KIT_REINFORCED_SHELTER` map-disallowed.
- AshglassFoundry: `KIT_COOLANT_LINE` and `KIT_WORKLIGHT` unregistered; `KIT_REINFORCED_SHELTER` map-disallowed.
- CinderlineRidge: `KIT_SMOKE_FILTER`, `KIT_WATER_HOSE`, `KIT_EMERGENCY_BEACON` unregistered; `KIT_REINFORCED_SHELTER` map-disallowed.

No GameplayCatalog entries were added or changed by Agent 3. The repository and Obsidian map manifests now record the unresolved candidate IDs and statuses explicitly. No ShelterPlace interaction or approved placement permission has been invented.
