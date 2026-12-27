# Ruined Season — RoleHistoryStore API Contract

**Version:** 1.0  
**Status:** Population scope approved under OD-060/064; fairness ranking, tie-break and tombstone retention parameters remain unspecified; implementation and MatchPlace integration pending  
**System:** Cross-Server Threat Role Fairness / Compare-and-Commit History  
**Execution boundary:** Contract/design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose and persistence boundary

RoleHistoryStore owns the dedicated persistent fairness history used by RoleService to select the player-controlled threat. It is a separate domain store, not a field in PlayerDataService profile data.

Current source uses DataStore AFTERLIFE_RoleHistory_v1:
- per-user record key U_<UserId>;
- per-match selection key M_<MatchId>.

PlayerDataService remains the sole writer of player profile data. RoleHistoryStore is the sole writer of role fairness records. Do not create a second writer or silently move role history into PlayerDataService without an approved migration.

## 2. Ownership

RoleHistoryStore owns:
- per-user threat count/version/last assignment/waiting timestamp;
- per-match selection claim and commit state;
- compare-and-commit version check;
- role history read and snapshot;
- per-match selection cleanup/archive.

RoleService owns the fairness ranking algorithm and in-memory per-match role assignment. It delegates persistent fairness selection to RoleHistoryStore.

MatchService owns match phase/outcome; MatchRuntimeService owns composition. PlayerDataService owns profile data only. RoleHistoryStore does not store currency, cosmetics, receipts, rewards or general profile fields.

## 3. Record schemas

### Per-user key U_<UserId>
- Version;
- ThreatCount;
- LastThreatAt;
- LastThreatMatchId;
- WaitingSince.

Version increments exactly once when a new MatchId is committed to this user. If LastThreatMatchId already equals the same MatchId, retry returns the original history without incrementing again.

### Per-match key M_<MatchId>
- UserId;
- State: Pending, Retryable or Committed;
- CreatedAt;
- CommittedAt when complete.

This record prevents two servers from committing different threat selections for the same MatchId.

Exact retention/archive horizon and key namespace migration require owner approval.

## 4. Constructor

RoleHistoryStore.new(dependencies)

Required:
- DataStoreService;
- Clock.

Current source defaults Clock to os.time and directly opens AFTERLIFE_RoleHistory_v1. Future configuration may make store name/scope injectable, but production changes require migration approval.

## 5. Public API and exact current tuples

### GetSnapshot(candidateUserIds)
- snapshot, nil
- nil, InvalidCandidates
- nil, RoleHistoryUnavailable
- nil, StoreUnavailable

Returns Version and Histories keyed by string UserId. Candidate IDs must be positive, unique integer UserIds. Current source reads candidates sequentially with up to three GetAsync attempts and fixed waits.

### GetMatchSelection(matchId)
- selectionOrNil, nil
- nil, InvalidMatchId
- nil, RoleHistoryUnavailable
- nil, StoreUnavailable

Returns safe UserId/State only.

### CommitSelection(expectedVersion, selectedUserId, matchId, assignedAt)
- true, selectedUserId, nil
- false, nil, InvalidSelection
- false, nil, PersistencePending
- false, nil, MatchSelectionConflict
- false, nil, VersionConflict
- false, nil, StoreUnavailable

Protocol:
1. Claim M_<MatchId> through UpdateAsync if absent or Retryable.
2. If same selected UserId is already Pending/Committed, resume idempotently.
3. Update U_<UserId> through UpdateAsync only if Version matches expectedVersion, unless LastThreatMatchId already equals MatchId.
4. Increment Version/ThreatCount and set LastThreatAt/LastThreatMatchId/WaitingSince once.
5. Mark M_<MatchId> Committed.
6. If user history commits but match record finalization is uncertain, retry same MatchId/selected UserId; U_ record prevents double increment.

Current source retries up to three times with fixed waits. RoleService retries selection/version conflicts up to five passes.

### GetHistory(userId)
- history, nil
- nil, InvalidUserId
- nil, RoleHistoryUnavailable
- nil, StoreUnavailable

### ClearMatchSelection(matchId)

Removes or terminalizes the per-match selection record according to the approved tombstone-retention policy. Current source uses RemoveAsync; the P2 replay/tombstone risk is documented in the source crosswalk.

### Destroy()
- true, nil
- false, InvalidMatchId
- false, PersistencePending
- false, StoreUnavailable

Current source RemoveAsync deletes M_<MatchId>. This is a cleanup behavior with an idempotency/retention consequence; see section 8.

### Destroy()
Marks the store wrapper unavailable. It does not erase per-user history.

## 6. RoleService integration

RoleService constructor requires HistoryStore (not PlayerDataService) in current source.

RoleService source currently validates exact connected Player instances, unique UserIds and an 8–12 roster-size bound. This is an observed implementation constraint, not an owner-approved participant count. OD-060 now approves the 1+1 start floor and scale-up; exact maximum, role distribution and additional human-controller policy remain TBD.
- maps ForgottenValley to DisasterController and HollowForest to Warden;
- ranks NeverThreat first, then oldest LastThreatAt, then longest WaitingSince;
- uses Random to break equal-priority ties;
- calls RoleHistoryStore.CommitSelection with expected per-user Version;
- commits in-memory assignments only after persistent fairness selection succeeds.

The exact map-specific role names and fairness policy still require owner approval even though they are committed source behavior. The one-player-controlled-threat selection model and 8–12 roster guard are also source-level constraints only; neither is an approved Ruined Season match-structure decision. OD-060 is approved for scale-up beyond the 1+1 floor; exact population and role parameters remain TBD.

## 7. Concurrency and failure semantics

- Per-match M_ claim prevents two servers from selecting different threat users for one MatchId.
- Per-user U_ Version compare-and-commit prevents stale selection from overwriting newer history.
- Same MatchId/selected UserId retry is idempotent.
- VersionConflict or MatchSelectionConflict allows RoleService to reread/re-rank and retry under a bounded attempt budget.
- PersistencePending/RoleHistoryUnavailable blocks role finalization; do not fall back to random selection without durable fairness.
- RoleHistoryStore is separate from PlayerDataService profile queue. Its per-key UpdateAsync operations serialize writes at the DataStore key boundary, but it has no explicit local per-UserId FIFO queue today.
- If local queueing/retry ordering is later added, preserve the existing per-MatchId and per-UserId compare-and-commit semantics.

## 8. Retention and cleanup risk

Current RoleService.FinalizeMatch calls ClearMatchSelection, which removes M_<MatchId> after match resolution. This may be safe for normal one-shot MatchIds, but it deletes the durable idempotency tombstone. A late duplicate AssignRoles call with the same MatchId after cleanup could create a new selection and increment history again.

Proposed improvement for owner review:
- retain a terminal M_<MatchId> state (Completed/Archived) for an approved replay horizon instead of RemoveAsync;
- or prove MatchId uniqueness and ensure no recovery path can ever call AssignRoles after finalization;
- do not delete a match selection while result/recovery records can still replay the same MatchId.

No retention period is selected here.

## 9. Security and privacy

- UserIds are server-derived from the admitted roster.
- Clients cannot read or mutate role history.
- Do not expose per-user fairness history to clients beyond the assigned role.
- Logs contain MatchId, sanitized reason and correlation only.
- No profile, purchase or chat data is stored in this dedicated store.

## 10. Future ideas

- Read-only role fairness diagnostics for support.
- Versioned fairness policy and deterministic replay inputs.
- MatchId tombstone archive with integrity verification.
- Role selection snapshot bound to MatchId/roster revision/MapId/RolePolicyVersion.
- Policy simulation for repeated party composition once separately authorized.

## 11. Owner decisions

- Approve fairness ranking order and tie-break policy.
- Approve role-history store/key schema and migration policy.
- Approve MatchId tombstone retention/cleanup.
- Approve retry budgets and read/write backoff.
- Approve whether role history remains separate from PlayerDataService permanently.

## 12. Status

- [x] Committed RoleHistoryStore source statically reviewed.
- [x] RoleService constructor dependency and fairness algorithm reviewed.
- [x] Dedicated role-history store distinguished from PlayerDataService profile.
- [x] Cross-key compare-and-commit and retry semantics documented.
- [x] Match selection tombstone cleanup risk recorded.
- [ ] Finalize fairness ranking/tie-break and tombstone retention parameters; do not remove match idempotency tombstones without an explicit retention rule.
- [ ] RoleService/MatchPlaceBootstrap contracts reconciled.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No source implementation or tests were performed.


## OD-060 owner-approved population direction — 27 December 2026

OD-060 approves every V1 map starting with one Survivor and one human-controlled Threat Controller and requires support for scale-up to larger populations. The current RoleService 8–12 roster-size validation and one-threat selection path are source constraints only; they are not approved population bounds or proof of compliant scaling. The exact maximum, Survivor/controller ratio, additional human-controller policy and fairness algorithm for larger populations remain to be reconciled. Preserve this store's separate fairness persistence ownership; do not conflate its UserId/MatchId records with PlayerDataService profile leases.
