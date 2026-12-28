Ruined Season — MapLoader API Contract

Module: MapLoader.lua
System: MatchPlace map lifecycle
Version: 1.0
Status: Proposed five-map V1 contract — implementation pending
Depends on: ServerStorage, Workspace, Config

---

1. Purpose

"MapLoader" owns the server-side loading, validation, activation and cleanup of Ruined Season match maps.

The owner-approved V1 scope (OD-063) contains five dedicated map/threat combinations:

- The Forgotten Valley — Tempest disaster controller.
- The Hollow Forest — Warden embodied hunter.
- Rookery Fairgrounds — Bellman embodied hunter.
- Ashglass Foundry — Breaker embodied hunter.
- Cinderline Ridge — Wildfire disaster controller.

The canonical source implementation currently recognizes only ForgottenValley and HollowForest. This contract's five-map registry is the target design; it does not claim the other three MapIds or controller-only disaster runtime are implemented. MapLoader loads an approved map package for a validated MatchId and returns a server-only, version-pinned map context to MatchService and map-specific gameplay services.

It does not own match phases, role assignment, objectives, resource logic, threat abilities, player inventory or victory conditions.

---

2. Ownership Boundaries

MapLoader owns:

- Map definition registry.
- Approved map identifiers.
- Map asset package lookup.
- Map template validation.
- Map cloning and activation.
- Map context ownership.
- Spawn/marker metadata validation.
- Map cleanup and unload.
- Map version and asset manifest reporting.

MatchService owns:

- Match lifecycle and phase transitions.
- Calling MapLoader before Preparation.
- Aborting initialization if the map cannot be loaded safely.

RoleService owns player role assignment.

ObjectiveService owns objective state and completion.

ResourceService owns resource spawning and collection.

ThreatService owns threat-specific behavior.

MapLoader must not duplicate those systems.

---

3. Constructor

"MapLoader.new(dependencies)"

Required dependencies:

- "ServerStorage"
- "Workspace"
- "Config"

Optional dependencies:

- "CollectionService"
- "Lighting"
- "SoundService"
- "Logger"
- "Clock"

Requirements:

- Validate all dependencies.
- Validate map registry configuration.
- Validate the approved asset root.
- Reject duplicate initialization.
- Keep authoritative map templates server-side.
- Never load arbitrary client-supplied asset paths or identifiers.

---

4. Approved Map Registry

The V1 target registry must contain:

**ForgottenValley**
- Display name: The Forgotten Valley.
- Pillar: Disaster survival.
- Threat archetype: TEMPEST; controller mode: environment-controller, not embodied-hunter.
- Required systems: storm/flood/power/structural hazard regions, infrastructure objectives, shelters, alternate high-ground route and individual extraction marker.

**HollowForest**
- Display name: The Hollow Forest.
- Pillar: Monster survival.
- Threat archetype: WARDEN; controller mode: embodied-hunter.
- Required systems: sensory pursuit, traps, forest/facility navigation, resource areas, shelter/protection locations and extraction route.

**RookeryFairgrounds**
- Display name: Rookery Fairgrounds.
- Pillar: Monster survival.
- Threat archetype: BELLMAN; controller mode: embodied-hunter.
- Required systems: sound/mirror misdirection, verifiable cue grammar, attraction/service routes, resources and extraction marker.

**AshglassFoundry**
- Display name: Ashglass Foundry.
- Pillar: Monster survival.
- Threat archetype: BREAKER; controller mode: embodied-hunter.
- Required systems: committed attack lanes, heavy-attack telegraphs/recovery, industrial traversal, resources and extraction marker.

**CinderlineRidge**
- Display name: Cinderline Ridge.
- Pillar: Disaster survival.
- Threat archetype: WILDFIRE; controller mode: environment-controller, not embodied-hunter.
- Required systems: wind/fireline/smoke/spot-fire hazard regions, water/suppression resources, firebreak and evacuation-route objectives, shelter and extraction marker.

The map-specific specifications and design-only manifests are indexed at [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]. All five must support OD-064 minimum start composition: one Survivor and one human-controlled controller.

The exact map asset hierarchy, spawn coordinates, objective identifiers, hazard volumes and required asset IDs must be defined in versioned map manifests. Do not invent production asset IDs or map coordinates.

---

5. Map Manifest

Each map manifest must provide:

- MapId.
- SchemaVersion.
- MapVersion.
- AssetRootName.
- RequiredModelNames.
- RequiredFolderNames.
- SurvivorSpawnMarkers.
- ThreatSpawnMarkers.
- ResourceSpawnRegions.
- ObjectiveMarkers.
- ShelterBuildRegions.
- Escape/ExtractionMarkers.
- HazardRegions.
- LightingProfileId.
- AudioProfileId.
- Streaming/performance metadata.

All identifiers must be validated against the approved registry. A missing required marker or malformed manifest must prevent activation.

Map-specific markers are configuration and placement data; MapLoader does not implement the gameplay behavior associated with them.

---

6. Public API

"LoadMap(mapId, matchId)"

Loads the approved map for one active match.

Requirements:

1. Validate mapId and matchId.
2. Reject unsupported map IDs.
3. Reject a second active map for the same MatchId.
4. Retrieve the approved server-side map template.
5. Validate its manifest and required descendants.
6. Create an isolated match-owned map instance.
7. Place it in the approved Workspace container.
8. Return a safe map context.

Returns:

- "true, mapContext, nil" on success.
- "false, nil, reason" on definitive validation/load failure.
- "Pending", nil, reason for a recoverable load uncertainty.

The map context must include only server-side references and validated metadata. It must never be sent directly to clients.

"GetMapContext(matchId)"

Returns the current server-side map context or a stable unavailable reason.

"UnloadMap(matchId)"

Removes the exact map instance owned by the specified match.

Requirements:
- Validate ownership.
- Stop or detach map-owned resources through documented service boundaries.
- Avoid deleting unrelated Workspace content.
- Be safe to retry.
- Preserve diagnostic metadata needed for cleanup recovery.

"Destroy()"

Releases MapLoader-owned resources and connections without deleting unrelated map content.

---

7. Match Integration

MatchService owns the phase transition:

"Lobby → LoadingMap → Preparation"

Required sequence:

1. MatchService validates the admitted roster and finalized role assignments.
2. MatchService requests MapLoader:LoadMap(mapId, matchId).
3. MapLoader returns a validated map context.
4. MatchService passes the context to the appropriate map/gameplay services.
5. Required map services report readiness through their documented APIs.
6. Only then may MatchService enter Preparation.

A successful clone alone does not prove the map is playable. Readiness requires the required manifest components and service initialization acknowledgements.

If map loading or required service initialization fails, MatchService must not enter Preparation. It must enter the documented abort/recovery path and preserve the match incident record.

---

8. Isolation and Cleanup

- Every active map instance belongs to exactly one MatchId.
- One match cleanup must not remove another match's assets.
- Repeated LoadMap calls for the same MatchId return the existing canonical context or a stable conflict; they must not clone duplicates.
- Repeated UnloadMap calls are safe.
- Map templates remain immutable.
- Runtime changes occur only in the match-owned clone.
- Map-specific state must not leak into the next match.
- Shared global Lighting/Sound settings must be restored or managed through explicit ownership, not arbitrary global mutation.

---

9. Performance and Accessibility

Map packages must follow the Ruined Season Art Direction Bible v1.0 (governing visual authority under OD-061; adapted from the historical AFTERLIFE source):

- Mobile performance is a first-class constraint.
- Efficient geometry and texture budgets.
- Controlled particle and fog effects.
- Readable lighting and silhouettes.
- Streaming-aware content organization.
- Avoid unnecessary replication of hidden or distant assets.
- Preserve navigation and objective readability in low-visibility conditions.

Each map manifest should declare approximate geometry, texture, particle, audio and memory budgets. Exact numerical budgets require device and experience profiling at a later authorized stage.

---

10. Security

- Clients cannot request arbitrary map asset paths.
- Clients cannot select unsupported map IDs after the lobby vote is locked.
- Map templates and authoritative marker data remain server-side.
- MapLoader never trusts client-reported map readiness.
- All map activation and cleanup is server-authoritative.
- A missing or invalid map must fail closed; never silently load a different map.

---

11. Future Verification

Release requirements must eventually cover:

- Both approved map IDs.
- Invalid map rejection.
- Missing template rejection.
- Invalid manifest rejection.
- Missing required markers.
- Duplicate LoadMap calls.
- Match ownership isolation.
- Safe UnloadMap retry.
- Cleanup after failed initialization.
- Lighting/audio restoration.
- Mobile performance budgets.
- No client-controlled asset paths.
- No cross-match asset leakage.

No tests or playtests were performed during this design-only session.

---

12. Implementation Status

- [x] MapLoader ownership and API designed.
- [x] Initial two-map registry documented as historical first-pass scope; superseded target registry is the five-map V1 roster under OD-063.
- [x] Manifest schema proposed.
- [x] MatchService integration sequence specified.
- [x] Match-owned cleanup boundaries specified.
- [x] Five design-only map manifests and shared catalog drafted in the Obsidian vault (not runtime-ready).
- [ ] Map asset manifests fully versioned and production-ready.
- [ ] Map templates created.
- [ ] MapLoader Lua module authored.
- [ ] Map-specific gameplay integration completed.
- [ ] Verification completed.
- [ ] Approved for production.

---

Ruined Season — Map Loading and Lifecycle


---

## 13. Readiness protocol alignment addendum

**Addendum version:** 1.1 proposal  
**Related document:** [[Match Gameplay Integration and Readiness Contract]]

MapLoader readiness is scoped to the exact MatchId and map context revision.

The service must expose a readiness snapshot with:
- MatchId
- MapId
- MapVersion
- ContextRevision
- Status: Pending, Ready or Failed
- Stable reason code
- Required manifest component summary

Ready requires successful template validation, clone ownership registration, required descendant/marker validation, approved container placement and complete map context construction. A clone existing in Workspace is not sufficient.

MapLoader must reject a readiness query for an unknown MatchId and must never return Ready for a stale context revision. LoadMap remains idempotent for the same MatchId and canonical MapVersion. A conflicting map version for an already initialized MatchId is a stable conflict, not a second clone.

MatchService may enter Preparation only after MapLoader is Ready and every required gameplay service reports Ready for the same context revision. MapLoader readiness does not imply ObjectiveService, ResourceService, ShelterService or ThreatService readiness.

No implementation or verification was performed.


## Source reconciliation addendum — 2026-12-26 (P0-J)

Current MapLoader checks for a small set of template folders/parts and clones a named model. It does not consume the repository YAML manifests, validate marker child schemas, bind MapVersion/content hash, or verify that the selected runtime asset matches the prepared match record.

Required contract alignment:
- Manifest registry provides immutable MapId + MapVersion + canonical content hash.
- Prepared match/transfer record pins MapId, MapVersion, manifest hash and required-service set before teleport.
- MatchPlace loads only the exact pinned version and fails closed on absent/mismatched assets.
- Validate marker identifiers, types, uniqueness, required attributes, bounds, spawn capacity, objective dependency references and resource/shelter cross-references before activation.
- Keep server-only marker metadata immutable for the active match; map context exposes provenance and validation results.
- Manifest YAML is a design source until a build/import pipeline explicitly turns it into validated runtime assets; it is not itself a runtime template.

No runtime map template binaries or authored map assets are present in the reviewed source tree. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


---

## V1 scope reconciliation addendum — 2026-12-27

OD-063/OD-064 approve the five-map V1 registry and the 1 Survivor + 1 human Threat minimum. OD-060 fixes the standard match at 2–12 participants, exactly one human Threat Controller and 1–11 Survivors; matchmaking targets 12 over an approximately 30-second fill window, starts a full roster immediately, and starts a valid underfilled roster at expiry.

The target runtime contract must model two controller modes explicitly:
- **EmbodiedHunter** for Warden, Bellman and Breaker. A server-owned hunter character is spawned and registered through the map context.
- **EnvironmentController** for Tempest and Wildfire. The player receives a controller-only input context and server-owned ControllerAnchor/region set; the map must not require a monster body or a melee ThreatSpawn character.

Do not solve this difference by silently creating an invisible humanoid or by granting DisasterController combat actions. The current MapLoader and RoleService implementation do not yet implement this two-mode contract. The current MapLoader source whitelist and ObjectiveService map-ID validation still allow only ForgottenValley and HollowForest.

The five versioned map manifests and SharedCatalog remain design-only. MapVersion/catalog pinning, controller mode, trusted interaction validation, individual escape, and match-context integration require separately authorized source implementation and verification. No implementation or Studio/runtime verification is claimed by this contract addendum.


## Owner-approved art and material authority — OD-061/OD-062 — 27 December 2026

The map-loading and map-package validation contract uses [[Art/Ruined Season Art Direction Bible]] as the governing Ruined Season visual authority. Reusable material-family and damage-state semantics are defined by [[Shared Systems/Material Surface and Damage-State Standards]]; game-specific palette, material assignments and map surface mappings are defined by [[Art/Ruined Season Material Palette and Damage-State Mapping]]. Pin the applicable art/material mapping revision in the map package manifest alongside MapVersion and objective/catalog versions. This is a documentation authority rule; it does not imply the five map packages or their assets are implemented.


---

## OD-060/OD-070 match and map identity alignment — 27 December 2026

MapLoader consumes the exact MapId selected and committed by the lobby/matchmaking pipeline. It does not select or substitute maps and does not own match population. The five approved MapIds are HollowForest, ForgottenValley, RookeryFairgrounds, AshglassFoundry and CinderlineRidge with the pairings listed in Section 4.

Every map must support the OD-060 valid 2-player minimum (one Survivor and one human map Threat Controller) and scale to a 12-player maximum (one Threat + up to eleven Survivors). Party/group identity does not alter the map controller pairing or exclude a party member from Threat role assignment (OD-070). MapLoader receives the finalized role/map context from MatchService/RoleService; it does not infer roles from party membership.

The five manifests and SharedCatalog remain design-only; all five maps remain RuntimeReady=false until approved content, assets, version pins, compiler validation and Studio gameplay tests pass. The five-map registry is an approved V1 target, not proof of production map readiness.
