# AFTERLIFE Client Protocol and Presentation Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Scope: Lobby and MatchPlace client experience
Related: [[Client Experience, Remote Protocol, and Server-Authoritative UI Architecture Review]], [[ParticipantStateService and DisconnectPolicy Contract]], [[ObjectiveService and Map Content - Runtime Authority Contract]]

## 1. Trust boundary

Client code renders authoritative server snapshots and submits player intent. It never owns lobby membership, role, phase, objective completion, inventory contents, reward amounts, purchase fulfillment, participant outcome, or entitlement ownership.

## 2. Request envelope

- ProtocolVersion
- RequestId
- Action
- ExpectedSnapshotRevision (when applicable)
- IdempotencyKey (non-repeatable actions)
- Payload

Server derives identity and authority from Player and server-owned services. Strict field allowlists, type/range validation, rate limits, and sanitized errors remain mandatory.

## 3. Response envelope

- ProtocolVersion
- RequestId
- Success
- Reason (sanitized)
- SnapshotRevision
- Snapshot

Client correlates pending actions by RequestId and reconciles authoritative snapshots. Replayed idempotency keys return the original result; changed payload under the same key conflicts.

## 4. Notification envelope

- ProtocolVersion
- EventId
- EventType
- SnapshotRevision
- Snapshot

Client ignores stale revisions and deduplicates EventId. Notifications are projections, not authority.

## 5. Proposed client modules

BootstrapController, ProfileController, LobbyController, MapVoteController, MatchController, ObjectiveController, ParticipantController, InventoryController, ShelterController, ThreatController, ResultsController, MonetizationController, AccessibilityController.

## 6. Player journey

Profile readiness → lobby browser/room → invitations/readiness → map vote → transfer/loading → role reveal/briefing → match HUD/objectives → outcome/results/settlement → return to lobby.

Every asynchronous step has explicit pending, retryable, and terminal states.

## 7. Gameplay remotes

Domain-specific intent endpoints for objectives, inventory, resources, crafting, shelter, and map-specific Threat actions. Each owner validates player, roster, role, phase, distance/interaction context, request idempotency, and current revision. Clients never send authoritative progress or grants.

## 8. Privacy and platform requirements

Do not replicate profile keys, lease tokens, raw receipt IDs, reserved-server secrets, or internal recovery state. Use Roblox platform-integrated chat; do not implement custom player-to-player text chat. Fixed callouts and pings may support gameplay coordination.

## 9. Accessibility

Readable contrast, non-color status cues, scalable UI, safe-area layout, reduced motion/flashes, critical audio captions, and keyboard/controller/touch navigation are first-class requirements.

## 10. Current status

The current Rojo mappings are server-only. Lobby remotes exist, but there is no tracked client UI/controller implementation, shared protocol package, match HUD, or full player journey. Design only; no client implementation or tests were performed.


## Wave 53 presentation and HUD coverage addendum

See Research/71 and Research/74 for the boot-to-return surface map, remote family registry, role-safe snapshots, mobile safe-area/thumb-zone requirements, semantic input contexts, screen state machine, accessibility/localization, and HUD hierarchy. See Research/73 and the Character Animation and Presentation Contract for the client-owned animation/camera/audio boundary. Client remains presentation-only; gameplay outcomes and authorization remain server-owned. No client code, GUI, remotes, or project mapping was implemented.
