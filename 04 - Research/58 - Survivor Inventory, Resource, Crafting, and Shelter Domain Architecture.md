# Survivor Inventory, Resource, Crafting, and Shelter Domain Architecture

Date: 2026-12-26
Wave: 41
Status: Design-only architecture expansion
Project: AFTERLIFE — 8–12 player asymmetric survival horror
Related: [[Shared Survivor and map-specific Threat architecture]], [[Map Content and Trusted Interaction Design]], [[Objective Graph Runtime Authority and Map Content Manifest Review]], [[ParticipantStateService and DisconnectPolicy Contract]], [[Map-Specific ThreatController Contract]]

## Executive summary

The Survivor loop needs a coherent resource economy that connects exploration, objective progress, crafting, shelter construction, rescue, and escape. Inventory, resources, crafting, and shelter cannot be independent scripts that each mutate item counts. They require one server-authoritative transaction boundary, versioned item/recipe/map content, and clear match-scoped ownership.

This design defines the domain boundaries and invariants without selecting balance values, implementing modules, or deciding unresolved death/drop/retention rules.

## 1. Core architecture

Proposed match-scoped services:
- InventoryService — player-owned match inventory, slots/stacks/equipment, transfers, drop/pickup.
- ResourceNodeService — world node identity, available quantity, depletion, regeneration policy, and interaction ownership.
- CraftingService — recipe validation and ingredient/output transactions.
- ShelterService — placement, construction, durability, repair, upgrades, occupancy, and hazard mitigation.
- ItemCatalog — immutable versioned item definitions.
- RecipeCatalog — immutable versioned recipes and crafting requirements.
- SurvivorConditionService — downed/health/exposure state and eligibility.
- MatchTransactionCoordinator — atomic domain command boundary across inventory, resources, crafting, and shelter.
- ObjectiveService — objective requirements and completion projection.
- MatchService — phase and outcome authority.

These are proposed modules, not existing source files.

## 2. Match-scoped versus persistent data

### Match-scoped ephemeral state
- Carried resources and consumables.
- Temporary equipment and tools.
- Crafting station access and in-progress jobs.
- Resource node depletion.
- Shelter structures, durability, upgrades, and occupancy.
- Temporary buffs, exposure, and condition effects.
- Match objective contribution and rescue state.

### Persistent profile state
- Currency, experience, approved progression stats.
- Owned cosmetics and permanent entitlements.
- Durable reward/purchase ledger evidence.
- Approved unlocks.

Do not persist live match inventory, temporary shelter ownership, map node depletion, or temporary effects into the player profile unless an explicit post-match reward policy transforms them into a durable entitlement. Match inventory is destroyed or resolved by the terminal match policy.

## 3. Item identity and inventory model

Every item definition includes:
- ItemId
- DefinitionVersion
- Category
- StackLimit
- Weight/slot cost policy (owner decision)
- AllowedActions
- CraftingTags
- Durability policy (if applicable)
- Drop/transfer policy
- Map compatibility
- Presentation metadata

Inventory snapshot:
- MatchId
- UserId
- InventoryRevision
- CapacityUsage
- Slots
- EquippedSlots
- ItemInstanceIds
- ItemDefinitionVersion

Invariants:
1. The server owns item counts and instance identity.
2. Clients submit item action intent only.
3. ItemInstanceId cannot be duplicated across inventories or world drops.
4. Stack count never exceeds the catalog limit.
5. Unknown item IDs/versions fail closed.
6. InventoryRevision increments on every committed mutation.
7. A stale revision cannot overwrite newer inventory.
8. MatchId fences all inventory commands.
9. Player condition/role/phase restrictions are checked before mutation.
10. Item transfers are one transaction, not separate remove/add calls.

## 4. ResourceNodeService

Each resource node is declared in the immutable map manifest:
- NodeId
- ResourceItemId
- MaxQuantity
- InitialQuantity
- RespawnPolicy
- InteractionType
- RequiredTool/Role/Phase
- InteractionRadius
- ExtractionDuration
- Contest/interrupt policy

Node state:
- MatchId
- NodeId
- NodeRevision
- RemainingQuantity
- State (Available, Reserved, Depleted, Regenerating, Disabled)
- CurrentClaimId
- LastTransitionAt

Gathering command:
- CommandId
- ExpectedNodeRevision
- ExpectedInventoryRevision
- Player/UserId derived by server
- RequestedQuantity
- Tool/interaction context resolved by server

The coordinator atomically reserves quantity and commits the inventory grant. If the grant cannot be committed, the node reservation is rolled back or left in a recoverable pending state. Two players cannot extract the same remaining quantity twice.

## 5. CraftingService

Recipe definition:
- RecipeId
- RecipeVersion
- RequiredIngredients
- OutputItems
- CraftDuration
- StationTags
- AllowedRoles
- AllowedPhases
- RequiredObjectiveState
- CancellationPolicy
- Failure/interrupt policy

Craft command:
1. Validate exact player, role, participant state, phase, proximity, station, and recipe version.
2. Validate inventory revision and ingredient availability.
3. Reserve ingredients using a unique CraftJobId.
4. Record a server-owned job state: Queued, Crafting, Completed, Cancelled, Interrupted, RecoveryPending.
5. On completion, atomically consume reserved ingredients and grant outputs.
6. On cancellation/failure, apply the explicit refund/consumption policy exactly once.
7. Emit a revisioned snapshot.

No client can choose output amounts, bypass recipe requirements, or complete a timer by sending a success claim.

## 6. ShelterService

Shelter manifest:
- ShelterDefinitionId
- BuildableZoneId
- RequiredMaterials
- BuildDuration
- MaxDurability
- UpgradePath
- RepairPolicy
- OccupancyCapacity
- HazardMitigationProfile
- ThreatInteractionPolicy

Shelter state:
- MatchId
- ShelterInstanceId
- Owner/Contributor UserIds
- ShelterRevision
- BuildState
- Durability
- UpgradeLevel
- Occupants
- ActiveMitigation
- CleanupState

Placement and construction:
- Server validates approved build zone and placement bounds.
- Server validates terrain/collision/overlap policy.
- Materials are reserved before construction starts.
- Build completion is committed once.
- Damage/repair/upgrade operations are phase- and authority-gated.
- Shelter mitigation is resolved by server hazard/Threat systems.
- A shelter cannot grant invulnerability or bypass final outcome rules.

## 7. MatchTransactionCoordinator

All cross-domain commands use a common transaction envelope:
- MatchId
- CommandId
- CommandKind
- ActorUserId (derived from Player)
- ExpectedInventoryRevision
- ExpectedNode/Shelter/RecipeRevision
- CanonicalPayload
- PayloadFingerprint
- AuthorityId
- PhasePolicyRevision

Transaction states:
- Received
- Validating
- Reserved
- Committing
- Committed
- RolledBack
- RecoveryPending
- Rejected

Required invariants:
- Duplicate CommandId + identical fingerprint returns the original result.
- Same CommandId + different fingerprint conflicts.
- Resource extraction, ingredient reservation, output grant, and shelter construction cannot double-spend.
- A failed transaction has one explicit rollback/refund result.
- No cross-service operation is considered committed until every required domain mutation is confirmed.
- RecoveryPending is durable/discoverable if process restart can interrupt a multi-step operation.

## 8. Objective and Threat integration

ObjectiveService declares requirements and receives a completion projection from authorized domain commands. Inventory/resource/crafting services do not directly force match outcome.

DisasterController may affect ResourceNode/Shelter availability through bounded server commands. WardenController may disrupt, damage, trap, or contest resources/shelters only through explicit map-specific policy. No Threat action edits inventory tables directly.

ParticipantStateService determines whether Downed, DisconnectedGrace, Escaped, Eliminated, or Rejoining players may gather, craft, repair, or transfer items. The exact policy remains an owner decision.

## 9. Abuse prevention and security

- Validate server-side distance, line of sight, ownership, role, phase, and participant state.
- Rate-limit resource and crafting intents.
- Use server-generated instance and command IDs.
- Reject stale revisions and duplicate/replayed commands.
- Never trust client item counts, resource quantities, craft completion, shelter durability, or damage.
- Do not expose other players' private inventory.
- Keep all match-scoped instances tied to MatchId and controller generation.
- Clean all temporary items/world drops/jobs/shelters at match end.
- Audit economic and item duplication conflicts.

## 10. Deferred owner decisions

- Inventory capacity model: slots, weight, or hybrid.
- Item drop on downed/eliminated/disconnect.
- Resource node regeneration and scarcity.
- Crafting duration and interruption/refund rules.
- Shelter durability, occupancy, repair, and destruction.
- Shared versus personal shelter ownership.
- Item trading and transfer permissions.
- Whether resources persist into progression or are match-only.
- Threat interaction rules for resources and shelters.
- Exact survivor objective recipes and map-specific resource loops.

No numeric values, item IDs, recipes, or balance are approved by this document.

## 11. Explicit non-actions

No game source modules, item catalogs, recipes, resources, shelters, assets, or client UI were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. This is design-only architecture.
