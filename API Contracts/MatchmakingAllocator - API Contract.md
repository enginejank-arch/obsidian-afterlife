Ruined Season — MatchmakingAllocator API Contract

Module: MatchmakingAllocator.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed integration contract; pure planner source added, orchestration integration pending
Depends on: MultiplayerConfig.lua; authoritative queue/party records; MatchCoordinator/MatchBackend integration

---

1. Purpose

MatchmakingAllocator plans match rosters from queued groups without splitting a group across matches. A group is an allocation unit (normally a private/public lobby party or a solo player represented as a one-player group).

The allocator is a pure planning component. It does not reserve players, mutate lobbies, create durable match records, transfer players, or assign roles.

2. Non-negotiable invariants

- A GroupId is assigned to zero or one match in a plan.
- Every UserId belonging to a group is assigned to that same match.
- A group is never divided to fill residual capacity.
- Members of one group may receive different objective roles after the complete match roster is locked.
- The final match roster has exactly one human Threat Controller and at least one Survivor before match start.
- The Threat Controller may be selected from any group in the final roster, including a full 12-player group.
- A 12-player group must be allocatable as one complete roster when the configured match maximum is 12. This does not approve 12 as the permanent maximum; the broader OD-060 population envelope remains bounded by its unresolved maximum/ratio decisions.
- Only Forming matches are eligible for additional groups. Live, locked, transferring, or terminal matches are never filled.

3. Priority model

Hard constraints:
1. Group integrity.
2. No duplicate UserIds or GroupIds.
3. Capacity and valid match state.
4. At least two total players before role assignment/start.

Optimization order:
1. Place oldest eligible groups into compatible existing Forming matches.
2. Among compatible existing matches, prefer best fit (least remaining capacity after placement) to reduce fragmentation.
3. Do not split a group merely because no existing match has enough remaining capacity.
4. Pack remaining whole groups using deterministic first-fit-decreasing ordering to reduce unused capacity. This is a deterministic heuristic, not a guarantee of globally optimal bin packing.
5. Preserve queue age as the tie-breaker for equal-sized groups.
6. Do not hold a valid 1 Survivor + 1 Controller match waiting for a preferred population target.

This keeps existing-match filling active while treating party integrity as an absolute constraint.

4. Public API

MatchmakingAllocator.Plan(groups, openMatches, maximumPlayers)

groups:
- Array of { GroupId: string, QueuedAt: integer, UserIds: array<positive integer> }.
- Solo players are represented as groups containing one UserId.
- GroupId must be stable for the lifetime of the queue entry.
- A player's UserId may appear in exactly one queued group or existing match.

openMatches:
- Array of { MatchId: string, State: "Forming", Capacity: integer, Groups: array<{ GroupId: string, UserIds: array<positive integer> }> }. The existing roster is represented by complete groups; do not accept an ungrouped UserIds-only snapshot.
- Only Forming matches may be considered.
- Capacity is bounded by maximumPlayers.
- Existing rosters must not contain duplicate UserIds.

maximumPlayers:
- Integer >= 2 supplied by validated shared configuration.
- Do not copy provisional values into code as permanent approved balance.

Returns:
- true, plan, nil on success.
- false, nil, reason on malformed or contradictory input.

Plan:
- ExistingMatchAssignments: deterministic assignments with AddedGroups, FinalGroups, AddedUserIds and FinalUserIds.
- NewMatchPlans: deterministic new rosters, with Groups, GroupIds and UserIds.
- DeferredGroups: intact groups that exceed the configured maximum, retaining GroupId, QueuedAt, UserIds and reason; they remain queued and are never fragmented.

5. Reservation and commit boundary

The caller must treat the plan as advisory until an atomic reservation/commit operation succeeds. Existing Forming match snapshots must include the GroupIds already committed to their current UserIds.

Required orchestration behavior:
- Revalidate every group revision, membership snapshot, player connection, queue age and match state immediately before commit.
- Reserve all members of each selected group atomically.
- Reserve every selected group at most once.
- Prevent a player from being reserved by two matches.
- Commit the complete group-to-match mapping under one idempotent allocation attempt identity.
- On reservation conflict, discard/recompute the affected plan; never partially commit a group.
- Preserve unselected/deferred groups in queue with original age and membership. DeferredGroups must retain QueuedAt so deferral does not reset queue priority.
- Never move a group already committed to a match without a compensating, authoritative release.
- Persist group membership and match allocation identity in the durable match/transfer record before teleport.
- Do not retrofit multi-lobby aggregation into MatchBackend by silently changing its single-LobbyId key/schema. A versioned composite transfer contract and repository migration/reconciliation design are required before multi-party transfer integration.

6. Role assignment boundary

After all selected groups have been committed into one authoritative final roster:
- RoleService receives the complete roster once.
- RoleService selects exactly one Threat using its existing fair-history policy.
- Every other player becomes a Survivor.
- GroupId is not a role restriction; a party may be split across Survivor and Threat objectives.
- RoleService must not create or mutate group allocation state.
- A threat-selection failure is a role-service failure to reconcile, not a reason to split the group or create a different match assignment.

7. Full 12-player party behavior

Given one group containing 12 unique eligible players and maximumPlayers=12:
- The planner creates or uses one match with all 12 UserIds.
- It does not require a thirteenth player.
- RoleService selects one member as Threat.
- The other 11 members become Survivors.
- All 12 retain the same MatchId and GroupId.
- The match is valid when map/controller readiness and other start gates pass.

8. Conflict examples

- Existing Forming match has 3 free slots; queued groups are sizes 5, 3 and 4. Place the size-3 group into the existing match. Pack sizes 5 and 4 into one new match if capacity permits.
- Existing Forming match has 11 free slots; queued group size 12. Do not split the group. Place all 12 in a new match; continue filling the existing match with other compatible groups/solos.
- Existing Forming match has 7 free slots; groups are 3 and 5. Place size 3 into the existing match; place size 5 intact into a new match.
- Groups of 3, 5 and 6 may share one 14-player match only if a future approved match capacity permits 14. Under the current provisional 12-player ceiling they must be packed into multiple matches without splitting. A 14–24 player social lobby may exist, but its queued group is deferred intact.
- A 12-player group plus one solo player: start the 12-player match if valid; the solo remains queued for another valid composition.
- If no queued group fits an existing match, create new match plans for the intact groups; do not wait indefinitely for a hypothetical fitting group.

9. Errors and safety

Required reasons include:
- InvalidMaximumPlayers
- InvalidGroups
- InvalidGroup
- DuplicateGroupId
- InvalidOpenMatches
- InvalidOpenMatch
- DuplicateMatchId
- InvalidUserId
- DuplicateUserId
- OpenMatchOverCapacity

Deferred group reason:
- GroupExceedsConfiguredMatchMaximum

No client may submit authoritative GroupId, membership, queue age, match capacity or role assignments. The server derives these from trusted records.

10. Required tests

- Group sizes 1, 2, 3, 5, 6, 11 and 12.
- Full 12-player group forms one match with all members intact.
- Threat selection from within a 12-player group does not invalidate allocation.
- Group of 12 is not split across an existing match with 11 free slots.
- Whole group fills an existing match when it fits.
- Existing-match best-fit behavior is deterministic.
- Multiple groups are packed deterministically into new rosters with reduced unused capacity; global bin-packing optimality is not promised.
- 3 + 5 + 4 packs into 12; 3 + 5 + 6 does not fit a 12-player ceiling.
- Solo groups fill compatible existing slots.
- Oversized groups remain intact in DeferredGroups.
- Duplicate users across groups/matches are rejected.
- Duplicate GroupIds across queued groups and existing Forming matches are rejected.
- Existing group membership is preserved in FinalGroups.
- Non-Forming matches are never modified.
- Queue age tie-breaks are deterministic.
- Concurrent reservations cannot double-assign a group or player.
- Stale group revision invalidates the affected plan.
- Disconnect before commit causes revalidation; disconnect after commit follows match lifecycle policy.
- RoleService failure never fragments or silently reallocates the group.
- 1v1 remains startable without preferred-population waiting.

11. Implementation status

- [x] Pure deterministic planning module authored.
- [ ] Planner static review and Luau parse/type validation.
- [ ] Automated unit/property tests.
- [ ] Atomic group reservation service.
- [ ] Queue orchestration and forming-match registry.
- [ ] Composite multi-group durable transfer record.
- [ ] MatchBackend/MatchCoordinator versioned integration.
- [ ] MatchPlace admission and role-assignment integration.
- [ ] Roblox Studio/live multiplayer verification.

The planner source is not yet wired into the runtime. This contract does not claim production matchmaking is complete.


## OD-066 capacity separation — 27 December 2026

The allocator maximum is the configured match maximum, not the social lobby maximum. A LobbyService queue snapshot may contain up to 24 members. If its complete group exceeds the configured match maximum (currently 12 provisionally), the allocator returns it intact in DeferredGroups with original queue age and membership. It must not split the group into multiple match plans. Solo groups of size one remain eligible to fill existing Forming capacity; final match minimum remains two.


## OD-066 oversized social group scenarios

| Scenario | Expected planner result |
|---|---|
| 1-player social lobby | Keep as a one-member queued group; may fill an existing Forming match; cannot start a one-player match |
| 12-player group; current match maximum 12 | Allocate as one match; RoleService may select 1 Threat + 11 Survivors |
| 13-player group; current match maximum 12 | Defer whole group with original QueuedAt and UserIds |
| 24-player social lobby; current match maximum 12 | Defer whole group with original QueuedAt and UserIds; never split into two matches |
| 13–24 player group after future approved match maximum increases | Re-evaluate against the newly configured match maximum; preserve same GroupId and membership |
