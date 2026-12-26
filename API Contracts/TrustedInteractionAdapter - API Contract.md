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
