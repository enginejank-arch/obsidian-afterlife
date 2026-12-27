# Source Authority and Provenance — Ruined Season

**Current authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Owner decision:** the Obsidian vault is the single source of truth, including executable source code.  
**GitHub role:** vault synchronization/version control and optional derived exports.

## Historical import
The initial source snapshot was imported from `enginejank-arch/Afterlife`, `main`, commit `c3ead1ce57277879550c4d96e1f05c16aef8cee3`. The 57 Lua/Luau files and three JSON files matched their source blob hashes before the project rename pass. See [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]].

## Current identity
Project 001 is **Ruined Season**. Runtime and prototype identifiers and both Rojo mappings now use Ruined Season naming. Old import names remain only where required to preserve provenance or persistent storage continuity.

## Persistent compatibility exceptions
The following DataStore names are retained to avoid creating empty replacement stores and stranding existing data:
- `AFTERLIFE_PlayerProfiles_v1`
- `AFTERLIFE_RoleHistory_v1`
- `AFTERLIFE_MatchTransfers_v1`

The map loader also has a temporary fallback from `RuinedSeasonMaps` to `AfterlifeMaps` for existing Studio assets.

## Truth boundary
File presence and hash validation prove that code is stored in the vault and matches the recorded import or migration blob. They do not prove Luau syntax validity, correctness, integration, Studio execution, multiplayer behavior or production readiness.
