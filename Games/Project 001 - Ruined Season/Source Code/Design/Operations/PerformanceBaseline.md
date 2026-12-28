# Ruined Season — Performance Baseline and Live Operations

**Prepared:** 2026-12-28  
**Workstream:** Agent 8 — Performance and Live Operations  
**Canonical source:** This vault's `Games/Project 001 - Ruined Season/Source Code/` tree  
**Implementation branch:** `agent-8/canonical-performance-implementation-v2`  
**Draft review:** [PR #146 — Agent 8 performance diagnostics and live-ops baseline](https://github.com/enginejank-arch/obsidian-afterlife/pull/146)  
**Evidence state:** Static branch review, opt-in instrumentation and authored Studio stress tests. No runtime performance target is claimed as met.

## 1. Executive status

This branch adds disabled-by-default diagnostics, removes repeated full-graph and ledger scans from ObjectiveService, indexes public lobby discovery, instruments persistence/transfer/matchmaking hot paths, replaces the durable match-record FIFO's O(n) front-removal with head/tail cursors, and repairs the standalone QA Rojo mapping.

The wider project remains a multi-branch integration. The canonical Source Code tree reviewed here is not yet the complete gameplay runtime:
- the canonical WaitingRoom and MatchPlace bootstraps do not yet compose the full matchmaking/MatchPlace integration now being developed on Agent 1's draft branch;
- the canonical MapLoader still accepts only ForgottenValley and HollowForest;
- Agent 3's five-map branch contains source manifests, content compilers and Studio greybox tooling, but its own validation report says no physical production map packages or ServerStorage templates are verified and all maps remain RuntimeReady=false;
- Agent 4's client implementation is in a separate draft branch and is presentation-first; client device/runtime measurements are not available;
- Agent 5's expanded test mapping is in a separate QA branch. This Agent 8 branch maps six local regression/stress tests but has not executed them in Studio;
- Agent 7's per-UserId serialized, token-fenced persistence implementation is in a separate draft branch and is not yet the canonical Source Code copy.

**No measured server frame time, client FPS, memory, map clone duration, network throughput, DataStore latency, budget headroom or live player concurrency result is available.**

## 2. Scope and repository truth

The canonical source folder is the authority; the historic `enginejank-arch/Afterlife` repository is a derived export target, not the source to author first.

### Current canonical Source Code branch

- `default.project.json` and `match.project.json` map server code, not `tests/`.
- `test.project.json` is now a separate test project that maps `src/server/Services` and six server test scripts. The previous main mapping referenced eleven other test paths that did not exist in the canonical source tree at this base; this branch removes those stale references pending integration of the real expanded Agent 5 test sources.
- Active canonical server code contains no `RunService.Heartbeat` loop. Older audio prototype Heartbeat loops are not part of the active mapped runtime.
- No current canonical production `src/client` tree is mapped in the reviewed Source Code baseline.
- Canonical `MapLoader.lua` supports ForgottenValley and HollowForest only. It expects server-authored map templates with survivor spawns, a controller spawn, objective definitions, resource spawns and shelter zones.
- Canonical `MatchPlaceBootstrap` has not yet composed the complete gameplay factory/runtime graph.

### Current Agent 1 integration branch (derived repository draft PR #69)

The newer Agent 1 draft contains a full MatchPlace startup/runtime factory and a ShutdownCoordinator. Its WaitingRoom bootstrap constructs PartyService, MatchmakingQueueRepository and MatchmakingQueueAdmissionService, but explicitly injects `DispatchConsumerReady = false` because the validated cross-lobby composite dispatch consumer is not ready. This is fail-closed behaviour: queue admission is not yet a functioning end-to-end matchmaking-to-transfer system, and the worker must not be described as live or enabled. The separate worker implementation has a two-second default poll and a bounded 24-operation cycle; measure read/write work and poll pressure before enabling it.

### Current Agent 3 map integration branch (derived repository draft PR #79)

Five map manifests and source tooling exist, but Agent 3's validation report says:
- no committed production Roblox model packages or imported physical assets are available;
- greybox generator output is provisional and not production content;
- no physical `ServerStorage/AfterlifeMaps` templates are verified;
- no map is RuntimeReady;
- Studio generator, physical traversal/collision, streaming and multiplayer validation have not been executed.

Do not treat a manifest, greybox script or five-map ability orchestration test as proof that five physical maps load and play.

### Current Agent 4 client branch

The client controller is primarily event/property-driven. A one-second ThreatController refresh loop is present; measure its work and verify it is local reconciliation rather than repeated full snapshot/remote requests. Most HUD rows are rebuilt from server-published domain updates. There is no captured mobile/PC frame profile.

### Current Agent 7 persistence branch

The Agent 7 draft adds per-UserId FIFO mutation queues, a unique LeaseToken per acquisition, lease-token fencing in every owned mutation, and bounded retry with randomized delay. This is the correct direction for write ordering and stale-owner prevention. It is not yet the canonical Source Code copy in this branch. Its queue currently removes the first waiter with `table.remove(queue.Waiters, 1)`; a head/tail cursor would avoid O(n) array shifting when queues become long. Its shutdown loop still walks loaded players sequentially before waiting for queues; ensure a single shutdown deadline is passed through every release, and parallelize only across different UserIds after the per-key FIFO owner is established.

## 3. Implemented code changes in this branch

### 3.1 Diagnostics

Added `src/server/Services/PerformanceDiagnostics.lua`:
- disabled by default; while disabled, Measure directly invokes the callback without clocks, ring-buffer writes or MicroProfiler calls;
- when enabled, captures monotonic elapsed time, named profiler scopes, callback errors and multiple return values;
- keeps the most recent 120 duration samples per label, and reports count, average, retained-window p50/p95, max and last duration;
- exposes counters and a live DataStore request-budget snapshot using modern Standard*/Ordered* request types;
- does not expose a client remote or modify gameplay state.

Enable only during a controlled server/Studio capture:

```lua
local services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local diagnostics = require(services:WaitForChild("PerformanceDiagnostics"))
diagnostics.Reset()
diagnostics.Enabled = true
```

Inspect collected measurements and live request budgets:

```lua
local DataStoreService = game:GetService("DataStoreService")
local snapshot = diagnostics.GetSnapshot()
for label, metric in pairs(snapshot.Metrics) do
    print(label, metric.Count, metric.P50Ms, metric.P95Ms, metric.MaxMs)
end
local budgets = diagnostics.GetDataStoreBudgetSnapshot(DataStoreService)
for requestType, budget in pairs(budgets.Budgets) do
    print(requestType, budget)
end
```

Disable and reset after the controlled run. This is an in-process diagnostic surface, not a production dashboard, persistent telemetry pipeline or alerting system.

### 3.2 Objective graph and interaction ledger

The prior ObjectiveService completion path rescanned all objective nodes and dependency lists on each completion. It also recounted a player's processed interaction IDs and the objective contributor set during updates.

The updated service:
- builds reverse dependency adjacency during graph initialization;
- tracks each objective's remaining dependency count;
- visits only the completed node's direct dependents;
- tracks per-player processed interaction counts and objective contributor counts incrementally.

It retains player/roster/role/state checks, duplicate operation rejection, the current 256-interaction per-player and 1,024-interaction per-objective limits, objective events, and timestamps. The complexity improvement is structural: dependent unlock work is proportional to the completed node's out-degree, and ledger/contributor counts are O(1) rather than repeated table scans. Snapshot copying/sorting and initialization validation remain.

### 3.3 Public lobby browse index

LobbyService now maintains `_publicLobbyIds`, updated synchronously in its central publish path. Only Open + Public lobby IDs are indexed.

Public discovery now enumerates that index, verifies each entry against the authoritative lobby object, removes stale index IDs defensively, and sorts the resulting snapshots as before. Browse work therefore scales with current indexed public lobbies rather than every retained private/closed lobby record.

This does **not** delete terminal lobby records, Player references or completed-transfer idempotency tombstones. Their retention and replay horizon remain an Agent 1 lifecycle/transfer decision; pruning those records without recovery evidence would be unsafe.

### 3.4 Map, remote, persistence, transfer and queue instrumentation

- `MapLoader`: clone, server-only folder strip, Workspace publish and map destroy spans; server-only folder names hoisted to a module-level frozen list.
- `WaitingRoomServer`: member notification fan-out span and recipient count; same reliable RemoteEvent payload and recipients.
- `PlayerDataService`: per-attempt UpdateAsync latency and success/failure/retry counters, session renewal outcomes, sequential shutdown profile-release count/failure and total release duration. Retry and lease semantics are unchanged.
- `RoleHistoryStore`: GetAsync/UpdateAsync/RemoveAsync durations and candidate/read-attempt/failure counters. Candidate history reads remain serial; compare-and-commit order unchanged.
- `MatchRecordRepository`: DataStore read/write timing and outcomes, same-LobbyId queue wait/depth observations. Wait latency is recorded with an elapsed-duration observation after the yielding BindableEvent resumes, not a MicroProfiler scope held across the yield.
- `MatchmakingQueueService`: worker pass and lease counters, stage timing, observed queued/forming/lock/ready/dispatch counts, message receive/publish outcomes. The service is not constructed or started by the canonical bootstrap.

### 3.5 Durable transfer FIFO

The canonical MatchRecordRepository originally dequeued a FIFO waiter with `table.remove(queue.Waiters, 1)`, shifting every remaining waiter. It now keeps head/tail cursors, clears released slots, and transfers ownership to the next waiter without shifting the queue. Each LobbyId still has its own FIFO and the DataStore UpdateAsync remains the cross-server atomic boundary.

A 48-operation regression harness checks no same-key concurrent overlap, progress across two independent LobbyIds and queue cleanup. It is authored but not Studio-executed.

### 3.6 Test project

`test.project.json` now maps the following six current tests. It intentionally removes eleven stale main-branch test references that did not exist in the canonical `tests/` tree at this base; Agent 5's expanded tests remain to be reconciled when their source files are integrated:
1. `MatchmakingQueueServiceTest.server.lua`
2. `PerformanceDiagnosticsTest.server.lua`
3. `ObjectiveServicePerformanceTest.server.lua`
4. `LobbyServicePublicIndexTest.server.lua`
5. `MatchmakingQueueDiagnosticsTest.server.lua`
6. `MatchRecordRepositoryQueueTest.server.lua`

A source-tree cross-check confirms all six paths exist and there are no missing/unlisted current `*.server.lua` tests within the mapped test folder. This is a mapping check, not a test execution result. The separate Agent 5 branch has a much larger test map; merge/reconciliation is required before release.

## 4. Static performance and operational findings

| Priority | System | Finding | Owner / action |
|---|---|---|---|
| P0 | Full match lifecycle | MatchPlace composition is only in the newer Agent 1 draft; not yet merged into canonical source. | Agent 1: integrate the complete factory and startup readiness gates before full-match profiling. |
| P0 | Five maps | Five manifests/source contracts are in Agent 3's draft; physical production assets/templates are unverified; every map remains RuntimeReady=false. | Agent 3: complete physical authoring, asset/physics budgets and Studio validation; keep matchmaking readiness fail-closed. |
| P0 | Shutdown | Agent 1's draft has one ShutdownCoordinator and a provisional 25-second budget under Roblox's documented 30-second BindToClose limit. Agent 7's profile release remains sequential across users in its branch, though each user's operations are FIFO. | Agents 1/7: use one passed deadline; preserve per-key FIFO and token fencing; parallelize only independent UserIds if proven safe. Never claim shutdown passes until fault-injection evidence exists. |
| P1 | Objective dependency propagation | Whole-graph repeated scans in canonical ObjectiveService. | Optimized here using reverse adjacency and remaining prerequisite counts. |
| P1 | Objective interaction ledger | Repeated recounting of processed interactions and contributors. | Optimized here using incremental counters, validation and caps retained. |
| P1 | Lobby discovery | Historical registry-wide scan of all lobby objects. | Optimized here with a synchronous Open/Public ID index; no terminal records deleted. |
| P1 | Lobby memory retention | Closed lobbies, member Player references and completion idempotency keys remain in memory. | Agent 1 to define bounded retention only after recovery horizon and tombstone semantics are documented. |
| P1 | MatchRecordRepository queue | FIFO front-removal caused O(n) shifts. | Optimized here with cursor-based queue; contention test authored. |
| P1 | Profile serialization | Agent 7's draft has a per-user FIFO and LeaseToken fencing; waiter front-removal is still O(n). | Agent 7 to consider cursor queue and measured renewal staggering. |
| P1 | Queue worker | Agent 1's draft worker polls every 2 seconds and defaults to up to 24 append/allocation operations per cycle; each operation can reread the single durable queue ledger. | Agent 1: capture reads/writes per cycle, cycle latency and live read/write budget before enabling. Admission remains fail-closed because dispatch consumer readiness is false. |
| P1 | Threat self snapshot | Agent 2's ThreatAbilityRuntime snapshot scans all match cooldowns and reservations for each player projection, then sorts that player's pending operations. | Agent 2: consider per-user cooldown/reservation indexes if profiling shows this projection is material. |
| P1 | Hazard resume | Agent 2's MapHazardService refreshes affected regions during effect resume/clear. Multiple active effects sharing a region could trigger repeated sort/aggregation work. | Agent 2: batch region refresh once per affected RegionId after the effect state transitions; retain per-effect cleanup and change events. |
| P1 | Snapshot publication | Agent 1's MatchSnapshotPublisher recursively safe-copies and deep-freezes each per-player domain payload before FireClient. | Agent 1/4: measure payload bytes and provider/copy/freeze time per domain; avoid redundant full resyncs, preserve identity/revision fencing and recipient-specific projection. |
| P2 | Client reconciliation | Agent 4's ThreatController has one-second periodic refresh; other client work is largely event/property driven. | Agent 4: ensure the periodic path does not issue full state requests; measure work and prefer event updates with bounded recovery fallback. |
| P2 | Client row rebuilding | HUD/Threat/Shop UI loops rebuild rows on new domain snapshots; model preview uses GetDescendants for sanitization. | Agent 4: profile actual row/item cardinalities on low-end devices; bound lists and cache only immutable derived presentation data. |
| P2 | Cross-server queue tech | The design crosswalk treats MessagingService as a wake-up transport and Q_GLOBAL as authoritative; MemoryStore is discussed as ephemeral coordination, not the only queue source. | Do not substitute MemoryStore for durable group-lock/outbox/recovery state. Monitor DataStore budgets and idempotent message replay. |

## 5. Initial budgets — proposed, not approved or measured

These are start points for a controlled profiling cycle, not Roblox platform guarantees. No threshold is marked as passed.

| Metric | Proposed budget | Required evidence |
|---|---:|---|
| Client total frame time | 16.67 ms p95 at agreed 60 FPS baseline device | Client MicroProfiler and Script Profiler, p99 and low-end tier too |
| Total server Luau CPU per frame | 4 ms p95 / 8 ms p99 | Server MicroProfiler under complete active match |
| ObjectiveService.UpdateProgress | 1 ms p95 / 3 ms p99 | Repeated 128-node + fan-out/fan-in Studio test |
| Map clone / server-only strip / Workspace publish | 250 ms p95 per production map | Real physical map versions with Instance/BasePart/physics counts |
| Public lobby discovery | 5 ms p95 at agreed peak public lobby count | Synthetic local lobby volume and public-index count |
| Lobby notifications | 2 ms p95 at maximum allowed lobby size | Actual recipient count, JSON payload bytes, update rate and resyncs |
| Standard DataStore headroom | 20% remaining of current StandardRead and StandardWrite request budget at steady peak | Live budget samples, operation latency, retry/error rates |
| Matchmaking queue worker | Record each poll's read/write count and cycle p95; set threshold only after Q_GLOBAL population tests | Isolated test universe, realistic groups/active reservations, fault injection |
| Cleanup | Zero active map Instances and owned signal connections after teardown | Repeated full lifecycle cycles and retention/heap snapshots |
| Lobby snapshot payload | 4 KiB JSON-encoded target | `HttpService:JSONEncode`; a payload proxy, not exact wire bytes |

## 6. Profiling and verification protocol

1. Pin commit, place/build version, Rojo project, Roblox engine version, map/version, device and roster.
2. Confirm the full runtime graph and all intended systems are composed; list fail-closed/missing systems.
3. Capture server/client MicroProfiler and Script Profiler traces around map load, preparation, objective work, peak Threat/hazard overlap, snapshots, results, rewards, return and teardown.
4. Run agreed roster tiers (1v1 through approved max) and low-end mobile/reference PC. Do not treat provisional configuration maximum as owner-approved player population.
5. Record diagnostic p50/p95/max with sample counts and live DataStore budgets; capture queue read/write operations, queue depth, retries and unknown outcomes.
6. Measure remote event count, snapshot payload bytes, domain count, per-domain compute/copy/freeze duration, recipients and resync frequency.
7. Run 20 equivalent load → match → cleanup cycles; compare active Instance counts, event connections and heap snapshots after warm-up.
8. Test temporary DataStore failures, unknown commits, lease expiry, partial transfer, worker lease takeover and BindToClose deadlines in isolated keys/universe.
9. Compare base and optimized commits with identical map, roster, platform, and input streams; keep all correctness/security tests.
10. Archive raw traces, test output, environment matrix, sample counts and exact commit before assigning pass/fail.

## 7. Owner handoffs

- **Agent 1:** merge full runtime composition from PR #69; keep QueueAdmissionService fail-closed until a durable composite dispatch consumer exists; instrument queue worker Q_GLOBAL reads/writes/cycle and shutdown drain; bound terminal lobby/MatchCoordinator retention only after recovery contracts; measure per-player snapshot projection/copy/freeze/send.
- **Agent 2:** instrument effect count by region, pending delayed spread callbacks, ability reservation counts, snapshot scan cardinality and cleanup durations; batch hazard region refresh per affected region and consider per-user reservation indexes only after traces.
- **Agent 3:** keep all five maps RuntimeReady=false until physical templates/assets, traversal/collision/streaming, spawn safety and multiplayer validation are evidenced; report map Instance/part/physics/effect density.
- **Agent 4:** verify one-second ThreatController refresh does not cause repeated network/full snapshot fetches; measure client frame/UI row rebuild/preview sanitization on low-end mobile; preserve revision/event delivery semantics.
- **Agent 5:** merge the six Agent 8 tests with the expanded QA test project, execute on the actual Rojo test mapping/Studio runner, archive test results and pinned commits.
- **Agent 7:** complete canonical per-user FIFO/LeaseToken implementation, consider a cursor-based waiter queue, stagger renewals within lease safety, and coordinate parallel shutdown across independent UserIds under the single 25-second drain deadline; preserve same-user FIFO and uncertain-write recovery.
- **Agent 8:** convert proposed budgets into measured gates only after the integrated runtime, physical maps and target device/roster matrix exist.

## 8. Completion criteria

Performance certification remains open until the complete lobby-to-match-to-return lifecycle and all five approved maps are physically authored, composed and measured; server/client/map/remote/DataStore budgets have sample-backed evidence; cleanup shows no retained maps/connections/terminal state; shutdown meets its finite deadline without breaking per-key ordering/recovery; QA executes stress suites; and operations dashboards/alerts/rollback procedures are live.

Current status: source optimizations, diagnostics and six mapped tests are committed on this isolated canonical-source feature branch. No Roblox Studio test, live server load test, device profile or production budget pass has been recorded.
