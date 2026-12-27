# Game Project Folder Blueprint

**Purpose:** establish a clean, repeatable project boundary for every new game in the Development Intelligence portfolio.  
**Authority:** Development Intelligence and the Game Portfolio registry.  
**Status:** Portfolio organization standard for new projects; Project 001 migration remains staged.

## 1. Non-negotiable project boundary

Every game is its own independently scoped project. Its design, requirements, architecture, API contracts, implementation, assets, risks, owner decisions, tests and release evidence must remain identifiable without relying on another game's folder or assumptions.

The Obsidian vault is the single source of truth. Each game's canonical source code lives in that game's own Source Code folder. External GitHub repositories may be derived exports/synchronization targets; they do not independently override vault content.

Development Intelligence stores reusable portfolio knowledge, not each game's unique design or requirements. Shared Systems stores centrally governed systems with stable IDs and versioned contracts. A candidate is not automatically a shared implementation.

## 2. Recommended project structure

Create the next available stable ID, never recycle a retired ID:

    Games/
    └── Project NNN - Game Name/
        ├── README - Project NNN.md
        ├── Project NNN - Specification Index.md
        ├── Adopted Shared Systems.md
        ├── Decisions and Risks.md
    ├── Project NNN Subject Authority Crosswalk.md
        ├── Design/
        │   ├── README - Design.md
        │   ├── Core Loop and Player Experience.md
        │   ├── Modes and Gameplay Systems/
        │   └── UX and Accessibility/
        ├── Architecture/
        │   ├── README - Architecture.md
        │   ├── Runtime Composition/
        │   ├── Data and Persistence/
        │   ├── Multiplayer and Lifecycle/
        │   └── Security and Trust Boundaries/
        ├── API Contracts/
        │   ├── README - API Contracts.md
        │   └── Versioned contracts...
        ├── Research/
        │   ├── README - Project Research.md
        │   ├── Market and Competitor/
        │   ├── Player and Usability/
        │   └── Platform and Technical/
        ├── Production/
        │   ├── README - Production.md
        │   ├── Art and Models/
        │   ├── Animation/
        │   ├── Audio/
        │   ├── UI and UX/
        │   └── Asset and Content Registers/
        ├── Source Code/
        │   ├── README.md
        │   ├── src/
        │   ├── prototypes/
        │   ├── tests/
        │   ├── tools/
        │   └── Import Manifest.md
        ├── QA and Release/
        │   ├── README - QA and Release.md
        │   ├── Test Plans/
        │   ├── Playtest Reports/
        │   ├── Performance and Compatibility/
        │   └── Release Gates/
        └── Legacy/
            ├── README - Legacy Records.md
            └── Preserved historical and superseded documents...

Create folders as content exists; do not populate empty folders with filler. The project index should omit empty domains until needed.

## 3. Required project landing page

Every project home states:
- stable Project ID and current official game name;
- former name only if needed for provenance;
- owner/decision authority;
- vision, target audience, player fantasy and platform(s);
- development status with exact truth labels;
- canonical Source Code path;
- specification index and decision authority links;
- adopted/declined shared-system register;
- key risks, dependencies and next completion gate;
- last reviewed date and relevant current checkpoint.

Do not infer the vision, genre, audience, mechanics or approval state from another game.

## 4. Required project indexes and registers

1. **Specification Index:** navigation only; link to canonical documents and identify which record owns each subject.
2. **Adopted Shared Systems:** record system ID, exact contract version, adoption mode, configuration, exceptions and evidence. Include declined candidates and rationale.
3. **Decisions and Risks:** link to canonical decision records; never duplicate approval state or rationale.
4. **Source Code README and Import Manifest:** explain code authority, folder map, runtime/prototype boundary, provenance, hashes and validation limits.
5. **Subject Authority Crosswalk:** maps each project subject to one canonical document, identifies portfolio/shared boundaries, and records staged migration from any legacy root-level corpus.
6. **Implementation Traceability Matrix:** requirement → contract → source path → automated test → runtime evidence → release gate.
7. **QA and Release Index:** link test plan, fault injection, usability tests, performance/device coverage, operational readiness and release approval.

## 5. Source-code structure and lifecycle

- src/ is executable runtime source.
- prototypes/ is experimental and not runtime integrated by default.
- tests/ contains automated/unit/integration test source and fixtures.
- tools/ contains deterministic build, validation, import/export and development tools.
- Import Manifest records origin repository/commit, file paths, blob hashes and migration events.
- Generated files and build outputs must be explicitly classified and must not be confused with canonical authored source.
- A prototype moves through review → approved integration plan → canonical source change → static/automated validation → intended-environment verification → playtest → release approval. Never infer integration from file presence.

## 6. Document lifecycle and metadata

Every substantive document uses [[Templates/Knowledge Document Template]] or a discipline-specific template. It must record scope, status, canonical subject, authority, owner, date/version, location, evidence, dependencies, decision status and next action.

Use only truthful lifecycle labels:
- Idea / Research candidate
- Proposed
- Owner-approved
- Specified
- Prototype
- Integrated (named project and source evidence)
- Tested (named test and result)
- Runtime-verified (environment/build/evidence)
- Production-approved / Released
- Superseded / Historical

A research document cannot approve a product. A design cannot prove code exists. A committed source file cannot prove it executes.

## 7. Cross-project knowledge promotion

A project may contribute to Development Intelligence only after each candidate is classified:
1. **Directly reusable**
2. **Adaptable pattern**
3. **Project-specific case study**
4. **Not transferable without redesign**

Capture origin project, exact vault path, source version/hash, evidence, assumptions, constraints, failure modes and receiving-project validation. The receiving project must explicitly adopt, adapt or decline the item. Never make a game's mechanics, art direction, service names or data schema a portfolio default by accident.

## 8. New project creation checklist

- [ ] Assign next stable Project ID and confirm official name.
- [ ] Create project home and specification index.
- [ ] Create decisions/risks and shared-system adoption registers from templates.
- [ ] Create a Subject Authority Crosswalk that identifies one canonical location for each domain.
- [ ] Create Source Code folder with runtime/prototype/tests/tools separation.
- [ ] Create only the design, architecture, contract, research and production subfolders needed.
- [ ] Define project-specific authority and owner decision process.
- [ ] Add the project to [[Games/README - Game Portfolio]].
- [ ] Link it from [[00 - Vault Home]] and [[AFTERLIFE - Unified Knowledge Map]].
- [ ] Review Development Intelligence for relevant lessons, then record explicit adoption/decline.
- [ ] Add source/provenance, validation and release gates.

## 9. Project 001 migration treatment

Ruined Season predates this blueprint and has historical references in root subject folders (Architecture, API Contracts, Research, Products, Art, Audio and Client Design). Those documents remain canonical under their existing paths until moved in a controlled, domain-by-domain migration.

Do not bulk-move the existing corpus. For each migration wave:
1. Inventory the canonical document and all incoming/outgoing links.
2. Copy or move one bounded subject group into Games/Project 001 - Ruined Season.
3. Preserve source content and metadata.
4. Leave old-path compatibility stubs where backlinks or external references require them.
5. Update the Project 001 specification index and the authority map.
6. Validate wikilinks, Markdown links, embeds and source references.
7. Record what moved, what stayed, what conflicted and why.
8. Only later consider archival, with all provenance retained.

## 10. Current portfolio links

- [[Development Intelligence/README - Development Intelligence]]
- [[Development Intelligence/Portfolio Decision Ledger]]
- [[Development Intelligence/Transferability and Lessons Library]]
- [[Shared Systems/README - Shared Systems Registry]]
- [[Games/README - Game Portfolio]]
- [[Games/Project 001 - Ruined Season/README - Project 001]]
- [[Architecture/Portfolio Organization and Migration Workboard]]
