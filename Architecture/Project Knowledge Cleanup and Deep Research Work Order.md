# Project Knowledge Cleanup and Deep Research Work Order

**Scope:** Portfolio knowledge architecture and Project 001 — Ruined Season.  
**Baseline:** `main` at `f660cb6cf9d45f5cc36c4e169ac8c0c0fa9db4c0`, 27 December 2026.  
**Execution branch:** `audit/source-api-caller-crosswalk-2026-12-27-v5`.  
**Status:** Active; first cleanup/research slice merged in PR #86 (`95c1df13b9f37199d96ed967f1d930af22b8f7a9`). No unique legacy source documents or compatibility paths deleted in this pass.

**Latest verified main baseline:** `f660cb6cf9d45f5cc36c4e169ac8c0c0fa9db4c0` — 1,145 tree entries, 1,069 blobs and 924 Markdown files. Runtime source files were confirmed unchanged from source snapshot `f9c8b79321d40b816c5e8368363622ad9a67e218` through this baseline; owner decisions and API contracts were re-read at the newer baseline. Detailed evidence: [[Architecture/2026-12-27 Ruined Season Source API Caller and Runtime Evidence Crosswalk]].

## Objective

Reduce maintenance cost and ambiguity without losing decisions, reproducible engineering lessons, unique research, source provenance, or Obsidian navigation. Maintain one current authority per subject. Remove repeated status narration and obsolete instructions from active entry points; preserve only the minimum historical record needed to explain a decision, constraint, migration or regression-prevention lesson.

## Cleanup rule

A record stays only when it does at least one of the following:
- controls a current decision, specification, contract, source boundary or operational process;
- contains unique evidence or provenance needed to reproduce or audit a conclusion;
- captures a validated engineering lesson that prevents a concrete failure;
- is an Obsidian compatibility path with unresolved inbound links or external references;
- preserves a legally, commercially or technically relevant approval/history trail.

Otherwise consolidate its unique useful content into the canonical destination, update references, validate links, then remove the redundant copy. Age, file size, filename, or the word "legacy" alone is not a deletion criterion.

## Verified repository baseline

The earlier 1,104-entry snapshot is superseded. The latest recursive Git tree returned 1,145 entries: 1,069 blobs and 924 Markdown files. It was not truncated.

- A nested `obsidian-afterlife/` subtree contains 357 files whose relative paths have canonical-root counterparts. It is a historical/synchronization mirror, not 357 additional independent authorities.
- A prior audit found only 3 raw-identical root/mirror pairs and 354 differing raw blobs. Five representative pairs normalized across CRLF/LF; a full normalized 357-pair comparison is not certified. Do not bulk-delete the mirror based on path equality.
- Five `Untitled` files in the numbered legacy navigation folders are moved-note stubs pointing to original historical documents. They are not empty notes.
- The API Contracts folder contains five explicit compatibility stubs (four former double-period filenames and one former inventory path). The Architecture compatibility index records 18 former paths.
- The old Project 001 path contains four compatibility stubs plus five unique early source documents and an index. The five originals are distinct provenance and are not disposable duplicates.
- The root contains nine underscore-era Markdown snapshots. A prior register says seven match canonical-root counterparts exactly, one is an older dashboard snapshot, and one contains additional rule lines already restored to the canonical rules. This pass has not independently completed the incoming-link check for all nine.
- The Research corpus includes several very large 1,000-entry banks and ranked audits. Similar subject/title is not evidence of item-level duplication. Keep libraries separate until normalized item-level comparison proves redundancy.

## Work order

### P0 — Establish the current project truth before pruning

1. Reconcile the owner decision register, current specification index, architecture authority register, API contract index, canonical source index and implementation traceability matrix. Remove conflicting "current next action" instructions from active navigation; retain dated snapshots only as evidence.
2. Build one dependency matrix from feature requirement → owner decision → architecture → API contract → source module → tests/runtime evidence → release gate. Mark every absent edge explicitly.
3. Re-audit the highest-risk implementation boundaries in canonical vault source: profile lease fencing and ordered mutations; MatchPlace composition/admission; initial transfer persistence; immutable result/reward/return ownership; gameplay transaction/idempotency; shutdown/recovery.
4. Separate verified source defects from inferred risks, proposed fixes and untested hypotheses. Do not promote static inspection into runtime evidence.

### P1 — Consolidate architecture and contracts

1. Keep one canonical architecture proposal per domain and one primary API contract per service.
2. Merge only unique decisions and corrected signatures from superseded handoffs into the canonical target. Retain the smallest source-evidence record needed to explain the correction.
3. Remove repeated audit wave narration, copied executive summaries, stale "next task" lists and duplicated implementation status from active documents after link/dependency review.
4. Preserve addenda only when they define a genuinely scoped amendment; fold obsolete addendum text into the primary contract when the amendment is fully incorporated and the addendum no longer carries unique rationale.

### P1 — Make engineering lessons actionable

Retain a lesson only if it has: observed failure/risk, exact source or test evidence, causal mechanism, corrective invariant, regression test/verification strategy, transferability limits and status.

- Convert repeated coding-error writeups into one concise lesson plus a regression test or checklist.
- Once a fix is implemented and covered by tests, remove repeated incident narration from active plans; retain one short provenance link if the incident history matters.
- Do not store speculative errors as established lessons. Label un-reproduced risks as hypotheses.
- Do not delete a lesson merely because its original implementation is superseded; preserve the general invariant if it still prevents recurrence.

### P1 — Deep research and evidence quality

1. Rebuild the research question list from current owner decisions and implementation blockers, not from the historical "maximum swarm" backlog.
2. For each decision-grade claim, record primary source, publication/update date, retrieval date, metric definition, denominator, geography/platform, sample bias and confidence.
3. Separate market/platform facts, competitor observations, player research, internal telemetry, inference and creative hypotheses.
4. Refresh only evidence that can change a current product, technical, production or go-to-market decision. Retire stale snapshots from active navigation; retain unique historical time-series evidence.
5. Reconcile visual/audio idea banks and generated asset packs at item level only when the comparison can prove exact/near-duplicate content without losing a distinct treatment. Keep asset brief, generated binary, licensed asset, imported asset and integrated runtime asset as separate states.
6. Revisit pricing/monetization only after owner-approved product scope, published Creator Hub identifiers, rights-cleared assets and instrumentation exist.

### P2 — Vault structure and metadata

1. Run full path-qualified wiki-link, alias, embed, heading/block reference, local Markdown destination, attachment and frontmatter checks against the same complete tree.
2. Resolve legacy stubs only after incoming wiki links, Markdown links, embeds, external references and sync behavior are verified.
3. Compare the complete nested mirror against root after line-ending normalization and content-aware diff; classify unique additions, stale versions and exact duplicates before disposition.
4. Review all `Untitled` and underscore-era files as compatibility/provenance records, not by filename heuristic.
5. Apply metadata templates by document type. Do not bulk-add frontmatter to indexes, code, data catalogs or immutable evidence snapshots without a schema decision.

## Initial cleanup executed

**Merged:** [PR #86](https://github.com/enginejank-arch/obsidian-afterlife/pull/86) — squash commit `95c1df13b9f37199d96ed967f1d930af22b8f7a9`.

- Replaced the long Architecture landing-page inventory with a short canonical reading route, architecture foundations, evidence archive pointers and explicit authority/change rules. All 26 wiki-link targets in the revised index resolve against the branch tree.
- Removed `AFTERLIFE_-_Repository_Review_and_Continuation_Plan_2026-12-26.md` after confirming it had the same blob SHA and byte-identical content as the retained hyphenated historical file. Updated the historical snapshot index; the only explicit wiki-link to the deleted path was removed. Historical audit mentions remain as dated provenance.
- Condensed the retained 1,261-line `AFTERLIFE - Repository Review and Continuation Plan 2026-12-26.md` from 105,269 bytes to a 4,532-byte archive pointer with current successor links and only the enduring historical findings. Its previous full version remains in Git history. This removes obsolete chronological status and stale work-order repetition while retaining the path for backlinks.
- No source modules, unique legacy source documents or compatibility stubs were deleted.
- Files: `Architecture/README - Architecture.md`; `Architecture/Root-Level Historical Snapshot Index.md`.
- Simplified `Research/00 - Deep Research Navigation.md` from 10,703 bytes to 4,116 bytes by removing repeated wave narration while retaining evidence, authority, full-inventory and legacy-archive routes.
- Revalidated official Roblox Creator Hub guidance on 27 December: RFY first-session and longer-horizon cohort semantics, per-key DataStore retry ordering/unknown write outcomes, and secure teleport payload boundaries. The market research delta now records these current source semantics.
- Corrected the Monster in the Mansion comparator status to Unknown/unverified: Roblox's September preview and November preview give conflicting launch timing, and no confirmed public Roblox listing/PlaceId was established in this pass.
- Screened all 6,000 entries across six 1,000-entry visual/audio banks. Within each modality, three pairwise bank comparisons found zero exact normalized matches and zero pairs with trigram-Jaccard similarity ≥0.80. This is a text-similarity filter only; semantic review remains open and all six banks are retained.

## First source-to-contract spot findings

These are static observations at the recorded source commit, not reproduced runtime failures:

- `MatchPlaceBootstrap.server.lua` (blob `940c33e5…`) constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService, then starts profile/monetization/arrival. It does not construct or start MatchRuntimeService, MatchService, MapLoader, ObjectiveService or RewardService. Match runtime composition is therefore a release-blocking integration gap.
- `PlayerDataService.lua` (blob `dfcac69d…`) persists SessionLock as JobId + ExpiresAt. A local heartbeat generation fences local tasks only; owned writes, renewal and release compare JobId, not a per-acquisition token. `RenewSession` does not reject an expired ExpiresAt, and `LoadProfile`/owned-write paths capture `now` before the UpdateAsync/retry path. `RenewSession` can renew an expired lock while the JobId still matches; same-process stale-acquisition fencing and expiry-at-mutation-time are not established.
- `WaitingRoomServer.lua` (blob `51a6fb9f…`) schedules `FinalizeVote(lobbyId)` after a delay; `MapVoteService.lua` (blob `9aaa33c2…`) stores one mutable vote state per LobbyId and has no VoteId/generation argument. `FinalizeVote` checks the current state's `EndsAt`, so an old callback cannot finalize a replacement vote early; it can invoke finalization only after that replacement is already expired. This is P2 generation-isolation hardening, not a reproduced premature-finalization defect.
- `RewardService.lua` (blob `d472f88f…`) requires an injected RewardPolicy and delegates to `GrantRewardTransaction`; the path remains tied to a loaded owned profile session. No durable result/grant/return aggregate is composed in MatchPlace.
- `MatchRuntimeService.lua` (blob `dd8a1c8c…`) handles PlayerRemoving only after `_started`; a roster member leaving while profiles are still loading can leave the match waiting without an explicit pre-start roster-loss transition.

Preserve these findings as one concise set of actionable engineering lessons with regression tests; do not duplicate the same error narrative across multiple handoffs.

**Audit correction — SA-086:** the earlier P1 claim that an old map-vote callback could finalize a replacement vote early was inaccurate. `FinalizeVote` checks the current state's `EndsAt`; the old callback can only invoke finalization after the replacement is already expired. The issue is P2 strict-generation isolation/source-contract mismatch, not a reproduced premature-finalization defect. The API inventory, vault-wide workboard, traceability matrix, dashboard, research continuation and lesson record were corrected accordingly.

## Deletion gate

No file is deleted until all are true:
1. Its unique content has been classified as redundant, superseded or no longer useful.
2. The canonical destination contains any still-useful decision, invariant or evidence.
3. Incoming wiki links, aliases, Markdown links, embeds, attachments and external references have been checked.
4. Relevant indexes, collision registers, import manifests and workboards are updated.
5. A post-change link/path scan passes.
6. The change is isolated on a reviewable branch and recorded in the PR.

## Current blockers and next exact actions

- **Mirror:** full 357-pair normalized comparison and inbound-link analysis are outstanding.
- **Underscore snapshots:** exact duplicate mapping is recorded in prior work, but complete inbound-link review is outstanding.
- **Compatibility stubs:** do not remove while backlinks/external references remain possible.
- **Research:** first text-level deduplication screen completed across all six 1,000-entry banks (3,000 visual entries, 3,000 audio entries; zero exact normalized matches and zero ≥0.80 trigram-Jaccard pairs within each modality). Semantic review, source freshness and claim-level evidence audit remain open.
- **Engineering:** source/contract dependency matrix and runtime verification are incomplete; Studio/live test evidence is unavailable in this audit environment.

Next: validate the rewritten Architecture index links; then inventory active authority conflicts and source/contract gaps before any bulk archival or deletion.


## Wave 127 — work-order refresh

The work order's earlier cleanup snapshot is historical. Current verified work is tracked in the Vault-Wide Review Workboard and the two per-file disposition ledgers. Recent completed steps:
- Root-level 18-file path classification.
- 55 Research compatibility aliases, 18 Architecture aliases, 40 asset-pack aliases, five API aliases and three Project 001 legacy paths dispositioned as preserved compatibility records.
- Research Library Index now includes all 95 substantive direct-child records; 55 legacy aliases remain crosswalked.
- Generated Asset Packs index corrected to 99 Markdown files, 56 pack documents, 40 stubs and three navigation/index docs; 38 SVG concept files remain non-production assets.
- Complete Architecture direct-child Markdown inventory created (83 records at generation snapshot).
- Lesson registry repaired to 33 unique IDs with no duplicate heading IDs.
- Current Markdown ledger: 917 rows, 215 bounded-reviewed / 702 not reviewed. Non-Markdown ledger: 106 rows, 9 bounded-reviewed / 38 path-reference-only / 59 not reviewed.

**Still open:** normalized 357-pair mirror comparison; complete 917-file wiki/Markdown/anchor/block/embed/attachment validation; remaining 702 Markdown reviews; 57 source-code files; full YAML parsing/schema/reference validation; per-file SVG visual/rights review; source-to-contract traceability and runtime verification; live Obsidian export/sync verification.

The old "next validate the rewritten Architecture index links" task is partially superseded by the new Architecture Record Inventory and Navigation. File-level path coverage is improved, but full link target and semantic validation remains open.


## Final owner approval status — 27 December 2026

The canonical owner register's final approval commit is fe043ed289061c72db05f0d3275eed66f3290dfb (repository owner enginejank-arch). It records **0 Pending / 64 Approved / 0 Rejected**. OD-060, OD-061 and OD-062 are approved as detailed in the owner register and OD-060–OD-062 Vault Migration Report; OD-063/064 remain approved. Earlier 62/2 counts in this record are historical snapshots and are superseded. Source implementation, verification and release gates remain separate.
