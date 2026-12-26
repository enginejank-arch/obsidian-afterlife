# PlayerDataService — Lease Ownership and Profile Integrity Contract

Version: 1.0
Status: Proposed source-reconciled contract — implementation not authorized
Module: `src/server/Services/PlayerDataService.lua`
Related: [[PlayerDataService Lease Ownership, Profile Integrity, and Recovery Review]], [[Reward Settlement and Profile Ledger Contract]], [[MatchPlaceBootstrap - Composition and Shutdown Contract]]

---

## 1. Service responsibility

PlayerDataService is the only service permitted to acquire, renew, release, read, migrate, or mutate durable player profile records. It owns:
- Durable profile lease identity.
- Profile schema validation and migration.
- Server-authoritative economic mutations.
- Reward/purchase idempotency records.
- Monotonic profile revision and local cache publication.
- Structured profile shutdown/recovery outcomes.

It does not own player admission policy, monetization catalog policy, match reward formulas, client UI, or cross-match settlement orchestration.

## 2. Current source API inventory

Source-authored methods:
- `new(dependencies)`
- `LoadProfile(player)`
- `RenewSession(player)`
- `ReleaseProfile(player)`
- `IsLoaded(player)`
- `GetProfile(userId)`
- `GrantRewardTransaction(userId, transactionId, grant)`
- `GrantPurchase(userId, purchaseId, productId, grant)`
- `SpendCurrency(userId, transactionId, amount)`
- `EquipCosmetic(userId, slot, cosmeticId)`
- `Destroy()`

This list describes source methods, not an assertion that all lifecycle contracts below are implemented.

## 3. Durable lease schema proposal

```lua
SessionLock = {
    JobId = string,
    LeaseToken = string,
    LeaseGeneration = integer,
    AcquiredAt = number,
    ExpiresAt = number,
}
```

- JobId is diagnostic only.
- LeaseToken uniquely identifies one acquisition.
- LeaseGeneration monotonically increases for the profile.
- All lease comparisons occur inside the same UpdateAsync transform that commits the operation.
- Expiry is evaluated using the current clock inside each transform invocation.
- A heartbeat cannot renew an expired token.
- Release clears only the exact token and generation.
- Active legacy JobId/ExpiresAt locks remain protected until expiry during migration.

## 4. Lifecycle contract proposal

Service states: Running, Stopping, Destroyed.

- BeginStopping changes state and increments service generation before any yielding work.
- New loads, renewals, grants, spends, equips, and reads that require live ownership are rejected once Stopping begins.
- Each in-flight operation captures service generation, exact Player instance, worker generation, LeaseToken, and LeaseGeneration.
- After every yield, the continuation revalidates all captured ownership.
- Stale continuations cannot publish cache, fire readiness events, kick a replacement Player, or clear a newer lease.
- Expired or mismatched leases are treated as Lost; they are not silently reacquired by a heartbeat.

## 5. Mutation contract proposal

Every mutation is validated and copied into an immutable canonical command before UpdateAsync.

Required command fields:
- OperationId
- OperationKind
- SchemaVersion
- CanonicalPayload
- PayloadFingerprint
- Exact lease identity
- PolicyRevision/CatalogRevision when applicable

The transform must be deterministic and safe to invoke multiple times. It must not yield, emit events, mutate external state, or rely on a precomputed timestamp for lease validity.

Replay behavior:
- Exact operation ID + kind + fingerprint: AlreadyApplied.
- Same operation ID with different kind or fingerprint: TransactionConflict.
- No existing record: apply payload and write immutable operation evidence atomically in the profile record.
- Persistence failure: PersistencePending; never report success.

## 6. Schema and migration contract

- Explicit version-to-version migration functions.
- Validate critical fields before writing.
- Never silently replace malformed Currency, ownership, SessionLock, RewardTransactions, or Receipts with defaults.
- Malformed critical data fails closed and is preserved for restricted recovery.
- Preserve unknown legacy fields until migration policy explicitly classifies them.
- Bump SchemaVersion only after successful atomic migration.
- No ledger key may be silently deleted or evicted.

Proposed versions:
- v1: current legacy source format.
- v2: lease token/generation and validated maps.
- v3: fingerprinted operation ledgers and migration metadata.

These version targets are proposals, not deployed schemas.

## 7. Cache publication

- Revision is monotonic and incremented on every committed mutation.
- Cache replacement requires exact current lease identity.
- Cache revision may never decrease.
- Safe profile snapshots are defensive projections; internal mutable maps are never exposed.
- Durable operation result and cached read revision are separate concepts.

## 8. Ledger storage lifecycle

RewardTransactions and Receipts must have explicit cardinality/size budgets and durable replay horizons. Compaction requires a verifiable archive/checkpoint that retains operation identity and fingerprint. Never evict dedupe keys merely to reduce profile size.

## 9. Shutdown result contract

Proposed `BeginShutdown(deadline, reason)` returns:
- ServiceName
- ShutdownGeneration
- ReleaseAttempts
- ConfirmedReleases
- RetryableFailures
- UnresolvedLeases
- SanitizedFailureCodes

A successful local Destroy must not imply all durable leases were released. The bootstrap owns the shared deadline and aggregate shutdown report.

## 10. Status

This contract is design only. The current source still uses JobId-only lease identity, no schema migration/quarantine pipeline, no fingerprinted reward/receipt entries, unbounded transaction maps, and unreported release failures. No source implementation or verification is authorized by this contract.
