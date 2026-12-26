# AFTERLIFE — Knowledge Vault Home

> **The canonical knowledge source for the complete game-development portfolio.** This vault holds portfolio governance, shared-system specifications, game-specific truth, production standards, research evidence, and historical decisions. It is designed to grow indefinitely without making any one game the boundary of the whole project.

**Canonical vault:** `enginejank-arch/obsidian-afterlife` · `main`  
**Current first game:** Project 001 — AFTERLIFE  
**Project model:** one portfolio, shared systems, independently scoped games.

## Start here — read in this order

1. [[AFTERLIFE - Portfolio Charter and Multi-Game Operating Model]] — purpose, scope, hierarchy, cross-game reuse and governance.
2. [[AFTERLIFE - Project Dashboard]] — current portfolio and Project 001 status, priorities and verified gaps.
3. [[AFTERLIFE - Unified Knowledge Map]] — authority, truth labels, source-of-truth boundaries and system relationships.
4. [[Games/README - Game Portfolio]] — game registry and project navigation.
5. [[Shared Systems/README - Shared Systems Registry]] — reusable systems, ownership, adoption and maturity.
6. [[Games/Project 001 - AFTERLIFE/README - Project 001]] — Project 001 home and current game specification.
7. [[AFTERLIFE - Creative Production & Code Index]] — production taxonomy, code lifecycle and asset pipelines.
8. [[Architecture/README - Architecture]] — Project 001 architecture and integration.
9. [[API Contracts/README - API Contracts]] — exact Project 001 service interfaces.
10. [[Research/00 - Deep Research Navigation]] — research and evidence navigation.
11. [[Always follow this rule no matter what]] — preserved master rules.

## Navigate by work

| Need | Canonical entry |
|---|---|
| Portfolio direction, scope, governance | [[AFTERLIFE - Portfolio Charter and Multi-Game Operating Model]] |
| Current work and priorities | [[AFTERLIFE - Project Dashboard]] |
| A specific game | [[Games/README - Game Portfolio]] |
| A reusable system or standard | [[Shared Systems/README - Shared Systems Registry]] |
| Project 001 game design | [[02 - Game Design/README - Game Design]] |
| Project 001 architecture | [[Architecture/README - Architecture]] |
| Project 001 API contracts | [[API Contracts/README - API Contracts]] |
| Art, audio, UI, animation and asset specifications | [[AFTERLIFE - Creative Production & Code Index]] |
| Prototypes and actual code locations | [[Code/README - Code Vault]] |
| Evidence, competitors, platform and retention research | [[Research/00 - Deep Research Navigation]] |
| Decisions, conflicts and unresolved approvals | [[Architecture/Design Reconciliation and Owner Decisions]] |

## Authority order

When records disagree, use this order and record unresolved conflicts rather than silently choosing:

1. Explicit owner instruction or owner-approved decision.
2. This portfolio charter for portfolio-wide governance and scope.
3. The current approved specification for the affected game or shared system.
4. The relevant system contract and architecture record.
5. Current committed source, for what is actually present in a repository.
6. Static audits and source-to-contract reconciliations.
7. Research, proposals, drafts, generated concepts and historical records.

**Evidence labels:** Owner-approved · Documented decision · Proposed · Committed · Statically reviewed · Runtime-verified · Unknown/unresolved.

A specification does not prove implementation. A committed file does not prove it runs. A prototype does not prove production readiness. Research does not grant approval.

## Repository boundaries

- `enginejank-arch/obsidian-afterlife` is the canonical knowledge, specification, decision and research vault.
- `enginejank-arch/Afterlife` is the Project 001 Roblox/Luau game-source repository.
- Other game repositories may be created as the portfolio expands. Each game source repository must link back to this vault and declare its adopted shared-system versions.
- The vault may contain prototypes and generated production briefs, but those are not silently promoted into game source.

## Existing content organization

Existing subject folders are retained to preserve document history and established Obsidian links. Their indexes now route readers through the portfolio/game/shared-system hierarchy. New portfolio-wide standards belong under `Shared Systems/`; each new game's canonical home belongs under `Games/Project NNN - Name/`. Existing Project 001 folders remain the detailed content stores until a deliberate, link-safe migration is performed.

## Maintenance rules

- Keep one canonical specification per subject; link to it rather than copy it.
- Preserve original ideas and historical evidence. Supersede with a dated decision or archive marker; do not silently erase.
- Every new game receives a unique project ID, home page, scope, owner, source repository, status and adopted shared-system register.
- Every reusable system receives an owner, stable ID, contract/version, maturity, dependencies, security boundary and adoption notes.
- Each game explicitly adopts, configures, extends or declines a shared system. Availability does not imply mandatory use.
- Separate owner-approved facts, proposals, implementation status and runtime evidence.
- Add cross-links only when they represent a real dependency or useful navigation path.
- Update the dashboard only when status, priority or a decision materially changes.
- Preserve [[Always follow this rule no matter what]]; do not rewrite master rules without explicit owner approval.
