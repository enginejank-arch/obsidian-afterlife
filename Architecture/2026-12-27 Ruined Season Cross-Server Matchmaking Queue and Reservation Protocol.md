# Ruined Season — Cross-Server Matchmaking Queue and Reservation Protocol

**Date:** 27 December 2026  
**Authority:** OD-065 and OD-066  
**Status:** Architecture target; implementation split into #94, #95 and #96  
**Canonical source:** Obsidian vault in `enginejank-arch/obsidian-afterlife`

---

## 1. Why a distributed protocol is required

LobbyService is currently an in-memory service instantiated independently by each WaitingRoomBootstrap. A server can access Player instances only for players connected to that server. Therefore a single queue worker cannot directly lock or teleport party members owned by other waiting-room servers.

The allocator is pure and deterministic. It is not a distributed reservation system. MessagingService is not durable and cannot be the authority for group membership, allocation or transfer completion.

## 2. Authority boundaries

| Component | Owns | Must not own |
|---|---|---|
| LobbyService | Local lobby membership, host, readiness, revision, local lock/transfer state | Global queue, cross-server transfer record |
| MatchmakingQueueRepository (target) | Durable queued group snapshots, allocation claims, reservation acknowledgements, dispatch outbox | Player Instances, TeleportAsync |
| MatchmakingAllocator | Pure whole-group roster planning | Reservation, persistence, roles |
| MatchRecordRepository | Sole durable writer for V1 and V2 transfer records | Queue policy, teleport orchestration |
| MatchBackend | Public V1/V2 transfer facade, exact transfer state, per-source-group teleport dispatch | Direct caller access to repository |
| MatchCoordinator / queue orchestrator | Source lobby validation, composite lifecycle, dispatch/reconciliation | Direct repository writes |
| MatchArrivalService | Destination-side durable admission through MatchBackend | Trusting TeleportData as authorization |
| MatchPlace runtime | Profile/map/controller readiness, RoleService and match start | Altering committed group-to-match mapping |

## 3. Durable queue entry

A queued group represents one complete party/lobby and includes:

- GroupId and LobbyId.
- Exact LobbyRevision.
- Complete ready member snapshot: UserId, JoinOrder, JoinedAt.
- MapId.
- Original QueuedAt.
- SourcePlaceId and SourceJobId.
- Queue entry state and monotonic revision.

Group membership is derived from the server-owned LobbyService snapshot. Clients never submit authoritative member lists, GroupIds, queue timestamps, source server IDs or revisions.

Private parties join the public matchmaking queue only through explicit host action. Queueing freezes membership/readiness/settings mutations until unqueue or reservation resolution. The queue record preserves the original age across deferral/retry.

## 4. Allocation priorities

### Hard constraints

1. A GroupId and all of its members map to zero or one MatchId.
2. No duplicate UserIds or GroupIds.
3. No roster exceeds validated MaximumPlayers.
4. Only Forming matches are eligible for additional groups.
5. A group that does not fit is never split.
6. A final match must have at least the configured two-player minimum before roles/start.

### Optimization order

1. Consider compatible existing Forming matches first.
2. Place the oldest compatible whole groups into those matches.
3. Prefer best fit among compatible matches to reduce unusable residual capacity.
4. Use solo players as one-person groups to fill compatible residual slots.
5. Pack remaining whole groups into new match plans using deterministic first-fit-decreasing.
6. Preserve queue age and group membership for any deferred group.

A full group of 12 cannot be split to occupy 11 remaining slots in an existing match. It forms a new 12-player match; other queued groups/solos can continue filling the 11-slot match.

The planner's FFD packing is a deterministic heuristic, not a global optimality guarantee. Group integrity outranks capacity optimization.

## 5. Existing Forming match semantics

A Forming match is a durable composite roster that has not crossed the immutable dispatch barrier. It may accept additional whole groups while all source-group reservations remain uncommitted.

Once the complete allocation is committed and any group dispatch begins, the roster becomes immutable. Do not append groups to a match after any source group has started teleporting.

A valid 1 Survivor + 1 human Threat Controller roster must start once the allocation pass has considered already-queued compatible groups. It must not wait indefinitely for PreferredPlayers. This resolves the apparent conflict: fill existing Forming capacity with groups already available, then start a valid minimum roster without speculative waiting.

## 6. Two-phase distributed reservation

### Phase A — allocation claim

The queue repository atomically claims the selected complete groups under one AllocationId and preassigned MatchId. It records exact source JobId, LobbyId, LobbyRevision, members and original QueuedAt. This is a reservation intent, not yet permission to teleport.

### Phase B — local source reservation

Each source server receives or polls its pending reservation and:

1. Confirms the message targets its current JobId and LobbyPlace.
2. Revalidates the exact local lobby revision and complete membership.
3. Locks the whole local group with a server-generated StartToken.
4. Returns the locked snapshot and resulting revision as a reservation acknowledgement.

The global allocation becomes Committed only after every selected group acknowledges. If any source group cannot be locked, abort/recompute without dispatching any group. A source server must not partially lock or transfer a party.

A stale revision, disconnect, changed membership, map mismatch or server identity mismatch invalidates the allocation attempt. Queue age and complete membership are retained.

## 7. Composite transfer and dispatch outbox

After all groups are reserved:

1. MatchBackend prepares one V2 `M_<MatchId>` record through MatchRecordRepository.
2. The V2 record stores every source group, source lobby revision/token, source JobId/PlaceId, complete ready member list, final roster, map and reserved destination.
3. The queue repository persists one dispatch outbox item per source group.
4. MessagingService may wake a source server, but it is never the durable source of truth.
5. Each source server polls/reconciles its outbox and claims its own group dispatch using a lease/fencing identity.
6. MatchBackend revalidates the local Transferring snapshot and exact source group before teleporting that server's Player instances.
7. Every player receives the same MatchId/GroupId and a map of per-player attempt IDs in TeleportData. TeleportData is correlation only; MatchBackend verifies every value against the durable record.
8. TeleportInitFailed uses its TeleportOptions argument to correlate the exact player attempt. ArrivalVerified is monotonic and cannot be overwritten by failure.
9. A thrown/uncertain teleport call becomes LaunchUnknown. No whole-group relaunch is permitted merely because a call timed out or the source process restarted.
10. Destination admission is complete only when every exact roster member has a verified arrival.

## 8. Completion

Each source lobby remains Transferring until the composite record confirms the entire committed roster has arrived. Each source server then completes its local LobbyService transfer idempotently using the exact LobbyId/StartToken. Missing or unresolved arrivals do not authorize a smaller match or release the party into another match.

MatchPlace starts only after full roster admission and profile/map/controller readiness. RoleService is invoked once with the complete roster. A 12-player party remains one match while one member becomes Threat and 11 become Survivors.

## 9. Persistence compatibility

- V1 remains `AFTERLIFE_MatchTransfers_v1 / L_<LobbyId>` with its existing schema.
- V2 composite records use `M_<MatchId>` in the same DataStore and the same sole MatchRecordRepository writer.
- MatchBackend is the only public transfer facade.
- No second writer, dual-write, silent V1 reinterpretation or migration of unresolved V1 records.
- Queue ledger and transfer record have separate responsibilities: queue allocation/dispatch versus match transfer/arrival. AllocationId links them idempotently.
- An interrupted operation must be reconciled from durable state; local caches and MessagingService messages are hints only.

## 10. Failure matrix

| Failure | Required response |
|---|---|
| Group no longer fits | Keep intact; new match or defer |
| Stale LobbyRevision | Abort/recompute allocation; preserve age |
| One source group reservation fails | Do not dispatch any group; release/reconcile locks |
| Source server misses message | Durable outbox poll/reconciliation |
| Duplicate message | Same AllocationId/dispatch identity returns prior result; no second launch |
| DataStore unknown write | Pending; verify before replay |
| TeleportAsync uncertain | LaunchUnknown; no blind relaunch |
| Exact per-player TeleportInitFailed | Record only matching PlayerTransferAttemptId |
| One player arrives late | Preserve Partial; do not start reduced roster |
| All players arrive | Mark composite Completed; then complete each source lobby |
| MatchPlace profile/map/controller not ready | Keep admitted roster staged; do not start gameplay |

## 11. Execution tracking

- [x] OD-065 owner policy and pure allocator.
- [x] Additive V2 composite schema and MatchId key namespace.
- [x] MatchBackend V2 facade and per-source-group dispatch method authored.
- [x] MatchArrivalService composite arrival path authored.
- [ ] Durable global queue/allocation repository.
- [ ] LobbyService queue/lock/release APIs.
- [ ] Two-phase reservation acknowledgement protocol.
- [ ] Durable dispatch outbox, leases and MessagingService wake-up.
- [ ] MatchCoordinator composite reconciliation and source-lobby completion.
- [ ] MatchPlace runtime composition with RoleService/MatchService.
- [ ] Automated tests, Luau parser/type check and Studio/live multi-server validation.

**No end-to-end matchmaking, production readiness, deployment or human playtest is claimed.**


## Canonical implementation contracts

- [[../API Contracts/MatchmakingQueueRepository - API Contract]] defines the global durable queue ledger, allocation claims, two-phase reservations and dispatch outbox.
- [[../API Contracts/MatchmakingQueueService - API Contract]] defines queue publication, allocation orchestration and source-server workers.
- [[../API Contracts/CompositeMatchTransfer - API Contract]] defines the V2 M_<MatchId> transfer record.

Implementation work is tracked in GitHub #94 (umbrella), #95 (global queue/outbox) and #96 (MatchPlace runtime composition).

## OD-066 capacity boundary

Queue entries may represent social lobbies of 1–24 players. The allocator receives the separate configured match maximum (currently 12 provisionally). A queued group larger than that maximum is retained intact in DeferredGroups, with original queue age and membership. It is not reserved or split. Match start still requires at least two players. This separation is owner-approved under OD-066.
