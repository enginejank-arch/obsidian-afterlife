# API Contracts — Project 001 Contract Index

**Scope:** service interfaces, invariants, ownership boundaries, data shapes and failure behavior for Project 001 — Ruined Season. These contracts are not portfolio-wide contracts unless separately promoted and versioned in [[Shared Systems/README - Shared Systems Registry]].

Architecture explains service composition and lifecycle; this index points to the service-level contracts. Use [[Development Intelligence/Portfolio Knowledge Map]] for authority and truth labels.

## 1. Bootstrap, configuration and lobby
- [[API Contracts/Bootstrap]]
- [[API Contracts/MultiplayerConfig - API Contract]]
- [[API Contracts/LobbyPolicy - API Contract]]
- [[API Contracts/LobbyService - API Contract]]
- [[API Contracts/WaitingRoomServer - API Contract]]
- [[API Contracts/MapVoteService - API Contract]]
- [[API Contracts/PingService - API Contract]]

## 2. Match admission, runtime and transfer
- [[API Contracts/MatchCoordinator - API Contract]]
- [[API Contracts/MatchBackend - API Contract]]
- [[API Contracts/MatchService - API Contract]]
- [[API Contracts/MatchRuntimeService - API Contract]]
- [[API Contracts/MatchArrivalService - API Contract]]
- [[API Contracts/MatchPlaceBootstrap]]
- [[API Contracts/MatchRecordRepository - API Contract]]
- [[API Contracts/ReturnTransferBackend - API Contract]]
- [[API Contracts/ReturnArrivalService - API Contract]]
- [[API Contracts/ShutdownCoordinator - API Contract]]

## 3. Gameplay, maps, roles and survivor state
- [[API Contracts/RoleService - API Contract]]
- [[API Contracts/RoleHistoryStore - API Contract]]
- [[API Contracts/MapLoader - API Contract]]
- [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]]
- [[API Contracts/MapHazardService - API Contract]]
- [[API Contracts/ObjectiveService - API Contract]]
- [[API Contracts/EscapeCoordinator - API Contract]]
- [[API Contracts/CombatService and SurvivorStateService - API Contract]]
- [[API Contracts/ThreatService - API Contract]]
- [[API Contracts/ShelterService - API Contract]]
- [[API Contracts/Match Outcome Policies - API Contract]]

## 4. Player profile, inventory and economy
- [[API Contracts/PlayerDataService - API Contract]]
- [[API Contracts/PlayerProfileSessionService - API Contract]]
- [[API Contracts/InventoryService - API Contract]]
- [[API Contracts/InventoryService Atomic Transactions - Contract Addendum]]
- [[API Contracts/ResourceService - API Contract]]
- [[API Contracts/CraftingService - API Contract]]
- [[API Contracts/EconomyService and ReceiptHandler - API Contract]]

## 5. Results, rewards and return
- [[API Contracts/MatchResults and ReturnToHub - API Contract]]
- [[API Contracts/MatchResultsRepository - API Contract]]
- [[API Contracts/RewardService - API Contract]]
- [[API Contracts/RewardOutboxRepository and Dispatcher - API Contract]] — future non-authoritative materialization only; MatchResultsRepository is the V1 durable grant authority.

## 6. Client, remotes and trust
- [[API Contracts/Match Client and Remote Protocol - API Contract]]
- [[API Contracts/TrustedInteractionAdapter - API Contract]]

## Contract usage and change rules

1. Read the matching architecture note before changing cross-service ownership.
2. A contract specifies intended behavior; it does not prove that source implements it.
3. A source audit establishes static facts only; runtime behavior requires execution evidence.
4. Keep one primary contract per service. Use a clearly scoped addendum for a narrow amendment.
5. Record rationale, compatibility impact, dependencies and owner approval for contract changes.
6. Do not promote a Project 001 contract into Shared Systems without a reuse, security and compatibility review.
7. When two contracts conflict, record the exact conflict and affected callers in [[Architecture/Design Reconciliation and Owner Decisions]]; update the knowledge map when authority changes.

## Reconciliation records

Dated P0/P1/P2 audits and handoffs live in [[Architecture/README - Architecture]]. They are evidence snapshots and decision proposals, not automatic overrides of a later owner-approved specification.

Related: [[Architecture/README - Architecture]] · [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]] · [[Development Intelligence/Portfolio Knowledge Map]] · [[00 - Vault Home]]


## Vault-wide boundary

API contracts are part of the Obsidian knowledge vault, not a substitute for the complete vault. Contract changes must update affected architecture records, dependency maps, dashboards and decision registers. A GitHub write does not prove that the live Obsidian vault synchronized. Follow [[Always follow this rule no matter what]] and track cross-contract review in [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]. A contract describes intended behavior; it does not prove source integration or runtime behavior.


## Canonical inventory and compatibility paths

- [[API Contracts/Ruined Season API Contract Inventory and Reconciliation Ledger]] is the document-level register for all 41 canonical contracts and addenda in this folder.
- [[API Contracts/Legacy Compatibility Index]] lists the five former AFTERLIFE/double-period paths and their canonical contract destinations.
- Four legacy double-period filenames are moved compatibility stubs only: `MatchBackend - API Contract..md`, `MatchService - API Contract..md`, `ObjectiveService - API Contract..md` and `RoleService - API Contract..md`. They preserve backlinks; edit the canonical filenames linked above, not the stubs.


## Current cross-contract reconciliation

- [[Architecture/2026-12-27 Ruined Season P0 Architecture and Contract Reconciliation Status]] — ordered P0 producer/consumer contract closure, owner-policy crosswalk and remaining source gaps.


## 7. Progression, quests and earned economy

- [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]] — Salvage wallet, atomic in-experience cosmetic purchases, match XP, quest progress/rewards, infinite CareerLevel and optional Prestige.
- [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] — governing service ownership and persistent profile semantics.
