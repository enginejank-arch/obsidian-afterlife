# Client UI Code Index

**Scope:** Presentation-only client interface prototypes stored in the vault. Not integrated into game source.

## Shared foundation
- [[Code/Client/UI/Theme.lua]] — color, typography, spacing, motion and touch-target tokens.
- [[Code/Client/UI/Components.lua]] — reusable panels, labels, buttons, status and layout primitives.
- [[Code/Client/UI/ScreenRouter.lua]] — screen composition/router.

## Screens
- [[Code/Client/UI/Screens/LobbyScreen.lua]] — party/queue and field briefing.
- [[Code/Client/UI/Screens/RoleRevealScreen.lua]] — confirmed role reveal.
- [[Code/Client/UI/Screens/MatchHUD.lua]] — match HUD composition.
- [[Code/Client/UI/Screens/ObjectiveBoard.lua]] — objective facts and state list.
- [[Code/Client/UI/Screens/InventoryScreen.lua]] — inventory presentation from supplied state.

## Rules
- Screens accept normalized view models; they do not invent party, queue, map-vote, inventory, objective, combat, or match status.
- Render only confirmed server-owned state; do not infer hidden threat location or authoritative gameplay outcomes.
- Keep keyboard, gamepad, touch, accessibility, safe-area, text scaling and reduced-motion considerations in the relevant screen/HUD specification.
- UI callbacks express presentation intent; server-side validation and transaction ownership remain elsewhere.
- This code is vault-side until explicitly promoted to the separate game source repository.

Related: [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]] · [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] · [[AFTERLIFE - Creative Production & Code Index]].
