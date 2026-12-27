# Ruined Season — P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation

**Date:** 26 December 2026  
**Status:** High-level result/reward/return policy approved under OD-013–OD-017; exact phase exposure, schema and method tuple reconciliation remain open  
**Source baseline:** MatchService.ResolveMatch, MatchResults/ReturnToHub contracts and source Research/88  
**Execution boundary:** Vault-only design/documentation. No game source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current source behavior

Current MatchService.ResolveMatch:
1. Validates the requested outcome.
2. Sets in-memory _pendingOutcome and _resolving.
3. Stops the match timer.
4. Calls RewardService.AwardMatchRewards(MatchId, outcome, mutable MatchService snapshot).
5. If the batch call fails, retries the entire reward calculation in memory.
6. Only after reward success does it set Match.Outcome and transition to Results.

Consequences:
- Result identity/fingerprint is not persisted before reward grants.
- RewardService may partially grant participants but returns one boolean.
- A retry may recalculate from a mutable snapshot.
- Reward retries are process-local; restart loses the retry schedule.
- If retries exhaust, the match may remain before Results without a durable result/reward/return obligation.
- No MatchResultsRepository, MatchResultsService, ReturnToHubCoordinator, ReturnTransferBackend or return-arrival admission module exists in source.

## 2. Target finalization order

Recommended state order:
1. MatchService detects a terminal condition using authoritative domain snapshots.
2. MatchService freezes the outcome candidate and locked roster revision.
3. MatchResultsService validates the complete participant snapshot.
4. Versioned RewardPolicy calculates an immutable RewardPlan from the candidate.
5. MatchResultsRepository atomically commits Result + RewardPlan under one ResultId/fingerprint.
6. MatchService receives Finalized/AlreadyFinalized and only then commits Outcome and transitions to Results.
7. RewardService asynchronously drains GrantDeliveryLedger through PlayerDataService.
8. MatchResultsRepository creates per-player ReturnLedger obligations idempotently.
9. ReturnToHubCoordinator dispatches each connected player's return independently.
10. Destination ReturnArrivalService verifies arrival and marks the matching ReturnId completed.
11. Cleanup occurs only after durable result, reward and return obligations are recoverable or terminal under approved policy.

MatchResultsService orchestrates result construction and repository commit. RewardPolicy is a pure versioned calculation dependency. RewardService owns grant delivery, not winner calculation or mutable snapshot scoring.

## 3. Exact result finalization tuple

### MatchService

Proposed internal operation:
- BuildTerminalCandidate() -> candidate, nil
- If candidate cannot be formed because a required domain snapshot is unavailable: Pending, reason.
- Freeze candidate once per MatchId/outcome/policy-version; retries reuse the same ResultId and fingerprint.

MatchService:ResolveMatch(outcome) target return:
- Finalized, immutableResultSnapshot, nil
- AlreadyFinalized, immutableResultSnapshot, nil
- Pending, nil, reason
- Conflict, nil, reason
- RecoveryRequired, nil, reason
- Rejected, nil, definitiveReason

The current source method returns boolean/reason. This is a source/API change required under separate implementation authorization.

### MatchResultsService

FinalizeResult(candidate, rewardDefinitionVersion):
- Finalized, aggregateSnapshot, nil
- AlreadyFinalized, aggregateSnapshot, nil
- Pending, nil, reason
- Conflict, nil, reason
- Invalid, nil, reason
- Unavailable, nil, reason

GetResult(matchId):
- Found, aggregateSnapshot, nil
- NotFound, nil, reason only after authoritative absence
- Pending, nil, reason
- UnsupportedSchema, nil, reason
- Unavailable, nil, reason

Same ResultId + same canonical ResultFingerprint/RewardPlan fingerprint returns AlreadyFinalized. Same ResultId + changed payload returns Conflict. Unknown write outcome is verified before replay.

### MatchResultsRepository

FinalizeResult(resultCandidate, rewardPlan, operationId, expectedRevision) atomically writes immutable Result + RewardPlan. The repository does not calculate a winner or grant values.

CreateReturnObligations(matchId, returnPolicyVersion, expectedRevision):
- Created, returnSnapshots, nil
- AlreadyCreated, returnSnapshots, nil
- Pending, nil, reason
- Conflict, nil, reason
- Unavailable, nil, reason

CreateReturnObligations is idempotent and derives one ReturnId for each participant under the approved eligibility policy. If the server crashes after result finalization but before return creation, startup recovery replays this same operation.

## 4. Reward calculation and delivery boundary

- RewardPolicy.Calculate(finalizedCandidate, rewardDefinitionVersion) -> Calculated, grantEnvelopes, nil | Rejected, nil, reason | Pending, nil, reason.
- RewardPolicy is pure; it does not write profile or result records.
- MatchResultsService invokes RewardPolicy before committing Result + RewardPlan.
- RewardService claims GrantDeliveryLedger entries from MatchResultsRepository.
- RewardService applies through PlayerDataService.ApplyDurableRewardGrant(player, envelope).
- PlayerDataService atomically writes profile delta + GrantId/fingerprint tombstone under the current exact lease.
- RewardService marks the aggregate ledger Applied only after profile-side confirmation.
- Departed participants remain Pending until a future valid profile session.
- GrantId is stable; same fingerprint is AlreadyApplied; changed fingerprint is Conflict.

The separate RewardOutboxRepository is not a second V1 authority. It remains a future scaling/materialization option.

## 5. MatchService phase commit semantics

Recommended internal lifecycle:
- Active/FinalObjective;
- Finalizing (internal lifecycle state or explicit phase, owner approval required);
- Results;
- Returning;
- Closed.

Rules:
- MatchService stops new gameplay actions once terminal outcome is frozen.
- MatchService does not set Outcome or enter Results before Result + RewardPlan is durably Finalized/AlreadyFinalized.
- Pending/Unavailable result persistence remains Finalizing/RecoveryPending and retries the same ResultId/fingerprint.
- Conflict/Invalid enters RecoveryRequired; do not invent a different winner or create a new ResultId.
- Reward delivery may continue asynchronously after Results because the obligations are durable.
- Return can begin after Result + RewardPlan + ReturnLedger are durably recoverable; whether it waits for all grants to be Applied is an owner decision (recommend PlanDurable).

## 6. Return transport architecture

The current MatchBackend is the LobbyPlace-to-MatchPlace group transfer facade. It does not expose a complete per-player MatchPlace-to-LobbyPlace return API.

Proposed split:
- MatchResultsRepository owns durable ReturnLedger.
- ReturnToHubCoordinator owns return eligibility, per-player scheduling, retry and policy.
- ReturnTransferBackend is a server-only transport adapter that invokes TeleportAsync for one exact Player and reports attempt-correlated outcomes. It does not own durable return state.
- ReturnArrivalService in LobbyPlace validates the destination arrival against MatchResultsRepository and records ArrivalVerified/Completed.
- LobbyService restores party/lobby state only after authoritative return arrival, under an owner-approved continuity policy.

ReturnTransferBackend and ReturnArrivalService are missing source modules and new proposed contracts. A future generic MatchBackend extension is an alternative, but must not create a second durable return writer.

### ReturnTransferBackend API proposal

- ReturnTransferBackend.new(dependencies) -> service
- Start() -> Started | AlreadyStarted | ServiceUnavailable
- LaunchReturn(player, returnSnapshot, attemptIdentity) -> TeleportRequested | Pending | Rejected, attemptSnapshotOrNil, reason
- GetAttemptStatus(returnId, returnAttemptId) -> Found | NotFound | Pending | Unavailable, snapshotOrNil, reason
- OnTeleportInitFailed(player, teleportOptions, error, placeId) -> MatchedFailure | StaleEvent | Pending, reason
- Destroy()

The adapter:
- uses one server-owned TeleportService;
- validates the exact current Player instance and approved destination PlaceId;
- uses non-secret TeleportData only: ReturnId, ResultId, MatchId, UserId, ReturnAttemptId;
- correlates TeleportInitFailed through its TeleportOptions argument and exact attempt IDs;
- never places LeaseToken, StartToken, reserved access credentials or profile payload in TeleportData;
- treats TeleportAsync return as request acceptance, not arrival;
- never retries a whole group; each participant has an independent attempt.

### ReturnArrivalService API proposal

- ReturnArrivalService.new(dependencies) -> service
- Start() -> Started | AlreadyStarted | ServiceUnavailable
- HandlePlayerAdded(player) -> Accepted | Pending | Rejected, returnSnapshotOrNil, reason
- GetReturnAdmission(player) -> Found | NotFound | Pending | Unavailable
- Destroy()

It validates:
- actual SourceGameId/SourcePlaceId and destination PlaceId;
- ReturnId, ResultId, MatchId and UserId correlation;
- current LobbyPlace identity and approved destination policy;
- durable MatchResultsRepository ReturnLedger;
- duplicate arrival identity and attempt revision.

TeleportData is a lookup hint, never authorization. A return is Completed only after durable destination admission/arrival confirmation.

## 7. Exact per-player ReturnLedger states and tuples

Participant state:
- Pending;
- Claimed;
- TeleportRequested;
- LaunchUnknown;
- ArrivalVerified;
- Completed;
- Failed;
- RetryEligible;
- Disconnected;
- RecoveryRequired.

ClaimReturn(matchId, userId, returnAttemptId, claimIdentity, expectedRevision):
- Claimed, returnSnapshot, nil
- AlreadyClaimed, returnSnapshot, nil
- Completed, returnSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

RecordReturnArrival(matchId, userId, returnAttemptId, arrivalContext, expectedRevision):
- Completed, returnSnapshot, nil
- AlreadyCompleted, returnSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

RecordReturnFailure(matchId, userId, returnAttemptId, failureClass, expectedRevision):
- Failed, returnSnapshot, nil
- RetryEligible, returnSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

ArrivalVerified is monotonic. A stale failure event cannot erase it. Retry uses a new ReturnAttemptId for that same participant and same ReturnId. Unknown teleport outcome remains LaunchUnknown/Pending; do not launch a new attempt until the current attempt is reconciled.

## 8. ReturnToHubCoordinator API proposal

- Start() -> Started | AlreadyStarted | ServiceUnavailable
- CreateReturnObligations(resultId) -> Created | AlreadyCreated | Pending | Conflict | Unavailable
- BeginReturn(player, returnId) -> TeleportRequested | AlreadyCompleted | Pending | Conflict | Unavailable, attemptIdOrNil, reason
- HandlePlayerReturnOutcome(matchId, userId, returnAttemptId, outcome) -> Applied | AlreadyApplied | Conflict | Pending | Unavailable
- ReconcileReturns(matchId) -> Reconciled | Pending | RecoveryRequired | Unavailable, summaryOrNil, reason
- GetReturnStatus(matchId, userId) -> Found | NotFound | Pending | Unavailable, snapshotOrNil, reason
- BeginShutdown(deadlineContext)
- Destroy()

ReturnToHubCoordinator never calls TeleportService directly and never writes repository internals.

## 9. Owner decisions still open

- Is Finalizing an explicit MatchService phase or an internal substate?
- Does Results begin after PlanDurable or after all rewards Applied? Recommendation: PlanDurable.
- Exact ReturnPolicyVersion and eligible participant rules.
- Return destination: original lobby, new private lobby or public lobby.
- Party continuity if original lobby is gone.
- Partial-return grace and fallback destination.
- Per-player retry limits/reconciliation horizon.
- Whether return to a fresh lobby requires a new party code/invite flow.
- Player-facing status and support escalation.
- Approve ReturnTransferBackend + ReturnArrivalService or a generic MatchBackend extension.

## 10. Future ideas

- Result finalization trace with immutable ResultFingerprint.
- Return attempt timeline and destination verification receipt.
- Participant-facing result/reward/return receipt with distinct PlanDurable vs Applied.
- Recovery action that replays same ResultId/GrantId/ReturnId.
- Lobby party restoration with opt-in privacy/continuity controls.
- Read-only support view across transfer → result → grant → return.

## 11. Status

- [x] Current ResolveMatch/reward ordering re-read.
- [x] Result + RewardPlan atomic finalization tuple defined.
- [x] MatchService phase commit ordering defined.
- [x] Grant delivery and profile tombstone handshake aligned.
- [x] Per-player return tuples and arrival verification defined.
- [x] Missing return transport and admission modules identified.
- [x] MatchBackend initial-transfer scope kept distinct from result/return aggregate.
- [x] PlanDurable result/reward/return ordering approved under OD-013/OD-014.
- [ ] Finalizing public phase versus internal substate and exact result tuple.
- [x] High-level return destination/party policy approved under OD-015–OD-017.
- [ ] Exact fallback destination and numeric retry/grace values.
- [ ] MatchService/MatchResults/Reward/Return contracts updated.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Owner approval reconciliation — OD-013–OD-017 — 27 December 2026

The owner has approved the result/reward/return architecture and policy boundaries previously listed as pending:

- **OD-013:** one authoritative per-MatchId aggregate owns immutable Result, immutable RewardPlan, GrantDeliveryLedger and per-player ReturnLedger. MatchRecordRepository remains separate for initial lobby-to-match transfer records. Do not claim cross-key atomicity.
- **OD-014:** return processing may begin once Result, complete RewardPlan and ReturnLedger obligations are durable; do not wait for all rewards to be applied. A disconnected player's pending grant must not strand other participants' returns.
- **OD-015:** return orchestration is a distinct boundary, with a transport adapter/facade as appropriate; MatchResultsRepository owns the durable return ledger. Do not duplicate the entire initial-transfer subsystem.
- **OD-016:** prefer the original lobby when valid and authorized; otherwise use only an explicit approved fallback. Never silently move a private party into a public lobby.
- **OD-017:** return state is independent per participant. Preserve party identity, but do not make one participant's return indefinitely dependent on another; no silent party merge.

The previous owner-approval checkboxes for these principles are superseded as approved. Exact `Finalizing` phase naming, ReturnPolicyVersion schema, eligible participant snapshot, concrete fallback destination, retry/grace values and exact method tuple signatures still require contract reconciliation or parameter decisions. No new fallback, public-lobby behavior or numeric value is implied. Source implementation and verification remain separately gated.
