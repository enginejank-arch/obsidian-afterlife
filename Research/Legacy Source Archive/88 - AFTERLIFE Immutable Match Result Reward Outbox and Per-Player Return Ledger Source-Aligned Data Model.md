# 88 - AFTERLIFE Immutable Match Result, Reward Outbox and Per-Player Return Ledger — Source-Aligned Data Model

**Date:** 2026-12-26  
**Phase:** P0 design only.  
**Source baseline:** MatchService.ResolveMatch, RewardService.AwardMatchRewards, PlayerDataService.GrantRewardTransaction and MatchResults/ReturnToHub contract.  
**No implementation, tests, Studio/runtime execution or playtesting.**

## 1. Current source defects

- MatchService.ResolveMatch calls RewardService.AwardMatchRewards before setting Match.Outcome or transitioning to Results.
- RewardService calculates a grant for each assignment and calls PlayerDataService.GrantRewardTransaction using transaction ID MatchId:UserId.
- RewardService returns only one boolean and loses per-participant status detail; it can partially grant the roster and then report RewardPending.
- PlayerDataService transaction tombstone stores Type/AppliedAt only. Same transaction ID with a different reward payload is not detected as a fingerprint conflict.
- PlayerDataService reward API takes UserId and requires the active local profile session; PlayerProfileSessionService releases on PlayerRemoving.
- A disconnected roster member may therefore remain pending after their profile session is released.
- MatchService retries the entire mutable reward calculation locally. It does not first persist an immutable result.
- If reward retries exhaust, MatchService may remain before Results with no durable result/outbox/return obligation.
- MatchService Results/Returning timers do not invoke a ReturnToHubCoordinator. No return module or return admission path exists.
- No immutable ResultId/ResultRevision or per-player return status is currently persisted.

## 2. Recommended ownership simplification

Use MatchResultsRepository as the sole durable owner of one per-MatchId result aggregate. The aggregate contains:
1. an immutable Result subrecord;
2. immutable RewardPlan/grant envelopes;
3. mutable per-participant GrantDeliveryLedger;
4. mutable per-participant ReturnLedger;
5. a monotonic aggregate RecordRevision.

MatchResultsService, RewardService and ReturnToHubCoordinator are orchestrators. They do not create separate competing writers for the same result/grant/return facts. All durable result, grant status and return status mutations go through MatchResultsRepository.

This is a proposed design choice for owner approval. It replaces a loosely coupled MatchResultsRepository + RewardOutboxRepository + ReturnRepository model with one authoritative per-MatchId aggregate. If future scale requires separate stores, define one authoritative owner and a staged outbox protocol before splitting.

MatchRecordRepository remains the sole owner of initial lobby-to-match transfer records. It is not the owner of results or return obligations.

## 3. Immutable result aggregate

Canonical key proposal: R_{MatchId}.

Immutable Result fields:
- SchemaVersion;
- ResultId (stable MatchId-scoped identity);
- ResultRevision;
- MatchId and MatchAttemptId;
- locked RosterRevision;
- MatchConfigVersion, MapId, MapVersion;
- StartedAt, EndedAt, Duration;
- Outcome and OutcomeReason;
- WinnerPolicyVersion, DisconnectPolicyVersion, RewardDefinitionVersion;
- participant array sorted by UserId:
  - UserId, Role, final participant state;
  - escape/disconnect/forfeit state;
  - validated contribution summary and eligibility reason;
  - safe role-specific outcome fields;
- canonical ResultFingerprint.

Do not include full Player profiles, private inventory, chat, raw position history, secret credentials or unnecessary personal data.

Result is immutable after finalization. Any support-approved correction is a new ResultCorrection record/revision with actor, reason and audit reference; never silently overwrite the canonical result.

## 4. Immutable RewardPlan embedded in result

Before final result commit:
1. freeze canonical participant snapshot and roster revision;
2. run versioned RewardPolicy against that snapshot;
3. create one stable GrantId per eligible participant;
4. canonicalize every grant payload and fingerprint;
5. embed the full immutable RewardPlan into the result aggregate;
6. persist Result + RewardPlan in one MatchResultsRepository UpdateAsync.

If the write outcome is uncertain, verify with cache-bypassing read. Same ResultId/fingerprint returns AlreadyFinalized; same ResultId/different fingerprint returns Conflict. The immutable result is the durable source of truth for every grant obligation, even if delivery-ledger updates are delayed.

This avoids a crash window where a result exists but its grant plan was never stored. It also means the grant plan remains recoverable even if an optional downstream outbox materialization fails.

## 5. Mutable GrantDeliveryLedger

For each GrantId/UserId:
- GrantId;
- PayloadFingerprint;
- Status: Pending, Claimed, Applied, Conflict, RecoveryRequired;
- ClaimToken/LeaseUntil for dispatcher ownership;
- AttemptCount and LastAttemptAt;
- AppliedProfileRevision;
- LastReasonCode;
- UpdatedAt.

Protocol:
1. RewardService claims a Pending grant through MatchResultsRepository.
2. It waits for an authorized current Player profile session. If player absent, leave Pending.
3. Call PlayerDataService.ApplyDurableRewardGrant(player, immutableEnvelope).
4. Profile update atomically applies deltas + GrantId/fingerprint tombstone under the active lease token.
5. Only after Applied/AlreadyApplied does RewardService update GrantDeliveryLedger to Applied.
6. If the profile write succeeded but result ledger update failed, replay sees the profile tombstone and updates ledger without double-grant.
7. Same GrantId/different fingerprint is Conflict and quarantined for support.
8. Do not use bare UserId as write authority.

Statuses:
- PlanDurable: immutable result and every grant envelope are stored.
- Pending: profile grant has not yet applied.
- Applied: profile transaction confirmed.
- Conflict: identity/fingerprint mismatch.
- RecoveryRequired: manual/operator decision required.

PlanDurable is enough to preserve an owed reward; it is not equivalent to Applied.

## 6. MatchService result finalization order

New order:
1. Resolve a canonical terminal outcome using SurvivorVictoryPolicy and canonical participant snapshot.
2. Freeze the result candidate and roster revision.
3. MatchResultsService.FinalizeResult(candidate, rewardDefinitionVersion).
4. Repository commits immutable Result + RewardPlan atomically.
5. Only after Finalized/AlreadyFinalized, MatchService sets Outcome and enters Results.
6. RewardService asynchronously drains GrantDeliveryLedger.
7. ReturnToHubCoordinator creates/claims per-player return obligations from the same result aggregate.
8. Return proceeds when Result + RewardPlan + per-player ReturnLedger are durably recoverable; it does not need to wait for every profile grant to apply if the obligation is safely stored.
9. Match cleanup occurs only after connected players are returned or pending obligations are durably handed off.

If result persistence is Pending/Unavailable, MatchService remains in a recoverable Finalizing state and retries the same ResultId/fingerprint. It must not generate a new result or grant IDs. Infrastructure uncertainty is not a win/loss.

## 7. Per-player ReturnLedger

Each participant receives a stable ReturnId (MatchId + UserId + ReturnPolicyVersion).

Fields:
- ReturnId, ResultId, MatchId, UserId;
- source MatchPlaceId/ReservedServerId;
- target LobbyPlaceId and optional party/lobby destination;
- state: Pending, Claimed, TeleportRequested, ArrivalVerified, Completed, Failed, RecoveryRequired;
- ReturnAttemptId, AttemptCount, LeaseUntil;
- Teleport outcome/reason and timestamps;
- destination lobby/server identity after verification.

Rules:
- One participant's return failure does not block others.
- Retry only that participant and exact failed attempt.
- TeleportAsync success means request accepted, not arrival.
- Unknown outcome remains Pending until arrival/failure evidence resolves it.
- Do not mark Completed on TeleportAsync return alone.
- A disconnected participant retains Pending return obligation; no missing Player object is teleported.
- Lobby arrival verifies ReturnId, ResultId, UserId, source place/game and durable result aggregate.
- Duplicate return arrival is idempotent.
- If original lobby is gone, route according to owner-approved fallback policy; do not invent private-party continuity.

## 8. MatchResultsRepository API

- FinalizeResult(resultCandidate, rewardPlan) -> Finalized | AlreadyFinalized | Pending | Conflict | Invalid | Unavailable, resultSnapshotOrNil, reason.
- GetResult(matchId) -> Found | NotFound | Pending | UnsupportedSchema | Unavailable, resultSnapshotOrNil, reason.
- ClaimGrant(matchId, grantId, claimToken) -> Claimed | AlreadyClaimed | Applied | Conflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- MarkGrantApplied(matchId, grantId, claimToken, profileRevision) -> Applied | AlreadyApplied | Conflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- MarkGrantConflict(matchId, grantId, reasonCode) -> Conflict | AlreadyConflict | Pending | Unavailable, grantSnapshotOrNil, reason.
- CreateReturnObligations(matchId, returnPolicyVersion) -> Created | AlreadyCreated | Pending | Conflict | Unavailable, returnSnapshotsOrNil, reason.
- ClaimReturn(matchId, userId, attemptId, claimToken) -> Claimed | AlreadyClaimed | Completed | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- RecordReturnArrival(matchId, userId, returnAttemptId, arrivalContext) -> Completed | AlreadyCompleted | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- RecordReturnFailure(matchId, userId, returnAttemptId, failureClass) -> Failed | RetryEligible | Conflict | Pending | Unavailable, returnSnapshotOrNil, reason.
- ReconcileResult(matchId) -> Reconciled | Pending | RecoveryRequired | Unavailable, summaryOrNil, reason.

All operations use RecordRevision, stable operation IDs and deterministic UpdateAsync transforms. One per-MatchId FIFO queue orders local operations; UpdateAsync handles cross-server atomic mutation. Unknown write outcomes require verification before replay.

## 9. ReturnToHubCoordinator API

- CreateReturnObligations(resultId) -> Created | AlreadyCreated | Pending | Conflict | Unavailable, summaryOrNil, reason.
- BeginReturn(player, returnId) -> TeleportRequested | AlreadyCompleted | Pending | Conflict | Unavailable, attemptIdOrReason.
- HandleTeleportInitFailed(player, teleportOptions, error) -> RetryEligible | StaleEvent | Pending | Unavailable, reason.
- RecordLobbyArrival(player, returnId, joinContext) -> Completed | AlreadyCompleted | Rejected | Pending | Unavailable, reason.
- ReconcileReturns(matchId) -> Reconciled | Pending | RecoveryRequired | Unavailable, summaryOrNil, reason.

TeleportData is a lookup hint. Server validates source place/game, UserId, ReturnId, ResultId, target lobby policy and durable ledger. Reuse attempt-scoped TeleportInitFailed correlation from Research/85.

## 10. Recovery and shutdown

- Result persisted but reward dispatcher crashed: next authorized service loads GrantDeliveryLedger and continues.
- Profile grant applied but ledger update failed: profile tombstone proves AlreadyApplied.
- Return TeleportAsync succeeded but arrival record missing: destination admission reconciles; do not relaunch immediately.
- Player departed: reward and return obligations remain Pending; future join/return flow reconciles.
- Result write uncertain: cache-bypass read by ResultId and compare fingerprint.
- Shutdown: freeze mutations, preserve immutable result/plan/ledgers, drain in-flight claims, release exact profile leases; unresolved grants/returns remain durable.
- Retain result and grant tombstones for approved support/replay horizon; no unapproved compaction.

## 11. Owner decisions

- Approve one MatchResultsRepository aggregate as source of truth for result, grant plan and return ledger.
- Result retention and correction/audit policy.
- Reward plan size and schema/versioning.
- Grant claim lease/retry budgets.
- Whether return waits for grants to apply or only for PlanDurable (recommend PlanDurable).
- Return target: original lobby, fresh private lobby or public lobby.
- Party continuity and source lobby disappearance.
- Return retry/grace/fallback policy.
- Shutdown handoff and unresolved return retention.
- Support/refund/correction permissions.

## 12. Acceptance criteria (not executed)

- Result + complete RewardPlan persist atomically under one ResultId/fingerprint.
- Result is immutable; duplicate same fingerprint is idempotent, changed fingerprint is Conflict.
- Every eligible participant has a GrantId or explicit ineligible reason.
- Profile grant and tombstone commit atomically under exact lease.
- Profile success + result-ledger failure cannot double-grant.
- Disconnected participants retain pending grant/return obligations.
- Return is tracked per player; one failure does not block others.
- TeleportAsync success is not treated as arrival.
- Lobby arrival is server-verified and idempotent.
- Match cleanup cannot delete unresolved obligations.
- Shutdown preserves result, grant and return ledgers.

## 13. Status

- [x] Current ResolveMatch/RewardService/PlayerDataService source re-read.
- [x] Partial grant and mutable snapshot failure modes documented.
- [x] Immutable result + embedded reward plan proposed.
- [x] Grant delivery ledger and profile tombstone handshake specified.
- [x] Per-player return ledger and admission API specified.
- [x] Exact repository/service APIs drafted.
- [ ] Owner approval of single aggregate ownership and return policy.
- [ ] MatchResults/Reward/Return contracts reconciled.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.

No implementation or tests occurred.
