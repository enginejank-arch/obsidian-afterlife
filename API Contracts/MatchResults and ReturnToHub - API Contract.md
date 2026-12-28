# Ruined Season — MatchResults and ReturnToHub API Contract

**Modules:** MatchResultsService.lua (proposed), ReturnToHubCoordinator.lua (proposed)  
**System:** Match Lifecycle / Results / Transfer Recovery  
**Version:** 1.0  
**Status:** Proposed design contract — implementation pending  
**Authority:** MatchService remains the sole match-phase and winner authority. MatchResultsService owns immutable result construction/finalization. ReturnToHubCoordinator owns post-result return orchestration and recovery.

---

## 1. Purpose

Define the boundary between a match reaching a terminal gameplay outcome, recording a canonical result, issuing durable rewards and returning eligible participants to the Waiting Room or approved recovery destination.

This contract closes a gap between MatchService's Results/Returning phases, RewardService's immutable-result input and the existing LobbyService/MatchBackend transfer ownership.

## 2. Single-owner boundaries

- MatchService alone transitions match phases and determines the authoritative terminal outcome from validated gameplay service state.
- MatchResultsService constructs, validates, freezes and exposes the canonical immutable result. It cannot choose a winner or change match phase.
- RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization. RewardService delivers persisted MatchResultsRepository GrantDeliveryLedger obligations through PlayerDataService; it does not calculate rewards or own a separate authoritative ledger.
- PlayerDataService owns persistent profile mutation.
- MatchRecordRepository owns initial LobbyPlace-to-MatchPlace transfer records and recovery state only. MatchResultsRepository owns immutable result, reward-delivery and return obligations.
- ReturnToHubCoordinator coordinates the post-result return using the approved transfer backend and source/destination contracts; it does not call TeleportService directly or write MatchRecordRepository internals.
- LobbyService owns the source Waiting Room lobby state and group continuity.
- MatchPlaceBootstrap owns destination service construction and lifecycle.
- Analytics/telemetry adapters receive sanitized immutable events; they do not block result finalization.

No parallel service may independently decide that a match ended or that a transfer completed.

## 3. Canonical result envelope

Proposed immutable result:
- SchemaVersion and ResultDefinitionVersion.
- MatchId, TransferId, MapId, MapVersion, ConfigVersion.
- RosterRevision and the locked roster identifiers.
- TerminalReason and WinnerSide (Survivors, Threat, Draw, Aborted, NoContest).
- Start/end timestamps and phase-duration summary.
- Per-player outcome: UserId, role, participation state, escape/survival outcome and approved contribution summary.
- Objective summary with versioned objective IDs and terminal states.
- Threat summary with archetype and bounded ability/event aggregates.
- Resource/crafting/shelter summary using aggregates, not full event streams.
- Disconnect/arrival/return status summary.
- RewardDefinitionVersion reference; reward amounts are not client-supplied.
- ResultRevision, finalized timestamp and integrity/correlation identifiers.

Do not include chat, private messages, hidden survivor positions, raw profile data, receipt identifiers or unbounded client-supplied strings.

## 4. Result lifecycle

Proposed states:
- Collecting — MatchService has reached a terminal gameplay condition and supplies final authoritative snapshots.
- Validating — MatchResultsService checks schema, roster uniqueness, map/config versions and required domain summaries.
- Finalized — canonical result is immutable and eligible for reward processing.
- PendingRecovery — durable result persistence is uncertain; retry uses the same ResultId/MatchId.
- Persisted — durable result record is confirmed.
- Rejected — malformed or conflicting result; never invent a winner to recover.

Finalization is idempotent by MatchId + ResultDefinitionVersion. A repeated finalize call returns the same result or stable conflict. No mutation is permitted after Finalized; corrections require an explicit versioned correction record with audit reason, not overwriting history.

## 5. Proposed APIs

MatchResultsService:
- BuildCandidate(matchContext, terminalSnapshot) -> status, candidate.
- ValidateCandidate(candidate) -> status, validationSummary.
- FinalizeResult(candidate, operationId) -> status, immutableResult.
- GetResult(matchId) -> status, immutableResult.
- GetResultSnapshot(matchId, audience) -> safeSnapshot.
- GetReadiness(matchId).
- DestroyMatch(matchId, reason).
- Destroy().

ReturnToHubCoordinator:
- BeginReturn(matchId, finalizedResultId, eligibleRoster, requestId) -> status, returnOperation.
- GetReturnStatus(matchId, requestId) -> status, snapshot.
- ReconcileReturn(matchId, requestId) -> status, snapshot.
- HandlePlayerReturnOutcome(matchId, userId, outcome, correlationId).
- CompleteReturn(matchId, requestId) -> status.
- CancelReturn(matchId, requestId, reason) -> status.
- DestroyMatch(matchId, reason).
- Destroy().

Exact tuple shapes, destination place identifiers and recovery outcomes require integration with MatchResultsRepository, ReturnTransferBackend, ReturnArrivalService and LobbyService before implementation. MatchRecordRepository remains limited to initial transfer.

## 6. Finalization and reward ordering

Required sequence:
1. MatchService transitions to Results only after evaluating authoritative terminal conditions.
2. MatchResultsService receives immutable snapshots from required domain services.
3. Validate roster and all required result fields.
4. Finalize one canonical result ID and persist/recover it through the designated durable record owner.
5. MatchResultsService invokes RewardPolicy to create the immutable RewardPlan and persists one GrantDeliveryLedger obligation per eligible participant in MatchResultsRepository; RewardService later claims and delivers those obligations through PlayerDataService.
6. Record reward outcomes as Succeeded, Pending or Rejected; never treat Pending as granted.
7. ReturnToHubCoordinator begins only after result state is durably recorded or explicitly recoverable and reward state has a durable reconciliation reference.
8. Source and destination transfer owners reconcile each player's return outcome.
9. LobbyService restores the approved private-party/public-lobby continuity policy only after authoritative return confirmation.
10. MatchPlaceBootstrap cleans match-owned resources after durable result and return records are safe.

A player leaving before reward completion does not cancel the durable reward. A failed return does not erase the result or cause a second reward grant.

## 7. Return state and partial return

Proposed operation states:
- Prepared
- Launching
- Partial
- Completed
- Failed
- PendingReconciliation
- CancelledBeforeLaunch

Each roster member has an independent return state:
- Eligible
- LaunchRequested
- Arrived
- Failed
- Disconnected
- ReconciliationRequired

No partial roster is silently represented as Completed. Return-to-hub is a transfer operation with the same idempotency, reserved destination validation and durable per-player outcome discipline as initial lobby-to-match transfer.

The owner must decide:
- Whether returning players reunite in their original private group or a newly created lobby after partial departure.
- What happens when the source lobby no longer exists.
- How long to wait for a late return.
- Whether failed players receive a safe fallback destination.
- Whether a public match returns to public matchmaking or a fresh public lobby.

Do not invent these policies or release lobby ownership based solely on a teleport call returning.

## 8. Match summary and privacy

Provide audience-specific snapshots:
- Participant summary: own result, role, outcome, earned reward status and public match summary.
- Public summary: approved map, duration band, broad result and non-sensitive highlights.
- Support summary: sanitized operation IDs, phase transitions and per-player transfer status under strict authorization.
- Never expose hidden roles, private player data or internal transfer credentials to other participants.

## 9. Failure and recovery

- Duplicate finalization returns the canonical result.
- Result persistence timeout is Pending, not NotFound.
- Reward failure does not roll back the result.
- Return launch timeout is uncertain and must reconcile using the original request ID.
- A single player's failure does not mark the entire roster returned.
- Server shutdown preserves result, reward and return operation references for restart recovery.
- Cleanup never deletes unresolved or partially returned records.
- MatchService phase remains Results/Returning according to its own state machine; helper services cannot advance it independently.

## 10. Operations and observability

Record structured events for ResultCandidateBuilt, ResultFinalized, ResultPersisted, RewardBatchStarted, RewardGrantPending, ReturnPrepared, ReturnPartial, ReturnPlayerArrived, ReturnPlayerFailed, ReturnCompleted and ReturnReconciliationRequired.

Include MatchId, ResultId, TransferId, operation IDs, schema/config versions, stable reason codes and timestamps. Do not log access credentials, secret tokens, full profiles or hidden gameplay information.

## 11. Future verification requirements — not authorized now

When separately authorized: duplicate finalization, invalid roster, conflicting winner snapshot, persistence timeout, server shutdown during result save, reward retry after result save, partial return, late arrival, deleted source lobby, player departure, duplicate return invocation, destination spoofing and privacy-safe result views.

No tests, Studio execution or deployment are authorized or performed.

## 12. Future ideas register

- A post-match timeline that explains the key turning points without exposing hidden information from the live match.
- Share cards with opt-in privacy controls and no hidden-role leakage.
- A participant-facing reward breakdown with source and sink explanations.
- A support incident view linking initial transfer, match, result, rewards and return.
- Return preference presets for private groups, subject to explicit lobby policy.
- A result correction ledger for support-approved error recovery.
- A match highlight schema for creator clips and spectator-safe recaps.

## 13. Status

- [x] MatchService/result/reward/return ownership boundaries proposed.
- [x] Canonical result envelope proposed.
- [x] Finalization and reward ordering documented.
- [x] Per-player partial-return state proposed.
- [x] Privacy and recovery requirements documented.
- [x] MatchRecordRepository boundary limited to initial transfer; MatchResultsRepository result/reward/return aggregate specified.
- [ ] Owner approval of MatchResultsRepository aggregate ownership and return policy.
- [ ] MatchBackend return API and LobbyService continuity reconciled.
- [ ] Owner policies for partial return and party continuity approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — A match is not complete until its result is durable and every player's return state is accounted for.


---

## Source alignment and durable reward outbox addendum — 2026-12-26

Current MatchService source passes a mutable match snapshot and outcome directly to RewardService. That is not the canonical boundary in this contract. Future integration must keep MatchService as phase/outcome authority, finalize one immutable result and RewardPlan through MatchResultsService/MatchResultsRepository, and have RewardService deliver the resulting durable participant obligations.

Recommended order: terminal outcome → immutable result finalized/persisted → all participant reward obligations durably queued → profile application under valid PlayerDataService leases → return orchestration → per-player return reconciliation → cleanup.

QueuedDurably is not equivalent to Applied. A participant-facing summary must distinguish an owed/pending grant from a profile balance update. Return may proceed only when result and reward obligations are durably recoverable under the approved policy. A disconnected player is not dropped from the result roster or grant obligation. See [[Disconnected Reward Outbox and Profile Reconciliation Design]].

MatchResultsService and ReturnToHubCoordinator remain proposed modules; RewardOutboxRepository is retained only as a future non-authoritative materialization alternative. No source implementation or verification occurred. Owner approval remains required for partial return, fallback destination, retention and shutdown policies.


---

## Reward completeness and roster-loss result addendum — proposed revision 1.1

A finalized result is based on the locked durable roster revision, not only players still connected at resolution time. Every roster member receives a participant outcome state, including disconnected, never-admitted, departed-before-start and departed-during-match categories where applicable.

Reward obligations are derived from the immutable result and include all participants whose eligibility rules permit a grant. Disconnection changes delivery state, not whether the participant existed in the result.

Required ordering:
1. Freeze the authoritative roster/result inputs.
2. Finalize immutable ResultId and ResultRevision.
3. Create every eligible GrantId envelope with payload fingerprint.
4. Confirm all envelopes are durably queued or preserve a recoverable partial queue state.
5. Apply profile grants only through valid lease-owned sessions.
6. Begin return under the approved policy without deleting pending rewards.
7. Retain unresolved grant and return references for recovery.

Pre-start roster loss freezes match start. Recommended conservative default is to abort and return the locked roster; a reduced-roster continuation requires a new durable roster revision before match initialization. Never silently drop a departed player from the result or reward obligation.

A reward batch is not complete merely because connected participants were granted. QueuedDurably and Applied remain distinct statuses.


---

## Policy-to-result integration — proposed revision 1.2 — 2026-12-26

Research/87 defines the policy/result boundary:
- MatchService consumes canonical participant snapshot and versioned SurvivorVictoryPolicy.
- Pre-start abort becomes AbortedPreStart/AbortedNoContest with no normal win/loss/reward.
- Infrastructure uncertainty remains Pending/RecoveryPending, not player forfeit.
- AtLeastOneEscaped determines the team outcome, but each participant's individual outcome remains distinct.
- Threat forfeit after approved disconnect grace can determine SurvivorVictory without falsely marking every survivor Escaped.
- RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization; MatchResultsRepository durably records every participant GrantDeliveryLedger obligation before return coordination. RewardService delivers those persisted obligations.
- QueuedDurably is not Applied.


---

## Immutable result + reward plan + per-player return ledger — proposed revision 1.3 — 2026-12-26

Research/88 proposes MatchResultsRepository as the sole durable owner of one per-MatchId aggregate:
- immutable Result subrecord;
- immutable RewardPlan/grant envelopes;
- mutable per-participant GrantDeliveryLedger;
- mutable per-participant ReturnLedger;
- monotonic RecordRevision.

MatchService must finalize Result + RewardPlan atomically before entering Results. RewardService applies grants through PlayerDataService under the current profile lease and marks Applied only after profile-side GrantId/fingerprint tombstone commits. A crash between profile commit and ledger update is idempotent.

ReturnToHubCoordinator creates per-player ReturnIds from the same aggregate. TeleportAsync success is not return completion; lobby admission confirms arrival. One player's failure does not block other returns. Disconnected participants retain pending reward/return obligations.

Recommendation: return may begin once result, reward plan and return obligations are durably recoverable; it need not wait for every profile grant to be Applied. This is an owner decision. No implementation/testing performed.


---

## Unified result aggregate ownership addendum — proposed revision 1.4

**Status:** Proposed; owner approval pending.

MatchResultsRepository is the sole durable owner of one per-MatchId aggregate containing immutable Result, immutable RewardPlan, mutable GrantDeliveryLedger and mutable ReturnLedger. MatchResultsService, RewardService and ReturnToHubCoordinator are orchestrators and do not create competing durable stores for the same facts.

MatchRecordRepository remains the separate sole owner of initial LobbyPlace-to-MatchPlace transfer records. It is not the owner of results, reward delivery or return obligations.

The separate RewardOutboxRepository proposal is superseded as the V1 authoritative design. If a separate queue/store is needed later for scale, it is a non-authoritative materialization of the immutable RewardPlan and requires a staged replay/acknowledgement protocol.

ReturnToHubCoordinator updates ReturnLedger through MatchResultsRepository and uses a server-only ReturnTransferBackend or explicitly approved generic transfer facade for TeleportAsync. It does not call TeleportService directly or write MatchRecordRepository internals. The return transport adapter does not own durable result/reward/return state.

See [[../API Contracts/MatchResultsRepository - API Contract]] and [[../Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]].


---

## Exact finalization and return transport tuple addendum — proposed revision 1.5

**Status:** Proposed; owner approval pending.

MatchResultsService.FinalizeResult(candidate, rewardDefinitionVersion) returns Finalized/AlreadyFinalized/Pending/Conflict/Invalid/Unavailable with aggregate snapshot and reason. It uses RewardPolicy as a pure versioned calculation dependency and commits Result + RewardPlan atomically through MatchResultsRepository.

MatchService commits Outcome and Results only after Finalized/AlreadyFinalized. Pending remains recoverable under the same ResultId/fingerprint.

ReturnToHubCoordinator claims/updates ReturnLedger through MatchResultsRepository and uses ReturnTransferBackend for server-side TeleportAsync transport. ReturnArrivalService in LobbyPlace verifies destination admission and marks ArrivalVerified/Completed. Neither transport adapter owns durable return state. MatchRecordRepository remains the initial Lobby-to-Match transfer owner.

See [[../API Contracts/MatchResultsRepository - API Contract]], [[../API Contracts/ReturnTransferBackend - API Contract]], [[../API Contracts/ReturnArrivalService - API Contract]] and [[../Architecture/2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]].


## OD policy crosswalk — approved result/reward/return baseline — 27 December 2026

OD-013–OD-017 approve a single MatchResultsRepository aggregate owning immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger; initial transfer records remain separate; return begins once durable result/plan/return obligations exist, independent of reward Applied status; and return transport is separate with per-player progress, original valid/authorized lobby preference and explicit fallback only. Do not silently route private parties to public lobbies or merge parties. Exact API tuples and unresolved fallback/retry parameters remain to be reconciled.


## Source implementation addendum — 28 December 2026

A partial orchestration implementation now exists in project source branch `codex/rs-results-reward-integration`, commit `222ffc08d7b62d95f4261060444c96dad5b7388a`, draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19).

MatchResultsService requires injected BuildCandidate, ValidateCandidate, RewardPolicy.BuildRewardPlan and OperationIdFactory dependencies. MatchService now enters Results only after MatchResultsRepository confirms Finalized/AlreadyFinalized for the immutable Result + complete RewardPlan. Pending/Unavailable persistence outcomes use an injected retry scheduler; Invalid/Conflict outcomes remain blocked rather than being blindly retried.

ReturnToHubCoordinator creates the per-player ReturnLedger through MatchResultsRepository, requires a versioned injected DestinationPolicy and injected transfer backend, and only completes a participant after a verified destination-arrival handoff is persisted. MatchService enters Returning after durable obligations exist and does not close/clean up until every result participant's return is Completed.

This is not a complete production return flow. ReturnTransferBackend and ReturnArrivalService source implementations and their source/destination event wiring are absent. The coordinator intentionally does not call TeleportService. Original-lobby/private-party continuity, public fallback, partial-return, retry/grace and retention remain explicit owner gates; no default destination, silent public fallback or party merge is implemented. MatchPlaceBootstrap remains uncomposed and startup remains blocked by missing dependencies and zero runtime-ready maps.

Fourteen deterministic service-double tests are authored/registered but not executed. No live Roblox or DataStore verification is claimed.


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


## Party-aware requeue source increment — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes `RequeueCoordinator.lua` and an optional WaitingRoomServer `RequeueMatch` action. Current source head at this increment: `6185f5aac60101ca967b03d31b2ab85498b5ded3`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19).

The coordinator accepts an explicit post-return requeue request only when the caller belongs to the immutable result, every current party member is also in that result and has a Completed ReturnLedger entry, the caller is the current party leader, and an injected deterministic PartyContinuityPolicy validates the original party identity. It delegates the actual durable ticket to QueueAdmissionService/PartyService; duplicate requests replay the same queue ticket. It does not create invites, merge parties, split parties, automatically requeue, or choose a fallback destination.

The WaitingRoomServer action is optional and uses the existing QueueGroup rate-limit policy. WaitingRoomBootstrap does not yet construct/inject RequeueCoordinator, so the action currently fails closed with RequeueUnavailable. There is no production client requeue control. The new RequeueCoordinator test suite has eight deterministic service-double cases, authored/registered but not executed.

The source branch now registers 85 deterministic cases across ten server test scripts. Thirty cases are newly authored in the result/reward/return/requeue/readiness tranche and remain unexecuted. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

PartyContinuityPolicy, MatchResultsRepository StoreProvider/schema/key/lease, ReturnTransferBackend, ReturnArrivalService bootstrap wiring, ResultBuilder/Validator/RewardPolicy, destination/fallback/retry/grace/retention and map runtime readiness remain explicit gates. All five maps remain not runtime-ready. No live Roblox or cross-server party continuity verification is claimed.


## Return transport contract implementation checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes ReturnTransferBackend following the existing vault contract API (`Start`, `LaunchReturn`, `GetAttemptStatus`, `OnTeleportInitFailed`, `Destroy`). Current source commit: `bbc1c5c53691f61a0623a994919118ac8c2f4275`; draft stacked PR #19 remains open on top of PR #18.

The adapter validates destination PlaceId against an explicit Config allowlist, requires injected TeleportOptions construction and failure classification, includes only non-secret attempt correlation in TeleportData, and correlates TeleportInitFailed to the exact options/attempt. It does not mutate ReturnLedger or access DataStore. ReturnToHubCoordinator records classified failures through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved and is not relaunched blindly.

Seven ReturnTransferBackend deterministic service-double cases are authored/registered but not executed. The current source branch registers 93 cases across eleven server test scripts. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence.

The adapter is not wired into MatchPlaceBootstrap; its approved Config, TeleportOptions factory, failure classifier, ReturnFailurePolicy, StoreProvider, destination policy and retry/grace decisions remain gates. ReturnArrivalService is not wired into WaitingRoomBootstrap. No live TeleportService or cross-place return validation is claimed.


## Return transport API alignment and verification checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `f9544c6df6ce63194550c3d533870239d0f76d62`; draft stacked PR #19 is open and GitHub reports it clean/mergeable against PR #18.

ReturnTransferBackend now follows the vault contract surface: `Start`, `LaunchReturn(player, returnSnapshot, attemptIdentity)`, `GetAttemptStatus(returnId, returnAttemptId)`, `OnTeleportInitFailed` and `Destroy`. It requires an approved Config with LobbyPlaceId/destination allowlist, injected TeleportOptions construction and sanitized failure classification, plus Clock/Logger/HttpService. It validates the destination allowlist, keeps secret access credentials out of TeleportData, and correlates TeleportInitFailed to the exact TeleportOptions and attempt tuple. ReturnToHubCoordinator now consumes GetAttemptStatus and writes only classified failure outcomes through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved; it is never treated as safe to relaunch.

The branch now registers 94 deterministic service-double cases across eleven server test scripts; 39 cases were authored in this results/reward/return/requeue/readiness increment and have not been executed. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence. No live DataStore, TeleportService, Roblox Studio, cross-place or multiplayer validation is claimed.

The adapter is not composed by MatchPlaceBootstrap. Its approved Config/factory/classifier, ReturnFailurePolicy, StoreProvider/schema/key/lease, destination/continuity/retry policy and LobbyPlace arrival/bootstrap wiring remain gates. RequeueCoordinator is not injected into WaitingRoomServer, so RequeueMatch remains unavailable. All five maps remain not runtime-ready.
