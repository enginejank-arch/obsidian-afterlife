# Pure Obsidian Vault Intelligence Memory — ObsidianMultiSync Snapshot Reconciliation

**Review date:** 26 December 2026  
**Status:** Active — root working authority selected by owner; nested mirror preserved; local sync inventory open  
**Finding:** SA-034 (P1 open), SA-035 (P2 corrected)  
**Repository:** `enginejank-arch/obsidian-afterlife`

## 1. Merge evidence

Current main contains merge commit:

- Commit: `c953a62e9ae8d8059ef3bc4cca9b65a01a59f587`
- Message: `sync: merge remote changes`
- Author: `ObsidianMultiSync`
- Parent 1 (incoming vault snapshot): `47235639d9ba6b224efaf26f321802b60083cf03`
- Parent 2 (canonical repository snapshot): `088c5bc50aa0547d76573c1cdba07efc6385f76`

This is evidence that an ObsidianMultiSync process wrote and merged a vault snapshot. It is **not** proof that the local Obsidian app is currently synchronized, that every local file was included, or that the repository root is the actual vault root.

## 2. Parent and merged-tree inventory

| Snapshot | Total tracked paths | Markdown | SVG | Interpretation |
|---|---:|---:|---:|---|
| Incoming parent `47235639` | 366 | 328 | 38 | 357 files under `obsidian-afterlife/` plus nine root-level Markdown documents |
| Canonical parent `088c5bc5` | 357 | 319 | 38 | Canonical repository root before the sync merge |
| Merged main `c953a62e` | 723 | 647 | 76 | Both path trees coexist; do not treat 647 Markdown paths as 647 unique project documents |

The incoming parent contains:
- A nested `obsidian-afterlife/` folder with **357 files** (319 Markdown/38 SVG).
- Nine additional root-level underscore-named Markdown documents.
- No tracked `.obsidian/` configuration paths.
- No tracked binary attachments such as PNG/JPG/PDF/Canvas files.

The nested folder has the same 357 relative file paths as the canonical repository root. Three blob hashes match exactly and 354 differ. Five representative files across master rules, workboard, Research, dashboard and Bootstrap become exactly equal after CRLF/LF normalization. The raw hash and size differences are consistent with line-ending conversion, but a complete 357-file normalized comparison has not been performed. Therefore classify the nested folder as a **probable line-ending-converted repository mirror**, not a verified content-divergent copy and not yet a certified byte-normalized duplicate.

## 3. Nine root-level underscore documents

| Incoming root-level file | Comparison with canonical-root counterpart | Disposition |
|---|---|---|
| `00_-_Vault_Home.md` | Exact blob match | Alias/snapshot; preserve |
| `2026-12-26_AFTERLIFE_Current_Continuation_Checkpoint__Source_and_Vault_Reconciliation.md` | Exact blob match | Alias/snapshot; preserve |
| `AFTERLIFE_-_Creative_Production__Code_Index.md` | Exact blob match | Alias/snapshot; preserve |
| `AFTERLIFE_-_Portfolio_Charter_and_Multi-Game_Operating_Model.md` | Exact blob match | Alias/snapshot; preserve |
| `AFTERLIFE_-_Project_Dashboard.md` | Differs; older inventory and earlier wave status | Stale snapshot; do not treat as current dashboard; preserve |
| `AFTERLIFE_-_Repository_Review_and_Continuation_Plan_2026-12-26.md` | Exact blob match | Alias/snapshot; preserve |
| `AFTERLIFE_-_Unified_Knowledge_Map.md` | Exact blob match | Alias/snapshot; preserve |
| `AFTERLIFE_-_Vault_Canonicalization_and_Document_Lifecycle_Register.md` | Exact blob match | Alias/snapshot; preserve |
| `Always_follow_this_rule_no_matter_what.md` | Contains two additional truncated rule lines not present in the canonical-root file | Restored verbatim to canonical master rules with provenance; preserve snapshot |

Seven root-level files are exact blob matches. The root-level dashboard is stale relative to the canonical dashboard. The root-level master-rules snapshot includes two additional lines, captured exactly as follows:

> Add sources whenever possible in the vault so we can reduce redundancy
>
> Explain your reasoning and update information when you do, why you think something

Both source lines are incomplete as captured. They were restored verbatim to `Always follow this rule no matter what.md` with a provenance note. No missing wording was inferred or completed. This is recorded as SA-035.

## 4. Path-authority and sync risk

The merged tree suggests the ObsidianMultiSync snapshot may have included the repository folder itself inside the synchronized vault. If the sync root includes the repository clone, later syncs could repeatedly ingest the nested repository and produce another full mirror. This is a **potential configuration risk**, not a confirmed plugin setting or observed repeated loop.

The current evidence cannot establish:
- Which directory is the user's actual Obsidian vault root.
- Whether `obsidian-afterlife/` is intentionally a nested vault folder, a repository clone inside the vault, or a backup.
- Whether the sync process should exclude the nested repository folder.
- Whether the nine root-level aliases are active vault files or preserved path snapshots.
- Whether untracked files, attachments, canvases, plugins or `.obsidian/` settings exist locally.

**Owner decision required:** confirm the actual vault root and whether the nested repository directory should be excluded from future synchronization. Until then, preserve all copies. Do not delete, rename, move, merge or overwrite the nested mirror or root aliases.

## 5. Structural scan interruption

A full recursive link scan was started against the 319-Markdown canonical-root snapshot. Sixty-four paths were processed before main changed to the 647-Markdown merged tree. Later batches ran against the new tree and cannot be combined into a complete scan. No full 319-document or 647-path scan is claimed.

The targeted validation results remain valid for their own changed-file sets:
- Wave 4: 15 files / 227 wiki links.
- Wave 5: 15 files / 437 wiki links.
- Wave 6: 4 files / 45 wiki links.
- Wave 7: 7 files / 146 wiki links.
- Wave 8: 7 files / 105 wiki links.
- Wave 9: 6 files / 92 wiki links.

Across those targeted checks: **1,052 wiki links, zero broken or ambiguous targets**. A new complete scan must be performed after path authority is resolved and against a stable tree. It must distinguish canonical root, nested mirror, root aliases and live-vault content.

## 6. Required next actions

1. Obtain owner confirmation of the actual Obsidian vault root and the intended role of `obsidian-afterlife/`.
2. If authorized, verify sync-plugin exclusion settings in the live Obsidian environment; this repository snapshot does not contain `.obsidian/` configuration.
3. Complete a 357-file normalized comparison of nested mirror versus canonical root if the owner wants the mirror classified as exact duplicate.
4. Preserve the stale root-level dashboard as a historical snapshot; do not promote it over the canonical dashboard.
5. Run a fresh full structural/link/embed scan against the owner-confirmed repository/vault representation.
6. Continue the W11 live-vault inventory for untracked attachments, native Obsidian content and sync completeness.

## 7. Execution boundary

No files were deleted, renamed, moved or merged as part of this reconciliation. The two recovered master-rule lines were added verbatim to the canonical master file. No local Obsidian app, plugin settings, `.obsidian/` directory, untracked attachments, Studio runtime, Roblox source, tests, playtests or deployment were accessed or changed.


## 8. Post-merge link ambiguity sample

A targeted check of the nine Wave 10 reconciliation documents found 191 wiki links and 11 Markdown links. Fourteen wiki-link targets were ambiguous by basename because both the canonical root and nested `obsidian-afterlife/` mirror contain the same note names. The sample included links to the dashboard, vault home, master rules, unified map, canonicalization register, vault-index audit and three P0 records. No missing target was confirmed in this nine-document sample. This is an ambiguity caused by the merged duplicate path space; do not rewrite links globally until the owner decides whether the nested mirror is part of the active vault.

The 1,052 targeted wiki-link checks from Waves 4–9 predate this sync merge and do not certify the merged tree.


## Post-PR53 current tree count

At the post-PR53 inventory snapshot (`58e7aa8fa5c8cbffdc15dfc3900807525f91889e`), the tree contained 724 paths / 648 Markdown / 76 SVG. The canonical root is 367 files (329 Markdown/38 SVG, including nine root-level underscore aliases); the nested mirror remains 357 files (319 Markdown/38 SVG). The c953a62 merge commit inventory above remains the correct count for that historical commit.


## 9. Wave 11 post-merge link sample

The eight Wave 11 Research/authority/workboard/audit/dashboard documents contained 342 wiki links and nine Markdown links. Fifteen basename targets were ambiguous because the nested mirror duplicates canonical-root note names; zero missing targets were found in this sample. This adds one more affected basename than the earlier nine-document Wave 10 sample (14 ambiguous). Do not mass-rewrite links before the owner confirms whether the nested mirror is inside the active vault.


## 10. Owner clarification and current root/mirror snapshot — 2026-12-26

The owner has clarified that **the Obsidian vault is the single source of truth** and that updating the correct GitHub vault target is accepted as proof that the agreed synchronization path worked. Accordingly, the root-level `main` tree is the designated synchronized representation for this work. GitHub remains a delivery/version-control channel, not a separate content authority.

### Current tree evidence
At root snapshot `c1b420d6613add4c50a412f00d2344acd19b293a`:
- 808 tracked paths total.
- 451 root-level files: 353 Markdown, 38 SVG and 60 other files.
- 357 files under `obsidian-afterlife/`.
- All 357 nested paths have a root-level counterpart.
- 3 of 357 root/nested blob pairs are identical; 354 differ at the raw Git blob level.

This raw-hash result does not by itself prove semantic divergence: line endings, metadata or edits may explain some differences. A full normalized comparison has not been completed. The nested directory is therefore classified as a **non-authoritative historical mirror/snapshot pending content reconciliation**, not as a second source of truth. Preserve it until each differing pair has an explicit disposition. No nested file was deleted or merged during this work.

### Current delivery and limits
The owner accepts successful updates to the correct vault GitHub repository/branch as sync proof for the configured path. Current vault changes were written to `enginejank-arch/obsidian-afterlife` on `main`. The latest workboard tracks the commit-by-commit history.

This does not establish that untracked local files, attachments, Canvas documents, `.obsidian/` configuration or plugin state are present in Git. Those remain outside the repository inventory unless independently surfaced. No local-only content was deleted or changed.

### Reconciliation rule
- Root-level canonical files remain the current working surface.
- The nested snapshot remains preserved and read-only until normalized pairwise comparison and a safe archival/cleanup plan are complete.
- Root-level underscore snapshots/aliases remain preserved unless an explicit document lifecycle disposition authorizes a change.
- Never overwrite root documents with nested content based only on timestamps, filenames or line-ending differences.
- Any content not present in the root but found during future comparison must be rescued into the canonical root before archival.


## 11. Later canonical-root verification snapshot — 2026-12-26

A later tree inspection at vault main head `9d594278439859298fc112b21a2cdcf85a0f10d9` found:

| Snapshot | Total tracked | Markdown | SVG | Other |
|---|---:|---:|---:|---:|
| Root-level current representation | 452 | 354 | 38 | 60 |
| Nested historical mirror | 357 | 319 | 38 | 0 |
| Complete tree | 809 | 673 | 76 | 60 |

All 357 nested paths have a root-level counterpart. Raw blob comparisons still show only 3 exact matches and 354 different hashes. No normalized line-ending comparison or semantic conflict resolution has been completed. Preserve the nested mirror and all root files; the root-level representation is the designated current working surface for the owner-authorized vault sync path.
NaN

## 13. Wave 12 owner clarification — 2026-12-26

The owner has confirmed the Obsidian vault is the sole source of truth and accepts an update to the correct GitHub vault target as proof that the configured synchronization path worked. The root-level current representation on main is the designated working surface. This supersedes the earlier open question asking the owner to choose between root and nested as current authority.

The nested obsidian-afterlife tree remains preserved because its 357 relative paths have root counterparts but the normalized sample contains both exact-after-normalization pairs and substantive differences. No archive/deletion action is authorized by this clarification.

Latest tree inspected at a29c5db0b5eed3d95713726992164915e075fe91: 812 files total, root 455, nested 357; 676 Markdown and 76 SVG overall. Root has 357 Markdown paths, including nine underscore aliases/snapshots; nested has 319 Markdown paths. Raw blob pairs remain 3 equal / 354 different. A current sample shows content differences beyond line endings, so the nested mirror is not classified as an exact duplicate.

Remaining unknown: local Obsidian-only state, ignored/untracked attachments, canvases, .obsidian configuration, plugin state and live sync exclusions. These are not visible in the repository snapshot and remain a separate evidence gate.


## 14. Wave 14 canonical portfolio-page moves and current tree

The four current portfolio-level pages now have canonical homes under Development Intelligence:
- Portfolio Charter and Multi-Game Operating Model
- Portfolio Dashboard
- Portfolio Knowledge Map
- Creative Production and Code Index

Their former Ruined Season-named paths remain compatibility stubs. The current-facing 2019–2026 trend synthesis also has a Ruined Season-named current page; the old path remains a compatibility stub. No historical content was deleted; the moved content is available under the new paths and the pre-migration version remains in Git history.

At main head 57bac00c9601d4b49c1c2f9aacb0d02ac47718ce:
- 817 tracked paths: 681 Markdown, 76 SVG, 60 other.
- Root: 460 files (362 Markdown, 38 SVG, 60 other).
- Nested historical mirror: 357 files (319 Markdown, 38 SVG).
- 357 nested/root relative path pairs, 3 raw blob matches and 354 raw blob differences.
- Root has selected canonical authority; nested remains preserved, not a competing source of truth.
- Research folder has 98 Markdown paths, comprising 97 current substantive research notes and one legacy R-059 path stub.

The normalized pairwise mirror comparison remains sampled only. The latest root counts include the four newly created canonical portfolio pages and the new Ruined Season trend synthesis page. The moved legacy paths are stubs, so raw hash differences for those pairs are expected. No deletion or bulk sync exclusion has been performed.


## 15. Wave 15 current inventory and project production filing

At main head db0ccbff560f46a0edb047ac86219cc631443a01:
- Total 818 paths: 682 Markdown, 76 SVG, 60 other.
- Root 461 files (363 Markdown, 38 SVG, 60 other); nested historical mirror 357 files (319 Markdown, 38 SVG).
- Project 001 current folder has 77 files; Source Code has 57 Lua/Luau and three JSON files.
- The animation asset registry now lives in Games/Project 001 - Ruined Season/Production/Animation. Its previous Research path is a compatibility stub. The new RS_ naming prefix is proposed only.
- Research now has 98 Markdown paths: 96 substantive notes and two compatibility stubs. All have ledger references.
- No nested files were deleted or overwritten. Local-only Obsidian content remains uninspected.


## 16. Latest tree verification after project production and Development Intelligence lesson updates

At vault main head 86638438f0b5a3061436251d05e12f0c26c7f483:
- Total 819 tracked paths: 683 Markdown, 76 SVG, 60 other.
- Root 462 files (364 Markdown, 38 SVG, 60 other).
- Nested historical mirror 357 files (319 Markdown, 38 SVG).
- All nested paths have root counterparts; 3 raw hashes equal and 354 differ. The normalized sample remains mixed.
- The current owner-selected root representation remains the working authority. The nested tree is preserved.
- Targeted navigation was checked across 28 core pages / 454 wiki links plus three updated pages / 30 links; zero unresolved targets were found. This is not a recursive whole-vault scan.
- The new Ruined Season Production index and Animation Standard are inside the Project 001 folder, not the nested mirror. The Research animation path remains a compatibility stub.
- No new deletion, mass overwrite or nested mirror exclusion was performed.


## 17. Latest vault and sync-path evidence — 2026-12-26

At main head ce7fd88ba4c986b5fddcda6ec24c660efb734e7a:
- 825 tracked paths: 689 Markdown, 76 SVG, 60 other.
- Root: 468 files (370 Markdown, 38 SVG, 60 other).
- Nested mirror: 357 files (319 Markdown, 38 SVG).
- 357 nested/root relative-path pairs; 3 raw blob matches and 354 different. Normalized sample is mixed; no bulk operation is safe.
- Owner-selected root remains the canonical current working surface; nested tree remains preserved.
- Project 001 has 83 tracked files / 23 Markdown including subject authority indexes and Source Code/Production.
- Local-only Obsidian configuration, plugins, canvases, untracked attachments and ignored files remain uninspected.


## 18. Latest owner-authorized vault verification — 2026-12-26

At main head 5c5b6b3221ab35df4fef177e46cfd26599bd2d60:
- 825 tracked paths: 689 Markdown, 76 SVG, 60 other.
- Root 468 files (370 Markdown, 38 SVG, 60 other); nested historical mirror 357 files (319 Markdown, 38 SVG).
- All 357 nested paths have root counterparts; raw hashes: 3 identical, 354 different. The normalized sample remains mixed.
- Project 001 has 83 files / 23 Markdown; source folder 69 files, including 57 Lua/Luau and three JSON files.
- Owner-selected root remains the canonical working surface. The nested mirror is preserved and remains non-authoritative; no delete or bulk overwrite performed.
- Owner accepts successful update to the correct vault GitHub repository/branch as proof of the configured sync path.
- Local-only Obsidian settings/plugins/canvases/attachments remain uninspected.


## 19. Fresh complete root/nested path and blob inventory — 2026-12-26

A complete recursive tree inspection at pre-ledger main head `2636e25cd056fae8374cdc1436a7d27d259307cb` returned `truncated=false` and 1,016 blobs: 659 root-level files plus 357 nested mirror files. Every nested relative path has a root counterpart (357/357); there are no missing root paths. Raw blob comparison: 3 exact matches and 354 differences.

The full 357-row path, file-type, byte-size and abbreviated blob-SHA inventory is [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]]. This establishes exact path coverage and raw-hash status only. It does not classify the 354 differences as line-ending-only or substantive. Earlier samples are mixed, so every differing pair remains pending normalized comparison and content disposition. Preserve all files; no copy, overwrite, move, archive or deletion was performed.

The inventory file was committed to main at `68c3c673d6d7288ccb9da197f2374581c5d861a8`. Remaining: normalized pairwise comparison; rescue unique nested content with provenance; root-wide links/embeds/aliases/frontmatter/asset checks; and live Obsidian inventory where accessible.


## 20. Latest complete repository tree and mirror status — 27 December 2026

At main 2bd36169b98af6bc4a0706d5791c6e184abb34c0 the recursive tree was complete (truncated=false): 1,136 entries / 1,061 blobs. Canonical root 704 files / 598 Markdown; nested mirror 357 files / 319 Markdown; 917 Markdown total. All 357 nested relative paths have canonical-root counterparts. Three pairs are byte-identical and 354 have different raw blob hashes.

The 354 raw differences are **not** proof of semantic divergence. Differences may be caused by line endings, BOM, whitespace, metadata or substantive edits. The separate 123 changed / 234 unchanged count in the earlier root-side snapshot measures changes since the 26 December comparison baseline; it is not the same as the 354 raw hash mismatch count. A full normalized comparison of all pairs remains open. Preserve the nested mirror and root files until normalized text, binary attachment, backlink, alias, ignored-file and local-vault dependencies are checked.

Current per-file review artifacts: [[Architecture/2026-12-27 Vault Tracked File Inventory]], [[Architecture/2026-12-27 Markdown Disposition Ledger]], [[Architecture/2026-12-27 Non-Markdown Disposition Ledger]]. These are repository snapshots and ledgers, not live Obsidian sync verification.
