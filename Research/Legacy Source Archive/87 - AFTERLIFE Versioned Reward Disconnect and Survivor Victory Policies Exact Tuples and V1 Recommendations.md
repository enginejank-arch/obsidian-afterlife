# 87 - AFTERLIFE Versioned Reward, Disconnect and Survivor Victory Policies — Exact Tuples and V1 Recommendations

**Date:** 2026-12-26 | **Phase:** P0 design only; owner approval pending.

## 1. Recommended V1 defaults

| Policy | Recommendation | Approval |
|---|---|---|
| Reward model | Base participation + validated role-specific contribution + personal outcome; no raw damage/AFK farming | Pending |
| Pre-start abort | AbortLockedRoster; no normal win/loss or gameplay reward | Pending |
| Survivor disconnect | DisconnectedPending with bounded reconnect grace; not escaped/eliminated until terminal | Pending |
| Threat disconnect | Pause entire simulation during grace; restore same threat if verified rejoin; forfeit to survivors after expiry | Pending |
| AI threat fallback | Excluded from V1 unless separately approved | Pending |
| Survivor victory | AtLeastOneEscaped; individual outcomes remain distinct | Pending |
| Timeout | Any escape => SurvivorVictory; no escape => ThreatVictory; unresolved infrastructure => Pending | Pending |
| Draw | Infrastructure abort/invalid pre-start only; not ordinary no-escape timeout | Pending |

No numeric reward amounts, contribution weights, grace durations, match durations or caps are invented.

## 2. RewardPolicy

RewardPolicy is a pure deterministic calculator. It does not mutate participant state, profiles, match phases or outbox records.

Calculate(finalizedResult, rewardDefinitionVersion) -> status, grantEnvelopesOrNil, reason.

Statuses: Calculated, Rejected, Conflict, Pending, Unavailable.

Inputs require immutable ResultId/Revision, MatchId, locked RosterRevision, every participant outcome, match reached Active, validated server contribution snapshot, role, map/policy version and abort/forfeit/infrastructure flags.

Eligibility:
- Only locked roster participants are considered.
- No normal reward/win/loss for a match that never reached Active.
- Eligible participants receive a deterministic participation component if meaningful participation requirements are met.
- Survivor contribution: objective work, support/rescue, validated resource/crafting/shelter work and personal escape.
- Threat contribution: validated objective pressure/disruption and meaningful ability use with counterplay opportunity; not raw damage, match duration or elimination count alone.
- Disconnected participants use the same immutable contribution rules; disconnect does not erase eligibility.
- AFK/exploit rules are versioned and server-side.
- Pre-start abort has no normal reward; any no-fault consolation is an owner decision.
- Bounded components, per-match caps and anti-farm rules are required; numeric values remain owner decisions.

Each grant envelope includes GrantId (MatchId + UserId + RewardDefinitionVersion), ResultId/Revision, RosterRevision, RewardDefinitionVersion, GrantSchemaVersion, role/outcome, eligibility reason, immutable deltas, canonical PayloadFingerprint and CreatedAt. Same input/version returns the same canonical envelope; policy changes require a new version.

## 3. RewardService exact API

- CalculateRewards(finalizedResult) -> status, grantEnvelopesOrNil, reason.
- QueueMatchRewards(finalizedResult) -> QueuedDurably | AlreadyQueued | Pending | Conflict | Unavailable, batchSnapshotOrNil, reason.
- GetGrantStatus(matchId, userId, rewardDefinitionVersion) -> status, grantSnapshotOrNil, reason.
- ReconcilePendingGrants() -> status, summaryOrNil, reason.
- GetRewardSummary(matchId) -> status, summaryOrNil, reason.

QueuedDurably means every eligible participant grant is durably stored, not that every profile balance has been updated. Partial outbox writes return Pending with stable completed/pending GrantIds. Retries reuse the same IDs. Outbox acknowledgement follows profile-side delta + GrantId/fingerprint tombstone under the current lease. A failed acknowledgement replays as AlreadyApplied. No UserId-only profile write bypass is allowed.

## 4. DisconnectPolicy

Evaluate(snapshot, disconnectEvent, policyVersion) -> action, participantState, matchState, graceDeadlineOrNil, reason.

Actions: MarkDisconnectedPending, PauseMatch, ContinueMatch, RejoinAccepted, MarkDisconnectedTerminal, ThreatForfeit, AbortPreStart, RecoveryPending, RejectStaleEvent.

Survivor disconnect:
1. Mark DisconnectedPending with MatchId, participant revision and grace deadline.
2. Do not mark Escaped or Eliminated.
3. Other survivors continue; disconnected participant cannot act.
4. Verified rejoin before expiry requires fresh profile lease and server-authoritative state restoration.
5. Grace expiry becomes DisconnectedTerminal and removes player from active survivor count.
6. Escaped/Eliminated players cannot rejoin active play.

Threat disconnect:
1. Mark ThreatDisconnectedPending.
2. Pause the entire simulation: match clock, objective timers/progress, hazard scheduling and all player actions. Survivors must not progress while threat is absent.
3. If verified threat rejoin occurs before expiry, restore same role and canonical combat/cooldown state with fresh profile lease.
4. If grace expires, resolve SurvivorVictory by forfeit; no AI replacement in V1.

Pre-start departure follows AbortLockedRoster from Research/86. Infrastructure failure is RecoveryPending, not player disconnect, elimination or threat forfeit. Confirmed unrecoverable infrastructure abort may produce AbortedNoContest with no competitive win/loss.

## 5. Reconnect prerequisite

Current MatchArrivalService accepts lobby-origin transfer data and rejects same-MatchPlace rejoin. A dedicated MatchReconnectCoordinator or reconnect admission path is required before grace-based reconnect can work.

Required: server-generated reconnect ticket bound to MatchId, UserId, ReservedServerId, grace expiry and participant revision; verify PlaceId, PrivateServerId, roster, match state and ticket; reacquire profile with fresh LeaseToken; restore server-authoritative state; make ticket single-use/idempotent; reject terminal Escaped/Eliminated/DisconnectedTerminal states.

If reconnect is not implemented for V1, replace grace policy with an explicit terminal-disconnect policy. Do not claim reconnect works today.

## 6. SurvivorVictoryPolicy

Evaluate(snapshot, policyVersion) -> decision, reason, policyVersion.

Decisions: Continue, SurvivorVictory, ThreatVictory, Pending, AbortedNoContest.

Recommended rule: AtLeastOneEscaped.
- One or more survivors individually recorded Escaped by EscapeCoordinator -> SurvivorVictory.
- Other participants retain their individual ActiveAtEnd, DownedAtEnd, Eliminated or DisconnectedTerminal outcomes; team victory does not rewrite them.
- If nobody escaped and all participants are terminal, ThreatVictory.
- If nobody escaped at extraction deadline, ThreatVictory.
- Threat forfeit after approved grace => SurvivorVictory, without falsely marking every survivor Escaped.
- Pending reconnect or infrastructure recovery blocks finalization.
- Pre-start abort/confirmed infrastructure abort => AbortedNoContest, not normal Draw/win/loss.

The first escape satisfies the team success condition but does not immediately rewrite other participant outcomes. Continue extraction while active survivors remain and time remains. Finalize when remaining participants are terminal, deadline resolves or threat forfeit occurs.

Snapshot includes MatchId, phase, result candidate revision, roster revision, extraction readiness/deadline, participant states by UserId, escaped/active/downed/eliminated/disconnected-pending/disconnected-terminal sets, threat state, infrastructure flags and policy version. Policy is pure and deterministic.

## 7. Canonical ownership

- CombatService: health, damage, downed/revive and effects.
- SurvivorStateService: canonical participant state/revision.
- ObjectiveService: objective graph and extraction readiness only.
- EscapeCoordinator: trusted individual extraction interaction.
- DisconnectPolicy: pure disconnect transition recommendation.
- SurvivorVictoryPolicy: pure winner decision from canonical snapshot.
- MatchService: phase/final outcome authority.
- MatchResultsService: immutable result finalization.
- RewardPolicy: pure grant calculation.
- RewardService/RewardOutboxRepository: durable obligations/delivery.
- ReturnToHubCoordinator: per-player durable return.

## 8. Owner decisions

RewardDefinitionVersion and numeric values/weights/caps; meaningful participation and AFK/anti-farm rules; pre-start consolation; survivor/threat grace durations; reconnect inclusion; threat simulation pause; AI fallback; victory threshold; extraction deadline; infrastructure no-contest behavior; retention and support correction.

## 9. Acceptance criteria (not executed)

- Reward calculation is deterministic for immutable result + version.
- Every eligible locked-roster participant has a grant or explicit ineligible reason.
- Disconnected eligible participant is not silently skipped.
- QueuedDurably differs from Applied.
- Same GrantId/fingerprint is idempotent; changed fingerprint is Conflict.
- Survivor disconnect is not automatic elimination.
- Threat disconnect pauses the whole simulation.
- Rejoin requires fresh lease and server-verified ticket.
- Infrastructure failure is not a player forfeit.
- AtLeastOneEscaped derives from individual escape records, not objective completion.
- Team result never overwrites individual outcome.
- Pending recovery blocks finalization.

## 10. Status

- [x] Research/68 reconciled to current source.
- [x] Exact policy tuples and provisional defaults specified.
- [x] Disconnected reward eligibility and reconnect prerequisite documented.
- [x] AtLeastOneEscaped team result and individual outcomes clarified.
- [ ] Owner approval.
- [ ] API contract reconciliation.
- [ ] Reconnect contract approval.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.

No implementation or tests occurred.
