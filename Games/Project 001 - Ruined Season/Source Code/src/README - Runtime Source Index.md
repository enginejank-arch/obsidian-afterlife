# Ruined Season Runtime Source Index

**Scope:** imported Project 001 runtime-mapped source.  
**Canonical source authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Status:** source files are committed in the vault; runtime behavior remains unverified.

## Runtime entry points
- src/server/WaitingRoomBootstrap.server.lua — Waiting Room service composition and shutdown.
- src/match/MatchPlaceBootstrap.server.lua — MatchPlace transfer admission/profile/monetization bootstrap.
- src/server/Services/ — service modules indexed below.

## Rojo mappings
- default.project.json — Waiting Room/server source mapping.
- match.project.json — MatchPlace mapping.
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| LobbyService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapLoader.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapVoteService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationCatalog.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MultiplayerConfig.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| ObjectiveService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerDataService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

| MapManifestCompiler.lua | Structural graph/catalog validation and runtime-readiness/version-pin projection gate; full YAML compiler remains incomplete. |
| MapCatalog.lua | Shared five-map identity, threat role, pillar and controller-mode registry. |
| MapGreyboxFactory.lua | Server-authored, map-distinct five-map greybox templates with spawn, objective, shelter, extraction, protected-volume and disaster-region markers; not final art. |
| MapHazardService.lua | Match-bound Tempest/Wildfire forecast, pressure, cooldown, bounded region-state and expiry lifecycle. Requires a live-match validator; damage/world simulation remains delegated. |
| ObjectiveInteractionService.lua | Server-authored objective ProximityPrompt adapter; exact match role, phase, map version, range, line-of-sight, cooldown and server-generated operation ID. |
| EscapeCoordinator.lua | Per-UserId extraction readiness/range/line-of-sight validation and durable idempotent EscapeRepository commit contract. |
| ThreatAbilityService.lua | Match-bound Warden/Bellman/Breaker ability admission, energy/cooldown/recovery and effect-owner contract. Requires a live-match validator and authoritative effect owner. |
| ThreatRigFactory.lua | Generates provisional R6 greybox rigs for Warden, Bellman and Breaker; production meshes and animation assets remain outstanding. |
| ThreatCharacterService.lua | Validates exact controller assignment and live match, clones the map's embodied hunter rig, assigns it as the controller's character and keeps network ownership server-side. |
| MapManifestCatalog.lua | Draft five-map objective/region/spawn/extraction manifests; all version pins intentionally unresolved. |
| ThreatAbilityCatalog.lua | Proposed 21 map-specific threat ability and counterplay definitions; no effect handlers. |

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].


## Five-map gameplay runtime wave 01 — source additions

- `MapGreyboxFactory.lua` can generate a distinct server-owned greybox template for each of the five catalog entries. It authors stable spawn, objective, resource placeholder, shelter, extraction, protected-volume, threat-start or disaster-anchor/hazard-region markers. Geometry is intentionally provisional and marked `ProductionArtApproved=false`.
- `MapLoader.GetTemplate` now provisions the five greybox templates when the configured template root or an individual map template is absent. This does not bypass the manifest compiler: `LoadMap` continues to fail closed while any required version pin, manifest-complete flag or RuntimeReady gate is unresolved.
- `ThreatAbilityService.lua` adds per-match controller ownership, live-phase validation, map/threat allowlisting, energy, cooldown, recovery and an injected authoritative effect-owner boundary for the 13 proposed monster abilities. No combat effect is claimed until the effect owner is implemented and wired.
- `MapHazardService.lua` adds Tempest/Wildfire per-match pressure, forecast warning, region allowlisting, cooldown, expiry and cleanup for the eight proposed disaster actions. It mutates only server-authored hazard-region state; physical water/fire/weather, damage, route changes and objective consequences remain unimplemented.
- Neither service is wired into MatchPlace yet. The MatchPlace composition gap, trusted interaction adapter, individual extraction ledger and operational verification remain explicit blockers. These modules must not be treated as a completed playable match.


### Embodied threat rig follow-up

`ThreatRigFactory.lua` generates distinct provisional R6 greybox rigs for Warden, Bellman and Breaker when the configured ServerStorage rig folder is absent. Each rig has a Humanoid, standard R6 body-part names/joints, a role-specific silhouette treatment and `ProductionArtApproved=false`.

`ThreatCharacterService.lua` validates the exact MatchId role assignment, embodied-hunter map mode, live match and MapVersion before spawning the role's rig at the server-authored ThreatSpawn. It assigns the rig to the controller's Player.Character and sets server network ownership for all unanchored rig parts. Disaster Controllers are explicitly rejected by this physical-character path.

The rig templates are blockout assets, not final monster models. The service is not yet constructed by MatchPlaceBootstrap; animation, ability effect ownership, collision tuning, controller UI, disconnect policy and Studio playtesting remain open.


### Objective interaction and individual extraction follow-up

`MapGreyboxFactory.lua` now places one stable `ObjectiveMarkers` BasePart per required objective in the active map clone. `ObjectiveInteractionService.lua` binds server-created ProximityPrompts to these markers, validates the exact Survivor assignment for the MatchId, live phase, pinned MapVersion, server-measured range and line of sight, rate-limits the interaction and generates its own GUID before calling ObjectiveService with a fixed server-derived progress increment. The client cannot choose the target Instance, progress amount, completion state or operation ID.

`EscapeCoordinator.lua` separates extraction readiness from each participant's escape. It requires the final objective to be completed, validates the exact Survivor assignment, live phase, map version, extraction range and line of sight, then delegates an idempotent per-MatchId/per-UserId commit to an injected durable EscapeRepository. The durable repository is not yet implemented, and the coordinator is not yet wired into MatchPlace.

These modules close source-level adapter boundaries only. They do not prove objective resource/item consumption, full interaction UX, durable extraction persistence or a complete match result.
