AFTERLIFE — InventoryService API Contract

Module: InventoryService.lua
System: Survivor Gameplay
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: MultiplayerConfig.lua

---

1. Purpose

"InventoryService" manages player inventories during AFTERLIFE matches.

It controls:

- Item storage.
- Item pickup.
- Item removal.
- Item stacking.
- Inventory capacity.
- Item transfers.
- Item usage.
- Inventory snapshots.

The server is the sole authority over inventory contents and item ownership.

---

2. Core Responsibilities

InventoryService must:

- Create and manage player inventories.
- Validate item definitions.
- Track item quantities.
- Enforce stack limits.
- Enforce inventory capacity.
- Validate item pickup requests.
- Validate item removal requests.
- Support item transfers when permitted.
- Provide safe inventory snapshots.
- Prevent unauthorized inventory changes.

It must not independently manage world resource spawning or crafting recipes.

---

3. Item Categories

The initial item system should support:

- Wood
- Scrap
- Metal
- Cloth
- Food
- Medical Supplies
- Electrical Components
- Map-Specific Materials
- Tools
- Equipment
- Consumables
- Quest Items

Additional categories may be introduced through configuration.

---

4. Item Data

Each inventory item should support:

- "ItemId"
- "UniqueId"
- "Name"
- "Category"
- "Quantity"
- "StackLimit"
- "Weight"
- "Icon"
- "Description"
- "Metadata"

Requirements:

- Item definitions are server-controlled.
- Unique item IDs must be validated.
- Quantities must be positive integers.
- Stack limits must be respected.
- Item metadata must be validated.
- Clients must not define arbitrary item properties.

---

5. Inventory Structure

Each player inventory should contain:

- "UserId"
- "Items"
- "CurrentWeight"
- "MaxWeight"
- "Revision"

Requirements:

- One authoritative inventory per player per match.
- Inventory state must be isolated between players.
- Inventory mutations must increment the revision.
- External systems receive safe snapshots.
- Internal inventory tables must never be exposed for direct mutation.

---

6. Constructor

"InventoryService.new(dependencies)"

Required dependencies:

- "Players"
- "Config"

Optional dependencies:

- Item definitions.
- Logging service.
- Clock.

Requirements:

- Validate dependencies.
- Validate inventory configuration.
- Validate item definitions.
- Prevent duplicate initialization.
- Avoid global state through "_G".

---

7. Inventory Initialization

"CreateInventory(player)"

Creates an inventory for an eligible player.

Requirements:

- Validate connected player.
- Reject duplicate active inventories.
- Load configured weight capacity.
- Initialize an empty item collection.
- Initialize revision.
- Return a safe snapshot.

"RemoveInventory(player)"

Removes a player's match inventory during cleanup.

Requirements:

- Validate player reference.
- Handle missing inventory safely.
- Prevent accidental removal of another player's inventory.
- Coordinate any required item cleanup.

Persistent personal storage is outside this service's initial match-inventory responsibility.

---

8. Item Pickup

"AddItem(player, itemId, quantity, metadata)"

Adds items to a player's inventory.

Requirements:

- Validate player.
- Validate item definition.
- Validate quantity.
- Enforce stack limits.
- Enforce weight capacity.
- Merge compatible stacks.
- Create additional stacks when necessary.
- Reject invalid metadata.
- Update inventory revision.
- Return a safe snapshot.

If the inventory cannot accept the complete requested quantity, the service must follow a clearly defined partial-addition or rejection policy.

The initial implementation should default to rejecting the operation without changing inventory state when the complete quantity cannot fit.

---

9. Item Removal

"RemoveItem(player, itemId, quantity)"

Removes a requested quantity from inventory.

Requirements:

- Validate player.
- Validate item ID.
- Validate quantity.
- Confirm sufficient quantity exists.
- Remove from valid stacks.
- Prevent negative quantities.
- Update weight.
- Update inventory revision.
- Return a safe snapshot.

Failed removal must not partially mutate inventory.

---

10. Item Transfers

"TransferItem(fromPlayer, toPlayer, itemId, quantity)"

Transfers items between eligible players.

Requirements:

- Validate both players.
- Validate both inventories.
- Validate item ownership.
- Validate quantity.
- Check destination capacity.
- Check destination stack limits.
- Apply the transfer atomically.
- Prevent item duplication.
- Prevent item loss.
- Update both inventory revisions.

Transfers must be rejected if either inventory cannot complete the operation.

---

11. Item Usage

"UseItem(player, uniqueId)"

Processes a request to use an inventory item.

Requirements:

- Validate player.
- Validate item ownership.
- Validate item existence.
- Validate item usability.
- Validate match phase.
- Validate cooldowns when applicable.
- Delegate the actual effect to the appropriate gameplay service.
- Remove or consume the item only after successful validation.

InventoryService manages ownership and consumption. It does not independently implement healing, combat, crafting, or equipment effects.

---

12. Inventory Capacity

Capacity must support:

- Maximum weight.
- Current weight.
- Item stack limits.
- Configurable item weights.

Requirements:

- Current weight must never exceed maximum weight.
- Weight must be recalculated or safely maintained after every mutation.
- Invalid weights must be rejected.
- Floating-point precision must not permit capacity bypasses.

Exact starting capacity remains configurable and subject to balancing.

---

13. Public API

Required functions:

- "CreateInventory(player)"
- "RemoveInventory(player)"
- "GetInventory(player)"
- "GetInventorySnapshot(player)"
- "AddItem(player, itemId, quantity, metadata)"
- "RemoveItem(player, itemId, quantity)"
- "TransferItem(fromPlayer, toPlayer, itemId, quantity)"
- "UseItem(player, uniqueId)"
- "HasItem(player, itemId, quantity)"
- "GetCurrentWeight(player)"
- "Destroy()"

Returned inventory data must be safe copies.

---

14. Security Requirements

- Server owns inventory contents.
- Server validates all inventory requests.
- Clients cannot create items.
- Clients cannot change quantities.
- Clients cannot change item weights.
- Clients cannot bypass stack limits.
- Clients cannot exceed capacity.
- Clients cannot transfer items they do not own.
- Clients cannot duplicate items through repeated requests.
- All mutations must be validated and atomic.

---

15. Integration Requirements

InventoryService will integrate with:

ResourceService

- Adds collected resources to inventories.

CraftingService

- Removes required ingredients.
- Adds crafted items after successful crafting.

ShelterService

- Supplies construction materials.

ObjectiveService

- Checks required items and quest materials.

RewardService

- Adds eligible match rewards when appropriate.

These systems must use InventoryService's public API rather than modifying internal inventory tables.

---

16. Testing Requirements

Test at minimum:

- Inventory creation.
- Duplicate inventory rejection.
- Inventory cleanup.
- Valid item addition.
- Invalid item rejection.
- Invalid quantity rejection.
- Stack merging.
- Stack limit enforcement.
- Weight capacity enforcement.
- Full inventory rejection.
- Item removal.
- Insufficient quantity rejection.
- Item transfer.
- Destination capacity rejection.
- Duplicate transfer prevention.
- Item usage.
- Invalid ownership rejection.
- Revision updates.
- Safe snapshots.
- Concurrent mutation protection.
- Cleanup.

---

17. Implementation Status

- [x] API contract documented.
- [ ] InventoryService module authored.
- [ ] Item definitions created.
- [ ] Inventory configuration created.
- [ ] Stack management implemented.
- [ ] Weight limits implemented.
- [ ] Transfer validation implemented.
- [ ] Item usage integration completed.
- [ ] ResourceService integration completed.
- [ ] CraftingService integration completed.
- [ ] Multiplayer tests completed.
- [ ] Approved for production.

Important: This is a proposed API contract. It does not claim that InventoryService.lua exists or has been implemented or tested.

---

AFTERLIFE — Survivor Gameplay

---

## Atomic transaction contract reconciliation — proposed revision 1.1

This section is normative for all new service integrations and supersedes any interpretation of separate AddItem/RemoveItem calls as a multi-step transaction.

### Required transaction API

`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`

Returns:
- `Succeeded, safeSnapshot, operationResult`
- `AlreadyApplied, originalSafeSnapshot, originalOperationResult`
- `Rejected, currentSafeSnapshot, reason`
- `Conflict, currentSafeSnapshot, reason`
- `Pending, safeSnapshotOrNil, reason`
- `Unavailable, safeSnapshotOrNil, reason`

`GetTransactionStatus(player, operationId)` returns the original stored status/result without executing another mutation.

The operation key is scoped to MatchId + UserId + OperationId. `sourceService` is a server-owned enum, never client-supplied. `relatedContext` contains only bounded identifiers such as ResourceNodeId, RecipeId, StructureId or ObjectiveId; it never contains arbitrary client metadata.

### Canonical validation and commit

- Normalize inputs and outputs into a deterministic canonical representation before comparison.
- Aggregate identical ItemIds deterministically; reject conflicting metadata for the same ItemId.
- Require finite positive integer quantities; enforce per-item stack and inventory limits on the final candidate, not on intermediate steps.
- Validate all input ownership, output definitions and metadata before mutating any live table.
- Build a complete candidate inventory and recompute weight from authoritative item definitions.
- Commit candidate state, increment Revision exactly once, and record the operation fingerprint/result as one non-yielding service-owned critical section.
- Emit notifications only after commit. No callbacks, remotes, yielding logging, or other service mutation occurs while internal inventory state is being committed.
- Same OperationId + same canonical payload returns the original result. Same OperationId + different payload returns Conflict.
- A stale expected revision returns Conflict without mutation. A retry after a committed operation returns AlreadyApplied even if the caller's expected revision is now stale.

### Operation ledger lifetime

The ledger is match-local, not persistent player progression. Pending entries cannot be evicted. A terminal entry can be compacted only after every dependent service has closed the operation and no legitimate retry/reconciliation path remains. The match result/cleanup boundary must preserve unresolved operation references; a fixed arbitrary entry count is not sufficient as the sole safety rule.

### Transfers

Two-player transfers require one InventoryService-owned critical section: validate both player identities, both revisions and both final candidates before changing either inventory; acquire internal mutation ownership in deterministic UserId order; commit both snapshots and both revisions together; record one shared transfer operation result. If the service cannot provide this in-process atomic boundary, transfers are disabled. Separate RemoveItem then AddItem calls are prohibited.

### Single-item methods

AddItem and RemoveItem may remain for explicitly authorized one-sided administrative or simple single-domain actions. They are not valid building blocks for crafting, collection, shelter repair, transfers or any flow that must consume and produce multiple item changes atomically. New domain integrations must use ApplyInventoryTransaction.

### Item use

UseItem is an orchestration boundary, not permission to mutate another service. The effect owner validates and commits its effect using the same stable use-operation identity; inventory consumption then commits once or enters a recoverable Pending/CompensationRequired handoff. A timeout cannot cause a second effect or a second consumption.

### Consumer obligations

- ResourceService uses a stable node-generation operation ID and reconciles node claim against the original inventory transaction.
- CraftingService submits all ingredients and outputs in one transaction.
- ShelterService reserves world placement, uses a stable cost operation, and preserves a compensation obligation if inventory cost commits but world placement cannot finalize.
- ObjectiveService reads inventory through safe snapshots/HasItem and never mutates it.
- RewardService never places persistent currency/cosmetics into match inventory; it uses the persistent reward/economy boundary.

**Status:** Proposed contract refinement only. This does not authorize source implementation or tests.
 
---
## Idempotency fingerprint clarification — proposed revision 1.2

ExpectedRevision is a concurrency precondition, not part of the semantic mutation payload fingerprint. The fingerprint includes MatchId, UserId, OperationId namespace/source, transaction schema version, canonical inputs, canonical outputs and bounded relatedContext. This permits the same logical operation to be retried with a refreshed expectedRevision after a definitive revision Conflict, without changing the operation identity or semantic payload.

If the semantic inputs, outputs, source domain or related entity identity changes, the same OperationId must return Conflict. A previously committed operation is looked up before revision comparison and returns AlreadyApplied with its original result.


---

## Exact transaction tuple reconciliation — proposed revision 1.3

The shared mutation tuple is now explicit:

ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext) returns status, safeInventorySnapshotOrNil, operationResultOrReason.

GetTransactionStatus(player, operationId) returns status, safeInventorySnapshotOrNil, originalOperationResultOrReason and is read-only.

Status values: Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. Pending/Unavailable are not definitive failure. The semantic payload fingerprint includes source service, transaction schema, canonical inputs/outputs and related entity identity; ExpectedRevision is only a concurrency precondition. A committed operation is looked up before stale revision rejection.

Two-player transfers remain disabled unless InventoryService can atomically validate and commit both inventories in one service-owned critical section. No sequence of independent removals/additions is permitted.


---

## Consolidated exact transaction and cross-domain operation envelope — proposed revision 1.4 — 2026-12-26

Source Research/89 consolidates all gameplay mutation tuples and the trusted interaction boundary. Shared statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable. Operation fingerprint includes MatchId, UserId, OperationType/SourceService, schema version, canonical inputs/outputs and bounded related entity IDs; ExpectedRevision is only a concurrency precondition.

No multi-item flow may be assembled from separate AddItem/RemoveItem calls. Resource collection, craft commit, BuildableKit placement and repair must use the shared transaction API and stable operation IDs. Pending/Unavailable retains claim/reservation and reconciles the same ID; no duplicate grant/charge/compensation.
