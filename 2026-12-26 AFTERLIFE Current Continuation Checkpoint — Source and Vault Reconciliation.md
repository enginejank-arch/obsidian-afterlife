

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

### Ordered continuation queue

The order below is dependency-driven. Each task is design/reconciliation only under the current directive.

| Order | Priority | Work package | Required output / exit condition |
|---:|---|---|---|
| 1 | P0 | Establish one source-of-truth register | Record each system's owner, contract version, source status, evidence link, unresolved conflict and owner approval state. Preserve committed code as evidence; do not claim runtime behavior. |
| 2 | P0 | Reconcile MatchBackend and MatchRecordRepository | One durable record writer/owner; canonical identity, transfer/reconciliation tuples, partial arrival, expiry and restart recovery. Preserve unknown/uncertain outcomes. |
| 3 | P0 | Finalize MatchPlace dependency/readiness design | Constructor dependency matrix for every existing/missing service; consumer-before-producer event order; readiness gates; startup failure and reverse shutdown sequence; pre-start roster-loss state. |
| 4 | P0 | Align profile ownership, rewards and receipts | PlayerDataService/profile lease fencing, reward outbox, disconnected-player grant recovery, receipt callback ownership and shutdown drain; no duplicate writers or speculative release. |
| 5 | P0 | Reconcile match result and return records | Immutable result fingerprint/version, per-player reward grant, partial return ledger, idempotent replay and recovery using the canonical backend owner. |
| 6 | P0 | Reconcile gameplay transaction contracts | Inventory atomic transaction envelope and exact result tuples aligned across resource collection, crafting, shelter placement/repair and objective event ingestion. Pending/Unavailable remain uncertain. |
| 7 | P0 | Preserve and complete owner-decision brief | Explicit alternatives and consequences for disconnect/rejoin, partial roster/return, retention/expiry, shutdown budgets, survivor victory, reward values, private party continuation, PlaceIds and personal housing V1 scope. Do not select for the owner. |
| 8 | P1 | Author versioned map/content manifests | Align both map manifests to MapLoader/ObjectiveService schema; objective graph, resource nodes, shelter regions, item/recipe/buildable catalog, threat abilities, stable interaction marker IDs and streaming classes. Exact balances/assets remain TBD until approved. |
| 9 | P1 | Specify threat/combat/survivor/escape | Single owner per state/effect; threat ability telegraphs and counterplay; combat effect ledger; individual escape; survivor status transitions and disconnect/rejoin interaction. No numeric balance invented. |
| 10 | P1 | Complete client/shared experience design | Client snapshot/intent protocol, remote schema, input action map, screen/HUD state matrix, accessibility, camera, audio/captions and animation-state contracts. Keep hidden threat/player data server-only. |
| 11 | P1 | Complete fair monetization/economy design | Cosmetic-first catalog specification, entitlement and receipt ledger fields, refund/support flow, analytics, privacy, kill switches and pricing research. Do not add fake IDs or pay-to-win advantages. |
| 12 | P1 | Complete operations/analytics design | Event dictionary, privacy/retention matrix, correlation IDs, incident taxonomy, recovery runbook, config/version governance and rollback plan. |
| 13 | P2 | Expand evidence-backed content and production pipeline | Continue dated competitor/update/creator research only where the Vault has coverage gaps; translate strongest ideas into map-specific asset briefs and production dependencies without duplicating existing idea banks. |
| 14 | Release gate | Record human-playtest entry criteria | Keep human playtesting blocked until a complete, operational, monetized V1 has been separately implemented and verified by authorized humans. This design-only checkpoint does not satisfy that gate. |

### Current next actionable item

Proceed with **Order 1: source-of-truth register**, then Order 2: MatchBackend/MatchRecordRepository single-writer reconciliation. Existing work in Research/66, 84–89 and the corresponding Vault architecture/contracts must be reconciled rather than duplicated. Record exact source paths and contract versions, identify conflicts line-by-line, and preserve every owner-only decision as unresolved.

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
