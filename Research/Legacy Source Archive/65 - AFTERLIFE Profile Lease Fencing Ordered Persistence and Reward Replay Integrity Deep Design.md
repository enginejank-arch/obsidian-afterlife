# 65 - AFTERLIFE Profile Lease Fencing, Ordered Persistence and Reward Replay Integrity Deep Design

**Date:** 2026-12-26  
**Mode:** Read-only source audit, platform research and implementation-design refinement.  
**Execution boundary:** No source implementation, tests, playtests, Roblox Studio/runtime execution, publishing or deployment.

## 1. Scope and result

This note advances P0 task 1: acquisition-scoped profile lease fencing, per-user ordered persistence, durable reward delivery and safe tombstone retention.

The latest source tree was inspected directly at main. Relevant files:
- src/server/Services/PlayerDataService.lua
- src/server/Services/PlayerProfileSessionService.lua
- src/match/MatchPlaceBootstrap.server.lua
- src/server/WaitingRoomBootstrap.server.lua
- Research/52, Research/54 and Research/59

This is a source-grounded design refinement, not a claim that any change was implemented or verified.

## 2. Current source facts

### 2.1 Lease is JobId-scoped, not acquisition-scoped

PlayerDataService currently persists SessionLock with JobId and ExpiresAt only. normalizeProfile drops any unknown token field. LoadProfile permits a lock owned by the same JobId to be replaced, and the successful acquisition does not create a unique per-acquisition identifier.

_updateOwnedSession captures now before the yielding UpdateAsync request, then checks only JobId and the captured expiry. RenewSession checks JobId but does not compare a unique token or reject an already-expired lease inside the transform. ReleaseProfile clears any lock with the same JobId, without checking which Player instance or acquisition owns it.

The local _sessionGenerations counter fences a heartbeat task in this process only. It is not a durable lease identity.

### 2.2 Mutations are not serialized by user key

_update calls UpdateAsync directly. It retries three times with fixed increasing waits, but has no per-user FIFO queue spanning acquisition, renewal, reward, purchase, spend, release, retry and cache publication.

A profile response is normalized and published to the in-memory cache after the yielding request. Two operations can therefore return and publish their snapshots in a different order from the intended logical mutation order. A successful older response must never overwrite a newer local profile snapshot.

### 2.3 Reward identity is incomplete

GrantRewardTransaction accepts UserId rather than a Player plus current lease envelope. It requires a loaded in-server profile session. Its RewardTransactions entry stores Type and AppliedAt, but no canonical payload fingerprint, reward definition version or applied profile revision. A repeated transaction ID with a changed reward payload can be treated as already applied.

PlayerProfileSessionService releases the profile on PlayerRemoving. MatchRuntimeService independently handles the same event after match start. RewardService iterates the full roster but cannot durably apply a departed participant's reward after that profile session has been released.

### 2.4 Shutdown ownership is fragmented

Both bootstraps have cleanup paths that destroy multiple services. PlayerProfileSessionService also releases loaded profiles during Destroy, while PlayerDataService owns lease mutation. A single coordinator must own the order of freeze, drain, outbox preservation, lease release and destruction. Cleanup must not race with an unresolved queue operation.

## 3. Required invariants

1. Every successful profile acquisition receives one unpredictable LeaseToken generated once before its acquisition UpdateAsync attempt.
2. Durable SessionLock contains JobId, LeaseToken and ExpiresAt. Legacy locks without LeaseToken are never treated as owned by the new code.
3. Every profile mutation, renewal and release is fenced by the exact JobId + LeaseToken pair. Expiry is checked inside the UpdateAsync transform using current time at callback execution.
4. A stale Player instance, stale local generation or stale LeaseToken cannot publish cache state or release a newer acquisition.
5. All mutations for one UserId execute in one FIFO queue. Retries remain inside the queue slot; a later operation cannot overtake an unresolved earlier operation.
6. The queue includes the publication of the committed profile snapshot into the local cache, not just the DataStore request.
7. Stable operation IDs and payload fingerprints make unknown write outcomes safely reconcilable.
8. A durable reward obligation is acknowledged only after the profile mutation and its GrantId/fingerprint tombstone are durably confirmed.
9. No grant tombstone is pruned while any result, outbox item, delayed retry, support recovery or archive replay can still present that GrantId.
10. Shutdown either drains an operation or leaves a durable recoverable obligation; it never reports an unknown operation as definitely failed or definitely applied.

## 4. Proposed durable lease schema and lifecycle

SessionLock:
- JobId: exact server JobId.
- LeaseToken: unique opaque GUID for this one acquisition.
- ExpiresAt: Unix timestamp.
- LeaseVersion: optional schema discriminator if needed during migration.

Local session state:
- Player: exact Player instance.
- LeaseToken: acquired token.
- Generation: monotonically increasing process-local generation.
- State: Acquiring, Active, Renewing, Releasing, Lost or Draining.

### Acquire

1. Serialize acquisition through the UserId queue.
2. Generate LeaseToken once, outside the transform, and retain the same token across retries of this acquisition.
3. In UpdateAsync, inspect the current lock. If it is unexpired, do not take it, even if JobId matches; a same-server concurrent acquisition is not proof of ownership.
4. If absent or expired, write the new JobId, LeaseToken and ExpiresAt. Compute current time inside each transform invocation. The transform must not yield or cause external side effects.
5. After UpdateAsync returns, verify that the returned durable lock exactly matches the generated token and remains unexpired before publishing the profile cache.
6. If the request outcome is unknown, reconcile the durable value using a cache-bypassing read where supported. Do not mint a second token or assume the first acquisition failed until its outcome is resolved.

### Mutate

Every queued mutation captures the exact Player, local generation, JobId and LeaseToken. Before submission, verify that this local session is still current. Inside the same profile-key UpdateAsync transform, require:
- durable JobId equals captured JobId;
- durable LeaseToken equals captured LeaseToken;
- ExpiresAt is finite and greater than current time evaluated inside the transform;
- the operation ID is either absent or already committed with the same payload fingerprint.

Only then may the profile mutation and idempotency record be committed together. After the yielding call returns, publish the normalized profile only if the same Player and generation still own the local session. A departed Player may have an operation that committed before departure; stable operation identity makes later reconciliation safe.

### Renew

Renewal is queued behind prior mutations. It may extend ExpiresAt only when the exact token matches and the existing lease has not expired. An expired lease cannot be resurrected by a delayed heartbeat. A new acquisition must obtain a new token.

### Release

Release is queued behind all earlier operations. It clears SessionLock only when the durable JobId and LeaseToken exactly match the releasing local session. A delayed release from an old Player cannot clear a newer token, even when both acquisitions used the same JobId.

## 5. Per-user queue design

Recommended public behavior:
- Enqueue(userId, operationId, operationClass, execute) -> Accepted | QueueFull | ServiceUnavailable.
- Await(operationId) -> Applied | AlreadyApplied | Conflict | Pending | SessionLost | Unavailable.
- GetQueueSnapshot(userId) -> bounded sanitized depth, oldest age and operation class.
- Drain(userId, deadline) -> Drained | Pending.

Requirements:
- One queue per profile key; different users may progress independently.
- FIFO includes the complete retry/reconciliation lifecycle.
- Retry with the same operation ID and identical payload.
- Exponential backoff with bounded jitter for transient failures only.
- Invalid input, stale lease and definitive conflict are not retried.
- A write timeout is Unknown/Pending until reconciled, not definitive failure.
- Queue depth is bounded. Saturation returns QueueFull without silently dropping already accepted work.
- Queue callbacks must not enqueue-and-wait on the same user queue; this re-entrancy pattern deadlocks.
- Cache publication occurs before the queue advances to the next mutation.
- A permanently unknown head operation blocks dependent operations until reconciled or moved to a durable recovery state.

Roblox's player-data purchasing guide describes a per-key queue because an older retry can overwrite a newer write if requests are allowed to overtake. Best practices also recommend UpdateAsync for concurrent read-modify-write, ordered retries, bounded exponential backoff with jitter and explicit handling of unknown write outcomes.

## 6. Durable reward outbox and fingerprint

Reward identity:
- GrantId = MatchId + UserId + RewardDefinitionVersion.
- PayloadFingerprint = deterministic fingerprint of a canonical, schema-versioned grant payload.
- The envelope includes ResultId, ResultRevision, MatchId, UserId, RewardDefinitionVersion, GrantId, PayloadFingerprint and the exact grant payload.

PlayerDataService applies a grant only through a currently owned Player session and its exact LeaseToken. The grant mutation and tombstone are committed in one profile-key UpdateAsync:
- same GrantId + same fingerprint -> AlreadyApplied, return original applied revision;
- same GrantId + different fingerprint -> Conflict;
- new GrantId -> apply grant and persist fingerprint, AppliedAt and AppliedProfileRevision atomically.

The durable outbox retains disconnected participants. It does not attempt to write a profile by UserId after the old server releases its lease. The next valid session loads the profile and processes pending envelopes under its own token. The outbox acknowledges Applied only after the profile-side commit is confirmed.

Purchase receipt records follow the same principle with PurchaseId, ProductId, catalog/grant version and payload fingerprint. A duplicate identity with incompatible product or payload is a conflict, not success.

## 7. Tombstone retention and profile growth

A tombstone is the durable proof that a grant or purchase was already applied. Pruning it while the source obligation remains replayable reopens duplicate-grant risk.

Before compaction, define and enforce:
- maximum age for pending/retryable outbox envelopes;
- maximum delayed result/return recovery age;
- archival guarantees for completed results and grants;
- support/refund dispute horizon;
- schema compatibility and replay cutoff.

If no finite replay horizon is guaranteed, the idempotency proof cannot safely be deleted. Keep the tombstone or move it through an explicitly designed durable archive protocol. A separate DataStore key is not automatically atomic with the profile mutation; splitting the ledger requires a staged, recoverable protocol and must not create a check-then-grant race.

Monitor profile size against the platform's per-entry size ceiling. Never solve growth by deleting unresolved or replayable tombstones.

## 8. Legacy migration and mixed-version safety

The current schema is version 1 and stores locks without LeaseToken. A new reader must not silently treat a legacy lock as if it owns the new token.

Recommended migration:
1. Introduce a new profile schema version and explicit normalization/migration behavior.
2. Treat an unexpired legacy lock as occupied and wait; do not seize it because JobId matches.
3. After expiry, acquire with a fresh LeaseToken.
4. Reject or quarantine malformed lock records; never infer a token.
5. Prevent old and new server code from concurrently mutating the same profile keys during rollout. Old code ignores LeaseToken, so the new token cannot fence a still-running old writer. Use a controlled server-drain/compatibility barrier before the new lease protocol becomes authoritative.
6. Preserve existing profile fields, transaction IDs and receipt IDs. Do not clear ledgers during schema migration.

## 9. Single shutdown coordinator

One PersistenceShutdownCoordinator should own:
1. Freeze new mutations and admission.
2. Stop starting new reward dispatches while preserving all durable obligations.
3. Drain accepted per-user queue operations and reconcile unknown outcomes within a bounded internal deadline.
4. Release only exact matching leases after their queues are settled.
5. If a queue remains unresolved, preserve its operation/outbox identity and allow the lease to expire rather than clearing a possibly newer or still-needed lease.
6. Destroy profile/session services only after the coordinator's drain decision.
7. Emit sanitized aggregate diagnostics; never log tokens or private profile payloads.

PlayerProfileSessionService should report lifecycle intent to this coordinator rather than independently racing a second release path during shutdown. PlayerRemoving cleanup and BindToClose cleanup must converge on one idempotent release operation.

## 10. Roblox platform evidence

- DataStore best practices recommend one or a few keys per player, buffered local state, staggered recurring requests, ordered retries, bounded exponential backoff with jitter, and UpdateAsync when concurrent writers may exist: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- The player-data purchasing guide explains per-key request queues, retries inside the queue and session-locking to prevent old writes from overwriting newer state: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- UpdateAsync transforms cannot yield and may be invoked repeatedly; keep transforms deterministic and side-effect free: https://create.roblox.com/docs/cloud-services/data-stores
- Failed UpdateAsync calls can have unknown final write state; immediate verification should bypass the local GetAsync cache where required: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits and https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching
- BindToClose is the engine shutdown hook for final persistence work: https://create.roblox.com/docs/reference/engine/classes/DataModel

## 11. Failure matrix

| Failure | Required safe behavior |
|---|---|
| Two same-server acquisitions race | Only one token is committed; other acquisition returns ProfileLocked/Conflict |
| Old server operation retries after new acquisition | Durable token mismatch rejects old operation |
| Old Player instance releases after rejoin | Token mismatch prevents clearing new lock |
| Lease expires while operation is queued | Transform sees expiry and returns SessionLost; no mutation |
| UpdateAsync commits but response is lost | Same operation ID/fingerprint reconciles to AlreadyApplied |
| Older response returns after newer work | FIFO queue prevents overtaking; cache publish is serialized |
| Player disconnects before reward dispatch | Outbox remains pending; later session applies it |
| Duplicate GrantId, same payload | AlreadyApplied |
| Duplicate GrantId, changed payload | Conflict and operator-visible diagnostic |
| Shutdown with unresolved write | Preserve pending identity; do not falsely acknowledge or release a newer lease |

## 12. Future ideas

- Profile-session incident timeline with opaque, non-secret lease correlation ID.
- Queue health panel for depth, oldest age, retry class and saturation.
- Player-facing persistence state: Saving, Saved, Pending Recovery.
- A versioned reward simulator before numeric reward policy approval.
- Support tooling keyed by MatchId, ResultId, GrantId and profile revision.
- Tombstone archival manifest with auditable replay cutoff.
- Capacity model for profile size, queue throughput and shutdown drain.

## 13. Owner decisions still open

- Lease duration and renewal cadence.
- Queue depth, concurrency, retry count and backoff bounds.
- Shutdown internal deadline and behavior for unresolved writes.
- Maximum reward/outbox replay horizon and archival guarantees.
- Profile ledger compaction policy.
- Support/refund dispute horizon.
- Mixed-version rollout/maintenance window.

## 14. Status truth

- [x] Current PlayerDataService lease acquisition, renewal, release and mutation paths inspected.
- [x] Missing durable LeaseToken and missing per-user FIFO queue confirmed.
- [x] Grant payload fingerprint and disconnected participant outbox gap confirmed.
- [x] Mixed-version migration hazard documented.
- [x] Queue, lease, reward, retention and shutdown design refined.
- [ ] Owner approval of tunable policy values.
- [ ] Contract reconciliation.
- [ ] Source implementation (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited in this phase).
- [ ] Production approval.

**No Lua source was changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.**
