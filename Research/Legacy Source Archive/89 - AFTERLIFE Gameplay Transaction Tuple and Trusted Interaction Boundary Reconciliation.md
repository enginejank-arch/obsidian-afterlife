# 89 - AFTERLIFE Gameplay Transaction Tuple and Trusted Interaction Boundary Reconciliation

**Date:** 2026-12-26  
**Phase:** P0/P1 design only.  
**Source baseline:** Current ObjectiveService, MapLoader, Inventory/Resource/Crafting/Shelter contracts and Research/56/69/84/87/88.  
**No implementation, tests, Studio/runtime execution or playtesting.**

## 1. Executive summary

The gameplay domain services do not exist in source yet, so their contracts must be made exact before authoring. The current ObjectiveService accepts a progress amount and interaction ID from an internal caller but has no trusted world interaction adapter that proves the player actually performed the mapped world action. The MapLoader has a concrete folder/instance schema, but no authored map templates/assets.

This document establishes:
- one shared transaction status and fingerprint convention;
- exact InventoryService, ResourceService, CraftingService and ShelterService mutation tuples;
- trusted interaction adapter as the only route from world/client interaction to objective progress;
- domain-event ingestion with stable IDs;
- item-use saga semantics;
- objective operation-ledger retention requirements;
- map manifest compilation rules.

## 2. Current source and contract baseline

### ObjectiveService source
- UpdateProgress validates Player instance, roster membership, objective state and role authorization.
- It accepts an interaction ID and progress amount from its caller.
- It does not itself validate the player's distance to the world interaction, line of sight, exact world instance, phase permission, cooldown or map version.
- It stores per-player/per-objective interaction IDs with caps of 256 per player per objective and 1,024 per objective.
- It sets a single FinalEscapeComplete boolean when the final objective completes; individual escape is a separate future EscapeCoordinator/SurvivorStateService responsibility.

### MapLoader source
Expects ServerStorage/AfterlifeMaps/{MapId} Models with:
- SurvivorSpawns folder with at least one direct BasePart;
- ThreatSpawn BasePart;
- ObjectiveDefinitions folder;
- ResourceSpawns folder;
- ShelterZones folder.

No authored map templates/assets exist in the current source tree.

### Inventory and domain contracts
The vault already requires InventoryService.ApplyInventoryTransaction as the only multi-item atomic mutation. ResourceService owns node state, CraftingService owns recipe validation/orchestration, ShelterService owns structure placement/repair and ObjectiveService owns the objective graph. No corresponding service modules currently exist in source.

## 3. Shared transaction envelope and status vocabulary

Every domain mutation envelope includes:
- SchemaVersion;
- MatchId;
- UserId derived from exact Player instance;
- MapId and MapVersion where applicable;
- server-generated OperationId;
- OperationType and SourceService enum;
- canonical semantic PayloadFingerprint;
- bounded RelatedContext identifiers;
- CreatedAt/server timestamp;
- expected domain revision as a concurrency precondition;
- optional correlation ID.

ExpectedRevision is not part of semantic fingerprint. It can be refreshed after a definitive revision conflict without changing the logical operation.

Shared mutation statuses:
- Succeeded;
- AlreadyApplied;
- Rejected;
- Conflict;
- Pending;
- Unavailable.

Pending/Unavailable is not a definitive failure and never authorizes a new operation ID, second item grant, second charge, second effect or speculative compensation.

Same OperationId + same fingerprint returns the original result. Same OperationId + different fingerprint returns Conflict. Read-only status methods return the original stored result and do not execute a mutation.

## 4. InventoryService exact contract

### API
- GetInventorySnapshot(player) -> status, safeInventorySnapshotOrNil, reason.
- HasItem(player, itemId, quantity) -> status, booleanOrNil, reason.
- ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext) -> status, safeInventorySnapshotOrNil, operationResultOrReason.
- GetTransactionStatus(player, operationId) -> status, safeInventorySnapshotOrNil, originalOperationResultOrReason.
- TransferItems(sourcePlayer, targetPlayer, operationId, sourceExpectedRevision, targetExpectedRevision, inputs, sourceService, relatedContext) -> status, bothSafeSnapshotsOrNil, operationResultOrReason.

### Required semantics
- Server derives UserId from exact Player instance and validates active match/session.
- Normalize and aggregate inputs/outputs deterministically.
- Validate finite positive integer quantities, item definitions, ownership, stack limits, weight and final capacity before mutation.
- Build both final candidate inventory and weight before changing live state.
- Commit one revision increment and operation tombstone/fingerprint in one service-owned critical section.
- A stale expected revision returns Conflict; same committed operation is looked up first and returns AlreadyApplied.
- Two-player transfer is disabled unless both inventories can be validated and committed atomically in one InventoryService critical section; no sequential RemoveItem/AddItem workaround.
- Match-local operation ledger is not persistent progression. Pending/CompensationRequired entries cannot be evicted; compaction requires proof that no dependent retry/reconciliation can occur.

## 5. ResourceService exact contract

### API
- Initialize(matchContext, mapManifest) -> status, readinessSnapshotOrNil, reason.
- GetNodeSnapshot(matchId, mapVersion, nodeInstanceId) -> status, nodeSnapshotOrNil, reason.
- GetRegionSnapshot(matchId, mapVersion, regionId) -> status, safeRegionSnapshotOrNil, reason.
- CollectResource(player, nodeInstanceId, clientRequestId) -> status, collectionSnapshotOrNil, serverOperationIdOrReason.
- GetCollectionStatus(matchId, userId, collectionOperationId) -> status, collectionSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

### Collection flow
1. Validate exact Player, MatchId, MapVersion, roster/role, phase, node instance under active map, server-derived distance/LOS, required tool, node state/revision and rate limit.
2. Claim node with server-owned CollectionGeneration and CollectionOperationId before any yielding dependency call.
3. Read safe inventory snapshot and ExpectedRevision.
4. Call InventoryService.ApplyInventoryTransaction with no inputs and one output, source ResourceService, RelatedContext {NodeInstanceId, CollectionGeneration}.
5. On Succeeded/AlreadyApplied, commit node Depleted and emit ResourceCollected once.
6. On definitive Rejected, release only the same generation's claim.
7. On Conflict, refresh ExpectedRevision and retry the same operation ID and same semantic output.
8. On Pending/Unavailable, retain claim and reconcile GetTransactionStatus; never respawn or grant twice.

Node identity: MatchId + MapVersion + NodeInstanceId + CollectionGeneration. Respawn increments generation; stale requests cannot collect the new generation.

ResourceService owns node state; InventoryService owns item quantities. ObjectiveService may consume only committed ResourceCollected events.

## 6. CraftingService exact contract

### API
- GetRecipeCatalog(matchId, mapVersion) -> status, catalogSnapshotOrNil, reason.
- BeginCraft(player, recipeId, stationRef, clientRequestId) -> status, craftOperationSnapshotOrNil, reason.
- CommitCraft(player, craftOperationId) -> status, craftResultOrNil, reason.
- CancelCraft(player, craftOperationId, reason) -> status, craftOperationSnapshotOrNil, reason.
- GetCraftStatus(matchId, userId, craftOperationId) -> status, craftResultOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

### V1 transaction rule
BeginCraft validates recipe/station/phase/role/ingredients/limits and creates a preview only; no ingredients are consumed. CommitCraft revalidates and submits all recipe inputs and outputs in one InventoryService.ApplyInventoryTransaction. Client animation occurs after server commit and is not a transaction lock.

If a later timed-crafting feature is approved, it needs explicit input reservations, expiry, cancellation and crash recovery; do not simulate reservation by consuming early and assuming output will always succeed.

Buildable recipes output one BuildableKit item. Shelter placement consumes that kit and does not charge raw recipe ingredients again.

## 7. ShelterService exact contract

### API
- Initialize(matchContext, mapManifest) -> status, readinessSnapshotOrNil, reason.
- CanPlace(player, buildableId, placementIntent) -> Allowed/Rejected, normalizedPreviewOrNil, reason.
- ReservePlacement(player, buildableId, placementIntent, clientRequestId) -> status, reservationSnapshotOrNil, reason.
- CommitPlacement(player, reservationId, buildableKitOperationId) -> status, structureSnapshotOrNil, reason.
- CancelPlacement(player, reservationId, reason) -> status, reservationSnapshotOrNil, reason.
- GetPlacementStatus(matchId, userId, placementRequestId) -> status, reservationOrStructureSnapshotOrNil, reason.
- RepairStructure(player, structureId, requestId) -> status, structureSnapshotOrNil, reason.
- ApplyStructureDamage(structureId, effectId, damageDescriptor, sourceContext) -> status, structureSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

### Placement/repair transaction
- Validate map region, footprint, collision, protected spawn/objective/escape corridors, structure limits, phase, role and BuildableKit.
- Reserve placement under stable PlacementRequestId and map/structure revision.
- Consume exactly one BuildableKit through InventoryService.
- Create server-owned structure and commit PlacementRequestId → StructureId.
- Duplicate request returns same StructureId; no second kit consumption.
- If kit consumption is definitively committed and structure creation definitively fails, create a linked compensation obligation. Never compensate while either outcome is Pending/Unavailable.
- Repair cost is one atomic InventoryService transaction; structure health/revision commits once under RepairOperationId.
- ShelterService owns structure health/protection; CombatService owns character health/damage. ThreatService requests structure effects through ShelterService with a server-owned effect identity; clients never provide authoritative damage amount.

## 8. TrustedInteractionAdapter exact contract

### Responsibility
The adapter is the only public route from a client interaction request or world prompt to objective progress. It validates the actual server-owned world interaction and derives the action/progress delta from the active map manifest. Client-supplied progress, objective completion, UserId, distance, role or item ownership is never authoritative.

### API
- Initialize(matchContext, mapContext, mapManifest, objectiveService, resourceService, craftingService, shelterService) -> status, readinessSnapshotOrNil, reason.
- HandleInteraction(player, interactionInstance, clientRequestId) -> status, actionSnapshotOrNil, serverOperationIdOrReason.
- GetInteractionStatus(matchId, userId, operationId) -> status, actionSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

### Server validation
- Exact Player instance is connected, admitted, in current roster and permitted role/state.
- Active MatchId, MapId and MapVersion match the interaction registry.
- Instance is a descendant of the active map model and matches a server-authored InteractionId/InteractionGeneration.
- Server-derived character root, range and line-of-sight/occlusion are valid.
- Match phase, objective prerequisite, cooldown, rate limit and action concurrency permit the interaction.
- Required tool/item/recipe/structure state is verified by its owner service.
- The action definition supplies progress delta, target ObjectiveId, source domain and related context.
- Stable ActionOperationId is created server-side from MatchId/UserId/MapVersion/InteractionId/InteractionGeneration/client correlation.
- Only after validation does adapter call ObjectiveService.ApplyTrustedProgress with the immutable server action envelope.

### ObjectiveService API refinement
- ApplyTrustedProgress(player, actionEnvelope) -> status, objectiveSnapshotOrNil, reason.
- IngestDomainEvent(eventEnvelope) -> status, objectiveSnapshotOrNil, reason.
- GetObjectiveSnapshot(matchId, objectiveId) -> status, safeSnapshotOrNil, reason.
- GetOutcomeSnapshot(matchId) -> status, canonicalObjectiveSnapshotOrNil, reason.

ObjectiveService accepts only registered server source types and stable event IDs. It revalidates match/map/objective/source identity, prerequisite state and per-operation fingerprint. It does not trust arbitrary caller-provided progress values. Domain event examples: ResourceCollected, CraftCommitted, ShelterPlaced, ShelterRepaired, RescueCommitted. Only approved event types may advance each objective definition.

## 9. Objective interaction ledger and limits

Current caps of 256 interaction IDs per player per objective and 1,024 per objective can block legitimate high-frequency progress. Replace arbitrary caps as the sole retention policy with:
- operation IDs scoped to MatchId + UserId + ObjectiveId + InteractionGeneration;
- explicit action-rate/cooldown limits;
- bounded per-player/per-objective ledger sized from maximum legitimate actions;
- terminal objective state prevents further progress;
- compact only terminal operation records after no dependent retry or domain event can replay;
- preserve pending/uncertain operations through cleanup handoff.

Numeric action limits and retention remain owner decisions.

## 10. Map manifest compilation

A versioned map manifest must compile to MapLoader's runtime schema:
- MapId, MapVersion and map model name;
- SurvivorSpawn part references and ThreatSpawn part reference;
- ObjectiveDefinitions with ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape;
- ResourceSpawns with stable NodeInstanceId, item output, region, tool/role/phase requirements and respawn policy;
- ShelterZones with region/footprint/protection constraints and blocked corridors;
- InteractionDefinitions with InteractionId, InteractionGeneration, target instance reference, action type, ObjectiveId, server-owned progress delta, required role/tool/item, phase, range/LOS and cooldown;
- ExtractionMarkers with stable marker ID, region and prerequisites;
- manifest schema and config version.

Compiler/authoring checks:
- unique IDs;
- all references resolve within same MapVersion;
- no duplicate spawn/node/interaction IDs;
- objective dependencies exist, are acyclic and have no self-reference;
- every final extraction marker references a valid final objective;
- every objective interaction has an approved server source;
- every ResourceCollected/CraftCommitted/ShelterPlaced/ShelterRepaired event is mapped to an objective that accepts it;
- no shelter footprint blocks required spawn, objective, resource or extraction navigation;
- every required runtime folder/part exists and matches expected class.

No map assets or manifests are currently authored in source.

## 11. Item-use saga boundary

An item effect that mutates CombatService/SurvivorStateService cannot be atomically committed with InventoryService across separate domains. V1 recommendation:
- stable UseOperationId and fingerprint;
- inventory reservation (not consumption) before effect;
- effect owner commits once under same operation identity;
- inventory owner commits consumption after effect Applied;
- definitive effect failure releases reservation;
- uncertain effect outcome retains reservation and reconciles same ID;
- no new effect or charge while Pending.

If reservation API is not implemented, disable multi-domain consumable effects in V1 rather than use a RemoveItem-then-effect sequence that can duplicate or lose value.

## 12. Owner decisions

- Inventory stack/weight/capacity limits and item catalog.
- Resource quantity, node respawn, tools and collection range/cooldown.
- Recipe catalog, ingredients, outputs and crafting duration.
- BuildableKit catalog, shelter footprint/protection/limits and placement TTL.
- Interaction ranges, LOS, cooldowns and operation ledger capacity/retention.
- Which domain events advance which objectives.
- Whether V1 includes consumable effects requiring reservations.
- Whether two-player item transfer is in V1 (recommend disabled until atomic transfer is authored).

## 13. Acceptance criteria (not executed)

- Every domain mutation has one owner and stable operation ID/fingerprint.
- Inventory multi-item transaction is atomic.
- Resource node cannot be double-collected during Pending.
- Craft consumes all ingredients and grants all outputs atomically.
- Shelter consumes one BuildableKit, never charges raw ingredients twice.
- Uncertain placement/repair is reconciled before compensation.
- Client cannot supply progress amount or authoritative world identity.
- Trusted adapter verifies exact map/version/world instance, range/LOS, role, phase and cooldown.
- ObjectiveService ingests only approved idempotent domain events.
- Objective ledger does not evict unresolved operation IDs.
- Map manifest compiles and validates every runtime reference.

## 14. Status

- [x] Existing exact transaction contract tuples reviewed.
- [x] Source confirms ObjectiveService lacks trusted world adapter.
- [x] Inventory/Resource/Crafting/Shelter exact tuple matrix consolidated.
- [x] Domain event ingestion and item-use saga specified.
- [x] MapLoader runtime manifest schema specified.
- [x] Existing objective ledger caps flagged for redesign.
- [ ] Owner approval of item catalog, numeric limits and domain event mapping.
- [ ] TrustedInteractionAdapter and manifest contracts approved.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.

No implementation or tests occurred.
