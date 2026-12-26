# AFTERLIFE — Semantic Authority and Contradiction Audit

**Audit date:** 26 December 2026  
**Original Wave 1 inventory snapshot:** `enginejank-arch/obsidian-afterlife` · `main` @ `2f01c02f6d59c452d2858ce6d9ce13ee38796a13` — 352 tracked files / 314 Markdown documents / 38 SVG files / 0 Lua or Luau files / 14 top-level folders / 10 root Markdown documents.  
**Latest dashboard inventory:** 353 tracked files / 315 Markdown documents / 38 SVG files / 0 Lua or Luau files / 14 top-level folders / 10 root Markdown documents (as recorded in `AFTERLIFE - Project Dashboard.md`; not a fresh recursive tree enumeration in this wave).  
**Status:** Waves 1–4 are recorded; the full 315-document semantic audit remains in progress. This is not a completed semantic certification of all 315 current documents.  
**Execution boundary:** Vault-only documentation. The Project 001 source repository remains read-only. No source edits, tests, Studio execution, playtests, publishing or deployment.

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
| SA-001 | P0 — owner review | Master-rules authority conflict | `Always follow this rule no matter what.md` says the Vault is “the source of all truth.” Portfolio governance and the Unified Knowledge Map distinguish approved requirements, committed source, static audits, runtime evidence and research. The Vault cannot be the sole factual authority for what code is committed or what runtime behavior has been verified. | **Do not edit the master-rules file.** Its own instruction says not to change master rules without a human. Owner decision required: clarify that the Vault is the canonical knowledge/requirements authority while source repositories and execution evidence remain authoritative for their respective facts. |
| SA-002 | P1 — corrected in this wave | Stale continuation instruction in the large repository review | `AFTERLIFE - Repository Review and Continuation Plan 2026-12-26.md` ends with “Current next actionable item: Order 1: source-of-truth register,” although the source-of-truth register, transfer, profile, gameplay, result, map, client and owner-decision work has since been produced. It also contains earlier queue statements that later sections correct. | Added a historical-snapshot notice at the top. Preserve the original chronology; current work order is governed by the Dashboard, latest continuation checkpoint and this audit. |
| SA-003 | P1 — corrected in this wave | Stale Vault commit pointer | The Canonicalization Register and current continuation checkpoint cited Vault main at `5d153402...`, while the verified baseline for this wave is `2f01c02...`. | Updated both references to identify the 2f commit as the dated inventory/pointer snapshot, not a self-updating “current” ref. |
| SA-004 | P1 — corrected in this wave | Audit header contradicts its later current-corpus result | The Vault Index Coverage Audit header still said the 300-document scan was current and a fresh 306-document scan remained open. Its later section 18 states that baseline-plus-delta validation covers all 314 documents with zero unresolved/ambiguous wiki links and zero unresolved local Markdown destinations. | Updated the summary status to reflect the 314-document baseline-plus-delta result while retaining the historical scan chronology and explicit external/semantic limitations. |
| SA-005 | P2 — corrected in this wave | Incorrect Wave 2 brief count | The Visual/Audio Ranking Integrity Re-Audit says there are 12 cosmetic Wave 2 briefs. The Wave 2 source contains 11 distinct brief IDs: seven visual and four audio (some headings combine two IDs). The 12 detailed feature specifications are a separate 8-visual/4-audio feature portfolio. | Corrected the Wave 2 count to 11. Keep feature packages, cosmetic candidates and Wave 2 written briefs as separate categories. |
| SA-006 | P2 — open | Metadata standard is not consistently applied | Templates/README requires substantive records to declare scope, status, canonical subject, authority, owner, date/version, dependencies, evidence and next action. Several high-authority navigation/overview records use abbreviated metadata; some substantive contracts have version/status but omit owner, review date, canonical location or explicit supersession. Some omissions are reasonable for navigation pages, but there is no corpus-wide conformance ledger yet. | Do not mass-edit mechanically. Create a per-document metadata gap register in later waves; apply full identity fields to substantive specifications/decisions/contracts and a lighter profile to indexes. |
| SA-007 | P2 — open | Appended chronology has uneven supersession cues | The large repository review and several dated architecture handoffs accumulate later corrections and new findings. A top-level historical notice now protects the repository review, but not every internal checkpoint/section has a local “superseded by” cue. | Preserve all dated sections. In later waves, map each still-referenced checkpoint to its successor and add local supersession links only where ambiguity is demonstrated. |
| SA-008 | Verified boundary | MatchResultsRepository versus RewardOutboxRepository | Earlier P0-B material proposed a separate outbox. P0-E, P0-K, MatchResultsRepository, RewardService, MatchPlaceBootstrap, ShutdownCoordinator and the canonical architecture register now consistently make MatchResultsRepository the proposed V1 owner of Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. RewardOutboxRepository is explicitly a future non-authoritative materialization alternative. | No correction needed. P0-B is labelled historical/superseded and the outbox contract is labelled non-authoritative for V1. Preserve both for provenance. |
| SA-009 | Verified boundary | Project-specific contracts versus portfolio shared systems | API Contracts explicitly scope service contracts to Project 001. SH-001–SH-003 are governance foundations; SH-004–SH-007 remain technical candidates with no adoption. Project 001 has a separate adoption register. | No correction needed. Do not promote game-specific contracts to Shared Systems without a versioned reuse/security/compatibility review. |
| SA-010 | Verified boundary | Legacy player-count conflict | Legacy design records contain earlier 5–9 and 8–12 proposals. Current Project 001 design/decision navigation preserves the conflict as historical and points to the later 8–12 direction; the old documents are not silently promoted. | No mass rewrite. Preserve legacy text and keep its historical status explicit. Revisit only if an owner decision changes the current player-count policy. |
| SA-011 | Verified boundary | V1 implementation and design truth | Dashboard, project home, architecture authority and source registers consistently state that V1 is not functional, operational or monetized. Missing runtime modules/assets and pending owner decisions are not described as implemented merely because contracts/prototypes exist. | No correction needed. Maintain this distinction in every future status update. |
| SA-012 | Verified boundary | Retention and research evidence limits | Research authority and retention records state that AFTERLIFE D1/D7/D28/D30 are Not measured; public competitor/platform metrics are context, not private game telemetry. Research and product workboards state that no autonomous agents, live experiments or implementation were launched. | No correction needed. Continue to keep public proxies, hypotheses and measured AFTERLIFE results separate. |
| SA-013 | Verified count | Generated asset pack inventory | The Generated Asset Packs index claims 54 pack documents plus itself. The current tree contains 54 Markdown pack documents beneath that folder, excluding the index. | Count confirmed. Continue to describe these as written briefs/prompts unless a binary asset, provenance/license and import/runtime record exists. |
| SA-014 | P2 — open | External evidence and asset reachability | Structural path checks do not establish that external URLs, remote images, Creator Hub assets, licenses or source links remain reachable/current. Research method notes contain appropriate caveats, but no current comprehensive link-reachability ledger exists. | Separate later verification wave. Do not label a URL or asset “verified” without a dated check and recorded evidence. |
| SA-015 | P2 — corrected in this wave | Unsupported expanded idea-bank totals | `Research/2026-12-26 Deep Trend Intelligence Addendum.md` claimed 1,030 visual and 1,020 audio prompts in expanded variants. Six canonical visual/audio source, generated and distinct-concept files were counted; each contains exactly 1,000 numbered entries. No separate file-level evidence for the 1,030/1,020 totals was identified. | Corrected the addendum to retain per-file counts and prohibit an aggregate unique-prompt total until overlap is measured. |
| SA-016 | P2 — corrected in this wave | Project 001 design section mislabeled as portfolio-wide architecture | `Research/2026-12-26 AFTERLIFE Visual Audio and Retention Decision-Grade Deep Dive.md` scoped itself to Project 001 but titled its player-information design proposal “Portfolio-wide architecture.” Shared Systems SH-006 remains a candidate and has not been promoted. | Retitled the section as a Project 001 proposal and explicitly stated that it is not a portfolio-wide standard or SH-006 promotion. |
| SA-017 | Verified boundary | Written asset briefs versus actual assets | Ten consecutive Generated Asset Pack records (003–012) consistently describe design-only specifications and explicitly avoid claims of finished assets, imports, tests or release. The index separately requires provenance/license and binary-output evidence before asset-existence claims. | No correction needed. Keep each of the 54 pack documents in the written-brief lifecycle state until actual asset records exist. |
| SA-018 | Verified boundary | Client/HUD concepts versus production client runtime | The client authority map, HUD systems and screen expansions consistently label their contents as proposals and state that the production `src/client`/`src/shared` tree and integrated HUD are absent. The “owner approved” phrase in HUD expansion is a quality-gate prerequisite, not a claim of approval. | No correction needed. Do not promote screen concepts or prototype UI into runtime status without approved implementation and verification. |
| SA-019 | P1 — corrected in this wave | Reward calculation versus delivery ownership drift | The RewardService contract, MatchResults/ReturnToHub contract, MatchPlaceBootstrap addenda and older Inventory/Gameplay ownership tables retained wording that assigned calculation to RewardService/EconomyService or MatchService, while later revisions 1.3–1.7, MatchResultsRepository and P0-K assign pure versioned calculation to RewardPolicy during immutable result finalization and delivery-only work to RewardService. | Corrected the top-level RewardService dependency, purpose, calculation boundary and API proposal; MatchResults/ReturnToHub ownership wording; MatchPlaceBootstrap; and Inventory/Gameplay ownership tables. Marked the broad gameplay integration contract as superseded for result/reward/return ownership. Preserve old source behavior as explicitly legacy; no implementation authorized. |
| SA-020 | P2 — open | PlayerDataService revision chronology is ambiguous | `PlayerDataService - API Contract.md` contains a proposed revision 1.3 section followed by a “Source lease, ordered queue and grant fingerprint reconciliation” section labelled proposed revision 1.1, then revision 1.2. The labels do not provide a monotonic or unambiguous precedence sequence, although the later P0-J addendum points to P0-K as current design authority. | Do not renumber historical addenda without a versioning decision. Establish a dated amendment index or explicit supersession chain in a future safe pass; retain P0-K as the canonical lifecycle reconciliation pointer. |
| SA-021 | P1 — corrected in this wave | MatchPlaceBootstrap stale result/reward/return ownership wording | The contract's original ownership paragraph grouped outcomes/results/lifecycle under MatchService and an integration addendum assigned reward calculation to RewardService. Later source-aligned P0-D/P0-K and API revisions split immutable result finalization, aggregate durability, pure reward calculation and delivery into separate owners. The earlier Match Gameplay Integration and Readiness Contract and Inventory/Progression ownership table also retained stale RewardService calculation ownership; both were reconciled and the former marked superseded for these domains. | Corrected the top-level ownership paragraph and bootstrap integration addendum to match the current proposed architecture. No source implementation or owner policy was changed. |

## 3A. Wave 4 — API ownership and lifecycle reconciliation

**Coverage:** targeted contract-by-contract review of the API index, MatchPlaceBootstrap, MatchRuntimeService, MatchArrivalService, MatchResultsRepository, RewardService, ReturnTransferBackend, ReturnArrivalService, PlayerDataService, ObjectiveService, EscapeCoordinator, MatchResults/ReturnToHub, and architecture reconciliations P0-D and P0-K. This is a targeted high-risk crosswalk, not completion of all 46 API contracts or all 52 Architecture documents.

**Verified alignment:**
- MatchArrivalService records per-player arrival; MatchBackend derives match-level transfer state; it does not independently complete the roster.
- Profile sessions must subscribe before arrival events are produced; MatchRuntime/roster admission consumers must be connected before MatchArrivalService starts.
- MatchResultsRepository is the proposed single durable owner of immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger for each MatchId.
- PlayerDataService remains the sole profile writer; profile grant tombstones and aggregate ledger acknowledgement form a two-ledger idempotency protocol.
- ReturnTransferBackend transports one participant; ReturnArrivalService validates destination admission; LobbyService restores membership only after durable confirmation.
- EscapeCoordinator validates an individual extraction; SurvivorStateService owns per-player Escaped state; ObjectiveService owns extraction readiness; MatchService applies the approved match-level victory policy.
- MatchRuntimeService's current pre-start departure handling, retry behavior and async generation fencing remain source gaps, not runtime capabilities.

**Corrections made:** RewardService and MatchPlaceBootstrap top-level wording was reconciled to the current proposed split: RewardPolicy calculates during immutable result finalization; RewardService delivers persisted grant obligations. MatchService no longer claims immutable result persistence as an undifferentiated responsibility.

**Remaining high-risk items:** PlayerDataService amendment numbering/supersession is ambiguous (SA-020); owner approval remains pending for lease timing, retry/retention, pre-start roster abort policy, disconnected participant eligibility, result/reward policy and return fallback. No owner decision was approved.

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
| Architecture | 52 | Canonical authority, source register, owner register and P0-A–P0-K high-priority reconciliations sampled/reviewed; Wave 4 revisited P0-D/P0-K | Review every remaining handoff/reconciliation for stale proposed authority, repeated decisions and source-ref drift |
| API Contracts | 46 | Core transfer, profile, gameplay, result/reward, map, role, client and shutdown contracts reviewed; Wave 4 targeted 12 high-risk contracts and two architecture reconciliations | Complete remaining contract-by-contract tuple/version/dependency and owner-status crosswalk |
| Research | 92 | Wave 1 authority/method/retention/product synthesis plus Wave 2 review of 20 dated trend/competitor/retention records; six 1,000-entry banks counted per file | Review remaining dated deltas, source claims, duplicate concepts, freshness, denominators and evidence links |
| Products | 63 | Product authority, portfolio, specifications, cosmetic shortlist, addenda, Wave 2 briefs and pack index reviewed | Review every product/asset-pack record for count, provenance, lifecycle, overlap and approval status |
| Design | 13 | Client authority route plus six HUD/client design records sampled | Full screen-state, HUD, accessibility and prototype-vs-runtime consistency pass |
| Games and legacy | 11 | Project home, specification/decision indexes and legacy player-count boundary reviewed | Complete per-document scope/status and supersession review |
| Art / Audio / Code | 13 | Domain entry points plus two art specs, audio-controller prototype review and Code boundary reviewed | Verify every production item’s provenance, rights, asset existence and runtime status |
| Templates | 5 | Knowledge template and filing standards reviewed | Check template consistency, mandatory/optional fields and examples |
| Cross-cutting | All 314 | Authority and lifecycle spot-checks | Complete semantic overlap/contradiction matrix and metadata conformance ledger |

**Completion gate:** do not mark the 314-document semantic audit complete until every Markdown document has a recorded review disposition (reviewed/no issue, finding ID, historical, index/template, or explicitly out of scope), all findings have an owner/status, and a final cross-document reconciliation has been performed.


## 8. Canonical navigation and evidence links

- [[AFTERLIFE - Project Dashboard]] — current portfolio and V1 status.
- [[AFTERLIFE - Unified Knowledge Map]] — scoped authority hierarchy.
- [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]] — filing, preservation and lifecycle rules.
- [[2026-12-26 AFTERLIFE Current Continuation Checkpoint — Source and Vault Reconciliation]] — dated source/Vault checkpoint.
- [[2026-12-26 AFTERLIFE Vault Index Coverage and Integrity Audit]] — structural integrity evidence and limitations.
- [[Architecture/AFTERLIFE Architecture Canonical Authority and Conflict Register]] — Project 001 architecture precedence and supersession.
- [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]] — committed-source to contract traceability.
- [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]] — 59 pending owner decisions.
- [[Research/00 - Research Authority and Evidence Map]] — research evidence hierarchy.
- [[Products/README - Products]] — Project 001 product and asset lifecycle route.

## 9. Next ordered actions

1. Owner review of SA-001 before any change to the master-rules document.
2. Continue the remaining architecture/API contract crosswalk; preserve all 59 pending owner decisions.
3. Review the Research corpus in bounded domain batches; verify claims against their cited sources only where evidence is available.
4. Review Products and all 54 written asset packs for taxonomy, provenance, duplicate authority and lifecycle accuracy.
5. Complete Design, Art, Audio, Code, Games/Legacy and Templates passes.
6. Reconcile PlayerDataService amendment numbering and add explicit supersession metadata without rewriting historical design decisions.
7. Build the metadata conformance ledger and semantic-overlap matrix.
8. Run final full-corpus structural validation and update the Dashboard only with verified counts and coverage.

**Current status:** Waves 1–4 findings are recorded; the full 315-document semantic audit remains in progress. No owner policy, product, monetization or V1 scope decision has been approved by this audit.
