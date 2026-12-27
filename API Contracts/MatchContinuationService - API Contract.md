# Ruined Season — MatchContinuationService API Contract

**System:** Post-match group continuity and rematch queue  
**Version:** 1.0  
**Status:** Proposed contract; runtime service not yet authored  
**Authority:** OD-068 and [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]]

## Responsibility

MatchContinuationService records each participant's post-match choice and creates new continuation cohorts/queue tickets after immutable result finalization. It does not mutate the original result, reward plan or original match roster.

## Participant choices

- RematchTogether
- ContinueWithNewPlayers
- JoinCombinedQueue
- ReturnToPublicLobby
- LeaveExperience

Each choice is recorded per UserId with a monotonically increasing DecisionRevision and is independently cancellable until the new roster lock.

## Cohort rules

- Only explicit opt-ins are eligible.
- Existing premade parties remain atomic. A party continues as a unit only when all members opt in; partial opt-in requires explicit consent from opted-in member(s) to leave the party unit; otherwise the party does not continue as a partial group. Never silently dissolve/split a party.
- A continuation cohort is not itself a premade Party; it may contain multiple intact parties plus solo players.
- New match rosters must contain exactly one Threat Controller and 1–11 Survivors.
- Premade parties are Survivor-only; the Threat Controller is selected from an eligible solo candidate.
- Previous Threat roles are not inherited. Every new match has fresh role assignment.
- A 5-player opted-in cohort and a 3-player opted-in cohort may combine as eight Survivors, then be matched with one eligible solo Threat Controller.
- Each new match receives a new MatchId and independently finalized result/reward/return aggregate.
- One participant's opt-out, return failure or disconnect does not block other participants' independent choices.

## Required operations

- RecordChoice(matchId, userId, choice, expectedDecisionRevision)
- GetChoices(matchId, authorizedUserId)
- BuildContinuationCohorts(matchId, finalizedResultId)
- QueueContinuationCohort(cohortId, expectedRevision)
- CancelContinuation(userId, cohortId, expectedRevision)
- ConfirmNewMatchPlacement(cohortId, newMatchId, placementId)
- ReconcileContinuation(cohortId, operationId)

## Ordering and durability

1. Finalize immutable Result and RewardPlan and durable per-player GrantDeliveryLedger/ReturnLedger obligations.
2. Present post-match choices.
3. Persist each choice independently.
4. Construct cohorts only from explicit opt-ins and intact parties.
5. Atomically claim a complete valid new roster and perform fresh role assignment.
6. Preserve original result/reward/return obligations while the new match starts under a new MatchId.

Continuation must never delay or invalidate original result finalization or reward delivery. The existing MatchResultsRepository remains the sole owner of result/reward/return records.

## Verification

Test all choice permutations, partial-party opt-in, 5+3 cohort combination, fresh Threat assignment, no old MatchId reuse, cancel before lock, duplicate choice events, one player's return failure and independent continuation for remaining players.

No runtime implementation or verification is implied by this contract.
