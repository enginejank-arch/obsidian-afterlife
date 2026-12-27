# P0-K — Canonical Profile Lease, Mutation, Reward and Shutdown Lifecycle

**Date:** 26 December 2026  
**Status:** Canonical lifecycle design; no implementation  
**Authority:** OD-008–OD-012 and OD-018/OD-019 approve the architecture principles. Lease/queue/retry/retention/shutdown values and recovery procedures remain operational parameters to select from evidence; canonical source remains read-only in this design pass.

## 1. Purpose

This note turns the P0-J static findings into one end-to-end contract for PlayerDataService, PlayerProfileSessionService, reward delivery and shutdown. It is the canonical continuation design for P0-B/P0-E; it does not claim the source implements these behaviors.

## 2. Single-owner model

| Concern | Sole owner | Non-owner responsibilities |
|---|---|---|
| Player profile schema, durable profile key, lease claim/renew/release | PlayerDataService | ProfileSessionService orchestrates player lifecycle only |
| Player join/admission load orchestration | PlayerProfileSessionService | MatchArrivalService proves transfer admission |
| Per-user ordered mutation execution | PlayerDataService queue | Economy/Reward/Receipt submit typed commands |
| Match result and reward/return obligations | MatchResultsRepository | MatchService finalizes; RewardService delivers persisted grant obligations |
| Reward calculation | Versioned RewardPolicy invoked by MatchResultsService | RewardService only delivers persisted GrantDeliveryLedger obligations |
| Platform purchase receipt callback | MonetizationService/sole ProcessReceipt owner | Economy/PlayerDataService execute durable grant |
| Server shutdown sequence | One bootstrap-owned LifecycleCoordinator | Each service exposes Freeze/Drain/Destroy semantics |

No service may independently clear another service's lease or mutate profile DataStore keys.

## 3. Profile lease record and fencing

Required durable lock shape (field names are proposed contract identifiers):

- OwnerJobId
- LeaseToken — opaque unique token minted for each successful claim.
- LeaseGeneration — monotonically increasing generation for the profile key.
- ExpiresAt
- LastRenewedAt

Claim, renew, profile mutation and release execute through atomic UpdateAsync transforms. Every write validates the exact tuple (OwnerJobId, LeaseToken, LeaseGeneration). A stale generation or token returns SessionLost/StaleLease and performs no mutation. Lease expiry is evaluated at transform execution using current time, not a timestamp captured before a queued/retried write. An expired acquisition cannot be silently renewed or resurrected; it must claim a new token/generation.

A JobId match alone is never proof of ownership. A process-local counter is not a distributed fencing token. The lease token never reaches the client.

## 4. Per-user serialized command contract

All profile operations enter one FIFO command queue keyed by UserId:
- Claim/load and migration.
- Read requiring a consistent profile revision.
- Currency/experience/stat/cosmetic mutation.
- Reward grant.
- Purchase receipt grant.
- Lease renewal.
- Release.

Every command carries:
- OperationId (server-generated stable identity).
- OperationKind and schema/version.
- ExpectedProfileRevision where applicable.
- LeaseToken and LeaseGeneration.
- Canonical semantic-payload fingerprint.
- Caller correlation metadata that is not treated as authority.

The queue serializes local execution and cache publication. UpdateAsync remains the cross-server atomic boundary. The in-memory profile snapshot is published only if its committed ProfileRevision is newer than the currently published revision and its lease tuple is still current.

### Result tuple

All mutation APIs use:

(status, snapshotOrNil, reasonOrNil)

Statuses:
- Succeeded — newly committed.
- AlreadyApplied — same identity and same semantic fingerprint already committed.
- Rejected — invalid request or policy refusal.
- Conflict — same identity with different payload, stale expected revision or incompatible state.
- Pending — outcome is not yet known; retry with the same OperationId and same payload.
- Unavailable — service/dependency unavailable before a durable decision.
- SessionLost — lease fencing failed; caller must not retry under the old token.

A timeout or transport error is not proof of failure. A retry must reuse the same OperationId and exact semantic payload.

## 5. Separate idempotency namespaces

Never reuse a purchase receipt identity as a match reward identity. Proposed namespaces:

| Namespace | Stable identity | Fingerprint inputs |
|---|---|---|
| RewardGrant | MatchId + UserId + RewardDefinitionVersion + RewardCategory | ResultFingerprint + normalized grant payload |
| EconomySpend | UserId + caller OperationId | currency ID + amount + spend reason/version |
| PurchaseReceipt | Platform PurchaseId | ProductId + grant-definition version + normalized grant |
| ProfileMutation | UserId + OperationId | operation kind + schema + normalized payload |

Same namespace/key/fingerprint returns AlreadyApplied. Same namespace/key with a different fingerprint returns Conflict. Durable ledger retention and compaction remain owner-pending; compaction must never make a still-replayable identity grant twice.

## 6. Immutable result to reward delivery

Canonical V1 repository remains one MatchResultsRepository aggregate per MatchId:

- Immutable Result: roster, roles, map/version, terminal outcome, individual survivor states, objective evidence and result fingerprint.
- RewardPlan: RewardDefinitionVersion, policy version, per-user normalized grants and grant fingerprints.
- GrantDeliveryLedger: per-user pending/attempted/applied/rejected states, OperationId, attempt metadata and last durable reason.
- ReturnLedger: independent per-user return state, transport attempt identity, destination admission confirmation and retry/recovery state.

Sequence:
1. MatchService closes gameplay input and freezes the authoritative match snapshot.
2. Result finalizer validates evidence and writes immutable Result exactly once.
3. RewardPolicy calculates from that immutable Result; RewardPlan is persisted before delivery.
4. RewardService claims a grant-delivery item and submits its stable profile mutation identity.
5. If the player profile is loaded, the per-user queue applies the grant; if not, the obligation remains durable Pending.
6. Reconnect/profile load resumes delivery using the same identity and fingerprint.
7. Grant completion updates only GrantDeliveryLedger; it never rewrites Result.
8. ReturnLedger progresses independently; a failed grant does not falsely mark return complete or alter match outcome.

A disconnected participant is not silently dropped because a local profile session is absent. The exact reward eligibility/disconnect policy is still an owner decision.

## 7. Profile session lifecycle

Proposed states:

- NotAdmitted
- AdmissionVerified
- Loading
- LeaseClaimed
- ProfileReady
- Releasing
- Released
- LoadFailed
- LeaseUncertain

PlayerProfileSessionService starts its PlayerAdmitted subscription before MatchArrivalService starts. Every player lifecycle gets a generation. A late LoadProfile completion checks the generation and player membership before publishing ProfileLoaded. If stale, it releases only the exact lease token/generation it acquired.

PlayerRemoving invalidates the lifecycle generation, stops new commands, drains or transfers unresolved work under the defined policy, then asks PlayerDataService to release the matching lease. It must not clear local ownership before recording whether durable release succeeded.

## 8. Shutdown lifecycle

One bootstrap-owned coordinator performs:
1. Freeze new lobby/match admissions and new profile mutations.
2. Stop new gameplay/result work while allowing already-created durable obligations to be persisted.
3. Drain per-user profile queues within an owner-approved bounded shutdown budget.
4. Persist unresolved grant/return/receipt obligations.
5. Release only leases matching the exact token/generation.
6. Record unresolved release or queue outcomes for recovery; never report them as cleanly released.
7. Destroy dependencies in reverse construction order after their work is fenced.
8. Reject late async completions using lifecycle generations.

The shutdown budget, retry count, lease duration and handling of obligations that exceed the platform close window are owner-pending. Do not invent constants.

## 9. Failure matrix

| Failure | Required durable interpretation | Safe next action |
|---|---|---|
| UpdateAsync result uncertain | Pending, not failed | Retry same OperationId/payload |
| Lease token mismatch | SessionLost | Stop mutation; reacquire through new lifecycle |
| Local queue completion reordered | Stale snapshot | Do not publish older revision |
| Player leaves during load | Stale lifecycle generation | Ignore late publish; release exact acquired lease |
| Release write fails | LeaseUncertain | Preserve recovery visibility; do not claim released |
| Reward target offline | Grant Pending | Retain ledger item; deliver after profile readiness |
| Reward key reused with changed payload | Conflict | Quarantine for reconciliation; never overwrite |
| Shutdown interrupts mutation | Pending until durable identity reconciled | Resume from ledger after restart |

## 10. Owner decisions that remain open

- Lease duration and heartbeat cadence.
- Per-user queue and shutdown deadlines.
- Retry/backoff budgets and lock-contention behavior.
- Grant timing/eligibility for disconnected, eliminated or departed participants.
- Durable idempotency-ledger retention and compaction.
- Recovery/operator policy for a lease that cannot be released before server close.
- Return behavior when reward delivery remains pending.

This design intentionally does not resolve these values.

## 11. Source drift reference

Current source does not implement the lease fencing, queue, grant ledger, lifecycle generations or shutdown coordinator described here. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]] and the source-aligned addenda in the PlayerDataService and RewardService API contracts.

**No source code changed. No tests, runtime execution, Studio, playtesting or deployment were performed.**


## Owner approval reconciliation — 27 December 2026

The canonical lifecycle principles in this design are owner-approved under OD-008–OD-012 and OD-018–OD-019: acquisition-scoped LeaseToken + LeaseGeneration fencing; legacy writer drain before token authority; one FIFO mutation queue per UserId; durable, idempotent reward application under a valid lease; one process-wide ShutdownCoordinator and BindToClose owner; and bounded/configurable drain budgets that never convert unresolved work into success.

The earlier “owner decisions that remain open” list is now a parameter/operations worklist, not a list of unapproved architecture principles. Lease duration, heartbeat cadence, queue capacity, concurrency, retry/backoff budgets, retention/compaction, recovery/operator procedures and shutdown deadlines must be selected from measured operational targets before production. Reward eligibility/timing remains governed by the approved immutable result/reward plan and disconnected-participant obligation policy. This update does not authorize source changes or tests.
