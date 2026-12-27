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

The canonical runtime source now supports the approved two-player minimum at the shared configuration and lobby-policy layers. `MultiplayerConfig.MinimumPlayers` and `LobbyPolicy.MIN_PLAYERS/MIN_CAPACITY` are 2; LobbyPolicy derives its limits from MultiplayerConfig. Preferred size 12 and maximum 12 are approved; the match fill window is 30 seconds. Social lobby capacity is separately 1–24. See [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]] and [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]].

This source change is included in the green Luau compile/contract/Rojo CI. It has not been run in Roblox Studio or validated in a live experience. The complete match admission path, five-map runtime, MatchPlace composition and P0 persistence/results/rewards/return systems remain incomplete.


## Phase A transfer persistence source update — 27 December 2026

A new runtime module, `src/server/Services/MatchRecordRepository.lua`, has been added. It is injected into MatchBackend by both WaitingRoomBootstrap and MatchPlaceBootstrap. MatchBackend no longer opens the transfer DataStore or performs direct GetAsync/UpdateAsync calls. The existing store name, key prefix and record schema remain unchanged.

Current source inventory: 71 Lua/Luau files total (28 runtime modules, 36 prototypes and 7 test/runner files), plus 3 JSON metadata files. The 57-file original import baseline remains immutable provenance; the repository module is a later canonical addition.

The extraction is partial: MatchBackend still defines transform callbacks, and ordered retry, revision checks, unknown-write recovery and exact teleport-attempt correlation remain open. No tests, Luau parser, Studio or live platform verification was run.


## Five-map runtime foundation — increment 01 (27 December 2026)

A draft source implementation is under review in the derived GitHub repository:
- Branch: https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-five-map-runtime-foundation
- Draft PR: https://github.com/enginejank-arch/Afterlife/pull/6
- Source head: `818efd2540407264c1ca4db4ba198bafa9c0cd9a`

The increment adds `MapCatalog.lua` for the OD-063 five-map roster and routes RoleService threat-role resolution, MapVoteService map validation/tallies, and MapLoader's map-ID admission through that registry. The catalog explicitly marks every map `RuntimeReady = false`.

This is only the first source foundation increment. It does not create map geometry/assets, three missing design manifests, threat ability systems, the Disaster Controller interface, the versioned manifest compiler, trusted objective interactions, or MatchPlace composition. MapLoader still has its legacy physical ThreatSpawn template requirement and is not yet compatible with the approved environmental-system controller mode. The upstream P0 profile/results/return/composition dependencies remain open. Static source inspection only; no Luau parser, automated tests, Roblox Studio or live runtime verification was performed. Do not mark any map complete or runtime-ready.


## Durable matchmaking queue and transfer implementation — wave 3 (27 December 2026)

The canonical runtime source now includes:
- `MatchmakingQueueRepository.lua`: durable party tickets, worker fencing, atomic frozen reservations, immutable reserved-server destinations, per-user arrival ledger and arrival-confirmed per-party outbox completion.
- `MatchmakingQueueAdmissionService.lua`: turns a locked social lobby into an idempotent map-scoped whole-party ticket; queued cancellation is revision-checked.
- `MatchmakingQueueWorker.lua`: polling fallback, fenced worker ownership, fair human Threat selection through RoleService/RoleHistoryStore, reservation commit, destination binding and MessagingService wake-ups.
- `MatchmakingQueueDispatchService.lua`: source-server topic subscriber, exact lobby token/party roster validation, partial-transfer reconciliation and whole-party dispatch through `MatchBackend:DispatchQueueParty` to one immutable ReservedServerId.
- `MatchBackend:DispatchQueueParty`: the shared transfer facade validates the durable reservation/outbox/attempt and exact pending party before invoking TeleportAsync.
- `MatchArrivalService.lua` and `MatchPlaceBootstrap.server.lua`: destination-side source verification and durable frozen-roster admission; roles, map and join order are applied from the reservation, never from client-supplied data.
- `MatchmakingQueueRepository:CompleteReservation`: idempotent result-commit completion for fully arrived reservations, unlocking users for direct Results-to-Requeue. MatchService result-event wiring remains open.
- Contract tests for repository arrival/destination semantics, worker reservation/role/outbox behavior, source-server whole-party dispatch, frozen role cardinality/map compatibility and MatchService record adaptation.

The Waiting Room's StartLobby action now enqueues a party instead of launching a single-lobby match. Map-scoped queues currently use the two map IDs present in the existing MapVoteService and RoleService source. The five-map expansion is not silently included in this queue increment.

**Verification:** GitHub Actions passed on both canonical and derived runtime branches. The canonical workflow compiled 34 Luau files; the runtime mirror compiled 32; both ran 23/23 deterministic Luau contract cases and built the Waiting Room, MatchPlace and isolated test Rojo projects. This is verified source/contract/build evidence, not live Roblox engine verification: DataStore, MessagingService, TeleportService, multi-server and crash-recovery tests remain open. MatchArrivalService now emits a MatchService-compatible record and MatchService consumes frozen roles without reselecting the Threat. MatchPlace gameplay composition after RosterCompleted remains a separate open gate because MatchPlaceBootstrap still lacks the complete gameplay graph and approved reward/disconnect policies. The current 128-ticket / 32-reservation / 64-outbox bounds are fail-closed guardrails, not final production scale/retention policy.
