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
- Historical Phase A inventory: 22 runtime modules after the MatchRecordRepository addition; see the current branch inventory below for subsequent canonical additions.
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
The imported and renamed source has been statically inspected. JSON project mappings and prototype catalog are validated. No Luau parser, test runner, Roblox Studio session, live place, multiplayer test, publish or runtime verification was run in this migration. Current main later added a test project and one matchmaking service test.


## Current source audit

- [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]] — 21-module pre-change baseline plus subsequent OD-064 and Phase A repository source updates; static-only, not runtime verification.
- 36 prototype modules remain catalogued as not runtime integrated.
- Source identifiers, legacy DataStore names and import hashes remain unchanged; no source modification was performed in this audit.


## OD-064 source implementation update — 27 December 2026

The canonical source supports the approved two-player minimum at the shared configuration and lobby-policy layers. `MultiplayerConfig.MinimumPlayers` and `LobbyPolicy.MIN_PLAYERS/MIN_CAPACITY` are 2; LobbyPolicy derives its limits from MultiplayerConfig. Preferred size 10 and maximum 12 remain provisional only. The five-map registry/Studio greybox work is in the feature branch below; production readiness remains blocked. See [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]] and [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]].

This change has not been parsed, tested, run in Roblox Studio or validated in a live experience. The complete match admission path, five-map runtime, MatchPlace composition and P0 persistence/results/rewards/return systems remain incomplete.


## Phase A transfer persistence source update — 27 December 2026

A new runtime module, `src/server/Services/MatchRecordRepository.lua`, has been added. It is injected into MatchBackend by both WaitingRoomBootstrap and MatchPlaceBootstrap. MatchBackend no longer opens the transfer DataStore or performs direct GetAsync/UpdateAsync calls. The existing store name, key prefix and record schema remain unchanged.

Current source inventory on this branch: 64 Lua/Luau files total (27 runtime files: 25 service modules and 2 bootstrap scripts; 36 prototypes; 1 test script), plus 3 JSON metadata files. The 57-file original import baseline remains immutable provenance; the repository module is a later canonical addition.

The extraction is partial: MatchBackend still defines transform callbacks, and ordered retry, revision checks, unknown-write recovery and exact teleport-attempt correlation remain open. No tests, Luau parser, Studio or live platform verification was run.


## Historical derived-repository five-map proposal — 27 December 2026

The derived repository proposal remains available for provenance:
- Branch: https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-five-map-runtime-foundation
- Draft PR: https://github.com/enginejank-arch/Afterlife/pull/6
- Source head: `818efd2540407264c1ca4db4ba198bafa9c0cd9a`

That proposal introduced the initial OD-063 map registry but was not the canonical source authority. Its contemporaneous limitations are superseded by the canonical-vault feature branch below, which adds the missing registry API expected by MapGreyboxFactory, controller-mode-aware MapLoader behavior, Studio-only greybox generation, objective markers and a Studio-only interaction adapter. The external repository remains a derived export target; it has not been updated by this branch.

## Canonical vault implementation increment — 27 December 2026

Implementation branch: [feature/ruined-season-gameplay-foundation-rebased-20261227](https://github.com/enginejank-arch/obsidian-afterlife/tree/feature/ruined-season-gameplay-foundation-rebased-20261227).

This increment adds a canonical five-map registry and Studio-only greybox projection inputs, routes lobby validation, map voting, role assignment, match admission, objective initialization and transfer preparation through the shared registry, and supports separate embodied-hunter and environmental-controller map markers. LobbyService and MatchBackend reject non-runtime-ready maps outside Studio; a map cannot become runtime-ready without an Approved manifest and all nine version pins. Delayed map-vote callbacks are fenced by VoteId so an old timer cannot finalize a replacement vote.

All five map definitions remain `RuntimeReady = false` and every projected manifest is `DesignOnly`. A production map requires an approved manifest status plus all nine version pins (MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and MatchConfigVersion), the readiness flag and an approved production template. MapLoader carries those pins into MapContext. The greybox catalog is not a production manifest compiler and does not resolve the authored manifests' TBD versions, balance, item requirements, asset rights or final presentation. Greybox generation and selection are restricted to Roblox Studio. Generated templates carry `GreyboxOnly`; MapLoader rejects greybox and unapproved templates in production even if a readiness flag is accidentally changed. Production map voting remains closed until a map is explicitly approved and verified as runtime-ready.

The increment does not complete MatchPlace gameplay composition, the production item-aware trusted interaction system, individual escape, durable results/rewards/return, profile lease fencing, inventory/crafting/shelters, threat ability runtimes, production client UI, or release verification. No Luau parser or automated test was run; no Roblox Studio execution, teleport/DataStore integration test or playtest occurred. Mainline includes one matchmaking service test, but it was not executed.

## Studio objective interaction prototype — 27 December 2026

The five-map greybox increment now adds server-authored objective interaction markers and a Studio-only `ObjectiveInteractionService`. MatchService binds/unbinds the adapter with the map lifecycle and updates prompt availability with match phase/objective state. The server validates admitted player identity, Survivor role, active phase, living character, range, line of sight, map-instance ownership and a server-generated interaction nonce before applying greybox progress.

This adapter deliberately uses one progress unit per prompt and has no item/inventory checks. It is a greybox prototype only. Production requires the approved item-aware trusted interaction adapter and the complete MatchPlace composition. The final `ExtractionReady` node does not commit an individual escape or Survivor victory; per-player escape remains a separate missing system.