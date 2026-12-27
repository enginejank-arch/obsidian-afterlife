# Ruined Season — Group-Integrity Matchmaking Specification

**Decision:** OD-065  
**Date:** 27 December 2026  
**Status:** Owner-approved policy; runtime integration and verification incomplete  
**Authority:** Project Owner; canonical Obsidian vault root  
**Related:** OD-060, OD-064, OD-066; MatchmakingAllocator, MatchCoordinator, MatchBackend, LobbyService, RoleService

## 1. Approved behavior

The matchmaking system must satisfy all of the following:

1. A queued group is an indivisible allocation unit across matches.
2. Group members may receive different objective roles after the group has been committed to one match.
3. A full group of 12 must be allowed to form one match under the permanent owner-approved 12-player maximum. One member may be selected as Threat Controller; the other 11 become Survivors. The Controller assignment must not invalidate the match or split the group.
4. Compatible whole groups and solo players must be used to fill existing Forming matches.
5. If a whole group cannot fit an existing Forming match, keep the group intact and allocate it to a new match when the configured capacity permits.
6. After existing-match fill opportunities are considered, pack remaining whole groups into new matches using deterministic first-fit-decreasing ordering to reduce unused capacity. This is a heuristic, not a guarantee of globally optimal bin packing.
7. A valid two-player composition (one Survivor and one human Threat Controller) must not wait for the provisional preferred size.
8. An oversized group remains queued intact; it is never silently reduced or fragmented.

## 2. Priority and conflict resolution

**Hard constraints**
- Group integrity.
- Unique player and group membership.
- Configured capacity.
- Authoritative reservation and roster locking.
- Valid final role composition.

**Optimization objectives**
- Fill compatible existing Forming matches first.
- Prefer the tightest compatible fit to reduce stranded capacity.
- Pack remaining groups into the fewest new match plans.
- Use queue age to resolve equal-size/equal-fit choices.
- Start a valid match without waiting for a preferred population target.

No optimization may violate a hard constraint. Group integrity does not cancel the obligation to fill compatible match capacity: it changes the unit being packed from individual players to whole groups.

## 3. Concrete conflict resolution

| Situation | Required result |
|---|---|
| One 12-player group; maximum 12 | One match; 1 Threat + 11 Survivors; all 12 share MatchId and GroupId. |
| Existing match has 11 free slots; group size 12 | Do not split; create a separate match for the group and continue filling the existing match with other compatible groups/solos. |
| Existing match has 7 free slots; groups of 3 and 5 | Place group of 3 into existing match; allocate group of 5 intact elsewhere. |
| Existing match has 3 free slots; groups of 5, 3 and 4 | Place group of 3 into existing match; pack 5 and 4 into a new match if capacity allows. |
| Groups of 3, 5 and 6; configured capacity 12 | Do not put all 14 in one match and do not split; pack into multiple matches. |
| Groups of 3, 5 and 4; configured capacity 12 | All three whole groups may share one match. |
| Group of 12 plus one solo | Start the 12-player match if valid; keep solo queued for another valid match. |
| No whole group fits existing matches | Create new match plans for intact groups; do not wait indefinitely. |
| Threat-selection service temporarily unavailable | Preserve the locked group-to-match allocation; reconcile role assignment. Do not split or silently requeue members. |

## 4. Architecture

### MatchmakingAllocator
Pure planner. Accepts trusted queued groups, eligible Forming matches and validated capacity. Produces a deterministic plan. It does not reserve, persist, transfer or assign roles.

### Reservation / Queue Orchestrator
Revalidates group revision, membership, connectivity and match state; atomically reserves every member of selected groups; prevents double assignment; commits one idempotent allocation attempt. Existing Forming match snapshots carry complete group records (GroupId plus UserIds) so group membership and identity cannot be silently reused. Partial group reservation is forbidden.

### MatchBackend / MatchCoordinator
Current transfer architecture is single-LobbyId. Multi-party allocation requires a versioned composite transfer record that retains every source group/lobby, source revision, GroupId, roster, and allocation identity. Preserve the legacy DataStore name/key/schema and avoid dual writers. Do not silently overload the current single-lobby record.

### RoleService
Receives the final authoritative roster once. It selects exactly one Threat using persistent fairness history; all remaining players become Survivors. Group membership does not constrain objective-role selection.

### MatchPlace admission
Validate the composite transfer record, exact roster and group membership, connected arrivals, profiles and map/controller readiness before role assignment and match startup. The existing incomplete MatchPlace composition remains a separate P0 blocker.

## 5. Capacity boundary

A 12-player group must be supported by the permanent owner-approved 12-player maximum for this explicit scenario. OD-060 now makes 12 the permanent maximum. Every standard match has exactly one human Threat Controller and 1–11 Survivors; no additional human Threat Controllers are supported in the standard V1 composition. Preferred matchmaking population remains a tuning parameter and must not delay a valid 1+1 start.

## 6. Runtime and contract audit

- RoleService source already selects one Threat from the complete eligible roster and assigns all remaining players as Survivors; it uses shared MinimumPlayers/MaximumPlayers. Its API contract contained a stale 8–12 minimum and must be reconciled.
- MatchBackend currently validates one locked lobby snapshot and stores one LobbyId / one start token. It cannot safely accept multiple independent lobbies without a versioned composite record and reservation protocol.
- MatchCoordinator currently coordinates one LobbyService start attempt and one MatchBackend transfer. It must remain a transfer coordinator, not become the owner of party membership or role selection.
- LobbyService owns lobby membership and revisions. The allocator must use safe snapshots/public APIs and must not mutate its internal tables.
- MatchPlaceBootstrap does not yet compose the full gameplay runtime. A successful teleport is not proof that the match can start.

## 7. Required acceptance gates

1. 12-person group allocation produces one intact roster.
2. RoleService assigns exactly one Threat and 11 Survivors from that roster.
3. Every member retains the same MatchId and GroupId.
4. No group is split under any capacity conflict.
5. Existing Forming match fill is optimized with whole groups and solos.
6. 3+5+4 packs into 12; 3+5+6 does not.
7. 1v1 remains valid and does not wait for PreferredPlayers.
8. Concurrent allocators cannot reserve one player/group twice.
9. Stale group revisions and disconnects are handled before commit.
10. Composite transfer records survive uncertain transfer/restart without duplicate group launches.
11. MatchPlace admits only the exact committed roster.
12. Automated tests, Luau parse/type checks, Studio validation and live multiplayer checks are recorded separately.

## 8. Execution status

- [x] Owner policy recorded as OD-065.
- [x] MatchmakingAllocator pure planning module authored.
- [x] Dedicated allocator API contract authored.
- [x] RoleService contract reconciliation authored.
- [ ] Static review / Luau parser and type check.
- [ ] Automated unit/property/concurrency tests.
- [ ] Atomic reservation and queue orchestration.
- [ ] Versioned composite transfer record and recovery.
- [ ] MatchPlace composition and admission integration.
- [ ] Roblox Studio / live multiplayer verification.

**No production matchmaking completion is claimed.** The new planner is isolated until reservation, durable transfer and MatchPlace integration are complete. Human playtesting remains closed under OD-059.


## OD-065 second implementation tranche — 27 December 2026

The canonical feature branch now contains:
- Additive `M_<MatchId>` access through the existing sole MatchRecordRepository writer while preserving legacy `L_<LobbyId>` records.
- Pure V2 `CompositeMatchTransfer.lua` schema validation, exact source group/member identity, per-player attempt state and monotonic arrival helpers.
- MatchBackend V2 facade for composite preparation, group claims, launch state, arrival/failure and sanitized completed-roster retrieval.
- A source-group dispatch method that validates source JobId/lobby revision/member identity, persists group/player attempt claims before TeleportAsync, and records uncertain outcomes as LaunchUnknown.
- A MatchArrivalService composite branch using exact per-player attempt correlation and durable MatchBackend admission.

**Remaining hard blockers:** no durable global queue/allocation ledger or outbox; no MessagingService source-server dispatch worker/reconciliation; no MatchCoordinator lifecycle that closes every source lobby only after composite completion; no full MatchPlace runtime composition (existing MatchRuntimeService/RoleService/MatchService are not yet composed); no automated tests, Luau parser/type check, Studio or live multi-server verification. V1 single-lobby transfer remains unchanged.


## OD-065 local queue implementation update — 27 December 2026

The feature branch now adds explicit host queue/unqueue actions to LobbyService and WaitingRoomServer. Queue eligibility allows a single ready player to wait as a one-person group, while the existing match-start policy continues to require at least two players. Queued groups expose ordered server snapshots and can be locked only against an exact LobbyRevision; release preserves the original queue age. Any membership departure invalidates the queued group snapshot. This is only the local source-server half of reservation; the durable global queue and cross-server two-phase acknowledgement protocol remain open under #95.


## OD-065 composite coordinator and local queue update — 27 December 2026

The feature branch now includes strict QueueLobby/UnqueueLobby remote actions, separate solo-capable queue eligibility, revision-fenced local group locking/release, V2 composite record persistence through the existing repository, per-source-group dispatch in MatchBackend, composite arrival in MatchArrivalService and source-lobby completion reconciliation in MatchCoordinator. The local group dispatch is idempotent and fenced to the current source JobId and exact lobby snapshot. It persists per-player attempts before TeleportAsync and uses TeleportInitFailed's fifth TeleportOptions argument for exact correlation.

Still missing: durable global queue/allocation repository, two-phase cross-server reservation acknowledgements, durable dispatch outbox/polling, a worker that invokes BeginCompositeTransfer on every source server, MatchPlace gameplay runtime composition and all automated/runtime verification. See #95 and #96. No end-to-end matchmaking is claimed.


## OD-066 — social lobby versus match roster capacity

The waiting-room lobby is a social staging area with approved capacity 1–24. Match roster capacity is a separate configuration. Current match minimum is 2; current maximum 12 is a provisional technical ceiling, not a permanent approved maximum. Therefore:
- A 1-player lobby may exist and explicitly queue as a solo group.
- A 2–12 player group may be allocated intact when a match has sufficient capacity.
- A 13–24 player group may exist and queue intact but is deferred while the configured match maximum is 12.
- The allocator must never split an oversized group across matches.
- StartLobby and MatchBackend validate match capacity, not social lobby capacity.
