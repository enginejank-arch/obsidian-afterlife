# Game Portfolio — Registry

This is the canonical directory of games within the AFTERLIFE portfolio. Every game is an independent project that can use the shared-system library where appropriate.

## Registered games

| Project ID | Goal | Game | Status | Source repository | Canonical home |
|---|---|---|---|---|---|
| Project 001 | Goal 001 | AFTERLIFE | Active first game; V1 implementation incomplete | `enginejank-arch/Afterlife` | [[Games/Project 001 - AFTERLIFE/README - Project 001]] |

No other game is registered yet. Future entries use the next available project number; do not recycle IDs.

## Add a game

Create `Games/Project NNN - Game Name/` with:
1. `README - Project NNN.md` — identity, vision, status, owner, platform and source repository.
2. `Project NNN - Specification Index.md` — links to canonical design, architecture, contracts, production and research.
3. `Adopted Shared Systems.md` — each system ID, pinned version, adoption mode, configuration and exceptions; use [[Templates/Game Shared-System Adoption Register Template]].
4. `Decisions and Risks.md` — navigation to canonical unresolved choices, approvals and risks; use [[Templates/Game Decisions and Risks Index Template]] and avoid duplicating decision text.

Register the game in this table and link it from [[AFTERLIFE - Unified Knowledge Map]].

## Shared systems

All projects can discover the catalog in [[Shared Systems/README - Shared Systems Registry]]. A game uses a system only after its adoption and compatibility requirements are recorded.
