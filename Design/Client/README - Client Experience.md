# Ruined Season — Client Experience Index

**Scope:** Ruined Season UI, HUD, interaction, navigation, input, accessibility and presentation behavior. These are game-specific designs, not shared UI standards for future games.

## Canonical authority map
- [[Design/Client/Ruined Season Client Experience Authority and Screen-State Map]] — scope and lifecycle of UI/HUD documents, remote contracts and implementation handoffs.

## Canonical specifications
- [[Design/Client/Ruined Season UI Design System and Screen Concepts]] — UI grammar and screen concepts.
- [[Design/Client/Ruined Season HUD Design System and Screen Concepts]] — core in-match HUD system and six foundational HUD concepts.
- [[Design/Client/Ruined Season HUD Screen Concepts Expansion]] — extends the HUD state set with lobby, loading, downed, spectator, settings and failure/recovery screens.
- [[Design/Client/Ruined Season Complete UI and HUD Production Specification]] — consolidated screen-by-screen production contract and Codex implementation sequence for every lobby, match, economy, social, results and accessibility screen.
- [[Production/Codex Start Prompt - Complete Ruined Season UI and HUD]] — paste-ready Codex execution prompt requiring Studio MCP reconnaissance, phased implementation and evidence.

- [[Design/Client/Ruined Season HUD Concepts - Field Intelligence and Moment-to-Moment Clarity]]
- [[Design/Client/Ruined Season HUD Concepts - Tactical Readability and Team Flow]]
- [[Design/Client/Ruined Season HUD Concepts - Spatial Awareness and Decision Support]]
- [[Design/Client/Ruined Season HUD Concepts - Survival Rhythm and Environmental Feedback]]
- [[Design/Client/Ruined Season HUD Concepts - Inventory and Interaction Clarity]]
- [[Design/Client/Ruined Season HUD Concepts - Match Closure and Session Continuity]]
- [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]]
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]
- [[Code/Client/README - Client Code]] — executable source lives in [[Games/Project 001 - Ruined Season/Source Code/README]].
- [[Design/Client/Implementation/AFTERLIFEClientUI/README]] — historical source-pack handoff and data-contract boundary.

## Supporting / historical design
- [[Design/HUD System Design]] — earlier broad HUD design proposal retained for provenance; the newer Client UI/HUD systems and their state map are the current design route.
- The six focused HUD concept notes below are supporting detail, not separate competing HUD systems.

## Logical filing taxonomy

Recommended categories for future documents, not a claim that matching subfolders already exist: systems and state grammar; screen specifications; in-match HUD; input/platform behavior; accessibility; implementation handoffs.

## Authority and safety rules

Screens display confirmed state; they do not create gameplay authority. Every critical signal must be available without audio alone. Respect server snapshot revisions, safe areas, platform input semantics and stale/unknown states. A concept or screen draft is not a tested UI.

Portfolio-wide reusable UI/input/accessibility rules belong in [[Shared Systems/README - Shared Systems Registry]] only after deliberate promotion, versioning and compatibility review.

Related: [[Development Intelligence/Creative Production and Code Index]] · [[API Contracts/README - API Contracts]] · [[Shared Systems/README - Shared Systems Registry]]


## Legacy AFTERLIFE path compatibility

The following ten direct-child files are compatibility stubs, not additional active UI/HUD specifications. They are intentionally retained for old links and route to the Ruined Season records:

| Legacy path | Canonical destination |
|---|---|
| `AFTERLIFE Client Experience Authority and Screen-State Map` | [[Design/Client/Ruined Season Client Experience Authority and Screen-State Map]] |
| `AFTERLIFE HUD Concepts - Field Intelligence and Moment-to-Moment Clarity` | [[Design/Client/Ruined Season HUD Concepts - Field Intelligence and Moment-to-Moment Clarity]] |
| `AFTERLIFE HUD Concepts - Inventory and Interaction Clarity` | [[Design/Client/Ruined Season HUD Concepts - Inventory and Interaction Clarity]] |
| `AFTERLIFE HUD Concepts - Match Closure and Session Continuity` | [[Design/Client/Ruined Season HUD Concepts - Match Closure and Session Continuity]] |
| `AFTERLIFE HUD Concepts - Spatial Awareness and Decision Support` | [[Design/Client/Ruined Season HUD Concepts - Spatial Awareness and Decision Support]] |
| `AFTERLIFE HUD Concepts - Survival Rhythm and Environmental Feedback` | [[Design/Client/Ruined Season HUD Concepts - Survival Rhythm and Environmental Feedback]] |
| `AFTERLIFE HUD Concepts - Tactical Readability and Team Flow` | [[Design/Client/Ruined Season HUD Concepts - Tactical Readability and Team Flow]] |
| `AFTERLIFE HUD Design System and Screen Concepts` | [[Design/Client/Ruined Season HUD Design System and Screen Concepts]] |
| `AFTERLIFE HUD Screen Concepts Expansion` | [[Design/Client/Ruined Season HUD Screen Concepts Expansion]] |
| `AFTERLIFE UI Design System and Screen Concepts` | [[Design/Client/Ruined Season UI Design System and Screen Concepts]] |

Do not delete these aliases until inbound links, embeds, external references and live-vault dependencies are checked. Edit the Ruined Season destination records, not the stubs.


## Current research and production handoff

- [[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]] — current Roblox platform/API research, source reconciliation, AI-assisted failure-mode register and mandatory R1–R10 gates.


Additional technical research for implementation and Codex:
- [[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]] — R1–R10, remote protocol, UI input/accessibility and transaction reliability.
- [[Research/2026-12-27 Ruined Season Studio Automation Persistence and Adversarial QA Research]] — R11–R16, Studio automation, persistence recovery and adversarial QA.
- [[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]] — R17–R21, request lifecycle, incremental rendering, streaming, confidentiality, latency and Observability.
- [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]] — R22–R27, camera lifecycle, animation authority, modern audio, cross-modal cues, staged loading and localization.

These are research/acceptance documents. They do not represent Studio execution, merge approval, final assets or production acceptance.


- [[Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]] — R28–R34, source audit of ObjectiveChanged/PhaseChanged, RemoteEvent/BindableEvent/MessagingService behavior, domain-event identity, recipient projection, ordered reducer, snapshot recovery and cross-modal trace requirements.
- [[API Contracts/Match Event and Presentation Delivery - API Contract]] — server-only DomainEvent, per-recipient MatchNotification projection, persistent MatchSnapshot, delivery/recovery rules and initial event producer matrix.
