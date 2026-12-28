# Ruined Season — Client Experience Authority and Screen-State Map

**Date:** 26 December 2026  
**Scope:** Project 001 client experience design only  
**Status:** Navigation and authority map; not implementation approval or runtime evidence.

## 1. Design layers

| Layer | Canonical document | Responsibility |
|---|---|---|
| Overall UI grammar and screen concepts | [[Design/Client/Ruined Season UI Design System and Screen Concepts]] | Visual language, hierarchy, fairness, accessibility and broad screen concepts across lobby, match and results. |
| Core in-match HUD | [[Design/Client/Ruined Season HUD Design System and Screen Concepts]] | Foundational HUD layout, survivor/threat variants, objective interaction and critical state clarity. |
| Expanded screen/state coverage | [[Design/Client/Ruined Season HUD Screen Concepts Expansion]] | Lobby/ready, match entry/loading, downed/rescue, spectator, objective detail, connection/recovery, settings and action-failure states. |
| Server/client protocol and safe snapshots | [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] | Request/response envelopes, revisioned snapshots, remote ownership and screen-state contracts. |
| HUD accessibility and shared component design | [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] | Cross-screen information parity, input support, accessibility and component behavior. |
| Focused HUD concepts | Six focused HUD concept notes listed in [[Design/Client/README - Client Experience]] | Detailed scenario-specific treatments; they refine the core system and do not define independent screen authorities. |

## 2. Supporting and historical material

- [[Design/HUD System Design]] is an earlier broad HUD proposal. Preserve its unique layout and module ideas, but prefer the newer Client UI/HUD documents when wording or state coverage overlaps.
- [[Design/Client/Implementation/AFTERLIFEClientUI/README]] is a historical source-pack handoff/index, not a runtime client tree.
- [[Code/Client/README - Client Code]] documents the canonical vault source-folder boundary and the current prototype lifecycle.
- The prototypes/client/ui modules under the vault's canonical Ruined Season Source Code/prototypes folder remain prototypes; they are not a production src/client/src/shared implementation.

## 3. State and authority rules

- The server owns gameplay state, outcomes, inventory, objective completion, damage, escape, rewards and entitlement decisions.
- Client intent is a request, never proof that an action succeeded. Render success only from validated server snapshots/events.
- Screen state must be derived from the canonical protocol and match lifecycle, not from local guesses or animation markers.
- Critical threat, hazard, objective, health and interaction information must not depend on color, audio or one input device alone.
- HUD expansion must not reveal hidden opponent locations, private state, or server-only transfer information.
- Visual design proposals and concept sheets are not UI assets, source modules or verified behavior.

## 4. Current implementation boundary

The canonical Ruined Season Source Code snapshot inside the Obsidian vault does not contain a production src/client or src/shared tree. The presence of screen concepts, UI component prototypes or a client source-pack handoff does not satisfy V1 client readiness.

A future implementation must be separately authorized, use the approved remote protocol, preserve one server-authoritative source of truth, support mobile/controller/keyboard-mouse, and pass accessibility/performance and human-playtest gates before release.

Related: [[Design/Client/README - Client Experience]] · [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] · [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] · [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]


## 5. Complete UI/HUD production authority — 27 December 2026

[[Design/Client/Ruined Season Complete UI and HUD Production Specification]] is the consolidated screen-by-screen implementation contract. It enumerates the global shell, Junction lobby, five-map browser, party/queue/vote, transfer/role reveal, shared and role-specific match HUDs, survivor panels, all five Threat controller presentations, spectator/results/rewards/return, shop/copy inventory/loadout, passive invites, trade/gift/recovery, profile/emotes, settings/accessibility, onboarding and safety.

This specification consolidates existing concepts; it does not silently supersede gameplay, privacy, platform, server API, map or economy authority. If a screen requires a field or action absent from the owning contract, Codex must record a dependency and fail closed rather than inventing it.

[[Production/Codex Start Prompt - Complete Ruined Season UI and HUD]] is the paste-ready execution entry point. It requires Studio MCP instance verification, source/contract crosswalk, phased implementation, multi-device and multi-client testing, screenshot evidence and independent review.

**Status:** Design and Codex handoff only. Production client source, connected Studio implementation, Studio verification and owner acceptance remain separate gates.


## 6. Roblox platform reliability research authority — 27 December 2026

[[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]] is now the technical research companion for the complete UI/HUD production specification. It adds verified current Creator Hub constraints for Input Action System, PreferredInput, gamepad focus, safe areas, adaptive layout, UI rendering performance, remote security, ProcessReceipt concurrency, paid-item trade eligibility and durable two-party transfer.

This report refines implementation constraints; it does not supersede the approved screen-state/API/economy authorities. Codex must consume the report and satisfy R1–R10 evidence gates before any screen is marked Studio-Verified.


## Client protocol, branch and observability authority — 27 December 2026

[[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]] records the verified distinction between main and draft PR #13's stacked production lobby client. Main does not map src/client; PR #13 adds a client composition root and Rojo mapping on its feature branch, with authored but unexecuted tests. The report also records static UI/transport findings and R17–R21. These findings refine the implementation contract; they do not mark PR #13 merged or Studio-verified.
