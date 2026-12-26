# AFTERLIFE — RoleHistoryStore API Contract

Status: Required dependency; implementation pending.

## Purpose

RoleHistoryStore provides cross-server fair threat rotation. It is not sufficient to keep role history only in a MatchPlace process because each match uses a separate reserved server.

## Required API

- GetSnapshot(candidateUserIds) -> snapshot, reason
- CommitSelection(expectedVersion, selectedUserId, matchId, assignedAt) -> success, reason
- GetHistory(userId) -> safe history copy, reason

The snapshot contains:
- Version: concurrency token for the current global selection state.
- Histories: keyed by string UserId.
- ThreatCount.
- LastThreatAt.
- WaitingSince.

CommitSelection must be an atomic compare-and-commit operation. If another match server commits a role selection after the snapshot was read, return VersionConflict without applying the stale selection.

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

RoleService requires an injected HistoryStore implementing this contract. No fake in-memory fallback is enabled in production code. RoleService cannot be wired into the MatchPlace bootstrap until the atomic store exists.
