# Development Portfolio and Project Dashboard

> **Portfolio source of truth:** [[00 - Vault Home]] · [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]]  
> **Project 001:** Ruined Season · [[Games/Project 001 - Ruined Season/README - Project 001]]  
> **Last structural review:** 2026-12-26

## 1. Portfolio identity

The development portfolio is an expandable game-development portfolio and canonical knowledge source. The official name of Project 001 is **Ruined Season** (formerly Afterlife). The portfolio can contain indefinitely many games and shared systems.

- **Project 001 / Goal 001:** Ruined Season (formerly Afterlife).
- **Additional games:** none registered yet.
- **Shared systems:** registry established; promotion and per-game adoption are deliberate, versioned steps.
- **Knowledge vault:** `enginejank-arch/obsidian-afterlife`.
- **Project 001 canonical source:** [[Games/Project 001 - Ruined Season/Source Code/README]].

## 2. Project 001 — Ruined Season game identity

Ruined Season (formerly Afterlife) is a Roblox asymmetric multiplayer survival-horror game. Its documented initial experiences are:
- **The Forgotten Valley:** survivors face a player-controlled environmental disaster.
- **The Hollow Forest:** survivors face a player-controlled monster, the Warden.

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

- Last verified Vault inventory snapshot (commit 58e7aa8fa5c8cbffdc15dfc3900807525f91889e; subsequent commits changed document contents only): 724 tracked paths / 648 Markdown / 76 SVG in the merged GitHub tree, including a 367-file canonical root (329 Markdown/38 SVG; nine root-level underscore aliases/snapshots) and a 357-file nested `obsidian-afterlife/` mirror (319 Markdown/38 SVG); do not treat these as unique documents.
- The 315-document pre-Wave-4 corpus has structural validation coverage through recursive 306-document baseline scans and targeted revalidation of later changes. Targeted changed-file checks: Wave 4 15 files/227 wiki links; Wave 5 15/437; Wave 6 4/45; Wave 7 7/146; Wave 8 7/105; Wave 9 6/92. Across these six waves, 1,052 wiki-link checks produced zero broken or ambiguous targets. The pre-sync 319-document canonical-root scan was interrupted after 64 paths by the ObsidianMultiSync merge. The current merged tree has 648 Markdown paths (320 canonical-root docs, 319 nested mirror docs and nine root-level aliases); a complete scan is pending root/mirror classification.
- Research and generated asset pack indexes cover their complete document collections.
- Project 001 now has a shared-system adoption register and a decisions/risks navigation index; reusable templates are available for future games.
- Four API contract files now have normalized canonical filenames; their former double-period paths remain compatibility stubs. Five `Untitled` paths are also retained compatibility stubs with active backlinks. See [[2026-12-26 AFTERLIFE Vault Index Coverage and Integrity Audit]].
- Semantic authority: Waves 1–10 findings are recorded; all 94 current Research Markdown documents have document-level dispositions, while the full semantic audit remains in progress. SA-029/SA-030 corrected residual reward ownership wording; SA-031 reconciled API dependency headers; SA-032 aligned inventory transaction consumers; SA-033 clarified profile-session shutdown participation; SA-034/SA-035 recorded the sync merge and recovered master-rule lines. Current merged vault Git-tracked inventory is 724 paths / 648 Markdown / 76 SVG: canonical root 367 files / 329 Markdown / 38 SVG, nested mirror 357 files / 319 Markdown / 38 SVG, plus nine root-level aliases within the canonical-root count. The connected/local Obsidian vault sync and untracked native content are not verified by GitHub inspection alone (SA-023/024). See [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]].
- External URL/asset reachability, factual freshness, complete per-document semantic review and live Obsidian inventory/sync remain open; structural path/link integrity is validated for the 315-document pre-Wave-4 baseline plus the 54 per-wave changed-file checks across Waves 4–9; a fresh full scan of the classified 648-path tree remains open.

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
- [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]]
- [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]]
- [[Development Intelligence/Creative Production and Code Index]]
- [[Research/00 - Deep Research Navigation]]

## Vault-wide review

- [[Architecture/AFTERLIFE Vault-Wide Review Workboard]] tracks the multi-lens review of all vault domains, remaining per-document dispositions and live-Obsidian completion gates.
- Repository status and live Obsidian synchronization are separate facts. Current Git-tracked inventory is not a certification of local settings, attachments, canvases or untracked content.

## 7. Governance

**Official identity:** Ruined Season. **Portfolio knowledge domain:** Development Intelligence. Former Afterlife Core material, including code and systems, must be assessed for transfer and preserved with provenance under the policy above. The game-specific source and requirements remain Ruined Season-scoped.

Preserve [[Always follow this rule no matter what]]. Owner approval remains required for changes to master rules, scope, unresolved policy decisions and production promotion. Research and assistant-generated proposals are not approvals.


## AFTERLIFE V1 implementation status — 26 December 2026

**V1 is not functional, operational or monetized.** The latest read-only source audit confirms:
- PlaceId sentinels remain zero and the monetization catalogs remain empty.
- MatchPlaceBootstrap does not compose MatchRuntimeService or the full gameplay graph.
- Profile leases lack unique token/generation fencing and per-user serialized mutation ordering.
- RewardService has no immutable-result input or durable per-player grant-delivery ledger and depends on missing RewardPolicy.
- ObjectiveService lacks a trusted interaction-proof envelope, deterministic dependency-failure propagation and per-player escape state.
- MapLoader lacks MapVersion/manifest-hash provenance and deep marker validation.
- Map voting lacks VoteId generation; stale delayed finalization can affect a newer vote and zero votes leave MapId unset.
- Production src/client and src/shared layers, HUD, authored runtime map assets and complete gameplay domains remain missing. Existing prototype UI files do not satisfy those gates.

Continue from [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]] and [[2026-12-26 AFTERLIFE V1 Blocking Gate Reconciliation P0-H P0-I]]. Source remains read-only; no tests, Studio execution, playtesting or deployment.


Canonical P0-B/P0-E continuation: [[2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].


## Vault integrity update
- The five original `Untitled` Project 001 documents are preserved under [[Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents]] with descriptive filenames; old paths are navigation stubs.
- Conflicting early player-count proposals (5–9 and 8–12) are explicitly unresolved and require owner decision; neither is treated as approved.
- 61 duplicate Lua/Luau copies have been removed from the vault. The Project 001 source repository remains the sole code location; its 36 prototype modules remain in `prototypes/` and are not thereby runtime-integrated.
- See [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]] for filing, authority and redundancy rules.


## Wave 5 Research disposition

All 94 current Research Markdown documents have document-level dispositions in [[Research/AFTERLIFE Research Corpus Document Disposition Ledger]] (92 pre-existing documents plus the two Wave 5 review artifacts). This does not complete claim-level evidence verification or the full-vault semantic audit.


## Wave 6 architecture ownership reconciliation

SA-029 and SA-030 corrected the remaining stale RewardService-calculates-rewards wording in the broad Match Gameplay Integration contract and Inventory/Progression ownership table. Current target: RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization; MatchResultsRepository persists the immutable result aggregate and grant/return ledgers; RewardService delivers persisted grant obligations through PlayerDataService. No reward amounts, eligibility thresholds, or pending owner decisions were changed. See [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]] and [[Architecture/AFTERLIFE Vault-Wide Review Workboard]].


## Wave 7 API contract organization

The API Contracts folder contains 41 canonical contract/addendum documents, four moved compatibility stubs and one index. The index has 41 unique canonical links with zero missing or unindexed canonical targets. [[API Contracts/AFTERLIFE API Contract Inventory and Reconciliation Ledger]] records the document-level scope and remaining exact tuple/source crosswalk. SA-031 corrected stale WaitingRoomBootstrap and WaitingRoomServer dependency headers. No implementation or approval status changed.


## Wave 8 inventory transaction reconciliation

SA-032 corrected the stale five-argument inventory transaction sketch to the canonical seven-argument envelope and added ShelterService's exact BuildableKit consumption call. ResourceService and CraftingService consumer tuples were cross-checked. This is contract/documentation alignment only; runtime call-site verification and the full API crosswalk remain open.


## Wave 9 profile and shutdown ownership

SA-033 clarifies that PlayerProfileSessionService.BeginShutdown is a participant-local hook, while ShutdownCoordinator owns global shutdown order and PlayerDataService performs exact lease-token release after queue drain. The ProfileSessionService constructor alias and source call sites still require verification; no source changes or operational claims were made.


## Wave 10 — ObsidianMultiSync snapshot reconciliation

The current GitHub tree contains 724 paths (648 Markdown/76 SVG): a 367-file canonical root (including nine root-level underscore aliases and the Wave 10 reconciliation note) plus a 357-file nested `obsidian-afterlife/` mirror. Five representative nested files normalize to exact canonical content after CRLF/LF normalization; full mirror equivalence is not certified. Seven root-level underscore files exactly match canonical counterparts; the root dashboard is stale; the root master-rule file carried two extra truncated lines, now restored verbatim to the canonical master rules.

SA-034 remains open pending human confirmation of the actual vault root and whether the nested repository folder should be excluded from synchronization. No files were deleted, renamed or merged. The full recursive scan was interrupted by the tree change and must be rerun after root/mirror classification. A sync commit exists, but local Obsidian app state and full sync completeness remain unverified. See [[Architecture/AFTERLIFE ObsidianMultiSync Snapshot Reconciliation]].


**Post-merge link warning:** A targeted check of nine Wave 10 documents found 14 ambiguous basename links; a later eight-document Wave 11 sample found 15 ambiguous basename links across 342 wiki links and nine Markdown links, with zero missing targets. The nested repository mirror contains notes with the same names as canonical-root notes. Do not mass-rewrite links until the owner confirms whether the nested mirror belongs inside the live vault or should be excluded from sync.


## Wave 11 Research source verification

The 94-document Research disposition gate is complete at document level. Wave 11 checked seven high-impact Roblox/retention/benchmark sources and corrected the Replay 130M DAU / 90B hours time window to **as of 30 Sep 2026**, distinguishing it from Q3 average DAUs of 138M and Q3 hours of 34B. The separate Replay search-analysis window and GameAnalytics denominator boundaries are recorded in [[Research/2026-12-26 AFTERLIFE Research Source Verification Delta Wave 11]]. Claim-level verification across the rest of the Research corpus remains open (SA-036).


## 8. Latest vault-authoritative migration and verification

At vault main head `9d594278439859298fc112b21a2cdcf85a0f10d9`:
- The Obsidian vault is the single source of truth; GitHub main is the designated synchronization/version-control channel.
- Ruined Season has a canonical project home, specification index, decisions/adoption registers, source-code home and implementation traceability/release-readiness matrix.
- Its canonical vault source folder holds 57 Lua/Luau files: 21 runtime modules and 36 prototypes, plus three JSON files and support documentation.
- The current 60-row code/JSON source manifest has zero missing files and zero hash mismatches against the inspected vault tree. All three JSON files parse.
- Current Ruined Season code uses renamed project identifiers and project mappings. Persisted DataStore names and a temporary map-folder fallback remain as documented compatibility exceptions.
- Development Intelligence now has a portfolio home, decision ledger, transferability/lessons library, future-game opportunity bank, reusable implementation-pattern catalog, project deep-research audit and migration workboard.
- A targeted 19-page navigation check found no broken wiki-link targets. A full 673-Markdown root scan remains open.

Historical snapshot counts in Section 4 are preserved as dated audit history. Current root/nested inventory and remaining reconciliation gates are recorded in [[Architecture/Portfolio Organization and Migration Workboard]] and [[Architecture/AFTERLIFE ObsidianMultiSync Snapshot Reconciliation]].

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


## 4.3 Latest canonical-root snapshot

At vault main head 57bac00c9601d4b49c1c2f9aacb0d02ac47718ce:
- 817 tracked paths overall: 681 Markdown, 76 SVG, 60 other.
- Root-level working representation: 460 files (362 Markdown, 38 SVG, 60 other).
- Nested historical mirror: 357 files (319 Markdown, 38 SVG).
- All 357 nested paths have root counterparts. Raw blob comparison: 3 exact pairs and 354 different pairs. A normalized sample is mixed: some files differ only by line endings/whitespace; several authority, overview, design and checkpoint documents differ substantively.
- The owner selected the root-level representation as the current canonical working surface. The nested mirror remains preserved and non-authoritative. No bulk overwrite, deletion or archival is authorized.
- Current Research inventory: 98 Markdown paths, including 97 substantive research notes and the preserved legacy filename stub for the R-059 trend synthesis. All 98 paths have document-level dispositions/references; claim-level review remains open.
- Four former portfolio-level AFTERLIFE paths are now compatibility stubs. Their canonical pages live in Development Intelligence: [[Development Intelligence/Portfolio Charter and Multi-Game Operating Model]], [[Development Intelligence/Portfolio Dashboard]], [[Development Intelligence/Portfolio Knowledge Map]] and [[Development Intelligence/Creative Production and Code Index]].
- The former AFTERLIFE trend synthesis path is also a compatibility stub. Its current Ruined Season version is [[Research/2026-12-26 Eight-Year Trend Synthesis and Ruined Season Design Translation]].
- The project folder blueprint for future games is [[Templates/Game Project Folder Blueprint]].
- Ruined Season's latest project research is [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]] and [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]].

**Validation boundary:** these are Git-tracked vault representation counts. The full 357-pair normalized mirror comparison, 251 remaining non-Research root-note dispositions, full link/embed/metadata/asset scan and local-only Obsidian inventory are still open.
