

---

## Current continuation checkpoint — source/Vault reconciliation (2026-12-26)

**Status:** Design/documentation only. **No source implementation, tests, playtests, Roblox Studio execution, deployment or production operations.** This checkpoint updates the continuation record after reading the connected Vault and source repositories. It does not promote proposed contracts to owner-approved decisions or production-ready state.

### Repositories and evidence reviewed

- Vault: `enginejank-arch/obsidian-afterlife`, branch `main`.
- Game source: `enginejank-arch/Afterlife`, branch `main`.
- Source baseline reviewed at commit `4902e9a5d43ac4eb25a889bb10dc56665f05e950`.
- Vault source pointers and static reviews were used as evidence; no runtime behavior was inferred.

### Confirmed source state

1. **Multiplayer foundation:** committed server-side lobby, matchmaking, transfer and profile primitives exist. The two bootstrap boundaries and Rojo mappings are server-only.
2. **MatchPlace composition:** `src/match/MatchPlaceBootstrap.server.lua` currently constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not compose/start the complete gameplay graph or MatchRuntimeService.
3. **Unwired existing services:** MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RoleService, RoleHistoryStore and RewardService are present as source modules but not constructed as the complete MatchPlace graph in the current bootstrap.
4. **Missing policy dependencies:** MatchService requires RewardService and a DisconnectPolicy; RewardService requires a RewardPolicy. The policy modules are not tracked in source. The exact policy recommendations in Research/68 and the outcome-policy contracts remain proposals until owner approval.
5. **Missing gameplay source:** InventoryService, ResourceService, CraftingService, ShelterService, ThreatService, MatchResultsService, ReturnToHubCoordinator, MatchRecordRepository and trusted world-interaction adapters are not present as runtime source modules. Their Vault contracts/designs are not implementation.
6. **Client/shared absence:** no `src/client` or `src/shared` runtime tree or client Rojo mapping is present. The existing client architecture, HUD, input, camera, animation and audio notes remain design material; the AudioController prototype review records its own static lifecycle/accessibility gaps.
7. **Maps/content:** server-side MapLoader expects authored map templates and stable marker folders; both maps' production templates/assets and fully reconciled content catalogs are not present in source.
8. **Configuration/monetization:** zero PlaceId sentinels are still described in the source README. The MonetizationCatalog's empty DeveloperProducts/GamePasses tables are intentional and must remain empty until real published Creator Hub identifiers and approved grant definitions exist.
9. **Durability/integration risks:** MatchBackend and MatchRecordRepository ownership/tuple semantics require reconciliation; disconnected-player reward durability conflicts with profile-session release; the result/reward/return outbox and pre-start roster-loss policies require final cross-contract alignment.
10. **No runtime claims:** this is a static, repository-based design checkpoint. Nothing in this note means the game has compiled, run, been tested, or is ready for players.

### Ordered continuation queue — refreshed after source/Vault reconciliation

All tasks below remain design/research only under the current directive. "Design complete" means the Vault artifact and contract reconciliation exist; it does not mean owner approval, source implementation or runtime readiness.

| Order | Priority | Work package | Current design/research status | Remaining blocker |
|---:|---|---|---|---|
| 1 | P0 | Source-of-truth register | Design complete; 19 committed server service modules, bootstraps, Rojo mappings, missing systems and contract authorities mapped | Owner approvals and future source implementation |
| 2 | P0 | MatchBackend/MatchRecordRepository | Phase A single-writer/facade design and exact transfer tuples recorded; MatchArrivalService facade path reconciled | Owner approval of facade/migration/retention and future implementation |
| 3 | P0 | MatchPlace dependency/readiness | Exact constructor matrix, event order, readiness gates, pre-start roster loss and shutdown design recorded | Owner policy approval and future implementation |
| 4 | P0 | Profile ownership/rewards/receipts/shutdown | Lease token/generation, per-user FIFO, fingerprints, offline grant and single shutdown owner designed | Lease/queue/retry/retention budgets and owner approval |
| 5 | P0 | Immutable result/reward/return | MatchResultsRepository aggregate, exact finalization tuple, ReturnTransferBackend and ReturnArrivalService contracts drafted | Destination/party/retry policy and owner approval |
| 6 | P0 | Gameplay transaction contracts | Inventory/Resource/Crafting/Shelter/Objective/TrustedInteraction tuples and sagas normalized | Numeric/catalog policy and owner approval |
| 7 | P0 | Owner-decision brief | Consolidated 59-decision register created | Human approval; no unilateral decisions |
| 8 | P1 | Map/content manifests | Research/91 YAML source crosswalk, compiler/catalog contract and item/buildable ambiguity register created | Owner IDs, catalog values, assets and map authoring |
| 9 | P1 | Threat/combat/survivor/escape | Exact ability/effect/participant/escape tuples and domain owners reconciled | Victory/disconnect/downed/revive policies and numeric balance |
| 10 | P1 | Client/shared experience | RequestId/OperationId protocol, response/snapshot envelopes, 17 screens, HUD and accessibility reconciled | Owner protocol approval and future client/shared source |
| 11 | P1 | Monetization/economy | Cosmetic-first fairness, receipt fingerprints, catalog governance and empty-catalog truth documented | Real Creator Hub IDs, product/grant/pricing approval |
| 12 | P1 | Operations/analytics/privacy | Event dictionary, analytics limits, privacy, support, kill switches and incident design documented | Owner retention/access/budget approvals and operational implementation |
| 13 | P2 | Evidence-backed content pipeline | Competitor update/creator evidence refreshed; existing Top 50 and 1,000-item idea banks preserved | Remaining creator/shop/catalog gaps and asset production approvals |
| 14 | Release gate | Human playtest entry | G1–G9 readiness gates and hard playtest entry criteria documented | Complete operational/monetized V1, authorized verification and explicit owner gate opening |

### Current next actionable work

Continue non-blocked research/design in dependency order:
1. Close remaining creator and shop/catalog evidence gaps in Research/94/96 and the new competitor evidence refresh.
2. Complete the crosswalk from approved item/recipe/buildable/ability catalogs to both map manifests without inventing values.
3. Continue asset dependency/production briefs using existing registries and IDs.
4. Audit source/contract drift for each remaining required service and keep the source-of-truth register current.
5. Refresh release gates whenever a design dependency changes.

Owner-only decisions remain pending. Do not stop to ask for them unless a concrete error or required human input blocks the next non-blocked task. Never promote a proposal to approved or implementation-ready without the owner.
 
### Governance

- Vault repository is the target for this phase. Game source repository is read-only evidence for this checkpoint.
- No tests, test scripts, test execution, playtests, Studio execution, implementation or deployment.
- Do not claim a multi-agent swarm; use a multi-lens review register if several review perspectives are valuable.
- Every new concept is a proposal unless the owner explicitly approves it.
- Maintain the user's required order; do not skip ahead around dependencies.


### Order 1 complete — source-of-truth register

Created [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]] and indexed it in the Architecture README, Deep Research Navigation, Project Dashboard and Unified Knowledge Map. It maps the current 19-module source inventory, bootstraps/Rojo mappings, missing V1 systems, canonical Vault contract authority, source/contract conflicts and owner-decision state.

**Next:** Order 2 — MatchBackend/MatchRecordRepository single-writer reconciliation, beginning with the current facade and compatibility-preserving Phase A extraction. Source remains read-only; no tests or implementation.


### Order 2 progress — MatchBackend/MatchRecordRepository reconciliation

Created [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] and added proposed reconciliation addenda to the MatchBackend, MatchRecordRepository and MatchArrivalService API contracts. The design preserves MatchBackend as the public facade, MatchRecordRepository as sole private durable writer and MatchArrivalService as a facade consumer. Phase A preserves the current store/key/schema; Phase B remains a separate owner decision. Next: complete exact transfer state/result tuples and reconcile MatchCoordinator/MatchBackend/MatchArrivalService lifecycle semantics. No game source edits, tests or runtime execution.


### Order 2 progress — exact transfer tuples and readiness milestones

Added [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] and proposed exact tuple/state addenda to MatchBackend, MatchCoordinator, MatchArrivalService and MatchRecordRepository contracts. The source currently collapses partial transfer into Launched/Pending, does not persist per-player attempt identity, and allows retry processing while aggregate Pending. The design separates Partial/LaunchUnknown and requires exact definitive failure evidence. It also records that RosterCompleted fires before PlayerAdmitted for the final arrival and that profile/runtime readiness are separate gates. No source edits or tests.


### Order 3 progress — MatchPlace constructor and readiness reconciliation

Created [[Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] and added proposed source-alignment addenda to MatchPlaceBootstrap, MatchRuntimeService, MatchService and RewardService contracts. It records the exact existing constructor matrix, target missing-service graph, consumer-before-producer event order, readiness barriers, pre-start roster-loss and shutdown requirements. The current source remains read-only; no tests or implementation.

**Next:** Order 4 — profile ownership, receipt/reward interaction, durable reward outbox and shutdown drain contract reconciliation.


### Order 4 progress — profile, receipt, reward outbox and shutdown reconciliation

Created [[Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]], [[API Contracts/RewardOutboxRepository and Dispatcher - API Contract]] and [[API Contracts/ShutdownCoordinator - API Contract]]. Added proposed contract addenda to PlayerDataService, EconomyService/ReceiptHandler, RewardService and MatchPlaceBootstrap. The design covers token-fenced profile ownership, one FIFO queue per UserId, payload-fingerprinted reward/receipt ledgers, offline participant grant recovery and one bounded shutdown owner. No source code was changed and no tests were run.

**Next:** Order 5 — reconcile immutable result/reward/return records against MatchBackend's single-writer ownership and per-player transfer ledger.


### Order 5 progress — immutable result, reward and return aggregate

Created [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] and [[API Contracts/MatchResultsRepository - API Contract]]. Reconciled source Research/88's unified per-MatchId aggregate model: immutable Result + RewardPlan + mutable GrantDeliveryLedger + mutable ReturnLedger under one RecordRevision. The separate RewardOutboxRepository is explicitly an alternative/future materialization, not a second V1 authority. MatchRecordRepository remains the initial transfer writer. Return transport requires a separate approved adapter/facade and destination policy.

**Next:** reconcile the exact result finalization and return API tuples, including MatchService phase commit ordering and the ReturnTransferBackend/MatchBackend boundary. No source implementation or testing.


### Order 5 progress — exact result finalization and return tuples

Added [[Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]], [[API Contracts/ReturnTransferBackend - API Contract]] and [[API Contracts/ReturnArrivalService - API Contract]]. Updated MatchService, MatchResults/ReturnToHub, RewardService, MatchPlaceBootstrap and ShutdownCoordinator contracts. The target order is immutable Result + RewardPlan commit first, MatchService Results phase second, asynchronous grant delivery third, per-player return transport fourth, destination admission confirmation last. Current source remains unchanged and does not contain these modules.

**Next:** continue the remaining P1 content/catalog and client/runtime contract reconciliation in dependency order; keep all numeric values and owner policies unresolved until approval.


### P1 content catalog/compiler progress — 26 December 2026

Added [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]] and [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]]. The three source Research/91 YAML drafts remain design-only/runtimeReady=false. The crosswalk records current runtime projection gaps, missing catalog fields, kit/buildable ID ambiguity and missing Hollow Forest item definitions. All quantities, weights, costs, yields, timings, coordinates and asset IDs remain TBD.


### P1 client protocol progress — 26 December 2026

Added [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] and updated the Match Client and Remote Protocol contract. The design now distinguishes client RequestId from server-generated OperationId, defines Accepted/Succeeded/AlreadyApplied/Rejected/Conflict/Pending/Unavailable, binds snapshots to MatchId/MapVersion/domain revisions and defines same-ID recovery. Existing Research/95 17-screen set remains canonical. No client/shared source or remotes were created.


### Research continuation — competitor update/creator evidence refresh

Added [[Research/2026-12-26 AFTERLIFE Competitor Update Cadence and Creator Evidence Refresh]] and indexed it in Deep Research Navigation. The refresh uses current Roblox experience-page snapshots for five direct comparators and one official verified studio devlog. Existing Research/83/94/96 baselines were checked first; the new note adds a delta rather than duplicating the Top 50 or creator sample. Remaining creator and shop/catalog gaps are preserved.


### P1 trusted interaction, hazard and communication contracts

Updated the existing TrustedInteractionAdapter and MapHazardService ownership references, and added [[API Contracts/PingService - API Contract]]. ThreatService now routes environmental effects to MapHazardService, character effects to CombatService and structure damage to ShelterService. Generic item-use remains disabled until an approved item-effect owner exists.


### Order 6 progress — exact gameplay transaction tuple reconciliation

Created [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] and added proposed contract revisions for ResourceService, CraftingService, ShelterService, ObjectiveService and TrustedInteractionAdapter. The design standardizes Succeeded/AlreadyApplied/Rejected/Conflict/Pending/Unavailable, keeps OperationId in snapshots, corrects the BuildableKit placement handoff and makes objective progress depend on trusted server interactions or committed domain events. No source implementation or tests.


### P1 threat/combat/survivor/escape contract progress — 26 December 2026

Added [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] and proposed contract addenda to ThreatService, CombatService/SurvivorStateService, EscapeCoordinator and MatchService. Ability/effect IDs and statuses are now normalized; canonical participant snapshots replace duplicate ActiveSurvivorCount; final objective remains ExtractionReady and individual Escaped is a separate state. Downed/revive, victory threshold and disconnect/rejoin policies remain owner-controlled.


### Order 7 complete — consolidated owner decision brief

Created [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]] with 59 owner-only decisions, proposed defaults, alternatives and consequences. No owner decisions were made. Non-blocked research/design continues without waiting for approval; implementation and human playtesting remain closed.


### Research continuation — creator sample gap closure, Batch 3

Added [[Research/2026-12-26 AFTERLIFE Creator Sample Gap Closure Batch 3]]. New dated samples cover The Mimic, Pressure and Survive the Killer. The note distinguishes official Roblox page snapshots, secondary event trackers and creator-reported claims; public video views/likes are not treated as game acquisition or retention.


### Research continuation — Rainbow Friends evidence refresh

Added [[Research/2026-12-26 AFTERLIFE Rainbow Friends Update and Creator Evidence Refresh]]. The note records the first-party page update snapshot, partial secondary public activity history, small community-reported patch observations and a verified 2025 creator sample. No current 2026 creator sample was confirmed; left Unknown rather than inventing one.


### P1 map catalog crosswalk progress

Added [[Research/2026-12-26 AFTERLIFE Map Catalog Crosswalk Table and Open Definitions]]. It enumerates the full candidate catalog IDs and map node/zone/objective/interaction/extraction references, identifies missing item/buildable/recipe definitions and preserves all numeric values as TBD. No YAML or source files were changed.


### P2 asset dependency and production matrix

Added [[Architecture/2026-12-26 P2 Cross-Modal Asset Dependency and Production Matrix]] and indexed it in the Creative Production & Code Index. It maps server-authoritative gameplay events to existing MOD/VIS/AUD/W1/HUD concept families, defines cross-modal cue requirements and preserves asset lifecycle distinctions. No binary assets or source files were created.


### P0 lobby foundation/map voting reconciliation

Added [[Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] and [[API Contracts/MapVoteService - API Contract]]. Updated lobby/config/bootstrap contract addenda. Static review confirms one initial lobby vote implementation, random tie-break, no-vote leaves MapId unset, and delayed finalize is not bound to VoteId/VoteRevision. ReadinessPolicy AllReady and timing/rate-limit/recovery values remain provisional. No source edits or tests.


### P0-B role history persistence ownership correction

Added [[Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] and [[API Contracts/RoleHistoryStore - API Contract]]. Corrected RoleService to depend on RoleHistoryStore rather than PlayerDataService. Dedicated fairness history uses per-user versioned records and per-match selection claims; its retention/cleanup is separate from profile lease/queue ownership.


### P0-B PlayerProfileSessionService contract

Added [[API Contracts/PlayerProfileSessionService - API Contract]] and updated MatchPlaceBootstrap/PlayerDataService contract references. It records current PlayerAdded/PlayerAdmitted load behavior, ProfileLoaded subscription ordering, PlayerRemoving release and duplicate cleanup. The proposed lifecycle routes release through the per-user queue and ShutdownCoordinator.


### ObjectiveService source/contract drift audit

Updated [[API Contracts/ObjectiveService - API Contract.]] revision 1.2 with source findings: legacy UpdateProgress/CompleteObjective require trusted internal-only use, FailObjective lacks dependent failure propagation, RequiredPlayers counts distinct contributors over objective lifetime, FinalEscapeComplete is team extraction readiness not individual escape, and MapVersion is not pinned. P0-C/P1 map docs now link the audit.


### P0-D MatchRuntimeService source/contract drift audit

Updated [[API Contracts/MatchRuntimeService - API Contract]] revision 1.2 with exact source gaps: pre-start PlayerRemoving is not handled, five-second retry is hard-coded, non-retryable failure kicks the roster without durable abort/return, Destroy lacks lifecycle-generation cancellation/partial cleanup, and async startup does not revalidate immediately before Active. These remain design findings only.


## Latest continuation status update — 26 December 2026

Additional static/design work completed after the prior checkpoint refresh:
- P0 lobby foundation: MapVoteService API contract added; LobbyPolicy readiness signature, LobbyService map-selection requirement, WaitingRoomServer dependencies and provisional config values reconciled.
- P0 persistence: RoleHistoryStore is now documented as a dedicated fairness-history store separate from PlayerDataService; PlayerProfileSessionService has its own lifecycle contract.
- P0-C: ObjectiveService source audit records trusted-progress, dependency-failure, RequiredPlayers and ExtractionReady gaps.
- P0-D: MatchRuntimeService source audit records pre-start departure, hard-coded retry, Kick-only failure, stale async completion and partial-cleanup gaps.
- P0-E: RewardOutboxRepository/Dispatcher references in canonical V1 contracts are superseded by MatchResultsRepository's unified Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate; the separate outbox document is retained as a future alternative only.
- P1 content: full map item/recipe/resource/buildable/threat/objective/interaction/extraction ID crosswalk saved; all missing definitions and ambiguities enumerated.
- P1 client: RequestId/OperationId, response status, revision-bound snapshot and PingService contracts reconciled.
- P2 production: cross-modal asset dependency matrix maps gameplay state to existing model/visual/animation/VFX/audio/HUD/accessibility families.
- Research: creator sample batches now include The Mimic, Pressure, Survive the Killer and a Rainbow Friends evidence note. Current 2026 Rainbow Friends creator sample remains Unknown; do not fabricate it. Official Survive the Killer page was refreshed to 26 December 2026.

### Current non-blocked next work
1. Continue official-source competitor shop/catalog research; do not enter games or treat creator claims as official store facts under the no-testing boundary.
2. Finish any remaining creator samples only where a dated, verifiable public source exists; otherwise mark Unknown.
3. Continue static source/contract drift review for remaining service APIs and keep the contract register aligned.
4. Refine existing asset dependency briefs and cue registries without assigning duplicate IDs or inventing binary asset status.
5. Preserve all owner decisions and numeric values as Pending/TBD until explicit approval.

The V1 remains non-functional, non-operational and non-monetized. No source implementation, tests, Studio execution, deployment or playtesting has occurred.

## Latest repository pointer confirmation — 26 December 2026

The source baseline recorded near the top of this checkpoint, `4902e9a5d43ac4eb25a889bb10dc56665f05e950`, is the initial review snapshot (15:31 UTC), not the current source head.

The current read-only repository pointers were subsequently confirmed as:

- **Project 001 source:** `enginejank-arch/Afterlife` · `main` @ `c3ead1ce57277879550c4d96e1f05c16aef8cee3` (20:35 UTC). This is the source ref recorded in the current Architecture Canonical Authority and Cross-Repository Source of Truth registers.
- **Knowledge Vault:** `enginejank-arch/obsidian-afterlife` · `main` @ `2f01c02f6d59c452d2858ce6d9ce13ee38796a13` (pre-semantic-audit baseline snapshot). Inventory at that snapshot: 352 tracked files, 314 Markdown documents, 38 SVG files, zero Lua/Luau files, 14 top-level folders and 10 root-level Markdown documents. The semantic-audit register adds one Markdown file; the post-merge baseline is 353 tracked files / 315 Markdown documents.

Use the Cross-Repository Source of Truth Register and Architecture Canonical Authority and Conflict Register for current source-to-contract detail. Preserve the original `4902e9a5` snapshot as historical evidence; do not present it as the current source head. The source repository remains read-only under this continuation boundary. No source edits, tests, Studio execution, playtests or deployment were performed.


## Latest Vault organization audit — 26 December 2026

The current organization continuation is [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]]. Wave 1 records high-authority semantic findings and safe documentation corrections. The full 315-document semantic review, metadata conformance ledger, remaining research/product/production batches and external URL/asset reachability remain open. This checkpoint's earlier continuation queue is preserved as a dated snapshot; use the Dashboard and semantic-audit register for the current organization work order.


## Wave 10 continuation checkpoint — ObsidianMultiSync merge

- Current merged GitHub tree: 723 paths / 647 Markdown / 76 SVG, composed of the canonical root (357 files/319 Markdown/38 SVG), a nested `obsidian-afterlife/` mirror (357 files/319 Markdown/38 SVG), and nine root-level underscore alias/snapshot documents.
- The nested mirror has the same 357 relative paths as canonical root. Five representative files compare exactly after CRLF/LF normalization; all-file equivalence is not certified.
- Seven root-level underscore docs exactly match canonical files; the root-level dashboard is stale; the root master-rule snapshot had two extra truncated lines, restored verbatim to canonical master rules with provenance.
- SA-034 is open: human confirmation is required for actual vault root and whether the nested repository folder should be excluded from sync. No copies were deleted, renamed or merged.
- The incoming snapshot contains no `.obsidian/` configuration or binary attachments. The sync commit is evidence of an ObsidianMultiSync snapshot event, not proof of complete/current local app synchronization.
- The full recursive link scan was interrupted after 64 of 319 Markdown paths before the merge changed the tree. Later batches used a different tree and do not form a complete scan. Re-run only after root/mirror authority is classified.

Next authorized work: preserve all files; complete a normalized nested-mirror equivalence check if needed; wait for owner decision on vault root/sync exclusion; then rebuild the structural scan against the confirmed snapshot and obtain a live-vault inventory.


## Post-PR53 inventory update

At the post-PR53 inventory snapshot (`58e7aa8fa5c8cbffdc15dfc3900807525f91889e`), the tree contained 724 tracked paths / 648 Markdown / 76 SVG: canonical root 367 files (329 Markdown/38 SVG, including nine root-level underscore aliases) and nested mirror 357 files (319 Markdown/38 SVG). The reconciliation note itself accounts for the one added canonical-root Markdown document after the initial 723/647/76 merge snapshot. Do not treat the merged path count as unique content.


## Post-PR54 inventory update

At the post-PR54 snapshot (`b7ee9a568b8756fb1d7383835eaf9046f554dd16`), main contained 725 tracked paths / 649 Markdown / 76 SVG: canonical root 368 files (330 Markdown/38 SVG, including nine root-level aliases) and nested mirror 357 files (319 Markdown/38 SVG). The Wave 11 source-verification note is the 95th Research Markdown document; the disposition ledger now includes it as R-095. The 95/95 gate is document-level only.
