# 84 - AFTERLIFE Profile Lease Protocol, Ordered Persistence Queue, Receipt/Reward Idempotency and Shutdown Design

**Date:** 2026-12-26  
**Phase:** P0 architecture/design only.  
**Source baseline:** Research/83 and current main branch PlayerDataService/PlayerProfileSessionService.  
**No implementation, tests, Studio/runtime execution or playtesting.**

## 1. Executive decision proposal

Adopt one profile actor per UserId per server, backed by an acquisition-scoped durable lease token and one ordered mutation queue. Every mutation, renewal and release must prove the same lease token and unexpired durable lock inside the UpdateAsync transform. Durable reward and receipt grants use stable operation identities and canonical payload fingerprints. A separate durable reward outbox handles disconnected participants; it is acknowledged only after profile-side durable confirmation. One shutdown coordinator freezes mutations, drains queues within the platform's 30-second shutdown bound and token-fences lease release.

This is a recommended protocol, not an owner-approved implementation. Lease duration, renewal cadence, queue limits, retry budgets, retention horizons and migration window remain owner decisions.

## 2. Official platform constraints and design consequences

Roblox Creator Hub documentation currently establishes:
- UpdateAsync transform callbacks cannot yield and may be called multiple times until saved or the transform returns nil. Keep transforms deterministic and free of external side effects.
- UpdateAsync reads current state before writing and consumes both read and write budgets.
- DataStore best practices require retries in order per key. An older failed request retried after a newer request can overwrite newer state, even when UpdateAsync is used.
- Failed writes can have unknown outcomes: the backend may have committed despite the server not receiving a successful response. Verify before replaying non-idempotent effects.
- Roblox's player-data reference describes per-key queues with retries executed within the queue, and session locking to prevent stale concurrent profile writers.
- GetAsync normally caches for four seconds; use GetAsync with UseCache=false for immediate verification after uncertain writes.
- DataStore request queues are bounded (current docs list 30 queued requests per queue); overload can drop requests.
- BindToClose callbacks run in parallel when multiple are registered, and the server waits at most 30 seconds before shutdown.

Sources:
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/reference/engine/classes/DataModel

## 3. Current source defects this protocol closes

PlayerDataService currently persists SessionLock.JobId + ExpiresAt only. It has no per-acquisition token. LoadProfile permits same-JobId reacquisition. _updateOwnedSession captures now before yielding UpdateAsync and uses it inside the transform. RenewSession compares JobId only. ReleaseProfile clears a lock if JobId matches, without exact Player/token identity. No per-UserId FIFO queue exists. RewardTransactions store Type/AppliedAt without payload fingerprint/version. Receipts store ProductId/GrantedAt without catalog/grant version/fingerprint.

PlayerProfileSessionService releases on PlayerRemoving. RewardService tries to grant all match participants through a profile operation requiring a live loaded Player. A departed participant can therefore lose reward progress or leave the result pending.

## 4. Durable lease record and local session record

### Durable SessionLock
Proposed fields:
- ProtocolVersion: integer;
- JobId: server JobId;
- LeaseToken: opaque GUID, newly generated for each successful acquisition;
- LeaseGeneration: monotonic or opaque acquisition generation;
- AcquiredAt: Unix seconds;
- ExpiresAt: Unix seconds;
- OwnerSessionId: optional server-generated diagnostic correlation ID (not authority beyond LeaseToken).

Never expose LeaseToken or session internals to clients.

### Local session record
Keyed by UserId:
- exact Player Instance reference;
- UserId;
- JobId;
- LeaseToken;
- LeaseGeneration;
- local state: Acquiring | Active | Draining | Lost | Released;
- latest durable ProfileRevision;
- queue object and queue depth/oldest age;
- last successful renewal timestamp;
- pending stable operation IDs.

The token is generated before the UpdateAsync call and remains stable across callback retries. Never generate a different token inside the callback because Roblox can invoke the transform more than once.

## 5. Lease acquisition protocol

1. Validate exact Player instance is still parented to Players and no local session already owns the UserId.
2. Enqueue acquisition in that UserId's queue.
3. Generate one candidate LeaseToken and LeaseGeneration outside UpdateAsync.
4. Call UpdateAsync on the profile key.
5. Inside the non-yielding transform, read current SessionLock and current time.
6. If another unexpired token owns the profile, do not acquire; return unchanged state and classify Locked.
7. If lock is absent or expired, write the candidate JobId/token/generation/acquisition/expiry fields.
8. If the transform sees the same candidate token due to callback retry, preserve the same acquisition rather than create a new generation.
9. After UpdateAsync returns, verify returned durable token/generation exactly match candidate and verify Player identity remains current.
10. If the call outcome is uncertain, perform a cache-bypassing verification read. If token matches, treat acquisition as committed; if another token owns it, classify Lost/Locked; if unavailable, return Pending and do not publish a writable session.
11. Normalize profile, publish it to local cache only after successful token confirmation, and start heartbeat tied to this exact local session record.

Same JobId is not sufficient ownership. A rejoin in the same server process is a new acquisition and receives a new token.

## 6. Mutation protocol and ordered queue

Every profile mutation must enter the same per-UserId FIFO queue:
- acquisition/migration;
- currency/XP/stat grants;
- receipt grants;
- reward grants;
- spends/purchases;
- cosmetic ownership/equip;
- lease renewal;
- save;
- release.

Queue semantics:
- one active operation per UserId;
- retries remain inside the active queue item and finish before the next item starts;
- stable operation ID is reused for every retry;
- no same-UserId re-entrant wait from inside an active queue item;
- different UserIds may proceed independently;
- bounded queue depth and admission policy;
- observable depth, oldest age, operation class and retry state without exposing profile contents/tokens;
- exponential backoff with random jitter and maximum delay/attempt budget;
- no retry for invalid input, stale lease or definitive conflict;
- unknown write outcome is Pending until verified or safely replayed;
- QueueFull is distinct from DataStoreUnavailable.

### Mutation transform
Before applying any delta inside UpdateAsync:
1. Verify local session record still points to the exact Player instance.
2. Verify local state is Active (or a specifically allowed Draining operation).
3. Verify durable JobId equals local JobId.
4. Verify durable LeaseToken and LeaseGeneration exactly match local session.
5. Compute current time inside the transform and require ExpiresAt > current time.
6. Validate stable OperationId, operation type and canonical PayloadFingerprint.
7. If operation ID exists with same fingerprint, return unchanged profile and classify AlreadyApplied.
8. If operation ID exists with a different fingerprint/type, return unchanged profile and classify Conflict.
9. Otherwise apply the delta and write operation tombstone/fingerprint/version in the same profile-key update.
10. Return the committed profile and publish it only if local Player/token still match and returned revision is not older than the current cached revision.

A post-write Player identity check alone is not a fence; the durable transform must reject stale tokens before mutation.

## 7. Lease renewal and release

### Renewal
- Enqueue in the same UserId queue.
- Require exact Player and local token.
- Inside UpdateAsync verify JobId, token, generation and current non-expired lease.
- Extend expiry only for the same active lease.
- If lease is already expired or replaced, return SessionLost; do not silently renew/reacquire with old token.
- Transient persistence failure returns Pending; player remains protected from writes until renewal is confirmed within the owner-approved safety window.

### Release
- Enqueue after all earlier operations for that UserId.
- Verify exact Player instance and local token/generation.
- Inside UpdateAsync clear SessionLock only when durable JobId/token/generation match and lease is the expected acquisition.
- Stale release must be a no-op and return SessionLost/Conflict, never clear a newer lease.
- Remove local profile cache only after release result is resolved or the local session is marked Lost/Draining with no further mutation authority.
- If shutdown cannot confirm release, leave lease to expire; never clear another server's lock.

## 8. Stable operation envelopes

Every grant/spend/purchase operation carries:
- OperationSchemaVersion;
- OperationId;
- OperationType;
- UserId;
- SourceId (MatchId, PurchaseId, CraftId, etc.);
- DefinitionVersion;
- CanonicalPayloadFingerprint;
- immutable deltas/entitlements;
- CreatedAt;
- optional correlation ID.

The profile update stores the tombstone/fingerprint and the value change atomically. Same ID + same fingerprint = AlreadyApplied. Same ID + different fingerprint = Conflict. Unknown outcome = Pending until verified. Never generate a new ID for a retry.

### Reward identity
GrantId = stable versioned identity derived from MatchId + UserId + RewardDefinitionVersion (with a schema-safe canonical format). ResultId and MatchId remain explicit fields. Grant envelope includes participant role, immutable outcome, validated contribution snapshot, deltas and fingerprint.

### Receipt identity
PurchaseId remains Roblox's unique receipt identity. Persist PurchaseId + ProductId + ProductKey + CatalogVersion + GrantDefinitionVersion + canonical payload fingerprint in the same profile update as the grant. Old ProductIds must keep their immutable grant definition available for replay. Product kill switch stops new prompts, not old receipt resolution.

## 9. Durable reward outbox and departed participants

A separate RewardOutboxRepository owns durable pending grant obligations independently of the live Player profile. It stores one immutable envelope per (ResultId, UserId, GrantId).

Protocol:
1. Persist immutable match result and all participant grant envelopes.
2. Outbox dispatcher finds pending grant.
3. If participant is not currently in a valid profile session, leave grant Pending.
4. When a future authorized PlayerDataService session loads, enqueue ApplyDurableRewardGrant(player, envelope).
5. Profile owner validates exact Player and lease token and commits delta + GrantId fingerprint tombstone atomically.
6. Dispatcher acknowledges outbox only after Applied or AlreadyApplied confirmation.
7. If outbox acknowledgement fails after profile commit, replay sees tombstone and acknowledges without double grant.
8. Conflicting fingerprint is quarantined for support; never auto-overwrite.
9. Result/outbox retention and tombstone compaction must guarantee no valid replay can outlive its tombstone.

No cross-key atomic transaction is assumed. The profile tombstone is the idempotency anchor. A userId-only method that bypasses the active lease is prohibited.

## 10. Tombstone retention and compaction

Do not prune GrantId tombstones while a result/outbox/archive can replay those IDs. For developer-product receipts, the platform documentation does not give a simple finite maximum replay age suitable for arbitrary tombstone pruning. Preserve a durable receipt ledger/archive or define a verified platform/support horizon before compaction.

Before compacting any ledger, explicitly define:
- maximum result/outbox replay age;
- receipt replay and support/refund dispute horizon;
- archival durability and lookup method;
- schema/grant version compatibility;
- operator recovery procedure;
- proof that no remaining source can replay the old ID.

No retention duration is invented here.

## 11. Shutdown protocol

One shutdown coordinator owns the only BindToClose callback for persistence-sensitive services. Roblox documents that multiple BindToClose callbacks run in parallel and the server waits at most 30 seconds.

Proposed sequence:
1. Transition Running → Draining exactly once.
2. Reject new lobby/match/economy/crafting mutations.
3. Stop new match admissions and begin safe result/return handoff.
4. Let in-flight receipt callback return NotProcessedYet if durable grant cannot finish; never acknowledge unresolved receipts.
5. Stop scheduling new heartbeat renewals after queued operations are accounted for.
6. Drain per-user queues in FIFO order within a bounded internal budget.
7. Persist/confirm immutable result and pending outbox obligations.
8. Release each lease only with exact Player/token/generation.
9. Leave unconfirmed release to expiry; preserve pending obligations.
10. Destroy services and emit sanitized aggregate shutdown status.

Internal deadline must be strictly below 30 seconds and leave time for cleanup. Exact deadline, queue capacity and drain concurrency require owner approval and load modeling. Do not register independent BindToClose callbacks that race cleanup.

## 12. Migration from current JobId-only lease

Old source ignores LeaseToken. A new token-aware writer cannot protect against an old writer that still mutates by JobId alone. Mixed-version rollout is unsafe unless old writers are drained or fenced.

Recommended migration:
1. Freeze schema changes and deploy a version that can read both old and new lock records but does not yet rely on token enforcement.
2. Drain all servers running old PlayerDataService code; verify no old JobId-only writer remains.
3. Enable token-fenced acquisition/mutation/release with a LeaseProtocolVersion marker.
4. Reject/hold any profile still carrying an unexpired legacy lease until it expires or is reconciled by an approved recovery path.
5. Backfill LeaseToken only through a valid new acquisition, not by inventing ownership for an old session.
6. Remove legacy compatibility only after owner-approved observation window and support recovery.
7. Never dual-write two profile systems or allow an old build to write through the new lease.

Exact rollout/rollback and server drain authority require owner approval.

## 13. Required API surface (design-only)

- AcquireProfile(player) -> Acquired | AlreadyOwned | Locked | Pending | InvalidPlayer | Unavailable
- ApplyProfileMutation(player, envelope) -> Applied | AlreadyApplied | Conflict | SessionLost | QueueFull | Pending | Unavailable
- ApplyDurableRewardGrant(player, envelope) -> Applied | AlreadyApplied | Conflict | ProfileNotLoaded | SessionLost | Pending | Unavailable
- ApplyReceiptGrant(player, receiptEnvelope) -> Applied | AlreadyApplied | Conflict | SessionLost | Pending | Unavailable
- RenewProfileLease(player) -> Renewed | SessionLost | Pending | Unavailable
- ReleaseProfile(player, reason) -> Released | AlreadyReleased | SessionLost | Pending | Unavailable
- GetProfileSessionStatus(userId) -> sanitized local state/queue diagnostics (no token exposure)
- BeginShutdownDrain(reason) -> Draining status and bounded aggregate result

No API is implemented by this document.

## 14. Owner decisions still open

- Lease duration, renewal cadence and safety margin.
- LeaseGeneration format and token rotation.
- Queue capacity, max retries, backoff/jitter and overload policy.
- Shutdown internal deadline, concurrency and mutation freeze semantics.
- Outbox/result retention, receipt archive and tombstone compaction horizon.
- Legacy server drain and migration/rollback process.
- Support/refund dispute window and conflict escalation.
- Whether any non-profile store may accept durable obligations.

## 15. Acceptance criteria (not executed)

- Stale token cannot mutate, renew or release a newer session.
- Same-server rejoin receives a different acquisition token.
- Expiry is evaluated inside every transform.
- All operations for one UserId serialize across retries and cache publication.
- Unknown write outcomes resolve to Applied/AlreadyApplied/Conflict/Pending without duplicate grant.
- Departed participants retain durable pending reward obligations.
- Receipt PurchaseId fingerprint is immutable and versioned.
- Tombstones cannot be pruned while replay remains possible.
- Shutdown stops new mutations, drains queues and token-fences release under the 30-second platform limit.
- Old and new writer versions cannot race profile leases.

No tests were executed. These are design acceptance criteria only.

## 16. Status

- [x] Current source profile lease and reward path re-read.
- [x] Official UpdateAsync, queue ordering, unknown write outcome and BindToClose constraints researched.
- [x] Acquisition token and per-user queue protocol specified.
- [x] Reward outbox, receipt fingerprint and retention semantics specified.
- [x] Mixed-version migration hazard documented.
- [x] Shutdown state machine and owner decisions listed.
- [ ] Owner approval.
- [ ] API contract reconciliation.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.
