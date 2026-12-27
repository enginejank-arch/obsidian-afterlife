# AFTERLIFE — Profile Lease Fencing, Ordered Persistence and Shutdown Design

**Research cut-off:** 2026-12-26  
**Source baseline:** `enginejank-arch/Afterlife` main @ `3dfaa3271b89be554be8674400f97fa41dda239d`  
**Mode:** Static source review and architecture design only.  
**Execution boundary:** No implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.

## Executive finding

The profile persistence risk is broader than a missing per-user request queue. The current PlayerDataService uses the server JobId as its only session-lock identity. It does not appear to use a unique lease epoch/token for each profile acquisition. Consequently, stale work from an earlier same-server player session can potentially be mistaken for work from a later session for the same UserId.

The design must add a unique lease token/epoch per acquisition, verify it inside every DataStore transform, serialize all operations per user key, and coordinate shutdown under Roblox's finite BindToClose window. This is a P0 data-integrity design issue before expanding inventory, trading, crafting or persistent economy.

## 1. New exact source findings

### 1.1 Lock identity is server-scoped, not acquisition-scoped

Current profile SessionLock stores:
- JobId;
- ExpiresAt.

`_updateOwnedSession` captures the current time before invoking the yielding UpdateAsync operation, then accepts a lock when JobId matches and ExpiresAt is greater than that captured time. It does not compare a unique token belonging to the exact profile acquisition that initiated the mutation.

`ReleaseProfile` clears SessionLock when the stored JobId matches this server. It does not require the lock to match a per-acquisition token.

### 1.2 Same-server rejoin/stale-operation race

Design risk sequence:
1. Player A's Player instance owns UserId U in server S, with JobId S.
2. An asynchronous profile mutation or release begins and yields in the DataStore path.
3. The old Player instance leaves; the old profile is released.
4. The same UserId rejoins server S and a new Player instance acquires the profile. The JobId is still S.
5. Delayed work from the previous acquisition can reach the transform while the new SessionLock still has JobId S.
6. Because the transform checks JobId/expiry but not a unique acquisition token, it can potentially mutate or clear the new acquisition's lock. The post-write Player instance identity check may report SessionLost after the DataStore mutation has already occurred; it cannot undo a stale write or lock release.

This is a static concurrency risk inferred from the source's ownership checks. No race was executed or tested.

### 1.3 Expiry time is captured before a yielding request

`_updateOwnedSession` calculates `now` before calling the DataStore UpdateAsync wrapper. If the operation is delayed in a request queue or throttle path, the transform compares ExpiresAt against an old timestamp. The lease-validity check should evaluate the current time inside the non-yielding transform callback. The callback itself must remain non-yielding.

### 1.4 Per-user persistence calls are not serialized in the service

`_update` invokes UpdateAsync with up to three attempts and `task.wait(attempt)` between failures. There is no service-owned per-user queue that ensures an older failed request and its retry finish before a newer profile mutation for the same key begins.

Roblox's current player-data/purchasing reference specifically explains how an older retry can overtake a newer mutation and recommends a per-key queue that serializes each request and its retries. It also recommends jittered exponential backoff, staggered saves and careful shutdown queue draining.

### 1.5 Local in-memory profile publication can race

Profile mutation methods normalize and assign the returned DataStore result into `self._profiles[userId]` after the request completes. If multiple mutations for the same user are allowed to overlap, completion order can differ from logical invocation order. A stale response can overwrite a newer in-memory snapshot. A per-user serialized operation queue should cover both DataStore work and publication of the canonical returned profile.

### 1.6 Shutdown currently releases profiles sequentially

Current PlayerDataService:Destroy copies loaded Player instances and calls ReleaseProfile sequentially. MatchPlaceBootstrap's cleanup destroys ProfileSessionService first; its Destroy also loops through current players and releases profiles, then PlayerDataService:Destroy runs. There is no single explicit shutdown coordinator that freezes new mutations, drains all per-user queues, coordinates receipt callbacks, and releases leases within the platform shutdown budget.

Roblox documents that BindToClose callbacks run in parallel and the server waits at most 30 seconds for them. Do not register competing independent callbacks that each assume they own shutdown order. One orchestrator should own the lifecycle and bound the drain.

## 2. Proposed lease fencing contract

Each profile acquisition receives a fresh opaque LeaseToken (for example a GUID) and monotonically increasing local generation. The durable SessionLock should contain:
- JobId;
- LeaseToken;
- LeaseGeneration or acquisition nonce;
- ExpiresAt;
- optional schema/owner metadata.

The active server keeps the exact token/generation alongside the Player instance. Every operation that mutates or releases the profile must compare all of:
1. current Player instance identity;
2. active local session token/generation;
3. durable SessionLock.JobId;
4. durable SessionLock.LeaseToken;
5. durable expiry evaluated inside the UpdateAsync transform using current time.

If any comparison fails, return SessionLost and do not mutate the profile. A stale ReleaseProfile call must never clear a newer lease. The token must be regenerated for every acquisition, including a same-server rejoin.

The token is an internal concurrency fence, not a secret or a client-provided value. Never accept it from a RemoteEvent or client.

### Required method semantics

- AcquireProfile(player) → Acquired(profile, leaseToken), AlreadyOwned, Locked, Pending, Unavailable, InvalidProfile.
- MutateOwnedProfile(player, leaseToken, operationEnvelope) → Applied(profile, revision), AlreadyApplied, Conflict, Insufficient, SessionLost, Pending, Unavailable.
- RenewLease(player, leaseToken) → Renewed, SessionLost, Pending, Unavailable.
- ReleaseLease(player, leaseToken) → Released, AlreadyReleased, SessionLost, Pending, Unavailable.
- Every method is bound to the same active token. UserId alone is not sufficient authority for a profile write.

The exact public API naming is a design placeholder; retain existing service naming only after the contract is reconciled.

## 3. Proposed per-user ordered mutation queue

One queue per canonical profile key (UserId) serializes:
- profile acquisition and migration;
- lease renewal;
- reward grants;
- purchase receipt grants;
- currency spends;
- cosmetic equip/ownership changes;
- autosave/critical save if added;
- lease release.

The queue must serialize the entire request lifecycle, including transient retries and the final in-memory profile publication. A newer mutation must not begin while an older mutation for that key is still retrying.

Requirements:
- Bounded queue length and request budgets.
- Explicit queue status/length for diagnostics.
- Bounded exponential backoff with jitter for retryable transient errors.
- No retry for invalid schema, invalid request, stale lease or definitive conflict.
- Stable operation IDs across retry.
- Unknown outcome is Pending, not Rejected or success.
- Queue saturation returns a retryable Unavailable/QueueFull result before accepting an unbounded backlog.
- No yielding inside UpdateAsync transform callbacks.
- Avoid re-entrant queue deadlocks: queue-owned internal methods must not enqueue a second operation for the same key and wait on themselves.
- Do not expose queue internals or lease tokens to clients.

The Roblox reference sample uses a per-key ThreadQueue wrapper and explicitly warns that request order matters even when UpdateAsync is used. Treat that sample as architecture guidance, not a drop-in dependency; review maintenance, ownership and integration before adopting any library.

## 4. Reward outbox integration

The reward outbox proposal in Research/51 remains valid, but profile application must now be fenced by the unique lease token and serialized queue.

The replay protocol is:
1. Outbox persists an immutable GrantId + payload fingerprint.
2. Dispatcher asks the current profile owner to apply the grant.
3. PlayerDataService verifies exact Player instance + lease token inside the serialized mutation.
4. Profile mutation and applied-grant tombstone are written in one profile-key UpdateAsync.
5. Dispatcher acknowledges outbox only after durable profile confirmation.
6. If acknowledgement is uncertain, replay checks the profile tombstone and does not double-award.

Do not allow the old MatchPlace server to write a departed player's profile by UserId alone. Do not let the dispatcher bypass PlayerDataService.

### Tombstone growth and retention

A profile-side idempotency ledger can grow without bound if every match reward and spend is retained forever. However, pruning a tombstone while an outbox record can still replay reopens the duplicate-award risk.

Before approving compaction, define:
- maximum outbox replay age;
- maximum delayed result/recovery age;
- archive/terminal state guarantees;
- profile tombstone retention horizon;
- schema migration compatibility;
- support/refund dispute window.

A tombstone may be compacted only after the system can prove that no valid replay path can present the old operation ID again. If that guarantee cannot be established, retain the ledger or move to a bounded, verifiable sequence/checkpoint scheme with an archive that can answer old idempotency lookups.

Do not set a retention duration by guess.

## 5. Purchase receipt implications

Keep PurchaseId idempotency separate from MatchId/GrantId. ProcessReceipt remains server-authoritative. The receipt callback must not return PurchaseGranted until the purchase grant and PurchaseId record are durably committed according to the approved profile transaction. A same PurchaseId with a different ProductId or incompatible payload is a conflict/incident, not a second award.

The official reference notes that the same receipt can be processed across servers and that an unresolved receipt should be retried. Profile lease fencing and per-user queueing are prerequisites for safe persistent economy growth.

## 6. Shutdown design under the platform budget

Roblox's DataModel documentation states BindToClose callbacks run in parallel and the server waits at most 30 seconds. Current cleanup releases profiles sequentially and has no shared explicit drain state.

Proposed one-owner shutdown coordinator:
1. Enter Draining state and reject new gameplay/economy mutations.
2. Stop new admission and return orchestration.
3. Stop accepting new receipt work while preserving retryability; do not falsely acknowledge unresolved receipts.
4. Persist or preserve canonical match result and reward outbox obligations.
5. Await in-flight per-user queue operations up to an internally budgeted deadline.
6. Prioritize final profile persistence/lease release for every owned profile; release only with matching LeaseToken.
7. If a release cannot be confirmed, leave the lease to expire and preserve durable recovery data; never clear another owner's lease.
8. Destroy services only after their work is drained or durably handed off.
9. Emit sanitized per-user operation correlation IDs and aggregate shutdown status without exposing profile contents.

The internal deadline must be shorter than Roblox's hard 30-second shutdown wait, leaving headroom for scheduler and platform variance. The exact deadline and concurrency limit require owner approval and capacity modeling. Do not assume that every DataStore request will finish within the budget.

## 7. Required source and contract reconciliation

- Add per-acquisition LeaseToken to durable and local session state.
- Compare token and current expiry inside every owned-session UpdateAsync transform.
- Make ReleaseProfile token-aware and idempotent.
- Serialize all same-user DataStore operations, including retries and local snapshot publication.
- Distinguish QueueFull, SessionLost, Pending, Conflict and Unavailable.
- Ensure receipt processing, reward outbox application and currency spending all share the same profile queue.
- Add one shutdown coordinator with a bounded drain and token-safe lease release.
- Update MatchPlaceBootstrap only after the complete service graph and owner policies are approved.
- Reconcile ProfileSessionService departure handling so an old Player instance cannot clear a newly acquired profile session.

## 8. Future ideas

- A profile-session timeline showing acquire/renew/mutate/release with LeaseToken hash (never raw token) and profile revision.
- A per-user queue diagnostic showing depth, oldest age, retry state and operation class.
- A creator-safe persistence incident code that players can send to support without exposing data.
- A compact grant ledger archive with a proof of replay cutoff.
- A shutdown budget dashboard that predicts whether all profile leases can be released safely.
- A data-integrity recovery runbook for stale leases, unknown UpdateAsync outcomes and purchase receipt retries.
- A source-level contract map linking each persistent mutation to its lease fence and queue owner.

## 9. Current priority

**P0**
1. Approve unique per-acquisition lease fencing.
2. Approve a per-user ordered mutation queue across every profile operation and retry.
3. Resolve outbox/tombstone retention and replay guarantees.
4. Design one shutdown drain coordinator with a bounded budget and safe lease release.
5. Reconcile PlayerProfileSessionService, PlayerDataService, MonetizationService and MatchPlaceBootstrap lifecycle ownership.

**P1**
1. Model DataStore request budgets, queue capacity and expected match throughput.
2. Define autosave cadence/offset if persistent state is ever buffered in memory.
3. Define operational support and recovery procedures for stale leases and pending receipts.
4. Reconcile profile schema migration and data deletion/retention requirements.

## 10. Truth boundary

This is a static source-derived design proposal. No source implementation was changed. No tests, playtests, Studio/runtime execution, publishing, deployment or production operations occurred. Lease races and shutdown behavior were not executed; they are risks inferred from source and official platform documentation.
