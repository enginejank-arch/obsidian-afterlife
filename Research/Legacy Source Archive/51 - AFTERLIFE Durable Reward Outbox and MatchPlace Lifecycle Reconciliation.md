# AFTERLIFE — Durable Reward Outbox, MatchPlace Composition and Lifecycle Reconciliation

**Research cut-off:** 2026-12-26  
**Source repository:** `enginejank-arch/Afterlife`, branch `main`  
**Vault:** `enginejank-arch/obsidian-afterlife`, branch `main`  
**Mode:** Read-only source inspection, architecture and design research.  
**Execution boundary:** No implementation, tests, playtests, Studio/runtime execution, publishing, deployment or production operations.

## Executive decision

The next integration milestone is not more feature code. It is a coherent result-to-reward-to-return lifecycle with durable obligations that survive player departure and server shutdown.

**Recommended design for owner approval:** introduce a durable per-participant reward outbox, keep PlayerDataService as the only profile writer, and let a future profile owner reconcile pending grants under its valid session lease. MatchService should determine the terminal outcome; MatchResultsService should finalize the immutable result; RewardService should create durable grant obligations from that result; a dispatcher should apply them to profiles and acknowledge them. A disconnected player must not need to remain in the original MatchPlace server for the match to finish its reward obligation.

This is a proposal, not an approved policy or implemented module.

## 1. Repository checkpoint

- Vault head: `a63a003e1936d4e73518df0e2fce41d36b28e19c`.
- Game source head: `591ec2adbf6d1880f5cb1466d41c02112cfcf832`.
- Compared game source from `2cd70cd2c68debe2332c4e600618c37ca0ffa973` to current head: exactly three documentation changes (README, Research/49, Research/50); no Lua source changes.
- Both repositories report zero open pull requests and zero open issues.
- Source contains 21 tracked Lua files (19 service modules and two bootstraps). No new runtime modules were added in this review.

Current authored domains: lobby/matchmaking, transfer/admission, role history/assignment, map/objective/match primitives, profile/session persistence, reward orchestration and purchase receipt primitives.

Missing V1 source/content still includes InventoryService, ResourceService, CraftingService, ShelterService, ThreatService, MatchResultsService, ReturnToHubCoordinator, MatchRecordRepository, RewardPolicy, approved DisconnectPolicy, trusted world-interaction adapters, map templates, client UI/input/camera/audio/animation and complete gameplay content.

## 2. Exact lifecycle findings from source

### 2.1 MatchPlace composition gap

Current `MatchPlaceBootstrap.server.lua` constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It starts profile sessions and monetization, then starts arrival admission.

It does not construct or start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService. MatchService requires RoleService, MapLoader, ObjectiveService, RewardService and DisconnectPolicy. RewardService requires RewardPolicy. These two policy modules are absent.

### 2.2 Consumer-before-producer event ordering

- PlayerProfileSessionService subscribes to MatchArrivalService.PlayerAdmitted.
- MatchRuntimeService subscribes to MatchArrivalService.RosterCompleted and ProfileLoaded.
- MatchArrivalService fires RosterCompleted inside the final arrival handler before Start() emits PlayerAdmitted for that final player.
- This is safe only when both consumers are connected before MatchArrivalService:Start(). The ProfileLoaded event for the final player is the later readiness signal.
- Required startup order: construct all dependencies; start profile-session listeners; start reward reconciliation listeners; start MatchRuntimeService listeners; start monetization receipt handling; start MatchArrivalService last.
- If any consumer starts after arrival, it can miss a one-shot readiness event. A durable/readable readiness snapshot is preferable to relying only on a transient event.

### 2.3 Pre-start departure is not covered

MatchRuntimeService currently forwards PlayerRemoving to MatchService only after `_started` is true. If a roster member leaves after RosterCompleted but before every profile loads, `_allProfilesLoaded()` remains false. There is no explicit pre-start roster-loss state transition or timeout/reconciliation contract.

The runtime needs separate handling for:
- departure before the roster is complete;
- departure after roster completion but before profile readiness;
- departure during initialization;
- departure during active play;
- departure during result/reward/return processing.

Do not silently shrink the roster or invent a timeout. Owner policy is required for abort, partial-roster continuation, or bounded recovery.

### 2.4 Disconnected-player reward conflict

PlayerProfileSessionService releases the profile on PlayerRemoving. MatchRuntimeService independently routes PlayerRemoving to MatchService. MatchService may resolve the match and RewardService iterates the full assignment table. PlayerDataService:GrantRewardTransaction currently calls `_updateOwnedSession`, which requires a live Player instance in Players plus an active local profile/session map.

The departed player's grant can therefore remain pending after the profile is released. Event listener order is not a safe coordination mechanism.

### 2.5 Reward input and result contract mismatch

Current MatchService passes a mutable match snapshot and outcome directly to RewardService. The vault's MatchResults/ReturnToHub contract says MatchResultsService owns immutable result construction/finalization and RewardService consumes the finalized result. That contract is not reflected in current source.

Future integration should not let RewardService independently trust a mutable snapshot as the canonical record of who won, who participated or which definition was used.

### 2.6 Match record persistence ownership mismatch

Current MatchBackend constructs `AFTERLIFE_MatchTransfers_v1`, key names and UpdateAsync transitions itself. The MatchRecordRepository contract assigns durable record persistence to MatchRecordRepository.

Recommended architecture: preserve MatchBackend as the orchestration/facade API consumed by MatchCoordinator and MatchArrivalService, while making MatchRecordRepository its sole private persistence dependency. Keep exactly one writer for the existing DataStore keys and schema. Do not introduce dual writes or two competing record formats. Schema/key migration must be explicitly designed before any extraction.

## 3. Proposed durable reward outbox

### 3.1 Ownership

- MatchService: sole authority for match phase and terminal gameplay outcome.
- MatchResultsService: validates and finalizes one immutable canonical result.
- RewardService: calculates grants from the finalized result using a versioned server-only RewardPolicy.
- RewardOutboxRepository: durable storage for each participant's grant obligation, independent of the participant's live session.
- PlayerDataService: sole writer for persistent player profile mutations, protected by the active profile lease.
- RewardOutboxDispatcher: applies a pending grant through PlayerDataService only while a valid profile session is owned, then acknowledges the outbox record.
- PlayerProfileSessionService: after profile acquisition, signals that the dispatcher may reconcile that UserId. It does not write profile data itself.
- ReturnToHubCoordinator: starts return orchestration only after the result and each required reward obligation have a durable reconciliation reference.

### 3.2 Stable identity and immutable payload

Use a deterministic grant identity:

`GrantId = MatchId + ":" + UserId + ":" + RewardDefinitionVersion`

The immutable grant envelope should include:
- SchemaVersion;
- GrantId, MatchId, ResultId, UserId;
- RewardDefinitionVersion;
- role and terminal outcome from the finalized result;
- server-calculated currency, experience, stat and cosmetic deltas;
- a canonical payload fingerprint;
- CreatedAt and source result revision.

Never accept grant amounts, role, contribution or outcome from the client. A duplicate GrantId with the same fingerprint is AlreadyApplied/AlreadyQueued. The same GrantId with a different fingerprint is Conflict, never silent success.

### 3.3 State model and order

Proposed states:
- PendingProfileApplication — durable grant record exists; profile mutation has not been confirmed.
- Applied — PlayerDataService confirms the profile transaction is durably persisted.
- Conflict — identity exists with a different immutable payload or an incompatible profile transaction.
- Unavailable — repository/profile persistence cannot currently establish a safe outcome.

Required sequence:
1. MatchService determines the terminal outcome.
2. MatchResultsService validates and durably finalizes the immutable result.
3. RewardService calculates each participant's immutable grant using the approved reward definition.
4. RewardOutboxRepository writes each participant grant idempotently. A partial batch is retried using the same GrantIds.
5. Once every roster member has a durable grant obligation or an explicitly approved non-reward status, the result/reward stage is recoverable and return orchestration may proceed.
6. When a valid profile session exists, RewardOutboxDispatcher calls PlayerDataService to apply the grant transaction.
7. PlayerDataService persists the profile mutation and a grant tombstone/fingerprint in the same profile-key UpdateAsync transaction.
8. Only after step 7 is confirmed does the dispatcher mark the outbox record Applied.
9. If the server crashes between steps 7 and 8, replay sees the matching profile tombstone and safely acknowledges the outbox without applying the reward twice.

A failed outbox write is Pending/Unavailable, not success. A profile-application failure leaves the outbox Pending. An acknowledgement failure causes safe replay.

### 3.4 Why a separate outbox is preferred

Writing a departed player's profile directly from the MatchPlace server would bypass the existing session-owner boundary and risk colliding with a newer server's active profile lease. Keeping the grant obligation in a separate durable record lets the match server record what is owed without mutating a profile it does not own. The next valid profile owner applies it under the normal lease.

Cross-key atomic transactions are not assumed. The outbox/profile two-step is safe only with immutable GrantIds, payload fingerprints, profile-side applied tombstones and replayable acknowledgement.

### 3.5 Required PlayerDataService contract changes

- Add an apply method that requires the currently owned profile session and accepts a durable grant envelope.
- Store GrantId plus canonical payload fingerprint and RewardDefinitionVersion in the profile-side transaction ledger.
- Return Applied, AlreadyApplied, Conflict, ProfileNotLoaded, SessionLost, Pending or Unavailable distinctly.
- A duplicate with a different amount/version/fingerprint must not return success.
- Do not expose a general-purpose userId-only profile write that bypasses session fencing.
- Define bounded tombstone retention only after durable replay/archival guarantees are approved.

The current RewardTransactions duplicate check only distinguishes transaction Type. It does not compare the original reward payload with a repeated payload. The future contract must close that semantic gap.

### 3.6 Match finalization semantics

The current MatchService waits for RewardService to return true before entering Results. Under the outbox model, define the meaning of success precisely:
- `QueuedDurably`: all participant obligations are durably stored and recoverable; not a claim that all profiles have already reflected the grant.
- `Applied`: profile persistence completed for a participant.
- `Pending`: durable queueing or profile application has an uncertain outcome.
- `Conflict`: a GrantId maps to a different payload.

MatchService may advance to the post-result stage only after the canonical result and all required grant obligations are durable. Player-facing UI must distinguish a pending grant from an applied balance. Do not report a grant as received merely because it was queued.

## 4. Proposed MatchPlace construction and lifecycle

### Construction dependency order

1. Configuration and platform services.
2. MatchRecordRepository, then MatchBackend facade.
3. PlayerDataService.
4. MatchArrivalService.
5. PlayerProfileSessionService.
6. RoleHistoryStore, then RoleService.
7. MapLoader.
8. ObjectiveService.
9. RewardOutboxRepository and RewardOutboxDispatcher.
10. Approved RewardPolicy, then RewardService.
11. MatchResultsService.
12. Approved DisconnectPolicy, then MatchService.
13. ReturnToHubCoordinator.
14. MatchRuntimeService.
15. MonetizationService and its approved catalog.

### Listener/start order

1. Start PlayerProfileSessionService so PlayerAdmitted is observed.
2. Start RewardOutboxDispatcher's ProfileLoaded listener.
3. Start MatchRuntimeService's RosterCompleted, ProfileLoaded and departure listeners.
4. Start MonetizationService after profile and receipt dependencies are available.
5. Start MatchArrivalService last; it is the producer of PlayerAdmitted and RosterCompleted.

### Readiness states

Proposed observable states:
- Constructing
- AwaitingRoster
- AwaitingProfiles
- InitializingWorld
- AssigningRoles
- ReadyToStart
- Starting
- Active
- ResolvingResult
- PersistingRewards
- Returning
- Recovering
- Closed
- Aborted

A server must not expose gameplay interactions until transfer admission, profile ownership, map content, objective graph, role assignment and required adapters are ready. Startup failure must preserve durable transfer/result obligations. The exact player-facing fallback and partial-roster policy remain owner decisions.

### Shutdown/drain order

Proposed shutdown order:
1. Stop accepting new gameplay and new return operations.
2. Stop new admission attempts.
3. Preserve match/result state and finish or persist durable result/reward obligations.
4. Drain in-flight receipt callbacks and return operations within the platform shutdown budget.
5. Persist/confirm outbox writes before releasing profile sessions.
6. Release profile sessions and stop profile heartbeat ownership.
7. Destroy gameplay services in reverse dependency order.
8. Leave unresolved durable records recoverable; never delete them as part of cleanup.

No exact shutdown duration is assumed here.

## 5. Other static source concerns to carry forward

- PlayerDataService retries UpdateAsync calls sequentially within each invocation but has no explicit per-user request queue across concurrent callers. Roblox's current player-data reference discusses ordered per-key processing because an older retry can otherwise overtake a newer mutation. Design a per-user serialized mutation queue before economy expansion.
- Its retry delay is deterministic rather than jittered. Platform best-practice docs recommend bounded exponential backoff with jitter for transient failures.
- Receipt processing correctly returns NotProcessedYet when the player/profile is unavailable and should preserve PurchaseId idempotency separately from match grant IDs.
- MatchService's current reward retry is bounded and in-memory. It is not durable across server shutdown; the canonical result/outbox must become the recovery source.
- MatchRuntimeService has no explicit pre-start departure state or owner-approved roster-loss policy.
- MapLoader and ObjectiveService require a real template with SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. Objective definitions are folders/configurations with attributes ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape. The manifest compiler must target this exact contract.
- ObjectiveService intentionally delegates trusted world interaction validation to server-owned adapters. Roblox security guidance explicitly warns that ProximityPrompt and ClickDetector signals can be triggered outside intended distance/state and require server-side context and rate validation.

## 6. Platform research update — official documentation

### Data and purchase correctness
Roblox's player-data purchasing guidance covers session locking, ordered per-key request processing, durable receipt recording and saving before returning PurchaseGranted. The guide explicitly warns that its sample is reference material, not a drop-in production solution. AFTERLIFE should preserve the one profile owner and separate receipt IDs from match grant IDs.

### DataStore request discipline
Roblox recommends in-memory session data, periodic and critical saves, staggered requests, retrying transient failures with bounded exponential backoff and jitter, and serializing requests per key. UpdateAsync is preferred when mutations depend on current state or multiple servers may write the same key.

### Client/server security
Roblox's security guidance says the server must validate every client-triggered action, including type/shape, permission, distance, player state, timing and rate. ProximityPrompts and ClickDetectors are not proof of a valid interaction. This reinforces the missing trusted objective/resource/shelter/threat adapter boundary.

### Discovery and retention
Discovery guidance distinguishes D1, D2–7 and D8–28 playtime/retention windows and highlights intentional co-play days, qualified play sessions, spend days and Robux spent per user. The separate Retention dashboard uses D1, D7 and D30 cohorts. Do not conflate these definitions. Instrument AFTERLIFE's funnel around first join, admission, profile readiness, role reveal, first meaningful action, match completion, return and repeat co-play. These metrics become actionable only after launch and owner-authorized operations.

## 7. Public competitor snapshot — 2026-12-26

These are volatile public Roblox experience-page snapshots, not private retention, revenue or conversion data.

| Experience | Public page snapshot | Current design signal |
|---|---|---|
| 99 Nights in the Forest | Page showed about 264.7k active users, 31.1B+ visits, updated 2026-12-25; description emphasizes building a camp with friends. | Co-op survival fantasy and recurring content are a meaningful comparison for AFTERLIFE's survivor preparation/shelter loop. Differentiate with player-controlled threat and competitive counterplay rather than copying its progression structure. |
| Forsaken | Page showed about 76.0k active users, 6.0B+ visits, updated 2026-12-25; description explicitly frames Survivors versus Killers and labels itself 1 vs All. | Closest asymmetric horror comparison in this small snapshot. AFTERLIFE must make the two threat fantasies, map objectives and survivor teamwork legible in the first session. |
| DOORS | Page showed about 14.1k active users, 8.1B+ visits, updated 2026-11-27; description frames it as horror/escape and encourages learning through runs. | Strong reminder that readable encounter language, escalating anticipation and replayable learning loops can support horror. AFTERLIFE's player-vs-player asymmetry remains its own differentiator. |

A public active-user counter changes continuously and can show unavailable/zero servers at a different capture. Visits and update timestamps are not retention or revenue. The full Top 50 competitor audit remains an ongoing research task; this is a dated spot sample only.

## 8. Future ideas register

- Durable grant inbox view in the post-match screen: "earned / saving / applied" with clear status and no false success.
- A reward ledger explorer for authorized support, linking MatchId → ResultId → GrantId → profile revision.
- Per-map objective manifests generated from one schema, with explicit version pins and migration rules.
- A readiness diagnostic that identifies the exact service gate without exposing secrets to players.
- A player-friendly rejoin path for a disconnected participant whose match result/reward is still reconciling.
- A creator-safe post-match recap based on immutable aggregate events and hidden-role privacy rules.
- Per-user serialized profile mutation queue with request budgets and shutdown draining.
- A versioned policy registry for disconnects, partial rosters, return destinations and reward formulas.
- A role-specific first-match tutorial that works without voice chat and teaches counterplay through the map itself.
- Cosmetics-first monetization only after real product IDs, benefit grants, support and refund procedures are approved.

## 9. P0/P1 continuation queue

### P0 — architecture before further source integration
1. Approve or revise the durable reward outbox model and profile-side idempotency fingerprint.
2. Reconcile MatchService → MatchResultsService → RewardService → ReturnToHubCoordinator APIs and lifecycle states.
3. Finalize MatchPlace composition, event subscription order, pre-start roster loss and startup failure recovery.
4. Decide MatchBackend facade / MatchRecordRepository persistence ownership and preserve a single writer.
5. Define shutdown drain ordering for receipts, profile leases, results, grants and transfers.
6. Approve RewardPolicy, DisconnectPolicy, partial-roster and return-continuity semantics.

### P1 — gameplay and platform completeness
1. Define the per-user serialized profile mutation queue and retry budget.
2. Compile both map manifests to the exact MapLoader/ObjectiveService schema.
3. Author trusted objective, resource, shelter and threat interaction adapters with server validation/rate limits.
4. Complete Resource/Inventory/Crafting/Shelter atomic transaction contracts.
5. Complete threat kits, counterplay, telegraphs and role-specific onboarding.
6. Complete client HUD/input/camera/audio/animation/accessibility design.
7. Define analytics event names, privacy classes, data retention and creator-safe recap boundaries.
8. Build the approved cosmetic catalog and support/receipt operations design after Creator Dashboard data exists.

## 10. Truth boundary

- This document records source inspection and proposed architecture only.
- No Lua files were changed.
- No modules were implemented or integrated.
- No tests, playtests, Studio/runtime execution, publishing, deployment or production operations occurred.
- All owner-only policies remain unapproved until the owner explicitly decides them.
- Authored source is not equivalent to tested, operational or monetized V1.

---
## 11. New profile lease fencing and shutdown findings — 2026-12-26

A deeper static review found a more fundamental persistence risk than the missing per-user queue. Current PlayerDataService SessionLock stores JobId and ExpiresAt only. _updateOwnedSession checks JobId and an expiry timestamp captured before its yielding UpdateAsync call; ReleaseProfile clears a lock when JobId matches. There is no unique token per profile acquisition. A delayed operation or release from an earlier Player instance can potentially be confused with a later same-server acquisition for the same UserId because JobId remains unchanged. A post-write Player-instance check cannot undo a mutation or lock clear already persisted.

Required design: a fresh opaque LeaseToken/acquisition generation on every profile load; compare exact token, JobId, current Player instance and expiry inside every non-yielding UpdateAsync transform. Evaluate current time inside the transform, not before the yielding request. Release must be token-aware. See source [Research/52 — Profile Lease Fencing, Ordered Persistence and Shutdown](52%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Shutdown%20Design.md) and vault [[Profile Lease Fencing Ordered Persistence and Shutdown Design]].

The current service has no per-user queue spanning UpdateAsync retries and publication of the returned profile into the in-memory cache. Roblox's official player-data reference explicitly explains how an older retry can overtake a newer mutation and describes a per-key queue that serializes the request and all retries. Current source retry delay is deterministic, while current best practice recommends bounded exponential backoff with jitter. References: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing and https://create.roblox.com/docs/cloud-services/data-stores/best-practices.

PlayerDataService:Destroy and ProfileSessionService:Destroy release profiles sequentially. Current MatchPlaceBootstrap has one cleanup callback but no unified drain state across gameplay, receipts, result/outbox writes and profile leases. Roblox's DataModel documentation says BindToClose callbacks run in parallel and the server waits at most 30 seconds. Design one shutdown coordinator, budget below the hard bound, freeze new mutations, drain per-user queues, preserve unresolved durable obligations and release only matching lease tokens. Reference: https://create.roblox.com/docs/reference/engine/classes/DataModel.

Additional idempotency concern: RewardTransactions and receipt ledgers can grow over time. Do not prune GrantId tombstones while an outbox or result can still replay them. Define replay horizon, archive proof, dispute window and migration guarantees before compaction.

This is static inference only. No same-server race, queue behavior or shutdown path was executed. No Lua source was changed.
