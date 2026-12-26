# Survivor Inventory, Resource, Crafting, and Shelter API Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Related: [[Survivor Inventory, Resource, Crafting, and Shelter Domain Architecture]], [[ObjectiveService and Map Content - Runtime Authority Contract]], [[ParticipantStateService and DisconnectPolicy Contract]], [[Map-Specific ThreatController Contract]]

## 1. Services

InventoryService, ResourceNodeService, CraftingService, ShelterService, ItemCatalog, RecipeCatalog, SurvivorConditionService, MatchTransactionCoordinator.

## 2. Command envelope

MatchId, CommandId, CommandKind, ExpectedDomainRevision(s), AuthorityId, CanonicalPayload, PayloadFingerprint, PhasePolicyRevision. Actor identity is derived from the server Player instance.

## 3. Inventory API proposals

- GetInventorySnapshot(player)
- AddItem(matchId, player, itemId, quantity, command)
- RemoveItem(matchId, player, itemInstanceId, quantity, command)
- TransferItem(matchId, fromPlayer, toPlayer, itemInstanceId, command)
- EquipItem(matchId, player, itemInstanceId, slot, command)
- DropItem(matchId, player, itemInstanceId, command)

Every mutation is idempotent and revision-checked. Item IDs, counts, and ownership are server-authoritative.

## 4. Resource API proposals

- GetNodeSnapshot(matchId, nodeId)
- ReserveExtraction(player, nodeId, quantity, command)
- CommitExtraction(claimId)
- CancelExtraction(claimId, reason)

Node reservation and inventory grant are one coordinated transaction. Quantity cannot be extracted twice.

## 5. Crafting API proposals

- GetRecipeSnapshot(recipeId)
- StartCraft(player, stationId, recipeId, command)
- CancelCraft(player, craftJobId, command)
- GetCraftJob(craftJobId)

Ingredients are reserved before work. Output is granted exactly once. Refund/interrupt behavior is an approved recipe policy.

## 6. Shelter API proposals

- PreviewPlacement(player, shelterDefinitionId, placementIntent)
- BeginConstruction(player, shelterDefinitionId, placementIntent, command)
- RepairShelter(player, shelterInstanceId, command)
- UpgradeShelter(player, shelterInstanceId, upgradeId, command)
- GetShelterSnapshot(matchId, shelterInstanceId)

Server validates placement, materials, phase, role, condition, and map zone. Shelter mitigation is resolved by authoritative environment/Threat services.

## 7. Transaction semantics

States: Received, Validating, Reserved, Committing, Committed, RolledBack, RecoveryPending, Rejected.

Same CommandId + same fingerprint is idempotent. Same CommandId + different fingerprint conflicts. Partial operations must be rolled back or durably recoverable. No client-side state is authoritative.

## 8. Match lifecycle

All state is MatchId-scoped. Terminal match transitions invalidate pending jobs and resolve temporary items, nodes, drops, and shelters under the approved match cleanup policy. No temporary match inventory is persisted as permanent profile ownership.

## 9. Status

Design only. Inventory, resource, crafting, and shelter production modules/content are absent. Balance, item definitions, recipes, and drop policies require owner approval.
