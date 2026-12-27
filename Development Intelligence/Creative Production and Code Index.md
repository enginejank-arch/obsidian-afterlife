# Pure Obsidian Vault Intelligence Memory — Creative Production and Code Index

**Scope:** portfolio-wide production taxonomy. Project-specific assets and prototypes remain game-scoped unless promoted to a shared pipeline or reusable asset standard.

## 1. Production domains

| Domain | Canonical index | Includes |
|---|---|---|
| Art and models | [[Art/README - Art and Models]] | Characters, creatures, environments, props, materials, VFX and model build specs |
| Audio | [[Audio/README - Audio Design]] | Sound direction, cue grammar, adaptive soundscapes, accessibility |
| Client experience | [[Design/Client/README - Client Experience]] | UI, HUD, screen states, navigation, input and accessibility |
| Animation | [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]] | Clip families, state transitions, rig/asset standards and QA |
| Products and asset packs | [[Products/README - Products]] | Product candidates, generated-asset briefs and validation |
| Code prototypes | [[Code/README - Code Vault]] | Vault-held project prototypes, separated from runtime source and reusable patterns |
| Game source | Project-specific Source Code folder inside the Obsidian vault | Canonical implementation, build configuration and tests |

## 2. Production lifecycle

Use a visible status on every production item:
1. Idea / research candidate.
2. Selected concept.
3. Specification complete.
4. Owner-approved for prototype.
5. Prototype created.
6. Integrated into a named game.
7. Verified against acceptance criteria.
8. Production-approved / released.
9. Deprecated or superseded.

Do not skip states. A written model brief is not a mesh; an animation storyboard is not a clip; a SoundId placeholder is not a recording; a UI concept is not an integrated HUD; a code prototype is not a production module.

## 3. Shared versus game-specific production

- Reusable pipeline rules, naming standards, asset validation and generic tools may be promoted to [[Shared Systems/README - Shared Systems Registry]].
- Game-specific art, audio, animation, map assets and UI remain within that game's specification and asset register.
- Shared assets require provenance, licensing, compatibility, performance budgets and explicit adoption.
- A game may use a shared template and customize it through documented variants; do not force a universal style where the games need different identities.

## 4. Canonical code boundary

- Knowledge, specifications, decisions and canonical code: this Obsidian vault.
- Project 001 implementation and prototypes: [[Games/Project 001 - Ruined Season/Source Code/README]].
- External repositories: derived export/synchronization targets or historical import sources; they must not override vault code.
- Each future game receives its own Source Code folder inside the vault. Shared code knowledge belongs in Development Intelligence; a shared implementation is created only when ownership, versioning, deployment and consumer compatibility are defined.

## 5. Required production metadata

Stable ID, owning game or shared system, discipline, purpose, status, specification link, dependencies, provenance/license, target platform, performance/readability budget, accessibility equivalent, acceptance criteria, source/asset location and verification evidence.

## 6. Filing rules

Keep existing folder indexes as subject entry points. New portfolio-wide production rules go in the portfolio/shared-system layer; game-specific specifications remain in their established subject folders and are linked from the game's specification index. Avoid redundant copies of the same catalog or status table.


## Single code source
The vault stores canonical Lua/Luau source for each project. Project 001 implementation and prototypes live in [[Games/Project 001 - Ruined Season/Source Code/README]]. External repositories are derived exports or historical snapshots. Prototype presence is not runtime integration.
