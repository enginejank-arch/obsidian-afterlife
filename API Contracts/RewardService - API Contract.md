# AFTERLIFE — RewardService API Contract

**Version:** 1.0  
**Status:** Proposed contract — implementation pending  
**System:** Match Results / Progression  
**Dependencies:** MatchResultsRepository finalized Result/RewardPlan/GrantDeliveryLedger, PlayerDataService, Config/clock/logger as required

## 1. Purpose and ownership

RewardService owns durable delivery of grants from the immutable RewardPlan and GrantDeliveryLedger. MatchResultsService finalizes the immutable Result; the pure, versioned RewardPolicy calculates the RewardPlan during finalization. RewardService does not recalculate from mutable MatchService snapshots. It does not own purchase receipts, shop catalog, paid entitlements or match outcome calculation.

EconomyService owns currency policy and durable currency mutations. PlayerDataService owns durable profile persistence. ReceiptHandler owns paid purchase receipt processing. RewardService must not register MarketplaceService.ProcessReceipt or reuse PurchaseId for match rewards.

## 2. Reward principles

- Reward participation and meaningful match contribution without encouraging griefing, stalling or exploitation.
- Do not make paid purchases affect match reward eligibility.
- Do not reward only the winning side so heavily that losing players feel their time was wasted.
- Keep role-specific scoring comparable and explainable.
- Avoid rewarding harmful behavior such as intentional disconnects, teammate sabotage or farming.
- Exact amounts, caps and progression curves require separate balance approval.

## 3. Finalized result input

RewardService accepts only a server-authored immutable result containing MatchId, ResultVersion, MapId, result reason, winning side, player participation, finalized role, survivor escape state, objective contribution summary, match duration bucket and relevant validated events.

It must reject client-submitted result payloads and mutable MatchService tables.

## 4. RewardPolicy calculation boundary

The pure, versioned RewardPolicy is invoked by MatchResultsService during immutable result finalization. It calculates the RewardPlan from the finalized participant snapshot and approved RewardDefinitionVersion. RewardService receives that persisted plan for delivery; it does not calculate, recalculate or mutate reward semantics.

Proposed categories (subject to owner-approved policy):
- Participation baseline.
- Match completion.
- Role-specific contribution.
- Objective contribution.
- Team support/rescue contribution.
- Survivor escape or threat objective outcome.
- First-time progression milestones where separately configured.

A result's RewardPlan cannot silently change after grants are committed. Any migration/recovery recalculation requires an explicit versioned policy and owner approval.

## 5. Idempotent grant protocol

Stable idempotency key: MatchId + UserId + RewardDefinitionVersion + RewardCategory.

For each eligible player:
1. Validate finalized result and player participation.
2. Calculate bounded reward payload.
3. Query durable grant status.
4. If already granted, return AlreadyApplied.
5. Submit the mutation through EconomyService/PlayerDataService public API.
6. Persist grant status and result association.
7. Return Succeeded only after durable confirmation.
8. If outcome is uncertain, return Pending and reconcile; never issue a second grant with a new key.

A player leaving before grant completion does not cancel the durable grant. A server shutdown preserves pending grant work for recovery.

## 6. API proposal

- RewardService.new(dependencies)
- QueueMatchRewards(finalizedResult) -> QueuedDurably | AlreadyQueued | Pending | Conflict | Unavailable
- DispatchPendingGrants()
- GetGrantStatus(matchId, userId, rewardDefinitionVersion)
- GetGrantStatus(matchId, userId, rewardDefinitionVersion)
- ReconcilePendingGrants()
- GetRewardSummary(matchId)
- Destroy()

RewardPolicy.Calculate(finalizedResult, rewardDefinitionVersion) is a separate pure API owned by the result-finalization path. RewardService APIs are delivery-only, durable and idempotent. Exact tuple shapes and profile transaction semantics are defined by the PlayerDataService and MatchResultsRepository contracts.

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
- [ ] PlayerDataService and EconomyService APIs reconciled.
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
