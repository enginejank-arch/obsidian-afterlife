# Research Addendum — MatchPlace Composition, Event Ordering, Canonical State and Service Ownership

**Document ID:** RS-RESEARCH-MATCHPLACE-005  
**Review date:** 2026-12-27  
**Status:** Static source/contract reconciliation and implementation guidance. Not a source implementation, Studio verification or release approval.  
**Repositories:** `enginejank-arch/Afterlife`, `enginejank-arch/obsidian-afterlife`  
**Primary source branch audited:** `codex/rs-enforce-five-map-runtime-readiness`  
**Scope:** MatchPlace bootstrap, service ownership, match initialization, arrival/profile event ordering, objective compiler/runtime parity, combat/participant state, Threat orchestration, individual escape, shutdown, streaming, and input/performance.

## 1. Executive summary

The MatchPlace composition contract describes the correct broad goal: one composition root constructs each service once, wires one canonical owner per state domain, starts event consumers before event producers, waits for durable admission and profile ownership, and unwinds partial construction in reverse dependency order.

The current source branch does not yet implement that graph. It contains most service modules and a structural readiness gate, but the current MatchService and MatchPlaceBootstrap still represent an earlier runtime design.

This audit identified five critical cross-contract defects:

1. **Legacy MatchService versus canonical participant state:** MatchService still uses ObjectiveService's in-memory EscapedUserIds/ActiveSurvivorCount and does not consume SurvivorStateService or SurvivorVictoryPolicy. The new canonical participant-state design is therefore not the active match outcome authority.
2. **Competing Threat orchestration designs:** MatchService uses MonsterControllerService and DisasterControllerService; the newer ThreatService exists but is not a MatchService dependency or initialization call. These are competing controller ownership paths and must not be wired simultaneously without an explicit delegation design.
3. **Manifest/compiler versus runtime objective schema mismatch:** MapManifestCompiler accepts RequiredObjective/OptionalObjective/FinalEscape, while ObjectiveService accepts Primary/Secondary/Preparation/FinalEscape/Threat. ObjectiveService reads ObjectiveDefinitions directly from the template and does not consume the compiled Manifest.Objectives. A schema projection and a parity check are missing.
4. **Gameplay service graph absent from bootstrap:** MatchPlaceBootstrap does not construct the game runtime graph or MatchRuntimeService. Its gate checks ModuleScript presence and all-five-map readiness, not service construction, dependency wiring, start state or event subscriptions.
5. **Event startup ordering is a correctness requirement:** MatchArrivalService and PlayerProfileSessionService publish local BindableEvents. MatchRuntimeService must subscribe to RosterCompleted and ProfileLoaded before MatchArrivalService.Start begins processing players. A BindableEvent is not a durable event queue; late subscribers cannot rely on replay.

These are source/contract discrepancies, not evidence of live player-visible defects, because the production maps remain fail-closed and no Studio playtest is claimed.

## 2. Evidence boundary and branch state

This audit fetched source from `codex/rs-enforce-five-map-runtime-readiness` and reviewed the vault's `Design/MatchPlaceCompositionContract.md`, `Design/MatchOutcomePolicies.md`, and `Design/GameplayTransactionServicesPortStatus.md`.

The source branch is a draft implementation branch, not canonical main. The five map catalog still holds `RuntimeReady=false`, `ManifestStatus=DesignOnly`, and TBD version bundle values. The MatchPlace gate intentionally blocks startup until all five maps are production-ready.

Relevant source paths on the audited branch:
- `src/match/MatchPlaceBootstrap.server.lua`
- `src/server/Services/MatchPlaceReadinessGate.lua`
- `src/server/Services/MatchService.lua`
- `src/server/Services/MatchRuntimeService.lua`
- `src/server/Services/MatchArrivalService.lua`
- `src/server/Services/PlayerProfileSessionService.lua`
- `src/server/Services/MapLoader.lua`
- `src/server/Services/MapManifestCompiler.lua`
- `src/server/Services/MapManifestCatalog.lua`
- `src/server/Services/ObjectiveService.lua`
- `src/server/Services/ObjectiveInteractionAdapter.lua`
- `src/server/Services/TrustedInteractionAdapter.lua`
- `src/server/Services/CombatService.lua`
- `src/server/Services/SurvivorStateService.lua`
- `src/server/Services/ThreatService.lua`
- `src/server/Services/MonsterControllerService.lua`
- `src/server/Services/DisasterControllerService.lua`
- `src/server/Services/ShutdownCoordinator.lua`

Primary source links:
- [MatchPlace composition contract](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/Design/MatchPlaceCompositionContract.md)
- [MatchPlace bootstrap](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/match/MatchPlaceBootstrap.server.lua)
- [MatchPlace readiness gate](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MatchPlaceReadinessGate.lua)
- [MatchService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MatchService.lua)
- [MatchRuntimeService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MatchRuntimeService.lua)
- [MatchArrivalService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MatchArrivalService.lua)
- [ObjectiveService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/ObjectiveService.lua)
- [MapManifestCompiler](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/MapManifestCompiler.lua)
- [CombatService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/CombatService.lua)
- [SurvivorStateService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/SurvivorStateService.lua)
- [ThreatService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-enforce-five-map-runtime-readiness/src/server/Services/ThreatService.lua)

## 3. Structural readiness gate is not runtime composition

The current `MatchPlaceReadinessGate` checks:
- that each named dependency exists as a ModuleScript;
- that MapCatalog can report readiness;
- that every canonical map is runtime-ready (not just one map).

That is a useful fail-closed structural check. Its test fixtures supply fake ModuleScript-shaped objects and a stub catalog. It does not instantiate dependencies, validate constructor schemas, open stores, start services, subscribe to events, initialize a match or test cleanup.

### 3.1 Gate inventory versus composition

The gate's required module list includes both `ThreatService` and the older `MonsterControllerService`/`DisasterControllerService`, and both `ObjectiveInteractionAdapter` and `TrustedInteractionAdapter`. Merely requiring all modules does not resolve whether they are alternative implementations, layered services or simultaneously required owners.

The gate also does not replace:
- validated runtime configuration;
- a successful MatchResultsStoreProvider open;
- approved role-history store readiness;
- concrete AbilityRuntime;
- concrete interaction catalog and policies;
- CombatService/SurvivorStateService initialization;
- resource/recipe/buildable catalog approval;
- live place and destination allowlists;
- service start and dependency readiness;
- MatchRuntimeService subscription and start.

**Required improvement:** readiness should return separate machine-readable gates for ModulePresence, ConfigurationValidated, StoreReady, ServiceConstructed, ServiceStarted, MapManifestReady, MatchRuntimeSubscribed, MatchRuntimeReady and ExternalRuntimeVerified. A single `ready=true` must not collapse these states.

## 4. Canonical state ownership conflict

The composition contract requires:
- SurvivorStateService to own per-user participant state and revision;
- CombatService to route damage/down/revive/elimination through SurvivorStateService;
- MatchService to evaluate one immutable participant snapshot with a versioned SurvivorVictoryPolicy and DisconnectPolicy;
- EscapeCoordinator to commit individual escape state;
- ObjectiveService to own objective graph/progress only.

The current MatchService does not satisfy this target.

### 4.1 Current MatchService path

Static inspection shows the current MatchService:
- requires RoleService, MapLoader, MapHazardService, WildfireSpreadService, Monster/Disaster effect catalogs, ObjectiveService, RewardService, MatchResultsService, ReturnToHubCoordinator and a disconnect callback;
- stores `ActiveSurvivorCount` in its own match state;
- obtains escape and outcome data from `ObjectiveService:GetOutcomeSnapshot`;
- declares SurvivorVictory when `SurvivorEscapeComplete == true`;
- declares ThreatVictory when the local/ObjectiveService active-survivor count reaches zero;
- routes Threat disconnection to the injected disconnect policy;
- handles Survivor disconnection by marking a local idempotency flag, decrementing `ActiveSurvivorCount`, and evaluating outcome.

It does not inject or call:
- SurvivorStateService;
- CombatService;
- SurvivorVictoryPolicy;
- ThreatService;
- TrustedInteractionAdapter.

### 4.2 Policy mismatch

The separate SurvivorVictoryPolicy defines an `AtLeastOneEscaped` candidate and keeps each participant outcome independent. The policy file says it is not activated in MatchService pending owner approval.

The current MatchService instead uses `SurvivorEscapeComplete`, which ObjectiveService sets only after escaped count reaches the total Survivor count. It therefore encodes an all-Survivors-escaped runtime rule, not the unapproved AtLeastOneEscaped candidate.

Do not change the victory rule silently. First obtain/record the owner-approved policy version, then make MatchService call that exact policy against a canonical participant snapshot. Until then, mark the implementation policy as unresolved and prevent the UI/results layer from implying a chosen rule.

### 4.3 Survivor disconnect policy mismatch

DisconnectPolicy's candidate design returns `DisconnectedPending` for a Survivor disconnect and leaves the match unresolved during the grace interval. Current MatchService's Survivor branch instead decrements the active count immediately. It does not call DisconnectPolicy for Survivor removal.

This creates two competing definitions of terminal Survivor availability:
- participant-state policy: pending disconnect, verified rejoin or grace expiry;
- current match owner: immediate removal from active survivor count.

Codex must remove the duplicate counter as an independent authority or make it a derived cache that is recomputed from SurvivorStateService snapshots. Every disconnect/reconnect transition needs one operation identity and one canonical state revision.

### Required resolution

Make SurvivorStateService the sole participant state owner. MatchService may cache derived counts for UI/performance, but must recompute or validate them from a revision-pinned participant snapshot and reject stale snapshots. Wire DisconnectPolicy for both Threat and Survivor departure. Wire SurvivorVictoryPolicy only when its exact version and outcome rule receive approval. Ensure results freeze participant states, individual outcomes and the policy versions used.

## 5. Competing Threat controller service paths

Two controller architectures coexist in the draft branch:

**Earlier path**
- MonsterControllerService for Warden, Bellman and Breaker.
- DisasterControllerService for Tempest and Wildfire.
- MapHazardService and MonsterEffectCatalog/DisasterEffectCatalog for warning/active/recovery world effects.
- MatchService calls the Monster/Disaster controller's Initialize method directly.

**Newer path**
- ThreatAbilityCatalog for five-map ability identity and design metadata.
- ThreatService for role/map/phase validation, request idempotency, request/effect identity, telegraph/commit/recovery orchestration.
- A required injected AbilityRuntime delegates concrete reservation, telegraph, effect commit, release/cancel and effect-status reconciliation to domain owners.

The newer ThreatService does not appear in the current MatchService constructor or initialization calls. The earlier controller services remain the ones MatchService calls.

### Required resolution

Choose one canonical orchestration boundary:
- either ThreatService becomes the single controller-intent lifecycle owner and delegates to monster/disaster effect executors;
- or the older pair remain canonical and ThreatService is removed from the required production graph until there is a complete migration.

Do not initialize both controller paths as independent ability authorities. If one service delegates to another, define the call direction, operation identity, failure/recovery semantics, event ownership and teardown order. The client UI must subscribe to the chosen server catalog/snapshot only.

A valid Threat request is not a completed gameplay effect. The runtime must prove the full path: validated intent → reserved resources/cooldown → perceivable warning → counterplay window → authoritative effect commit → effect status reconciliation → recovery/cleanup.

## 6. Objective manifest/compiler/runtime schema mismatch

There is a concrete type and source-of-truth mismatch.

### 6.1 Type vocabularies differ

Current MapManifestCatalog produces:
- `RequiredObjective`;
- `OptionalObjective`;
- `FinalEscape`.

MapManifestCompiler validates those exact types and builds a compiled `Objectives` array with dependencies and `IsOptional`.

Current ObjectiveService defines a different accepted runtime type set:
- `Primary`;
- `Secondary`;
- `Preparation`;
- `FinalEscape`;
- `Threat`.

ObjectiveService.InitializeObjectives reads the template's `ObjectiveDefinitions` folder and rejects any `ObjectiveType` outside its own set. The map compiler does not produce this runtime projection or an explicit conversion table.

A template containing `RequiredObjective`/ `OptionalObjective` values copied directly from the manifest is therefore rejected by ObjectiveService. A manually authored template could use Primary/Secondary/Preparation, but there is currently no compiler-enforced semantic mapping to the canonical required/optional designation.

### 6.2 Compiled objectives are not the runtime objective source

MapLoader calls MapManifestCompiler.Compile for Production and saves the result as `mapData.Manifest`. However:
- MatchService calls `ObjectiveService:InitializeObjectives(mapId, matchId)`;
- ObjectiveService retrieves `MapLoader:GetTemplate(mapId)`;
- ObjectiveService parses `ObjectiveDefinitions` directly from that ServerStorage template;
- it does not accept `mapData.Manifest` or read the compiled `Manifest.Objectives`.

The compiler may therefore validate one objective graph while runtime executes a different graph from the template. MapLoader only checks that ObjectiveDefinitions is a Folder, not that its contents equal the compiled objective list.

The same issue affects downstream objective prompt binding: ObjectiveInteractionAdapter reads ObjectiveDefinitions and ObjectivePoints from MapData separately and does not compare them to compiled objective identities/dependencies.

### Required resolution

Make one immutable compiled manifest the source for all runtime consumers:
1. Extend the compiler to emit an explicit, stable runtime objective projection with runtime objective types.
2. Validate each runtime ObjectiveDefinition/ObjectivePoint against the compiled stable IDs and dependency data, or remove the parallel template definition authority.
3. Validate exactly one final extraction-readiness node and require its ID to equal `ExtractionReadinessObjectiveId`.
4. Validate every non-final ObjectivePoint maps to exactly one non-final objective; reject unbound or duplicate points.
5. Validate every objective is reachable from an approved spawn/region route, and every required node has one or more legal trusted interaction targets.
6. Keep optional objectives out of all required dependencies.
7. Test actual runtime initialization using the compiled graph, not a template that merely has the right folder names.

Do not add an unreviewed alias or silently treat all objective types as interchangeable.

## 7. Interaction services are also competing/incomplete

The current MatchService initializes `ObjectiveInteractionAdapter`, which binds ObjectivePoints prompts and routes only to ObjectiveService.UpdateProgress. It validates Survivor role, phase, root/range, line of sight and cooldown server-side. This is useful objective-specific protection.

The separate TrustedInteractionAdapter is intended to route objectives, resource collection, crafting, shelter placement/repair and other trusted intents. It expects `manifest.Interactions`, which the current MapManifestCompiler does not emit. The current MatchService does not construct or initialize this adapter.

The gameplay transaction port status separately says:
- ResourceService is not connected to MapLoader resource-node construction;
- ObjectiveInteractionAdapter is not connected to TrustedInteractionAdapter;
- Inventory/Resource/Crafting/Shelter state is not exposed through the approved client remote protocol;
- approved item/resource/recipe/shelter/interaction catalogs are required.

### Required resolution

Pick one server interaction gateway and one registry schema. Either:
- extend compiled manifest with a complete typed Interactions table and make TrustedInteractionAdapter the sole intent router, with objective/resource/craft/shelter subadapters; or
- formally narrow V1 to separate typed adapters and remove TrustedInteractionAdapter from the required path until its manifest schema and composition are ready.

No prompt or client UI should mutate a domain service directly. For every intent require server-authored target identity, server-measured range and line of sight, role/phase eligibility, rate/cooldown, idempotency key, stable server operation ID, outcome status and cleanup.

Roblox's current security guidance explicitly warns that ProximityPrompt Enabled, MaxActivationDistance and RequiresLineOfSight can be altered client-side and prompt events can be triggered remotely. The source ObjectiveInteractionAdapter's additional server root/range/raycast checks align with this rule; those checks must not be removed merely because the prompt itself is configured with a range or LOS property.

## 8. Resource/crafting/shelter services are present but not live

The current MatchService constructor and initialization sequence do not take InventoryService, ResourceService, CraftingService, ShelterService or TrustedInteractionAdapter. The MapLoader returns ResourceSpawns and ShelterZones folders, but no active MatchService call initializes these services.

The presence of service modules and folders is not an operational gameplay path. Before maps can claim these features:
- compile map resource definitions and spawn exact resource-node instances;
- pass actual cloned map context into ResourceService;
- create InventoryService from approved item definitions and limits;
- construct CraftingService from approved recipe and station definitions;
- construct ShelterService with approved placement, spawn, damage and repair adapters;
- connect a trusted intent route;
- bind snapshots to the match remote protocol and client UI;
- test collection/craft/placement/repair under duplicate, stale, out-of-range, disconnected and uncertain-operation cases.

ResourceService.ApplyPhaseModifier currently returns `PhaseModifiersNotConfigured`. If phase-based resource changes are not an explicit V1 requirement, remove that dependency from the active design rather than leaving a permanently failing hidden path.

## 9. Event publication order and admission race

The code uses local BindableEvents:
- MatchArrivalService publishes `PlayerAdmitted` and `RosterCompleted`;
- PlayerProfileSessionService publishes `ProfileLoaded`;
- MatchRuntimeService subscribes to the latter two and calls MatchService.InitializeMatch/StartMatch only after the exact roster has loaded profile sessions.

Roblox documents BindableEvent:Fire as a local asynchronous one-way event call that returns without yielding, including when no script is connected. It is not a durable event store or automatic replay log. A consumer that subscribes after the producer has already fired an event cannot rely on receiving that past publication.

### 9.1 Correct startup sequence

The current MatchPlaceBootstrap starts PlayerProfileSessionService before MatchArrivalService. That is necessary because MatchProfileSessionService listens to MatchArrivalService.PlayerAdmitted.

When adding MatchRuntimeService, the required order is:

1. Construct MatchArrivalService.
2. Construct and start PlayerProfileSessionService so it subscribes to PlayerAdmitted.
3. Construct MatchRuntimeService with the exact MatchService and bounded start retry scheduler.
4. Start MatchRuntimeService so it subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving.
5. Start RewardService/other profile-loaded consumers and any required event subscriptions before arrival starts, with explicit ordering relative to MatchRuntimeService.
6. Start MatchArrivalService last; its Start method subscribes to PlayerAdded and processes the existing Players:GetPlayers() roster.
7. Publish RuntimeAdmissionReady only after all subscriptions and start calls succeed.

The exact dependency order must be tested. In particular, MatchArrivalService fires RosterCompleted from inside HandlePlayerAdded before it fires PlayerAdmitted for the last player. MatchRuntimeService may see roster completion before the last profile load; it must wait for ProfileLoaded and retry _tryStart. Its subscription must exist before arrival starts.

Roblox's Players documentation explicitly notes that PlayerAdded may not fire for players already present when a script connects, and recommends handling GetPlayers() for existing players. MatchArrivalService.Start currently follows the correct connect-first, then enumerate-existing-players pattern. Preserve this pattern for every future player subsystem.

### 9.2 Required event/idempotency tests

- Existing Players present before bootstrap: each is admitted exactly once.
- New PlayerAdded while startup is in progress: no missed admission.
- RosterCompleted fires before last PlayerAdmitted: MatchRuntime waits, then starts once profiles load.
- Player profile load completes before roster completion: later roster completion sees loaded state and proceeds.
- Duplicate RosterCompleted: exactly one InitializeMatch and StartMatch.
- RosterCompleted for a different MatchId: reject and log without mutating current match.
- MatchRuntime subscribes after a synthetic event: startup readiness check must reconcile durable state or fail closed; do not assume BindableEvent replay.
- PlayerRemoving during InitializeMatch yield: reconcile pending removal before StartMatch.
- PlayerRemoving before roster completion: abort cleanly and preserve durable return/recovery state.
- ProfileLoaded callback from a stale/destroyed session: reject by player/profile lease identity and avoid starting a match from stale profile state.
- Destroy while a callback is yielding: fence callbacks by destroyed/generation state.

## 10. One-match-per-server and failure-safe teardown

The MatchPlace composition contract calls for one runtime lock and one match per reserved server. Current MatchRuntimeService rejects a second MatchId after it has captured a first roster. That is consistent with the reserved-server model.

The startup owner must maintain a construction ledger:
- append a service immediately after successful construction;
- append a start/subscribe record after successful Start;
- if any later step fails, stop new admissions first;
- detach event producers/consumers in a known order;
- destroy per-match resources before shared service instances;
- destroy shared services in reverse dependency order;
- release profiles and leases under one shared shutdown deadline;
- preserve the first startup error and report every cleanup failure separately.

### 10.1 ShutdownCoordinator implications

Roblox documents that multiple BindToClose callbacks run in parallel and the experience server waits 30 seconds for the callbacks to finish. The source ShutdownCoordinator design correctly aims for one process-wide owner and one global deadline. Do not add independent BindToClose handlers to individual domain services.

The shutdown drain must have one globally bounded budget and reserve time for:
- stop admissions and new mutations;
- stop phase timers and retry scheduling;
- finish or explicitly preserve uncertain durable operations;
- save/release profile leases;
- stop match result/reward/return obligations;
- destroy match-specific event connections, map instances, active effects and controller state;
- destroy shared services in reverse dependency order;
- emit pending/failed shutdown diagnostics.

A successful Destroy call is not enough for an uncertain DataStore transaction. Preserve the operation identity and reconcile its durable status instead of applying a duplicate grant, reward, escape or transfer.

## 11. DataStore and idempotent recovery requirements

Roblox recommends UpdateAsync when a write depends on existing state or may be written concurrently by multiple servers. The transform callback must not yield. DataStore calls can fail with an unknown final write outcome; a failed response does not necessarily mean the write did not occur.

The source architecture's approach of immutable operation IDs, payload fingerprints, lease-bound claim identities and read-after-uncertain-write reconciliation is appropriate. Apply it consistently to:
- match arrival and roster completion;
- role-history claims;
- participant escape/disconnect/reconnect transitions;
- result finalization;
- reward grant delivery;
- return obligations;
- cosmetic purchases and grants.

Never treat a timeout as proof that an operation did not commit. Before retrying, look up the same identity/fingerprint; do not mint a new operation ID for an uncertain replay.

## 12. Streaming, map interactions and route safety

Roblox instance streaming dynamically loads and unloads Workspace content based on player location, streaming configuration and client/device conditions. Client-side scripts must not assume every map part, prompt, tagged target or VFX host exists locally at all times.

Requirements for Ruined Season:
- server-side map registration, objective state and trusted target identity remain authoritative and available independent of client streaming;
- client controllers bind to stable IDs and safe state snapshots, then attach/detach visual affordances as instances stream in/out;
- do not store a Workspace Instance reference as the sole identity of a long-lived UI operation;
- objective and escape HUDs remain readable when the associated objective model is not currently streamed to the client;
- map streaming must not remove the server-side extraction target, hazard definition or resource registry;
- validate prompt range and line of sight on the server at trigger time;
- CollectionService tag-based clients must tolerate stream-out and re-add, and must not treat a local tag mutation as server authority.

The server's objective registry and client HUD snapshot have separate lifecycles: world objects may stream while objective state persists. Codex must test this separation, especially when a Survivor walks through a multi-region map with streaming enabled.

### 12.1 Dynamic pathfinding and hazard mutation

Roblox Pathfinding documentation warns that dynamic geometry can block an already computed path. The agent should listen for Path.Blocked and recompute only when the blocked waypoint is ahead of current movement. Ruined Season abilities that create falling timber, broken foundry barriers, flood-blocked paths or fire perimeter changes must trigger route re-evaluation for any NPC/companion movement that uses pathfinding.

For map acceptance, route graph connectivity is not enough. Test physical traversal and alternate paths after each hazard operation. Maintain at least one safe route to each mandatory interaction and extraction marker. The one-Survivor 1v1 scenario must complete the entire required objective sequence without a softlock.

## 13. Client HUD/input and performance consequences

Roblox's Input Action System is intended for cross-platform actions across keyboard/mouse, gamepad and touch. Client UI should adapt to PreferredInput and available safe-area space rather than assume one fixed key mapping or one viewport size.

For the Match HUD and controller deck:
- use semantic actions (Interact, UseItem, PlaceShelter, ThreatAbility1-4, Ping, OpenObjectiveLog) with device-specific bindings;
- ensure every critical action has a touch and gamepad path;
- provide focus navigation and visible focus state for controller users;
- keep critical hazard warnings available as text/icon/shape, not sound-only;
- do not make a quick-time prompt the sole way to perform a required task;
- ensure ability pending/rejected/cooldown state comes from server snapshots;
- preserve the objective/escape state when prompts stream out.

For performance, Roblox MicroProfiler measures per-frame timeline work; average FPS alone can hide disruptive frame-time spikes. Capture repeatable low/mid/high device traces for each map and at least:
- empty baseline;
- full Survivor roster plus Threat;
- all active objective/interaction surfaces in view;
- Threat ability telegraph and recovery;
- each disaster hazard, smoke and fire VFX;
- water/flood geometry transition;
- shelter placement and destruction;
- maximum active particles/lights/sounds;
- map transition and return UI.

Use 30/60 FPS frame budgets as explicit test targets per device tier, but owner/product approval must decide the final supported tiers. Record frame-time percentiles, not just average FPS, along with memory, physics part count, draw-call proxies and network replication observations.

## 14. Required integration test matrix

| Test group | Required scenarios | Current source status |
|---|---|---|
| Bootstrap config | zero/equal place IDs, wrong PlaceId, non-reserved server, duplicate runtime lock | Validation code exists; published IDs absent |
| Structural readiness | missing module, wrong class, zero maps ready, four-of-five maps ready | Gate tests authored; not executed |
| Composition | each constructor, dependency identity, store open, start failure, reverse cleanup | No full composition root |
| Admission/event order | existing Player, new Player, roster completion/profile race, duplicate event | Service logic exists; MatchRuntime not composed |
| Objective schema parity | required/optional semantic type map, graph hash, exact IDs/dependencies, terminal objective parity | Compiler/template split; mismatch |
| Interaction registry | all objective/resource/craft/build/repair/escape targets registered once | Interactions schema absent; adapters not joined |
| Participant state | down/revive/eliminate, survivor disconnect grace, threat pause/rejoin/forfeit | Service/policies exist; MatchService uses legacy counters |
| Threat orchestration | exactly one canonical ability request path, phase fence, reserve/telegraph/commit/recovery | Competing old/new paths |
| Resource transactions | duplicate collect, depleted node, concurrent collect, inventory full, unknown commit | Module tests/status need execution; not composed |
| Shelter | legal placement, overlap, repair, damage allowlist, uncertain spawn, route obstruction | Module exists; not composed |
| Escape/results | readiness is not escape, each user escapes independently, duplicate escape, all outcomes | ObjectiveService in-memory path remains current |
| Streaming | prompt/tag stream-out/in, HUD snapshot survives, objective state reconciles | Not runtime verified |
| Pathing | blocked route during each dynamic hazard; fallback route; movement recovery | Design criteria exist; no playtest |
| Shutdown | simultaneous shutdown with pending profile/reward/return operation | Shutdown owner exists; full service graph absent |
| Performance | MicroProfiler capture per map and device tier | No captures |
| Real match | 1 Survivor + 1 controller; then 11 Survivors + 1 controller across all maps | Not executed |

Tests must record commit SHA, branch, Rojo mapping, place ID, compiler/test runner version, map and version bundle, roster, device/input, network conditions and output artifact. Label each item authored, executed, passed, failed, repaired or owner accepted.

## 15. Codex implementation order

Do not start by writing a giant MatchPlaceBootstrap in one pass. Use these bounded work packages:

1. **Service ownership decision:** select canonical participant, Threat orchestration and interaction authorities; update the composition contract.
2. **Objective schema unification:** align manifest/compiler/runtime types and make one compiled graph the sole source for ObjectiveService and objective-point binding. Add graph parity/hash checks.
3. **Composition dependency graph:** write constructor schemas and ownership edges for every service. Identify all required configuration and external store dependencies.
4. **Persistent stores and policies:** validate role history, results provider, return policy, reward definition, retry schedules, disconnect grace and place allowlists. No guessed defaults.
5. **Service construction ledger:** implement testable composition factory with explicit construct/start/stop/destroy phases and fault injection at each stage.
6. **Event ordering:** subscribe all consumers before starting arrival; add deterministic tests for pre-existing players, event order, duplicate events and player departure during initialization.
7. **Canonical match service migration:** wire SurvivorStateService, CombatService, ThreatService (or selected alternative), ObjectiveService, interactions and EscapeCoordinator to one pinned MatchContext.
8. **Runtime map compilation parity:** runtime services consume the compiled immutable manifest; reject template/manifest mismatch.
9. **End-to-end 1v1:** one Survivor plus one human controller, full objective path, threat counterplay, extraction, result, reward and return.
10. **Scale/accessibility/performance:** full roster, streaming, mobile/gamepad, low-device MicroProfiler captures, dynamic hazard path recovery.
11. **Production promotion:** only after all five map manifests, templates, content versions, ability tuning and accessibility profiles are approved; then run the all-five gate.

Keep shared bootstrap/catalog edits serialized. Parallel agents may inspect modules and author independent tests, but only one integration owner should modify the composition root and service wiring at a time.

## 16. Official Roblox references

- BindableEvent semantics: https://create.roblox.com/docs/reference/engine/classes/BindableEvent
- Bindable events and callbacks: https://create.roblox.com/docs/scripting/events/bindable
- Players.PlayerAdded and GetPlayers existing-player handling: https://create.roblox.com/docs/reference/engine/classes/Players
- BindToClose and shutdown window: https://create.roblox.com/docs/reference/engine/classes/DataModel
- Client-server security, including ProximityPrompt exploitability: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Instance streaming: https://create.roblox.com/docs/workspace/streaming
- CollectionService tag streaming: https://create.roblox.com/docs/reference/engine/classes/CollectionService
- DataStore UpdateAsync: https://create.roblox.com/docs/cloud-services/data-stores
- DataStore best practices and ambiguous outcomes: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- Pathfinding blocked-route recovery: https://create.roblox.com/docs/characters/pathfinding
- Cross-platform Input Action System: https://create.roblox.com/docs/input
- MicroProfiler: https://create.roblox.com/docs/performance-optimization/microprofiler

## 17. Vault cross-references

- [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Branch Reconciliation Objective Transactions and Runtime Readiness]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Runtime Contracts Streaming and Navigation]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]]
- [[Production/Ruined Season Model and Animation Production/Codex Start Prompt - Complete Models and Animations via Studio MCP]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[API Contracts/MapLoader - API Contract]]
- [[API Contracts/ObjectiveService - API Contract]]
- [[Design/MatchPlaceCompositionContract]]
- [[Design/MatchOutcomePolicies]]
- [[Design/GameplayTransactionServicesPortStatus]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]

## 18. Current disposition

- Composition contract: present as P0 design contract; not implemented in MatchPlaceBootstrap.
- MatchPlace structural readiness gate: present; verifies module presence and all-five map readiness only.
- MatchRuntimeService: present; not constructed or started by current bootstrap.
- Arrival/profile services: individually implemented; no runtime consumer subscriptions from MatchRuntimeService in current bootstrap.
- Event startup order: documented and required; test coverage not executed.
- MatchService state ownership: legacy ObjectiveService escape counters remain active; SurvivorStateService/SurvivorVictoryPolicy are not wired.
- Disconnect policy: current MatchService only invokes it for Threat; Survivor exits use immediate count decrement.
- Threat controllers: older Monster/Disaster path used by MatchService; newer ThreatService is not integrated.
- CombatService: module exists; MatchService does not initialize or use it.
- Objective compiler/runtime: schema type mismatch and dual source of truth remain unresolved.
- Trusted interactions: Interactions schema absent; broad adapter is not wired.
- Resource/craft/shelter modules: not initialized by MatchService in reviewed source.
- Place IDs: zero sentinels remain; production startup blocked.
- DataStore/result/reward/return settings: explicit configuration remains required.
- Streaming/pathfinding/input/performance: platform requirements researched; Studio verification pending.
- Test/Studio/multiplayer/performance status: no execution evidence claimed.
- Release acceptance: not granted by this research.


## 19. Registered test coverage audit — 27 December 2026

The audited game-source branch's `test.project.json` includes isolated suites such as MatchPlaceReadinessGateTest, MatchRuntimeServiceTest, MapManifestCompilerTest, SurvivorStateServiceTest, CombatServiceTest, ThreatServiceTest, DisconnectPolicyTest and SurvivorVictoryPolicyTest.

The following test paths were checked directly on the audited branch and were not present:
- `tests/MatchServiceTest.server.lua`
- `tests/MatchPlaceCompositionTest.server.lua`
- `tests/ObjectiveServiceTest.server.lua`
- `tests/ObjectiveInteractionAdapterTest.server.lua`
- `tests/TrustedInteractionAdapterTest.server.lua`
- `tests/MapObjectiveTemplateParityTest.server.lua`

The registered MatchRuntimeServiceTest contains two targeted departure tests: a player leaving during a yielding InitializeMatch must be reconciled before StartMatch; and a departure before profiles are ready must prevent initialization. It does not test producer/consumer startup order, RosterCompleted/ProfileLoaded ordering, duplicate roster events, whole-service dependency composition, startup rollback, or actual bootstrap behavior.

The MatchPlaceReadinessGateTest uses fake ModuleScript-like objects and a stub MapCatalog to test the gate branches. It does not require the real MatchPlace modules, invoke constructors, open stores, start services or call MatchRuntimeService.

The MapManifestCompilerTest verifies authoring compilation, fail-closed production compilation, objective DAG identity/cycle/optional dependency and solo tuning. It does not compare compiled Manifest.Objectives to the ObjectiveDefinitions folder that ObjectiveService actually parses. No registered test on this branch closes that source-of-truth gap.

**Required new suites:**
1. MatchPlaceCompositionTest — instantiate the real composition factory using deterministic service doubles; verify dependency identity, exactly one instance per owner, startup order, early-arrival safety, every construction/start failure point, reverse-order cleanup and duplicate-lock behavior.
2. MatchServiceCanonicalStateTest — verify every participant transition is owned by SurvivorStateService; victory/disconnect outcomes use the approved versioned policies and do not use an independent mutable ActiveSurvivorCount.
3. MapObjectiveParityTest — compare all five compiled graphs with the runtime objective projection and every point/interaction target; assert exact IDs, types, dependencies, final objective and optional semantics.
4. InteractionGatewayIntegrationTest — verify one intent entry point routes to Objective, Resource, Crafting and Shelter services with server validation, idempotency, stale context rejection and cleanup.
5. ThreatRuntimeCompositionTest — verify the selected single Threat orchestrator delegates to its domain executors exactly once and reconciles uncertain effects by the same server EffectId.
6. MatchPlaceBootstrapFaultInjectionTest — force each constructor, Start and store initialization to fail; verify no arrival starts before readiness and all already-created owners are stopped/destroyed exactly once.

Tests must be executed in the target Studio/TestEZ or approved Luau test runner and results stored with commit SHA. Merely adding these files to test.project.json is not execution evidence.

---

## Follow-up research — queue dispatch and MatchPlace client state — 2026-12-27

The next cross-repository pass is documented in [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]]. It traces the separate QueueGroup/UnqueueGroup and manual StartLobby paths, confirms repository worker primitives without a composed worker, distinguishes candidate eligibility from final RoleService assignment, verifies all-five map runtime blocking, and corrects the MatchPlace client mapping inventory.

This addendum is the current companion read before Codex attempts queue-worker composition, MatchPlace runtime wiring or HUD/remote implementation.
