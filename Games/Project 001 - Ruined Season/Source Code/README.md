# Ruined Season — Canonical Source Code

**Authority:** canonical executable source-code home for Project 001 inside the Obsidian vault.  
**Project home:** [[Games/Project 001 - Ruined Season/README - Project 001]]  
**Portfolio knowledge:** [[Development Intelligence/README - Development Intelligence]].

## Folder map
- `src/` — runtime-mapped server implementation.
- `prototypes/` — experimental modules, not runtime-integrated by default.
- `default.project.json` and `match.project.json` — separate LobbyPlace and MatchPlace project mappings, both using Ruined Season identifiers.
- `prototypes/catalog.json` — prototype lifecycle and provenance catalog.
- [[Games/Project 001 - Ruined Season/Source Code/README - Imported Source Snapshot]] — original source README, preserved as historical evidence.
- [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]] — imported file list, source blob hashes and migration record.

## Authority and synchronization
The Obsidian vault is the single source of truth. Edit canonical code here first. Any external GitHub project repository is a derived export/synchronization target and must not independently override this folder. If a conflict appears, record it and resolve it against the vault's approved decisions.

## Import provenance
- Imported from historical repository: `enginejank-arch/Afterlife`.
- Source branch: `main`.
- Source commit: `c3ead1ce57277879550c4d96e1f05c16aef8cee3`.
- Imported baseline: 57 Lua/Luau files plus four supporting files.
- Runtime files: 22 (after the Phase A MatchRecordRepository addition).
- Prototype files: 36.
- All 57 imported code files and three JSON metadata files matched their original Git blob hashes before the rename pass. The original README is also preserved and hash-matched.
- The subsequent Ruined Season rename is recorded as a separate vault commit; it does not alter the historical import baseline.

## Source organization
Runtime source and prototypes are deliberately separated. A prototype's presence does not imply integration, approval, correctness or runtime readiness. The code lifecycle is:

Prototype → review → approved integration plan → canonical source change → static/automated validation → Roblox Studio verification → playtest → release approval.

## Naming and compatibility
Current project-facing code, module comments, runtime folders, attributes, remotes, object names and Rojo mappings use **Ruined Season** identifiers. Two prototype modules were renamed to Ruined Season filenames and the prototype catalog was updated.

Three existing Roblox DataStore names remain unchanged for continuity with any previously written data:
- `AFTERLIFE_PlayerProfiles_v1`
- `AFTERLIFE_RoleHistory_v1`
- `AFTERLIFE_MatchTransfers_v1`

These are persistent storage identifiers, not the current game title. Do not rename them without a staged data migration that reads and validates old records, writes the new schema, supports rollback and proves no player or match data is stranded.

The map loader now prefers `RuinedSeasonMaps` and retains a temporary fallback to `AfterlifeMaps` for old Studio-place assets. Migrate any existing map template folder before removing that fallback.

## Verification boundary
The imported and renamed source has been statically inspected. JSON project mappings and prototype catalog are validated. No Luau parser, automated test suite, Roblox Studio session, live place, multiplayer test, publish or runtime verification was run in this migration.


## Current source audit

- [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]] — 21-module pre-change baseline plus subsequent OD-064 and Phase A repository source updates; static-only, not runtime verification.
- 36 prototype modules remain catalogued as not runtime integrated.
- Source identifiers, legacy DataStore names and import hashes remain unchanged; no source modification was performed in this audit.


## OD-064 source implementation update — 27 December 2026

The canonical runtime source now supports the approved two-player minimum at the shared configuration and lobby-policy layers. `MultiplayerConfig.MinimumPlayers` and `LobbyPolicy.MIN_PLAYERS/MIN_CAPACITY` are 2; LobbyPolicy derives its limits from MultiplayerConfig. Preferred size 10 and maximum 12 remain provisional only. See [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]] and [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]].

This change has not been parsed, tested, run in Roblox Studio or validated in a live experience. The complete match admission path, five-map runtime, MatchPlace composition and P0 persistence/results/rewards/return systems remain incomplete.


## Phase A transfer persistence source update — 27 December 2026

A new runtime module, `src/server/Services/MatchRecordRepository.lua`, has been added. It is injected into MatchBackend by both WaitingRoomBootstrap and MatchPlaceBootstrap. MatchBackend no longer opens the transfer DataStore or performs direct GetAsync/UpdateAsync calls. The existing store name, key prefix and record schema remain unchanged.

Current source inventory: 58 Lua/Luau files total (22 runtime modules and 36 prototypes), plus 3 JSON metadata files. The 57-file original import baseline remains immutable provenance; the repository module is a later canonical addition.

The extraction is partial: MatchBackend still defines transform callbacks, and ordered retry, revision checks, unknown-write recovery and exact teleport-attempt correlation remain open. No tests, Luau parser, Studio or live platform verification was run.


## Five-map runtime implementation — increment 01 (27 December 2026)

**Canonical workspace:** [enginejank-arch/obsidian-afterlife](https://github.com/enginejank-arch/obsidian-afterlife) — this repository is the version-controlled Obsidian vault and executable-source workspace. The earlier note incorrectly pointed at the separate `enginejank-arch/Afterlife` repository; that repository and its PR #6 are not authoritative for this work.

**Working branch:** [feature/ruined-season-five-map-runtime-foundation](https://github.com/enginejank-arch/obsidian-afterlife/tree/feature/ruined-season-five-map-runtime-foundation-rebased)  
**Source implementation snapshot:** `60bddbce4df5bb38e146f83df4bd293959725658`

Implemented source changes:
- Added `MapCatalog.lua` with all five OD-063 MapIds, exact threat-role pairing, pillar and controller mode.
- Updated LobbyPolicy, LobbyService, MapVoteService, MatchService, ObjectiveService and RoleService to validate/use the shared five-map registry.
- Expanded voting counts and tie resolution to all five map IDs.
- Added `MapManifestCatalog.lua` with the five proposed objective graphs, region IDs, solo requirement, spawn/start/protected-volume/extraction marker IDs and exact source YAML blob provenance. The catalog correctly retains `ManifestComplete=false`, `RuntimeReady=false` and all version pins unresolved.
- Added `MapManifestCompiler.lua` for structural graph/catalog validation and a versioned projection gate. It validates the generated Lua projection; full YAML-to-runtime generation and all resource/item/recipe/shelter/accessibility projections remain outstanding.
- Added `ThreatAbilityCatalog.lua` with the 21 proposed map-specific ability IDs, warning cues, counterplay and hard limits.
- Reworked MapLoader to distinguish `EmbodiedHunter` from `EnvironmentController`. Hunter maps require their named ThreatSpawnMarkers entry; disaster maps require a named ControllerAnchor and server-authored HazardRegions. Both require authored survivor spawn candidates, protected volumes, objective/resource/shelter folders and the exact extraction marker.
- MapLoader fails closed until all ten map/content/catalog/match-config version pins are approved, the manifest matches the shared map/threat/controller registry, `RuntimeReady=true`, and every named survivor spawn, threat start/controller anchor, protected volume, hazard region and extraction marker exists. No arbitrary invisible monster/controller body is created.
- MatchService freezes the loaded map context and exposes its map/catalog version pins in match snapshots. ObjectiveService pins MapVersion/ObjectiveGraphVersion and rejects objective definitions that drift from the manifest graph or solo contributor requirement.
- Static crosswalk inspection found no missing objective IDs, ability IDs or named start/extraction markers between the five canonical YAML manifests and the new source catalogs.

**Still not implemented:** physical Roblox map models/geometry; runtime-ready numeric manifest/catalog versions; the full YAML-to-runtime compiler/catalog projection (the structural projection validator and map-context version pins are present); actual ThreatService/MapHazardService ability execution; trusted objective/resource/shelter interactions; per-player EscapeCoordinator; controller input UI; animation/audio/VFX assets; MatchPlace lifecycle composition; and full 1v1 gameplay tests.

**Verification:** GitHub source reads and static text-level checks only. No Luau parser, automated test suite, Roblox Studio, live server, multiplayer playtest, asset import, publish or deployment was performed. The branch is not merged. No map or threat is complete or runtime-ready.


The five-map increment adds three source modules after the Phase A inventory: current source inventory is 62 Lua/Luau files (26 runtime/source modules and 36 prototypes, plus 3 JSON metadata files. This count includes four new map/threat support modules and is a repository inventory, not a readiness claim.
