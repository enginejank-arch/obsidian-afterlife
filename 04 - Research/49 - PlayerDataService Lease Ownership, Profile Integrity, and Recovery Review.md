# PlayerDataService Lease Ownership, Profile Integrity, and Recovery Review

Date: 2026-12-26
Wave: 32
Status: GitHub-only static source/design review
Game repository: `enginejank-arch/Afterlife` — `main`
Vault branch: `research/phase-1-foundation`
Reviewed source:
- PlayerDataService blob `39db028aaa85765a59c258b491f8d1ef3152cce1`
- PlayerProfileSessionService blob `23253db096c548faabc447a7f26d6404f0d908e6`
- MatchPlaceBootstrap blob `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`
Related: [[Profile Lease and Transaction Idempotency Static Review]], [[Reward Settlement Identity and Player Profile Ledger Contract Review]], [[Reward Settlement and Profile Ledger Contract]], [[MatchPlace Bootstrap Composition and Shutdown Contract]]

---

## 1. Executive summary

The current PlayerDataService is source-authored and wired into both place bootstraps through PlayerProfileSessionService. It is not yet a safe foundation for production economy/progression because the persisted session owner is only `JobId + ExpiresAt`, lifecycle continuations are not fenced by a durable lease identity, profile normalization can silently replace malformed data with defaults, and the transaction/receipt maps grow without a retention/partition contract.

Wave 32 does not duplicate the earlier findings. It consolidates them into one source-reconciled ownership and migration design, then adds the following source-specific refinements:

- DATA-009: same-JobId lease ambiguity and expired-lease renewal.
- DATA-010: load/renew/release operations do not bind durable writes to a unique lease generation.
- DATA-011: load and shutdown continuations can publish or clear state after lifecycle ownership changes.
- DATA-012: normalization is lossy and has no explicit migration/quarantine protocol.
- DATA-013: in-memory profile cache can regress when concurrent UpdateAsync responses return out of order.
- DATA-014: profile mutations do not snapshot/validate a canonical immutable command before yielding persistence.
- DATA-015: profile and transaction-ledger storage has no bounded partition/compaction protocol.
- SHUTDOWN-002: PlayerDataService and PlayerProfileSessionService Destroy paths do not report individual lease-release outcomes.

These findings are based on committed source inspection only. No tests, Studio, runtime execution, implementation, publishing, deployment, or playtesting occurred.

## 2. Current source architecture

### PlayerDataService

- Uses DataStore `AFTERLIFE_PlayerProfiles_v1`.
- Stores one profile per `U_<UserId>` key.
- Uses schema version 1.
- Uses a 120-second lease by default, renewed by a heartbeat approximately every lease-third.
- Retries UpdateAsync up to three times.
- Caches profiles and Player instances in server-local maps.
- Performs currency, experience, stats, cosmetic, reward, receipt, spend, and equip operations through UpdateAsync.
- Stores SessionLock as `{ JobId, ExpiresAt }`.
- Tracks heartbeat cancellation with a server-local `_sessionGenerations[userId]` integer.

### PlayerProfileSessionService

- Lobby mode loads players on PlayerAdded and existing-player enumeration.
- Match mode loads players after MatchArrivalService.PlayerAdmitted.
- Uses `_loading[userId]` as a boolean.
- Releases profile on PlayerRemoving and during Destroy.
- Calls ReleaseProfile without surfacing its return result to an operator-facing shutdown report.

### Bootstrap

Both place bootstraps construct PlayerDataService and PlayerProfileSessionService. The MatchPlace bootstrap also constructs MatchArrivalService and MonetizationService, but not the match gameplay dependency graph. The profile service is therefore a shared foundation across Lobby and Match even though Match gameplay is not yet composed.

## 3. Source-level findings

### DATA-009 — Same-JobId lease ambiguity and expired renewal

**Evidence:** SessionLock contains only JobId and ExpiresAt. LoadProfile treats a lock owned by the same JobId as reclaimable even when it has not expired. RenewSession checks only JobId and does not require ExpiresAt to be in the future. A stale worker from an earlier Player/session generation in the same server can therefore be indistinguishable from the current owner.

**Impact:** Same-server reconnect or overlapping load/heartbeat workers can renew or replace a lease that belongs to a newer logical session. JobId identifies a server process, not one player-session acquisition.

**Design:** Persist a unique LeaseToken and monotonically increasing LeaseGeneration with JobId and ExpiresAt. Every owned mutation, renewal, and release compares the exact tuple inside the UpdateAsync transform. A renewal must reject an expired token; it must not revive an expired lease. Reacquisition creates a new token/generation. An active legacy lock without a token remains protected until expiry during migration.

### DATA-010 — Durable lease ownership is not bound to the local Player instance

**Evidence:** _updateOwnedSession captures the current Player instance before yielding, checks JobId/expiry in the durable transform, then checks the local Player mapping after the write. RenewSession and ReleaseProfile do not consistently require that the passed Player is the exact currently mapped Player before starting and committing their durable operation. ReleaseProfile clears any lock with this JobId, then clears local maps by UserId.

**Impact:** A delayed PlayerRemoving callback or stale heartbeat can act on a newer Player instance with the same UserId in the same JobId. Post-write local checks cannot undo a durable write already committed by the stale owner.

**Design:** Bind each local profile session to {PlayerInstance, WorkerGeneration, LeaseToken, LeaseGeneration}. Capture this immutable ownership tuple before every yielding operation. The durable transform must compare the lease token/generation; the continuation must revalidate local service generation, exact Player instance, and exact worker generation before publishing cache or events. Release clears only the exact lease tuple it captured.

### DATA-011 — LoadProfile and Destroy do not have a service lifecycle fence

**Evidence:** LoadProfile checks _destroyed only at entry. It yields through UpdateAsync and task.wait, then may publish _profiles, _playersByUserId, and start a heartbeat without rechecking service lifecycle generation. Destroy releases profiles sequentially while _destroyed remains false, ignores individual ReleaseProfile results, and only marks the service destroyed after those yields. It then clears local maps and returns true regardless of release failures.

**Impact:** A load can resume after shutdown has started and republish state; concurrent operations may begin while Destroy is yielding. A failed lease release is indistinguishable from a successful release to the caller.

**Design:** Add Running → Stopping → Destroyed lifecycle state and a monotonically increasing service generation. Transition to Stopping and invalidate workers before the first yield. Reject new operations immediately. Every post-yield continuation checks the captured service generation. Shutdown returns structured per-user release outcomes and unresolved lease identities. Local ownership metadata is retained until release succeeds or is explicitly handed to expiry/recovery policy.

### DATA-012 — Profile normalization can silently erase or reset persisted state

**Evidence:** normalizeProfile defaults invalid Currency, Experience, Level, Revision, and stat values rather than rejecting/quarantining them. A malformed SessionLock becomes nil. Missing SchemaVersion and older schema versions are accepted without explicit migration steps. Dynamic maps are shallow-cloned without key/value validation.

**Impact:** Corrupt or partially incompatible data can be rewritten as a plausible default profile, losing economic values, ownership, transaction evidence, or a live lock. A malformed lease must never be interpreted as proof that no owner exists. Silently dropping transaction keys risks duplicate rewards or purchases.

**Design:** Introduce explicit versioned migration functions with preconditions and postconditions. Classify fields as critical, recoverable, or safely defaultable. If Currency, ownership, receipt/reward ledger, or SessionLock fails validation, fail closed and preserve the raw record for operator recovery. Never normalize a malformed lock to nil. Keep unknown fields in a bounded migration envelope or quarantine record. Do not advance SchemaVersion until migration has durably preserved all critical data.

### DATA-013 — Concurrent UpdateAsync responses can regress the local cache

**Evidence:** GrantRewardTransaction, GrantPurchase, SpendCurrency, EquipCosmetic, and RenewSession normalize the returned profile and assign it into _profiles[userId] when a profile is locally loaded. There is no revision comparison before replacing the cached profile.

**Impact:** If concurrent operations return to their callers out of order, an older response can overwrite a newer local profile snapshot. Reads through GetProfile may then expose a stale revision even though the durable DataStore record has advanced.

**Design:** Treat Revision as a monotonic durable sequence. Update the local cache only when the returned revision is greater than or equal to the cached revision and the exact lease tuple still matches. Prefer a single per-profile mutation coordinator if source-level concurrency makes ordering ambiguous. Expose cache revision and durable operation result separately; never claim a stale cache is authoritative.

### DATA-014 — Mutation commands are not frozen before yielding

**Evidence:** GrantRewardTransaction and GrantPurchase validate caller-supplied grant tables, then capture and use the same table from inside a yielding UpdateAsync transform. Other mutation paths similarly capture mutable values and timestamps before the persistence callback. UpdateAsync may invoke its transform more than once.

**Impact:** The operation's durable meaning is not represented by one immutable canonical command. Callback retries, caller-owned table mutation, clock drift, or future policy changes can complicate exact replay identity and diagnostics.

**Design:** Before UpdateAsync, validate and copy the complete command into a canonical immutable value: operation ID, schema version, exact lease tuple, normalized amounts, sorted stat deltas, benefit identifiers, policy/catalog revision, and command fingerprint. Compute time inside each transform invocation. The callback must be deterministic, side-effect-minimal, and safe to execute repeatedly. Persist the fingerprint with the transaction record.

### DATA-015 — Profile and idempotency ledger growth has no storage lifecycle

**Evidence:** RewardTransactions and Receipts append records indefinitely. OwnedCosmetics and EquippedCosmetics are cloned without cardinality/size limits. No partitioning, archive, checkpoint, or compaction contract is present.

**Impact:** Long-lived accounts can grow beyond safe profile size. Deleting old transaction IDs without a durable dedupe horizon can re-enable duplicate grants after delayed receipt delivery or settlement recovery.

**Design:** Define explicit per-field cardinality and serialized-size budgets. Preserve purchase receipt idempotency for the entire platform replay/reconciliation horizon and reward transaction idempotency for the full settlement recovery horizon. If a profile approaches its budget, stop accepting nonessential growth and route it to a partitioned transaction ledger with a durable checkpoint/high-water mark. Compaction is allowed only when a verifiable archive retains the exact operation identity and fingerprint. Never silently evict ledger keys.

### SHUTDOWN-002 — Profile release failures are not surfaced through service ownership

**Evidence:** PlayerDataService:Destroy ignores each ReleaseProfile result and returns true. PlayerProfileSessionService:Destroy likewise calls ReleaseProfile without collecting results. PlayerRemoving callbacks discard release failures. The bootstrap cleanup wraps Destroy in pcall and discards both exceptions and returned status.

**Impact:** Shutdown can report success while a durable lease remains active until expiry or is otherwise unresolved. Operators cannot distinguish released, expired, retryable, and unknown ownership.

**Design:** Standardize a structured shutdown report: ServiceName, UserId count, LeaseReleaseAttempted, LeaseReleaseConfirmed, RetryableFailureCount, UnresolvedCount, and sanitized failure categories. Use a shared deadline at bootstrap level. Do not include player secrets or raw lease tokens in logs visible to clients. Preserve exact unresolved lease metadata in restricted server diagnostics.

## 4. Lease state machine proposal

```mermaid
stateDiagram-v2
  [*] --> Unowned
  Unowned --> Acquiring: atomic claim with new token
  Acquiring --> Owned: exact token committed
  Acquiring --> Unowned: conflict or failed claim
  Owned --> Renewing: same token, not expired
  Renewing --> Owned: exact token renewed
  Renewing --> Lost: token mismatch or expiry
  Owned --> Releasing: exact token release
  Releasing --> Released: exact token cleared
  Releasing --> ReleasePending: persistence unavailable
  ReleasePending --> Releasing: retry while token remains owner
  Lost --> Unowned: new acquisition only after durable expiry/recovery
  Released --> Unowned
```

Invariants:
1. One durable LeaseToken + LeaseGeneration owns a profile at a time.
2. JobId is diagnostic ownership metadata, never the sole fence.
3. Renew and mutation require exact token/generation and unexpired lease inside the transform.
4. Release clears only the exact token/generation.
5. A stale continuation cannot publish cache or events after local generation changes.
6. An expired lease cannot be revived by heartbeat.
7. Active legacy locks remain protected until expiry during migration.
8. A failed release is reported as pending/unconfirmed, not successful.

## 5. Profile schema migration proposal

### Versioning

- SchemaVersion 1: current source format; legacy JobId/ExpiresAt SessionLock and unversioned ledger entries.
- SchemaVersion 2: explicit lease token/generation plus validated profile map schemas.
- SchemaVersion 3: fingerprinted reward/purchase ledger entries and versioned migration/quarantine metadata.

Version numbers are proposals. Do not bump the production schema until the migration implementation, backup/recovery path, and owner-approved compatibility policy exist.

### Migration protocol

1. Read raw record without mutating it.
2. Validate top-level type and schema version.
3. Validate critical economy, ownership, lease, and ledger fields independently.
4. Preserve active legacy lease until expiry; do not interpret malformed lease as unowned.
5. Produce a deterministic migration plan and source-record fingerprint.
6. Apply migration through UpdateAsync only if the source revision/fingerprint still matches.
7. Preserve all transaction/receipt identity evidence.
8. Write the new schema version last within the same atomic profile transform.
9. If critical data is malformed, quarantine and fail closed; never silently reset.
10. Record migration outcome and sanitized reason for operator recovery.

### Field classification

| Field | Invalid data behavior |
|---|---|
| Currency / Experience | Quarantine; never silently reset |
| Level / Revision | Quarantine or deterministic migration only |
| Stats | Validate each approved key; preserve raw invalid evidence |
| OwnedCosmetics | Validate identifiers and values; quarantine unknown shapes |
| EquippedCosmetics | Validate slot and ownership relationship |
| RewardTransactions | Critical ledger; never discard or partially normalize |
| Receipts | Critical ledger; never discard or partially normalize |
| SessionLock | Preserve active legacy lock; malformed lock fails closed |
| LastUpdatedAt | Recoverable only under explicit timestamp migration policy |

## 6. Canonical mutation envelope

Every economic mutation should be represented before persistence by:
- OperationId.
- OperationKind (Reward, Purchase, Spend, Equip, AdminAdjustment).
- SchemaVersion.
- Exact lease token/generation.
- Canonical payload.
- PayloadFingerprint.
- PolicyRevision or CatalogRevision where applicable.
- CreatedAt metadata, not used as the sole identity.

A replay is AlreadyApplied only when OperationId, OperationKind, and PayloadFingerprint all match. Same operation ID with a different fingerprint is a durable conflict. Client-supplied amounts never become authoritative.

## 7. Cache and read contract

- Durable Revision increases on every committed profile mutation.
- Cache publication is conditional on exact lease ownership and nondecreasing Revision.
- GetProfile returns a defensive projection and never returns SessionLock or transaction secrets.
- A stale cache is reported as stale/unavailable rather than presented as current durable truth.
- Consumers must not mutate cached profile tables directly.
- Profile reads for high-stakes purchases should expose the operation's durable revision/receipt state, not optimistic client projection.

## 8. Cross-service ownership

- PlayerDataService owns durable profile records, lease fencing, schema migration, and profile mutation idempotency.
- PlayerProfileSessionService owns Player-instance admission/removal workers and profile readiness projection.
- MonetizationService owns receipt callback acknowledgement and catalog identity.
- RewardService owns match grant manifest orchestration.
- Bootstrap owns shared shutdown deadline and aggregate reporting.
- Recovery tooling owns quarantined profiles, unresolved lease releases, and ledger archive reconciliation.

No service may bypass PlayerDataService lease ownership to edit a profile directly.

## 9. Deferred owner decisions

- Lease duration and heartbeat fraction after production telemetry.
- Whether same-server rapid reconnect waits for exact release or only lease expiry.
- Quarantine retention and operator access policy.
- Profile byte/cardinality safety budgets.
- Ledger partition/archive design and retention horizon.
- Offline reward application model consistent with exact profile lease ownership.
- Shutdown deadline and whether unresolved release blocks server teardown.
- Player-facing messaging for persistence pending or profile quarantine.

No numeric values are approved by this design.

## 10. V1 implications

The profile service is wired into both bootstraps and provides the basis for currency, experience, stats, cosmetics, rewards, purchases, and progression. However, the lease identity, schema safety, idempotency fingerprint, storage lifecycle, and shutdown outcome contracts are not production-hardened. MonetizationCatalog remains empty; receipt infrastructure is not active monetization. V1 remains incomplete and not monetized.

## 11. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. This is static source review and architecture design only.
