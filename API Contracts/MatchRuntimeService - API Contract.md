# AFTERLIFE — MatchRuntimeService API Contract

Status: Initial implementation committed; not wired into MatchPlace bootstrap.

## Purpose

MatchRuntimeService starts one match only after:
1. MatchBackend confirms every roster member has arrived.
2. MatchArrivalService validates each player.
3. PlayerProfileSessionService loads every roster member's profile.
4. The exact durable MatchBackend record is available.
5. MatchService successfully initializes the map, objectives, and roles.

## Dependencies

- Players
- MatchArrivalService
- PlayerProfileSessionService
- MatchService

## Events consumed

- MatchArrivalService.RosterCompleted
- PlayerProfileSessionService.ProfileLoaded
- Players.PlayerRemoving

## Rules

- A reserved MatchPlace server accepts one MatchId.
- A second distinct match record is rejected.
- Profile readiness is checked for every RosterUserId.
- MatchService.InitializeMatch is called once.
- MatchService.StartMatch is retried only if initialization already succeeded.
- Retryable role-history/persistence errors are retried.
- Non-retryable initialization errors reject the roster; players are not left in an uninitialized gameplay state.
- PlayerRemoving is routed to MatchService after match start.

## Current implementation

src/server/Services/MatchRuntimeService.lua

MatchArrivalService publishes RosterCompleted only after the final durable arrival and PlayerAdmitted after each individual verified arrival.

## Remaining work

- Wire the complete dependency graph into MatchPlaceBootstrap.
- Add partial-arrival retry and server shutdown recovery.
- Add safe player return flow if initialization fails.
- Add operational logging/alerts for repeated startup failures.


## Startup cancellation addendum — static review 2026-12-26 (research 24)

`_tryStart` can be suspended in `MatchService:InitializeMatch`; after it resumes, the worker proceeds to `StartMatch` without rechecking `_destroyed`. Require a runtime lifecycle generation captured by each startup worker and revalidated after every yielding call, before `StartMatch`, before `_started` publication, and inside delayed retry callbacks. Destroy invalidates the generation before disconnecting resources. See MATCH-003 and existing RUNTIME-002 in research 24.

No source implementation or tests were performed.
