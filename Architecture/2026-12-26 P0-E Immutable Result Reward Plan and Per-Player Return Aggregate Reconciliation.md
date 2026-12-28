# Ruined Season — P0-E Immutable Result, Reward Plan and Per-Player Return Aggregate Reconciliation

**Date:** 26 December 2026  
**Status:** Aggregate ownership approved OD-013–OD-017; exact schema/key, policy and return transport parameters remain owner gates; source implementation increment in draft PR #18.  
**Source baseline:** MatchService.ResolveMatch, RewardService, PlayerDataService, MatchBackend and current result/return contracts  
**Execution boundary:** Original 26 December audit was vault-only. A partial project-source repository implementation is now tracked in the 28 December addendum. Twenty-one deterministic service-double tests are authored/registered but not executed; no Studio/runtime, live DataStore, publishing, deployment or multiplayer verification is claimed.

## 1. Current source truth

Static inspection of current source confirms:
- MatchService.ResolveMatch calls RewardService.AwardMatchRewards before setting Match.Outcome or transitioning to Results.
- RewardService calculates each participant grant from a mutable MatchService snapshot and calls PlayerDataService.GrantRewardTransaction using MatchId:UserId.
- RewardService returns a batch boolean and can partially grant participants before returning RewardPending.
- PlayerDataService reward tombstones record Type/AppliedAt only; same transaction ID with a different grant payload is not fingerprint-conflicted.
- PlayerProfileSessionService releases a profile on PlayerRemoving.
- PlayerDataService reward mutation requires the active local profile session and live Player instance.
- MatchService reward retries are in-memory and bounded; they are not a durable restart recovery source.
- MatchService has no immutable ResultId/ResultRevision, no durable RewardPlan, no per-player return ledger and no ReturnToHubCoordinator source module.
- MatchService current outcome logic reads ObjectiveService's team-level SurvivorEscapeComplete boolean and active-survivor count; it does not use canonical per-player escaped/eliminated/disconnected participant state.
- MatchBackend/MatchRecordRepository currently address initial LobbyPlace-to-MatchPlace transfer. They do not implement a result or return ledger.

These are static source observations, not runtime-tested failures.

## 2. Durable ownership conflict to resolve

The Vault currently contains three overlapping concepts:
1. MatchResults/ReturnToHub contract: MatchResultsService finalizes results, RewardService grants, ReturnToHubCoordinator manages returns.
2. Disconnected Reward Outbox design: separate RewardOutboxRepository/Dispatcher owns durable grant obligations.
3. Source Research/88: MatchResultsRepository owns one per-MatchId aggregate containing immutable Result, immutable RewardPlan, mutable GrantDeliveryLedger and mutable ReturnLedger.

These are alternative persistence shapes. They must not all become competing durable writers.

**Recommended canonical proposal:** use MatchResultsRepository as the sole durable owner of the per-MatchId result aggregate. Embed the immutable RewardPlan in the aggregate and maintain GrantDeliveryLedger and ReturnLedger as mutable subrecords with one RecordRevision. RewardOutboxRepository becomes a possible future materialization/queue adapter only if scale requires it; it is not a second authoritative ledger in V1.

This follows source Research/88 and minimizes cross-key atomicity windows. MatchRecordRepository remains the separate sole writer for initial lobby-to-match transfer records. It does not own result, grant or return state.

Aggregate ownership is approved under OD-013–OD-017; exact schema/key, policy and return-transport parameters remain owner gates.

## 3. Single-owner lifecycle

| Domain | Sole owner | Durable record boundary |
|---|---|---|
| Match phase and winner | MatchService | Live match state; final outcome supplied to results |
| Individual participant state | SurvivorStateService | Match-local participant state; snapshot frozen into Result |
| Individual escape | EscapeCoordinator + SurvivorStateService | Escape state frozen into Result |
| Immutable result and RewardPlan | MatchResultsService | MatchResultsRepository |
| Reward policy calculation | Pure versioned RewardPolicy invoked by MatchResultsService | Immutable RewardPlan persisted through MatchResultsRepository |
| Grant delivery status | RewardService/Dispatcher | MatchResultsRepository GrantDeliveryLedger |
| Persistent profile delta | PlayerDataService | Profile key with GrantId/fingerprint tombstone |
| Return orchestration | ReturnToHubCoordinator | MatchResultsRepository ReturnLedger |
| Initial Lobby→Match transfer | MatchBackend facade | MatchRecordRepository |
| Return transport | Proposed ReturnTransferBackend or approved generic transfer facade | No competing durable result writer; MatchResultsRepository remains authoritative return ledger |

No service may mutate another service's private state. MatchService remains sole winner/phase authority; MatchResultsService cannot choose a winner independently.

## 4. MatchResultsRepository aggregate proposal

One durable aggregate per MatchId:
- immutable Result subrecord;
- immutable RewardPlan/grant envelopes;
- mutable per-participant GrantDeliveryLedger;
- mutable per-participant ReturnLedger;
- monotonic aggregate RecordRevision.

Proposed identity/key:
- ResultId is stable and MatchId-scoped.
- One aggregate key is derived from MatchId using a documented, collision-safe key builder.
- Exact DataStore name, scope, key prefix and retention are configuration/owner decisions; do not invent production storage names.

### Immutable Result

Fields:
- SchemaVersion;
- ResultId, ResultRevision and ResultFingerprint;
- MatchId, initial TransferId and MatchAttemptId;
- locked RosterRevision and complete participant roster;
- MatchConfigVersion, MapId, MapVersion;
- StartedAt, EndedAt and duration summary;
- Outcome, OutcomeReason, WinnerPolicyVersion and DisconnectPolicyVersion;
- RewardDefinitionVersion;
- per-participant UserId, role, final participant state, escape/disconnect/forfeit state, eligibility reason and validated contribution summary;
- objective summary and bounded domain aggregates.

Do not store profiles, private inventory, chat, raw position history, credentials or unnecessary personal data. Result is immutable after Finalized. Corrections require a separate versioned correction record with actor, reason and audit reference.

### Immutable RewardPlan

Before committing the result:
1. Freeze the canonical participant snapshot and locked roster revision.
2. Run the approved versioned RewardPolicy against that snapshot.
3. Create one stable GrantId per eligible participant.
4. Canonicalize each grant payload and fingerprint.
5. Embed the complete immutable RewardPlan into the Result aggregate.
6. Persist Result + RewardPlan in one MatchResultsRepository UpdateAsync.

This prevents a crash window where Result exists but grant envelopes were never durably created. Same ResultId/fingerprint returns AlreadyFinalized; same ResultId/different fingerprint returns Conflict. Unknown write outcomes are verified before replay.

### Mutable GrantDeliveryLedger

Each grant record:
- GrantId, UserId, PayloadFingerprint;
- status Pending, Claimed, Applying, Applied, Conflict or RecoveryRequired;
- ClaimToken/ClaimGeneration/ClaimUntil where a claim lease is approved;
- AttemptCount, LastAttemptAt and LastReasonCode;
- AppliedProfileRevision and UpdatedAt.

PlanDurable means the Result and every eligible grant envelope are stored. It is not equivalent to Applied.

### Mutable ReturnLedger

Each participant receives a stable ReturnId, proposed as MatchId + UserId + ReturnPolicyVersion.

Fields:
- ReturnId, ResultId, MatchId, UserId;
- target PlaceId and destination policy version;
- ReturnAttemptId and attempt count;
- state Pending, Claimed, TeleportRequested, ArrivalVerified, Completed, Failed, Disconnected or RecoveryRequired;
- claim identity/lease where approved;
- sanitized failure class and timestamps;
- destination lobby/server identity after authoritative arrival verification.

ReturnLedger is separate from the initial MatchRecordRepository transfer record.

## 5. Result finalization and reward order

Target sequence:
1. MatchService evaluates the canonical terminal outcome using approved SurvivorVictoryPolicy and participant snapshots.
2. Freeze the complete locked roster and participant state, including disconnected/never-admitted/departed categories.
3. MatchResultsService builds and validates one result candidate.
4. RewardPolicy calculates the versioned RewardPlan from that immutable candidate.
5. MatchResultsRepository commits Result + RewardPlan atomically.
6. Only after Finalized/AlreadyFinalized does MatchService commit Outcome and enter Results.
7. RewardService claims Pending grants from MatchResultsRepository.
8. RewardService applies each grant through PlayerDataService under the current valid profile lease.
9. PlayerDataService commits profile delta + GrantId/fingerprint tombstone in one profile-key update.
10. MatchResultsRepository marks the grant Applied only after profile-side confirmation.
11. ReturnToHubCoordinator creates/claims per-player return obligations from the same aggregate.
12. Cleanup occurs only after obligations are durably recoverable or terminal under the approved policy.

If result persistence is Pending/Unavailable, MatchService remains in a recoverable Finalizing state and retries the same ResultId/fingerprint. It must not generate a new result or grant identity. Infrastructure uncertainty is not a win/loss.

A disconnected participant remains in the immutable result. Their grant remains Pending until a future valid profile session can apply it. Never grant by bare UserId after lease release.

## 6. Two-ledger grant replay

MatchResultsRepository and PlayerDataService are separate DataStore keys; Roblox does not provide a transaction spanning them.

1. Claim grant in MatchResultsRepository.
2. If no current authorized profile session exists, leave Pending.
3. Call PlayerDataService.ApplyDurableRewardGrant(player, immutableEnvelope).
4. Profile UpdateAsync validates exact lease token/generation, expected profile revision and canonical fingerprint.
5. Commit profile delta + GrantId/fingerprint tombstone atomically.
6. Mark GrantDeliveryLedger Applied.
7. If profile commit succeeded but result ledger update failed, replay same GrantId/fingerprint; profile returns AlreadyApplied.
8. If same GrantId arrives with a different fingerprint, mark Conflict and require support recovery.

No new GrantId is generated for retries.

## 7. Return orchestration and transfer facade boundary

ReturnToHubCoordinator owns eligibility, per-player obligation state, retry policy and lobby-continuity orchestration. It does not own teleport credentials or durable record internals.

The current MatchBackend is designed around initial lobby-to-match group transfer and MatchRecordRepository. It does not yet expose a complete return-transfer API. The current MatchResults contract says ReturnToHubCoordinator must not call TeleportService directly. Therefore a narrow server-only ReturnTransferBackend (or an explicitly approved generic MatchBackend extension) is required.

Proposed boundary:
- ReturnToHubCoordinator claims/updates ReturnLedger through MatchResultsRepository.
- ReturnTransferBackend accepts one exact Player + ReturnId + ReturnAttemptId + approved destination context and invokes TeleportAsync server-side.
- ReturnTransferBackend reports attempt-correlated TeleportInitFailed/accepted evidence; it does not own result/reward/return persistence.
- LobbyPlace arrival validates ReturnId/ResultId/UserId/source PlaceId against the durable MatchResultsRepository return ledger before restoring approved lobby/party continuity.
- Return success requires destination-side durable ArrivalVerified; TeleportAsync returning is not completion.

This is a new proposed module/API boundary. Exact destination policy, reserved/public/private lobby routing, attempt identifiers and admission protocol remain owner decisions. Do not assume the original Waiting Room server still exists or invent fallback behavior.

## 8. MatchResultsRepository API proposal

- FinalizeResult(resultCandidate, rewardPlan) -> Finalized | AlreadyFinalized | Pending | Conflict | Invalid | Unavailable, aggregateSnapshotOrNil, reason.
- GetResult(matchId) -> Found | NotFound | Pending | UnsupportedSchema | Unavailable, aggregateSnapshotOrNil, reason.
- ClaimGrant(matchId, grantId, claimIdentity, expectedRevision) -> Claimed | AlreadyClaimed | Applied | Conflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- MarkGrantApplied(matchId, grantId, claimIdentity, profileRevision, expectedRevision) -> Applied | AlreadyApplied | Conflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- MarkGrantConflict(matchId, grantId, reasonCode, expectedRevision) -> Conflict | AlreadyConflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- CreateReturnObligations(matchId, returnPolicyVersion) -> Created | AlreadyCreated | Pending | Conflict | Unavailable, returnSnapshotsOrNil, reason.
- ClaimReturn(matchId, userId, returnAttemptId, claimIdentity, expectedRevision) -> Claimed | AlreadyClaimed | Completed | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- RecordReturnArrival(matchId, userId, returnAttemptId, arrivalContext, expectedRevision) -> Completed | AlreadyCompleted | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- RecordReturnFailure(matchId, userId, returnAttemptId, failureClass, expectedRevision) -> Failed | RetryEligible | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- ReconcileAggregate(matchId) -> Reconciled | Pending | RecoveryRequired | Unavailable, summaryOrNil, reason.

All operations are revision-checked, idempotent and serialized by the MatchId aggregate key. UpdateAsync transforms remain deterministic, side-effect-free and non-yielding. Unknown outcomes require verification before replay.

## 9. Exact current source/API mismatches

- MatchService currently calls AwardMatchRewards before committing Outcome/Results.
- RewardService accepts mutable matchSnapshot and returns a batch boolean; target contract requires immutable Result + RewardPlan and per-grant ledger statuses.
- PlayerDataService has no ApplyDurableRewardGrant API with GrantId/fingerprint.
- PlayerProfileSessionService releases profile on PlayerRemoving before offline reward obligation can be delivered.
- No MatchResultsRepository, MatchResultsService, ReturnToHubCoordinator or ReturnTransferBackend source module exists.
- MatchRecordRepository is only proposed for initial transfer; it must not be silently repurposed as result/reward/return store.
- RewardOutboxRepository is a separate proposal; source Research/88 recommends a single MatchResultsRepository aggregate instead.
- Current MatchService team-level escape boolean/active-survivor count is insufficient for per-player outcome snapshots.

## 10. RewardOutboxRepository proposal disposition

The newly drafted RewardOutboxRepository/Dispatcher contract is a valid alternative if grant obligations later need a separate queue/store for scale. It must not be treated as a second authority alongside MatchResultsRepository.

**V1 recommendation:** use the embedded immutable RewardPlan + GrantDeliveryLedger in MatchResultsRepository. Retain the separate RewardOutboxRepository document as a superseded/alternative architecture and future scalability idea, not a live canonical contract. If later split, define a staged materialization protocol with one authoritative aggregate and replay-safe acknowledgements.

## 11. Owner decisions still open

- Approve MatchResultsRepository as one per-MatchId aggregate owner.
- Approve ResultId/ResultRevision/fingerprint and schema/key configuration.
- Result correction and retention/archive policy.
- RewardPlan size and grant definition versioning.
- Grant claim lease, retry and replay horizon.
- Whether return begins after PlanDurable or waits for all grants Applied (recommend PlanDurable).
- ReturnTransferBackend versus generic MatchBackend extension.
- Return destination: original lobby, new private lobby or public lobby.
- Party continuity when the original lobby disappears.
- Partial return, retry, fallback and support policy.
- Shutdown behavior for unresolved grant/return claims.

## 12. Future ideas

- Unified MatchId aggregate inspector: Result → RewardPlan → GrantDeliveryLedger → ReturnLedger.
- Participant timeline for admitted/profile-ready/active/downed/escaped/disconnected/result/grant/return.
- Support recovery view with ResultFingerprint and GrantId without exposing profile payloads.
- Return destination policy resolver with explicit party consent.
- Result correction ledger requiring audited actor/reason.
- Aggregate compaction manifest with archive integrity proof.
- Player-facing reward status: owed, saving, applied; return status: preparing, returning, arrived.

## 13. Status

- [x] Current MatchService/RewardService/PlayerDataService flow statically reviewed.
- [x] Source Research/88 unified aggregate recommendation reconciled.
- [x] MatchRecordRepository kept separate for initial transfer.
- [x] Immutable Result + RewardPlan + grant ledger + return ledger model proposed.
- [x] Two-ledger profile replay protocol specified.
- [x] Return transport gap identified; no invented destination policy.
- [x] Separate RewardOutboxRepository marked as alternative, not competing V1 authority.
- [x] Owner approval of unified per-MatchId aggregate ownership (OD-013–OD-017).
- [ ] Exact schema/key and storage provider configuration owner-approved.
- [ ] Return destination, fallback, continuity, retry/grace and retention policies finalized.
- [ ] MatchResults/Reward/Return/MatchBackend contracts reconciled end-to-end.
- [x] Source implementation authorized by the owner's current implementation priority.
- [ ] Deterministic repository tests executed.
- [ ] Live Roblox runtime verification separately authorized and performed.

**At the time of this original design note, no game source files were modified and no tests/runtime execution were performed. See the 28 December implementation addendum below for subsequent source work.**


## Exact tuple and return transport follow-on

See [[2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]] for exact MatchService finalization statuses, ResultId/fingerprint replay, RewardPolicy/RewardService separation, ReturnTransferBackend and ReturnArrivalService boundaries, and destination-confirmed per-player return. At the time of the original 26 December audit, the source did not implement these APIs. A partial MatchResultsRepository implementation now exists in draft PR #18; MatchResultsService orchestration, RewardService integration and return-transfer APIs remain unimplemented.


## Source implementation addendum — 28 December 2026

The first MatchResultsRepository source increment is committed to `enginejank-arch/Afterlife`, branch `codex/rs-durable-results-repository`, draft stacked PR [#18](https://github.com/enginejank-arch/Afterlife/pull/18), current commit `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c`. The module accepts injected Store, KeyBuilder, SchemaVersion, ClaimLeaseSeconds and ReturnFailurePolicy dependencies; no storage key/schema or retry/destination policy is defaulted.

The module implements the aggregate persistence and ledger transition boundary, but is not yet integrated into MatchService, MatchPlaceBootstrap, RewardService or ReturnToHubCoordinator. Twenty-one deterministic service-double tests are authored/registered but not executed. The earlier 23 passing tests remain deterministic source/contract checks only. No live DataStore or Roblox multiplayer operation is claimed.
