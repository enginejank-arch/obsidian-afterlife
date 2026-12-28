# Ruined Season — Client Experience Architecture and Accessibility Handoff

**Date:** 2026-12-26  
**Status:** Design-only; client source remains absent from the reviewed repository.

Proposed client modules:
- ClientBootstrap, ScreenRouter, SnapshotStore, RemoteIntentGateway, InputRouter.
- LobbyUI, RoleRevealController, MatchHUD, ObjectiveBoard.
- InventoryUI, CraftingUI, ShelterPlacementUI, ThreatControllerUI.
- CameraController, AudioController, AnimationStateController, AccessibilitySettings.
- ResultsUI and TelemetryClient.

Core principles:
- Server owns all gameplay truth; client submits bounded intent.
- All UI uses safe revisioned snapshots bound to MatchId/MapVersion/PhaseRevision.
- Keyboard/mouse, gamepad and touch support the same semantic actions.
- No mandatory voice chat.
- Objective and threat cues have visual/audio equivalents.
- Camera shake, reduced motion, captions, high contrast, text scaling and independent audio levels are first-class.
- Pending transaction states are visibly different from definitive rejection.
- Results and rewards distinguish Earned, Saving, Applied and Pending recovery.

Source companion: [Research/60 — Client Experience Architecture and Accessibility Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/60%20-%20AFTERLIFE%20Client%20Experience%20Architecture%20and%20Accessibility%20Design.md).

No client source implementation, tests, Studio/runtime execution, publishing or deployment occurred.


---

## Current source and platform re-audit — 2026-12-26

Direct source review confirms both Rojo mappings are server-only. No src/client or src/shared source tree exists. WaitingRoomServer creates only LobbyRequest (RemoteFunction) and LobbyNotification (RemoteEvent); no MatchPlace client protocol or client controllers are present.

The client design is updated to use Roblox's Input Action System (InputContext/InputAction/InputBinding) and PreferredInput rather than building separate input logic for each device. Mobile, gamepad, keyboard/mouse, dynamic orientation, text scale, contrast, captions, reduced motion, low-effects presentation and non-color-only state cues are now explicit requirements.

Source Research/71 includes the current client module graph, screen flows, lobby remote compatibility, MatchPlace remote requirements, streaming constraints and official Creator Hub evidence. No client code or project mapping was added.


---

## Match remote protocol and screen architecture — Research/92 — 2026-12-26

Source Design/Client drafts define the ClientBootstrap/controller graph and MatchIntent/MatchSnapshot/MatchNotification protocol. Client requests are bounded intents; server derives identity, role, phase, map version, range/LOS, cost, progress, damage and success. Pending operations reuse the same OperationId. Existing LobbyRequest/LobbyNotification remain compatible until approved migration.

Use InputContext/InputAction/InputBinding and PreferredInput for keyboard/mouse, gamepad and touch parity. Accessibility includes text/UI scale, contrast, captions, visual equivalents, reduced motion/shake, low-effects mode, independent audio, focus navigation and no mandatory voice chat. No src/client/src/shared or MatchPlace remotes exist in source.


---

## Screen-by-screen server state and asset production brief — Research/95 — 2026-12-26

Research/95 adds 17 screen specifications with server snapshot dependencies and failure states: Lobby, Match Loading, Role Reveal, Active HUD, Objective Board, Inventory, Crafting, Shelter Placement, Threat Ability Controls, Pings, Downed/Revive (conditional), Final Objective/Extraction, Results, Reward Delivery, Return, Recovery Overlay and Settings/Accessibility.

The brief distinguishes extraction readiness from individual escape and PlanDurable from Applied. Every action has one server intent route and stable OperationId. Asset production includes visual state icons, critical audio cues with captions/visual equivalents, reduced-motion animation, camera alternatives and localization keys. No client source/assets created.


---

## Roblox chat, content maturity and player safety — Research/97 — 2026-12-26

V1 recommendation: native TextChatService for all player-to-player chat; no custom radio text, DMs, editable signs or rapid back-and-forth communication. Fixed server-validated pings provide voice-independent cooperation. Preserve Roblox block/report/mute controls. Any future editable text must use TextService filtering and at least one-minute per-player rate limit, with no replies.

Complete Content Ratings Questionnaire only after final assets/content exist. Horror remains atmospheric with no required strobing/headphones and accessible cue equivalents. See Design/Client/CommunicationAndSafety.md. No implementation exists.


---

## Platform reliability research update — 27 December 2026

See [[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]].

Implementation additions:
- Input Action System + PreferredInput centralization; explicit GuiService focus graph and restoration.
- ScreenInsets/safe-area and topbar-inset-aware responsive layouts; phone portrait/landscape, text-size constraints and ReducedMotionEnabled.
- Stable UI trees, bounded/virtualized lists, lazy preview loading and measured baseline-mobile performance.
- Strict server validation and revision/EventId reconciliation; preserve RequestId versus OperationId.
- Receipt concurrency/replay is a durable persistence problem, not a UI callback problem.
- Paid-item trading requires per-participant PolicyService checks and fail-closed behavior.
- Trade must use reservations and a durable TransferId coordinator; server deadline governs the five-second countdown and uncertain outcomes remain pending/recoverable.
- Death-loss must resolve from authoritative reservation state; disconnect is not death.

The game repo main branch still has server-only Rojo mappings; client/shared source creation is a separately gated implementation task.


## Studio automation and persistence research — 27 December 2026

See [[Research/2026-12-27 Ruined Season Studio Automation Persistence and Adversarial QA Research]].

The UI test plan now requires TestService state/integration suites, StudioTestService multi-client flows, StudioDeviceSimulatorService and VirtualInput device/input regression, plus physical-device verification. DataStore unknown outcomes must remain pending and reconcile by durable mutation ID; retry order is serialized per profile. MemoryStore is ephemeral and cannot own inventory or transfer truth. Physical shop prompts and other world interactions require server-resolved target, distance, LOS and phase validation. Parallel Luau must not split transaction authority.


## Client protocol, rendering and production observability — 27 December 2026

See [[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]].

The production client must preserve the legacy lobby wire contract until a migration is approved, isolate yielding remotes from input/render callbacks, represent transport timeouts as uncertain outcomes, version independent collections, patch stable UI trees rather than rebuild them, and resolve map world objects through stream-aware stable IDs. Client replication must be audited for confidentiality. Network-simulated Studio tests and Roblox production Observability are separate QA evidence categories.


## Camera, animation, audio, loading and localization research — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

The presentation stack now requires one camera owner with respawn/replacement recovery, Animator-correct replication and cached tracks, server-authorized semantic animation triggers, modern Audio API graph ownership or an explicit legacy exception, deterministic cue mixing, caption/visual parity, threat-information privacy, staged ContentProvider loading and asynchronous localization fallback. R22–R27 define the corresponding Codex gates. The current AudioController remains a non-runtime prototype with static blockers.
