# 101 — OD-069 Existing Forming Match Fill: Roblox Platform and Source Cross-Reference

**Date:** 2026-12-27  
**Status:** OD-069 policy, durable queue worker and source lock adapter are authored and composed in WaitingRoomBootstrap. Phase A transfer persistence extraction and per-player attempt/LaunchUnknown safeguards are authored in both place bootstraps. Runtime/dispatch remains incomplete; tests are unexecuted.  
**Implementation branch:** enginejank-arch/Afterlife — codex/rs-od069-existing-forming-fill ([draft PR #56](https://github.com/enginejank-arch/Afterlife/pull/56))  
**Stack:** PR #10 durable queue foundation → PR #15 party-aware admission → OD-069 Forming-match increment.

## 1. Executive result

The approved OD-069 population-first rule is now represented in two layers of source code:

1. MatchmakingPolicy.SelectExistingFormingMatch sorts eligible queued groups by QueuedAt, then stable GroupId, and selects an existing compatible Forming reservation before the caller creates a new roster. Existing Forming reservations are considered by CreatedAt then MatchId.
2. MatchmakingQueueRepository now supports a durable Forming reservation lifecycle:
   - a reservation can begin with a single solo participant or a whole eligible party;
   - OpenFormingReservation moves a fully source-locked reservation from Reserving to Forming;
   - AppendReservationGroups atomically adds complete queued groups to an existing Forming reservation;
   - queue generation and the original cohort start time remain stable while the roster is filled;
   - worker lease takeover re-fences Forming reservations;
   - lock requests and acknowledgements remain valid while Forming;
   - a whole party cannot consume the final slot if no solo ControllerOrSurvivor candidate exists;
   - CommitReservation allows a full 12-player roster immediately, or a valid 2–11 player roster only once the original 30-second fill deadline is reached.
   
The code does not assign roles. PartyService creates server-derived role eligibility: premade parties are SurvivorOnly and solos are ControllerOrSurvivor. RoleService remains the sole role-assignment authority. No role-choice/ticket/preference fields are accepted by the new policy selector.

## 2. Owner decision cross-reference

| Decision | Binding requirement | Source location |
|---|---|---|
| OD-060 | 2–12 match participants; exactly one human Threat Controller; 12-player target; 30-second fill window; launch full roster early or valid underfilled roster at expiry | MultiplayerConfig, MatchmakingPolicy, MatchmakingQueueRepository |
| OD-064 | Every map supports 1v1 | MatchmakingConfig minimum 2; existing MatchPlace map/runtime gates still block non-ready maps |
| OD-065 | Whole groups indivisible; fill compatible Forming matches before new matches | MatchmakingPolicy.SelectExistingFormingMatch; MatchmakingQueueRepository.AppendReservationGroups |
| OD-066 | Social lobby 1–24, match 2–12; no whole-lobby auto-split | MapCatalog/MultiplayerConfig/LobbyPolicy and PartyService group snapshots |
| OD-067 | Parties of 2–3 are Survivor-only; reserve one controller slot; active backfill only under explicit BackfillOpen | PartyService role eligibility, MatchmakingPolicy and queue repository slot gate |
| OD-068 | Independent post-match continuation consent and fresh MatchIds/roles | Not implemented by this increment |
| OD-069 | Unified population-first queue; no player role choice; RoleService assigns roles | MatchmakingPolicy selector and Forming repository lifecycle; no role UI/API added |

## 3. Roblox platform research and architectural consequences

### 3.1 Durable queue state versus ephemeral coordination

The existing PR #10 implementation uses a single DataStore key (Q_GLOBAL) as the durable queue/reservation ledger, with UpdateAsync as its per-key serialization boundary. This is materially different from a MemoryStore-only queue.

Roblox describes DataStores as persistent across sessions and MemoryStores as high-throughput, low-latency temporary storage shared across live servers. Roblox lists matchmaking queues as a MemoryStore use case, but the project currently needs durable source-group lock acknowledgements, worker fencing, abort/unlock outboxes and dispatch obligations. Replacing the durable Q_GLOBAL ledger with an ephemeral MemoryStore queue would lose important recovery semantics unless the durable state machine remained authoritative.

MemoryStoreQueue reads are temporarily invisible rather than deleted; items require explicit RemoveAsync and can become visible again after an invisibility timeout. Workers must therefore be idempotent. MemoryStoreSortedMap and MemoryStoreHashMap UpdateAsync provide per-key read/modify/write, not a transaction across multiple keys. These facts support the project's current preference for a single durable ledger and explicit idempotency/fencing, but the single-key ledger's throughput and DataStore request-budget limits must be measured before production.

### 3.2 Cross-server source locks

The durable repository already records each group's SourcePlaceId and SourceJobId and exposes pending lock requests. The source-side RPC adapter is authored at src/server/Services/MatchmakingQueueMessagingAdapter.lua and is composed/started by WaitingRoomBootstrap. MatchmakingQueueWorker publishes pending lock/unlock requests to the exact source JobId, while each source server invokes PartyService.LockQueueGroup/ReleaseQueueGroup and writes worker-fenced acknowledgements to the durable repository. Requests include expected lobby/group revision and generation. The worker polls the durable ledger every cycle, so MessagingService is not the source of truth; missed notifications are replayed from pending lock/unlock state. A worker must never mutate another server's in-memory LobbyService/PartyService state directly.

MessagingService is best-effort delivery (typically 1–2 seconds), with topics limited to 1–80 characters and messages to 1 KiB. The source adapter uses a short per-JobId topic and small group-lock payloads. MessagingService can be used as a wake-up/transport hint, but it cannot be the sole durable record. The repository must remain the source of truth and the worker must recover pending requests by polling after missed messages or restart. The adapter's source subscriptions are not yet composed in WaitingRoomBootstrap.

### 3.3 Transfer and destination trust

TeleportService:TeleportAsync is server-side. TeleportData is client-visible and is not a secure source of role, currency, inventory, roster or match authority. The final subset roster and role eligibility must be frozen in the durable match record; MatchPlace must validate arrival against that record, the reserved server identity and the exact participant set.

Phase A MatchRecordRepository is ported into src/server/Services/MatchRecordRepository.lua and injected into both WaitingRoomBootstrap and MatchPlaceBootstrap. MatchBackend no longer constructs a DataStore or calls GetAsync/UpdateAsync directly; the repository is the sole writer of the legacy AFTERLIFE_MatchTransfers_v1 / L_<LobbyId> record. This is the approved compatibility-preserving Phase A extraction; tests are authored but not executed, so Phase A is not yet proven stable.

The queue worker commits reservations and writes one dispatch outbox item per selected source group, but does not consume those dispatch items. Current MatchBackend remains LobbyId/StartToken and whole-lobby snapshot based; it cannot safely prepare multiple party/solo groups selected from shared social lobbies as one composite MatchId. OD-003 explicitly defers Phase B attempt-history shape until Phase A is stable; no composite record or concurrent MatchId pointer is fabricated before the migration/evaluation gate. No launch is reported complete until a reviewed composite transfer/admission path exists.

### 3.4 Role authority and party eligibility

The project branch's RoleService accepts server-supplied role eligibility by user ID. PartyService derives the eligibility from authoritative group membership: party members are SurvivorOnly and solos are ControllerOrSurvivor. The MatchmakingPolicy copies only validated server-authored group fields. OD-069 does not create role tickets or preferences, and the client cannot choose a role.

### 3.5 Runtime readiness

The shared MapCatalog contains the five approved V1 identities, but all five entries remain RuntimeReady=false. Identity and policy correctness do not make a map playable. MatchmakingQueueRepository rejects reservation start when the selected map is not runtime-ready. The queue remains fail-closed until maps and the MatchPlace runtime satisfy their manifests and readiness gates.

## 4. Exact code changes

- src/server/Services/MatchmakingPolicy.lua
  - rejects player role-choice fields in group snapshots;
  - selects existing compatible Forming matches first;
  - orders candidate queue groups by queue age and matches by Forming creation time;
  - enforces map compatibility, whole-group fit, reserved solo Controller candidate slot, no role assignment, no active backfill.
- src/server/Services/MatchmakingQueueRepository.lua
  - allows one-player initial reservation state;
  - stores QueueGeneration and cohort CreatedAt anchored to oldest selected queue time;
  - opens fully locked reservations as Forming;
  - appends whole queued groups atomically before the 30-second deadline;
  - preserves original fill deadline;
  - supports lease re-fencing, pending locks, acknowledgements, abort and commit while Forming;
  - prevents underfilled commit before deadline; full 12 may commit immediately.
- tests/MatchmakingPolicyTest.server.lua
  - 13 authored deterministic cases.
- src/server/Services/MatchmakingQueueMessagingAdapter.lua
  - source JobId-scoped lock/unlock subscriptions, outbound publication, PartyService mutation on the owning server, and repository acknowledgements fenced by worker ID/generation; the module is authored but not yet composed by WaitingRoomBootstrap.
- src/server/Services/MatchmakingQueueWorker.lua
  - single-writer lease/poll loop, durable lock/unlock replay, Forming reservations, existing-match fill, new reservation creation and full-12 / 30-second commit gate; composed in WaitingRoomBootstrap.
- src/server/Services/MatchRecordRepository.lua
  - Phase A sole-writer extraction preserving legacy transfer store/key/schema; injected into both place bootstraps.
- src/server/Services/MatchBackend.lua
  - TeleportInitFailed fifth-argument TeleportOptions/GetTeleportData correlation, durable per-user attempt IDs, LaunchUnknown and one-player retry to same ReservedServerId.
- tests/MatchmakingQueueMessagingAdapterTest.server.lua, MatchmakingQueueWorkerTest.server.lua, MatchRecordRepositoryTest.server.lua and MatchBackendTransferAttemptTest.server.lua
  - 6, 3, 7 and 8 authored/registered cases respectively; none executed.
- tests/MatchmakingQueueRepositoryV2Test.server.lua
  - 10 authored deterministic cases, including Forming append and reserved controller slot.
- tests/MatchmakingQueueMessagingAdapterTest.server.lua
  - 5 authored source identity, worker fence, lock/unlock and teardown cases.
- Design/MatchmakingImplementationStatus.md and README.md
  - synchronized with the source implementation boundary.

## 5. Cross-branch owner-authority conflict requiring reconciliation

Open source PR #32 (branch codex/rs-party-continuity-snapshot) claims an OD-070 approval under which party membership does not disqualify a player from being selected as Threat. It explicitly differs from canonical OD-067, which defines premade parties as Survivor-only groups. A search of the canonical Obsidian approval register and vault decision corpus returns no OD-070 entry; the current canonical register contains OD-001 through OD-069 only.

This implementation branch intentionally follows the canonical owner register: party groups are SurvivorOnly, solo participants are ControllerOrSurvivor, and no player may choose/request/ticket either role. Do not merge PR #32's OD-070 role-eligibility change into this queue branch unless the Project Owner records OD-070 in the canonical approval register or explicitly resolves the conflict. The OD-069 no-player-role-choice rule remains binding either way.

## 6. Remaining blockers before public matchmaking

1. Published PlaceIds remain zero sentinels and all five maps remain RuntimeReady=false; production matchmaking is fail-closed.
2. The worker commits group reservations and persists per-source-group dispatch outboxes, but it does not consume dispatches or prepare composite MatchId transfers.
3. MatchBackend remains the legacy LobbyId/StartToken whole-lobby API. Composite MatchId storage and subset-roster transfer remain gated by OD-003 Phase B until Phase A is verified stable.
4. Production client queue status/cancel/recovery UI is unfinished.
5. Full MatchPlace gameplay composition, map runtime and arrival verification remain incomplete.
6. Run Luau parsing/type analysis and the 58 registered service-double cases, followed by Roblox Studio, multi-server, restart/fault-injection and published test-universe TeleportService tests. None are complete.

## 7. Official Roblox Creator Hub references

- Memory Stores: https://create.roblox.com/docs/cloud-services/memory-stores
- Memory Store Queue: https://create.roblox.com/docs/cloud-services/memory-stores/queue
- Memory Store Sorted Map: https://create.roblox.com/docs/cloud-services/memory-stores/sorted-map
- MemoryStoreHashMap API: https://create.roblox.com/docs/reference/engine/classes/MemoryStoreHashMap
- Data Stores: https://create.roblox.com/docs/cloud-services/data-stores
- DataStoreService API: https://create.roblox.com/docs/reference/engine/classes/DataStoreService
- Teleport between places: https://create.roblox.com/docs/projects/teleport
- TeleportOptions API: https://create.roblox.com/docs/reference/engine/classes/TeleportOptions
- MessagingService API: https://create.roblox.com/docs/reference/engine/classes/MessagingService
- Remote events and callbacks: https://create.roblox.com/docs/scripting/events/remote
- Luau type checking: https://create.roblox.com/docs/luau/type-checking

## 8. Verification truth

- [x] OD-069 policy and repository code authored.
- [x] Forming-match policy tests authored (13 cases).
- [x] Forming reservation repository tests authored (10 cases).
- [x] Source lock/unlock adapter tests authored and registered (6 cases; not executed).
- [x] Durable matchmaking worker authored, tested and composed (3 cases; not executed).
- [x] Phase A MatchRecordRepository extracted, injected into both place bootstraps and tested (7 cases; not executed).
- [x] MatchBackend transfer attempt correlation, LaunchUnknown and one-player retry safeguards authored (8 cases; not executed).
- [x] Source lock/unlock MessagingService adapter and 5 contract tests authored/registered (adapter not yet composed).
- [x] Source implementation status and README reconciled.
- [ ] Luau parser/type analysis executed.
- [ ] All 58 registered deterministic service-double cases executed in Roblox Studio.
- [ ] Cross-server MessagingService and reservation worker executed.
- [ ] Composite transfer and MatchPlace runtime verified.
- [ ] Published test-universe multi-server and partial-arrival tests completed.

No test, Studio, multi-server or live matchmaking success is claimed by this note.


## 2026-12-28 platform API refresh and queue-worker stack update

**Refresh basis:** official Roblox Creator Hub reference pages re-checked on 2026-12-28. This section supplements the dated source/architecture observations above; it does not change OD-060–OD-069 or approve new policy.

### Reserved-server routing

The current [TeleportOptions API](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions) confirms:
- `ReservedServerId` accepts a developer-supplied identifier; a GUID may be generated server-side with `HttpService:GenerateGUID(false)`.
- The first teleport using a new ID creates the reserved server; reusing the same ID routes later teleports to that same reserved server.
- `ReservedServerId` is mutually exclusive with other server-routing fields, including `VipServerId`, `ReservedServerAccessCode`, `ShouldReserveServer` and `ServerInstanceId`.
- The old `ReservedServerAccessCode` and `ShouldReserveServer` fields are deprecated.

The [TeleportService API](https://create.roblox.com/docs/reference/engine/classes/TeleportService) confirms `TeleportAsync` is server-only, supports up to 50 players per call, and `TeleportInitFailed` fires once per player when a group teleport fails to start. The event supplies retry TeleportOptions; a retry must still be correlated to the exact durable player attempt and current match/group state. The [Teleport between places guide](https://create.roblox.com/docs/projects/teleport) explains that TeleportData is not a substitute for authoritative server state.

**Architecture consequence:** PR #121's additive `M_<MatchId>` record and one persisted `ReservedServerId` reused by multiple source-group teleports are aligned with the current API. The durable record, not TeleportData or the messaging event, must determine roster, map, group, source and attempt authorization.

### MessagingService reliability

The current [MessagingService API](https://create.roblox.com/docs/reference/engine/classes/MessagingService) states delivery is best-effort and not guaranteed; typical delivery is around 1–2 seconds. The current documented limits include a 1 KiB message size, topic names of 1–80 characters, per-server publish budgets, per-topic receive budgets and per-server subscription limits.

**Architecture consequence:** Q_GLOBAL and its reservation/dispatch outboxes must remain authoritative. MessagingService can wake or route work but cannot be the only record of a lock, unlock or dispatch obligation. Polling/reconciliation after missed messages is required. Keep payloads small and avoid unbounded per-player subscriptions.

### DataStore UpdateAsync semantics

The current [GlobalDataStore API](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore) confirms `UpdateAsync` re-reads current state and may invoke the transform callback again when concurrent updates occur. The callback cannot yield; returning nil cancels the write. `UpdateAsync` consumes both read and write budget, unlike `SetAsync`.

**Architecture consequence:** queue/transfer repository transforms must be deterministic, side-effect-free and non-yielding. Generate operation IDs and external side effects outside the callback, persist idempotency identity in the record, and reconcile unknown writes by reading durable state before replay. The one-key Q_GLOBAL ledger is a serializing boundary for that key, not a cross-key transaction; throughput and request-budget behavior still require staging load tests.

### Current implementation stack status

The canonical vault's live draft PR stack is now:
`#102 → #109 → #115 → #118 → #119 → #121 → #123 → #125 → #126`.

PR #125 contains the durable PartyService group queue worker; PR #126 wires queue/unqueue remotes and starts the worker in WaitingRoomBootstrap. These are source-present on unmerged draft branches. They are not runtime-verified. PR #126's server action path exists, while lobby client queue controls/status presentation remains incomplete.

The five V1 MapCatalog entries on this stack remain `RuntimeReady=false`. The queue service rejects groups for non-ready maps and the worker excludes them. This fail-closed state is correct: do not enable queue admission by changing readiness flags. Each map must pass the full authored-content, manifest, interaction, gameplay and Studio acceptance gates first.

### Sources

- [Roblox Creator Hub — TeleportOptions](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions)
- [Roblox Creator Hub — TeleportService](https://create.roblox.com/docs/reference/engine/classes/TeleportService)
- [Roblox Creator Hub — Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [Roblox Creator Hub — MessagingService](https://create.roblox.com/docs/reference/engine/classes/MessagingService)
- [Roblox Creator Hub — GlobalDataStore](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore)

**Evidence boundary:** official API documentation was reviewed. No live service call, DataStore concurrency test, MessagingService delivery test, TeleportAsync execution or Roblox Studio test was performed by this research refresh.


## 2026-12-28 QA emulator boundary refresh

The current AFTERLIFE QA workflow uses the third-party [pigxity-games/lune-test](https://github.com/pigxity-games/lune-test) runner. Its own documentation describes a fake Roblox environment and explicitly warns that some classes do not fully imitate Roblox counterparts, not all Instance subclasses are supported, and it is not the Studio runtime (no physics simulation or real networking/replication). See its [README and limitations](https://github.com/pigxity-games/lune-test) and [fake Instance implementation](https://github.com/pigxity-games/lune-test/blob/main/src/fake/Instance.lua).

The fake Instance implementation constructs Instances as Lua tables with a custom metatable. It does not define an Instance __type override on that metatable. Therefore a production check that depends on Roblox typeof(instance) == Instance can reject a fake Model in this emulator even when IsA(Model) is supported. This was observed in Agent 1's GameplayRuntimeFactory test: the test received MapTemplateUnavailableForResourceCompilation until the trusted MapLoader return was checked through its IsA(Model) contract inside pcall. Production still fails closed for nil/non-Model templates; no client input controls this object.

**Test classification rule:**
- Missing fake classes and scheduler/yield failures are blocked by emulator capability, not passed.
- A source/test assertion failure remains failed until a source defect, fixture mismatch or harness limitation is proven.
- Do not weaken production validation simply to make a fake environment green. Prefer narrow dependency injection or a trusted API contract when the emulator representation differs from the Roblox engine.
- Use Roblox Studio for real Instance class behavior, BindableEvent/StringValue/DataStoreGetOptions, scheduler/event ordering, physics, teleport, DataStore and MessagingService behavior. Studio tests themselves still require explicit environment configuration and evidence.

### Current QA evidence

Integrated AFTERLIFE workflow #52278143040 on commit 131bcfacba6d0bbe4562fb13cadc534210227ce4 completed with 36/79 Lune tests passed, 20 failed and 23 blocked. The 23 blocked cases classify as 19 unsupported fake Instance classes and 4 scheduler/yield emulation limitations. The 20 failures classify as 2 table-freeze/immutability, 11 assertion/contract and 7 runtime failures. Luau compilation, all three Rojo builds, project mapping/test registration and advisory diagnostics passed. Overall result remains NO-GO; the full artifact and per-script logs are retained in GitHub Actions run #52278143040, artifact 18041868199.

A newer QA workflow #52278323908 is in progress on the next integration head 1ffcb5ca5a2ea6a6f9d6ef055357a922671bb17a; do not apply the 36/79 result to that newer commit until it completes.


### QA refresh: latest integrated head

The next integrated AFTERLIFE QA workflow #52278323908 has completed on commit 1ffcb5ca5a2ea6a6f9d6ef055357a922671bb17a. Result remains 36/79 passed, 20 failed, 23 blocked. Luau compilation, Rojo builds, project mapping/test registration and advisory diagnostics passed; Lune failed. Artifact ID 18043192073. The two Agent 1-owned runtime tests remain passing. The latest ThreatService/ThreatFiveMapOrchestration failure now reports ThreatRuntimeMissing:DestroyMatch after the Threat runtime update; Threat ability reservation tests still fail. The current integrated head remains NO-GO. Do not reuse the previous 36/79 result for any later commit without a new run.
