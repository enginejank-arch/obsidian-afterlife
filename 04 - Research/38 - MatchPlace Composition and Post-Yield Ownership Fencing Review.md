# AFTERLIFE — MatchPlace Composition and Post-Yield Ownership Fencing Review

Date: 2026-12-26  
Game source baseline: enginejank-arch/Afterlife main at d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b  
Status: Static source review and design specification only. No implementation, tests, Studio, runtime simulation, or human playtesting.

## Executive summary

This pass revisited the current MatchPlace bootstrap, MatchRuntimeService, MatchService, ObjectiveService, PlayerProfileSessionService, PlayerDataService, RoleHistoryStore, RewardService, and map/transfer dependencies.

Two ownership races are sharpened into explicit findings:

- MATCH-005 — Reward settlement continuation is not fenced against MatchService destruction. ResolveMatch yields while AwardMatchRewards runs, then writes through self._match without rechecking service lifetime or match identity. Destroy clears self._match and does not wait for or invalidate the continuation.
- DATA-007 — Durable profile mutations are not fenced to a unique local session generation. _updateOwnedSession checks JobId and lease expiry inside the DataStore transform, then checks the local Player mapping after the write. A reconnect within the same server JobId can replace the local Player while the delayed write still sees the same durable JobId and can commit before the post-write check notices the owner changed.

These are static control-flow risks, not observed incidents.

## 1. Current MatchPlace composition — source fact

src/match/MatchPlaceBootstrap.server.lua currently constructs:
- MatchBackend
- PlayerDataService
- MatchArrivalService
- PlayerProfileSessionService
- MonetizationService

It starts profile sessions, monetization, and then arrival admission.

The bootstrap does not construct or start:
- RoleHistoryStore
- RoleService
- MapLoader
- ObjectiveService
- RewardService
- MatchService
- MatchRuntimeService

The MatchRuntimeService module exists, but there is no composition call in the current MatchPlace bootstrap. MatchService requires RoleService, MapLoader, ObjectiveService, RewardService, and a DisconnectPolicy. RewardService requires an approved/injected RewardPolicy. The bootstrap currently supplies neither policy because it does not construct those services.

Therefore, the present MatchPlace bootstrap can admit players and load profiles but does not start the authored match lifecycle. The existence of individual modules is not runtime integration.

## 2. MATCH-005 — ResolveMatch continuation can outlive MatchService

### Source path

src/server/Services/MatchService.lua

### Relevant control flow

1. ResolveMatch marks _pendingOutcome, _resolving, and stops the phase timer.
2. It invokes RewardService:AwardMatchRewards(...) inside pcall. Reward orchestration can yield while profile/DataStore operations run.
3. On success, the continuation assigns self._match.Outcome, clears _pendingOutcome, and transitions to Results.
4. Destroy can run during the yielding reward call. It marks _destroyed, stops timers, performs best-effort cleanup, and sets self._match = nil.
5. When the reward call returns, ResolveMatch does not recheck _destroyed, the original MatchId, or whether self._match still exists before writing outcome/phase state.

### Impact

A shutdown or teardown overlapping reward settlement can cause the stale continuation to dereference cleared match state. More broadly, the service has no explicit ownership contract for an in-flight settlement after teardown begins. The pcall around the reward call does not protect subsequent writes.

### Required design

- Capture the exact match object/reference and MatchId before the first yield.
- Introduce a monotonically increasing service/match operation generation.
- Revalidate not _destroyed, exact match reference, MatchId, and generation after every yield and before every state mutation.
- Define shutdown ownership: either await the settlement worker within a bounded, explicit policy or invalidate it and leave a durable settlement record for later reconciliation.
- Do not let a stale continuation publish Results, schedule retries, or overwrite a later lifecycle.
- Persist an immutable outcome/reward-policy fingerprint and per-participant settlement state so restart recovery does not recalculate a different grant.
- Expose unresolved settlement state to an operator reconciliation path; never silently equate shutdown with successful settlement.

### Required decisions

- Whether shutdown waits for in-flight reward settlement or marks it pending for a durable reconciler.
- The maximum bounded shutdown wait and operator-visible outcome when it expires.
- The immutable reward policy/catalog revision identity.
- Retention and repair policy for partially settled matches.

No behavior change is approved by this design note.

## 3. DATA-007 — Same-JobId reconnect can commit a stale profile mutation

### Source path

src/server/Services/PlayerDataService.lua

### Relevant control flow

- _updateOwnedSession captures the current Player object and verifies it is locally mapped before starting the durable update.
- Inside UpdateAsync, ownership is checked by SessionLock.JobId and ExpiresAt; there is no unique persisted session token/generation.
- After the DataStore write returns, the method checks whether _playersByUserId[userId] still points to the captured Player.
- RenewSession also renews by JobId and a captured timestamp, without exact local Player/session ownership fencing.

### Race window

A mutation begins for Player A and yields in DataStore. Player A leaves, and Player B with the same UserId joins the same server. The server JobId is unchanged. If B's profile session acquires/reuses the same JobId lock before A's delayed transform is evaluated, the durable transform cannot distinguish A's stale operation from B's current session. The stale mutation can commit. The post-write local identity check may then return SessionLost, but that cannot reverse a mutation already stored.

The existing local heartbeat generation only stops future iterations; it does not fence an already in-flight DataStore transform.

### Impact

A stale request can mutate profile state after local ownership has changed, even if the caller eventually receives a session-lost result. This weakens the intended guarantee that only the current loaded Player session can mutate durable profile state.

### Required design

- Persist a unique opaque LeaseToken and monotonically increasing LeaseGeneration on every successful profile acquisition.
- Capture both values with the exact Player reference for each operation.
- Require the DataStore transform to match JobId, LeaseToken, LeaseGeneration, and unexpired lease before mutation/renewal/release.
- Ensure release is fenced to the exact token/generation so an old PlayerRemoving callback cannot clear a successor's lease.
- After each yield, revalidate local Player identity and local generation before publishing profile snapshots or events.
- Keep token creation outside retryable UpdateAsync transform callbacks so callback re-execution cannot mint multiple identities.
- Treat an ownership mismatch as a terminal stale-worker result; do not retry the old mutation under a successor session.

### Migration and compatibility

- Define how legacy JobId-only SessionLock records are treated during rollout.
- Use a schema migration or compatible dual-read/strict-write period only if explicitly designed and bounded.
- Never infer ownership from a matching JobId alone once tokenized leases are active.
- Preserve existing reward/receipt idempotency evidence during migration.

No source edit is made in this pass.

## 4. MatchPlace composition design — dependency graph

The following is a design target, not an implementation instruction:

1. Validate PlaceId, reserved-server identity, config, and runtime lock.
2. Construct MatchBackend and PlayerDataService.
3. Construct MatchArrivalService.
4. Construct PlayerProfileSessionService in Match mode and connect its PlayerAdmitted listener.
5. Construct RoleHistoryStore and RoleService.
6. Construct MapLoader using ServerStorage and Workspace.
7. Construct ObjectiveService using MapLoader and RoleService.
8. Resolve and approve a versioned RewardPolicy and DisconnectPolicy.
9. Construct RewardService using PlayerDataService and RewardPolicy.
10. Construct MatchService with Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, and DisconnectPolicy.
11. Construct MatchRuntimeService with Players, MatchArrivalService, ProfileSessionService, and MatchService.
12. Connect MatchRuntimeService to RosterCompleted and ProfileLoaded before starting MatchArrivalService admission.
13. Start profile loading and runtime listeners before accepting arrivals; only then start arrival admission.
14. Publish an explicit composition-ready state only after all required services have started successfully.

### Shutdown dependency order

- Stop new admission first.
- Invalidate MatchRuntimeService start workers and MatchService settlement/timer workers.
- Preserve unresolved durable role-selection and reward-settlement evidence.
- Release profile sessions using exact lease-token ownership.
- Destroy map/objective/role services only after their dependent workers are fenced.
- Record cleanup failures for operator reconciliation; do not hide all failures behind unconditional pcall cleanup.

### Required content contracts

- ServerStorage map template folder and exact map IDs.
- Survivor spawn allocation for the maximum supported roster, plus one threat spawn.
- ObjectiveDefinitions schema, graph capacity/depth, required-player bounds, final-escape cardinality, and failure propagation.
- ResourceSpawns and ShelterZones authored schemas and future owning services.
- Versioned map manifest and compatibility identity shared by MatchBackend, MapLoader, ObjectiveService, and MatchService.

## 5. Related findings revalidated, not duplicated

- RUNTIME-002: MatchRuntimeService start worker can continue after Destroy.
- MATCH-003: MatchService initialization can resume after teardown without a complete generation fence.
- MATCH-002: cleanup marks itself complete before all cleanup operations succeed and suppresses failures.
- MATCH-001: threat disconnect marker is committed before disconnect-policy/outcome success.
- DATA-002 / DATA-005: persisted profile lease is JobId-only; renewal/release lack unique token/generation ownership.
- SESSION-003: PlayerProfileSessionService _loading[userId] boolean can be cleared by an older worker after reconnect.
- REWARD-002 / REWARD-003: partial settlement lacks durable per-user status and immutable reward-policy/grant identity.
- ROLE-006: no standalone durable enumerator/reconciler for abandoned Pending role-history records.
- CONTENT-001 / RUNTIME-003: map content and complete MatchPlace composition remain absent from the tracked source inventory.

## 6. V1 gate implications

The MatchPlace gameplay gate remains blocked until:
- The full composition root is designed, approved, and integrated.
- RewardPolicy and DisconnectPolicy are explicitly approved.
- MatchRuntimeService is wired to the completed roster/profile events.
- Map templates and authored objective definitions exist and satisfy bounded schemas.
- Survivor/threat gameplay adapters and client UI exist.
- Shutdown, settlement, transfer, and profile ownership recovery have durable reconciliation paths.
- Platform configuration and operational support are complete.

The 43-file repository count is not a measure of playable completeness.

## 7. Decision and authorization record

- This is a static review and design specification.
- MATCH-005 and DATA-007 are proposed findings based on source control flow; neither has been runtime-verified.
- No gameplay source code changed.
- No tests, Studio, runtime simulations, telemetry rollout, or human playtesting occurred.
- Human playtesting remains closed until fully functional, operational, monetized V1 and explicit owner authorization.
- No publishing or deployment occurred.

V1 remains incomplete, operationally unverified, and not monetized.
