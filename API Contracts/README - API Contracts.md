# API Contracts — Index

This folder is the lookup point for service-level interfaces, invariants, ownership boundaries, and failure behavior. Architecture explains how systems fit together; these notes define the individual contracts.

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
- [[API Contracts/InventoryService - API Contract]]
- [[API Contracts/InventoryService Atomic Transactions - Contract Addendum]]
- [[API Contracts/ResourceService - API Contract]]
- [[API Contracts/CraftingService - API Contract]]
- [[API Contracts/ShelterService - API Contract]]
- [[API Contracts/EconomyService and ReceiptHandler - API Contract]]
- [[API Contracts/RewardService - API Contract]]
- [[API Contracts/MatchResults and ReturnToHub - API Contract]]

## Client and remote protocol

- [[API Contracts/Match Client and Remote Protocol - API Contract]]

## Trust and interaction boundaries

- [[API Contracts/ThreatService - API Contract]]
- [[API Contracts/TrustedInteractionAdapter - API Contract]]

## How to use these contracts

1. Check the matching architecture note before changing cross-service ownership.
2. Treat contract behavior as intended behavior, not proof that source implements it.
3. Record contract changes with rationale, compatibility impact, and linked owner decision.
4. Keep one primary contract per service; use addenda for narrow amendments.
5. When two contracts conflict, do not guess. Record the conflict in [[Architecture/Design Reconciliation and Owner Decisions]] and the [[AFTERLIFE - Unified Knowledge Map]].

Related: [[03 - Architecture/README - Architecture]] · [[AFTERLIFE - Unified Knowledge Map]] · [[00 - Vault Home]]


## P0-A transfer persistence contract reconciliation — 26 December 2026
- [[MatchBackend - API Contract..]] — proposed 1.2 private repository/facade and Phase A/Phase B boundary.
- [[MatchRecordRepository - API Contract]] — proposed 1.1 compatibility-preserving Phase A extraction and internal repository API.
- [[MatchArrivalService - API Contract]] — proposed 1.1 facade-only dependency; no direct repository access.
- [[../Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] — cross-contract reconciliation and unresolved owner decisions.


## P0-A exact transfer tuple addenda — 26 December 2026
- [[MatchBackend - API Contract..]] — proposed 1.3 aggregate transfer and facade tuple semantics.
- [[MatchCoordinator - API Contract]] — proposed 1.2 explicit handling of Partial, LaunchUnknown, FailedAll and RecoveryRequired.
- [[MatchArrivalService - API Contract]] — proposed 1.2 attempt-scoped arrival envelope and separate roster/profile/runtime readiness milestones.
- [[MatchRecordRepository - API Contract]] — proposed 1.2 monotonic per-player attempt/arrival transitions.
- [[../Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] — detailed source and API alignment.


## P0-D MatchPlace composition/readiness addenda — 26 December 2026
- [[MatchPlaceBootstrap]] — proposed 1.4 exact constructor and consumer-before-producer startup order.
- [[MatchRuntimeService - API Contract]] — proposed 1.1 expanded lifecycle dependencies and pre-start departure handling.
- [[MatchService - API Contract..]] — proposed 1.6 policy-shape and domain integration source reconciliation.
- [[RewardService - API Contract]] — proposed 1.4 legacy source method versus immutable-result/outbox target.
- [[../Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] — detailed dependency and readiness matrix.


## P0-B profile persistence, reward outbox and shutdown contracts — 26 December 2026
- [[PlayerDataService - API Contract]] — proposed 1.1 token-fenced lease, FIFO queue and fingerprint reconciliation.
- [[EconomyService and ReceiptHandler - API Contract]] — proposed 1.1 receipt fingerprint and callback ownership.
- [[RewardService - API Contract]] — proposed 1.5 durable outbox handoff.
- [[RewardOutboxRepository and Dispatcher - API Contract]] — new proposed durable offline grant protocol.
- [[ShutdownCoordinator - API Contract]] — new proposed single-owner drain and lease-release lifecycle.
- [[../Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]] — cross-source design synthesis.


## P0-E immutable result, grant and return aggregate — 26 December 2026
- [[MatchResultsRepository - API Contract]] — proposed single durable per-MatchId owner of immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger.
- [[MatchResults and ReturnToHub - API Contract]] — proposed 1.4 unified aggregate and ReturnTransferBackend boundary.
- [[RewardService - API Contract]] — proposed 1.6 grants through MatchResultsRepository, not a second authoritative outbox.
- [[RewardOutboxRepository and Dispatcher - API Contract]] — retained as a future materialization alternative, not V1 authority.
- [[../Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] — source-aligned ownership and return transport reconciliation.


## P0-E result finalization and return transfer contracts — 26 December 2026
- [[MatchResultsRepository - API Contract]] — unified Result + RewardPlan + GrantDeliveryLedger + ReturnLedger authority.
- [[ReturnTransferBackend - API Contract]] — server-only per-player return transport adapter.
- [[ReturnArrivalService - API Contract]] — LobbyPlace destination-side return admission.
- [[MatchResults and ReturnToHub - API Contract]] — proposed 1.5 exact finalization and return transport handoff.
- [[MatchService - API Contract..]] — proposed 1.7 Finalizing/Results commit ordering.
- [[../Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]] — exact tuples and current source gaps.


## P1 map content authoring contracts — 26 December 2026
- [[MapManifestCompiler and Catalog Registry - API Contract]] — proposed versioned manifest compiler, runtime projection, item/resource/recipe/buildable/threat schemas and catalog cross-reference validation.
- [[../Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] — exact current YAML/source schema gaps and candidate ID crosswalk.


## P1 client remote protocol exactness — 26 December 2026
- [[Match Client and Remote Protocol - API Contract]] — proposed 1.1 RequestId/OperationId separation, exact response statuses, revision-bound snapshots and status recovery.
- [[../Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] — source Research/92/95 and 17-screen state/asset crosswalk.


## P1 trusted interaction, hazard and ping contracts — 26 December 2026
- [[TrustedInteractionAdapter - API Contract]] — sole server validation boundary for client/world interactions.
- [[MapHazardService - API Contract]] — sole environmental state owner; ThreatService orchestrates and routes effects.
- [[PingService - API Contract]] — proposed voice-independent preset pings with role/privacy/rate controls.


## P0-C exact gameplay transaction tuple reconciliation — 26 December 2026
- [[InventoryService - API Contract]] — atomic inventory transaction and operation fingerprint.
- [[ResourceService - API Contract]] — proposed 1.4 canonical collection tuple; OperationId in snapshot.
- [[CraftingService - API Contract]] — proposed 1.4 non-consuming BeginCraft and atomic CommitCraft.
- [[ShelterService - API Contract]] — proposed 1.4 placement consumes one BuildableKit with a separate placement operation.
- [[ObjectiveService - API Contract..]] — proposed 1.1 trusted progress and allowlisted domain event ingestion.
- [[TrustedInteractionAdapter - API Contract]] — proposed 1.2 request-envelope signature; server resolves actual world instance.
- [[../Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] — exact shared statuses, tuples and cross-domain sagas.


## P1 threat/combat/survivor/escape exact contract reconciliation — 26 December 2026
- [[ThreatService - API Contract]] — proposed 1.4 ability request/effect tuple and domain routing.
- [[CombatService and SurvivorStateService - API Contract]] — proposed 1.3 effect/revive/participant transition tuples.
- [[EscapeCoordinator - API Contract]] — proposed 1.2 individual escape tuple and trusted validation.
- [[MatchService - API Contract..]] — proposed 1.8 canonical participant outcome and policy input.
- [[../Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] — full ownership and tuple matrix.


## P0 lobby foundation and map voting reconciliation — 26 December 2026
- [[MapVoteService - API Contract]] — new proposed VoteId/VoteRevision lifecycle, tie/no-vote/rejoin rules and stale timer protection.
- [[LobbyPolicy - API Contract]] — proposed 1.1 CanStart(lobby, readinessPolicy) signature and provisional AllReady policy.
- [[LobbyService - API Contract]] — proposed 1.1 readiness injection and required MapId before start.
- [[WaitingRoomServer - API Contract]] — proposed 1.2 MapVoteService/ProfileSessionService dependencies and vote action validation.
- [[MultiplayerConfig - API Contract]] — proposed 1.1 provisional value/PlaceId gate status.
- [[Bootstrap]] — proposed 1.1 MapVoteService/profile/economy bootstrap dependencies.
- [[../Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] — full source/contract drift matrix.


## Role fairness persistence contract — 26 December 2026
- [[RoleHistoryStore - API Contract]] — dedicated AFTERLIFE_RoleHistory_v1 per-user fairness history and per-match compare-and-commit record; separate from PlayerDataService profile data.
- [[RoleService - API Contract..]] — corrected to depend on RoleHistoryStore.
- [[../Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] — source/contract discrepancy and tombstone cleanup risk.


## P0-B profile session lifecycle contract — 26 December 2026
- [[PlayerProfileSessionService - API Contract]] — Lobby/Match profile load adapter, ProfileLoaded ordering, departure drain and coordinated lease release.


## P0-D MatchRuntimeService lifecycle contract
- [[MatchRuntimeService - API Contract]] — proposed 1.2 exact source lifecycle gap audit and target pre-start abort/return, generation cancellation and readiness semantics.
