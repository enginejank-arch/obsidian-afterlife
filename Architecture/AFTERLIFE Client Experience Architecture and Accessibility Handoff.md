# AFTERLIFE — Client Experience Architecture and Accessibility Handoff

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
