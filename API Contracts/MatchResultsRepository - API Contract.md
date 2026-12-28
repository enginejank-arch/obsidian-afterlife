# Ruined Season — MatchResultsRepository API Contract

**Version:** 1.0  
**Status:** Aggregate ownership approved OD-013–OD-017; exact schema/key/tuple reconciliation remains pending. Source implementation exists on draft PR #18; integration and runtime verification pending.  
**System:** Immutable Match Result / Reward Plan / Grant Delivery / Return Ledger  
**Execution boundary:** Contract plus partial source implementation in draft PR #18. Twenty-one deterministic service-double tests are authored/registered but not executed. No Studio/runtime execution, live DataStore, publishing, deployment or multiplayer verification is claimed.

## 1. Purpose

MatchResultsRepository is the sole durable writer for one per-MatchId result aggregate. The aggregate contains:
1. immutable Result;
2. immutable RewardPlan/grant envelopes;
3. mutable per-participant GrantDeliveryLedger;
4. mutable per-participant ReturnLedger;
5. monotonic RecordRevision.

MatchResultsService, RewardService and ReturnToHubCoordinator are orchestrators. They do not create separate competing durable writers for the same result/grant/return facts.

MatchRecordRepository remains the sole durable owner of initial LobbyPlace-to-MatchPlace transfer records. It does not own match results, reward delivery or return obligations.

## 2. Ownership

MatchResultsRepository owns:
- aggregate DataStore name/scope/key configuration;
- Result/RewardPlan/GrantDeliveryLedger/ReturnLedger schema;
- Result fingerprint and immutable result enforcement;
- per-MatchId RecordRevision;
- concurrency-safe state transitions;
- claim/replay/idempotency rules;
- schema migration and retention/archive interfaces;
- recovery reads and reconciliation.

It does not:
- determine match outcome or winner;
- calculate reward values;
- write player profiles;
- own purchase receipts;
- call TeleportAsync;
- own LobbyService membership or private party policy;
- expose private aggregate fields to clients.

## 3. Aggregate identity and schema

Proposed key identity: one record per MatchId using a configured, collision-safe key builder. Exact store name, scope and prefix are configuration/owner decisions and are not invented here.

Required aggregate envelope:
- SchemaVersion;
- MatchId;
- RecordRevision;
- CreatedAt/UpdatedAt;
- Result subrecord;
- RewardPlan subrecord;
- GrantDeliveryLedger keyed by GrantId;
- ReturnLedger keyed by UserId/ReturnId;
- archive/recovery metadata where approved.

### Immutable Result

- ResultId and ResultRevision;
- ResultFingerprint;
- MatchId and initial TransferId;
- locked RosterRevision and complete participant list;
- MapId/MapVersion and MatchConfigVersion;
- StartedAt/EndedAt/duration summary;
- Outcome/OutcomeReason;
- WinnerPolicyVersion and DisconnectPolicyVersion;
- RewardDefinitionVersion;
- participant states, role, escape/disconnect/forfeit/eligibility and validated contribution summary.

Result is immutable after Finalized. Corrections require a separate audited versioned correction record.

### Immutable RewardPlan

Contains one canonical grant envelope per eligible participant:
- GrantId;
- UserId;
- RewardDefinitionVersion;
- canonical GrantPayload;
- PayloadFingerprint;
- eligibility reason and source references.

RewardPlan is committed in the same aggregate UpdateAsync as Result. A result cannot be considered Finalized unless its complete RewardPlan is durable.

### GrantDeliveryLedger

Each entry includes:
- GrantId/UserId/PayloadFingerprint;
- Pending/Claimed/Applying/Applied/Conflict/RecoveryRequired;
- claim identity/generation/expiry if approved;
- attempt count, last attempt/reason;
- applied profile revision and timestamps.

PlanDurable means the immutable Result and complete RewardPlan are stored. It is not Applied.

### ReturnLedger

Each participant entry includes:
- ReturnId, ResultId, MatchId, UserId;
- target destination policy version;
- ReturnAttemptId, attempt count and claim identity;
- Pending/Claimed/TeleportRequested/ArrivalVerified/Completed/Failed/Disconnected/RecoveryRequired;
- destination lobby/server identity and timestamps;
- sanitized reason code and RecordRevision.

One participant's return failure does not mark other participants returned.

## 4. Public API proposal

### Result finalization

FinalizeResult(resultCandidate, rewardPlan, operationId, expectedRevision):
- Finalized, aggregateSnapshot, nil
- AlreadyFinalized, aggregateSnapshot, nil
- Pending, nil, reason
- Conflict, nil, reason
- Invalid, nil, reason
- Unavailable, nil, reason

Same ResultId + same canonical ResultFingerprint/RewardPlan fingerprint returns AlreadyFinalized. Same identity with a different fingerprint returns Conflict. Finalized Result/RewardPlan are immutable.

GetResult(matchId):
- Found, aggregateSnapshot, nil
- NotFound, nil, reason only after authoritative absence
- Pending, nil, reason
- UnsupportedSchema, nil, reason
- Unavailable, nil, reason

### Grant delivery

ClaimGrant(matchId, grantId, claimIdentity, expectedRevision):
- Claimed, grantSnapshot, nil
- AlreadyClaimed, grantSnapshot, nil
- Applied, grantSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

MarkGrantApplied(matchId, grantId, claimIdentity, profileRevision, expectedRevision):
- Applied, grantSnapshot, nil
- AlreadyApplied, grantSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

MarkGrantConflict(matchId, grantId, reasonCode, expectedRevision):
- Conflict, grantSnapshot, nil
- AlreadyConflict, grantSnapshot, nil
- Pending, nil, reason
- Unavailable, nil, reason

### Return ledger

CreateReturnObligations(matchId, returnPolicyVersion, expectedRevision):
- Created, returnSnapshots, nil
- AlreadyCreated, returnSnapshots, nil
- Pending, nil, reason
- Conflict, nil, reason
- Unavailable, nil, reason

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

ReconcileAggregate(matchId):
- Reconciled, summary, nil
- Pending, summaryOrNil, reason
- RecoveryRequired, summaryOrNil, reason
- Unavailable, nil, reason

Exact signatures/tuple syntax must be normalized before implementation. These are conceptual contract results, not implemented methods.

## 5. Atomicity and UpdateAsync rules

Result + RewardPlan must be committed atomically in one aggregate key. GrantDeliveryLedger and ReturnLedger mutations update that same aggregate under expected RecordRevision.

- UpdateAsync transform is deterministic, non-yielding and side-effect-free.
- It may be invoked multiple times.
- No events, analytics, teleports or external writes occur inside the transform.
- RecordRevision increments once per committed logical transition.
- Same operation ID + same payload returns the original result.
- Same operation ID + changed payload returns Conflict.
- Unknown write outcome remains Pending until cache-bypassing verification or stable-ID replay.
- All local operations for one MatchId use one FIFO queue; retries remain in the same queue item.
- DataStore does not provide cross-key transactions; no cross-key atomicity is claimed.

## 6. Two-ledger profile grant protocol

MatchResultsRepository and PlayerDataService are separate keys. Profile application is a replay-safe two-ledger protocol:
1. Claim GrantId in this repository.
2. Require a current authorized PlayerDataService profile lease.
3. Call PlayerDataService.ApplyDurableRewardGrant(player, envelope).
4. PlayerDataService atomically commits profile delta + GrantId/fingerprint tombstone.
5. Mark GrantDeliveryLedger Applied only after profile confirmation.
6. If the result-ledger update is uncertain, replay same GrantId/fingerprint; profile returns AlreadyApplied.
7. If the profile grant payload conflicts, mark Conflict and require support recovery.

No bare UserId profile mutation after departure.

## 7. Return transport boundary

This repository records return obligations and verified arrival outcomes; it never calls TeleportAsync. ReturnToHubCoordinator owns orchestration. A separate ReturnTransferBackend or approved generic transfer facade performs server-side teleport transport and reports attempt-correlated outcomes. Lobby arrival verifies ReturnId/ResultId/UserId and durable aggregate state.

Exact return destination, private-party continuity, fallback behavior and retry/grace policy remain owner decisions.

## 8. Failure, retention and privacy

- Pending/Unavailable is not failure.
- Never delete Pending/Claimed/Applying/Conflict/RecoveryRequired obligations.
- Applied tombstones cannot be pruned while any result/archive/support/retry can replay the same GrantId.
- Result retention, correction history, grant replay horizon and return history require owner approval.
- Store minimum identifiers/state; no chat, full profile, raw positions, credentials or secret tokens.
- Support snapshots are sanitized and access-controlled.

## 9. Shutdown

ShutdownCoordinator freezes new aggregate mutations, preserves result/plan/ledgers, drains accepted operations within an approved budget and leaves unresolved grants/returns durable. It never marks obligations complete because the server is shutting down.

## 10. Future ideas

- Aggregate revision diff viewer.
- Result/RewardPlan/Grant/Return integrity manifest.
- Recovery command that replays the same ResultId/GrantId/ReturnId.
- Per-MatchId aggregate size budget and archive manifest.
- Participant-facing reward and return status projection.

## 11. Status

- [x] Unified per-MatchId aggregate model proposed.
- [x] Immutable Result + RewardPlan atomic commit specified.
- [x] GrantDeliveryLedger and profile fingerprint handshake specified.
- [x] Per-player ReturnLedger specified.
- [x] MatchRecordRepository boundary separated.
- [x] Return transport adapter boundary identified.
- [x] Owner approval of aggregate ownership (OD-013–OD-017).
- [ ] Exact schema/key and StoreProvider configuration approved.
- [ ] MatchResults/Reward/Return contracts reconciled end-to-end.
- [ ] Retention and correction policy approved.
- [x] Source implementation authorized by the owner's current priority.
- [ ] Deterministic repository tests executed.
- [ ] Live Roblox runtime verification authorized and performed.

No implementation or tests were performed.


## Owner approval reconciliation — OD-013–OD-017 — 27 December 2026

OD-013–OD-017 approve the repository's ownership model: one per-MatchId aggregate owns immutable Result, immutable RewardPlan, GrantDeliveryLedger and per-player ReturnLedger; initial lobby-to-match transfer remains separate; return processing begins after the result, complete plan and return obligations are durable and does not wait for all grants to apply; return transport/orchestration is a distinct boundary; original valid/authorized lobby is preferred and public-lobby fallback is never silent; and each participant's return progresses independently without silent party merging. Exact schema/key version, eligibility snapshot, fallback destination, retry/grace values and API tuples still require reconciliation or parameter selection.


## OD policy crosswalk — approved result and return aggregate — 27 December 2026

OD-013–OD-017 approve the repository's ownership model: one per-MatchId aggregate owns immutable Result, immutable RewardPlan, GrantDeliveryLedger and per-player ReturnLedger; initial lobby-to-match transfer remains separate; return processing begins after the result, complete plan and return obligations are durable and does not wait for all grants to apply; return transport/orchestration is a distinct boundary; original valid/authorized lobby is preferred and public-lobby fallback is never silent; and each participant's return progresses independently without silent party merging. Exact schema/key version, eligibility snapshot, fallback destination, retry/grace values and API tuples still require reconciliation or parameter selection.


## Source implementation addendum — 28 December 2026

A source implementation now exists in `enginejank-arch/Afterlife`, branch `codex/rs-durable-results-repository`, commit `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c`, draft stacked PR [#18](https://github.com/enginejank-arch/Afterlife/pull/18).

The module implements one per-MatchId aggregate with immutable Result + RewardPlan, GrantDeliveryLedger, ReturnLedger, RecordRevision, per-MatchId local FIFO serialization, idempotent finalization/claim/apply/return operations, schema rejection and aggregate reconciliation. Its constructor requires injected Store, KeyBuilder, SchemaVersion, ClaimLeaseSeconds and pure/non-yielding ReturnFailurePolicy. It deliberately supplies no DataStore name/scope/key prefix, schema version, lease duration, reward policy, return destination, retry/grace or retention default.

Twenty-one deterministic service-double tests are authored and registered in `test.project.json`; they are not executed. The previously reported 23 passing deterministic tests remain contract/source evidence only, not live Roblox multiplayer evidence. No live DataStore, Studio, MessagingService, TeleportService or multiplayer verification is claimed.

The repository is not yet wired into MatchService, MatchPlaceBootstrap, MatchResultsService, RewardService or ReturnToHubCoordinator. MatchResultsStoreProvider and ReturnFailurePolicy are explicit MatchPlace readiness dependencies. Exact aggregate schema/key configuration and remaining policy/transport decisions remain owner gates. The tracked Obsidian Source Code snapshot has not been synchronized to this branch; see the cross-repository source register.


## Source orchestration integration addendum — 28 December 2026

Project source branch `codex/rs-results-reward-integration`, commit `222ffc08d7b62d95f4261060444c96dad5b7388a`, draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife) adds MatchResultsService, durable RewardService delivery, profile-side GrantId/fingerprint idempotency and a policy-gated ReturnToHubCoordinator on top of the aggregate repository in PR #18.

The aggregate remains the sole durable owner. MatchService waits for atomic Result + RewardPlan finalization before Results; return obligations are created in the same aggregate before Returning; each participant's return is completed only by a verified arrival handoff. Reward application does not block return once the plan and return obligations are durable.

The integration is partial. ReturnTransferBackend and ReturnArrivalService are not implemented or wired, and MatchPlaceBootstrap does not yet compose the runtime. Exact StoreProvider/schema/key/lease, reward/result policy versions, return destination/party continuity/fallback/retry/grace/retention and shutdown recovery remain explicit gates. Fourteen deterministic tests are authored/registered but not executed. No live Roblox or DataStore verification is claimed.


## Follow-on return-arrival and retry hardening — 28 December 2026

The same draft PR #19 branch now advances to `enginejank-arch/Afterlife/codex/rs-results-reward-integration`, commit `23954c45179ba1c06a61154fe74ec060ca1e8b95`. GitHub reports PR #19 open, draft and mergeable; it is stacked on PR #18 and is not merged.

The increment now also includes LobbyPlace-side ReturnArrivalService. It validates MatchPlace source PlaceId/GameId, MatchId/ResultId/ReturnId/UserId/ReturnAttemptId, destination policy version and approved destination; it requires an injected idempotent continuity restoration policy before writing verified arrival to MatchResultsRepository. Continuity and arrival-write retries use an injected scheduler. MatchService waits for the coordinator's ReturnReady signal before entering Returning when return-obligation creation is uncertain. Result-finalization retries are also injected; deterministic Invalid/Conflict outcomes are blocked rather than blindly retried.

The branch now registers 75 deterministic service-double cases across nine server test scripts. Twenty new cases are authored in this result/reward/return increment; none has been executed. The 23 previously reported passing deterministic tests remain contract/source checks only, not live Roblox multiplayer evidence. The repository has no GitHub Actions workflow in this branch, and no Luau analyzer, Studio, live DataStore, TeleportService, MessagingService or multiplayer verification is claimed.

Remaining gates are unchanged: neither place bootstrap constructs the full runtime; ReturnTransferBackend and complete cross-place wiring are absent; ResultBuilder/Validator/RewardPolicy and storage/retry configuration remain injected; private-party continuity, fallback, retry/grace and retention remain owner decisions; five maps remain not runtime-ready. The MatchPlace readiness gate must remain closed.


## Follow-on per-player return hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `ef1883f2265443d22afb595bcec3e4907a566c11`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) is open and GitHub reports it clean/mergeable against PR #18.

ReturnToHubCoordinator now requires a deterministic, versioned destination policy, independently tracks retryable participants, and does not let one blocked destination suppress another participant's progress. Uncertain failure writes are reconciled before retry. ReturnArrivalService requires an idempotent continuity-restoration policy and an injected retry scheduler; pending continuity and arrival-ledger writes are retried without marking return complete prematurely. MatchService waits for durable return obligations and all verified arrivals before cleanup.

The branch now registers 76 deterministic service-double cases across nine server test scripts; 21 cases were added in this tranche. None of these new cases has been executed. The 23 previously reported passing tests remain deterministic contract/source checks only, not live Roblox multiplayer evidence. No Luau analyzer, Roblox Studio, live DataStore, TeleportService, MessagingService or multiplayer validation is claimed.

No bootstrap wiring, ReturnTransferBackend, complete cross-place event path, ResultBuilder/Validator/RewardPolicy, storage provider or map readiness has been added. Owner decisions for destination continuity/fallback/retry/grace/retention remain gates; all five maps remain not runtime-ready. Do not merge or treat MatchPlace as production-ready on this evidence alone.


## Follow-on readiness gate hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `c6c3fcfe6c902cc68ae4fc4c8e6e99a8c07c9ebd`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) remains open against PR #18.

MatchPlaceReadinessGate now explicitly requires ResultBuilder, ResultValidator, ResultRetryScheduler, RewardRetryScheduler, ReturnDestinationPolicy, ReturnContinuityPolicy and ReturnRetryScheduler in addition to the existing result/reward/return repository and transport modules. This makes unresolved policy/config dependencies visible as exact startup blockers rather than allowing partial composition to pass.

The current branch registers 77 deterministic service-double cases across nine test scripts. Twenty-two cases are newly authored in the result/reward/return/readiness increment; they are not executed. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

The MatchPlace and WaitingRoom bootstraps still do not construct the complete cross-place result/reward/return runtime. ReturnTransferBackend, result builder/validator/policy, store provider and retry/policy implementations remain absent. All five maps remain not runtime-ready. Keep MatchPlace fail-closed; do not represent this branch as production-ready.


## Source/test fixture reconciliation — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now verifies at commit `be5e4ccbd9eeabc8089ae8346e67793c44cd9aac`; draft PR #19 head tracks this commit. The destination arrival test double now explicitly satisfies the service's idempotent continuity-policy requirement. The return coordinator test double explicitly declares its destination policy deterministic, matching the fail-closed constructor contract.

The branch still registers 77 deterministic service-double cases across nine scripts. Twenty-two cases in this tranche are authored/registered but not executed. No runtime or live Roblox verification is implied.


## MatchPlace runtime composition cross-check — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

PR #18 is a draft repository stack and PR #19/result-return ports are separate draft work; none is composed into PR #14's five-map MatchPlace bootstrap. Keep the readiness gate closed until one integrated branch constructs the same MatchResultsRepository instance for MatchResultsService, RewardService and ReturnToHubCoordinator, commits immutable result/plan/ledgers, and verifies profile-load, offline-grant, return-arrival and shutdown recovery. Preserve OD-013–017 single aggregate ownership; do not add a second authoritative reward outbox.
