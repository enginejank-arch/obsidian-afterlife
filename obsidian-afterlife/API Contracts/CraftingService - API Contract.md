# AFTERLIFE — CraftingService API Contract

**Module:** CraftingService.lua  
**System:** Survivor Gameplay  
**Version:** 1.0  
**Status:** Proposed design contract — implementation pending  
**Owner:** CraftingService owns recipe governance and match-local crafting transactions.  
**Dependencies:** Immutable MatchContext, InventoryService, server-owned recipe catalog, server clock.

---

## 1. Purpose

CraftingService turns server-authored recipes into validated, repeatable crafting transactions. It provides a shared crafting boundary for survivor tools, consumables, objective equipment and shelter components across both maps.

CraftingService owns recipe eligibility and transaction orchestration. InventoryService owns item quantities and atomic inventory mutations. ShelterService owns structure placement and repair state. ObjectiveService owns objective requirements and completion. MatchService owns match phase.

## 2. Non-responsibilities

CraftingService does not:
- Trust client-submitted recipes, item definitions, prices, quantities or outputs.
- Mutate InventoryService's private tables.
- Spawn or place a world structure.
- Apply tool effects, healing, damage or objective completion.
- Persist match inventory or recipes into permanent player profiles.
- Grant Robux products, permanent cosmetics or match rewards.
- Change match phase.

## 3. Recipe definition schema

Every recipe is server-authored and versioned:
- RecipeId, RecipeVersion and CatalogVersion.
- DisplayName, description and category.
- Input requirements: ItemId, quantity, metadata constraints and optional alternative groups.
- Output definitions: ItemId, quantity and server-owned metadata.
- Required station/tag, region and interaction range.
- Allowed match phases and eligible roles.
- Craft duration and cancellation policy, if applicable.
- Per-player, team, match and time-window limits.
- Required objective flags or map-specific unlocks.
- Recipe visibility/discovery policy.
- Balance classification and source/reason codes.

Recipes must not contain executable code, arbitrary asset references, client-defined formulas or unbounded nested data. Catalog loading rejects duplicate IDs, invalid quantities, cycles in recipe references and unsupported schema versions.

## 4. Craft transaction model

Each craft request uses a server-generated or validated opaque OperationId, scoped to MatchId and UserId. Idempotency key: MatchId + UserId + OperationId. The operation record tracks recipe/version, inventory revision observed, status, input reservation/consumption, output grant and timestamps.

Proposed states:
- Requested
- Validating
- Reserved
- Crafting
- Committing
- Completed
- Cancelled
- Rejected
- PendingReconciliation

Terminal outcomes are immutable. A retry with the same key returns the existing result. A new key cannot be used to bypass a pending operation for the same underlying action where the server can establish equivalence.

## 5. Atomicity boundary

A recipe craft must never create output without consuming all required inputs, and must never permanently consume inputs without either granting output or recording a recoverable compensation obligation.

Preferred InventoryService integration is a single atomic inventory transaction:
- Validate the full input set against one inventory revision.
- Consume all inputs together.
- Grant all outputs together.
- Increment the inventory revision once.
- Return a durable-in-memory operation outcome and safe snapshot.

If the existing InventoryService contract cannot support this, its API must be amended to expose a transaction boundary such as ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs). CraftingService must not simulate atomicity by calling RemoveItem several times followed by AddItem and hoping every call succeeds.

If outputs include a world object or shelter placement, CraftingService returns a validated craft result/token; ShelterService owns placement. The two-service handoff must define reservation, commit and compensation semantics before implementation.

## 6. Public API proposal

- CraftingService.new(dependencies)
- Initialize(matchContext, recipeCatalog)
- GetRecipeSnapshot(recipeId, playerContext)
- GetAvailableRecipeSnapshots(player)
- CanCraft(player, recipeId, stationContext)
- BeginCraft(player, recipeId, stationContext, requestId)
- GetCraftStatus(matchId, userId, requestId)
- CancelCraft(player, requestId, reason)
- CommitCraft(player, requestId)
- ReconcilePendingOperations()
- GetReadiness(matchId)
- DestroyMatch(matchId, reason)
- Destroy()

Exact return tuples must use stable status and reason codes. Snapshots are copied, filtered and safe for client display.

## 7. Validation and fairness

The server validates:
- Admitted player, role, life/participation state and current phase.
- Recipe exists and is unlocked for this map/version.
- Station exists in the server-owned map context and is within server-measured range.
- Required ingredients and metadata exist in the player's authoritative inventory.
- Team and per-player caps, cooldowns and station capacity.
- Craft duration and cancellation policy.
- Request size, type, frequency and idempotency.

No paid entitlement may unlock faster craft speed, better shelter integrity, combat damage, objective advantage or exclusive access to required survival tools. If convenience products are ever considered, they must not bypass scarce match resources or competitive constraints.

## 8. Events and integration

Immutable events:
- CraftRequested, CraftStarted, CraftCompleted, CraftCancelled, CraftRejected, CraftPendingReconciliation.

Each includes MatchId, UserId, RecipeId, RecipeVersion, OperationId, input/output identifiers and quantities, inventory revision, stable reason code and timestamp. Do not publish full inventory snapshots or sensitive profile fields.

- ResourceService may unlock a recipe through ObjectiveService-approved state, but cannot edit recipe catalog.
- ShelterService consumes approved craft output through its public placement protocol.
- ObjectiveService may observe crafted-item events to update objective progress after its own validation.
- RewardService receives only finalized match summary data.
- MatchService gates craft availability by phase and consumes readiness/cleanup results.

## 9. Failure and recovery

- If input/output mutation returns Pending or Unavailable, preserve the same OperationId and reconcile.
- Never retry with a new key after an uncertain outcome.
- A player disconnect does not erase a committed craft operation.
- Match shutdown marks unresolved operations recoverable; it must not silently assume success or failure.
- Cancellation semantics must state whether inputs are unconsumed, refunded, or partially consumed. No partial-consumption rule is approved by default.
- Cleanup is idempotent and scoped to the current MatchId.

## 10. Performance and UX

- Send recipe catalog deltas by version, not full catalogs on every interaction.
- Cache read-only recipe definitions per match; never cache mutable inventory authority.
- Bound recipe count, alternatives, output size and craft concurrency.
- Mobile UX must clearly show ingredients, missing items, station requirement, time, cancellation and result.
- Use clear icon/text cues for ingredient scarcity; do not rely on color alone.
- Crafting must not trap players in long uninterruptible UI or animation states during threat escalation.

## 11. Future verification requirements — not authorized now

When separately authorized: duplicate requests, stale inventory revision, insufficient ingredients, alternative ingredient ambiguity, max stack overflow, disconnect mid-craft, output grant uncertainty, cancellation at each state, shelter handoff timeout, recipe migration, forged station references and concurrent team crafting.

No tests or Studio execution are authorized or performed.

## 12. Future ideas register

- Recipe discovery through environmental notes and survivor knowledge.
- Team recipes that require distinct player contributions without mandatory voice chat.
- Map-specific recipes and shared universal recipes with explicit catalog versioning.
- Cosmetic craft animations and bench themes without gameplay bonuses.
- Recipe provenance for post-match “what the team built” summaries.
- A crafting economy simulator for scarcity, recipe dependency depth and resource sink balance.
- A mobile-first radial recipe shortlist with full accessible list fallback.
- Optional accessibility assist for recipe filtering and ingredient highlighting.

## 13. Status

- [x] Ownership and dependency boundaries proposed.
- [x] Recipe schema and transaction states proposed.
- [x] Idempotency and atomic inventory requirements documented.
- [x] Shelter and objective integration boundaries documented.
- [ ] InventoryService atomic transaction API reconciled.
- [ ] Initial recipe catalog authored.
- [ ] Per-map recipe availability approved.
- [ ] Numeric craft timings and balance approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — Crafting is a committed transaction, not a sequence of hopeful item edits.

 
---

## InventoryService transaction integration — proposed revision 1.1

CraftingService owns recipe validation and craft orchestration. InventoryService owns the atomic item mutation.

### V1 transaction rule

For the initial V1 design, craft commit is one atomic inventory operation: all recipe inputs are removed and all outputs are added in the same `ApplyInventoryTransaction` call. No sequence of RemoveItem/AddItem calls is permitted.

`BeginCraft` validates recipe, station, phase, role, ingredients, limits and request identity and returns a preview/operation record; it does not consume ingredients. `CommitCraft` revalidates eligibility and submits the entire input/output set using one stable OperationId. Client animation may play after the server confirms the commit; animation is not a transaction lock.

If a later design requires timed crafting, it must introduce explicit InventoryService input reservation semantics, expiry, cancellation and crash recovery. Do not simulate reservations by subtracting ingredients early and assuming the later output will always commit.

### Exact InventoryService call

`ApplyInventoryTransaction(player, operationId, expectedRevision, recipeInputs, recipeOutputs, "CraftingService", {RecipeId, RecipeVersion, CatalogVersion})`

On revision Conflict, refresh the inventory revision and retry the same OperationId and semantic recipe payload. On Pending/Unavailable, query the same operation status. Same key/different recipe version or input/output payload is Conflict.

### Result and cancellation

- Succeeded/AlreadyApplied: return the original craft result and safe inventory snapshot.
- Rejected: no inventory change; the operation is terminal.
- Conflict: refresh state; do not create a new OperationId for the same user action.
- Pending/Unavailable: preserve the operation and reconcile.
- Cancel before commit: no ingredients were consumed.
- Cancel after commit: the craft remains committed; cancellation cannot retroactively revoke outputs.

### World outputs

A recipe that creates a shelter/buildable should create a server-defined BuildableKit item. ShelterService later consumes that kit during placement. Do not both consume raw recipe ingredients and separately charge the same kit cost during placement.


---

## Exact craft tuple reconciliation — proposed revision 1.2

- BeginCraft(player, recipeId, stationRef, clientRequestId) -> status, craftOperationSnapshotOrNil, reason. Status: Ready, AlreadyReady, Rejected, Conflict, Pending or Unavailable. It creates a server-owned CraftOperationId and preview but consumes no ingredients.
- CommitCraft(player, craftOperationId) -> status, craftResultOrNil, reason. Status: Succeeded, AlreadyApplied, Rejected, Conflict, Pending or Unavailable.
- GetCraftStatus(matchId, userId, craftOperationId) -> status, originalCraftResultOrNil, reason.
- CancelCraft(player, craftOperationId, reason) -> status, craftOperationSnapshotOrNil, reason. Cancelled/AlreadyCancelled are terminal only before commit; a committed craft cannot be retroactively cancelled.

CommitCraft submits every recipe input and output in one InventoryService ApplyInventoryTransaction. ExpectedRevision is refreshed on a definitive revision conflict without changing the stable CraftOperationId or semantic recipe payload. Pending/Unavailable is reconciled with the same ID.


---

## Crafting transaction and objective event boundary — proposed revision 1.3 — 2026-12-26

Research/89 consolidates BeginCraft as a non-consuming preview and CommitCraft as one atomic InventoryService transaction for every input/output. Buildable recipes output a BuildableKit; ShelterService consumes one kit and never charges raw recipe ingredients again. Timed craft reservations require a separately approved reservation/expiry/cancellation/recovery protocol. ObjectiveService consumes only committed CraftCommitted events with stable fingerprints.


---

## Canonical craft tuple and shared status reconciliation — proposed revision 1.4

**Status:** Proposed; owner approval pending.

- BeginCraft(player, recipeId, stationContext, clientRequestId) -> status, craftOperationSnapshotOrNil, reason.
- BeginCraft is a non-consuming preview/operation creation. Top-level success is Succeeded/AlreadyApplied; the snapshot carries CraftState=Ready and server-generated CraftOperationId. Rejected/Conflict/Pending/Unavailable use the shared status vocabulary.
- CommitCraft(player, craftOperationId) -> status, craftResultOrNil, reason. Mutation statuses are Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable.
- GetCraftStatus(matchId, userId, craftOperationId) -> status, originalCraftResultOrNil, reason.
- CancelCraft is terminal only before commit; a committed craft cannot be retroactively cancelled.
- Buildable recipes output a BuildableKit ItemId. ShelterService later consumes one kit in a separate placement transaction; it never charges raw recipe inputs again.

See [[../Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]].
