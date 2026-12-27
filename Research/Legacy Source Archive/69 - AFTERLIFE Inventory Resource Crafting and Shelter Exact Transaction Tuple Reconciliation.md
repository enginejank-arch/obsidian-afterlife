# 69 - AFTERLIFE Inventory Resource Crafting and Shelter Exact Transaction Tuple Reconciliation

**Date:** 2026-12-26  
**Mode:** Contract review and cross-service API design.  
**Execution boundary:** No Lua implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Scope

Advance P0 task 5 by reconciling exact public return tuples and idempotency semantics across:
- InventoryService;
- ResourceService;
- CraftingService;
- ShelterService.

Current source inventory confirms none of these four gameplay service modules is tracked in the game repository. Their contracts are proposals. This note aligns those proposals before any future source authoring.

## 2. Shared status vocabulary

All cross-service mutation methods use:
- Succeeded: authoritative mutation and outcome record committed.
- AlreadyApplied: same OperationId and same semantic payload previously committed; return original result.
- Rejected: definitive validation/business-rule rejection with no mutation.
- Conflict: stale revision, incompatible operation identity/payload or terminal-state mismatch.
- Pending: operation outcome uncertain; query status with the same ID.
- Unavailable: dependency/service unavailable; preserve operation identity and reconcile.

Domain-specific non-terminal states such as Ready, Reserved, Committing and CompensationRequired are permitted where needed, but they must map to one of the shared mutation outcomes at the public transaction boundary.

Pending and Unavailable are never proof of failure. Never issue a new OperationId for the same logical action because a request timed out.

Every public method returns safe snapshots only. Internal tables, authoritative costs, hidden capacity rules and raw profile data are never returned to clients.

## 3. InventoryService canonical API

### ApplyInventoryTransaction

ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)

Returns:
- status;
- safeInventorySnapshotOrNil;
- operationResultOrReason.

Status: Succeeded | AlreadyApplied | Rejected | Conflict | Pending | Unavailable.

The operation result contains the stable OperationId, committed inventory revision, canonical input/output summary and a safe reason/result code. It does not expose internal ledgers.

### GetTransactionStatus

GetTransactionStatus(player, operationId)

Returns:
- status;
- safeInventorySnapshotOrNil;
- originalOperationResultOrReason.

This method is read-only and never replays a mutation. If the operation is unknown, return NotFound as a reason within the stable tuple; do not synthesize success.

### Required semantics

- Same OperationId + same canonical payload returns the original outcome.
- Same OperationId + changed payload/source/related entity returns Conflict.
- ExpectedRevision is a concurrency precondition, not part of the semantic payload fingerprint.
- Look up a committed OperationId before rejecting a stale expected revision; a retry of a committed operation returns AlreadyApplied.
- Validate all inputs and outputs and build the complete candidate inventory before mutating.
- Commit all input removals, output grants, revision increment and operation ledger result in one non-yielding service-owned critical section.
- No yielding callbacks or external service calls occur inside that commit.
- A two-player transfer is one atomic two-inventory commit or is disabled. Independent RemoveItem/AddItem calls are not a valid substitute.
- Pending operation ledger entries cannot be evicted. Terminal compaction requires proof that no consumer can retry or reconcile the operation.

## 4. ResourceService exact API

### CollectResource

CollectResource(player, nodeInstanceId, clientRequestId)

Returns:
- status;
- collectionSnapshotOrNil;
- serverOperationIdOrReason.

The clientRequestId is a bounded correlation/deduplication key scoped to UserId and MatchId. It is not the authoritative collection operation ID. The server creates CollectionOperationId after validating the current match, map version, roster/role, phase, node generation, tool, distance, line-of-sight and rate limit.

A repeated clientRequestId with the same node and semantic request returns the original server operation. Reusing it with a different node or payload returns Conflict.

### GetCollectionStatus

GetCollectionStatus(matchId, userId, collectionOperationId)

Returns:
- status;
- collectionSnapshotOrNil;
- reason.

### Canonical collection transaction

1. Validate server-derived context and current node revision.
2. Claim the node using CollectionGeneration and CollectionOperationId.
3. Read the current safe inventory revision.
4. Apply one InventoryService transaction with no inputs and the complete output item list.
5. On Succeeded/AlreadyApplied, mark that node generation Depleted and emit ResourceCollected once.
6. On a definitive Rejected result with no inventory mutation, release only the matching generation's claim.
7. On Conflict, refresh inventory revision and retry the same OperationId and semantic payload where the operation remains valid.
8. On Pending/Unavailable, keep the node claimed and reconcile GetTransactionStatus using the same OperationId.
9. Never respawn, release the claim or create a second grant while the inventory outcome is uncertain.

Stable node identity is MatchId + MapVersion + NodeInstanceId + CollectionGeneration. Respawn creates a new generation. A previous generation's request can never collect the new instance.

## 5. CraftingService exact API

### BeginCraft

BeginCraft(player, recipeId, stationRef, clientRequestId)

Returns:
- Ready | AlreadyReady | Rejected | Conflict | Pending | Unavailable;
- craftOperationSnapshotOrNil;
- reason.

BeginCraft validates recipe/catalog version, station, phase, role, ingredients, inventory revision, limits and request identity. It creates a server-owned CraftOperationId and preview. It does not consume ingredients.

### CommitCraft

CommitCraft(player, craftOperationId)

Returns:
- Succeeded | AlreadyApplied | Rejected | Conflict | Pending | Unavailable;
- craftResultOrNil;
- reason.

CommitCraft revalidates eligibility and submits all recipe inputs and outputs in one ApplyInventoryTransaction call using the stable CraftOperationId and semantic payload.

### GetCraftStatus

GetCraftStatus(matchId, userId, craftOperationId)

Returns:
- status;
- originalCraftResultOrNil;
- reason.

### CancelCraft

CancelCraft(player, craftOperationId, reason)

Returns:
- Cancelled | AlreadyCancelled | Rejected | Conflict | Pending | Unavailable;
- craftOperationSnapshotOrNil;
- reason.

Cancel before commit consumes nothing. Cancel after a committed inventory transaction cannot revoke the craft. Timed crafting and input reservations are not V1 defaults; they require a separate explicit reservation/expiry/recovery contract.

A recipe producing a structure creates a server-authored BuildableKit item. ShelterService later consumes the kit; it must not charge the original recipe ingredients again.

## 6. ShelterService exact API

### CanPlace

CanPlace(player, buildableId, placementIntent)

Returns:
- Allowed | Rejected;
- normalizedPlacementPreviewOrNil;
- reason.

This is a read-only preview. The server derives the final transform and validates region, footprint, collisions, objective/spawn/escape corridors, structure limits and current map/config versions.

### ReservePlacement

ReservePlacement(player, buildableId, placementIntent, clientRequestId)

Returns:
- Reserved | AlreadyReserved | Rejected | Conflict | Pending | Unavailable;
- placementReservationSnapshotOrNil;
- reason.

The server creates PlacementRequestId and reserves the validated location. Reservation expiry is configuration, not an invented hard-coded constant.

### CommitPlacement

CommitPlacement(player, reservationId, buildableKitOperationId)

Returns:
- Committed | AlreadyApplied | Rejected | Conflict | Pending | Unavailable;
- structureSnapshotOrNil;
- reason.

The commit consumes exactly one matching BuildableKit through InventoryService, creates one server-owned structure and records PlacementRequestId -> StructureId. Duplicate calls return the same StructureId.

### CancelPlacement

CancelPlacement(player, reservationId, reason)

Returns:
- Cancelled | AlreadyCancelled | Rejected | Conflict | Pending | Unavailable;
- placementReservationSnapshotOrNil;
- reason.

### GetPlacementStatus

GetPlacementStatus(matchId, userId, placementRequestId)

Returns:
- status;
- reservationOrStructureSnapshotOrNil;
- reason.

### RepairStructure

RepairStructure(player, structureId, requestId)

Returns:
- Succeeded | AlreadyApplied | Rejected | Conflict | Pending | Unavailable;
- structureSnapshotOrNil;
- reason.

Repair uses one stable RepairOperationId and one atomic inventory cost transaction. ShelterService owns structure health/revision. If item consumption is definitely committed but the structure update definitely fails, create a linked compensation obligation. If either outcome is uncertain, reconcile the same operation before refunding or retrying.

### ApplyDamage

ApplyDamage(structureId, effectId, amount, damageType, context)

Returns:
- Succeeded | AlreadyApplied | Rejected | Conflict | Pending | Unavailable;
- structureSnapshotOrNil;
- reason.

Only registered server-owned threat/hazard effect services may call it. The effect ID is idempotent and payload-fingerprinted.

## 7. Cross-service ownership rules

- InventoryService owns item quantities and atomic item mutation.
- ResourceService owns node state, claim generation and respawn.
- CraftingService owns recipe definitions, eligibility and craft orchestration.
- ShelterService owns placement reservations, structure state, damage, repair and protection queries.
- MatchService owns match phase and terminal lifecycle.
- ObjectiveService owns objective graph state and accepts only documented, validated domain events.
- RewardService and PlayerDataService own permanent match rewards/profile mutation, not match inventory.

No service directly mutates another service's private tables. Domain events are emitted only after the owning service commits its state.

## 8. Compensation and shutdown

A compensation is a new linked operation, not a rollback of history. It is permitted only after the original operation is definitively committed and the dependent operation definitively failed. Never compensate while either side is Pending/Unavailable.

Before match cleanup:
- stop new collection/craft/placement/repair requests;
- preserve Pending and CompensationRequired operations;
- reconcile all inventory transaction statuses;
- resolve or durably hand off placement and repair compensation obligations;
- only then destroy match-local ledgers and node/structure state.

Ordinary match-local resource and shelter state need not become permanent player data. The operation identity and recovery obligation must remain alive long enough to prevent duplicate grants or charges during the active server lifecycle.

## 9. Future ideas

- One cross-service operation timeline from node collection through crafting, shelter placement/repair, objective progress and final result.
- Content linter: every recipe output has an approved consumer and every objective event has an authorized producer.
- Player-facing transaction state with explicit Pending and Saved language.
- Match-local transaction journal with safe correlation IDs.
- Inventory capacity/scarcity simulator before numeric item balance.
- Map-authoring preview that validates resource nodes, station positions and shelter corridors.
- Two-player transfer disabled by default until the atomic two-inventory commit is explicitly supported.

## 10. Owner decisions still open

- Inventory slot/weight/stack limits and overflow policy.
- Resource quantity, node count, respawn and concurrent-claim values.
- Recipe quantities, timings, station limits and cancellation UX.
- Shelter placement reservation TTL, structure limits, durability and protection coefficients.
- Whether player-to-player item transfers are in V1.
- Whether timed crafting or timed repairs are in V1.
- Compensation escalation and match cleanup deadline.

## 11. Status truth

- [x] Existing Inventory/Resource/Crafting/Shelter contract versions inspected.
- [x] Shared status vocabulary and exact mutation tuples proposed.
- [x] Resource client correlation ID separated from server-owned operation ID.
- [x] Craft begin/commit and BuildableKit handoff aligned.
- [x] Shelter placement/repair compensation boundaries aligned.
- [x] Future ideas and numeric owner decisions recorded.
- [ ] Vault contract approval.
- [ ] Source modules authored (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited).
- [ ] Production approval.

No Lua implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
