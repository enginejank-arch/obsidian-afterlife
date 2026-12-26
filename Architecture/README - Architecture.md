# Architecture — Project 001 System Design Index

**Scope:** Project 001 — the game named AFTERLIFE. This folder contains its current detailed technical architecture, integration records and source reconciliations. It is not automatically the portfolio-wide architecture for future games.

Portfolio-wide reusable systems are cataloged in [[Shared Systems/README - Shared Systems Registry]]. Promote a design here only after extracting a genuinely reusable contract and recording its consumers.

Use [[API Contracts/README - API Contracts]] for exact service interfaces, [[AFTERLIFE - Unified Knowledge Map]] for truth status, and [[Games/Project 001 - AFTERLIFE/Project 001 - Current Specification Index]] for the ordered Project 001 specification map.

## Core architecture
- [[Architecture/Roblox Platform Services and Production Architecture]]
- [[Architecture/MatchPlace Composition and Lifecycle Design]]
- [[Architecture/Match Gameplay Integration and Readiness Contract]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Architecture/Gameplay Transaction Ownership and Idempotency Design]]
- [[Architecture/Inventory, Progression and Economy Ownership Reconciliation]]
- [[Architecture/Disconnected Reward Outbox and Profile Reconciliation Design]]
- [[Architecture/Profile Lease Fencing Ordered Persistence and Shutdown Design]]
- [[Architecture/Design Reconciliation and Owner Decisions]]

## Source audits and cross-repository handoffs
- [[Architecture/2026-12-26 AFTERLIFE Static Source and Contract Reconciliation]]
- [[Architecture/AFTERLIFE Cross-Repository Current State and V1 Design Handoff]]
- [[Architecture/AFTERLIFE December 26 Source Re-Audit and V1 Design Handoff]]
- [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]]
- [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]]

## Focused system handoffs
- [[Architecture/AFTERLIFE Client Experience Architecture and Accessibility Handoff]]
- [[Architecture/AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]]
- [[Architecture/AFTERLIFE Immutable Result Reward Fingerprint and Roster Recovery Handoff]]
- [[Architecture/AFTERLIFE Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Architecture/AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]]
- [[Architecture/AFTERLIFE Monetization Analytics Privacy and Operations Handoff]]
- [[Architecture/AFTERLIFE Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/AFTERLIFE Resource Crafting Shelter Transaction Handoff]]
- [[Architecture/AFTERLIFE Threat Ability Catalog and Counterplay Handoff]]

## How to resolve conflicts
- Use [[Architecture/Design Reconciliation and Owner Decisions]] for owner-only decisions.
- Use [[AFTERLIFE - Unified Knowledge Map]] for authority and truth labels.
- Contracts describe intended behavior; source audits describe static evidence. Neither establishes runtime behavior without execution evidence.
- Dated P0/P1/P2 reconciliations are historical evidence snapshots. Use the newest applicable reconciliation and current contract for present design, while preserving older records.

Related: [[00 - Vault Home]] · [[AFTERLIFE - Project Dashboard]] · [[Games/Project 001 - AFTERLIFE/README - Project 001]] · [[API Contracts/README - API Contracts]]
