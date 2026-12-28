# Pure Obsidian Vault Intelligence Memory — Semantic Authority and Contradiction Audit

**Audit date:** 26 December 2026  
**Vault baseline:** `enginejank-arch/obsidian-afterlife` · `main` @ `2f01c02f6d59c452d2858ce6d9ce13ee38796a13`  
**Baseline inventory:** 352 tracked files / 314 Markdown documents / 38 SVG files / 0 Lua or Luau files / 14 top-level folders / 10 root Markdown documents.  
**Status:** Waves 1–10 completed as bounded review passes; the full 319-document semantic audit remains in progress. Wave 5 assigned document-level dispositions to all 94 current Research Markdown documents (92 baseline plus two Wave 5 artifacts). This is not a completed claim-by-claim semantic certification of every document in the current corpus.  
**Execution boundary:** Vault-only documentation. The Project 001 source repository remains read-only. No source edits, tests, Studio execution, playtests, publishing or deployment.

**Current repository snapshot:** `main` @ `3d33a8ff91e28baceb4ddfc77f1df4076661d9fd` contained 353 tracked files at Wave 4 start; this wave adds one Markdown workboard, bringing the branch snapshot to 354 tracked files: 316 Markdown documents and 38 SVG files. This is a Git-tracked inventory, not proof that the connected/local Obsidian vault has synchronized or that untracked settings, attachments or plugin state are represented. See SA-024.

## 1. Mission and review standard

Establish one coherent, scoped, evidence-backed knowledge system without erasing historical material or promoting proposals into approvals.

Each finding is classified as one of:
- **Contradiction:** two current statements cannot both be true within the same scope.
- **Authority collision:** a document claims authority outside its declared scope or conflicts with the portfolio authority hierarchy.
- **Stale navigation/status:** a document points to an obsolete work order, source snapshot or lifecycle state.
- **Metadata gap:** a substantive record does not provide enough identity, authority, provenance or lifecycle information for safe reuse.
- **Verified boundary:** a potential conflict was checked and is correctly scoped or already reconciled.

Review lenses run in parallel: portfolio governance; architecture and source truth; API/transaction contracts; game design and participant outcomes; product/asset lifecycle; research evidence; metadata/lifecycle; navigation and preservation. Findings are reconciled here rather than copied into competing registers.

## 2. Wave 1 coverage

The first wave prioritized documents with the greatest authority and downstream influence:

- Portfolio root: Vault Home, Portfolio Charter, Unified Knowledge Map, Project Dashboard, Canonicalization Register and creative/code index.
- Governance: Game Portfolio, Project 001 landing/specification/decision indexes, Shared Systems Registry, Templates standards and the preserved master-rules note.
- Architecture: Architecture Canonical Authority, Cross-Repository Source of Truth, Consolidated Owner Decision Brief, Design Reconciliation, P0-B through P0-K transfer/profile/gameplay/bootstrap/result reconciliations and the current continuation records.
- API contracts: MatchBackend, MatchRecordRepository, MatchArrivalService, MatchPlaceBootstrap, MatchService, MatchResults/Repository, Inventory, Resource, Crafting, Shelter, Objective, Threat, Combat/Survivor, Escape, MapLoader/Manifest/MapVote, Role/RoleHistory, PlayerData/ProfileSession, Reward, Economy/Receipt, Shutdown, Return transfer/arrival, MatchRuntime, MatchCoordinator, WaitingRoom, Client Remote Protocol and supporting bootstrap/config contracts.
- Research/product authority: Research Authority and Evidence Map, Deep Research Navigation, Research Library Index, Sources and Research Method, Maximum Research Swarm Synthesis, Ranking Integrity Re-Audit, Retention Evidence Atlas, Evidence-to-Product System, Product Authority and Asset Lifecycle Map, Product indexes/portfolio/specifications, cosmetic shortlist, Wave 2 briefs, Generated Asset Packs index and Product Validation Workboard. Wave 2 additionally inspected 20 dated trend/competitor/retention synthesis records and counted all six canonical 1,000-entry visual/audio source/generated/derived banks.
- Historical/source boundary: legacy Project 001 design/architecture records, old continuation plan and source-prototype indexes.
- Wave 3 production/design sample: ten generated asset packs (003–012), six HUD/client design records, two art specifications, the audio-controller prototype review and the Code Vault boundary index.

This is a prioritized semantic pass, not a claim that every line of every document has been independently reviewed. The remaining document-level queue is in section 6.

## 3. Findings register

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-001 | P0 — corrected by explicit owner direction | Master-rules authority wording needed an operational boundary | The original master rule says the Vault is “the source of all truth,” while portfolio governance distinguishes canonical knowledge from committed source and runtime evidence. The owner explicitly authorized an additive rules update. | Appended the vault-first execution and completion-proof protocol to `Always follow this rule no matter what.md` without deleting or rewriting the original rules. It clarifies that the Vault is canonical for knowledge, specifications and decisions; source repositories establish committed implementation; execution evidence establishes only tested runtime behavior. The owner-authorized clarification resolves the operational ambiguity. |
| SA-002 | P1 — corrected in this wave | Stale continuation instruction in the large repository review | `Ruined Season - Repository Review and Continuation Plan 2026-12-26.md` ends with “Current next actionable item: Order 1: source-of-truth register,” although the source-of-truth register, transfer, profile, gameplay, result, map, client and owner-decision work has since been produced. It also contains earlier queue statements that later sections correct. | Added a historical-snapshot notice at the top. Preserve the original chronology; current work order is governed by the Dashboard, latest continuation checkpoint and this audit. |
| SA-003 | P1 — corrected in this wave | Stale Vault commit pointer | The Canonicalization Register and current continuation checkpoint cited Vault main at `5d153402...`, while the verified baseline for this wave is `2f01c02...`. | Updated both references to identify the 2f commit as the dated inventory/pointer snapshot, not a self-updating “current” ref. |
| SA-004 | P1 — corrected in this wave | Audit header contradicts its later current-corpus result | The Vault Index Coverage Audit header still said the 300-document scan was current and a fresh 306-document scan remained open. Its later section 18 states that baseline-plus-delta validation covers all 314 documents with zero unresolved/ambiguous wiki links and zero unresolved local Markdown destinations. | Updated the summary status to reflect the 314-document baseline-plus-delta result while retaining the historical scan chronology and explicit external/semantic limitations. |
| SA-005 | P2 — corrected in this wave | Incorrect Wave 2 brief count | The Visual/Audio Ranking Integrity Re-Audit says there are 12 cosmetic Wave 2 briefs. The Wave 2 source contains 11 distinct brief IDs: seven visual and four audio (some headings combine two IDs). The 12 detailed feature specifications are a separate 8-visual/4-audio feature portfolio. | Corrected the Wave 2 count to 11. Keep feature packages, cosmetic candidates and Wave 2 written briefs as separate categories. |
| SA-006 | P2 — open | Metadata standard is not consistently applied | Templates/README requires substantive records to declare scope, status, canonical subject, authority, owner, date/version, dependencies, evidence and next action. Several high-authority navigation/overview records use abbreviated metadata; some substantive contracts have version/status but omit owner, review date, canonical location or explicit supersession. Some omissions are reasonable for navigation pages, but there is no corpus-wide conformance ledger yet. | Do not mass-edit mechanically. Create a per-document metadata gap register in later waves; apply full identity fields to substantive specifications/decisions/contracts and a lighter profile to indexes. |
| SA-007 | P2 — open | Appended chronology has uneven supersession cues | The large repository review and several dated architecture handoffs accumulate later corrections and new findings. A top-level historical notice now protects the repository review, but not every internal checkpoint/section has a local “superseded by” cue. | Preserve all dated sections. In later waves, map each still-referenced checkpoint to its successor and add local supersession links only where ambiguity is demonstrated. |
| SA-008 | Verified boundary | MatchResultsRepository versus RewardOutboxRepository | Earlier P0-B material proposed a separate outbox. P0-E, P0-K, MatchResultsRepository, RewardService, MatchPlaceBootstrap, ShutdownCoordinator and the canonical architecture register now consistently make MatchResultsRepository the proposed V1 owner of Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. RewardOutboxRepository is explicitly a future non-authoritative materialization alternative. | No correction needed. P0-B is labelled historical/superseded and the outbox contract is labelled non-authoritative for V1. Preserve both for provenance. |
| SA-009 | Verified boundary | Project-specific contracts versus portfolio shared systems | API Contracts explicitly scope service contracts to Project 001. SH-001–SH-003 are governance foundations; SH-004–SH-007 remain technical candidates with no adoption. Project 001 has a separate adoption register. | No correction needed. Do not promote game-specific contracts to Shared Systems without a versioned reuse/security/compatibility review. |
| SA-010 | Verified boundary | Legacy player-count conflict | Legacy design records contain earlier 5–9 and 8–12 proposals. Current Project 001 design/decision navigation preserves the conflict as historical and points to the later 8–12 direction; the old documents are not silently promoted. | No mass rewrite. Preserve legacy text and keep its historical status explicit. Revisit only if an owner decision changes the current player-count policy. |
| SA-011 | Verified boundary | V1 implementation and design truth | Dashboard, project home, architecture authority and source registers consistently state that V1 is not functional, operational or monetized. Missing runtime modules/assets and pending owner decisions are not described as implemented merely because contracts/prototypes exist. | No correction needed. Maintain this distinction in every future status update. |
| SA-012 | Verified boundary | Retention and research evidence limits | Research authority and retention records state that Ruined Season D1/D7/D28/D30 are Not measured; public competitor/platform metrics are context, not private game telemetry. Research and product workboards state that no autonomous agents, live experiments or implementation were launched. | No correction needed. Continue to keep public proxies, hypotheses and measured Ruined Season results separate. |
| SA-013 | Historical count snapshot — superseded by SA-040 | Generated asset pack inventory | The 2026-12-26 audit snapshot recorded 54 pack documents plus the index. Later recursive-tree reconciliation and the current index establish 56 canonical pack documents and 99 total Markdown files. | Preserve the original 54-count as historical evidence only. Current inventory is 56 canonical pack documents; see SA-040. Continue to describe entries as written briefs/prompts unless binary, provenance/license and import/runtime evidence exists. |
| SA-014 | P2 — open | External evidence and asset reachability | Structural path checks do not establish that external URLs, remote images, Creator Hub assets, licenses or source links remain reachable/current. Research method notes contain appropriate caveats, but no current comprehensive link-reachability ledger exists. | Separate later verification wave. Do not label a URL or asset “verified” without a dated check and recorded evidence. |
| SA-015 | P2 — corrected in this wave | Unsupported expanded idea-bank totals | `Research/2026-12-26 Deep Trend Intelligence Addendum.md` claimed 1,030 visual and 1,020 audio prompts in expanded variants. Six canonical visual/audio source, generated and distinct-concept files were counted; each contains exactly 1,000 numbered entries. No separate file-level evidence for the 1,030/1,020 totals was identified. | Corrected the addendum to retain per-file counts and prohibit an aggregate unique-prompt total until overlap is measured. |
| SA-016 | P2 — corrected in this wave | Project 001 design section mislabeled as portfolio-wide architecture | `Research/2026-12-26 Ruined Season Visual Audio and Retention Decision-Grade Deep Dive.md` scoped itself to Project 001 but titled its player-information design proposal “Portfolio-wide architecture.” Shared Systems SH-006 remains a candidate and has not been promoted. | Retitled the section as a Project 001 proposal and explicitly stated that it is not a portfolio-wide standard or SH-006 promotion. |
| SA-017 | Historical lifecycle boundary — count superseded by SA-040 | Written asset briefs versus actual assets | Ten consecutive Generated Asset Pack records (003–012) consistently describe design-only specifications and explicitly avoid claims of finished assets, imports, tests or release. The index separately requires provenance/license and binary-output evidence before asset-existence claims. | Lifecycle boundary remains valid; the historical 54 count is superseded by the current 56-pack inventory in SA-040. Keep all 56 pack documents in written-brief/concept lifecycle until per-asset evidence exists. |
| SA-018 | Verified boundary | Client/HUD concepts versus production client runtime | The client authority map, HUD systems and screen expansions consistently label their contents as proposals and state that the production `src/client`/`src/shared` tree and integrated HUD are absent. The “owner approved” phrase in HUD expansion is a quality-gate prerequisite, not a claim of approval. | No correction needed. Do not promote screen concepts or prototype UI into runtime status without approved implementation and verification. |

## Wave 4 coverage — cross-contract ownership and vault-operation boundary

Wave 4 reviewed the current master rules and Vault Home plus the RewardService, MatchPlaceBootstrap, PlayerDataService, MatchResults and ReturnToHub, MatchResultsRepository, ReturnTransferBackend, ReturnArrivalService, ObjectiveService, EscapeCoordinator and related P0-D/P0-E/P0-K ownership records. It also compared the dashboard and knowledge map against the current repository tree. The pass identified stale top-level reward/result ownership language and a separate amendment chronology ambiguity. It did not certify every line of every document or verify the live Obsidian app's sync state.

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-019 | P1 — corrected in Wave 4 | RewardService calculation-versus-delivery boundary drift | RewardService's opening purpose, input, calculation and API sections described RewardService as calculating rewards from a finalized result. Later addenda assign calculation to pure/versioned RewardPolicy during MatchResultsService finalization and delivery to RewardService via MatchResultsRepository GrantDeliveryLedger and PlayerDataService. | Rewrote the current controlling sections to match the later aggregate ownership. Historical source-reconciliation addenda remain intact. |
| SA-020 | P2 — open | PlayerDataService amendment chronology is ambiguous | The contract appends proposed revisions in the sequence 1.1, 1.3, 1.1, 1.2 and then dated source-reconciliation addenda. This may be an intentional historical sequence, but readers cannot infer a monotonic current version from the labels. | Preserve historical addenda. Do not silently renumber; add an explicit amendment index or owner-approved numbering convention in a later pass. |
| SA-021 | P1 — corrected in Wave 4 | MatchPlaceBootstrap assigns results too broadly to MatchService | The opening ownership paragraph says MatchService owns outcomes and results, while later architecture assigns immutable result finalization and aggregate persistence to MatchResultsService/MatchResultsRepository. | Corrected the current ownership paragraph. MatchService retains phase, match-level outcome policy and lifecycle; MatchResultsService owns immutable result finalization. |
| SA-022 | P1 — corrected in Wave 4 | PlayerDataService contract repeats stale RewardService calculation ownership | Its ownership section says RewardService calculates rewards and calls EconomyService, conflicting with the immutable RewardPlan and grant-delivery split. | Corrected the ownership line: RewardPolicy calculates during MatchResultsService finalization; RewardService delivers persisted grant envelopes under PlayerDataService profile authority. |
| SA-023 | P1 — open | Live Obsidian synchronization cannot be established from GitHub evidence alone | The repository is a Git-tracked representation. No connected Obsidian application/session or local-vault sync receipt is available in this review. | Report repository changes as repository changes only. Do not claim the live Obsidian vault is updated until synchronization is independently confirmed. |
| SA-024 | P2 — open | Git-tracked inventory may omit Obsidian-native configuration and untracked vault assets | The current tree contains 318 Markdown and 38 SVG files; it does not expose `.obsidian` configuration, canvases, binary attachments or other untracked/local vault content. These may be intentionally excluded from Git and their absence from the tree does not prove absence from the live vault. | Obtain a complete live-vault inventory or owner-provided export before certifying total vault coverage. Preserve settings, plugins, attachments and Obsidian-native structures. |

| SA-025 | P1 — corrected in Wave 4 | MatchResults contract assigns calculation to RewardService | Its ownership list and finalization sequence described RewardService as calculating or creating durable participant obligations, while later revisions assign calculation to RewardPolicy/MatchResultsService and durable obligations to MatchResultsRepository. | Corrected the current controlling ownership and sequence. RewardService now only delivers persisted GrantDeliveryLedger obligations. |
| SA-026 | P1 — corrected in Wave 4 | Disconnected Reward Outbox design contains competing responsibility statements | The note's header correctly labels RewardOutboxRepository as a future non-authoritative materialization, but its responsibility table and protocol still described RewardService as calculator and the separate outbox as canonical writer. | Reconciled the table and protocol: RewardPolicy calculates, MatchResultsRepository owns canonical obligations, RewardService dispatches. Historical source observations are preserved. |
| SA-027 | P1 — corrected in Wave 4 | P0-E/P0-K ownership matrices retain outdated reward calculator attribution | P0-E's owner matrix assigned calculation to RewardService + RewardPolicy; P0-K said RewardService validates and persists the plan. | Corrected both matrices to assign pure calculation to RewardPolicy invoked by MatchResultsService and delivery to RewardService. |

## 4. Critical authority and lifecycle conclusions

1. The portfolio charter and Unified Knowledge Map establish scoped authority, not one undifferentiated source of truth.
2. The Vault is canonical for approved knowledge, requirements, design and recorded decisions. The Project 001 source repository establishes committed implementation facts. Tests/Studio/playtests establish only the behaviors actually exercised and recorded.
3. A proposed API contract is not owner approval; owner approval is not implementation authorization; committed code is not runtime verification; a written asset brief is not an asset.
4. The 59 owner decisions OD-001 through OD-059 in the consolidated register are all Pending. This review approves none of them.
5. SH-004–SH-007 remain candidates, not adopted cross-game runtime systems.
6. The separate RewardOutboxRepository is not a competing V1 authority.
7. No documents or ideas were deleted, no source code was changed, and no tests or runtime operations were performed.

## 5. Safe corrections made in Wave 1

- Reconcile the Canonicalization Register and continuation checkpoint to the verified Vault baseline ref.
- Correct the Vault Index Coverage Audit's top-level status so it agrees with its later 314-document baseline-plus-delta result.
- Correct the Wave 2 written-brief count from 12 to 11.
- Mark the large repository review as a historical snapshot whose embedded next-action text is superseded.
- Add this findings register and link it from the canonical architecture/navigation route.

All edits preserve the original source observations and historical material.

## 6. Remaining swarm queue

| Workstream | Corpus | Wave 1 coverage | Next pass |
|---|---:|---|---|
| Portfolio/root governance | 10 root Markdown files | Core authority, dashboard, map, charter and indexes reviewed | Review all remaining root records, rule conflicts and cross-links |
| Architecture | 52 | Canonical authority, source register, owner register and P0-A–P0-K high-priority reconciliations sampled/reviewed | Review every remaining handoff/reconciliation for stale proposed authority, repeated decisions and source-ref drift |
| API Contracts | 46 | Core transfer, profile, gameplay, result/reward, map, role, client and shutdown contracts reviewed | Complete contract-by-contract tuple/version/dependency and owner-status crosswalk |
| Research | 94 | Wave 1 authority/method/retention/product synthesis; Wave 2 dated-record review; Wave 5 document-level disposition of all 94 current Research Markdown files; six 1,000-entry banks inventoried | Verify remaining dated claims, source freshness, denominators, item-level uniqueness and evidence links |
| Products | 63 | Product authority, portfolio, specifications, cosmetic shortlist, addenda, Wave 2 briefs and pack index reviewed | Review every product/asset-pack record for count, provenance, lifecycle, overlap and approval status |
| Design | 13 | Client authority route plus six HUD/client design records sampled | Full screen-state, HUD, accessibility and prototype-vs-runtime consistency pass |
| Games and legacy | 11 | Project home, specification/decision indexes and legacy player-count boundary reviewed | Complete per-document scope/status and supersession review |
| Art / Audio / Code | 13 | Domain entry points plus two art specs, audio-controller prototype review and Code boundary reviewed | Verify every production item’s provenance, rights, asset existence and runtime status |
| Templates | 5 | Knowledge template and filing standards reviewed | Check template consistency, mandatory/optional fields and examples |
| Cross-cutting | All 319 | Authority and lifecycle spot-checks | Complete semantic overlap/contradiction matrix and metadata conformance ledger |

**Completion gate:** do not mark the 318-document semantic audit complete until every Markdown document has a recorded review disposition (reviewed/no issue, finding ID, historical, index/template, or explicitly out of scope), all findings have an owner/status, and a final cross-document reconciliation has been performed.


## 8. Canonical navigation and evidence links

- [[Development Intelligence/Portfolio Dashboard]] — current portfolio and V1 status.
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] — full-vault workstreams and completion gates.
- [[Development Intelligence/Portfolio Knowledge Map]] — scoped authority hierarchy.
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Canonicalization and Document Lifecycle Register]] — filing, preservation and lifecycle rules.
- [[Research/2026-12-26 Ruined Season Ordered Continuation Checkpoint and Design Backlog]] — dated source/Vault checkpoint.
- [[Development Intelligence/2026-12-26 Pure Obsidian Vault Intelligence Memory Vault Index Coverage and Integrity Audit]] — structural integrity evidence and limitations.
- [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] — Project 001 architecture precedence and supersession.
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] — committed-source to contract traceability.
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] — 59 pending owner decisions.
- [[Research/00 - Research Authority and Evidence Map]] — research evidence hierarchy.
- [[Products/README - Products]] — Project 001 product and asset lifecycle route.

## 9. Next ordered actions

1. Continue the remaining architecture/API contract crosswalk; preserve all 59 pending owner decisions and resolve SA-020 only through an explicit amendment-index convention.
2. Review the Research corpus in bounded domain batches; verify claims against their cited sources only where evidence is available.
3. Review Products and all 54 written asset packs for taxonomy, provenance, duplicate authority and lifecycle accuracy.
4. Complete Design, Art, Audio, Code, Games/Legacy and Templates passes.
5. Build the metadata conformance ledger and semantic-overlap matrix.
6. Obtain a complete live-vault inventory and verify synchronization (SA-023/024).
7. Run final full-corpus structural validation and update the Dashboard only with verified counts and coverage.

**Current status:** Waves 1–10 findings and the 94-document Research disposition ledger are recorded. The last verified merged GitHub tree snapshot at commit 58e7aa8fa5c8cbffdc15dfc3900807525f91889e (subsequent commits changed document contents only) contains 724 paths / 648 Markdown / 76 SVG: canonical root 367 files (329 Markdown/38 SVG, including nine underscore aliases) and nested mirror 357 files (319 Markdown/38 SVG). The canonical pre-sync parent was 357/319/38. Full semantic audit, root-path authority, all-file mirror equivalence, live Obsidian completeness and untracked/native content remain unverified. No unique document count is inferred.


## 10. Wave 5 — Research and Products organization

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-028 | P2 — corrected | Deep Research Navigation undercounted the distinct 1,000-entry visual/audio libraries | `Research/00 - Deep Research Navigation.md` described four distinct 1,000-entry libraries and said to preserve all four. The Research Authority and Evidence Map and Research Library Index each enumerate six separate files: Roblox visual prompts, Roblox audio prompts, Ruined Season generated visual concepts, Ruined Season generated audio concepts, distinct generated visual concepts, and distinct generated audio concepts. The navigation's own route list also links the two distinct-concept banks, contradicting its four-library statement. | Corrected the navigation to say six distinct libraries and preserve all six. No bank was deleted, merged, renamed or treated as redundant. The six-file count is a document inventory fact; it does not establish item-level uniqueness across the banks. |

Wave 5 reviewed the Research Authority and Evidence Map, Deep Research Navigation, Research Library Index, Sources and Research Method, Products README, Product Authority and Asset Lifecycle Map, Generated Asset Packs index, Product Validation Swarm Workboard, Ranking Integrity/Product Promotion Re-Audit, and all 63 Products-domain Markdown documents for scope/lifecycle status. This was a document-level organization pass, not a full semantic or per-asset rights/content audit of all 63 Products documents or a claim-by-claim audit of all 92 Research documents. The 54 pack notes remain written specifications/concepts; 13 animation prototype notes describe editable SVG concept studies, but exact SVG file existence and per-asset provenance/import/runtime evidence remain unverified. No owner decisions, product approvals, monetization approvals, asset-existence claims or implementation status were changed.

The research/product organization work is recorded in [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research and Products Organization Wave 5 Review]].


### Wave 5 pack-note coverage clarification

All 54 unique Generated Asset Packs note links were individually fetched for a header/lifecycle sweep. This confirms the index's 54-note link count, not 54 finished assets. Thirteen Animation Prototype notes describe editable animated SVG concept studies saved in the vault; exact SVG-file existence, rights/provenance and Roblox import/runtime integration were not verified in this pass. The full per-asset lifecycle gate remains open. See [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research and Products Organization Wave 5 Review]].


### Wave 5 Research corpus disposition coverage

All 94 current Research Markdown documents were individually fetched and assigned a document-level class/disposition in [[Research/AFTERLIFE Research Corpus Document Disposition Ledger]]. Merged main contains 94 Research Markdown files after adding the Wave 5 review note and this ledger. This is not a claim that every external claim, URL, individual prompt, competitor datapoint, or asset has been independently verified.

**Bank-count interpretation:** the six-file inventory consists of four principal canonical/AFTERLIFE-specific visual/audio banks plus two separately indexed research-generated distinct-concept collections. References in some syntheses to the four principal libraries describe that subset; they are not a replacement for the six-file authority/index inventory. SA-028 specifically concerns the navigation page's statement that four was the complete distinct-library count despite linking/being indexed to six. No bank is to be removed or merged.


### Post-merge structural spot-check

The 15 files changed by PR #47 were fetched from the merged branch and their Obsidian wiki links (including embeds and relative `../` paths) were checked against the current recursive Git tree. **437 wiki links checked; zero broken or ambiguous targets.** No Markdown-style local destinations were present in those 15 files. This is targeted changed-file validation, not a fresh full 318-document recursive link/embed scan or an external-URL reachability audit.


## 11. Wave 6 — residual reward ownership wording

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-029 | P1 — corrected in Wave 6 | Earlier Match Gameplay Integration contract retained stale reward calculation ownership | Its responsibility table and integration sequence still assigned calculation from a finalized match result to RewardService, despite current API contracts assigning immutable result finalization to MatchResultsService and pure/versioned calculation to RewardPolicy. | Added an explicit supersession boundary and corrected the current responsibility map/sequence. MatchService remains terminal-outcome authority; MatchResultsService finalizes; RewardPolicy calculates; MatchResultsRepository persists; RewardService delivers; ReturnToHubCoordinator orchestrates. No implementation is claimed. |
| SA-030 | P1 — corrected in Wave 6 | Inventory/Progression ownership table still assigned match reward calculation to RewardService | The table grouped calculation and idempotency under RewardService and referenced EconomyService for reward policy, while current MatchResultsRepository and RewardService contracts make RewardPolicy the calculator and RewardService delivery-only. | Split calculation and delivery into separate owner rows. RewardPolicy creates the immutable plan during result finalization; RewardService claims persisted delivery obligations through PlayerDataService. No numeric reward policy or owner-pending decision changed. |

These are residual documentation references, not a change to the canonical API design. Preserve the historical source-reconciliation material; the current API contracts and P0-D/P0-E/P0-K remain the controlling proposed design.


## 12. Wave 7 — API contract index and dependency metadata

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-031 | P2 — corrected in Wave 7 | Bootstrap dependency headers lagged the later source/constructor reconciliations | WaitingRoomBootstrap's top dependency list omitted MultiplayerConfig, MapVoteService, PlayerDataService, PlayerProfileSessionService and MonetizationService despite the later source reconciliation describing those constructed dependencies. WaitingRoomServer's top dependency list omitted MapVoteService and PlayerProfileSessionService despite its current constructor requiring them. | Reconciled both dependency headers to the later source records and added local revision notes. This is a documentation correction only; the MatchPlace composition remains incomplete and no runtime readiness is implied. |

Wave 7 also verified that the API Contracts index contains 41 unique canonical links with zero missing or unindexed canonical documents. Four double-period filenames are explicit moved compatibility stubs, not duplicate active contracts. See [[API Contracts/AFTERLIFE API Contract Inventory and Reconciliation Ledger]]. Exact cross-contract tuple/caller/source verification remains open.


## 13. Wave 8 — inventory transaction signature and consumer reconciliation

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-032 | P2 — corrected in Wave 8 | Inventory/Progression architecture note and standalone transaction addendum retained an older five-argument ApplyInventoryTransaction signature | The canonical InventoryService revision 1.4 and ResourceService/CraftingService consumers use the seven-argument envelope with sourceService and relatedContext. ShelterService described BuildableKit consumption but did not specify its exact call tuple. | Updated the architecture note to the seven-argument form; marked the standalone five-argument sketch as historical; added ShelterService revision 1.5 with the exact KitConsumeOperationId call and retry/commit boundary; added a consumer crosswalk to the API inventory ledger. Runtime call-site verification remains open. |

No inventory capacity, item quantity, recipe, buildable, reward, or economy policy was approved or changed.


## 14. Wave 9 — profile-session shutdown hook ownership

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-033 | P2 — clarified in Wave 9 | PlayerProfileSessionService.BeginShutdown could be read as a competing global shutdown owner | Its method list exposed BeginShutdown(deadlineContext), while ShutdownCoordinator separately owns global BeginShutdown/BindToClose/drain ordering. Later lifecycle sections already said PlayerProfileSessionService delegates release and does not register another BindToClose, but the participant-hook meaning was not explicit. | Clarified BeginShutdown as a participant-local callback invoked by the single ShutdownCoordinator. PlayerDataService remains the lease-release executor. The short ProfileSessionService dependency alias remains a source-injection verification item, not an asserted duplicate instance. |

No lease duration, retry limit, queue policy, retention value or owner approval was changed.


## 15. Wave 10 — ObsidianMultiSync merge and root-path authority

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-034 | P1 — root authority resolved; local Obsidian inventory remains blocked | ObsidianMultiSync merged a vault snapshot containing a nested repository mirror and root-level underscore aliases | Merge commit `c953a62e9ae8d8059ef3bc4cca9b65a01a59f587` (message `sync: merge remote changes`) joins snapshot parent `47235639d9ba6b224efaf26f321802b60083cf03` with canonical-root parent `088c5bc50aa0547d76573c1cdba07efc6385f76`. The incoming parent has 366 paths: 357 under `obsidian-afterlife/` and nine root-level Markdown docs. The merged tree has 723 paths/647 Markdown/76 SVG, comprising the 357-file canonical root, 357-file nested mirror and nine root aliases/snapshots. Five representative nested files normalize to exact canonical content after CRLF/LF normalization; full mirror equivalence is not yet certified. The snapshot contains no `.obsidian/` configuration or binary attachments. | Preserve all paths. Record the nested mirror and root aliases as a sync/path-authority issue. Human confirmation is required for actual vault root and whether the nested repository should be excluded from future sync. Do not delete or rename anything. |
| SA-035 | P2 — corrected in Wave 10 | Root-level sync snapshot contained two master-rule lines absent from the canonical master file | `Always_follow_this_rule_no_matter_what.md` includes the additional source lines “Add sources whenever possible in the vault so we can reduce redundancy” and “Explain your reasoning and update information when you do, why you think something”. The captured wording is incomplete. | Restored both lines verbatim in the canonical master rules with snapshot provenance. No completion or interpretation was added. |

The full recursive link scan was interrupted by this merge: 64 of the prior 319 Markdown paths had been processed before the tree changed. Later batches ran against the 647-path tree and cannot be combined into a complete scan. The owner has since confirmed root-level vault main as the current working authority; a fresh full scan is still open because the nested mirror must be excluded from unique-document counts and local-only vault files remain unavailable.

The sync commit is evidence that an ObsidianMultiSync process wrote a repository snapshot; it does not prove the local Obsidian app is fully synchronized, the vault is complete, or `.obsidian`/untracked attachments are represented.


Post-merge validation note for SA-034: a targeted scan of nine Wave 10 root documents found 14 ambiguous basename wiki links caused by the nested mirror; no missing target was confirmed in that sample. The prior 1,052 targeted links across Waves 4–9 were checked before this merge and do not certify the merged tree. Full post-merge scan is pending path-authority confirmation.


## 16. Wave 11 — Research source-window precision

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-036 | P2 — corrected in Wave 11 | Roblox Replay platform scale figures could be read as full-year 2026 totals | The 15 Dec 2026 Replay article reports 130M+ DAU and 90B+ platform hours with footnote 1 specifying **as of 30 Sep 2026**. Its search analysis uses Jan 1–Oct 31, 2026, with top-search analysis based on a 1% random sample. Q3 shareholder letter's 138M is average DAUs for Q3, a different measure. | Corrected the Research source ledger to state the exact cutoff and separate windows; recorded the distinction in [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research Source Verification Delta Wave 11]]. No Ruined Season metric or decision was inferred. |

Wave 11 also verified Creator Hub D1/D7/D30 cohort definitions, Roblox's 28-day discovery signal description, the Q3 shareholder letter, GameAnalytics Roblox sample/denominator, Mobile/PC sample scope and the 12 Oct discovery-measurement discontinuity. Broader claim-by-claim review remains open.


Wave 11 post-merge structural sample: eight documents, 342 wiki links and nine Markdown links; 15 basename links were ambiguous due to the nested mirror, with zero missing targets. This is a targeted sample only, not a full tree scan.


## 17. Wave 12 — Current market and asymmetric-horror competitor research

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-037 | P2 — research scope clarified | Platform-scale Roblox and third-party benchmark data must not be interpreted as Project 001 demand or target metrics | The new market/platform delta records Roblox Replay search/co-play/discovery indicators and GameAnalytics 2026 benchmark statistics. The latter's retention sample is 500+ experiences with at least 1M MAU; device coverage comes from a different 17,000+ game integration pool. None represents Ruined Season's own cohort or forecast. | Added denominator, date-window and evidence-scope caveats to [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]]. Actual project retention remains unmeasured. |
| SA-038 | P2 — positioning hypothesis, not approved decision | 1-vs-all horror is an established Roblox category; genre membership alone is not a unique proposition | Official public descriptions of Forsaken and Violence District describe killer-versus-survivor loops. Roblox also previewed Monster in the Mansion as asymmetrical survival horror. The potential difference is Ruined Season's two threat fantasies, especially a player-controlled environmental disaster in The Forgotten Valley, alongside the Warden in The Hollow Forest. | Created [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]] and assigned R-096. Differentiation remains a testable hypothesis; no product positioning, design scope or feature was owner-approved by the research. |

No player-count, mode, role ratio, queue, win-condition, reward, monetization or matchmaking decision was approved by this wave.


## 18. Owner authority resolution and Wave 12 status — 2026-12-26

The owner explicitly confirmed:
- The Obsidian vault is the single source of truth.
- The correct GitHub update to the vault proves the configured synchronization path worked.
- The root-level vault representation on main is the current working surface for this task.

This resolves the root-versus-nested authority choice for current work. It does not authorize deletion of the nested mirror or root aliases. The nested mirror remains preserved as historical material pending normalized pairwise disposition. The local Obsidian application's untracked files, settings, plugins, canvases and attachments remain uninspected.

### Wave 12 source/organization findings
- The latest root tree contains 812 tracked paths: 676 Markdown, 76 SVG and 60 other. Root is 455 files (357 Markdown/38 SVG/60 other); nested is 357 files (319 Markdown/38 SVG).
- The Research folder contains 97 Markdown documents. The document disposition ledger now links all 97, including R-095 and R-096 for current Ruined Season market/platform and asymmetric-horror competitor research.
- The current corpus contains 348 substantive root Markdown notes after treating the nine root-level underscore files as aliases/snapshots for separate preservation review; 251 non-Research notes remain for document-level disposition after the 97 Research notes.
- A representative root/nested sample confirms mixed content: some pairs normalize exactly after line-ending/trailing-whitespace normalization; other pairs (including Vault Home, Project Overview, Game Design and selected code/navigation/checkpoint records) differ substantively. Do not treat the nested tree as a uniform line-ending conversion.
- [[Templates/Game Project Folder Blueprint]] now defines the repeatable folder and authority boundary for future game projects. Ruined Season's older subject-domain corpus remains under its existing canonical subject paths pending controlled migration.

### SA-037 / SA-038
The market/competitor research findings are recorded in this audit. Public horror search demand and 1-vs-all competitor examples are category context, not Ruined Season demand, private performance or proof of a differentiation advantage. The two threat fantasies remain a testable positioning hypothesis, not an owner-approved product decision.

**Remaining gates:** the 251 non-Research root notes, nine aliases/snapshots, full metadata/link/embed/asset review, normalized reconciliation of all 357 nested pairs, and local Obsidian inventory remain open. No historical copies were deleted.


## 19. Wave 13 — Current-facing trend synthesis rename

| ID | Severity | Finding | Evidence and assessment | Disposition |
|---|---|---|---|---|
| SA-039 | P2 — corrected | A current project research navigation link used the Ruined Season title before a canonical note existed, while the underlying source filename still used the former game name | The note is a dated 2019–2026 cross-platform trend synthesis. Its body translated trends to the former Project 001 identity. This created an unresolved current-facing link and inconsistent project naming. | Created [[Research/2026-12-26 Eight-Year Trend Synthesis and Ruined Season Design Translation]] with current-facing project name, retained the former path as a compatibility stub, updated navigation, and recorded provenance. The original pre-rename content remains in Git history. |
 
The project-facing note remains a research synthesis, not an approved design, not measured player preference, and not implementation evidence. The 2019–2026 historical observations and source windows were retained.


## Dated authority amendment — 27 December 2026

This audit is a historical Wave 1–10 snapshot. Its statement that OD-001 through OD-059 were Pending was accurate for its original review point and is not the current count. The consolidated owner register subsequently added OD-060; the current count is **60 Pending / 0 Approved / 0 Rejected**. No earlier decision was approved or rejected by that amendment.

Current title authority is confirmed as **Ruined Season** by the owner-directed Official Project Rename and Development Intelligence Policy and accepted portfolio decision DI-DEC-0002. Older Library artifacts labelled “Ruin Season” are preserved historical snapshots, not current naming authority.

The only tracked Art Direction Bible explicitly marked approved is the historical AFTERLIFE v1.0 document. No Ruined Season-specific reissue or adoption was found in the current authority set; treat it as historical reference only pending explicit owner approval. This amendment supersedes any current-facing interpretation of the historical audit that would treat it as an approved Ruined Season Bible.


## Match-structure authority amendment — 27 December 2026

Historical finding SA-010 described the later 8–12 direction as the current direction. That status is superseded by the current Design Reconciliation correction and OD-060: both the 5–9 and 8–12 / one-threat proposals remain historical alternatives, with no owner-selected match structure. The current Project 001 register records OD-060 Pending. Preserve the original SA-010 chronology, but do not use its former disposition as current authority.


## Current decision-count amendment — 27 December 2026

The historical SA-010/OD-059-era audit count is superseded for current status. OD-060 (match structure), OD-061 (Ruined Season art-direction authority) and OD-062 (shared material library scope/ownership) are all Pending. Current owner register count: **62 Pending / 0 Approved / 0 Rejected**. No art or match design was approved by these tracking additions.


## Current owner approval amendment — 27 December 2026

The prior 62 Pending / 0 Approved snapshot is superseded. The owner has approved OD-001 through OD-064; current Project 001 register status is **0 Pending / 64 Approved / 0 Rejected**. OD-060 now requires a two-player start (one Survivor plus one human-controlled Threat Controller) and scaling to larger populations; exact maximum, ratio and additional-controller rules remain unspecified. OD-061 establishes [[Art/Ruined Season Art Direction Bible]] as the governing visual authority adapted from the historical AFTERLIFE source. OD-062 separates reusable portfolio-wide material standards from Ruined Season-specific material mapping. Preserve earlier audit findings as historical snapshots, not current status.


## Current decision-status reconciliation — 27 December 2026

The 62 Pending / 2 Approved statement in the earlier reconciliation is a superseded review-time snapshot. The current canonical owner register, the owner approval provenance record and the completed OD-060–OD-062 migration establish **0 Pending / 64 Approved / 0 Rejected**.

- OD-060 approves the two-player start floor and scale-up to larger populations; maximum population, role ratio and additional human-controller policy remain TBD.
- OD-061 approves [[Art/Ruined Season Art Direction Bible]] as the governing Ruined Season art authority, adapted from the preserved historical AFTERLIFE Bible.
- OD-062 approves the split between [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]]; the original mixed-scope material record is preserved as an archive snapshot and compatibility index.
- OD-063/OD-064 remain approved.

Preserve older audit counts as historical chronology only. The approvals do not establish runtime implementation, testing, release readiness or human playtest authorization.


## Final owner approval status — 27 December 2026

The canonical owner register's final approval commit is fe043ed289061c72db05f0d3275eed66f3290dfb (repository owner enginejank-arch). It records **0 Pending / 64 Approved / 0 Rejected**. OD-060, OD-061 and OD-062 are approved as detailed in the owner register and OD-060–OD-062 Vault Migration Report; OD-063/064 remain approved. Earlier 62/2 counts in this record are historical snapshots and are superseded. Source implementation, verification and release gates remain separate.

| SA-040 | P2 — corrected current inventory | Generated Asset Packs count remained stale in the current Product Authority and Asset Lifecycle Map after the subtree recount | Earlier Wave 5 records correctly describe their 2026-12-26 snapshot as 54 canonical pack documents / 41 root-level briefs. The current Generated Asset Packs index and later recursive-tree recount establish 99 Markdown files: 56 canonical pack documents (43 root-level briefs + 13 nested animation notes), 40 compatibility stubs and three navigation/index documents. The 38 SVGs are source studies, not additional pack documents or finished Roblox assets. | Updated the current Product Authority and Asset Lifecycle Map to 56 / 99 and clarified that earlier 54-count records are historical snapshots. Keep all 56 entries in written-brief/concept lifecycle until per-asset rights, binary, import, runtime and approval evidence exists. |
