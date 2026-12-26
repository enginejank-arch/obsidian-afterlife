# AFTERLIFE — Match Outcome and Cleanup Integrity Static Review

Audit date: 2026-12-26
Source: enginejank-arch/Afterlife, main at 5f756b938e37bebaab95fc9e590323c38f7ff552.
Method: GitHub-only static source/contract reconciliation.
Execution boundary: no tests, Studio, runtime simulation, playtesting, deployment, or source implementation.

## Scope
- src/server/Services/MatchService.lua
- src/server/Services/RewardService.lua
- src/server/Services/RoleService.lua
- src/server/Services/RoleHistoryStore.lua
- API Contracts/MatchService - API Contract v1.1.md
- API Contracts/RoleService - API Contract v1.1.md
- Release Gates/V1 Operational and Monetization Gate.md

## Findings

### MATCH-001 — Disconnect is marked processed before policy/outcome succeeds
Evidence: HandlePlayerRemoving sets DisconnectedUserIds[userId] = true before invoking DisconnectPolicy for a Threat. If the policy throws or returns an invalid outcome, the method returns ThreatDisconnectPolicyFailed. A subsequent call for that UserId exits immediately because the user is already marked disconnected. For Survivors, the marker and ActiveSurvivorCount decrement occur before EvaluateMatchOutcome; if outcome evaluation fails, a repeated call is also treated as already processed.
Impact: A transient policy/outcome failure can permanently suppress retry of the disconnect consequence for the lifetime of the match. The Threat case can leave the match without a policy-selected outcome; the Survivor case can leave outcome evaluation incomplete after the count was decremented.
Design: Separate disconnect observation from successful consequence commitment. Track explicit states such as Observed, Resolving, Applied, and FailedRetryable per UserId. Make the transition idempotent, and permit retry of FailedRetryable without decrementing survivor count twice. Persist or otherwise preserve the authoritative disconnect consequence if the process can restart mid-resolution. Keep the exact threat-disconnect outcome owner-approved.
Status: Static source finding; no code changed.

### MATCH-002 — Cleanup marks itself complete before confirming cleanup operations
Evidence: _cleanupMatch sets _cleaned = true before invoking ClearObjectives, ClearAssignments, FinalizeMatch, and DestroyMap. Each call is wrapped in pcall and its success/result is discarded. If RoleService:FinalizeMatch or another cleanup operation fails, later _cleanupMatch calls return early because _cleaned is already true.
Impact: A transient cleanup failure can be permanently hidden by the local _cleaned flag. In particular, durable RoleHistoryStore match-selection finalization can remain pending while MatchService reports cleanup complete and no retry is possible through this path.
Design: Track cleanup per subsystem with explicit Pending/Succeeded/RetryableFailure states. Only mark the whole cleanup terminal when all required steps reach their defined terminal state. Separate best-effort in-memory teardown from durable finalization, and expose unresolved cleanup to a durable/operator recovery queue. Preserve active-match selection on shutdown as the current Destroy comment intends; do not conflate shutdown preservation with successful Closed-phase finalization.
Status: Static source finding; no code changed.

### CONTRACT-001 — Legacy API contracts remain in the vault beside newer source-reconciled versions
Evidence: The vault contains MatchService v1.1 and a separate unversioned MatchService contract whose status says implementation pending and whose API/dependencies/phase flow differ. It also contains RoleService v1.1 and a separate unversioned RoleService contract whose status says source absent and whose persistence/fairness model conflicts with current RoleHistoryStore source. The Research Index does not yet make the legacy/superseded status obvious.
Impact: Readers may use stale contracts as current requirements, reintroducing obsolete assumptions or misreporting source status. The stale contracts also contain testing checklists, which conflict with the owner's current no-testing rule if treated as active workflow instructions.
Design: Preserve historical artifacts but label them Superseded/Archive and link to the canonical current contract. Canonical contracts should state the no-testing boundary and current source/integration/operational status. Do not delete historical material without explicit approval.
Status: Vault documentation drift.

## Confirmed positive behavior
- MatchService locks one pending outcome while reward settlement retries and does not enter Results until RewardService acknowledges success.
- MatchService timer callbacks use phase generation and MatchId guards to suppress stale phase transitions.
- RoleService refuses an in-memory fairness fallback when persistent role history is unavailable.
- RoleHistoryStore uses a per-match Pending/Committed record plus per-user versioned history to make selection retries idempotent across its documented crash points.
- MatchService.Destroy intentionally preserves the durable role-selection record for an interrupted active match rather than falsely finalizing it.

## Required design updates
1. MatchService contract: define retryable disconnect consequence state and idempotent survivor decrement.
2. MatchService contract: define subsystem-level cleanup state and durable finalization recovery.
3. RoleHistoryStore contract: define how unresolved Pending/Committed match selections are reconciled after process restart and who owns terminal disposition.
4. Contract index: distinguish canonical source-reconciled contracts from historical/superseded drafts.
5. No-testing constraint: historical test checklists are archival text only and must not be interpreted as permission or a work instruction.

## Explicit non-claims
- No tests, Studio, runtime simulations, or human playtests were run.
- No game source code was changed.
- No new gameplay behavior was implemented.
- No deployment or publishing occurred.
- V1 is not complete, operationally verified, or monetized.