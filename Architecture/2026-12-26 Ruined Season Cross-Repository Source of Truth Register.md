> **Supersession notice — 26 December 2026:** This is a historical static cross-repository baseline for the original source import. Its external-repository source references and authority descriptions below are retained as provenance, not current instructions. The canonical executable source now lives inside the Obsidian vault at [[Games/Project 001 - Ruined Season/Source Code/README]]. The former enginejank-arch/Afterlife repository is the historical import source / derived-export target only. Resolve current implementation presence against the vault copy; do not edit the external repository as authority.

# Ruined Season — Cross-Repository Source of Truth Register

**Date:** 26 December 2026  
**Vault:** `enginejank-arch/obsidian-afterlife` · `main`  
**Game source:** `enginejank-arch/Afterlife` · `main`  
**Mode:** Static cross-repository inventory and contract authority mapping
**Current source main commit verified:** `c3ead1ce57277879550c4d96e1f05c16aef8cee3`  
**Execution boundary:** Vault-only documentation/design. Game source is read-only evidence. No tests, Studio execution, implementation, publishing, deployment or playtesting.

## 1. Purpose and authority order

This register answers four separate questions for each system:
1. Where is the current committed source truth?
2. Which Vault contract/design is the intended interface or policy authority?
3. What is the implementation state?
4. What conflict or owner decision blocks promotion?

Authority order:
1. Explicit owner-approved decisions.
2. Current approved project governance and architecture.
3. Current service-level API contract for intended interface.
4. Current committed source for what is actually authored.
5. Static audit/research for observed gaps and risks.
6. Candidate designs and future ideas.

No document can make a missing module exist. A contract cannot overrule what committed source currently does. A source module is not proof of runtime behavior. A static audit is not a test result.

## 2. Repository baseline

### Obsidian Vault
- Repository: `enginejank-arch/obsidian-afterlife`
- Branch: `main`
- Role: project governance, design, research, API contracts, architecture, asset specifications, registers and future ideas.
- This is the only repository to modify under the current directive.

### Roblox game source
- Repository: `enginejank-arch/Afterlife`
- Branch: `main`
- Role: committed Luau and Rojo project mappings.
- Read-only evidence for this design-only phase.

### Evidence captured in this review
- Source README fetched at blob `c8c3e82f6090956450b7b7f6ec471630cc099a1d`.
- Source MatchBackend fetched at blob `d4d8e581b1ebe3cde596a06b159c9cc747c73732`.
- Source MatchArrivalService fetched at blob `d1b75d94b0f9542351466e307cba886d647515c4`.
- Source MatchCoordinator fetched at blob `f920868092cd3fde3b323773463f258792b4d814`.
- Source MatchRuntimeService fetched at blob `f5f758f3478aa0b71145fe420d28b94d79080246`.
- Source MatchPlaceBootstrap fetched at blob `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`.
- Source Research/83 static audit fetched at blob `28096f319619ad2339b185fd0d84e7fcebf26c3d`.
- Source Research/85 transfer recovery design fetched at blob `49f857fdebdae9f3545d1b7eb2d948e0c43ea896`.

These blob IDs identify exact fetched file versions, not runtime builds. The current source main commit above adds the prototype library; the runtime service/bootstraps reviewed here retain the listed blob IDs. This is static repository evidence, not runtime verification.

For canonical architecture proposals and supersession decisions, use [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]].

## 3. System-of-record matrix

| System/domain | Current source of truth | Vault contract/design authority | Actual source status | Conflict / next action |
|---|---|---|---|---|
| Lobby rules and limits | `src/server/Services/MultiplayerConfig.lua`, `LobbyPolicy.lua` | LobbyPolicy, MultiplayerConfig contracts; Project Dashboard | Committed server modules | ReadinessPolicy, timing and rate limits are provisional; owner approval required. |
| Lobby state/membership | `src/server/Services/LobbyService.lua` | LobbyService API Contract | Committed server module | Keep lobby state in LobbyService; never move lobby ownership into MatchBackend/repository. |
| Map voting | `src/server/Services/MapVoteService.lua` | Map voting design/architecture | Committed server module | Final public/private voting and party continuity policy remain unresolved. |
| Match start coordination | `src/server/Services/MatchCoordinator.lua` | MatchCoordinator API Contract v1.1 | Committed server module | Reconcile caller signatures and uncertainty status with MatchBackend facade. |
| Match preparation/transfer facade | `src/server/Services/MatchBackend.lua` | MatchBackend API Contract; source Research/85 | Committed public facade; now receives injected MatchRecordRepository and no longer performs direct DataStore operations | Transform callbacks remain in MatchBackend; exact attempt correlation, retry/revision/unknown recovery and restart reconciliation remain open. |
| Durable match/transfer records | `MatchRecordRepository.lua` owns `AFTERLIFE_MatchTransfers_v1`, key `L_<LobbyId>` | MatchRecordRepository API Contract; source Research/85 | Phase A adapter present; same-LobbyId in-process FIFO | Preserves existing key/schema; full repository transition API, transform ownership, ordered retry, RecordRevision and restart recovery remain incomplete. |
| Destination admission | `src/server/Services/MatchArrivalService.lua` | MatchArrivalService API Contract v1.0; MatchPlace composition design | Committed server module | Vault contract declares repository dependency, while Research/85 recommends preserving MatchBackend as public facade for arrival writes. Resolve one path; never allow two writers. |
| Transfer orchestration | `src/server/Services/MatchCoordinator.lua` + MatchBackend | MatchCoordinator API Contract v1.1; source Research/85 | Committed | Need durable attempt correlation and safe launch uncertainty; do not automatically replay ambiguous full-group launch. |
| Role history/assignment | `RoleHistoryStore.lua`, `RoleService.lua` | RoleService contract | Committed server modules | Role policy and disconnect/rejoin semantics need final approval; MatchPlace does not currently compose them. |
| Match lifecycle | `MatchService.lua`, `MatchRuntimeService.lua` | MatchService, MatchRuntimeService, Match Gameplay Integration contracts | Committed server modules | Not composed/started by current MatchPlaceBootstrap. RewardPolicy and DisconnectPolicy are absent. |
| Map loading | `MapLoader.lua` | MapLoader contract; Map Manifest and Objective Graph Design | Committed loader only | Requires authored templates and marker folders; no map templates/assets are present. |
| Objectives | `ObjectiveService.lua` | ObjectiveService API Contract; trusted interaction/map graph designs | Committed service | No trusted world-interaction adapter; individual escape is not represented by the current team-level final-escape boolean. |
| Persistent profiles | `PlayerDataService.lua`, `PlayerProfileSessionService.lua` | PlayerDataService API Contract; profile lease/ordered persistence designs | Committed server modules | Lease fencing, per-user queue, reward fingerprint/outbox and shutdown ownership require reconciliation; profile sessions exist in both place bootstraps. |
| Match rewards | `RewardService.lua` | RewardService API Contract; immutable result/outbox design | Committed orchestrator | Requires missing RewardPolicy; durable grant obligations and disconnected-player recovery not complete. |
| Developer products/game passes | `MonetizationService.lua`, `MonetizationCatalog.lua` | Economy/ReceiptHandler and monetization contracts; P1 monetization reconciliation | Committed primitives; catalog intentionally empty | No real ProductIds/PassIds/prices/approved grants. Not monetized. |
| Inventory | No source module | InventoryService API Contract + atomic transaction addendum | Missing | Must use one all-or-nothing transaction and stable operation ID; no sequential remove/add workaround. |
| Resources | No source module | ResourceService API Contract; gameplay transaction design | Missing | Node claim and inventory grant must reconcile under one operation identity. |
| Crafting | No source module | CraftingService API Contract | Missing | Recipe definitions, atomic inputs/outputs and pending recovery remain design-only. |
| Shelters | No source module | ShelterService API Contract | Missing | Placement/repair handoff, compensation and structure protection remain design-only. |
| Threat abilities | No source module | ThreatService API Contract; ability catalog/counterplay designs | Missing | Server-owned ability/effect lifecycle, telegraph, counterplay and cleanup remain design-only. |
| Combat/character state | No source module | CombatService and SurvivorStateService API Contract | Missing | Health/effect/down/revive/elimination ownership not implemented. |
| Individual escape | No source module | EscapeCoordinator/SurvivorStateService handoffs; map manifest design | Missing | Objective extraction readiness must be separate from each participant's Escaped transition. |
| Immutable results | No source module | MatchResults and ReturnToHub API Contract | Missing | Immutable result fingerprint and canonical outcome record not implemented. |
| Reward outbox | No source module | Disconnected Reward Outbox and Profile Reconciliation Design | Missing | Durable per-player reward obligation and profile-side acknowledgement are not implemented. |
| Return-to-hub | No source module | MatchResults and ReturnToHub API Contract | Missing | Per-player return attempt/arrival ledger and partial-return recovery are not implemented. |
| Trusted objective interaction | No source module | Trusted Objective Interaction Adapter design | Missing | Client intent must be validated against actual server-owned map objects, phase, role, range and line of sight. |
| Client/shared runtime | No `src/client` or `src/shared` | Client Experience, remote protocol, HUD and accessibility designs | Missing | No ClientBootstrap, client Rojo mapping, HUD, input, camera, animation or audio runtime. |
| Map content/assets | No authored map templates/assets | Map Manifest and Objective Graph Design; Research/91/98 | Missing | MapLoader expects templates, spawn/objective/resource/shelter markers and server-owned map content. |
| Production place configuration | `MultiplayerConfig.lua` | Bootstrap/MultiplayerConfig contracts; owner configuration | Zero PlaceId sentinels | Must remain blocked until real published LobbyPlaceId and MatchPlaceId are supplied. Never invent IDs. |
| Analytics/operations | No complete operational source system | Research/93 and P1 analytics/operations design | Design-only/incomplete | Event dictionary, privacy, kill switches, incident runbook and support are not operational. |
| Persistent personal housing | No source module | Design Reconciliation and Owner Decisions | Unresolved scope | Separate from match-local ShelterService; V1 inclusion requires owner decision. |

## 4. Exact source inventory recorded by source Research/83

### 19 server service modules
1. MultiplayerConfig
2. LobbyPolicy
3. LobbyService
4. MapVoteService
5. MatchBackend
6. MatchCoordinator
7. WaitingRoomServer
8. MatchArrivalService
9. RoleHistoryStore
10. RoleService
11. MapLoader
12. MatchService
13. MatchRuntimeService
14. ObjectiveService
15. PlayerDataService
16. PlayerProfileSessionService
17. RewardService
18. MonetizationService
19. MonetizationCatalog

### Two server bootstraps
- `src/server/WaitingRoomBootstrap.server.lua`
- `src/match/MatchPlaceBootstrap.server.lua`

### Two Rojo mappings
- `default.project.json`
- `match.project.json`

Source Research/83 records 123 tracked entries at its audit point. Source README and the current fetched MatchPlace files corroborate the module boundary. Do not silently reuse an older tracked-file count as a current tree count.

## 5. High-priority cross-contract conflicts

### C1 — MatchBackend vs MatchRecordRepository ownership (historical pre-extraction finding)
- Historical source baseline: MatchBackend directly constructed `AFTERLIFE_MatchTransfers_v1`, built `L_<LobbyId>` and owned GetAsync/UpdateAsync.
- Current source: MatchRecordRepository owns store/key/GetAsync/UpdateAsync and a per-LobbyId in-process FIFO; MatchBackend delegates reads/writes and remains the public facade.
- Remaining source gap: MatchBackend still supplies transform callbacks; repository-owned transitions, retry/revision and unknown-write recovery remain incomplete.
- Owner approval: pending.

### C2 — MatchArrivalService repository access vs facade-only boundary
- MatchArrivalService contract lists MatchRecordRepository dependency.
- Source Research/85 says MatchArrivalService continues to call MatchBackend; no caller accesses repository directly.
- Decision proposal: one public facade path for all durable reads/writes, with MatchBackend delegating to repository. Alternatively, explicitly approve a narrow read/arrival repository dependency while ensuring MatchBackend never writes that same state. Do not implement both paths.
- Owner approval: pending.

### C3 — Transfer attempt identity and monotonic arrival
- Current source correlates TeleportInitFailed by UserId/process-local map, omits exact attempt identifiers in TeleportData, and can race aggregate NotLaunched against late arrival.
- Research/85 proposes LaunchAttemptId and PlayerTransferAttemptId correlation, monotonic arrivals and LaunchUnknown.
- Contract must define exact payload, TeleportOptions event handling and per-player retry semantics before source changes.
- Owner approval: pending.

### C4 — Lobby key reuse and attempt history
- Current source stores one mutable record per LobbyId; a later start can replace a terminal prior attempt.
- Research/85 proposes Phase A compatibility extraction, then a separately approved Phase B immutable MatchId attempt records plus LobbyId pointer, or bounded embedded history.
- Key migration, archive, compaction and retention remain unresolved.
- Owner approval: pending.

### C5 — PlaceId and catalog sentinels
- Source README and Research/83 identify zero place sentinels and intentionally empty monetization catalogs.
- Production configuration cannot be completed by inventing values.
- Actual IDs and product/grant data must be supplied from the published Creator Hub experience and owner approval.
- Owner input required.

### C6 — Contract/source version skew
- Vault MatchBackend contract requires repository injection; current source now injects it from both place bootstraps.
- Vault MatchRecordRepository v1.0 has no matching source implementation.
- MatchArrivalService contract dependency and Research/85 facade boundary need reconciliation.
- Record exact contract revisions and a compatibility migration before any future implementation.

## 6. Truth/status labels

Use these labels in every register and dashboard:
- **Owner-approved:** explicit human approval with date/scope.
- **Documented decision:** contract/architecture text, not automatically owner-approved.
- **Proposed:** design awaiting review/approval.
- **Committed:** present in the source repository.
- **Statically reviewed:** source inspected; no execution implied.
- **Runtime-verified:** only with recorded evidence from the intended Roblox runtime.
- **Missing:** no source module/asset found in the reviewed tree.
- **Unknown/unresolved:** evidence or owner decision absent.

## 7. Current status and next ordered work

### Design/reconciliation status
- Order 1 — source-of-truth register: complete as a Vault artifact.
- Order 2 — MatchBackend/MatchRecordRepository and exact transfer tuples: ownership policy approved; Phase A adapter implemented; exact tuple/source conformance remains open.
- Order 3 — MatchPlace constructor/readiness: design reconciliation complete; owner approval pending.
- Order 4 — profile lease/receipt/reward/shutdown: design reconciliation complete; budgets and owner approval pending.
- Order 5 — immutable result/reward/return aggregate and exact tuples: design reconciliation complete; destination/party policy pending.
- Order 6 — gameplay transaction tuples/sagas: design reconciliation complete; numeric/catalog policy pending.
- Order 7 — consolidated owner decision brief: created; all decisions remain pending until explicit approval.
- P1 map/catalog/compiler, threat/combat/escape, client/shared/HUD/accessibility, monetization/analytics/operations: design artifacts and contract addenda created; owner approvals and source implementation remain pending.
- P2 asset production and V1 release/playtest gates: design artifacts created; no assets/source or operational evidence.

### Next non-blocked tasks
1. Close the remaining dated creator/update/shop/catalog evidence gaps in Research/94/96 and the latest competitor refresh.
2. Complete map item/recipe/buildable/threat catalog crosswalks using existing candidate IDs only; keep quantities/costs/balance/asset IDs TBD.
3. Continue asset dependency and production briefs through the existing registries; do not duplicate idea banks or IDs.
4. Continue source/contract drift review for remaining required services and update this register with exact evidence.
5. Preserve owner-only decisions and keep the human playtest gate closed.

The project owner has not approved the proposed policies in this register. No source implementation, tests, Studio execution, deployment or playtesting is authorized by these design artifacts.

## 8. Future ideas register

- Contract/source matrix generator from service public methods and API contract headings.
- Version drift detector for contract version versus source module API.
- Transfer incident timeline: LobbyId → StartAttemptId → MatchId → TransferId → launch attempt → per-player attempt → arrival → result → return.
- Read-only operator view for Pending/LaunchUnknown/Partial without secret tokens.
- Schema migration manifest with compatibility window and rollback ownership.
- Cross-repository link checker for canonical vault notes and source files.
- Missing-module dependency graph from MatchPlaceBootstrap and service constructors.

## 9. Status

- [x] Vault and source repository roles distinguished.
- [x] Source inventory and fetched blob evidence recorded.
- [x] Existing source modules separated from missing modules.
- [x] Contract authorities linked by system.
- [x] MatchBackend/MatchRecordRepository and MatchArrivalService conflicts identified.
- [x] Zero PlaceId and empty monetization truth preserved.
- [x] Next P0 task selected in dependency order.
- [ ] Owner approval of repository/facade boundary.
- [ ] MatchBackend/MatchRecordRepository exact contract reconciliation complete.
- [ ] Any source implementation separately authorized.
- [ ] Any verification separately authorized.

**No game source files were modified. No tests, playtests, Studio/runtime execution, publishing or deployment occurred.**


## Order 2 progress — P0-A transfer persistence contract alignment

Added [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] and proposed addenda to MatchBackend v1.2, MatchRecordRepository v1.1 and MatchArrivalService v1.1. The selected design direction preserves MatchBackend as the public facade and MatchRecordRepository as sole private writer; MatchArrivalService no longer depends directly on the repository. Phase A preserves legacy `AFTERLIFE_MatchTransfers_v1` / `L_<LobbyId>` compatibility. OD-001–OD-007 were subsequently approved. Phase A source extraction is now implemented; no tests or live runtime verification were performed.


## Order 2 progress — exact transfer tuples and lifecycle

Added [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] and proposed addenda to MatchBackend v1.3, MatchCoordinator v1.2, MatchArrivalService v1.2 and MatchRecordRepository v1.2. Static review confirmed the current source ReconcileTransfer does not return Partial, per-player arrival is a boolean without attempt identity, and RetryFailedPlayers accepts aggregate Pending. The proposal makes LaunchUnknown distinct, requires exact per-player failure evidence for retry and separates roster/profile/runtime readiness. Owner policy approved; exact API tuple/source conformance and runtime verification remain open.


## Order 3 progress — MatchPlace constructor and readiness reconciliation

Added [[Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] and proposed addenda to MatchPlaceBootstrap, MatchRuntimeService, MatchService and RewardService contracts. The current MatchRuntimeService constructor is narrower than its expanded contract; MatchService's source DisconnectPolicy function differs from the versioned policy object contract; RewardService's mutable-snapshot API differs from the immutable-result/outbox target. Exact startup/readiness and pre-start roster-loss gaps are recorded. Owner approval pending.


## Order 4 progress — profile lease, receipt, reward outbox and shutdown

Added [[Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]], [[../API Contracts/RewardOutboxRepository and Dispatcher - API Contract]] and [[../API Contracts/ShutdownCoordinator - API Contract]]. Proposed addenda update PlayerDataService, EconomyService/ReceiptHandler, RewardService and MatchPlaceBootstrap. Static source confirms JobId-only leases, no per-user FIFO queue, stale payload-insensitive tombstones, PlayerRemoving profile release and legacy mutable-snapshot rewards. Owner approval pending; no source implementation or tests.


## Order 5 progress — immutable result, reward and return authority

Added [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] and [[../API Contracts/MatchResultsRepository - API Contract]]. Source Research/88 recommends one MatchResultsRepository aggregate per MatchId for immutable Result, immutable RewardPlan, mutable GrantDeliveryLedger and mutable ReturnLedger. This is the proposed V1 authority; the separate RewardOutboxRepository is now explicitly a future materialization alternative only. MatchRecordRepository remains the initial lobby-to-match transfer owner. A return transport adapter/facade and destination policy remain unresolved.


## Order 5 progress — exact result and return tuples

Added [[Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]], [[../API Contracts/ReturnTransferBackend - API Contract]] and [[../API Contracts/ReturnArrivalService - API Contract]]. Proposed contract addenda define MatchService's Finalized/AlreadyFinalized/Pending/Conflict result commit behavior, RewardPolicy as pure plan calculation, RewardService as grant delivery only, per-player ReturnLedger attempts, and destination-confirmed completion. Current source still lacks all result/return modules and does not implement this flow.


## P1 content catalog/compiler progress — 26 December 2026

Added [[../API Contracts/MapManifestCompiler and Catalog Registry - API Contract]] and [[2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]]. The source YAML drafts are design-only/runtimeReady=false. Current MapLoader/ObjectiveService do not consume rich manifest fields or pin MapVersion. Candidate KIT_* identifiers mix inventory items and BuildableIds; ITEM_RESEARCH_SAMPLE/ITEM_NOISE_DECOY lack full definitions. Resource/recipe/buildable/threat schemas require additional catalog fields. No source or YAML changes were made.


## Order 6 progress — exact gameplay transaction tuples

Added [[2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] and proposed addenda to ResourceService, CraftingService, ShelterService, ObjectiveService and TrustedInteractionAdapter. The reconciliation normalizes mutation statuses, keeps server OperationId in safe snapshots, separates CraftOperationId from PlacementRequestId/KitConsumeOperationId, and restricts objective progress to trusted server actions/allowlisted domain events. These services remain absent from source.


## P1 threat/combat/survivor/escape contract progress

Added [[2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] and proposed exact tuple addenda to ThreatService, CombatService/SurvivorStateService, EscapeCoordinator and MatchService. All these runtime modules remain missing from source. The design preserves MatchService as sole winner/phase authority, SurvivorStateService as participant-state owner, ObjectiveService as extraction-readiness owner and EscapeCoordinator as individual escape orchestrator.


## Order 7 complete — owner decision brief

Created [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]. It consolidates 59 unresolved owner decisions and preserves all as Pending. No policies, numeric values, pricing, retention or V1 scope were approved by inference.


## P0 lobby foundation and map voting source review

Added [[2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] and [[../API Contracts/MapVoteService - API Contract]]. Updated LobbyPolicy, LobbyService, WaitingRoomServer, MultiplayerConfig and Bootstrap contract addenda. Current MapVoteService source has no Vault API contract, no VoteId/VoteRevision, and an uncorrelated delayed finalize timer; no-vote leaves MapId nil. All readiness/tie/no-vote/rejoin policy values remain owner-pending.


## P0-B role history ownership correction

Added [[2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] and [[../API Contracts/RoleHistoryStore - API Contract]]. Current RoleService uses the separate RoleHistoryStore, not PlayerDataService, for threat fairness. RoleService contract and PlayerDataService/MatchPlaceBootstrap references have been corrected. The M_<MatchId> selection tombstone cleanup policy remains owner-pending.


## Owner authority change — superseding addendum (2026-12-26)

The owner has clarified that the **Obsidian vault is the single source of truth**, including canonical project source code. This addendum supersedes the external-repository source-authority statements above without rewriting this historical audit.

- Canonical Ruined Season code now resides at [[Games/Project 001 - Ruined Season/Source Code/README]].
- The 57 Lua/Luau files and four supporting files imported from the historical enginejank-arch/Afterlife main commit c3ead1ce57277879550c4d96e1f05c16aef8cee3 are the initial vault source baseline.
- The former project repository is an import-provenance source and may become a derived export target. It is not authoritative over the vault.
- All source/contract/runtime status distinctions in this historical register remain useful. Re-audit current code from the vault path before making implementation claims.
- The owner-approved authority direction is vault → optional GitHub export, not project-repository → vault.

See [[Games/Project 001 - Ruined Season/Source Code/README]], [[Development Intelligence/Official Project Rename and Development Intelligence Policy]] and [[Architecture/Portfolio Organization and Migration Workboard]].


## P0-A source implementation delta — 27 December 2026

The former source/contract mismatch is partially resolved. The canonical source now has `MatchRecordRepository.lua`, injected by both WaitingRoomBootstrap and MatchPlaceBootstrap. MatchBackend remains the only public transfer facade and delegates reads/writes; the repository owns `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>`, GetAsync/UpdateAsync and same-LobbyId in-process FIFO serialization. The original table and C1/C2 findings above are historical pre-extraction evidence.

Remaining contract/source gaps: MatchBackend still defines transform callbacks; repository named transition API, ordered retry, RecordRevision, exact attempt correlation, LaunchUnknown/partial recovery and process-restart reconciliation are incomplete. No tests or live runtime verification were performed.


## Party queue implementation source reconciliation — 28 December 2026

The project runtime repository now contains a new implementation increment on `enginejank-arch/Afterlife`, branch `codex/rs-party-queue-admission`, commit `05ff8c6131237c7cc63e44016f90e2f54e298f1d`, draft stacked PR [#15](https://github.com/enginejank-arch/Afterlife/pull/15). It adds MatchmakingQueueAdmissionService, WaitingRoomServer queue actions, queue admission rate limits, stable queue LobbyRevision handling, and eight authored/registered deterministic service-double tests.

This branch is based on the existing OD-065/OD-067 integration branch, which supplies PartyService, MatchmakingPolicy and MatchmakingQueueRepository. It is not a merge to project-repository `main`; the PR remains draft. Queue worker/dispatch, cross-lobby transfer, MatchPlace composition, immutable result/reward/return and party-aware requeue are not completed by this increment.

**Verification boundary:** the eight new tests are not executed. The previously reported 23 passing tests are deterministic service-double contract/source checks, not live Roblox multiplayer verification. No Studio, live DataStore, MessagingService, TeleportService or multiplayer evidence is claimed.

**Vault/source snapshot discrepancy:** the current tracked Obsidian Source Code tree does not yet contain PartyService or MatchmakingQueueRepository, while the project-repository implementation branch does. The vault contains both an explicit vault-canonical-code policy and a separate semantic authority conclusion that the Project 001 source repository establishes committed implementation facts. Do not silently treat these statements as reconciled or claim that the vault's canonical source snapshot has been synchronized to this branch. Preserve the conflict for owner-level source-authority reconciliation.


### Queue invalidation follow-up — 28 December 2026

Draft PR #15 advanced to commit `32033b0b318d4dc09e9501929f74ed13479e33fa`. PartyService now publishes group identity/status for party and solo invalidations; MatchmakingQueueAdmissionService removes stale unreserved durable tickets and protects reserved groups for unlock recovery. An in-flight admission fence prevents a late queue write from resurrecting a group invalidated during the write. Eleven tests are authored/registered, not executed. This remains a draft stacked PR; no live Roblox verification is claimed.


## MatchPlace readiness source update — 28 December 2026

Project source branch `codex/rs-matchplace-runtime-composition` advanced to `43bd6df364fbd3cd6c415cf5f6babaa3ac1a53a8`, draft stacked PR [#17](https://github.com/enginejank-arch/Afterlife/pull/17), based on party queue PR #15. It adds a structural startup gate, explicit not-ready map inventory, MatchBackend transfer gating, MatchArrivalService pre-admission map gating and MapLoader pre-template gating. MatchPlaceBootstrap now fails closed before runtime construction/admission if required modules or a runtime-ready map are absent.

The current MapCatalog has zero runtime-ready maps and the readiness gate still reports missing gameplay, policy, durable result/reward/return and shutdown modules. Seven tests are authored/registered, not executed. This increment is a safety gate, not a completed MatchPlace composition or live multiplayer verification. The 23 previous passing tests remain deterministic contract/source checks only.


## Durable result repository source update — 28 December 2026

Project source branch `codex/rs-durable-results-repository` advanced to `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c`, draft stacked PR [#18](https://github.com/enginejank-arch/Afterlife/pull/18), based on MatchPlace readiness PR #17. It adds MatchResultsRepository with one per-MatchId aggregate for immutable Result + RewardPlan, GrantDeliveryLedger and ReturnLedger; idempotent transitions; local FIFO serialization; schema validation; and aggregate reconciliation.

Store, KeyBuilder, SchemaVersion, ClaimLeaseSeconds and ReturnFailurePolicy are required injected dependencies. No DataStore name/scope/key, lease, retry, reward, return destination or fallback defaults were invented. Twenty-one deterministic service-double tests are authored/registered but not executed. The 23 earlier passing tests remain source/contract checks only, not live Roblox evidence.

The repository is not wired into MatchService, MatchPlaceBootstrap, MatchResultsService, RewardService or ReturnToHubCoordinator. The MatchPlace readiness gate now requires MatchResultsStoreProvider and ReturnFailurePolicy and remains closed because other modules and all map readiness are still missing.

The Obsidian Source Code snapshot has not been promoted to this branch. The existing vault/source authority discrepancy remains unresolved; this record documents project-repository implementation state without claiming the vault's canonical code snapshot is synchronized.


## Combined branch verification snapshot — 28 December 2026

The implementation stack is PR #15 (party queue admission) → PR #17 (MatchPlace readiness) → PR #18 (durable result aggregate). All are open draft PRs and GitHub currently reports them clean/mergeable; none is merged to `main`. The stack registers 55 cases across six server test scripts, including 39 newly authored cases across the three increments. The new cases are not executed. The 23 previously reported passing tests remain deterministic service-double contract/source checks only, not live Roblox evidence.


## Durable result/reward/return integration source update — 28 December 2026

The project implementation repository `enginejank-arch/Afterlife` now has branch `codex/rs-results-reward-integration`, commit `222ffc08d7b62d95f4261060444c96dad5b7388a`, with draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) based on PR #18.

Source additions/changes:
- `MatchResultsService.lua`: injected candidate builder, validator, RewardPolicy and operation identity; immutable Result + RewardPlan finalization and uncertain-write verification through MatchResultsRepository.
- `MatchService.lua`: requires MatchResultsService and ReturnToHubCoordinator; enters Results only after durable Result + complete RewardPlan; enters Returning only after durable per-player return obligations; cleanup waits for verified completion of every participant's return. Result retry scheduling is injected; conflicting/invalid finalization is not blindly retried.
- `RewardService.lua`: delivers only persisted GrantDeliveryLedger envelopes, claims before profile application, marks Applied after profile confirmation, and uses an injected retry scheduler.
- `PlayerDataService.lua`: adds lease-bound `ApplyDurableRewardGrant(player, envelope)`, persisting GrantId + payload fingerprint with the profile delta.
- `ReturnToHubCoordinator.lua`: per-player ReturnLedger orchestration, injected destination policy and transfer backend, attempt reconciliation and verified-arrival handoff. It never calls TeleportService directly.

Fourteen deterministic service-double cases are authored/registered, not executed. The 23 previously reported passing tests remain deterministic contract/source checks only, not live Roblox multiplayer evidence. No live DataStore, Studio, TeleportService, MessagingService or multiplayer verification is claimed.

**Not complete / explicit gates:** MatchPlaceBootstrap does not yet construct or wire these services. ResultBuilder, ResultValidator, RewardPolicy, result/operation versioning and retry scheduler remain required injected dependencies. StoreProvider, exact DataStore name/scope/key/schema, claim lease and ReturnFailurePolicy remain unresolved. ReturnTransferBackend and ReturnArrivalService are not implemented. Destination policy, original-lobby/private-party continuity, fallback, retry/grace and retention decisions remain owner gates. The five maps remain not runtime-ready and MatchPlace must remain fail-closed.

The project-repository implementation branch is not merged to `main`. The Obsidian Source Code snapshot has not been synchronized to this branch. The earlier conflict between vault-canonical-code wording and the semantic authority register remains unresolved; this addendum records the committed implementation facts without claiming source-snapshot synchronization.


## Follow-on return-arrival and retry hardening — 28 December 2026

The same draft PR #19 branch now advances to `enginejank-arch/Afterlife/codex/rs-results-reward-integration`, commit `23954c45179ba1c06a61154fe74ec060ca1e8b95`. GitHub reports PR #19 open, draft and mergeable; it is stacked on PR #18 and is not merged.

The increment now also includes LobbyPlace-side ReturnArrivalService. It validates MatchPlace source PlaceId/GameId, MatchId/ResultId/ReturnId/UserId/ReturnAttemptId, destination policy version and approved destination; it requires an injected idempotent continuity restoration policy before writing the verified arrival to MatchResultsRepository. Continuity and arrival-write retries use an injected scheduler. MatchService waits for the coordinator's ReturnReady signal before entering Returning when return-obligation creation is uncertain. Result-finalization retries are also injected; deterministic Invalid/Conflict outcomes are blocked rather than blindly retried.

The branch now registers 75 deterministic service-double cases across nine server test scripts. Twenty new cases are authored in this result/reward/return increment; none has been executed. The 23 previously reported passing deterministic tests remain contract/source checks only, not live Roblox multiplayer evidence. The repository has no GitHub Actions workflow in this branch, and no Luau analyzer, Studio, live DataStore, TeleportService, MessagingService or multiplayer verification is claimed.

Remaining gates are unchanged: neither place bootstrap constructs the full runtime; ReturnTransferBackend and complete cross-place wiring are absent; ResultBuilder/Validator/RewardPolicy and storage/retry configuration remain injected; private-party continuity, fallback, retry/grace and retention remain owner decisions; five maps remain not runtime-ready. The MatchPlace readiness gate must remain closed.


## Follow-on return-arrival and retry hardening — 28 December 2026

The same draft PR #19 branch now advances to `enginejank-arch/Afterlife/codex/rs-results-reward-integration`, commit `23954c45179ba1c06a61154fe74ec060ca1e8b95`. GitHub reports PR #19 open, draft and mergeable; it is stacked on PR #18 and is not merged.

The increment now also includes LobbyPlace-side ReturnArrivalService. It validates MatchPlace source PlaceId/GameId, MatchId/ResultId/ReturnId/UserId/ReturnAttemptId, destination policy version and approved destination; it requires an injected idempotent continuity restoration policy before writing verified arrival to MatchResultsRepository. Continuity and arrival-write retries use an injected scheduler. MatchService waits for the coordinator's ReturnReady signal before entering Returning when return-obligation creation is uncertain. Result-finalization retries are also injected; deterministic Invalid/Conflict outcomes are blocked rather than blindly retried.

The branch now registers 75 deterministic service-double cases across nine server test scripts. Twenty new cases are authored in this result/reward/return increment; none has been executed. The 23 previously reported passing deterministic tests remain contract/source checks only, not live Roblox multiplayer evidence. The repository has no GitHub Actions workflow in this branch, and no Luau analyzer, Studio, live DataStore, TeleportService, MessagingService or multiplayer verification is claimed.

Remaining gates are unchanged: neither place bootstrap constructs the full runtime; ReturnTransferBackend and complete cross-place wiring are absent; ResultBuilder/Validator/RewardPolicy and storage/retry configuration remain injected; private-party continuity, fallback, retry/grace and retention remain owner decisions; five maps remain not runtime-ready. The MatchPlace readiness gate must remain closed.


## Follow-on per-player return hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `ef1883f2265443d22afb595bcec3e4907a566c11`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) is open and GitHub reports it clean/mergeable against PR #18.

ReturnToHubCoordinator now requires a deterministic, versioned destination policy, independently tracks retryable participants, and does not let one blocked destination suppress another participant's progress. Uncertain failure writes are reconciled before retry. ReturnArrivalService requires an idempotent continuity-restoration policy and an injected retry scheduler; pending continuity and arrival-ledger writes are retried without marking return complete prematurely. MatchService waits for durable return obligations and all verified arrivals before cleanup.

The branch now registers 76 deterministic service-double cases across nine server test scripts; 21 cases were added in this tranche. None of these new cases has been executed. The 23 previously reported passing tests remain deterministic contract/source checks only, not live Roblox multiplayer evidence. No Luau analyzer, Roblox Studio, live DataStore, TeleportService, MessagingService or multiplayer validation is claimed.

No bootstrap wiring, ReturnTransferBackend, complete cross-place event path, ResultBuilder/Validator/RewardPolicy, storage provider or map readiness has been added. Owner decisions for destination continuity/fallback/retry/grace/retention remain gates; all five maps remain not runtime-ready. Do not merge or treat MatchPlace as production-ready on this evidence alone.


## Follow-on readiness gate hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `c6c3fcfe6c902cc68ae4fc4c8e6e99a8c07c9ebd`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) remains open against PR #18.

MatchPlaceReadinessGate now explicitly requires ResultBuilder, ResultValidator, ResultRetryScheduler, RewardRetryScheduler, ReturnDestinationPolicy, ReturnContinuityPolicy and ReturnRetryScheduler in addition to the existing result/reward/return repository and transport modules. This makes unresolved policy/config dependencies visible as exact startup blockers rather than allowing partial composition to pass.

The current branch registers 77 deterministic service-double cases across nine test scripts. Twenty-two cases are newly authored in the result/reward/return/readiness increment; they are not executed. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

The MatchPlace and WaitingRoom bootstraps still do not construct the complete cross-place result/reward/return runtime. ReturnTransferBackend, result builder/validator/policy, store provider and retry/policy implementations remain absent. All five maps remain not runtime-ready. Keep MatchPlace fail-closed; do not represent this branch as production-ready.


## Source/test fixture reconciliation — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now verifies at commit `be5e4ccbd9eeabc8089ae8346e67793c44cd9aac`; draft PR #19 head tracks this commit. The destination arrival test double now explicitly satisfies the service's idempotent continuity-policy requirement. The return coordinator test double explicitly declares its destination policy deterministic, matching the fail-closed constructor contract.

The branch still registers 77 deterministic service-double cases across nine scripts. Twenty-two cases in this tranche are authored/registered but not executed. No runtime or live Roblox verification is implied.


## Party-aware requeue source increment — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes `RequeueCoordinator.lua` and an optional WaitingRoomServer `RequeueMatch` action. Current source head at this increment: `6185f5aac60101ca967b03d31b2ab85498b5ded3`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19).

The coordinator accepts an explicit post-return requeue request only when the caller belongs to the immutable result, every current party member is also in that result and has a Completed ReturnLedger entry, the caller is the current party leader, and an injected deterministic PartyContinuityPolicy validates the original party identity. It delegates the actual durable ticket to QueueAdmissionService/PartyService; duplicate requests replay the same queue ticket. It does not create invites, merge parties, split parties, automatically requeue, or choose a fallback destination.

The WaitingRoomServer action is optional and uses the existing QueueGroup rate-limit policy. WaitingRoomBootstrap does not yet construct/inject RequeueCoordinator, so the action currently fails closed with RequeueUnavailable. There is no production client requeue control. The new RequeueCoordinator test suite has eight deterministic service-double cases, authored/registered but not executed.

The source branch now registers 85 deterministic cases across ten server test scripts. Thirty cases are newly authored in the result/reward/return/requeue/readiness tranche and remain unexecuted. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

PartyContinuityPolicy, MatchResultsRepository StoreProvider/schema/key/lease, ReturnTransferBackend, ReturnArrivalService bootstrap wiring, ResultBuilder/Validator/RewardPolicy, destination/fallback/retry/grace/retention and map runtime readiness remain explicit gates. All five maps remain not runtime-ready. No live Roblox or cross-server party continuity verification is claimed.


## Requeue action source checkpoint — 28 December 2026

The current project source branch head is `697c0fadc99aaa58eaadc7aa050e5cb7668d76f3` on `codex/rs-results-reward-integration`; draft stacked PR #19 is open, clean/mergeable against PR #18. WaitingRoomServer now exposes the optional RequeueMatch request with MatchId/ResultId validation and reuses the existing QueueGroup rate-limit policy. Safe validation reasons are preserved for client responses.

The requeue coordinator and eight deterministic service-double cases are committed and registered, but WaitingRoomBootstrap does not inject the coordinator. RequeueMatch therefore remains fail-closed as RequeueUnavailable until the MatchResultsRepository store provider and deterministic PartyContinuityPolicy are supplied. There is no client requeue control. The durable queue ticket remains owned by the existing queue admission repository; no separate requeue ledger is invented.

Current source branch: 85 registered deterministic service-double cases across ten server test scripts. Thirty newly authored cases in the result/reward/return/requeue/readiness increment remain unexecuted. The 23 previously reported passing tests remain contract/source evidence only, not live Roblox multiplayer evidence.


## Return transport contract implementation checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes ReturnTransferBackend following the existing vault contract API (`Start`, `LaunchReturn`, `GetAttemptStatus`, `OnTeleportInitFailed`, `Destroy`). Current source commit: `bbc1c5c53691f61a0623a994919118ac8c2f4275`; draft stacked PR #19 remains open on top of PR #18.

The adapter validates destination PlaceId against an explicit Config allowlist, requires injected TeleportOptions construction and failure classification, includes only non-secret attempt correlation in TeleportData, and correlates TeleportInitFailed to the exact options/attempt. It does not mutate ReturnLedger or access DataStore. ReturnToHubCoordinator records classified failures through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved and is not relaunched blindly.

Seven ReturnTransferBackend deterministic service-double cases are authored/registered but not executed. The current source branch registers 93 cases across eleven server test scripts. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence.

The adapter is not wired into MatchPlaceBootstrap; its approved Config, TeleportOptions factory, failure classifier, ReturnFailurePolicy, StoreProvider, destination policy and retry/grace decisions remain gates. ReturnArrivalService is not wired into WaitingRoomBootstrap. No live TeleportService or cross-place return validation is claimed.


## Return transport API alignment and verification checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `f9544c6df6ce63194550c3d533870239d0f76d62`; draft stacked PR #19 is open and GitHub reports it clean/mergeable against PR #18.

ReturnTransferBackend now follows the vault contract surface: `Start`, `LaunchReturn(player, returnSnapshot, attemptIdentity)`, `GetAttemptStatus(returnId, returnAttemptId)`, `OnTeleportInitFailed` and `Destroy`. It requires an approved Config with LobbyPlaceId/destination allowlist, injected TeleportOptions construction and sanitized failure classification, plus Clock/Logger/HttpService. It validates the destination allowlist, keeps secret access credentials out of TeleportData, and correlates TeleportInitFailed to the exact TeleportOptions and attempt tuple. ReturnToHubCoordinator now consumes GetAttemptStatus and writes only classified failure outcomes through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved; it is never treated as safe to relaunch.

The branch now registers 94 deterministic service-double cases across eleven server test scripts; 39 cases were authored in this results/reward/return/requeue/readiness increment and have not been executed. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence. No live DataStore, TeleportService, Roblox Studio, cross-place or multiplayer validation is claimed.

The adapter is not composed by MatchPlaceBootstrap. Its approved Config/factory/classifier, ReturnFailurePolicy, StoreProvider/schema/key/lease, destination/continuity/retry policy and LobbyPlace arrival/bootstrap wiring remain gates. RequeueCoordinator is not injected into WaitingRoomServer, so RequeueMatch remains unavailable. All five maps remain not runtime-ready.


---

## Source-tree and matchmaking dispatch correction — 2026-12-27

The latest inspected game source branch is `codex/rs-enforce-five-map-runtime-readiness`. Correct two older source assertions in this register:

- The lobby Rojo mapping includes `src/client`, currently with only `ShopController.client.lua`; MatchPlace's separate `match.project.json` maps server services/bootstrap only. There is no `src/shared` tree and no implemented MatchPlace client/HUD protocol.
- The lobby queue path includes QueueAdmissionService and QueueRepository construction, but no active queue worker/allocator/dispatch consumer in WaitingRoomBootstrap. The repository's worker APIs and pure MatchmakingPolicy are primitives, not evidence of a running matchmaker. All five map entries remain RuntimeReady=false.

The source branch also uses MatchRecordRepository behind MatchBackend as the transfer-record persistence facade; retain one persistence owner and do not reintroduce a second writer.

For the exact source SHA inventory, queue worker lifecycle, separate StartLobby path, storage scaling assessment, MatchPlace barrier and client contract implications, see [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]].


---

## Queue-worker branch truth correction — 2026-12-27

The source register must distinguish the separate v5 worker prototype from the later party-aware schema-v2 branch.

- `codex/rs-durable-matchmaking-queue-v5` contains and composes MatchmakingQueueWorker and MatchmakingQueueDispatchService. Its GitHub Actions run #52173721526 passed 33 Luau compilations, 23 deterministic contract cases and three Rojo builds.
- v5 is not the current party-aware queue implementation. It treats the whole lobby as one ticket, lacks PartyService role-eligibility semantics, supports two maps, and uses schema-v1 per-map repository APIs.
- The newer PartyService/schema-v2 branch (and later runtime-readiness branch) encodes the approved party/solo grouping and durable source-lock acknowledgement protocol but has no composed queue worker/dispatch consumer in its WaitingRoomBootstrap.
- The two source lines are divergent. Do not describe a v5 worker as already integrated into the newer schema-v2 branch, and do not cherry-pick v5 without redesigning admission, role eligibility, source locking, transfer and result integration.

The v5 source also exposes a completion reliability gap: PartyArrived is published after the durable arrival update but the source lobby completion has no durable notification outbox/polling recovery; MessagingService is best effort. Same-AttemptId sequential duplicate dispatch can pass the source's process-local in-flight guard and repeat TeleportAsync. The companion research addendum records these details and the required v2 implementation plan.

See [[Production/Ruined Season Model and Animation Production/Research Addendum - Queue Worker Branch Reconciliation Party Eligibility Completion Outbox and Storage Scaling]].


---

## Queue worker cadence and v5 startup validation — 2026-12-27

The v5 prototype's source config sets a 5-second worker poll, 30-second lease and two legacy queue IDs. Every Waiting Room server starts a worker and attempts lease acquisition for both IDs each cycle. No randomized initial poll delay/jitter was found. Model source-server count against DataStore request and per-key throughput budgets before adopting this scheduling design.

The same v5 config sets LobbyPlaceId/MatchPlaceId to zero sentinels; Config.Validate rejects them. Its green CI workflow verifies compilation, deterministic contracts and Rojo builds, not successful live bootstrap. Keep real PlaceIds, map readiness and live service access as separate gates. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Queue Worker Branch Reconciliation Party Eligibility Completion Outbox and Storage Scaling]].


---

## OD-067 composite queue candidate found — newest worker implementation is not release-ready — 27 December 2026

The source register must now distinguish three implementation stages:
- v5: older worker/dispatch prototype with whole-lobby ticket semantics;
- party/schema-v2 branch: PartyService group semantics and durable lock/ack primitives;
- `codex/rs-od067-composite-matchmaking-worker-v1`: newer composed party-aware MatchmakingQueueService + composite MatchBackend + full MatchPlace runtime consumer.

The newest branch is the most complete candidate but has P0 source defects: Party members marked SurvivorOnly are omitted from RoleService assignments; any lobby server can claim a global dispatch outbox before SourceJobId validation; failed per-player teleport attempts are recorded but not retried; and Dispatched reservations can be compacted after 24 hours while their composite transfer is still partial/unknown. P1 gaps include uncertain queue enqueue rollback, lack of exact PartyService lock revalidation before transfer and VersionBundle not enforced by MatchService/MapLoader.

No Actions run or associated PR was found for the exact candidate head. It is static source only. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Composite Queue Service Cross Server Dispatch Role Assignment Partial Arrival and Map Version Gates]].
