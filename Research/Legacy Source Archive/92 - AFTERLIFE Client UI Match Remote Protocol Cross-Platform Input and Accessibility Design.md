# 92 - AFTERLIFE Client UI, Match Remote Protocol, Cross-Platform Input and Accessibility Design

**Date:** 2026-12-26  
**Phase:** Client architecture/design only.  
**Source baseline:** Server-only Rojo mappings, existing LobbyRequest/LobbyNotification, Research/60/71 and current service contracts.  
**No client/shared implementation, tests, Studio/runtime execution or playtesting.**

## 1. Current source truth

- Current source tree has no src/client or src/shared.
- Both Rojo mappings are server-only.
- WaitingRoomServer creates LobbyRequest (RemoteFunction) and LobbyNotification (RemoteEvent).
- No MatchPlace client protocol, HUD, screen controllers, InputRouter, camera/audio/animation controllers or client settings modules exist.
- MatchPlace bootstrap does not construct the gameplay services or expose safe client snapshots.
- Client architecture remains design-only.

## 2. Recommended client module graph

### Bootstrap and state
- ClientBootstrap: dependency setup and safe teardown.
- ScreenRouter: lobby/loading/role reveal/active/results/return screens.
- SnapshotStore: per-MatchId, MapVersion and PhaseRevision snapshot cache.
- IntentGateway: schema-bounded client intent requests and response correlation.
- InputRouter: semantic InputAction/InputContext bindings.
- AccessibilitySettings: local settings and device adaptation.
- ClientDiagnostics: sanitized stale-snapshot/connection diagnostics.

### Feature controllers
- LobbyController and PartyController.
- MatchLoadingController and RoleRevealController.
- MatchHUDController and ObjectiveBoardController.
- InventoryController, CraftingController and ShelterPlacementController.
- ThreatAbilityController and PingWheelController.
- CameraController, AudioController and AnimationStateController.
- ResultsController and ReturnController.

Client controllers present server snapshots; they do not own authoritative gameplay state.

## 3. Screen/state flow

1. Lobby: party roster, ready state, map selection, match rules and queue/transfer state.
2. Match loading: map loading, admission, profile loading and gameplay readiness are distinct. Never imply Active before MatchRuntimeService commits Active.
3. Role reveal: reveal only after server role assignment is final. Threat role controls are private to that player.
4. Active match: phase/timer, role state, objective graph, voice-independent pings, contextual interaction, threat telegraph and inventory/craft/shelter status.
5. Final objective/extraction: show extraction readiness separately from each player's own escape state.
6. Results: show only immutable finalized Result snapshot. Distinguish team outcome from individual outcome.
7. Reward delivery: Earned/PlanDurable, Saving/Pending, Applied, Conflict/RecoveryRequired; never claim a balance is Applied when only an outbox plan exists.
8. Return: show the current player's own return status. Never expose other players' private transfer tokens or destination credentials.
9. Reconnect/recovery: display Pending recovery and preserve state; never create a new operation ID because a request is uncertain.

## 4. Match remote protocol

### Remote objects
Proposed ReplicatedStorage/AfterlifeRemotes:
- MatchIntent: RemoteEvent client -> server.
- MatchSnapshot: RemoteEvent server -> client.
- MatchNotification: RemoteEvent server -> client, transient sanitized cues.
- MatchStatusRequest: RemoteEvent client -> server.
- MatchStatusResponse: RemoteEvent server -> client.

Keep existing LobbyRequest/LobbyNotification compatibility until a separately approved lobby protocol migration. Do not expose MatchRecordRepository, DataStore or profile APIs to clients.

### Intent envelope
Client may send only:
- ProtocolVersion;
- RequestId (opaque bounded nonce);
- IntentType enum;
- MatchId when already admitted;
- target stable ID (InteractionId, RecipeId, StructureId, ExtractionMarkerId, AbilityId or PingType);
- minimal bounded intent-specific options (rotation step, ping direction hint, client aim hint).

Server derives:
- UserId from exact Player;
- role/participant state;
- MatchId/MapId/MapVersion/phase;
- authoritative position/distance/LOS;
- item ownership/cost/progress/damage;
- objective eligibility and result.

No client-supplied UserId, role, progress delta, reward, damage, inventory count, escape success, target validity, server Instance path, reserved server identity or profile data is authoritative.

### Response envelope
- ProtocolVersion;
- RequestId;
- OperationId if server created one;
- Status: Accepted, Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable;
- stable ReasonCode;
- safe SnapshotType + SnapshotRevision;
- RetryHint: QuerySameOperation | WaitForSnapshot | NoRetry | ReconnectRequired.

Pending/Unavailable never invites a new RequestId for the same semantic operation. Client queries the same OperationId/status.

### Snapshot envelope
- MatchId;
- MapId/MapVersion;
- Phase/PhaseRevision;
- DomainType;
- DomainRevision;
- safe payload;
- server timestamp.

SnapshotStore rejects lower revisions and stale MapVersion/MatchId. Snapshots omit profile secrets, lease tokens, hidden survivor positions, server-only objective definitions and transfer credentials.

### Intent routing
- Interact -> TrustedInteractionAdapter.
- Use item -> approved UseItemCoordinator/owner domain.
- Begin/commit craft -> CraftingService.
- Place/repair shelter -> ShelterService.
- Threat ability -> ThreatService.
- Attempt escape -> EscapeCoordinator.
- Ping -> server-validated PingService.
- Request safe status -> relevant snapshot/status method.

There is no generic "set progress", "set health", "grant item", "set role", "complete objective" or "escape succeeded" remote.

## 5. Input Action System

Use Roblox InputContext/InputAction/InputBinding and PreferredInput. Map one semantic action to keyboard/mouse, gamepad and touch. Do not fork gameplay logic by device.

Semantic actions:
- Interact/HoldInteract;
- Ping/PingWheel;
- Sprint/Crouch/Hide;
- UseQuickSlot;
- OpenObjectives/Inventory/Crafting;
- Place/Rotate/Confirm/CancelStructure;
- ThreatAbility1..N;
- CameraRecenter;
- SpectatorCycle where permitted.

Device requirements:
- Keyboard/mouse: remappable non-reserved actions, clear contextual hints.
- Gamepad: full focus navigation, visible focus, predictable accept/cancel, no tiny precision-only target.
- Touch: large reachable controls, safe-area awareness, no mandatory multi-finger chord, adjustable hold duration and clear placement gestures.
- PreferredInput can change during session; hints/layout adapt dynamically.
- Orientation and viewport changes reflow layout.

## 6. HUD hierarchy

Persistent:
- phase and remaining time;
- role and participant state;
- current objective/team task;
- contextual interaction prompt;
- actionable threat warning.

Contextual:
- inventory weight/quick slots;
- recipe/station state;
- shelter placement legality;
- threat resource/cooldown;
- rescue/extraction eligibility.

Transient:
- objective unlocked/completed;
- resource collected;
- craft/placement result;
- team ping;
- threat wind-up/active/recovery cues.

Use progressive disclosure. Do not flood the screen with every resource, objective and ability statistic simultaneously. Configurable HUD scale and safe-area layout are required.

## 7. Accessibility and sensory design

Required:
- text/UI scale;
- high contrast and color-independent labels/shapes/icons;
- captions for critical audio and directional threat cues;
- visual equivalent for every critical audio cue;
- audio equivalent plus text/icon equivalent for critical visual cues;
- adjustable camera shake and reduced motion;
- no strobing as a required telegraph;
- low-effects mode preserving hitbox/telegraph/warning readability;
- independent ambience/music/effects/voice/UI volume;
- reduced sudden-peak/dynamic-range option;
- touch-friendly placement and interaction;
- gamepad focus order;
- hold/toggle alternatives where mechanic permits;
- no mandatory voice chat, rapid repeated taps or color-only puzzle.

Accessibility is a gameplay information parity requirement, not only a settings menu.

## 8. Camera, audio and animation

Camera:
- predictable third-person baseline;
- role-specific framing cannot reveal hidden information;
- reduced shake preserves threat direction/telegraph;
- spectator camera follows approved privacy policy.

Audio:
- distinct wind-up/active/recovery grammar;
- directional audio has a matching visual cue;
- warning sounds cannot be masked by ambience;
- accessible captions for critical warnings;
- independent mixes and reduced peaks.

Animation:
- presentation only; never proof of success;
- server confirms damage/revive/objective/placement/repair/escape/reward before terminal success animation;
- animation markers cannot consume items or resolve combat;
- cancel/interruption safely handles server rejection or state change;
- cosmetics preserve silhouette/hitbox/attack tell.

## 9. Streaming and performance

- Workspace instances may stream out; client UI uses stable IDs and fresh snapshots, not permanent Instance references.
- Server owns map markers and hidden data.
- Client does not replicate raw profile, lease token, hidden positions, server-only map templates or private transfer credentials.
- Keep UI schemas/small definitions light; do not force all map/audio assets to replicate at join.
- Low-end/mobile tier can reduce particles, fog density, shadows and distant set dressing, but not warning readability or interaction response.

## 10. Owner decisions

- Final camera perspective and spectator rules.
- V1 downed/revive inclusion.
- Final semantic action map and remapping scope.
- Voice/social defaults.
- Mobile HUD orientation and layout.
- Accessibility defaults and options.
- Audio/animation style and low-effects profile.
- Match remote protocol version and existing lobby remote migration.
- Client/shared Rojo project mapping and folder ownership.

## 11. Acceptance criteria (not executed)

- Every client mutation is a bounded intent, never an authoritative state setter.
- Server validates every remote and world interaction.
- All responses have stable RequestId/OperationId/status/reason.
- Pending operations reuse the same ID.
- Snapshots are versioned and stale revisions rejected.
- Keyboard/mouse, gamepad and touch expose the same semantic actions.
- Critical cues have accessible equivalents.
- Streaming loss does not break UI state.
- Client never receives profile tokens, hidden positions or transfer credentials.
- Results distinguish team and individual outcomes and PlanDurable from Applied.

## 12. Status

- [x] Current server-only Rojo mappings and lobby remotes re-audited.
- [x] Client module graph and screen lifecycle defined.
- [x] Match remote request/response/snapshot protocol defined.
- [x] Input Action System and PreferredInput approach specified.
- [x] Accessibility, camera/audio/animation and streaming requirements consolidated.
- [ ] Owner approval of client UX, camera and remote protocol.
- [ ] Client/shared source tree and Rojo mapping separately authorized.
- [ ] UI/art/audio/animation assets authored.
- [ ] Implementation separately authorized.
- [ ] Testing separately authorized.

No client source or tests were created.
