# AFTERLIFE — MapLoader API Contract

Status: Initial source implementation committed; map assets are not yet present in the repository.

## Purpose

MapLoader validates server-owned map templates and clones one into the reserved MatchPlace. It does not define objectives, spawn resources, assign roles, or determine match outcomes.

## Template location

ServerStorage.AfterlifeMaps

Supported template names:
- ForgottenValley
- HollowForest

Each template must be a Model containing:
- SurvivorSpawns: Folder with one or more direct BasePart children.
- ThreatSpawn: BasePart.
- ObjectiveDefinitions: Folder.
- ResourceSpawns: Folder.
- ShelterZones: Folder.

This is the initial implementation schema. Map-specific hazard, threat traversal, evacuation, escape, and environmental assets require additional specifications before content production.

## API

- LoadMap(mapId, matchId) -> success, map data, reason
- GetLoadedMap(matchId) -> model, reason
- DestroyMap(matchId)
- Destroy()

## Rules

- Only supported map IDs are accepted.
- MatchId must be a bounded alphanumeric/hyphen identifier.
- A match cannot load a second map under the same MatchId.
- Templates are read from ServerStorage, never from client-supplied instances.
- Required folders and spawn parts are validated before cloning.
- SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns, and ShelterZones remain server-only in the ServerStorage template and are stripped from the Workspace clone so spawn/resource/shelter metadata is not replicated to clients.
- Cloned gameplay map is parented to Workspace and tracked by MatchId.
- GetTemplate(mapId) exposes the server-owned template to server services only.
- DestroyMap is idempotent.

## Current implementation

src/server/Services/MapLoader.lua

## Remaining work

- Author actual map models and commit/place them in the published experience.
- Validate all nested spawn markers and map-specific required assets.
- Add threat-specific spawn and traversal constraints.
- Add streaming, collision, performance, and lighting configuration.
- Add map cleanup ownership for all spawned objects.


## Map preflight scope addendum — static review 2026-12-26

MapLoader currently validates required top-level instance types and at least one direct BasePart under SurvivorSpawns. ObjectiveService separately validates objective IDs, attributes, dependency references, and dependency cycles. Neither layer currently validates RequiredPlayers against the actual roster or enforces a map's final-escape cardinality. A future map preflight contract should combine structural marker checks, objective graph checks, roster feasibility, map-specific win-condition declarations, and versioned asset manifests before match initialization. No map assets or source code were added in this review.
