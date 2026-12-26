# AFTERLIFE — P0-B Role History Persistence Ownership Reconciliation

**Date:** 26 December 2026  
**Status:** Static source/contract reconciliation; proposed, owner approval pending  
**Source baseline:** RoleService.lua, RoleHistoryStore.lua, PlayerDataService.lua and MatchPlaceBootstrap on main  
**Execution boundary:** Vault-only design/documentation. No source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current source truth

Current RoleService requires dependencies.HistoryStore. It does not depend on PlayerDataService for persistent role history.

Current RoleHistoryStore:
- opens a dedicated DataStore named AFTERLIFE_RoleHistory_v1;
- uses U_<UserId> for per-user fairness history;
- uses M_<MatchId> for per-match selection claim/commit;
- stores Version, ThreatCount, LastThreatAt, LastThreatMatchId and WaitingSince per user;
- uses UpdateAsync compare-and-commit for the per-match claim and per-user version;
- retries reads/writes up to three times with fixed waits;
- RoleService retries version/selection conflicts up to five passes;
- RoleService ranks NeverThreat, oldest LastThreatAt and longest WaitingSince, then random tie-breaks;
- RoleService commits in-memory assignments only after persistent selection succeeds;
- RoleService.FinalizeMatch calls RoleHistoryStore.ClearMatchSelection, which currently RemoveAsyncs the M_<MatchId> record.

PlayerDataService does not currently own this fairness store. RoleHistoryStore is a distinct persistent domain.

## 2. Contract discrepancy

The Vault RoleService contract previously listed PlayerDataService as its dependency and described PlayerDataService as the long-term role-history owner. This does not match current source.

Correction:
- RoleService depends on RoleHistoryStore, not PlayerDataService, for threat fairness history.
- PlayerDataService remains the sole owner of general profile fields, currency, entitlements, purchase receipts and durable match reward profile grants.
- RoleHistoryStore remains the sole owner of dedicated threat fairness records.
- Do not merge RoleHistoryStore into PlayerDataService without an explicit schema migration, owner approval and cross-server fairness/recovery analysis.

A new [[../API Contracts/RoleHistoryStore - API Contract]] records the committed source API and storage model. The RoleService contract has been corrected to require HistoryStore.

## 3. Two-key compare-and-commit protocol

Current CommitSelection is a replay-safe two-key protocol, not a cross-key atomic transaction:
1. Claim M_<MatchId> as Pending for selected UserId, or resume same selection.
2. Update U_<UserId> only if Version equals expectedVersion; if LastThreatMatchId already equals MatchId, do not increment again.
3. Increment Version/ThreatCount and update LastThreatAt/LastThreatMatchId/WaitingSince once.
4. Mark M_<MatchId> Committed.
5. If user history commits but M_ finalization is uncertain, retry same MatchId/selected UserId; U_ record proves the per-user increment already occurred.

If expected user Version conflicts, the source attempts to mark M_ Retryable and RoleService reranks/retries. If the store is unavailable or commit outcome uncertain, role assignment fails/retries; it does not fall back to random untracked selection.

## 4. Relationship to PlayerDataService profile queue

The P0-B per-UserId PlayerDataService FIFO queue applies to profile data, receipts, rewards and profile lease ownership. It does not automatically govern RoleHistoryStore because role fairness history is a separate store and does not require a loaded profile session.

RoleHistoryStore still needs its own operational policy for:
- retry/backoff and request budget;
- per-user read concurrency;
- MatchId tombstone retention;
- schema version/migration;
- failure handling and observability.

Its UpdateAsync compare-and-commit semantics must remain intact if a local queue or new wrapper is introduced.

## 5. Cleanup/tombstone concern

RoleService.FinalizeMatch currently calls ClearMatchSelection, which deletes M_<MatchId>. If a duplicate AssignRoles call or recovery path reuses the same MatchId after cleanup, the store may permit a new selection and increment the selected user's history again.

Proposed alternatives:
- retain a terminal Committed/Archived M_<MatchId> tombstone for an approved replay horizon;
- or prove MatchId uniqueness and that no post-finalization path can ever re-run AssignRoles for that ID.

Do not select a retention duration or remove the existing cleanup without owner approval.

## 6. MatchPlace composition

MatchPlaceBootstrap must construct one RoleHistoryStore and inject the same instance into one RoleService. It must start/initialize the fairness store before MatchRuntimeService can finalize roles. No second RoleHistoryStore may be created inside RoleService or MatchService.

RoleHistoryStore is not part of PlayerProfileSessionService's release path. It must be destroyed only as a service resource; durable history is retained according to its own approved retention policy.

## 7. Owner decisions

- Confirm dedicated RoleHistoryStore remains separate from PlayerDataService.
- Approve fairness ranking/tie-break policy.
- Approve whether M_<MatchId> tombstones are retained or removed after match completion.
- Approve retention/archive horizon and DataStore schema migration.
- Approve retry/backoff/request budgets and support diagnostics.

## 8. Status

- [x] Current RoleService/RoleHistoryStore source statically inspected.
- [x] PlayerDataService role-history assumption corrected.
- [x] Dedicated store/key/record model documented.
- [x] Two-key compare-and-commit and replay semantics documented.
- [x] MatchId tombstone cleanup risk recorded.
- [x] RoleService API contract corrected and RoleHistoryStore API contract created.
- [ ] Owner approval of store ownership/fairness/retention.
- [ ] MatchPlaceBootstrap/MatchRuntimeService dependency order approved.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No source files or tests were changed.
