# Lobby-to-Match Player Journey and Integration Architecture Review

Date: 2026-12-26
Wave: 44
Status: GitHub-only static source review and proposed design
Source repository: `enginejank-arch/Afterlife`, branch `main`

## Reviewed source inventory

| Source | Blob SHA | Relevance |
|---|---|---|
| README.md | `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345` | Explicit integration boundary and incomplete V1 inventory |
| WaitingRoomBootstrap.server.lua | `4c62d1f01f605fed2f431e532476ab82460f7cc8` | Lobby-place service composition |
| WaitingRoomServer.lua | `1d7f082c91527968638430ca6315ddcc763b6c0d` | Current client adapter and action schema |
| LobbyService.lua | `7a26d1dbfe7de81c324168119a7e824b07d2c2d9` | Authoritative lobby state |
| MapVoteService.lua | `5827da1724bfe8287262e477e420a7c53d8434e2` | Vote state and selection |
| MatchCoordinator.lua | `f920868092cd3fde3b323773463f258792b4d814` | Start and transfer orchestration |
| MatchArrivalService.lua | `d1b75d94b0f9542351466e307cba886d647515c4` | MatchPlace admission |
| MatchPlaceBootstrap.server.lua | `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15` | Current MatchPlace composition |
| MatchRuntimeService.lua | `f5f758f3478aa0b71145fe420d28b94d79080246` | Roster/profile barrier and match startup |
| MatchService.lua | `81c9bb8f67cd159eed530d6d357f818d2c0f76f6` | Match phases, outcomes, rewards, cleanup |
| MapLoader.lua | `2fa886737fa2f2d3658de8d5389171ae3b9bcc10` | Server map clone and structural requirements |
| ObjectiveService.lua | `6cf58331294e03b98fd484dea1b0fa542c2a438e` | Objective graph and progress authority |
| RewardService.lua | `e0ff47e3291d6496f44963cdd706b6e1a11c5de7` | Match reward orchestration |

## Executive finding

The project has a meaningful server-side lobby and transfer foundation, and individual MatchPlace building blocks exist. However, the complete player journey is not integrated. The clearest source-backed blocker is the composition boundary: `MatchPlaceBootstrap.server.lua` currently constructs the backend, profile sessions, monetization, and MatchArrivalService, then starts arrival admission. It does not construct or start MapLoader, ObjectiveService, RoleService, RewardService, MatchService, or MatchRuntimeService. README independently identifies the full MatchPlace runtime as not integrated.

This is not a minor UI omission. Until the MatchPlace runtime composition and player-facing client experience are designed and integrated, successful transfer/admission does not produce a complete playable match journey.

## Journey map

1. **Join Waiting Room** — profile session loads; player sees lobby discovery and personal lobby state.
2. **Create / discover / join** — client expresses intent; LobbyService owns membership, privacy, capacity, host, and revision.
3. **Configure and ready** — host updates allowed settings; members ready; policy and minimum player requirements gate start.
4. **Map vote** — host starts vote; members cast one current vote; server finalizes and writes selected map to LobbyService.
5. **Start authorization** — client requests start; MatchCoordinator revalidates authoritative lobby revision, host, and start token.
6. **Transfer preparation** — MatchBackend creates durable match/transfer record and reserved server identity.
7. **Teleport and partial arrivals** — each arrival supplies lookup hints; MatchArrivalService validates source place/game and delegates durable roster + MatchId + reserved server checks to MatchBackend.
8. **Roster completion** — backend marks the roster complete and MatchArrivalService emits RosterCompleted.
9. **Profile barrier** — MatchRuntimeService waits for every durable roster member to be present and have a loaded profile session.
10. **Match initialization** — MapLoader clones map; ObjectiveService loads objective graph; RoleService assigns roles; objective roster is set; MatchService creates authoritative match state.
11. **Match start and play** — phase state, timers, map-specific threat mechanics, survivor interactions, objectives, escape, and state replication.
12. **Outcome and rewards** — MatchService resolves outcome; RewardService calculates grants through approved server-only RewardPolicy; PlayerDataService persists idempotently.
13. **Results and return** — clients see results, match cleanup occurs, players are returned to a Waiting Room or next-match flow, and lobby/home/group voting state is restored according to approved product design.

Steps 1–9 have server-side components to varying degrees. Step 10 is implemented as service modules but not composed by the current MatchPlace bootstrap. Steps 11–13 are incomplete or lack the full runtime/client integration.

## Findings

### FLOW-001 — MatchPlace bootstrap stops before the match runtime

The current MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, and MonetizationService. It starts profile sessions and arrival admission, but does not compose the match gameplay dependency graph.

**Impact:** roster completion can be signaled, but there is no active MatchRuntimeService subscriber in the current bootstrap to initialize and start MatchService. The service modules existing in the repository does not mean they are operationally wired.

**Design:** introduce an explicit MatchPlace composition root with dependency ownership and startup order. It should construct MapLoader, RoleHistoryStore, RoleService, ObjectiveService, approved RewardPolicy, RewardService, MatchService, MatchRuntimeService, and then connect their lifecycle to the arrival/profile services. The composition contract must specify partial-start rollback and reverse-order cleanup. This remains design-only.

### FLOW-002 — No complete client presentation/controller layer is tracked

README and the prior client protocol review identify the absence of a tracked client UI/controller layer. WaitingRoomServer exposes a server adapter, but the repository does not yet define the complete client journey or MatchPlace presentation controllers.

**Impact:** server-side capability does not equal a player-usable experience. There is no complete flow for discovery, invitations, ready states, voting, transfer pending, role reveal, HUD, objectives, results, reconnect, or return.

**Design:** define screen/state ownership, server snapshots, transition triggers, loading/error/empty states, mobile and controller affordances, and accessible presentation. Client UI is never authoritative.

### FLOW-003 — Admission, profile readiness, and gameplay readiness are separate barriers

MatchArrivalService admits each user only after backend verification. MatchRuntimeService waits for all roster members and loaded profiles. These are separate and correct barriers, but the current bootstrap does not compose the latter. There is no defined operator-visible state for a roster that remains partially admitted or profile-pending.

**Impact:** players can remain in a transfer/loading limbo without a clear status or bounded recovery decision. Kicking a full roster after a non-retryable initialization error is a blunt terminal path.

**Design:** model TransferPending, AdmissionPending, RosterComplete, ProfileBarrierPending, Initializing, ReadyToStart, and InitializationFailed as explicit lifecycle statuses. Expose only sanitized progress to clients and detailed correlated state to operators. Define timeout ownership and recovery separately for teleport, admission, profile loading, role-history persistence, and content initialization.

### FLOW-004 — No role reveal / spawn / first-playable handshake is specified

MatchService assigns roles and initializes the map/objectives, but the tracked client protocol does not define role reveal, spawn readiness, loading synchronization, or the point at which active gameplay begins. Current MatchService transitions from Lobby to Preparation and later phases, but no complete client experience consumes these transitions.

**Impact:** a server may consider the match started while clients are still loading, do not know their role, or lack the correct map-specific controls.

**Design:** define a server-owned ReadyForPresentation barrier after role assignment and map initialization. Client acknowledgment may confirm presentation readiness but cannot delay indefinitely or authorize gameplay. Spawn placement and role-specific UI must be tied to the authoritative assignment snapshot. Define a bounded fallback for clients that fail to acknowledge.

### FLOW-005 — Objective graph completion is not equivalent to a complete win/escape loop

ObjectiveService tracks objective state and a FinalEscapeComplete flag. MatchService evaluates outcomes from objective snapshots and survivor counts. However, the map-specific interaction adapters, objective definitions/assets, escape-zone presence validation, and complete Warden/Disaster Controller counterplay are not integrated.

**Impact:** a state machine can exist without any trusted in-world path for players to advance it or for the Threat role to contest it fairly.

**Design:** each map needs a signed-off content manifest and objective graph, trusted interaction registry, server-side spatial validation, phase policy, threat counterplay hooks, escape participant eligibility, and final outcome rules. An objective marked final escape must not be treated as proof that every required survivor physically escaped unless the escape adapter supplies verified participant results.

### FLOW-006 — Results, return routing, and between-match continuity are undefined

MatchService includes Results, Returning, and Closed phases and reward retry behavior, but the current bootstrap does not construct MatchService. There is no complete client results presentation or authoritative return coordinator in the current source inventory.

**Impact:** players may receive an outcome without a reliable return journey, reward status, party continuity, or recovery path after partial disconnects.

**Design:** add a MatchConclusionCoordinator contract to own immutable final result, per-player reward delivery status, return eligibility, transfer operation identity, and cleanup. Define whether returning to a pre-match lobby, a personal home, or a new queue is selected by an approved product policy. Never clear durable reward/recovery state merely because the map instance is destroyed.

### FLOW-007 — Phase vocabulary and client-facing journey need one mapping

MatchService uses Lobby, Preparation, Active, Escalation, FinalObjective, Results, Returning, Closed. Lobby/transfer uses Open, Starting/Transferring, and Completed concepts in separate owners. The prior architecture has flagged phase vocabulary reconciliation.

**Impact:** UI, telemetry, support, and recovery can interpret "Lobby" differently between a Waiting Room and a MatchPlace. A client may display a match state inconsistent with the transfer backend.

**Design:** publish a canonical journey state model with bounded transitions and an explicit mapping from LobbyService, MatchBackend, MatchArrivalService, MatchRuntimeService, MatchService, and client presentation states. Avoid one global enum that collapses independent state machines; use correlated sub-state machines and one derived player-facing status.

### FLOW-008 — Partial failure and disconnect handling are not end-to-end

Transfer, admission, profile, role-history, gameplay, rewards, and return each have independent retry/failure behavior. Existing services do not yet expose one correlated player journey record or one support/recovery projection.

**Impact:** support cannot easily answer where a player became stuck, whether a reward was delivered, or whether a return teleport is safe to retry.

**Design:** create a JourneyCorrelation envelope: JourneyId, LobbyId, MatchId, TransferOperationId, UserId (restricted), current stage, state revision, reason code, and timestamps. Use stable operation IDs across retry boundaries, but never treat a client RequestId as durable authority. Add explicit per-stage owner, timeout, retryability, terminal condition, compensation, and operator escalation.

## Required state ownership

| State | Authority owner | Client responsibility |
|---|---|---|
| Lobby roster/settings/host/readiness | LobbyService | Render snapshot; submit intent |
| Vote state and result | MapVoteService + LobbyService map selection | Submit one vote; render result |
| Transfer and reserved server | MatchBackend + MatchCoordinator | Show progress; no admission claims |
| Match admission | MatchArrivalService + MatchBackend | No authority |
| Profile lease/readiness | PlayerDataService + ProfileSessionService | Show loading state |
| Map/roles/objectives/phases/outcome | MatchPlace runtime services | Render server projection; submit validated intent |
| Rewards/entitlements | RewardPolicy + RewardService + PlayerDataService | Show receipt/status; no grant claims |
| Return transfer and party continuity | Proposed MatchConclusionCoordinator + durable backend | Request/confirm UI intent only |

## Architecture decisions proposed

1. The Waiting Room remains the owner of lobby state; MatchPlace never recreates lobby authority from teleport payload.
2. The durable backend is the authority for transfer roster, MatchId, reserved-server identity, and arrival completion.
3. MatchPlace runtime starts exactly once after durable roster completion and all profile sessions are ready.
4. Match gameplay services are composed only in the MatchPlace composition root and never exposed as arbitrary remotes.
5. The server owns map, role, objective, phase, outcome, and reward state.
6. Client snapshots are versioned projections; client acknowledgment is advisory and bounded.
7. Match conclusion and return routing are separate from map cleanup and reward persistence.
8. Every stage has a correlation ID, explicit owner, retry policy, and recovery outcome.

## Integration gate checklist

- [ ] MatchPlace composition root dependency graph and cleanup order approved.
- [ ] Runtime starts exactly once for one durable MatchId per reserved server.
- [ ] Full roster and profile barrier have visible, bounded recovery states.
- [ ] Role assignment and spawn readiness are tied to server snapshots.
- [ ] Both maps have complete content manifests and trusted interaction registries.
- [ ] Map-specific threat abilities and survivor counterplay are integrated.
- [ ] Objective and escape rules produce unambiguous verified outcomes.
- [ ] Client UI covers Waiting Room through return, including errors/reconnect.
- [ ] Rewards are policy-approved, fingerprinted, and independently recoverable.
- [ ] Results/return coordinator and party continuity are specified.
- [ ] Operator support can locate a player by correlated journey stage.
- [ ] No human playtest gate opens until complete V1 is operational and monetized.

## Deferred design backlog

- FLOW-D01: one canonical JourneyStatus projection composed from independent service state machines.
- FLOW-D02: reconnect/rejoin policy during admission, preparation, active match, results, and return.
- FLOW-D03: graceful partial roster policy when a member never arrives.
- FLOW-D04: client loading acknowledgments with server-owned timeout and fallback.
- FLOW-D05: role reveal sequencing and anti-spoiler replication boundaries.
- FLOW-D06: spectator/late-arrival policy (default deny until explicitly designed).
- FLOW-D07: result persistence and player-facing reward ledger.
- FLOW-D08: party continuity across match conclusion and new lobby creation.
- FLOW-D09: support diagnostics and player-facing recovery codes.
- FLOW-D10: platform-specific mobile/controller navigation and accessibility.

## Explicit non-actions

No game source changed. No runtime composition, UI, client controller, map adapter, coordinator, or gameplay feature was implemented. No tests, Studio, simulation, publishing, deployment, or playtesting occurred. This is static source review and proposed architecture only.
