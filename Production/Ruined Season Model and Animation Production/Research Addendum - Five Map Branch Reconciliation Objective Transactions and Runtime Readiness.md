# Research Addendum — Five-Map Branch Reconciliation, Objective Transactions and Runtime Readiness

**Document ID:** RS-RESEARCH-MAP-RUNTIME-004  
**Review date:** 2026-12-27  
**Status:** Cross-repository static branch audit and implementation guidance. No Luau analysis, automated test execution, Studio connection, playtest, publish or deployment is claimed.  
**Scope:** Five-map content manifests, map loading, objective/world interaction, Threat abilities, participant outcomes, and MatchPlace composition.  
**Authority:** Owner-approved five-map scope, current map specifications, current runtime contracts, and source branch evidence. This document does not approve numeric balance, geometry, assets, map readiness or release.

## 1. Executive findings

The five-map integration is further along in draft source branches than a main-only audit shows. The feature branches contain shared five-map identity registries, monster/disaster controller separation, a map-manifest compiler, objective and extraction adapters, threat orchestration, gameplay service foundations and Studio greybox generation/validation tools.

However, these branches are divergent and their work is not merged into main. The newest reviewed source branch keeps all five maps deliberately DesignOnly and RuntimeReady=false. Its production gate is fail-closed. That is correct behavior: the repository contains implementation foundations and authoring prototypes, not five production-ready maps.

Two especially important integration mismatches were found:

1. **Interaction contract mismatch:** TrustedInteractionAdapter:Initialize requires manifest.Interactions, but the current MapManifestCatalog and MapManifestCompiler outputs do not contain an Interactions collection. The adapter's initialization contract therefore cannot be satisfied by the current compiler output without an additional registry or schema/compiler change. The newer MatchService path currently wires an ObjectiveInteractionAdapter; this does not prove the broader trusted interaction contract is composed.
2. **MatchPlace composition gap:** the newest reviewed MatchPlace bootstrap checks the structural readiness gate, then constructs shutdown, durable match backend, player-data, arrival, profile-session and monetization services. It does not construct/inject the full gameplay/results/reward/return service graph or start MatchRuntimeService. A module-presence gate is not a composition root and cannot prove the gameplay lifecycle exists.

The map compiler and source tests are meaningful foundations, but none of the reviewed PR descriptions or source checks establishes that the tests have executed in Studio or that a playable match has been observed.

## 2. Source branch and PR reconciliation

### 2.1 Canonical main remains behind the draft implementation

Static fetches from enginejank-arch/Afterlife on main still show the legacy two-map allowlists in:
- src/server/Services/MapLoader.lua
- src/server/Services/MatchService.lua

The older main-branch MatchPlace bootstrap also lacks the newer full gameplay composition. Do not describe the five-map runtime as merged or live on main.

### 2.2 Relevant implementation branches are divergent

GitHub compare results observed during this audit:

| Game source branch | Compare to main | Status |
|---|---:|---|
| implementation/five-map-runtime-registration | 118 ahead / 6 behind | Diverged |
| implementation/five-map-greybox-authoring | 222 ahead / 6 behind | Diverged |
| codex/rs-five-map-catalog-contract | 217 ahead / 6 behind | Diverged |
| codex/rs-matchplace-five-map-loader-contract | 222 ahead / 6 behind | Diverged |
| codex/rs-enforce-five-map-runtime-readiness | 431 ahead / 6 behind | Diverged |

The latest readiness branch is also divergent from implementation/five-map-greybox-authoring (237 ahead / 28 behind). These are not a clean linear sequence. Do not merge, rebase or cherry-pick a whole branch without first reconciling the dependency stack and preserving newer matchmaking, lobby and shop work.

### 2.3 Relevant draft pull requests

The following open draft PRs were reviewed through their descriptions:
- [PR #14 — Integrate five-map match runtime and threat effects](https://github.com/enginejank-arch/Afterlife/pull/14)
- [PR #16 — Five-map greybox authoring workflow](https://github.com/enginejank-arch/Afterlife/pull/16)
- [PR #21 — Author all five V1 map manifests](https://github.com/enginejank-arch/Afterlife/pull/21)
- [PR #24 — Canonical five-map controller and spawn contracts](https://github.com/enginejank-arch/Afterlife/pull/24)
- [PR #34 — Map manifest compiler](https://github.com/enginejank-arch/Afterlife/pull/34)
- [PR #35 — Gate map loading on production manifest compilation](https://github.com/enginejank-arch/Afterlife/pull/35)
- [PR #40 — Five-map Threat ability catalog and orchestration](https://github.com/enginejank-arch/Afterlife/pull/40)
- [PR #46 — MatchPlace policy and recovery module gate](https://github.com/enginejank-arch/Afterlife/pull/46)
- [PR #50 — MatchPlace P0 composition and lifecycle contract](https://github.com/enginejank-arch/Afterlife/pull/50)
- [PR #53 — Require all five maps to be runtime-ready](https://github.com/enginejank-arch/Afterlife/pull/53)

PR descriptions say that tests are authored/registered, not executed in Roblox Studio. Several PRs are stacked on parent PRs; PR #53 explicitly says it must be integrated in stack order and is not independently launch-ready. Treat these as review evidence and source proposals, not merged product state.

## 3. Five-map registry and production-readiness gates

The latest reviewed codex/rs-enforce-five-map-runtime-readiness source includes all five canonical IDs in MapCatalog.lua:

- HollowForest — Warden — EmbodiedHunter.
- RookeryFairgrounds — Bellman — EmbodiedHunter.
- AshglassFoundry — Breaker — EmbodiedHunter.
- ForgottenValley — Tempest — EnvironmentController.
- CinderlineRidge — Wildfire — EnvironmentController.

The catalog correctly separates:
- Pillar: Monster or Disaster;
- SurvivalPillar: MonsterSurvival or DisasterSurvival;
- ControllerMode: EmbodiedHunter or EnvironmentController.

All five currently remain:
- RuntimeReady=false;
- ManifestStatus=DesignOnly;
- MapVersion=TBD;
- all eight remaining version bundle fields are TBD.

The immutable version bundle covers:
- ContentRevision;
- ObjectiveGraphVersion;
- ItemCatalogVersion;
- ResourceNodeSetVersion;
- RecipeCatalogVersion;
- ShelterRegionSetVersion;
- ThreatAbilityCatalogVersion;
- AccessibilityProfileVersion;
- plus MapVersion.

MapCatalog.IsRuntimeReady requires the readiness flag and every version-bundle field to be a non-empty, non-TBD string. MapManifestCompiler separately requires an Approved manifest, RuntimeReady=true, NumericTuningApproved=true, matching MapVersion and a complete version bundle for Production compilation.

**Disposition:** no map can currently pass the production-ready gate. Do not put provisional values in the registry to make the gate green. Version values must identify approved, reviewed content and compatible runtime dependencies.

## 4. Map loader and template contract

The newest MapLoader requires:
- a server-owned template in ServerStorage.RuinedSeasonMaps/{MapId};
- a non-prototype map model;
- exact MapVersion and all version-bundle attributes;
- exactly 11 distinct direct BasePart Survivor spawn markers;
- ObjectiveDefinitions, ObjectivePoints, ExtractionPoints, ResourceSpawns, ShelterZones, a non-empty HazardZones folder and ThreatAbilityDefinitions;
- Monster maps: one ThreatSpawn BasePart, no ControllerAnchor;
- Disaster maps: one ControllerAnchor BasePart, no ThreatSpawn.

It compiles the manifest for Production before it accepts the map. On clone, it removes server-only marker/definition folders from the replicated world and retains their references in server-side map context.

This validates the separation between physical Threat movement and command-only environmental control. It also means the template generator, manifest, server MapData and runtime services must agree on every marker/folder name and version attribute.

### 4.1 Spawn candidate versus spawn marker distinction

The source manifests currently expose two SurvivorSpawnCandidates identifiers per map, while the production template contract requires 11 uniquely named physical Survivor spawn markers.

These fields may represent different things:
- candidate IDs: alternative safe start locations from which the server chooses one;
- spawn marker set: the 11 simultaneous roster positions needed for a match with 11 Survivors.

Do not rename one to the other or assume two candidate IDs satisfy the 11-position contract. The authoring contract must define both sets, their selection semantics and how the chosen start area maps to a collision-safe spawn cluster.

## 5. Objective graphs — cross-referenced critical paths

The map specifications and current code-projected manifests agree on the required objective identities and dependency intent at static source level.

| Map | Required path | Final readiness node |
|---|---|---|
| Hollow Forest | HF_DISCOVER_ACCESS → HF_RESTORE_FACILITY → HF_PREPARE_EXTRACTION → HF_ACTIVATE_EXTRACTION | HF_FINAL_ESCAPE |
| Rookery Fairgrounds | RF_FIND_MAINTENANCE_ACCESS → RF_RESTORE_FAIR_POWER → RF_RELEASE_PERIMETER_GATE → RF_ACTIVATE_RESCUE_SIGNAL | RF_EXTRACTION_READY |
| Ashglass Foundry | AF_LOCATE_CONTROL_STATION then parallel branches AF_STABILIZE_FURNACE and AF_CLEAR_SHIPPING_ROUTE; both lead to AF_RELEASE_SHIPPING_GATE | AF_EXTRACTION_READY |
| Forgotten Valley | FV_RESTORE_POWER → FV_RESTORE_COMMS in parallel with FV_CLEAR_EVAC_ROUTE; both feed FV_STAGE_EVACUATION | FV_FINAL_EVAC |
| Cinderline Ridge | CR_RESTORE_WATER_PUMP → CR_ESTABLISH_FIREBREAK in parallel with CR_CLEAR_RIDGE_ROUTE; both feed CR_SIGNAL_EVACUATION | CR_EXTRACTION_READY |

All required nodes in the code projection currently use RequiredPlayers=1. Optional nodes are not dependencies of required nodes. The compiler validates:
- objective identity and unique IDs;
- recognized objective types;
- exactly one terminal FinalEscape node;
- no required-to-optional dependency;
- no dependency cycles;
- valid dependency references;
- required-player and progress constraints;
- final readiness remains separate from individual escape.

Important semantic distinction: the source ObjectiveService uses RequiredPlayers as **distinct contributors over the objective lifetime**, not simultaneous contributors. The V1 minimum of one Survivor must be able to complete every required branch sequentially. A future co-op interpretation cannot silently turn a task into a two-player simultaneous gate.

### 5.1 Extraction is not a normal objective interaction

The ObjectiveService prevents regular progress updates to a FinalEscape objective and returns DedicatedEscapePathRequired. EscapeCoordinator separately checks:
- participant role and match phase;
- extraction readiness;
- registered extraction marker availability;
- live character/root;
- range and line of sight;
- per-player marker cooldown;
- idempotent participant escape state.

This is the correct architectural separation to preserve. A team-level readiness event must not mark every Survivor as escaped. Each Survivor's escape is an individual server-owned participant transition.

## 6. Interaction pipeline — confirmed contract gap

The latest source contains multiple interaction layers:
- ObjectiveInteractionAdapter binds objective-point prompts to ObjectiveService progress and deliberately excludes FinalEscape.
- TrustedInteractionAdapter is a broader stable-target intent router for objectives, resources, crafting, shelter placement, repair and related operations.
- ResourceService, CraftingService, InventoryService and ShelterService expose server-owned operations and operation/status snapshots.

The broad TrustedInteractionAdapter expects manifest.Interactions during initialization. It registers each interaction's stable target ID, intent type, server Instance, objective/resource/recipe/buildable reference, allowed phases/roles, maximum distance and cooldown. It also validates instance ancestry, range, line of sight, match/map version, roster, phase, role, rate policy, idempotency and supported intent routing.

**But current MapManifestCatalog and MapManifestCompiler do not emit an Interactions field.** The compiler currently emits Objectives, HazardZones, Resources, ShelterZones, ThreatAbilities, ProtectedVolumes, Regions and map identity/version data. No interaction registry is present in that compiled output.

The newest reviewed MatchService path calls ObjectiveInteractionAdapter; it does not visibly inject the broad TrustedInteractionAdapter in the same initialization sequence. The structural startup gate lists both module names, but that is not evidence both are constructed or used.

### Required resolution

Choose and document one unambiguous composition contract:
1. Extend the versioned map manifest schema/compiler with an explicit Interactions array/table and typed interaction references; validate IDs, intent kinds, target stable IDs, map ancestry, role/phase allowlists, objective/resource/recipe/buildable references, cooldown/range constraints and completeness; or
2. Keep interaction definitions in a separately versioned InteractionCatalog and pass it explicitly to TrustedInteractionAdapter, with a compiler/reference check tying it to the same MapId/MapVersion.

Do not infer an interaction from an arbitrary prompt name. Do not rely on client Instance references. Keep server validation for player identity, distance, line of sight, phase, role, cooldown and rate limit. Reconcile the broad adapter with the existing ObjectiveInteractionAdapter to avoid two sources of truth for objective prompts.

## 7. Resource, inventory, crafting and shelter contracts

The latest source contains modules for inventory transactions, resource collection, crafting, shelter placement/repair and shelter damage integration. Their presence is not equivalent to per-map completeness.

### Confirmed incomplete seam

ResourceService.ApplyPhaseModifier currently returns false, "PhaseModifiersNotConfigured". Any system or design that expects phase-based resource yield/availability changes must not treat that behavior as implemented. Either:
- remove phase modifiers from the V1 runtime contract until needed; or
- implement and test the versioned phase modifier catalog before a map can claim that dependency.

### Required transaction properties

For each resource collection, craft, placement, repair and item-use path:
- stable request ID and stable server OperationId;
- payload fingerprint and idempotency handling;
- server-authoritative eligibility, phase, range, station and ownership validation;
- reservation/commit/cancel semantics where an operation spans multiple steps;
- status reconciliation after timeout/disconnect/duplicate request;
- bounded per-player/per-match operation ledgers with observable exhaustion behavior;
- rollback or explicit Pending state when the outcome is uncertain;
- no client-authored quantities, item grants, inventory deltas, health, damage, placement transform or objective completion.

Map-specific resource nodes must be cross-checked against shared ItemId definitions, recipes, output quantities, inventory capacity and alternate sources. A visually present cache is not proof that its resource node is registered or reachable.

For shelters, test legal placement volumes, region boundaries, collision overlap, material costs, reservation expiry, cancellation, repair, damage-source allowlists, destruction cleanup and protection snapshots. A shelter must not permanently seal required objective or evacuation routes.

## 8. Threat ability orchestration and map parity

The source ThreatAbilityCatalog claims 21 ability identifiers across the five maps:
- Warden: Scent Trace, Predator's Pounce, Root Snare, Echo Howl, Shadow Step.
- Tempest: Pressure Front, Flash Flood, Grid Blackout, Structural Shock.
- Bellman: Tolling Bell, Mirror Lure, Ride Reversal, Showtime.
- Breaker: Grounding Blow, Ripper Charge, Forge Lock, Tempered Hide.
- Wildfire: Wind Shift, Spot Fire, Smoke Surge, Falling Timber.

ThreatService separates ability identity/request orchestration from the concrete effect executor. It validates map/archetype/controller identity, controller roster count, role, activation phase, phase revision, manifest allowlist and client request idempotency. It issues server-generated AbilityRequestId and EffectId, then orchestrates reservation, telegraph, effect commit and uncertain-outcome recovery using the same EffectId.

### Production blockers

- ThreatAbilityCatalog definitions remain DesignOnly and NumericTuningApproved=false.
- Cooldown, range, resource costs, warning duration, active duration, animation, audio, VFX, accessibility and concurrency profiles remain TBD.
- ThreatService requires an injected AbilityRuntime contract with validation/reservation, telegraph, effect commit, reservation release and effect-status reconciliation methods. The concrete production runtime and complete composition remain outstanding.
- A client request is intent only; the server owns legality, telegraph timing, cost, effect and outcome.
- The command UI cannot present stale ability readiness/cooldowns as authoritative; it must render server snapshots and operation states.

Environmental Threats remain command-only EnvironmentController roles, not monster avatars. The controller experience needs a deliberate staging/camera/command-deck policy, safe region selection, ability previews, cost and cooldown visibility, telegraph timing, pending/rejected feedback, and accessible keyboard/gamepad/touch controls. The rudimentary ThreatController.client.lua from the older feature branch is not proof of a complete polished controller UI.

## 9. MatchPlace composition — P0 launch blocker

The latest reviewed branch has a MatchPlaceReadinessGate with a required-module list of 43 module names. The gate verifies ModuleScript presence and that every map returned by MapCatalog is runtime-ready. PR #53 corrects a previous flaw: the gate must reject both zero ready maps and partial map readiness; all five maps must pass.

This is a useful structural gate, but its test fixtures use fake ModuleScript-like objects and a stub MapCatalog. It tests gate logic, not service construction or gameplay.

### Confirmed bootstrap gap

The current src/match/MatchPlaceBootstrap.server.lua in the newest reviewed source branch:
- validates configuration and target PlaceId/reserved-server context;
- checks MatchPlaceReadinessGate;
- creates ShutdownCoordinator;
- constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService;
- starts profile sessions, monetization and arrival.

The inspected bootstrap does **not** construct and wire the full graph required for an active match, including the MapLoader, MapHazardService, WildfireSpreadService, ObjectiveService, RoleService, ThreatService, CombatService, SurvivorStateService, ResourceService, InventoryService, CraftingService, ShelterService, interaction adapters, EscapeCoordinator, RewardPolicy/RewardService, MatchResultsService, ReturnToHubCoordinator, MatchService and MatchRuntimeService.

PR #46's own description also identifies the missing MatchRuntimeService/gameplay/results/reward/return composition as a remaining P0 gap. PR #50 defines a P0 composition contract, but the inspected bootstrap source is not yet the completed graph.

### Required composition-root contract

Codex must deliver one explicit composition root that:
1. Instantiates each service once with its declared owner/dependencies.
2. Wires the exact same instances into downstream services; no duplicate stores or hidden service construction.
3. Initializes the server-owned map context and compiles the exact pinned MapId/MapVersion before gameplay.
4. Initializes inventory/resource/crafting/shelter and the interaction adapter graph in dependency order.
5. Initializes role assignment, participant states, combat, monster/disaster controllers and hazard runtime.
6. Connects objective, escape, combat, hazard, participant, disconnect and phase events to match outcome evaluation.
7. Constructs MatchService and MatchRuntimeService and connects durable match admission + profile readiness to exactly one match start attempt.
8. Registers all PlayerRemoving, character, reconnect and BindToClose handlers exactly once.
9. Cleans up initialized services in reverse dependency order, including partial-start failure and timeout.
10. Produces a safe readiness report with missing module, missing configuration, manifest mismatch, runtime unavailable and data-store unavailable states distinguished.

The readiness gate must check both structural module presence and an explicit composition report. A set of 43 existing ModuleScripts is not a running match.

### Configuration blockers

The inspected MultiplayerConfig has LobbyPlaceId=0 and MatchPlaceId=0 as explicit invalid sentinels until actual published place IDs are supplied. Its validation/startup path rejects these placeholders. Other values (readiness policy status, timings, invite TTL, shutdown window, matchmaking/recovery intervals, reward and retry settings) are provisional or require owner-approved configuration. Do not invent production IDs or silently use defaults.

## 10. Client UI/HUD and accessibility handoff

The vault's client architecture and screen-by-screen UX requirements remain the authority for screen states. PR #12 defines the client architecture; PR #13 adds a draft lobby production composition and shop bridge. Its own description says tests are authored, not executed, and that controller input/device, crowd, Studio runtime and end-to-end flows remain unverified.

Map and match UI requirements must consume safe snapshots, not internal service tables:
- bind UI to MatchId, MapId, MapVersion, PhaseRevision and domain revision;
- reject stale snapshots and duplicate pending operations;
- distinguish Accepted, Pending, Succeeded, Rejected, Conflict and Unavailable;
- never show objective completion, extraction, reward receipt or purchase success on button press alone;
- maintain clear loading, empty, reconnect, retry, error and disabled states;
- keep role-specific information private and avoid leaking hidden positions/state;
- preserve icon + label + shape semantics; color alone is insufficient;
- respect TopbarInset/safe areas, thumb-size touch targets and gamepad focus navigation;
- provide text scaling, captions, reduced motion/shake, contrast, non-color cues and audio alternatives;
- verify HUD and interactables under partial streaming, low frame rate, high latency and respawn.

The current repository does not prove that the full match HUD, inventory/crafting/shelter panels, objective board, role reveal, controller command deck or accessibility settings are integrated into the production MatchPlace Rojo mapping. The Waiting Room/lobby UI is a separate workstream from the MatchPlace HUD.

Use current Roblox Input Action System guidance for cross-platform binding rather than hard-coding a keyboard-only control path. Use GuiService safe area / selection behavior for top-bar insets and gamepad navigation; verify on devices.

## 11. Required test and evidence matrix

| Gate | Minimum evidence | Current status |
|---|---|---|
| Five-map identity | MapCatalog/manifest/compiler parity test for exactly five IDs | Source tests authored; not run here |
| Production version bundle | All 9 version values approved and match template, manifest and catalog | All TBD; blocked |
| Template contract | 11 unique Survivor spawns; correct controller marker model; every required folder/point resolves | Contract tests authored; no production templates |
| Objective graph | Solo path for all required nodes; optional nodes never gate; no cycles | Compiler validates structure; 1v1 test not executed |
| Interaction registry | Every objective/resource/craft/build/repair/extraction target binds stable ID and trusted server adapter | Interactions table mismatch; unresolved |
| Resource/economy | Reachable deterministic source, alternate supply, correct item/recipe and inventory limits | Definitions are placeholders/design only; phase modifier stub |
| Threat abilities | 21 identity entries; concrete AbilityRuntime; numeric tuning approved; warning/counterplay, recovery and interruption tests | Orchestration source exists; runtime/tuning unresolved |
| Participant/combat | Downed/revive/eliminate/disconnect/rejoin states resolve consistently | Service foundations and tests authored; composition/test execution absent |
| Individual extraction | readiness separate from each player's Escaped state; 1v1 and multi-survivor paths | Coordinator source exists; runtime integration unverified |
| MatchPlace composition | exactly one service graph and one MatchRuntimeService start; partial-start cleanup | Not composed in inspected bootstrap |
| All-five release gate | Five production manifests/templates pass, not one-map partial rollout | Correct fail-closed gate; all five currently false |
| Client HUD/input | keyboard, gamepad, touch, safe area, focus, accessibility, reconnect and stale snapshots | Architecture/specification; runtime evidence absent |
| Performance | MicroProfiler frame-time captures on low/mid/high device tiers | No captures or Studio stress run |
| Real match | 1v1 minimum and full 12-player test across all five maps | Not executed |

For any test report, preserve commit SHA, branch, Rojo project mapping, test runner/version, place ID, map/template version, manifest version, roster size, device/input mode, network conditions and output artifact. Mark tests as authored, executed, passed or owner accepted distinctly.

## 12. Codex execution protocol

Before touching source:
1. List all repository branches and pull requests; identify the intended integration target and base SHA.
2. Fetch canonical main and all candidate branch heads; create a branch ancestry/changed-file map.
3. Reconcile PR dependency stack. Do not take all 431-ahead changes wholesale or overwrite the shop, lobby, matchmaking and party work.
4. Read this addendum, the map specs, MapLoader API Contract, MapTemplateAuthoringContract, readiness/status PRs, current MatchPlace bootstrap and source tests.
5. Produce a service construction/dependency graph and a missing-interface report.
6. Resolve the Interactions schema mismatch and spawn candidate versus 11 direct marker semantics before generating more map content.
7. Prove one map contract end-to-end in an isolated test fixture, but do not mark that map RuntimeReady until all actual production gates are closed.
8. Implement composition as one cohesive, reviewable integration change; serialize edits to shared bootstrap/catalog files.
9. Run Luau analysis, deterministic tests, Studio structural validation and actual playtests. Record exact results and repair failures before proceeding.
10. Never convert authored tests, a branch comparison, a successful tool call or a generated greybox into evidence of production readiness.

## 13. Official Roblox technical references

- Client-server boundary security and remote validation: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Pathfinding and blocked path recovery: https://create.roblox.com/docs/characters/pathfinding
- Remote events: https://create.roblox.com/docs/scripting/events/remote
- Proximity prompt security and behavior: https://create.roblox.com/docs/ui/proximity-prompts
- Input Action System / cross-platform input: https://create.roblox.com/docs/input
- GuiService safe areas and gamepad selection: https://create.roblox.com/docs/reference/engine/classes/GuiService
- MicroProfiler and frame-time diagnosis: https://create.roblox.com/docs/performance-optimization/microprofiler
- CollectionService tags and streaming behavior: https://create.roblox.com/docs/reference/engine/classes/CollectionService
- Data-store purchase receipt pattern: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

## 14. Vault and source cross-references

Vault:
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Design/Maps/01 - Hollow Forest Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/02 - Forgotten Valley Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/03 - Rookery Fairgrounds Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/04 - Ashglass Foundry Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/05 - Cinderline Ridge Map Specification]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]
- [[API Contracts/MapLoader - API Contract]]
- [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]]
- [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Registration Implementation Log]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Research/60 - AFTERLIFE Client Experience Architecture and Accessibility Design]]
- [[Research/95 - AFTERLIFE Screen-by-Screen Client UX State Dependencies and Asset Requirements]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Runtime Contracts Streaming and Navigation]]

Game source:
- https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MapLoader.lua
- https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchService.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MapCatalog.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MapManifestCatalog.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MapManifestCompiler.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MatchPlaceReadinessGate.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/match/MatchPlaceBootstrap.server.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/TrustedInteractionAdapter.lua
- https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/ThreatService.lua

## 15. Current disposition

- Five-map scope and pairings: confirmed in canonical vault.
- Five-map registries/controllers: present in draft game branches; not merged to main.
- All five production map readiness flags: false.
- All map version bundle values: TBD.
- Greybox generator/validator: source tools in draft branches; no Studio run or physical walkability evidence.
- Objective graph parity: static identities/dependencies cross-referenced; no live 1v1 proof.
- Trusted interaction registry: current compiled manifest omits required Interactions; contract reconciliation required.
- Phase-based resource modifier: stubbed; not operational.
- Threat ability catalog: 21 identities present; all numeric tuning DesignOnly; concrete AbilityRuntime required.
- MatchPlace readiness gate: checks required ModuleScript presence and all-five map readiness; tests authored, not run.
- MatchPlace gameplay service composition: not present in inspected bootstrap.
- MatchPlace place IDs: zero sentinels; live place configuration not approved.
- Client lobby/UI work: draft PRs; no complete MatchPlace HUD/input/accessibility proof.
- Studio/automated test/multiplayer/performance verification: not performed in this pass.
- Release acceptance: not granted by this research.


## MatchPlace ownership and event-ordering deep dive

For the detailed constructor graph, legacy-versus-canonical participant authority, competing Threat orchestration paths, objective schema/compiler/runtime mismatch, BindableEvent subscription order, PlayerAdded handling, and one-owner shutdown requirements, see [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]. The current objective manifest has RequiredObjective/OptionalObjective types while ObjectiveService accepts Primary/Secondary/Preparation/FinalEscape/Threat and reads a separate template folder; this requires explicit schema projection and parity validation.