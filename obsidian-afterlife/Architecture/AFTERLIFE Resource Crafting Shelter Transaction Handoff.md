# AFTERLIFE — Resource, Crafting and Shelter Transaction Handoff

**Date:** 2026-12-26  
**Mode:** Contract reconciliation only.

## Updated contracts

- `API Contracts/InventoryService - API Contract.md`
- `API Contracts/ResourceService - API Contract.md`
- `API Contracts/CraftingService - API Contract.md`
- `API Contracts/ShelterService - API Contract.md`

Companion: [Research/57 — Resource, Crafting, Shelter Atomic Transaction Integration Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/57%20-%20AFTERLIFE%20Resource%20Crafting%20Shelter%20Atomic%20Transaction%20Integration%20Design.md).

## Reconciled flow

- ResourceService claims a generation-scoped node, grants output through one InventoryService transaction, and only then depletes the node.
- CraftingService commits all recipe inputs and outputs in one atomic inventory transaction. BeginCraft is preview/validation only; V1 timed crafting is deferred without explicit inventory reservation semantics.
- CraftingService creates BuildableKit inventory items. ShelterService reserves placement, consumes one kit, creates a structure and records the original StructureId. It never charges recipe ingredients twice.
- Definitive cross-domain failure after item consumption creates a linked compensation obligation. Pending/Unavailable never triggers a second charge, free output or premature refund.
- ExpectedRevision is a concurrency precondition, not part of the semantic payload fingerprint. A retry after revision Conflict can retain the same OperationId and semantic payload.

## Remaining gates

Exact result tuples, ledger retention, event IDs, reservation TTL, item/resource/recipe/buildable catalogs, numeric balance and map-specific content remain open. These are design gates, not reasons to stop work; subsequent design can continue with explicitly marked proposals.

No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.
