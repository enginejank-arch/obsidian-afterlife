# Deep Research — Five-Map Source Branch Reconciliation and Runtime Readiness

**Date:** 2026-12-27  
**Project:** Ruined Season / AFTERLIFE  
**Status:** Static cross-repository research and implementation handoff. No source was modified, no Studio session was opened, and no tests or playtests were executed.  
**Authority:** OD-063/OD-064 and the current Ruined Season V1 map portfolio.  
**Repositories checked:** `enginejank-arch/obsidian-afterlife` and `enginejank-arch/Afterlife`.

## 1. Executive result

The five-map V1 design scope is approved in the vault, but the game source is split across multiple divergent branches. The default `main` branch of `enginejank-arch/Afterlife` remains behind the five-map design. A separate five-map runtime branch contains significant service work, while a separate greybox-authoring branch contains map authoring tools and additional lobby/shop/matchmaking changes. These branches are not a single linear progression and must not be merged or cherry-picked by assumption.

The most important readiness fact is explicit in the runtime branch's `MapCatalog.lua`: all five map entries still have `RuntimeReady = false` and every version-bundle field remains `TBD`. Its `MapLoader` deliberately returns `MapNotRuntimeReady` before attempting to load a template. This is a correct fail-closed gate, not evidence of five playable maps.

## 2. Owner-approved scope and role contract

Current V1 map pairings:

| MapId | Map | Pillar | Human-controlled role | Controller mode |
|---|---|---|---|---|
| `HollowForest` | The Hollow Forest | Monster survival | Warden | EmbodiedHunter |
| `RookeryFairgrounds` | Rookery Fairgrounds | Monster survival | Bellman | EmbodiedHunter |
| `AshglassFoundry` | Ashglass Foundry | Monster survival | Breaker | EmbodiedHunter |
| `ForgottenValley` | The Forgotten Valley | Disaster survival | Tempest | EnvironmentController |
| `CinderlineRidge` | Cinderline Ridge | Disaster survival | Wildfire | EnvironmentController |

The minimum supported match is one Survivor against one human-controlled controller (1v1). Every required objective graph must be completable by one Survivor. The standard match envelope is separately documented as 2–12 participants, with exactly one human controller and 1–11 Survivors; any larger expansion must not silently change the V1 minimum or add extra controllers.

Tempest and Wildfire are controller-only environmental systems. They must not be represented as humanoid monster characters or granted melee hunter semantics.

## 3. Repository branch comparison

### 3.1 Default branch

The inspected `main` source head was `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`.

Static source inspection confirms:
- `MapLoader.lua`, `MatchService.lua`, and `ObjectiveService.lua` recognize only `ForgottenValley` and `HollowForest`.
- Lobby/map-vote source also contains legacy two-map validation.
- The inspected `MatchPlaceBootstrap.server.lua` constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService, then starts arrival. It does not construct the full gameplay graph or start MatchRuntimeService.
- Actual authored map templates are not present in the inspected main source baseline.
- The README explicitly states that the full MatchPlace runtime is not integrated and the repository is not a complete/production-ready V1.

### 3.2 Five-map runtime branch

Branch: `implementation/five-map-runtime-registration`.

The branch contains:
- `MapCatalog.lua` with all five map IDs and explicit controller modes.
- MapLoader support for version-pinned map contexts and distinct embodied/environment controller template contracts.
- MapLoader rejection when `RuntimeReady` is false or a template's MapVersion does not match the catalog.
- MatchService/ObjectiveService/RoleService changes for the five-map context.
- MatchPlace composition of MapLoader, hazard, role, objective, reward, match, monster/disaster controller, objective interaction, escape and MatchRuntime services.
- Server-side ObjectiveInteractionAdapter and EscapeCoordinator.
- MapHazardService, DisasterControllerService, MonsterControllerService and WildfireSpreadService.
- A small client threat-controller entry point.

**Blocking status:** all five MapCatalog definitions have `RuntimeReady=false`; all nine version-bundle values are `TBD`. The branch is implementation groundwork, not a runtime-ready map release.

### 3.3 Greybox-authoring branch

Branch: `implementation/five-map-greybox-authoring`.

The branch comparison shows additional content including:
- `studio/BuildFiveMapGreyboxes.lua`;
- `studio/ValidateFiveMapGreyboxes.lua`;
- `Design/MapTemplateAuthoringContract.md`;
- `Design/GreyboxReviewChecklist.md`;
- `tests/MapLoaderRuntimeReadinessTest.server.lua`;
- `test.project.json`;
- map manifest/catalog/compiler, matchmaking, party, lobby/shop and source changes.

These tools are authored source. They do not prove the generator or validator has run in Studio, that the generated geometry is physically traversable, or that the tests have executed.

### 3.4 Branch divergence — do not merge by assumption

GitHub compare results against `main`:
- `implementation/five-map-runtime-registration`: 118 commits ahead and 6 behind; status `diverged`.
- `implementation/five-map-greybox-authoring`: 222 commits ahead and 6 behind; status `diverged`.
- Comparing the two feature branches also reports `diverged`, with a shared merge base `e7d35f78ad0325d01692e7b378e129e588bd6e5c`.

The branches contain overlapping edits to MapLoader, MatchService, ObjectiveService, RoleService, MultiplayerConfig, MatchPlaceBootstrap and related systems. The greybox branch also includes substantial matchmaking/shop/party/profile changes. Therefore:
1. Do not merge either branch directly into main based only on a green mergeable flag.
2. Do not cherry-pick files independently without checking their dependent API and schema changes.
3. Establish one integration branch from the current main head.
4. Port/reconcile the intended commit sets in dependency order.
5. Resolve duplicate ownership and API drift for each overlapping service.
6. Run static checks, then Roblox Studio execution and multiplayer validation before merge approval.

## 4. Runtime contracts verified in the five-map branch

### 4.1 MapCatalog is the gatekeeper

MapCatalog records:
- MapId/display name;
- pillar and threat identity;
- controller mode;
- MapVersion;
- ContentRevision;
- ObjectiveGraphVersion;
- ItemCatalogVersion;
- ResourceNodeSetVersion;
- RecipeCatalogVersion;
- ShelterRegionSetVersion;
- ThreatAbilityCatalogVersion;
- AccessibilityProfileVersion;
- RuntimeReady and ManifestStatus.

The readiness check rejects empty or `TBD` version fields. This is the correct direction: map IDs can be registered while content remains non-loadable.

### 4.2 MapLoader template contract

The five-map branch distinguishes:
- **EmbodiedHunter:** requires a ThreatSpawn BasePart and rejects a ControllerAnchor.
- **EnvironmentController:** requires a ControllerAnchor BasePart and rejects a ThreatSpawn.

The template contract also requires:
- MapVersion attribute;
- SurvivorSpawns;
- ObjectiveDefinitions;
- ObjectivePoints;
- ExtractionPoints;
- ResourceSpawns;
- ShelterZones;
- HazardZones;
- ThreatAbilityDefinitions.

Server-only spawn, objective-definition and ability-definition folders are removed from the client-visible map clone. The active map context retains references and the version bundle for server gameplay services.

### 4.3 Objective graph, interaction and individual escape

The feature branch adds a trusted server interaction adapter. It resolves server-owned map markers and derives progress amount from marker attributes; it validates match/phase, role, living character, distance and line of sight before calling ObjectiveService. Generic objective interaction rejects FinalEscape nodes.

EscapeCoordinator separately validates:
- current player and match;
- Survivor role and match membership;
- valid active match phase;
- extraction readiness;
- stable server-authored extraction marker;
- living character, distance and line of sight;
- idempotent individual escape operation.

This preserves the key distinction: completing the final map prerequisite enables extraction; it does not itself mean that any particular Survivor escaped. The feature-branch ObjectiveService also counts and validates a single final-escape readiness node and propagates a failed prerequisite to locked dependents. Those graph rules still need manifest-compiler parity and tests for optional branches, multiple dependencies, and failure paths.

### 4.4 Controller/effect ownership

MonsterControllerService handles Warden/Bellman/Breaker ability requests through a server-owned catalog and map/role/phase validation. DisasterControllerService handles Tempest/Wildfire controller requests through a server-owned ability catalog and MapHazardService. WildfireSpreadService propagates only over authored connected regions and respects fuel/firebreak state.

The architecture is materially more complete than the default branch, but still requires content, client presentation, full combat/participant lifecycle integration and runtime proof.

## 5. Static risks and required cross-checks

### P0 — integration and branch correctness
- Reconcile both feature branches against the current main head before integration.
- Compare service constructor signatures and dependency injection across MatchPlaceBootstrap, MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RewardService and policy modules.
- Ensure arrival/admission starts only after every event consumer and gameplay service has been constructed and started.
- Verify cleanup is reverse dependency order and every service/connection/timer/effect is destroyed on failed startup and normal shutdown.
- Keep zero PlaceId sentinels and provisional readiness/timing values blocked until approved published configuration exists.

### P0 — 1v1 end-to-end
- Test one Survivor plus one human controller from lobby creation through queue/admission, reserved server, profile loading, role assignment, map loading, objective completion, extraction, results and return.
- No required objective may need simultaneous multi-player contribution. The inspected ObjectiveService implementation counts distinct lifetime contributors, not necessarily simultaneous contributors; keep every required node at RequiredPlayers=1 and do not label this field as a simultaneous-player gate.
- Every mandatory resource recipe must have a deterministic alternate/fallback path.
- Do not add AI controller takeover or extra human controllers without a separate owner decision.

### P1 — map content and compiler
- The five design specifications and YAML manifests are not runtime templates.
- A manifest compiler must validate all IDs, dependencies, route/region links, objective-point coverage, extraction markers, resource/recipe/buildable references, hazard definitions and version bundle.
- The compiler must fail closed on unresolved required TBDs.
- A map must remain non-loadable until its complete version bundle is approved and all authored server-side content is present.
- Pin MapVersion and all catalog versions in MatchContext and results; no mid-match hot swap.

### P1 — physical geometry and Studio verification
- Metadata graph connectivity does not prove physical route connectivity.
- Greybox generator output requires Studio inspection, actual character traversal, collision checks, camera/streaming checks and 1v1 route tests.
- Validate all Survivor and controller spawn points, opening protection, alternate routes, extraction corridor, objective interaction points, shelter placement exclusions and hazard boundaries.
- Verify all five maps on representative mobile and desktop clients. No arbitrary universal geometry or performance budget should be invented before measurements.

### P1 — streaming and pathfinding
- Workspace instance streaming can remove distant Workspace descendants from a client. Client code must not assume a distant marker, objective prop or region model is present.
- Keep authoritative map context and gameplay validation on the server. Client markers are presentation only and must tolerate stream-out/re-entry.
- Server-side pathfinding has full world visibility; client pathfinding can fail if the destination instance has not streamed in.
- Streaming can block/unblock routes as geometry streams. Recompute blocked paths and test navigation under streaming rather than caching one permanent route.
- Keep large moving assemblies bounded to avoid streaming/physics spikes.

### P1 — physics/network ownership
- Client-owned unanchored assemblies can be manipulated by exploiters; server cannot verify their physics calculations.
- `Touched` events on client-owned parts are not sufficient proof of a valid hit or interaction.
- Gameplay-critical hazard, damage, collision, objective and escape outcomes must be server-validated.
- Use server ownership selectively for gameplay-critical moving assemblies; do not force all parts server-owned without measuring responsiveness/jitter.
- ProximityPrompt/marker events must still be checked against server position, phase, role, line of sight and stable marker identity.

### P2 — presentation and fairness
- Every ability warning must have visual, audio and text/caption equivalents.
- Tempest/Wildfire effects must preserve objective UI, route boundaries, spawn protection and at least one viable extraction route.
- Monster attack windups/recovery and environmental hazard warnings must be validated at actual movement speeds and latency conditions.
- Environmental dressing, smoke, rain, fog and effects must not hide survivor/threat silhouettes or critical route information.

## 6. Ordered implementation sequence

1. **Branch reconciliation:** select integration base, compare/port branch commit sets, resolve overlapping source ownership.
2. **Shared registry and schema:** MapCatalog, controller modes, version bundle, manifest compiler and template validator.
3. **MatchPlace composition:** construct services in dependency order, start consumers before arrival admission, and implement reverse-order cleanup.
4. **1v1 admission and role context:** prove the minimum roster end-to-end.
5. **Map loading and spawn:** prove both controller modes using one approved map prototype each.
6. **Objective/escape:** compile one map graph, validate every marker, complete all required nodes solo and record individual escape.
7. **Threat/hazard vertical slices:** one embodied hunter and one environment controller, including telegraph, effect, counterplay, expiry and cleanup.
8. **Greybox generation:** run the Studio generator only after target identity is verified; inspect physical geometry.
9. **Five-map content batches:** validate each map independently against the same acceptance contract.
10. **Client/HUD integration:** objective, role/controller, hazard, extraction and accessibility states.
11. **Runtime and device verification:** 1v1, 2-player/underfilled cases, disconnect/rejoin, streaming, network ownership, mobile, keyboard/mouse and gamepad.
12. **Release gate:** no map is RuntimeReady until every required version field, asset provenance, gameplay dependency and evidence item is approved.

## 7. Codex instructions

Codex must:
- Read this reconciliation and the current five-map portfolio/backlog before touching map runtime.
- Inspect the exact branch head and compare it with the intended integration base before edits.
- Treat `main`, runtime-registration and greybox-authoring as separate source states.
- Never report feature-branch code as merged or operational.
- Never change `RuntimeReady=false` or replace TBD values merely to make MapLoader accept a map.
- Keep Tempest/Wildfire controller-only and Warden/Bellman/Breaker embodied.
- Load only the active map's specification, manifest, controller bible and relevant API contracts; do not bulk-load unrelated item briefs.
- Produce a branch diff, dependency map, Studio evidence and a separate list of unresolved owner decisions.

## 8. Evidence and current limits

Verified by static GitHub retrieval/compare:
- Default main commit and its two-map allowlists.
- Feature-branch source additions and MapCatalog's non-ready version gates.
- Feature branch divergence and overlapping file changes.
- Five-map design scope and current 1v1 requirements in the vault.

Not verified:
- Roblox Studio connection or target place identity.
- Luau compilation in Roblox.
- Execution of the greybox generator or semantic validator.
- Physical map geometry, traversal, collision, streaming or performance.
- Live multiplayer, teleport, role assignment, objective, hazard, combat, escape, results or return behavior.
- Merge, deployment or production readiness.

A dated implementation-log section in the vault refers to 2026-12-28, which is later than this audit's 2026-12-27 date. That future-dated entry is not used as evidence here and must be chronology-checked before being relied on.

## 9. Primary sources

### Project repositories
- [Afterlife main source](https://github.com/enginejank-arch/Afterlife/tree/main)
- [Five-map runtime registration branch](https://github.com/enginejank-arch/Afterlife/tree/implementation/five-map-runtime-registration)
- [Five-map greybox authoring branch](https://github.com/enginejank-arch/Afterlife/tree/implementation/five-map-greybox-authoring)
- [Five-map runtime integration backlog](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/Architecture/Ruined%20Season%20Five-Map%20V1%20Runtime%20Integration%20Requirements%20and%20Implementation%20Backlog.md)
- [Five-map runtime registration implementation log](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/Games/Project%20001%20-%20Ruined%20Season/Technical/Five-Map%20Runtime%20Registration%20Implementation%20Log.md)
- [V1 map portfolio](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/Games/Project%20001%20-%20Ruined%20Season/Design/Maps/README%20-%20V1%20Map%20Portfolio.md)

### Roblox Creator Hub research
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [Streaming techniques](https://create.roblox.com/docs/workspace/streaming/techniques)
- [Pathfinding and streaming compatibility](https://create.roblox.com/docs/characters/pathfinding)
- [Network ownership and security](https://create.roblox.com/docs/physics/network-ownership)
- [Client-server runtime](https://create.roblox.com/docs/projects/client-server)
- [Server authority model](https://create.roblox.com/docs/projects/server-authority)
- [Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [Reserved servers](https://create.roblox.com/docs/projects/teleport-private-servers)

## 10. Cross-references

- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]
- [[API Contracts/MapLoader - API Contract]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]]
- [[Development Intelligence/Deep Research - Ruined Season Five-Map V1 Scope Expansion 2026-12-27]]


## Follow-on manifest/template conformance pass — 27 December 2026

The field-level audit is now recorded in [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]].

Additional source-state distinction: the inspected `implementation/five-map-greybox-authoring` MatchPlaceBootstrap still starts the old arrival/profile/monetization path only; it does not construct or start MapLoader, ObjectiveService, MatchService, RoleService, the controller services or MatchRuntimeService. The separate `implementation/five-map-runtime-registration` bootstrap contains the fuller gameplay composition. This reinforces that the two feature branches are not interchangeable and must be reconciled before integration.

The new audit also identifies hard field mismatches between generated objective/extraction markers and adapter requirements, incomplete ability/effect mappings, a non-accepted ObjectiveType default in MapManifestCatalog, two optional objective dependency divergences, item requirement/fallback paths absent from the current objective adapter, and conflicting template folder names. Do not promote any map or merge a branch on the basis of the generator/validator existing.


## Follow-on branch/mode reconciliation findings — 27 December 2026

New cross-branch verification is captured in [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

- PR #14 remains open/draft against `main`; PR #16 remains open/draft against `codex/rs-od065-queue-shop-integration-v3`. Both are unmerged and overlap in six files: GreyboxReviewChecklist, MapTemplateAuthoringContract, MapLoader, BuildFiveMapGreyboxes, studio README and ValidateFiveMapGreyboxes.
- The greybox-authoring MapLoader requires ThreatSpawn for every map and unconditionally places a Threat rig. Its MapCatalog/MapManifestCatalog use `EnvironmentalSystem` for Tempest/Wildfire.
- The runtime-registration branch uses a mode-aware `EnvironmentController` loader, requires ControllerAnchor, forbids ThreatSpawn for environmental maps, and places a physical Threat only for EmbodiedHunter. DisasterControllerService also expects EnvironmentController.
- YAML uses `environment-controller`; the compiler must normalize this explicitly to the chosen internal enum. Use `EnvironmentController` for consistency with the mode-aware runtime services and contract.

Do not treat PR mergeable=true as runtime integration evidence. Choose one integration base, resolve the six overlapping files, and preserve the rule that exactly three maps use ThreatSpawn and two use ControllerAnchor.


## Follow-on ability asset and WildfireRegionSet reconciliation

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

All five YAML map manifests currently omit EffectDefinitionId, AllowedRegionIds, CooldownSeconds, WarningSeconds, ActiveSeconds and the effect handler's required target hierarchy. They specify presentation intent (telegraph/counterplay/hardLimit) but do not yet satisfy the controller service input schema.

Cinderline has an additional deterministic initialization blocker: WildfireSpreadService requires FuelLoad, SpreadDelaySeconds and ConnectedRegions on every HazardZones child. The current greybox generator emits only RegionId/PrototypeOnly for those containers. MatchService invokes WildfireSpreadService.Initialize during Cinderline match initialization; generated hazard-zone folders without the required attributes fail with InvalidWildfireRegion. A separate versioned WildfireRegionSet is required; do not infer its adjacency from normal traversal routes.


## PR #21 manifest authoring branch — review boundary

PR #21 (`codex/rs-three-map-manifest-authoring` over `implementation/five-map-greybox-authoring`) remains open/draft/unmerged. See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]]. It introduces a new manifest/catalog schema, but 15 of 30 ObjectivePoints are misbound across Rookery, Ashglass and Cinderline; its validator checks existence rather than exact tuple equality. It also includes a proposed, not implemented, Disaster Controller Strategic Command Deck. Do not treat this PR as an integrated source of truth or copy its manifests without migration and conformance fixes.


## Newer PR #35 / PR #40 candidate source line

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

PR #35 and PR #40 are open draft/unmerged PRs on separate base branches. PR #40's head is 46 commits ahead/0 behind PR #35's head, so its source contains the compiler/MapLoader candidate plus ThreatService additions. This does not make either PR a merged or Studio-tested integration.

The PR #35/40 MapLoader adds full nine-field version-bundle comparison, eleven distinct Survivor spawn validation and mode-aware ThreatSpawn/ControllerAnchor exclusivity. Preserve these improvements. The compiler is still a hand-authored Luau MapManifestCatalog projection (not YAML), omits Interactions/ObjectivePoints/ExtractionRegionId, and the active MatchService still uses legacy objective/monster/disaster controllers. PR #40 ThreatService is not wired into that composition and requires a concrete AbilityRuntime. Cinderline still lacks a complete compiled WildfireRegionSet.
