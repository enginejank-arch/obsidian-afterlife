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

## 10. Codex gameplay implementation handoff

- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]] — detailed gameplay loops and Codex implementation prompts for all five V1 maps, including shared interaction/security rules, controller modes, HUD/accessibility, validation and stop conditions. Design handoff only; not runtime proof.

## 11. Validation and integration handoffs
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]] — proposed map-by-map 1v1 greybox acceptance scenarios.
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] — source and runtime integration gaps in priority order.

## 12. Acceptance gates

A map can be marked authored only when its graph, regions, spawn candidates, resource fallbacks, structure rules, ability cues, extraction marker and required assets are represented in a versioned manifest. It can be marked runtime-ready only after the compiler produces a deterministic validated projection and the map is loaded through the canonical MatchPlace runtime. It can be marked playable only after server-authoritative objective interactions, combat/environment state, individual escape, disconnect/result lifecycle and platform/device behavior are verified.

A passing static specification review is not a passing runtime test.


## Social lobby design reference

The shared social hub's player experience, environment and five-destination presentation are specified in [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document]]. The lobby is a separate social staging space, not a sixth gameplay map. The Junction is a working design proposal pending owner review.


## 13. Social lobby, match capacity and expansion boundary — 27 December 2026

- Social Waiting Room capacity is 1–24 members under OD-066. A one-player lobby is valid but cannot start a match.
- Standard match capacity is 2–12 under OD-060, with exactly one human Threat Controller and 1–11 Survivors.
- Matchmaking targets 12 participants over an approximately 30-second fill window; a valid full roster starts immediately, and a valid underfilled roster of at least 2 may start at expiry.
- Whole queued groups remain indivisible under OD-065. Approved parties of 2 or 3 remain intact Survivor groups under OD-067. Post-match continuation is opt-in under OD-068.
- The V1 lobby has exactly these five destination pairings. Additional threats/maps are tracked separately in [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] and are not V1 destinations or runtime-ready content.


## 14. Complete map gameplay production handoffs

The five standalone, detailed gameplay blueprints are the map-specific build authorities for greybox and Codex:
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/01 - The Hollow Forest Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/02 - The Forgotten Valley Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/03 - Rookery Fairgrounds Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/04 - Ashglass Foundry Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/05 - Cinderline Ridge Complete Gameplay Blueprint]]

Shared handoffs:
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]] — shared match lifecycle, 1v1 rules, item semantics, resource fallback, route/shelter invariants, HUD, streaming and acceptance.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]] — stable interaction IDs, commit states and placement-zone registry.
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]] — master Codex execution prompt and integration sequence.

**Status:** detailed design handoffs committed; manifests/compiler migration, greybox geometry, numerical tuning, runtime implementation, Studio tests and asset evidence remain separate gates.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] — detailed per-map environment kits, landmarks, interactive props, state variants, audio, VFX, HUD assets, performance and provenance requirements.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]] — full optional objectives, environmental storytelling, risk/reward steps and non-blocking InteractionIds for all five maps.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]] — per-map design status, remaining manifest/runtime blockers and ordered Codex gates.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] — current Roblox platform evidence translated into map interaction, physics ownership, streaming, networking, accessibility and QA requirements.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]] — 11-spawn distribution, branch reconciliation, physical route validation and encounter fairness protocol.
undefined
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]] — controller-only client experience and network protocol for the two disaster maps.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]] — three-source YAML/Luau/vault catalog parity, eleven-spawn mismatch and item/kit/buildable/recipe crosswalk.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]] — current Studio prototype generator limitations and confirmed placement defects that must be corrected before meaningful review.


## 18. Greybox generator and validator audit blocker

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].

The current generator's extraction marker is incorrectly placed in Forgotten Valley and Ashglass Foundry because it uses the last region in the array, and Rookery's heuristic shelter marker is misplaced at Main Gate. The validator checks extraction count but not region identity, checks objective prompt existence but not usability, and omits mandatory resource/shelter folder validation. The route BFS uses attributes, not physical traversal.

These are source-level design/authoring defects. Correct the generator, strengthen static validation, then run it in Studio and physically review routes before accepting any greybox gate.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]] — objective DAG vs physical objective point mappings, multi-stage interaction schema, and Rookery/Ashglass/Cinderline source defects.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]] — physical interaction point and sequential stage ownership for Codex.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]] — compiler versus template objective graph, RequiredPlayers=1 enforcement and runtime source-parity gap.

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]] — two-adapter source conflict and TrustedInteractionAdapter integration gaps.
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]] — RequiredProgress counter vs ordered stage state, with per-map staged objective requirements.


## 15. Threat ability research — phase and effect routing

- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]] — generic/specialized controller architecture overlap, phase policy, effect-owner ambiguity and per-map counterplay requirements.
