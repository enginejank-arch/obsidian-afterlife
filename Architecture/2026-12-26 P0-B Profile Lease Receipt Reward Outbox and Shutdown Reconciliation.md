# Ruined Season — P0-B Profile Lease, Receipt, Reward Outbox and Shutdown Reconciliation

**Date:** 26 December 2026  
**Status:** Historical P0-B synthesis; retained for source observations and design provenance. Its profile-lifecycle target is superseded by P0-J/P0-K, and its separate outbox model is superseded by P0-E's MatchResultsRepository aggregate. High-level lifecycle/shutdown policy is approved under OD-008–OD-012/OD-018/OD-019; numeric parameters and implementation remain open.  
**Source baseline:** PlayerDataService, PlayerProfileSessionService, MonetizationService, RewardService and both bootstraps on main  
**Execution boundary:** Vault-only design/documentation. No game source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Executive result

The current source has useful profile and receipt primitives, but it does not satisfy the Vault's proposed profile lease, ordered mutation, durable reward and shutdown contracts.

Confirmed source gaps:
- SessionLock is JobId + ExpiresAt only; there is no per-acquisition LeaseToken or durable generation.
- A same-JobId lock can be reacquired while still unexpired.
- Profile mutation captures current time before a yielding UpdateAsync and validates against that captured time.
- RenewSession compares JobId only and can renew a matching lock without proving the lease is still unexpired at transform time.
- ReleaseProfile clears a lock when JobId matches, without proving the exact acquisition or Player instance owns it.
- DataStore writes retry up to three times with fixed waits; there is no per-UserId FIFO queue across all mutations/retries/cache publication.
- RewardTransactions record Type/AppliedAt, not canonical payload fingerprint/version.
- Receipt tombstones record ProductId/GrantedAt, not catalog/grant version or canonical payload fingerprint.
- PlayerProfileSessionService releases a profile on PlayerRemoving.
- RewardService currently attempts grants for all participants through the live profile session; a departed participant may already have had the profile released.
- MatchResultsRepository/MatchResultsService and RewardService's durable grant-ledger dispatcher are absent from source; a separate RewardOutboxRepository is not the proposed V1 authority.
- Cleanup is split between ProfileSessionService, PlayerDataService and bootstrap callbacks; no single shutdown drain coordinator exists.

These are static source observations, not reproduced runtime failures.

## 2. Exact current source behavior

### PlayerDataService

- Opens AFTERLIFE_PlayerProfiles_v1 directly.
- Normalizes SessionLock to JobId and ExpiresAt only; token fields are not preserved.
- _update wraps direct UpdateAsync and retries three times with task.wait(attempt), no jitter or shared per-user queue.
- _updateOwnedSession captures now before calling the yielding _update, then compares only JobId and ExpiresAt against that stale captured time.
- LoadProfile permits reacquisition when existing lock JobId equals the current JobId; it writes the same JobId and a new expiry, with no new acquisition identity.
- RenewSession compares JobId and writes a new expiry without a token fence.
- ReleaseProfile clears SessionLock whenever JobId matches; local maps are cleared even when the persistence result is uncertain.
- GrantRewardTransaction treats an existing transaction ID as idempotent when Type == "Reward"; it does not compare the grant payload.
- GrantPurchase treats an existing PurchaseId as idempotent when ProductId matches; it does not compare catalog/grant version or payload.
- Destroy releases loaded players sequentially and then clears local maps.

### PlayerProfileSessionService

- Match mode subscribes to MatchArrivalService.PlayerAdmitted.
- It emits ProfileLoaded after PlayerDataService.LoadProfile succeeds.
- PlayerRemoving immediately calls PlayerDataService.ReleaseProfile.
- Destroy disconnects listeners and releases loaded profiles again.
- This lifecycle is not coordinated with pending match rewards/outbox operations.

### MonetizationService

- It is the current ProcessReceipt owner.
- Start refuses to overwrite a pre-existing MarketplaceService.ProcessReceipt callback.
- ProcessReceipt validates PlayerId/ProductId/PurchaseId, resolves the server catalog, waits for the player's profile, calls GrantPurchase, and returns PurchaseGranted only after GrantPurchase reports success.
- Missing player, unknown product, profile timeout, grant failure or shutdown returns NotProcessedYet.
- Destroy removes its callback if it still owns the callback reference.
- Catalogs are intentionally empty; there are no live products or real IDs.

### RewardService

- Constructor requires PlayerDataService and RewardPolicy.
- Current AwardMatchRewards accepts MatchId, outcome and mutable MatchService snapshot.
- It loops through the roster and writes via PlayerDataService.GrantRewardTransaction.
- It has no durable outbox for departed participants.
- RewardPolicy source module is missing.
- Later Vault contracts specify immutable Result + RewardPlan + durable per-player grant obligations; that target is not implemented by the current source.

## 3. Single-owner profile architecture

Proposed ownership:
- PlayerDataService: sole durable profile writer, schema migration, profile cache, profile-side operation tombstones.
- ProfileSessionCoordinator/PlayerProfileSessionService: profile acquisition/release lifecycle and ProfileLoaded event; it does not mutate profile fields directly.
- EconomyService: currency/catalog/entitlement semantics; delegates all durable profile mutations to PlayerDataService.
- MonetizationService/ReceiptHandler: one logical ProcessReceipt owner per server process; delegates purchase grants through the same profile writer.
- MatchResultsRepository: canonical durable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate.
- RewardService: claims aggregate grant obligations and applies only through PlayerDataService under the current valid profile lease; acknowledges only after durable profile-side confirmation.
- MatchResultsService: freezes immutable result and RewardPlan; it does not write profile state.
- ShutdownCoordinator: sole persistence-sensitive shutdown owner; freezes, drains, preserves obligations and coordinates lease release.

No service may write profile DataStore keys directly except PlayerDataService.

## 4. Acquisition-scoped lease protocol

### Durable SessionLock proposal

- JobId: current server identity.
- LeaseToken: unpredictable opaque GUID unique to this acquisition.
- LeaseGeneration: monotonic generation for this profile owner.
- AcquiredAt.
- ExpiresAt.
- ProtocolVersion.

Generate LeaseToken and candidate generation outside UpdateAsync and keep the same values across retries of that one acquisition. Never generate a token inside the transform callback because Roblox may invoke it multiple times.

### Acquire

1. Enter the per-UserId FIFO queue.
2. Generate one candidate LeaseToken/generation.
3. Call UpdateAsync.
4. Inside the non-yielding transform, inspect the current lock and evaluate current time at callback execution.
5. Acquire only if the lock is absent or definitively expired under the approved policy; same JobId is not proof of ownership.
6. Write JobId + LeaseToken + LeaseGeneration + AcquiredAt + ExpiresAt.
7. After UpdateAsync returns, verify the returned durable token/generation exactly match the candidate and the lease remains unexpired.
8. Verify the exact Player instance is still current before publishing the profile cache.

### Mutation / renewal / release

Every operation captures exact Player instance, local generation, JobId and LeaseToken. Inside the same profile-key UpdateAsync transform require:
- local active session is still the same acquisition;
- durable JobId matches;
- durable LeaseToken matches;
- durable LeaseGeneration matches;
- ExpiresAt is finite and greater than current time evaluated inside the transform;
- expected profile Revision and operation identity/payload match.

Renewal cannot resurrect an expired lease. Release clears only the exact matching token/generation. A delayed release from an old Player instance cannot clear a newer acquisition even if both sessions share the same JobId.

Legacy JobId-only locks must not be treated as token-owned by new code. A mixed-version rollout is unsafe while old writers still mutate by JobId only; define a controlled server drain/compatibility barrier before the new fence becomes authoritative.

## 5. One FIFO queue per UserId

One per-user queue serializes:
- acquisition and schema migration;
- profile reads tied to the current revision;
- currency, cosmetic, progression and role-history mutations;
- purchase receipt grants;
- match reward grants;
- lease renewal;
- save and release;
- retries and in-memory cache publication.

Rules:
- One queue per UserId; different users may progress independently.
- Retries remain inside the current queue item before the next item starts.
- Cache publication occurs before queue advancement.
- Bounded queue depth and explicit QueueFull behavior.
- Bounded exponential backoff with jitter for transient failures.
- Invalid requests and stale-lease conflicts are not retried.
- No same-UserId re-entrant enqueue-and-wait inside an active queue item.
- Unknown write outcomes remain Pending until cache-bypassing verification or stable-ID replay.
- Queue depth/oldest age/retry class are sanitized operational metrics.

## 6. Canonical idempotency fingerprints

### Reward grant identity

GrantId should include MatchId + UserId + RewardDefinitionVersion + reward category or another canonical unique identity. Envelope includes:
- SchemaVersion;
- GrantId;
- MatchId;
- ResultId/ResultRevision;
- UserId;
- RewardDefinitionVersion;
- server-calculated deltas;
- canonical PayloadFingerprint.

The profile delta and GrantId/fingerprint tombstone commit in the same profile-key UpdateAsync. Same GrantId + same fingerprint returns AlreadyApplied. Same GrantId + different fingerprint returns Conflict.

### Purchase receipt identity

PurchaseId remains the platform receipt identity. Tombstone should include:
- PurchaseId;
- ProductId;
- CatalogVersion;
- GrantDefinitionVersion;
- canonical PayloadFingerprint;
- GrantedAt.

Same PurchaseId/same ProductId/same fingerprint returns AlreadyApplied. Same PurchaseId with changed product/catalog/grant fingerprint returns Conflict and support recovery. Never repoint a historical ProductId to a different grant.

Receipt callback acknowledges PurchaseGranted only after durable grant confirmation. Unknown/unavailable/pending grant returns NotProcessedYet. PromptProductPurchaseFinished is not purchase proof.

### Separation

- Match-earned reward GrantId is not PurchaseId.
- Purchase receipt is never replayed as a match reward.
- Both share the same per-UserId queue and profile writer, but use separate ledgers/namespaces.

## 7. Departed participant reward recovery

Current PlayerRemoving flow releases the profile immediately, while MatchService may resolve the match and RewardService may still grant the entire roster. Listener order is not a valid consistency mechanism.

Proposed protocol:
1. MatchResultsService finalizes immutable result and participant outcomes.
2. MatchResultsService invokes the pure RewardPolicy and commits immutable Result + RewardPlan + GrantDeliveryLedger in MatchResultsRepository.
3. RewardService claims each grant and attempts it only for a participant with a current valid PlayerDataService lease.
5. PlayerDataService applies GrantId/fingerprint under the per-user queue.
6. Dispatcher marks the outbox obligation Applied only after profile-side durable confirmation.
7. Departed/offline participants remain Pending; they are applied when a future valid profile session is acquired.
8. If profile commit succeeds but outbox acknowledgement is uncertain, replay the same GrantId/fingerprint; profile tombstone returns AlreadyApplied.
9. Never grant a departed participant using bare UserId after its lease has been released.

No cross-key atomic transaction is claimed. This is a replay-safe two-ledger protocol.

## 8. Receipt processing ownership

One logical ReceiptHandler/MonetizationService owns developer-product receipt processing per server process. Do not register ProcessReceipt and BindReceiptHandler paths that can both grant the same ProductId.

Current source's ProcessReceipt ownership and conservative NotProcessedYet behavior are retained. The next contract revision must add:
- catalog/grant version and fingerprint;
- per-user queue integration;
- profile lease fencing;
- durable duplicate replay semantics;
- explicit support recovery for changed payload under an existing PurchaseId;
- shutdown behavior that leaves unresolved receipts unacknowledged.

The empty product catalog remains empty until actual Creator Hub IDs and approved grant definitions exist.

## 9. Single shutdown coordinator

One ShutdownCoordinator owns the only persistence-sensitive BindToClose lifecycle.

Proposed order:
1. Enter Draining; freeze new gameplay/economy/profile mutations.
2. Stop new receipt work; unresolved receipt callback returns NotProcessedYet.
3. Stop new result/reward/return work; preserve durable obligations.
4. Stop new profile acquisition.
5. Drain accepted per-user queue operations in FIFO order to an internally budgeted deadline.
6. Reconcile known outcomes; preserve unknown outcomes as Pending.
7. Release only exact matching LeaseToken/LeaseGeneration after the user's queue is settled.
8. If unresolved, preserve operation/outbox identity and allow the lease to expire; do not clear an uncertain or newer lease.
9. Destroy services in reverse dependency order.
10. Emit sanitized aggregate drain status and correlation IDs.

Roblox documents that BindToClose callbacks run in parallel when multiple callbacks are registered and the server waits at most 30 seconds. One orchestrator must own ordering and leave headroom below the hard bound. Exact internal deadline, queue capacity, retry budget, concurrency and lease duration remain owner decisions.

## 10. Cross-contract changes required

- PlayerDataService contract: exact SessionLock token/generation schema, acquisition/mutation/renewal/release tuples, queue API and fingerprint tombstones.
- PlayerProfileSessionService contract: lifecycle intent to one session/shutdown coordinator; no independent competing release.
- RewardService contract: remove mutable MatchService snapshot grant path from the future design; accept immutable Result/RewardPlan and create durable outbox obligations.
- MonetizationService/EconomyService contract: receipt callback owner, ProductId→immutable grant mapping and PurchaseId fingerprint semantics.
- MatchPlaceBootstrap contract: construct one shared profile owner and one receipt callback owner; start recovery consumers before MatchArrivalService.
- ShutdownCoordinator contract: freeze/drain/release and unresolved obligation preservation.
- Existing research 84/65/72 remains the technical source baseline; do not duplicate it.

## 11. Future ideas

- Profile session timeline with token generation/revision but no token exposure.
- Queue health dashboard with oldest age, retry and saturation.
- Reward receipt viewer linking ResultId → GrantId → profile revision → outbox acknowledgement.
- Receipt support lookup by PurchaseId and immutable grant fingerprint.
- Shutdown drain report with per-domain pending counts and recovery links.
- Profile schema migration manifest with old-writer drain gate.
- Offline reward delivery status in next lobby session.

## 12. Owner decisions still open

- Lease duration and renewal cadence.
- Queue capacity, concurrency, retry budgets and backoff limits.
- Legacy JobId-only lease migration/drain window.
- Reward replay/tombstone retention and archive horizon.
- Receipt dispute/refund support window.
- Shutdown internal deadline and unresolved-queue policy.
- Offline reward application timing and player-facing messaging.
- Whether receipt processing is required in MatchPlace or only LobbyPlace.
- Final reward policy and grant definitions.

## 13. Status

- [x] Current profile lease and DataStore mutation code statically inspected.
- [x] Current receipt callback ownership and grant flow inspected.
- [x] Reward-after-departure conflict recorded.
- [x] Lease token/generation and FIFO queue protocol reconciled.
- [x] Reward/receipt fingerprint namespaces separated.
- [x] Durable reward outbox and departed participant recovery reconciled.
- [x] Single shutdown coordinator and platform constraints documented.
- [ ] Owner approval of lease, queue, retention and shutdown values.
- [ ] PlayerDataService/ProfileSession/Reward/Monetization contracts fully reconciled.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No source files were changed. No tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Durable reward authority correction — 26 December 2026

The initial P0-B synthesis described a separate RewardOutboxRepository. Source Research/88 and [[../API Contracts/MatchResultsRepository - API Contract]] now provide the more cohesive V1 proposal: MatchResultsRepository is the sole per-MatchId durable owner of immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. Reward delivery remains a two-ledger protocol against PlayerDataService, but there is no second authoritative outbox store. The separate RewardOutboxRepository document is retained only as a future materialization/scaling alternative.


## Result aggregate ownership follow-on

The profile-side grant handshake now targets [[../API Contracts/MatchResultsRepository - API Contract]] as the authoritative MatchId aggregate. RewardOutboxRepository is retained as a non-authoritative future materialization option. The durable profile delta + GrantId/fingerprint tombstone remains atomic within PlayerDataService; MatchResultsRepository acknowledges Applied only after that profile-side confirmation.


## Dedicated role-fairness store boundary correction — 26 December 2026

Current source RoleService uses a separate RoleHistoryStore backed by AFTERLIFE_RoleHistory_v1; it does not store role fairness history in PlayerDataService. See [[2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] and [[../API Contracts/RoleHistoryStore - API Contract]]. The PlayerDataService per-UserId profile FIFO/lease protocol does not automatically apply to RoleHistoryStore. RoleHistoryStore remains a separate single-writer fairness domain with its own per-user version and per-match claim/commit protocol. Its M_<MatchId> tombstone retention is an owner decision.


## PlayerProfileSessionService lifecycle contract follow-on

Added [[../API Contracts/PlayerProfileSessionService - API Contract]]. It records current Lobby/Match profile load behavior, consumer-before-producer event ordering, hard-coded retry values, immediate PlayerRemoving release and duplicate Destroy release. The target delegates exact lease release through PlayerDataService's FIFO queue and ShutdownCoordinator; it does not hold departed profiles open for future reward delivery because MatchResultsRepository preserves offline grants.


## Owner approval reconciliation — OD-008–OD-012 and OD-018–OD-019 — 27 December 2026

The owner has approved the architecture and policy boundaries previously listed as pending:

- **OD-008:** each successful profile acquisition receives an opaque LeaseToken and monotonically increasing LeaseGeneration; renewal, mutation and release verify both.
- **OD-009:** drain legacy JobId-only writers before token fencing becomes authoritative; do not run old and new writer protocols concurrently for one profile.
- **OD-010:** lease, queue, retry and backoff values are bounded/configurable and must be set from operational targets/evidence; numeric production values are not yet selected.
- **OD-011:** one FIFO mutation queue per UserId covers all profile mutation categories; retries remain inside the queued operation and use stable operation identity/fingerprints.
- **OD-012:** durable reward obligations survive disconnect; profile grant and stable GrantId/fingerprint commit atomically under a valid lease.
- **OD-018:** one process-wide ShutdownCoordinator owns shutdown and the sole BindToClose registration; participants cannot race independent shutdown paths.
- **OD-019:** shutdown/drain budgets are bounded and configurable with headroom; deadline expiry never turns unresolved work into success.

The old owner-approval checkbox for these architecture directions is superseded as approved. Remaining open items are parameter selection, receipt/refund support windows, retention/compaction values, exact per-place receipt surface, final product/grant definitions and complete contract tuple reconciliation. These are not reasons to weaken the approved ownership/fencing/ordering guarantees. Runtime implementation and verification remain separately gated.
