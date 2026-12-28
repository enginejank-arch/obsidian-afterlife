# 101 — OD-069 Existing Forming Match Fill: Roblox Platform and Source Cross-Reference

**Date:** 2026-12-27  
**Status:** Source implementation increment authored; worker and runtime integration incomplete.  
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

The durable repository already records each group's SourcePlaceId and SourceJobId and exposes pending lock requests. The source-side RPC adapter is now authored at src/server/Services/MatchmakingQueueMessagingAdapter.lua. It subscribes to per-JobId lock/unlock topics, validates the source PlaceId/JobId, calls PartyService.LockQueueGroup/ReleaseQueueGroup on the owning server, and writes fenced acknowledgements to the durable repository. The repository lock-request payload now includes expected group revision and generation. The adapter is registered in the test project but is not yet composed in WaitingRoomBootstrap or invoked by a worker. The missing integration is the worker/poller that publishes requests to the exact source JobId and replays them after missed messages/restart. A worker must never mutate another server's in-memory LobbyService/PartyService state directly.

MessagingService is best-effort delivery (typically 1–2 seconds), with topics limited to 1–80 characters and messages to 1 KiB. The source adapter uses a short per-JobId topic and small group-lock payloads. MessagingService can be used as a wake-up/transport hint, but it cannot be the sole durable record. The repository must remain the source of truth and the worker must recover pending requests by polling after missed messages or restart. The adapter's source subscriptions are not yet composed in WaitingRoomBootstrap.

### 3.3 Transfer and destination trust

TeleportService:TeleportAsync is server-side. TeleportData is client-visible and is not a secure source of role, currency, inventory, roster or match authority. The final subset roster and role eligibility must be frozen in the durable match record; MatchPlace must validate arrival against that record, the reserved server identity and the exact participant set.

The existing MatchBackend is keyed around LobbyId/StartToken and the original lobby snapshot. It does not yet provide the required composite MatchId record and subset-roster transfer facade for selected party/solo groups. The dispatch outbox is persisted but not consumed. No launch should be reported complete until the composite transfer/admission path exists.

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
- tests/MatchmakingQueueMessagingAdapterTest.server.lua
  - 5 authored/registered contract cases for exact source identity, fenced lock acknowledgements, unlock acknowledgement and teardown.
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

1. Implement and compose a durable MatchmakingQueueWorker that invokes the policy selector and repository lifecycle.
2. Compose the source MessagingService adapter, then add worker publication, durable polling, missed-message replay and restart recovery.
3. Implement a composite MatchId record repository and MatchBackend V2 subset-roster transfer facade while preserving legacy L_<LobbyId> records.
4. Consume dispatch outbox with per-player transfer attempt IDs, LaunchUnknown recovery, partial-arrival reconciliation and source completion.
5. Complete production client queue controls/status/recovery UI.
6. Complete MatchPlace composition and verify RoleService, map runtime, objectives, rewards and arrival readiness.
7. Execute Luau parsing/type analysis, registered Studio contract tests, multi-server race/restart/fault injection, TeleportService tests in a published test universe, and human playtests only after prior readiness gates.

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
- [x] Source lock/unlock adapter tests authored and registered (5 cases; not executed).
- [x] Source lock/unlock MessagingService adapter and 5 contract tests authored/registered (adapter not yet composed).
- [x] Source implementation status and README reconciled.
- [ ] Luau parser/type analysis executed.
- [ ] Tests executed in Roblox Studio.
- [ ] Cross-server MessagingService and reservation worker executed.
- [ ] Composite transfer and MatchPlace runtime verified.
- [ ] Published test-universe multi-server and partial-arrival tests completed.

No test, Studio, multi-server or live matchmaking success is claimed by this note.
