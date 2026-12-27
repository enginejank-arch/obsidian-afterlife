# Development Portfolio and Project Dashboard

> **Portfolio source of truth:** [[00 - Vault Home]] · [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]]  
> **Project 001:** Ruined Season · [[Games/Project 001 - Ruined Season/README - Project 001]]  
> **Last structural review:** 2026-12-27

## 1. Portfolio identity

The development portfolio is an expandable game-development portfolio and canonical knowledge source. The official name of Project 001 is **Ruined Season** (formerly Afterlife). The portfolio can contain indefinitely many games and shared systems.

- **Project 001 / Goal 001:** Ruined Season (formerly Afterlife).
- **Additional games:** none registered yet.
- **Shared systems:** registry established; promotion and per-game adoption are deliberate, versioned steps.
- **Knowledge vault:** `enginejank-arch/obsidian-afterlife`.
- **Project 001 canonical source:** [[Games/Project 001 - Ruined Season/Source Code/README]].

## 2. Project 001 — Ruined Season game identity

Ruined Season (formerly Afterlife) is a Roblox asymmetric multiplayer survival-horror game. V1 contains five dedicated map/Threat combinations across two mechanically distinct pillars:
- **Monster survival:** The Hollow Forest/Warden, Rookery Fairgrounds/Bellman and Ashglass Foundry/Breaker.
- **Disaster survival:** The Forgotten Valley/Tempest and Cinderline Ridge/Wildfire.
Every map must support a match starting with one Survivor and one human-controlled Threat Controller; OD-060 also requires scale-up to larger player populations, with maximum population and role distribution still to be specified.

The shared experience emphasizes teamwork, readable counterplay, resource management, shelter/crafting, suspense and replayability. Exact player counts, match policies and win conditions are governed by current game specifications and owner decisions.

## 3. Truth and implementation status

<mark>V1 is not a functional, operational or monetized release.</mark>

The 2026-12-26 source review and continuation record identify significant gaps, including:
- Incomplete MatchPlace gameplay composition.
- Missing or incomplete inventory, resource, crafting, shelter, combat, survivor-state, threat, results and return-flow implementation.
- Missing client/shared source tree and client HUD.
- Missing authored map templates/assets and incomplete map/catalog alignment.
- Unresolved persistence, reward, transfer and individual-escape implementation.
- Zero PlaceId sentinels and empty monetization catalogs in the reviewed source baseline.
- Prototypes and design documents exist, but do not establish production integration or runtime verification.

The vault source folder contains runtime code and a separate prototype library. Prototype code is not included in Roblox runtime mappings unless deliberately promoted and integrated. The former enginejank-arch/Afterlife repository is an imported snapshot/export target, not the authority.

**Do not report a feature as implemented, tested, operational or monetized without current vault source/runtime evidence.** Refresh the source audit before making a new implementation-status claim.

## 4. Vault organization and integrity

**Current status:** the root-level vault representation is the current working authority, as directed by the owner. The nested `obsidian-afterlife/` copy is preserved as a non-authoritative historical mirror. At the 26 December inventory snapshot, all 357 file pairs had row-level dispositions; current main still has 357/357 path counterparts, 3 raw-identical and 354 raw-different pairs. All 357 nested blobs are unchanged, but 123 root counterparts have changed since that snapshot (234 unchanged), so the 123 current root-side deltas require refreshed semantic review. The 39 API Contracts rows have since been revalidated; 84 changed root rows remain. No mirror content is deleted, moved or overwritten. The full vault audit remains open for anchor/block/embed/attachment/metadata/asset-rights validation, semantic review, local Obsidian inventory and sync verification. At `cfc301765c2046011e96d36a306b93ce455be417`, the tracked tree contained 1,020 blobs: 663 root-level and 357 nested-mirror files, plus 26 nested directory entries. The tracked inventory snapshot `bd8960057dc9262d8dc0d8453eda94e471ecba26` contains 1,031 blobs: 674 root-level and 357 nested-mirror files; root Markdown count is 576. All 357 mirror file paths have root counterparts (3 exact blob matches; 354 different blobs). See [[Architecture/2026-12-27 Vault Organization Closure Audit]], the current continuation note and [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]].

- **Source authority:** canonical Ruined Season runtime and prototype code lives inside [[Games/Project 001 - Ruined Season/Source Code/README]]. The external `enginejank-arch/Afterlife` repository is the historical import baseline, not the current code authority.
- **Portfolio boundary:** Ruined Season owns its game-specific requirements and implementation. Development Intelligence owns cross-project methods, lessons and patterns. Future games must adopt, adapt or decline each candidate rather than inherit Ruined Season's design by default.
- **Research integrity:** all 98 root Research Markdown paths have document-level entries in the Research disposition ledger. Claim-level fact checks, freshness, concept-level uniqueness and full semantic review remain separate work.
- **Navigation integrity:** prior targeted checks passed, but they are not a substitute for a full recursive scan of current root Markdown, embeds, frontmatter, assets and aliases.
- **Local-vault boundary:** the connected local Obsidian application, untracked files, `.obsidian` configuration, canvases and attachment inventory are not established by the GitHub-backed tree alone.

Earlier inventory and scan figures in subsections 4.1 and 4.7 are dated historical snapshots. Use subsection 4.9 for the latest verified inventory.
## Implementation evidence
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] tracks current runtime source presence, missing systems, architecture gaps and release gates.
- [[Development Intelligence/Deep Research - Ruined Season Project Audit]] records the static engineering and current platform-documentation review.

## 5. Project 001 development order

1. **P0 — source and architecture truth:** maintain the source-to-contract register; resolve owner decisions; establish exact system ownership and constructor dependencies.
2. **P0 — multiplayer lifecycle:** lobby, match transfer, arrival admission, persistence ownership, recovery and shutdown.
3. **P0 — gameplay transaction foundations:** trusted interactions, inventory/resource transactions, crafting and shelter atomicity.
4. **P0 — complete match composition:** threat/combat/survivor state, objectives, map runtime and readiness gates.
5. **P0 — outcomes and continuity:** individual escape, immutable results, durable rewards, return transfer and recovery.
6. **P1 — client experience:** shared/client source structure, HUD, screen state, input and accessibility.
7. **P1 — authored content:** versioned map manifests, templates, map assets, resource/recipe/shelter/threat catalogs.
8. **P1 — economy and operations:** real catalog IDs, receipt handling, fair monetization, analytics, privacy and incident operations.
9. **Release gates:** automated/static checks, Roblox Studio integration, multiplayer playtests, operational drills and explicit release approval.

Priority order is a planning framework; current blockers and owner approvals remain in the linked decision register and latest reconciliation.

## 5. Portfolio expansion order

For each future game:
1. Register the project ID and create its project home.
2. Define its unique game vision and scope.
3. Identify shared-system candidates.
4. Adopt/configure/extend/decline each relevant shared system with pinned versions.
5. Create a separate source repository or clearly defined source boundary.
6. Establish game-specific acceptance, testing and release gates.

Do not delay Project 001 by inventing future games, and do not constrain future games to Project 001's architecture where the reuse case is not proven.

## 6. Canonical navigation

- [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] — binding naming, provenance, reusable-knowledge and migration rules.

- [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]]
- [[Development Intelligence/Portfolio Knowledge Map]]
- [[Games/README - Game Portfolio]]
- [[Shared Systems/README - Shared Systems Registry]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]]
- [[Development Intelligence/Creative Production and Code Index]]
- [[Research/00 - Deep Research Navigation]]

## Vault-wide review

- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] tracks the multi-lens review of all vault domains, remaining per-document dispositions and live-Obsidian completion gates.
- Repository status and live Obsidian synchronization are separate facts. Current Git-tracked inventory is not a certification of local settings, attachments, canvases or untracked content.

## 7. Governance

**Official identity:** Ruined Season. **Portfolio knowledge domain:** Pure Obsidian Vault Intelligence Memory. The canonicalization register is [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]]; the dated index-integrity audit is [[Development Intelligence/2026-12-26 Pure Obsidian Vault Intelligence Memory Vault Index Coverage and Integrity Audit]]. Former Afterlife Core material, including code and systems, must be assessed for transfer and preserved with provenance under the policy above. The game-specific source and requirements remain Ruined Season-scoped.

Preserve [[Always follow this rule no matter what]]. Owner approval remains required for changes to master rules, scope, unresolved policy decisions and production promotion. Research and assistant-generated proposals are not approvals.


## Ruined Season V1 implementation status — 26 December 2026

**V1 is not functional, operational or monetized.** The latest read-only source audit confirms:
- PlaceId sentinels remain zero and the monetization catalogs remain empty.
- MatchPlaceBootstrap does not compose MatchRuntimeService or the full gameplay graph.
- Profile leases lack unique token/generation fencing and per-user serialized mutation ordering.
- RewardService has no immutable-result input or durable per-player grant-delivery ledger and depends on missing RewardPolicy.
- ObjectiveService lacks a trusted interaction-proof envelope, deterministic dependency-failure propagation and per-player escape state.
- MapLoader lacks MapVersion/manifest-hash provenance and deep marker validation.
- Map voting lacks VoteId generation; the current EndsAt guard prevents early finalization by an old timer, but strict generation isolation remains absent. Zero votes leave MapId unset.
- Production src/client and src/shared layers, HUD, authored runtime map assets and complete gameplay domains remain missing. Existing prototype UI files do not satisfy those gates.

Continue from [[Architecture/2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]] and [[2026-12-26 Ruined Season V1 Blocking Gate Reconciliation P0-H P0-I]]. Source remains read-only; no tests, Studio execution, playtesting or deployment.


Canonical P0-B/P0-E continuation: [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].


## Vault integrity update
- The five original `Untitled` Project 001 documents are preserved under [[Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents]] with descriptive filenames; old paths are navigation stubs.
- Historical larger-population proposals (5–9 and 8–12) remain unapproved under OD-060. OD-064 now approves one Survivor + one human controller as the minimum supported match start on every V1 map.
- Historical duplicate-cleanup record: an earlier organization pass removed 61 redundant Lua/Luau copies. That cleanup did not make an external repository authoritative. Current canonical code lives in [[Games/Project 001 - Ruined Season/Source Code/README]] inside this vault; `enginejank-arch/Afterlife` is the historical import baseline. The 36 prototype modules remain isolated under `prototypes/` and are not runtime-integrated.
- See [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]] for filing, authority and redundancy rules.


## Wave 5 Research disposition

All 94 current Research Markdown documents have document-level dispositions in [[Research/Pure Obsidian Vault Intelligence Memory Research Corpus Document Disposition Ledger]] (92 pre-existing documents plus the two Wave 5 review artifacts). This does not complete claim-level evidence verification or the full-vault semantic audit.


## Wave 6 architecture ownership reconciliation

SA-029 and SA-030 corrected the remaining stale RewardService-calculates-rewards wording in the broad Match Gameplay Integration contract and Inventory/Progression ownership table. Current target: RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization; MatchResultsRepository persists the immutable result aggregate and grant/return ledgers; RewardService delivers persisted grant obligations through PlayerDataService. No reward amounts, eligibility thresholds, or pending owner decisions were changed. See [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]] and [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]].


## Wave 7 API contract organization

The API Contracts folder contains 41 canonical contract/addendum documents, four moved compatibility stubs and one index. The index has 41 unique canonical links with zero missing or unindexed canonical targets. [[API Contracts/Ruined Season API Contract Inventory and Reconciliation Ledger]] records the document-level scope and remaining exact tuple/source crosswalk. SA-031 corrected stale WaitingRoomBootstrap and WaitingRoomServer dependency headers. No implementation or approval status changed.


## Wave 8 inventory transaction reconciliation

SA-032 corrected the stale five-argument inventory transaction sketch to the canonical seven-argument envelope and added ShelterService's exact BuildableKit consumption call. ResourceService and CraftingService consumer tuples were cross-checked. This is contract/documentation alignment only; runtime call-site verification and the full API crosswalk remain open.


## Wave 9 profile and shutdown ownership

SA-033 clarifies that PlayerProfileSessionService.BeginShutdown is a participant-local hook, while ShutdownCoordinator owns global shutdown order and PlayerDataService performs exact lease-token release after queue drain. The ProfileSessionService constructor alias and source call sites still require verification; no source changes or operational claims were made.


## Wave 10 — ObsidianMultiSync snapshot reconciliation

The current GitHub tree contains 724 paths (648 Markdown/76 SVG): a 367-file canonical root (including nine root-level underscore aliases and the Wave 10 reconciliation note) plus a 357-file nested `obsidian-afterlife/` mirror. Five representative nested files normalize to exact canonical content after CRLF/LF normalization; full mirror equivalence is not certified. Seven root-level underscore files exactly match canonical counterparts; the root dashboard is stale; the root master-rule file carried two extra truncated lines, now restored verbatim to the canonical master rules.

Historical Wave 10 status — superseded by the owner-confirmed root authority and the completed 357-pair disposition recorded in [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]]. No files were deleted, renamed or merged. The local Obsidian app state and full sync completeness remain unverified. See [[Architecture/Pure Obsidian Vault Intelligence Memory ObsidianMultiSync Snapshot Reconciliation]].


**Historical post-merge link warning:** targeted Wave 10/11 samples found ambiguous basename links while root/mirror authority was unresolved. This warning is a dated snapshot, not the current authority decision. The owner has since confirmed the root-level vault representation as canonical; the nested mirror remains preserved and non-authoritative. A fresh complete root scan is still required.


## Wave 11 Research source verification

The 94-document Research disposition gate is complete at document level. Wave 11 checked seven high-impact Roblox/retention/benchmark sources and corrected the Replay 130M DAU / 90B hours time window to **as of 30 Sep 2026**, distinguishing it from Q3 average DAUs of 138M and Q3 hours of 34B. The separate Replay search-analysis window and GameAnalytics denominator boundaries are recorded in [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research Source Verification Delta Wave 11]]. Claim-level verification across the rest of the Research corpus remains open (SA-036).


## 8. Latest vault-authoritative migration and verification

At vault main head `9d594278439859298fc112b21a2cdcf85a0f10d9`:
- The Obsidian vault is the single source of truth; GitHub main is the designated synchronization/version-control channel.
- Ruined Season has a canonical project home, specification index, decisions/adoption registers, source-code home and implementation traceability/release-readiness matrix.
- Its canonical vault source folder holds 57 Lua/Luau files: 21 runtime modules and 36 prototypes, plus three JSON files and support documentation.
- The current 60-row code/JSON source manifest has zero missing files and zero hash mismatches against the inspected vault tree. All three JSON files parse.
- Current Ruined Season code uses renamed project identifiers and project mappings. Persisted DataStore names and a temporary map-folder fallback remain as documented compatibility exceptions.
- Development Intelligence now has a portfolio home, decision ledger, transferability/lessons library, future-game opportunity bank, reusable implementation-pattern catalog, project deep-research audit and migration workboard.
- A targeted 19-page navigation check found no broken wiki-link targets. A full 673-Markdown root scan remains open.

Historical snapshot counts in Section 4 are preserved as dated audit history. Current root/nested inventory and remaining reconciliation gates are recorded in [[Architecture/Portfolio Organization and Migration Workboard]] and [[Architecture/Pure Obsidian Vault Intelligence Memory ObsidianMultiSync Snapshot Reconciliation]].

## 4.1 Current vault integrity and organization snapshot

At vault main head `04638004214baf5e7d3f828cd7d43f6ee0de7580` before the next dashboard/workboard commits:
- 810 tracked paths total: 674 Markdown, 76 SVG, 60 other.
- Root current working representation: 453 files (355 Markdown, 38 SVG, 60 other).
- Nested `obsidian-afterlife/` snapshot: 357 files (319 Markdown, 38 SVG); all nested paths have root counterparts.
- Raw blob pairs: 3 exact, 354 different. A representative normalized sample is mixed: some are line-ending-only, while Vault Home, overview/design indexes and selected project records contain substantive differences.
- Root remains the canonical current representation; nested content is preserved and not bulk-overwritten or deleted. Pairwise reconciliation remains open.
- The current external research additions are [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]] and [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]]. They improve platform/competitor evidence, but do not establish Ruined Season demand, retention or player preference.
- Current research links are maintained in [[Research/00 - Deep Research Navigation]] and [[Research/00 - Research Authority and Evidence Map]].

**Validation boundary:** these counts are Git-tracked vault representation counts. Untracked local Obsidian files/settings/attachments remain uninspected. A complete root link/embed/metadata scan is still open.




## 4.7 Historical canonical-root snapshot — 26 December 2026

At vault main head 5c5b6b3221ab35df4fef177e46cfd26599bd2d60:
- **825 tracked paths:** 689 Markdown, 76 SVG, 60 other.
- Root: 468 files (370 Markdown, 38 SVG, 60 other); nested historical mirror: 357 files (319 Markdown, 38 SVG).
- All nested paths have root counterparts; raw blob comparison is 3 identical / 354 different. The normalized sample is mixed, so the nested copy remains preserved, non-authoritative and untouched.
- Project 001: 83 files / 23 Markdown, including its Subject Authority Crosswalk and local Design, Architecture, API Contracts, Research, Production and Source Code indexes.
- Source Code: 57 Lua/Luau files (21 runtime, 36 prototypes), 3 JSON and 9 support/documentation files. 60 manifest rows; zero missing or hash mismatch; all three JSON parse.
- Research: 98 Markdown paths, 96 substantive notes plus two compatibility stubs. All 98 have ledger references.
- Development Intelligence: 4 owner-approved portfolio decisions, 25 lessons, 10 implementation-pattern records. Project 001 OD-001 through OD-060 remains 60 Pending / 0 Approved / 0 Rejected.
- Targeted navigation checks: 42 page-check passes / 772 wiki-link occurrences / zero unresolved. Full vault scan remains open.

The root remains canonical by owner direction. The owner has clarified that GitHub main is direct access to the tracked Obsidian vault contents. The nested mirror remains historical and non-authoritative. Repository-tracked files are the scope of this inventory; application-local settings and external files not stored in the vault repository are outside that tracked-tree inventory.


## 4.8 Pre-archive vault-tree verification — 26 December 2026

**Measured from vault `main` immediately before this update:** `4b4edfc43f1bebf2a3dcaaea73f18f37d766f7be`. This wave changes documentation only and does not add or remove paths.

| Surface | Verified inventory |
|---|---:|
| Total tracked paths | 825 |
| Markdown | 689 |
| SVG | 76 |
| Other tracked files | 60 |
| Root working representation | 468 files: 370 Markdown, 38 SVG, 60 other |
| Nested historical mirror | 357 files: 319 Markdown, 38 SVG |
| Ruined Season Project 001 folder | 83 files, 23 Markdown |
| Project 001 Source Code folder | 69 files |
| Project 001 executable/prototype source | 57 Lua/Luau: 38 `.lua`, 19 `.luau` |
| Project 001 JSON metadata | 3 |
| Project 001 source support/documentation | 9 |
| Research Markdown paths | 98 |

**Mirror relationship:** all 357 nested paths have root-level counterparts. Raw blob comparison shows 3 identical pairs and 354 different pairs. This is not a semantic comparison: line endings, formatting and substantive divergence may all contribute. No nested content was deleted, overwritten or promoted in this pass.

**Source verification:** the 60-row manifest (57 Lua/Luau plus three JSON files) was previously checked against the current vault tree with zero missing entries and zero hash mismatches; all three JSON files parsed. The manifest is the source integrity record. No new code was changed in this wave.

**Portfolio knowledge records:** Development Intelligence contains 4 owner-approved portfolio decisions, 10 reusable implementation-pattern records and 26 lessons after this wave. Project 001's separate owner decision register currently contains 64 decisions: 62 Pending, 2 Approved (OD-063/OD-064) and 0 Rejected.

**Navigation evidence:** the previous targeted validation recorded 42 page-check passes across 772 wiki-link occurrences with zero unresolved targets. This remains targeted evidence, not a full current-vault recursive scan.

**Still open:** refreshed semantic comparison of the 123 root-side counterparts changed since the 26 December inventory snapshot (234 pairs remain unchanged); full root-wide Markdown link, wiki-link, embed, alias, frontmatter and asset validation; local Obsidian/untracked-content inventory; Luau linting and tests; Studio integration, multiplayer playtests, telemetry, release and deployment verification.

## 4.9 Current vault-tree verification — 26 December 2026 (after historical research restoration)

**Verified after importing the 52 source-linked historical research notes and creating the archive index.**

| Surface | Current verified inventory |
|---|---:|
| Total tracked paths | 879 |
| Markdown | 743 |
| SVG | 76 |
| Other tracked files | 60 |
| Root working representation | 522 files: 424 Markdown, 38 SVG, 60 other |
| Nested historical mirror | 357 files: 319 Markdown, 38 SVG |
| Ruined Season Project 001 folder | 83 files, 23 Markdown |
| Project 001 Source Code folder | 69 files |
| Project 001 executable/prototype source | 57 Lua/Luau: 38 `.lua`, 19 `.luau` |
| Project 001 JSON metadata | 3 |
| Project 001 support/documentation files | 9 |
| Research Markdown paths | 152: 98 current-corpus records, 52 historical archive notes, two archive index/crosswalk pages |

### Research archive integrity

The 52 notes referenced by the imported source README are preserved under [[Research/Legacy Source Archive/README - Legacy Source Research Archive]]. At initial import, 52/52 blob hashes matched the historical source commit `c3ead1ce57277879550c4d96e1f05c16aef8cee3`. One note's internal links were then changed to in-vault archive paths; this is a deliberate navigation edit, not a research-content rewrite. No other historical source files were added.

### Navigation audit

A full path-level scan covered the 370 pre-archive root Markdown documents and 2,420 Obsidian wiki-link occurrences. It found one ambiguous legacy basename link and 52 unresolved local Markdown references in the imported source README. The 52 referenced notes have now been archived in-vault and the README links redirected. The legacy landing page now explicitly targets its own previous specification index. The 52 archive notes plus archive index were then checked separately; the one old cross-link was normalized. Post-write targeted validation at main head `73e9a459417c50d5059022b2fa83e677243e0a9a` covered 13 changed pages / 552 Obsidian wiki-link references / zero unresolved or ambiguous targets. The 53-page legacy archive was scanned separately (61 wiki-links and one local Markdown reference, all resolved). Across the complete canonical root, coverage consists of the 370 pre-archive Markdown pages plus all 53 archive pages (423 total); the 370-page scan originally found 52 missing research links and one ambiguous legacy index link, all repaired and rechecked. Path validation does not establish heading/block anchors, frontmatter, aliases, external URL availability, asset contents or local Obsidian state.

This scan checks path resolution for wiki-links, embeds and local Markdown links. It does not validate heading/block anchors, alias-resolution settings, YAML/frontmatter, external URL availability, attachment content or the local Obsidian application state.

### Preserved boundaries

- All 357 paths in the nested historical mirror remain present; raw hash comparison from the prior snapshot remains 3 identical / 354 different. No mirror file was deleted or overwritten.
- The 60-row source manifest remains the code/JSON integrity record; no code changed in this archival wave.
- Development Intelligence still contains 4 owner-approved portfolio decisions, 10 implementation patterns and 26 lessons. Project 001's owner decision register remains 60 Pending / 0 Approved / 0 Rejected.
- Local-only Obsidian state, `.obsidian`, untracked attachments and canvases remain uninspected.
- Luau lint/tests, Studio composition, multiplayer playtests, live telemetry, monetization verification, release and deployment remain unverified.


## Wave 22 — source truth and Roblox policy re-audit (26 December 2026)

- [[Development Intelligence/Deep Research - Ruined Season Project Audit]] now includes current-source verification for the MatchPlace, profile lease, result/reward, transfer, vote and objective boundaries.
- [[Research/Legacy Source Archive/README - Archive Disposition and Supersession Crosswalk]] maps the 52 historical source-research notes to current authorities without deleting or promoting the old material.
- Current Roblox chat, preset, content-maturity, receipt-registration and DataStore retry guidance is linked from the active Market and Platform Research Delta, section 14.
- No source implementation, owner decision, product, content rating or release status changed. See [[Architecture/Portfolio Organization and Migration Workboard]] Wave 22 for the full work record and remaining gates.


## Naming authority

- Current game: **Ruined Season**.
- General-purpose knowledge, reusable systems, shared tools, methods and cross-project research: **Pure Obsidian Vault Intelligence Memory**.
- The `Development Intelligence/` directory remains the stable folder location for this knowledge system; it does not override the canonical umbrella name.
- Current naming migration record: [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Naming and Terminology Migration Register]].


## Vault integrity review — Wave 13 — 26 December 2026

- [[Architecture/2026-12-26 Ruined Season Vault Integrity Review Wave 13]] records the current multi-lens review and findings SA-039–SA-045.
- Canonical executable source is inside the Obsidian vault under [[Games/Project 001 - Ruined Season/Source Code/README]]. The former enginejank-arch/Afterlife repository is historical import provenance / derived export only.
- Latest migration-register inventory: 1,015 tracked paths / 879 Markdown / 76 SVG / 60 other, including the preserved 357-path nested mirror. A fresh independent recursive inventory and full root link/embed scan remain open.
- The 62 owner decisions (OD-001–OD-062) remain pending. No runtime, Studio, test, playtest or release readiness is implied.


## Latest repository inventory and mirror reconciliation — 2026-12-26

Fresh recursive tree on `main` at `f29221fd1e958dcabccc05ae5328762af88bb6c8`: 1,018 blob files total; 661 root-level files and 357 nested mirror files. All 357 nested paths have root counterparts; 3 exact raw-blob matches and 354 raw-different pairs. The full path/size/blob-hash inventory and all pair dispositions are recorded in [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]].

**Historical snapshot interpretation (26 December):** all 354 raw-different pairs had a recorded content-level disposition; zero remained unclassified at that snapshot. Current main has 123 changed root counterparts queued for refreshed comparison. The 143 root compatibility stubs have independently verified canonical destinations, and historical nested content remains preserved. The split-scope Deep Research Navigation was rescued into a separate Ruined Season project route while retaining the portfolio-wide Development Intelligence route. Independent current-tree link checks resolve 37/37 project-navigation links, 13/13 project-index links and 48/48 portfolio-navigation links. Do not infer semantic divergence from raw hashes alone, and do not bulk-overwrite or delete. The nested mirror remains preserved and non-authoritative. This does not close the full vault audit: repository-wide link/embed validation, metadata and asset provenance, reusable-system transferability, owner-decision/V1 blocker refresh, and local Obsidian sync/native-state verification remain open. Live Obsidian settings, ignored/untracked attachments, canvases and local-only files remain unverified.


## Current navigation and generated-asset audit — 2026-12-26

The latest root README/index pass reviewed all 39 index documents and repaired 14 stale wiki-link occurrences across 9 files; affected indexes were rechecked with zero missing or ambiguous targets. The Generated Asset Packs subtree contains 54 canonical pack documents, 40 verified legacy compatibility stubs and 38 SVG concept-source files. All 38 SVGs are referenced exactly once by 13 animation pack notes; no other binary asset formats are tracked in that subtree. The SVGs are not imported Roblox clips or runtime-integrated assets. Full per-file provenance/rights, technical acceptance and metadata-scope normalization remain open. See [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] and [[Products/Generated Asset Packs/README - Generated Asset Packs]].


## Current verified continuation state — 27 December 2026

**Inventory verification baseline:** `81e95aeb773131d69812961e2b43a34a2efd4823` on `main`. The recursive tree is complete (`truncated=false`) and contains **1,019 tracked files**: 883 Markdown, 76 SVG and 60 other files. The canonical root contains **662 files** (564 Markdown, 38 SVG and 60 other); the preserved nested mirror contains **357 files** (319 Markdown and 38 SVG). The new canonical Ruined Season legacy-source index was added at commit `0142817073af`; subsequent audit updates do not alter the file inventory.

### Mirror disposition — still closed at the file-pair level

- All 357 nested file paths have root counterparts; zero missing.
- Three pairs are raw-blob identical; 354 are raw-different.
- At the 26 December inventory snapshot, all 354 raw-different pairs had recorded dispositions in [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]]: 180 normalized-text-identical, 5 strict ordered root supersets, 143 compatibility stubs with verified canonical destinations, 3 root-only authority corrections, 11 terminology/path migrations, 11 substantive root revisions and 1 split-scope divergence rescued into the Ruined Season research route.
- Preserve the nested mirror and all compatibility paths. No bulk merge, overwrite or deletion is authorized.

### Remaining vault-wide audit gates

1. Full recursive root scan for Obsidian links, Markdown destinations, embeds, aliases and attachment paths. Research and selected navigation domains have completed bounded scans; this does not certify the entire 563-document root corpus.
2. Per-document frontmatter/metadata conformance and duplicate/alias/backlink ledger.
3. Asset-by-asset binary existence, provenance, licensing, editable-source, import/runtime and approval verification. The 54 generated asset-pack documents and 38 SVG references are documentation/concept evidence, not proof of imported production assets.
4. Claim-level research verification, source freshness/denominator checks and semantic review of the six structurally verified 1,000-entry idea banks.
5. Complete API-contract caller/tuple/source crosswalk and current architecture reconciliation.
6. Reusable-system transferability and promotion review; Ruined Season-only requirements remain inside the project boundary.
7. Direct local Obsidian inventory for `.obsidian`, plugins, canvases, ignored/untracked files, attachments and sync exclusions. This remains unavailable from the repository tree alone.

**Owner-decision boundary:** the Ruined Season decision register remains 60 Pending / 0 Approved / 0 Rejected. No decision is inferred or changed.

**Execution boundary:** this refresh is repository-backed documentation and inventory work. It does not claim direct inspection of local Obsidian native state, runtime execution, tests, Studio verification, playtesting, deployment or release readiness.


## Vault-wide audit continuation — Wave 15 — 27 December 2026

The cross-domain index/authority pass inspected the Architecture, API Contracts, Game Design, Products, Code, Audio, Art, Research Authority and Development Intelligence indexes. The nine indexes contained 245 Obsidian wiki-link occurrences; a current recursive repository-tree path check found zero unresolved targets. This is a bounded path-existence check, not a full semantic, heading-anchor, embed, external-URL, attachment or live-Obsidian certification.

Finding SA-053 corrected the Ruined Season Game Design index to point directly to the canonical [[Development Intelligence/Portfolio Dashboard]] instead of routing through the preserved [[AFTERLIFE - Project Dashboard]] compatibility stub. The stub remains intact.

The review workboard remains the detailed execution authority: [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]. Remaining gates include file-level semantic dispositions, API caller/tuple/source reconciliation, metadata conformance, full root-wide link/embed validation, asset provenance/lifecycle, research claim verification, reusable-system transferability and direct local Obsidian state/sync evidence. No owner decisions or implementation/release states were changed.


## API contract inventory checkpoint — Wave 16 — 27 December 2026

Finding SA-054 corrected the API Contracts inventory arithmetic: 48 Markdown paths comprise 41 canonical service contracts/addenda, one canonical inventory ledger, five preserved compatibility stubs and one index. A bounded source/contract sample confirmed that MatchRecordRepository extraction and the immutable result/reward/return aggregate remain proposed, not implemented. The current MatchBackend and RewardService source gaps are recorded in their source-reconciliation documents and remain subject to owner approval. The full 41-document caller/tuple/source crosswalk remains open; see [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]].


## Art and audio review checkpoint — Wave 17 — 27 December 2026

Wave 17 corrected two legacy navigation routes and clarified audio source authority. The Code Audio index now points directly to the canonical Ruined Season audio prototype review; the Art model catalog now points to current Ruined Season architecture handoffs. The canonical audio review distinguishes the historical external AFTERLIFE controller from the current vault-side RuinedSeasonAudioController prototype and records additional static blockers. The 28 audio modules remain prototypes, not runtime-integrated code; sound IDs remain placeholders. Model sheets remain written proposals, not binary or approved assets. See [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] for findings SA-055–SA-057.


## Wave 18 — API contract/source crosswalk — 27 December 2026

The 41 canonical API contract/addendum documents and the 21 runtime Lua/Luau files (19 service modules plus two place bootstraps) were enumerated and statically cross-checked. Findings SA-058–SA-065 are recorded in the [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]].

Key results: the accessible Obsidian Library snapshot contains 12 file artifacts and is not a complete mirror of the 1,019-file GitHub tree; the canonical name differs between the Library's Ruin Season decision and the current Ruined Season context; MapVoteService signatures, MatchCoordinator acceptance tuples, readiness-policy approval status and arrival TransferId identity do not align across contract/source; MatchRuntimeService, trusted interaction and coordinated shutdown are not integrated. MatchBackend still directly owns legacy transfer persistence and RewardService still follows the mutable-snapshot flow. No runtime code or owner decision was changed. The API matrix, local Obsidian inspection and full-vault reconciliation remain open.


Wave 18 follow-on: SA-066 identifies a P0 PlayerDataService source gap. Durable profile ownership currently uses JobId + ExpiresAt without LeaseToken/LeaseGeneration; operations are not serialized through a per-UserId FIFO queue; grant/purchase idempotency does not consistently compare canonical payload fingerprints; and local release state is cleared even when durable release fails. The contract already specifies the safer target protocol, but migration requires an old-writer compatibility barrier and explicit owner-approved parameters. No source changes were made.


## Wave 19 — Design, Products and asset lifecycle — 27 December 2026

The current design and product documents consistently separate proposals from approved implementation, paid products, uploaded assets and runtime integration. Inventory verification found 8 visual + 4 audio feature packages, 11 Wave 2 written briefs, 54 canonical asset-pack documents, 40 preserved legacy stubs and 38 SVG animation concept-source files. No production client/shared tree, final meshes, recordings, imported Roblox assets or monetization approvals are established by these records.

SA-067 / SA-076 remain open: current design/product documents cite an approved Ruined Season Art Direction Bible, but the only tracked approved Bible is the historical AFTERLIFE v1.0; no current Ruined Season art-direction approval exists. SA-071 / SA-082 are corrected: the 5–9 and 8–12 / one-threat proposals remain historical alternatives, and OD-060 is Pending; no match structure is approved. SA-072 / SA-078 confirm Ruined Season as the current official title under the owner-directed naming policy and accepted DI-DEC-0002; older Library snapshots saying Ruin Season are historical. See [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]].


## Wave 20 — Research evidence spot-check — 27 December 2026

A targeted check of the research authority map, retention atlas, market delta and asymmetric-horror competitor study found no correction required in the sampled claims. Roblox's first-play cohort definitions and D1/D7/D30 maturity caveats, the D1/D2–7/D8–28 discovery signal windows, GameAnalytics' 2026 benchmark figures (10.3% / 1.6% / 0.5% median D1/D7/D30 for its large-game sample), and selected Forsaken / Violence District / Monster in the Mansion category examples matched cited sources. The research correctly states that Ruined Season-specific retention and experiment outcomes remain unknown. Full claim-to-source verification remains open; see the workboard.


## Wave 21 — Navigation/index path audit — 27 December 2026

A path-level wiki-link check covered 72 root navigation/authority documents. Current-facing indexes now have no unresolved wiki-link path targets in that sample. SA-070 corrected the Products authority map's stale animation registry route to the canonical Production/Animation registry. Ten unresolved references remain only in two historical audit/dashboard snapshots and were preserved rather than rewritten speculatively. Heading/block anchors, Markdown links, external URLs, embeds, all 564 root Markdown files and live Obsidian sync remain unverified. See the workboard.


## Wave 22 — vault authority and owner-decision reconciliation — 27 December 2026

The current root vault home and Project 001 README confirm the official title **Ruined Season**; older Library artifacts saying “Ruin Season” are a partial stale snapshot, preserved without overwrite (SA-072). The match-size / threat-count authority was contradictory: one design register promoted 8–12 / one threat as approved, while the Game Design README and Portfolio Dashboard explicitly leave both 5–9 and 8–12 unresolved. The cited “approved” multiplayer source is in the AFTERLIFE Legacy folder. The design register was corrected to remove the unsupported approval claim and OD-060 was added as Pending. Project 001 owner decisions now total 60 Pending / 0 Approved / 0 Rejected. No gameplay choice or implementation was approved. See the vault-wide workboard for SA-071–SA-072.


## Wave 23 — source-index and verification-pipeline check — 27 December 2026

SA-073 corrected the runtime source index: both Rojo mappings already use Ruined Season identifiers; only persistent AFTERLIFE DataStore keys and the temporary AfterlifeMaps fallback remain as compatibility exceptions. SA-074 records that the repository has no tracked test/spec/fixture paths and no GitHub Actions workflow files. JSON mapping and source-manifest checks do not prove Luau syntax or runtime correctness. A repeatable lint, unit, integration, fault-injection and Studio verification pipeline remains a release gate. No runtime source or test dependencies were added.


## Wave 24 — source integrity revalidation — 27 December 2026

The canonical post-rename Import Manifest was compared with the current recursive tree: **60/60 source/mapping/catalog hashes match, with zero missing paths or mismatches**. All three JSON files parse successfully. The historical import hash table remains separate from the current canonical hash table. No test/spec/fixture paths or GitHub Actions workflows are tracked; Luau syntax, automated behavior, Studio integration and multiplayer execution remain unverified. No code changed.


SA-075 corrected two unqualified links in the Design Reconciliation register that were ambiguous because the preserved nested mirror contains same-named notes. The five changed authority documents now pass a targeted 84-link path check with zero unresolved or ambiguous targets. This does not certify all 564 canonical-root Markdown documents.


## Wave 25 — reusable-intelligence preservation check — 27 December 2026

The PlayerDataService lease-fencing and MatchPlace composition findings are already represented in Development Intelligence as DI-IMP-0009 / DI-LESSON-0004 and DI-IMP-0010 / DI-LESSON-0007. Disconnected reward recovery is represented by DI-LESSON-0005. These entries retain Ruined Season provenance and distinguish proposed corrections from implemented behavior. No duplicate intelligence notes were added or promoted to shared runtime systems.


## Wave 26 — current authority, decision count and art-direction provenance — 27 December 2026

The owner-directed naming policy and accepted DI-DEC-0002 confirm **Ruined Season** as Project 001's official title; the accessible Library's “Ruin Season” records are older snapshots. OD-060 is now Pending, bringing the owner register to 60 Pending / 0 Approved / 0 Rejected. The V1 release gate and current governance summaries were refreshed.

SA-076 records that the only tracked approved Art Direction Bible is historical AFTERLIFE v1.0, not a current Ruined Season approval. The Art index, HUD design system, visual/audio research and related product briefs now qualify it as historical reference only. No current visual direction was approved. Full-vault scan and local Obsidian state/sync checks remain open.


Wave 26 art-authority follow-through: 25 current-facing Art/UI/Research/API/Product/Asset documents (including the Art index) now identify the AFTERLIFE v1.0 Bible as historical reference only. The remaining 61 search hits include preserved legacy/mirror history and search-index matches; current-root review found one additional current-facing asset pack (3D Environment Landmark Batch 005), which has now been corrected. No Ruined Season visual identity was approved.


## Wave 27 — targeted authority and UI navigation validation — 27 December 2026

Seven current authority documents passed 96/96 exact wiki-link path checks; seven architecture/project/research/product/client indexes passed 208/208; seven Art/UI/API/research documents passed 51/51 with exact or unique-basename resolution. Three stale HUD/UI links to old dashboard/knowledge-map names were corrected to the canonical Portfolio Dashboard and Portfolio Knowledge Map. Full-vault links, anchors, Markdown links, external URLs, embeds and attachments remain unverified.


## Wave 28 — portfolio and Project 001 navigation validation — 27 December 2026

Sixteen current indexes were checked against the canonical root tree: portfolio indexes 317/317 exact wiki-link targets; Project 001 subject indexes 96/96 exact targets. All 16 had top-level H1 titles. This is targeted path validation only; full-vault link/anchor/embed/attachment and local Obsidian checks remain open.


## Wave 29 — research authority navigation validation — 27 December 2026

Eight current research authority/navigation documents passed 149 wiki-link path checks: 137 exact canonical paths and 12 unique-basename resolutions, zero unresolved/ambiguous targets. Claim-level evidence, external source reachability and the complete Research corpus remain unverified.


## Wave 30 — product and production navigation validation — 27 December 2026

Eight current Art/Product/Production authority pages passed 145 wiki-link checks: 140 exact canonical paths, 5 unique-basename resolutions, zero unresolved/ambiguous targets. Asset binaries, rights, approvals, imports and runtime integration remain separate unverified gates.


## Wave 31 — source/API navigation validation — 27 December 2026

Eight source/API/traceability authority documents passed 79 wiki-link checks: 78 exact canonical paths, one unique-basename resolution, zero unresolved/ambiguous targets. Static navigation does not establish code syntax, behavior, integration or release readiness.


## Wave 32 — Development Intelligence navigation validation — 27 December 2026

Eight portfolio governance, reusable-pattern, transferability and template documents passed 123/123 exact wiki-link path checks with zero unresolved/ambiguous targets. Adoption suitability and evidence quality remain separate reviews.


## Wave 33 — platform authority clarification — 27 December 2026

The current Project 001 home declares **Platform: Roblox**, consistent with the canonical Roblox/Luau source and Rojo mappings. Older accessible Library brief/decision-log snapshots that say platform is undecided are stale historical records. Device support (OD-043), network topology, server deployment and performance budgets remain separate pending/verification items. No runtime configuration changed.


## Wave 34 — rights and attribution readiness

A recursive tracked-tree filename check found no LICENSE/COPYING/NOTICE/CREDITS/ATTRIBUTION/CONTRIBUTORS file in either canonical root or preserved nested mirror. This is an evidence gap, not a conclusion that content is unlicensed. Source authorship, third-party dependencies, asset creator/source, rights, prompts and derivative history remain to be documented before external distribution or monetization.


## Wave 35 — semantic audit navigation repair — 27 December 2026

The canonical semantic authority audit had eight unresolved wiki-link occurrences to seven obsolete destinations and one stale workboard alias. All were redirected to current portfolio, governance, research and project continuation authorities. The audit now passes 20/20 exact canonical wiki-link path checks.


## Wave 36 — match-structure authority reconciliation — 27 December 2026

The Portfolio Decision Ledger and Deep Research Project Audit were corrected: 5–9 and 8–12 / one-threat are both historical proposals; OD-060 remains Pending. RoleHistoryStore and P0-G now distinguish source-level 8–12 / one-threat constraints from approved design scope. The semantic audit's historical SA-010 is amended. Current owner count remains 60 Pending / 0 Approved / 0 Rejected. No gameplay choice or source code changed.


SA-082 follow-through: MultiplayerConfig and RoleService proposed contracts, plus the P0 Lobby source audit, now explicitly label 8–12 / preferred-10 / one-threat values as provisional source/design assumptions pending OD-060. No runtime constants were changed.


## Wave 37 — API contract title normalization — 27 December 2026

Twenty-nine canonical API contract titles were updated from AFTERLIFE to Ruined Season; RoleHistoryStore was already corrected earlier. Other canonical titles already used Ruined Season or neutral service names. All five compatibility stubs and legacy DataStore identifiers were preserved. No API behavior or source code changed.


## Wave 37 — Obsidian source-of-truth boundary correction — 27 December 2026

SA-083 withdraws the prior claim that GitHub-backed rename records conclusively establish the current Obsidian title. The accessible Obsidian Library's 00_VAULT_INDEX, Project Brief and RS decision log say **Ruin Season**, and RS-D003 leaves match structure and platform/technical decisions open. GitHub-backed root documents say **Ruined Season**, but the full live Obsidian rename policy and decision ledger are not available through the connected Library. OD-060 / the 60-Pending register is a GitHub-side audit addition, not verified as a canonical Obsidian decision. Do not treat the Library artifacts as stale or overwrite them. Resolve the authority conflict against the live Obsidian vault before further naming/decision propagation. No source-of-truth file was changed.


## Wave 38 — top-level navigation and structural metadata audit — 27 December 2026

The 19 top-level Markdown documents contained 328 wiki-link occurrences. Seventy-nine links in three historical records were ambiguous because the preserved nested mirror duplicated canonical filenames; those destinations were qualified to canonical-root paths. Revalidation: 118/118 links in the changed files resolve exactly; across the 19-document sample, 328/328 path targets now resolve. Forty-two Markdown links in this sample are external URLs; no local Markdown links were found. Structural observations: no YAML frontmatter in the 19 files, four intentionally unheaded checkpoint/rule documents, and one duplicate H1 title in a preserved alias/snapshot pair. Owner-authored rule files and historical snapshots were not altered. Full 564-note, anchor, embed, attachment and live Obsidian validation remain open.


SA-086: source review found a stale MapVote timer race. The delayed WaitingRoomServer callback finalizes by LobbyId only, so a late callback from a prior finalized vote can finalize a newly started vote early. The proposed contract already specifies VoteId/VoteRevision protection; source and caller do not implement it. A deterministic delayed-callback test and authorized code correction are required. No source code changed.


SA-088: three visual assets listed in the accessible Obsidian Library (two Ruin Season concepts and one unassigned HUD image) are not present as binary files in the GitHub tree. This is a sync/visibility gap, not proof of absence from the live vault. Preserve originals and verify attachment/sync rules, provenance and rights before any copy or derivative.

SA-089: the accessible Obsidian Library index reports no source-code or QA artifacts in its 12-file subset, while the GitHub export contains 21 runtime modules, 36 prototype modules and three JSON files. Treat this as an incomplete cross-system visibility boundary, not as authority for code changes. Inspect the full live vault's Source/Technical and QA folders before synchronizing or changing source.


## Wave 38 — mixed-scope material library remains deferred

A temporary move of the shared material/damage-state library was reverted after rechecking the Naming and Terminology Migration Register. The original AFTERLIFE path/title/content are restored, the temporary Ruined Season path is removed, and current references point back to the deferred mixed-scope record. No ownership classification was made.


## Wave 39 — naming migration follow-through — 27 December 2026

Canonical API contract titles and current Project 001 architecture/design/research titles were normalized to Ruined Season. Legacy compatibility stubs, source provenance and persistent AFTERLIFE DataStore identifiers remain unchanged. The mixed-scope material library remains deferred pending ownership classification. No runtime code or gameplay policy changed.


## Wave 40 — migrated architecture/research navigation validation

Nine terminology-migrated Project 001 architecture/design/research documents passed 18 wiki-link checks: 6 exact paths, 12 unique-basename resolutions and zero unresolved/ambiguous targets. Full-corpus links, anchors, external URLs and local Obsidian structures remain open.


## Wave 41 — API contract terminology cleanup

Eighteen current-facing API contract body phrases/taglines now use Ruined Season. Historical import repository references and persistent AFTERLIFE DataStore names / AfterlifeMaps path remain unchanged as compatibility identifiers. No API signatures, storage keys, schemas or runtime code changed.


## Wave 42 — architecture title and identifier normalization

Nineteen additional current Project 001 architecture/P0/P1/P2 reconciliation titles were normalized to Ruined Season. Current project wording and map-catalog links were corrected; the proposed remote folder name is now RuinedSeasonRemotes. Historical source repositories, persistent AFTERLIFE DataStore keys and the AfterlifeMaps source compatibility path remain unchanged. No runtime code or configuration changed.


## Wave 43 — animation naming consistency

The animation registry's fixed prefix is now RS (not the contradictory AL entry), aligned with the RS_ key pattern. The Cross-Platform Trend and Retention Evidence Refresh now uses Ruined Season project wording; three SVG concept-source labels were corrected. All 38 AF_V_ANIM source filenames remain preserved as legacy concept-source filenames, not runtime asset IDs. No upload or integration occurred.


## Wave 44 — art authority owner decisions

OD-061 now tracks Ruined Season art-direction authority; OD-062 tracks mixed-scope material library ownership. Both are Pending at that recorded review point. Subsequent owner approvals OD-063/OD-064 establish the five-map V1 content scope and the 1 Survivor + 1 controller minimum floor, bringing the current owner register to 62 Pending / 2 Approved / 0 Rejected. Neither approval adopts the legacy Art Direction Bible, classifies the material library or authorizes source/runtime implementation.


## Wave 45 — canonical API contract navigation validation

All 41 canonical API contract/addendum documents passed 57 wiki-link path checks: 1 exact path, 56 unique-basename resolutions, zero unresolved/ambiguous targets. Five compatibility stubs and the historical inventory alias were excluded. API semantics, anchors, Markdown links, external URLs and runtime behavior remain separate checks.


## Wave 46 — continuation report validation

The newly surfaced Deep Research Project Audit Continuation report was reviewed; incorrect SA-083 references were corrected to SA-058/SA-078. All seven wiki links resolve by exact canonical path. The report remains static/documentary evidence, not runtime or playtest validation.


## Architecture organization status — 27 December 2026

The Architecture folder index now links its current architecture authorities and vault-governance records, with 18 former AFTERLIFE paths routed through a dedicated compatibility index. The old paths remain preserved and are not current authority. See [[Architecture/Legacy Compatibility Index]] and [[Architecture/README - Architecture]].


## Design organization status — 27 December 2026

The root `Design/` folder now has its own index, separating the historical broad HUD proposal from the current Client Experience index and screen-state authorities. See [[Design/README - Design Index]].


## Domain navigation reconciliation — 27 December 2026

Art, Audio and Development Intelligence domain indexes now expose their current legacy redirects and governance records. The mixed-scope Art material library remains intentionally deferred pending owner classification.


## Historical root snapshots

- [[Architecture/Root-Level Historical Snapshot Index]] — legacy underscore-era root snapshots and current canonical successors.


## Current mirror delta — 27 December 2026

The current main tree at `078f4156367cb0b482ae4467dc980c869fe6053c` contains all 357 nested/root path counterparts. Raw equality remains 3 identical / 354 different. All nested blob hashes are unchanged from the 26 December inventory baseline; 123 root-side blobs changed and 234 remain unchanged. The 123 changed root rows require refreshed semantic-delta review; see the row-numbered queue in [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]]. Do not merge or overwrite the nested mirror.


## API Contracts mirror revalidation — 27 December 2026

All 47 raw-different API Contracts root/nested pairs were compared after project-name normalization. Thirty-three of 41 canonical contracts match after name normalization; six contain substantive current-root corrections aligned with OD-060/OD-061, source authority and stale MapVote callback findings; one has a minor wording difference and one a formatting-only difference. Four double-period paths and the former AFTERLIFE inventory path are compatibility stubs. Of the 123 root-side changes since the original snapshot, 39 API rows are now revalidated and 84 remain. See [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]].


---

## OD-063 / OD-064 latest Project 001 status — 27 December 2026

The current Project 001 V1 baseline is five dedicated map/threat combinations across two distinct survival pillars:
- Monster survival: Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker.
- Disaster survival: Forgotten Valley/Tempest, Cinderline Ridge/Wildfire.

Every map must support a match beginning with one Survivor and one human-controlled controller. All required objectives and counterplay must be viable for the one Survivor. Larger match populations, maximum Survivor count, role ratios and any additional simultaneous controller count remain Pending under OD-060.

**Current owner register:** 62 Pending / 2 Approved / 0 Rejected (64 decisions).

Canonical map scope: [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]. Canonical source/runtime gaps: [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]. The five map manifests are design-only; the lobby source now supports the approved two-player floor, but source map services still recognize only two maps. No runtime compliance or playtest result is implied.


## Obsidian authority and owner-decision update — 27 December 2026

The earlier SA-083 note recorded a limitation of the partial Library view available at that time. The current canonical Obsidian vault root has now been inspected through its designated vault synchronization repository, including [[00 - Vault Home]], [[Development Intelligence/Portfolio Decision Ledger]] and [[Development Intelligence/Official Project Rename and Development Intelligence Policy]]. These current root authorities confirm **Ruined Season** as Project 001's official title under DI-DEC-0002; the older partial Library artifacts using “Ruin Season” are incomplete historical snapshots, not a competing current authority.

Current Project 001 owner decision status is **62 Pending / 2 Approved / 0 Rejected**. OD-063 approves the five-map/two-pillar V1 content roster; OD-064 approves the one-Survivor/one-human-controller minimum start for all five maps. OD-060 remains pending for population beyond the minimum. This supersedes the earlier audit statements that no gameplay choice or minimum match structure had been approved.

The canonical design authority is [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]. Runtime support is not yet present: the lobby source now supports the approved two-player floor, while map-related source allowlists still contain only the first two maps. No source/runtime test is implied.


## Current organization and design status — 27 December 2026

**Latest reviewed main snapshot before these navigation commits:** `80a89c442ed4388393fc2581dc061ed638c38396` (complete recursive tree). It contained 1,123 entries / 1,048 blobs: 691 canonical-root files (587 Markdown, 38 Lua, 19 Luau, 3 JSON, 38 SVG and 6 other files) plus 357 nested historical-mirror files. All 40 directories containing direct Markdown had a direct README/index. See [[Architecture/2026-12-27 Vault Organization Continuation and Current Main Snapshot]]; its inventory is the current dated structural baseline and supersedes the older 576-Markdown/674-root-file snapshot.

**New documentation:** [[Development Intelligence/Future Game Design and Production Blueprint]] establishes a reusable portfolio-wide design/production method. [[Games/Project 001 - Ruined Season/Design/Experience Loop, Match Rhythm and Replayability Proposal]] expands Ruined Season's player journey and replayability model as a proposal only.

**Implementation truth unchanged:** Ruined Season V1 remains incomplete and is not functional, operational or monetized. OD-063/OD-064 remain the authorities for five-map scope and minimum 1v1 support. No runtime code, asset, owner decision, economy rule, test result or release status was changed by this documentation pass.

**Organization remains open:** whole-corpus current-main navigation/index/anchor/embed/local attachment validation, semantic authority and metadata review, current root/mirror refresh, research claim freshness, asset rights/provenance, full source/API/caller crosswalk, and live Obsidian state/sync verification remain open. The GitHub tree cannot verify local `.obsidian`, plugins, canvases, ignored files or device sync.


## Master organization and memory status — 27 December 2026

- Primary retrieval map: [[Architecture/Pure Obsidian Vault Intelligence Memory and Ruined Season Master Organization Map]].
- Latest verified tracked main snapshot: `61a4ea9eeb18d642455293f1cba4d2fba10f0111` — 1,126 recursive tree entries / 1,051 blobs; 694 canonical-root files (590 Markdown) plus 357 preserved nested historical-mirror files.
- Structural index presence: 42/42 directories containing direct Markdown have a direct README/index. This is not proof of complete child enumeration or semantic correctness.
- Open gates: current-main full-corpus link/anchor/embed/attachment and path-level index validation; metadata and semantic authority review; root/mirror reconciliation; asset rights/provenance; source/API/caller and runtime evidence; direct live Obsidian and sync reconciliation.
- Do not report the vault as fully organized or Ruined Season as release-ready until the evidence and owner gates in the master map are closed.

## Deep research and memory expansion — 27 December 2026

- Portfolio memory operating standard: [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Operating System and Research Standards]].
- Current cross-domain research synthesis: [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]].
- Ruined Season experience expansion proposal: [[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Expansion Portfolio Proposal]].
- Future-game seed bank: [[Development Intelligence/Future Game Opportunity Bank - Curated Concept Seeds 2026-12-27]].
- **Priority:** stop expanding raw idea volume where existing inventories are sufficient; convert current research into approved decisions, bounded vertical slices, tests and durable reusable lessons. V1 remains unverified.


## Current verified continuation snapshot — 27 December 2026 (Wave 108)

- Repository `main` latest verified before this dashboard update: `306508a837197ebb105485cc2e00752712c14087`; follow-on documentation commits add the research reconciliation report and refresh the review workboard.
- Recursive tracked tree: 1,132 entries / 1,057 blobs; canonical root 700 files (596 Markdown); nested historical mirror 357 files (319 Markdown).
- Every nested mirror path has a root counterpart; 3/357 pairs are blob-identical and 354/357 differ. Mirror is historically divergent and preserved, not safe to delete as a duplicate.
- Canonical-root index presence: 42/42 Markdown-containing directories have a direct README/index. Child enumeration and semantic validity remain unproven.
- Bounded research reconciliation is recorded at [[Development Intelligence/Research Authority Reconciliation - First Deep Comparison 2026-12-27]].
- Current owner decision count: 62 Pending / 2 Approved / 0 Rejected. OD-063 five-map V1 scope and OD-064 1 Survivor + 1 human controller minimum are approved; OD-060 larger population structure remains pending.
- V1 remains not runtime-verified, not human-playtest-cleared and not release-ready. G1–G8 are not complete; G9 remains blocked. No live Obsidian application state or sync receipt was inspected.


## Wave 110 — compatibility and content validation

- 19 AFTERLIFE-named legacy paths in Research/Products were fetched and confirmed as explicit compatibility stubs to substantive current documents. Preserve until backlink/attachment/live-vault dependency checks are complete.
- Six YAML files: five map manifests plus SharedCatalog; all visibly design-only and `runtimeReady: false`. Section-scoped definition-array scan found no repeated IDs in the checked lists, but full YAML parse/schema/reference validation is still open.
- 38 SVG concept sources and 13 pack notes: the animation registry reports exact one-to-one filename references. Not finished production assets or runtime proof.
- See [[Development Intelligence/Research Authority Reconciliation - First Deep Comparison 2026-12-27]].


## Wave 113 — full-corpus tracking artifacts

- Current complete tree: 1,136 entries / 1,061 blobs; canonical root 704 files / 598 Markdown; nested historical mirror 357 files / 319 Markdown.
- Created [[Architecture/2026-12-27 Vault Tracked File Inventory.csv]] (1,059 pre-artifact snapshot rows) and [[Architecture/2026-12-27 Markdown Disposition Ledger.csv]] (917 Markdown rows, all explicitly NOT_REVIEWED / UNDECIDED).
- This converts the remaining corpus review into a trackable per-file process. It does not claim semantic review or cleanup completion.


## Wave 115 — disposition tracking

- Markdown disposition ledger: 917 rows; 59 bounded-reviewed, remaining rows unreviewed/undecided at the last ledger update.
- Non-Markdown disposition ledger: 106 rows at its pre-creation snapshot; six YAML files bounded-reviewed, code/JSON/SVG and the CSV audit artifacts not individually reviewed.
- See [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] for scope and limits. Ledgers are tracking artifacts, not proof of complete semantic review.


## Wave 116 — intelligence memory ID repair

The Transferability and Lessons Library contained seven later lesson headings reusing DI-LESSON-0006 through DI-LESSON-0010. These have been renumbered DI-LESSON-0027 through DI-LESSON-0033. Verified result: 33 lesson headings, 33 unique IDs, zero duplicates. Existing cross-document DI-LESSON-0007 references still refer to the original bootstrap-composition lesson.


## Wave 117 — integrity truth boundary

The old 314/315-document index audit is explicitly historical. Current main has a later 917-Markdown corpus; no full-corpus link/anchor/embed/attachment/metadata scan has been completed. The mirror is byte-divergent (354/357 raw hashes differ), but semantic divergence remains unclassified pending normalized comparison. Preserve both trees.


## Wave 122 — non-Markdown review status

- Six YAML manifests/catalog: bounded static review; still design-only and not schema/runtime validated.
- Three JSON metadata/project files: parse and import hash verification recorded in the source import manifest.
- 38 SVG concept-source files: each referenced exactly once by the 13 animation prototype pack notes; path linkage only.
- 57 Lua/Luau files: not individually reviewed in this pass; no source code changed.


## Wave 125 — full-corpus tracking progress

- Markdown disposition ledger: 917 rows, 215 bounded-reviewed and 702 not reviewed.
- Non-Markdown disposition ledger: 106 rows, 9 bounded-reviewed, 38 path-reference-only and 59 not reviewed.
- Compatibility aliases now have explicit retention dispositions across Research (55), Architecture (18), asset packs (40), API contracts (5), Project 001 legacy paths (3), and other previously audited groups.


## Wave 126 — Architecture navigation

Added [[Architecture/Architecture Record Inventory and Navigation]] with all 83 direct-child Architecture Markdown records, grouped by path/title. This is navigation coverage, not semantic disposition.


## Current owner-decision and art-authority amendment — 27 December 2026

The owner has now approved OD-001 through OD-064. Current Project 001 decision status is **0 Pending / 64 Approved / 0 Rejected**. This supersedes older dated dashboard snapshots that showed 62 Pending / 2 Approved / 0 Rejected; those statements are retained only as historical review-time findings.

- **OD-060:** approved. Every V1 map must support a match starting with exactly two players (one Survivor and one human-controlled Threat Controller) and scale up with more players. Maximum population, Survivor/controller ratio, additional human Threat Controller policy and exact scaling rules remain unspecified; no AI takeover or multi-threat requirement is implied.
- **OD-061:** approved. The historical AFTERLIFE Art Direction Bible has been adapted into the governing [[Art/Ruined Season Art Direction Bible]]. The legacy source is preserved as provenance, not as a second current authority.
- **OD-062:** approved. Reusable standards and Ruined Season-specific material palettes/mappings are separated into [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]]. The old mixed-scope path is retained as a compatibility/provenance index.

**Documentation migration completed in this update:** owner register, portfolio decision crosswalk, dashboard, art index, adapted Art Direction Bible, shared material standards, Ruined Season material mapping and legacy compatibility index. Existing visual/product briefs are being reconciled to cite the new governing authority; their individual concepts remain proposals unless separately approved. No art assets, runtime code, tests, Studio execution, deployment or human playtesting were performed.


## Wave 128 — historical owner-decision and 1v1 source status (superseded 27 December 2026)

At the time of this source review, the owner register snapshot showed **62 Pending / 2 Approved / 0 Rejected**. The subsequent explicit owner approvals of OD-001 through OD-064 supersede that approval-status statement; the runtime source findings below remain a separate implementation audit.

Runtime source review confirms the 1+1 requirement is not implemented: LobbyPolicy.MIN_PLAYERS=8, MultiplayerConfig.MinimumPlayers=8, and LobbyService.StartLobby requires at least eight members. This is a P0 admission blocker. No source code was modified.


## Wave 130 — runtime source audit

All 21 tracked runtime Lua/Luau modules were fetched and statically reviewed at bounded level. See [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]]. OD-064 1+1 and OD-063 five-map requirements remain blocked in runtime. MatchPlace composition, profile lease fencing, durable match records, results/rewards/returns remain incomplete. Monetization receipt code exists, but catalog remains empty. No code or tests changed.


## Wave 129 — final owner-decision and art-authority reconciliation — 27 December 2026

The latest owner decision state is **0 Pending / 64 Approved / 0 Rejected**. This is the current status and supersedes the historical pending counts in Waves 44, 128 and earlier snapshots.

- OD-060 approves the exact two-player start floor (one Survivor and one human-controlled map Threat Controller) and requires scaling to larger populations. Maximum population, Survivor/controller ratio, additional human-controller policy and exact scaling rules remain unspecified; AI takeover and multi-threat play are not implied.
- OD-061 approves [[Art/Ruined Season Art Direction Bible]] as the governing visual authority, adapted from the preserved historical AFTERLIFE Bible.
- OD-062 approves the split between [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]]. The former mixed-scope path remains a compatibility/provenance index.
- The Art README, Shared Systems README, owner register, decision ledger, design reconciliation, decisions/risks, backlog, release-readiness record, API configuration/lobby contracts and the targeted current visual/product briefs reference the updated authority and requirements. Historical research snapshots and legacy mirror material retain their provenance; this targeted migration is not a claim that every historical reference in the full corpus has been semantically rewritten.

The implementation finding in Wave 128 remains valid as of that audit: the source baseline still enforced an 8-player minimum and did not implement the approved two-player start. No runtime source changes or tests were made in this documentation migration. V1 remains incomplete, not release-ready, and human playtesting remains closed.


## Wave 131 — final owner approval record

The latest canonical owner register is commit fe043ed289061c72db05f0d3275eed66f3290dfb (repository owner enginejank-arch, 27 December 2026). It records **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves the two-player minimum and scale-up direction; OD-061 approves the Ruined Season Art Direction Bible; OD-062 approves the split between shared reusable standards and Ruined Season-specific mapping; OD-063/064 remain approved. Earlier 62 Pending / 2 Approved figures are historical review-time snapshots, superseded by this final approval record.

The approved 1+1 admission floor is now implemented at the shared configuration/lobby-policy layer. Two-map allowlists and incomplete MatchPlace composition remain blockers. Owner approval and source changes do not equal end-to-end runtime verification or release readiness.


## Wave 132 — final owner decision state

The canonical owner register at commit fe043ed289061c72db05f0d3275eed66f3290dfb records **0 Pending / 64 Approved / 0 Rejected**. OD-060 through OD-064 are approved, including the two-player start floor/scale-up, Art Direction Bible, material standards split, five-map scope and 1+1 minimum. Earlier 62/2 figures are historical snapshots. The lobby admission floor is now implemented at the shared policy/config layer; two-map allowlists and incomplete MatchPlace composition remain blockers.


## Wave 134 — refreshed repository and review status

- Complete tracked tree: 1,069 blobs (712 canonical root, 357 historical mirror).
- Markdown: 924 (605 root, 319 mirror); disposition ledger 924 rows, 229 bounded-reviewed / 695 not reviewed.
- Non-Markdown: 145 (107 root, 38 mirror); ledger 144 rows excluding itself: 30 bounded-reviewed, 38 path-reference-only, 3 hash-only, 73 not reviewed.
- Inventory snapshot: 1,068 rows excluding itself.
- Mirror: 354/357 raw blob hashes differ; all 319 Markdown mirror pairs differ, and 35/38 SVG pairs differ. Semantic differences remain unclassified.
- Owner register: 0 Pending / 64 Approved / 0 Rejected; OD-060–OD-062 approved and migrated.
- Ruined Season source: 21 runtime modules bounded-reviewed; 36 prototypes remain not runtime integrated. P0 1v1, five-map, MatchPlace composition, persistence fencing and outcome/reward/return gaps remain. V1 is not release-ready.


## Wave 133 — current vault inventory, owner state and consistency audit — 27 December 2026

**Verified current `main` tree:** `ed7235c9dba823f444c18ce5f3753683d3fdc678`; recursive tree complete (`truncated=false`). The tree contains **1,147 entries / 1,071 blobs**. Canonical root: **714 files** (607 Markdown, 3 CSV, 6 YAML, 3 JSON, 19 Luau, 38 Lua, 38 SVG). Preserved nested historical mirror: **357 files** (319 Markdown, 38 SVG). All 357 nested paths have root counterparts. The canonical root has 101 files under the Ruined Season Project 001 folder and 21 runtime Lua/Luau files under its source tree.

The canonical root is the Obsidian vault representation and GitHub provides direct access to its tracked contents. The nested `obsidian-afterlife/` directory remains a non-authoritative historical mirror; do not bulk-rewrite or delete it. The inventory does not include untracked external files or application-local settings that are not stored in the vault repository.

**Current owner state:** **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves the 1+1 start floor and scale-up; OD-061 establishes the Ruined Season Art Direction Bible; OD-062 establishes the split material authorities. Earlier wave counts are historical snapshots only.

**Consistency findings requiring follow-through:**
- Two current-facing records still carried the obsolete statement that Ruined Season art-direction approval was not established: the HUD design system and MapLoader contract. The HUD reference has now been corrected; MapLoader is included in this wave's contract reconciliation.
- Several dated dashboard waves still describe OD-060/OD-061/OD-062 as pending. They remain historical chronology; this wave is the current status authority.
- P0-A/P0-B/P0-D/P0-E/P0-K reconciliation notes and affected API contracts are being amended to reflect approved policy boundaries without promoting unspecified numeric values or implementation details.
- Runtime source remains behind the approved two-player/scale-up and five-map design requirements. This documentation pass does not claim runtime implementation or testing.

Migration record: [[Architecture/2026-12-27 Ruined Season OD-060-OD-062 Vault Migration Report]]. Current inventory and migration follow-through are recorded in this wave; full semantic link/anchor/attachment verification remains a separate audit gate.


Current P0 execution record: [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]].


## Latest source status — 27 December 2026

The canonical vault source now implements OD-060/OD-064's approved 1+1 minimum in MultiplayerConfig and LobbyPolicy. The lobby limits derive from the shared config. Preferred size 10 and ceiling 12 remain provisional, not approved population policy. This is not full 1v1 runtime certification: five-map allowlists/content, complete MatchPlace composition, transfer/admission readiness, profile fencing, immutable results, reward delivery and return ledgers remain open. No parser, automated test, Studio/live runtime or playtest evidence was generated.
