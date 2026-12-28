# Ruined Season — Composite Queue Service: Cross-Server Dispatch, Role Assignment, Partial Arrival and Map Version Gates

**Date:** 27 December 2026  
**Status:** Static source audit of a newer composite matchmaking implementation. Several P0 defects identified. Not approved for merge, production or release.  
**Runtime candidate:** enginejank-arch/Afterlife, branch codex/rs-od067-composite-matchmaking-worker-v1  
**Audited head:** 2c56efc0ba9ba8eac0579311ac5420c468a27ca7  
**Vault branch:** production/ruined-season-model-animation-codex-pack  
**Execution boundary:** GitHub source/branch/Actions inspection and current Roblox Creator Hub documentation. No Roblox Studio execution, live DataStore, MessagingService, TeleportService, reserved-server, multi-server or human playtest was performed.

## 1. Current source-truth correction

A third queue implementation line has now been located. It is later than the v5 prototype and includes a party-aware composite worker.

- MatchmakingQueueService combines group queue actions, worker polling, cross-server lock requests, reservation commitment, unlock processing, per-group dispatch and composite transfer reconciliation.
- MatchmakingQueueRepository is a schema-v2 global durable group/reservation/dispatch/unlock ledger.
- MatchBackend owns one composite M_<MatchId> transfer record, reserved destination, source-group transfer state and per-player transfer-attempt identities.
- MatchCoordinator validates the source JobId/lobby/group before delegating group transfer.
- MatchPlaceBootstrap composes gameplay, result/reward/return services and starts MatchRuntimeService before MatchArrivalService.
- MatchService.InitializeMatch and RoleService.AssignRoles receive role-eligibility information.

The statement “the current party-aware line has no worker” is branch-specific and is no longer true across all development branches. The v5 worker is an earlier incompatible reference. This OD-067 composite branch is a newer implementation candidate. It still has defects severe enough to prevent promotion.

### Branch, PR and CI facts

- [Candidate branch](https://github.com/enginejank-arch/Afterlife/tree/codex/rs-od067-composite-matchmaking-worker-v1)
- Head: 2c56efc0ba9ba8eac0579311ac5420c468a27ca7
- Compared with main: 318 commits ahead, 0 behind.
- Compared with codex/rs-party-queue-admission: divergent, 130 commits ahead and 8 behind.
- Compared with codex/rs-enforce-five-map-runtime-readiness: divergent, 130 commits ahead and 237 behind.
- No pull request associated with this branch was found in the inspected PR search.
- GitHub Actions lookup for this exact head and branch returned no workflow runs.
- test.project.json registers eight scripts. MatchmakingQueueServiceTest has three cases and MatchmakingQueueRepositoryV2Test has eight cases. These use in-memory DataStore/service doubles and do not exercise live cross-server MessagingService or TeleportService.

**Verification status:** source exists and is composed in both WaitingRoom and MatchPlace bootstraps; no Actions or live Roblox runtime verification is available for this branch.

## 2. Audited source inventory

| File | Audited blob SHA | Responsibility |
|---|---|---|
| src/server/Services/MatchmakingQueueService.lua | 1b580ebb42eb95a93519c88a95b3775277de297a | Cross-server worker, source locks, reservation, dispatch, reconciliation |
| src/server/Services/MatchmakingQueueRepository.lua | 3b458ec4c0c837ffcba4e35a200af80c7f00eb0d | Global Q_GLOBAL schema-v2 ledger |
| src/server/Services/PartyService.lua | 85dd87db0ac9affa3450eb4e8d993aced53ee886 | Separate 2–3 member Party / one-member Solo groups |
| src/server/Services/MatchBackend.lua | 1501d711c4e0ad7e2c7adfe9bc39cbf8f071f101 | Composite match creation, per-group launch, failure and arrival |
| src/server/Services/MatchCoordinator.lua | 04fd2b49e88deeff5a13f316ea0437cd27a832c3 | Source lobby/job/membership validation |
| src/server/Services/MatchService.lua | 08c19cabfc88a67aa4e291d331b08133eae67f6e | Full roster validation, role assignment, spawn and objectives |
| src/server/Services/MapCatalog.lua | 84e9988a33a0b55991021482c0444c7cb104838b | Five map IDs and version bundle readiness |
| src/server/Services/MapLoader.lua | 3ceb6f9ba7c4588c3694beac6e5992134869c968 | Template load and player spawn |
| src/server/Services/MatchArrivalService.lua | 6b7c20969f1138bbf3419340fbf5e4e9fa288e0f | Trusted source and composite player arrival |
| src/server/WaitingRoomBootstrap.server.lua | 346e5cbe193ce6db8c4fe4c221054ffec98f92af | Queue and shop-compatible WaitingRoom composition |
| test.project.json | f515041b8e93c4295fcf334d0138774668d4a70d | Registered contract-test inventory |

Source links:
- [Queue service](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/server/Services/MatchmakingQueueService.lua)
- [Queue repository](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/server/Services/MatchmakingQueueRepository.lua)
- [RoleService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/server/Services/RoleService.lua)
- [MatchService](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/server/Services/MatchService.lua)
- [MatchBackend](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/server/Services/MatchBackend.lua)
- [MatchPlace bootstrap](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/src/match/MatchPlaceBootstrap.server.lua)
- [Registered test project](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-od067-composite-matchmaking-worker-v1/test.project.json)

## 3. What this candidate gets right

### Party and eligibility model

PartyService creates group snapshots separate from the social lobby:
- Premade Party groups contain 2–3 members and are SurvivorOnly.
- Solo groups contain one member and are ControllerOrSurvivor.
- The 1–24 social lobby remains separate.
- Group records retain LobbyId, GroupId, generation, revision, MapId, source PlaceId/JobId, join order and join time.

MatchmakingPolicy validates those shapes and uses a bounded subset-sum search to select complete groups up to 12 players. A roster without at least one eligible solo candidate is not launchable. Full rosters launch immediately; underfilled rosters wait for the 30-second cohort window and at least two players.

### Durable source locking

The v2 QueueRepository:
- stores groups, reservations, lock acknowledgements, dispatch outbox and unlock outbox in one DataStore state;
- acquires a worker lease with a monotonically increasing fence;
- moves selected groups into a Reserving record before source locking;
- creates one lock request per selected group with source PlaceId/JobId and expected lobby/group revision/generation;
- accepts lock acknowledgements only from the current worker fence and only when source identity, revisions, generation and exact members match;
- commits the roster only after every selected group has a matching lock acknowledgement;
- creates one dispatch outbox item per selected Party or Solo group;
- aborts by emitting an unlock obligation for every selected group, including groups whose lock request was not yet acknowledged.

### Composite match record and MatchPlace composition

MatchBackend.PrepareCompositeMatch creates an M_<MatchId> record through MatchRecordRepository. It contains a TransferId, one ReservedServerId, PlaceId, MapId, MapVersion, VersionBundle, MatchConfigVersion, full roster, group records, per-group transfer state and per-user arrival ledger.

The source transfer validates exact group identity, group members, StartToken, source PlaceId/JobId and locked revisions. Each user has a player transfer attempt ID. MatchPlace validates actual reserved-server identity and the exact user/group/transfer attempt before accepting arrival.

The current MatchPlace bootstrap starts MatchRuntimeService before MatchArrivalService. MatchRuntimeService subscribes to RosterCompleted, ProfileLoaded, PlayerAdmitted and PlayerRemoving before arrivals start. This avoids losing a one-shot RosterCompleted event because the consumer subscribed too late.

These are meaningful improvements over the older queue prototypes. They do not offset the defects below.

## 4. P0 defect — SurvivorOnly party members receive no role assignment

**Severity:** P0 — match initialization fails whenever a premade Party is in the selected roster.

### Source sequence

1. MatchService.InitializeMatch validates every roster entry and builds the complete players array and roleEligibilityByUserId map.
2. It calls RoleService.AssignRoles(players, mapId, matchId, waitingSince, roleEligibilityByUserId).
3. RoleService.AssignRoles correctly builds candidateUserIds only from ControllerOrSurvivor entries, then performs fair Threat selection from that list.
4. The role output loop then iterates only candidateUserIds. It creates a Threat for the selected solo and Survivors for the other solo candidates, but never creates Survivor assignments for Party members marked SurvivorOnly.
5. MatchService passes that incomplete assignments table to MapLoader.SpawnPlayers. SpawnPlayers loops only the assignments table, so Party players are omitted from spawning.
6. MatchService builds ObjectiveService survivor IDs from the same incomplete assignments table, leaving Party members out of the objective participant roster.
7. A later MatchService integrity check requires activeSurvivorCount == #players - 1. With Party members omitted, initialization returns InvalidRoleAssignments and tears down the partially initialized map/services.

This is a concrete P0 defect, not an unresolved design question.

### Required correction

Keep candidate selection restricted to ControllerOrSurvivor, but construct the complete assignment map for every player in the supplied roster:
- selected eligible solo candidate → Threat;
- every other player, including every SurvivorOnly Party member and non-selected solo candidates → Survivor.

Before returning success, require assignment count equal to total player count, exactly one Threat, Survivor count equal to total player count minus one, no missing input player and no assignment outside the input roster.

Add tests for 1 solo + 1 three-member Party, 2 solos + 2 Parties, maximum mixed roster, zero candidate, duplicate IDs and party eligibility spoofing. Assert spawn count and ObjectiveService survivor roster, not just selected Threat ID.

## 5. P0 defect — wrong source server can claim a dispatch outbox item

**Severity:** P0 — cross-server dispatch can be delayed or stranded by an unrelated lobby server.

### Source sequence

- QueueService defines a single global topic: RS_Queue_Dispatch_v2.
- Every WaitingRoom QueueService instance subscribes to all topics in Start().
- The worker publishes dispatch wake-ups to the global Dispatch topic. The message contains WorkerId, Fence, OutboxId and AttemptId, but is not routed to a source-specific topic.
- Every lobby server receives the same message.
- QueueService:_handleDispatch calls QueueRepository:ClaimDispatch(workerId, fence, outboxId, attemptId, leaseSeconds) before checking whether the returned outbox item's SourceJobId/SourcePlaceId match the local server.
- Only after a successful durable claim does it test item.SourceJobId == self._jobId and item.SourcePlaceId == self._placeId.
- A non-source server can therefore win the durable claim and then return false without performing the transfer. The real source server cannot claim that same outbox while the wrong-server attempt lease remains active.

The result is a lost dispatch window equal to the dispatch lease duration (30 seconds) or repeated lease contention if messages are replayed. This is not harmless duplicate-message handling.

### Required correction

Prefer target-addressed topics such as RS_Queue_Dispatch_v2_<SourcePlaceId>_<SourceJobId>, with strict length/character validation. Keep source identity in the payload and compare it to a durable outbox read before claiming. Repository ClaimDispatch must atomically verify the supplied claimant is the intended source server for the outbox item, in addition to the queue worker fence. WorkerId and source JobId are different authorities and must not be conflated.

Add a deterministic two-source-server test: publish one dispatch, let the wrong source receive it first, then the actual source. The wrong source must not change State, AttemptId or LeaseUntil; the correct source must claim once.

## 6. P0 defect — failed group members are recorded but never retried

**Severity:** P0 — partial transfer can strand roster members indefinitely and prevent MatchPlace gameplay from starting.

### Source behavior

MatchBackend.LaunchCompositeGroup:
- records a group-level LaunchClaimed state and per-player PlayerTransferAttemptId values;
- invokes TeleportAsync for all members of a whole Party or Solo group;
- records Launched if the call returns without throwing, or LaunchUnknown if the pcall sees an error;
- refuses a second launch while the group is LaunchClaimed, LaunchUnknown or PartiallyArrived;
- uses the same composite ReservedServerId and transfer record.

The _recordCompositeTeleportFailure handler stores the exact user's InitFailed state from TeleportInitFailed. RecordCompositeArrival marks a successfully arrived member as ArrivalVerified after validating MatchId, TransferId, GroupId, player attempt and actual private server identity.

However, the audited MatchBackend method inventory contains no composite retry method that consumes InitFailed and resubmits that failed Player. QueueService marks the group dispatch outbox Completed once MatchCoordinator/MatchBackend reports that the initial TeleportAsync was initiated. ReconcileCompositeTransfer reports Launched, PartiallyArrived or Pending; it does not retry failed users.

When one user in a group fails while others arrive:
- successful arrivals are recorded;
- failed users remain in the source server and are marked InitFailed;
- the original dispatch outbox is already Completed;
- MatchPlace only emits RosterCompleted once the entire frozen roster has arrived;
- the missing player is not retried by the composite path.

### Required correction

Create one durable per-player transfer recovery state machine keyed by MatchId + TransferId + GroupId + UserId + PlayerTransferAttemptId.

The server TeleportInitFailed handler should capture the supplied TeleportOptions and its exact teleport data. Roblox documents that the TeleportOptions supplied to TeleportInitFailed contains the parameters needed to retry to the same destination; for a group teleport the event fires once per player. The backend must persist a classified failure against the exact original attempt and use a new correlated attempt identity for any later retry. Successful arrivals must never be sent again.

Retry policy must preserve:
- same MatchId and TransferId;
- same ReservedServerId / exact same reserved destination;
- same frozen group identity and roster;
- no roster replacement;
- one retry owner per user attempt, protected by durable claim/fence/lease;
- uncertainty handling: never retry blindly when original submission outcome is unknown.

The retry protocol must explicitly handle partial teleport failures without treating an already-arrived member as missing or sending that member again. Add tests for all-failed, one-failed, multiple-failed, arrival-before-failure-event, duplicate TeleportInitFailed, unknown pcall outcome, worker/server restart and retry-to-same-reserved-destination.

Official API references: [TeleportService.TeleportInitFailed](https://create.roblox.com/docs/reference/engine/classes/TeleportService) and [Teleport between places](https://create.roblox.com/docs/projects/teleport).

## 7. P0 defect — Dispatched is both active and compaction-terminal

**Severity:** P0 — unresolved transfers can be deleted from the queue's durable participant-exclusion and reconciliation ledger.

QueueRepository currently defines reservationActive as Reserving, Aborting, Committed and Dispatched. This means EnqueueGroup correctly treats Dispatched reservations as still active for duplicate-user exclusion.

But compactTerminalRecords calls Completed, Dispatched and Aborted terminal, and selects them for removal after TERMINAL_RETENTION_SECONDS = 86400 using DispatchedAt as the terminal timestamp.

QueueService AcknowledgeDispatch is called after MatchCoordinator.BeginCompositeTransfer returns success. That method reports that the source-side group transfer was initiated, not that every frozen roster member has arrived. When every per-group dispatch call has been acknowledged, the queue reservation becomes Dispatched. The separate composite MatchRecord can still be PartiallyArrived, Launched or LaunchUnknown; only later does ReconcileCompositeTransfer report Completed and QueueService call CompleteReservation.

Thus a reservation can be active for dedupe/requeue protection, still incomplete in the composite record, yet eligible for 24-hour queue-ledger compaction. Removing it drops participant exclusion and the queue-side reference needed for reconciliation while players remain in an incomplete transfer.

### Required correction

Only these may be compacted:
- Completed reservations whose durable composite record is confirmed terminal and whose exact record revision is stored as completion proof;
- Aborted reservations after every unlock outbox obligation is completed and source group state is reconciled.

Do not compact Committed or Dispatched records based on elapsed time alone. Use a separate archival policy for unresolved/unknown transfers and retain a compact tombstone of every UserId-to-MatchId claim long enough to prevent duplicate queue admission and restore idempotency. A Dispatched reservation must remain active until the worker records successful composite completion or an explicit reviewed terminal-failure disposition.

Add a test that advances time beyond 24 hours while the composite record remains PartiallyArrived/LaunchUnknown and verifies that the reservation is not compacted, dispatch/group identity remains, duplicate user enqueue is rejected and reconciliation can still complete it.

## 8. P1 defect — uncertain durable enqueue triggers unsafe local rollback

**Severity:** P1 — can produce a durable queue ticket with no matching local PartyService queued state.

QueueService.QueueGroup:
1. asks PartyService.QueueGroup to mutate its in-memory group state to Queued and return a full group snapshot;
2. calls QueueRepository.EnqueueGroup with that immutable snapshot;
3. if EnqueueGroup returns false for any reason, it immediately calls PartyService.UnqueueGroup.

QueueRepository._update wraps DataStore UpdateAsync in pcall and returns PersistencePending on an exception. A DataStore request can have an unknown outcome: a backend write may have completed even if the caller did not receive the successful response. If the enqueue did persist but the response was lost, local rollback clears PartyService state while the durable group remains in Q_GLOBAL.

A later worker can select that durable group, but the source lock handler cannot lock a local group still marked unqueued. It will abort and emit unlock work, causing avoidable churn; client and durable state disagree after an uncertain write.

### Required correction

Treat PersistencePending as unknown, not confirmed failure:
- retry EnqueueGroup with the exact same GroupId, GroupGeneration, GroupRevision, LobbyRevision, SourceJobId, member snapshot and original QueuedAt/idempotency identity;
- read back the durable group by exact identity before deciding to roll back;
- make queue admission a replayable operation/intent with deterministic identity;
- only rollback PartyService when the repository confirms a definitive rejection or after an explicit durable cancellation/abort is recorded;
- use an idempotent admission reconciliation loop to repair local/remote discrepancies after source process restart.

The newer party-admission PR #15 emphasized replaying identical tickets and fencing the enqueue/invalidation race. The composite queue branch should cross-reference that safer admission work rather than use immediate rollback on unknown writes.

Roblox DataStore guidance explicitly warns that failures may have unknown write outcomes and recommends ordered retries with exponential backoff and random jitter. [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices).

## 9. P1 — source-group dispatch validates the lobby, but not the exact current PartyService lock

MatchCoordinator.BeginCompositeTransfer verifies:
- source JobId and PlaceId;
- LobbyId and MapId;
- lobby State and revision at least the locked revision;
- every expected member remains in the lobby, is Ready and retains the captured JoinOrder and JoinedAt.

It does not call PartyService to validate that the exact Party/Solo group remains Reserved for the same ReservationId/StartToken/GroupGeneration/LockedGroupRevision with the same locked members immediately before transport. PartyService can mark a reserved group Invalidated through its lobby-change reconciliation when group generation changes due to readiness, map or membership changes.

The durable reservation and dispatch payload contain expected group generation and lock revision, but the source handoff uses a lobby-only check before calling MatchBackend. There is no final read of current source group generation/status at the transport boundary.

**Required correction:** add a server-only PartyService validation API that takes exact GroupId, ReservationId, StartToken, GroupGeneration, LockedGroupRevision, members and source JobId. It must reject invalidated/stale groups immediately before the transfer claim. This is a last-mile source-state revalidation, not a replacement for the durable lock acknowledgement. Test readiness false/true transitions, party membership changes, lobby map changes, leader disconnect, source JobId mismatch and delayed duplicate dispatch.

## 10. P1 — VersionBundle is recorded but not fully enforced at MatchPlace

### What the code does

MatchBackend.PrepareCompositeMatch records MapVersion, VersionBundle from MapCatalog.GetVersionBundle, MatchConfigVersion, MapId and the reserved destination. GetCompositeMatchRecord returns VersionBundle.

However:
- MatchService.InitializeMatch checks MapVersion equals current MapCatalog MapVersion and MatchConfigVersion equals Config, but does not compare the saved VersionBundle with MapCatalog.GetVersionBundle.
- MapLoader.LoadMap(mapId, matchId) takes only MapId and MatchId; it does not receive the frozen composite VersionBundle.
- MapLoader reads template MapVersion and requires it to be a nonempty string, but does not compare it to the frozen composite MapVersion, full catalog VersionBundle or template attributes for objective/resource/recipe/shelter/accessibility/threat-ability revisions.
- No content revision comparison was found between composite record, current MapCatalog and ServerStorage template before objectives, hazards or spawn initialization.

The system pins a version bundle in the record but the runtime consumer validates only one field. A transfer may carry a record whose bundle does not match the actual map template or current authoritative catalogs.

### Required correction

Pass the frozen VersionBundle from the composite record through MatchRuntimeService and MatchService into MapLoader and each subsystem that consumes a versioned catalog/manifest. Compare all fields exactly against:
- immutable MapCatalog version definition;
- ServerStorage map template attributes or manifest;
- ObjectiveGraph/compiler version;
- item and recipe catalogs;
- resource node set;
- shelter regions;
- Threat ability catalog;
- accessibility profile.

Reject before mutating Workspace or enabling match controls if any required version is missing, TBD or mismatched. Persist the matched bundle in the match record/result for auditability.

All five map catalog entries currently remain RuntimeReady=false and all required version fields include TBD; no map becomes launchable through this queue branch.

## 11. P2 — single global hot key, two-second polling, no startup jitter

QueueService uses:
- one queue DataStore key Q_GLOBAL for all five MapIds;
- WORKER_POLL_SECONDS = 2;
- WORKER_LEASE_SECONDS = 30;
- every active WaitingRoom server creates QueueService and begins the same polling loop;
- no randomized initial delay or bounded jitter is implemented in the loop.

For S active WaitingRoom servers, a simple lower-bound lease-acquisition estimate is approximately S × 30 UpdateAsync attempts per minute to the same Q_GLOBAL key, before reads, separate lease renewals, group enqueue/removal, lock acknowledgements, dispatch claims/acks, unlock acks and terminal compaction. This is a source-derived request estimate, not measured load.

The current active worker also immediately calls RenewWorkerLease after AcquireWorkerLease in every successful RunWorkerOnce cycle, adding another write to the same global key before processing queue state.

Roblox DataStore best practices recommend reducing unnecessary polling and using random initial delays and bounded jitter for recurring polling/retry work. UpdateAsync consumes both read and write budgets. MessagingService limits are also finite; the design uses four fixed topics, each subscribed by every lobby server.

### Required scale work

- Add randomized initial worker delay and bounded jitter between cycles.
- Avoid immediate redundant renewal after a lease has just been acquired; renew at a fraction of lease duration and before long work/commits.
- Back off on PersistencePending/Throttled outcomes with bounded exponential delay and jitter.
- Size Q_GLOBAL based on measured request budgets, serialized record sizes, p95/p99 UpdateAsync latency and live lobby-server counts.
- Measure contention as map queues increase; consider sharding by MapId only if the design still preserves global atomic group/user uniqueness.
- Evaluate MemoryStore only as an ephemeral high-throughput discovery/queue layer; durable reservations, destinations, arrivals, terminal outcomes and user exclusion must remain recoverable from DataStore.

Current limits (128 groups, 32 reservations, 64 dispatch entries, 64 unlock entries) are prototype guardrails and have no load-test evidence.

References:
- [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [DataStore limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [MemoryStore queues](https://create.roblox.com/docs/cloud-services/memory-stores/queue)
- [MessagingService](https://create.roblox.com/docs/reference/engine/classes/MessagingService)

## 12. Test gap assessment

Current v2 queue test registration:
- MatchmakingQueueRepositoryV2Test: eight in-memory repository cases.
- MatchmakingQueueServiceTest: three service-double cases.
- MatchmakingPolicyTest: separate policy cases.
- No registered MatchBackendCompositeTransferTest.
- No registered MatchCoordinatorCompositeDispatchTest.
- No registered composite MatchArrivalService end-to-end test.
- No registered PartyService + source-group lock invalidation + dispatch integration test.
- No registered MatchRuntime full-role assignment cardinality/spawn coverage test.
- No exact multi-server shared-topic claim-order test.
- No TeleportInitFailed per-player retry/recovery test.
- No 24-hour unresolved reservation compaction test.
- No version-bundle/template parity test.
- No worker polling/jitter or DataStore load/throughput test.

### Mandatory suites before promotion

| Suite | Required cases |
|---|---|
| CompositeRoleAssignmentParityTest | Every roster member gets exactly one role; SurvivorOnly Party users become Survivors; exactly one eligible solo becomes Threat; spawn and objective roster equal frozen roster |
| QueueDispatchWrongServerClaimTest | Wrong lobby server receives global topic before actual source; wrong source cannot claim/renew outbox lease; exact source claims once |
| CompositePlayerTeleportRetryTest | InitFailed persists; retry same reserved destination; successful arrivals excluded; duplicate events idempotent |
| CompositeGroupPartialArrivalRecoveryTest | partial arrival, failure subset, unknown submission, server restart, retry ownership and eventual RosterCompleted |
| QueueDispatchedRetentionTest | Dispatched plus partial/unknown composite transfer survives >24h; duplicate user cannot queue |
| QueueAdmissionUnknownOutcomeTest | Enqueue UpdateAsync mutates then throws; PartyService state stays reconcilable; same ticket replay resolves outcome; invalidation race never resurrects |
| SourceGroupLockRevalidationTest | exact PartyService reservation/token/generation/revision is checked immediately before TeleportAsync |
| MapVersionBundleParityTest | composite record, catalog, template and objective/resource/recipe/shelter/Threat/accessibility catalogs match exactly |
| QueueGlobalHotKeyLoadTest | realistic lobby count, queue depth, budget, contention, jitter, backoff and outbox growth |
| CompositeMatchEndToEndTest | 1v1, Party+solo mix, multi-party 12-player roster, failed-player retry, full RosterCompleted, profile readiness and MatchService start exactly once |

Service doubles and deterministic state tests must be complemented by staging-place tests with isolated DataStore names, live MessagingService, TeleportService and reserved servers.

## 13. Current release gates

| Gate | Candidate branch status | Release impact |
|---|---|---|
| Party-aware group model | Implemented | Positive |
| Worker and source group locks | Composed | Needs dispatch ownership correction |
| Threat eligibility | Candidate filtering present | P0 assignment omission for parties |
| Composite match record | Implemented | Needs version-bundle parity |
| Cross-server dispatch | Global topic, claim before source validation | P0 wrong-server claim |
| Partial player transfer recovery | Failure recorded | P0 retry path absent |
| Queue reservation retention | 24h compaction includes Dispatched | P0 unresolved transfer may be deleted |
| Queue admission unknown outcome | Immediate local rollback after persistence error | P1 consistency risk |
| Source group final lock check | Lobby revision/membership only | P1 lock revalidation gap |
| MatchPlace runtime consumer | Composed before arrivals | Positive |
| All-five maps | RuntimeReady=false; versions TBD | Hard blocked |
| Published PlaceIds | LobbyPlaceId=0, MatchPlaceId=0; Config rejects | Hard blocked |
| Actions CI | No run for exact branch head | Verification missing |
| Studio/live tests | Not performed | Verification missing |

**Overall verdict: NOT READY FOR MERGE OR RELEASE.** This branch is the most complete party-aware composite queue candidate found so far, but role assignment, source dispatch ownership, partial transfer retry and reservation retention must be corrected first. Map version enforcement and owner PlaceId configuration also remain hard gates.

## 14. Recommended correction order

1. Fix RoleService assignment construction so every roster member is assigned; only Threat candidacy is filtered by RoleEligibility.
2. Fix dispatch routing/claim order so only the exact source JobId can claim the dispatch lease.
3. Implement durable per-player TeleportInitFailed and partial-arrival retry using the exact same reserved destination and attempt correlation.
4. Stop compaction of Dispatched reservations until composite arrival/result terminal state is confirmed; retain dedupe tombstones.
5. Replace immediate PartyService rollback on uncertain enqueue with same-ticket replay/read-after-uncertain-write reconciliation.
6. Revalidate exact PartyService group lock at the source transport boundary.
7. Enforce the full VersionBundle against MapCatalog and map template/compiled manifests before mutating runtime.
8. Add fault-injection, multi-server and full-roster tests, then run Actions and Studio staging.
9. Supply actual published PlaceIds and verify the multi-place experience; leave all maps blocked until content/version readiness is approved.

## 15. Official Roblox platform references checked 27 December 2026

- [TeleportService API](https://create.roblox.com/docs/reference/engine/classes/TeleportService): TeleportInitFailed fires for each member of a failed group transfer, and its TeleportOptions parameter is usable to retry to the same destination.
- [Teleport between places](https://create.roblox.com/docs/projects/teleport): TeleportAsync can return successfully while a teleport later fails and triggers TeleportInitFailed; protect calls and reconcile.
- [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices): UpdateAsync is recommended for shared mutable state; write outcomes can be uncertain; use ordered retries, exponential backoff, jitter and avoid synchronized polling.
- [MessagingService API](https://create.roblox.com/docs/reference/engine/classes/MessagingService): topics deliver to subscribers using best-effort messaging; delivery is not guaranteed, so durable records must remain authoritative.
- [MemoryStore queues](https://create.roblox.com/docs/cloud-services/memory-stores/queue): queue item invisibility timeout reduces concurrent processing; default is 30 seconds and unremoved items reappear for retry.
- [MemoryStoreQueue API](https://create.roblox.com/docs/reference/engine/classes/MemoryStoreQueue): items must be explicitly removed before invisibility timeout; processing and removal should be paired with durable authoritative state.

## 16. Audit completion checklist

- [x] Found the OD-067 composite QueueService branch and verified ancestry.
- [x] Verified no GitHub Actions run exists for the exact branch head.
- [x] Verified no PR found for this branch.
- [x] Read QueueService, QueueRepository schema v2, MatchBackend composite transfer, MatchCoordinator source validation, RoleService, MatchService, MapLoader and both bootstrap compositions.
- [x] Confirmed party/solo role eligibility is passed from MatchService to RoleService.
- [x] Identified missing Survivor assignments for SurvivorOnly Party members.
- [x] Identified global dispatch topic and outbox claim before source-server validation.
- [x] Identified no composite InitFailed retry consumer or partial-transfer recovery routine.
- [x] Identified Dispatched retention/compaction contradiction.
- [x] Identified immediate local rollback after uncertain durable EnqueueGroup failure.
- [x] Identified missing final PartyService lock-state revalidation in MatchCoordinator.
- [x] Identified VersionBundle stored but not fully enforced by MatchService/MapLoader.
- [x] Confirmed full MatchPlace runtime consumer starts before arrivals.
- [x] Confirmed five maps are still RuntimeReady=false and version fields TBD.
- [x] Confirmed PlaceId zero sentinels are rejected by Config.Validate.
- [ ] Implement all P0/P1 corrections on the candidate branch.
- [ ] Register and execute full composite integration/fault-injection suites.
- [ ] Run GitHub Actions validation on the candidate head.
- [ ] Run Roblox Studio and live multi-server staging verification.
- [ ] Load-test the shared Q_GLOBAL key and worker cadence before production.

Related vault references:
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Queue Worker Branch Reconciliation Party Eligibility Completion Outbox and Storage Scaling]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]
- [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]
- [[Architecture/MatchPlace Composition and Lifecycle Design]]
- [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]

Ruined Season — every frozen participant must be assigned, every group dispatch must belong to its source, every failed arrival must remain recoverable, and no incomplete reservation may expire into requeue.
