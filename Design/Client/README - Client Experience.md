# Client Experience Design Index — Project 001

**Scope:** Project 001 UI, HUD, interaction, navigation, input, accessibility and presentation behavior. These concepts are not automatically shared UI standards for future games.

## Canonical specifications
- [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]] — Project 001 UI grammar and screen concepts.
- [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] — core HUD system and first screen concepts.
- [[Design/Client/AFTERLIFE HUD Screen Concepts Expansion]] — additional screen states and HUD patterns.
- [[Design/Client/AFTERLIFE HUD Concepts - Field Intelligence and Moment-to-Moment Clarity]]
- [[Design/Client/AFTERLIFE HUD Concepts - Tactical Readability and Team Flow]]
- [[Design/Client/AFTERLIFE HUD Concepts - Spatial Awareness and Decision Support]]
- [[Design/Client/AFTERLIFE HUD Concepts - Survival Rhythm and Environmental Feedback]]
- [[Design/Client/AFTERLIFE HUD Concepts - Inventory and Interaction Clarity]]
- [[Design/Client/AFTERLIFE HUD Concepts - Match Closure and Session Continuity]]
- [[Code/Client/README - Client Code]] — vault-side client prototypes.
- [[Design/Client/Implementation/AFTERLIFEClientUI/README]] — historical source-pack handoff and data-contract boundary.

## Filing sections
- `Design/Client/Systems/` — UI grammar, navigation, state and layout.
- `Design/Client/Screens/` — screen-level specifications.
- `Design/Client/HUD/` — in-match HUD, threat, objective and team presentation.
- `Design/Client/Input/` — touch/gamepad/keyboard and remapping.
- `Design/Client/Accessibility/` — text scaling, captions, contrast, reduced motion/audio and focus.
- `Design/Client/Implementation/` — historical handoff notes; canonical committed source is in the Project 001 source repository.

## Authority rules
Screens display confirmed state; they do not create gameplay authority. Every critical signal must be available without audio alone. Respect server snapshot revisions, safe areas, platform input semantics and stale/unknown states. A concept or screen draft is not a tested UI.

Portfolio-wide reusable UI/input/accessibility rules belong in [[Shared Systems/README - Shared Systems Registry]] only after deliberate promotion and compatibility review.
