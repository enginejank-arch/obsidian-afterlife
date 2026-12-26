# AFTERLIFE — P0 Gameplay Transaction and Trusted Interaction Reconciliation

**Date:** 26 December 2026  
**Status:** Cross-contract synthesis; proposed, owner approval pending  
**Execution boundary:** Vault design/documentation only. No source implementation, tests, playtests, Studio/runtime execution or deployment.

## 1. Why this follows persistence and profile integrity

The P0-A/P0-B note establishes durable record ownership and persistent profile safety. The next dependency is the match-local transaction boundary: inventory, resource nodes, crafting, shelters and objective progress must not create duplicate items, lose ingredients, grant free structures or accept fabricated client progress.

The separate source Research/89 is the deepest current source/contract reconciliation for these systems. This Vault note records its implications against the canonical API contracts and preserves the missing runtime components as implementation gaps.

## 2. Current source truth

The source repository currently lacks complete runtime modules for InventoryService, ResourceService, CraftingService, ShelterService and ThreatService, and lacks the TrustedInteractionAdapter. The current ObjectiveService accepts an interaction identifier/progress amount from an internal caller but does not itself prove the player performed the actual mapped world interaction. MapLoader expects a server-authored map model schema, but the Vault/source audit records no authored map templates/assets.

These are static source findings, not runtime test results. The contracts are proposals, not committed modules.

## 3. Canonical ownership and transaction envelope

| Domain | Sole owner | Boundary |
|---|---|---|
| Match-local item quantities/revision | InventoryService | Only service that mutates inventory |
| Resource node claim/depletion/respawn | ResourceService | Never edits inventory |
| Recipe eligibility/craft orchestration | CraftingService | Calls InventoryService for atomic item mutation |
| Structure placement/health/protection | ShelterService | Never edits inventory or recipe definitions |
| Character health/conditions | CombatService / SurvivorStateService | Separate from shelter health |
| Threat abilities | ThreatService | Requests validated effects from owning domain |
| Client/world intent validation | TrustedInteractionAdapter | Only trusted route from world action to domain progress |
| Objective graph/progress | ObjectiveService | Consumes registered trusted actions/domain events |
| Match phase/outcome | MatchService | Does not own item/profile persistence |

Every mutation envelope carries MatchId, UserId derived from the exact Player, MapId/MapVersion where relevant, server-generated OperationId, OperationType/SourceService, schema version, canonical semantic payload fingerprint, bounded related IDs and a concurrency revision precondition. ExpectedRevision is not part of the semantic fingerprint.

Shared statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. Same operation identity and same fingerprint returns the original result; same identity with a different semantic payload returns Conflict. Pending/Unavailable is not proof of failure and cannot authorize a second grant, charge, effect, placement or speculative compensation.

## 4. Exact contract reconciliation

### InventoryService
- `ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)` returns status, safeInventorySnapshotOrNil, operationResultOrReason.
- `GetTransactionStatus(player, operationId)` is read-only and returns the original operation result.
- Validate the complete candidate inventory before mutation; commit inputs, outputs, revision increment and fingerprint/tombstone as one service-owned critical section.
- Look up a prior committed operation before rejecting a stale expected revision.
- Two-player transfer remains disabled unless both inventories can be validated and committed atomically in one service-owned critical section. Never emulate atomicity with separate RemoveItem/AddItem calls.

### ResourceService
- Owns node identity scoped to MatchId + MapVersion + NodeInstanceId + CollectionGeneration.
- Server validates exact Player, role, phase, map version, world instance, range/LOS, required tool, node revision and rate limit.
- Claims a node with a server-generated operation identity before calling inventory.
- On Succeeded/AlreadyApplied, marks the node depleted and emits one immutable ResourceCollected event.
- On definitive Rejected, releases only the same generation's claim.
- On Pending/Unavailable, retains the claim and reconciles the same InventoryService operation. No respawn or second grant while uncertain.

### CraftingService
- BeginCraft validates recipe/station/phase/role/ingredients/limits and returns a preview; it does not consume ingredients.
- CommitCraft revalidates and submits all inputs and outputs in one InventoryService atomic transaction.
- A BuildableKit is the recipe output for shelter construction. Placement consumes exactly one kit; it must not charge raw ingredients again.
- Timed crafting requires a separately specified reservation/expiry/cancel/recovery model; do not consume early and assume completion.

### ShelterService
- Validates map region, placement footprint, collision, protected spawn/objective/escape corridors, structure cap, phase and role.
- Reserves placement under a stable PlacementRequestId and revision.
- Consumes exactly one matching BuildableKit through InventoryService, then creates a server-owned structure and binds PlacementRequestId to StructureId.
- Duplicate placement returns the original StructureId without another kit consumption.
- If kit consumption is definitively committed and structure creation definitively fails, create a linked compensation obligation. Never compensate while either outcome is Pending/Unavailable.
- Repair cost is one atomic inventory transaction; structure health/revision commits once under RepairOperationId.
- ShelterService owns structure health/protection; CombatService owns character health/damage. ThreatService requests structure damage through a server-owned effect identity.

### TrustedInteractionAdapter and ObjectiveService
- Adapter is the only public route from client intent/world prompt to objective progress.
- Validates exact admitted Player, active MatchId/MapId/MapVersion, server-owned map descendant and InteractionId/Generation, server-derived range/LOS, role, phase, prerequisites, cooldown, rate limit and required item/tool.
- Derives progress amount and objective mapping from server-authored manifest data. Client progress amounts, UserIds, objective completion flags and distance are never authoritative.
- ObjectiveService exposes trusted action/domain-event ingestion and accepts only registered source types and stable event IDs.
- Approved domain events may include ResourceCollected, CraftCommitted, ShelterPlaced, ShelterRepaired and RescueCommitted; event-to-objective mappings remain content configuration.
- Current arbitrary fixed interaction ledger caps must be reconciled against legitimate maximum actions and replay safety; pending operation records cannot be evicted.

## 5. Map manifest compilation dependency

Each map manifest must bind to MapId + MapVersion and compile into the actual MapLoader runtime schema:
- SurvivorSpawns and ThreatSpawn;
- ObjectiveDefinitions with objective IDs, dependencies, progress requirements and final-escape marker;
- ResourceSpawns with stable node IDs and item output definitions;
- ShelterZones and protected navigation corridors;
- InteractionDefinitions with stable IDs, target instances, server-owned progress delta and validation rules;
- extraction markers and required prerequisites.

Content validation must reject duplicate IDs, missing references, cycles, wrong Instance classes, unmapped domain events and shelter footprints that block critical navigation. No coordinates, asset IDs, item quantities, damage values, objective timers or balance numbers are invented here.

## 6. Cross-service recovery rules

- Pending/Unavailable retains the original claim/reservation and operation identity.
- Revision Conflict may refresh ExpectedRevision but preserves the same semantic payload and operation ID.
- Same operation key/different payload is Conflict.
- Compensation is a new linked operation and only follows a definitive original commit plus definitive dependent failure.
- Objective progress is emitted only after the owning domain confirms its mutation.
- Match cleanup preserves unresolved operation references until a recovery owner has closed or durably handed them off.
- No client acknowledgement counts as server readiness or authoritative domain completion.

## 7. Owner decisions still open

- Item definitions, stack/weight/capacity limits and allowed transfers.
- Resource quantities, node respawn, required tools, range and cooldown.
- Recipe catalog, ingredients, outputs and whether timed crafting exists in V1.
- BuildableKit catalog, shelter footprint/protection/limits and reservation TTL.
- Objective-to-domain-event mapping and exact progress requirements.
- Interaction ranges, LOS/cooldowns and operation ledger retention/capacity.
- Whether consumable effects require inventory reservation; if not implemented, disable multi-domain consumables in V1.
- Numeric values and content thresholds must not be chosen by inference.

## 8. Future ideas register

- Manifest compiler/linter that checks every objective, interaction, resource node, recipe, buildable and shelter region reference.
- Transaction timeline connecting collection → craft → place/repair → objective → immutable result → reward.
- Player-safe action receipt for Pending/Rejected/Conflict states.
- Operator reconciliation panel for stuck resource claims, craft commits and shelter compensation.
- Source-to-contract coverage matrix that flags missing modules and unowned mutation paths.
- Content authoring preview that validates objective/escape corridor obstruction without running gameplay.

## 9. Next ordered work

1. P0-D — MatchPlace composition, admission readiness, pre-start roster loss and shutdown lifecycle.
2. P0-E — immutable results, durable reward outbox, individual escape and per-player return recovery.
3. P1 — exact map catalogs/manifests, threat/combat/survivor state, client/shared protocol, monetization and operations.
4. P2 — asset briefs, animation/audio systems and production/release design.

## 10. Status

- [x] Source/contract gap confirmed.
- [x] Canonical ownership and shared transaction vocabulary consolidated.
- [x] Inventory/Resource/Crafting/Shelter handoffs reconciled at design level.
- [x] Trusted interaction and objective event boundary documented.
- [x] Map manifest compilation requirements recorded.
- [x] Future ideas and owner-only decisions recorded.
- [ ] Owner approval of catalog, numeric values and event mapping.
- [ ] Final cross-contract revisions approved.
- [ ] Missing source modules implemented under separate authorization.
- [ ] Verification separately authorized.

**No source code was modified. No tests or playtests were run.**


## Exact tuple and saga reconciliation follow-on

See [[2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] for the normalized status/tuple matrix and cross-domain saga boundaries. ResourceService, CraftingService, ShelterService, ObjectiveService and TrustedInteractionAdapter now have proposed addenda aligning RequestId vs OperationId, kit consumption, event ingestion and trusted world resolution. No source implementation was performed.
