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

## OD-065 population configuration update — 27 December 2026

Canonical source now separates lobby occupancy from match admission:

- `MultiplayerConfig.LobbyMinimumPlayers = 1`
- `MultiplayerConfig.LobbyMaximumPlayers = 24`
- `MultiplayerConfig.MatchMinimumPlayers = 2`
- `MultiplayerConfig.MatchMaximumPlayers = 24` (inherited from the originating lobby ceiling)
- `LobbyPolicy` validates lobby capacity separately from match-start eligibility.
- `LobbyService` continues to own lobby creation/membership; a one-player Open lobby is valid.
- `MatchBackend`, `MatchService` and `RoleService` enforce match-specific bounds.

OD-065 requires one Monster or Disaster threat controller plus at least one Survivor to start. The source edits are committed on the owner-policy branch; static assertions do not replace Luau type checking, tests or Studio validation.


## OD-066 multiplayer population bounds

Waiting-room lobbies accept 1–24 players. A single match accepts 2–12 players. Each match has exactly one human-controlled Monster or Disaster threat controller and assigns every other participant as a Survivor; the maximum composition is 1 threat + 11 Survivors. Do not use lobby maximum as match maximum. OD-066 supersedes OD-065's inferred 24-player match ceiling.


## OD-067/OD-068 party matchmaking and session continuity — 27 December 2026

The canonical source now includes the pure, side-effect-free PartyMatchmakingPolicy.lua kernel. It validates party rosters, public/backfill candidate state, unique UserIds, Threat consistency, whole-party capacity and reserved Threat capacity for forming matches. Candidate selection preserves the queue order supplied by its caller and does not invent MMR, region, map or paid-priority policy.

Source inventory after this addition: 59 Lua/Luau files total (23 runtime modules and 36 prototypes), plus 3 JSON metadata files.

**Not implemented by this policy kernel:** PartyService, durable cross-server queue repository, PartyMatchmakingService, atomic placement claims, MatchAdmissionService, live active-match backfill, MatchContinuationService, or MatchResultsRepository integration. These remain explicit implementation work. No Luau parser, unit tests, Studio session or live multi-server verification was run.


## OD-069 unified queue policy update — 27 December 2026

PartyMatchmakingPolicy now applies the approved population-first candidate tier order: existing Active public matches with explicit BackfillOpen first, then compatible Forming/Open/Preparing public matches. It preserves provider order within each tier and does not add MMR, map, region or paid-priority policy. The pure policy also validates solo tickets and can propose a new roster from one solo Threat ticket plus complete Survivor solo/party units, capped at 12 total.

This is still a pure policy kernel, not the global queue. It does not persist tickets, atomically claim candidates, create MatchIds, reserve servers or teleport players. Solo/party ticket persistence, public-lobby queue UI, friend join/invite integration, random Survivor cohort assembly, Threat ticket assignment, atomic cross-server claims, MatchAdmissionService, direct Results-to-Requeue integration and safe active backfill remain unimplemented. No Luau parser, automated tests, Studio session or live multi-server verification was run.
