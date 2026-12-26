# Client Experience Design Index

**Scope:** UI, HUD, interaction, navigation, input, accessibility and presentation behavior.

## Canonical specifications
- [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]] — global UI grammar and screen concepts.
- [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] — core HUD system and first screen concepts.
- [[Design/Client/AFTERLIFE HUD Screen Concepts Expansion]] — additional screen states and HUD patterns.
- [[Design/Client/AFTERLIFE HUD Concepts - Field Intelligence and Moment-to-Moment Clarity]]
- [[Design/Client/AFTERLIFE HUD Concepts - Tactical Readability and Team Flow]]
- [[Design/Client/AFTERLIFE HUD Concepts - Spatial Awareness and Decision Support]]
- [[Design/Client/AFTERLIFE HUD Concepts - Survival Rhythm and Environmental Feedback]]
- [[Design/Client/AFTERLIFE HUD Concepts - Inventory and Interaction Clarity]]
- [[Design/Client/AFTERLIFE HUD Concepts - Match Closure and Session Continuity]]
- [[Code/Client/README - Client Code]] — canonical vault-side client code.
- [[Design/Client/Implementation/AFTERLIFEClientUI/README]] — initial source-pack handoff and data-contract boundary.

## Filing sections
- `Design/Client/Systems/` — shared UI grammar, navigation, state and layout.
- `Design/Client/Screens/` — screen-level specifications.
- `Design/Client/HUD/` — in-match HUD, threat, objective and team presentation.
- `Design/Client/Input/` — touch/gamepad/keyboard and remapping.
- `Design/Client/Accessibility/` — text scaling, captions, contrast, reduced motion/audio and focus.
- `Design/Client/Implementation/` — historical handoff notes only; canonical code lives under `Code/Client/`.

## Authority rules
Screens display confirmed state; they do not create gameplay authority. Every critical signal must be available without audio alone. Respect server snapshot revisions, safe areas, platform input semantics and stale/unknown states. A concept or screen draft is not a tested UI.
