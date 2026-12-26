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
