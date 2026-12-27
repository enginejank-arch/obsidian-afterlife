# Ruined Season — Architecture Index

**Scope:** Project 001 — Ruined Season. This folder defines game-specific architecture, source reconciliation and decision routing. It is not the portfolio architecture for future games.

## Start here

1. [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] — controlling proposed architecture by domain, conflict resolutions and supersession map. Canonical does not mean owner-approved or implemented.
2. [[Architecture/Design Reconciliation and Owner Decisions]] — unresolved policy and owner-only choices.
3. [[Architecture/2026-12-26 Ruined Season Static Source and Contract Reconciliation]] — committed-source facts and implementation gaps at its recorded baseline.
4. [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]] — current product/design specification route.
5. [[API Contracts/README - API Contracts]] — service boundaries, signatures, invariants and failure behavior.

## Architecture foundations

- [[Roblox Platform Services and Production Architecture]]
- [[MatchPlace Composition and Lifecycle Design]]
- [[Match Gameplay Integration and Readiness Contract]]
- [[Map Manifest and Objective Graph Design]]
- [[Gameplay Transaction Ownership and Idempotency Design]]
- [[Inventory, Progression and Economy Ownership Reconciliation]]
- [[Profile Lease Fencing Ordered Persistence and Shutdown Design]] — supporting analysis; P0-K is the canonical proposed profile lifecycle.
- [[Disconnected Reward Outbox and Profile Reconciliation Design]] — future non-authoritative alternative; not the V1 result/reward/return authority.

## Canonical domain reconciliations

Use the **Canonical Authority and Conflict Register** above to select the current proposed target for each domain. It routes to the P0/P1/P2 reconciliations for lobby/transfer, persistence, gameplay transactions, results/rewards/return, threat/combat/escape, maps, client, monetization and production. Do not treat a dated audit or handoff as a second authority.

## Supporting evidence and historical records

- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]] — cross-domain audit status, coverage and blockers.
- [[Architecture/Pure Obsidian Vault Intelligence Memory Semantic Authority and Contradiction Audit]] — semantic review findings and remaining queue.
- [[Architecture/2026-12-27 Vault Organization Closure Audit]] — repository structure, link/navigation findings and closure exceptions.
- [[Architecture/2026-12-27 Vault Basename Collision Register]] — path-qualified-link requirements.
- [[Architecture/2026-12-26 Obsidian Root Nested Mirror Pair Inventory]] — synchronization/mirror provenance and unresolved normalized comparison.
- [[Architecture/Root-Level Historical Snapshot Index]] — former root snapshots and current successors.
- [[Architecture/Legacy Compatibility Index]] — former AFTERLIFE paths and canonical destinations.
- [[Architecture/Portfolio Organization and Migration Workboard]] — portfolio structure and migration policy.
- [[Architecture/2026-12-26 Ruined Season Vault Integrity Review Wave 13]] — dated integrity evidence; not a live completion claim.

## Reading and change rules

- Owner-approved decisions override proposals. Pending choices remain pending.
- Current implementation facts come from the canonical vault Source Code folder and a source reconciliation tied to an explicit commit.
- API contracts specify intended behavior; source presence does not prove integration or runtime behavior.
- Dated P0/P1/P2 reconciliations are immutable evidence snapshots. Use the domain map above for current routing; preserve older records only where they provide unique provenance, rationale or a reproducible lesson.
- Do not copy full audit findings into multiple handoffs. Put the controlling conclusion in its canonical document and link the evidence.
- Do not delete compatibility paths, historical decisions or research until incoming links, unique information and provenance have been checked.
- A static review is not a Studio run, integration test, playtest, deployment or release verification.

Related: [[00 - Vault Home]] · [[Development Intelligence/Portfolio Dashboard]] · [[Games/Project 001 - Ruined Season/README - Project 001]] · [[Shared Systems/README - Shared Systems Registry]]


## Full-corpus tracking artifacts

- [[Architecture/2026-12-27 Vault Tracked File Inventory.csv]] — machine-readable tracked-tree baseline (1,059 rows at snapshot; excludes itself and the ledger).
- [[Architecture/2026-12-27 Markdown Disposition Ledger.csv]] — all 917 Markdown paths (598 canonical-root, 319 historical-mirror), explicitly marked `NOT_REVIEWED` and `UNDECIDED` pending file-level evidence review.
- [[Development Intelligence/Research Authority Reconciliation - First Deep Comparison 2026-12-27]] — research authority, alias, YAML, asset and ideation findings.


- [[Architecture/2026-12-27 Non-Markdown Disposition Ledger.csv]] — all non-Markdown tracked files, with six YAML manifests/catalog entries marked bounded-reviewed and all code/JSON/SVG rows still unreviewed.


## Complete direct-child inventory

The directory contains a large dated and historical record set. Use [[Architecture/Architecture Record Inventory and Navigation]] for a path-qualified inventory of all direct-child Markdown records. The curated links above remain the decision-oriented entry points; the full inventory does not imply every record is current authority.


- [[Architecture/2026-12-27 Ruined Season OD-060-OD-062 Vault Migration Report]] — owner-approved documentation migration for match composition scale-up, art-direction authority and shared/material-specific standards.

- [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]] — complete bounded static review of the tracked runtime modules.


## Current P0 execution status

- [[2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]] — current ordered P0 contract reconciliation, source blockers and authorization boundaries.
- [[2026-12-27 Vault Organization Continuation and Current Main Snapshot]] — latest canonical vault inventory and root/mirror status.


## Party matchmaking and session continuity

- [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]] — OD-067/OD-068 requirements for atomic friend parties, public-match fill/backfill, opt-in rematches, regrouping and lobby return. Runtime implementation remains partial.


## Unified lobby and matchmaking

- [[Architecture/Ruined Season Unified Social Lobby and Population-First Matchmaking]] — OD-069 social Waiting Room, solo/party queue entry, random-player fill, direct post-match requeue and existing-match-first population policy. Operational queue integration remains incomplete.
