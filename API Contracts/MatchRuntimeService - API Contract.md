# MatchRuntimeService — API Contract

**Date:** 2026-12-26  
**Status:** Design-only contract; current module exists but is not composed by MatchPlaceBootstrap.

## 1. Responsibility

MatchRuntimeService is the MatchPlace lifecycle coordinator. It consumes the durable completed roster, waits for every exact roster Player to be admitted and profile-loaded, initializes the gameplay graph, commits Active start, routes post-start departures to MatchService and coordinates pre-start abort/return.

It does not own durable transfer records, profile storage, combat state, objective graphs, rewards or return persistence.

## 2. Dependencies

Required:
- Players;
- MatchArrivalService;
- ProfileSessionService;
- MatchService;
- MatchResultsService;
- ReturnToHubCoordinator;
- ShutdownCoordinator;
- Config/clock/logger;
- optionally a durable MatchAttemptRepository interface for readiness/abort state.

## 3. Start ordering

MatchPlace bootstrap must:
1. construct all services;
2. start ProfileSessionService (subscribes PlayerAdmitted);
3. start MatchRuntimeService (subscribes RosterCompleted, ProfileLoaded and PlayerRemoving);
4. start result/return recovery consumers;
5. start MatchArrivalService last.

RosterCompleted may fire before PlayerAdmitted for the final player. Runtime must treat it as durable roster completion only and wait for ProfileLoaded.

## 4. API

- Start() -> Started | AlreadyStarted | ServiceUnavailable
- OnRosterCompleted(matchRecord)
- OnProfileLoaded(player, profile)
- OnPlayerRemoving(player)
- BeginAbort(reason, userId?)
- RevalidateRoster(stage)
- BeginInitialization(generation)
- CommitActive(generation)
- GetReadinessSnapshot()
- BeginShutdown()

All callbacks must be idempotent by MatchId and lifecycle generation.

## 5. State model

Match:
WaitingForArrivals -> RosterComplete -> ProfilesLoading -> ReadyToInitialize -> Initializing -> ReadyToStart -> Starting -> Active
Pre-active failure -> AbortingPreStart -> ReturnPending -> Closed
Active match -> Results -> Returning -> Closed

Participant:
TransferPending -> Admitted -> ProfileLoading -> Ready
Pre-start loss -> DepartedPreStart/ProfileFailed/ReturnPending/Returned
Active loss -> ActiveDisconnected -> canonical SurvivorState/DisconnectPolicy state

## 6. Pre-start roster policy

Recommended default: AbortLockedRoster. Any departure, profile failure or readiness deadline expiry before Active freezes startup and aborts the entire locked roster. Do not silently shrink the roster. Reduced-roster continuation requires a new durable roster revision and owner approval. Reconnect grace is not assumed; it requires exact MatchId/reserved server/roster proof and a fresh profile lease.

Abort writes an immutable AbortedPreStart result and per-player return obligations. It does not grant normal win/loss rewards. Consolation reward and exact deadlines require owner approval.

## 7. Async safety

- Revalidate all roster Player instances and profile leases before initialization.
- Revalidate after every yielding dependency operation.
- Use a lifecycle generation/cancellation token; Destroy/Abort invalidates stale async startup tasks.
- Revalidate immediately before Active commit.
- Before Active, PlayerRemoving transitions to abort; after Active, delegate to MatchService.
- Startup errors clean partially initialized maps/objectives/roles and enter durable abort/return, not a bare Kick-only path.

## 8. Return obligations

ReturnToHubCoordinator owns durable ReturnId per UserId/MatchId/ResultId. It persists obligations independently of live Player objects, teleports only a currently connected exact Player, retries only that participant and confirms lobby arrival from durable state. Unknown teleport outcomes remain Pending. Departed players reconcile on next valid join.

## 9. Status

- [x] Current source event order and pre-start roster-loss gap documented.
- [x] Proposed state model and abort policy documented.
- [x] Bootstrap order specified.
- [x] Return contract specified.
- [ ] Owner approval of policy and timing.
- [ ] MatchPlace bootstrap contract reconciliation.
- [ ] Implementation separately authorized.
- [ ] Testing separately authorized.

No implementation or testing occurred.


---

## Source constructor and readiness lifecycle reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current source MatchRuntimeService.new requires only Players, MatchArrivalService, ProfileSessionService and MatchService. This is insufficient for the expanded lifecycle described in this contract. The future constructor/dependency graph must include the approved MatchResultsService, ReturnToHubCoordinator and ShutdownCoordinator interfaces, plus config/clock/logger as required. No source implementation is implied.

Required event consumers must be connected before MatchArrivalService starts:
- RosterCompleted;
- ProfileLoaded;
- PlayerRemoving for both pre-start and active phases;
- result/return/outbox recovery events where required.

Current source only forwards PlayerRemoving to MatchService after _started is true. The future runtime must record pre-start roster loss, invalidate the current lifecycle generation, and enter the approved abort/return path rather than waiting indefinitely or silently shrinking the roster.

Every yielding initialization stage revalidates exact roster Player instances, profile lease readiness and MatchId/context revision. A stale async task cannot commit Active after abort/destroy. RosterCompleted remains separate from ProfileLoaded, MatchRuntimeReady and Active.


---

## Exact current source lifecycle gap audit — proposed revision 1.2

**Status:** Proposed; owner approval pending.

Static source inspection of MatchRuntimeService.lua confirms:
- Current constructor requires only Players, MatchArrivalService, ProfileSessionService and MatchService. It does not receive MatchResultsRepository/MatchResultsService, ReturnToHubCoordinator, ShutdownCoordinator, MapLoader, RoleService, ObjectiveService or other gameplay dependencies directly.
- Start subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving, but PlayerRemoving is forwarded to MatchService only after _started is true.
- A roster member leaving after RosterCompleted but before every profile is loaded can leave _allProfilesLoaded false indefinitely; no pre-start departure event changes lifecycle state.
- Startup retries use a hard-coded task.delay(5) and no approved deadline/backoff configuration.
- Non-retryable initialization/start failure kicks the locked roster; it does not persist an immutable AbortedPreStart result or per-player ReturnLedger obligations.
- Destroy disconnects event connections and clears them, but does not invalidate an explicit lifecycle generation or ask partially initialized MatchService/map/objective services to clean up.
- The async task spawned by _tryStart does not revalidate _destroyed/lifecycle generation immediately before committing _started=true. A late completion can race shutdown/destroy.
- No explicit MatchRuntimeReady acknowledgement exists; current code directly calls MatchService.InitializeMatch/StartMatch once all profiles are loaded.

The target contract requires lifecycle generation/cancellation, pre-start roster-loss handling, a durable abort/result + return path, post-yield roster/profile revalidation, and cleanup of partial initialization. MatchResultsRepository is the proposed durable owner of Result + RewardPlan + GrantDeliveryLedger + ReturnLedger; a separate RewardOutboxRepository is not the V1 authority.

The hard-coded five-second retry and Kick-only failure path are current source behavior, not approved production policy.


## Source reconciliation addendum — 2026-12-26

P0-I confirms MatchPlaceBootstrap currently does not construct MatchRuntimeService or subscribe to MatchArrivalService.RosterCompleted. The runtime service therefore has no current bootstrap caller through the roster-completion path. A target RosterAdmissionCoordinator (or equivalent explicit lifecycle owner) must subscribe before arrival Start, validate one-time complete-roster context, wait for all profile sessions, hold players in non-interactive staging, then initialize the map/objective/role/runtime dependency graph with generation fencing and partial cleanup. Do not treat the existing MatchRuntimeService contract or module as operationally integrated merely because its source exists.


## Source reconciliation addendum — 2026-12-26 (P0-J)

Current source MatchRuntimeService ignores PlayerRemoving until _started, so a roster member leaving during profile wait can leave _allProfilesLoaded false indefinitely. Non-retryable initialization/start failures kick connected roster members without creating durable abort/return obligations. Destroy disconnects events but does not fence in-flight async work or delayed retry callbacks.

Required contract alignment:
- Introduce per-MatchId lifecycle generation and explicit states from AwaitingRoster through Terminal.
- On every async continuation, revalidate generation, service lifetime, durable roster revision, connected player set and exact profile lease ownership before side effects.
- Pre-start roster loss transitions to a durable owner-approved recovery/abort policy; never wait indefinitely or treat a Kick as lifecycle completion.
- Initialization failure creates durable abort and per-player return obligations.
- Shutdown cancels future callbacks, freezes new lifecycle work, and reconciles in-flight initialization before releasing dependencies.
- Match activation occurs only after durable roster, all profile leases, map provenance and every required service readiness acknowledgement agree on MatchId/context revision.

Do not choose partial-roster policy, retry budgets or abort deadlines without owner approval. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


---

## Canonical source implementation delta — 27 December 2026

Implemented on `codex/rs-matchmaking-matchplace-implementation-v4`:
- MatchRuntimeService subscribes to PlayerRemoving as an always-on consumer, intended to be started before MatchArrivalService.
- Departures observed before RosterCompleted are retained and reconciled against the frozen roster when RosterCompleted arrives.
- A departure or missing roster Player before Active invalidates startup; MatchRuntimeService does not silently shrink the roster or proceed to InitializeMatch/StartMatch.
- A departure during yielding match initialization is rechecked before StartMatch; partially initialized MatchService resources are destroyed rather than committed Active.
- `RosterInvalidated` and `GetStartupStatus()` expose the blocked pre-start state to a future abort/return coordinator.

This is a safe pre-start gate, not the complete lifecycle contract. Durable abort result, per-player return obligations, reconnect policy, deadline policy and MatchPlace bootstrap integration remain unimplemented. No tests or Roblox runtime verification have been performed.