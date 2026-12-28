# Ruined Season — Profile Lease Fencing, Transfer Attempt Correlation and Cross-Repository Drift Audit

**Date:** 27 December 2026  
**Document ID:** RS-PERSISTENCE-RESEARCH-008  
**Phase:** P0 static source audit, platform-reference review and Codex handoff refinement.  
**Execution boundary:** Documentation and contract updates only. No Lua/Luau source was changed, no automated test was executed, no Studio MCP session was inspected, and no live Roblox DataStore, TeleportService, multiplayer, publish or deployment operation was performed.

## 1. Scope and evidence baseline

This pass connects four areas that must behave as one recoverable system:

1. Player profile acquisition, mutation, renewal and release.
2. Lobby-to-MatchPlace transfer preparation, teleport attempts and destination arrival.
3. Immutable match-result, reward and per-player return obligations.
4. Process shutdown and the difference between local cleanup and durable recovery.

### Canonical vault source inspected

The canonical source snapshot in the Afterlife vault branch was fetched directly. Relevant blob identities:

| Canonical vault source file | Blob SHA |
|---|---|
| PlayerDataService.lua | dfcac69df3d765d624b9a0d96ccda846fe5b915a |
| PlayerProfileSessionService.lua | 73374e6223898613267143b27ccb57c0a57e6eef |
| MatchBackend.lua | 77edf7676d0816b89c7a011c10a97992fd1df95b |
| MatchRecordRepository.lua | b0e31ae63689be4153d21b2590fe7ec3c18bcc17 |
| MatchArrivalService.lua | cb4d2683243cbbd983a9574c0e0f51727f246c94 |
| WaitingRoomBootstrap.server.lua | c229f167313a8556ecb4482a40c172ba11ed7459 |
| MatchPlaceBootstrap.server.lua | d7a9e23bf05f909bc7b8fcbe562efed22607f0fc |

The vault’s import baseline identifies the external project repository and original imported commit as c3ead1ce57277879550c4d96e1f05c16aef8cee3. The vault Source Code README explicitly states that the vault is canonical and the external GitHub project repository is a derived export/synchronization target.

### External project repository drift

A direct GitHub compare of enginejank-arch/Afterlife from the recorded import baseline to current main returned:

- 8 commits ahead.
- 0 commits behind.
- Compare status: ahead.
- Added candidate code includes ReturnToHubCoordinator.lua, ReturnArrivalService.lua, and two deterministic service-double test files. EscapeCoordinator.lua and a reward design note also appear in the compare.

Relevant external main blobs:
- ReturnToHubCoordinator.lua: 0ad1bdf77ca6387cece5a1be83976baad182bb51.
- ReturnArrivalService.lua: 913cd44aec6a205605917c8c69bdf1aa4fb34429.
- ReturnToHubCoordinatorTest.server.lua: 55491d9fb7a65615ce5d8088e2140b656a95cd9b.
- ReturnArrivalServiceTest.server.lua: 3b6ab585d2ad431bd03970e8431fc783ee0c0e1f.

These files are candidate work only. They have not been imported into canonical vault source, reconciled to current approved contracts, or executed in this review. The test files describe deterministic service doubles; they are not evidence of live TeleportService, DataStore, Roblox Studio or multiplayer behavior. Do not bulk-copy or merge them into the canonical source without a file-by-file compatibility review.

## 2. P0 finding: profile leases are not acquisition-fenced

### 2.1 Durable source facts

The canonical PlayerDataService stores SessionLock with JobId and ExpiresAt only. Profile normalization preserves those fields and drops any additional ownership identity.

LoadProfile uses the current server JobId as the acquisition identity. An unexpired lock belonging to a different JobId blocks acquisition, but an unexpired lock belonging to the same JobId is replaceable. Therefore, JobId identifies a server process, not one specific Player instance or one specific acquisition.

_updateOwnedSession captures the current time before the yielding UpdateAsync call. Its transform checks JobId and uses the previously captured expiry comparison. RenewSession checks JobId but does not require the current lease to remain unexpired inside the transform. It also writes an expiry calculated before the yielding request.

ReleaseProfile clears a SessionLock whenever the JobId matches. It does not compare a durable LeaseToken or LeaseGeneration. It clears the local profile and Player maps even when the DataStore operation has an unresolved/failed outcome.

The service does contain one useful local guard: _updateOwnedSession remembers the Player object from the local map and checks after the yielding write that the same Player remains mapped and connected. This post-call guard can prevent a stale response from being accepted into the local flow, but it cannot undo a durable mutation that the transform already committed under the insufficient JobId-only check.

### 2.2 Concrete same-server rejoin race

This is a static interleaving inferred from the code, not a reproduced runtime failure:

1. Player instance A begins profile load or an owned profile operation for UserId U in server S.
2. The operation yields while waiting for UpdateAsync.
3. A leaves. PlayerProfileSessionService immediately clears _loading[U] and calls ReleaseProfile(A).
4. Player instance B with the same UserId joins S. The cleared boolean marker permits a second load attempt.
5. Both the older and newer paths use the same JobId S. The durable lease contains no per-acquisition identity to distinguish A from B.
6. A delayed load-completion path can call ReleaseProfile(A) after B has acquired. That release still matches JobId S and can clear B’s lease; it also clears the local maps by UserId.
7. A delayed mutation may pass the JobId-only durable check even if the operation belongs to the previous local generation. A post-call local guard does not roll back a mutation already committed in the profile key.

PlayerProfileSessionService adds a second race: _loading is keyed only by UserId. PlayerRemoving clears that key immediately. The old asynchronous _load worker also clears the same key when it finishes, so an older completion can erase the marker belonging to a newer Player instance.

### 2.3 Required invariant and correction

A profile session must be identified by the tuple:

- Exact Player instance (local process identity).
- Local LeaseGeneration (monotonic acquisition generation for the UserId in this process).
- Durable JobId.
- Durable LeaseToken (fresh opaque token for one acquisition).
- Durable LeaseGeneration or equivalent persisted fencing generation.
- Profile revision and stable operation identity for each mutation.

The token is generated once outside UpdateAsync for one acquisition and reused if the same acquisition request must be retried. Do not generate it inside an UpdateAsync transform because Roblox may invoke the callback more than once.

Every acquire, mutate, renew and release transform must validate exact durable token/generation ownership. Expiry must be compared using current time evaluated inside the transform, not a stale timestamp captured before the yielding request. An expired lease cannot be renewed by a delayed heartbeat; it must be reacquired with a new token through the approved protocol.

The local cache may publish a returned profile snapshot only when the same Player instance, local generation and durable lease are still current. A stale Player instance or delayed response must not mutate durable state, clear a newer lock, or overwrite a newer cache.

### 2.4 Mixed-version migration is a hard gate

The current normalizer and old writers ignore unknown LeaseToken/Generation fields. Deploying a token-bearing record while any JobId-only writer still operates does not create a real fence: the old writer can continue mutating or releasing by JobId.

Required staged migration:
1. Prepare readers and observability without relying on new-token exclusivity.
2. Drain all old writers/servers running JobId-only ownership logic.
3. Enable token-fenced acquisition/mutation/renewal/release only when the old-writer compatibility barrier is satisfied.
4. Hold or reject unexpired legacy locks until expiry or an approved recovery path; do not invent an owner token for an old lock.
5. Retire legacy compatibility only after an approved observation and support-recovery window.

No LeaseToken migration or profile schema change was performed in this pass.

## 3. P0 finding: profile work is not serialized end-to-end

PlayerDataService currently calls UpdateAsync through a shared helper and retries failed calls up to three times with fixed incremental waits. It does not own a per-UserId FIFO covering acquisition, mutations, renewal, reward/purchase transactions, retry reconciliation, cache publication and release.

This matters for two reasons:

- An older retry can arrive after a newer operation and overwrite or conflict with newer logical state.
- A write error/timeout does not prove that the backend did not commit. Blindly retrying with a new identity can duplicate a grant or produce a false failure.

Roblox’s current DataStore best-practices guidance recommends exponential backoff with random jitter for transient failures, bounded attempts, per-key retry ordering, and explicit handling of unknown outcomes. It also recommends UpdateAsync for read-modify-write operations. See:
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/retries

Required queue semantics:
- One FIFO queue per UserId/profile key; different users may progress independently.
- Retry and outcome reconciliation remain inside the queue item.
- Stable operation IDs and canonical payload fingerprints are reused across retries.
- Unknown write outcomes remain Pending until verified or safely replayed.
- Cache publication is part of the queue item.
- Release is queued after all previously accepted operations.
- Queue overflow, shutdown and drain budgets are bounded and explicitly configured; numeric values remain owner-controlled.
- No yield or external side effect inside the UpdateAsync transform.

### 3.1 Reward and receipt idempotency is incomplete in source

GrantRewardTransaction records transaction Type and AppliedAt but does not store a canonical payload fingerprint or reward definition version. If an existing transaction ID is found with Type Reward, the current code returns the existing profile without checking that the new grant payload is identical. The same transaction ID with altered currency/experience/stat/cosmetic contents can therefore be treated as already applied rather than reported as a payload conflict.

GrantPurchase checks PurchaseId and ProductId, but does not compare immutable grant/catalog version or a canonical grant fingerprint.

Required:
- Reward: GrantId + ResultId + MatchId + reward definition version + canonical payload fingerprint.
- Purchase: PurchaseId + ProductId + immutable product/grant version + canonical payload fingerprint.
- Same identity + same fingerprint -> AlreadyApplied with original applied revision.
- Same identity + different fingerprint -> Conflict; never silently accept a changed payload.
- Profile mutation and its idempotency tombstone commit in the same profile-key UpdateAsync.
- Durable result ledger acknowledgement occurs only after profile-side Applied/AlreadyApplied confirmation.

## 4. P0 finding: transfer-failure correlation is not attempt-specific

### 4.1 Exact platform contract

The current Roblox TeleportService API defines TeleportInitFailed as:

TeleportInitFailed(player, teleportResult, errorMessage, placeId, teleportOptions)

The fifth TeleportOptions argument exists in the live API reference. The source handler in MatchBackend accepts only the first four arguments and correlates the failure through _activeByUserId[UserId].

Official API:
https://create.roblox.com/docs/reference/engine/classes/TeleportService

### 4.2 Exact source failure

MatchBackend’s local _activeByUserId map stores a LobbyId/StartToken association for each UserId. During a retry, the same UserId is mapped to the retry attempt. A delayed failure from the earlier teleport can therefore be interpreted using the newer local mapping because the callback has no durable per-player attempt identity.

The current TeleportData contains only MatchId and LobbyId. It does not include the StartToken, LaunchAttemptId or PlayerTransferAttemptId required to correlate an event to an exact durable attempt.

Required correction:
- Create a durable LaunchAttemptId before each group TeleportAsync invocation.
- Create a distinct PlayerTransferAttemptId for each player-level attempt.
- Set non-secret correlation identifiers in TeleportOptions.TeleportData.
- On TeleportInitFailed, inspect the provided TeleportOptions and its TeleportData; correlate PlaceId, MatchId, StartToken, LaunchAttemptId, UserId and PlayerTransferAttemptId against the current durable attempt.
- Ignore stale/mismatched callbacks for state mutation; retain a sanitized diagnostic record.
- Retry only the exact player attempt with definitive eligible failure evidence, preserving MatchId and ReservedServerId while creating a new PlayerTransferAttemptId.
- Never infer that every member failed because one event fired.

TeleportData remains a non-secret lookup/correlation envelope only. Roblox explicitly documents that teleport data is visible to the client and unencrypted. Never put currency, inventory, secrets, authorization claims or trusted role/profile state in it. The destination must verify the actual reserved server, source place/game, authoritative match record and roster membership. See:
https://create.roblox.com/docs/projects/teleport

## 5. P0 finding: transfer aggregate state can race with late arrivals

Current _recordTeleportFailure may mark the aggregate record NotLaunched when every roster member has a failure flag and no arrival has yet been recorded. RecordArrival accepts only LaunchRequested, Launched or Pending. A valid arrival racing after the aggregate transition to NotLaunched is therefore rejected.

Required invariants:
- Per-player arrival facts are monotonic and never deleted by failure processing.
- Failure facts apply only to the exact current PlayerTransferAttemptId.
- A late valid arrival for the current MatchId/reserved server must not be invalidated merely because an aggregate failure candidate was calculated earlier.
- Aggregate FailedAll/NotLaunched may be committed only after a durable reconciliation barrier proves every current roster attempt failed and no valid arrival exists.
- If arrival and failure evidence race, the durable facts determine the result; listener execution order is not authority.

## 6. P0 finding: LaunchRequested is an ambiguous external side effect

LaunchTransfer writes LaunchRequested before invoking TeleportAsync. If the call throws, it writes Pending. If the server crashes after claiming but before the final durable state write, the record may remain LaunchRequested/Pending even if Roblox already began moving one or more players.

ReconcileTransfer currently treats LaunchRequested as Pending. RetryFailedPlayers accepts Launched or Pending. There is no explicit LaunchUnknown state or evidence-driven operator recovery state. Timeout alone cannot prove the teleport was never accepted.

Roblox documents TeleportAsync as yielding and server-only. ReservedServerId reuse routes later teleports to the same reserved server. This supports retrying a verified failed participant to the same match destination; it does not make an ambiguous full-group retry safe.
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers
- https://create.roblox.com/docs/reference/engine/classes/TeleportService

Required aggregate state model:
Prepared → LaunchClaimed → LaunchUnknown → Launched / PartiallyArrived → Completed, with FailedAll, Cancelled and RecoveryRequired only through explicit durable conditions.

Required per-player state model:
NotAttempted → Claimed → TeleportRequested → ArrivalVerified or InitFailed → RetryEligible → RetryClaimed → RetryExhausted.

No automatic full-group relaunch from LaunchUnknown. ArrivalVerified is monotonic. A retry must preserve the same MatchId and ReservedServerId, and use a new per-player attempt ID. A genuinely unresolved attempt remains durable and recoverable; do not rewrite it to NotLaunched based only on elapsed time.

## 7. MatchRecordRepository Phase A boundary

The vault has already extracted the transfer DataStore and key/read/write ownership from MatchBackend into MatchRecordRepository. The existing AFTERLIFE_MatchTransfers_v1 store, L_<LobbyId> key and record shape are preserved. MatchBackend is now injected with the repository.

Phase A remains partial:
- MatchRecordRepository serializes operations by LobbyId within one server process.
- DataStore UpdateAsync remains the cross-server atomic boundary.
- The repository wraps individual reads/writes and returns Pending on error.
- MatchBackend still supplies transform callbacks and domain state-transition rules.
- There is no complete repository-owned transition API with stable RecordRevision, expected revision conflicts, bounded ordered retry, cache-bypassing unknown-outcome reconciliation or exact attempt correlation.
- The local queue is not a cross-server lease and is not a process-shutdown drain coordinator.
- Destroy does not establish that queued/in-flight operations are drained or resolved.

Preserve the Phase A schema and storage key until a deliberate compatibility/migration plan is approved. Do not add a second writer, dual-write format, or direct repository access from MatchCoordinator/MatchArrivalService.

Target boundary:
- MatchBackend remains the public orchestration facade.
- MatchRecordRepository remains the sole private durable writer.
- Repository owns per-key ordering, revision checks, retry/reconciliation and named atomic transition methods.
- MatchArrivalService and MatchCoordinator call the facade only.
- Attempt-history/schema migration is a later, separately approved phase.

## 8. Shutdown and cleanup ownership

Both canonical bootstraps currently register BindToClose cleanup. Cleanup destroys ProfileSessionService and PlayerDataService; both can release loaded profiles. PlayerProfileSessionService also releases on PlayerRemoving. These are separate release initiators without a single process-wide freeze/drain/settle/release order.

Roblox’s DataModel documentation states that multiple BindToClose callbacks execute in parallel and the server waits up to 30 seconds for all callbacks before shutting down. Independent callbacks cannot be assumed to run in dependency order:
https://create.roblox.com/docs/reference/engine/classes/DataModel

Required single-owner lifecycle:
1. One bootstrap-owned ShutdownCoordinator is the only owner of BindToClose.
2. Freeze new matchmaking, profile mutation, reward dispatch and return claims.
3. Stop new admissions and mark current sessions as draining.
4. Drain accepted per-user/per-match queues and reconcile known outcomes within a bounded internal deadline.
5. Preserve unresolved results, reward grants, receipt work, return obligations and attempt records durably.
6. Release only leases whose exact LeaseToken/LeaseGeneration still matches after that user’s queue has settled.
7. Leave an uncertain release to expire rather than clearing a lease that may now belong to a newer session.
8. Destroy services in reverse dependency order after drain or durable handoff.
9. Emit sanitized aggregate pending/settled counts and correlation IDs.

The platform’s 30-second limit is a hard outer bound, not the configured internal deadline. The implementation must reserve headroom for platform shutdown and must not pretend every durable obligation can be drained before the process stops.

## 9. Candidate return work in external main — not canonical yet

The external main branch now contains ReturnToHubCoordinator and ReturnArrivalService. Static inspection shows useful intended properties:
- Result obligations are created in the MatchResultsRepository aggregate before player dispatch.
- Each participant has an independent ReturnLedger entry.
- Return dispatch claims an exact ReturnAttemptId and ClaimIdentity.
- Ambiguous launch is reconciled; the coordinator does not blindly repeat a Claimed/TeleportRequested attempt when outcome remains unknown.
- Destination resolution requires a deterministic versioned policy marked approved.
- Destination arrival checks source place/game, ResultId, participant membership, ReturnId and ReturnAttemptId against the durable result aggregate.
- Continuity restoration is injected and required to be idempotent before return arrival is recorded.
- Offline participants remain pending and are scheduled for later recovery.

Compatibility review still required:
- These files are not present in the current vault canonical source snapshot.
- Their exact constructor/API tuples must be reconciled with the canonical MatchResultsRepository, MatchResultsService, ReturnToHubCoordinator and ShutdownCoordinator contracts.
- Their retry scheduler and persisted ledger semantics need failure/restart review.
- They must be wired into both MatchPlace and lobby bootstraps without creating duplicate ownership or competing BindToClose callbacks.
- Deterministic test-double files must be imported and executed through the project’s approved test runner before claiming test coverage.
- Live TeleportService behavior and cross-place datastore recovery still require Studio/experience test evidence.

Do not count the external modules as integrated merely because they exist on external main.

## 10. Codex implementation gates and common misinterpretations

A Codex implementation must not:
- treat JobId as a unique profile acquisition token;
- create a new lease token inside UpdateAsync or on every retry of one acquisition;
- check expiry only before a yielding datastore call;
- renew an expired lease or release any lock merely because JobId matches;
- clear a new session’s _loading marker with an old worker’s completion;
- retry one profile key outside its FIFO while a prior operation is unresolved;
- treat DataStore pcall failure as proof that the write did not commit;
- call duplicate reward IDs idempotent without comparing canonical payload fingerprints;
- identify a TeleportInitFailed event by UserId alone;
- assume the fifth TeleportInitFailed parameter is optional or unused;
- put secrets, profile values, inventory, currency or authority claims into TeleportData;
- rewrite LaunchUnknown/Pending to NotLaunched after a timeout;
- let aggregate failure erase or reject an already-valid arrival;
- assume a local per-Lobby queue replaces UpdateAsync cross-server atomicity;
- create a second MatchRecordRepository writer or migrate schemas while old writers remain;
- let ProfileSessionService, PlayerDataService and bootstraps independently release the same lease during shutdown;
- treat the Roblox 30-second BindToClose wait as permission to start unbounded retries;
- treat external main code/tests as canonical or tested without vault import, reconciliation and actual execution.

### Required deterministic test matrix

| Area | Required scenario | Acceptance condition |
|---|---|---|
| Profile acquisition | Two same-JobId acquisition attempts for same UserId | Only one exact LeaseToken/Generation owns the durable record |
| Profile rejoin | A leaves, B rejoins before A's load/write returns | A's late release or write cannot clear/mutate B's lease |
| Lease expiry | Renewal begins before expiry but transform runs after expiry | Expired token cannot be renewed |
| Stale mutation | Old request returns after new generation becomes active | Durable fence rejects old token; cache cannot regress |
| Release ordering | Old PlayerRemoving overlaps new PlayerAdded | Old release cannot clear new token or local cache |
| Queue ordering | First write fails ambiguously, second operation queues | Second does not overtake until first is reconciled |
| Retry semantics | Transient DataStore failures | Bounded exponential backoff with jitter; permanent errors are not retried |
| Reward replay | Same GrantId, same fingerprint | AlreadyApplied, no second grant |
| Reward conflict | Same GrantId, different fingerprint | Conflict and no mutation |
| Teleport callback | Older TeleportInitFailed arrives after retry claimed | Old attempt does not mutate new attempt state |
| Arrival/failure race | Valid arrival races final failure event | Arrival remains durable; no false FailedAll |
| Launch crash | Server crashes after LaunchClaimed / TeleportAsync | Record remains LaunchUnknown/Pending until authoritative evidence or explicit recovery |
| Partial transfer | Some arrivals, some exact failed attempts | Only definitively failed players retry to the same reserved server |
| Admission security | Spoofed TeleportData or wrong source/server/roster | No admission without durable record validation |
| Shutdown | Queue contains applied, pending and unknown operations | Exact settled work drains; unknown work remains durable; only exact leases release |
| Return retry | Return launch ambiguous or destination restore pending | No duplicate transport; arrival ledger completes only for exact current attempt |

## 11. Prioritized work order

1. Implement and test acquisition-token/generation fencing with a legacy-writer migration barrier.
2. Implement the per-UserId FIFO that includes cache publication, retry reconciliation and exact release.
3. Add reward/receipt fingerprints and durable grant/result acknowledgement semantics.
4. Implement the repository-owned transfer transition API, RecordRevision and attempt-scoped TeleportInitFailed correlation.
5. Replace aggregate failure toggles with monotonic per-player arrival/failure facts and LaunchUnknown reconciliation.
6. Reconcile and import the external return modules only after canonical contracts, constructor dependencies and tests match.
7. Compose one process-wide ShutdownCoordinator and bounded drain in each place.
8. Add static, deterministic, fault-injection, Studio Test/Team Test and live experience evidence as separate proof layers.

## 12. Official platform references

- TeleportAsync server-only and Place Access Control: https://create.roblox.com/docs/projects/teleport
- TeleportData is visible and unencrypted; use durable stores for secure state: https://create.roblox.com/docs/projects/teleport
- TeleportInitFailed five-argument API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
- ReservedServerId reuse routes later teleports to the same reserved server: https://create.roblox.com/docs/projects/teleport-private-servers
- DataStore retry ordering, exponential backoff, jitter, unknown outcomes and UpdateAsync: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- BindToClose callbacks execute in parallel; platform shutdown waits up to 30 seconds: https://create.roblox.com/docs/reference/engine/classes/DataModel

## 13. Verification boundary

Completed in this pass: direct GitHub source fetches, source/contract cross-reference, external repository comparison, current Roblox documentation review, report authoring and targeted vault document updates.

Not completed: source implementation, source import of external candidate modules, syntax analysis, automated test execution, fault-injection execution, Studio MCP inspection, Studio Test/Team Test, live DataStore/TeleportService validation, multiplayer playtest, publishing or release acceptance.
