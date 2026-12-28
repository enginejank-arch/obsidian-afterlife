# Agent 8 — Performance and Live Operations Handoff (Canonical v2)

**Date:** 2026-12-28  
**Canonical repository:** `enginejank-arch/obsidian-afterlife`  
**Implementation branch:** `agent-8/canonical-performance-implementation-v2`  
**Draft PR:** [#146 — Agent 8 performance diagnostics, objective indexing and operations baseline](https://github.com/enginejank-arch/obsidian-afterlife/pull/146)

This note supersedes the earlier Agent 8 handoff's branch pointer. The earlier handoff remains historical provenance; canonical code and current review are in PR #146.

## Implemented

- Disabled-by-default `PerformanceDiagnostics.lua`: bounded 120-sample metric windows, p50/p95/average/max, counters, MicroProfiler scopes and live DataStore request budgets.
- `ObjectiveService`: reverse dependency index, remaining prerequisite counters and O(1) per-player interaction/contributor counts; all existing player, roster, role, state, de-duplication and ledger-cap checks preserved.
- `LobbyService`: synchronous Open/Public lobby ID index; public browsing no longer scans all retained private/closed lobby history. Terminal records and idempotency tombstones remain untouched.
- `MapLoader`: template clone, server-only strip, Workspace publish and map destruction timings; server-only names hoisted outside the load path.
- `WaitingRoomServer`: lobby notification fan-out timings and recipient counters.
- `PlayerDataService`, `RoleHistoryStore`, `MatchRecordRepository`: request/retry/renewal/queue latency and outcomes observed without changing DataStore transform, CAS, lease or per-key recovery semantics.
- `MatchRecordRepository`: FIFO queue waiters use head/tail cursors instead of O(n) front removal; same LobbyId stays serialized and different LobbyIds can progress independently. A yielded wait duration is recorded after resume, not within a profiler scope spanning a yield.
- `MatchmakingQueueService`: diagnostic timing/counters for the existing worker stages and MessagingService path. Canonical bootstraps do not enable the incomplete worker/dispatch path.
- WaitingRoom and MatchPlace bootstrap cleanup duration instrumentation.
- `test.project.json`: six existing, present test scripts mapped in the standalone test project.

## Tests authored, not executed

1. `MatchmakingQueueServiceTest.server.lua`
2. `PerformanceDiagnosticsTest.server.lua`
3. `ObjectiveServicePerformanceTest.server.lua`
4. `LobbyServicePublicIndexTest.server.lua`
5. `MatchmakingQueueDiagnosticsTest.server.lua`
6. `MatchRecordRepositoryQueueTest.server.lua`

Static path verification confirms all six mappings exist. Objective/lobby tests require a connected Studio test player. No Roblox Studio execution, CI workflow run or commit status check has been recorded.

The main-branch `test.project.json` had eleven stale paths that did not exist in its canonical Source Code `tests/` directory. This branch removes those dangling references, preserves the existing queue test, and adds five Agent 8 tests. The expanded Agent 5 QA branch remains a separate source set to reconcile when its test scripts are integrated.

## Specialist handoffs

- Agent 1 draft PR #69: runtime factory and ShutdownCoordinator exist in the draft; queue admission is fail-closed with `DispatchConsumerReady=false`. Profile worker reads/writes and cycle duration before enabling. Integrate runtime/dispatch and shared shutdown deadline.
- Agent 2 draft PR #66: profile per-user Threat cooldown/reservation projection and effect fan-out; batch region refreshes where justified while retaining per-effect lifecycle events.
- Agent 3 draft PR #79: five source manifests/tools exist but no physical production templates are verified; all maps still RuntimeReady=false.
- Agent 4 client branch: one-second ThreatController refresh invokes snapshot RemoteFunctions; prefer versioned events with a bounded reconciliation fallback after contract validation.
- Agent 5 draft PR #78: merge the six tests into the expanded runner and execute in Studio/CI.
- Agent 7 draft PR #80: per-UserId FIFO and LeaseToken fencing are important; consider cursor-based waiter queue and bounded shutdown across independent user keys while preserving same-key order and unknown-write recovery.

## Evidence boundary

The PR is open, draft, unmerged and reported clean/mergeable by GitHub at the time of this note. No production performance measurement or budget pass is claimed. Five physical maps, integrated full runtime, client hardware profiles, Studio stress execution and live DataStore samples remain outstanding. See [[Games/Project 001 - Ruined Season/Source Code/Design/Operations/PerformanceBaseline]] and [[Research/2026-12-28 Agent 8 Roblox Performance Research Crosswalk]].
