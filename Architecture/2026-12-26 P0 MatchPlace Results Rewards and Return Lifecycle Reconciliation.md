# Ruined Season — P0 MatchPlace, Results, Rewards and Return Lifecycle Reconciliation

**Date:** 26 December 2026  
**Status:** Cross-contract lifecycle synthesis; proposed, owner approval pending  
**Execution boundary:** Vault design/documentation only. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Scope and current truth

This note advances the next ordered work after persistence/profile integrity and gameplay transaction boundaries. It consolidates the existing MatchPlace Composition and Lifecycle Design, MatchPlaceBootstrap contract, MatchResults/ReturnToHub contract, Disconnected Reward Outbox design and immutable-result handoff.

The current source still does not compose/start the full MatchPlace graph. MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService and RewardService are not all constructed by MatchPlaceBootstrap. The result, return and reward-outbox modules are proposed contracts/designs, not source modules.

## 2. Single-owner lifecycle

| Lifecycle domain | Owner | Boundary |
|---|---|---|
| Transfer record durability | MatchRecordRepository (proposed sole writer) | MatchBackend facade is the only orchestration API |
| Destination admission | MatchArrivalService | Verifies durable roster and actual reserved server |
| Profile persistence | PlayerDataService | Sole profile writer under fenced lease |
| Profile session lifecycle | PlayerProfileSessionService | Acquires/releases lease and emits readiness |
| Role history/assignment | RoleHistoryStore / RoleService | One role assignment for exact locked roster |
| Map loading/content | MapLoader | Loads manifest-bound server-authored map |
| Objective graph/progress | ObjectiveService | Uses trusted adapter and registered domain events |
| Match phase and winner | MatchService | Sole state-machine/outcome authority |
| Immutable result | MatchResultsService (proposed) | Freezes canonical result; cannot choose winner independently |
| Reward calculation | RewardService + versioned RewardPolicy | Derives only from immutable result |
| Durable result/reward/return aggregate | MatchResultsRepository (proposed sole writer) | Stores immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger |
| Grant delivery | RewardService | Claims aggregate grant ledger and applies under valid PlayerDataService lease |
| Return orchestration | ReturnToHubCoordinator (proposed) | Uses MatchBackend/public transfer APIs; no direct TeleportService or private repository writes |
| Purchase receipts | MonetizationService / sole ReceiptHandler | PurchaseId namespace, separate from match rewards |

No helper service may mutate another service's private state or advance MatchService's phase independently.

## 3. MatchPlace dependency and event ordering

### 3.1 Preflight and construction requirements

Before admission:
- Validate actual PlaceId against approved configuration; zero sentinels must fail closed.
- Validate reserved-server identity and secure place access.
- Validate all required modules, configuration and contract versions.
- Fail closed if RewardPolicy, DisconnectPolicy, required gameplay services or map content are missing.
- Keep player admission and gameplay remotes locked until the complete required graph exists.

Construct one shared instance of each owner. Reconcile exact constructors against source before implementation. The proposed dependency graph includes MatchBackend/MatchRecordRepository, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, RoleHistoryStore/RoleService, MapLoader, ObjectiveService, Inventory/Resource/Crafting/Shelter/Threat/Combat/SurvivorState services, MatchResultsRepository, approved RewardPolicy, MatchResultsService, RewardService grant dispatcher, approved DisconnectPolicy, MatchService, ReturnToHubCoordinator and MatchRuntimeService. Monetization is constructed only where receipt processing is supported and must share the one profile owner.

### 3.2 Consumer-before-producer order

Required subscription order:
1. Start PlayerProfileSessionService so it subscribes to MatchArrivalService.PlayerAdmitted.
2. Start RewardService's ProfileLoaded grant dispatcher.
3. Start MatchRuntimeService's RosterCompleted, ProfileLoaded and departure consumers.
4. Start MonetizationService after shared profile/session ownership is available.
5. Start MatchArrivalService last; it produces PlayerAdmitted and RosterCompleted.

Important event semantics: MatchArrivalService emits RosterCompleted inside the final arrival path before it emits PlayerAdmitted for that same final player. RosterCompleted means durable roster arrival completion; it does not mean all profile sessions are loaded. MatchRuntimeService must gate on the exact roster and every required ProfileLoaded acknowledgement.

### 3.3 Readiness gate

No transition to Preparation/Active until:
- durable roster and reserved-server identity are validated;
- every locked roster member is admitted;
- every required profile is loaded under a current lease;
- RoleService commits exactly one threat and the complete survivor assignment;
- MapLoader validates and loads the exact MapId/MapVersion manifest;
- ObjectiveService validates the objective graph;
- every required gameplay service initializes and acknowledges the current MatchId/context revision;
- the match clock/phase configuration is valid.

Ready is revision-bound. Pending blocks progression. Failed enters explicit abort/recovery. Optional services must be marked optional by the manifest; a required dependency cannot be silently downgraded.

## 4. Pre-start roster loss

Current source review found a gap: MatchRuntimeService's PlayerRemoving handling begins only after _started is true. A player can leave after RosterCompleted but before every profile is loaded, leaving startup waiting indefinitely.

Required design:
- Track each roster member through arrival, profile acquisition and readiness.
- A departure before Active must transition to a durable pre-start roster-loss state and block Preparation.
- Never silently reduce the roster or start with a smaller party.
- A reduced-roster continuation, timeout or automatic return requires an explicit policy and a new durable roster revision.
- Infrastructure uncertainty remains Pending/RecoveryPending, not a player forfeit.

Conservative recommendation in existing research is AbortLockedRoster/abort-to-return; this remains proposed and requires owner approval.

## 5. Immutable result and reward protocol

### 5.1 Result authority

MatchService alone determines terminal match outcome. MatchResultsService receives immutable snapshots from required domain services and freezes:
- MatchId, ResultId, ResultDefinitionVersion, result revision/fingerprint;
- locked durable roster revision and map/content version;
- winner/team result and terminal reason;
- one participant record for every locked roster member, including departed/never-admitted categories;
- individual escape/survival/disconnect/participation state and approved contribution summary;
- result/reward/return status references.

After Finalized, no mutation is allowed. A correction requires a separate versioned correction record with audit reason.

### 5.2 Durable reward outbox

Recommended ordering:
1. MatchService determines terminal outcome.
2. MatchResultsService invokes the pure approved RewardPolicy and atomically persists immutable Result + RewardPlan in MatchResultsRepository.
3. RewardService claims per-player GrantDeliveryLedger entries from the same aggregate.
4. RewardService applies each grant through PlayerDataService only while the correct profile lease is held.
7. PlayerDataService commits profile delta and GrantId + canonical payload fingerprint tombstone atomically in the profile key.
8. Dispatcher acknowledges the outbox only after profile-side Applied/AlreadyApplied confirmation.

Grant identity: MatchId + UserId + RewardDefinitionVersion. Same identity/same fingerprint is AlreadyQueued/AlreadyApplied; changed fingerprint is Conflict. PurchaseId is a separate receipt identity. A queued grant is not the same as an applied profile balance update.

A disconnected player remains in the immutable result and keeps any eligible grant obligation. Never write into a departed player's released profile or drop them from the roster because they disconnected.

### 5.3 Reward policy boundary

RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy are versioned policy dependencies and must not be invented by bootstrap code. Existing Research/87/68 proposals can inform owner review but do not constitute approval. No numeric rewards, grace durations, survivor threshold or forfeit rule is approved by this note.

## 6. Individual escape and outcome distinction

The result must distinguish team outcome from each participant's personal outcome. A team win does not mean every survivor escaped. Individual escape requires a dedicated server-authoritative EscapeCoordinator/SurvivorStateService path and an immutable per-player outcome record.

Do not collapse:
- objective graph completion;
- final extraction activation;
- each player's escape confirmation;
- team victory determination;
- individual survivor survival/escape result;
- disconnect/forfeit/infrastructure failure.

The proposed AtLeastOneEscaped team rule in existing research remains a recommendation only. Exact extraction thresholds, rescue eligibility, threat victory, disconnect grace and simultaneous outcome precedence remain owner decisions.

## 7. Per-player return ledger

ReturnToHubCoordinator operates only after the result and reward obligations are durably recoverable under the approved policy.

Each roster member gets an independent ReturnId and state, e.g. Prepared, LaunchPending/LaunchUnknown, Launched, ArrivalVerified, Failed/RetryEligible, Disconnected or RecoveryRequired. A successful TeleportAsync call is not return completion. Destination lobby admission must confirm arrival. One player's failure cannot mark the entire roster returned or erase another player's result.

Return state must remain separate from result and reward state:
- result is immutable;
- reward grant may be queued/applied/pending;
- return may be arrived/failed/pending;
- no one state is inferred from another.

The return flow must use the same server-authoritative, attempt-correlated transfer backend and durable per-player arrival discipline as initial matchmaking.

## 8. Shutdown and cleanup

One shutdown coordinator owns the bounded drain:
- freeze new interactions and phase transitions;
- stop new receipt/reward/return work;
- preserve immutable result, reward outbox and per-player return references;
- drain in-flight per-user profile queues within approved budget;
- release only matching profile lease tokens;
- preserve unresolved transfer/result/grant/return operations;
- destroy match-owned resources in reverse dependency order;
- never delete unresolved or partial records.

No reliance on PlayerRemoving listener order, one BindToClose callback completing before another, or a successful teleport request as proof of durable completion.

## 9. Owner decisions still open

- Abort/partial-roster policy and pre-start loss timeout.
- Threat/survivor disconnect and reconnect grace behavior.
- SurvivorVictoryPolicy and individual escape thresholds.
- RewardPolicy eligibility, formula, amounts and no-contest handling.
- Reward outbox retention, replay horizon and tombstone compaction.
- Return destination, private-party continuity, partial-return wait and retry policy.
- Shutdown drain budget and operator escalation.
- Final PlaceIds and secure place access settings.
- Which optional services/content are in V1.

## 10. Future ideas register

- One match incident timeline joining start token → transfer attempts → arrival → profile lease → readiness → role → objective → escape → result → grant → return.
- Readiness matrix with the exact blocking service/revision and sanitized reason code.
- Player-safe result receipt distinguishing team result, personal escape, grant queued/applied and return state.
- Support tool that links MatchId, ResultId, GrantId and ReturnId without exposing credentials.
- Replay/creator summary that never reveals hidden threat/survivor information.
- Durable recovery queue for incomplete result, reward and return obligations.

## 11. Next ordered work

1. P1 map manifest/catalog finalization and threat/combat/survivor/individual escape contract reconciliation.
2. P1 client/shared protocol, screen-by-screen UX, HUD and accessibility.
3. P1 monetization/progression, analytics/privacy and operational support.
4. P2 animation/model/audio/VFX production briefs and release readiness.
5. Keep all human playtesting gated until fully implemented, operational, monetized and separately authorized.

## 12. Status

- [x] Existing MatchPlace composition and event-order findings consolidated.
- [x] Pre-start roster-loss gap recorded.
- [x] Immutable result, reward outbox and profile lease boundary consolidated.
- [x] Individual escape/team outcome distinction recorded.
- [x] Per-player return ledger and partial-return invariants recorded.
- [x] Shutdown/recovery ownership recorded.
- [ ] Owner policies approved.
- [ ] MatchPlace/Results/Reward/Return API tuples finalized across contracts.
- [ ] Missing source modules implemented under separate authorization.
- [ ] Verification separately authorized.

**No source code was modified. No tests or playtests were run.**


## Exact constructor and readiness follow-on

See [[2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] for the exact source constructor matrix, missing module graph, startup subscription order, readiness gates and source/contract policy-shape mismatches. This supplements the lifecycle/result/reward/return model without changing owner policies.


## Unified durable aggregate reconciliation — 26 December 2026

See [[2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] and [[../API Contracts/MatchResultsRepository - API Contract]]. The proposed V1 durable owner is one MatchResultsRepository aggregate per MatchId. MatchRecordRepository remains limited to initial Lobby-to-Match transfer. The separate RewardOutboxRepository is an alternative/future materialization only, not a second authoritative writer. Return transport remains a separate adapter/facade and owner-policy decision.


## Match lifecycle causality and source-stack verification — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

The audit verifies that PR #14's five-map gameplay graph still uses legacy reward-before-result sequencing and does not compose the single MatchResultsRepository, MatchResultsService, ReturnToHubCoordinator or ShutdownCoordinator. PR #18/#19/#26/#27/#28 develop pieces in distinct draft stacks. The canonical V1 design remains one MatchResultsRepository aggregate per MatchId containing Result, RewardPlan, GrantDeliveryLedger and ReturnLedger. Return progression is per player and need not wait for all grants to be Applied after the plan and return obligations are durable.
