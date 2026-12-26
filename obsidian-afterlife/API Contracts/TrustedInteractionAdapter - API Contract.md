# TrustedInteractionAdapter — API Contract

**Date:** 2026-12-26  
**Status:** Proposed design-only contract. No source module exists.

## 1. Responsibility
Only path from client/world interaction to objective progress. Validates server-owned world identity and derives progress from a versioned map manifest. Client cannot supply progress, objective completion, role, distance, UserId authority or item ownership.

## 2. Dependencies
Players, active MatchId/MapId/MapVersion context, map model, manifest interaction registry, ObjectiveService, ResourceService, CraftingService, ShelterService, server clock and rate limiter.

## 3. API
- Initialize(matchContext, mapContext, mapManifest, objectiveService, resourceService, craftingService, shelterService) -> status, readinessSnapshotOrNil, reason.
- HandleInteraction(player, interactionInstance, clientRequestId) -> status, actionSnapshotOrNil, serverOperationIdOrReason.
- GetInteractionStatus(matchId, userId, operationId) -> status, actionSnapshotOrNil, reason.
- GetReadiness(matchId) -> status, readinessSnapshotOrNil, reason.
- DestroyMatch(matchId, reason) -> status, cleanupSummaryOrNil, reason.

## 4. Server validation
Exact Player connected/admitted/in roster; active MatchId/MapId/MapVersion; world instance descendant of active map; server registry matches InteractionId/Generation; server-derived range and line-of-sight; phase/role/state/prerequisites/cooldown/rate limit; item/tool validation by owner service. Action progress delta and ObjectiveId come from manifest only. Server creates stable ActionOperationId and immutable action envelope.

## 5. ObjectiveService integration
- ApplyTrustedProgress(player, actionEnvelope) -> status, objectiveSnapshotOrNil, reason.
- IngestDomainEvent(eventEnvelope) -> status, objectiveSnapshotOrNil, reason.

Only registered server sources/events can advance objectives: ResourceCollected, CraftCommitted, ShelterPlaced, ShelterRepaired, RescueCommitted. ObjectiveService revalidates MapVersion, source, objective prerequisite and event fingerprint.

## 6. Security
No client-provided progress amount, objective flag, item count, role, world identity, distance or escape success is authoritative. All mutation IDs are server-owned and fingerprinted. Stale map instances and old interaction generations are rejected.

## 7. Status
No source implementation exists. Numeric range/cooldown/ledger limits and per-map action definitions require owner approval.


---

## Source-safe request identity and domain routing addendum — proposed revision 1.1

**Status:** Proposed; owner approval pending.

The client submits TargetStableId/InteractionId and a RequestId only. The parameter named interactionInstance in the earlier API sketch must be a server-resolved instance produced by the adapter's map-version registry; it must never be a client-supplied raw Instance reference.

The adapter validates exact Player instance/admission, MatchId/MapId/MapVersion/PhaseRevision, current participant state, server-owned map descendant, InteractionId/Generation, server-measured range and line-of-sight, role/phase/prerequisites, item/tool ownership through owner APIs, cooldown and rate limits. It derives action amount and server OperationId.

Routing rules:
- Objective progress: ObjectiveService through ApplyTrustedProgress/action envelope.
- Resource collection: ResourceService; InventoryService atomic item grant is owned by ResourceService handoff.
- Crafting: CraftingService; adapter validates station/action context but never consumes ingredients.
- Shelter placement/repair: ShelterService; adapter validates target/zone intent but never changes structure/inventory state.
- Threat ability: ThreatService through its own validated ability entry point, not generic objective progress.
- Individual escape: EscapeCoordinator only; generic ObjectiveService.UpdateProgress cannot mark a player escaped.
- Ping: PingService only if enabled; pings never advance objectives.

Same RequestId/same canonical intent returns the original result/OperationId. Same RequestId with changed intent returns Conflict. Pending/Unavailable reuses the same OperationId. The adapter cannot create a new operation merely because the client timed out.

The current source has no TrustedInteractionAdapter module and ObjectiveService does not expose ApplyTrustedProgress. These remain proposed interfaces; no implementation is implied.


---

## Request-envelope method signature correction — proposed revision 1.2

**Status:** Proposed; owner approval pending.

The client sends RequestId + IntentType + MatchId/MapVersion hints + TargetStableId/InteractionId and bounded options. It does not send a raw authoritative Instance reference.

The public method should be HandleInteraction(player, requestEnvelope) -> status, actionSnapshotOrNil, reason. The adapter resolves the actual world Instance from the active server-owned MapVersion registry and passes only that resolved instance/action envelope to internal validators. Any earlier interactionInstance parameter is a server-resolved value, never a client argument.

OperationId is server-generated and included in the returned action snapshot. The tuple's third field is always reason or nil. Status uses Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable.
