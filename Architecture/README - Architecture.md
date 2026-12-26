# Architecture — System Design Index

This is the primary index for the current detailed architecture records. Use [[API Contracts/README - API Contracts]] for exact service-level interfaces, and [[AFTERLIFE - Unified Knowledge Map]] for authority and source status.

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

- Use [[Architecture/Design Reconciliation and Owner Decisions]] for unresolved design conflicts and decisions reserved for the project owner.
- Use [[AFTERLIFE - Unified Knowledge Map]] to distinguish owner-approved, documented, proposed, committed, statically reviewed, runtime-verified, and unknown states.
- A static audit does not establish runtime behavior. Do not mark anything runtime-verified without recorded execution evidence.

Related: [[00 - Vault Home]] · [[AFTERLIFE - Project Dashboard]] · [[API Contracts/README - API Contracts]]


## P0 persistence and transfer integrity continuation — 26 December 2026
- [[Architecture/2026-12-26 P0 Persistence Transfer and Profile Integrity Reconciliation]] — cross-repository P0-A/P0-B reconciliation for durable transfer records, profile lease fencing, idempotent rewards and bounded shutdown. Design proposal only.


## P0 gameplay transaction and trusted interaction continuation — 26 December 2026
- [[Architecture/2026-12-26 P0 Gameplay Transaction and Trusted Interaction Reconciliation]] — reconciles atomic inventory mutation, resource collection, craft/BuildableKit placement, shelter compensation and trusted objective progress. Design proposal only.


## P0 MatchPlace results, rewards and return lifecycle — 26 December 2026
- [[Architecture/2026-12-26 P0 MatchPlace Results Rewards and Return Lifecycle Reconciliation]] — reconciles composition, consumer-before-producer startup, readiness, immutable results, disconnected rewards and per-player return recovery. Design proposal only.


## P1 map, threat, combat and individual escape — 26 December 2026
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]] — map manifest/runtime projection, objective readiness, trusted interactions, threat effects, combat ownership and individual survivor escape. Proposed design only.


## P1 client, shared protocol, HUD and accessibility — 26 December 2026
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] — screen/state architecture, shared remote protocol, HUD hierarchy, accessibility and audio/animation integration. Proposed design only.


## P1 monetization, analytics, privacy and operations — 26 December 2026
- [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]] — product/receipt governance, analytics, retention, privacy and incident operations. Design proposal only.


## P2 visual, animation, model, audio and VFX production — 26 December 2026
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] — production-specification order, cross-modal fairness, asset lifecycle and audio prototype blockers. Documentation only.


## V1 release readiness and human playtest gate — 26 December 2026
- [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] — ordered release gates and hard human-playtest entry criteria. Design only.


## Cross-repository source-of-truth register — 26 December 2026
- [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]] — maps each system's committed source, Vault contract authority, actual implementation state, conflict and owner decision. Design-only; game source remains read-only.


## P0-A MatchBackend / MatchRecordRepository reconciliation — 26 December 2026
- [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] — exact source-to-contract conflict resolution, Phase A facade-preserving extraction, Phase B migration alternatives, launch uncertainty and event correlation. Design only.


## P0-A exact transfer tuples and state machine — 26 December 2026
- [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] — source-to-contract return-shape matrix, Partial/LaunchUnknown gaps, exact per-player retry eligibility and MatchPlace readiness event order. Proposed only.


## P0-D MatchPlace exact composition and readiness — 26 December 2026
- [[Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] — exact existing constructor matrix, missing runtime graph, event subscription order, readiness gates, pre-start roster loss and shutdown ownership. Design only.


## P0-B profile lease, reward outbox and shutdown — 26 December 2026
- [[Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]] — exact source gaps, acquisition-token fencing, per-user FIFO queue, receipt/reward fingerprints, departed-participant outbox and single shutdown owner. Proposed only.


## P0-E immutable result, reward and return aggregate — 26 December 2026
- [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] — reconciles MatchService's mutable reward path with a single MatchResultsRepository aggregate and per-player return ledger. Proposed only.


## P0-E exact result finalization and return transfer tuples — 26 December 2026
- [[Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]] — MatchService phase commit, immutable result/reward plan, grant delivery and destination-confirmed per-player return APIs. Proposed only.


## P1 map manifest compiler and catalog source alignment — 26 December 2026
- [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] — compares Research/91 YAML drafts with current MapLoader/ObjectiveService and item/resource/recipe/buildable/threat contracts. Design-only; no runtime assets.


## P1 client remote protocol and screen-state reconciliation — 26 December 2026
- [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] — exact request/response/snapshot envelopes, request identity, recovery semantics, 17 screens and accessibility parity. Design only.


## P1 trusted interaction and communication services — 26 December 2026
- [[API Contracts/TrustedInteractionAdapter - API Contract]] — validated client/world interaction boundary.
- [[API Contracts/MapHazardService - API Contract]] — environmental state ownership.
- [[API Contracts/PingService - API Contract]] — voice-independent team communication.


## P0-C exact gameplay transaction tuple reconciliation — 26 December 2026
- [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] — normalizes Inventory/Resource/Crafting/Shelter/Objective/Interaction tuples and corrects BuildableKit placement handoff. Proposed only.


## P1 threat/combat/survivor/escape exact tuples — 26 December 2026
- [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] — normalizes ability/effect, participant, revive and individual escape tuples and policy ownership. Proposed only.


## Consolidated owner decision register — 26 December 2026
- [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]] — 59 owner-only choices across persistence, transfers, gameplay, maps, client, monetization, analytics, operations and release. All remain pending; no decisions are made by this note.


## P2 cross-modal asset dependency matrix — 26 December 2026
- [[Architecture/2026-12-26 P2 Cross-Modal Asset Dependency and Production Matrix]] — gameplay-state-to-asset dependency map for both modes; production order and asset lifecycle. Design only.


## P0 lobby foundation and map vote source reconciliation — 26 December 2026
- [[Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] — exact lobby constructor, readiness policy, map vote timer/tie/no-vote and config source truth. Design only.


## P0-B role history persistence ownership — 26 December 2026
- [[Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] — distinguishes dedicated RoleHistoryStore fairness records from PlayerDataService profile data. Design only.


## P0-B profile session lifecycle — 26 December 2026
- [[API Contracts/PlayerProfileSessionService - API Contract]] — source-aligned profile load/admission lifecycle and coordinated departure/shutdown release.


## P0-D MatchRuntimeService source lifecycle audit
- [[API Contracts/MatchRuntimeService - API Contract]] — exact current constructor/event/retry/cleanup gaps and proposed lifecycle contract.
