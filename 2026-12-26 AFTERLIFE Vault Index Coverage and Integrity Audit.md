# AFTERLIFE — Vault Index Coverage and Integrity Audit

**Audit date:** 26 December 2026  
**Scope:** repository tree inventory, canonical index coverage and selected navigation integrity.  
**Status:** structural/index, whole-vault Obsidian wiki-link and local Markdown-path audits completed; full semantic review and external URL reachability remain open.  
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
| Research | 90 | 90 | 0 |
| Architecture | 50 | 50 | 0 |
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

- Six separate visual/audio libraries were confirmed to contain 1,000 numbered entries each: Roblox-oriented prompt banks, AFTERLIFE-specific generated concepts and production-oriented distinct concept libraries.
- Exact normalized title comparison found zero exact title overlaps across the three visual-library pairings and zero across the three audio-library pairings.
- A repository blob-SHA comparison at `6b2130d8658911ab5b108bc2411fc32ebb8a1369` found zero exact duplicate Markdown-content groups across the 300 Markdown documents.
- These checks establish no exact duplicates, not an absence of semantic similarity. The libraries remain separate; do not delete or merge ideas without item-level review and explicit preservation of unique treatments.

## 7. Canonicalization outcomes recorded in earlier passes

- PR #5 established the portfolio → shared systems → games → Project 001 hierarchy.
- PR #6 moved five early Project 001 documents into a named Legacy area, preserved their original content and compatibility stubs, and removed 61 duplicate Lua/Luau files from the vault.
- PR #7 rebuilt domain entry points, clarified authority/lifecycle boundaries and surfaced the owner-authored operating rules.
- PR #8 completed the four domain-index inventories and clarified product specification precedence.
- PR #9 and PR #10 repaired exact Obsidian link targets.
- PR #11 reduced duplicate research navigation.

All substantive historical research, idea-bank and generated-asset brief documents were retained.

## 8. Important truth boundaries

- The four 1,000-entry idea/concept banks remain separate collections; similar themes do not establish item-level duplication.
- Ranked audits are heuristic editorial triage, not measured preference, retention lift or revenue forecasts.
- Product specifications remain proposals pending owner approval; no live product catalog or monetization IDs are implied.
- Written asset and animation briefs do not prove that binary assets exist or are imported.
- Static source reconciliation does not prove Studio execution, playtesting, runtime behavior or release readiness.
- Project 001-specific contracts are not portfolio-wide shared systems.

## 9. Remaining work

1. Validate external URL reachability, remote images and Roblox asset IDs where current production decisions depend on them. Local Markdown paths and Obsidian wiki-link resolution across all Markdown documents are complete.
2. Review every document for scope, lifecycle status, canonical subject, authority, date/version and next action.
3. Compare overlapping architecture reconciliations and handoffs; preserve source evidence while identifying the current controlling note for each topic.
4. Compare the four idea banks at item level only where a genuine deduplication decision would reduce maintenance without losing unique ideas.
5. Review research evidence freshness and label any stale or unverifiable market claims.
6. Reconcile all remaining Project 001 proposals against owner decisions and the current source repository without promoting proposals to approved scope.
7. Keep future game assumptions isolated and require explicit shared-system adoption records.

Related: [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]] · [[AFTERLIFE - Unified Knowledge Map]] · [[Research/00 - Research Library Index]] · [[Architecture/README - Architecture]]
