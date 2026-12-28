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


## 2026-12-28 — Canonical ProtectedVolumes identities

The runtime catalog and Agent 1 PR #69 require two stable protected-volume references per map. Agent 3 has aligned the greybox authoring source with these exact IDs:

| MapId | Survivor opening volume | First-objective volume |
|---|---|---|
| HollowForest | HF_SPAWN_PROTECTION_VOLUME | HF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| ForgottenValley | FV_SPAWN_PROTECTION_VOLUME | FV_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| RookeryFairgrounds | RF_SPAWN_PROTECTION_VOLUME | RF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| AshglassFoundry | AF_SPAWN_PROTECTION_VOLUME | AF_FIRST_OBJECTIVE_PROTECTION_VOLUME |
| CinderlineRidge | CR_SPAWN_PROTECTION_VOLUME | CR_FIRST_OBJECTIVE_PROTECTION_VOLUME |

These IDs identify prototype-only BaseParts generated from the existing opening region and first-objective region centers. They do not approve the current greybox dimensions, establish live gameplay protection, or satisfy physical clearance review. All map versions and RuntimeReady flags remain unapproved/false.


## 2026-12-28 — canonical resource node identity register and readiness boundary

The runtime catalog, YAML manifests and greybox authoring pipeline now share these exact design-time resource node identity sets:

| MapId | Canonical ResourceNodeIds |
|---|---|
| HollowForest | HF_NODE_WOOD_01, HF_NODE_SCRAP_01, HF_NODE_METAL_01, HF_NODE_CLOTH_01, HF_NODE_MEDICAL_01, HF_NODE_ELECTRICAL_01, HF_NODE_RESEARCH_01 |
| ForgottenValley | FV_NODE_WOOD_01, FV_NODE_SCRAP_01, FV_NODE_METAL_01, FV_NODE_CLOTH_01, FV_NODE_FOOD_01, FV_NODE_MEDICAL_01, FV_NODE_ELECTRICAL_01, FV_NODE_FUEL_01 |
| RookeryFairgrounds | RF_NODE_WOOD_01, RF_NODE_SCRAP_01, RF_NODE_METAL_01, RF_NODE_CLOTH_01, RF_NODE_MEDICAL_01, RF_NODE_ELECTRICAL_01, RF_NODE_LEDGER_01 |
| AshglassFoundry | AF_NODE_WOOD_01, AF_NODE_SCRAP_01, AF_NODE_METAL_01, AF_NODE_CLOTH_01, AF_NODE_MEDICAL_01, AF_NODE_ELECTRICAL_01, AF_NODE_FUEL_01 |
| CinderlineRidge | CR_NODE_WOOD_01, CR_NODE_SCRAP_01, CR_NODE_METAL_01, CR_NODE_CLOTH_01, CR_NODE_FOOD_01, CR_NODE_MEDICAL_01, CR_NODE_FUEL_01, CR_NODE_ELECTRICAL_01 |

The generator sets NodeInstanceId equal to ManifestNodeId and labels it CanonicalDesignIdentityOnly. This is a stable design identity, not a runtime resource definition. ResourceId and Quantity remain unset pending owner approval. The resource compiler requires the physical node's RegionId to match its ResourceId group's RegionId and rejects node IDs not in the canonical set.

See [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Content Deficiency Report]] for the map-by-map resource, crafting, shelter, hazard, Threat, lighting and physical verification gaps. All five maps remain MapVersion=TBD, DesignOnly and RuntimeReady=false.


## 2026-12-28 — hazard region volume contract

MapLoader now requires the HazardZones folder to contain exactly one region folder for every compiled RegionId. Each folder's Name and RegionId attribute must match, and it must contain an anchored positive-size RegionVolume BasePart. This establishes spatial references for MapHazardService; it does not implement the hazard effect lifecycle. HazardWarnings/HazardEffects assets and wildfire FuelLoad/SpreadDelaySeconds/ConnectedRegions remain open. See [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Content Deficiency Report]].


Static source comparison on 2026-12-28 confirms that BuildFiveMapGreyboxes.lua region tuples exactly match MapManifestCatalog.Regions for all five maps (7, 7, 8, 8 and 8 regions). MapLoader now validates the same region set against HazardZones folders and RegionVolume parts. This does not replace Studio inspection of the actual generated bounds.


MapLoader also validates the exact per-map ThreatAbilities identity set against the server-only ThreatAbilityDefinitions Configurations (Name=AbilityId). This closes the map identity boundary for Agent 2, but does not provide AllowedRegionIds, target eligibility, effect assets or numeric ability tuning.


Full static source parity is now confirmed for ResourceNodeIds, ThreatAbilities, Regions, ProtectedVolumes, Threat/controller start anchors, extraction marker IDs and all 30 objective InteractionId/ObjectiveId/RegionId tuples between MapManifestCatalog and BuildFiveMapGreyboxes.lua. This does not establish physical Studio correctness.


## Canonical shelter zone and candidate buildable register — 2026-12-28

| MapId | ZoneId | RegionId | CandidateAllowedBuildables |
|---|---|---|---|
| HollowForest | HF_SHELTER_FOREST_EDGE | HF_FOREST_EDGE | KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER |
| HollowForest | HF_SHELTER_CLEARING | HF_SHELTER_CLEARINGS | KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER |
| ForgottenValley | FV_SHELTER_RESIDENTIAL | FV_RESIDENTIAL_DISTRICT | KIT_FLOOD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| ForgottenValley | FV_SHELTER_HIGH_GROUND | FV_HIGH_GROUND_SHELTER_ZONES | KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| ForgottenValley | FV_SHELTER_UNDERGROUND | FV_UNDERGROUND_SHELTER | KIT_FLOOD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| RookeryFairgrounds | RF_SHELTER_MAIN | RF_FIRST_AID_PAVILION | KIT_CROWD_BARRIER, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER |
| RookeryFairgrounds | RF_SHELTER_SERVICE | RF_SERVICE_YARD | KIT_CROWD_BARRIER, KIT_EMERGENCY_LIGHT |
| AshglassFoundry | AF_SHELTER_BREAKROOM | AF_BREAK_ROOM_SHELTER | KIT_COOLANT_LINE, KIT_WORKLIGHT, KIT_REINFORCED_SHELTER |
| AshglassFoundry | AF_SHELTER_CONTROL | AF_CONTROL_LOFT | KIT_FIRE_SUPPRESSION, KIT_WORKLIGHT |
| CinderlineRidge | CR_SHELTER_CAMPGROUND | CR_CAMPGROUND_SHELTER | KIT_SMOKE_FILTER, KIT_WATER_HOSE, KIT_REINFORCED_SHELTER |
| CinderlineRidge | CR_SHELTER_RANGER | CR_RANGER_STATION | KIT_SMOKE_FILTER, KIT_EMERGENCY_BEACON |

These are candidate lists from the authored map designs. They are not approved runtime permissions. GameplayCatalog compatibility, placement bounds, structure limits, structure health, repair metadata and repair distances remain owner-review gates.
