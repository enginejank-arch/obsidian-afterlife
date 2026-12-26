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