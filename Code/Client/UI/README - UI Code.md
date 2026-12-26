# Client UI Code Index

**Scope:** Presentation-only client interface prototypes.

## Planned structure

- `Theme.lua` — shared color, type, spacing, motion and touch-target tokens.
- `Components.lua` — reusable panels, labels, buttons, status and layout primitives.
- `Screens/` — one file per screen/flow.
- `ScreenRouter.lua` — navigation and screen lifecycle.
- `ViewModels/` — normalized presentation models derived from confirmed server state.

## Existing prototype intent

The UI foundation and lobby screen are presentation-only. They must not invent party, queue, map-vote, inventory, objective, combat, or match status. Keep all data fed from explicit view models and approved remote contracts.

Related: [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]] · [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] · [[AFTERLIFE - Creative Production & Code Index]].
