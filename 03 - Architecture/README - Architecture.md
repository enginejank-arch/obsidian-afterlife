# Legacy Architecture Notes — Index

Use this folder for technical system design, ownership, lifecycle, integration, reliability, and cross-service decisions. Exact service contracts live in [[API Contracts/README - API Contracts]].

## Architecture and integration

- [[Architecture/Roblox Platform Services and Production Architecture]] — platform-level production architecture.
- [[Architecture/MatchPlace Composition and Lifecycle Design]] — MatchPlace composition and lifecycle.
- [[Architecture/Match Gameplay Integration and Readiness Contract]] — gameplay startup/readiness integration.
- [[Architecture/Map Manifest and Objective Graph Design]] — map manifest and objective graph.
- [[Architecture/Gameplay Transaction Ownership and Idempotency Design]] — transaction ownership and idempotency.
- [[Architecture/Inventory, Progression and Economy Ownership Reconciliation]] — inventory/progression/economy ownership.
- [[Architecture/Disconnected Reward Outbox and Profile Reconciliation Design]] — reward recovery and profile reconciliation.
- [[Architecture/Profile Lease Fencing Ordered Persistence and Shutdown Design]] — persistence lifecycle and shutdown.
- [[Architecture/Design Reconciliation and Owner Decisions]] — unresolved conflicts and owner decisions.

## Evidence, audits, and handoffs

- [[Architecture/2026-12-26 AFTERLIFE Static Source and Contract Reconciliation]] — static source/contract comparison; not runtime verification.
- [[Architecture/AFTERLIFE Cross-Repository Current State and V1 Design Handoff]] — cross-repository state and design handoff.
- [[Architecture/AFTERLIFE December 26 Source Re-Audit and V1 Design Handoff]] — dated source re-audit.
- [[Architecture/AFTERLIFE Client Experience Architecture and Accessibility Handoff]]
- [[Architecture/AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]]
- [[Architecture/AFTERLIFE Immutable Result Reward Fingerprint and Roster Recovery Handoff]]
- [[Architecture/AFTERLIFE Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Architecture/AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]]
- [[Architecture/AFTERLIFE Monetization Analytics Privacy and Operations Handoff]]
- [[Architecture/AFTERLIFE Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/AFTERLIFE Resource Crafting Shelter Transaction Handoff]]
- [[Architecture/AFTERLIFE Threat Ability Catalog and Counterplay Handoff]]

## Legacy notes

- [[03 - Architecture/Untitled]] — legacy multiplayer foundation architecture, including LobbyPlace/MatchPlace responsibilities and lifecycle. Filename retained for link safety.
- [[03 - Architecture/Untitled 1]] — approved art direction bible. It is a design authority reference for visual identity, not a technical architecture note; retained here pending a safe future move.

## Navigation and authority

- [[AFTERLIFE - Unified Knowledge Map]]
- [[AFTERLIFE - Project Dashboard]]
- [[API Contracts/README - API Contracts]]
- [[Architecture/Design Reconciliation and Owner Decisions]]

## Filing boundary

Use `Architecture/` for cross-service designs and handoffs. Use `API Contracts/` for one service or interface contract. Do not mark a design as implemented or verified unless repository/runtime evidence supports that status.
