# Pure Obsidian Vault Intelligence Memory — Canonicalization and Document Lifecycle Register

**Purpose:** maintain one navigable source of truth across the portfolio while preserving provenance, avoiding duplicate authorities and preventing proposals from masquerading as approved requirements.

**Inventory history:** the initial 26 December 2026 canonicalization pass verified 363 tracked files, including 299 Markdown documents. A later pre-normalization snapshot recorded 344 tracked files and 306 Markdown documents. These are historical snapshots, not the current inventory. The pre-semantic-audit inventory snapshot at `2f01c02f6d59c452d2858ce6d9ce13ee38796a13` records **352 tracked files, 314 Markdown documents, 38 SVG files, 0 Lua/Luau files, 14 top-level folders and 10 root-level Markdown documents**. The semantic-audit register adds one Markdown file; the post-merge corpus baseline is therefore **353 tracked files / 315 Markdown documents**, with the same 38 SVG files, zero Lua/Luau files, 14 top-level folders and 10 root-level Markdown documents. See [[Development Intelligence/2026-12-26 Pure Obsidian Vault Intelligence Memory Vault Index Coverage and Integrity Audit]] for the chronological inventory and validation scope. Treat counts as dated snapshots, not permanent totals.

## Vault-first execution and repository boundary

The complete Obsidian vault is the deliverable. A Git repository may back up or synchronize vault content, but a repository commit/branch/PR is not proof that the live Obsidian vault changed. Before substantial work, identify the actual live vault, reconcile its complete file/asset/configuration inventory with any repository mirror, preserve Obsidian-native structures, and verify synchronization after changes. If direct live-vault access or sync evidence is unavailable, record the work as repository-only and leave live-vault completion unverified. Use [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] for the review gates and per-workstream status.

## Authority layers

1. Portfolio charter, governance and explicit owner-approved decisions.
2. Current game-specific or promoted shared-system specifications.
3. Versioned API/system contracts within their declared scope.
4. Canonical executable source stored in the relevant game's Source Code folder inside the Obsidian vault; external repositories are provenance references or derived exports only.
5. Static source audits and runtime/test evidence, each labelled for what it actually proves.
6. Research, proposals, historical notes and generated concept packs.

Authority is scoped: a Project 001 contract is not a portfolio-wide standard. A source implementation does not silently approve a design change. A static audit does not prove runtime behavior.

## Scope and lifecycle labels

- **Portfolio-wide:** applies to all registered games unless an explicit exception is recorded.
- **Shared-system candidate:** reusable idea, not a shared contract until promoted and versioned.
- **Project 001:** specific to the first game, Ruined Season (formerly Afterlife).
- **Historical:** retained for provenance; not current authority.
- **Research/proposal:** evidence or ideas, not approval.
- **Prototype:** experimental source or asset brief, not production implementation.
- **Implemented:** present in the game's canonical Source Code folder inside the Obsidian vault; runtime verification is a separate status.
- **Runtime-verified:** backed by dated execution/test evidence with environment and result.

Every new substantive document should declare scope, status, canonical subject, authority/owner, date or version, dependencies, evidence and next action.

## Canonical filing model

- Portfolio charter, vault home, dashboard, knowledge map, decision governance and canonicalization register stay at the vault root.
- [[Games/README - Game Portfolio]] is the registry of games and project IDs.
- Each game owns a home, specification index, decisions/risks register and shared-system adoption register under `Games/`.
- Project 001 architecture and contracts remain in their established subject folders to preserve path-qualified Obsidian links.
- Art, audio, client experience, products and generated asset briefs retain domain indexes; these are Project 001-scoped unless explicitly promoted.
- [[Shared Systems/README - Shared Systems Registry]] is the only registry for promoted cross-game systems.
- [[Research/00 - Deep Research Navigation]] is the short research entry point; [[Research/00 - Research Library Index]] is the full topical inventory.
- [[Templates/README - Templates]] is the entry point for general knowledge and production-record templates.
- [[Always follow this rule no matter what]] is a preserved owner-authored operating instruction. Do not delete or rewrite it; clarify conflicts through human review.

## Project 001 and source boundary

Official naming, reusable-knowledge promotion, provenance and migration rules: [[Development Intelligence/Official Project Rename and Development Intelligence Policy]].

Project 001 is the first registered game, named **Ruined Season** (formerly Afterlife). Its canonical executable source is stored inside the vault at [[Games/Project 001 - Ruined Season/Source Code/README]]. Pure Obsidian Vault Intelligence Memory is the portfolio-wide knowledge domain; Ruined Season owns its game-specific source, requirements, assets and decisions.

- [[Games/Project 001 - Ruined Season/Source Code/src/README - Runtime Source Index]] — canonical runtime source index.
- [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]] — imported file list, source blob hashes and historical provenance.
- [[Games/Project 001 - Ruined Season/Source Code/prototypes/catalog.json]] — canonical prototype catalog.
- Historical import source: [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife), commit c3ead1ce57277879550c4d96e1f05c16aef8cee3. This repository is not authoritative over vault content and may only be used as provenance or a derived export target.

The 61 duplicate Lua/Luau copies were removed from their former locations. The 36 prototype modules are preserved under the vault's canonical Source Code/prototypes folder; prototype presence is not runtime integration.

## Legacy and unresolved decisions

Five early Project 001 source documents were moved intact into [[Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents]]. Old paths remain as compatibility stubs. The early player-count proposals conflict (5–9 versus 8–12); neither is approved by virtue of being older or more detailed. Resolve via the owner decision register.

## Redundancy and consolidation policy

- Maintain one current canonical specification per subject and scope.
- Use indexes for navigation, not duplicated specification text.
- Keep dated audits/checkpoints as immutable evidence snapshots; link them from current indexes instead of copying their conclusions into many documents.
- Preserve distinct idea banks and generated concept libraries when their scope or content differs. Similar titles are not proof of duplication.
- Keep ranking audits explicitly heuristic; never present them as player preference, causal retention lift or validated market ranking.
- Keep product proposals, written asset briefs, binary assets, imported assets and live catalog entries as separate lifecycle states.
- Keep research separate from requirements and approval.
- Remove only verified duplicates, dead stubs or superseded navigation after checking backlinks and provenance. Do not delete unique ideas or historical evidence merely to reduce file count.
- Prefer domain-by-domain consolidation and link repair over blind folder-wide moves.

## Shared-system promotion gate

A topic is shared only when it has a stable reusable responsibility, versioned contract, configuration points, ownership/security boundaries, failure behavior, compatibility policy, verification evidence and at least one recorded adopter or explicit portfolio rationale. Record per-game Adopt, Configure, Extend, Decline or Candidate status in each game's adoption register. New games do not inherit Project 001 assumptions by default.

## Latest structural audit

See [[Development Intelligence/2026-12-26 Pure Obsidian Vault Intelligence Memory Vault Index Coverage and Integrity Audit]] for the dated repository inventory, complete index-coverage results for Research/Architecture/API Contracts/Generated Asset Packs, selected navigation checks, corrections and remaining whole-vault validation work.

## Latest structural and link-integrity status

The latest recursive wiki-link and ordinary Markdown destination scans covered the 306-document baseline with zero unresolved targets. Every document added or modified since then was individually revalidated; together, the baseline and delta checks cover all 314 current Markdown documents with zero unresolved or ambiguous wiki links and zero unresolved local Markdown destinations. The pre-audit inventory snapshot was 352 tracked files / 314 Markdown documents; after adding the semantic-audit register, the post-merge baseline is 353 tracked files / 315 Markdown documents / 38 SVG files / 0 Lua or Luau files. All five legacy `Untitled` paths are referenced compatibility stubs, not empty notes; preserve them unless a backlink-aware migration is approved. Four API contract filenames have been normalized; their former double-period paths remain compatibility stubs so historical backlinks continue to resolve. The three numbered top-level folders remain legacy navigation entry points. See [[Development Intelligence/2026-12-26 Pure Obsidian Vault Intelligence Memory Vault Index Coverage and Integrity Audit]] for exact refs, index coverage and limitations.

## Domain entry-point review — 26 December 2026

All 14 top-level domain entry points were reviewed for scope, canonical routing and lifecycle boundaries:

- **Legacy navigation:** [[01 - Project Overview/README - Project Overview]], [[02 - Game Design/README - Game Design]] and [[03 - Architecture/README - Architecture]] route readers to current portfolio, game-design and architecture homes. They remain compatibility/navigation layers, not parallel authorities.
- **Architecture and contracts:** [[Architecture/README - Architecture]] and [[API Contracts/README - API Contracts]] have distinct responsibilities and remain explicitly Project 001-scoped.
- **Game portfolio:** [[Games/README - Game Portfolio]], [[Games/Project 001 - AFTERLIFE/Project 001 - Current Specification Index]], [[Games/Project 001 - AFTERLIFE/Decisions and Risks]] and [[Games/Project 001 - AFTERLIFE/Adopted Shared Systems]] provide separate project registry, specification, decision/risk and adoption routes.
- **Shared systems:** [[Shared Systems/README - Shared Systems Registry]] remains conservative: SH-001–SH-003 are portfolio governance foundations; SH-004–SH-007 remain technical candidates, not promoted cross-game systems.
- **Production domains:** [[Art/README - Art and Models]], [[Audio/README - Audio Design]], [[Design/Client/README - Client Experience]], [[Products/README - Products]] and [[Code/README - Code Vault]] distinguish written specifications/prototypes from actual created, licensed, imported, integrated or runtime assets and code.
- **Research:** [[Research/00 - Research Authority and Evidence Map]], [[Research/00 - Deep Research Navigation]] and [[Research/00 - Research Library Index]] distinguish source evidence, public proxies, inference, hypotheses and navigation; they do not present private retention results or approved requirements.
- **Reusable records:** [[Templates/README - Templates]] provides document/adoption/governance structures without granting authority or approval.

**Disposition:** no folder moves, broad renames or deletions are justified by this entry-point review. Preserve legacy paths and provenance. The current inventory and validation-status corrections are recorded in the dashboard and this register.

**Still open:** full semantic authority and contradiction review across the 315-document corpus (Wave 1 findings are recorded in [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]]); completeness/consistency of document metadata; external URL and asset provenance/reachability; research freshness; and all owner-only decisions. This entry-point review is not a claim that every statement in all 315 Markdown documents has been fact-checked.

## Maintenance checklist

1. Confirm scope and authority before editing.
2. Find the canonical document and its dependents before creating another.
3. Preserve original evidence and decision provenance.
4. Update the relevant domain index and affected cross-links in the same change.
5. Distinguish proposal, approval, implementation and runtime verification.
6. Record discoveries and owner decisions; never fabricate missing approvals or evidence.
7. Run a path/link integrity audit after structural changes.


## ObsidianMultiSync snapshot reconciliation — 2026-12-26

The ObsidianMultiSync merge introduced a nested `obsidian-afterlife/` folder containing 357 files with the same relative path set as the canonical repository root, plus nine root-level underscore-named Markdown documents. Do not treat these as 366 independent new project documents.

- The nested copy's 357 paths match the canonical-root 357 paths. Five representative files normalized from CRLF to LF compare exactly with their canonical-root counterparts. Raw blob-hash differences are consistent with line-ending conversion, but a complete 357-file normalized comparison has not been certified.
- Seven of the nine root-level underscore documents have exact blob matches to their canonical-root counterparts.
- `AFTERLIFE_-_Project_Dashboard.md` is an older status snapshot; the canonical dashboard has later Wave 7–10 state.
- `Always_follow_this_rule_no_matter_what.md` contains two additional truncated rule lines. They have been restored verbatim to the canonical master rules with provenance; no completion was inferred.

Preserve all nine root-level files and the nested mirror. Do not delete, rename, move or merge them until the owner confirms the actual Obsidian vault root and whether the nested repository directory should be excluded from synchronization. See [[Architecture/Pure Obsidian Vault Intelligence Memory ObsidianMultiSync Snapshot Reconciliation]].


## Owner clarification: vault is the single source of truth

**Owner direction, 2026-12-26:** the Obsidian vault is the single source of truth for portfolio knowledge, project requirements, decisions, canonical source code, research, assets and history. GitHub is the synchronization/version-control channel for the vault and may host derived exports. A successful update to the designated vault GitHub repository/branch is delivery proof for that sync path; GitHub is not an independent authority.

### Canonical project source
- Project 001 — Ruined Season canonical source code: [[Games/Project 001 - Ruined Season/Source Code/README]].
- Runtime source and prototypes are stored in the vault under the project-specific Source Code folder.
- The former enginejank-arch/Afterlife repository is the provenance source for the initial imported code snapshot and may be used as a derived export target. It must not override vault content.
- Imported code snapshot provenance: source main commit c3ead1ce57277879550c4d96e1f05c16aef8cee3; 57 Lua/Luau files plus four supporting files.

This owner clarification supersedes earlier sections of this register that identify an external project repository as canonical executable source. Historical records remain intact as evidence of the prior arrangement.


## Historical root snapshot navigation

See [[Architecture/Root-Level Historical Snapshot Index]] for the nine underscore-era root snapshots, their current authorities/successors, and the exact duplicate repository-review pair. Historical files remain preserved and are not current authorities.


## Mirror snapshot drift — 27 December 2026

The 357-file nested mirror remains unchanged and every nested path still has a root counterpart. The original 26 December pair dispositions are snapshot-level evidence. Current main has 123 changed root-side blobs and 234 unchanged root-side blobs; the changed rows are listed in [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]] for refreshed semantic-delta review. The root remains the current authority; the nested mirror remains preserved and non-authoritative. This does not authorize bulk sync, overwrite or deletion.


## Master organization map integration — 27 December 2026

The current retrieval and organization map is [[Architecture/Pure Obsidian Vault Intelligence Memory and Ruined Season Master Organization Map]]. Use it together with this register: the master map explains how to navigate and apply the rules; this register remains the lifecycle authority. The master map's proposed frontmatter schema is not a mandate for mass metadata rewrites. First measure current metadata by document class, then migrate in validated batches.


## Current tree reconciliation update — 27 December 2026

Latest verified complete tree before the Wave 117 governance commits: 1,136 entries / 1,061 blobs; canonical root 704 files / 598 Markdown; nested historical mirror 357 files / 319 Markdown. All 357 mirror paths have same-relative-path root counterparts. Only 3 pairs are byte-identical; 354 have different raw blob hashes.

**Interpretation boundary:** this is a raw-byte comparison, not a semantic divergence finding. Differences may include line endings, BOM, whitespace, metadata or substantive edits. The earlier pair inventory's 123 root-side pairs changed since the 26 December snapshot and 234 unchanged since that snapshot is a different comparison axis from the 354 current raw-different pairs. Keep both measures distinct. The 354 pairs remain pending normalized content comparison and dependency review; preserve the mirror.

Current corpus tracking: [[Architecture/2026-12-27 Markdown Disposition Ledger]], [[Architecture/2026-12-27 Non-Markdown Disposition Ledger]], [[Architecture/2026-12-27 Vault Tracked File Inventory]]. The 917 Markdown ledger currently has 59 bounded reviews; it is not full semantic closure.
