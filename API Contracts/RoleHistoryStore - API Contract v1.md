# AFTERLIFE — RoleHistoryStore API Contract v1

Status: Existing source implements a two-key role-selection saga; this contract records required design extensions. No implementation is included.

## Current public operations
- `GetSnapshot(candidateUserIds)`
- `GetMatchSelection(matchId)`
- `CommitSelection(expectedVersion, selectedUserId, matchId, assignedAt)`
- `GetHistory(userId)`
- `ClearMatchSelection(matchId)`
- `Destroy()`

## Ownership model
- Per-user key: `U_<UserId>`, containing fairness history and Version.
- Per-match key: `M_<MatchId>`, reserving the selected candidate and saga state.
- DataStore cannot atomically commit both keys; correctness depends on a recoverable two-key saga.

## Required invariants
1. One MatchId has at most one selected UserId for its entire lifetime.
2. A committed/finalized MatchId cannot be reassigned after process restart.
3. Per-user history increments at most once for the active MatchId claim.
4. Every Pending/Retryable/Committed transition is owned by a unique ClaimToken and monotonic ClaimGeneration.
5. Stale workers cannot mutate or finalize successor claims, even if they use the same UserId.
6. Pending claims are independently discoverable and reconciled against authoritative match state.
7. Finalization preserves a terminal marker; immediate RemoveAsync is not sufficient as the only uniqueness proof.
8. Malformed/unknown-version records fail closed into a visible repair path; they are not silently normalized to zero fairness history.
9. Every yielding operation rechecks service generation and claim ownership before another write or success return.

## Proposed match record
SchemaVersion, MatchId, State, SelectedUserId, ClaimToken, ClaimGeneration, CreatedAt, UpdatedAt, UserHistoryApplied, HistoryVersionBefore/After, CommittedAt, FinalizedAt, RetainUntil, LastFailureCode.

## Proposed state values
Pending, Retryable, Committed, Finalized, Expired.

## Recovery
A durable owner must enumerate or otherwise discover Pending claims. Age alone does not prove a worker stopped. A successor may claim only through a token-fenced compare-and-swap transition that advances generation. Per-user LastThreatMatchId is not a substitute for durable terminal MatchId uniqueness.

## Shutdown
Destroy invalidates local operation generations. In-flight DataStore calls may already commit; post-yield continuations must revalidate before initiating another write. Report unresolved durable state as pending reconciliation.

## Owner decisions
- Terminal selection retention/compaction interval.
- Authoritative recovery owner and pending-index strategy.
- Corrupt-record quarantine and repair policy.
- Exact fairness priority weights and any AI-threat fallback policy.

See `04 - Research/41 - Role-History Saga Ownership, Recovery, and Retention Design.md`.
