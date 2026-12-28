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

## Source-tree truth correction and MatchPlace remote/client audit — 2026-12-27

The earlier note that both Rojo mappings were server-only and that no `src/client` existed is superseded by a current branch audit of `enginejank-arch/Afterlife/codex/rs-enforce-five-map-runtime-readiness`.

- Lobby `default.project.json` maps `src/client`; the directory currently contains only `ShopController.client.lua`.
- MatchPlace `match.project.json` maps only server services and `MatchPlaceBootstrap.server.lua`; no StarterPlayerScripts/client/shared mapping is present.
- `src/shared` is absent on that branch.
- WaitingRoomServer creates LobbyRequest and LobbyNotification only. MatchIntent, MatchSnapshot, MatchNotification and MatchStatus requests remain proposed, not source remotes.
- No MatchPlace ClientBootstrap, MatchHUD, ObjectiveBoard, Threat controls, role reveal, inventory/crafting/shelter controllers, results/reward/return UI or InputRouter exist in reviewed source.

The correct status is: **limited lobby client source exists; the MatchPlace client experience remains design-only**. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]] and [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]].

The current implementation branch contains server-side queue admission primitives but not a composed global matchmaker/dispatch worker. Do not present queue tickets or lobby notifications as proof that a match is allocated or that the Match HUD can safely activate.

No client source, match remotes, visual assets or runtime tests were created by this audit.
