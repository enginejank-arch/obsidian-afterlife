# Ruined Season — V1 Map Portfolio and Authoring Standard

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-MAP-PORTFOLIO-001  
**Version:** 1.0  
**Status:** Owner-approved content scope; detailed map content proposed; implementation not authorized by this document  
**Authority:** Obsidian vault. This file is the design navigation and shared map contract.

## 1. V1 scope decision

Ruined Season V1 targets five dedicated threat/map combinations across two mechanically distinct survival pillars.

| MapId | Display name | Pillar | Player-controlled role | Signature survival problem |
|---|---|---|---|---|
| HollowForest | The Hollow Forest | Monster survival | The Warden | Avoid being tracked, trapped and pursued through woodland/facility spaces |
| RookeryFairgrounds | Rookery Fairgrounds | Monster survival | The Bellman | Read misdirection, break predictive routes and escape a staged hunt |
| AshglassFoundry | Ashglass Foundry | Monster survival | The Breaker | Survive committed heavy attacks and manage dangerous industrial routes |
| ForgottenValley | The Forgotten Valley | Disaster survival | The Tempest / Disaster Controller | Restore services and evacuate while storm, flood and infrastructure failures reshape routes |
| CinderlineRidge | Cinderline Ridge | Disaster survival | The Wildfire / Disaster Controller | Control fire spread and smoke routes while establishing a viable evacuation corridor |

The five-map total and two-pillar split are V1 scope requirements. The three new names and detailed threat/map concepts are accepted working design proposals for content authoring; final narrative, visual assets and numeric tuning remain subject to their specific approval gates.

## 2. Minimum match-start requirement

Every one of the five map/threat combinations must support a match beginning with exactly:
- one Survivor;
- one human-controlled threat player.

The minimum is one Survivor versus one player-controlled controller (1v1). It is not a tutorial-only or private-test exception. It must be a supported match configuration.

This minimum is also the baseline from which matches scale up to the fixed 12-player maximum under OD-060. The standard match maximum is fixed at 12 total participants: exactly one human Threat Controller and 1–11 Survivors. The valid minimum remains 1 Survivor + 1 human Threat Controller. No AI replacement or second Threat Controller is permitted by this standard composition.

### 1v1 objective rules

- Every required objective must be completable by one Survivor acting alone.
- RequiredPlayers must be 1 for every required objective unless an explicitly approved later decision changes the rule.
- RequiredPlayers currently represents distinct lifetime contributors in the ObjectiveService source; it does not represent simultaneous co-op. The manifest/compiler must preserve that distinction and must never introduce a two-person interaction as a hidden gate.
- Parallel branches mean the Survivor may choose the order, not that tasks require concurrent participants.
- No required task may depend on voice chat, a second Survivor, a second controller, trading, a one-time rare drop, a paid item, or simultaneous switches.
- Each required item must have at least two viable acquisition paths or an approved deterministic recovery path. If a required action can be completed without an item, a basic fallback interaction must exist.
- No map may require the Survivor to split attention across two simultaneous timed objectives.
- Optional objectives never gate extraction readiness.
- Extraction readiness and the individual Survivor's escape are separate states.

## 3. The two pillars must remain mechanically distinct

### Monster survival

The threat is an embodied hunter with movement, sensory, pursuit and/or attack capabilities. The Survivor reads the monster's physical presence and behavior, breaks pursuit, chooses cover/routes, disarms or avoids traps, and commits to objectives during recovery windows.

A monster map may contain ordinary environmental hazards, but it must not secretly become a disaster-controller map.

### Disaster survival

The threat player controls an environmental system rather than a conventional melee monster. The controller chooses bounded hazard placement, timing, pressure direction and escalation. The Survivor reads forecast cues, changes route, protects infrastructure, restores services, reaches shelter/high ground and prepares evacuation.

Disaster control is not omnipotent map editing. The controller cannot directly complete objectives, permanently delete required routes, disable every shelter, or produce unavoidable global damage.

## 4. Shared map package contract

Every V1 map specification and future manifest must define:

1. Stable MapId, MapVersion, ContentRevision and catalog-version references.
2. One ThreatArchetypeId and one player-controller role.
3. Survivor spawn candidates, controller start/anchor, protected opening state and spawn exclusion volumes.
4. A named region graph with landmarks, route edges, alternate routes and protected corridors.
5. Required objective DAG, optional objectives, failure propagation and extraction readiness.
6. Resource regions, resource node definitions, item references and fallback acquisition paths.
7. Shelter zones, BuildableIds, corresponding KitItemIds, placement exclusions and damage states.
8. Threat abilities/hazards with tell, anticipation, active effect, response, recovery, expiry and cleanup.
9. Extraction markers and individual escape validation.
10. Audio, captions, visual warning equivalents, reduced-effects behavior and touch/gamepad inputs.
11. Streaming/performance assumptions and a map-specific validation suite.
12. An unresolved-value register. A required TBD prevents production compilation.

## 5. Shared navigation and route design

Every map must offer:
- an immediately understandable opening objective and a safe orientation moment;
- readable landmarks so a Survivor can navigate without voice chat;
- at least two viable routes between critical regions or a documented alternate recovery route;
- a protected opening route from Survivor spawn to the first meaningful action;
- an extraction approach that cannot be permanently blocked by threat abilities, buildables, environmental hazard or random resource depletion;
- distinct risk/reward regions with fallback supplies for mandatory objectives;
- a map board and preset pings that carry all essential instructions without voice chat.

The actual geometry, dimensions, traversal time and line-of-sight metrics are deliberately TBD until a greybox exists. Map routes must be measured in the running prototype rather than guessed from a written map.

## 6. Shared match beat model

Each map follows the same high-level lifecycle while using different interaction content:

- Arrival and orientation: spawn safety, first objective clarity, basic controls and first threat cue.
- Setup: obtain basic supplies and choose a safe first route.
- Main pressure: complete required objective branches while the controller uses bounded, readable pressure.
- Escalation: later objectives are more exposed; existing completed progress remains durable unless a specific reversible state is defined.
- Extraction readiness: the map's final prerequisite is complete and the extraction marker is activated.
- Individual escape and result: each Survivor's result is recorded separately; match outcome follows the approved match policy.

An 8–12 minute duration may be used as an initial playtest tuning band, but is not an approved timer or guaranteed match length.

## 7. Identifier and catalog rules

Never overload one string identifier for multiple object classes.

- MapId identifies the map.
- ObjectiveId identifies one objective node.
- InteractionId identifies one authored player interaction.
- ItemId identifies an inventory item.
- KitItemId identifies an inventory item consumed to place a structure.
- BuildableId identifies the world structure definition.
- RecipeId identifies a crafting recipe.
- ResourceId identifies a resource-node definition.
- AbilityId identifies a threat ability.
- MarkerId identifies a server-authored map marker.

A kit item and the structure it creates are separate definitions joined by an explicit catalog mapping. Preserve older candidate IDs as historical provenance; use versioned migrations before renaming any existing ID.

## 8. Runtime compatibility and implementation gaps

The current canonical MapLoader statically allows only ForgottenValley and HollowForest, and its map template expects SurvivorSpawns, one ThreatSpawn BasePart, ObjectiveDefinitions, ResourceSpawns and ShelterZones. New map IDs are therefore not runtime-ready.

The existing source does not yet pin MapVersion or ObjectiveGraphVersion in MapContext. The rich manifest fields are not consumed by MapLoader. The current ObjectiveService accepts caller-supplied progress amounts through its legacy method, does not itself validate the actual world interaction/range/line-of-sight/phase, caps interaction ledgers at fixed counts, and stores a team-level final-escape boolean rather than individual escape outcomes.

Disaster-controller architecture also needs an explicit decision: the player directs the environment through a server-authoritative controller interface, while the present MapLoader requires a ThreatSpawn BasePart. Do not fabricate a physical DisasterController avatar or use an arbitrary invisible part as a finished design. The future compiler/bootstrap must provide a safe compatibility representation and a controller-only role context without granting a melee character body by accident.

Required future systems include a versioned MapManifestCompiler, immutable MatchContext, trusted world-interaction adapter, environment/hazard effect owner, server-owned threat ability definitions, extraction readiness plus per-player EscapeCoordinator/SurvivorStateService, and MatchPlace wiring. These are documented requirements, not current implementations.

## 9. Five-map specifications

- [[Games/Project 001 - Ruined Season/Design/Maps/01 - Hollow Forest Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/02 - Forgotten Valley Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/03 - Rookery Fairgrounds Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/04 - Ashglass Foundry Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/05 - Cinderline Ridge Map Specification]]

Machine-readable design-only manifests are stored in the adjacent Manifests folder:
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/HollowForest.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/ForgottenValley.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/RookeryFairgrounds.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/AshglassFoundry.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/CinderlineRidge.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1]]

All five map manifests are RuntimeReady=false until geometry, numeric catalogs, approved asset provenance, version pinning and compiler/runtime validation are complete.

The shared catalog explicitly separates ItemId, KitItemId, BuildableId and RecipeId. Candidate definitions are not owner-approved numeric balance or production item grants.

## 10. Validation and integration handoffs
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]] — proposed map-by-map 1v1 greybox acceptance scenarios.
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] — source and runtime integration gaps in priority order.

## 11. Acceptance gates

A map can be marked authored only when its graph, regions, spawn candidates, resource fallbacks, structure rules, ability cues, extraction marker and required assets are represented in a versioned manifest. It can be marked runtime-ready only after the compiler produces a deterministic validated projection and the map is loaded through the canonical MatchPlace runtime. It can be marked playable only after server-authoritative objective interactions, combat/environment state, individual escape, disconnect/result lifecycle and platform/device behavior are verified.

A passing static specification review is not a passing runtime test.


## Social lobby design reference

The shared social hub's player experience, environment and five-destination presentation are specified in [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document]]. The lobby is a separate social staging space, not a sixth gameplay map. The Junction is a working design proposal pending owner review.


## 12. Social lobby, match capacity and expansion boundary — 27 December 2026

- Social Waiting Room capacity is 1–24 members under OD-066. A one-player lobby is valid but cannot start a match.
- Standard match capacity is 2–12 under OD-060, with exactly one human Threat Controller and 1–11 Survivors.
- Matchmaking targets 12 participants over an approximately 30-second fill window; a valid full roster starts immediately, and a valid underfilled roster of at least 2 may start at expiry.
- Whole queued groups remain indivisible under OD-065. Approved parties of 2 or 3 remain intact Survivor groups under OD-067. Post-match continuation is opt-in under OD-068.
- The V1 lobby has exactly these five destination pairings. Additional threats/maps are tracked separately in [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] and are not V1 destinations or runtime-ready content.


## Complete audio production authority

All V1 map soundscapes, Threat signatures, regional emitters, ambience states, disaster warning grammar, audio accessibility equivalents and Studio MCP acceptance requirements are specified in [[Production/Ruined Season Audio Production/Ruined Season Complete Audio Design Bible and Event Catalog]]. Map-specific audio must use the approved RegionId/MapVersion and actual gameplay event contracts. Do not invent emitter placements, ability cues, timings or audio asset IDs. Audio implementation and acceptance remain separate from map design approval.


## Audio research and prototype audit update

The current audio implementation authority includes verified AudioPlayer/AudioEmitter/AudioListener lifecycle, permission, spatialization, loading and acceptance details. Before implementation, Codex must also read [[Production/Ruined Season Audio Production/Legacy Audio Prototype Audit and Migration Checklist]] and must not copy the legacy vault prototypes unchanged. UI and map audio success cues remain gated by authoritative state; critical information must retain visual/text equivalents.


## Audio event contract cross-reference

See [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]] for authoritative sound-trigger semantics. Audio is presentation only and consumes safe, server-authoritative, revisioned outcomes. Never treat a client intent, UI click, local countdown, prompt completion or animation marker as proof of gameplay success. Success cues follow committed domain state; stale revisions and duplicate EventIds/OperationIds are ignored. Critical audio retains visual/text equivalents.


## Source implementation and readiness cross-reference — 27 December 2026

The five-map design portfolio remains the content authority. Current source status is tracked separately in [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]] and [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].

The default Afterlife `main` branch still reflects the older two-map implementation. Feature branches contain five-map registry/controller-mode/runtime work and a separate greybox authoring pipeline, but they are divergent. The runtime branch's MapCatalog keeps all five maps `RuntimeReady=false` with version values `TBD`; do not interpret source registration or generated metadata as runtime readiness.

Keep the map portfolio's design/runtime/verified-playable distinctions intact. Every map must still pass the solo 1v1 objective path, physical traversal, server-authoritative interaction, controller-mode, extraction, streaming, accessibility and device acceptance gates before it can be called playable.


## Five-map source reconciliation cross-reference

See [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] before implementing map-specific audio. It records the verified distinction between the game's two-map default-branch MapLoader and the separate five-map implementation branch, the MapCatalog RuntimeReady/version blockers, exact objective/hazard internal event contracts, and unresolved AbilityId-to-EffectDefinitionId mappings. Do not infer runtime readiness from registry entries or a feature-branch static source review.


## Manifest-to-runtime conformance findings

The next implementation handoff is [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]. It records exact mismatches among the five YAML manifests, SharedCatalog, MapManifestCatalog, greybox generator/validator and server adapters. Do not treat map ID/reference coverage as proof of runtime compatibility: generated objective/extraction markers and ability definitions currently omit fields required by runtime adapters, and the validator's hard-coded expected dependency table is not a YAML validator; a direct cross-check found at least one conflict for Rookery RF_RESTORE_PUBLIC_LIGHTS (the YAML depends on RF_RESTORE_FAIR_POWER, while the validator expects no dependency).

Keep all five manifests design-only and RuntimeReady=false until the canonical manifest compiler, marker adapters, item-consumption transaction, effect bindings, template hierarchy and physical traversal checks agree.


## Codex implementation handoff

Use [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]] for map runtime and greybox tasks. The prompt routes to the canonical portfolio, branch reconciliation and manifest conformance audit; it preserves the distinction between design, prototype, runtime-ready and verified-playable map states.


## 9. New manifest and Threat stack audit references

Before using PR #21 manifests or PR #40 Threat source as implementation-ready inputs, review:
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]] — identifies repeated ObjectivePoint ObjectiveIds/regions in Rookery, Ashglass and Cinderline draft manifests, plus the Ashglass extraction-marker-region discrepancy.
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]] — reconciles the newer 21-ID Threat catalog and ThreatService, AudioProfileId/EffectDefinitionId placeholders, missing AbilityRuntime and client transition event bridge.

The PR #21 manifest/greybox branch and PR #40 Threat/MatchPlace branch are divergent. Do not infer their integration from each PR's independent static validations. All five maps remain design/prototype-only until manifests, templates, effect owners, profile bundles, route/collision traversal and runtime tests reconcile on one approved stack.


## Runtime controller-mode contract

The five approved V1 pairings divide into exactly three embodied hunters and two environmental controllers. Code-facing modes must be normalized to:
- `EmbodiedHunter`: physical ThreatSpawn only; no ControllerAnchor.
- `EnvironmentController`: ControllerAnchor only; no ThreatSpawn and no physical monster Threat placement.

The YAML manifest value `environment-controller` maps explicitly to the internal `EnvironmentController` enum. The greybox-authoring MapLoader currently violates this split by requiring ThreatSpawn for all five maps. See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]] before accepting branch integration or Studio authoring output.


## Manifest/compiler point integrity and branch-stack correction

The PR #21 YAML/greybox branch is not automatically integrated with the newer PR #35/40 compiler/ThreatService branch. Both are draft and their branch heads are divergent. The PR #40 code-side MapManifestCatalog/MapManifestCompiler currently omits the YAML Interactions and ObjectivePoints collections, so the compiler cannot currently enforce the point-to-objective/region crosswalk even after YAML rows are corrected.

See:
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]

Treat Rookery, Ashglass and Cinderline PR #21 objective-point mappings as blocked until corrected and validated by one canonical compiler input/output. The Studio greybox validator validates generated prototype models against hard-coded expectations, not the YAML itself. A successful prototype validator result cannot approve YAML manifest conformance or runtime readiness.

## Cross-map streaming and runtime animation gate — 27 December 2026

All five map specifications inherit the place-level Workspace streaming and client stream-lifecycle requirements in [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] and the detailed tests in [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]].

Map authoring must identify coherent region/model groups and all required traversal, spawn, objective, shelter, resource and extraction assets, but it must not assume Workspace streaming settings can be configured from Luau. Inspect the actual MatchPlace Studio properties. ModelStreamingMode.Atomic is an initial-descendant guarantee only; late-added objects and stream-out/re-stream cycles require explicit client lifecycle handling.

Threat/NPC animation integration inherits the [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]: Animator creation/replication owner is explicit, server-controlled NPC tracks are started on the server, track instances are reused, and animation markers never control combat or objective outcomes.

No map is runtime-ready from these specifications alone. Physical Studio traversal, selected streaming settings, actual device profiling, two-client Threat animation replication and the five-map test packet remain required gates.

## Asset dependency, permission and collision gate — 27 December 2026

Each map's production asset manifest must distinguish design IDs from Roblox asset IDs and include exact owner/source rights, asset type, moderation, dependency asset IDs, privacy/permission mode and target UniverseId permission. Mesh texture maps, decals, animation assets, audio assets, model/package children and embedded scripts are part of the permission/review closure; top-level Model insertion does not prove runtime readiness.

The Roblox Asset Privacy toggle applies only to new Images/Decals/Meshes, while audio/animations/models/packages/MeshParts have their own permission workflows. Game-level permission to Restricted assets is permanent; validate in a development UniverseId first and require owner approval before production grants.

Every map asset also requires a render/collision separation record: collision proxy ID, CollisionFidelity/Precision, RenderFidelity and traversal evidence. CollisionFidelity Precise is still not an exact visual match and can be expensive. Inspect collision visualization and test actual route openings, shelters, resource/objective interactions, cover, extraction and high ground with the supported player rig.

No map is RuntimeReady because all files imported or a thumbnail renders. Missing/denied dependencies and collision mismatch are blockers.


## Canonical manifest pipeline and extraction-region defect — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]] before further map authoring or runtime integration. The latest PR #21 source review confirms 15/18 incorrect ObjectivePoint rows in Rookery, Ashglass and Cinderline; the Studio generator/validator use their own hard-coded tables rather than the YAML. PR #35's hand-authored Luau compiler projection omits Interactions, ObjectivePoints and ExtractionRegionId, so the full point/template crosswalk cannot be checked.

The same audit identifies a generator extraction placement bug: the generated marker uses the last listed region, placing Forgotten Valley's marker in the Underground Shelter and Ashglass's in the Break Room Shelter rather than the intended Mountain Evac Route and Shipping Bay. The validator checks only marker count. Add an explicit ExtractionRegionId, compile it and compare every generated/server template against the same canonical manifest. All five maps remain DesignOnly / RuntimeReady=false.


## Branch reconciliation and MatchPlace composition — 27 December 2026

Before integrating five-map content into runtime, follow [[Development Intelligence/Deep Research - Five-Map Branch Stack Reconciliation and MatchPlace Runtime Composition Audit 2026-12-27]]. PR #40 is the candidate runtime base because it descends from PR #24's loader contract and the subsequent MatchPlace service lineage. PR #21's authoring branch is divergent; port its map YAML, SharedCatalog and Studio tooling selectively after repairing the data and making the canonical manifest pipeline real. PR #34's compiler code already exists byte-for-byte in the PR #35/#40 lineage.

The current PR #40 bootstrap still does not compose MatchService or MatchRuntimeService, eight readiness modules are missing, ThreatService lacks AbilityRuntime and is not connected to MatchService, and the two interaction adapter paths need one canonical owner. All maps remain DesignOnly / RuntimeReady=false.


## Latest source integration boundary — PR #35 / PR #40

The newer source line contains a more complete candidate MapLoader than the older greybox-authoring branch: it validates the full nine-field catalog bundle, eleven unique Survivor starts and the EmbodiedHunter/EnvironmentController spawn split. It also contains authored template-contract tests. These are candidate source improvements, not merged or Studio-verified release evidence.

The newer compiler still consumes a hand-maintained Luau MapManifestCatalog rather than the YAML manifests and omits Interactions, ObjectivePoints and ExtractionRegionId. PR #40's ThreatService is not yet connected to MatchService/MatchPlaceBootstrap through a concrete AbilityRuntime. See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]]. All five maps remain design-only and RuntimeReady=false.


## Extraction-region semantic gate

Each map must have an explicit approved extraction region in its manifest, distinct from its final readiness objective and individual escape outcome. Generation/validation must resolve the marker to that exact RegionId; array ordering or the last region in a list is not a location contract. PR #21 currently misplaces Forgotten Valley and conflicts with the canonical Ashglass extraction approach. See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].
