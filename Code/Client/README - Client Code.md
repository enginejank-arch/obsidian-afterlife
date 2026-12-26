# Client Code Index

**Scope:** Presentation-side prototypes. The server remains authoritative for gameplay, inventory, objectives, combat, match state, rewards and player progression.

## Subsystems

- [[Code/Client/UI/README - UI Code]] — themes, reusable components, screen compositions and routing.
- [[Code/Client/HUD/README - HUD Code]] — reserved for HUD widgets, controllers and view models.
- [[Code/Client/Animation/README - Client Animation Code]] — reserved for presentation-side animation adapters.
- [[Code/Client/HUD/README - HUD Code]] — HUD presentation and view-model adapters.
- [[Code/Client/Animation/README - Client Animation Code]] — state-to-animation presentation adapters.

## Rules

- Render only confirmed server-owned state; do not infer hidden threat location or authoritative gameplay outcomes.
- Keep keyboard, gamepad, touch, accessibility, safe-area and reduced-motion considerations in the relevant screen/HUD specification.
- UI callbacks express presentation intent; server-side validation and transaction ownership remain elsewhere.
- Code in this folder is vault-side until explicitly promoted to the game source repository.
