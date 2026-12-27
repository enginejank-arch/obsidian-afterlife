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
- Runtime files: 21.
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

- [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]] — bounded static review of all 21 runtime Lua/Luau modules, exact P0/P1 source findings and implementation order.
- 36 prototype modules remain catalogued as not runtime integrated.
- Source identifiers, legacy DataStore names and import hashes remain unchanged; no source modification was performed in this audit.
