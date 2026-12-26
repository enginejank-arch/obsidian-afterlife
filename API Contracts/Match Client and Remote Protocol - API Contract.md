# AFTERLIFE Match Client and Remote Protocol — API Contract

**Date:** 2026-12-26 | **Status:** Proposed; no client source/remotes exist.

## Remote set
- MatchIntent: RemoteEvent client -> server.
- MatchSnapshot: RemoteEvent server -> client.
- MatchNotification: RemoteEvent server -> client.
- MatchStatusRequest: RemoteEvent client -> server.
- MatchStatusResponse: RemoteEvent server -> client.

Existing LobbyRequest/LobbyNotification remain until separately approved migration.

## Intent envelope
ProtocolVersion, RequestId, IntentType, MatchId, TargetStableId and bounded intent-specific options. Server derives Player/UserId, role, phase, map version, position, range/LOS, costs, progress, damage, inventory and outcome.

Routes:
- Interact -> TrustedInteractionAdapter.
- Craft -> CraftingService.
- Place/repair -> ShelterService.
- ThreatAbility -> ThreatService.
- AttemptEscape -> EscapeCoordinator.
- Ping -> PingService.
- ItemUse -> approved UseItemCoordinator.

## Response
ProtocolVersion, RequestId, OperationId, Status, ReasonCode, safe snapshot type/revision and RetryHint. Status: Accepted, Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable. Pending/Unavailable reuses same OperationId.

## Snapshot
MatchId, MapId/MapVersion, Phase/PhaseRevision, DomainType/DomainRevision, safe payload and server timestamp. Reject stale revisions.

## Forbidden client setters
Role, health, damage, inventory, item count, objective progress, resource yield, placement success, escape, winner, reward, profile, lease or transfer state. Never replicate hidden positions or transfer credentials.

## Device parity
Use InputContext/InputAction/InputBinding/PreferredInput. One semantic action supports keyboard/mouse, gamepad and touch. Accessibility includes text scale, contrast, captions, visual equivalents, reduced motion/shake, low-effects mode, independent audio and focus navigation.
