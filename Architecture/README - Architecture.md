# Ruined Season — Architecture Index

**Scope:** Project 001 — Ruined Season. These architecture notes, handoffs and source reconciliations are game-specific. They are not automatically the portfolio architecture for future games.

Portfolio-wide reusable systems are cataloged only in [[Shared Systems/README - Shared Systems Registry]]. Use [[API Contracts/README - API Contracts]] for service interfaces, [[Development Intelligence/Portfolio Knowledge Map]] for authority/truth status and [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]] for the complete Project 001 specification route.

## Canonical authority and conflict routing
- [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] — current proposed authority map, supersession register and cross-domain conflict resolutions.
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] — current vault source evidence and implementation-status matrix.
- [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]] — cross-domain semantic findings, corrections and remaining document-review queue.

## Current design foundations
- [[Architecture/Roblox Platform Services and Production Architecture]]
- [[Architecture/MatchPlace Composition and Lifecycle Design]]
- [[Architecture/Match Gameplay Integration and Readiness Contract]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Architecture/Gameplay Transaction Ownership and Idempotency Design]]
- [[Architecture/Inventory, Progression and Economy Ownership Reconciliation]]
- [[Architecture/Disconnected Reward Outbox and Profile Reconciliation Design]] — future non-authoritative materialization/scaling alternative; not the V1 result/reward/return authority.
- [[Architecture/Profile Lease Fencing Ordered Persistence and Shutdown Design]] — supporting lease/queue/shutdown analysis; use P0-K for the canonical profile lifecycle proposal.
- [[Architecture/Design Reconciliation and Owner Decisions]]

## Source-of-truth and owner-decision records
- [[Architecture/2026-12-26 Ruined Season Static Source and Contract Reconciliation]]
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]]
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]
- [[Architecture/Ruined Season Cross-Repository Current State and V1 Design Handoff]]
- [[Architecture/Ruined Season December 26 Source Re-Audit and V1 Design Handoff]]
- [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]]

## P0 source reconciliations — lifecycle, persistence and gameplay
- [[Architecture/2026-12-26 P0 Gameplay Transaction and Trusted Interaction Reconciliation]]
- [[Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]]
- [[Architecture/2026-12-26 P0 MatchPlace Results Rewards and Return Lifecycle Reconciliation]]
- [[Architecture/2026-12-26 P0 Persistence Transfer and Profile Integrity Reconciliation]]
- [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]]
- [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]]
- [[Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]]
- [[Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]]
- [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]]
- [[Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]]
- [[Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]]
- [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]]
- [[Architecture/2026-12-26 P0-F Lobby Configuration Map Vote and MapLoader Source Drift Audit]]
- [[Architecture/2026-12-26 P0-G MatchService Phase Outcome and Disconnect Source Drift Audit]]
- [[Architecture/2026-12-26 P0-H Lobby Membership and Cross-Server Transfer Recovery Source Drift Audit]]
- [[Architecture/2026-12-26 P0-I MatchPlace Bootstrap Event Wiring and Gameplay Admission Composition Audit]]
- [[Architecture/2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]]
- [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]]

## P1/P2 design reconciliations
- [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]]
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]
- [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]]
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]]
- [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]]
- [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]]
- [[Architecture/2026-12-26 P2 Cross-Modal Asset Dependency and Production Matrix]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]

## Focused implementation handoffs
- [[Architecture/Ruined Season Client Experience Architecture and Accessibility Handoff]]
- [[Architecture/Ruined Season Combat State Individual Escape and Match Outcome Handoff]]
- [[Architecture/Ruined Season Immutable Result Reward Fingerprint and Roster Recovery Handoff]]
- [[Architecture/Ruined Season Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Architecture/Ruined Season MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]]
- [[Architecture/Ruined Season Monetization Analytics Privacy and Operations Handoff]]
- [[Architecture/Ruined Season Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/Ruined Season Resource Crafting Shelter Transaction Handoff]]
- [[Architecture/Ruined Season Threat Ability Catalog and Counterplay Handoff]]

## Vault organization and integrity

- [[Architecture/Portfolio Organization and Migration Workboard]] — portfolio structure, migration rules and current organization workstreams.
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] — full-vault review waves, completion gates and blockers.
- [[Architecture/Pure Obsidian Vault Intelligence Memory ObsidianMultiSync Snapshot Reconciliation]] — root/nested snapshot and synchronization evidence.
- [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]] — 357-file root/nested path-pair ledger.
- [[Architecture/2026-12-26 Ruined Season Vault Integrity Review Wave 13]] — latest project/vault integrity review record.
- [[Architecture/2026-12-27 Vault Organization Closure Audit]] — current structural inventory and closure work.
- [[Architecture/Root-Level Historical Snapshot Index]] — preserved underscore-era root snapshots and their current authorities/successors.
- [[Architecture/2026-12-27 Vault Basename Collision Register]] — exact colliding paths and path-qualified-link policy.
- [[Architecture/Legacy Compatibility Index]] — 18 former AFTERLIFE architecture paths and their canonical destinations.

## How to interpret dated reconciliations

For cross-document conflicts and explicit supersession, follow [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]]. It identifies the current proposed target per domain; it does not convert proposals into owner-approved decisions.

Dated P0/P1/P2 records are immutable evidence snapshots or proposed resolutions. They may be highly specific, but they do not approve owner-only choices or prove runtime behavior. For a current decision:
1. Check the relevant owner-approved decision and current architecture foundation.
2. Check the newest applicable source audit for committed-source facts.
3. Check the matching API contract for intended service behavior.
4. Resolve unresolved policy through [[Architecture/Design Reconciliation and Owner Decisions]].
5. Preserve older audits as provenance; do not silently erase their findings.

A static source reconciliation cannot claim a Studio run, test, playtest or deployment unless that evidence is explicitly recorded.

Related: [[00 - Vault Home]] · [[Development Intelligence/Portfolio Dashboard]] · [[Games/Project 001 - Ruined Season/README - Project 001]] · [[API Contracts/README - API Contracts]] · [[Shared Systems/README - Shared Systems Registry]]
