# AFTERLIFE — Role Assignment and History Static Review

Review date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`.
Vault: `enginejank-arch/obsidian-afterlife`, branch `research/phase-1-foundation`.
Method: GitHub-only static inspection. No testing, implementation, runtime execution, Studio use, publishing, or deployment.

## Executive state

RoleService and RoleHistoryStore are source-authored and contain a stronger-than-local fairness design: deterministic priority ranking, random selection among equal-priority candidates, per-user version checks, and a durable per-match pending/committed selection record. The system is not wired into the reviewed MatchPlace bootstrap and remains operationally unverified.

The design uses a two-record protocol rather than a single atomic transaction across the per-match selection key and per-user history key. This is a reasonable DataStore constraint, but recovery and idempotency retention need clearer contracts.

## Source reviewed

- `src/server/Services/RoleService.lua`
- `src/server/Services/RoleHistoryStore.lua`
- `src/server/Services/MatchService.lua`
- `src/match/MatchPlaceBootstrap.server.lua`

## Positive architecture already present

- Exactly one threat is assigned for the supported map roles.
- Candidate roster is validated and deduplicated server-side.
- Candidate IDs are sorted before ranking/selection.
- Never-threatened candidates receive priority.
- Older LastThreatAt and WaitingSince values improve priority.
- Random selection is used among equal-priority candidates.
- Per-user history updates use UpdateAsync and a version compare.
- A per-match selection record reserves a candidate before updating per-user history.
- LastThreatMatchId makes per-user history increments idempotent for the same MatchId.
- Assignment maps are committed in memory only after durable fairness selection succeeds.
- The map-specific role is DisasterController or Warden.

## ROLE-001 — Selection reservation and per-user history are a multi-key recovery protocol

Source: `RoleHistoryStore:CommitSelection`.

The flow:
1. Claims `M_<MatchId>` as Pending with selected UserId.
2. Updates `U_<UserId>` using expected Version.
3. If the user record already has LastThreatMatchId == MatchId, treats the history increment as already applied.
4. Marks the match selection Committed.
5. On version conflict, attempts to mark the match claim Retryable.

These writes cannot be one atomic cross-key transaction. The protocol therefore relies on retries and state transitions.

Required design details:
- Document every crash point and the expected next caller/recovery action.
- Define how a Pending claim is discovered and reconciled if no later AssignRoles call occurs.
- Define whether the match coordinator owns role-selection recovery or the match runtime does.
- Keep the per-user LastThreatMatchId evidence until no retry for that match can occur.
- Do not delete match-selection evidence before the match identity is permanently closed to role assignment.

This is a recovery-design gap, not proof that the current happy path fails.

## ROLE-002 — FinalizeMatch removes the durable idempotency reservation

Source: `RoleHistoryStore:ClearMatchSelection`, called by `RoleService:FinalizeMatch`.

Finalization uses RemoveAsync on `M_<MatchId>`. Once removed, the store no longer has a durable record proving which UserId was selected for that MatchId or that the selection was finalized. The per-user history still contains LastThreatMatchId, but the match-key reservation is gone.

Risk to resolve:
- A duplicate role-assignment attempt with the same MatchId after cleanup could create a new match selection because the match key is absent.
- Local RoleService assignment guards are in-memory and disappear after process restart.
- The broader match lifecycle may prevent such a call, but that invariant is not encoded in RoleHistoryStore itself.

Design correction:
- Prefer a durable terminal state such as Finalized/Expired with a bounded retention/compaction policy rather than immediate RemoveAsync, if duplicate assignment after recovery must be prevented.
- Or prove in the MatchService/MatchBackend contract that a finalized MatchId can never be passed to AssignRoles again and that this guarantee survives process restart.
- Preserve an explicit owner-approved retention policy.

## ROLE-003 — Pending claim recovery is caller-driven, not independently reconciled

Source: `RoleService:_selectThreat`, `RoleHistoryStore:GetMatchSelection`.

A Pending/Committed match selection is inspected when AssignRoles runs again. There is no standalone queue or enumeration of pending match keys in RoleHistoryStore. If the process stops after writing Pending and no later caller retries the same MatchId, the pending claim can remain indefinitely.

Design correction:
- Reconcile pending role selection from the authoritative match record when that match is resumed.
- Define an age/terminal policy for orphaned Pending claims.
- Do not choose a different candidate until the original claim is conclusively Retryable or terminal.
- Keep recovery keyed by MatchId and idempotent.

## ROLE-004 — Role history finalization is part of best-effort match cleanup

MatchService cleanup currently invokes role-history finalization through a best-effort cleanup path. The earlier static review found that cleanup can mark itself complete even if a durable cleanup operation fails. This means the match lifecycle must not assume the match-key selection record was removed merely because local cleanup returned.

Required:
- Distinguish role assignment in-memory cleanup from durable selection finalization.
- Retain a retryable durable finalization intent.
- Use an explicit terminal marker/retention strategy that prevents duplicate role assignment.
- Report pending durable cleanup in structured, non-sensitive diagnostics.

## Role selection product assumptions still open

- Fairness weighting is implemented as a priority ordering, but product has not approved exact weighting semantics.
- The source uses historical count, last assignment time, and lobby join time; the relative priority order should be confirmed against the intended fairness promise.
- Rejoin/disconnect eligibility affects which players enter the candidate set and depends on the unresolved DisconnectPolicy.
- AI threat fallback remains unresolved and would change the candidate pool/assignment contract.

## No-testing / no-implementation boundary

This is a static review and design note only. No source code was changed. No tests, simulations, Studio sessions, deployment, or publishing occurred.
