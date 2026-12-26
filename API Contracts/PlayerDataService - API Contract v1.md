# AFTERLIFE — PlayerDataService API Contract v1

Status: Initial implementation committed; owned-session mutation guard added 2026-12-26. Schema migration and production load policy need further review.

## Ownership

PlayerDataService owns persistent player profiles, session leases, atomic currency/XP mutations, cosmetics, reward transactions, and developer product receipt records.

## Profile schema

- SchemaVersion
- Revision
- Currency
- Experience
- Level
- Stats
- OwnedCosmetics
- EquippedCosmetics
- RewardTransactions
- Receipts
- SessionLock { JobId, ExpiresAt }
- LastUpdatedAt

Profiles use one DataStore key per UserId. The current schema version is 1.

## Required operations

- LoadProfile(player)
- RenewSession(player)
- ReleaseProfile(player)
- IsLoaded(player)
- GetProfile(userId)
- GrantRewardTransaction(userId, transactionId, grant)
- GrantPurchase(userId, purchaseId, productId, grant)
- SpendCurrency(userId, transactionId, amount)
- EquipCosmetic(userId, slot, cosmeticId?)
- Destroy()

## Session ownership

- LoadProfile uses UpdateAsync to acquire a lease.
- A non-expired lease owned by another JobId prevents a second server from loading the same profile.
- Session heartbeat renews the lease.
- PlayerRemoving releases the lease.
- MatchPlace profile loading begins only after MatchArrivalService validates the transfer.
- WaitingRoomServer refuses lobby actions until the caller's profile is loaded.
- All persistent mutations use UpdateAsync so a stale in-memory cache never overwrites newer data.
- GrantRewardTransaction, GrantPurchase, SpendCurrency, and EquipCosmetic additionally require the current server to have a loaded profile session.
- The owned-session mutation path rechecks SessionLock.JobId and a non-expired ExpiresAt inside the UpdateAsync transform; a lost or expired lease rejects the mutation.
- After persistence returns, the mutation verifies the same Player instance still owns the local session mapping.

## Idempotency

- RewardTransactions keys are server-generated transaction IDs.
- Receipts keys are Roblox PurchaseIds.
- The grant and idempotency record are written in the same profile UpdateAsync operation.
- Replayed reward transactions and receipts do not double-grant.
- Purchase grants are keyed by PurchaseId and verify ProductId consistency.

## Schema and data safety

- Future schema versions are rejected rather than overwritten.
- Non-finite and negative amounts are rejected.
- Stats use an allowlist.
- Client input cannot call profile mutations directly.
- Profile reads return safe copies without SessionLock.

## Current implementation

src/server/Services/PlayerDataService.lua
src/server/Services/PlayerProfileSessionService.lua

## Remaining production work

- Add explicit migration modules for every future schema version.
- Add ordered per-user write queue and operational telemetry.
- Define transaction/receipt ledger growth and retention strategy without weakening idempotency.
- Review session heartbeat grace behavior under DataStore outages.
- Define level progression curve and authoritative stat update policy.
- Add profile backup/recovery and support tooling.


## Static review addendum — 2026-12-26 (research 21)

The current durable SessionLock is identified by JobId and ExpiresAt only. `RenewSession` does not fence an already-yielding heartbeat against a later ReleaseProfile/reconnect generation. Design a unique persisted lease token and require exact JobId + token + unexpired lease checks inside every renewal, release, and owned mutation. Release must clear only the token it owns; stale workers must not publish local state after losing ownership. See `04 - Research/21 - Profile Lease and Transaction Idempotency Static Review.md` (DATA-002).

RewardTransactions currently store only Type/AppliedAt and replay checks only Type. Bind each transaction ID to a canonical immutable grant fingerprint; a changed payload under the same ID must return TransactionConflict. See DATA-003 and existing REWARD-001.

Profile normalization shallow-clones the four dynamic maps without key/value/cardinality/size validation, while reward and receipt maps grow without a defined retention or compaction policy. Specify map schemas, storage budgets, and safe checkpointed archival that never silently drops idempotency protection. See DATA-004.

These are design requirements only. No game source code or runtime behavior changed; no tests were run.


## Static review addendum — 2026-12-26 (research 31)

Dynamic profile maps are only checked as top-level tables and shallow-cloned. RewardTransactions and Receipts entries are later accessed as structured records without entry-level type/schema validation; malformed scalar entries can throw inside UpdateAsync callbacks and repeatedly block mutations. Define bounded per-map key/value schemas, reject/quarantine malformed records distinctly from transient DataStore failures, and never repair by silently dropping idempotency keys. See DATA-006 in `04 - Research/31 - Receipt Grant Schema and Profile Ledger Integrity Static Review.md`.

Further DATA-002/DATA-005 refinement: RenewSession validates durable JobId/expiry but not the exact current local Player/profile mapping before the transform; without a unique durable lease token/generation, stale same-JobId workers remain indistinguishable. SESSION-003 remains a boolean load-marker race; use exact worker tokens tied to Player instances.



## Same-JobId reconnect fencing addendum — static review 2026-12-26 (research 38)

DATA-007: `_updateOwnedSession` checks the local Player mapping before a DataStore operation and after it returns, but the durable transform matches only JobId and expiry. If a stale Player A mutation is delayed, A leaves, and Player B with the same UserId acquires a new local session in the same server JobId, the durable transform cannot distinguish A's operation from B's session. The stale mutation may commit before the post-write identity check returns `SessionLost`. `RenewSession` has the same JobId-only ambiguity. Require a unique persisted LeaseToken + LeaseGeneration on acquisition and exact matching in every mutation, renewal, and release transform; post-write checks remain necessary but are not sufficient. See `04 - Research/38 - MatchPlace Composition and Post-Yield Ownership Fencing Review.md`.

No source implementation or testing was performed.
