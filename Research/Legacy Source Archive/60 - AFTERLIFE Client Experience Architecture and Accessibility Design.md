# AFTERLIFE — Client Experience Architecture and Accessibility Design

**Date:** 2026-12-26  
**Status:** Proposed client architecture; no client source is currently tracked.  
**Boundary:** Design only; no implementation, tests, Studio/runtime execution, publishing or deployment.

## 1. Client architecture principles

1. Server owns gameplay truth; client owns presentation, local input and reversible visual prediction only.
2. Client requests intent; server validates, commits and returns a revisioned result.
3. UI renders safe snapshots, never internal service tables or hidden role/position data.
4. Every client-visible state is bound to MatchId, MapVersion, PhaseRevision and the owning domain revision.
5. Streaming may remove and restore Workspace instances. Persistent client UI identity uses stable server-owned IDs, not long-lived Instance references.
6. Keyboard/mouse, gamepad and touch are first-class input modes; no core action requires voice chat.
7. Accessibility settings cannot remove critical gameplay information.

## 2. Proposed client module graph

- ClientBootstrap: validates place context, builds one client composition root and binds cleanup.
- ScreenRouter: lobby, loading, role reveal, match, results, reconnect/recovery.
- SnapshotStore: immutable safe snapshots keyed by MatchId/domain/revision.
- RemoteIntentGateway: typed, bounded request surface; no arbitrary Instance paths.
- InputRouter: action map across keyboard/mouse, gamepad and touch.
- LobbyUI: party, readiness, map vote/selection and invitation states.
- RoleRevealController: role-specific reveal, loadout and tutorial.
- MatchHUD: phase, timer, health/status, team needs and threat telegraphs.
- ObjectiveBoard: prerequisite graph, parallel objectives, optional tasks and progress.
- InventoryUI: items, weight, quick slots, transfer confirmation and status.
- CraftingUI: recipe preview, station requirement, inputs/outputs and commit state.
- ShelterPlacementUI: placement ghost, region/collision/exclusion feedback and server result.
- ThreatControllerUI: DisasterController/Warden controls, cooldowns, telegraph and resource budget.
- CameraController: survivor/threat/spectator camera policies and accessibility.
- AudioController: ambience, threat cues, spatial direction, subtitles/captions and dynamic range.
- AnimationStateController: presentation states synchronized to authoritative gameplay state.
- AccessibilitySettings: text scale, contrast, color-independent states, reduced motion/shake, audio mix and input alternatives.
- ResultsUI: public/participant-safe result, earned/saving/applied reward states and return status.
- TelemetryClient: privacy-safe presentation/interaction events only; no client-authored authoritative analytics.

## 3. Screen and lifecycle flow

### Waiting Room
- Party roster, ready state, map selection and match rules.
- Clear states for searching, reserved server preparation, transfer pending, transfer failed and reconnect.
- Never show reserved server IDs, access codes or StartToken values.

### Match loading
- Show map-specific tutorial cards while server admission/profile/map readiness resolves.
- Loading UI must distinguish transfer arrival from gameplay-ready; do not imply the match has started before MatchRuntimeService reports Ready.

### Role reveal
- Reveal only after server role assignment is finalized.
- Warden and DisasterController receive map-specific controls/tutorial.
- Survivor onboarding highlights objective dependencies, team signals and basic resource/craft/shelter loop.
- Avoid showing hidden assignments or threat information to other clients.

### Active match
- Phase and timer are revisioned.
- Objective board shows prerequisite, active, completed and optional states.
- Team communication uses voice-independent pings: Need help, Objective ready, Route unsafe, Resource found, Threat nearby, Regroup.
- Threat warning UI provides consistent danger type, affected region and response window.
- Inventory/crafting/shelter operations show Pending separately from Rejected; never invite a second request with a new ID while the original is uncertain.

### Results and return
- Show match result only from finalized result snapshot.
- Reward states: Earned, Saving, Applied, Pending recovery; never display QueuedDurably as balance Applied.
- Return UI tracks each player's own return state and safe fallback; do not expose another player's private transfer credentials.

## 4. Input and interaction architecture

InputRouter maps semantic actions to device-specific bindings. UI never owns gameplay authority.

Core actions:
- Interact / Hold Interact
- Ping / Ping Wheel
- Sprint / Crouch / Hide
- Use Quick Slot
- Open Objective Board / Inventory / Crafting
- Place / Rotate / Confirm / Cancel Structure
- Threat Ability 1..N
- Camera Recenter / Spectator Cycle where permitted

Rules:
- One semantic action can have keyboard, gamepad and touch bindings.
- Remapping is a design requirement; avoid hard-coded key-only instructions.
- Touch targets need generous spacing and avoid edge conflicts with Roblox system controls.
- Long-hold UI is not proof of a valid hold; server checks elapsed time, distance, phase and player state.
- Placement ghost is client prediction only; server returns accepted transform or rejection reason.
- Do not require precise cursor aim for essential mobile interactions.

## 5. HUD information hierarchy

Persistent:
- Current phase and time remaining.
- Player role and immediate state.
- Objective status / team task.
- Contextual interaction prompt.
- Threat warning when actionable.

Contextual:
- Inventory weight and quick slots.
- Crafting station and recipe status.
- Shelter placement legality.
- Threat cooldown/resource.
- Rescue/escape eligibility.

Transient:
- Objective unlocked/completed.
- Resource collected.
- Craft/placement transaction result.
- Team ping.
- Threat telegraph and counterplay cue.

Do not flood the screen with every resource node, objective detail or ability statistic simultaneously. Progressive disclosure and configurable HUD scale are required.

## 6. Camera, audio and animation

### Camera
- Survivor camera prioritizes navigation and threat readability.
- Warden camera prioritizes movement/hunt awareness while preserving attack tell visibility.
- No mandatory camera shake; intensity control and reduced-motion mode.
- Avoid camera motion that obscures objective or danger cues.
- Spectator camera must not reveal hidden positions or role information beyond the approved audience policy.

### Audio
- Each hazard/ability has a distinct sound grammar for wind-up, active state and recovery.
- Critical directional cues have a visual/caption equivalent.
- Separate ambience, music, effects, voice and UI levels.
- Reduced sudden-peak setting; preserve warning distinction without relying on loudness.
- Avoid using audio-only clues for mandatory progress.

### Animation
- Gameplay state is server-authoritative; client animation is presentation.
- Animation state transitions must not grant invulnerability, movement or hitbox advantage.
- Role cosmetics preserve silhouette and attack readability.
- Interruptible interaction animations must cancel safely when the server rejects or player state changes.

## 7. Accessibility and device parity

Required options:
- Text scale and UI scale.
- High contrast / color-independent status shapes and labels.
- Reduced motion and camera shake.
- Independent audio levels and dynamic-range reduction.
- Captions/subtitles for critical threat cues.
- Directional cue visualization.
- Hold/toggle alternatives where the mechanic permits.
- Touch-friendly interaction and placement.
- Avoid mandatory voice chat, rapid repeated taps or color-only puzzles.

Device parity means equal access to critical information and core actions, not identical control precision.

## 8. Client-server contract requirements

Every intent request includes bounded fields: MatchId, action ID, stable request nonce and only the minimum target identifier needed. Server derives UserId from Player, role, progress, cost, target validation and result.

Responses include:
- stable status/reason;
- operation ID correlation;
- safe snapshot;
- domain revision;
- retry/reconciliation instruction.

Do not return arbitrary Instances, DataStore errors, profile contents, hidden survivor positions or reserved-server credentials.

Roblox security guidance: https://create.roblox.com/docs/scripting/security/client-server-boundary

## 9. Future ideas

- Context-aware ping wheel that changes options by objective/region.
- Objective route preview with no hidden threat location leakage.
- Colorblind-safe warning patterns and threat cue caption dictionary.
- Mobile simplified shelter placement with precision mode.
- Player-configurable HUD presets.
- Role-specific practice room with non-damaging tutorial telegraphs.
- Post-match contribution timeline with opt-in share card.
- Creator clip mode that respects hidden-role privacy.

## 10. Status

No client source tree is currently tracked in the reviewed repository. This document defines a proposed architecture and UI behavior only. No implementation, tests, Studio/runtime execution, publishing or deployment occurred.
