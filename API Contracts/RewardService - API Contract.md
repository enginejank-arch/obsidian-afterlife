# Ruined Season — RewardService API Contract

**Version:** 1.0  
**Status:** Proposed contract — implementation pending  
**System:** Match Results / Progression  
**Dependencies:** MatchResultsRepository, PlayerDataService, Config and structured logging; RewardPolicy is invoked by MatchResultsService during result finalization, not by RewardService.

## 1. Purpose and ownership

MatchResultsService finalizes the immutable Result and invokes the pure, versioned RewardPolicy to calculate the immutable RewardPlan. MatchResultsRepository persists Result + RewardPlan + per-player GrantDeliveryLedger + ReturnLedger. RewardService only delivers persisted GrantDeliveryLedger obligations through PlayerDataService under a valid profile lease. It does not calculate or recalculate rewards, own match outcomes, or own purchase receipts, shop catalog or paid entitlements.

EconomyService owns currency policy and durable currency mutations. PlayerDataService owns durable profile persistence. ReceiptHandler owns paid purchase receipt processing. RewardService must not register MarketplaceService.ProcessReceipt or reuse PurchaseId for match rewards.

## 2. Reward principles

- Reward participation and meaningful match contribution without encouraging griefing, stalling or exploitation.
- Do not make paid purchases affect match reward eligibility.
- Do not reward only the winning side so heavily that losing players feel their time was wasted.
- Keep role-specific scoring comparable and explainable.
- Avoid rewarding harmful behavior such as intentional disconnects, teammate sabotage or farming.
- Exact amounts, caps and progression curves require separate balance approval.

## 3. Immutable result and delivery input

MatchResultsService owns finalization of the server-authored immutable Result, including the locked participant snapshot, outcome, finalized role, survivor escape state, objective contribution summary and validated events. RewardPolicy consumes that Result and a pinned RewardDefinitionVersion to produce the immutable RewardPlan before the aggregate is committed.

RewardService does not accept a mutable MatchService snapshot or recalculate from a Result at delivery time. It claims only persisted GrantDeliveryLedger obligations from MatchResultsRepository and applies each envelope through PlayerDataService. Client-submitted result or grant payloads are never authoritative.

## 4. Reward calculation ownership

RewardPolicy is a pure, versioned calculator invoked once by MatchResultsService during immutable result finalization. It creates RewardPlan using a pinned RewardDefinitionVersion. RewardService does not own calculation, eligibility, balance values or post-finalization recalculation.

Candidate categories and numeric values remain governed by the separate owner-pending reward policy. A committed RewardPlan is immutable; any migration or correction requires an explicit versioned policy and owner-approved recovery path.

## 5. Idempotent grant-delivery protocol

The immutable RewardPlan and one GrantDeliveryLedger entry per participant are persisted in MatchResultsRepository before delivery. Each envelope carries stable GrantId, ResultId, RewardDefinitionVersion, canonical payload fingerprint and the approved profile delta.

For each claimed obligation:
1. Claim a Pending ledger entry through MatchResultsRepository using its documented lease/claim tuple.
2. Apply the immutable envelope through PlayerDataService under the exact current profile lease and per-user serialized queue.
3. Treat matching GrantId + fingerprint tombstone as AlreadyApplied; a changed fingerprint is Conflict.
4. Mark the aggregate ledger Applied only after profile-side durable confirmation.
5. Preserve Pending/Unavailable outcomes for replay and recovery; never acknowledge uncertain persistence.

A disconnected participant remains owed the durable grant. No bare-UserId profile write is allowed. A server shutdown preserves unresolved ledger obligations for recovery.

## 6. API proposal

- RewardService.new(dependencies)
- Start() / Destroy()
- DispatchPendingGrants() — claim and deliver persisted GrantDeliveryLedger obligations
- OnProfileLoaded(player) — attempt eligible pending obligations for the newly authorized profile session
- ReconcilePendingGrants() — recover durable ledger entries without changing their immutable payloads

Reward calculation is not a RewardService API; it belongs to RewardPolicy during MatchResultsService finalization. Exact claim, acknowledgement, retry and constructor tuple shapes remain proposed and must agree with MatchResultsRepository and PlayerDataService contracts before implementation.

## 7. Abuse and economy safety

- Reject duplicate participants and malformed result fields.
- Enforce per-match and per-user caps.
- Never accept client score, contribution, currency or result claims.
- Prevent replay across MatchIds.
- Separate earned currency from purchased currency in ledger metadata.
- Maintain a support-readable grant history without exposing private profile data.
- Define rollback/refund behavior for erroneous grants before implementation.

## 8. Analytics

Record reward calculation version, source category, amount bucket, grant status, latency and stable reason code. Compare reward sources/sinks and player retention cohorts through Creator Analytics; do not infer retention from public competitor activity.

## 9. Future verification requirements

When later authorized: duplicate result delivery, duplicate grant retry, profile outage, player departure, server shutdown, malformed result, duplicate participant, reward cap, old definition migration, conflicting grant status and replayed MatchId.

No testing or implementation was performed.

## 10. Future ideas register

- Role-specific contribution rubric reviewed for fairness.
- Post-match breakdown explaining earned rewards.
- Catch-up progression that avoids punishing missed days.
- Mastery tracks that grant cosmetics and identity, not competitive power.
- Seasonal reward track with transparent free/premium distinction only if approved.
- Economy simulation before final values are chosen.

## 11. Status

- [x] Ownership split documented.
- [x] Immutable result requirements documented.
- [x] Idempotent grant key and recovery flow proposed.
- [x] Abuse and analytics boundaries documented.
- [ ] MatchResultsRepository claim/acknowledgement and PlayerDataService durable grant APIs reconciled.
- [ ] Reward definition and numeric balance approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — Match-earned rewards are durable, explainable and never duplicated.


---

## Departed participant grant dependency — source reconciliation (2026-12-26)

Current RewardService iterates the full assignment set and calls PlayerDataService:GrantRewardTransaction for each participant. PlayerDataService currently requires an active loaded session for that UserId. PlayerProfileSessionService releases that session on PlayerRemoving, while MatchRuntimeService separately routes PlayerRemoving into MatchService and may trigger immediate outcome resolution.

This creates a P0 recovery gap for disconnected participants. RewardService must not mark a match complete after dropping a departed user's grant, and it must not rely on event listener order. The grant obligation needs a durable idempotency record that survives departure and can be reconciled by an authorized profile owner. See the PlayerDataService departed participant reward recovery addendum and [[MatchPlace Composition and Lifecycle Design]].

**Status:** Contract gap recorded; owner recovery policy and exact transaction API remain unresolved. No implementation or verification performed.


---

## Durable grant outbox and immutable result addendum — 2026-12-26

The current source calls RewardService with a mutable match snapshot/outcome and directly invokes session-bound PlayerDataService grants. This does not satisfy the MatchResults/ReturnToHub contract or the departed-participant recovery requirement.

Proposed V1 boundary: MatchResultsService invokes the pure versioned RewardPolicy during immutable result finalization and commits Result + RewardPlan in MatchResultsRepository. RewardService claims GrantDeliveryLedger entries and applies them through PlayerDataService; it does not recalculate from a mutable match snapshot. Stable identity: `MatchId + UserId + RewardDefinitionVersion`. Each envelope carries ResultId, role/outcome references, server-calculated deltas and a canonical payload fingerprint. Duplicate identity with matching fingerprint is idempotent; a changed payload is Conflict.

Distinguish:
- QueuedDurably — every required participant obligation is durably recoverable; profile balances may not yet reflect it.
- Applied — PlayerDataService has persisted the profile mutation under the current session lease.
- Pending/Unavailable — persistence outcome is uncertain; retry the same GrantId.
- Conflict — same identity with a different payload.

The dispatcher applies the grant through PlayerDataService and marks the MatchResultsRepository GrantDeliveryLedger entry Applied only after profile persistence. A crash between profile write and aggregate-ledger acknowledgement is recovered by the profile-side GrantId/fingerprint tombstone. A disconnected participant remains owed the grant without the old MatchPlace server writing their profile.

The immutable result must be finalized before grant calculation. MatchService owns outcome/phase authority; MatchResultsService owns immutable result finalization; RewardService owns reward policy calculation and durable grant obligations. No grant amounts or reward policy values are approved by this addendum.


---

## Grant fingerprint and participant-completeness addendum — proposed revision 1.1

Current source uses `MatchId:UserId` as the PlayerDataService transaction ID and the current profile record stores only reward Type/AppliedAt. The same ID with a different grant payload is not compared against a canonical fingerprint. The canonical MatchResultsRepository GrantDeliveryLedger/PlayerDataService fingerprint protocol must make this explicit.

Required GrantId:
`MatchId + UserId + RewardDefinitionVersion`.

Required envelope fields:
- GrantId, MatchId, ResultId, UserId.
- RewardDefinitionVersion and grant schema version.
- Canonical payload fingerprint.
- Server-calculated currency/experience/stat/cosmetic deltas.
- Role/outcome/source references and eligibility reason.
- CreatedAt, state and bounded support correlation.

PlayerDataService profile tombstone stores GrantId + fingerprint + applied profile revision. Same ID/same fingerprint returns AlreadyApplied. Same ID/different fingerprint returns Conflict. The GrantDeliveryLedger acknowledgement occurs only after profile persistence is confirmed.

QueueMatchRewards must preserve every eligible locked-roster participant, including departed users. It returns QueuedDurably only when every participant obligation is durably recorded or the partial queue result is explicitly Pending and recoverable. It may not report batch success after silently skipping one participant.

The current AwardMatchRewards method is a legacy source path and must not be treated as the future immutable-result/outbox API. No source implementation is authorized here.


---

## Exact RewardPolicy and durable queue tuples — proposed revision 1.2 — 2026-12-26

**Status:** Historical proposed queue API; superseded for V1 by the MatchResultsRepository aggregate and the RewardPolicy/RewardService separation in revisions 1.3 and 1.7. Preserve for provenance; do not implement QueueMatchRewards as a competing obligation writer.

Source Research/87 and API Contracts/Match Outcome Policies define:
- RewardPolicy.Calculate(finalizedResult, rewardDefinitionVersion) -> status, grantEnvelopesOrNil, reason.
- RewardService.QueueMatchRewards(finalizedResult) -> QueuedDurably | AlreadyQueued | Pending | Conflict | Unavailable, batchSnapshotOrNil, reason.
- GetGrantStatus(matchId, userId, rewardDefinitionVersion) -> status, grantSnapshotOrNil, reason.
- ReconcilePendingGrants() -> status, summaryOrNil, reason.

Only immutable finalized results and locked roster snapshots may be used. Ordinary rewards require Active start. Components are base participation plus validated role-specific contribution and individual outcome; no raw damage/AFK farming. Disconnected eligible participants remain in the same grant calculation. Pre-start abort gets no normal win/loss/reward; consolation is owner decision.

QueuedDurably means every eligible grant is durably recoverable, not that all profile balances are updated. Partial outbox persistence returns Pending and preserves stable GrantIds. Numeric values/weights/caps remain owner decisions.


---

## Immutable result aggregate and grant delivery handshake — proposed revision 1.3 — 2026-12-26

Research/88 recommends MatchResultsRepository as the single durable owner of immutable Result + RewardPlan + per-player GrantDeliveryLedger + ReturnLedger for each MatchId. This removes ambiguity between separate result/outbox/return writers.

RewardService no longer calculates from mutable live MatchService snapshots at grant time. MatchResultsService freezes the canonical participant snapshot, RewardPolicy calculates versioned grant envelopes, and Result + RewardPlan are committed atomically. RewardService claims Pending grants, applies through PlayerDataService.ApplyDurableRewardGrant(player, envelope), then marks Applied in the result aggregate. If profile commit succeeds but ledger acknowledgement fails, the profile GrantId/fingerprint tombstone returns AlreadyApplied.

A disconnected participant remains Pending until a future valid profile owner can apply the grant. QueuedDurably/PlanDurable is not Applied. Exact retry/claim lease/retention values remain owner decisions.


---

## Legacy source API versus immutable-result contract reconciliation — proposed revision 1.4

**Status:** Proposed; owner approval pending.

Current source RewardService.new requires PlayerDataService and RewardPolicy and exposes AwardMatchRewards(matchId, outcome, matchSnapshot). It calculates grants from a mutable live MatchService snapshot and writes profile grants through PlayerDataService.

Later contract revisions require MatchResultsService to finalize an immutable result, RewardPolicy to create versioned grant envelopes, and MatchResultsRepository GrantDeliveryLedger and dispatcher orchestration to preserve per-player obligations independently of live Player instances. The current source method does not satisfy this target contract.

The future API must accept only a finalized immutable Result + RewardPlan and must not create a separate authoritative RewardOutboxRepository or bypass MatchResultsRepository's GrantDeliveryLedger. PlayerDataService remains the sole profile writer. The exact migration interface and policy object shape require cross-contract approval before implementation.


---

## Durable reward outbox handoff — proposed revision 1.5

**Status:** Proposed; owner approval pending.

RewardService must create durable per-player grant obligations from the immutable finalized Result + RewardPlan. It must not rely on the live Player or profile session remaining present until grant completion.

- CreateOrGet grant obligations in MatchResultsRepository's immutable RewardPlan using stable GrantId and canonical PayloadFingerprint.
- RewardService's dispatcher applies only through PlayerDataService under the current valid profile lease.
- PlayerDataService commits profile delta + GrantId/fingerprint tombstone in one profile-key update.
- MatchResultsRepository marks GrantDeliveryLedger Applied only after profile-side durable confirmation.
- If profile commit succeeds but the aggregate ledger acknowledgement is uncertain, replay the same GrantId/fingerprint; the profile returns AlreadyApplied.
- Departed/offline participant obligations remain Pending until a future valid profile session.
- Match-earned GrantId remains separate from purchase PurchaseId.

The current source AwardMatchRewards mutable-snapshot method is legacy and does not implement the unified aggregate protocol. See [[MatchResultsRepository - API Contract]], [[../Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] and [[../Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].


---

## Unified aggregate authority correction — proposed revision 1.6

**Status:** Proposed; owner approval pending.

The V1 durable authority for result, reward plan, grant delivery and per-player return is MatchResultsRepository's per-MatchId aggregate. RewardService claims and updates GrantDeliveryLedger through MatchResultsRepository; it does not write a separate authoritative RewardOutboxRepository. The separately drafted RewardOutboxRepository contract is an alternative/future materialization only and must not become a competing source of truth.

See [[../API Contracts/MatchResultsRepository - API Contract]] and [[../Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]].


---

## RewardPolicy calculation vs RewardService delivery boundary — proposed revision 1.7

**Status:** Proposed; owner approval pending.

RewardPolicy is a pure versioned calculator invoked during MatchResultsService result finalization to build the immutable RewardPlan. RewardService does not recalculate from mutable MatchService snapshots and does not own the immutable plan. RewardService owns delivery only: claim GrantDeliveryLedger entries from MatchResultsRepository, apply through PlayerDataService under a valid lease, then mark Applied after profile-side GrantId/fingerprint confirmation.

This boundary follows source Research/88 and prevents a second calculation or mutable snapshot from changing the grant plan after result finalization.


## Source reconciliation addendum — 2026-12-26 (P0-J)

Current source RewardService is not aligned with this contract: it consumes a mutable matchSnapshot and outcome string, requires a missing RewardPolicy, creates MatchId:UserId transaction IDs without RewardDefinitionVersion or payload fingerprint, grants inline, and has no durable per-player delivery ledger. PlayerDataService requires an active local profile session, so disconnected participants cannot be durably queued for later grant.

Canonical V1 handoff:
1. Consume only a finalized immutable Result from MatchResultsRepository.
2. Derive a versioned RewardPlan once and persist it with the result aggregate.
3. Create one durable GrantDeliveryLedger entry per MatchId + UserId + RewardDefinitionVersion + RewardCategory.
4. Fingerprint the immutable result and semantic grant payload. Same identity/same fingerprint is AlreadyApplied; same identity/different fingerprint is Conflict.
5. Deliver through the profile mutation boundary when the participant profile is available; retain Pending obligations for reconnect/recovery.
6. Grant delivery state never changes the immutable result and does not block independent return-ledger progress.

RewardPolicy remains a required but missing source dependency. Reward amounts, eligibility thresholds, disconnected-player policy and retention remain owner-pending. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


## Owner approval reconciliation — OD-012–OD-014 — 27 December 2026

OD-012–OD-014 approve the reward ownership boundary: durable reward obligations survive disconnect; grants are applied under a valid profile lease using atomic profile-side GrantId/fingerprint idempotency; one MatchResultsRepository aggregate owns immutable Result, immutable RewardPlan, GrantDeliveryLedger and ReturnLedger; and return processing need not wait for every reward to be Applied once Result, complete RewardPlan and return obligations are durable. RewardPolicy calculation remains distinct from RewardService delivery. Product grant definitions, exact reward eligibility/amounts and retention parameters remain to be specified; do not infer them from these architecture approvals.


## OD policy crosswalk — approved reward ownership boundary — 27 December 2026

OD-012–OD-014 approve the reward ownership boundary: durable reward obligations survive disconnect; grants are applied under a valid profile lease using atomic profile-side GrantId/fingerprint idempotency; one MatchResultsRepository aggregate owns immutable Result, immutable RewardPlan, GrantDeliveryLedger and ReturnLedger; and return processing need not wait for every reward to be Applied once Result, complete RewardPlan and return obligations are durable. RewardPolicy calculation remains distinct from RewardService delivery. Product grant definitions, exact reward eligibility/amounts and retention parameters remain to be specified; do not infer them from these architecture approvals.


## Source implementation addendum — 28 December 2026

RewardService source now consumes only immutable grant envelopes already committed to MatchResultsRepository. It claims GrantDeliveryLedger entries, applies each grant through `PlayerDataService:ApplyDurableRewardGrant(player, envelope)` under the active player profile lease, then acknowledges Applied in the aggregate. PlayerDataService persists GrantId + PayloadFingerprint with the profile delta so replay after an uncertain aggregate acknowledgement is idempotent. Disconnected or unloaded participants remain pending; no bare UserId profile mutation is performed.

Reward retry scheduling is injected; no new retry interval, grant amount, eligibility rule or retention policy is defaulted. RewardPolicy and MatchResultsService remain required injected dependencies. Fourteen new deterministic service-double tests across result/reward and return orchestration are authored/registered but not executed. No live Roblox profile/DataStore or multiplayer verification is claimed. See source branch `codex/rs-results-reward-integration`, commit `222ffc08d7b62d95f4261060444c96dad5b7388a`, draft PR #19.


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


## Source branch integration and award sequencing audit — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

The broad PR #14 gameplay composition still wires the legacy AwardMatchRewards(matchId, outcome, mutableMatchSnapshot) path. The target V1 design is different: MatchResultsService calculates/commits immutable Result + complete RewardPlan through the single MatchResultsRepository aggregate; RewardService only claims/delivers persisted GrantDeliveryLedger obligations under a valid profile lease. One disconnected participant or pending grant must not block every participant's return or the match's Results transition.
