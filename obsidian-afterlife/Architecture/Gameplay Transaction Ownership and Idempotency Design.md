# AFTERLIFE — Gameplay Transaction Ownership and Idempotency Design

**Date:** 2026-12-26  
**Version:** 1.0  
**Status:** Proposed cross-service transaction model — implementation pending  
**Related contracts:** InventoryService, ResourceService, CraftingService, ShelterService, ObjectiveService, RewardService, PlayerDataService  
**Execution boundary:** Design only. No source implementation, tests, playtests, Studio/runtime execution or deployment.

---

## 1. Purpose

The gameplay contracts describe resource collection, crafting, shelter placement/repair, objective progress and persistent rewards. Each service has a clear local owner, but the handoffs between them need one consistent transaction vocabulary.

The governing rule is:

**One state owner per domain; one stable operation identity per logical action; one explicit answer to uncertain outcomes.**

A service must never infer failure from a timeout, issue a new ID for the same retry, or compensate an operation that may already have committed.

## 2. Ownership map

| Domain | Sole owner | Does not own |
|---|---|---|
| Match-local item quantities and inventory revision | InventoryService | Resource nodes, recipes, structures |
| Resource node claim/depletion/respawn | ResourceService | Inventory contents, objective completion |
| Recipe eligibility and craft orchestration | CraftingService | Inventory internals, world placement |
| Structure reservation/placement/health/protection | ShelterService | Recipe rules, inventory tables |
| Objective graph/progress/outcome state | ObjectiveService | World interaction authorization, reward grants |
| Player intent → validated world action | Trusted Interaction Adapter (missing) | Domain state tables |
| Match phase and terminal winner | MatchService | Persistent reward storage |
| Immutable match result | MatchResultsService (proposed) | Winner selection |
| Match-earned reward calculation/grant orchestration | RewardService | Purchase receipts |
| Persistent profile mutation/session ownership | PlayerDataService | Match-local inventory |
| Paid purchase receipt | MonetizationService/ReceiptHandler (current primitive) | Match-earned reward identity |

No consumer may mutate another service's private state.

## 3. Operation identity and outcome vocabulary

### 3.1 Namespaced operation IDs

Use a stable server-generated identifier and include the domain in the canonical scope. Suggested logical scopes:

- Resource collection: MatchId + NodeInstanceId + CollectionGeneration.
- Craft: MatchId + UserId + CraftOperationId.
- Shelter placement: MatchId + UserId + PlacementRequestId.
- Shelter repair: MatchId + StructureId + RepairOperationId.
- Objective interaction: MatchId + UserId + InteractionId.
- Persistent reward: MatchId + UserId + RewardDefinitionVersion.
- Purchase: PurchaseId only within the platform receipt domain.

An InventoryService transaction receives the caller's stable OperationId plus an OperationType/SourceService field. Reusing the same key with a different canonical payload returns Conflict. Retries reuse the exact same key and payload.

### 3.2 Shared status semantics

- **Succeeded:** authoritative mutation and outcome record are committed.
- **AlreadyApplied:** same operation was previously committed; return the original result.
- **Rejected:** definitive validation failure; no mutation occurred.
- **Conflict:** stale revision or same key/different payload; caller must refresh/reconcile.
- **Pending:** outcome is uncertain; query status using the same key.
- **Unavailable:** service cannot currently establish the outcome; treat as uncertain unless it proves no mutation occurred.
- **CompensationRequired:** a prior domain commit succeeded but a dependent world action could not finalize; retain a recoverable obligation.

Pending and Unavailable are not proof of failure. Never generate a replacement operation ID merely because the caller timed out.

## 4. Resource collection transaction

### 4.1 Proposed sequence

1. Trusted Interaction Adapter validates player, role, phase, target identity, server-side range/line-of-sight rules, cooldown and rate limit.
2. ResourceService validates the node's MatchId, MapVersion, NodeInstanceId, node revision and Available state.
3. ResourceService claims the node with a stable collection operation ID and increments its node revision.
4. ResourceService asks InventoryService to apply the item output using the operation ID derived from the node and collection generation.
5. InventoryService validates item definition, stack limits, capacity and expected inventory revision; it commits the complete inventory mutation once.
6. On Succeeded/AlreadyApplied, ResourceService marks the node Depleted and emits one immutable ResourceCollected event.
7. ObjectiveService may consume the event through an explicit idempotent event API. It does not grant items or own the node.
8. On definitive Rejected with no inventory mutation, ResourceService releases the claim and restores Available.
9. On Pending/Unavailable, the node remains claimed and is reconciled using the same operation ID. It cannot respawn or be collected by another player while the outcome is uncertain.

### 4.2 Event contract

ResourceCollected carries MatchId, MapId, MapVersion, NodeInstanceId, PlayerUserId, ItemId, Quantity, node revision, inventory revision and OperationId. Consumers deduplicate by OperationId.

## 5. Craft transaction

1. Trusted interaction adapter validates the station/action context and player eligibility.
2. CraftingService resolves a server-owned RecipeId + RecipeVersion and checks phase, role, station, ingredients, output, cooldown and recipe availability.
3. CraftingService records the canonical craft operation before yielding.
4. InventoryService applies all inputs and outputs as one atomic transaction against one expected revision.
5. CraftingService stores the original terminal outcome and returns a safe craft result.
6. Duplicate BeginCraft/CommitCraft calls return the same operation status. Pending operations reconcile with the same operation ID.
7. Recipe definitions and grants are never supplied by the client.

A craft must not create outputs without consuming all inputs, and must not permanently consume inputs without output or a durable/match-local compensation obligation.

## 6. Shelter placement handoff

Shelter placement spans a world location and inventory/crafting state; it cannot be treated as one local service mutation.

### Proposed staged handoff

1. ShelterService validates placement geometry, map region, collision, objective/exit exclusion, structure cap, phase and player eligibility.
2. ShelterService reserves the placement location with PlacementRequestId and a revisioned reservation state.
3. CraftingService/InventoryService confirms the required buildable cost using a stable craft/placement operation identity.
4. ShelterService creates the structure under MatchId ownership and records PlacementCommitted against the same request.
5. Only after structure ownership and placement state are committed may the reservation be released and clients receive the final structure snapshot.

### Uncertain outcome handling

- If the inventory/craft result is Pending, keep the placement reservation in a reconcilable state. Do not charge again or create a second structure.
- If the structure was created but the acknowledgement was lost, GetPlacementStatus returns the original StructureId.
- If inventory consumption is definitively committed but world placement cannot finalize, create a CompensationRequired obligation. The inventory owner performs the approved compensation using a new, linked compensation operation ID; ShelterService never edits inventory directly.
- Compensation must reference the original operation and be idempotent. It must not be issued while the original placement outcome remains uncertain.
- Reservation expiry must not silently discard an uncertain transaction. Expiry policy and maximum hold time require owner approval.

## 7. Shelter repair

Repair is a distinct transaction scoped to MatchId + StructureId + RepairOperationId.

1. Validate structure revision, health/state, repair eligibility, phase and player.
2. Resolve repair recipe/cost through CraftingService.
3. Apply input consumption atomically through InventoryService.
4. Apply the structure health/revision change exactly once.
5. If the world-state update is uncertain after inventory commit, retain a linked compensation/reconciliation obligation.
6. Duplicate repair calls return the original outcome; stale structure revisions return Conflict.

ShelterService never removes items directly.

## 8. Objective progress integration

ObjectiveService remains the authoritative objective graph and progress owner. The trusted adapter validates the world action and derives a server-owned progress amount. ResourceService may emit a committed collection event; CraftingService may emit a committed craft event; ShelterService may emit a placement/repair event. ObjectiveService consumes only documented event types and stable event IDs.

No service may mark an objective complete by setting a flag from client input. ObjectiveService continues to enforce prerequisites, required contributors and final escape semantics.

## 9. Persistent reward and receipt separation

Match-local transactions and persistent profile transactions use different ledgers:

- InventoryService's match-local operation ledger is scoped to one MatchId and server-owned inventory.
- PlayerDataService's durable profile ledger stores persistent rewards and receipt grants.
- RewardService uses MatchId + UserId + RewardDefinitionVersion as the reward identity.
- MonetizationService uses PurchaseId as the receipt identity.

A match reward must never be recorded as a purchase receipt. A purchase must never be replayed as a match reward. The departed-player reward/session conflict is separately documented in [[MatchPlace Composition and Lifecycle Design]].

## 10. Shutdown and recovery

Before a match server releases profile ownership or destroys domain services:
- Stop admitting new interactions and transactions.
- Preserve stable operation IDs and unresolved operation states.
- Reconcile known terminal outcomes where possible.
- Do not evict Pending or CompensationRequired records.
- Do not convert uncertain operations to Rejected during cleanup.
- Keep durable profile rewards and purchase receipts under PlayerDataService/receipt ownership.
- Destroy only instances and subscriptions owned by the current MatchId.
- Report unresolved operations through sanitized reason codes and correlation IDs.

Exact timeouts, ledger capacity, retention and compensation limits remain owner decisions.

## 11. Required contract edits

1. InventoryService: include OperationType/SourceService in canonical payload and stable result tuple; define operation ledger retention.
2. ResourceService: formalize node claim state while inventory outcome is Pending; define event consumption API.
3. CraftingService: define reservation/commit/cancel state transitions and exact atomic InventoryService envelope.
4. ShelterService: define PlacementReserved → InventoryCommitted → PlacementCommitted and CompensationRequired semantics.
5. ObjectiveService: define idempotent domain-event ingestion without granting authority to arbitrary callers.
6. Trusted Interaction Adapter: define server validation and stable action ID contract.
7. MatchResults/RewardService: use finalized immutable result and persistent per-player grant reconciliation.
8. PlayerDataService: resolve departed participant grants and profile fencing.

## 12. Future ideas register

- One visual transaction sequence diagram spanning collect → craft → place/repair → objective → result → reward.
- A generic operation-status snapshot UI for player-facing pending actions.
- A server-only transaction journal with correlation links between domain operations.
- Content linter rules that ensure each recipe output has an allowed consumer and each objective event has a valid source.
- A compensation dashboard for stuck placement/repair handoffs.
- An economy simulator that evaluates item sources/sinks and recipe loops before values are approved.
- A map authoring tool that checks objective, resource, shelter and interaction marker references.

## 13. Status

- [x] Domain owners mapped.
- [x] Stable operation identity rules proposed.
- [x] Resource collection handoff defined.
- [x] Craft atomicity boundary defined.
- [x] Shelter placement and repair compensation path proposed.
- [x] Objective event trust boundary documented.
- [x] Persistent reward and receipt namespaces separated.
- [ ] Exact result tuples approved.
- [ ] Cross-contract revisions approved.
- [ ] Owner recovery/retention decisions resolved.
- [ ] Implementation separately authorized.
- [ ] Verification separately authorized.
- [ ] Production approval.

AFTERLIFE — Every gameplay mutation has one owner, one operation identity and one recoverable outcome.


---

## Exact API tuple handoff — proposed revision 1.2

Source Research/69 defines the shared mutation status vocabulary and exact return tuples for InventoryService, ResourceService, CraftingService and ShelterService. The contract updates separate client correlation IDs from server-owned operation IDs, define BeginCraft as non-consuming, require one atomic InventoryService call for all craft inputs/outputs, and align BuildableKit placement and linked compensation.

All cross-service retries preserve the same operation ID and semantic payload. Pending/Unavailable never authorize a second grant, charge, placement or speculative compensation. Numeric capacities, quantities, timings and reservation TTLs remain owner-approved configuration.
