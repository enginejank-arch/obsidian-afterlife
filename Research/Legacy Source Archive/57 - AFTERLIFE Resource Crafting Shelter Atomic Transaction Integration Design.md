# 57 - AFTERLIFE Resource Crafting Shelter Atomic Transaction Integration Design

**Date:** 2026-12-26  
**Repositories:** `enginejank-arch/Afterlife`, `enginejank-arch/obsidian-afterlife`  
**Mode:** Contract reconciliation and architecture design only.  
**Execution boundary:** No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Work completed

The following vault API contracts now share one InventoryService transaction boundary:
- InventoryService — proposed ApplyInventoryTransaction/GetTransactionStatus API and idempotency fingerprint semantics.
- ResourceService — node claim + one item grant.
- CraftingService — one atomic input/output commit.
- ShelterService — BuildableKit placement, consume-once and compensation.
- ObjectiveService — read-only inventory requirements and trusted interaction adapter boundary (see Research/56).

No corresponding ResourceService, CraftingService, ShelterService or InventoryService source modules are present in the reviewed source baseline. These are contract updates only.

## 2. Canonical transaction envelope

`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`

The semantic fingerprint contains MatchId, UserId, OperationId namespace/source, transaction schema version, canonical inputs/outputs and bounded related entity IDs. ExpectedRevision is a concurrency precondition and is excluded from the semantic fingerprint so a definitive revision conflict can be retried with a refreshed revision and the same logical operation ID.

Same operation + same semantic payload returns original outcome. Same operation + changed semantic payload returns Conflict. Pending/Unavailable remain uncertain.

## 3. Resource collection

ResourceService claims a node generation, requests exactly one inventory output transaction, then marks the node Depleted. A definitive rejection releases the same generation's claim; uncertain outcome keeps the node claimed and reconciles by the original operation ID. Respawn creates a new generation and therefore a new collection operation identity.

## 4. Crafting

V1 craft commit is one all-or-nothing inventory transaction containing every recipe input and output. BeginCraft is a preview/validation stage and does not consume ingredients. CommitCraft performs the atomic mutation. Cancellation before commit costs nothing; cancellation after commit does not revoke a committed result.

Timed crafting is deferred unless explicit input reservation/expiry/cancellation/crash recovery semantics are added to InventoryService.

## 5. Shelter placement and repair

CraftingService converts recipe ingredients into a server-defined BuildableKit. ShelterService reserves valid placement, consumes exactly one kit, creates the structure and stores PlacementRequestId → StructureId. Placement never charges raw recipe ingredients a second time.

If consumption is definitively committed but structure creation definitively fails, a linked compensation transaction returns the kit. No compensation occurs while either outcome is uncertain. Repair uses the same pattern: atomic cost, one structure revision update, linked compensation only after definitive failure.

## 6. Service ownership

- InventoryService: item quantities, revisions, transaction ledger.
- ResourceService: node generation, claim, depletion, respawn.
- CraftingService: recipe catalog, eligibility, craft operation.
- ShelterService: placement reservation, structure identity, health and protection.
- ObjectiveService: objective graph/progress; reads inventory and consumes validated events.
- Trusted Interaction Adapter: server-side player/world/phase/range/line-of-sight/rate-limit authorization.
- MatchService: phase and final winner.

No service edits another service's internal state. Cross-domain failures use explicit Pending/reconciliation or linked compensation, not direct table mutation.

## 7. Remaining design gates

1. Finalize InventoryService exact public result tuples and operation-ledger retention.
2. Reconcile resource and craft event payloads with ObjectiveService interaction IDs.
3. Approve whether any timed crafting exists in V1.
4. Author item, resource-node, recipe and BuildableKit catalogs with versioning.
5. Author map-specific resource regions and shelter zones.
6. Define reservation TTL and cleanup recovery rules.
7. Define numeric inventory capacity, stack limits, node yields, recipe quantities, structure costs/health and protection values from balance research.
8. Ensure monetization cannot bypass scarce survival resources or create competitive advantages.

## 8. Later ideas

- Shared team contribution recipes with distinct-player requirements.
- Resource node generation/claim timeline for post-match review.
- BuildableKit variants that are cosmetic-only and preserve identical protection.
- Crafting preview with missing ingredients, weight delta and station requirement.
- Team stash reservation/withdrawal history.
- Optional salvage/repair loops that do not block the main objective graph.
- Accessibility-first inventory quick slots and high-contrast item state cues.
- Economy scarcity simulator covering map distribution, crafting sinks and expected team demand.

## 9. Status truth

Vault contracts were updated. No Lua source was implemented or changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
