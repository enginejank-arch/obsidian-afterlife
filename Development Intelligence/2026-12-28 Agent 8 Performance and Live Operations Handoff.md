# Agent 8 — Performance and Live Operations Handoff

**Date:** 2026-12-28  
**Project:** Ruined Season (historical repository identity: AFTERLIFE)  
**Role:** Performance and Live Operations Engineer  
**Status:** Initial source work committed to an isolated game-repository branch; no Studio measurements or runtime pass claims.

## Code work

The source work is isolated in [`enginejank-arch/Afterlife`](https://github.com/enginejank-arch/Afterlife/tree/agent-8/performance-baseline-objective-index), branch `agent-8/performance-baseline-objective-index`; draft review: [Pull Request #73](https://github.com/enginejank-arch/Afterlife/pull/73).

Changed:
- `src/server/Services/PerformanceDiagnostics.lua`: disabled-by-default bounded timing samples, MicroProfiler labels, counters and live DataStore budget snapshots.
- `MapLoader.lua`: measure clone, server-only folder removal, Workspace publish and destruction.
- `ObjectiveService.lua`: reverse dependency adjacency and incremental dependency/contributor/interaction counts; retain duplicate checks and all current player/roster/role/ledger gates.
- `LobbyService.lua`: measure public lobby enumeration/copy/sort and count all lobby records scanned.
- `WaitingRoomServer.lua`: measure notification fan-out and recipient count.
- `EscapeCoordinator.lua`: disconnect already-connected extraction prompt handlers if a later marker makes initialization fail.
- `tests/PerformanceDiagnosticsTest.server.lua` and `tests/ObjectiveServicePerformanceTest.server.lua`: diagnostic contract, 128-objective dependency chain, 64-child fan-out graph and bounded interaction-ledger stress harnesses.
- `Design/Operations/PerformanceBaseline.md`: source baseline, bottleneck register, proposed budgets and profiling protocol.

The branch is a feature branch based on the inspected game-repository `main` head. It is available for review in the draft pull request linked below; it is not merged or deployed.

## Source-backed findings

1. The current active Rojo mappings include server source only. Neither includes `prototypes/` or `tests/`; test execution needs Agent 5's test mapping/runner.
2. Active server source does not contain a RunService Heartbeat loop. The Heartbeat loops discovered by static search are under unmapped audio prototypes.
3. `MapLoader.lua` currently permits two map IDs, ForgottenValley and HollowForest, and expects five required marker folders/parts. The authored five-map content set is not present in the mapped source tree.
4. The current MatchPlace bootstrap does not compose/start the full MatchRuntimeService/MatchService gameplay graph; end-to-end match profiling is therefore blocked pending Agent 1's integration work.
5. Public lobby discovery enumerates and sorts all local open/public lobby snapshots. Closed lobby records are never removed from the registry in the inspected source; completed transfers retain the Members table (including Player references), and completed-transfer idempotency tombstones are also retained. This can grow both browse cost and retained memory over long server lifetimes. Agent 1 must design a bounded terminal-record/tombstone horizon that preserves transfer recovery; do not prune blindly.
6. MatchCoordinator retains prepared match records and snapshots after accepted starts; successful transfer completion does not remove those entries, which are cleared only when the coordinator is destroyed. Agent 1 must clear terminal state only after durable completion and watcher exit while preserving pending/unknown attempts.
7. PlayerDataService renews each profile lease with a per-player task at approximately one-third of the lease duration (default 120-second lease); the fixed cadence can synchronize renewals. Profile release is sequential, and each UpdateAsync retry loop may sleep 1 + 2 seconds. At 12 profiles those waits can total 36 seconds before request latency, exceeding Roblox's documented 30-second BindToClose window. Agent 7 owns a bounded shutdown drain design that preserves lease fencing and idempotency.
8. RoleHistoryStore reads candidate histories sequentially with up to three GetAsync attempts each; at the current provisional 12-candidate source ceiling this can require up to 36 serial reads. Measure request budget/latency before considering bounded concurrency.
9. EscapeCoordinator's partial-initialization prompt-connection leak is repaired on the branch. Its normal DestroyMatch cleanup still needs Agent 1 to wire into successful and aborted match teardown.
10. No active MemoryStoreService or MessagingService usage was found, so there is no existing cross-server matchmaking queue workload to optimize yet. WaitingRoomServer clears player rate-limit buckets on PlayerRemoving.

## Proposed budgets

The code baseline sets starting targets only; they are not engine guarantees and have not been measured. The added stress harness now includes both a 128-node dependency chain and a 64-child direct fan-out graph:
- Client frame time: 16.67 ms p95 for a 60 FPS target on the agreed baseline device.
- Total server Luau frame work: 4 ms p95 / 8 ms p99.
- Objective progress: 1 ms p95 / 3 ms p99 on a 128-node stress graph.
- Map clone/strip/publish: 250 ms p95 for each production-density map.
- Lobby member notification fan-out: 2 ms p95 at the maximum configured lobby size.
- DataStore: retain at least 20% of live StandardRead and StandardWrite request budget at steady-state peak load; verify with runtime samples, not fixed quotas.
- Cleanup: no active map models or service-owned connections retained after match teardown.
- Lobby payload: 4 KiB JSON-encoded snapshot target, measured in a Studio harness; not an estimate of exact wire bytes.

All thresholds require owner agreement and calibration after full runtime, maps and device targets exist.

## Handoffs

- Agent 1: wire the complete MatchPlace runtime; profile full lifecycle; design bounded lobby terminal-record/idempotency tombstone retention; clear completed MatchCoordinator prepared/snapshot state only after durable completion; and call EscapeCoordinator:DestroyMatch during success/abort cleanup.
- Agent 2: provide bounded Threat/hazard peak-overlap scenarios and effect counters.
- Agent 3: author/version the five maps and supply per-map Instance/part counts and cleanup ownership.
- Agent 4: profile client rendering, UI, audio, particles and replication on baseline mobile/PC devices.
- Agent 5: make the added stress tests executable; attach Studio/CI evidence.
- Agent 7: instrument persistence latency/retries and lease renewals; resolve sequential profile release against Roblox's 30-second BindToClose window using a bounded drain, without weakening ordered writes, fencing, idempotency or shutdown recovery.

## Evidence boundary

No Roblox Studio runtime, published server, target device, full map assets or live player load was available in this review. Tests are source-authored but unexecuted. No performance target is marked as passed. The current game-source branch does not certify local Obsidian filesystem state or Roblox Studio deployment.
