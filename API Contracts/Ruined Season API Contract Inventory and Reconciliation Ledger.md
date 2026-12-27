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
