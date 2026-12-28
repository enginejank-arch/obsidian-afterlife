# Ruined Season — Map Manifest and Objective Graph Design

**Version:** 1.0  
**Status:** Five-map V1 content scope approved by OD-063; detailed manifests remain design-only and runtime implementation pending  
**Scope:** Versioned map configuration, objective graph design, streaming classification and content ownership for the five V1 map/threat combinations. The original Forgotten Valley/Hollow Forest sections preserve the first two map specifications and stable objective IDs.  
**Execution boundary:** Design only; no map assets, source code, Studio work or tests were created.

---

## 1. Purpose

Define explicit, versioned content manifests for the owner-approved five-map V1 scope (OD-063), built on one shared match foundation and two distinct survival pillars. Monster maps use embodied hunters; disaster maps use player-controlled environmental systems. The original Forgotten Valley and Hollow Forest graph proposals are retained as the first map specifications, not the complete V1 roster.

This document proposes the manifest schema and first-pass objective graphs. Exact map dimensions, assets, coordinates, timers, numeric balance, PlaceIds and final win-condition thresholds remain unapproved.

## 2. Shared manifest envelope

Every map manifest should include:
- SchemaVersion, MapId, MapVersion and ContentRevision.
- DisplayName, theme, short player-facing premise and map-specific threat archetype.
- Required and optional service identifiers.
- Required asset/model/folder/marker identifiers.
- Survivor and threat spawn marker IDs.
- ObjectiveGraphVersion and objective node/edge definitions.
- ResourceNodeSetVersion and region definitions.
- ShelterRegionSetVersion and buildable tags.
- RecipeCatalogVersion and allowed RecipeIds.
- ThreatAbilityCatalogVersion and allowed AbilityIds.
- Escalation schedule and phase modifiers.
- Day/night profile and Blackout event compatibility.
- LightingProfileId, AudioProfileId and localization keys.
- Streaming classification and performance budget profile.
- Accessibility cues and low-effects presentation profile.
- Cleanup ownership tags and manifest validation rules.

The manifest contains identifiers and configuration, not arbitrary executable scripts. Unknown required service IDs, duplicate IDs, missing required assets, invalid graph edges or unsupported schema versions fail closed.

## 3. Objective graph semantics

ObjectiveService owns runtime progress; the manifest owns immutable graph definitions.

Each node defines:
- ObjectiveId, version, display text key and objective type.
- Prerequisite ObjectiveIds.
- Required interaction type and server-owned interaction marker ID.
- Required item/resource tags, if any.
- Required progress count or completion predicate.
- Optional/required classification.
- Failure conditions and downstream behavior.
- Eligible roles and allowed match phases.
- Visibility policy and map narrative cue.
- Reward hint only; RewardService owns actual grant rules.

The graph must be acyclic unless a future explicitly versioned repeatable-objective model is approved. Completion is idempotent. Optional objective failure cannot automatically invalidate the main escape path.

## 4. Map A — The Forgotten Valley

**Theme:** Abandoned mountain town after catastrophic storm and flooding.  
**Threat:** DisasterController, player-controlled environmental pressure.  
**Core fantasy:** The team repairs and prepares a damaged town while the opposing player directs storm, flood and infrastructure hazards.

### Proposed content zones

- Residential district: basic wood, cloth and food discovery; accessible shelter candidates.
- Civic/emergency district: communications and emergency equipment.
- Utility district: generator/power infrastructure and electrical components.
- Flood corridor: dynamic water/hazard routing and flood-defense locations.
- Mountain evacuation route: route clearance and final evacuation staging.
- Underground shelter: temporary refuge and regrouping, not an invulnerable endpoint.

Zone names are content labels, not approved final map names or coordinate claims.

### Proposed required objective chain

1. **Restore Emergency Power** — recover required electrical materials and restore a designated emergency power system.
2. **Restore Emergency Communications** — bring the emergency communications system online; may depend on power or an alternate map-defined route.
3. **Secure Evacuation Route** — clear or repair the required route through the damaged valley.
4. **Prepare Evacuation** — stage the required evacuation supplies and activate the evacuation point.
5. **Evacuate** — eligible survivors reach and complete the final evacuation interaction.

The exact dependency between power and communications, whether the route can be repaired in parallel, and how partial survivor evacuation affects the result require content approval.

### Optional objective families

- Rescue or locate isolated survivors.
- Recover medical supplies.
- Restore secondary lighting or emergency beacons.
- Reinforce flood defenses.
- Recover emergency equipment from flooded buildings.

Optional objectives should create meaningful choices, not mandatory chores disguised as side content.

### Threat counterplay design

DisasterController pressure should be area-based and telegraphed. Survivors need time to respond, repair, relocate or use alternate routes. The threat interface may show aggregate survivor activity, not exact hidden survivor positions. Every hazard should have a defined warning cue, effect window, counterplay and recovery rule.

### Blackout interaction

The shared Blackout event may interrupt electrical systems, reduce visibility and make emergency lighting important. It must not permanently lock a required objective. Each power-dependent objective needs an alternate recovery path or bounded repair loop.

## 5. Map B — The Hollow Forest

**Theme:** Dense mysterious forest surrounding an abandoned research facility.  
**Threat:** Warden, directly player-controlled creature.  
**Core fantasy:** Survivors explore, manage noise and information, build limited protection and complete an escape plan while the Warden hunts and shapes the environment.

### Proposed content zones

- Forest edge: initial orientation, low-risk resource discovery and route choices.
- Deep woodland: higher-risk materials, concealed paths and Warden territory.
- Abandoned research facility: information, access and escape-system objectives.
- Underground facility: high-risk objective area with limited exits.
- Shelter clearings: temporary structures with meaningful visibility/noise trade-offs.
- Extraction route: final survivor escape path, exact method TBD.

### Proposed required objective chain

1. **Discover Facility Access** — locate the information or access components required to enter the restricted facility.
2. **Restore Facility Systems** — restore a designated system needed for the escape plan; power restoration may interact with Blackout.
3. **Prepare the Escape Route** — gather and deliver required equipment to the map-defined extraction system.
4. **Activate Extraction** — start the final escape sequence through a server-owned objective.
5. **Escape** — register eligible survivors individually and let MatchService resolve the match according to the approved escape/win rule.

The actual facility mechanism (vehicle, gate, signal, lift or other extraction fiction) is not decided. Do not invent a production asset or exact story answer.

### Optional objective families

- Recover research notes and environmental clues.
- Locate medical supplies.
- Disable or redirect a dangerous environmental system.
- Establish a temporary safe route.
- Recover tools that provide alternative objective approaches.

### Threat counterplay design

The Warden should receive temporary, bounded information rather than permanent exact-location visibility. Hunting tools must expose a readable clue or tell to survivors where appropriate. Trap placement needs counterplay, active limits and protected spawn/escape rules. Noise, light and route choice should matter without making voice chat mandatory.

## 6. Shared systems and map-specific configuration

Shared services:
- InventoryService, ResourceService, CraftingService, ShelterService, ObjectiveService, ThreatService, MatchService and RewardService.
- Day/night progression and match clock.
- Blackout event framework.
- Readiness acknowledgements and match-owned cleanup.

Map-specific configuration:
- Resource node sets and respawn policy.
- Shelter regions and allowed buildables.
- Recipe availability.
- Threat ability catalog and energy tuning.
- Objective graph and extraction rules.
- Audio, lighting and environmental hazard profiles.

A map must not create its own duplicate inventory, crafting, shelter or match state manager.

## 7. Streaming and mobile content classification

Each manifest should classify:
- Critical gameplay geometry and interaction markers.
- Required objective and spawn identifiers.
- Nearby detail that may stream with the local region.
- Distant set dressing and background silhouettes.
- Optional particles, fog layers, debris and secondary props.
- Audio emitters and directional cues.
- Server-only gameplay volumes and hidden threat data.

Gameplay identity must use stable server-owned IDs rather than client-held Instance references, because Workspace instances may stream out and later return. Critical objective state remains on the server.

Mobile visual tiers may reduce particles, fog density, shadow complexity, distant props and nonessential effects. Do not reduce warning readability, objective legibility, contrast or counterplay information.

## 8. Manifest governance

- Every manifest change increments MapVersion or ContentRevision under a documented compatibility policy.
- Match records bind to the exact MapId/MapVersion selected at match preparation.
- A running match never hot-swaps its manifest.
- Unsupported manifests fail before Preparation.
- Asset IDs and coordinates are resolved only from the approved Roblox project and are not invented in this design document.
- Each content update records owner, rationale, dependencies, localization impact, mobile impact and rollback reference.

## 9. Unresolved owner/content decisions

- Final objective names, story fiction and graph dependencies.
- Exact extraction mechanism for Hollow Forest.
- Exact number of required objectives and optional objectives.
- Match duration, phase timings and escalation schedule.
- Resource quantities, node counts and respawn behavior.
- Shelter placement limits and protection values.
- Blackout frequency and recovery rules.
- Whether AI threat fallback is in V1 or deferred.
- Final PlaceIds, map asset hierarchy and streaming settings.

## 10. Future ideas register

- Alternate route graph variants to improve replayability without randomizing required objective clarity.
- Optional rescue events that create a meaningful risk/reward decision.
- Map-specific environmental storytelling collectibles with no required paywall.
- Dynamic weather audio profiles with equivalent visual accessibility cues.
- Low-effects presentation profile for mobile and motion sensitivity.
- Creator-safe match recap events for memorable storm or Warden moments.
- Versioned map tuning profiles separate from geometry assets.
- A map authoring catalog that validates markers, objective references and service declarations before any future implementation.

## 11. Status

- [x] Shared manifest schema proposed.
- [x] Map-specific objective graph proposals authored.
- [x] Streaming/mobile classification requirements documented.
- [x] Threat counterplay and Blackout constraints recorded.
- [ ] Owner review of objective fiction and graph dependencies.
- [ ] Exact map asset hierarchy and marker IDs authored.
- [ ] Resource, shelter, recipe and ability catalogs authored.
- [ ] Numeric balance approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

Ruined Season — Five maps. Two survival pillars. One shared foundation.


---

## 12. Candidate graph revision 1.1 — stable IDs and runtime alignment

The following are proposed content IDs and dependency edges for design reconciliation. They do not finalize fiction, map geometry, objective quantities, timings, asset names or win policy.

### The Forgotten Valley — candidate graph

| ObjectiveId | Type | Dependencies | Purpose | RequiredProgress |
|---|---|---|---|---|
| FV_RESTORE_POWER | Primary | — | Restore the emergency power system | TBD positive integer |
| FV_RESTORE_COMMS | Primary | FV_RESTORE_POWER | Bring emergency communications online | TBD positive integer |
| FV_CLEAR_EVAC_ROUTE | Primary | — | Clear/repair the evacuation corridor | TBD positive integer |
| FV_STAGE_EVACUATION | Primary | FV_RESTORE_COMMS, FV_CLEAR_EVAC_ROUTE | Stage supplies and activate the evacuation plan | TBD positive integer |
| FV_FINAL_EVAC | FinalEscape | FV_STAGE_EVACUATION | Register eligible survivor evacuation | TBD positive integer |
| FV_RESCUE_SURVIVORS | Secondary | — | Optional rescue route and team contribution | TBD positive integer |
| FV_RESTORE_BEACONS | Secondary | FV_RESTORE_POWER | Optional emergency beacon network | TBD positive integer |

Graph properties:
- Power and route clearance can proceed in parallel.
- Communications requires power in this candidate.
- Evacuation staging requires both communications and route clearance.
- Final evacuation is the only terminal escape objective.
- Optional rescue/beacon objectives do not gate the main escape chain.
- Blackout must not make FV_RESTORE_POWER permanently impossible; use a bounded alternate repair/restart interaction or a versioned recovery condition.

### The Hollow Forest — candidate graph

| ObjectiveId | Type | Dependencies | Purpose | RequiredProgress |
|---|---|---|---|---|
| HF_DISCOVER_ACCESS | Primary | — | Discover a valid access route to the facility | TBD positive integer |
| HF_RESTORE_FACILITY | Primary | HF_DISCOVER_ACCESS | Restore the facility system needed by the escape plan | TBD positive integer |
| HF_PREPARE_EXTRACTION | Primary | HF_RESTORE_FACILITY | Deliver/prepare required extraction equipment | TBD positive integer |
| HF_ACTIVATE_EXTRACTION | Primary | HF_PREPARE_EXTRACTION | Start the abstract map-defined extraction sequence | TBD positive integer |
| HF_FINAL_ESCAPE | FinalEscape | HF_ACTIVATE_EXTRACTION | Register eligible survivors escaping | TBD positive integer |
| HF_RECOVER_RESEARCH | Secondary | — | Optional lore/evidence recovery | TBD positive integer |
| HF_ESTABLISH_SAFE_ROUTE | Secondary | HF_DISCOVER_ACCESS | Optional temporary route improvement | TBD positive integer |

Graph properties:
- Facility access is the first required milestone.
- Optional research and safe-route objectives do not block extraction.
- The extraction fiction remains abstract until owner/content approval; do not assume vehicle, lift, gate, signal or exact prop.
- Warden pressure can alter risk and routing but cannot permanently disable the required escape graph.

### Runtime projection to current ObjectiveService

Current source reads direct children of `ServerStorage/AfterlifeMaps/<MapId>/ObjectiveDefinitions`. Each direct child must be a Folder or Configuration with attributes:
- ObjectiveId (string, unique)
- Name (string)
- Description (string)
- ObjectiveType (Primary, Secondary, Preparation, FinalEscape or Threat)
- RequiredProgress (finite positive number)
- RequiredPlayers (positive integer)
- Dependencies (comma-separated ObjectiveIds)
- IsFinalEscape (boolean)

Candidate IDs above fit the current dependency parser's character/length constraints. Runtime content still requires a versioned manifest and explicit MapVersion/ObjectiveGraphVersion binding; current ObjectiveService accepts only MapId + MatchId and does not pin graph version. Do not claim manifest integration exists.

### RequiredProgress and cooperation semantics

- Use integer progress for countable tasks; fractional progress requires a separately approved normalization/rounding rule.
- RequiredPlayers currently means distinct contributors recorded over the objective lifetime, not simultaneous cooperation. Preserve that distinction in UI and balance.
- The final escape node must not be marked complete by a generic progress event alone; it must be completed by a dedicated escape adapter that verifies the final conditions and eligible survivor.
- Define optional objective failure as non-blocking by default.
- Every objective must declare an allowed phase and interaction type in the manifest, even though the current source does not yet read these fields.

## 13. Objective source alignment addendum

Static review of `ObjectiveService.lua` found:
- The implemented public progress method is `UpdateProgress(player, objectiveId, amount, interactionId, matchId)`; the API contract also describes `InteractWithObjective`, which is not the current source entry point.
- UpdateProgress validates player identity, roster admission, role, objective state, positive finite progress and duplicate interaction IDs. It does not itself validate distance, line-of-sight, ProximityPrompt provenance, match phase or objective-specific allowed phases. Those checks must be performed by a trusted server interaction adapter.
- The source has fixed per-player and per-objective interaction-ledger ceilings. A legitimate objective can become permanently unable to accept more progress after the cap, and the graph schema does not currently constrain RequiredProgress against those caps. Replace arbitrary global constants with an explicit per-match budget/retention policy or a bounded idempotency strategy whose replay horizon is defined.
- A duplicate interaction currently returns a failure-style DuplicateInteraction outcome rather than the original successful objective snapshot. The adapter/UI should treat a duplicate as already processed and must not resend progress under a new ID.
- The source has no MapVersion/ObjectiveGraphVersion field in the match objective state.

Required adapter boundary:
1. Receive only a bounded client intent: stable marker/objective ID, requested action and opaque request nonce. Never accept client-reported progress amount, role, inventory, target winner or completion.
2. Resolve the marker against server-owned map context and stable IDs, not client-supplied Instance references.
3. Validate current Player instance, alive/admitted state, role, phase, distance, line-of-sight, cooldown, rate limit, required items and interaction state.
4. Derive progress amount and operation identity server-side.
5. Call ObjectiveService.UpdateProgress only after every check passes.
6. Route final escape through a separate server-authoritative completion method; never through arbitrary UpdateProgress.
7. Publish sanitized snapshots only after the objective mutation commits.

The adapter is a missing source system and remains design-only.


---

## Runtime manifest compiler and objective failure alignment — proposed revision 1.2

The versioned manifest is the authoring source of truth, but it must compile to the current MapLoader/ObjectiveService runtime schema. Current MapLoader requires the exact ServerStorage/AfterlifeMaps/<MapId> hierarchy and direct spawn/objective/resource/shelter folders. ObjectiveService reads Folder/Configuration attributes and comma-separated AND dependencies.

The manifest compiler must reject unknown required service IDs, missing runtime markers, duplicate IDs, invalid graph edges/cycles, unsupported objective types, unrepresentable dependency logic and numeric progress values that cannot be satisfied within the approved interaction budget.

Required dependency failure is explicit: when a required prerequisite fails, its dependent required objectives fail with DependencyFailed. Optional objectives are excluded from the required chain. No dependent objective may remain permanently Locked because a prerequisite became Failed.

Extraction readiness is distinct from individual escape. The final objective activates the extraction system; EscapeCoordinator and SurvivorStateService record individual escape outcomes.


---

## Trusted interaction and manifest compiler requirements — 2026-12-26

Research/89 adds versioned InteractionDefinitions and ExtractionMarkers to the map manifest, while preserving MapLoader's current runtime folder schema. Every interaction references a stable map version, server-owned world instance, objective, action type, progress delta, source domain, role/tool/item requirement, phase, range/LOS and cooldown. Compiler checks unique IDs, resolved references, objective DAG validity, registered event sources and protected spawn/objective/extraction corridors.

No map templates/assets are currently authored.


---

## Threat effect and environment ownership — 2026-12-26

Research/90 adds MapHazardService as a missing domain owner for environmental state (weather, water, temporary route hazards, power/lighting and cleanup). ThreatService orchestrates abilities but cannot mutate character health, shelter health, objective graph or map geometry directly. Character effects route to CombatService, structure damage to ShelterService, environmental effects to MapHazardService. All effect envelopes bind MatchId, MapVersion, ability definition version, target domain/ID and canonical fingerprint.


---

## Versioned map manifest draft set — 2026-12-26

Source Research/91 and three source-side YAML design drafts were added:
- Design/Maps/ForgottenValley.manifest.yaml
- Design/Maps/HollowForest.manifest.yaml
- Design/Maps/SharedCatalog.manifest.yaml

Both map drafts pin candidate objective IDs/dependencies, regions, resources, shelter zones, interactions, extraction markers and threat catalog IDs. SharedCatalog lists candidate item/buildable/recipe IDs. Every unresolved numeric or asset value remains explicit TBD. All files are marked design-only/runtimeReady=false and are not consumed by MapLoader.


---

## Final objective vs individual escape semantics — 2026-12-26

Research/91 manifests now explicitly mark the final objective as extraction readiness only. The legacy MapLoader/ObjectiveService IsFinalEscape attribute is a compatibility projection, not proof that any player escaped. Individual escape must be committed per UserId by EscapeCoordinator -> SurvivorStateService. The current source still exposes one FinalEscapeComplete/SurvivorEscapeComplete boolean; this is a known source/contract mismatch and both map YAML drafts remain runtimeReady=false until the source contract is reconciled.


---

## Map encounter beat sheets — Research/98 — 2026-12-26

Source Design/Maps/ForgottenValley-EncounterFlow.md and HollowForest-EncounterFlow.md define phase-by-phase V1 encounter flow. Forgotten Valley: Restore Power + Clear Evacuation Route -> Restore Communications -> Stage Evacuation -> extraction readiness -> individual escapes. Hollow Forest: Discover Access -> Restore Facility -> Prepare Extraction -> Activate Extraction -> readiness -> individual escapes.

Optional objectives do not gate escape. Each threat ability has a telegraph, counterplay and hard route-preservation constraint. Resource/shelter regions are assigned; all numeric tuning, coordinates, assets and extraction fiction remain TBD.


## Source YAML and catalog compiler reconciliation — 26 December 2026

See [[2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] and [[../API Contracts/MapManifestCompiler and Catalog Registry - API Contract]]. The source Research/91 YAML drafts are design-only/runtimeReady=false. Current MapLoader/ObjectiveService do not consume the rich manifest, do not pin MapVersion/ObjectiveGraphVersion and require a compatibility projection. Candidate KIT_* identifiers currently blur inventory kit items and BuildableIds; use a versioned KitItemId ↔ BuildableId ↔ RecipeId crosswalk. All numeric/asset values remain TBD.


---

## V1 five-map expansion addendum — 2026-12-27

OD-063 and OD-064 establish the current V1 map-content baseline. The canonical project authoring entry point is [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]].

Five design-only manifest files now exist:
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/HollowForest.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/ForgottenValley.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/RookeryFairgrounds.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/AshglassFoundry.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/CinderlineRidge.manifest]]

All five are explicitly design-only / runtimeReady=false. Every required objective uses a single-Survivor design gate (RequiredPlayers=1); objectives can be completed sequentially. No optional objective gates extraction. Required items have a fallback path ID, but the actual fallback interactions and supply counts still need authoring.

### New architecture requirements from the expanded scope

1. Register RookeryFairgrounds, AshglassFoundry and CinderlineRidge in the versioned map catalog and MapLoader only during a separately authorized source change.
2. Support two controller runtime modes: embodied hunters (Warden, Bellman, Breaker) and environment-only controllers (Tempest, Wildfire). The current ThreatSpawn BasePart contract cannot be treated as an implemented command-only controller.
3. Bind MapVersion, ContentRevision, ObjectiveGraphVersion and all catalog versions into immutable MatchContext and result records.
4. Provide a trusted interaction adapter that validates player identity, role, match phase, server-owned target, range, line of sight, item requirements, cooldown, rate limit and map version before objective/resource/buildable mutations.
5. Route environment effects to a dedicated hazard/environment owner; ThreatService must not directly change objectives, survivor state, shelter health or result outcome.
6. Separate extraction readiness from per-UserId escape; a map-level final objective is not an individual outcome.
7. Ensure objective dependencies are deterministic and sequentially completable by one Survivor; no simultaneous multi-player gate or second-player contribution requirement is permitted by the approved minimum floor.
8. Keep every manifest fail-closed while map geometry, coordinates, required progress, resource quantities, item/buildable crosswalk, recipes, structure limits, ability tuning, assets or rights remain unresolved.

The maps are content specifications, not current Roblox map templates. The current MapLoader still recognizes only ForgottenValley and HollowForest, and the current ObjectiveService still lacks the full trusted interaction/versioned individual-escape boundary. No manifest compiler or runtime map integration is claimed.


The current shared catalog crosswalk is [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1]]. It separates inventory ItemIds, consumed KitItemIds, world BuildableIds and RecipeIds. The five map manifests use the same versioned catalog authority and include deterministic fallback-path placeholders for all required resource chains.

The minimum-roster greybox acceptance suite is [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]. The runtime integration sequence and source gaps are tracked in [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].


## Audio event contract cross-reference

See [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]] for authoritative sound-trigger semantics. Audio is presentation only and consumes safe, server-authoritative, revisioned outcomes. Never treat a client intent, UI click, local countdown, prompt completion or animation marker as proof of gameplay success. Success cues follow committed domain state; stale revisions and duplicate EventIds/OperationIds are ignored. Critical audio retains visual/text equivalents.


## Manifest/compiler-to-runtime conformance correction — 27 December 2026

The field-level source comparison is maintained in [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]. It qualifies the older source-status summary above: source behavior is branch-specific, and the five-map runtime-registration and greybox-authoring branches are not interchangeable.

One important contract gap: the design above requires the trusted interaction boundary to validate item requirements, but the inspected greybox-authoring branch's ObjectiveInteractionAdapter currently derives progress from the ObjectivePoint and calls ObjectiveService.UpdateProgress; it does not validate or consume the manifest's itemRequirements or execute fallbackPaths. Do not treat the design requirement as an implemented capability. A future production adapter needs an authoritative atomic inventory/objective operation with stable idempotency.

The audit also records marker-field mismatches, objective enum drift, missing ability-to-effect mappings, two optional-objective dependency drifts, and template-folder disagreement. The YAML manifest remains the canonical content authority; MapManifestCatalog, the embedded Studio generator map table and validator expected table must not become independent sources of truth. The manifest/compiler/adapter contracts must be reconciled before a map is called authored or runtime-ready.


## Compiler, greybox layout and version bundle reconciliation

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

The five YAML manifests and SharedCatalog remain canonical gameplay/content inputs. The Studio generator's provisional coordinates, landmark categories and blockout geometry should move into separate per-map GreyboxLayoutProfiles, each tied to an exact source manifest digest and marked PrototypeOnly. This prevents provisional spatial guesses from being mistaken for approved map dimensions, traversal times or final gameplay geometry.

The compiler should generate the Luau projection, Studio authoring input, validator expectations and version/hash lock from one normalized typed IR. Prototype and Production compilation must be distinct; production compilation fails on any required TBD, while successful compilation alone never sets RuntimeReady.

A new loader compatibility gap is recorded: MapCatalog readiness requires all nine version fields, but the inspected five-map MapLoader compares only the template MapVersion. The template and catalog must be matched across the complete bundle before the map can be loaded.


## Controller-mode enum alignment

Use one internal code enum throughout the generated IR, MapCatalog, MapLoader, DisasterControllerService and template validator:
- `EmbodiedHunter` for Warden, Bellman and Breaker.
- `EnvironmentController` for Tempest and Wildfire.

Normalize the design manifest's `environment-controller` string at compile time. Do not retain `EnvironmentalSystem` as a branch-local alias. EmbodiedHunter requires ThreatSpawn and forbids ControllerAnchor; EnvironmentController requires ControllerAnchor and forbids ThreatSpawn. Only the embodied mode may place a physical threat character.

The greybox-authoring MapLoader does not currently implement this rule, whereas the separate runtime-registration branch does. Reconcile the source before using the loader. See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].
