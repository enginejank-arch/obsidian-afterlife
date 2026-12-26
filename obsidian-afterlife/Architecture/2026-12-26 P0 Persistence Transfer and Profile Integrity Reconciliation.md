# AFTERLIFE — P0 Persistence, Transfer and Profile Integrity Reconciliation

**Date:** 26 December 2026  
**Status:** Cross-repository design reconciliation; proposed, owner approval pending  
**Vault:** `enginejank-arch/obsidian-afterlife` · `main`  
**Source:** `enginejank-arch/Afterlife` · `main`  
**Execution boundary:** Vault design/documentation only. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Why this is the next P0

The current V1 is not operational. The current source has a real multiplayer foundation, but the durable transfer and profile-session boundaries are not yet reconciled with the contracts. These are upstream blockers: gameplay, results, rewards and return-to-hub cannot be safely integrated on top of ambiguous persistence ownership.

This P0 synthesis consolidates source Research/84–86 and Vault architecture notes. Use P0-A for transfer state/persistence, P0-K for the canonical profile lease/mutation/shutdown target, and P0-E for result/reward/return persistence. It remains supporting analysis rather than a competing authority.

## 2. P0-A — transfer record single-writer reconciliation

### 2.1 Static source facts

The current `src/server/Services/MatchBackend.lua`:
- opens `AFTERLIFE_MatchTransfers_v1` directly;
- constructs `L_<LobbyId>` keys and performs direct GetAsync/UpdateAsync operations;
- has no per-key FIFO request queue or ordered retry wrapper;
- maintains one current record per LobbyId and can replace a previous terminal attempt;
- connects TeleportInitFailed without its fifth TeleportOptions argument;
- correlates a failure through a process-local UserId map;
- places MatchId and LobbyId, but not complete attempt correlation, into TeleportData;
- may aggregate failed players into NotLaunched while a late arrival is still possible;
- can leave a launch claim ambiguous after a process crash.

The Vault MatchBackend contract already declares MatchRecordRepository as a dependency and durable-record owner. No MatchRecordRepository source module is present in the source baseline described by the current source audits. This is a source/contract ownership mismatch, not an invitation to create two writers.

### 2.2 Stable ownership boundary — proposed

| Component | Sole responsibility | Must not do |
|---|---|---|
| LobbyService | In-memory lobby state, membership, start authorization and start token | Persist match transfer records |
| MatchCoordinator | Start/transfer orchestration and recovery calls | Write transfer records or own durable keys |
| MatchBackend | Stable public facade; validates Player/TeleportService context, initiates server teleports, translates events to domain calls | Acquire DataStore, construct keys, perform UpdateAsync transitions after extraction |
| MatchRecordRepository | Sole durable transfer-record writer; schema, keys, transforms, revisions, per-key queue, retry, read verification, archive | Own lobby membership or call TeleportAsync |
| MatchArrivalService | Destination admission and durable arrival request through MatchBackend | Write repository records directly |
| MatchPlace runtime | Consume a durably admitted roster and report match lifecycle through public APIs | Treat TeleportData as authorization |

**Recommendation:** preserve MatchBackend's public methods and inject MatchRecordRepository privately. This minimizes caller changes and preserves a single facade. The recommendation is not an owner-approved implementation decision.

### 2.3 Migration — staged, no dual writer

**Phase A: compatibility-preserving extraction**
1. Repository acquires the existing `AFTERLIFE_MatchTransfers_v1` store.
2. Preserve the current `L_<LobbyId>` key and record shape.
3. Move key construction, transforms, revisions, per-key FIFO, retries and safe reads behind MatchRecordRepository.
4. Keep MatchBackend as the only caller-facing orchestration facade.
5. Provide compatibility reads for existing records.
6. Do not dual-write, run parallel writers or destructively migrate unresolved records.

**Phase B: attempt-history schema (separate owner approval)**
- Prefer immutable attempt records keyed by MatchId plus a LobbyId pointer with expected revision/StartToken, or explicitly approve a bounded embedded attempt history.
- Write the attempt record before moving the lobby pointer.
- A failed pointer update leaves an orphan Prepared record that must not launch.
- Keep legacy records read-only until a documented drain/migration cutoff.
- Make staged writes and recovery states explicit.
- Do not choose retention or compaction periods without approval.

Phase A is the lower-risk path because it preserves existing durable keys and caller behavior. Phase B is not a prerequisite to first removing the current ownership contradiction.

### 2.4 Transfer record and state semantics

Every attempt needs immutable identity and monotonic revision. Minimum identity/correlation fields:
- SchemaVersion, RecordRevision;
- LobbyId, StartToken, MatchId, TransferId;
- StartAttemptId, LaunchAttemptId;
- PlaceId, ReservedServerId, MapId;
- immutable ordered roster and roster fingerprint;
- per-player PlayerTransferAttemptId and attempt history;
- per-player ArrivalAttemptId, actual reserved-server identity and arrival timestamp;
- aggregate state, created/updated timestamps and sanitized terminal/recovery reason.

Do not put currency, inventory, profile payloads, access credentials or unrelated personal data in transfer records.

**Aggregate states (proposed):** Prepared → LaunchClaimed → LaunchUnknown → Launched / PartiallyArrived → Completed, with FailedAll, Cancelled and RecoveryRequired only through guarded terminal transitions.

**Per-player states (proposed):** NotAttempted → Claimed → TeleportRequested → ArrivalVerified or InitFailed → RetryEligible → RetryClaimed → RetryExhausted.

Invariants:
- ArrivalVerified is monotonic and never removed by a failure event.
- InitFailed applies only to its exact PlayerTransferAttemptId.
- A retry has a new PlayerTransferAttemptId but keeps the same MatchId, TransferId and ReservedServerId.
- FailedAll requires a durable reconciliation barrier proving every exact current player attempt failed and no arrival was recorded.
- A late valid arrival wins over a not-yet-committed aggregate failure candidate.
- LaunchUnknown is never silently rewritten to Prepared/NotLaunched.
- Completed means every roster member satisfies the approved arrival policy; TeleportAsync returning is not proof of arrival completion.

### 2.5 Attempt correlation and recovery

TeleportInitFailed's fifth argument is TeleportOptions. Use its GetTeleportData() and destination context to correlate the exact failed attempt. The current Roblox API reference documents the fifth argument and states that a group teleport fires once per player. The event's options object is a retry-populated object, not necessarily the exact same instance as the original call.

Proposed correlation envelope:
- MatchId, LobbyId, StartToken;
- LaunchAttemptId;
- PlayerTransferAttemptId;
- non-secret schema/version and diagnostic correlation ID.

At the source server, compare the event Player, destination PlaceId, MatchId, StartToken, LaunchAttemptId and PlayerTransferAttemptId with the durable record before recording a failure. A stale/mismatched event is diagnostic-only and cannot mutate the current attempt.

At destination, TeleportData is only a lookup hint. MatchArrivalService must validate source game/place, current PlaceId, reserved-server identity, exact MatchId/TransferId, roster membership and durable record before admitting. ReservedServerId must remain server-only; never expose it to clients.

A thrown TeleportAsync or uncertain DataStore response is not proof of no side effect. Mark LaunchUnknown/Pending and reconcile from durable arrival/failure facts. Never automatically replay a full group launch from an ambiguous state.

### 2.6 Per-key persistence ordering

One FIFO queue per durable key must serialize every read/modify/write transition and its retries. Retries remain inside the same queue item. Use stable operation IDs and expected RecordRevision. UpdateAsync transforms must be deterministic, side-effect-free and non-yielding. If a write response is uncertain, verify the durable state with a cache-bypassing read before deciding whether to replay.

Roblox's current data-store guidance specifically warns that older retries can overtake newer writes and recommends ordered per-key retries, bounded exponential backoff with jitter, UpdateAsync for shared state, and follow-up verification when a write outcome is unknown. UpdateAsync consumes both read and write budget. MemoryStore is temporary/ephemeral and must not be the authoritative record of completed matches.

## 3. P0-B — profile lease, ordered mutation and shutdown reconciliation

### 3.1 Static source facts

The current PlayerDataService/profile-session design is recorded as having:
- SessionLock based on JobId + ExpiresAt, without a unique token per acquisition;
- lease validation based on time captured before a yielding UpdateAsync rather than current time evaluated inside the transform;
- release/renewal without an acquisition-scoped token fence;
- no per-UserId FIFO queue spanning mutations, transient retries and publication of the in-memory profile snapshot;
- reward tombstones without a canonical payload fingerprint;
- sequential cleanup split across ProfileSessionService and PlayerDataService rather than one drain coordinator.

These are static source observations and risk analysis, not reproduced runtime failures.

### 3.2 Profile authority — proposed

PlayerDataService remains the sole persistent profile writer. PlayerProfileSessionService owns acquisition/release lifecycle and emits profile readiness. EconomyService and RoleService call narrow PlayerDataService APIs; ReceiptHandler is the single ProcessReceipt owner per running server; RewardService never writes profile storage directly.

Each acquisition gets a fresh opaque LeaseToken and generation. Every mutation, renewal and release must compare the exact Player instance, local token/generation, durable JobId, durable LeaseToken and current expiry inside the non-yielding UpdateAsync transform. UserId or JobId alone is not write authority.

### 3.3 Ordered per-user queue

One per-UserId queue serializes:
- acquisition and schema migration;
- profile reads that depend on current revision;
- currency, cosmetics, progression and role-history writes;
- purchase receipt grants;
- match reward grants;
- lease renewal and release;
- retries and in-memory snapshot publication.

The queue must have bounded capacity and observable depth/oldest age. Use bounded exponential backoff with jitter for transient errors; do not retry invalid requests or stale-lease conflicts. Unknown write outcomes remain Pending until verified or idempotently replayed with the same operation identity. Define re-entrancy to avoid queue deadlocks.

### 3.4 Durable reward outbox and receipt separation

A match result creates an immutable RewardPlan and per-player GrantDeliveryLedger entries inside MatchResultsRepository. RewardService claims each obligation and applies it only through PlayerDataService while the correct profile lease is held, then marks the aggregate ledger Applied only after the profile-side mutation and idempotency tombstone are confirmed. The separate RewardOutboxRepository document is an alternative/future materialization only, not a second V1 authority.

Grant identity should include MatchId + UserId + RewardDefinitionVersion and a canonical payload fingerprint. Same identity/same fingerprint returns AlreadyApplied; same identity/different fingerprint returns Conflict. PurchaseId remains a separate receipt namespace. A receipt is not acknowledged as granted until its durable grant is confirmed.

Never mutate a departed player's profile after its lease is released or another server may own it. The match result and reward obligation remain durable until a valid profile owner can apply them.

### 3.5 Replay horizon and tombstone retention

A grant tombstone cannot be pruned while any pending Result/GrantDeliveryLedger entry, archive or recovery path can replay the same GrantId. Before compaction, define:
- maximum replay/recovery horizon;
- archive completeness and proof;
- support/refund dispute window;
- schema compatibility and migration cutoff.

These are owner decisions. Do not invent a retention duration.

### 3.6 Single shutdown coordinator

One coordinator should:
1. Enter Draining and reject new gameplay/economy mutations.
2. Stop new admissions/returns and preserve Result, GrantDeliveryLedger and ReturnLedger obligations.
3. Stop accepting new receipt work without falsely acknowledging unresolved receipts.
4. Drain in-flight per-user queues to an internally budgeted deadline.
5. Release only leases whose exact token/generation is still owned.
6. Preserve unresolved writes and grants for recovery.
7. Destroy services only after drain or durable handoff.
8. Emit sanitized aggregate status and correlation IDs.

Roblox documents a 30-second BindToClose wait bound and parallel callback execution. The internal drain budget must leave headroom; exact deadline, concurrency, queue capacity, retry and lease values require owner approval and capacity modeling.

## 4. Platform research — current official Roblox guidance

- DataStoreService is for durable cross-session state; MemoryStore is for frequent temporary state. Do not store durable completion facts only in MemoryStore.
- UpdateAsync reads the latest value before its transform, but the transform cannot yield. It consumes both read and write budget.
- A failed UpdateAsync response can leave the final backend state unknown; verify with a follow-up read without cache before replay.
- Roblox's player-data/purchasing guidance describes a queue per key, serial processing, retries inside the queued operation and session locking as a pattern to avoid older retries overwriting newer state.
- TeleportAsync is server-only; use TeleportOptions.ReservedServerId for reserved matches. TeleportData is visible to the client and unencrypted, so it must not carry secrets or authoritative currency/inventory.
- TeleportInitFailed supplies the exact failed Player, target PlaceId and TeleportOptions retry context. Group teleport failures fire per player.
- Private/reserved server identity must be distinguished from JobId: ReservedServerId/PrivateServerId is stable across instances; JobId identifies a running instance.

Official references:
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)
- [Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [TeleportService API](https://create.roblox.com/docs/reference/engine/classes/TeleportService)
- [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers)
- [DataModel / BindToClose](https://create.roblox.com/docs/reference/engine/classes/DataModel)

## 5. Research work packages — parallel review lenses

These are work packages for continued research and design review, not claims that independent agents were run:
1. **Persistence correctness:** key ownership, transform invariants, revisions, request budgets and unknown outcomes.
2. **Teleport correctness:** event correlation, attempt identity, reserved-server identity and late-arrival races.
3. **Crash recovery:** LaunchUnknown, staged writes, orphan records, restart behavior and operator recovery.
4. **Profile integrity:** lease fencing, same-server rejoin, stale callbacks and per-user queue ordering.
5. **Reward integrity:** immutable Result, GrantDeliveryLedger delivery, payload fingerprints, receipt separation and replay horizon.
6. **Operations:** bounded queues, shutdown drain, metrics, alerting, sanitized support evidence and rollback.
7. **Security/privacy:** secret isolation, client-visible teleport data, minimum durable fields, retention and erasure.
8. **Migration safety:** legacy compatibility, no dual writers, mixed-version server drain and rollback boundaries.

Each work package must end with evidence, source/contract diff, design consequence, unresolved decision and future idea. Public platform metrics are not substitutes for AFTERLIFE telemetry.

## 6. Future ideas register

- Transfer attempt timeline with one row per player attempt and event correlation.
- Operator view of LaunchUnknown/RecoveryRequired attempts without exposing secrets.
- Durable record archive with explicit proof before compaction.
- Queue health dashboard: per-key/per-user depth, oldest age, retry class and pending age.
- Profile lease timeline using a hashed diagnostic token, never the token itself.
- GrantDeliveryLedger reconciliation dashboard and tombstone replay-horizon report.
- Automated contract/source ownership matrix to detect a second DataStore writer.
- Release manifest that binds code version, contract version, map catalog version and persistence schema compatibility.

## 7. Owner decisions still required

- Approve MatchBackend facade + MatchRecordRepository sole-writer ownership.
- Approve Phase A extraction and separately decide Phase B attempt-history migration.
- Approve LaunchUnknown reconciliation horizon and manual/operator resolution policy.
- Approve partial-arrival and partial-return rules.
- Approve lease duration/renewal cadence, queue capacity, retry/backoff and shutdown budget.
- Approve GrantDeliveryLedger/profile tombstone replay horizon, archive guarantee and support/refund window.
- Approve mixed-version server drain and migration cutoff.

No value or policy is silently selected here.

## 8. Acceptance criteria — specified, not executed

- One and only one durable transfer writer exists.
- MatchBackend contains no direct DataStore key/transform ownership after the separately authorized extraction.
- Existing L_<LobbyId> records remain readable through the compatibility phase.
- Stale TeleportInitFailed events cannot mutate a newer attempt.
- Late valid arrivals cannot be rejected by a premature aggregate failure.
- LaunchUnknown cannot trigger blind full-group relaunch.
- Per-key retries cannot overtake newer operations.
- Every profile mutation is fenced by exact acquisition token/generation.
- Per-user queue includes retry and snapshot publication.
- Outbox grants and receipt grants are idempotent and payload-fingerprinted.
- Departed-player rewards remain durable without writing into an unowned profile.
- Shutdown preserves uncertain durable obligations and releases only matching leases.

These are future design/verification acceptance criteria. No tests or verification were run.

## 9. Status

- [x] Existing source/contract mismatch identified and consolidated.
- [x] Phase A/Phase B transfer ownership recommendation documented.
- [x] Attempt correlation, monotonic arrivals and LaunchUnknown semantics documented.
- [x] Profile lease fencing, per-user queue and shutdown design cross-linked.
- [x] Official Roblox platform guidance refreshed and linked.
- [x] Parallel research work packages and future ideas recorded.
- [ ] Owner decisions approved.
- [ ] Existing API contracts reconciled to one final revision.
- [ ] Implementation separately authorized.
- [ ] Verification separately authorized.
- [ ] Production approval.

**No source code was modified. No tests, playtests, Studio/runtime execution, publishing or deployment occurred.**


## Transfer contract reconciliation update — 26 December 2026

See [[2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] for the exact source/contract matrix and the proposed Phase A facade-preserving extraction. The MatchBackend, MatchRecordRepository and MatchArrivalService contract addenda now align the intended public call path. This supersedes any ambiguous reading that MatchArrivalService should write MatchRecordRepository directly. Owner approval remains pending.


## Profile/receipt/outbox contract reconciliation update — 26 December 2026

See [[2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] for the canonical lease-token/FIFO/fingerprint/shutdown proposal and [[2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] for durable grant/return ownership. [[../API Contracts/ShutdownCoordinator - API Contract]] remains the shutdown interface proposal. The separate RewardOutboxRepository is a non-authoritative future materialization only. Owner decisions remain open.
