# Ruined Season — PartyService API Contract

**System:** Social party membership  
**Version:** 1.1  
**Status:** Proposed contract; OD-070 role-eligibility revision recorded  
**Authority:** OD-067, OD-070 and [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]]

## Responsibility

PartyService owns server-authoritative friend-group membership for matchmaking. It does not own Waiting Room lobby membership, global matchmaking queues, match rosters, role assignment or teleports.

## Invariants

- Premade parties contain 2 or 3 players.
- The leader is a member.
- Every UserId is unique and can belong to at most one active party.
- Party membership is versioned with monotonically increasing PartyRevision.
- Membership is frozen while a placement claim is in flight.
- Party members are queued and placed together; no silent split.
- Party admission is atomic; group identity is not a role restriction for initial match formation. After the complete final roster is locked, any admitted party member may be selected as the match's sole human Threat Controller; the other party members become Survivors in the same match.
- Active-match public backfill remains Survivor-only under OD-067. That backfill rule does not govern initial roster role assignment.
- Leaving or disconnecting a member invalidates stale placement revisions; no connected-subset placement.
- A party may dissolve only through explicit member/leader actions or a documented disconnect resolution policy.

## Logical record

PartyId, PartyRevision, LeaderUserId, ordered MemberUserIds, Invite records, Privacy, CreatedAt, UpdatedAt, State, ActivePlacementId.

## Required operations

- CreateParty(leader, invitedMemberIds) — creates a 2- or 3-member party only after every invite is accepted.
- InviteMember(leader, targetUserId) — leader-only; reject full parties, existing party membership and invalid targets.
- AcceptInvite(player, inviteId) — server verifies invitation and party revision before admission.
- LeaveParty(player) — removes only the caller; leadership succession is deterministic and recorded.
- DisbandParty(leader) — explicit disband; reject while a placement claim is committing.
- GetPartySnapshot(player) — returns only the authorized party snapshot.
- FreezeForPlacement(partyId, expectedRevision, placementId) — compare-and-set membership freeze.
- ReleasePlacement(partyId, placementId, outcome) — idempotently commits or releases the freeze after placement reconciliation.

## Failure behavior

Duplicate invitations and accepts are idempotent by InviteId. Stale PartyRevision returns Conflict. A party cannot be partially admitted. If a member disconnects before roster lock, cancel or hold the whole placement; never drop that member silently. Do not infer that Roblox friend status alone authorizes joining a party or private lobby.

## Verification

Test party sizes 2/3, rejection at 4, duplicate membership, invite replay, leader departure, concurrent invite acceptance, party revision conflict, freeze/release idempotency, disconnect during placement and no partial teleport.

Implementation remains pending; this contract is not proof of a PartyService runtime implementation.
