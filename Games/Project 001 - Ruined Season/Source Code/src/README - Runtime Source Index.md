# Ruined Season Runtime Source Index

**Scope:** imported Project 001 runtime-mapped source.  
**Canonical source authority:** [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Status:** source files are committed in the vault; runtime behavior remains unverified.

## Runtime entry points
- src/server/WaitingRoomBootstrap.server.lua — Waiting Room service composition and shutdown.
- src/match/MatchPlaceBootstrap.server.lua — MatchPlace transfer admission/profile/monetization bootstrap.
- src/server/Services/ — service modules indexed below.

## Rojo mappings
- default.project.json — Waiting Room/server source mapping.
- match.project.json — MatchPlace mapping.
- Both mappings use current Ruined Season identifiers: `default.project.json` maps `ServerScriptService.RuinedSeason`; `match.project.json` names `RuinedSeason-MatchPlace` and maps services under `ServerScriptService.RuinedSeasonServices`. The three AFTERLIFE DataStore names and the `AfterlifeMaps` folder fallback are separate persistence/content compatibility exceptions, not current project mappings.

## Service modules
| File | Responsibility |
|---|---|
| LobbyPolicy.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| LobbyService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapLoader.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MapVoteService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchArrivalService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchBackend.lua | Public transfer facade; delegates durable reads/writes to MatchRecordRepository. |
| MatchRecordRepository.lua | Private DataStore writer for legacy transfer records; Phase A adapter only. |
| MatchCoordinator.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchRuntimeService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MatchService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationCatalog.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MonetizationService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| MultiplayerConfig.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| ObjectiveService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerDataService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PlayerProfileSessionService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| PerformanceDiagnostics.lua | Disabled-by-default bounded instrumentation for hot paths, DataStore budgets and MicroProfiler scopes. |
| RewardService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleHistoryStore.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| RoleService.lua | See the matching API contract and architecture record; source presence is not runtime proof. |
| WaitingRoomServer.lua | See the matching API contract and architecture record; source presence is not runtime proof. |

## Test source
- `test.project.json` is the separate QA mapping; it maps the service modules and the current six tests under `tests/`.
- `tests/MatchmakingQueueServiceTest.server.lua` — deterministic fake-dependency queue tests.
- `tests/PerformanceDiagnosticsTest.server.lua` — diagnostics pass-through, timing, bounded samples, counters and request-budget adapter tests.
- `tests/ObjectiveServicePerformanceTest.server.lua` — 128-node chain, 64-node fan-out, fan-in and interaction ledger stress coverage.
- `tests/LobbyServicePublicIndexTest.server.lua` — public browse index transitions.
- `tests/MatchmakingQueueDiagnosticsTest.server.lua` — MessagingService publish success/failure timing and counters.
- `tests/MatchRecordRepositoryQueueTest.server.lua` — same-key FIFO contention and independent-key concurrency.

## Known composition gap
MatchPlaceBootstrap currently does not instantiate MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. See [[Development Intelligence/Deep Research - Ruined Season Project Audit]].
