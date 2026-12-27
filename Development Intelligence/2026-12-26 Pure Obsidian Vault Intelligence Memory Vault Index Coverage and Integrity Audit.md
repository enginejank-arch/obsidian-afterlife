# Pure Obsidian Vault Intelligence Memory — Vault Index Coverage and Integrity Audit

**Audit date:** 26 December 2026  
**Scope:** repository tree inventory, canonical index coverage and selected navigation integrity.  
**Status:** Historical validation snapshot; its 314-document baseline is superseded by the 27 December 2026 tree. Do not cite its old zero-unresolved result as validation of the current corpus. See the dated Wave 117 update at the end. Full current-corpus link, metadata, embed and semantic review remains open.  
**Authority:** factual snapshot of the vault repository at the commit recorded below.

## 1. Snapshot

- Repository: [enginejank-arch/obsidian-afterlife](https://github.com/enginejank-arch/obsidian-afterlife)
- Audited main commit: `b7ee6e2b34b72036c5da45374698e484823a49e4`
- Tracked files: 363
- Markdown documents: 299
- Lua/Luau files in the vault: 0
- Project 001 source repository still owns the 36 prototype modules and all executable source.

These counts describe this commit only.

## 2. Canonical index coverage

A recursive Git tree inventory was compared against the Obsidian targets in each domain index.

| Collection | Substantive documents | Indexed | Unindexed |
|---|---:|---:|---:|
| Research | 91 | 91 | 0 |
| Architecture | 51 | 51 | 0 |
| API Contracts | 41 | 41 | 0 |
| Generated Asset Packs | 54 | 54 | 0 |

Each collection's own README/index is excluded from its substantive document count.

## 3. Navigation integrity

- 19 primary navigation and governance documents were checked against the repository tree.
- One broken wiki target was found in the Products index and corrected in merged PR #10.
- The Research index had one incorrect path-qualified title target; corrected in merged PR #9.
- After correction, all four collection indexes reported zero unindexed documents and zero unresolved wiki targets.
- The Trend Intelligence README was shortened in PR #11 so it delegates full corpus discovery to the master index instead of duplicating it.

**Limitation:** this was not a full wiki-link scan of every link in all 299 Markdown documents. Links in the remaining content documents may still be stale or ambiguous. Do not claim a whole-vault link audit has passed.

## 4. Follow-up whole-vault wiki-link scan

**Verified main before this audit-note update:** `929b720d59628fe72ba5d5394919070057959375`

- Current inventory: 364 tracked files, including 300 Markdown documents.
- Recursive Obsidian wiki-link target scan covered all 300 Markdown documents in bounded batches.
- The scan found stale links to moved legacy documents, old contract filenames, missing research title prefixes, nonexistent planned folders and incorrectly resolved relative links in nested animation packs.
- The repairs were merged in PRs #13 and #14. The final two affected documents were rechecked after PR #14.
- **Final result:** zero unresolved wiki-link targets and zero ambiguous basename collisions in the 300-document scan.

**Scope limitation:** this validates Obsidian double-bracket wiki links against repository paths. It does not validate ordinary Markdown URLs, image embeds, attachments, PDF/file paths, remote URL reachability or semantic correctness of every linked statement.

## 5. Local Markdown path scan

**Verified main at scan:** `ed8d4b8cdc2e4d7aad53db3916416cb716fad872`

- Recursive local-destination scan covered all 300 Markdown documents.
- Ordinary relative Markdown links and image destinations were checked against tracked repository paths.
- **Result:** zero unresolved local relative destinations.
- External URL reachability, remote image availability, Roblox asset availability, and semantic correctness of destinations were not tested.

## 6. Post-audit template additions

After the 300-document integrity scans, PR #19 added two new Markdown templates and a Templates landing page, bringing the current inventory to 366 tracked files / 302 Markdown documents. The new template landing-page and canonicalization-register wiki links were checked against the repository tree. The original 300-document full scan remains tied to its recorded commit; the two new template documents have targeted link validation.

## 6. Idea-bank and exact-duplicate check

- Six separate visual/audio libraries were confirmed to contain 1,000 numbered entries each: Roblox-oriented prompt banks, Ruined Season-specific generated concepts and production-oriented distinct concept libraries.
- Exact normalized title comparison found zero exact title overlaps across the three visual-library pairings and zero across the three audio-library pairings.
- A current repository blob-SHA comparison at `443ae1bf32ae1f10fc1586f67a4a3f9b4036ae09` found zero exact duplicate Markdown-content groups across all 306 current Markdown documents.
- These checks establish no exact duplicates, not an absence of semantic similarity. The libraries remain separate; do not delete or merge ideas without item-level review and explicit preservation of unique treatments.

## 7. Canonicalization outcomes recorded in earlier passes

- PR #5 established the portfolio → shared systems → games → Project 001 hierarchy.
- PR #6 moved five early Project 001 documents into a named Legacy area, preserved their original content and compatibility stubs, and removed 61 duplicate Lua/Luau files from the vault.
- PR #7 rebuilt domain entry points, clarified authority/lifecycle boundaries and surfaced the owner-authored operating rules.
- PR #8 completed the four domain-index inventories and clarified product specification precedence.
- PR #9 and PR #10 repaired exact Obsidian link targets.
- PR #11 reduced duplicate research navigation.
- PRs #12–21 repaired links, recorded whole-vault integrity results, clarified source-repository code ownership, standardized templates and preserved the no-duplicate/semantic-similarity distinction.
- PRs #22–24 established the architecture authority/conflict map, marked superseded source snapshots and restored the reviewed map/contracts onto the current main tree.
- PR #25 aligned MatchPlace/bootstrap and result/reward/return ownership.
- PR #26 established the research evidence/lifecycle map and marked older trend/retention/experiment notes as historical or supporting.
- PR #27 separated feature packages, cosmetic proposals, Wave 2 briefs and written asset packs.
- PR #28 mapped client UI/HUD screen-state authority.
- PRs #29–31 aligned result/transfer/reward contracts and their authority links.
- PR #32 surfaced the domain maps in portfolio navigation; PR #33 corrected one map link.

All substantive historical research, idea-bank and generated-asset brief documents were retained.

## 8. Semantic authority pass and current inventory

**Current main:** `443ae1bf32ae1f10fc1586f67a4a3f9b4036ae09`

- Current inventory: **370 tracked files / 306 Markdown documents / 0 Lua or Luau files in the vault**.
- Exact Markdown blob-SHA scan: **zero duplicate-content groups across 306 Markdown documents**. This is exact-duplicate evidence only; semantic overlap is not ruled out.
- Four domain authority maps are now present: Architecture, Research, Products/Assets and Client Experience. They distinguish source facts, canonical proposals, supporting/historical notes, and owner-approval boundaries.
- Targeted Obsidian-link validation covered the four new maps, root/project navigation and the key transfer/results/reward contracts: zero unresolved links in the checked set.
- The full recursive wiki-link scan still applies to the earlier 300-document baseline. The two template additions and four authority maps were checked separately; a single full scan across all current 306 documents has **not** yet been run.
- The full local Markdown destination scan also applies to the 300-document baseline. A fresh full 306-document relative-path scan remains open.
- Architecture/contract reconciliation now proposes one public MatchBackend facade for MatchArrivalService; MatchRecordRepository owns only initial Lobby-to-Match transfer records; MatchResultsRepository owns the per-MatchId Result/RewardPlan/GrantDeliveryLedger/ReturnLedger aggregate. RewardOutboxRepository is a future subordinate materialization only. Owner approval and implementation remain pending.
- Research canonicalization now distinguishes evidence atlas, synthesis, dated deltas, retention definitions, data dictionary, creative inventories and historical snapshots. Ruined Season retention remains Not measured; no experiment was run.
- Product/asset canonicalization separates the 12 feature packages from optional cosmetic proposals and 11 Wave 2 briefs. The 54 asset-pack documents remain written briefs, not proof of generated/licensed/imported/runtime assets.
- Client experience canonicalization separates overall UI grammar, core HUD, expanded screen states, remote protocol and accessibility contracts. No production client/shared source tree was added.

## 9. Important truth boundaries

- The six 1,000-entry visual/audio idea and concept libraries remain separate collections; similar themes do not establish item-level duplication.
- Ranked audits are heuristic editorial triage, not measured preference, retention lift or revenue forecasts.
- Product specifications remain proposals pending owner approval; no live product catalog or monetization IDs are implied.
- Written asset and animation briefs do not prove that binary assets exist or are imported.
- Static source reconciliation does not prove Studio execution, playtesting, runtime behavior or release readiness.
- Project 001-specific contracts are not portfolio-wide shared systems.

## 10. Remaining work

1. Run a fresh recursive Obsidian wiki-link and local Markdown destination scan across all 306 current Markdown documents; the previous full scans cover the 300-document baseline only.
2. Validate external URL reachability, remote images and Roblox asset IDs where current production decisions depend on them.
3. Continue document-by-document semantic review across all 306 notes for scope, lifecycle status, canonical subject, authority, date/version and next action.
4. Continue domain-specific conflict review beyond the architecture, research, product and client areas already mapped; preserve source evidence while identifying the current controlling note for each topic.
5. Compare the six visual/audio libraries at item level only where a genuine deduplication decision would reduce maintenance without losing unique ideas.
6. Review research evidence freshness and label any stale or unverifiable market claims.
7. Reconcile remaining Project 001 proposals against owner decisions and current source without promoting proposals to approved scope.
8. Keep future game assumptions isolated and require explicit shared-system adoption records.

Related: [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]] · [[Development Intelligence/Portfolio Knowledge Map]] · [[Research/00 - Research Library Index]] · [[Architecture/README - Architecture]]

## 11. Post-reconciliation repository inventory refresh

**Refresh ref:** `main` at `7b9edff69da62c6ba1350cab1aa27486acd73784` (26 December 2026).

A fresh recursive Git tree inventory confirms:

- **344 tracked files**
- **306 Markdown documents**
- **14 top-level domain folders**
- **10 root-level Markdown documents**

The 14 top-level folders are `01 - Project Overview`, `02 - Game Design`, `03 - Architecture`, `API Contracts`, `Architecture`, `Art`, `Audio`, `Code`, `Design`, `Games`, `Products`, `Research`, `Shared Systems` and `Templates`.

The three numbered folders are intentionally retained as legacy/compatibility navigation entry points. Their current READMEs route users to the canonical portfolio, Project 001, and Architecture homes. They are not parallel authorities and should not be deleted or moved without a backlink/provenance review.

The current root-level navigation set is limited to the Vault Home, portfolio charter, dashboard, unified knowledge map, canonicalization register, creative production/code index, owner-authored operating rule, and dated audit/checkpoint/review records. This is appropriate for a vault root: governance and high-level navigation stay visible; detailed domain material stays in its subject folders.

**Important count reconciliation:** this refresh supersedes the earlier 370-tracked-file snapshot for the inspected `main` ref. The Markdown count remains 306. The difference in total tracked files is recorded as an inventory change only; this audit does not infer which historical non-Markdown files were removed or why.

**Still not complete:** the full recursive wiki-link and local Markdown destination scans have not yet been rerun across all 306 current Markdown documents. The previous 300-document results remain valid only for their recorded baseline. External URL/asset reachability and full semantic review also remain open.

## 12. Full recursive wiki-link and index coverage refresh

**Verified ref:** `main` at `f10a8fa1aed1b5fe080c32bcb08501ce1ef1cd2e` (26 December 2026), before this section was committed.

A recursive Git tree and content scan was performed in 21 bounded batches across every Markdown document.

- **306 / 306 Markdown documents scanned** for Obsidian double-bracket wiki links.
- **Zero unresolved internal wiki-link targets.**
- **Zero ambiguous basename collisions** under the repository's current path/target rules.
- All five legacy compatibility stubs were confirmed to point to their preserved, descriptively named documents.
- Relative path-qualified wiki links using `../` were resolved relative to the linking document; four apparent misses in the initial pass were confirmed valid on corrected recheck.

The five `Untitled` paths are not empty documents. They are compatibility stubs and are still referenced by the legacy register, design reconciliation, art-direction and production records. **Do not rename or delete them as a cosmetic cleanup.** If a future migration replaces them, update every backlink and retain a redirect/alias strategy.

### Index coverage reconciliation

| Index | Unique targets | Result |
|---|---:|---|
| Research master index | 92 | All resolve; covers 89 substantive Research records plus its three navigation/governance records |
| Architecture index | 58 | All resolve |
| API Contracts index | 47 | All resolve; one target is a cross-domain Architecture index |
| Generated Asset Packs index | 59 | All resolve; covers all 54 pack documents plus navigation/supporting targets |
| Vault Home | 20 | All resolve |

The current Research folder contains 92 Markdown documents: 89 substantive research records plus the three principal navigation/governance pages. The generated asset pack collection contains 54 pack documents, matching its index declaration.

### Structural and naming observations

- Current tree: **344 tracked files, 306 Markdown documents, 14 top-level folders and 10 root-level Markdown documents**.
- The three numbered top-level folders (`01 - Project Overview`, `02 - Game Design`, `03 - Architecture`) are legacy compatibility/navigation areas. Their README files route to canonical homes. Retain them until a backlink-aware migration is explicitly completed.
- Four API contract filenames contain a double period before `.md`: MatchBackend, MatchService, ObjectiveService and RoleService. Their current links resolve, but the naming is inconsistent. This is a controlled rename candidate, not permission to move them without updating all references.
- Generated asset pack batch numbers repeat across different categories. The Generated Asset Packs index already states that batch numbers are not globally unique asset IDs. Preserve this rule; future individual assets require stable IDs.
- Git tree blob-SHA comparison found **zero exact duplicate Markdown-content groups** across the 306 documents. This does not rule out semantic overlap.

### Validation boundaries and remaining work

This pass validates Obsidian wiki-link targets and the listed index inventories. It does not establish external URL reachability, ordinary Markdown local-link/image destination validity for this 306-document ref, remote asset availability, factual freshness, semantic non-duplication or runtime behavior.

Next work should prioritize:
1. Reconcile the four double-period API contract filenames through a backlink-safe rename plan.
2. Complete a semantic authority/lifecycle pass across all 306 documents; the link scan is not a semantic review.
3. Run the fresh ordinary Markdown local-destination scan against this exact 306-document ref.
4. Review external links and asset references only where current production decisions depend on them.
5. Preserve every unique research idea, historical record and owner-authored rule.

## 13. Full recursive ordinary Markdown destination scan

**Verified ref:** `main` at `0c0d64a662b80cac8d70edca9c79c8974349a3a9` (26 December 2026), before this section was committed.

A second recursive pass covered all 306 Markdown documents in 21 bounded batches. It inspected ordinary Markdown link and image destination syntax `[label](destination)` and `![alt](destination)`, resolving relative destinations against the source document's folder and comparing them to tracked repository paths.

- **306 / 306 Markdown documents scanned.**
- **Zero unresolved local Markdown or image destinations.**
- Remote HTTP(S), mailto and data destinations were treated as external; their availability was not tested.
- The scan did not validate Obsidian embeds outside the wiki-link syntax, PDF internals, Roblox asset IDs or remote image contents.

### Updated integrity status

For the current 306-document / 344-file inventory:
- Obsidian wiki links: **zero unresolved / zero ambiguous**.
- Ordinary Markdown local destinations: **zero unresolved**.
- Exact duplicate Markdown blobs: **zero duplicate-content groups**.
- Research and Generated Asset Packs master indexes: **complete coverage**.

The full semantic authority/lifecycle review, external URL reachability, factual freshness and asset provenance remain open. Structural integrity is now substantially validated; semantic review is the next major workstream.

## 14. Project-level governance register additions

**Verified ref:** `main` at `5b9a190bc2e1647e966eee59fde2a700097db471` (26 December 2026), before this section was committed.

Added two Project 001 governance/navigation records:
- `Games/Project 001 - AFTERLIFE/Adopted Shared Systems.md` — records inherited portfolio governance foundations and explicitly leaves SH-004–SH-007 as candidates, not adopted technical systems.
- `Games/Project 001 - AFTERLIFE/Decisions and Risks.md` — routes project decisions and risk domains to their canonical owner-decision, architecture and source-of-truth authorities without duplicating their contents.

Added reusable templates:
- `Templates/Game Shared-System Adoption Register Template.md`
- `Templates/Game Decisions and Risks Index Template.md`

Updated the Project 001 landing page, specification index, Games registry instructions and Templates index to use the new records/templates.

The eight new or modified Markdown documents were rechecked:
- **76 Obsidian wiki links:** zero unresolved, zero ambiguous.
- **5 ordinary Markdown destinations:** zero unresolved local destinations.

### Current inventory after governance additions

- **348 tracked files**
- **310 Markdown documents**
- **14 top-level folders**
- **10 root-level Markdown documents**

The earlier full 306-document scans remain valid for their exact baseline. The eight changed/new documents were checked on the newer 310-document tree. A full semantic authority/lifecycle review remains open.

## 15. API contract filename normalization

**Verified ref:** `main` at `840afe79c56dcfef93a5560d16efc85d519584aa` (26 December 2026), before this section was committed.

Four canonical API contract files now use consistent single-period `.md` filenames:
- `API Contracts/MatchBackend - API Contract.md`
- `API Contracts/MatchService - API Contract.md`
- `API Contracts/ObjectiveService - API Contract.md`
- `API Contracts/RoleService - API Contract.md`

The former double-period paths remain as short compatibility stubs pointing to the canonical files. This preserves existing backlinks and historical source references without retaining duplicate contract content. The API Contracts index now links to the normalized canonical filenames.

Nine affected/new files were revalidated:
- **62 Obsidian wiki links:** zero unresolved and zero ambiguous.
- **0 ordinary Markdown destinations:** no local destination failures.

### Current inventory

- **352 tracked files**
- **314 Markdown documents**
- **14 top-level folders**
- **10 root-level Markdown documents**

The old double-period filenames are compatibility paths only; all future edits belong in the normalized canonical files.

## 16. Portfolio navigation reconciliation

**Verified ref:** `main` at `285b0a4a5c6ca4a3783bdc02fc47ea576bd97b33` (26 December 2026), before this section was committed.

Updated Vault Home, Unified Knowledge Map and Shared Systems Registry to surface:
- Project 001's shared-system adoption register.
- Project 001's decisions and risks index.
- Reusable adoption and decision/risk index templates for future games.

The three changed navigation documents were rechecked: **75 wiki links, zero unresolved targets and zero ambiguous targets**. The Vault Home audit link's line break was also corrected.

## 17. Current tree composition after normalization

**Verified ref:** `main` at `fd39f062cc611cc7a2a39a08d89aa03195a441e7` (26 December 2026), before this section was committed.

- 352 tracked files total.
- 314 Markdown documents.
- 38 SVG files.
- 0 Lua/Luau files in the Vault.
- 14 top-level domain folders, plus the repository root.
- 10 root-level Markdown documents.
- 0 exact duplicate Markdown blob groups.

The SVG files are tracked image assets, but their presence alone does not establish that they are Roblox-imported, licensed production assets or integrated runtime content.

## 18. Current-corpus validation coverage

The complete current 314-document corpus has validation coverage through the combination of:
- The recursive 306-document baseline wiki-link and ordinary Markdown destination scans.
- Targeted revalidation of every document added or modified after that baseline, including the four new Project 001 governance/template documents, four normalized API contracts, four former-path compatibility stubs, and all changed landing pages/indexes/governance registers.
- Final targeted checks of the audit, canonicalization register, dashboard, Vault Home and current continuation checkpoint after the latest organization edits.
- All 14 top-level domain entry points were reviewed for scope and canonical routing; the disposition and remaining semantic/lifecycle work are recorded in [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]].

**Current-corpus result:** zero unresolved Obsidian wiki-link targets, zero ambiguous wiki-link targets and zero unresolved local ordinary Markdown destinations across the 314-document corpus, using the baseline-plus-delta validation method. This is not a claim that all external URLs or semantic statements have been verified.


## 19. Semantic-audit register addition — 26 December 2026

The semantic authority audit added [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]] as one new Markdown document. The pre-audit baseline was 352 tracked files / 314 Markdown documents; after this addition the expected post-merge corpus is 353 tracked files / 315 Markdown documents. The new audit register's internal wiki-link targets were checked against the branch tree before merge; no unresolved targets were found. This targeted check extends the 314-document baseline-plus-delta structural coverage; it does not complete the semantic review of every document or external URL/asset reachability.


## 20. Current snapshot correction — 27 December 2026 (Wave 117)

This document's 314/315-Markdown validation claims belong to the historical 26 December snapshot and targeted delta work at that time. They do not cover the current tree.

Latest verified complete recursive tree at main 2bd36169b98af6bc4a0706d5791c6e184abb34c0 (before subsequent ledger/governance commits) contained 1,136 entries / 1,061 blobs:
- Canonical root: 704 files, 598 Markdown.
- Nested historical mirror: 357 files, 319 Markdown.
- Total Markdown: 917.
- The tree was not truncated.

The current 917-document corpus has **not** received a complete wiki-link, heading-anchor, block-reference, Markdown destination, embed, attachment or metadata scan. Targeted link checks on recently created/updated documents are not a substitute for whole-corpus validation. The earlier 314-document zero-unresolved result remains valid only for its historical scope and method.

Current tracking artifacts:
- [[Architecture/2026-12-27 Markdown Disposition Ledger]] — all 917 Markdown paths, with 59 bounded reviews recorded and remaining rows unreviewed/undecided at the latest ledger update.
- [[Architecture/2026-12-27 Non-Markdown Disposition Ledger]] — non-Markdown tracked-file review.
- [[Architecture/2026-12-27 Vault Tracked File Inventory]] — 1,059-file pre-artifact snapshot; excludes itself and the Markdown ledger.

No claim of full-corpus integrity closure is made.
