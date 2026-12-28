# Ruined Season — Party-Aware Matchmaking and Session Continuity

**Date:** 27 December 2026  
**Authority:** OD-067 and OD-068  
**Status:** Owner-approved product requirements; architecture and policy implementation in progress  
**Scope:** V1 public matchmaking, premade parties, public-match fill/backfill, post-match continuation and return-to-lobby flow.

## 1. Binding population envelope

- Public/social Waiting Room lobbies are joinable public map instances where players can meet random players, invite friends and form groups; they hold 1–24 players.
- Matches hold 2–12 total players.
- Every match has exactly one human-controlled Monster or Disaster Threat Controller and 1–11 Survivors.
- Lobby occupancy is not a match roster. A 13–24 player lobby is not transferred as one match.
- Parties of 2 or 3 are atomic matchmaking units. Never split a party to fill remaining slots.

## 2. Premade parties

### Requirements

1. Players can form a party of 2 or 3 friends and queue together for public matches.
2. Party membership is server-authoritative, versioned and immutable while a placement claim is in flight.
3. A party is admitted to a candidate public match only when every party member is eligible and the whole party fits.
4. A party of 3 can fill exactly three open Survivor slots. Example: a public match at 9/12 becomes 12/12.
5. A party of 3 cannot enter a match with only two open slots. The party remains queued or cancels; members are not split.
6. A party of 2 follows the same whole-party rule.
7. A queued party may cancel or return to the public lobby before the roster-lock/teleport commitment.
8. Each UserId can belong to at most one active party, queue ticket or match-placement claim.

### Role integrity

**Owner-approved revision — OD-070:** Party identity is an atomic queue-admission and continuity unit, not a role-eligibility boundary. This revision supersedes the earlier Survivor-only party role rule for initial match formation. Survivor-only active-match backfill remains unchanged.

Premade parties are atomic matchmaking/allocation groups, not role-locked teams. For initial match formation, RoleService receives the complete committed roster and may select any member—including a member of a premade party—as the match's single human Threat Controller. All remaining players, including other members of that party, are Survivors in the same match. GroupId is never a blanket Threat-eligibility exclusion. This does not split the party across different matches or admit only a connected subset. After a match is Active, OD-067's Survivor-only public backfill rule remains in force; backfill cannot replace or add a Threat Controller.

A solo player may still queue for a Threat Controller role. The existing 1v1 floor remains possible: one solo Threat Controller plus one solo Survivor.

## 3. Public match fill and backfill

A public match may advertise open slots only while its authoritative match record has BackfillOpen=true.

- Initial roster formation accepts complete parties as atomic allocation groups; final roles are assigned independently from the complete roster. Active public-match backfill remains Survivor-only.
- Active public matches may accept Survivor-only backfill while the match's own phase policy keeps BackfillOpen=true.
- An active match must already have exactly one Threat Controller. Backfill never replaces or adds a Threat Controller.
- The authoritative roster count plus the incoming party must remain at or below 12.
- If a forming match has not assigned its Threat Controller, matchmaking reserves one of the 12 slots for that role before advertising Survivor capacity.
- Match closure, finalization, roster lock, or a disabled backfill flag immediately removes the match from candidate discovery.
- Joining players receive a server-authored late-join state snapshot and are not credited for objectives/events that occurred before their admission.
- Late join must not expose hidden Survivor positions or private match state to a joining client before admission is committed.

No fixed active-match backfill cutoff, minimum remaining duration, phase duration or queue timeout is approved here. Those values remain configurable/TBD and require telemetry/prototype evidence. Until a phase policy is implemented, BackfillOpen must remain false for Active matches.

## 4. Matchmaking selection

1. Validate party membership, connection state, queue ticket and eligibility on the server.
2. Query candidate public matches in server-defined queue priority order.
3. Filter out private, full, closed, locked, finalizing, incompatible-map/threat, stale or non-backfillable matches.
4. Require capacity for the entire party, including a reserved Threat slot when no Threat is assigned.
5. Atomically claim the target match revision and party ticket; revalidate all UserIds and available slots inside the claim.
6. Add the complete party as Survivors in one roster revision.
7. Persist a unique placement/attempt identity before teleport or in-match admission.
8. On conflict or uncertain write, reconcile by operation identity; never repeat a placement blindly.
9. If no candidate fits, keep the party queued or let it cancel/return to lobby. Do not create a partial placement.

Do not add unapproved skill-based ranking, hidden MMR, map preference weighting, region routing or paid priority. The candidate provider supplies the approved priority order.

## 5. Post-match continuation

Every completed match finalizes its immutable result before continuation decisions are applied. Each player independently chooses:

- **Rematch together:** preserve the opted-in party/group as one unit for another match.
- **Continue with new players:** retain the opted-in group and fill remaining Survivor slots with queued solo players or other complete parties.
- **Join combined queue:** explicitly opt into a new candidate group assembled from players/parties from other completed matches.
- **Return to public lobby:** exit continuation and re-enter the social hub.
- **Leave:** exit the experience.

No player is silently enrolled in continuation. A player who opts out is not retained in a new match. One player's choice or teleport failure cannot block other players.

### Combining completed matches

- Only players who independently opt into continuation are eligible.
- Existing premade parties remain atomic; merging groups does not dissolve or split them. A party continues as a unit only if all members opt in. Partial opt-in requires explicit consent from opted-in member(s) to leave the party unit; otherwise the party does not continue as a partial group.
- Candidate groups may combine only when the resulting roster can form a valid 2–12 player match.
- A 5-player and a 3-player opted-in set may form an 8-player continuation cohort. After the complete new roster is locked, any member—including a member of an intact party subgroup—may be selected as the sole Threat Controller under OD-070; all remaining participants become Survivors. A continuation cohort is not itself a premade Party; intact party subgroups remain atomic within it.
- Every new match receives a new MatchId, roster revision, fresh map/threat selection and fresh role assignment.
- Old Threat roles do not carry over. Prior Threat Controllers may re-enter as Survivors or queue separately for a new solo Threat assignment.
- If a valid one-Threat composition cannot be formed, keep the group queued or return it to the lobby according to the player's choice.
- Do not silently merge private-party membership or override a player's opt-out.

## 6. State and persistence ownership

Required logical records:

- Party: PartyId, PartyRevision, LeaderUserId, ordered UserIds, visibility/invite policy, created/updated timestamps.
- QueueTicket: TicketId, TicketRevision, PartyId or solo UserId, requested role, enqueue sequence/time, state, expiry, idempotency key.
- MatchCandidate: MatchId, MatchRevision, public visibility, phase, BackfillOpen, roster UserIds, ThreatUserId/ThreatCount, map/threat identity, admission policy version.
- Placement: PlacementId, TicketId, MatchId, expected revisions, full UserId set, role intent, state, transfer attempt identity and recovery status.
- ContinuationChoice: MatchId, UserId, selected choice, group/party identity, decision revision and timestamp.

The queue and placement layer must be cross-server and durable. In-memory lists or a single WaitingRoom server's LobbyService cannot be the global matchmaking authority. Use atomic conditional writes/leases or an equivalent server-authoritative coordinator. Preserve the existing MatchRecordRepository transfer store/key/schema; matchmaking and result/return records are separate aggregates with separate owners.

## 7. Failure handling and invariants

- Duplicate queue requests are idempotent by ticket/operation identity.
- Party membership changes invalidate stale queue/placement revisions.
- A disconnected member blocks party placement as a whole until explicit removal/cancel policy resolves it; never place only the connected subset.
- A match becoming full between discovery and claim causes a clean retry against another candidate.
- An uncertain write/teleport is reconciled by stable operation identity, not a blind duplicate.
- A party cannot be admitted twice.
- A match cannot exceed 12.
- A match cannot have zero or more than one Threat Controller at start/active admission.
- A party backfill is Survivor-only and cannot displace existing players.
- Results and rewards remain attached to the original MatchId; a continuation match has a new MatchId.
- Return/reward obligations remain per-player and idempotent.

## 8. Service boundaries

- PartyService: party create/invite/join/leave/leader transfer and party revision.
- MatchmakingQueueRepository: durable queue tickets and claims; cross-server arbitration.
- PartyMatchmakingPolicy: pure eligibility/capacity/atomic-party checks.
- PartyMatchmakingService: candidate discovery, fair queue progression, atomic placement, retry/cancel.
- MatchAdmissionService: validates admission token and immutable placement before adding players to a match.
- MatchResultsRepository: immutable result/reward plan and per-player return ledger; no queue ownership.
- MatchContinuationService: records per-player choices and creates new queue tickets/groups after finalization.
- LobbyService: owns local Waiting Room lobby state, not global queue or match backfill.

## 9. V1 acceptance tests

1. Two-player party queues and joins a public match with at least two Survivor slots.
2. Three-player party joins a 9/12 public match, producing 12/12.
3. Three-player party is rejected from a 10/12 match and remains intact in queue.
4. Two-player party is rejected from an 11/12 match.
5. A party remains an atomic allocation unit within one MatchId, while one member may be assigned Threat and the others Survivors under OD-070.
6. A forming match reserves one slot for its missing Threat Controller.
7. Active backfill accepts only Survivors and only while BackfillOpen=true.
8. Full/closed/finalizing/private matches are not offered.
9. Concurrent parties racing for the last slots cannot overfill the match.
10. Duplicate tickets/teleport callbacks cannot double-admit a player.
11. Party membership revision changes invalidate a stale placement.
12. A 5-player and 3-player opted-in set can form an 8-player Survivor group plus one solo Threat.
13. A non-opted-in player is never included in continuation.
14. Prior Threat roles are not inherited by the next match.
15. One player's return failure does not block other players' continuation.
16. Every continuation match has a new MatchId and independently finalized result.

## 10. Explicit non-goals / unresolved parameters

- No party size above 3 is included in this owner decision.
- No party splitting across different matches. Role assignment inside one match may place one party member as Threat and the other members as Survivors; no member is forced into Threat, and selection follows the approved fair role algorithm.
- No automatic split of a 13–24 player lobby into multiple matches.
- No numeric skill/MMR, queue timeout, active-backfill cutoff, phase eligibility window, party invite TTL, reconnect grace or queue retry budget is invented here.
- No automatic continuation without individual opt-in.
- No claim of runtime integration or live verification from the policy kernel alone.
