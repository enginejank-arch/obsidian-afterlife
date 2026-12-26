# AFTERLIFE — InventoryService Atomic Transaction Addendum

**Applies to:** InventoryService API Contract 1.0  
**Proposed revision:** 1.1  
**Status:** Proposed design addendum — implementation pending

## 1. Why this addendum exists

CraftingService, ShelterService and ResourceService need multi-item all-or-nothing inventory changes. Separate RemoveItem and AddItem calls cannot guarantee atomicity and may lose ingredients or duplicate outputs after uncertain outcomes.

## 2. Required API additions

- ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs)
- GetTransactionStatus(player, operationId)

## 3. Transaction envelope

Each operation is scoped to MatchId + UserId + OperationId and contains:
- Expected inventory Revision.
- Canonical input list: ItemId, positive integer Quantity and validated metadata constraints.
- Canonical output list: ItemId, positive integer Quantity and server-owned metadata.
- Source service, stable reason code and operation schema version.
- Optional related ResourceNodeId, RecipeId, StructureId or ObjectiveId.

The same OperationId is reused for every retry of one logical operation. Reusing the key with a different canonical payload returns Conflict.

## 4. Atomic mutation semantics

1. Validate player admission and active match inventory.
2. Validate expectedRevision; stale callers receive Conflict.
3. Validate every input definition, quantity, ownership and metadata constraint.
4. Validate every output definition, quantity, stack limit, metadata and final capacity.
5. Build a complete candidate inventory without mutating the current inventory.
6. Commit all input removals and output grants as one service-owned mutation.
7. Increment inventory Revision exactly once.
8. Record the operation outcome before notifying subscribers.
9. Return a safe snapshot and stable status.

If any validation fails, the inventory remains unchanged. Partial ingredient consumption or partial output grants are prohibited.

Proposed statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. Pending is uncertain, not failure. GetTransactionStatus returns the original outcome and never performs a second mutation.

The operation ledger is match-local and bounded. Pending operations must never be evicted. Terminal entries may be evicted only when no dependent service can legitimately retry them.

## 5. Two-player transfer

TransferItem remains a two-inventory operation. It validates both revisions and computes both resulting inventories before committing either. Mutation ownership is acquired in deterministic UserId order. If atomic two-inventory commit cannot be guaranteed, disable transfers rather than sequence independent removals and additions.

## 6. Service integration

- ResourceService: node claim and item grant share an operation ID. A definitive failed grant releases or restores the node claim.
- CraftingService: all recipe inputs and outputs are submitted in one transaction.
- ShelterService: repair inputs are consumed atomically; placement handoff uses a stable operation ID and explicit compensation if world placement cannot finalize.
- ObjectiveService: item checks are read-only.
- RewardService: permanent currency/cosmetic grants use EconomyService/PlayerDataService, not match inventory.

## 7. Required reconciliation

Before implementation:
- Add these methods to InventoryService's public API.
- Align CraftingService BeginCraft/CommitCraft with this operation envelope.
- Align ShelterService placement and repair commit semantics.
- Align ResourceService collection status and node claim rollback.
- Define operation ledger capacity and cleanup.
- Ensure all consumers distinguish Pending from Rejected.

## 8. Security and performance

All item IDs, metadata, quantities and costs are server-defined. Clients cannot supply operation outcomes or resulting inventory. Bound input/output list lengths and reject unknown fields. InventoryService owns mutation serialization; callers never lock or edit internal tables.

## 9. Status

- [x] Atomic operation envelope proposed.
- [x] Revision conflict and idempotency semantics proposed.
- [x] Crafting/resource/shelter integrations identified.
- [ ] InventoryService main contract reconciled to this addendum.
- [ ] Exact result tuples approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

No code was authored and no tests were run.


---

## Revision 1.1 reconciliation and consumer result rules

The main InventoryService contract now includes the atomic transaction API and its exact outcome tuple. This addendum is the detailed mutation rule set; if wording conflicts, the stricter all-or-nothing and same-operation replay rule applies.

Additional constraints:
- The operation ledger stores a canonical payload fingerprint and original result, not only an OperationId marker.
- The ledger key includes MatchId and UserId. OperationId must be namespaced by source domain and generated server-side.
- A duplicate retry with an identical payload returns AlreadyApplied and the original result. Reusing an operation key with a changed expected payload returns Conflict.
- A retry with a stale expected revision is checked for an existing operation before returning revision Conflict, so a committed transaction is never misreported as uncommitted.
- The final inventory candidate is validated as a whole. No intermediate partial-removal state is externally observable.
- A two-player transfer is one service-owned in-memory commit boundary. It is not implemented as two queued independent inventory transactions.
- Pending operation records survive normal per-match cleanup until a recovery owner has explicitly resolved or preserved the obligation.

**Exact status tuple remains proposed:** `status, safeSnapshotOrNil, operationResultOrReason`. No implementation, tests or production approval are implied.


## Canonical signature supersession note — 2026-12-26

The five-argument `ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs)` shown in this historical addendum is an earlier sketch. The controlling proposed API is the seven-argument signature in [[InventoryService - API Contract]] revision 1.4:

`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`

Consumers must supply the stable source-service name and bounded related entity context. Preserve this addendum for its transaction semantics; do not call the shorter signature as a separate current API.
