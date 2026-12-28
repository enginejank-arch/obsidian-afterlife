# Ruined Season — Performance Baseline and Live Operations

**Prepared:** 2026-12-28  
**Workstream:** Agent 8 — Performance and Live Operations  
**Source authority:** This file and the canonical modules under `Games/Project 001 - Ruined Season/Source Code/`  
**Evidence state:** Static source review + authored stress tests + opt-in instrumentation. No Studio measurements are claimed.

## 1. Executive status

The current canonical source is not yet suitable for an end-to-end production performance certification. The MatchPlace bootstrap still does not compose the full gameplay graph; only two map IDs are accepted by MapLoader; the five-map asset set is not present in this source package; and the production client runtime is absent from the mapped source tree.

This increment adds disabled-by-default runtime diagnostics, removes repeated scans from ObjectiveService, changes public lobby discovery to an indexed set, and adds map, remote, persistence, transfer-repository, matchmaking-worker and shutdown instrumentation. The test Rojo project was repaired to include the tests that exist.

**No measured server frame time, client FPS, heap, map clone duration, network throughput, DataStore latency, budget headroom, or concurrency pass is available.** The new Studio tests are authored but not executed in this work environment.

## 2. Scope and canonical source facts

- The canonical implementation lives under this folder in the vault. The historical `enginejank-arch/Afterlife` repository is a derived export and must not override these files.
- `default.project.json` and `match.project.json` map server source only; neither maps the `tests/` folder.
- `test.project.json` now maps the service folder and four current server test scripts:
  - `MatchmakingQueueServiceTest.server.lua`
  - `PerformanceDiagnosticsTest.server.lua`
  - `ObjectiveServicePerformanceTest.server.lua`
  - `LobbyServicePublicIndexTest.server.lua`
- The server runtime source contains no active `RunService.Heartbeat` loop. Heartbeat loops found in the audio prototype folder are not part of the current Rojo runtime mappings.
- The production source package has no mapped `src/client` runtime; UI rendering, particles, animations, camera work, audio presentation and device-tier costs cannot be profiled from this server source.
- `MapLoader.lua` accepts only `ForgottenValley` and `HollowForest`. It requires server-authored templates containing SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. The approved five-map roster and actual production assets are not currently represented as loadable content here.
- `MatchPlaceBootstrap.server.lua` still constructs transfer admission, player profiles and monetization primitives but does not construct/start the full MatchRuntimeService/MatchService/role/map/objective/reward graph.
- `MatchmakingQueueService.lua` is authored and tested with fake dependencies, but is not started by either place bootstrap. It uses MessagingService only as a wake-up/coordination transport; its injected durable QueueRepository and composite dispatch dependencies are not wired into the production bootstrap. Do not start it or treat it as live matchmaking.
- No `MemoryStoreService` use was found in the active mapped source. Do not introduce a second authoritative queue store or replace the approved durable `Q_GLOBAL` contract with an ephemeral store.

## 3. Implemented changes

### 3.1 Bounded diagnostics

Added `src/server/Services/PerformanceDiagnostics.lua`.

- Disabled by default.
- While disabled, `Measure` directly calls its callback without clocks, sample allocation or MicroProfiler calls.
- When enabled, measures elapsed `os.clock()` time, captures MicroProfiler labels, preserves multiple return values, and rethrows callback errors.
- Maintains a 120-sample ring per label, with count, cumulative average, retained-window p50/p95, max and last duration.
- Supports counters and a snapshot of the current modern DataStore request budgets.
- Does not expose diagnostics through a client remote or mutate authoritative game state.

For a controlled Studio server session, enable it from the server command bar after the matching Rojo project is loaded:

```lua
local services = game:GetService("ServerScriptService"):WaitForChild("RuinedSeasonServices")
local diagnostics = require(services:WaitForChild("PerformanceDiagnostics"))
diagnostics.Reset()
diagnostics.Enabled = true
```

Read measured code spans and the live DataStore budget:

```lua
local DataStoreService = game:GetService("DataStoreService")
for label, metric in pairs(diagnostics.GetSnapshot().Metrics) do
    print(label, "n=", metric.Count, "p50=", metric.P50Ms, "p95=", metric.P95Ms, "max=", metric.MaxMs)
end
for requestType, budget in pairs(diagnostics.GetDataStoreBudgetSnapshot(DataStoreService).Budgets) do
    print(requestType, budget)
end
```

Disable and reset after a controlled capture. The sample ring is a debugging aid, not a durable telemetry pipeline, dashboard or production alerting system.

### 3.2 Objective graph and interaction ledger

`ObjectiveService` previously rescanned every objective and each dependency list when an objective completed. It also recounted processed interaction IDs and contributors for accepted progress updates.

It now builds reverse dependency adjacency lists during initialization and tracks remaining dependency counts. Completing a node visits only direct dependents of that node. The progress path stores incremental per-user interaction counts and objective contributor counts.

The following remain unchanged: player Instance and connected-player validation, roster eligibility, server-owned role authorization, objective state gates, stable interaction identity, duplicate rejection, the existing 256-interaction per-player limit, the 1,024-interaction per-objective limit, completion timestamps and ObjectiveChanged events.

### 3.3 Public lobby browse index

`LobbyService` now maintains `_publicLobbyIds`, synchronously reconciled in the central `_publish` path after each published lobby mutation. Only `Open` + `Public` lobbies are indexed.

`GetPublicSnapshots` now enumerates that index instead of scanning every historical lobby record, then copies and sorts the public snapshots as before. It checks each indexed ID against the authoritative lobby object and removes a stale index entry defensively.

This improves browse work from O(all retained local lobby records) to O(current public index entries) plus result sorting. It deliberately does **not** delete closed lobby records, member references or completed-transfer idempotency records. Their safe retention horizon is an Agent 1 transfer/lifecycle decision and must not be guessed here.

Regression coverage is in `LobbyServicePublicIndexTest.server.lua`.

### 3.4 Map, remote, persistence, transfer and queue instrumentation

- `MapLoader`: clone, strip server-only folders, Workspace publish and DestroyMap durations; server-only folder names are hoisted to a module-level frozen list, avoiding per-load list allocation.
- `WaitingRoomServer`: notification fan-out duration and recipient count. It retains the same reliable RemoteEvent, payload, order and recipients.
- `PlayerDataService`: UpdateAsync duration per attempt, success/failure/retry counters, session renewal outcomes and shutdown release count/failures. It retains existing ordered retry attempts and sequential release; no lease, schema, idempotency or recovery semantics changed.
- `RoleHistoryStore`: GetAsync/UpdateAsync/RemoveAsync timing plus candidate and retry/failure counters. Candidate reads remain serial and compare-and-commit logic remains unchanged.
- `MatchRecordRepository`: GetAsync/UpdateAsync timing and success/failure counters, plus local per-LobbyId key queue waiting. Its FIFO and DataStore UpdateAsync cross-server atomic boundary are preserved.
- `MatchmakingQueueService`: worker pass and lease acquisition counters, stage-level timings, observed queued/forming/lock/ready/dispatch work, message receive/publish outcomes. It is still not started by either place bootstrap.

Both place bootstrap cleanup functions now expose total cleanup duration when diagnostics are enabled; cleanup ordering and service ownership remain unchanged.

## 4. Static bottleneck register

| Priority | System | Static finding | Action / owner |
|---|---|---|---|
| P0 | MatchPlace runtime | Full gameplay dependency graph is not constructed or started by MatchPlaceBootstrap. | Agent 1 must complete composition before match-scale profiling. |
| P0 | Maps | MapLoader accepts two maps; approved five-map content and server assets are not present as loadable templates. | Agent 3 must author/version templates and report per-map instance/physics/effect budgets. |
| P0 | Shutdown | PlayerDataService and PlayerProfileSessionService release players sequentially. A PlayerDataService UpdateAsync may wait 1s + 2s across retries before request latency. Twelve sequential releases can consume 36s of wait alone. | Agent 7 must design a deadline-bounded drain and per-user FIFO. Do not parallelize writes for the same profile or discard unresolved durable work. |
| P1 | Lobby browse | Historical lobby records are retained; the old public listing scanned all records. | Optimized with a public/open index; historical records remain untouched for transfer/diagnostic safety. |
| P1 | Lobby notification | One full lobby snapshot is sent to every online member on each published mutation. | Instrument only; Agent 1/4 own any future revisioned delta protocol. Preserve reliable state/resync semantics. |
| P1 | Profile renewal | One task per loaded profile renews at a fixed one-third lease cadence; synchronized joins can create renewal bursts. | Agent 7 to assess stagger/jitter only within the approved lease/fencing contract. |
| P1 | Role history | Candidate history reads are sequential, up to three attempts each; at the provisional 12-candidate source envelope, up to 36 serial reads can occur. | Instrumented. Do not introduce unbounded concurrency; Agent 1/7 to profile budgets and agree bounded scheduling. |
| P1 | Transfer repository | Same-LobbyId requests serialize through BindableEvent waiters. | Instrumented; preserve FIFO and durable UpdateAsync semantics. |
| P1 | Lobby memory | Closed lobby objects, Member Player references and transfer tombstones are retained. | Agent 1 must decide a bounded retention horizon tied to recovery/idempotency before pruning. |
| P1 | Coordinator memory | Prepared match records and snapshots survive successful transfer until service destruction. | Agent 1 must clean only terminal state after durable completion and watcher exit. |
| P1 | Escape cleanup | The canonical source contains no EscapeCoordinator in the mapped service inventory; the matching runtime lifecycle is not composed. | Agent 1 owns composition and cleanup once that module is approved/added. |
| P2 | Client | No production client source is mapped. | Agent 4 supplies client-side frame, UI, effect and input measurements. |
| P2 | Matchmaking | Queue worker code is not started by the bootstraps; its durable repository/dispatch dependencies are not composed. | Agent 1 completes integration before queue-scale testing. MessagingService remains a best-effort hint, not durable authority. |

## 5. Proposed budgets — not measured or approved

These are initial engineering gates for a future agreed hardware and roster matrix. They are not Roblox guarantees and no target is marked as met.

| Metric | Proposed target | Evidence required |
|---|---:|---|
| Client frame time | 16.67 ms p95 for 60 FPS on an agreed baseline device | Client MicroProfiler and Script Profiler captures; report p99 and low-end 30 FPS tier too. |
| Total server Luau CPU per frame | 4 ms p95 / 8 ms p99 | Server MicroProfiler trace under full active match; aggregate all relevant scripts. |
| ObjectiveService.UpdateProgress | 1 ms p95 / 3 ms p99 on 128-node + fan-out/fan-in stress graph | Repeated Studio test with pinned commit and sample count. |
| Map clone/strip/publish | 250 ms p95 per production map | Each real map version with BasePart/Instance counts and physics/effect density. |
| Public lobby listing | 5 ms p95 at the agreed maximum public lobby count | Synthetic registry load; report index count and returned snapshots. |
| Lobby remote fan-out | 2 ms p95 at maximum allowed local lobby size | Measure real serialized snapshot bytes, recipients, message count and resync rate. |
| Standard DataStore headroom | At least 20% of current StandardRead and StandardWrite budget during steady peak | Sample live budgets with operation latencies, retries and error classes. |
| Cleanup | Zero retained active-map instances or service-owned event connections after match teardown | Repeated full lifecycle cycles plus memory/instance snapshots. |
| Lobby payload | 4 KiB JSON-encoded snapshot target | Measure `HttpService:JSONEncode(snapshot)`; this is a payload proxy, not exact wire size. |

## 6. Stress and profiling protocol

1. Pin source commit, Rojo project, Roblox engine version, place ID, map ID/version, device and test configuration.
2. Confirm all required systems are composed and started. Log missing or intentionally disabled systems.
3. Run one-player smoke, then 2/8/10/12 player source-envelope tiers only where product owner and current approved roster policies permit. Do not treat provisional config maximum as approved content scope.
4. Capture client and server MicroProfiler; use Script Profiler for script CPU cost. Run on a baseline mobile device and reference PC, recording hardware, OS, graphics quality, region and network RTT.
5. Capture map load, preparation, objective updates, Threat/hazard peak overlap, final objective, results, return and teardown.
6. During load tests, export `PerformanceDiagnostics.GetSnapshot()` and live `GetDataStoreBudgetSnapshot()`; record counts, p50/p95/max, request errors, retries and queue waits.
7. Measure lobby registry size, current public-index size, notification rate, recipients, JSON snapshot bytes and client resync frequency.
8. Run at least 20 equivalent load → match → cleanup cycles. Compare map instance counts, connection ownership and heap snapshots after warm-up; require no monotonic retained-instance/memory trend.
9. Exercise transient DataStore failure, retry, unknown write, transfer partial failure and shutdown under a test-only isolated universe/keyspace. Never destructive-stress production data.
10. Compare the original canonical branch and optimized branch with the same inputs, map version, roster and device. Preserve duplicate-operation, role, roster, transfer and persistence tests.
11. Archive raw MicroProfiler and Script Profiler exports, diagnostic snapshots, test logs, pinned commit, map/device matrix, sample counts and percentile calculation before declaring any budget passed.

## 7. Roblox platform constraints cross-referenced

- Roblox MicroProfiler provides frame-level task timelines and can record server activity; `debug.profilebegin/profileend` add named scopes. Use this to separate engine/physics/replication/rendering cost from the measured service span: https://create.roblox.com/docs/performance-optimization/microprofiler
- Script Profiler reports sampled script CPU cost and supports separate client/server sessions; sleeping threads are not CPU cost and should be diagnosed separately from active code: https://create.roblox.com/docs/studio/optimization/scriptprofiler
- DataStore best practices recommend ordered retry handling per key, bounded exponential backoff with jitter, staggering recurring requests, and accounting for unknown write outcomes: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- DataStoreService exposes live request budgets; UpdateAsync consumes both StandardRead and StandardWrite categories. Query modern Standard*/Ordered* types, not legacy enum categories: https://create.roblox.com/docs/reference/engine/classes/DataStoreService and https://create.roblox.com/docs/reference/engine/enums/DataStoreRequestType
- BindToClose callbacks execute in parallel and Roblox waits at most 30 seconds for them. This does not make overlapping writes for the same key safe; serialize each player key and parallelize only independent players after a per-key queue is owned: https://create.roblox.com/docs/reference/engine/classes/DataModel and https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- MessagingService delivery is best-effort, has message size and rate limits, and must not carry correctness-critical state. The current queue uses it as a hint while durable queue/record repositories remain authoritative: https://create.roblox.com/docs/reference/engine/classes/MessagingService
- MemoryStoreService is designed for high-throughput ephemeral shared coordination with TTL/eviction, including some matchmaking uses; it is not a replacement for durable transfer, reward or profile records: https://create.roblox.com/docs/cloud-services/memory-stores
- Roblox requires server-side validation and rate-limiting for client-triggered actions, including spatial/proximity requests. Do not remove authoritative checks to reduce CPU: https://create.roblox.com/docs/scripting/security/client-server-boundary

## 8. Tests and evidence status

Authored tests:
- `tests/PerformanceDiagnosticsTest.server.lua`: disabled pass-through, multi-return preservation, error propagation, bounded timing ring, counters and DataStore budget adapter.
- `tests/ObjectiveServicePerformanceTest.server.lua`: 128-node dependency chain, 64-child fan-out, two-prerequisite fan-in, duplicate interaction rejection, 256 valid ledger entries and the existing 257th rejection.
- `tests/LobbyServicePublicIndexTest.server.lua`: create, public/private transition, close, PlayerRemoving and teardown index consistency.
- `tests/MatchmakingQueueServiceTest.server.lua`: existing deterministic fake-dependency queue tests; added instrumentation does not start the worker in production.

All tests are source-authored but unexecuted in this session. `test.project.json` now maps those four files, but a Studio or CI runner still must load that project, connect the required test player for the objective/lobby tests, and capture output. No actual performance pass/fail claim is available.

## 9. Ownership handoffs and completion gates

- **Agent 1:** complete MatchPlace graph; bounded lobby/MatchCoordinator terminal retention with an explicit recovery horizon; integrate approved EscapeCoordinator cleanup; complete composite queue repository/dispatch path before enabling the queue worker.
- **Agent 2:** provide deterministic peak Threat/hazard/effect-overlap workload and concurrency envelope.
- **Agent 3:** supply all five authored map templates, exact map versions and per-map instance/physics/effect density.
- **Agent 4:** profile client rendering, UI, audio, particles, camera and network update behavior across baseline devices.
- **Agent 5:** load `test.project.json` in the executable Studio/CI runner, execute all four tests, archive build/test logs and regression results.
- **Agent 7:** design per-user ordered persistence queue, lease fencing, stagger/jitter strategy and one bounded shutdown drain; preserve unknown-write recovery and idempotency.
- **Agent 8:** convert proposed budgets to measured gates only after the full runtime, assets and approved device/roster matrix exist; add operational dashboards/alerts only after owner approval of telemetry/event/privacy requirements.

## 10. Completion criteria

Performance work is not production-complete until:
- all approved maps and the complete lobby-to-match-to-return lifecycle are composed and measured;
- frame, service, map, remote and DataStore budgets have sample-backed pass/fail evidence on the agreed devices and worst-case roster;
- every cleanup path proves no map instance, signal connection, or terminal coordinator state is leaked;
- persistence/shutdown meets the finite shutdown window while preserving per-key FIFO, lease fencing and idempotent recovery;
- QA executes all stress tests and pins raw evidence to a commit;
- operations metrics, alerts, runbook and rollback path are operational.

Current status: canonical code instrumentation, objective indexing, public-lobby indexing and test project repair are committed on an isolated feature branch. Studio, live server, device and release certification remain open.
