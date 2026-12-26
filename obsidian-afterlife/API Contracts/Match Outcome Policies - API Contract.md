# AFTERLIFE Match Outcome Policies — API Contract

**Date:** 2026-12-26 | **Status:** Proposed versioned interfaces; owner approval pending.

## RewardPolicy
Calculate(finalizedResult, rewardDefinitionVersion) -> status, grantEnvelopesOrNil, reason.
Statuses: Calculated, Rejected, Conflict, Pending, Unavailable.
Use immutable ResultId/Revision and locked roster. Only matches reaching Active receive ordinary rewards. Calculate base participation + validated role-specific contribution + individual outcome. Disconnected participants use the same immutable rules. Pre-start abort gets no ordinary reward/win/loss; consolation is an owner decision. GrantId = MatchId + UserId + RewardDefinitionVersion; envelope carries canonical fingerprint and immutable deltas.

## DisconnectPolicy
Evaluate(snapshot, disconnectEvent, policyVersion) -> action, participantState, matchState, graceDeadlineOrNil, reason.
Actions: MarkDisconnectedPending, PauseMatch, ContinueMatch, RejoinAccepted, MarkDisconnectedTerminal, ThreatForfeit, AbortPreStart, RecoveryPending, RejectStaleEvent.
Survivor disconnect is DisconnectedPending, not escaped/eliminated; verified rejoin requires dedicated MatchReconnect admission and fresh profile lease; expiry becomes DisconnectedTerminal. Threat disconnect pauses the entire simulation; verified rejoin restores canonical state; expiry is SurvivorVictory by forfeit. No AI replacement in V1 unless approved. Infrastructure failure is RecoveryPending, never a player forfeit.

## SurvivorVictoryPolicy
Evaluate(snapshot, policyVersion) -> decision, reason, policyVersion.
Decisions: Continue, SurvivorVictory, ThreatVictory, Pending, AbortedNoContest.
Recommended V1: AtLeastOneEscaped. One or more individually escaped survivors produce team SurvivorVictory; other participants keep individual outcomes. Continue extraction while active survivors remain; finalize at terminal roster/deadline/forfeit. No escape at terminal deadline = ThreatVictory. Infrastructure abort = AbortedNoContest. Pending disconnect/recovery blocks finalization.

## Canonical snapshot
MatchId, phase, roster revision, result candidate revision, extraction readiness/deadline, participant states by UserId, escaped/active/downed/eliminated/disconnected-pending/disconnected-terminal sets, threat state, infrastructure recovery flags and policy version.

## Approval gates
Reward values/weights/caps; meaningful participation and AFK policy; consolation; survivor/threat grace durations; reconnect; threat pause; AI fallback; victory threshold; extraction deadline; infrastructure no-contest; retention/support correction.

No implementation or testing occurred.
