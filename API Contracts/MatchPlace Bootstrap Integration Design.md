# AFTERLIFE — MatchPlace Bootstrap Integration Design

Status: Design only. Current MatchPlaceBootstrap does not instantiate the gameplay runtime.

## Existing startup chain

Current `src/match/MatchPlaceBootstrap.server.lua` constructs:
1. MultiplayerConfig validation and reserved-server guard.
2. MatchBackend.
3. PlayerDataService.
4. MatchArrivalService.
5. PlayerProfileSessionService in Match mode.
6. MonetizationService.
7. MatchArrivalService.Start().
8. Controlled shutdown through BindToClose.

This is an admission/profile/receipt bootstrap, not a playable match bootstrap.

## Required gameplay dependency graph

```text
MultiplayerConfig
  ├─ MatchBackend
  ├─ PlayerDataService
  │    └─ PlayerProfileSessionService
  ├─ MatchArrivalService
  ├─ RoleHistoryStore
  │    └─ RoleService
  ├─ MapLoader
  ├─ ObjectiveService
  ├─ RewardPolicy [design contract exists; implementation/approval missing]
  │    └─ RewardService
  ├─ DisconnectPolicy [design contract exists; implementation/approval missing]
  └─ MatchService
       └─ MatchRuntimeService
```

The arrival/profile chain and gameplay chain converge only after durable roster completion and every roster profile is loaded.

## Startup ordering

1. Validate PlaceId, reserved-server identity, Config, and runtime lock.
2. Construct shared persistence services.
3. Construct MatchBackend and MatchArrivalService.
4. Construct PlayerProfileSessionService in Match mode.
5. Start profile session listener before starting arrival admission, so PlayerAdmitted cannot be missed.
6. Construct RoleHistoryStore and RoleService.
7. Construct MapLoader and ObjectiveService.
8. Construct RewardPolicy and RewardService only after policy approval.
9. Construct DisconnectPolicy only after owner decision.
10. Construct MatchService with all required dependencies.
11. Construct MatchRuntimeService.
12. Connect MatchRuntimeService listeners before MatchArrivalService.Start().
13. Start arrival admission.
14. MatchRuntimeService waits for RosterCompleted and all PlayerProfileSessionService sessions.
15. MatchRuntimeService calls InitializeMatch then StartMatch exactly once.

## Event ordering requirements

- ProfileSessionService must listen to PlayerAdmitted before arrival service starts.
- MatchRuntimeService must listen to RosterCompleted before arrival service starts.
- MatchRuntimeService must listen to ProfileLoaded before any player can complete admission.
- A roster completion event may arrive before the last profile is loaded; the runtime must retain the record and wait.
- A profile load event may arrive before RosterCompleted; runtime must wait for the durable roster record.
- A second distinct MatchId in one reserved server is rejected.
- Initialization is not repeated after partial initialization unless the services expose explicit rollback semantics.
- The same MatchId cannot produce multiple role assignments or duplicate reward settlement.

## Shutdown ordering

Recommended reverse ownership order:
1. Stop MatchRuntimeService listeners and new start attempts.
2. Stop MatchArrivalService admission/retries.
3. Stop MatchService timers and prevent new outcome changes.
4. Preserve durable role selection if shutdown interrupted an active, non-Closed match.
5. Destroy ObjectiveService and MapLoader state.
6. Release profile sessions after in-flight reward/purchase writes have settled or report persistence pending.
7. Destroy RoleHistoryStore and MatchBackend.
8. Destroy MonetizationService only after receipt handling is safely stopped; never acknowledge an unpersisted receipt.
9. Release runtime lock last.

Shutdown policy must explicitly handle a pending reward settlement. Do not clear a match record or finalize role history while a reward outcome is unresolved.

## Failure policy

- Invalid config or wrong place: fail startup closed.
- Backend unavailable: do not admit or initialize gameplay.
- Incomplete roster: remain pending only within a bounded, documented arrival policy.
- Profile lease unavailable: keep player out of gameplay and apply the approved retry/rejoin policy.
- Role history persistence unavailable: do not assign roles from an in-memory fallback.
- Missing map template/objective definitions: reject match initialization and preserve a diagnosable reason.
- Missing RewardPolicy or DisconnectPolicy: fail startup until approved dependencies are present; do not invent fallback values.
- Reward persistence failure: keep one immutable pending outcome and use idempotent settlement.
- Runtime shutdown: do not claim successful completion if reward settlement or transfer completion is pending.

## Required code changes later

- Add module requires and dependency construction in MatchPlaceBootstrap.
- Add MatchService, ObjectiveService, MapLoader, RoleService, RoleHistoryStore, RewardService, and MatchRuntimeService lifecycle ownership.
- Supply approved RewardPolicy and DisconnectPolicy.
- Connect MatchRuntimeService to arrival/profile events before admission starts.
- Ensure BindToClose cleanup uses reverse dependency order.
- Add bounded logs/metrics for every rejected or pending stage.

## No-testing constraint

This document is a design contract only. No runtime wiring, Studio execution, or test workflow is authorized by this artifact.

## Asynchronous lifecycle ownership addendum — static review 2026-12-26

The dependency graph must include cancellation ownership for all asynchronous workers, not only event-connection teardown:

- MatchArrivalService admission workers: generation/token checks after backend yields; no event publication after Destroy.
- PlayerProfileSessionService load workers: per-UserId generation/token bound to Player instance; old reconnect workers cannot clear or publish for a newer session.
- MatchRuntimeService startup workers: generation/token checks after yielding initialization/start calls; define compensation for partial initialization.
- MatchCoordinator watcher workers: invalidate and prevent post-Destroy completion side effects.

Shutdown ordering must invalidate producers before destroying BindableEvents or dependent services. A worker that resumes after invalidation must exit without publishing state or starting downstream work. See `04 - Research/19 - Admission Profile and Objective Graph Static Review.md` plus findings in reviews 15 and 18. Design only; no source changes.
