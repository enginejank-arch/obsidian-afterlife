# Ruined Season — Profile Lease Fencing, Ordered Persistence and Shutdown Design

**Date:** 2026-12-26  
**Status:** Supporting historical architecture analysis; no implementation. Use [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] for the canonical profile-lifecycle proposal.  
**Source baseline:** `enginejank-arch/Afterlife` main @ `3dfaa3271b89be554be8674400f97fa41dda239d`.

## Executive finding

A fresh static review uncovered a more fundamental profile-integrity risk than the missing per-user request queue: PlayerDataService identifies a profile lease by server JobId only. It does not use a unique token for each profile acquisition. Stale asynchronous work from an earlier player session can therefore potentially be mistaken for work from a later same-server session for the same UserId.

The design needs a unique per-acquisition lease token, validation inside every DataStore transform, a serialized per-user mutation queue, and a single bounded shutdown coordinator. This is a design risk inferred from source; it was not executed.

## 1. Exact current-source observations

1. Durable SessionLock currently stores JobId and ExpiresAt.
2. `_updateOwnedSession` captures `now` before its yielding UpdateAsync call and validates JobId/expiry against that timestamp.
3. The transform does not compare a unique token belonging to the exact acquisition that initiated the operation.
4. `ReleaseProfile` clears SessionLock when JobId matches; it does not prove that the release belongs to the current acquisition.
5. The service has no explicit per-user queue covering UpdateAsync calls, transient retries and publication of the returned profile into the in-memory session cache.
6. `PlayerDataService:Destroy()` releases profiles sequentially. MatchPlaceBootstrap cleanup also calls ProfileSessionService:Destroy(), which releases loaded profiles before PlayerDataService:Destroy() runs. There is no shared drain coordinator.
7. Roblox documents a hard 30-second BindToClose wait; callbacks are invoked in parallel. Current sequential release has no explicit bounded budget or prioritization.

## 2. Same-server rejoin race (static inference)

- Old Player instance owns UserId U in server S.
- A profile mutation or release starts and yields.
- Old instance leaves; its profile is released.
- U rejoins S and a new Player instance acquires the profile. JobId remains S.
- Delayed work from the old acquisition reaches UpdateAsync. The durable JobId still matches, and there is no acquisition token to distinguish the old session from the new one.
- The post-write local Player-instance check can return SessionLost after a stale mutation or lock clear has already been persisted.

A token fence is required in the DataStore transform itself; a post-write check alone cannot undo the mutation.

## 3. Proposed per-acquisition lease fence

Persist SessionLock fields:
- JobId;
- fresh opaque LeaseToken for every acquisition;
- local LeaseGeneration/acquisition nonce;
- ExpiresAt.

Every owned mutation, renewal and release compares:
1. current Player instance identity;
2. local active LeaseToken/Generation;
3. durable JobId;
4. durable LeaseToken;
5. current expiry evaluated inside the non-yielding UpdateAsync transform.

A stale operation or release returns SessionLost and cannot change the profile. UserId alone is never write authority. LeaseToken is internal and never client supplied.

## 4. Proposed per-user serialized queue

One queue per profile key serializes acquisition/migration, renewal, rewards, purchases, spends, cosmetics, saves and release. The queue includes the complete retry lifecycle and publication of the resulting in-memory snapshot. This prevents an older retry or stale response from overtaking a newer mutation.

Requirements:
- bounded queue length and request budget;
- observable depth/oldest age and sanitized operation class;
- bounded exponential backoff with jitter;
- no retry for invalid requests, stale lease or definitive conflict;
- stable operation IDs across retries;
- Pending for unknown outcomes;
- no yielding inside UpdateAsync callbacks;
- explicit re-entrancy rules to avoid a queue deadlock.

Roblox's official player-data reference specifically describes a per-key ThreadQueue because an older retry can overwrite a newer state even when UpdateAsync is used. It is reference guidance, not a drop-in production solution. See [Roblox player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing) and [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices).

## 5. Outbox and idempotency retention

The earlier Research/51 recommendation for a separate durable reward outbox is superseded as the V1 authoritative design by [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]]. The canonical proposal keeps GrantDeliveryLedger inside MatchResultsRepository; any later dispatcher/materialized queue must remain non-authoritative and use the exact profile lease token and per-user queue.

The profile mutation and GrantId + payload fingerprint tombstone must be committed in one profile-key UpdateAsync. MatchResultsRepository marks the matching GrantDeliveryLedger entry Applied only after durable profile confirmation. If acknowledgement fails, replay checks the tombstone and does not double-award.

A permanent per-profile transaction ledger can grow without bound. But pruning a tombstone while an outbox record can replay reopens duplicate-award risk. Before compaction, define the maximum outbox replay age, delayed result recovery age, archive guarantees, support/refund dispute window and schema compatibility. Compact only when no valid replay path can present the old ID again. Do not invent a retention duration.

PurchaseId remains a separate receipt identity. A receipt must not be acknowledged as granted until the grant and receipt record are durably committed. A duplicate PurchaseId with incompatible product/payload is a conflict.

## 6. Shutdown under Roblox's 30-second bound

One shutdown coordinator should:
1. Enter Draining and reject new gameplay/economy mutations.
2. Stop admission/return work and preserve result, GrantDeliveryLedger and ReturnLedger obligations.
3. Stop accepting new receipt work without falsely acknowledging unresolved receipts.
4. Await in-flight per-user queue work up to an internally budgeted deadline.
5. Release every owned lease only with its matching token.
6. Leave unconfirmed releases to expire while durable obligations remain recoverable.
7. Destroy services after drain or durable handoff.
8. Record sanitized aggregate status and correlation IDs.

The internal deadline must leave headroom below the platform's 30-second hard wait. Exact deadline/concurrency limits require owner approval and capacity modeling. See [DataModel:BindToClose](https://create.roblox.com/docs/reference/engine/classes/DataModel) and [Roblox player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

## 7. Future ideas

- Profile-session timeline with hashed lease identifier and profile revision.
- Per-user queue diagnostics: depth, oldest age, retry state and operation class.
- Player-safe persistence incident code for support.
- Compact grant ledger archive with verifiable replay cutoff.
- Shutdown budget dashboard.
- Stale lease, unknown UpdateAsync and pending receipt recovery runbook.
- Source contract map connecting every persistent mutation to its queue and lease fence.

## 8. Owner decisions

- Lease duration and renewal cadence.
- Queue capacity, retry limits, backoff and shutdown drain budget.
- Outbox replay and tombstone retention horizon.
- Profile ledger archival/compaction guarantees.
- Support/refund dispute window and incident escalation.
- Behavior when a profile cannot be released before shutdown.

## 9. Status

- [x] Current source lease fields and validation path reviewed.
- [x] Same-server stale-session risk documented as static inference.
- [x] Per-acquisition token fence proposed.
- [x] Per-user serialized queue proposed.
- [x] Shutdown coordinator and 30-second platform bound documented.
- [x] Future ideas recorded.
- [ ] Owner approval.
- [ ] PlayerDataService and profile-session contracts reconciled.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.

**No implementation, tests, playtests, Studio/runtime execution, publishing or deployment occurred.**


---

## Source re-audit addendum — 2026-12-26

The current linked source repository was re-read at main after Research/64. This addendum tightens the previous lease proposal against the actual PlayerDataService and MatchBackend implementations.

### P0 profile persistence

The current PlayerDataService still:
- persists JobId + ExpiresAt without a unique acquisition LeaseToken;
- captures the lease check time before the yielding UpdateAsync call;
- renews by JobId without token or expiry fencing;
- releases any same-JobId lock without verifying the exact Player/acquisition;
- has no per-UserId FIFO queue spanning retries and cache publication;
- stores reward transaction Type/AppliedAt without a payload fingerprint or reward version.

Added source Research/65 with a detailed lease, queue, reward outbox, tombstone retention, mixed-version migration and shutdown design. Its key additional constraint is that old and new server builds cannot safely share profile writes during migration because old code ignores LeaseToken; a controlled server-drain/compatibility barrier is required.

### P0 MatchBackend ownership

The current MatchBackend directly obtains AFTERLIFE_MatchTransfers_v1 and writes L_<LobbyId> records. The MatchRecordRepository contract proposes a separate owner, but no repository source module exists. MatchBackend currently keeps one active record per lobby; a later attempt may replace a terminal record, so historical attempt retention is not established.

Added source Research/66 with a compatibility-first extraction recommendation: keep MatchBackend as the public facade and make MatchRecordRepository its sole private persistence dependency and writer. Preserve the existing store/key/record shape first; do not dual-write. A later MatchId index requires a staged multi-key protocol.

The source also exposes an arrival/failure race to resolve: aggregate failure handling can mark NotLaunched when no arrivals are recorded yet, while RecordArrival accepts only LaunchRequested, Launched or Pending. A late arrival racing with that state transition could be rejected. Per-player arrival facts must be monotonic, and aggregate NotLaunched requires a reconciliation barrier.

### Status and boundary

Both new notes are static audit/design only. No Lua source, tests, Studio/runtime, publishing, deployment or playtesting were changed or run. Owner-controlled values and partial-transfer policy remain open.


---

## Current-source protocol deepening — Research/84 — 2026-12-26

Research/84 converts the existing token/queue proposal into an acquisition, mutation, renewal, release, outbox, receipt, migration and shutdown protocol. It explicitly addresses UpdateAsync callback retries, unknown write outcomes, cache-bypassing verification, per-key queue ordering, queue overflow, mixed-version writer safety and the 30-second BindToClose bound.

Key requirements:
- Candidate LeaseToken is generated outside UpdateAsync and reused across callback retries.
- Durable transform checks exact JobId + LeaseToken + LeaseGeneration and computes current time inside the callback.
- One per-UserId FIFO queue includes retries and cache publication, not only the network call.
- Unknown outcome is Pending until verification or idempotent replay.
- Reward/receipt deltas and fingerprint tombstones commit atomically in the profile key.
- MatchResultsRepository GrantDeliveryLedger acknowledgement follows profile-side Applied/AlreadyApplied confirmation.
- Legacy JobId-only servers must be drained before relying on token fencing.
- One shutdown coordinator owns persistence drain; multiple BindToClose callbacks run in parallel.

Exact lease/queue/retention/shutdown values remain owner decisions. No code was implemented or tested.


## Canonical source re-audit — 27 December 2026 (RS-PERSISTENCE-RESEARCH-008)

The latest canonical vault source was fetched directly. PlayerDataService persists only JobId + ExpiresAt; LoadProfile permits same-JobId lock replacement; _updateOwnedSession captures time before yielding UpdateAsync; RenewSession compares JobId but not durable acquisition identity or current expiry; ReleaseProfile clears any same-JobId lock. _updateOwnedSession does perform a post-call exact Player-map check, but this cannot reverse a durable transform already committed under the weak JobId-only fence.

PlayerProfileSessionService adds a same-UserId load-marker race: PlayerRemoving clears _loading[UserId] immediately, and an older async _load completion later clears the same key. A stale old Player release can therefore race a new same-server acquisition. The race is static inference, not a reproduced runtime failure.

The transfer side has a parallel stale-operation issue: MatchBackend ignores TeleportInitFailed's fifth TeleportOptions parameter and uses _activeByUserId[UserId]. The aggregate failure path can set NotLaunched before delayed arrival evidence is recorded; RecordArrival rejects NotLaunched. LaunchRequested/Pending can also remain ambiguous after a crash between the durable claim and TeleportAsync outcome.

See [[Research/2026-12-27 Ruined Season Profile Lease Fencing Transfer Attempt Correlation and Cross-Repository Drift Audit]] for the complete file hashes, source interleavings, exact correction invariants, upstream repository drift, Roblox references and acceptance matrix. No source code or tests were changed/executed.
