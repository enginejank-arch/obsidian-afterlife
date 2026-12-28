# Ruined Season — Five-Map Code PR Stack and Source Reconciliation

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Scope:** Actual Roblox code repository branch/PR reconciliation for map authoring, manifest compiler, loader/controller mode, objectives, Survivor state, combat, Threat abilities and MatchPlace composition  
**Status:** Static GitHub source/PR audit; no merge, Studio execution, tests or deployment performed  
**Vault authority:** Obsidian is canonical design/research. Game repository remains `enginejank-arch/Afterlife`.

## 1. Executive summary

There is meaningful new implementation work beyond the original five-map registration branch. The current GitHub state contains:
- a Studio-only five-map greybox generator and structural validator;
- five design-only manifest files with eleven Survivor spawn IDs apiece;
- an asset-free prototype visual dressing script;
- source changes for a mode-aware MapLoader that distinguishes embodied hunters from environment controllers;
- a typed, fail-closed MapManifestCompiler;
- five-map catalog/identity parity validation;
- a per-user SurvivorStateService, CombatService foundations and a 21-ability Threat catalog/orchestration branch;
- inventory/resource/crafting/shelter/trusted-interaction ports;
- result/reward/return service ports; and
- a MatchPlace readiness gate and later composition lifecycle contract.

However, the implementation remains split among multiple open/draft PR lineages. The maps remain DesignOnly/RuntimeReady=false, the current source MapCatalog has no RuntimeReady map, and no Studio run or physical traversal evidence was found. The full MatchPlace composition root is still an identified gap.

**Do not describe the five maps as implemented or playable.** Describe the state as source work authored in draft branches, fail-closed and awaiting reconciliation/integration plus Studio verification.

## 2. Draft PR stack map

All PRs below were open/draft at inspection. Branch ancestry matters; a matching filename or similar code does not mean two branches are integrated.

| PR | Head branch | Base | Main scope | State / boundary |
|---|---|---|---|---|
| [#16 — greybox authoring](https://github.com/enginejank-arch/Afterlife/pull/16) | `implementation/five-map-greybox-authoring` | `codex/rs-od065-queue-shop-integration-v3` | Studio greybox generator, structural validator, authoring contract and review checklist | Draft; scripts must be manually run in Studio; no physical review |
| [#21 — five-map manifests](https://github.com/enginejank-arch/Afterlife/pull/21) | `codex/rs-three-map-manifest-authoring` | #16 head | 5 map YAML files, 11 spawn IDs/map, 3-map experience dossiers, asset-free visual pass and Strategic Command Deck proposal | Draft; manifests design-only; visual pass prototype |
| [#33 — identity parity](https://github.com/enginejank-arch/Afterlife/pull/33) | `codex/rs-map-manifest-identity-parity` | #21 head | Canonical Pillar/SurvivalPillar/ControllerMode parity between code MapManifestCatalog and MapCatalog | Draft; tests registered, not run |
| [#34 — compiler](https://github.com/enginejank-arch/Afterlife/pull/34) | `codex/rs-map-manifest-compiler` | #33 head | Deterministic typed manifest compiler over Luau MapManifestCatalog; authoring compile + fail-closed production gate | Draft; production compile remains blocked |
| [#17 — MatchPlace readiness](https://github.com/enginejank-arch/Afterlife/pull/17) | `codex/rs-matchplace-runtime-composition` | `codex/rs-party-queue-admission` | Structural readiness gate, map admission fail-closed and module prerequisites | Draft; does not compose gameplay runtime |
| [#24 — loader contract](https://github.com/enginejank-arch/Afterlife/pull/24) | `codex/rs-matchplace-five-map-loader-contract` | #17 head | 11 distinct spawns, controller-mode marker contract, full version bundle check, controller anchor in MapData | Draft; no Studio test |
| [#25 — gameplay transactions](https://github.com/enginejank-arch/Afterlife/pull/25) | `codex/rs-matchplace-gameplay-transaction-port` | #24 head | Inventory, Resource, Crafting, Shelter, TrustedInteractionAdapter ports | Draft; services not yet constructed/wired; catalogs/tuning remain unresolved |
| [#26 — results/return](https://github.com/enginejank-arch/Afterlife/pull/26) | `codex/rs-matchplace-results-return-port` | #25 head | Results, rewards, return/requeue and persistence service ports | Draft; 16 modules remain absent in the described branch; no runtime composition |
| [#32 — party continuity snapshot](https://github.com/enginejank-arch/Afterlife/pull/32) | `codex/rs-party-continuity-snapshot` | Separate later matchmaking/results base | Party/continuity foundation used by the alternate compiler integration lineage | Draft |
| [#35 — compiler into MatchPlace](https://github.com/enginejank-arch/Afterlife/pull/35) | `codex/rs-matchplace-manifest-compiler-integration` | #32 head | Ports compiler to MatchPlace and requires production compile before MapLoader loads | Draft; fail-closed; not yet a composition root |
| [#36 — Survivor state](https://github.com/enginejank-arch/Afterlife/pull/36) | `codex/rs-survivor-state-service` | #35 head | Canonical 1–11 Survivor states and roster coverage | Draft; tests not executed |
| [#37 — CombatService](https://github.com/enginejank-arch/Afterlife/pull/37) | `codex/rs-combat-service` | #36 head | Server-owned damage/status/down/revive effects and idempotency | Draft; tuning/runtime not verified |
| [#40 — ThreatService](https://github.com/enginejank-arch/Afterlife/pull/40) | `codex/rs-threat-service` | #37 head | 21-ability catalog and authoritative Threat orchestration | Draft; all abilities DesignOnly, injected AbilityRuntime remains missing |
| [#50 — composition contract](https://github.com/enginejank-arch/Afterlife/pull/50) | `codex/rs-matchplace-composition-contract` | Later policy/results stack | P0 MatchPlace service composition/lifecycle contract | Draft documentation only; explicitly not a composition implementation |
| [#51 — admission departure race](https://github.com/enginejank-arch/Afterlife/pull/51) | `codex/rs-match-runtime-admission-race` | #50 head | Departure during match admission and bounded startup retry behavior | Draft; no Studio/Luau checks reported |

### 2.1 Integration rule

There are at least two overlapping loader/compiler histories:
- #17 → #24 has the mode-aware loader and 11-spawn/version-bundle contract.
- #32 → #35 has compiler integration and its current MapLoader source also includes mode-aware ControllerAnchor behavior.

PR #35's MapLoader contains both the controller mode check and the compiler call. It should be evaluated as a candidate integration baseline with the intended current matchmaking/shop/results stack. Do not merge PR #24 and #35 mechanically; compare their head/base diffs and preserve one canonical loader/readiness implementation.

PR #14's older five-map runtime draft is based on main and predates the current shop/queue/continuity branch stack. Do not use it as a drop-in replacement for the newer work.

## 3. Verified current source behaviors

### 3.1 MapCatalog and MapLoader

On the PR #35 integration branch:
- `MapCatalog.lua` registers all five MapIds.
- `ControllerMode` uses `EmbodiedHunter` for Warden/Bellman/Breaker and `EnvironmentController` for Tempest/Wildfire.
- `MapLoader.lua` requires exactly eleven distinct direct Survivor spawn BaseParts.
- Monster maps require `ThreatSpawn` and reject `ControllerAnchor`.
- Disaster maps require `ControllerAnchor` and reject `ThreatSpawn`.
- The loader validates MapVersion plus the complete version bundle.
- The loader rejects `PrototypeOnly=true`.
- It calls `MapManifestCompiler.Compile(mapId, {Purpose="Production"})` before cloning/loading.
- It stores compiled Manifest, ControllerMode, ControllerAnchor and version data in server MapData.
- `SpawnPlayers` physically places the Threat character only for `EmbodiedHunter`; Disaster Controller mode does not teleport a monster character to a ThreatSpawn.

This fixes the universal ThreatSpawn requirement in the older loader snapshot. It does **not** mean controller UI/staging is complete. The ControllerAnchor is retained in server MapData; a separate authorized controller presentation payload and Strategic Command Deck are still needed.

### 3.2 MapManifestCompiler is a typed Luau projection, not a YAML parser

PR #34/#35 add a deterministic MapManifestCompiler that imports `MapManifestCatalog.lua`. It validates:
- exact map identity and controller mode;
- unique/dense IDs and references;
- objective dependency DAG and exactly one terminal FinalEscape;
- required objectives not depending on optional objectives;
- solo-completion constraints;
- hazard/resource/shelter region references;
- controller marker mode (ThreatStartMarker vs ControllerAnchor);
- production status and complete version bundle before RuntimeReady compilation.

**Important:** the compiler compiles a Luau table projection. It does not read the Obsidian YAML files. The YAML and code-side Luau catalog can therefore drift unless a versioned generator/parity tool or strict source comparison is implemented and tested. PR #33 adds identity parity; that is not full field-level YAML projection parity.

The production compile intentionally fails closed while manifests remain DesignOnly, MapVersion/catalog bundle values are TBD, or numeric tuning is unapproved.

### 3.3 ObjectiveService already contains per-user escape records on the newer branch

The PR #21/PR #35 ObjectiveService source:
- initializes for `MapCatalog.IsSupportedMap(mapId)`, not a fixed two-map allowlist;
- creates `EscapedUserIds` and `EscapeOperationIds`;
- exposes `MarkEscaped(matchId, userId, escapeOperationId)`;
- validates roster membership and ExtractionReady;
- rejects operation-ID reuse for a different user;
- records the UserId once and reports EscapedUserIds/EscapedCount;
- sets a match-level FinalEscapeComplete only when escaped count reaches the full SurvivorCount.

Therefore, the earlier two-map/absence-of-user-ledger statement is a stale older-source snapshot, not the only current source state. This is still not proof that SurvivorStateService and ObjectiveService have been composed into one canonical runtime owner. PR #36 introduces canonical participant states; #50 says the full composition root remains outstanding.

### 3.4 Threat/controller work

PR #40 defines all 21 map ability IDs and adds ThreatService orchestration:
- exact map/archetype/controller validation;
- role, phase and phase-revision fences;
- request idempotency and server-issued AbilityRequestId/EffectId;
- validation/reservation → telegraph → effect commit → recovery orchestration.

All ability definitions remain DesignOnly/NumericTuningApproved=false. Cooldown, range, costs, concurrency, warning duration, damage/effect magnitude, animation, audio and VFX profiles remain unresolved. ThreatService requires an injected AbilityRuntime for actual effects. No ability is proven playable.

### 3.5 Transaction/runtime composition

PR #25 ports InventoryService, ResourceService, CraftingService, ShelterService and TrustedInteractionAdapter. Its body explicitly says these are not yet constructed/wired by MatchPlace composition; catalogs, quantities, resource respawn and shelter values remain unresolved.

PR #26 ports results, reward, return and requeue services, but lists missing readiness dependencies. PR #50 adds a composition contract only and explicitly does not implement the root. PR #51 fixes match admission departure/race handling in a later draft stack.

The current MatchPlace bootstrap branch applies a structural gate and fail-closed startup. It does not yet prove a fully constructed gameplay runtime or a successful live match.

## 4. Studio prototype boundaries

PR #16/#21 include:
- `studio/BuildFiveMapGreyboxes.lua`: creates `Workspace/AfterlifeGreyboxMaps` with anchored placeholder geometry, floor tiles, route corridors, landmarks, markers and state folders. It does not write production ServerStorage templates.
- `studio/ValidateFiveMapGreyboxes.lua`: validates folder presence, IDs, abstract route metadata connectivity, objective DAG, ability IDs, spawn count and marker metadata. It explicitly does not validate physical traversal, collision/fairness, accessibility, performance, final geometry or runtime readiness.
- `studio/BuildFiveMapVisualPass.lua`: adds deterministic asset-free non-colliding visual dressing. It is not a final asset pack.
- `Design/DisasterControllerStrategicCommandDeckProposal.md`: proposes the command-only controller interface and bounded map camera. It is not implemented client UI.

No Studio execution, map visual inspection, physical traversal, full-roster test or multiplayer playtest was reported by these PR descriptions.

## 5. Map source consistency issues

1. **Spawn marker names:** older map specs use named A/B candidates. PR #21 manifest/generator uses numbered `*_SURVIVOR_SPAWN_01..11`. A versioned migration is required.
2. **Spawn assignment:** PR #35 MapLoader sorts markers by name and pairs sorted users to the first N markers. One Survivor always receives `01`. Add a reproducible server-seeded spawn plan for 1v1 rotation/coverage.
3. **Spawn geometry:** the current greybox generator places all eleven spawn markers in the first region using a shared ring of provisional offsets. This is not proven safe or fair; validate all eleven independently and simultaneously.
4. **Item/catalog namespace:** code manifests use `MAT_*`, `SUPPLY_*`, `TOOL_*` and `KIT_*`, while the vault catalog uses `ITEM_*`, `KitItemId`, `BuildableId` and `RecipeId`. Add explicit field/ID crosswalk and parity tests; do not conflate a placeable kit item with the resulting world structure.
5. **Disaster controller presentation:** ControllerAnchor is not a player spawn. The command deck proposal specifies bounded camera, region board and ability console. No client implementation has been verified.
6. **Rookery Showtime:** the richer map dossier defines Showtime as a time-bounded reveal/engagement window with conspicuous start/end. The earlier vault blueprint described it as a committed short-range rush. Align the design to the existing dossier/catalog; do not add a rush attack unless separately approved.

## 6. Current status and Codex acceptance

### Design/source work present in draft branches
- five MapIds and role/controller-mode identity;
- eleven spawn marker IDs per map;
- design-only manifests and a typed Luau compiler;
- greybox generator, structural validator and asset-free visual pass;
- mode-aware loader and ControllerAnchor data path;
- per-user escape ledger in ObjectiveService;
- SurvivorStateService, CombatService and ThreatService source branches;
- transaction service ports and MatchPlace readiness/composition contracts.

### Evidence-dependent / not complete
- merge/rebase to one intended current source branch;
- YAML-to-Luau projection generation/parity for every field;
- approved MapVersion and all catalog version values;
- item/kit/buildable/recipe crosswalk;
- 11-spawn assignment rotation and physical spawn review;
- final map geometry, collision, traversal and hazard/state synchronization;
- Disaster Controller Strategic Command Deck implementation and teardown;
- complete MatchPlace runtime composition;
- actual inventory/resource/shelter/ability runtimes and policies;
- tests executed in Studio, Luau static analysis and multiplayer coverage;
- physical 1v1 and 1v11 playtest, device performance and asset provenance approval.

**Codex instruction:** use the linked PR stacks as source evidence, not implicit merge authorization. Re-fetch the current PR head and base SHAs; select one integration lineage; write a source-to-requirement diff; reconcile every conflict; then execute tests in the actual Roblox Studio workspace. Never turn "present in an open PR" into "implemented on the active production branch."

## 7. Related vault authorities

- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]


## 8. Further cross-reference corrections — map experience and player-facing controller

### Rookery Fairgrounds — Showtime and Mirror Lure

The newer game-repository dossier `Design/Maps/ThreeMapExperienceDossiers.md` (PR #21 branch) defines Showtime as a time-bounded reveal/engagement window with a conspicuous start and end. It does not prescribe a committed rush. The earlier vault blueprint's "committed short-range rush" therefore over-specifies the ability and risks inventing a new attack.

Until the owner approves a separate attack concept, use the dossier-level behavior:
- a short, bounded reveal/engagement state;
- distinct activation and end cues;
- no disabling of Survivor controls or trusted UI;
- counterplay through route choice, cover and timing;
- exact reveal semantics, private-information scope and duration remain part of the ThreatAbilityCatalog approval.

Mirror Lure may use a brief distorted/decoy reflection or attraction cue. Its signature must never impersonate an actual teammate identity, authoritative Survivor marker, objective marker or trusted system warning. A false silhouette can be an authored visual illusion only if it is explicitly labeled by a consistent verification signature and cannot create a replicated player identity.

### Disaster Controller strategic presentation

The PR #21 proposal `Design/DisasterControllerStrategicCommandDeckProposal.md` remains the current design input for Tempest/Wildfire presentation. It calls for a command-only role, bounded strategic camera, server-provided region/ability cards and client requests containing AbilityId + RegionId + RequestId only. It forbids arbitrary world coordinates and client-side hazard mutation.

PR #35's server MapLoader retains ControllerAnchor in server MapData but does not teleport an embodied Threat character for EnvironmentalController maps. That is the correct role separation, but does not itself implement the client command deck or the private presentation payload. The controller-facing UI and teardown/reconnect lifecycle remain release blockers.

## 9. Evidence semantics for future status updates

Use these terms consistently:
- **Source present:** a module/script/manifest exists on a named branch or PR.
- **Draft PR authored:** changes exist on an open PR branch; they are not integrated into the selected production branch.
- **Static contract checked:** code/document fields were inspected without running the game.
- **Test authored/registered:** a test file is present in the branch; it has not necessarily executed.
- **Studio-generated prototype:** only after the generator is actually run in Studio and output is inspected.
- **Physically traversed:** only after a person walks the route with the actual rig in Studio.
- **Runtime-tested:** only after a recorded Studio/server-client test run.
- **RuntimeReady:** only after the approved map manifest, content/version bundle, assets, required services, automated checks and Studio evidence satisfy the release gate.

No open PR, source file, or structural validator alone proves a map is playable.


## 10. Disaster Controller source implementation detail — PR #40 branch

Further inspection of `src/server/Services/DisasterControllerService.lua` on `codex/rs-threat-service` returned blob SHA `3143a011ce6ff9b1eec694ce6f8a2d960fd69def`.

The inspected implementation:
- creates reliable RemoteEvents `RuinedSeasonDisasterAbilityRequest` and `RuinedSeasonDisasterAbilityResult`;
- accepts client intent as AbilityId, RegionId and RequestId only;
- validates active Player, assigned Threat role, map-specific ThreatRole, current MatchId/MapId, allowed match phase, known AbilityId and allowed RegionId;
- validates the target region exists in server MapContext;
- applies additional fuel/firebreak/fuel-consumed checks for Wildfire Spot Fire;
- uses a request ledger keyed by MatchId/UserId/RequestId; same payload returns the previous result and a changed AbilityId/RegionId payload conflicts;
- checks per-ability cooldown;
- emits a Warning hazard via MapHazardService where WarningSeconds > 0, then rechecks match phase before creating the Active effect;
- returns Accepted first, then Applied or Rejected to the controller.

Related inspected `MapHazardService.lua` blob SHA `191da8e68e68dc662f8a5c933f95da6c02eb8de5` owns region/effect state, version-bound ApplyHazard/ClearHazard, per-region snapshots and local server BindableEvent changes.

**Specific gap:** the inspected DisasterControllerService has no `GetSnapshot` method. Its result RemoteEvent replies to the requester, while MapHazardService.HazardChanged is server-local. The controller UI therefore still needs an authorized initial/snapshot/resync and region-state update adapter for late join/reconnect, missed events and client role context. This is described in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]].

**Additional hardening:** the inspected DisasterControllerService checks a per-ability cooldown and RequestId idempotency, but no explicit global/per-player request-rate limiter is visible in the inspected RequestAbility path. Add bounded request ingress/rate limiting before production. The role/phase/allowed-region checks do not replace transport flood protection.

No client Command Deck was found in the inspected authoring branch client tree (ShopController only). The server service is source present on a draft PR branch; no Studio or multiplayer execution is claimed.


## 11. Catalog and manifest projection parity blocker — 27 December 2026

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]].

A further source comparison found three non-identical representations:
- PR #21 YAML manifests: eleven numbered spawn IDs/map and MAT/SUPPLY/TOOL/KIT item identifiers.
- PR #35 Luau MapManifestCatalog: legacy A/B spawn candidate IDs and ITEM_ resource identifiers.
- canonical vault YAML catalog: separated ItemId, KitItemId, BuildableId and RecipeId namespaces.

The compiler copies a unique, non-empty SurvivorSpawnCandidates array but does not enforce exactly eleven candidates. MapLoader separately enforces eleven template BaseParts, but the inspected path does not compare their name set with the compiled candidate array. This leaves YAML/projection/template marker parity unproven.

The code-side SharedCatalog manifest also has incomplete map-specific definitions relative to the five map YAMLs. Similar KIT_ names cannot be assumed to map to vault KitItemId/BuildableId/RecipeId triples. A versioned source-generation/parity pipeline and typed item crosswalk are now production blockers.


## 12. Threat ability ID parity — 21 of 21 identifiers match

A direct ID comparison between the PR #40 `ThreatAbilityCatalog.lua` and the vault's `Five-Map Interaction and World-State Registry.md` found all 21 current V1 AbilityIds represented on both sides:

- Hollow Forest: HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP.
- Forgotten Valley: FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK.
- Rookery Fairgrounds: RF_TOLLING_BELL, RF_MIRROR_LURE, RF_RIDE_REVERSAL, RF_SHOWTIME.
- Ashglass Foundry: AF_GROUNDING_BLOW, AF_RIPPER_CHARGE, AF_FORGE_LOCK, AF_TEMPERED_HIDE.
- Cinderline Ridge: CR_WIND_SHIFT, CR_SPOT_FIRE, CR_SMOKE_SURGE, CR_FALLING_TIMBER.

This is **identifier parity only**, not full semantic/config parity. The source catalog still labels definitions DesignOnly and NumericTuningApproved=false; actual effect runtime, range, warning/cooldown, costs, concurrency, animation/audio/VFX and acceptance testing remain open. The Rookery Showtime description has been aligned in the vault to the source catalog's localized activity-sector pressure, bounded spotlight/announcer event and cover/silence/leave-area counterplay. Mirror Lure remains a non-damaging bounded decoy presentation with a server-owned lifetime and distinct shimmer/audio tell, not a real player identity.

## 13. Greybox generator/validator source audit

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]]. The current generator misplaces extraction markers in Forgotten Valley and Ashglass Foundry, misplaces Rookery shelter fallback and produces only flat tiles/straight route strips. The validator checks marker counts and abstract BFS but not extraction region identity, exact spawn ID-set parity, resource/shelter folders, prompt usability or physical traversal.
undefined

## 14. Resource/shelter/point projection parity update

The current source audit now includes the full comparison in [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]].

Newly confirmed: the divergence includes resource grouping, resource IDs, item lists, shelter-zone counts/regions and map-specific buildable allowlists, in addition to the 11-spawn and item type mismatch. The Studio generator's hard-coded objectiveRegions table also differs from the game YAML objectivePoints in Rookery/Ashglass/Cinderline. Treat these as separate source projections and require full semantic parity before production compile.
undefined

## 12. Objective graph source-of-truth gap — 27 December 2026

New research [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]] finds the draft compiler checks RequiredPlayers=1, but the runtime ObjectiveService still reads template ObjectiveDefinitions independently. MapLoader stores compiled Manifest plus raw template definition folder without proving exact graph parity. The production integration must bind ObjectiveService to the compiled per-match graph or compare all objective attributes/IDs exactly before use. The YAML's RequiredPlayers is still TBD while the Luau projection hardcodes 1; RequiredProgress=1 is only a greybox placeholder and cannot become production tuning.


## 13. Interaction adapter and objective stage integration correction — 27 December 2026

See:
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]]

Current PR #25/#35 source:
- MatchService injects/initializes the legacy ObjectiveInteractionAdapter.
- TrustedInteractionAdapter exists but is not wired in MatchService/Bootstrap.
- MatchPlaceReadinessGate requires both module names but verifies presence, not the canonical adapter wiring.
- TrustedInteractionAdapter requires manifest.Interactions and AllowRequest/GetMatchContext callbacks not present in the inspected compiler/composition.
- ObjectiveService is a scalar progress counter; no ExpectedStageId/StageOrder owner was found.
- Therefore, the detailed multi-stage registry is not runtime-supported yet.

Codex must select one canonical adapter, compile the point/action/stage manifest, implement the server policy and stage-state owner, and prevent dual-write. The legacy prompt adapter must not be allowed to mutate objectives in parallel with the new trusted transaction path.


## 15. Objective interaction adapter reconciliation — 27 December 2026

Static comparison across PR #25 transaction-port and PR #35 compiler-integration branches confirms:
- Both branches contain `ObjectiveInteractionAdapter.lua` and `TrustedInteractionAdapter.lua`.
- MatchService is wired to `ObjectiveInteractionAdapter`: it receives the dependency, initializes it after map/objective/role/roster setup and destroys it during match cleanup.
- TrustedInteractionAdapter is not constructed or invoked in the inspected MatchService/MatchPlaceBootstrap path.
- MatchPlaceReadinessGate requires both ModuleScript names, but only checks structural presence.
- TrustedInteractionAdapter.Initialize expects `manifest.Interactions`, but the inspected PR #35 MapManifestCompiler does not emit that field.
- TrustedInteractionAdapter requires injected `AllowRequest` and `GetMatchContext` callbacks. No concrete provider/policy implementation was found in the inspected MatchPlace service tree.
- The module stores `RateConfig` but does not use it directly; request ingress/rate enforcement is delegated to AllowRequest. That callback is not currently supplied in the inspected composition.
- The operation ledger key is UserId + RequestId, without MatchId in the key. DestroyMatch clears the target registry but not operations/lastAction; if adapter instances are reused across matches, this requires a version/match-scoped key and/or cleanup. A one-adapter-per-match lifecycle must be explicit and tested if that is the intended boundary.
- TrustedInteractionAdapter has a global per-match MAX_OPERATIONS=512; size/retention needs 1v11 worst-case interaction-budget validation.

The legacy ObjectiveInteractionAdapter uses ProximityPrompt.Triggered, marker ObjectiveId/ProgressAmount and a per-user/per-objective cooldown; it generates a fresh GUID per trigger and does not enforce StageId/StageOrder. The new point/stage registry must be implemented through one canonical mutation gateway with server-owned stage policy.

**Recommended path:** adopt TrustedInteractionAdapter only after the compiler emits a versioned Interactions registry, policy/context callbacks are implemented and injected, a reliable client request/result/snapshot gateway is wired, and ObjectiveStageState validates ExpectedStageId. Retire or reduce the old prompt adapter to a non-authoritative presentation bridge; prevent dual-write.

See:
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]]


## 9. ThreatAbilityCatalog cross-reference

The V1 ThreatAbilityCatalog source and vault art/design bibles have matching AbilityIds, but the runtime is not proven. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]] for phase eligibility, overlapping controller orchestration services, effect-route ownership and counterplay target gaps. Keep all 21 abilities DesignOnly/NumericTuningApproved=false until the canonical runtime, effect owners and Studio tests pass.
