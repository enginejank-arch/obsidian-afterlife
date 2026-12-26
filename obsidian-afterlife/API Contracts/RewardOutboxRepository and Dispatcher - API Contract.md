# AFTERLIFE — RewardOutboxRepository and Dispatcher API Contract

**Version:** 1.0  
**Status:** Future non-authoritative materialization alternative — not the V1 grant authority
**V1 authority:** [[API Contracts/MatchResultsRepository - API Contract]] owns immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger. This document must not be implemented as a competing obligation ledger.  
**System:** Durable Match Rewards / Offline Participant Recovery  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

If future scale requires a separate dispatch queue, this document describes a subordinate materialization of obligations already committed to MatchResultsRepository. It may improve dispatch throughput or operational visibility, but it does not own the canonical grant obligation or determine whether a grant is owed.

The outbox is a durable obligation ledger, not a profile store. PlayerDataService remains the only writer of persistent profile fields.

## 2. Ownership

- MatchResultsService freezes the immutable Result and RewardPlan.
- RewardPolicy calculates server-owned grant envelopes from the finalized result and approved version.
- MatchResultsRepository owns the canonical durable grant obligation and status. An optional materialized queue may own only its own claim/dispatch cursor and delivery telemetry, with replay from MatchResultsRepository.
- RewardOutboxDispatcher claims eligible obligations and applies them through PlayerDataService only when the current profile session is valid.
- PlayerDataService owns profile-side grant mutation and GrantId/fingerprint tombstone.
- RewardService dispatches canonical MatchResultsRepository GrantDeliveryLedger entries and applies them through PlayerDataService; any materialized queue remains subordinate.
- ReturnToHubCoordinator waits for a durable reward plan/reference, not necessarily for every offline grant to be applied, according to an owner-approved policy.

## 3. Durable grant envelope

Required fields:
- SchemaVersion;
- GrantId;
- MatchId;
- ResultId and ResultRevision;
- UserId;
- RewardDefinitionVersion;
- Catalog/Progression version where applicable;
- canonical GrantPayload;
- PayloadFingerprint;
- GrantStatus;
- RecordRevision;
- CreatedAt and UpdatedAt;
- LastAttemptAt and sanitized LastReason;
- optional ClaimToken/ClaimGeneration/ClaimUntil for dispatcher ownership;
- AppliedProfileRevision when confirmed.

Do not store live Player instances, full profiles, receipt secrets, chat or unnecessary personal data.

GrantId is deterministic/stable for the exact match participant and reward definition/category. Reusing GrantId with a different canonical payload returns Conflict.

## 4. State model

Proposed states:
- Pending — durable obligation exists and awaits a valid profile owner.
- Claimed — one dispatcher claim owns the current delivery attempt.
- Applying — profile mutation is in progress or its response is uncertain.
- Applied — PlayerDataService confirms durable profile mutation and tombstone.
- Conflict — GrantId/fingerprint or profile result conflicts.
- RecoveryRequired — automatic reconciliation cannot safely determine the outcome.
- Cancelled — only through an explicit audited correction policy; never because the player left.

Pending/Unavailable is not failure. A claim expiry allows a later dispatcher to reconcile the same GrantId; it does not authorize a new grant identity.

## 5. Repository API proposal

- RewardOutboxRepository.new(dependencies)
- CreateOrGetGrantObligations(resultId, resultRevision, grantEnvelopes)
- GetGrant(grantId)
- GetParticipantGrants(matchId, userId)
- ClaimPendingGrant(grantId, expectedRevision, claimIdentity)
- RecordApplying(grantId, claimIdentity, expectedRevision)
- MarkApplied(grantId, claimIdentity, profileRevision, expectedRevision)
- MarkPending(grantId, claimIdentity, reason, expectedRevision)
- MarkConflict(grantId, reason, expectedRevision)
- ReconcileGrant(grantId)
- GetMatchRewardSnapshot(matchId)
- ArchiveTerminalGrant(grantId, archiveReference)
- Destroy()

Every mutation is revision-checked, idempotent and serialized by durable key. UpdateAsync transforms are deterministic, non-yielding and side-effect-free. Retries remain in the same per-key queue item.

## 6. Dispatcher API proposal

- RewardOutboxDispatcher.new(dependencies)
- Start()
- OnProfileLoaded(player, profile)
- DispatchEligibleForUser(userId)
- ReconcilePending()
- GetReadiness()
- BeginShutdown(deadlineContext)
- Destroy()

Dispatcher must subscribe to ProfileLoaded before MatchArrivalService starts. It may process a grant only through PlayerDataService.ApplyDurableRewardGrant(player, envelope) or the final approved equivalent. It cannot access profile tables or profile DataStore directly.

## 7. Two-ledger replay protocol

The outbox and player profile are separate DataStore keys; Roblox DataStore does not provide a transaction spanning them.

Protocol:
1. Persist immutable result and RewardPlan.
2. CreateOrGet every per-player grant obligation in the outbox.
3. Claim one obligation with a stable claim identity.
4. If no valid live profile session exists, return it to Pending; do not grant by bare UserId.
5. Submit the same GrantId, payload and fingerprint through the current PlayerDataService lease.
6. PlayerDataService atomically applies the profile delta and stores the GrantId/fingerprint tombstone in the same profile-key update.
7. If profile result is Applied/AlreadyApplied, mark the outbox Applied.
8. If profile write response is uncertain, query/replay the same GrantId/fingerprint under a valid profile lease.
9. If profile commit succeeded but materialized-queue acknowledgement failed, replay reads the canonical GrantDeliveryLedger and profile tombstone, then safely reconciles the queue without creating a second obligation.
10. If GrantId exists with a different fingerprint, mark Conflict and require recovery; never mutate the grant payload in place.

A departed participant remains Pending until a future authorized profile session can apply the obligation.

## 8. Retention and compaction

Never delete Pending, Claimed, Applying, Conflict or RecoveryRequired records. Applied tombstones cannot be pruned while any result, archive, return record, support workflow or retry can replay the same GrantId.

Define an approved replay horizon, archive completeness proof, support/refund dispute window and schema migration cutoff before compaction. No retention duration is approved here.

## 9. Failure and shutdown behavior

- DataStore timeout/exception remains Pending/Unavailable.
- A claim lease expiry does not imply the profile grant failed.
- PlayerRemoving does not cancel an obligation.
- Shutdown freezes new claims, preserves unresolved grants and drains accepted profile queue operations within the coordinator's budget.
- The shutdown coordinator does not mark grants Applied or Cancelled.
- Profile lease release occurs only after the user's queue is settled and exact token/generation still matches.
- If unresolved, preserve the GrantId/fingerprint and allow the lease to expire.

## 10. Security and fairness

- Grant payloads are server-calculated from immutable Result + approved RewardDefinitionVersion.
- Client values never determine UserId, amount, eligibility or outcome.
- Purchase PurchaseId and match GrantId remain separate namespaces.
- Paid purchases do not change match reward eligibility or competitive power.
- Dispatcher logs sanitized correlation IDs only.

## 11. Future ideas

- Outbox backlog dashboard by state and oldest age.
- Per-user reward delivery receipt in next lobby session.
- Support tool linking ResultId → GrantId → profile revision → outbox acknowledgement.
- Replay simulation using duplicate/unknown response records once testing is separately authorized.
- Archive integrity manifest for old grant tombstones.

## 12. Status

- [x] Durable per-participant obligation model specified.
- [x] Repository/dispatcher ownership separated from profile writes.
- [x] Two-ledger replay protocol and fingerprint semantics specified.
- [x] Departed/offline participant recovery specified.
- [x] Shutdown and retention boundaries specified.
- [ ] Owner approval of replay horizon and cancellation/refund policy.
- [ ] PlayerDataService API reconciled to ApplyDurableRewardGrant.
- [ ] MatchResults/RewardService/Bootstrap contracts reconciled.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.


---

## Architecture status correction — alternative, not V1 authority

**Date:** 26 December 2026

Source Research/88 and [[../API Contracts/MatchResultsRepository - API Contract]] recommend one MatchResultsRepository aggregate per MatchId containing immutable Result, immutable RewardPlan, GrantDeliveryLedger and ReturnLedger. That is the proposed V1 source of truth, pending owner approval.

This separate RewardOutboxRepository/Dispatcher document is retained as a future scalability/materialization alternative only. It must not be implemented as a second authoritative grant ledger alongside MatchResultsRepository. If a separate delivery queue is later required, MatchResultsRepository remains the canonical obligation source and the queue requires explicit staged materialization, replay and acknowledgement semantics.
