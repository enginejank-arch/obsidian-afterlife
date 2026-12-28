# Ruined Season — Five-Map V1 Runtime Integration Requirements and Backlog

**Date:** 2026-12-27  
**Status:** Architecture / implementation handoff; proposal only  
**Authority:** Project 001 current specification, OD-063 and OD-064, canonical Source Code folder  
**Execution boundary:** Requirements documentation only. No Luau source changes, automated tests, Roblox Studio/runtime execution or deployment in this work pass.

## 1. Executive assessment

The five-map scope is now documented in the canonical Obsidian vault. It is not yet a runtime scope.

Static inspection of canonical source establishes:
- MapLoader, MatchService and ObjectiveService currently whitelist/initialize only ForgottenValley and HollowForest.
- MapVoteService also has a fixed two-map allowlist.
- LobbyPolicy and MultiplayerConfig now enforce the OD-064 1+1 floor; the retained 10 preferred / 12 maximum values are provisional. The remaining admission-to-runtime path and five-map allowlists are not complete.
- MapLoader requires survivor spawn markers, one ThreatSpawn BasePart, ObjectiveDefinitions, ResourceSpawns and ShelterZones.
- Current MapContext does not carry/pin MapVersion or ObjectiveGraphVersion.
- ObjectiveService.UpdateProgress accepts progress amounts supplied by its caller and does not perform trusted world-instance/range/line-of-sight/phase validation itself.
- RequiredPlayers counts distinct contributors accumulated during the objective lifetime.
- FinalEscapeComplete is a team-level objective flag, not a per-player escape ledger.
- The rich MapManifestCompiler exists as a proposed contract only; it does not consume the new manifests.
- The controller-only Tempest/Wildfire role does not map cleanly to the present embodied ThreatSpawn assumption.

The five-map documents must not be used to imply the current game can already load or play five maps.

## 2. P0 — preserve the 1v1 requirement end-to-end

### P0.1 Lobby, match admission and role context
- Verify the updated LobbyPolicy/MultiplayerConfig floor through LobbyService, MatchBackend, MatchArrivalService, MatchService and RoleService; preserve the exact 1+1 roster and approved readiness policy.
- Revise MultiplayerConfig validation, map-vote allowlist, MatchCoordinator transfer roster, MatchArrivalService admission, MatchService/RoleService assignment and MatchRuntime startup so they accept one participant in each role without waiting for another Survivor or controller.
- OD-060 now approves scale-up beyond the two-player minimum. Implement a configurable larger population envelope, but do not infer an exact maximum, Survivor/controller ratio or additional human-controller count from legacy 8–12 constants.
- Define match participant schema with exactly one Survivor and one player-controlled controller as the minimum valid configuration.
- Validate roles and match policy at lobby readiness, transfer, destination admission and MatchRuntime start.
- Do not wait for a second Survivor or controller.
- Do not substitute AI for a disconnected human controller unless a future owner decision explicitly adds it.
- Keep larger roster support configurable; the scale-up direction is approved, while the exact maximum, role ratio and additional-controller policy remain unresolved parameters. Do not bake an assumed maximum into MapLoader or catalog.
- For Disaster Controller, define role data/control permissions independently from a physical monster character.

### P0.2 Objective graph and solo semantics
- Compile required nodes with RequiredPlayers=1.
- Preserve the current meaning of RequiredPlayers (distinct lifetime contributors) until a versioned source/contract migration is approved.
- Reject simultaneous multi-actor requirements on required nodes.
- Validate objective DAG, dependencies, reachable terminal readiness node and failure propagation.
- Optional nodes must remain non-blocking.
- Add a dependency/fallback check for each required resource input so no single depleted node can soft-lock the one Survivor.

### P0.3 Trusted interaction boundary
- Client supplies intent and opaque request nonce only.
- Server resolves the stable objective/marker ID from the pinned map context.
- Validate player identity/admission, role, phase, server-owned world target, range, line-of-sight, cooldown, item requirements, rate limit and interaction generation.
- Server derives progress amount and OperationId; client cannot supply progress, success, item counts, extraction result or target Instance.
- ProximityPrompt/ClickDetector/DragDetector events require server validation. Client-controlled prompt properties are not trustworthy.

### P0.4 Extraction and individual outcomes
- Rename the conceptual final node to ExtractionReady, not "player escaped".
- Build per-UserId escape transition through EscapeCoordinator/SurvivorStateService.
- Prevent one Survivor's escape from rewriting another participant's state.
- Resolve no-survivor, no-controller, disconnect and deadline outcomes through explicit approved policy.

## 3. P1 — map loading and versioned content

### P1.1 Map catalog registration
Required MapIds:
- HollowForest
- ForgottenValley
- RookeryFairgrounds
- AshglassFoundry
- CinderlineRidge

Add one immutable map catalog entry per MapId, with approved display-name key, pillar, archetype, controller mode, template key and manifest/catalog versions. Update the source whitelists in MapVoteService, MatchService, MapLoader and ObjectiveService together. The current fixed two-map allowlists are legacy implementation behavior, not the V1 content list.

### P1.2 Versioned manifest compiler
- Validate manifest schema, stable IDs, cross-references and graph dependencies.
- Fail closed on any unresolved required TBD.
- Validate MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and MatchConfigVersion.
- Compile to the existing MapLoader folder/attribute representation only through an explicit compatibility projection.
- Pin the result into MatchContext and final result.
- Never hot-swap a running match's manifest/catalog.

### P1.3 Map template contract
Each server-owned map template must include:
- Survivor spawn candidate folder with one or more valid BaseParts;
- monster ThreatSpawn marker OR environment-controller anchor/context (two controller runtime modes must be supported explicitly);
- ObjectiveDefinitions;
- ResourceSpawns;
- ShelterZones;
- server-only interaction markers and extraction markers;
- protected spawn/first-action/objective/extraction volumes;
- stable landmark/region/route IDs.

Map clone replication must exclude private server marker definitions, hidden threat state and server-only resource metadata.

## 4. P1 — threat and environment architecture

### Monster controllers
- Warden, Bellman and Breaker each have versioned, map-allowlisted abilities.
- Every ability has telegraph, active state, recovery/expiry, target rules, server cost/cooldown, effect owner and accessibility equivalents.
- ThreatService orchestrates the action but routes character health/effects through CombatService and does not mutate objectives or match outcomes directly.

### Disaster controllers
- Tempest and Wildfire use a server-owned controller UI/command context.
- Controller intents are validated for role, match, phase, map version, eligible region, cooldown/budget and effect envelope.
- MapHazardService owns weather/fire/water/smoke/lighting/route hazard state and cleanup.
- Effects cannot create arbitrary client-selected geometry or permanently block critical paths.
- Character effects, shelter damage and objective progress go through their owning services.
- The controller is not assumed to have a physical character body or weapon.

## 5. P2 — shared content catalog and assets

- Resolve ItemId / KitItemId / BuildableId / RecipeId as separate namespaces.
- Complete candidate definitions for all map-specific resource items and buildable kits.
- Every mandatory recipe output and resource output must resolve to a catalog item.
- Every kit item maps to exactly one BuildableId; every BuildableId has one placement definition and server-authoritative footprint validation.
- Complete resource region/node identities, fallback routes, yields and respawn policies.
- Complete shelter zone footprints, structure health, repair policy, route/objective exclusions and threat-interaction tags.
- Author five map models/geometry, marker volumes, landmarks, objective props, resource props, shelter props, extraction presentations, threat models and animation/audio/VFX.
- Keep provenance, license, author/source, approval and derivative history for all production assets.

## 6. Streaming, security and accessibility requirements

Roblox Instance Streaming can dynamically load/unload Workspace content to reduce join time, memory and network replication. Build maps as regionally streamable content; do not assume clients always retain distant Instances. Use Atomic grouping only when a set must arrive together, and avoid broad Persistent models that remain resident. All gameplay-critical state and IDs remain server-owned.

Every client-triggered interaction and remote must be validated server-side. Do not trust client-side MaxActivationDistance, RequiresLineOfSight, Enabled, position, action amount, target or timing. Rate-limit all relevant actions.

Every critical warning has at least:
- directional/positional visual cue;
- text/caption/accessible status description;
- audio cue where audio is available;
- reduced-effects equivalent preserving meaning and timing;
- contrast and color-independent shape/motion treatment.

Support semantic input actions across touch, gamepad and keyboard/mouse.

## 7. Ordered implementation backlog

| Priority | Work package | Exit condition | Depends on |
|---|---|---|---|
| P0 | OD-064 minimum participant/role admission design | Start/admission contract explicitly accepts 1+1 and doesn't require a second Survivor | Owner-approved scope |
| P0 | Controller role separation | Embodied monster and controller-only disaster modes represented without ambiguous ThreatSpawn behavior | MatchContext/RoleService contract |
| P0 | Objective trusted interaction + solo DAG | One Survivor can progress all required nodes; client cannot forge progress | TrustedInteractionAdapter |
| P0 | Individual escape/outcome | Extraction readiness and per-user escape are separate, durable states | EscapeCoordinator/SurvivorStateService/result contract |
| P1 | Five-map registry and loader | All five MapIds have validated templates and server contexts | Manifest compiler |
| P1 | Manifest/catalog compiler | Five manifests compile deterministically with zero required TBD | Content catalogs + geometry/markers |
| P1 | MapHazardService + Disaster Controller | Tempest and Wildfire actions are bounded, warned and counterable | Role/controller contract |
| P1 | Monster ability implementations | Warden, Bellman and Breaker abilities route through authoritative effect owners | ThreatService/CombatService |
| P2 | Five full map templates | Each map's routes, regions, resources, shelters, extraction and streaming are authored | Map designs + approved assets |
| P2 | Client map HUD/telegraph and accessible controller UI | Essential instructions and cues work across input/device modes | Client architecture |
| P2 | Greybox and technical validation | Every map meets 1v1 test plan with recorded build/version/results | All required gameplay systems |
| Release gate | Owner-approved testing and operational verification | Gate evidence accepted; no unresolved blocker represented as complete | Separate authorization |

## 8. Stop conditions

Do not promote a map to runtimeReady while required values are TBD, an item/buildable cross-reference is unresolved, geometry/route validation is absent, map version is not pinned, or a required objective is not solo-completable.

Do not claim V1 playable, tested, operational or released merely because design files, contracts or source modules exist. The canonical V1 release-readiness authority controls that status.


## 9. OD-064 current source mismatch — explicit P0 admission blocker

Static source review found the existing lobby path still enforces at least eight players:
- LobbyPolicy currently defines MIN_PLAYERS=8, PREFERRED_PLAYERS=10, MAX_PLAYERS=12 and THREAT_COUNT=1.
- LobbyService.StartLobby requires at least eight lobby members.
- Match transfer/admission and MatchRuntime must be checked for assumptions that the full roster arrives before start.
- MapVoteService has an initial two-MapId allowlist; MatchService and ObjectiveService also reject IDs outside the original two maps.

These values are legacy source facts. They are not approved V1 population policy. OD-064 requires a minimum of one Survivor + one human controller. The implementation work must reconcile both the lower admission floor and larger-capacity decision OD-060 without inventing a maximum.

**Required implementation order:** update the owner-approved lobby/readiness contract and config validation; implement role/match admission for the 1+1 minimum; expand all four map-ID allowlists atomically with validated templates; then prove the complete lobby → transfer → reserved server → MatchPlace startup path for one Survivor + one controller. Do not claim 1v1 support from a unit test of LobbyPolicy alone.

**Status:** static gap documented; no source changes or runtime tests performed.


## Static source line-reference update — 27 December 2026

Revalidated the source-level P0 admission and five-map blockers:
- LobbyPolicy.lua:7, 84–85, 157 — MIN_PLAYERS=8, two-map validation, CanStart threshold.
- MultiplayerConfig.lua:6–8, 106 — hard-coded 8/10/12 player values and exact-value validator.
- LobbyService.lua:424–425, 442 — two-map selection and StartLobby readiness delegation.
- MatchService.lua:9–10, 127–128 — two-map registry and roster count validation.
- MapVoteService.lua:9–10, 85, 114, 121, 128–129 — two-map voting and tie logic.
- MapLoader.lua:9–10 — two-map load allowlist.
- ObjectiveService.lua:119 — two-map objective validation.

This is a coordinated P0 source/contract migration, not a one-constant fix. No code or tests were changed.


## OD-060 scale-up requirement — 27 December 2026

The owner approved the requirement that every map support a match start with exactly one Survivor and one human-controlled Threat Controller, and that matches scale up to support more players. This is now a runtime integration requirement, not an unapproved future option. The exact maximum population, Survivor/controller ratio, additional human Threat Controller support and scaling/balance curve remain TBD. The existing 8–12 minimum is not approved and must not block the two-player floor. No AI takeover or multi-threat requirement is implied.


## P0 architecture contract reconciliation — 27 December 2026

The current cross-contract reconciliation status and ordered work packages are maintained in [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]]. The required sequence is P0-A initial transfer facade/repository; P0-B profile lease/FIFO/reward/shutdown; P0-E immutable result/reward/per-player return; P0-D exact MatchPlace constructor/readiness graph; then P0 Lobby/Match admission and cross-contract conformance. Owner policy boundaries are approved; exact API tuples, remaining parameters and runtime source implementation are not yet complete.


## OD-064 lobby-floor implementation update — 27 December 2026

Implemented in canonical source: `MultiplayerConfig.MinimumPlayers = 2`; `LobbyPolicy.MIN_PLAYERS = 2`; `LobbyPolicy.MIN_CAPACITY = 2`; lobby policy limits now derive from the shared config. Related API contracts and the implementation traceability matrix were updated.

Still open: full MatchBackend → MatchCoordinator → MatchArrivalService → MatchPlace composition/readiness verification; exact maximum/role ratios; all five MapIds across voting/loading/objective/role systems; authored map templates and objective manifests; one-Survivor objective completion; per-map controller-mode integration. The 10 preferred / 12 maximum source values remain provisional and must not be represented as owner-approved.

No tests, Studio/runtime execution, asset import, publishing or playtesting were performed.


## OD-067 social lobby and matchmaking integration — 27 December 2026

See [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]. This is a separate social-lobby/matchmaking workstream and must be reconciled with the existing five-map runtime backlog. Social lobby capacity is 1–24; standard match capacity is 2–12, with exactly one human Threat Controller and 1–11 Survivors. Matchmaking targets 12 players over an approximately 30-second fill window, launches a valid full roster immediately, and may launch a valid underfilled roster when the window expires. Party integrity is mandatory. The five stable MapIds must be served by one shared catalog and validated consistently through voting, reservation, arrival, role context, map loading and objectives.

**Execution boundary:** Architecture only. No source modules, client UI, Studio/runtime tests, publishing or deployment were changed/performed in this documentation pass. 

## Platform research delta — streaming, security, physics and accessibility — 27 December 2026

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].

Add the following to the implementation backlog and its exit evidence:
- streaming-safe interaction lifecycle, stable InteractionId resolution and stream-out/revisit state restoration;
- server-side ProximityPrompt and remote validation with server-measured range/LOS/work-time/rate/idempotency;
- per-asset collision, physics ownership and state-authority declarations;
- reliable authoritative event/snapshot semantics for all critical match and hazard state; UnreliableRemoteEvent only for disposable presentation;
- Roblox preferred text/transparency/reduced-motion preferences and separate audio groups;
- streaming minimum-radius stress tests, low-end mobile MicroProfiler/memory evidence, and stream-out/revisit traversal tests.

This research changes design and validation requirements; it does not mean those systems have been implemented or tested. The live Creator Hub documentation and current source contracts must be rechecked at implementation time.


## Draft PR-stack source correction — 27 December 2026

This backlog's original source audit is a dated static snapshot and should not be read as the only current branch state. A newer multi-PR draft stack now exists in [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]].

On the newer PR #35 compiler-integration branch:
- MapCatalog already registers all five IDs and the intended `EmbodiedHunter` / `EnvironmentController` modes.
- MapLoader requires eleven distinct Survivor spawn markers, validates the complete version bundle, requires ThreatSpawn only for embodied maps, requires ControllerAnchor only for environment maps and calls the typed compiler before load.
- ObjectiveService already has per-user EscapedUserIds and EscapeOperationIds with idempotent MarkEscaped.
- MapManifestCompiler and MapManifestCatalog exist as typed Luau source.
- All map/version readiness flags remain false; no production map is loadable.

These fixes exist on draft PR branches, not as a verified merged production runtime. The outstanding work has therefore shifted from "design a fix for the old two-map whitelist" to "select and reconcile the intended draft branch stack, resolve content/catalog parity, compose the full services and prove runtime behavior." Preserve this historical snapshot, but use the linked PR-stack audit for current source reconciliation.
