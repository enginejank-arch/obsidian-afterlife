# AFTERLIFE — RoleHistoryStore API Contract

Status: Required dependency; implementation pending.

## Purpose

RoleHistoryStore provides cross-server fair threat rotation. It is not sufficient to keep role history only in a MatchPlace process because each match uses a separate reserved server.

## Required API

- GetSnapshot(candidateUserIds) -> snapshot, reason
- GetMatchSelection(matchId) -> existing selection or nil, reason
- CommitSelection(expectedVersion, selectedUserId, matchId, assignedAt) -> success, committedUserId, reason
- GetHistory(userId) -> safe history copy, reason

The snapshot contains:
- Version: concurrency token for the current global selection state.
- Histories: keyed by string UserId.
- ThreatCount.
- LastThreatAt.
- WaitingSince.

CommitSelection must be an atomic per-user compare-and-commit operation. If another match server commits a role selection for the same candidate after the snapshot was read, return VersionConflict without applying the stale selection.

A separate per-match selection record makes the chosen threat idempotent across server restarts. A pending selection must be resumed for the same UserId; a committed selection must always return the same UserId. A per-user version conflict marks the match selection Retryable so the role selector can choose again. The same MatchId must never commit two different threat users.

## Fairness order

1. Never-threat players first.
2. Among equivalent first-priority candidates, longest time since last threat assignment.
3. Among remaining equivalents, longest waiting time.
4. Server-side random tie-break among candidates with identical priority.

Exactly one selected UserId is committed per matchId. Repeated commits for the same matchId must be idempotent.

## Persistence requirements

- Long-term history must survive MatchPlace server shutdown.
- Concurrent match servers must not select the same player based on stale history without conflict detection.
- The store must define atomicity, retention, recovery, and DataStore throttling behavior.
- Use UpdateAsync when writes depend on existing state or can be concurrent.
- Per-key writes must be serialized and retries must not reorder old state over newer state.

Official Roblox source:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/data-stores/best-practices.md

## Current status

Implemented in src/server/Services/RoleHistoryStore.lua using DataStore UpdateAsync compare-and-commit per UserId and an idempotent per-MatchId selection record. RoleService consumes per-user versions and resumes a pending/committed MatchId selection. The store is not yet wired into MatchPlace bootstrap or MatchService.


## Reconciliation ownership addendum — static review 2026-12-26

RoleHistoryStore uses a match-scoped Pending/Committed record and per-user versioned history. The vault must separately define the owner and recovery process for unresolved Pending/Committed records after process restart, including stale-claim disposition, duplicate AssignRoles calls after finalization, and operator escalation when durable state cannot be reconciled. MatchService shutdown intentionally preserves active-match selection; Closed-phase finalization is a separate operation and must not be treated as equivalent to successful cleanup. See `04 - Research/20 - Match Outcome and Cleanup Integrity Static Review.md` and `17 - Role Assignment and History Static Review.md`.

No source changes or tests were performed.
