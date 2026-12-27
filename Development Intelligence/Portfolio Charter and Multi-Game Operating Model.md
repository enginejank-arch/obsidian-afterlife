# Development Intelligence Vault — Portfolio Charter and Multi-Game Operating Model

**Status:** Owner-directed portfolio structure  
**Scope:** Entire multi-game development portfolio and reusable intelligence library  
**Canonical location:** `enginejank-arch/obsidian-afterlife`

## 1. Purpose

The **Development Intelligence Vault** is the portfolio-level knowledge system and the one-stop source of truth for future game development. It is not limited to one game. The portfolio may expand indefinitely to include additional games, shared systems, production pipelines, tools, standards, research and operating practices.

**Project 001, Goal 001 is Ruined Season (formerly Afterlife).** It remains the first game and the immediate development focus. Its name does not limit the scope of the wider Development Intelligence portfolio.

## 2. Portfolio hierarchy

```
Development Intelligence Vault — Portfolio / Canonical Knowledge Source
├── Governance, standards and portfolio decisions
├── Shared Systems — reusable specifications and contracts
├── Game Portfolio
│   ├── Project 001 — Ruined Season (formerly Afterlife)
│   ├── Project 002 — reserved for a future game
│   └── Project NNN — future games, added indefinitely
├── Production disciplines and asset pipelines
├── Research and evidence library
└── Tools, experiments and historical records
```

The Development Intelligence Vault is the canonical knowledge source. Each game has its own canonical Source Code folder in this vault, build and release lifecycle. External repositories are optional derived exports.

## 3. Shared systems model

Shared systems are reusable capabilities described and governed centrally. Examples of possible domains include identity/profile, inventory, progression, economy, matchmaking, multiplayer lifecycle, analytics, moderation/safety, UI foundations, input, accessibility, audio, animation, asset pipelines, telemetry and deployment operations.

This list is a taxonomy, not a claim that every system exists or is approved.

A shared system must have:
- Stable system ID and canonical specification.
- Purpose, scope and explicit non-goals.
- Public interfaces, data contracts and versioning policy.
- Ownership and authority boundaries.
- Security, privacy and trust requirements.
- Dependencies, failure modes and operational expectations.
- Maturity/status and evidence for that status.
- Adoption instructions and game-specific configuration points.
- Compatibility and migration policy.

A game can **adopt**, **configure**, **extend through a documented adapter**, or **decline** a shared system. Shared availability does not mean every game must use every system. Game-specific requirements must not be forced into a universal abstraction without a real reuse case.

## 4. Game project model

Every game is an independently scoped project inside the portfolio. Each game receives:
- Stable project number and canonical name.
- Project home page and game-specific specification index.
- Vision, audience, platforms, pillars and scope.
- Game-specific design and technical architecture.
- Adopted shared-system register with pinned contract versions.
- Canonical Source Code folder and optional derived export/sync conventions.
- Production asset and content register.
- Risks, unresolved owner decisions and acceptance gates.
- Current implementation and runtime-verification status.

Project 001 — Ruined Season is the first project. Its existing design, architecture, API contracts, research, source code and history remain associated with Project 001 unless a lesson is explicitly promoted to Development Intelligence with provenance and transferability.

## 5. Source-of-truth boundaries

| Information | Canonical home |
|---|---|
| Portfolio rules, game registry, shared-system registry | This vault |
| Shared-system specification and contract | `Shared Systems/` |
| A game's unique design and architecture | That game's project area and linked canonical subject folders |
| Canonical game implementation | That game's Source Code folder inside this vault |
| Research and external evidence | `Research/` with provenance and dates |
| Art/audio/animation/asset production specifications | Production indexes and subject folders |
| Decisions and approval state | Decision register and affected canonical specification |

The vault is authoritative for canonical source code. External repositories are derived exports/synchronization targets and must not override it. Do not treat a design document as evidence of a source feature.

## 6. Truth and lifecycle labels

Use the labels defined in [[Development Intelligence/Portfolio Knowledge Map]]. For shared systems, also use maturity states:

- **Idea** — captured, not evaluated.
- **Proposed** — scoped proposal awaiting approval.
- **Specified** — canonical contract and behavior written.
- **Prototype** — experimental implementation exists; not production-ready.
- **Integrated** — adopted by at least one named game and present in its source.
- **Verified** — tests and runtime evidence meet the system's acceptance criteria.
- **Production** — owner-approved for production use with operational ownership.
- **Deprecated** — replaced or no longer recommended; migration guidance retained.

A system may be at different maturity levels in different games. Record adoption per game.

## 7. Change control

- Portfolio-wide changes are recorded here and in the relevant registry.
- Game-specific changes update that game's canonical specification and decision record.
- Shared-system changes require compatibility review against all known adopters.
- Never silently change a contract consumed by a game. Version it and record migration requirements.
- Research can propose change but cannot approve it.
- Preserve rejected and superseded ideas as history; mark them clearly to prevent accidental reuse.
- Remove redundant navigation and false dependencies, not useful historical evidence.

## 8. Current portfolio baseline

- Portfolio: Development Intelligence.
- Project 001 / Goal 001: Ruined Season (formerly Afterlife).
- Platform and genre for Project 001: Roblox asymmetric multiplayer survival horror, as documented in the existing Project 001 design.
- Additional game projects: none registered yet.
- Shared systems: registry established; reusable-system promotion and adoption remain to be performed deliberately.
- Project 001 canonical source: [[Games/Project 001 - Ruined Season/Source Code/README]]. The former enginejank-arch/Afterlife repository is the imported source snapshot and may be used only as a derived export target.
- Knowledge vault: `enginejank-arch/obsidian-afterlife`.

## 9. Expansion rule

Add new games and systems as new registered entries. Do not redesign the portfolio hierarchy to accommodate each addition. Keep stable IDs, canonical homes, ownership, versioned contracts and clear game adoption records.


## 10. Complete-vault operating rule

The Obsidian vault is the single source of truth. The designated GitHub vault repository and branch are its synchronization/version-control channel. A successful update to the correct vault repository/branch proves delivery through that configured sync path. It does not prove that local-only settings, untracked attachments, canvases or plugin data are represented in Git; report those as separately uninspected. Use [[Architecture/Portfolio Organization and Migration Workboard]] for the full organization and validation workflow. The [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] defines the review and completion gates.
