# AFTERLIFE — Disconnected Reward Outbox and Profile Reconciliation Design

> **Architecture status:** Retained as an alternative/future materialization proposal only. Source Research/88 and the current V1 design use MatchResultsRepository as the single per-MatchId authority for Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. Do not implement this as a second authoritative V1 store.

**Date:** 2026-12-26  
**Status:** Proposed architecture for owner review; no implementation.  
**Source baseline:** `enginejank-arch/Afterlife` main @ `591ec2adbf6d1880f5cb1466d41c02112cfcf832`.

## Decision summary

This note preserves a separate durable per-participant outbox as an alternative/future materialization option. The current V1 proposal keeps the canonical Result, RewardPlan, GrantDeliveryLedger and ReturnLedger in MatchResultsRepository. RewardService only dispatches those persisted obligations through PlayerDataService when the participant has a valid profile lease. A separate queue may materialize the canonical ledger for scale, but must not become a competing authority.

This preserves a single profile writer, avoids writing into a profile owned by another server, and removes the unsafe dependency on PlayerRemoving listener order.

This is a proposal. It does not authorize source implementation or select owner-only reward, disconnect, partial-roster or retention policies.

## 1. Verified source facts

- MatchPlaceBootstrap currently starts PlayerProfileSessionService and MonetizationService, then MatchArrivalService.
- It does not construct/start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService.
- MatchRuntimeService subscribes to RosterCompleted and ProfileLoaded; ProfileSessionService subscribes to PlayerAdmitted. Both consumers must be started before MatchArrivalService.
- MatchArrivalService fires RosterCompleted inside the final arrival handler before PlayerAdmitted for that final player. The later ProfileLoaded event can satisfy the last readiness gate.
- MatchRuntimeService only routes PlayerRemoving to MatchService after `_started` is true. There is no explicit pre-start roster-loss state.
- PlayerProfileSessionService releases a profile on PlayerRemoving.
- MatchService may resolve immediately on a disconnect and calls RewardService for the complete assignment set.
- RewardService calls PlayerDataService:GrantRewardTransaction for every participant.
- PlayerDataService reward mutation uses `_updateOwnedSession`, which requires the player instance to remain in Players and the profile to remain loaded in this server's session maps.
- The current profile reward duplicate check validates transaction type but does not compare the repeated grant payload to the original payload.
- MatchService currently passes a mutable match snapshot/outcome to RewardService, while the MatchResults/ReturnToHub contract requires a finalized immutable result.
- MatchBackend directly owns the transfer DataStore and UpdateAsync transitions; the vault MatchRecordRepository contract assigns storage ownership to that repository.

## 2. Recommended ownership

| Component | Sole responsibility |
|---|---|
| MatchService | Match phase and terminal outcome authority |
| MatchResultsService | Immutable result validation, finalization and durable result reference |
| RewardPolicy | Pure versioned reward calculation invoked by MatchResultsService |
| MatchResultsRepository | Canonical per-MatchId Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate |
| RewardService | Claims and delivers persisted GrantDeliveryLedger obligations through PlayerDataService |
| PlayerDataService | Only writer of persistent player profile mutations |
| PlayerProfileSessionService | Profile lease acquisition/release and readiness events |
| ReturnToHubCoordinator | Per-player return transfer orchestration and recovery |
| MatchBackend | Public transfer orchestration facade |
| MatchRecordRepository | Sole durable match/transfer record persistence dependency (proposed) |

## 3. Grant identity and envelope

Use a stable key:

`GrantId = MatchId + ":" + UserId + ":" + RewardDefinitionVersion`

Persist an immutable envelope with SchemaVersion, GrantId, MatchId, ResultId, UserId, RewardDefinitionVersion, role/outcome references, server-calculated grant deltas, canonical payload fingerprint, CreatedAt and result revision.

The client never supplies grant amounts, role, outcome, contribution or identity. A repeated GrantId with the same fingerprint is AlreadyQueued/AlreadyApplied. A repeated GrantId with a different fingerprint is Conflict.

## 4. Durable outbox protocol

1. MatchService determines the terminal outcome.
2. MatchResultsService validates and finalizes the immutable result.
3. RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization.
4. MatchResultsRepository persists the canonical GrantDeliveryLedger obligation idempotently. A separate RewardOutboxRepository may only materialize this state as a non-authoritative queue; it must not become a second V1 writer.
5. The match may proceed only when all required obligations are durable or an explicit owner-approved non-reward status is recorded.
6. A dispatcher applies the grant through PlayerDataService only while the correct profile lease is held.
7. PlayerDataService persists the profile delta and a GrantId + payload fingerprint tombstone in the same profile-key UpdateAsync.
8. Only after profile persistence is confirmed does the dispatcher mark the outbox record Applied.
9. If the server crashes between steps 7 and 8, replay sees the profile tombstone and acknowledges without double-awarding.

Do not assume atomic transactions across the outbox key and profile key. Safety comes from immutable grant identity, profile-side idempotency and replay.

## 5. API semantics to design

RewardOutboxRepository:
- PutGrant(envelope) → Queued, AlreadyQueued, Conflict, Pending, Unavailable.
- GetPendingGrants(userId, cursor, pageSize) → page, cursor, status.
- AcknowledgeApplied(grantId, payloadFingerprint, profileRevision) → Applied, AlreadyApplied, Conflict, Pending.
- GetGrant(grantId) → envelope/status.
- ArchiveEligibleGrants(policyVersion) → bounded result; only after owner-approved retention and profile tombstone guarantees.

PlayerDataService:
- ApplyDurableRewardGrant(player, envelope) → Applied, AlreadyApplied, Conflict, ProfileNotLoaded, SessionLost, Pending, Unavailable.
- The operation must use the active profile session lease and compare the canonical payload fingerprint.
- A duplicate ID with a different payload must fail closed.

RewardService:
- DispatchPendingGrants() claims and delivers persisted GrantDeliveryLedger obligations; it does not calculate rewards or create a competing durable ledger.
- OnProfileLoaded(player) retries obligations only under the current valid PlayerDataService lease.
- "QueuedDurably" must never be displayed as "balance applied."

## 6. Result and return order

The canonical order is:

`Terminal outcome → immutable result → durable grant obligations → profile application/reconciliation → return orchestration → per-player return reconciliation → cleanup`

The current MatchService directly calls RewardService with a mutable snapshot. That source path does not yet satisfy the immutable-result contract. Future integration should change the contract boundary before wiring the runtime.

A player who disconnects must retain a durable reward obligation. A failed return must not erase a result or trigger a second grant. The result remains the canonical record even when a grant or return is pending.

## 7. MatchPlace startup and shutdown

Construction order:
1. MatchRecordRepository + MatchBackend facade.
2. PlayerDataService.
3. MatchArrivalService + PlayerProfileSessionService.
4. RoleHistoryStore + RoleService.
5. MapLoader + ObjectiveService.
6. RewardOutboxRepository + dispatcher.
7. Approved RewardPolicy + RewardService.
8. MatchResultsService.
9. Approved DisconnectPolicy + MatchService.
10. ReturnToHubCoordinator.
11. MatchRuntimeService.
12. MonetizationService.

Listener order:
1. PlayerProfileSessionService.
2. RewardService grant-delivery ProfileLoaded listener.
3. MatchRuntimeService readiness/departure listeners.
4. MonetizationService.
5. MatchArrivalService last.

Shutdown should stop new actions, preserve result and grant obligations, drain receipts/returns, ensure pending outbox writes are durable, then release profile leases and destroy dependencies in reverse order. Unresolved durable records remain recoverable.

## 8. Additional source gaps

- Pre-start roster member departure can leave MatchRuntimeService waiting forever; define owner-approved abort/partial-roster policy and an observable readiness state.
- MatchService's reward retry is in-memory and bounded; it is not a restart recovery source.
- PlayerDataService has no explicit per-user serialized mutation queue across concurrent callers. Roblox's player-data guidance warns that out-of-order retries can apply an older mutation after a newer one.
- Retry delays should be bounded and jittered; never map uncertain persistence to NotFound or success.
- Map manifest compilation must target MapLoader/ObjectiveService's exact Folder/Configuration and attribute schema.
- Trusted world interaction adapters must validate server-side player state, role, distance, timing, instance ancestry and rate. Client prompts are not authorization.

## 9. Match record persistence recommendation

Keep MatchBackend as the stable orchestration facade used by lobby and arrival services, but make MatchRecordRepository its one private persistence dependency. Preserve the current `AFTERLIFE_MatchTransfers_v1` schema/key contract until an explicit migration plan exists. Never let both modules write the same keys.

## 10. Future ideas

- Participant-facing "earned / saving / applied" reward state with honest language.
- Authorized support view linking MatchId → ResultId → GrantId → profile revision.
- Rejoin/recovery surface for a player whose result is finalized while their reward is pending.
- A versioned reward policy registry with a dry-run economy model before numeric values are approved.
- A readiness matrix that reports which dependency gate is blocking the match.
- A creator-safe recap derived from immutable aggregate events with hidden-role privacy.
- Per-user ordered profile mutation queue and bounded shutdown drain.
- A lifecycle incident timeline joining initial transfer, admission, profile, role, objective, result, reward and return.

## 11. Owner decisions still required

- Reward formula and RewardDefinitionVersion governance.
- Threat disconnect outcome and survivor disconnect/rejoin semantics.
- Partial roster policy before match start.
- Maximum result/reward recovery window and archival/retention.
- Return destination and private-party continuity after partial return.
- Startup failure fallback and player-facing communication.
- Shutdown drain budget and operator escalation.

## 12. Status

- [x] Static source lifecycle reconciled.
- [x] Disconnected-player reward failure path documented.
- [x] Durable outbox design proposed.
- [x] Profile-side fingerprint/idempotency requirement recorded.
- [x] MatchPlace construction and listener order proposed.
- [x] Future ideas recorded.
- [ ] Owner approval.
- [ ] Related API contracts reconciled.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.

**No source implementation, testing, Studio execution, playtesting, publishing or deployment occurred.**

---
## Profile lease fencing dependency — 2026-12-26

The reward outbox protocol depends on a stronger PlayerDataService lease contract than the current source provides. Current SessionLock stores JobId + ExpiresAt; current owned-session writes and release do not compare a unique per-acquisition token. Before an outbox dispatcher is implemented, PlayerDataService must use a fresh LeaseToken/generation for every profile acquisition and compare it inside the profile-key UpdateAsync transform. Otherwise an old same-server operation may collide with a later acquisition for the same UserId.

The dispatcher must enqueue through the same per-user serialized profile mutation queue as rewards, receipts, spends and cosmetic changes. Queue ownership includes transient retries and publication of the returned in-memory profile snapshot. Never apply an outbox grant by UserId alone.

The profile-side GrantId/fingerprint tombstone and the outbox acknowledgement protocol also require a replay horizon. A tombstone cannot be compacted while any pending/archived result or outbox entry may replay its GrantId. Owner approval is required for replay cutoff, archival proof, dispute window and tombstone retention.

See [[Profile Lease Fencing Ordered Persistence and Shutdown Design]]. No implementation or verification performed.
