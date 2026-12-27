# Ruined Season — API Contract Inventory and Reconciliation Ledger

**Review date:** 26 December 2026  
**Repository:** `enginejank-arch/obsidian-afterlife`  
**Scope:** All files in `API Contracts/`  
**Status:** Complete document-level inventory and index reconciliation; exact cross-contract tuple/owner/source verification remains in progress.

## 1. Inventory and index reconciliation

The recursive Git tree contains **48 Markdown files** in `API Contracts/` at the latest root snapshot:
- **41 canonical contract and addendum documents**;
- **1 canonical inventory/reconciliation ledger** (this document);
- **5 compatibility stubs**: four former double-period contract filenames and the former AFTERLIFE inventory path;
- **1 API Contracts index**.

The category counts sum to 48. The canonical inventory ledger is a governance/index artifact, not a 42nd service contract or addendum.

The API index contains **41 unique canonical contract/addendum links** plus a link to this inventory ledger, with **zero missing targets and zero unindexed canonical contract documents**. The five compatibility stubs are intentionally not separate active contracts and are not included as canonical index entries.

Compatibility stubs:
- `MatchBackend - API Contract..md` → `MatchBackend - API Contract.md`
- `MatchService - API Contract..md` → `MatchService - API Contract.md`
- `ObjectiveService - API Contract..md` → `ObjectiveService - API Contract.md`
- `RoleService - API Contract..md` → `RoleService - API Contract.md`
- `AFTERLIFE API Contract Inventory and Reconciliation Ledger.md` → `Ruined Season API Contract Inventory and Reconciliation Ledger.md`

These are explicit moved stubs, not duplicate active specifications. Preserve them for existing backlinks; future edits belong in the canonical files.

## 2. Per-document disposition

| ID | Canonical document | Domain | Document-level disposition |
|---|---|---|---|
| API-01 | [[API Contracts/Bootstrap]] | Lobby bootstrap / composition | WaitingRoomBootstrap composition and startup order; source status is separately stated in the addendum. |
| API-02 | [[API Contracts/CombatService and SurvivorStateService - API Contract]] | Combat / survivor state | Combat effect and participant-state ownership; latest revision 1.3 defines canonical effect and participant tuples. |
| API-03 | [[API Contracts/CraftingService - API Contract]] | Crafting / inventory transactions | Recipe governance and craft orchestration; latest revision 1.4 aligns exact craft tuples and shared statuses. |
| API-04 | [[API Contracts/EconomyService and ReceiptHandler - API Contract]] | Economy / receipts | Economy semantics and singleton receipt callback; catalog IDs, grant definitions and receipt fingerprints remain incomplete. |
| API-05 | [[API Contracts/EscapeCoordinator - API Contract]] | Individual escape | Latest revision 1.2 makes the third tuple value reason/nil; SurvivorStateService commits Escaped. |
| API-06 | [[API Contracts/InventoryService - API Contract]] | Inventory / atomic mutations | Latest revision 1.4 defines the shared transaction envelope and idempotency boundary. |
| API-07 | [[API Contracts/InventoryService Atomic Transactions - Contract Addendum]] | Inventory / historical addendum | Preserve as addendum; its older short signature is subordinate to the canonical InventoryService revision 1.4. |
| API-08 | [[API Contracts/LobbyPolicy - API Contract]] | Lobby policy | AllReady readiness policy is provisional, not owner-approved; current source signature includes readinessPolicy. |
| API-09 | [[API Contracts/LobbyService - API Contract]] | Lobby state / membership | Current source reconciliation records in-memory membership and remaining revision/invite/token/restart gaps. |
| API-10 | [[API Contracts/MapHazardService - API Contract]] | Environmental hazards | Proposed missing domain contract; no source module is claimed. |
| API-11 | [[API Contracts/MapLoader - API Contract]] | Map loading | Map lifecycle contract; source module does not prove authored map templates/assets exist. |
| API-12 | [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]] | Map manifests / catalogs | Proposed compiler and runtime projection; owner approval and implementation pending. |
| API-13 | [[API Contracts/MapVoteService - API Contract]] | Lobby map voting | One initial lobby vote only; no-vote leaves MapId unset and no default map is invented. |
| API-14 | [[API Contracts/Match Client and Remote Protocol - API Contract]] | Client / remote protocol | Proposed remote boundary; no production client/shared source or integrated HUD is established. |
| API-15 | [[API Contracts/Match Outcome Policies - API Contract]] | Outcome / reward / disconnect policies | Proposed RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy; owner approval pending. |
| API-16 | [[API Contracts/MatchArrivalService - API Contract]] | Match admission | Durable per-player arrival and roster-completion event semantics; consumers must subscribe before admission starts. |
| API-17 | [[API Contracts/MatchPlaceBootstrap]] | Match bootstrap / composition | Current composition is incomplete; gameplay, result, reward, return and shutdown services are not all constructed/started. |
| API-18 | [[API Contracts/MatchRecordRepository - API Contract]] | Durable initial transfer records | Proposed repository boundary; current source MatchBackend still owns DataStore persistence pending extraction. |
| API-19 | [[API Contracts/MatchResults and ReturnToHub - API Contract]] | Results / return orchestration | Proposes immutable result finalization and return orchestration; implementation pending. |
| API-20 | [[API Contracts/MatchResultsRepository - API Contract]] | Durable result aggregate | Proposed single MatchId aggregate for immutable Result/RewardPlan and mutable GrantDeliveryLedger/ReturnLedger. |
| API-21 | [[API Contracts/MatchRuntimeService - API Contract]] | Match lifecycle coordinator | Module exists but is not composed by current MatchPlaceBootstrap; exact constructor/source alignment remains open. |
| API-22 | [[API Contracts/MultiplayerConfig - API Contract]] | Multiplayer configuration | PlaceId sentinels remain zero; readiness/player values are provisional until approved. |
| API-23 | [[API Contracts/PingService - API Contract]] | Team communication | Proposed voice-independent ping service; no production service/client integration is established. |
| API-24 | [[API Contracts/PlayerDataService - API Contract]] | Persistent profile | Sole profile writer in the target design; lease, queue, fingerprint and shutdown behavior require source alignment. |
| API-25 | [[API Contracts/PlayerProfileSessionService - API Contract]] | Profile admission/session lifecycle | Owns admission/loading lifecycle and delegates durable profile writes/release coordination to PlayerDataService/ShutdownCoordinator. |
| API-26 | [[API Contracts/ResourceService - API Contract]] | World resources | Collection operation identity and inventory transaction handoff; latest revision 1.4 defines the canonical result tuple. |
| API-27 | [[API Contracts/ReturnArrivalService - API Contract]] | Lobby return admission | Proposed validation of return arrivals against MatchResultsRepository ReturnLedger; implementation pending. |
| API-28 | [[API Contracts/ReturnTransferBackend - API Contract]] | Return transport | Per-player TeleportAsync transport adapter; does not own durable return state; implementation pending. |
| API-29 | [[API Contracts/RewardOutboxRepository and Dispatcher - API Contract]] | Future reward materialization | Explicitly non-authoritative future alternative; must not compete with MatchResultsRepository V1 ledger. |
| API-30 | [[API Contracts/RewardService - API Contract]] | Reward delivery | Delivery-only from persisted GrantDeliveryLedger via PlayerDataService; RewardPolicy calculation occurs during result finalization. |
| API-31 | [[API Contracts/RoleHistoryStore - API Contract]] | Role fairness persistence | Dedicated role history store; current source alignment and lifecycle remain subject to its contract. |
| API-32 | [[API Contracts/ShelterService - API Contract]] | Shelter / buildables | Placement/repair and BuildableKit transaction flow; latest revision 1.4 corrects kit identity and tuples. |
| API-33 | [[API Contracts/MatchCoordinator - API Contract]] | Lobby-to-match transfer orchestration | Exact transfer status handling is proposed; source still lacks durable restart recovery and does not return Partial. |
| API-34 | [[API Contracts/ShutdownCoordinator - API Contract]] | Server shutdown | Single shutdown/drain coordinator proposed; no source integration or bounded shutdown verification claimed. |
| API-35 | [[API Contracts/ThreatService - API Contract]] | Threat abilities | Latest revision 1.4 corrects request tuple and effect lifecycle; numeric values/cooldowns/ranges remain unapproved. |
| API-36 | [[API Contracts/TrustedInteractionAdapter - API Contract]] | Trusted world interaction | Latest revision 1.2 makes the public entrypoint HandleInteraction(player, requestEnvelope); no source module exists. |
| API-37 | [[API Contracts/WaitingRoomServer - API Contract]] | Lobby client adapter | Current constructor requires MapVoteService and PlayerProfileSessionService; dependency header corrected in Wave 7. |
| API-38 | [[API Contracts/MatchBackend - API Contract]] | Transfer backend facade | Canonical contract; double-period path is a compatibility stub only. |
| API-39 | [[API Contracts/MatchService - API Contract]] | Match phase / outcome | Canonical contract; double-period path is a compatibility stub only. |
| API-40 | [[API Contracts/ObjectiveService - API Contract]] | Objective graph / progress | Canonical contract; double-period path is a compatibility stub only. |
| API-41 | [[API Contracts/RoleService - API Contract]] | Role assignment | Canonical contract; double-period path is a compatibility stub only. |

## 3. Cross-contract ownership model currently proposed

The controlling proposed result/reward/return boundary is:
1. **MatchService** owns match phase and terminal outcome.
2. **MatchResultsService** freezes/finalizes the immutable Result and invokes pure versioned **RewardPolicy** during finalization.
3. **MatchResultsRepository** owns the durable per-MatchId aggregate: immutable Result + RewardPlan, mutable GrantDeliveryLedger and ReturnLedger.
4. **RewardService** claims and delivers persisted GrantDeliveryLedger obligations through **PlayerDataService** under the valid profile lease; it does not calculate rewards.
5. **ReturnToHubCoordinator** orchestrates participant return using ReturnLedger and **ReturnTransferBackend**.
6. **ReturnArrivalService** verifies destination admission before lobby restoration.
7. **ShutdownCoordinator** is the proposed single drain/preservation owner; it must not mark unresolved obligations complete.

The separate RewardOutboxRepository is a future non-authoritative materialization alternative, not the V1 durable obligation owner.

## 4. Verified document-level consistency checks

- The API index covers all 41 canonical docs; no canonical document is unindexed.
- Four double-period filenames and the former AFTERLIFE inventory path are explicit compatibility stubs.
- Latest addenda clarify earlier tuple sketches in several contracts: EscapeCoordinator revision 1.2; ThreatService revision 1.4; TrustedInteractionAdapter revision 1.2; CraftingService revision 1.4; ResourceService revision 1.4; ShelterService revision 1.4; InventoryService revision 1.4.
- Earlier signatures remain in historical/addendum chronology. The latest applicable revision is the controlling proposed tuple; do not treat every earlier signature as simultaneously current.
- InventoryService's canonical transaction envelope is `ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`; the short five-argument form in the older standalone addendum is subordinate to the canonical revision 1.4.
- RewardPolicy's `grantEnvelopes` are the participant-level contents wrapped by MatchResultsService into the immutable RewardPlan persisted by MatchResultsRepository. The API does not create a separate RewardOutbox authority.
- LobbyPolicy's `AllReady` policy and the 8–12 player direction remain provisional/owner-pending; they are not approved settings.
- The MapVoteService no-vote path leaves MapId unset; no default map is inferred.
- PlaceId zero sentinels and the empty monetization catalog remain blockers, not production configuration.

## 5. Wave 7 correction — bootstrap dependency metadata

SA-031 identified stale top-level dependency lists:
- WaitingRoomBootstrap's header omitted MapVoteService, PlayerProfileSessionService, PlayerDataService, MonetizationService and MultiplayerConfig despite the later source reconciliation describing those constructed dependencies.
- WaitingRoomServer's header omitted MapVoteService and PlayerProfileSessionService even though its current constructor requires them.

The headers were reconciled to the later source-aligned dependency records. This is documentation-only and does not claim the bootstraps or services are fully composed or operational.

## 6. Remaining W3 verification work

- Crosswalk every caller/consumer against exact method tuple, status enum, identity key, expected revision, retry semantics and failure/recovery behavior.
- Reconcile all dependency headers and constructor arguments against the committed source version, especially MatchPlace composition and the MatchRuntimeService constructor.
- Confirm which latest addenda supersede earlier method signatures and add local supersession pointers where the chronology is ambiguous.
- Resolve MatchCoordinator's missing Partial result/restart recovery path and LobbyService's documented concurrency/invite/token/restart gaps.
- Reconcile InventoryService's exact operation envelope with ResourceService, CraftingService and ShelterService call sites.
- Reconcile PlayerDataService/PlayerProfileSessionService/ShutdownCoordinator lifecycle and ensure one profile lease/release owner.
- Keep every owner approval, reward value, disconnect policy, monetization catalog, PlaceId and implementation gate pending until explicitly authorized and evidenced.

**Execution boundary:** contracts are design records. This ledger does not prove a service exists, is composed, passes tests, runs in Studio, or is published. No source code, tests, Studio sessions, playtests, asset imports or deployment were performed.


## 7. Inventory transaction consumer crosswalk — Wave 8

| Consumer | Stable operation identity | Canonical InventoryService call | Retry/commit boundary |
|---|---|---|---|
| ResourceService | server-generated CollectionOperationId | `ApplyInventoryTransaction(player, operationId, expectedRevision, {}, outputs, "ResourceService", {ResourceNodeId, CollectionGeneration})` | Same operation ID and output payload across retry; refresh only ExpectedRevision on definitive revision Conflict; node depletion commits only after Succeeded/AlreadyApplied. |
| CraftingService | server-generated craft operation ID | `ApplyInventoryTransaction(player, operationId, expectedRevision, recipeInputs, recipeOutputs, "CraftingService", {RecipeId, RecipeVersion, CatalogVersion})` | One atomic input/output mutation; preview does not consume; same operation ID/payload reconciled on Pending/Unavailable. |
| ShelterService | KitConsumeOperationId derived from PlacementRequestId | `ApplyInventoryTransaction(player, kitConsumeOperationId, expectedRevision, kitConsumeInputs, {}, "ShelterService", {PlacementRequestId, ReservationId, BuildableId, KitItemId})` | Consume exactly one BuildableKit; create/confirm one StructureId only after Succeeded/AlreadyApplied; no speculative compensation. |

The old five-argument form remains in the standalone Atomic Transactions addendum and an earlier architecture sketch. Both are now explicitly marked historical/subordinate to InventoryService revision 1.4. Exact runtime call-site verification remains open because this pass reconciles contract documents, not implementation code.


## 8. Profile-session and shutdown participant crosswalk — Wave 9

- **PlayerProfileSessionService** owns admission/loading lifecycle and per-player departure signaling. Its `BeginShutdown(deadlineContext)` is clarified as a participant-local hook only.
- **ShutdownCoordinator** owns the single global Draining state, BindToClose lifecycle, deadline budget, participant ordering and drain summary. It invokes the profile-session participant hook once.
- **PlayerDataService** remains the sole profile writer and exact LeaseToken/LeaseGeneration release executor after the accepted per-UserId FIFO queue is drained.
- PlayerProfileSessionService.Destroy must disconnect listeners and delegate drain/release; it must not independently release profiles in competition with PlayerDataService.Destroy or ShutdownCoordinator.
- The shorter dependency name `ProfileSessionService` appears in MatchRuntimeService/other source-aligned records while the canonical contract is `PlayerProfileSessionService`. Verify constructor injection resolves to the same instance; do not create a second session owner. This source alias check remains open.

This is a proposed contract clarification, not evidence that the current source has token fencing, FIFO draining, one global shutdown coordinator or complete departed-player reward recovery.


## Runtime source-presence crosswalk — Wave 18 — 27 December 2026

**Inventory basis:** recursive tree enumeration of `Games/Project 001 - Ruined Season/Source Code/src/` found 21 Lua/Luau files: 19 service modules and two place bootstraps. The 36 files under `prototypes/` (28 audio and eight UI) are excluded from runtime-source presence. "Present" below means a source file exists; it does not imply that the full proposed contract is implemented or tested.

| API ID | Contract | Runtime source presence | Static disposition |
|---|---|---|---|
| API-01 | Bootstrap | Two place bootstraps exist | Composition is partial; MatchPlace lacks the proposed full service graph and central shutdown. |
| API-02 | CombatService / SurvivorStateService | Absent | Proposed only. |
| API-03 | CraftingService | Absent | Proposed only. |
| API-04 | EconomyService / ReceiptHandler | No equivalent module; MonetizationService/Catalog exist | Partial monetization adapter is not the proposed economy/receipt ownership model. |
| API-05 | EscapeCoordinator | Absent | Proposed only. |
| API-06 | InventoryService | Absent | Proposed only. |
| API-07 | InventoryService transaction addendum | No source | Proposed addendum only. |
| API-08 | LobbyPolicy | Present: `LobbyPolicy.lua` | `CanStart(lobby, readinessPolicy)` exists; AllReady is enforced while still marked provisional (SA-060). |
| API-09 | LobbyService | Present: `LobbyService.lua` | Current in-memory lobby implementation; verify latest revision/token semantics against full contract. |
| API-10 | MapHazardService | Absent | Proposed only. |
| API-11 | MapLoader | Present: `MapLoader.lua` | Current `LoadMap(mapId, matchId)` and template-based loader; manifest/versioned projection remains unimplemented. |
| API-12 | MapManifestCompiler / Catalog Registry | Absent | Proposed only. |
| API-13 | MapVoteService | Present: `MapVoteService.lua` | Shorter signatures and vote lifecycle differ from proposed VoteId/revision contract (SA-059). |
| API-14 | Match Client / Remote Protocol | No match client/remote implementation | WaitingRoomServer implements lobby remotes only; UI files are prototypes. |
| API-15 | Match Outcome Policies | Absent | Proposed policy interfaces only. |
| API-16 | MatchArrivalService | Present: `MatchArrivalService.lua` | Current LobbyId/MatchId arrival flow; no TransferId/ArrivalAttemptId in source and record lookup occurs after RecordArrival (SA-062). |
| API-17 | MatchPlaceBootstrap | Present: `MatchPlaceBootstrap.server.lua` | Constructs admission/profile/monetization only; gameplay/runtime/result/return composition absent. |
| API-18 | MatchRecordRepository | Absent | MatchBackend still directly owns transfer DataStore persistence. |
| API-19 | MatchResults / ReturnToHub | MatchService present; MatchResultsService and ReturnToHubCoordinator absent | Proposed result and return orchestration not implemented. |
| API-20 | MatchResultsRepository | Absent | Immutable result/reward/return aggregate remains proposed. |
| API-21 | MatchRuntimeService | Present: `MatchRuntimeService.lua` | Module exists but is not constructed/started by MatchPlaceBootstrap. |
| API-22 | MultiplayerConfig | Present: `MultiplayerConfig.lua` | Zero PlaceId sentinels intentionally prevent startup until configured; AllReady validation enforces provisional policy. |
| API-23 | PingService | Absent | Proposed only. |
| API-24 | PlayerDataService | Present: `PlayerDataService.lua` | P0 source gap: durable lock is JobId + ExpiresAt only (no LeaseToken/LeaseGeneration); timestamp captured before yielding UpdateAsync; no per-UserId FIFO queue; reward/purchase tombstones lack canonical payload fingerprints; ReleaseProfile/Destroy clear local state even if durable release fails (SA-066). |
| API-25 | PlayerProfileSessionService | Present: `PlayerProfileSessionService.lua` | Profile orchestration exists; PlayerRemoving directly releases profiles and is not coordinated through ShutdownCoordinator. |
| API-26 | ResourceService | Absent | Proposed only. |
| API-27 | ReturnArrivalService | Absent | Proposed only. |
| API-28 | ReturnTransferBackend | Absent | Proposed only. |
| API-29 | RewardOutboxRepository / Dispatcher | Absent by design | Future non-authoritative alternative; not V1 grant authority. |
| API-30 | RewardService | Present: `RewardService.lua` | Current mutable match snapshot/policy calculation and PlayerDataService writes diverge from immutable RewardPlan/ledger delivery. |
| API-31 | RoleHistoryStore | Present: `RoleHistoryStore.lua` | Dedicated DataStore-backed role history source exists; verify all current retry/lease semantics separately. |
| API-32 | ShelterService | Absent | Proposed only. |
| API-33 | MatchCoordinator | Present: `MatchCoordinator.lua` | Current boolean success tuple conflicts with contract's Accepted/Rejected/Pending string status (SA-061). |
| API-34 | ShutdownCoordinator | Absent | Both place bootstraps register independent BindToClose callbacks (SA-064). |
| API-35 | ThreatService | Absent | Proposed only. |
| API-36 | TrustedInteractionAdapter | Absent | ObjectiveService still exposes UpdateProgress directly; trusted boundary remains design-only (SA-065). |
| API-37 | WaitingRoomServer | Present: `WaitingRoomServer.lua` | Current caller branches on boolean MatchCoordinator success and invokes legacy MapVoteService signatures. |
| API-38 | MatchBackend | Present: `MatchBackend.lua` | Direct `AFTERLIFE_MatchTransfers_v1` persistence; no TransferId in current source; repository extraction and newer transfer identity remain proposed. |
| API-39 | MatchService | Present: `MatchService.lua` | Match lifecycle module exists but is not composed in MatchPlace bootstrap. |
| API-40 | ObjectiveService | Present: `ObjectiveService.lua` | Current UpdateProgress path has no trusted adapter or manifest/phase version enforcement. |
| API-41 | RoleService | Present: `RoleService.lua` | Role assignment module exists and uses RoleHistoryStore; source presence does not imply full contract verification. |

### Source-presence interpretation

- **Present** is not equivalent to contract-complete, owner-approved, integrated, tested or deployed.
- **Absent** means no matching runtime module was found in the enumerated `src/` tree. It does not mean the concept or a prototype is absent.
- MonetizationService is not relabelled EconomyService/ReceiptHandler; prototype UI/audio modules are not treated as runtime services.
- The source-presence matrix is a navigation and scope baseline. The remaining detailed crosswalk must compare every public method, constructor dependency, caller, tuple, state transition, idempotency key, persistence owner, retry path, failure state and cleanup behavior.


## Wave 37 — canonical API contract title normalization — 27 December 2026

The 41 canonical API contract/addendum documents were checked for project-name consistency. **29 current contract titles** that still began with “AFTERLIFE” were retitled to “Ruined Season”; RoleHistoryStore had already been retitled during the OD-060 source-constraint correction. The remaining canonical contract docs already use Ruined Season or neutral service titles and were left unchanged. All five compatibility stubs (four former double-period paths and the former AFTERLIFE inventory path) remain untouched. Persistent AFTERLIFE DataStore names and other legacy runtime identifiers remain unchanged as compatibility/provenance identifiers. No API behavior or source code changed.


## SA-086 — MapVoteService delayed finalizer lacks generation identity

- **Severity:** P2 — lifecycle isolation / source-contract mismatch; no premature-finalization defect reproduced.
- **Source:** `Games/Project 001 - Ruined Season/Source Code/src/server/Services/MapVoteService.lua` and `WaitingRoomServer.lua`.
- **Contract:** `MapVoteService - API Contract.md` requires VoteId/VoteRevision so a stale delayed task cannot mutate a later vote generation.
- **Observed source:** StartVote stores no generation ID; WaitingRoomServer schedules a delayed callback that invokes FinalizeVote by LobbyId only. FinalizeVote reads the current state and checks the current state's EndsAt before mutation. Therefore an old callback cannot finalize a replacement vote before that replacement's deadline. If it runs after the replacement's deadline, it can finalize that already-expired vote before its own timer callback; that is eligible by the current deadline rule, but it is still cross-generation coupling and does not meet the stricter contract.
- **Disposition:** P2 hardening/source-contract mismatch, not a confirmed P1 lobby-integrity failure. Add VoteId/expected revision if strict generation isolation remains the intended contract. Test old callback both before and after the replacement deadline; distinguish StaleEvent from VoteStillOpen and do not claim early finalization without reproduction. No code change or owner policy decision made.


## Wave 41 — API contract body terminology and legacy identifier separation

A body-text pass over the 41 canonical API contracts updated 18 current project-name phrases/taglines from AFTERLIFE to Ruined Season. Historical import repository references and persistent identifiers such as `AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1`, `AFTERLIFE_MatchTransfers_v1`, and the `AfterlifeMaps` folder path were intentionally preserved as compatibility/provenance identifiers. The historical AFTERLIFE Art Direction Bible remains preserved as provenance; the adapted [[Art/Ruined Season Art Direction Bible]] is now the governing Ruined Season authority under OD-061. No API signatures, storage keys, schemas, source code or behavior changed.


## Wave 45 — full canonical API contract wiki-link path check

All **41 canonical API contract/addendum documents** were fetched and scanned against the canonical root tree. Their 57 wiki links resolve: 1 exact canonical path and 56 unique-basename resolutions; **zero unresolved or ambiguous targets**. The five compatibility stubs and historical AFTERLIFE inventory alias were not counted as canonical contracts. This is wiki-link path validation only; it does not validate heading/block anchors, Markdown links, external URLs, API semantics, caller signatures or runtime implementation.


## Wave 46 — party matchmaking and continuation contract inventory — 27 December 2026

Four canonical contracts were added under OD-067/OD-068:
- API-42 — PartyService: absent runtime module; server-authoritative party membership contract.
- API-43 — PartyMatchmakingPolicy: present pure policy kernel; Luau parser and automated tests outstanding.
- API-44 — PartyMatchmakingService: absent runtime module; durable cross-server queue/placement contract.
- API-45 — MatchContinuationService: absent runtime module; post-match choice/cohort contract.

The canonical contract inventory now covers 45 documents; the API Contracts folder contains 52 Markdown files including compatibility stubs and inventory artifacts. This is a document/source-presence update, not semantic conformance or runtime verification.


## Wave 47 — unified lobby and placement-driven matchmaking contracts — 27 December 2026

OD-069 adds one canonical service contract:
- API-46 — MatchPlacementService: proposed new MatchId/PlacementId-based placement, transfer, destination admission handoff and recovery; runtime service absent.

The PartyMatchmakingPolicy contract is revised to v1.1 for solo eligibility, candidate-tier ordering, dense-array validation and pure queue composition. LobbyService and WaitingRoomServer contracts gain OD-069 cross-server friend routing, queue entry and public StartLobby migration boundaries. The canonical contract inventory now covers 46 documents; API Contracts folder total includes compatibility stubs and inventory artifacts. Contract text does not prove source integration or runtime behavior.
