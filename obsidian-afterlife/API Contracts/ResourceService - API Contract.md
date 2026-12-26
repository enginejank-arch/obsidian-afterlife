# AFTERLIFE — ResourceService API Contract

**Version:** 1.0  
**Status:** Proposed contract — implementation pending  
**System:** Match Gameplay / World Resources  
**Dependencies:** Match context, MapLoader map context, InventoryService, Config, Clock

## 1. Purpose and ownership

ResourceService owns match-world resource node definitions, spawn state, availability, collection claims, respawn policy and resource-node snapshots. InventoryService remains the sole owner of player inventory contents. ResourceService never edits inventory tables. ObjectiveService owns objective progress; ResourceService may emit validated collection events but cannot complete objectives or declare winners.

## 2. Resource definitions

Each approved resource definition contains ResourceId, ItemId, MapId, NodeType, SpawnRegionId, SpawnCount, RespawnPolicy, RespawnDelayProfile, CollectionDuration, InteractionRange, RequiredTool, MaximumConcurrentClaims, and DefinitionVersion.

Map manifests provide approved spawn regions and node identifiers. No client-supplied asset path, resource type or spawn coordinate is accepted.

## 3. Node state model

Proposed states: Inactive, Available, Claimed, Depleted, Respawning, Disabled.

Allowed transitions:
- Inactive → Available
- Available → Claimed
- Claimed → Depleted
- Claimed → Available only after a definitive failed collection with no inventory grant
- Depleted → Respawning → Available
- Any non-terminal operational state → Disabled during match shutdown

Each node has a stable NodeInstanceId scoped to MatchId and MapVersion. State changes increment a node revision. Stale claims are rejected.

## 4. Collection transaction

Conceptual operation: CollectResource(player, nodeInstanceId, requestId).

Server validates:
- Player is connected, admitted and eligible.
- Player role and match phase permit collection.
- Node belongs to the current MatchId/MapVersion and is Available.
- Server-derived distance, line-of-sight and interaction constraints.
- Required tool/item exists through InventoryService public API.
- RequestId has not already been applied.

The service claims the node before any yielding operation. It then requests the item grant through InventoryService using a stable idempotency key derived from MatchId, NodeInstanceId and collection generation. Only after the inventory grant is confirmed does the node become Depleted and the collection event become committed.

If the grant is definitively rejected without mutation, release the claim and restore Available. If the outcome is Pending/uncertain, retain a recoverable claim and reconcile by idempotency key; do not respawn or allow another player to collect the same node. Duplicate requests return the original operation result.

## 5. Respawn policy

Respawn rules are map/config driven. The service must distinguish no-respawn, timed respawn and phase-gated respawn. No numeric delay, resource quantity or respawn rate is approved here. Match end cancels future respawns and cleanup is scoped to the current MatchId.

## 6. API proposal

- ResourceService.new(dependencies)
- Initialize(matchContext, mapContext)
- GetNodeSnapshot(nodeInstanceId)
- GetResourceSnapshot(regionId)
- CollectResource(player, nodeInstanceId, requestId)
- GetCollectionStatus(matchId, requestId)
- ApplyPhaseModifier(matchId, phase, configRevision)
- GetReadiness(matchId)
- DestroyMatch(matchId, reason)
- Destroy()

All snapshots are safe copies. Return tuples and stable reason codes must be finalized before implementation.

## 7. Events and integration

ResourceService may publish immutable events: ResourceCollected, NodeDepleted, NodeRespawning, NodeAvailable, CollectionRejected. Event payloads include MatchId, MapId, NodeInstanceId, PlayerUserId, ItemId, Quantity, node revision and operation ID. ObjectiveService consumes eligible events through a documented API; RewardService may use finalized match summaries only.

## 8. Security and performance

- Server owns node state and collection outcomes.
- Never trust client distance, tool ownership, quantity or completion claims.
- Rate-limit per-player interactions and validate request size.
- Avoid one remote per node; use compact region snapshots and interest-based updates.
- Bound active node counts, respawn work and per-frame processing.
- Keep hidden/remote node state server-side where possible.
- Never send internal inventory or profile records to clients.

## 9. Recovery and verification requirements

Persisting every transient node mutation is not required by this contract; match-world resources are runtime state unless a future design explicitly makes them durable. However, uncertain cross-service collection operations must reconcile while the server lives, and shutdown must not issue duplicate item grants.

Future authorized verification should cover concurrent collection, duplicate request IDs, stale node revisions, player disconnect during collection, inventory capacity rejection, uncertain grant result, respawn generation, map isolation and cleanup.

No testing or implementation was performed.

## 10. Status

- [x] Ownership boundary documented.
- [x] Node state model proposed.
- [x] Collection transaction and idempotency boundary proposed.
- [x] Respawn and map-manifest dependencies documented.
- [ ] Item catalog and map node manifests authored.
- [ ] InventoryService API reconciled.
- [ ] Numeric balance approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — A resource node can be claimed once, and its item is granted once.

 
---

## InventoryService transaction integration — proposed revision 1.1

ResourceService is the sole owner of node claim/depletion/respawn. InventoryService is the sole owner of player item quantities.

### Canonical collection flow

1. Validate current Player instance, MatchId, MapVersion, roster/role, phase, node state/revision, server-derived range/line-of-sight, required tool and rate limit.
2. Claim the node with a server-owned CollectionGeneration and stable CollectionOperationId. The claim is committed before any yielding dependency call.
3. Read the safe inventory snapshot to obtain ExpectedRevision.
4. Call `ApplyInventoryTransaction(player, operationId, expectedRevision, {}, outputs, "ResourceService", {ResourceNodeId, CollectionGeneration})`.
5. On Succeeded/AlreadyApplied, commit node Depleted and emit ResourceCollected once.
6. On revision Conflict, refresh inventory revision and retry the same OperationId and same semantic output payload.
7. On definitive Rejected, release claim and return node to Available only if the same generation still owns it.
8. On Pending/Unavailable, retain the claim and reconcile with GetTransactionStatus using the same OperationId. Never increment generation, respawn or grant a second output while uncertain.

The semantic payload fingerprint excludes ExpectedRevision, which is a concurrency precondition; it includes source, output item/quantity, node ID and collection generation.

### API return alignment

CollectResource and GetCollectionStatus must preserve the shared status vocabulary: Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. A duplicate request returns the original result. A client request ID is correlation only; the server creates the canonical collection operation identity.

### Respawn identity

A node's stable identity is MatchId + MapVersion + NodeInstanceId + CollectionGeneration. Respawn creates a new generation. Old request IDs can never collect a newly respawned instance.

ResourceService does not durably persist ordinary match-local node state. Any unresolved cross-service grant must be resolved before node cleanup; server shutdown must not fabricate a second grant.


---

## Exact collection tuple reconciliation — proposed revision 1.2

CollectResource(player, nodeInstanceId, clientRequestId) returns status, collectionSnapshotOrNil, serverOperationIdOrReason. The client request ID is a bounded correlation/deduplication key scoped to MatchId and UserId; the server creates the canonical CollectionOperationId after validation.

GetCollectionStatus(matchId, userId, collectionOperationId) returns status, collectionSnapshotOrNil, reason.

Both use Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. The stable operation identity binds MatchId, MapVersion, NodeInstanceId, CollectionGeneration and UserId. A client retry reuses its correlation ID; a node respawn increments CollectionGeneration and cannot be collected through an old request.

A definitive inventory rejection releases only the same generation's node claim. Pending/Unavailable retains the claim and reconciles the same InventoryService OperationId. Never issue a new item grant while the original outcome is uncertain.


---

## Trusted interaction and collection transaction exactness — proposed revision 1.3 — 2026-12-26

Research/89 formalizes CollectionOperationId as server-generated identity bound to MatchId + MapVersion + NodeInstanceId + CollectionGeneration + UserId. ClientRequestId is bounded correlation only. CollectResource validates server-side world instance, range/LOS, role, phase, required tool, node revision and rate limit, then calls InventoryService atomic transaction. Pending/Unavailable retains node claim; definitive Rejected releases only the same generation. ObjectiveService consumes committed ResourceCollected events only.


---

## Canonical collection result tuple — proposed revision 1.4

**Status:** Proposed; owner approval pending.

- CollectResource(player, nodeInstanceId, clientRequestId) -> status, collectionSnapshotOrNil, reason.
- The server-generated CollectionOperationId is included in collectionSnapshotOrNil; the third tuple field is always a reason or nil, never an OperationId/reason union.
- GetCollectionStatus(matchId, userId, collectionOperationId) -> status, collectionSnapshotOrNil, reason.
- Mutation statuses are Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable. Node lifecycle (Claimed/Depleted/Respawning) is a field in the snapshot, not the top-level mutation status.
- RequestId is client correlation only. CollectionOperationId is server-generated and binds MatchId + MapVersion + NodeInstanceId + CollectionGeneration + UserId.

See [[../Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]].
