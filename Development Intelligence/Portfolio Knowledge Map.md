# Development Portfolio — Unified Knowledge Map

**Purpose:** identify the canonical authority for every portfolio, game, system, production and evidence domain.  
**Portfolio knowledge system:** Pure Obsidian Vault Intelligence Memory  
**Canonicalization and lifecycle:** [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]], organized under `Development Intelligence/`.  
**Portfolio:** Game Development Portfolio · **Current game:** Project 001 — Ruined Season (formerly Afterlife)  
**Authority:** Obsidian vault (knowledge and canonical code) · GitHub vault repository (synchronization/version control)

## 1. Portfolio hierarchy

- [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]] — portfolio purpose, scope, governance and multi-game operating model.
- [[Games/README - Game Portfolio]] — registered games and project IDs.
- [[Shared Systems/README - Shared Systems Registry]] — reusable systems, maturity and adoption.
- [[Development Intelligence/Portfolio Dashboard]] — current portfolio and Ruined Season status.
- [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] — canonical naming, provenance and cross-project reuse rules.
- [[00 - Vault Home]] — ordered navigation.

## 2. Authority rules

Use the following precedence:
1. Explicit owner instruction/approved decision.
2. Portfolio charter for portfolio-wide matters.
3. Current approved game/system specification.
4. Canonical system contract and architecture.
5. Canonical source code in the Obsidian vault for implementation presence.
6. Static audits for source/contract reconciliation.
7. Research, proposals and historical documents as supporting evidence.

### Truth labels

| Label | Meaning |
|---|---|
| Owner-approved | Explicitly approved by the owner. |
| Documented decision | Recorded decision; approval must be explicit. |
| Proposed | Recommendation awaiting approval. |
| Committed | Present in the named repository/ref. Not runtime proof. |
| Statically reviewed | Source inspected; not runtime proof. |
| Runtime-verified | Executed in the intended environment with recorded evidence. |
| Unknown/unresolved | Missing, conflicting or awaiting decision. |

Never infer owner approval, implementation, runtime success, monetization or production readiness from document volume or specificity.

## 3. Cross-game shared systems

Canonical registry: [[Shared Systems/README - Shared Systems Registry]].

A shared system must have a stable ID, versioned contract, ownership, authority/security boundaries, dependencies, failure behavior, compatibility and adoption records. Every game explicitly adopts, configures, extends or declines each relevant system. A system's presence in the portfolio does not imply that every game uses it.

Current shared-system registry entries SH-001–SH-007 are governance foundations or candidates. Candidate systems are not yet globally promoted implementations.

## 4. Game portfolio

### Project 001 — Ruined Season (formerly Afterlife)
- Project home: [[Games/Project 001 - Ruined Season/README - Project 001]].
- Specification index: [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]].
- Shared-system adoption: [[Games/Project 001 - Ruined Season/Adopted Shared Systems]].
- Decisions and risks: [[Games/Project 001 - Ruined Season/Decisions and Risks]].
- Game design: [[02 - Game Design/README - Game Design]].
- Technical architecture: [[Architecture/README - Architecture]].
- API contracts: [[API Contracts/README - API Contracts]].
- Owner decisions: [[Architecture/Design Reconciliation and Owner Decisions]].
- Source: [[Games/Project 001 - Ruined Season/Source Code/README]] (canonical vault source).
- Status: V1 incomplete; consult dashboard and latest source reconciliation.

Future projects are registered under [[Games/README - Game Portfolio]].

## 5. Project 001 system map

| Domain | Canonical vault home | Source boundary |
|---|---|---|
| Lobby, matchmaking, match lifecycle, transfer | [[Architecture/README - Architecture]], [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] and [[API Contracts/README - API Contracts]] | [[Games/Project 001 - Ruined Season/Source Code/src/README - Runtime Source Index]] |
| Persistence, profile leases, records, rewards | Architecture and API contract indexes | [[Games/Project 001 - Ruined Season/Source Code/src/README - Runtime Source Index]] |
| Inventory, resources, crafting, shelter | API Contracts and current gameplay architecture | Implementation gaps remain |
| Combat, survivor state, threat, objectives, escape | API Contracts and game design | Implementation gaps remain |
| Results, reward delivery, return | API Contracts and lifecycle architecture | Implementation gaps remain |
| Client, HUD, input, accessibility | [[Design/Client/README - Client Experience]] and [[Design/Client/Ruined Season Client Experience Authority and Screen-State Map]] | Prototype/design only unless integrated |
| Maps, manifests, hazards and objective graphs | Architecture and asset catalogs | Authored runtime map assets incomplete |
| Art and models | [[Art/README - Art and Models]] | Written specifications are not generated meshes |
| Audio | [[Audio/README - Audio Design]] and [[Code/Audio/README - Audio Code]] | Prototype code remains distinct from runtime |
| Products and monetization | [[Products/README - Products]], [[Products/Ruined Season Product Authority and Asset Lifecycle Map]] and economy contracts | Empty catalogs/IDs in reviewed baseline |
| Research and analytics | [[Research/00 - Deep Research Navigation]] and [[Research/00 - Research Authority and Evidence Map]] | Hypotheses are not measured private outcomes |

## 6. Production and code

- [[Development Intelligence/Creative Production and Code Index]] — legacy-named production taxonomy; current game references use Ruined Season.
- [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] — reusable code, systems, design patterns, research, pipelines and lessons from Ruined Season and future projects.
- [[Art/README - Art and Models]] — models and visual assets.
- [[Audio/README - Audio Design]] — sound design.
- [[Design/Client/README - Client Experience]] — UI/HUD and accessibility.
- [[Products/README - Products]] — candidate products and asset briefs.
- [[Code/README - Code Vault]] — vault-authoritative project code and reusable-code boundary.
- [[Games/Project 001 - Ruined Season/Source Code/README]] — canonical implementation and prototype source.

## 7. Research and evidence

- [[Research/00 - Deep Research Navigation]] — research navigation.
- [[Research/00 - Research Library Index]] — topic-level research index.
- [[Research/README - Trend Intelligence Vault]] — market/platform/creator intelligence.
- [[Research/Sources and Research Method]] — evidence provenance and interpretation.

Research may inform proposals; it does not automatically change approved game design or shared-system contracts. Public activity proxies are not private retention cohorts.

## 8. Historical and dated records

Dated audits, checkpoints, reconciliations and research snapshots are preserved as evidence of what was known at that time. The latest relevant reconciliation should be used for current-state claims; older records remain useful for history but must not be presented as current truth when superseded.

## 9. Vault-wide review and completion

- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] is the canonical workstream and completion-gate register for full-vault semantic, metadata, evidence, structural and live-Obsidian review.
- A Git-tracked inventory is not proof that local Obsidian settings, attachments, canvases or synchronization are represented. Report repository and live-vault state separately.

## 10. Conflict resolution

When two documents disagree:
1. Identify the exact disputed statement and scope (portfolio, shared system or game).
2. Check owner approval and document date/status.
3. Compare the canonical specification and current source.
4. Record the conflict in [[Architecture/Design Reconciliation and Owner Decisions]] or the relevant game decision register.
5. Update only the canonical document and navigation links that depend on it.
6. Preserve historical records with a superseded/historical note where needed.


## Vault canonicalization
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]] governs lifecycle labels, filing, duplication and historical preservation.
- [[Games/Project 001 - Ruined Season/Legacy/README - Legacy Source Documents]] identifies preserved initial documents and unresolved conflicts.
- The canonical Lua/Luau source has been restored inside the vault at [[Games/Project 001 - Ruined Season/Source Code/README]]. The former game repository is retained as import provenance/derived export target.


## ObsidianMultiSync snapshot and vault-root authority

[[Architecture/Pure Obsidian Vault Intelligence Memory ObsidianMultiSync Snapshot Reconciliation]] records the merge snapshot, nested repository mirror, root-level underscore aliases, recovered master-rule lines and the owner decision required before any deletion or sync exclusion.

## New intelligence authorities — 27 December 2026

- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Operating System and Research Standards]] — portfolio memory architecture and evidence discipline.
- [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]] — current cross-domain research synthesis and project readiness analysis.
- [[Development Intelligence/Future Game Opportunity Bank - Curated Concept Seeds 2026-12-27]] — six future-game concept seeds; none selected or assigned a project ID.

## Memory quality control

- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Triage and Purposeful Legacy Disposition Register 2026-12-27]] — purposeful retention and staged consolidation/retirement work.
