# Ruined Season — PlayerDataService API Contract

**Module:** PlayerDataService.lua  
**System:** Persistent Player Data / Economy Foundation  
**Version:** 1.0  
**Status:** Proposed design contract — implementation pending  
**Owner:** PlayerDataService owns the authoritative persistent player profile lifecycle and profile-level atomic mutations.  
**Dependencies:** DataStoreService, server clock, structured logger, profile schema registry and approved retry/session-lock policy.

---

## 1. Purpose

PlayerDataService provides one authoritative profile session per UserId and the only approved boundary for persistent progression, owned cosmetics, permanent entitlements mirrored for display, earned/purchased currency ledgers, purchase receipt history, reward grants and profile migration.

The service must make persistent writes concurrency-safe, recoverable and idempotent. Match-local inventory, shelter structures, crafting state and temporary objectives do not belong in the persistent profile.

## 2. Ownership boundaries

- PlayerDataService owns profile load, session lock, schema migration, in-memory authoritative profile, profile revision, durable save, profile-level transaction and shutdown lifecycle.
- EconomyService owns catalog policy and the semantic validation of currency/entitlement mutations; it calls PlayerDataService for durable profile transactions.
- ReceiptHandler is the sole MarketplaceService.ProcessReceipt callback owner and delegates grants to EconomyService/PlayerDataService.
- RewardService delivers already-calculated immutable grant envelopes from MatchResultsRepository through PlayerDataService under the active profile lease. RewardPolicy calculation belongs to MatchResultsService result finalization; RewardService does not calculate rewards or own EconomyService currency policy.
- RoleHistoryStore owns dedicated persistent threat-fairness history. RoleService uses RoleHistoryStore, not PlayerDataService, for role fairness records.
- MatchRecordRepository owns match/transfer records separately from player profiles.
- No gameplay service may access DataStoreService directly for profile keys or mutate profile tables.

## 3. Profile data model

Proposed versioned profile:
- SchemaVersion, ProfileRevision, UserId.
- CreatedAt, LastSessionAt, LastSaveAt.
- SessionLock: server/session identity, lease generation and last heartbeat.
- Progression: level/xp or mastery tracks, with versioned definitions.
- Cosmetics: owned cosmetic IDs, equipped loadout and cosmetic catalog version.
- Entitlements: server-verified ownership snapshot metadata; live platform checks remain authoritative where required.
- Wallets: currency IDs and integer balances.
- CurrencyLedger: bounded support/audit references, not unbounded full event history.
- PurchaseReceipts: PurchaseId records with ProductId, grant version, state and durable completion marker.
- MatchRewardGrants: idempotency key, MatchId, reward definition version and completion marker.
- ThreatRoleHistory: recent assignment summary and deterministic fairness metadata.
- Profile migration ledger and recoverable pending operations.

Exact field sizes, retention, maximum history and progression curve remain configuration/policy decisions. Never store chat, passwords, authentication secrets, unnecessary personal data or unbounded free-form client content.

## 4. Session lifecycle and locking

Proposed API:
- LoadProfile(player) -> status, profileSnapshot.
- GetProfileSnapshot(userId, projection) -> status, safeSnapshot.
- IsProfileReady(userId).
- ReleaseProfile(userId, reason).
- SaveProfile(userId, reason).
- ApplyProfileTransaction(userId, operationId, expectedRevision, mutationDescriptor) -> status, result.
- GetOperationStatus(userId, operationId).
- ReconcilePendingOperations(userId).
- GetReadiness().
- Shutdown(deadlineContext).
- Destroy().

Session lock requirements:
- A profile is writable by one active server session at a time.
- Lock acquisition and renewal use concurrency-safe UpdateAsync semantics and a server-generated session identity/lease generation.
- A stale server cannot overwrite a newer session's profile.
- Lock expiry is a recovery mechanism, not proof that the old server is dead; stale writes must be rejected by comparing lock generation/session ownership.
- Duplicate PlayerAdded/load requests return the same in-flight result or a stable AlreadyLoaded status.
- A failed load must not silently create and later save a default profile over real player data.
- If profile authority cannot be established, gameplay requiring persistence or purchases must remain gated according to an explicit fail-closed policy.

No numeric lease, heartbeat, retry count or shutdown deadline is approved in this contract.

## 5. Save and concurrency model

Use an in-memory authoritative profile during normal gameplay. Avoid a DataStore request for every currency or inventory action. Save on controlled intervals, critical durable operations and session release, with budgets and retry backoff.

Use UpdateAsync for read-modify-write operations that require concurrency protection. The callback must be deterministic, non-yielding and free of side effects because it may be invoked more than once. Never send analytics, remote events, notifications or external mutations from inside the UpdateAsync transform callback.

Profile writes must compare expected revision/session generation and reject stale writes. DataStore timeout/exception is Pending/Unavailable, never proof of absence or failure. Keep a bounded retry queue per profile key; serialize operations for one key so older snapshots cannot overwrite newer mutations.

Roblox's current player-data guidance demonstrates in-memory session data, periodic and final saves, session locking and atomic purchase handling. Its reference sample is explicitly not guaranteed production-ready; Ruined Season must treat it as design input, not a drop-in implementation.

## 6. Idempotent profile transaction envelope

Every critical mutation includes:
- UserId, OperationId and OperationType.
- ExpectedProfileRevision.
- SchemaVersion and definition/catalog version.
- Validated mutation descriptor.
- Related MatchId, PurchaseId or other source correlation ID.
- CreatedAt and stable reason code.

The transaction outcome is one of Applied, AlreadyApplied, Rejected, Pending, Conflict, Unavailable or UnsupportedSchema.

The operation ledger and profile mutation must be committed as one logical profile update where possible. If an operation spans multiple durable keys, it requires an explicit staged-commit/recovery protocol; do not imply DataStore provides a cross-key transaction.

## 7. Economy and receipt integration

- Currency balances are integer and bounded; purchased and earned sources remain distinguishable in ledger metadata.
- EconomyService validates amount, source, sink, catalog version, entitlement and idempotency key.
- ReceiptHandler grants only after ProcessReceipt validates PlayerId, ProductId and PurchaseId against the server catalog.
- PurchaseId must be recorded with the benefit in the same profile-level atomic update.
- If persistence is uncertain, receipt processing remains unacknowledged so Roblox can retry.
- Match reward idempotency is separate from purchase receipt idempotency.
- Permanent cosmetics and progression use catalog/schema versioning and support-safe grant records.
- Pass/trial access must not be permanently written as owned inventory or currency; runtime benefits follow current platform ownership semantics.

## 8. Schema migration

- Every profile has an explicit SchemaVersion.
- Migrations are ordered, deterministic, bounded and idempotent.
- Unknown future versions fail closed; never reinterpret data silently.
- A migration is committed with the new schema version in the same profile update.
- Preserve a bounded migration summary and support reference.
- Define rollback/forward-recovery policy before any schema-changing release.
- Catalog versions and profile schema versions are separate concepts.

## 9. Privacy, retention and support

- Store the minimum data needed for progression, ownership, purchase reconciliation and fairness.
- Define retention for receipt ledgers, reward grant references, role history and migration records before implementation.
- Support lookups require strict authorization and should return sanitized summaries, not full profiles.
- Never log full profiles, purchase secrets, session lock tokens or sensitive player information.
- Data deletion/export obligations and platform policy must be reviewed before production.

No retention interval is approved here.

## 10. Shutdown and failure behavior

- Stop accepting new profile mutations before shutdown.
- Drain or checkpoint pending critical transactions within a configured deadline.
- Save only the newest authoritative revision.
- Release session lock only after durable save or a clearly recorded recoverable state.
- If final save is uncertain, do not claim success or release ownership in a way that allows an older server to overwrite newer data.
- Shutdown policy must report pending profile IDs using privacy-safe correlation identifiers.
- Economy receipt and reward operations remain recoverable and idempotent across restart.

## 11. Future verification requirements — not authorized now

When separately authorized: simultaneous session acquisition, stale lease writes, DataStore throttling, UpdateAsync callback replay, server crash before save, crash after save before receipt acknowledgement, duplicate receipt, profile migration interruption, profile size limits, shutdown deadline, unavailable profile and no-default-overwrite behavior.

No tests or Studio execution are authorized or performed.

## 12. Future ideas register

- Profile migration ledger viewer for support with strict permissions.
- Player-facing purchase history with plain-language grant status.
- Cosmetic collection and loadout presets with versioned catalog references.
- Profile health summary that exposes no internal storage keys.
- Data retention registry tied to each stored field.
- Economy inflation and source/sink simulation.
- Role rotation fairness explanation that avoids exposing other players' private history.
- Recovery queue dashboard showing operation state without raw profile payloads.

## 13. Status

- [x] Profile ownership and service boundaries proposed.
- [x] Profile schema and session-lock requirements proposed.
- [x] Revision, idempotency and UpdateAsync callback constraints documented.
- [x] Economy, receipt and reward integration boundaries documented.
- [x] Migration, privacy and shutdown requirements documented.
- [ ] Exact profile schema and bounded history limits approved.
- [ ] Retry, lock lease and shutdown policy approved.
- [ ] Bootstrap and ReceiptHandler ownership reconciled.
- [ ] EconomyService and RewardService transaction tuples reconciled.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

Ruined Season — One profile owner. One current session. Every critical grant is recoverable.


---

## Departed participant reward recovery addendum — 2026-12-26

Static source review identifies a lifecycle conflict that the proposed profile transaction contract must resolve.

Current PlayerProfileSessionService releases a profile from Players.PlayerRemoving. MatchRuntimeService also handles PlayerRemoving through MatchService. MatchService may immediately resolve the match and RewardService attempts to grant every assigned participant. Current PlayerDataService:GrantRewardTransaction delegates to _updateOwnedSession, which requires the UserId to remain in the current server's loaded profile/session maps and the Player instance to remain in Players.

A departed participant can therefore cause reward completion to remain Pending after the profile is released. Do not rely on PlayerRemoving listener order or silently skip that participant.

Before implementation, approve one strategy:
1. An idempotent durable grant operation that is safe by UserId after departure and still enforces session fencing/stale-writer protection.
2. A separate durable pending-grant obligation that a future valid profile owner reconciles exactly once.
3. A bounded result/reward finalization handoff that retains profile ownership under an explicit shutdown/recovery policy.

Required semantics: stable MatchId + UserId + RewardDefinitionVersion identity; Pending is not success; retries reuse the same operation ID; no grant is lost if the participant disconnects; no stale server may mutate a newer profile session. Retention and recovery ownership require owner approval.

No strategy is selected by this addendum. No source code was modified or executed.


---

## Durable reward outbox reconciliation addendum — 2026-12-26

Proposed companion: [[Disconnected Reward Outbox and Profile Reconciliation Design]]. The profile remains single-writer and session-fenced. A match server must not directly mutate a departed participant's profile after its lease has been released or after another server may have acquired the profile.

Required future API:
- `ApplyDurableRewardGrant(player, envelope)` — applies an immutable grant only when this PlayerDataService instance owns the active profile lease for that Player.
- Envelope includes SchemaVersion, GrantId, MatchId, ResultId, UserId, RewardDefinitionVersion, server-calculated deltas and canonical PayloadFingerprint.
- Profile transaction ledger stores GrantId plus fingerprint and reward-definition version in the same UpdateAsync as the profile delta.
- Return Applied, AlreadyApplied, Conflict, ProfileNotLoaded, SessionLost, Pending or Unavailable distinctly.
- Same GrantId + same fingerprint is idempotent; same GrantId + different fingerprint is Conflict.

MatchResultsRepository stores the canonical per-MatchId RewardPlan and GrantDeliveryLedger independently of profile ownership. RewardService applies a grant through PlayerDataService under the exact profile lease, then MatchResultsRepository marks the grant Applied. If aggregate acknowledgement fails after profile persistence, replay sees the profile GrantId/fingerprint tombstone and marks Applied without double-awarding. No cross-key atomic transaction is assumed. Do not expose a userId-only write method that bypasses the profile lease.

The current source duplicate check only distinguishes transaction Type and does not compare the original grant payload. This is a contract gap, not an implemented feature. Tombstone and outbox retention/compaction require owner-approved replay guarantees.

Roblox's current player-data guidance also recommends ordered per-key request processing and jittered transient retries. Add an explicit per-user mutation queue and bounded shutdown drain to the future contract. No implementation or testing performed.

---
## Acquisition-scoped lease fencing and ordered mutation addendum — 2026-12-26

A deeper review of current source identified a static stale-session risk: SessionLock currently identifies an owner by JobId + ExpiresAt only. _updateOwnedSession does not compare a unique token for the exact profile acquisition; ReleaseProfile clears the lock when JobId matches. An old asynchronous operation/release can potentially be confused with a later same-server acquisition for the same UserId. A post-write Player identity check cannot undo an already persisted mutation.

Required future contract:
- Generate a fresh opaque LeaseToken and acquisition generation for every successful profile load, including same-server rejoin.
- Persist JobId + LeaseToken + ExpiresAt in SessionLock and keep the matching token in the local active session record.
- Every mutation, renewal and release compares Player instance identity, local token/generation, durable JobId, durable token and current expiry inside the non-yielding UpdateAsync transform.
- Evaluate current time inside the transform, not before the yielding request.
- A stale token returns SessionLost and cannot mutate or clear the current lease.
- Never expose or accept the lease token from clients; UserId alone is not write authority.

One per-user serialized queue must cover acquisition/migration, renewals, reward grants, receipt grants, spends, cosmetic changes, saves and release. Serialize the full retry lifecycle and publication of the returned profile into the in-memory cache. Bounded queue depth, retry budgets, exponential backoff with jitter, stable operation IDs and explicit Pending/QueueFull/Conflict/SessionLost/Unavailable statuses are required. No yielding inside UpdateAsync callbacks and no same-key re-entrant queue waits.

The durable reward outbox requires profile-side GrantId + payload fingerprint tombstones. Do not compact tombstones while any outbox/result can replay the ID. Retention requires an explicit replay cutoff, archive guarantee and support/refund dispute window.

Shutdown: one coordinator freezes new mutations, drains in-flight per-user queues, preserves unresolved receipt/result/outbox obligations and releases each profile only with its matching token. Roblox BindToClose has a 30-second hard wait; internal drain budget must leave headroom. See [[Profile Lease Fencing Ordered Persistence and Shutdown Design]].

No source implementation, tests or race reproduction performed.


---

## Durable reward grant API — proposed revision 1.1

The outbox dispatcher must call a profile-owner API with the currently connected Player instance and immutable grant envelope:

`ApplyDurableRewardGrant(player, grantEnvelope)`

The service derives UserId from the Player instance and validates the active local session record. UserId alone is not write authority. The operation is serialized through the same per-user queue as receipt grants, spends, saves and lease renewal.

The profile UpdateAsync transform must verify:
- current local Player instance is still the exact active session;
- local LeaseToken/acquisition generation matches;
- durable SessionLock JobId and LeaseToken match;
- current lease expiry has not elapsed;
- GrantId and canonical payload fingerprint are valid.

The grant delta and tombstone are committed in one profile-key update. A duplicate GrantId with matching fingerprint returns AlreadyApplied and original profile revision. A duplicate GrantId with a different fingerprint returns Conflict. If persistence is uncertain, return Pending/Unavailable; do not acknowledge the outbox.

A departed participant is not granted by calling this API with a bare UserId. The durable outbox remains queued until a future authorized profile session can apply it.


---

## P0 profile lease and ordered persistence protocol — proposed revision 1.3 (2026-12-26)

Source Research/84 defines the current-source-aligned protocol. The required durable lock is now explicitly JobId + unique LeaseToken + LeaseGeneration + AcquiredAt + ExpiresAt + ProtocolVersion. Candidate token is generated outside UpdateAsync and remains stable across callback retries. Every transform evaluates current time inside the non-yielding callback and compares durable token/generation, not JobId alone.

One per-UserId FIFO queue must serialize acquisition, mutations, receipts, reward grants, spends, renewal, save and release. Retries remain inside the current queue item; cache publication is ordered and revision-checked. Unknown write outcomes remain Pending until cache-bypassing verification or stable-ID replay.

Stable grant/receipt envelopes must include operation ID, definition/catalog version and canonical payload fingerprint. Reward outbox obligations survive participant departure; only the current profile owner can apply a grant. No bare UserId write bypass is permitted. Tombstones cannot be compacted while a result/outbox/receipt can replay them.

Migration from JobId-only leases requires draining all old writers because old code ignores LeaseToken. Shutdown must be owned by one coordinator; Roblox BindToClose callbacks run in parallel if multiple are registered and have a 30-second hard wait. Exact lease/queue/retention/deadline values remain owner decisions.

Official platform sources:
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching
- https://create.roblox.com/docs/reference/engine/classes/DataModel

No implementation, testing or runtime execution performed.


---

## Source lease, ordered queue and grant fingerprint reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current source PlayerDataService persists SessionLock.JobId + ExpiresAt only, captures time before yielding UpdateAsync, has no per-UserId FIFO queue, and uses reward/receipt tombstones without canonical payload fingerprints. The source also retries direct UpdateAsync requests with fixed waits.

The target protocol requires:
- JobId + unique LeaseToken + LeaseGeneration + AcquiredAt + ExpiresAt + ProtocolVersion.
- LeaseToken generated once outside UpdateAsync and reused across retries of that acquisition.
- Current time evaluated inside every non-yielding transform.
- Exact Player instance + JobId + LeaseToken + LeaseGeneration + unexpired lock checked for every mutation, renewal and release.
- No same-JobId reacquisition of an unexpired lock without a new approved session decision.
- One per-UserId FIFO queue spanning acquisition, migration, mutations, receipts, rewards, spends, renewal, save, retry, cache publication and release.
- Retries remain inside the active queue item; cache publication is ordered.
- Reward GrantId and PurchaseId use separate canonical payload fingerprints and definition/catalog versions.
- Same ID/same fingerprint returns AlreadyApplied; same ID/different fingerprint returns Conflict.
- Offline participant rewards are applied only through a future valid profile lease through RewardService's grant dispatcher; never by bare UserId after release.
- PlayerProfileSessionService departure/shutdown release is coordinated through one ShutdownCoordinator.

Legacy JobId-only locks require a controlled old-writer drain/compatibility barrier; new token-aware code cannot fence old writers that ignore LeaseToken. Exact lease, queue, retry, retention and shutdown values remain owner decisions.

See [[../Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] for the current proposed profile/receipt/lease boundary.


---

## PlayerProfileSessionService coordination — proposed revision 1.2

PlayerProfileSessionService is a lifecycle adapter only. It calls PlayerDataService public LoadProfile/ReleaseProfile methods and never writes profile keys. Departure release must be a per-UserId FIFO operation fenced by exact Player instance + LeaseToken + LeaseGeneration. ShutdownCoordinator owns global drain order. See [[PlayerProfileSessionService - API Contract]].


## Source reconciliation addendum — 2026-12-26 (P0-J)

Static source alignment: the current module uses JobId + ExpiresAt only, has no distributed LeaseToken/LeaseGeneration, no per-user FIFO command queue, and does not fence cache publication by committed revision. `RenewSession` checks JobId but does not reject an expired ExpiresAt; `LoadProfile` and `_updateOwnedSession` capture `now` before the yielding UpdateAsync/retry path. Reward/spend idempotency does not consistently compare canonical payload fingerprints. ReleaseProfile and Destroy can clear local state after a failed durable release.

Contract requirement for the next revision:
- Lease claim atomically increments LeaseGeneration and issues an opaque LeaseToken.
- Renew, profile mutation and release compare JobId + LeaseToken + LeaseGeneration + expected profile revision inside UpdateAsync.
- A per-UserId queue serializes load, renew, reads requiring ordering, mutations, cache publication and release.
- Cache publication is monotonic by committed ProfileRevision; stale completions cannot replace newer snapshots.
- Reward grants, economy spends and platform receipts use separate idempotency namespaces with payload/definition fingerprints.
- Shutdown freezes new work, drains bounded queues, attempts matching-token release, and surfaces unresolved durable release obligations; it must not report local cleanup as successful durable release.
- ProfileSessionService owns player lifecycle orchestration; PlayerDataService owns the actual lease and durable mutation. There is one release path, not competing release owners.

Do not select lease duration, queue deadlines, retry budgets, retention or compaction values without owner approval. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


## Owner approval reconciliation — OD-008–OD-012 — 27 December 2026

The owner-approved profile protocol is OD-008–OD-012: each successful acquisition receives a unique opaque LeaseToken and monotonically increasing LeaseGeneration; renewal, mutation and release verify both; legacy JobId-only writers are drained before token fencing becomes authoritative; all profile mutation categories share one FIFO queue per UserId; retries remain inside the queued operation with stable operation identity/fingerprint; and durable reward grants apply atomically with a stable GrantId/fingerprint under a valid lease. Numeric lease/queue/retry/retention values remain configurable TBDs and must be chosen from operational evidence. No source implementation is implied.


## OD policy crosswalk — approved profile protocol — 27 December 2026

OD-008–OD-012 approve the profile protocol: each successful acquisition receives a unique opaque LeaseToken and monotonically increasing LeaseGeneration; renewal, mutation and release verify both; legacy JobId-only writers are drained before token fencing becomes authoritative; all profile mutation categories share one FIFO queue per UserId; retries remain inside the queued operation with stable operation identity/fingerprint; and durable reward grants apply atomically with a stable GrantId/fingerprint under a valid lease. Numeric lease/queue/retry/retention values remain configurable TBDs and must be chosen from operational evidence. No source implementation is implied.


## Canonical source re-audit addendum — 27 December 2026 (RS-PERSISTENCE-RESEARCH-008)

The current canonical source does not yet satisfy the contract's proposed exact lease protocol. Its durable SessionLock contains JobId + ExpiresAt only; normalization drops any LeaseToken/LeaseGeneration. LoadProfile may replace an unexpired same-JobId lock. _updateOwnedSession captures time before yielding UpdateAsync. RenewSession compares only JobId and may renew an expired matching lock. ReleaseProfile clears any same-JobId lock without exact acquisition identity and clears local maps even when persistence is unresolved.

The local post-call Player-map check in _updateOwnedSession is useful but insufficient: an operation's UpdateAsync transform may already have changed durable state before that check rejects its result. The old Player's delayed ReleaseProfile can also clear a newer same-server acquisition because durable identity is still just JobId.

PlayerDataService currently has no per-UserId FIFO covering acquisition, mutation, retries, cache publication and release. Its retry waits are fixed incremental delays, not bounded exponential backoff with jitter. GrantRewardTransaction records Type/AppliedAt but no canonical payload fingerprint/reward version; same transaction ID with a changed payload is not reliably rejected. GrantPurchase has no immutable grant-version/payload fingerprint check.

Required source convergence:
- persist a LeaseToken and LeaseGeneration per acquisition; generate once outside UpdateAsync and reuse across that acquisition's retries;
- compare exact JobId + LeaseToken + LeaseGeneration and evaluate expiry inside every transform;
- prevent expired-token renewal and fence cache publication/release;
- put all per-UserId profile operations and their full retry/reconciliation/cache lifecycle in one FIFO;
- atomically commit grant/purchase mutations with stable identity and canonical payload fingerprints;
- drain legacy JobId-only writers before enabling token enforcement.

See [[Research/2026-12-27 Ruined Season Profile Lease Fencing Transfer Attempt Correlation and Cross-Repository Drift Audit]]. Numeric lease, retry, queue, retention and drain values remain owner-controlled. No implementation or test execution is claimed.
