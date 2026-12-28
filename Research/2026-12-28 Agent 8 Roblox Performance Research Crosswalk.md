# Agent 8 — Roblox Performance and Live Operations Research Crosswalk

**Date:** 2026-12-28  
**Project:** Ruined Season  
**Research type:** Current Roblox Creator Hub technical cross-reference reconciled against canonical Source Code and active specialist draft branches.  
**Evidence limits:** Source inspection and public documentation only. No Roblox Studio run, live server, physical-device profile or production telemetry was available.

## 1. Research conclusions

### Frame/task profiling

Roblox MicroProfiler provides frame/task timelines and custom labels. It is the right evidence source for server/client frame spikes, including engine, physics, rendering and script scheduling. Script Profiler provides sampled CPU attribution for running scripts; sleeping threads are not equivalent to CPU load.

Project consequence:
- Use the custom labels added by `PerformanceDiagnostics.Measure` to isolate service spans.
- Capture server and client traces as separate artifacts; a low service-span duration does not prove the whole frame fits budget.
- The current active canonical server source does not contain a Heartbeat simulation loop. The active Agent 1/2/3/4 drafts are mainly event/timer driven; Agent 4 has a one-second Threat UI refresh loop that must be checked for network polling.
- Do not infer runtime performance from static source or a test's authored existence.

Official references:
- https://create.roblox.com/docs/performance-optimization/microprofiler
- https://create.roblox.com/docs/studio/optimization/scriptprofiler

### DataStore budgets and retries

DataStoreService provides live per-server request budgets through `GetRequestBudgetForRequestType`. Modern StandardRead/StandardWrite types should be monitored. UpdateAsync consumes both applicable read and write budget. Its transform callback must not yield. A failed call can have an uncertain final write outcome; retries must replay the same logical operation identity and preserve ordering.

Roblox's player-data/purchasing guidance recommends serialization of mutations for each player key, while independent players can be saved in parallel during BindToClose. Recurring saves should be staggered to avoid bursts. The current queue's per-key serial boundary is a correctness requirement, not an optional optimization.

Project consequence:
- Diagnostics expose a live budget snapshot and per-operation spans; actual budget/latency must be captured under controlled load.
- Agent 7's draft adds per-UserId FIFO, LeaseToken fencing and jittered retries. The draft's wait queue still removes the head with `table.remove(queue.Waiters, 1)`; use a cursor queue if queue depth makes the shifting cost material.
- Agent 7 releases loaded players sequentially. Agent 1's draft adds a single ShutdownCoordinator with a provisional 25-second budget, leaving margin under Roblox's documented 30-second platform wait. Agent 7 must accept the remaining-deadline callback and may parallelize only different UserIds after same-key FIFO is in force.
- Never prune idempotency receipts, reward outbox records or lease tombstones purely to reduce table size.

Official references:
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/reference/engine/classes/DataStoreService
- https://create.roblox.com/docs/reference/engine/enums/DataStoreRequestType
- https://create.roblox.com/docs/reference/engine/classes/DataModel

### MessagingService and MemoryStore

MessagingService is best-effort transport: use it to wake or notify workers, never as the source of durable lock/commit/result truth. MemoryStore is low-latency, high-throughput ephemeral shared state with TTL/eviction semantics. A MemoryStore queue item becomes temporarily invisible while processed and can become visible again after its invisibility timeout if not explicitly removed, requiring idempotent worker handlers. MemoryStore sorted maps and hash maps provide per-key update semantics, not a multi-key transaction.

Project consequence:
- Keep the durable queue/reservation/outbox record as the authority until an explicitly approved migration changes its storage contract.
- The OD-069 Research/101 document describes a worker/repository/messaging adapter on a separate draft branch. The canonical Source Code tree in this Agent 8 branch contains only `MatchmakingQueueService`; it lacks the matching PartyService, queue repository, worker and messaging adapter, and neither canonical place bootstrap constructs/starts that service.
- The newer Agent 1 draft PR #69 has PartyService, QueueRepository and QueueAdmissionService, but injects `DispatchConsumerReady = false`; the admission endpoint is deliberately fail-closed because a validated composite transfer consumer is not yet present. Do not call matchmaking live or enable queue dispatch.
- The separate worker in Agent 1's branch polls every two seconds and caps append operations at 24 per cycle. It can issue multiple durable queue-ledger reads per cycle. Count reads/writes, cycle duration, queue depth and live StandardRead/Write budgets before enabling it.

Official references:
- https://create.roblox.com/docs/reference/engine/classes/MessagingService
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/memory-stores/queue
- https://create.roblox.com/docs/reference/engine/classes/MemoryStoreHashMap

### Remotes and replication

RemoteEvent is asynchronous one-way messaging; per-player remote traffic still consumes serialization, replication and client receive/render work. Snapshot payloads should be recipient-specific, revisioned and recoverable. Do not replace reliable state delivery with lossy deltas unless the protocol retains a full resync path.

Project consequence:
- WaitingRoom lobby updates currently send the same full snapshot to each connected lobby member.
- Agent 1's MatchSnapshotPublisher performs provider projection, recursive safe-copy, recursive deep-freeze, then FireClient for each domain/player. This is correct boundary-safe projection but its CPU and payload cost need per-domain/per-player measurements.
- Report domain count, recipient count, JSON-encoded payload byte proxy, provider cost, copy/freeze cost, send count and resync rate.
- Preserve protocol identity, DomainRevision, PhaseRevision, EventId de-duplication and self-only data projection.

Official references:
- https://create.roblox.com/docs/scripting/events/remote

### Spatial queries, effects and client work

Spatial checks should be event-driven or at an intentionally bounded cadence; avoid whole-Workspace scans per frame. Reuse spatial indexes or cached references only when ownership, invalidation and stale-instance cleanup are explicit. Effect scheduling should be bounded by region, active-effect count and match-generation cancellation.

Project crosswalk:
- Agent 2's ThreatAbilityRuntime self snapshot currently scans cooldowns and reservations for each user projection, then sorts that user's pending operations. If match-wide cooldown/reservation cardinality grows, maintain per-user indexes and compare exact output/cleanup semantics.
- Agent 2's MapHazardService groups active effects by region. During pause/resume, several effects in the same region can lead to repeated region refresh work; batch refresh once per distinct affected RegionId while still clearing each effect and publishing its existing per-effect event.
- Wildfire spread is delayed/event-driven, not a per-frame simulation in the inspected source. Instrument pending delayed work, per-region fan-out, active spread identities and generation-safe cancellation.
- Agent 4's client scripts are event/property driven overall, with one one-second Threat refresh loop. Verify it does not repeatedly request complete snapshots; bound UI row counts and profile clone sanitization when opening shop/preview flows.
- Agent 3's five map manifests and greybox source do not establish physical production map assets, Instance density or streaming cost. Keep every map RuntimeReady=false until Studio physical and gameplay evidence exists.

Official references:
- https://create.roblox.com/docs/performance-optimization/microprofiler
- https://create.roblox.com/docs/studio/optimization/scriptprofiler
- https://create.roblox.com/docs/scripting/security/client-server-boundary

## 2. Branch/source truth matrix

| Workstream | Branch status observed | Performance implication |
|---|---|---|
| Agent 1 — PR #69 | Open draft, 136 files. Full runtime factory/startup and ShutdownCoordinator authored. WaitingRoom queue admission is fail-closed with DispatchConsumerReady=false. | Profile lifecycle only after composition; do not enable queue dispatch before durable consumer. |
| Agent 2 — PR #66 | Open draft, Threat runtime and map hazard services authored. | Profile per-user snapshot scans and batched region cleanup; no per-frame loop assumed. |
| Agent 3 — PR #79 | Open draft, five manifests and tools; physical production assets not verified and all maps remain RuntimeReady=false. | No five-map clone or gameplay benchmark is possible yet. |
| Agent 4 — client branch | Open draft, client presentation controllers and state. One-second Threat refresh loop; rest mainly events/property changes. | Verify no full snapshot polling; measure UI rebuild and preview clone cost on real devices. |
| Agent 5 — PR #78 | Open draft, expanded test.project.json with dozens of contract tests. | Merge six Agent 8 tests into the full runner once branches converge; no test results inferred from mapping. |
| Agent 7 — PR #80 | Open draft, per-user FIFO, token fencing and randomized retry. | Cursor queue and bounded concurrent cross-user shutdown release are candidates after tests; no write semantics weakened. |
| Agent 8 — this branch | Canonical vault feature branch, diagnostics/algorithm changes/tests authored. | Studio/engine verification remains pending. |

## 3. Evidence ledger and decision boundaries

| Claim | Evidence class | Result | Confidence / limitation |
|---|---|---|---|
| Active canonical server source contains no Heartbeat loop | Static source search | No active loop found | Does not cover unpublished Studio scripts or unmerged branches. |
| Objective dependency/ledger scans are reduced | Source diff | Reverse adjacency and incremental counters implemented | Algorithmic reasoning only; no timing measurement. |
| Lobby discovery no longer scans all historical lobby records | Source diff | Maintained Open/Public index used | Test authored; not executed. |
| MatchRecordRepository FIFO no longer shifts the waiter array | Source diff | Head/tail cursors | Contention test authored; not executed. |
| Per-user data writes need FIFO | Official platform guidance + Agent7 draft | Accepted | Exact integration not yet canonical. |
| Shutdown has a finite platform budget | Official DataModel docs | 30-second max wait | Agent1's 25-second internal budget is provisional; no shutdown test result. |
| Five maps can be profiled | Agent3 report | No | Physical templates absent/unverified; all maps fail closed. |
| Queue worker can be enabled | Agent1/Research101 branch comparison | No | Dispatch consumer readiness false and no verified composite transfer path. |

## 4. Official references accessed 2026-12-28

All claims above are constrained to the linked official Creator Hub pages and source branches reviewed. Platform guidance is not a measurement of Ruined Season performance and does not approve project policy or storage migration.
