# 2026-12-26 AFTERLIFE P0-H Lobby Membership and Cross-Server Transfer Recovery Source Drift Audit

**Status:** Static source-to-contract reconciliation; design only  
**Source repository:** enginejank-arch/Afterlife (main, read-only)  
**Vault:** enginejank-arch/obsidian-afterlife  
**Execution boundary:** No tests, implementation, Studio execution, playtests or deployment.

## 1. Scope

Reviewed current source for LobbyService, MatchBackend, MatchCoordinator and MatchArrivalService; cross-checked RoleService and RewardService and the corresponding Vault contracts. This is a static reading, not runtime verification.

## 2. LobbyService — observed behavior and gaps

### Implemented source behavior
- Owns in-memory lobby state, membership, host, privacy/capacity, ready state, invitations, map selection, revision, start token and transfer lifecycle.
- Public snapshots expose only Open/Public lobbies.
- Host succession selects earliest JoinOrder, with UserId tie-break.
- Host departure while Transferring clears HostUserId and does not promote a replacement because the transfer roster is frozen.
- StartLobby requires host, map selection, LobbyPolicy.CanStart and connected members; it locks the lobby and creates a server-generated start token.
- CancelStart requires host and exact expected revision.
- MarkTransferring is idempotent for the same token.
- CompleteTransfer requires backend confirmation and clears player-to-lobby mappings.
- Destroy requires explicit shutdown authorization and preserves pending backend transfer records.

### Contract drift / edge conditions
1. Most lobby mutations (settings, ready-state, map selection and clearing) do not accept an expected revision. A stale UI action can overwrite a newer action; the client protocol needs explicit optimistic-concurrency semantics.
2. The invite slot is keyed only by target UserId. A new invite from another lobby replaces the prior invite. State this as intentional single-pending-invite behavior or change the target contract.
3. Invitation expiry is lazy: expired invites are removed only when used or when the target leaves; there is no periodic cleanup.
4. Start tokens have no expiry or durable lifecycle generation in LobbyService. Define how a locked lobby is reopened after bounded reconciliation and what happens if its coordinator disappears.
5. CompleteTransfer idempotency cache is process-local. It is not durable; after a Waiting Room restart the lobby itself is also lost, while backend completion remains authoritative.
6. PlayerRemoving during Transferring removes the member locally but does not alter the frozen backend roster. The missing-player outcome must be handled by transfer reconciliation.
7. StartLobby builds a local roster array but does not use it; MatchBackend independently validates the authoritative snapshot.
8. Lobby Destroy clears invitations and destroys the event but does not clear all in-memory tables; acceptable only as process teardown, not reusable service reset.

## 3. MatchBackend — durable transfer record and launch state

### Observed source behavior
- Uses DataStore AFTERLIFE_MatchTransfers_v1, keyed L_<LobbyId>, with UpdateAsync transitions.
- Prepared record contains Version=1, LobbyId, StartToken, MatchId, Match PlaceId, ReservedServerId, MapId, roster IDs/entries, arrivals, failures, retry leases/attempts, launch attempts and state.
- ReservedServerId is generated and passed through TeleportOptions.
- Launch claims the record by moving Prepared/NotLaunched to LaunchRequested and incrementing LaunchAttempts before calling TeleportAsync.
- TeleportInitFailed is correlated through an in-memory active-user map and writes failed-player state.
- Arrival is accepted only for matching MatchId, ReservedServerId, roster UserId and allowed launch state; arrivals are persisted idempotently.
- All arrivals transition the record to Completed.
- Failed-player retry uses per-user durable retry leases and retry counters.
- Destroy disconnects TeleportInitFailed but preserves durable transfer records.

### Critical recovery gap: LaunchRequested is an ambiguous limbo
- ReconcileTransfer returns Pending for LaunchRequested.
- RetryFailedPlayers accepts only Launched or Pending, not LaunchRequested.
- LaunchTransfer treats LaunchRequested as ambiguous because another process may have claimed it or a process may have crashed between claim and TeleportAsync.
- This avoids duplicate full-roster teleports, but there is no lease, owner epoch or claim timeout to recover a crashed claimant.
- A record can remain LaunchRequested indefinitely when no arrival is recorded and no TeleportInitFailed callback arrives.
- This is a production-blocking transfer-recovery gap. A timeout-only reset is unsafe because TeleportAsync may have succeeded before the caller crashed. Recovery needs a proven idempotent transport strategy or a conservative operator-resolution state.

### Additional MatchBackend gaps
1. PrepareMatch stores one current record per LobbyId. A later start can replace terminal records; there is no immutable attempt history.
2. Version=1 exists, but there is no explicit schema migration/version dispatch path.
3. GetMatchRecord returns map and roster but no MapVersion, manifest hash or config/policy version.
4. TeleportInitFailed correlation uses in-memory _activeByUserId, lost on server restart and limited to one active entry per UserId.
5. TeleportInitFailed updates are asynchronous. A DataStore failure is logged, but recovery cannot depend on a lost in-memory callback context.
6. RetryFailedPlayers can return RetryLimitReached when one candidate is exhausted; the coordinator treats that status as resolved and stops watching, even if other failed roster members may remain retryable or pending.
7. Per-player retry leases have no explicit owner token or generation fencing. UpdateAsync and local guards constrain races but do not define stale-worker rejection.
8. If TeleportAsync returns but the subsequent Launched write fails, the record remains LaunchRequested. Arrival can prove launch; absent arrival/callback, it remains ambiguous.
9. If a player is unavailable before full launch, source resets to NotLaunched and decrements LaunchAttempts. Roster-change policy after lock remains implicit.
10. Durable record lacks explicit terminal participant states for disconnected, permanently failed, returned or operator-resolved players.

## 4. MatchCoordinator — orchestration gaps

- AcceptStart validates current StartToken and supplied Revision, confirms host identity and asks MatchBackend to prepare.
- Uncertain preparation starts a bounded watcher using configured StartReconcileAttempts and IntervalSeconds.
- BeginTransfer marks the lobby Transferring, reconciles durable state, then launches only when backend reports NotLaunched.
- Transfer watcher retries failed players while status is Launched/Pending and completes the lobby on Completed.
- Destroy clears in-memory watcher/prepared/snapshot caches but does not rewrite durable records.

### Contract gaps
1. Watcher windows are bounded. On exhaustion, the watcher logs and clears its local watcher flag; no durable escalation, owner alert or scheduled reconciliation is attached.
2. RetryLimitReached marks the watcher resolved and stops. Lobby can remain Transferring without completion or abort.
3. When status is NotLaunched but prepared match is absent from local cache, watcher can stop rather than rebuilding from ReconcileStart. Server restart loses local caches.
4. Destroy drops local recovery state. A replacement coordinator needs a startup scan of durable pending records; no such scan is established here.
5. Watcher callbacks use service destroyed flag and operation key, not a per-watcher generation; an older callback can interfere with later same-key lifecycle cleanup.
6. On backend-completed transfer with missing local lobby, _completeLobby returns success. Correct only because backend completion is authoritative; local lobby UI cannot be reconstructed after server restart.
7. Retryable Pending, terminal partial failure, full retry exhaustion and operator intervention are not one durable state machine.

## 5. MatchArrivalService — admission and roster completion

### Observed behavior
- Validates reserved-server context, expected MatchPlace, SourcePlaceId and SourceGameId.
- Treats TeleportData only as lookup hints; MatchBackend verifies MatchId, ReservedServerId and roster membership.
- Retries Pending DataStore outcomes with bounded exponential delay.
- Emits PlayerAdmitted per accepted player and RosterCompleted when durable backend reports all roster members arrived.
- Pending players remain unadmitted; invalid transfers are kicked.
- Start subscribes to PlayerAdded and also processes players already present.

### Contract gaps
1. RosterCompleted fires inside HandlePlayerAdded before PlayerAdmitted fires in Start's wrapper. Bootstrap must subscribe to both events before Start.
2. HandlePlayerAdded is public and has no internal per-user admission lock; only Start's private _admitting table protects calls through Start. Direct or concurrent calls can repeat arrival writes and RosterCompleted.
3. Pending retry uses task.delay(10) without a per-player retry generation/cancellation token. Destroy prevents re-entry through the destroyed check but scheduled callbacks still remain until firing.
4. Inner retry is bounded, outer retry repeats every ten seconds without max-attempt, backoff ceiling or escalation. A prolonged DataStore outage can leave a player pending indefinitely.
5. This module does not define safe staging for admitted players while other roster members remain pending. MatchRuntimeService/bootstrap must explicitly prevent gameplay until roster and profiles are ready.
6. Arrival identity does not include MapVersion, transfer schema version or roster revision.

## 6. Cross-domain interaction

- RoleService depends on a separate HistoryStore and atomically commits one selected threat before in-memory role assignment. Current map-role mapping is ForgottenValley→DisasterController and HollowForest→Warden.
- RewardService calculates each player's grant from a mutable MatchService snapshot and writes per-user matchId:userId transactions through PlayerDataService. It is not yet driven by immutable MatchResultsRepository.
- Full verified roster admission is a prerequisite for deterministic role assignment and participant result eligibility.

## 7. Ordered design actions

1. **P0-H1 — Safe LaunchRequested recovery.** Define claimant lease, owner/generation fencing, evidence that TeleportAsync was invoked, and a non-duplicating resolution for process crash before/after invocation. Timeout-only reset is unsafe.
2. **P0-H2 — Durable reconciliation after restart.** Define startup scan/queue for Prepared, LaunchRequested, Launched, Pending and partial states, with bounded backoff and escalation.
3. **P0-H3 — Per-player transfer ledger.** Replace loosely coupled Arrivals/Failed/Retrying maps in the target model with versioned per-user state, attempt history, lease owner/generation and terminal reason. Preserve current schema until migration approval.
4. **P0-H4 — Retry exhaustion policy.** Decide whether exhausted transfer aborts whole match, allows partial roster, returns failed players or requires operator intervention.
5. **P0-H5 — Coordinator recovery ownership.** Define durable watcher resumption and Waiting Room shutdown behavior.
6. **P0-H6 — Admission staging.** Define non-interactive staging until complete verified roster and profiles are ready.
7. **P1-H7 — Lobby concurrency protocol.** Decide which mutations require expected LobbyRevision and return authoritative conflict snapshots.
8. **P1-H8 — Arrival idempotency/lifecycle.** Give admission attempts server-side generations and make RosterCompleted a one-time durable transition observed by bootstrap before Start.
9. **P1-H9 — Transfer schema evolution.** Add schema migration, MapVersion/content provenance and immutable attempt history in a compatible phase.
10. **P1-H10 — Result handoff.** After complete roster admission, initialize immutable RuntimeMatchContext and freeze results/rewards through MatchResultsRepository.

## 8. Ideas for later

- A TransferRecoveryWorker should query records through a partition/index rather than scan an unbounded single DataStore key space.
- Keep the transport invocation journal separate from the logical match record so ambiguous teleport outcomes can be resolved without blindly repeating a full-roster launch.
- Model each player as Prepared → LaunchPending → Arrived | RetryableFailure → PermanentlyFailed | Returned, with a versioned transition journal. Labels are proposals.
- Give every retry lease a unique owner token and monotonic generation; reject writes from expired workers.
- Emit durable TransferNeedsOperatorResolution when evidence cannot distinguish not-invoked from invoked-but-unacknowledged; do not silently reopen.
- Persist source place/game, target place, reserved-server identity, MapVersion and schema version in a server-owned transfer envelope.
- Add a pre-game staging room with no damage, objective, resource or escape interactions until admission/profile dependencies are satisfied.

## 9. Status

- [x] Read LobbyService, MatchBackend, MatchCoordinator and MatchArrivalService source.
- [x] Compare existing contracts and prior P0 transfer/persistence reconciliation.
- [x] Record LaunchRequested ambiguous recovery gap.
- [x] Record coordinator bounded-watcher and retry-exhaustion gaps.
- [x] Record lobby revision, arrival idempotency and staging gaps.
- [ ] Reconcile canonical API contracts and ordered V1 gate with this source evidence.
- [ ] Owner approval of retry exhaustion, partial transfer, reconnect and operator-resolution policies.

**No source files were changed. No tests, runtime execution or playtests were performed.**