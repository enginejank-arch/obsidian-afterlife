# Game Portfolio — Registry

**Portfolio authority:** [[Development Intelligence/README - Development Intelligence]]  
**Canonical source of truth:** the Obsidian vault. Each game is independently scoped and may adopt shared systems where appropriate.

## Registered games
| Project ID | Goal | Game | Status | Canonical source | Project home |
|---|---|---|---|---|---|
| Project 001 | Goal 001 | **Ruined Season** | Active; V1 is not yet functional, operational or monetized | Vault: [[Games/Project 001 - Ruined Season/Source Code/README]] | [[Games/Project 001 - Ruined Season/README - Project 001]] |

No other game is registered yet. Future entries use the next available project number; do not recycle IDs. Use [[Templates/Game Project Folder Blueprint]] for every new game's folder structure, authority boundary, indexes and lifecycle gates.

## Legacy project paths
- [[Games/Legacy Project 001 Compatibility Index]] — former Project 001 paths and preserved original source documents.

## Add a game
Create Games/Project NNN - Game Name/ using [[Templates/Game Project Folder Blueprint]]. At minimum, create:
1. README - Project NNN.md — identity, vision, status, owner, platform and canonical vault source location.
2. Project NNN - Specification Index.md — links to canonical design, architecture, contracts, production and research.
3. Adopted Shared Systems.md — each system ID, pinned version, adoption mode, configuration and exceptions.
4. Decisions and Risks.md — navigation to canonical unresolved choices, approvals and risks.
5. Source Code/README.md — canonical game source, kept separate from prototypes.
6. Add Design/, Architecture/, API Contracts/, Research/, Production/ and QA and Release/ subfolders only as content exists.

Register the game in this table and link it from the portfolio knowledge map. Every game gets its own Source Code folder inside the vault.

## Shared systems
All projects can discover the catalog in [[Shared Systems/README - Shared Systems Registry]]. A game uses a system only after its adoption and compatibility requirements are recorded.
