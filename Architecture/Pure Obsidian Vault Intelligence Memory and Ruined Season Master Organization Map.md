# Vault Intelligence and Ruined Season — Master Organization Map

**Status:** Active operating map; organization and semantic certification remain in progress.  
**Authority:** Obsidian vault. The GitHub `main` branch is the owner-designated synchronization/version-control representation.  
**Current verified repository snapshot:** `61a4ea9eeb18d642455293f1cba4d2fba10f0111` (27 December 2026).  
**Scope:** the complete portfolio knowledge system, Development Intelligence memory, and Project 001 — Ruined Season.

> This page is the primary retrieval and organization map. It does not replace subject specifications, owner decisions, API contracts, source code, research records or the existing lifecycle registers.

## 1. Three-layer knowledge architecture

### A. Portfolio intelligence memory
Owns knowledge that can legitimately inform more than one game:
- portfolio charter, governance, operating model and project registry;
- reusable engineering, design, production and research methods;
- shared-system candidates and promoted shared-system contracts;
- evidence standards, cross-project research and lessons;
- future-game opportunities and reusable production templates.

**Canonical entry:** [[Development Intelligence/README - Development Intelligence]]  
**Supporting navigation:** [[Development Intelligence/Portfolio Knowledge Map]] · [[Development Intelligence/Portfolio Dashboard]] · [[Development Intelligence/Portfolio Decision Ledger]]  
**Shared capabilities:** [[Shared Systems/README - Shared Systems Registry]]

A Ruined Season mechanic, balance value, platform assumption or architecture choice is not a portfolio rule merely because it is useful. Every extracted lesson requires provenance and a transferability label: directly reusable, adaptable pattern, project case study, or not transferable.

### B. Project 001 — Ruined Season
Owns all game-specific product truth:
- identity, player promise, pillars, modes and player experience;
- requirements, systems, mechanics, maps, threats, objectives and outcomes;
- game architecture, API contracts, canonical source, tests and runtime evidence;
- research translation, art/audio/UI/animation, products and production;
- project decisions, risks, milestones and release readiness.

**Canonical entry:** [[Games/Project 001 - Ruined Season/README - Project 001]]  
**Navigation:** [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]  
**Subject ownership:** [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]]  
**Decisions:** [[Games/Project 001 - Ruined Season/Decisions and Risks]]  
**Implementation status:** [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]

### C. Evidence and history
Research, source snapshots, generated briefs, rejected options, superseded specifications and legacy naming are preserved as evidence. They are not current authority unless the relevant authority register explicitly says so.

**Research navigation:** [[Research/00 - Deep Research Navigation]]  
**Research authority/evidence:** [[Research/00 - Research Authority and Evidence Map]]  
**Research library:** [[Research/00 - Research Library Index]]  
**Legacy compatibility:** use the domain-specific Legacy/Compatibility indexes; do not reactivate old names or requirements by copying historical text.

## 2. Canonical folder map

| Domain | Owns | Entry point / rule |
|---|---|---|
| Vault root | Home, portfolio-wide governance, master navigation and current work orders | [[00 - Vault Home]] |
| Development Intelligence | Cross-project memory, methods, transferable lessons, future opportunities | [[Development Intelligence/README - Development Intelligence]] |
| Games | Project registry and isolated game folders | [[Games/README - Game Portfolio]] |
| Games/Project 001 - Ruined Season | Current game-specific requirements, decisions, source and project navigation | Project home above |
| Shared Systems | Explicitly versioned, cross-project capabilities and adoption records | Shared Systems registry |
| Architecture | Portfolio/vault governance and cross-domain reconciliations; project-specific architecture remains clearly scoped | [[Architecture/README - Architecture]] |
| API Contracts | Contract definitions, tuples, invariants, dependencies and compatibility | [[API Contracts/README - API Contracts]] |
| Design | Cross-domain design indexes and client experience systems; project-specific scope must be stated | [[Design/README - Design Index]] |
| Art / Audio / Products | Asset briefs, catalogs, product lifecycle and production evidence | Their direct README indexes |
| Code | Shared or cross-project code knowledge only; canonical game source remains in that game's Source Code folder | [[Code/README - Code Vault]] |
| Research | Source evidence and research synthesis; project translations link back to source records | Research authority map |
| Templates | Reusable templates, not project requirements | [[Templates/README - Templates]] |
| `obsidian-afterlife/` | Preserved nested historical mirror; non-authoritative | Do not edit, merge or delete during ordinary organization |

### Project 001 subject placement — current staged boundary

Project 001's canonical project home, design/map portfolio, architecture index, API index, research index, production index and source-code folder are under `Games/Project 001 - Ruined Season/`.

Several older root-level subject domains (`01 - Project Overview`, `02 - Game Design`, `Architecture`, `API Contracts`, `Research`, `Art`, `Audio`, `Design`, `Products`) still contain canonical working authorities or supporting records. Their controlled migration is staged. The subject crosswalk identifies the current authority and migration state. Do not mass-move these records or create duplicate copies.

## 3. Authority and truth model

Apply this precedence within the relevant scope:
1. Explicit owner instruction and owner-approved decision.
2. Portfolio charter for portfolio-wide policy; project decision register for game-specific policy.
3. Current approved game or promoted shared-system specification.
4. Versioned API/system contract and canonical architecture.
5. Canonical source in the vault, for committed implementation presence only.
6. Static audits, tests and runtime evidence, each limited to what was actually observed.
7. Research, proposals, generated concepts and historical documents.

Use precise status labels:
- **Owner-approved:** explicit owner decision with ID and recorded rationale.
- **Accepted / Denied / Deferred / Proposed / Superseded / Withdrawn / Observed:** decision lifecycle.
- **Canonical:** current subject authority, not necessarily approved or implemented.
- **Proposed:** recommendation awaiting decision.
- **Committed:** present at the named vault ref/commit.
- **Statically reviewed:** source/document inspected; not runtime proof.
- **Runtime-verified:** dated execution evidence with environment, build/ref, steps and result.
- **Historical / Compatibility:** retained for provenance or old-link support.
- **Unknown / Unresolved:** not yet established.

Never infer approval from specificity, repetition, document volume, research consensus, code presence or assistant-generated recommendations.

## 4. Document lifecycle and metadata

Every substantive new or materially revised note should make these fields explicit, preferably in YAML frontmatter when compatible with the vault's existing conventions:

```yaml
---
type: design | architecture | contract | research | decision | production | asset | index | audit
scope: portfolio | shared-system | project-001 | cross-project
project: Project 001 - Ruined Season
status: canonical | proposed | owner-approved | committed | statically-reviewed | runtime-verified | historical | superseded
authority: <canonical subject or decision register>
created: YYYY-MM-DD
updated: YYYY-MM-DD
source: <source URLs, repository/ref, or originating vault note>
related:
  - "<related-note-path>"
---
```

The example is a schema proposal, not a command to bulk-rewrite existing frontmatter. First inventory document classes and validate YAML, then migrate bounded batches.

Lifecycle:
1. **Capture:** preserve original source, author, date and provenance.
2. **Classify:** assign scope, type, authority and lifecycle.
3. **Reconcile:** compare with the current subject authority and existing decisions.
4. **Integrate:** update the canonical authority or link the supporting note; avoid duplicate specifications.
5. **Validate:** resolve links, embeds, metadata, local assets and index coverage.
6. **Maintain:** record supersession, correction or retirement as an append-only disposition.
7. **Archive:** move only after backlinks, embeds, attachments, external references and sync behavior are checked. Prefer compatibility stubs where needed.

## 5. Intelligence memory capture and retrieval

A durable memory item should answer:
- What was observed, decided, tested or learned?
- Which project/system and version does it concern?
- Who or what is the authority?
- What is the evidence and its date?
- What is known versus inferred?
- What failed, what succeeded, and under what conditions?
- What can transfer to another project, and what cannot?
- What would invalidate or refresh the lesson?
- Where is the canonical implementation/specification?

Do not store transient tool chatter, generic coding-error narratives, duplicate progress logs or implementation debugging details unless they reveal a reusable failure mode, safety invariant, operational hazard or durable decision. Keep concise summaries in the index and detailed evidence in the owning record.

## 6. Ruined Season project organization

| Project area | Required contents |
|---|---|
| Project home | Identity, scope, reading order, status and authority boundary |
| Design | Player promise, pillars, core loops, modes, systems, maps, threats, objectives, progression, UX and accessibility |
| Decisions and risks | Owner decisions, pending questions, rejected options, risk owners and revisit triggers |
| Architecture | Domain ownership, lifecycle, state machines, persistence, trust boundaries, failure and recovery |
| API Contracts | Exact signatures, request/response tuples, invariants, errors, idempotency and dependencies |
| Source Code | Canonical runtime source, prototypes separated, manifests, import provenance and code indexes |
| Research | Evidence, competitors, platform constraints, player behavior, design translation and uncertainty |
| Production | Milestones, work packages, acceptance criteria, dependencies, owners and gates |
| Art / Audio / UI / Animation | Asset briefs, registries, source, rights, approval, import and runtime status |
| Products / Economy | Catalogs, purchase/receipt flows, prices, fairness, privacy and owner approval |
| QA / Release | Automated tests, Studio/runtime checks, playtests, defects, rollout and rollback evidence |

### Current approved V1 boundaries
- OD-063 approves five map/threat combinations across two mechanically distinct survival pillars.
- OD-064 requires every map to support a match beginning with one Survivor and one human-controlled controller.
- Larger match populations, role ratios beyond the minimum, exact durations, numeric balance, win conditions and economy values remain governed by their owner decision records.
- The five map specifications and design-only manifests do not prove that the runtime supports all five maps.
- Ruined Season remains unverified as a functional, operational or monetized V1.

## 7. Preservation and cleanup policy

Safe cleanup means removing ambiguity from navigation and status, not destroying evidence.

- Preserve the 357-file nested mirror until a separate archive/deletion decision is approved.
- Preserve former Afterlife paths, compatibility stubs, persistent data identifiers and historical repository provenance.
- Do not globally replace `Afterlife` in code, DataStore keys, fallback asset names, imports or external URLs.
- Do not delete files solely because they are named `Untitled`, appear duplicated, have old branding or are absent from a current index.
- Compare content hashes, backlinks, embeds, frontmatter, timestamps and source provenance before assigning duplicate dispositions.
- Keep one canonical content authority per subject; use short redirects/compatibility notes for alternate paths.
- Do not overwrite an authoritative note with a synthesis. Link the synthesis and promote only after explicit reconciliation.
- Preserve rejected and superseded decisions with their rationale.

## 8. Current structural snapshot

At commit `61a4ea9eeb18d642455293f1cba4d2fba10f0111`:
- Recursive Git tree: 1,126 entries / 1,051 blobs; complete tree response.
- Canonical root: 694 files, including 590 Markdown documents.
- Nested historical mirror: 357 files, preserved and non-authoritative.
- 42/42 directories containing direct Markdown have a direct README/index.
- These are repository-tracked counts, not a live Obsidian inventory or proof of local plugin, canvas, attachment, ignored-file or sync state.

The directory-index count proves an index exists in each relevant directory; it does not prove every child is listed. Full path-level index coverage, current-main link/anchor/embed validation, metadata conformance, semantic authority review, asset rights/provenance and live-vault reconciliation remain open.

## 9. Ordered organization work

1. Reconcile current root and nested mirror path/hash dispositions; preserve both sides.
2. Assign a disposition to every canonical-root document: current authority, supporting evidence, proposal, compatibility, historical, duplicate candidate, or unresolved.
3. Complete path-level index coverage and wiki-link, alias, heading, block-reference, Markdown link, embed and attachment validation.
4. Validate YAML/frontmatter by document class; identify duplicate IDs, missing authority, stale dates and inconsistent lifecycle labels.
5. Review semantic duplicates and contradictions by subject; update canonical authority registers rather than cloning content.
6. Complete Ruined Season subject-by-subject migration only when the target authority, backlinks and validation are ready.
7. Reconcile source/API/caller contracts and record runtime/Studio/test gates separately.
8. Audit asset provenance, rights, approvals, import state and runtime usage.
9. Obtain a complete live Obsidian inventory and sync receipt; compare local-only state to the tracked GitHub representation.
10. Publish a dated closure report with denominators, commit SHA, method, exceptions, blockers and owner sign-off.

## 10. Primary work queues

- [[Architecture/2026-12-27 Vault Organization Closure Audit]]
- [[Architecture/Portfolio Organization and Migration Workboard]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]]
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]]
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Naming and Terminology Migration Register]]
- [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]]
- [[Development Intelligence/Deep Research - Ruined Season Project Audit Continuation 2026-12-27]]

## 11. Completion definition

The vault is organized only when every tracked canonical document and asset has a recorded disposition; each subject has one clear authority; indexes and links are validated; metadata and provenance are classified; historical material is safely preserved; Ruined Season's design/architecture/source/production status is accurately represented; and the live Obsidian state is reconciled with the repository sync target.

Until those gates are evidenced, the correct status is **organized in progress**, not complete.


## Post-organization navigation snapshot

After the master map and navigation updates, the verified `main` head is `f9c96ca189a2c58e6382da648a0f68c140db54f2`. Its complete recursive tree contains 1,127 entries / 1,052 blobs: 695 canonical-root files (591 Markdown) and 357 preserved nested historical-mirror files. There are 42 non-root directories containing direct Markdown, and all 42 have a direct README/index. The root itself contains Markdown but is governed by [[00 - Vault Home]] rather than a nested README. This is structural presence evidence only; path-level child enumeration and semantic validation remain open.
