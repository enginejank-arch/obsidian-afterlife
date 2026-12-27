# 67 - AFTERLIFE MatchPlace Composition, Event Ordering, Roster Loss and Shutdown Design

**Date:** 2026-12-26  
**Mode:** Static source audit and lifecycle contract refinement.  
**Execution boundary:** No Lua implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

## 1. Scope

Advance P0 task 3 using the current MatchPlace bootstrap and event-producing services:
- composition-root dependency order;
- subscription-before-producer ordering;
- pre-start roster departure liveness;
- one shutdown coordinator;
- immutable result, reward outbox and per-player return ordering.

## 2. Current source baseline

MatchPlaceBootstrap currently constructs:
- MatchBackend;
- PlayerDataService;
- MatchArrivalService;
- PlayerProfileSessionService;
- MonetizationService.

It starts PlayerProfileSessionService, then MonetizationService, then MatchArrivalService. It does not construct or start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService, RewardService, MatchResultsService, RewardOutboxRepository or ReturnToHubCoordinator.

MatchRuntimeService exists, but the bootstrap does not inject or start it. MatchService requires the gameplay dependency graph and DisconnectPolicy. RewardService requires an injected RewardPolicy. Both policies are absent from tracked source.

## 3. Event ordering facts

MatchArrivalService.HandlePlayerAdded records arrival. When the final roster member makes the durable transfer State Completed, it fires RosterCompleted inside the arrival handler. After HandlePlayerAdded returns, MatchArrivalService.Start fires PlayerAdmitted for that player.

Therefore the final player's event order is:
1. durable final arrival is recorded;
2. RosterCompleted fires;
3. HandlePlayerAdded returns;
4. PlayerAdmitted fires;
5. PlayerProfileSessionService begins loading the final profile;
6. ProfileLoaded fires after successful load.

This ordering is valid only if every consumer subscribes before MatchArrivalService.Start begins producing admission events.

Required:
- PlayerProfileSessionService.Start subscribes to PlayerAdmitted before arrival starts.
- MatchRuntimeService.Start subscribes to RosterCompleted and ProfileLoaded before arrival starts.
- The bootstrap must not start arrival before all consumers, failure handlers and shutdown ownership are installed.
- RosterCompleted is not equivalent to all profiles loaded. Runtime start remains gated on every durable roster member being admitted and profile-loaded.

## 4. Proposed composition graph

### Construct, do not start producers

1. Validate MultiplayerConfig and PlaceId/reserved-server identity.
2. Construct shared infrastructure: Players, DataStoreService, TeleportService, HttpService, MarketplaceService and sanitized logger.
3. Construct the MatchRecordRepository persistence owner, then MatchBackend facade.
4. Construct PlayerDataService and its queue/lease dependencies.
5. Construct MatchArrivalService, but do not start it.
6. Construct PlayerProfileSessionService.
7. Construct RoleHistoryStore and RoleService.
8. Construct MapLoader and validate the pinned map manifest before match admission can reach gameplay.
9. Construct ObjectiveService and trusted objective interaction adapter.
10. Construct InventoryService, ResourceService, CraftingService and ShelterService when their source modules exist.
11. Construct CombatService, SurvivorStateService and EscapeCoordinator when their source modules exist.
12. Construct ThreatService and map hazard adapters against CombatService.
13. Construct MatchResultsService, RewardOutboxRepository, RewardService and ReturnToHubCoordinator.
14. Construct MatchService with the complete dependency graph and approved policy versions.
15. Construct MatchRuntimeService with MatchArrivalService, ProfileSessionService and MatchService.
16. Construct PersistenceShutdownCoordinator with ownership of freeze/drain/release ordering.
17. Construct MonetizationService with PlayerDataService, ProfileSessionService and the approved catalog.

This is a dependency proposal, not a claim that all named modules exist. Missing modules remain explicit V1 blockers.

### Start consumers before producers

1. Start the persistence/shutdown coordinator in Running mode.
2. Start ProfileSessionService so it subscribes to PlayerAdmitted.
3. Start MatchRuntimeService so it subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving.
4. Start result/outbox/return recovery consumers in a non-producing reconciliation mode.
5. Start MonetizationService only after profile-session gating and receipt recovery are ready.
6. Start MatchArrivalService last.

No player can enter active gameplay until durable transfer completion, profile readiness, role assignment, map readiness and every required service acknowledgement have succeeded.

## 5. Pre-start roster loss

Current MatchRuntimeService:_allProfilesLoaded checks every UserId in the durable roster. Its PlayerRemoving handler calls MatchService only when _started is true. If a roster member leaves after RosterCompleted but before all profiles load, the handler does nothing and the all-profiles predicate can remain false indefinitely.

Recommended conservative default:
- any locked-roster departure before ReadyToStart moves the runtime to RosterLossPending;
- freeze automatic startup;
- durably record the departed UserId and locked RosterRevision;
- abort-to-return for the remaining connected roster;
- preserve result/transfer recovery records and do not silently shrink the roster.

A reduced-roster continuation is allowed only if a new durable RosterRevision is committed, min/max capacity and role rules are revalidated, role history is safely assigned, and every participant is notified of the revised roster. This is not the default recommendation for V1.

Profile-load retry exhaustion must produce a terminal, observable pre-start state. Kicking a player and then waiting forever is not a valid recovery path.

## 6. Canonical result, grant and return order

1. MatchService freezes gameplay and participant snapshots.
2. MatchResultsService creates immutable ResultId/ResultRevision from MatchId, roster revision, map/config/objective versions and participant states.
3. RewardService derives versioned grant envelopes from that immutable result.
4. RewardOutboxRepository durably stores one grant obligation per eligible participant.
5. Only after the grant obligation is durable may dispatch begin.
6. PlayerDataService applies the grant under the recipient's current acquisition-fenced profile lease.
7. The outbox acknowledges Applied only after profile commit confirmation.
8. ReturnToHubCoordinator records an independent per-player return obligation and attempts the hub transfer.
9. Pending rewards and return obligations survive disconnect, teleport failure and server shutdown.

A result being finalized does not imply rewards are applied; a grant being queued does not imply a player has returned.

## 7. One shutdown coordinator

Current MatchPlaceBootstrap cleanup destroys monetization, profile sessions, arrival, PlayerDataService and backend in a fixed local function. It has no queue drain or durable outbox/result/return reconciliation. PlayerProfileSessionService also releases profiles on PlayerRemoving and during Destroy.

One coordinator must own:
- freeze new admission, gameplay mutations and economic mutations;
- stop arrival production;
- mark active match state as recoverable without inventing a terminal result;
- persist/finalize any already-authoritative result;
- preserve unresolved outbox and return obligations;
- drain per-user persistence queues within a bounded internal deadline;
- release only matching lease tokens after the user's queue is settled;
- retain unresolved leases until expiry if a safe release cannot be confirmed;
- destroy dependent services in reverse dependency order.

PlayerRemoving, startup failure and BindToClose must converge on idempotent lifecycle operations. Do not rely on listener ordering to decide whether rewards are saved before profile release.

## 8. Required observable lifecycle states

Recommended runtime states:
- Constructing
- Subscribed
- AwaitingRoster
- RosterFinalized
- LoadingProfiles
- RosterLossPending
- InitializingRoles
- LoadingMap
- InitializingObjectives
- ReadyToStart
- Starting
- Active
- FinalizingResult
- QueueingRewards
- Returning
- RecoveryRequired
- Closed

Every transition needs stable reason codes, MatchId correlation and a durable state where recovery must survive process loss. Do not log access codes, StartToken, LeaseToken or raw profile payloads.

## 9. Future ideas

- Player-facing readiness checklist with honest stages: transfer accepted, profile loaded, map ready, match ready.
- Recovery screen for partial return and pending rewards.
- Operator incident timeline from lobby start through per-player return.
- MatchPlace startup manifest with required module versions and content hashes.
- Pre-start roster-loss explanation and safe requeue path.
- Graceful shutdown dashboard showing queue drain and unresolved obligations.

## 10. Owner decisions still open

- Abort-to-return versus durable reduced-roster revision.
- Pre-start profile-load deadline and retry policy.
- Partial-transfer timeout and individual retry limits.
- Shutdown internal deadline and unresolved lease behavior.
- Return-to-hub retry/abandonment policy.
- Required readiness acknowledgements and approved policy versions.

## 11. Status truth

- [x] Current MatchPlace bootstrap composition inspected.
- [x] Final arrival event ordering inspected.
- [x] MatchRuntimeService pre-start roster-loss liveness gap inspected.
- [x] Consumer-before-producer composition and result/reward/return order designed.
- [x] Single shutdown coordinator ownership designed.
- [ ] Missing runtime modules authored (not authorized in this phase).
- [ ] Owner policy approval.
- [ ] Testing/verification (explicitly prohibited).
- [ ] Operational V1.

No source implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
