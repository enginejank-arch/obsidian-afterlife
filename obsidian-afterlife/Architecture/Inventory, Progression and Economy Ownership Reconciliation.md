# AFTERLIFE — Inventory, Progression and Economy Ownership Reconciliation

**Version:** 1.0  
**Status:** Proposed architecture reconciliation — owner review required; implementation pending  
**Review date:** 2026-12-26  
**Scope:** Match-local inventory, persistent player profiles, earned progression, monetization, receipts, crafting, resource collection, shelter placement and match rewards  
**Source of truth:** Existing AFTERLIFE Obsidian vault contracts on `main`  
**Execution boundary:** Design/documentation only. No Lua implementation, tests, Studio execution, playtests or deployment.

---

## 1. Purpose

Reconcile the existing service contracts so each state domain has one owner and cross-service mutations have explicit atomicity, idempotency and recovery boundaries.

This document does not replace the individual API contracts. It identifies their current agreements and gaps, then proposes a shared transaction vocabulary for owner review.

## 2. Reviewed contracts

- [[PlayerDataService - API Contract]]
- [[InventoryService - API Contract]]
- [[EconomyService and ReceiptHandler - API Contract]]
- [[RewardService - API Contract]]
- [[ResourceService - API Contract]]
- [[CraftingService - API Contract]]
- [[ShelterService - API Contract]]
- [[MatchResults and ReturnToHub - API Contract]]
- [[Match Gameplay Integration and Readiness Contract]]
- [[MatchPlaceBootstrap]]

The contracts remain proposed design artifacts. No corresponding runtime modules were established by this review.

## 3. Canonical ownership model

| State / responsibility | Sole owner | Boundary |
|---|---|---|
| Permanent player profile, schema, session lock, profile revision and durable profile transaction | PlayerDataService | Only service allowed to read/write persistent player-profile records |
| Currency policy, catalog, wallet semantics and entitlement policy | EconomyService | Validates semantic mutations; delegates durable profile changes to PlayerDataService |
| Roblox purchase callback and receipt orchestration | ReceiptHandler | Exactly one ProcessReceipt owner; delegates grant decisions to EconomyService and durable mutation to PlayerDataService |
| Match-earned reward calculation | RewardPolicy | Pure, versioned calculation of immutable RewardPlan during MatchResultsService finalization | Mutable match snapshots, profile writes or delivery state |
| Match-earned reward delivery and idempotency | RewardService | Claims MatchResultsRepository GrantDeliveryLedger obligations and applies them through PlayerDataService under a valid profile lease | Recalculation, separate authoritative outbox, purchase receipt handling |
| Match-local item inventory | InventoryService | Owns item quantities, stacks, capacity, item identity and match-local revisions; does not own permanent profile inventory |
| World resource nodes and collection claims | ResourceService | Owns node lifecycle; calls InventoryService through a transaction-safe public API |
| Recipe governance and crafting operation lifecycle | CraftingService | Owns recipe eligibility and craft operation state; InventoryService owns ingredient/output mutations |
| Shelter structure instances, placement, damage, repair and protection | ShelterService | Owns match-local structures; consumes craft/inventory outcomes through a defined handoff |
| Match result and winner | MatchService / MatchResultsService | MatchService determines terminal outcome; MatchResultsService freezes canonical result |
| Durable match/transfer/result/return records | MatchRecordRepository | Separate from player profile storage |
| Return orchestration | ReturnToHubCoordinator | Coordinates transfer; does not directly write repository internals or own lobby state |

No gameplay service may directly mutate another service's private tables. No service other than PlayerDataService may write player profile keys.

## 4. Important domain separation

### 4.1 Persistent profile versus match inventory

PlayerDataService owns permanent progression, cosmetics, entitlements, wallets, receipt history and match reward grant history.

InventoryService owns temporary match inventory for one player in one MatchId. Match-local items, shelter structures, resource nodes and crafting state must not be written into the permanent profile by default.

A paid cosmetic entitlement is not a match item. A match item is not a permanent entitlement. The client may display both in one UI, but their authority and storage paths remain separate.

### 4.2 Earned currency versus purchased currency

EconomyService owns currency policy and semantic source/sink validation. PlayerDataService persists the resulting wallet/ledger mutation. Earned match rewards and purchase receipts must use distinct operation types and idempotency namespaces.

The profile may retain bounded audit references, but it must not grow an unbounded event history.

### 4.3 Match reward versus purchase receipt

- Purchase idempotency is anchored to Roblox PurchaseId.
- Match reward idempotency is anchored to MatchId + UserId + RewardDefinitionVersion + RewardCategory in the persisted MatchResultsRepository GrantDeliveryLedger; RewardPolicy calculates the immutable RewardPlan and RewardService delivers persisted obligations through PlayerDataService.
- A receipt retry must never create a match reward.
- A reward retry must never be treated as a purchase receipt.
- ReceiptHandler remains the only ProcessReceipt callback owner.

## 5. Contract gaps and conflicts

### 5.1 InventoryService has no transaction API matching its consumers

InventoryService 1.0 currently exposes AddItem, RemoveItem, TransferItem and UseItem. It requires atomic mutations in principle, but it does not define an operation ID, expected revision, durable-in-memory operation record, or a single atomic multi-input/multi-output transaction method.

CraftingService's earlier short-form sketch is superseded by the canonical seven-argument InventoryService revision 1.4. The current cross-domain operation is:

`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`

ResourceService requires an idempotent item grant after claiming a node. ShelterService requires a safe craft-to-placement handoff and compensation semantics.

**Gap:** These consumers require stronger guarantees than the current InventoryService API explicitly exposes.

**Proposal for owner review:** Add one canonical match-local transaction boundary to InventoryService, with a stable operation ID and revision precondition. It should support a complete validated input/output delta as one logical operation, reject without partial mutation, and return the original outcome for duplicate operation IDs. This is a proposed API direction, not an approved implementation signature.

### 5.2 Cross-service operations need explicit commit ownership

Resource collection currently claims a node, requests an inventory grant, then commits depletion after confirmation. Crafting consumes inputs and grants outputs. Shelter placement reserves a world location and then commits craft/material consumption.

Each operation must define:
- Which service creates the operation ID.
- Which service owns the operation state machine.
- Which service is authoritative for the inventory mutation.
- What counts as a definitive rejection versus Pending/uncertain.
- How a duplicate request retrieves the original result.
- Who owns compensation if a later world-side commit fails.
- How match shutdown preserves unresolved operations.

**Proposal:** The domain service that owns the user action owns the orchestration record; InventoryService owns the actual inventory mutation record. No consumer may invent a second inventory mutation after an uncertain result. Reconciliation queries the same operation ID.

### 5.3 PlayerDataService and EconomyService transaction envelope needs one shared schema

PlayerDataService proposes `ApplyProfileTransaction(userId, operationId, expectedRevision, mutationDescriptor)` with outcomes Applied, AlreadyApplied, Rejected, Pending, Conflict, Unavailable or UnsupportedSchema.

EconomyService proposes `ApplyCurrencyMutation(userId, currencyId, amount, transactionContext)` and `GetTransactionStatus(userId, idempotencyKey)`.

**Gap:** The EconomyService semantic request and PlayerDataService durable envelope need a documented mapping for operation ID, expected profile revision, source/sink, catalog/reward version, related PurchaseId/MatchId, and stable result codes.

**Proposal:** EconomyService validates a typed mutation descriptor and derives/preserves the caller's stable idempotency key. It submits one profile transaction to PlayerDataService. PlayerDataService commits the wallet change and operation marker together in the same profile update. The exact tuple shapes and policy limits remain to be reconciled in the two API contracts.

### 5.4 ReceiptHandler lifecycle ownership is incomplete

EconomyService and ReceiptHandler contract requires exactly one ProcessReceipt owner. WaitingRoomBootstrap is a lobby bootstrap, while MatchPlaceBootstrap is a separate destination bootstrap. Neither reviewed contract clearly states which server bootstrap owns construction and lifetime of the one ReceiptHandler for every place where purchases can be processed.

**Proposal:** Define one purchase-capable server bootstrap as the lifecycle owner of ReceiptHandler. It registers the callback once, injects the same EconomyService and PlayerDataService instances, and never allows another script to overwrite ProcessReceipt. Match and waiting-room places must not each independently register competing callback owners within the same server process. The actual product-enabled place configuration remains an owner/platform configuration decision.

### 5.5 Match result/return contract exists; integration remains open

The repository already contains [[MatchResults and ReturnToHub - API Contract]]. The open work is not authoring that document from scratch. Its own status identifies reconciliation with MatchRecordRepository, MatchBackend, LobbyService and owner policy for partial return and party continuity.

RewardService must receive the finalized immutable result. Reward outcomes must be durable or recoverable before return coordination advances. A return failure cannot rewrite the result or issue a second reward.

### 5.6 Bootstrap responsibilities are split by place

The repository contains WaitingRoomBootstrap/Bootstrap and MatchPlaceBootstrap contracts. They have different place responsibilities. Shared persistence/economy services need explicit construction and lifecycle placement so there is one authoritative profile session per UserId and one receipt callback owner per running server process.

**Proposal:** Add a responsibility matrix to each bootstrap contract identifying which shared infrastructure and domain services are constructed in that place, which are injected, and which callback/listener each bootstrap may register. Avoid global `_G` state and duplicate service instances.

## 6. Proposed shared transaction vocabulary

All cross-service mutation APIs should use a consistent conceptual outcome vocabulary:

| Outcome | Meaning | Caller behavior |
|---|---|---|
| Succeeded / Applied | Mutation is confirmed committed | Continue the owning domain operation |
| AlreadyApplied | Same operation ID was committed previously | Return the original result; do not mutate again |
| Rejected | Definitive validation/business rejection with no mutation | Release any safe reservation and return stable reason |
| Pending | Mutation may have committed; result is not yet authoritative | Keep operation recoverable; query/reconcile same ID |
| Conflict | Revision or ownership precondition failed | Refresh authoritative snapshot; do not blindly retry |
| Unavailable | Dependency could not establish outcome | Treat as recoverable/uncertain when commit may have occurred |
| UnsupportedSchema | Stored or requested version cannot be safely interpreted | Fail closed and route to recovery/migration policy |

Do not collapse Pending, Unavailable and Rejected into one generic failure. A timeout is not proof that no mutation occurred.

## 7. Proposed transaction envelopes

### 7.1 Match-local inventory operation

Conceptual fields:
- MatchId, UserId, OperationId, OperationType.
- ExpectedInventoryRevision.
- Item definition/catalog version.
- Complete input delta and output delta.
- Owning domain correlation ID (NodeInstanceId, CraftRequestId or PlacementRequestId).
- CreatedAt and stable reason code.

The inventory service validates the entire delta before mutation, applies it as one logical revision change, records the outcome for the match lifetime, and returns a safe snapshot. The retention duration and recovery semantics after a server crash require a separate decision; this contract must not imply match-local memory state is durable across server failure.

### 7.2 Persistent profile operation

Conceptual fields:
- UserId, OperationId, OperationType.
- ExpectedProfileRevision.
- SchemaVersion and catalog/reward definition version.
- Typed mutation descriptor.
- Source/Sink and related MatchId or PurchaseId.
- CreatedAt and stable reason code.

PlayerDataService owns the durable operation marker and profile mutation. The UpdateAsync transform must remain deterministic, non-yielding and free of external side effects.

### 7.3 Cross-service domain operation

ResourceService, CraftingService, ShelterService and RewardService keep their own domain operation identifiers and state. When they invoke InventoryService, EconomyService or PlayerDataService, they pass a stable correlation key and preserve it through every retry.

The domain operation is complete only when all required downstream commits are confirmed or a documented recoverable state has been recorded.

## 8. Required reconciliation edits before implementation

1. InventoryService: define operation IDs, expected revision, atomic input/output transaction, duplicate result lookup, stable statuses and match-scoped cleanup.
2. CraftingService: replace informal inventory mutation sequence with the agreed InventoryService transaction contract; define reservation/commit/cancel ordering and compensation owner.
3. ResourceService: define collection-generation idempotency and map its node claim lifecycle to the agreed inventory operation API.
4. ShelterService: define the exact craft-result/reservation/placement commit protocol and compensation owner.
5. PlayerDataService: define typed mutation descriptors and durable operation-ledger semantics for currency, cosmetics, entitlements, purchase receipts and match rewards.
6. EconomyService: map semantic currency/entitlement operations to PlayerDataService's transaction envelope and define stable return statuses.
7. RewardService: map reward category grants to EconomyService; define how non-currency rewards are committed and deduplicated.
8. ReceiptHandler: define callback registration/lifecycle owner and exact durable acknowledgement mapping.
9. WaitingRoomBootstrap and MatchPlaceBootstrap: document which services/callbacks each place owns and how profile session ownership is shared without duplicate instances.
10. MatchResults/ReturnToHub: reconcile result/reward/return state with MatchRecordRepository, MatchBackend and LobbyService.

## 9. Owner decisions — not assumed

- Whether match-local inventory operations need only server-lifetime idempotency or a durable recovery record across server loss.
- Whether a crafting operation can be cancelled after ingredient reservation, and the exact refund/compensation policy.
- Whether shelter placement failure after a committed craft returns materials automatically or creates a recoverable compensation obligation.
- Which places sell products and therefore own ReceiptHandler lifecycle.
- Approved V1 currency types, wallet caps, product catalog, prices, refunds and support policy.
- Retention limits for profile operation history, purchase receipts and match reward grant references.
- Whether any non-currency match rewards are granted directly by a dedicated entitlement API or exclusively through EconomyService.
- Actual PlaceIds and published experience topology.

No values or policies are selected here.

## 10. Future ideas register

- A single transaction-sequence diagram covering collection, crafting, shelter placement, match rewards and purchase receipts.
- A support-facing operation explorer keyed by operation ID, PurchaseId or MatchId, returning sanitized state only.
- A catalog linter that checks cosmetic silhouette/readability constraints and flags any paid gameplay-affecting fields.
- A data-retention registry mapping each profile field and operation record to purpose, access and approved retention.
- A match-local transaction journal with bounded memory and clear non-durable semantics, distinct from persistent profile ledgers.
- A purchase-place ownership matrix to prevent duplicate ProcessReceipt registration.

These are proposals for later evaluation. Preserve existing ideas elsewhere in the vault.

## 11. Status

- [x] Reviewed existing profile, inventory, economy, receipt, reward, resource, crafting and shelter contracts.
- [x] Confirmed separation between persistent profile and match-local inventory.
- [x] Identified missing InventoryService atomic transaction/idempotency surface.
- [x] Identified PlayerDataService/EconomyService transaction-envelope mapping gap.
- [x] Identified ReceiptHandler bootstrap lifecycle ownership gap.
- [x] Confirmed MatchResults and ReturnToHub contract exists; integration remains open.
- [ ] Owner review of proposed ownership and transaction boundaries.
- [ ] InventoryService API contract reconciled.
- [ ] PlayerDataService/EconomyService API contracts reconciled.
- [ ] ReceiptHandler lifecycle assigned to a bootstrap owner.
- [ ] Resource/Crafting/Shelter/Reward consumer contracts reconciled.
- [ ] Match result/return integration reconciled with durable match repository and lobby backend.
- [ ] Implementation and verification separately authorized.
- [ ] Production approval.

AFTERLIFE — Every mutation has one owner, one identity and one recoverable outcome.


The seven-argument envelope is now used by the ResourceService and CraftingService contracts. ShelterService revision 1.5 defines the BuildableKit consume call with its own stable KitConsumeOperationId, `sourceService="ShelterService"` and bounded placement context. The old five-argument sketch in this document and the standalone atomic-transactions addendum is historical only. Source implementation still needs to be checked against this proposed API.
