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

---

## Source-branch reconciliation update — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]] for the cross-repository audit.

Important distinction:
- `main` in `enginejank-arch/Afterlife` remains the older two-map baseline at the inspected source head.
- `implementation/five-map-runtime-registration` contains five-map registry, controller-mode, MatchPlace composition, objective/escape and threat/hazard service work.
- `implementation/five-map-greybox-authoring` contains the Studio greybox generator/validator, authoring contract and additional matchmaking/shop/party/profile source.
- GitHub compare reports both feature branches diverged from main and from each other. Their overlapping service files must be reconciled deliberately; do not merge or cherry-pick them by assumption.

The runtime branch's MapCatalog intentionally sets all five maps to `RuntimeReady=false` and all version-bundle values to `TBD`. MapLoader rejects these entries with `MapNotRuntimeReady`. This is the current fail-closed behavior and must not be bypassed.

The runtime branch's MatchPlace bootstrap now constructs and starts the gameplay service graph, including MatchRuntimeService, before starting arrival admission. This is source-level branch content only; it is not evidence of a successful Studio startup, Luau compilation, live teleport, or playable match.

The greybox branch includes authored generator/validator scripts and a MapLoader readiness regression test. The test source existing in GitHub does not establish that the generator, validator, or test has executed in Roblox Studio. Metadata graph validation does not prove physical route traversability.

**Updated integration priority:** reconcile branches first, then verify constructor/dependency order and reverse cleanup; only then complete map catalog/compiler/template integration and the 1v1 vertical slice. Preserve all TBD and RuntimeReady=false gates until real authored content, version approval and runtime evidence exist.


## Manifest-to-runtime conformance audit — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]] for the field-level cross-check.

New P0 blockers:
- Template folder name is inconsistent: the greybox-authoring MapLoader default and two YAML manifests say `RuinedSeasonMaps`, while the authoring contract/generator handoff say `AfterlifeMaps`; the other runtime branch has its own default. Select one canonical name.
- Generated ObjectivePoints omit `ProgressAmount` and `InteractionCooldownSeconds` required by ObjectiveInteractionAdapter.
- Generated ExtractionPoints use `ExtractionId` and omit `InteractionCooldownSeconds`; EscapeCoordinator requires `ExtractionMarkerId` and cooldown.
- ObjectiveDefinitions omit RequiredProgress by design; ObjectiveService requires a finite positive value.
- Generated ability definitions omit effect mapping, cooldown, warning/active duration, allowed phases and allowed regions required by controller services.
- MapManifestCatalog's default `ObjectiveType="RequiredObjective"` is not accepted by ObjectiveService's enum.
- Current objective adapter does not enforce/consume the YAML itemRequirements or fallbackPaths.
- Rookery RF_RESTORE_PUBLIC_LIGHTS has a current PR #21 YAML dependency that the generator/validator drop. Ashglass AF_RESTORE_SAFETY_LIGHTS is empty in current PR #21 YAML/generator/validator but still has an AF_LOCATE_CONTROL_STATION dependency in the vault-canonical manifest; resolve as an owner-approved migration, not an assumed PR #21 internal mismatch.
- AbilityId-to-EffectDefinitionId and Warden intel ID aliases are not fully mapped.
- The YAML, MapManifestCatalog, generator and validator are parallel manually maintained content lists; validator expectations must be compiled from the canonical manifest.

All of these are implementation/authoring blockers, not approval to invent values. Every map remains `RuntimeReady=false`; keep all TBDs blocked until approved manifest compilation and runtime evidence exist.


## 10. Five-map feature-branch and audio source reconciliation — 2026-12-27

The source baseline and feature work must be reported as separate branches:
- The inspected game default branch `main` still has only ForgottenValley/HollowForest in `src/server/Services/MapLoader.lua`; it lacks the five-map MapCatalog/MonsterControllerService/MapHazardService paths inspected on the feature branch.
- `implementation/five-map-runtime-registration` contains the expanded five-map controller/effect/hazard source, but its MapCatalog keeps every version field at TBD and RuntimeReady=false. Its MapLoader explicitly rejects a map when IsRuntimeReady is false. The vault implementation log records the work as static-source-only, unmerged/unverified, with complete map templates still missing.
- The current five-map ability manifests and effect catalogs have mismatched or absent AbilityId-to-EffectDefinitionId mappings. Do not invent aliases.
- MapHazardService.HazardChanged and ObjectiveService.ObjectiveChanged are internal BindableEvents. Their current payloads lack stable EventId/RegionRevision/ObjectiveRevision; HazardChanged also omits clear reason and propagated-effect origin. A sanitized recipient-aware audio bridge and explicit event metadata are required before client presentation.

Audio readiness work is tracked in [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]]. This is a P1 integration dependency: complete branch reconciliation, manifests/templates and event contracts before authoring production audio adapters. Registry registration alone is not playable-map readiness.


## Codex implementation handoff

Use [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]] as the task-level execution router. It requires branch preflight, single-source manifest compilation, schema alignment, one vertical slice per controller mode and evidence-based Studio verification. It does not authorize publication or bypass RuntimeReady gates.


## Deterministic compiler and version-bundle gates

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

Additional P0/P1 tasks:
- Build one strict host-side manifest compiler with separate Prototype and Production modes. Do not parse YAML in Roblox runtime; do not hand-maintain parallel map tables.
- Add strict YAML parsing, JSON Schema 2020-12 structural validation, semantic graph/reference validation, typed IR, deterministic normalized digest, generated Luau data, Studio authoring input, generated validator expectations and lock/report outputs.
- Introduce per-map GreyboxLayoutProfiles for provisional layout/coordinates rather than embedding those values in a parallel generator-only table.
- Update MapLoader to compare the full nine-field template/catalog version bundle. Current inspected MapLoader reads template MapVersion only, although MapCatalog readiness requires nine fields.
- Keep compiler success separate from owner approval; never let it set RuntimeReady=true.
- Reconcile PR #14 and #16 before integration: they are open drafts on different bases and overlap in six map-authoring/runtime files.
- Resolve the README testing-policy statement against the existing test.project.json/test scripts before introducing GitHub Actions or a broader automated test pipeline.


## 11. New branch-stack and authoring-integrity blockers — ThreatService / PR21 audit

Two draft stacks were inspected after the prior source reconciliation:

1. PR #40, branch `codex/rs-threat-service`, adds ThreatAbilityCatalog and ThreatService above PR #37 CombatService / PR #36 SurvivorStateService / PR #35 manifest-compiler integration. The 21 ability IDs now have a catalog, but all definitions remain DesignOnly, all nine execution/presentation profile classes (including AudioProfileId) remain TBD, EffectDefinitionId values are generated placeholders, and the injected AbilityRuntime implementation is still a required dependency. ThreatService has no client-facing transition event stream or per-request EventId/RequestRevision. Its state EffectCommitted precedes the actual effect commit result; it must not be interpreted as success.
2. PR #21, branch `codex/rs-three-map-manifest-authoring`, adds the five manifests and Studio greybox authoring, but its branch is divergent from PR #40's stack. Static review found ObjectivePoint records in Rookery, Ashglass and Cinderline that repeat the first required ObjectiveId and region instead of each point's matching ObjectiveId/region. Ashglass extraction marker region also differs from the map-spec/generator route region. These defects can produce wrong objective progress and wrong audio cue selection.

Required actions before manifest/runtime/audio integration:
- Reconcile the PR #21 / PR #35 / PR #40 branch ancestry and source ownership; do not treat draft PRs as a single integrated codebase.
- Correct and validate all Rookery/Ashglass/Cinderline point ObjectiveId and RegionId values; align Ashglass extraction marker to the approved final route.
- Add compiler assertions for ObjectivePoint ↔ InteractionDefinition ↔ ObjectiveId ↔ canonical ObjectiveRegionId, including optional-objective parity and extraction marker region.
- Validate exact 21 ThreatAbilityCatalog IDs against the compiled manifest and require each ability's EffectDefinitionId to resolve to a real versioned AbilityRuntime implementation.
- Implement and compose the six required AbilityRuntime methods; don't satisfy the dependency with placeholders.
- Add EventId and per-request RequestRevision for Threat transitions, plus an authorized bridge from owning services to clients.
- Resolve the active Phase allowlist and EffectRoute owner for FV_STRUCTURAL_SHOCK and CR_FALLING_TIMBER.
- Require AudioProfileId and the remaining profiles to be approved/versioned before ThreatAbilityCatalog readiness can pass.

Detailed evidence:
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]

All related PRs remain draft/unmerged. No Studio execution, tests, audio assets, map runtime readiness or release verification is claimed.


### P0 — controller-mode loader reconciliation

The greybox-authoring MapLoader requires ThreatSpawn and unconditionally places a physical Threat. This is incompatible with Forgotten Valley/Tempest and Cinderline Ridge/Wildfire. The runtime-registration branch contains the mode-aware loader using `EnvironmentController`/ControllerAnchor versus `EmbodiedHunter`/ThreatSpawn. The greybox branch's `EnvironmentalSystem` enum differs. Reconcile on one internal enum, normalize manifest values explicitly, and retain the full version-bundle check. See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].


## 12. Manifest point graph compiler coverage — P0/P1 integration blocker

Static inspection of PR #40's MapManifestCatalog and MapManifestCompiler found that the runtime code-side manifest projection/compiler currently carries objective nodes and graph dependencies but does not carry the PR #21 YAML's Interactions or ObjectivePoints arrays. Consequently, it cannot validate the point → interaction → ObjectiveId → RegionId relationships documented in [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]].

This is separate from fixing the YAML rows. The canonical manifest pipeline must preserve these records into immutable compiled output, bind the same MapVersion/ObjectiveGraphVersion into runtime context, and fail closed when any point has a wrong ObjectiveId, missing InteractionId, wrong RegionId, optional/required classification mismatch or extraction-region mismatch.

Add to the P1 compiler/template exit criteria:
- Interactions and ObjectivePoints are typed, versioned compiler inputs and outputs, not discarded YAML-only metadata.
- Every ObjectivePoint resolves to one server-owned world marker and one InteractionDefinition.
- Point.ObjectiveId = InteractionDefinition.ObjectiveId = existing compiled ObjectiveId.
- Point.RegionId = canonical ObjectiveRegionId and a valid region in the same MapVersion.
- Required and optional point sets are distinguished; optional points never satisfy a required node or unlock extraction.
- Compiler output contains a deterministic crosswalk/hash used by ObjectiveInteractionAdapter and audio event adapters.
- Negative tests prove wrong ID/region, missing interaction, duplicate point, sparse IDs, optional/required mismatch and wrong extraction marker region fail compilation.

Do not authorize ObjectiveInteractionAdapter or objective AudioKey routing from the YAML files alone. The runtime compiled manifest must contain the exact validated bindings.

## Third-pass Workspace streaming configuration and runtime behavior — 27 December 2026

Treat streaming as a place-level Studio configuration plus a per-model authoring/runtime contract, not a value Codex can toggle from a Luau module.

- Inspect the actual MatchPlace Workspace settings in Studio: StreamingEnabled, ModelStreamingBehavior, StreamingIntegrityMode, StreamingMinRadius and StreamingTargetRadius. These are non-scriptable Studio properties. Record observed values; do not invent or silently mutate them.
- Roblox recommends ModelStreamingBehavior = Improved for models with BasePart descendants. Consider StreamingIntegrityMode = PauseOutsideLoadedArea as the recommended integrity option, but first test its effect on AFTERLIFE traversal, player controls, high-action zones and client UI. It raises Player.GameplayPaused while the client lacks required streamed content; the HUD may show a custom loading/pause indicator. It is not an authoritative server match-state or phase transition.
- Keep StreamingMinRadius at the Roblox-recommended default of 64 unless actual mobile/device profiling justifies a change. Choose StreamingTargetRadius from map visibility/performance evidence rather than an invented universal number.
- ModelStreamingMode.Atomic guarantees initial descendants arrive as a unit only. Descendants added after the model has streamed in are not automatically replicated atomically. Any runtime-added objective visuals, hazard effects, interaction affordances or dynamic props need their own late-arrival handling.
- Atomic groups should be region-sized/coherent, not entire maps or huge assemblies. Physics assemblies stream with their constraints and attachments; oversized assemblies can create CPU/network spikes.
- Stream-out can parent a client instance to nil without destroying its server identity. Client controllers must clear cached references and rebind on stream-in; they must not treat ChildRemoved as server destruction.
- Keep all gameplay-critical MapId/MapVersion/ObjectiveId/InteractionId and state server-owned. Client visuals re-resolve instances from stable IDs and tolerate missing streamed content.
- Test Tempest/Wildfire movement, knockback/flow, pursuit, escape corridors and high-ground routes at the boundary of streamed regions. No movement/ability is allowed to create an unfair state where a player must interact with unstreamed critical geometry.

Source and test matrix: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17.


## Effect asset and wildfire-region implementation tasks

- Add a versioned `EffectAssetContract` keyed by EffectDefinitionId. It must declare exact required child instances/classes/counts/attributes in each target HazardZone, shared warning assets, anchoring/server ownership, cleanup and asset provenance.
- Expand the five map manifests beyond descriptive ability telegraph/counterplay text to include approved effect/action mapping, allowed regions/phases, warning/active/cooldown and cleanup semantics.
- Require template validation to inspect effect descendants and child classes before RuntimeReady; MapHazardService currently discovers some missing effect assets only when the player invokes an ability.
- Add a separate Cinderline Ridge `WildfireRegionSet` with FuelLoad, SpreadDelaySeconds and ConnectedRegions on every HazardZones region. Current MatchService calls WildfireSpreadService.Initialize for Cinderline, and that service rejects region data without these fields. Fire propagation is not the same graph as player travel Routes.


## P0 — Canonical manifest pipeline and marker parity

Source review: [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]].

The current PR stack has three non-equivalent map representations: PR #21 authored YAML; independent hard-coded Studio generator/validator tables; and the PR #35 hand-authored Luau MapManifestCatalog/Compiler. The compiler omits Interactions, ObjectivePoints and ExtractionRegionId. The generated Workspace prototype is therefore not proven to represent the YAML or compiled manifest.

**P0 implementation tasks**
1. Repair all 15 incorrect ObjectivePoint ObjectiveId/RegionId rows in Rookery, Ashglass and Cinderline.
2. Add explicit ExtractionRegionId to the canonical typed schema. Correct Forgotten Valley to FV_MOUNTAIN_EVAC_ROUTE and Ashglass to AF_SHIPPING_BAY; replace last-region-index placement in the generator.
3. Resolve the Rookery RF_RESTORE_PUBLIC_LIGHTS dependency mismatch from canonical design. Latest Ashglass AF_RESTORE_SAFETY_LIGHTS dependency is empty and matches the generator/validator.
4. Generate both Luau projections and Studio authoring inputs from one normalized manifest parsed from vault YAML. Include source revision, schema version and normalized content hash.
5. Extend MapManifestCompiler output with typed Interactions, ObjectivePoints and ExtractionRegionId. Fail closed on duplicate/missing IDs, invalid point-to-interaction/objective/region links, optional/required drift and extraction mismatch.
6. Validate every ServerStorage marker against the immutable compiled manifest. MapLoader must not accept a template merely because the expected folders exist.
7. Replace the validator's independent hard-coded expected table with assertions against the compiled normalized manifest.
8. Add CI negative fixtures for corrupt ObjectiveId, InteractionId, RegionId and ExtractionRegionId, plus template parity tests.
9. Keep static CI, Studio TestService Play/Run, StudioTestService multi-client simulation and physical traversal evidence as separate gates. Do not call a greybox validator result a gameplay or production-ready pass.

**Acceptance evidence**
- All five manifest files pass schema and full cross-reference validation.
- Compiled and generated normalized hashes match their source revision.
- Each non-final objective has the approved server-owned point/interaction binding; final escape uses the separate extraction marker.
- Each map's extraction marker is in its explicit approved ExtractionRegionId.
- All server template markers exactly match compiled IDs, regions and approved runtime attributes.
- 1v1 objective/extraction tests pass in Studio Play/Run, followed by physical traversal, accessibility and device review.
- No map changes RuntimeReady until the full readiness contract passes.


## P0 — Runtime interaction and extraction marker parity

See [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]].

The inspected ObjectiveInteractionAdapter requires ObjectiveId, approved finite ProgressAmount, non-negative InteractionCooldownSeconds and ProximityPrompt, and requires at least one point per non-final objective. It validates match phase, Survivor role, living character, distance, line of sight and cooldown before progress. It does not consume InteractionId or RegionId, compare points with InteractionDefinitions, validate the exact MapVersion, or explicitly validate anchored/server-owned point state.

EscapeCoordinator requires ExtractionMarkerId, InteractionCooldownSeconds and ProximityPrompt and independently checks match/role/phase/readiness, marker ID, distance, line of sight and cooldown. It does not validate ExtractionRegionId against the map contract. PR #21's current generated extraction marker uses ExtractionId and omits cooldown, so it is incompatible with this runtime adapter contract.

Extend the P0 exit gate to require:
- Complete compiler point-to-interaction-to-objective-to-region crosswalk; adapter attribute checks alone are insufficient.
- Exact MapId/MapVersion binding for every point and extraction marker.
- Exact ExtractionMarkerId and ExtractionRegionId parity with the compiled map manifest.
- Server-owned/anchored world markers and independent state/range/LOS/phase/cooldown/rate checks.
- No use of ProximityPrompt.Enabled as the only authorization rule; Creator Hub documents that prompt events can be fired while server Enabled is false.
- Approved runtime progress/cooldown values only; no synthetic values added to clear initialization.


## Exact ObjectivePoint cross-reference gate

PR #21's draft Cinderline manifest binds all six ObjectivePoints to the pump objective and water-tank region even though its own interaction records are distinct. The PR validator checks only ID/region existence, so this can pass. Add one compiler-generated point contract requiring exact PointId/InteractionId → ObjectiveId → RegionId → world-instance mapping for all five maps. Mutating a point to a different but valid ID must fail. Review [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]] before importing any PR #21 manifest.


**PR #21 defect scope:** the manifest point-binding audit found 15/30 ObjectivePoints misbound across RookeryFairgrounds, AshglassFoundry and CinderlineRidge; HollowForest and ForgottenValley match. Fix all affected point tables and add a single exact tuple validator generated from the canonical manifest. Do not close this as a Cinderline-only defect.


**PR #21 graph follow-up:** fix RF_RESTORE_PUBLIC_LIGHTS in generator/validator to preserve its current PR #21 YAML prerequisite RF_RESTORE_FAIR_POWER. Separately resolve the cross-authority AF_RESTORE_SAFETY_LIGHTS decision: vault-canonical YAML requires AF_LOCATE_CONTROL_STATION, while current PR #21 YAML/generator/validator all use no prerequisite. Also normalize RequiredPlayers=1 for every required objective; RequiredProgress remains TBD. See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].


## P0 — Branch reconciliation and MatchPlace runtime composition

See [[Development Intelligence/Deep Research - Five-Map Branch Stack Reconciliation and MatchPlace Runtime Composition Audit 2026-12-27]].

**Candidate base:** PR #40 lineage, because it descends from PR #24's five-map loader/controller contract through the PR #25–#37 runtime service stack. The PR #21 map-authoring branch is divergent (176 ahead / 76 behind against PR #40 at the inspected heads). Do not merge it wholesale. Port YAML/SharedCatalog/Studio authoring content selectively and repair it before integration. PR #34 compiler/catalog blobs are identical to the PR #35/#40 copies; do not re-merge them. MapCatalog.lua is byte-identical on the PR #21 and PR #40 heads.

**P0 runtime composition tasks**
1. Construct MatchService and all of its injected dependencies in the MatchPlace composition root.
2. Construct/start MatchRuntimeService before MatchArrivalService starts. It must subscribe to RosterCompleted, ProfileLoaded and PlayerRemoving before admission events are emitted.
3. Add/finalize missing dependencies from the current 43-module readiness contract: RewardPolicy, ResultRetryScheduler, RewardRetryScheduler, ReturnRetryScheduler, DisconnectPolicy, SurvivorVictoryPolicy, MatchResultsStoreProvider and ReturnFailurePolicy.
4. Upgrade readiness validation from ModuleScript presence to explicit dependency/contract checks or add a separate composition integration self-test. Do not call module presence proof of startup correctness.
5. Resolve the legacy controller vs ThreatService split. MatchService currently invokes MonsterControllerService/DisasterControllerService and does not call ThreatService; ThreatService requires an injected AbilityRuntime that is not present or composed.
6. Implement AbilityRuntime with its six required methods and approved per-ability effect owners. Add it to the readiness contract and construct/inject it per match.
7. Select one canonical interaction path. MatchService currently wires ObjectiveInteractionAdapter; TrustedInteractionAdapter is present but not wired and expects manifest.Interactions fields not emitted by the compiler.
8. Add tests for construction order, event subscription-before-producer, partial startup rollback, late profile readiness, disconnect during startup, MatchService initialization, ability request lifecycle, and adapter cleanup.
9. Keep all maps DesignOnly / RuntimeReady=false while any compiler, template, service graph, policy, effect or Studio gate remains open.

**Evidence boundary:** the PR #40 bootstrap, readiness gate, service directory and MatchService/MatchRuntimeService source were inspected. GitHub check-runs returned zero check runs for PR #21, #35 and #40 heads. PR descriptions report static checks/tests authored but not executed in Studio. No live match or Studio runtime result is asserted.


## PR #35 / PR #40 source delta — retain improvements, close integration gaps

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

Retain the newer PR #35 MapLoader behavior in the integration target: full nine-field template/catalog version comparison, eleven unique Survivor spawns, EmbodiedHunter/EnvironmentController spawn exclusivity, PrototypeOnly rejection and positive/negative template fixtures. This is a real improvement over the earlier branches; do not rewrite it back to MapVersion-only or unconditional ThreatSpawn logic.

Remaining blockers:
- PR #35 MapManifestCompiler reads the manually maintained Luau MapManifestCatalog rather than YAML; it omits Interactions, ObjectivePoints and ExtractionRegionId.
- TrustedInteractionAdapter exists but is not supplied manifest.Interactions and is not injected by the inspected MatchService; MatchService still uses ObjectiveInteractionAdapter.
- The Objective interaction path does not atomically consume manifest-required item quantities.
- PR #40 ThreatService is not wired into MatchService or MatchPlaceBootstrap and has no concrete AbilityRuntime implementation in the inspected service tree.
- ThreatAbilityCatalog uses generic EFFECT_<AbilityId> IDs and TBD profiles rather than approved concrete handler mappings.
- Cinderline WildfireSpreadService requires FuelLoad, SpreadDelaySeconds and ConnectedRegions on actual HazardZones instances; the compiler/catalog does not emit/apply a complete WildfireRegionSet.
- MatchPlaceReadinessGate module-presence checks do not prove service composition or runtime Start/Destroy wiring.

Do not mark these closed until one integrated branch contains generated manifest provenance, interaction point crosswalk, atomic item actions, Threat effect runtime, Wildfire region state and recorded Studio evidence.


## Extraction marker region is a first-class manifest field

PR #21's builder currently places extraction markers in the last ordered map region, while the validator checks only one marker count. This misplaces Forgotten Valley relative to its manifest; Ashglass PR #21 YAML/builder also conflicts with the canonical dossier (AF_BREAK_ROOM_SHELTER vs AF_SHIPPING_BAY). Add explicit `ExtractionRegionId` to the compiled manifest, use it for generation and validate the marker ID/region/world instance/readiness objective tuple. See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].


**Threat UI/presentation integration:** PR #40 adds server request/status methods but no Threat-specific client controller or RemoteEvent transition publisher was found in that branch. Add a versioned snapshot/event bridge (match/map identity, request ID, revision, stale-event handling and reconnect recovery) plus the approved Disaster/Threat UI, camera and input controller. Keep a UI design proposal separate from actual client and server implementation evidence.


## Follow-on PR landscape and interaction transaction evidence

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

PR #46 adds MatchRuntimeService/results/reward/disconnect policy modules but does not change MatchPlaceBootstrap; PR #50 is a design-only composition contract; PR #53 adds an all-five-map readiness gate on a separate branch; PR #54 adds an anchored/prompt-enabled/rate-limited ProximityPrompt adapter and atomic match-local InventoryService on main. PR #54's adapter explicitly rejects required-item markers until the transaction adapter is integrated, does not call InventoryService, and does not combine inventory commit with ObjectiveService progress.

The integration plan should preserve PR #54's marker security checks but implement a single coordinated Objective + Inventory transaction, then compose the adapter and InventoryService into the selected five-map MatchPlace source line. Do not claim that the presence of either module closes the item requirement contract.


## Objective interaction security controls from PR #54

Preserve these candidate controls when integrating the five-map objective/extraction adapters: server-side Prompt.Enabled check; active-map/marker/prompt parent identity; anchored/queryable marker; allowed phase and living character; server range and LOS; per-marker cooldown; player token-bucket attempt limit; stable unique marker IDs; and server-authored progress/action amounts.

PR #54 still deliberately rejects required-item markers with `RequiredItemAdapterNotIntegrated`. Its InventoryService has atomic multi-item transaction primitives, but the prompt adapter does not inject/call it and ObjectiveService progress remains separate. Implement a single coordinator that atomically couples inventory input/revision/OperationId and objective progress, with deterministic replay and failure rollback. Do not relax the rejection until that coordinator is composed and tested. PR #54 is main-based; reconcile its Afterlife* marker attributes with the five-map compiler/schema before porting.


**Objective + Inventory transaction ownership:** InventoryService's PR #54 ApplyInventoryTransaction commits only inventory state. ObjectiveService separately commits objective progress. A sequence of those two calls is not atomic. Add a transaction coordinator with shared OperationId and prepare/commit semantics across both owners, or a durable saga/outbox with reconciliation and compensation. Required failure cases include item validation, objective state change, stale inventory revision, duplicate/conflicting request, service interruption and compensation. Keep the PR #54 RequiredItemAdapterNotIntegrated rejection until this transaction boundary exists and is tested.


## Additional source-line reconciliation — PR #24–#27 and PR #51–#55

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]].

- PR #24–#27 add a separate stack of loader, gameplay transaction service modules, results/returns, MatchService updates and shutdown coordinator, but do not change MatchPlaceBootstrap. Do not mark those service ports composed.
- PR #33 identity test only proves the five identity fields and DesignOnly gate, not full manifest parity.
- PR #36 SurvivorStateService and PR #37 CombatService provide candidate domain owners; PR #40 ThreatService still needs a concrete AbilityRuntime adapter.
- PR #51 adds admission departure reconciliation and bounded match-start retries to MatchRuntimeService but does not compose bootstrap.
- PR #52 corrects Threat disconnect idempotency commit order; add explicit failure/retry/duplicate tests because the PR adds no test file.
- PR #53 all-five readiness gate is a separate branch and must be included in the selected release base deliberately.
- PR #54 adds anchored/prompt-enabled/rate-limited ProximityPrompt validation and an InventoryService primitive but still rejects RequiredItem markers; it does not implement cross-domain objective/inventory atomicity.
- PR #55 OD-069 matchmaking policy is main-based and separate.

No branch is the complete implementation. The next source work must select and document one integration base, port only approved modules, resolve overlapping source contracts and add a composition-root test before map runtime work proceeds.
