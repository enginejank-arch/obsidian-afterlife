# 59 - AFTERLIFE Immutable Results Reward Fingerprints and Pre-Start Roster Recovery

**Date:** 2026-12-26  
**Mode:** Static source audit and lifecycle contract reconciliation.  
**Execution boundary:** No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Scope

This continuation advances the remaining P0 MatchPlace lifecycle work:
- mutable match snapshot → immutable result boundary;
- reward grant identity and payload fingerprint;
- departed participant delivery;
- pre-start roster departure liveness;
- result/reward/return ordering.

Vault contracts updated:
- RewardService;
- PlayerDataService;
- MatchPlaceBootstrap;
- MatchResults and ReturnToHub.

## 2. Static source findings

### 2.1 RewardService is not yet the immutable-result/outbox flow

Inspected `src/server/Services/RewardService.lua`.

Current `AwardMatchRewards(matchId, outcome, matchSnapshot)` accepts a mutable snapshot containing Assignments and calls the injected RewardPolicy for each participant. It then calls PlayerDataService:GrantRewardTransaction using `MatchId:UserId` as transactionId.

The source does not consume a finalized immutable MatchResultsService result and does not create durable RewardOutboxRepository envelopes. The outbox contract is still a proposal.

### 2.2 Reward grant payload is not fingerprinted

Inspected `src/server/Services/PlayerDataService.lua`.

The current reward transaction ledger stores `{Type = "Reward", AppliedAt = now}`. When the same transactionId already exists, the code checks only Type and returns the current profile. It does not compare the previously committed grant payload with the retry payload.

Consequences:
- Same MatchId/UserId with a changed RewardPolicy output can be silently treated as already applied.
- The transaction ID does not include RewardDefinitionVersion.
- The current tombstone cannot prove that the retried grant matches the originally committed grant.

Required design: GrantId = MatchId + UserId + RewardDefinitionVersion; persist a canonical payload fingerprint and applied profile revision in the profile tombstone. Same identity/same fingerprint is AlreadyApplied; same identity/different fingerprint is Conflict.

### 2.3 Disconnected participant reward remains a P0 gap

RewardService iterates the full assignment map, but PlayerDataService:GrantRewardTransaction requires an active loaded profile session. PlayerProfileSessionService releases the session on PlayerRemoving. MatchRuntimeService separately handles PlayerRemoving after match start.

The reward flow cannot rely on event listener order or the departed Player instance remaining available. Durable participant obligations must exist independently of profile-session availability. A later valid profile owner applies the envelope under the current acquisition-fenced lease.

### 2.4 Pre-start roster departure can stall readiness

Inspected `src/server/Services/MatchRuntimeService.lua`.

MatchRuntimeService waits for every UserId in the completed match record to be connected and profile-loaded. Its PlayerRemoving listener calls MatchService only after `_started` is true. If a roster member leaves after RosterCompleted but before all profiles load, the all-profiles predicate can remain false indefinitely and the runtime has no explicit pre-start roster-loss transition.

The current source therefore lacks a complete liveness policy for this interval. Do not silently shrink the roster: it is a durable transfer record and role assignment/reward eligibility depend on it.

Recommended conservative default: freeze startup and abort-to-return for the locked roster. A reduced-roster continuation is only valid after a new durable roster revision is committed and all capacity/role rules are revalidated.

### 2.5 Startup composition still incomplete

The current MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not construct/start the full role/map/objective/match/reward/result/return runtime graph. The proposed startup contract must connect consumers before MatchArrivalService starts producing admission events.

## 3. Canonical result/reward/return sequence

1. MatchService determines terminal outcome and freezes authoritative gameplay snapshots.
2. MatchResultsService builds and finalizes immutable ResultId/ResultRevision using locked roster revision, map/config/objective versions and participant outcomes.
3. RewardService calculates versioned grant payloads from that immutable result.
4. RewardOutboxRepository durably records one envelope per eligible participant.
5. Only after the obligation is durably queued may a dispatcher attempt profile application.
6. PlayerDataService applies each grant under exact Player identity, acquisition-scoped LeaseToken and per-user serialized queue; it commits GrantId + payload fingerprint + grant mutation together.
7. Outbox repository acknowledges Applied only after profile persistence confirmation.
8. ReturnToHubCoordinator performs per-player return and preserves pending grants if any.
9. Cleanup waits until unresolved obligations and transfer states are durably recoverable.

QueuedDurably does not mean Applied. A disconnected player remains in the result and outbox; no old server writes that player's profile by UserId alone.

## 4. Pre-start roster-loss state model

Proposed states:
- AwaitingRoster
- RosterFinalized
- LoadingProfiles
- RosterLossPending
- InitializingWorld
- ReadyToStart
- Starting
- Active
- Aborting
- Returning
- Closed
- RecoveryRequired

Any locked-roster departure before ReadyToStart freezes automatic startup. The coordinator records departed UserId and roster revision, then follows one explicit policy:
- Abort-to-return (recommended conservative default), or
- Commit a new durable roster revision, validate min/max player count and role rules, then initialize the reduced roster.

No silent roster mutation and no indefinite wait without an observable state.

## 5. Reward API refinements

RewardService:
- `QueueMatchRewards(immutableResult)` creates GrantId envelopes.
- `GetGrantStatus(matchId, userId, rewardDefinitionVersion)`.
- `ReconcilePendingGrants()`.

PlayerDataService:
- `ApplyDurableRewardGrant(player, grantEnvelope)`.
- The service derives UserId from the Player instance and verifies the exact active lease.
- GrantId/fingerprint tombstone and grant mutation commit in one profile UpdateAsync.
- Same GrantId/same fingerprint returns AlreadyApplied; changed fingerprint returns Conflict.
- Pending/Unavailable does not acknowledge the outbox.

RewardOutboxRepository:
- `PutGrant(envelope)`, `GetPendingGrants(userId,cursor,pageSize)`, `AcknowledgeApplied(grantId,fingerprint,profileRevision)`, `GetGrant(grantId)`, `ArchiveEligibleGrants(policyVersion)`.
- No unresolved or replayable grant is pruned.
- Profile tombstone retention must cover the maximum outbox/result replay horizon.

## 6. Current Roblox platform guidance

Roblox's DataStore player-data purchasing guide explains why requests for one key must remain ordered through retries: an older retry can overwrite a later update. Best practices recommend bounded exponential backoff with jitter, accounting for unknown write outcomes and using UpdateAsync for concurrent read-modify-write.

Sources:
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits

## 7. Later ideas

- Player-facing reward state: Earned → Saving → Applied, with honest distinctions.
- Rejoin/recovery surface for finalized results with pending rewards.
- Support incident timeline: TransferId → MatchId → ResultId → GrantId → profile revision → return state.
- Pre-start readiness panel showing missing profiles and roster-loss state without exposing private data.
- Match abort explanation and safe requeue path.
- Versioned reward simulation tool before numeric values are approved.
- Role-specific contribution rubric reviewed for fairness and anti-griefing.
- Participant recap showing meaningful contributions without hidden-role leakage.

## 8. Remaining P0/P1 queue

P0:
1. Complete LeaseToken + per-user ordered queue contract.
2. Complete durable reward outbox and tombstone replay-horizon retention.
3. Finalize MatchRecordRepository/MatchBackend sole-writer migration.
4. Finalize MatchPlace composition, pre-start roster-loss and bounded shutdown.
5. Finalize immutable result, grant and per-player return API tuples.
6. Define approved RewardPolicy and DisconnectPolicy.

P1:
1. Finish InventoryService consumer tuple alignment.
2. Finish trusted objective interaction adapter and map manifest version pinning.
3. Finish map asset content and item/resource/recipe/buildable catalogs.
4. Finish threat effect and survivor support/combat state ownership.
5. Complete client presentation/accessibility and operational analytics.

## 9. Status truth

The four vault contracts were updated with the grant fingerprint, outbox, pre-start roster-loss and immutable result requirements. No Lua source changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
