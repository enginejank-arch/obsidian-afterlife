# Ruined Season — API Contract Index

**Scope:** Project 001 service interfaces, call tuples, validation, persistence ownership, retries, idempotency and lifecycle dependencies.  
**Authority:** current canonical contract revisions plus explicit owner decisions. This page is navigation only.

## Canonical subject authority
- [[API Contracts/README - API Contracts]] — full contract collection index.
- [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] — system ownership and contract conflicts.
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] — pending owner decisions.
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] — source implementation status and gaps.
- [[Games/Project 001 - Ruined Season/Source Code/README]] — current source code path.

## Contract areas
- LobbyService, LobbyPolicy, WaitingRoomServer and configuration.
- MatchBackend, MatchCoordinator, MatchArrivalService and transfer-record persistence.
- PlayerDataService, PlayerProfileSessionService, role history and shutdown.
- MatchService, MatchRuntimeService, objectives, trusted interactions and map loading.
- Resource, inventory, crafting, shelter and atomic transaction envelopes.
- Match results, reward plans, grant-delivery ledger and return transfers.
- Threat, combat, survivor state, individual escape and disconnect policy.
- Client remote protocol, shared state, HUD and accessibility.
- Monetization receipts, analytics, privacy and operations.

## Contract integrity rules
- Every contract must identify exact callers, constructor dependencies, input/output tuples, invariants, error behavior, retries and sole state/persistence owner.
- Distinguish proposed contracts from implemented interfaces.
- Do not introduce two writers for the same durable key or two authorities for the same gameplay state.
- Preserve old signatures as historical notes when superseded; link the canonical current contract.
- Owner-only policies remain pending until explicitly approved.

## Migration note
The root API Contracts collection remains canonical during Phase 1. A later migration must move bounded contracts and update all source/architecture backlinks together.


## Progression and economy contract

- [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]] — one profile writer, Salvage spend/grant atomicity, match reward and quest idempotency, Prestige validation and safe remote boundary.
