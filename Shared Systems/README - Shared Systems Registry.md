# Pure Obsidian Vault Intelligence Memory — Shared Systems Registry

This is the portfolio-wide entry point for reusable systems, standards and contracts within **Pure Obsidian Vault Intelligence Memory**. The current game project is **Ruined Season** (formerly Afterlife). The catalog is intentionally conservative: a topic is not a shared system merely because more than one game might eventually need it.

## Registry

| System ID | System domain | Canonical specification | Maturity | Adoption |
|---|---|---|---|---|
| SH-001 | Portfolio project and game registry | [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]] | Specified governance model | Portfolio-wide |
| SH-002 | Truth labels, documentation authority and change control | [[Development Intelligence/Portfolio Knowledge Map]] | Specified governance model | Portfolio-wide |
| SH-003 | Production taxonomy and code lifecycle | [[Development Intelligence/Creative Production and Code Index]] | Specified governance model | Portfolio-wide |
| SH-004 | Shared Roblox/platform foundations | Not yet promoted; candidate material exists in Project 001 architecture | Candidate | None |
| SH-005 | Cross-game identity/profile and persistence | Not yet promoted; Project 001 contracts remain game-scoped | Candidate | None |
| SH-006 | Cross-game UI/input/accessibility foundations | Not yet promoted; Project 001 design remains game-scoped | Candidate | None |
| SH-007 | Cross-game asset, audio and animation pipelines | Not yet promoted; Project 001 production specs remain game-scoped | Candidate | None |

## Development Intelligence Vault

[[Development Intelligence/README - Development Intelligence]] and [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] govern extraction of reusable code, systems, mechanics, research, production workflows and lessons from Ruined Season and future projects. Preserve project provenance and classify each item as directly reusable, adaptable pattern, project-specific case study, or not transferable without redesign.

## What qualifies as shared

A system is shared only when it has a stable reusable responsibility, a versioned contract, documented configuration points, clear ownership/security boundaries and a real adopter or explicit portfolio-level rationale.

## Adoption modes

- **Adopt:** use the shared system's standard contract and implementation.
- **Configure:** use the system with documented game-specific settings.
- **Extend:** add behavior through a versioned adapter or extension point; do not fork the core contract silently.
- **Decline:** record why the game does not use it.
- **Candidate:** do not depend on it as a shared system yet.

## Required system record

Each promoted system must define: ID, purpose, non-goals, owner, maturity, version, public API, data model, authority/security boundary, dependencies, failure behavior, privacy implications, compatibility policy, test/verification evidence, migration path and adopting games.

## Current boundary

Project 001's detailed architecture and API contracts are authoritative for Project 001. They are not automatically global contracts. Promote a system only after extracting genuinely common behavior and reviewing all known consumers.

## Project adoption records

- Project 001 — [[Games/Project 001 - Ruined Season/Adopted Shared Systems]] records inherited governance applicability and keeps SH-004–SH-007 as candidates.
- Every future game maintains its own adoption register using [[Templates/Game Shared-System Adoption Register Template]].
- Adoption registers record game-specific decisions; this portfolio registry remains authoritative for system IDs, maturity and canonical specifications.

## Future additions

Add rows with stable IDs (SH-008 onward), create a canonical specification under this folder, and link each adopter's pinned version in its game-specific adoption register.


## Shared visual-production standards

- [[Shared Systems/Material Surface and Damage-State Standards]] — reusable material-family vocabulary, surface treatments, damage-state presentation and non-color state semantics. Individual games adopt/adapt these standards through their own art-direction authority; game-specific palettes remain in each project's Art area.
