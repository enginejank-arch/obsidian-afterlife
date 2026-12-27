# Ruined Season — Canonical Source Code

<badge>Vault-authoritative</badge>

**Authority:** this folder is the canonical source-code home for Project 001 — Ruined Season.  
**Project home:** [[Games/Project 001 - Ruined Season/README - Project 001]]  
**Portfolio knowledge:** [[Development Intelligence/README - Development Intelligence]].

## Folder map
- src/ — runtime-mapped server implementation snapshot.
- prototypes/ — experimental modules, not runtime integrated by default.
- default.project.json and match.project.json — imported project mappings; review legacy identifiers before changing them.
- prototypes/catalog.json — imported prototype lifecycle/provenance catalog.
- README - Imported Source Snapshot.md — original source repository README, preserved as historical evidence.

## Authority and synchronization
The Obsidian vault is the single source of truth. Edit canonical code here first. Any external GitHub project repository is a derived export/synchronization target and must not independently override this folder. If a conflict appears, record it and resolve against the vault's approved decisions.

## Import provenance
- Imported from historical repository: enginejank-arch/Afterlife.
- Source branch: main.
- Source commit: c3ead1ce57277879550c4d96e1f05c16aef8cee3.
- Imported baseline: 57 Lua/Luau files plus four supporting files.
- Runtime files: 21.
- Prototype files: 36.
- The import was a source snapshot, not a runtime test or release.
- Hash verification: all 57 Lua/Luau files and three JSON metadata files match their source Git blob SHAs; original README content is preserved and hash-matched.
- Validation record: [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]].

## Code lifecycle
Runtime source and prototypes are deliberately separated. Prototype → review → approved integration plan → source integration → static/automated validation → Roblox Studio verification → playtest → release approval. A prototype's presence does not imply integration or approval.

## Naming migration
The imported snapshot retains legacy identifiers and paths so behavior is not silently changed during the authority migration. Rename comments, service folders, instance names, project mappings, catalog identifiers and data-store keys only after a dependency audit and compatibility plan. Current-facing documentation uses **Ruined Season**.
