# Ruined Season — Canonical Source Code

**Authority:** canonical executable source-code home for Project 001 inside the Obsidian vault.  
**Project home:** [[Games/Project 001 - Ruined Season/README - Project 001]]  
**Portfolio knowledge:** [[Development Intelligence/README - Development Intelligence]].

## Folder map
- `src/server/` — runtime-mapped Waiting Room/server implementation.\n- `src/match/` — MatchPlace bootstrap and runtime modules.\n- `src/client/` — production client UI/runtime modules, including the Outfitter & Exchange controller.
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
- Original imported runtime baseline: 22 modules after Phase A MatchRecordRepository extraction.\n- Current runtime inventory: 32 modules after MapCatalog/queue, shop, and map greybox additions; 36 prototypes remain separately catalogued.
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


## Five-map runtime foundation — increment 01 (27 December 2026)

A draft source implementation is under review in the derived GitHub repository:
- Branch: https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-five-map-runtime-foundation
- Draft PR: https://github.com/enginejank-arch/Afterlife/pull/6
- Source head: `818efd2540407264c1ca4db4ba198bafa9c0cd9a`

The increment adds `MapCatalog.lua` for the OD-063 five-map roster and routes RoleService threat-role resolution, MapVoteService map validation/tallies, and MapLoader's map-ID admission through that registry. The catalog explicitly marks every map `RuntimeReady = false`.

This is only the first source foundation increment. It does not create map geometry/assets, three missing design manifests, threat ability systems, the Disaster Controller interface, the versioned manifest compiler, trusted objective interactions, or MatchPlace composition. MapLoader still has its legacy physical ThreatSpawn template requirement and is not yet compatible with the approved environmental-system controller mode. The upstream P0 profile/results/return/composition dependencies remain open. Static source inspection only; no Luau parser, automated tests, Roblox Studio or live runtime verification was performed. Do not mark any map complete or runtime-ready.


## OD-065/066 and five-map source implementation tranche — 27 December 2026

Canonical vault source branch: `codex/rs-od065-canonical-source-sync-v3`. The current source snapshot now includes:
- `MapCatalog.lua` for exactly five V1 MapIds and threat/controller pairing. Every entry remains `RuntimeReady=false`; expansion candidates are excluded.
- Shared 1–24 social-lobby and 2–12 match bounds, one human Controller, 1–11 Survivors, 12-player target and 30-second fill policy.
- LobbyService local queue snapshots and revision-fenced whole-lobby lock/release methods.
- MatchmakingPolicy deterministic best-fit whole-group packing and MatchmakingQueueRepository durable Q_GLOBAL reservation/dispatch/unlock ledger.
- Studio contract test sources and a separate `test.project.json`.

**Party boundary:** PartyService now models 2–3-member Survivor-only parties and independent solo groups inside a shared 1–24 lobby. The durable global worker and queue orchestration are not yet composed, so no public queue action is exposed.

## Outfitter & Exchange source synchronization — 27 December 2026

The current source also includes the latest shop-area implementation: `ShopController.client.lua`, `ShopService.lua`, `CosmeticCatalog.lua`, `CatalogPublicationValidator.lua`, `JunctionShopAreaService.lua`, `PurchaseFingerprint.lua`, current `MonetizationService.lua`, `MonetizationCatalog.lua` and `PlayerDataService.lua`. The LobbyPlace project mapping preserves the client controller and ShopPreviewAssets; WaitingRoomBootstrap preserves shop initialization and adds queue source identity.

Commerce remains disabled. No real product/pass IDs or grants are approved. No Studio purchase/receipt/ownership, device, crowd, multiplayer or live runtime verification is claimed.

See [[Games/Project 001 - Ruined Season/Source Code/Matchmaking Implementation Status]], [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] and the current source handoff PRs:
- https://github.com/enginejank-arch/Afterlife/pull/10
- https://github.com/enginejank-arch/obsidian-afterlife/pull/102


## Party and role eligibility source additions

`PartyService.lua` now owns party creation/invites/joins/leaves, 2–3-member party generation, solo queue groups, party-specific queue snapshots and group lock/unlock fencing. The social LobbyService remains a separate 1–24 gathering space. WaitingRoomServer exposes party management actions, but queue actions are withheld until the durable worker is implemented. MatchmakingPolicy and MatchmakingQueueRepository preserve Party/Solo kind, group generation/revision and SurvivorOnly/ControllerOrSurvivor eligibility. MatchService/RoleService enforce that parties cannot supply the Threat Controller.

The legacy whole-lobby `StartLobby` action is blocked with `PartyQueueRequired`. Every V1 map remains `RuntimeReady=false`; party queue admission, MapLoader, ObjectiveService, MatchBackend and MatchService fail closed until the map has authored runtime assets.
