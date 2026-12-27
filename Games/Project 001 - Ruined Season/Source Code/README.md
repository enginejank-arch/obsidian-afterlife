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


## Matchmaking implementation wave 1 — 27 December 2026

On branch `codex/rs-matchmaking-matchplace-implementation-v4`:
- Derived code sync branch: https://github.com/enginejank-arch/Afterlife/tree/codex/rs-matchmaking-matchplace-implementation-v4.
- Separated social-lobby bounds (1–24) from standard match bounds (2–12).
- Set the standard match target/preferred population to 12 and the server-side fill window to 30 seconds.
- Added `MatchmakingPolicy.lua` for deterministic whole-party roster packing, immediate full-roster launch eligibility and underfilled launch eligibility after the fill window.
- Added an isolated Rojo `test.project.json` and executable self-test script for full launch, timeout launch, party deferral and whole-party inclusion. The tests are authored but have not been executed.
- Hardened `MatchRuntimeService` so pre-start roster loss invalidates startup instead of silently shrinking the roster or waiting indefinitely.

**Not complete:** durable global queue storage, cross-server reservation/fencing, dispatch outbox, queue worker/recovery, queue-generation integration, party service integration, matchmaking UI, MatchCoordinator/MatchBackend roster-lock integration, MatchPlace composition, durable abort/return handling, runtime testing and Studio verification. No completion or runtime-readiness claim is made.

## Durable matchmaking queue implementation wave 2 — 27 December 2026

On branch `codex/rs-durable-matchmaking-queue-v1`:
- Added `src/server/Services/MatchmakingQueueRepository.lua` as the canonical DataStore-backed queue/reservation repository.
- Added party ticket persistence, user de-duplication, worker lease fencing, atomic frozen-roster reservation, exactly-one-Threat role validation, per-source-server dispatch outbox records, dispatch acknowledgements, and guarded rollback.
- Added `tests/MatchmakingQueueRepositoryTest.server.lua` and registered it in `test.project.json`.
- Synced the runtime module and test project to the derived `enginejank-arch/Afterlife` repository branch.

This is **partial implementation**, not a completed global matchmaking system. There is no running queue worker, MessagingService subscriber, distributed-source MatchBackend/MatchCoordinator transfer adapter, or MatchArrivalService role validation yet. Queue repository tests are authored but have not been executed in Roblox Studio or another Roblox runtime. No live DataStore contention, MessagingService, cross-server transfer, or crash-recovery verification is claimed.

The current repository has fail-closed bounds of 128 queued tickets, 32 retained reservations and 64 outbox records per queue key. A retention/archive and scale design is required before production use. See [[Architecture/Ruined Season Durable Global Matchmaking Queue and Reservation Implementation Record]].