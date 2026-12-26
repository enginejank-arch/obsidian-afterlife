# API Contracts — Project 001 Contract Index

**Scope:** service-level interfaces, invariants, ownership boundaries and failure behavior for Project 001 — AFTERLIFE. These contracts are not portfolio-wide shared contracts unless separately promoted in [[Shared Systems/README - Shared Systems Registry]].

Architecture explains how services fit together; these notes define individual Project 001 contracts. For portfolio-wide authority, use [[AFTERLIFE - Unified Knowledge Map]].

## Foundation and multiplayer flow
- [[API Contracts/Bootstrap]]
- [[API Contracts/MultiplayerConfig - API Contract]]
- [[API Contracts/LobbyPolicy - API Contract]]
- [[API Contracts/LobbyService - API Contract]]
- [[API Contracts/WaitingRoomServer - API Contract]]
- [[API Contracts/MatchCoordinator - API Contract]]
- [[API Contracts/MatchBackend - API Contract.]]
- [[API Contracts/MatchService - API Contract.]]
- [[API Contracts/MatchRuntimeService - API Contract]]
- [[API Contracts/MatchArrivalService - API Contract]]
- [[API Contracts/MatchPlaceBootstrap]]
- [[API Contracts/MatchRecordRepository - API Contract]]

## Gameplay, roles, and maps
- [[API Contracts/RoleService - API Contract.]]
- [[API Contracts/MapLoader - API Contract]]
- [[API Contracts/MapHazardService - API Contract]]
- [[API Contracts/ObjectiveService - API Contract.]]
- [[API Contracts/EscapeCoordinator - API Contract]]
- [[API Contracts/CombatService and SurvivorStateService - API Contract]]
- [[API Contracts/Match Outcome Policies - API Contract]]

## Player data, inventory, resources, and rewards
- [[API Contracts/PlayerDataService - API Contract]]
- [[API Contracts/PlayerProfileSessionService - API Contract]]
- [[API Contracts/InventoryService - API Contract]]
- [[API Contracts/InventoryService Atomic Transactions - Contract Addendum]]
- [[API Contracts/ResourceService - API Contract]]
- [[API Contracts/CraftingService - API Contract]]
- [[API Contracts/ShelterService - API Contract]]
- [[API Contracts/EconomyService and ReceiptHandler - API Contract]]
- [[API Contracts/RewardService - API Contract]]
- [[API Contracts/RewardOutboxRepository and Dispatcher - API Contract]]
- [[API Contracts/MatchResults and ReturnToHub - API Contract]]

## Client, remote protocol, and trust
- [[API Contracts/Match Client and Remote Protocol - API Contract]]
- [[API Contracts/ThreatService - API Contract]]
- [[API Contracts/TrustedInteractionAdapter - API Contract]]

## Contract usage rules
1. Check the matching architecture note before changing cross-service ownership.
2. Treat contract behavior as intended behavior, not proof source implements it.
3. Record contract changes with rationale, compatibility impact and linked owner decision.
4. Keep one primary contract per service; use addenda for narrow amendments.
5. Do not copy a Project 001 contract into the shared catalog without a reuse and compatibility review.
6. When contracts conflict, record the exact conflict in [[Architecture/Design Reconciliation and Owner Decisions]] and update the [[AFTERLIFE - Unified Knowledge Map]] when authority changes.

## Dated reconciliation records
The dated P0/P1 contract reconciliations in this folder's linked Architecture index are retained as source-aligned evidence snapshots. They do not silently override later owner decisions or current canonical contracts.

Related: [[Architecture/README - Architecture]] · [[Games/Project 001 - AFTERLIFE/Project 001 - Current Specification Index]] · [[AFTERLIFE - Unified Knowledge Map]] · [[00 - Vault Home]]
