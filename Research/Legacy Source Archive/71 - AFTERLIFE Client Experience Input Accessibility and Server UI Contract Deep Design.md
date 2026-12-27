# 71 - AFTERLIFE Client Experience, Input, Accessibility and Server UI Contract Deep Design

**Date:** 2026-12-26  
**Mode:** Static source inventory, current Roblox platform research and client architecture design.  
**Execution boundary:** No client/server implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Current source baseline

The game repository contains no tracked src/client or src/shared tree. Both default.project.json and match.project.json map server-only code into ServerScriptService. No client UI, HUD, input, camera, audio or animation controllers are present.

WaitingRoomServer currently creates:
- ReplicatedStorage/AfterlifeRemotes/LobbyRequest as a RemoteFunction;
- ReplicatedStorage/AfterlifeRemotes/LobbyNotification as a RemoteEvent.

LobbyRequest accepts a strict action schema and returns {Success, Snapshot, Reason}. Current actions include CreateLobby, JoinLobby, JoinPrivateLobby, LeaveLobby, UpdateLobbySettings, SetReady, GrantPrivateInvite, StartMapVote, CastMapVote, GetMapVote, GetPublicLobbies, GetLobbySnapshot, StartLobby and CancelStart. The client side of this protocol is absent.

No MatchPlace client request/notification remote contract is implemented.

## 2. Proposed client composition

Keep the server authoritative. The client owns presentation, input intent, local interpolation and accessibility settings only.

Proposed client modules:
- AfterlifeClientBootstrap: bounded initialization and controller composition.
- ClientRemoteGateway: schema-bounded request/notification adapter and correlation IDs.
- ClientStateStore: latest sanitized server snapshots and revision checks.
- ScreenRouter: state-driven screen transitions and modal ownership.
- LobbyController: lobby list, privacy, membership, host controls, map vote and readiness.
- TransferController: StartPending, TransferPending, reconnect/recovery messaging.
- RoleRevealController: role reveal and map/threat introduction.
- MatchHudController: phase, clock, threat warnings, survivor state and team status.
- ObjectiveBoardController: objective graph, dependencies, progress and contributor count.
- InventoryController: safe item snapshots, weight/slot/capacity and item use intent.
- CraftingController: recipes, station requirements, ingredients and pending commit status.
- ShelterPlacementController: local placement preview and server reservation/commit feedback.
- ThreatController: role-specific ability selection, cooldown, resource, telegraph and counterplay.
- ResultsController: immutable result recap, individual outcome, reward pending/applied and return state.
- InputController: InputContext/InputAction/InputBinding and PreferredInput adaptation.
- CameraController: role-aware camera, spectator/recovery and reduced-shake settings.
- AudioController: spatial audio mix, warning priority, subtitles/captions and low-effects mode.
- AnimationController: presentation-only animation triggers driven by server-confirmed state.
- AccessibilityController: text scale, contrast, color-safe indicators, captions, reduced motion/flashes and interaction assistance.

The exact folder placement and Rojo mappings remain a future source layout decision. Do not add client files or project mappings during this design-only phase.

## 3. Screen and state flow

### Lobby
- Loading/profile status.
- Public lobby browser and private invite entry.
- Create/join/leave lobby.
- Host settings and member list.
- Map vote with remaining time and current vote snapshot.
- Ready state, role/map premise and start eligibility.
- Error states for profile loading, rate limit, stale revision, lobby full, invitation required and start/transfer pending.

### Transfer and MatchPlace admission
- Start accepted is distinct from transfer complete.
- Show durable stages: StartPending, TransferPending, Arriving, ProfileLoading, PreparingMatch, Ready.
- Never show a false success because the lobby request returned Success=true with a pending reason.
- On recovery, show safe next action and do not encourage repeated start/teleport requests.

### Role reveal and preparation
- Threat role or survivor role reveal.
- Map premise, objective summary and controls.
- Preparation countdown and team status.
- Tutorial prompts that do not block movement or required actions.

### Active match
- Phase and remaining time.
- Objective board with Locked/Available/InProgress/Completed/Failed states and prerequisite explanation.
- Team contribution count, not an inaccurate “players working simultaneously” label.
- Inventory, crafting station and shelter interactions.
- Threat warning/telegraph and accessible counterplay cues.
- Individual health/participant state only when confirmed by server.
- Escape readiness indicator separated from personal escape completion.

### Results and return
- Team result and individual result shown separately.
- Contribution breakdown derived from immutable result.
- Reward status: Pending, Applied or RecoveryRequired.
- Per-player return status.
- No false “reward received” or “returned” state before server confirmation.

### Recovery
- Rejoin/transfer uncertainty, profile persistence pending, result pending and return pending have distinct UI states.
- Display a safe retry action only when the server explicitly authorizes it.
- Preserve the match/result correlation ID without exposing StartToken, LeaseToken or private profile data.

## 4. Client/server protocol

### Existing lobby protocol

The client sends only the action and the exact allowed fields already enforced by WaitingRoomServer. Server response remains Success, Snapshot and Reason. Notifications are sanitized snapshots keyed by change type and revision.

Client obligations:
- do not send unknown fields;
- disable repeated action buttons while a request is pending;
- retain the same request correlation for retry where the server supports idempotency;
- reject stale snapshots by revision;
- never infer host/role/permission from local UI alone;
- show RateLimited, ProfileLoading and TransferPending explicitly.

Long-running start/transfer actions should be reviewed for an asynchronous request/acknowledgement protocol if RemoteFunction latency becomes a UX problem. Do not add a second competing lobby remote before that migration is designed.

### MatchPlace protocol still required

A server-owned MatchRequest/MatchNotification protocol is needed for bounded intents such as objective interaction, item use, crafting, placement, repair, threat ability request, revive and extraction. Each action needs:
- action name and schema version;
- bounded payload size and types;
- client correlation ID only;
- server-derived operation/effect ID;
- stable status/reason;
- MatchId, phase revision and relevant domain revision;
- rate limit and permission validation.

World interactions must never trust client distance, line of sight, progress amount, target, damage, item ownership, placement transform or success. Roblox warns that ProximityPrompt and similar interaction events can be triggered by exploiters outside their intended range; validate on the server.

## 5. Cross-platform input

Use Roblox's Input Action System as the primary abstraction:
- InputContext groups actions by UI/gameplay/threat/placement context.
- InputAction represents semantic actions such as Interact, UseItem, OpenObjectives, Sprint, PlaceStructure, Cancel and ThreatAbility.
- InputBinding maps keyboard, mouse, gamepad and touch to the same semantic action.
- PreferredInput changes dynamically; UI hints and touch controls must update when a player switches devices.

Do not build separate gameplay logic for every hardware input. Keep one semantic action path and multiple bindings.

Recommended baseline:
- Keyboard/mouse: familiar movement/camera, clear key hints and remappable non-reserved actions.
- Gamepad: full focus navigation, predictable accept/cancel, thumbstick camera and no tiny precision-only targets.
- Touch: large reachable controls, safe-area awareness, no required multi-finger chord, adjustable interaction hold and clear camera/placement gestures.
- Device orientation and window size may change during a session; layouts must adapt dynamically.

## 6. Accessibility requirements

- Text scaling and readable minimum sizes; never put critical information only in tiny secondary labels.
- Strong foreground/background contrast; never use color alone to distinguish team, objective or danger state.
- Redundant state cues: icon, text, shape and sound where appropriate.
- Captions/subtitles for important audio warnings and directional threat cues.
- Adjustable camera shake, motion intensity and flashing/rapid visual effects.
- Avoid strobing as a threat telegraph; provide low-effects equivalents.
- Audio cues have a visual counterpart; visual cues have a text/icon equivalent where critical.
- Hold duration and repeated input demands must be configurable where possible.
- Gamepad focus order and visible focus state across every screen.
- Touch targets and interaction controls remain usable across aspect ratios and safe areas.
- Do not require voice chat for objective contribution, rescue, pings or coordination.

## 7. Camera, audio and animation

Camera:
- Default third-person camera remains predictable.
- Role-specific camera differences must not create unfair information.
- Threat camera feedback is presentation only and cannot modify server movement/target validation.
- Reduced shake and reduced motion must preserve the same gameplay information.

Audio:
- Prioritize threat warning, objective confirmation, injury/escape and team communication cues.
- Use spatial audio for direction only when a matching accessible visual cue exists.
- Provide captions for critical warning events.
- Mix threat and ambience without masking interaction confirmations or accessibility cues.

Animation:
- Animation is not proof of gameplay success.
- Server confirms damage, revive, objective completion, placement, repair, escape and reward state before the client presents terminal success.
- Animation marker timing may drive cosmetic presentation, not authoritative item consumption or combat resolution.

## 8. Streaming and replication

Roblox instance streaming can improve join time and memory/performance, but streamed Workspace descendants may not exist on the client when a script expects them. Keep shared schemas and small UI definitions in ReplicatedStorage; large map/audio/model assets should not be replicated at join unless required.

Client world markers are visual hints, not authority. Server-owned map context and marker IDs remain authoritative. UI must tolerate a marker/instance streaming out and recover from a fresh safe snapshot.

Do not replicate:
- raw profile data or lease/session tokens;
- hidden threat/survivor position data;
- server-only map templates and objective definitions;
- private transfer credentials;
- internal operation ledgers.

## 9. Roblox platform evidence

- Roblox Input Action System provides semantic InputContext, InputAction and InputBinding across keyboard, gamepad and touch: https://create.roblox.com/docs/input
- PreferredInput detects the primary input type and should drive adaptive hints/layout: https://create.roblox.com/docs/reference/engine/classes/UserInputService
- Gamepad conventions and haptics: https://create.roblox.com/docs/input/gamepad
- Mobile input and touch-specific considerations: https://create.roblox.com/docs/input/mobile
- Accessibility guidance covers text size and color contrast: https://create.roblox.com/docs/production/publishing/accessibility
- Adaptive design guidance covers fluid input, responsive layout, dynamic sizing and legibility: https://create.roblox.com/docs/production/publishing/adaptive-design
- Instance streaming dynamically loads/unloads Workspace content and requires scripts to tolerate absent client instances: https://create.roblox.com/docs/workspace/streaming
- Client-server security requires validation of remote and client-triggered interactions: https://create.roblox.com/docs/scripting/security/client-server-boundary

## 10. Future ideas

- One shared semantic action map with role-specific action contexts.
- Objective ping wheel with no voice dependency.
- Contextual “what can I do now?” beginner helper.
- Results timeline that explains team and individual outcome separately.
- Accessibility preset profiles and per-setting controls.
- Threat cue captions and directional indicators.
- Mobile one-thumb quick action layout with optional two-thumb advanced layout.
- Controller vibration for telegraph/confirmation with haptic intensity control.
- Client state diagnostics for stale snapshots and reconnect recovery, with no private data exposure.

## 11. Owner decisions

- Camera perspective and allowed role-specific camera differences.
- Whether downed/revive actions appear in V1.
- Final control bindings and remapping scope.
- Voice chat and social communication defaults.
- Accessibility defaults and supported settings.
- Mobile HUD layout and orientation support.
- Animation style, audio intensity and low-effects mode.
- Exact client/shared Rojo project mapping and remote protocol.

## 12. Status truth

- [x] Current server-only Rojo mappings inspected.
- [x] Existing lobby remote contract inspected.
- [x] Client/shared source absence confirmed.
- [x] Screen/state flow and client controller graph designed.
- [x] Cross-platform Input Action System and accessibility requirements researched.
- [x] Streaming and server authority constraints documented.
- [ ] Client/shared modules authored (not authorized in this phase).
- [ ] MatchPlace remote protocol approved.
- [ ] Art/audio/animation assets authored.
- [ ] Testing/verification (explicitly prohibited).
- [ ] Operational V1.

No source implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
