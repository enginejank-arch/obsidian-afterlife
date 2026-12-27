# Ruined Season — Unified Social Lobby and Population-First Matchmaking

**Date:** 27 December 2026  
**Authority:** OD-065, OD-066, OD-067, OD-068 and OD-069  
**Status:** OD-069 owner-approved product direction; architecture and policy changes in progress; operational queue implementation incomplete  
**Scope:** Public Waiting Room social experience, solo and party queue entry, random-player fill, direct post-match requeue, and match-population efficiency.

## 1. Product requirement

The public Waiting Room is a social gathering place, not a mandatory matchmaking bottleneck. Players must be able to meet, join friends, invite friends, form parties and start public matchmaking together. Players may also queue independently without first forming a party.

The same global matchmaking system serves both initial lobby queues and post-match continuation. A player who selects Play Again/Requeue after results must not be forced to return to the public lobby first.

The governing product invariant is:

**Keep compatible players together, fill suitable existing public matches before creating another match, and create a new match only when a valid one-Threat-plus-one-or-more-Survivors composition is available.**

## 2. Public lobby experience

### 2.1 Social Waiting Room

- A player may enter a public Waiting Room alone; one-player lobbies are valid.
- A player may join a friend in that friend's public lobby, subject to server-authoritative lobby membership and capacity.
- Players may invite friends into their current public lobby and form a premade party.
- Players may meet random players in the same public lobby and choose to form a party with them.
- Party membership is explicit and server-authoritative. Merely standing in the same lobby does not silently create a party.
- A public lobby has 1–24 occupants. Lobby capacity is independent of match capacity.
- A 13–24-player lobby is never transferred as one match roster and is never automatically split into multiple matches.

### 2.2 Queue entry from the lobby

The lobby exposes two clear entry patterns:

1. **Play Solo / Public Queue:** enqueue the player as an individual ticket with an explicit role intent: Survivor or Threat Controller.
2. **Play With Party:** enqueue the complete existing party as one atomic Survivor group. Party sizes remain 2 or 3; a party cannot queue as or be split across the Threat role.

Players may queue while remaining in the social lobby experience. The lobby remains a local social instance; it is not the global queue authority.

### 2.3 Random-player fill

- Solo Survivor tickets may be grouped with other compatible solo Survivor tickets and with complete premade parties.
- A public match may therefore contain a premade friend party plus random solo Survivors.
- Random players are admitted as individuals; their presence does not create or dissolve party membership.
- Solo Threat Controller tickets are selected separately. A match has exactly one Threat Controller.
- A party is never split to fill a match, and no party member is silently assigned to Threat.
- Players who do not fit a candidate remain queued or may cancel; they are not split or silently redirected.

## 3. Role and match composition

Binding population rules:

- Lobby: 1–24 occupants.
- Match: 2–12 total players.
- Exactly one human-controlled Threat Controller per match.
- Remaining players are Survivors; maximum composition is one Threat plus eleven Survivors.
- Minimum valid composition is one solo Threat Controller plus one solo Survivor.
- Premade parties of 2 or 3 are Survivor-only atomic units.
- A solo player may queue as Survivor or Threat Controller.
- Every new match receives a fresh MatchId and fresh role assignment. A previous match's Threat role is never inherited automatically.

The queue must not create a match for a lone Survivor ticket or a lone Threat ticket. Unmatched tickets remain queued until a valid composition or compatible existing match is available, or until the player cancels.

The match may begin at the approved two-player floor. It must not wait for a target population or full 12-player roster merely to start. Any staging/readiness countdown remains separately configured; no numeric value is established here.

## 4. One matchmaking service, two entry points

Both entry points create the same durable queue ticket/group and use the same candidate-selection and placement pipeline:

- **Lobby queue:** lobby → solo/party ticket → global matchmaking → existing match or newly composed match.
- **Post-match requeue:** finalized results → independent opt-in → preserved eligible party/group → same global matchmaking → existing match or newly composed match.

There is no separate, weaker rematch queue. Requeue uses the same capacity, role, atomicity, placement, idempotency and admission rules as first-time public matchmaking.

A lobby return is optional, not a prerequisite. A player may cancel a queued ticket and return to the lobby. Players who do not opt into continuation are never silently queued.

## 5. Population-first candidate selection

The candidate-selection order is explicit and stable:

### Tier 1 — Existing active public matches with safe backfill

1. Search active Public matches whose authoritative record has BackfillOpen=true.
2. Require exactly one existing Threat Controller.
3. Admit only Survivor tickets/groups.
4. Require room for the entire incoming party/group and a resulting total no greater than 12.
5. Require a server-authored late-join snapshot and admission commit before exposing match state.
6. If the phase, snapshot, objective accounting, privacy or roster-claim requirements are not implemented, keep BackfillOpen=false; do not attempt active admission.

### Tier 2 — Existing forming public matches

1. Search Public matches in Forming/Open/Preparing states.
2. If a Threat is already assigned, admit compatible Survivor tickets/groups into available Survivor capacity.
3. If no Threat is assigned, reserve one of the 12 slots for exactly one solo Threat ticket.
4. A solo Threat ticket may fill that reserved role; it may not be added as a second Threat.
5. Admit a Survivor party only if the entire party fits after accounting for the reserved Threat slot.
6. Revalidate the roster and role count atomically at placement time.

### Tier 3 — Compose a new match from queued participants

Only when no eligible existing match accepts the queued unit may the coordinator assemble a new match from queued units:

- exactly one eligible solo Threat Controller ticket;
- at least one Survivor ticket or complete Survivor party;
- no more than 12 total participants;
- no duplicate UserIds;
- no party split;
- a fresh MatchId and roster revision.

Compatible solo Survivor tickets and complete parties can be combined as a Survivor cohort. The Threat is selected separately from the solo Threat queue. If the minimum valid composition is not available, leave tickets queued; do not allocate an empty match or strand a single role in a newly created match.

### Ordering boundaries

- Active safe-backfill candidates are preferred over forming matches.
- Forming matches are preferred over creating new matches.
- Preserve the candidate provider's authoritative order within each tier.
- No unapproved MMR, skill ranking, map weighting, region routing, paid priority, queue timeout, phase cutoff or retry budget is introduced by this decision.
- The policy must not starve a queued group indefinitely; fairness/aging behavior is a separate measurable policy parameter and must be specified before implementation. Do not invent its numeric values.

## 6. Atomic placement and queue continuity

Every queue ticket and placement is durable and cross-server. The authoritative coordinator must:

1. Validate player eligibility, party revision, role intent, ticket revision and connection state.
2. Discover candidate matches in the approved tier order.
3. Claim the complete incoming unit and target roster revision atomically.
4. Revalidate capacity, UserIds, match privacy/state, Threat count and role compatibility inside the claim.
5. Persist a stable PlacementId and operation identity before teleport/admission.
6. Reconcile uncertain writes or transfer outcomes by the same operation identity; never blindly retry a second placement.
7. Confirm all party members are admitted or move the whole party into explicit recovery. A partial party admission is never reported as successful.
8. Support idempotent cancel before placement commitment.
9. Keep queue state independent of LobbyService's process-local lobby state and independent of MatchRecordRepository's legacy transfer records.

A player may belong to at most one active party, queue ticket, placement claim or match roster, subject to explicit, revisioned state transitions.

## 7. UX state flow

Public Lobby → (Solo Queue | Party Queue) → Queued → Match Found → Placement Committed → Match Loading → Match

For repeat play:

Match → Results Finalized → (Play Again / Requeue | Return to Lobby | Leave) → Queued → Match Found → Placement Committed → Match

The queue UI should communicate:
- whether the player is queued solo or as part of a party/continuation group;
- the requested role intent;
- that the group remains intact;
- whether a match has been found and placement is being committed;
- cancellation availability before commitment;
- recoverable placement/transfer status without offering a duplicate queue action.

Do not require a public-lobby scene transition between Results and Requeue. The results screen can hand the opted-in group directly to the global queue coordinator.

## 8. GDD lifecycle reconciliation: late join

The proposed GDD sentence “Additional players may join only before the match transitions into the live phase; no late-join dependency is permitted in V1” conflicts with OD-067's approved active-match backfill.

Replace its interpretation with:

- The core match must start and complete without depending on late join.
- Late join is an optional population-fill feature, not a prerequisite for match start, objective completion or victory.
- Active-match admission is permitted only for public matches with explicit server-authored BackfillOpen=true, exactly one existing Threat Controller, remaining Survivor capacity, atomic admission and a safe server-authored state snapshot.
- A joining Survivor receives no credit for objectives/events completed before admission.
- Hidden Survivor positions and private match state are not exposed before admission is committed.
- Until every safety and phase gate is implemented and verified, BackfillOpen remains false for Active matches.

This preserves the 1v1 floor and the GDD's no-dependency principle without contradicting OD-067.

## 9. Service ownership

| Service | Owns |
|---|---|
| LobbyService | Local Waiting Room instance membership, visibility and lobby capacity; not the global queue |
| LobbyPresenceDirectory | Cross-server player-to-public-lobby presence, friend join routing, public friend invitations and capacity/state revalidation; no queue ownership |\n| PartyService | Party creation, invite/join/leave, leader, membership revision and atomic party roster |
| MatchmakingQueueRepository | Durable cross-server solo/party tickets, claims, cancellation and queue recovery |
| PartyMatchmakingPolicy | Pure eligibility, role, capacity and atomic-group checks; no I/O |
| PartyMatchmakingService | Shared lobby/requeue orchestration, candidate tiers, queue composition, claims and retries |
| MatchPlacementService | New MatchId/PlacementId-based reserved-server preparation, transfer and reconciliation; separate from legacy LobbyId/StartToken transfer |\n| MatchAdmissionService | Destination-side validation of committed placement and admission snapshot |
| MatchContinuationService | Per-player result choices and conversion of opted-in groups into fresh queue tickets |
| MatchResultsRepository | Immutable result/reward plan and per-player return obligations; never owns matchmaking queue state |
| MatchService / RoleService | Match roster lifecycle and exactly-one-Threat role enforcement |

## 10. Required telemetry

Track at minimum:
- lobby-to-queue conversion and party formation;
- solo versus party queue mix and requested role;
- queue wait time by role and group size;
- candidate tier selected;
- active backfill acceptance/rejection and rejection reason;
- match population at start and over time;
- match fill rate and survivor-slot utilization;
- number of new matches created while compatible existing matches were available;
- underfilled match frequency;
- queue cancellation, disconnect, placement conflict and transfer recovery;
- requeue opt-in and repeat-match retention;
- party integrity violations (target: zero).

No numeric service-level target is implied until measured.

## 11. Acceptance matrix

1. A solo player can enter a public lobby and queue as Survivor.
2. A solo player can queue as Threat Controller.
3. A player can join a friend's public lobby, form a party and queue together.
4. A party of 2 or 3 enters as one Survivor unit.
5. A party plus random solo Survivors can fill one public match without splitting the party.
6. Two solo players can form the minimum 1v1 match when one queues Threat and one queues Survivor.
7. A lone Survivor or lone Threat ticket does not create an empty/invalid match.
8. A public lobby with 13–24 occupants is not transferred or automatically split as one match.
9. A party of 3 fits a 9/12 match and is rejected from a match with only two Survivor slots.
10. A compatible active public match with safe backfill is selected before a forming match.
11. A forming public match is selected before a new match is created.
12. Active backfill is Survivor-only, has one existing Threat and requires BackfillOpen=true.
13. A forming match without a Threat reserves one slot for the Threat.
14. Concurrent placement claims cannot overfill a match or duplicate a UserId.
15. A player can choose Play Again from Results and enter the same global queue without visiting the public lobby.
16. Opted-out players are not queued; existing party atomicity and explicit partial-party consent remain enforced.
17. Cancellation before placement commitment is idempotent.
18. New matches receive fresh MatchIds and role assignments; previous Threat roles do not carry forward.
19. Results/rewards/return obligations from the old match remain separate and durable.
20. A failed/uncertain transfer is reconciled without blind duplicate placement.

## 12. Implementation boundary and open parameters

**Implemented in this change:** pure candidate-tier ordering, solo eligibility and deterministic solo/party queue composition in PartyMatchmakingPolicy, plus the contract/design/decision updates listed by the PR. The composition helper returns a valid proposed roster only; it does not claim tickets, create MatchIds, persist queue state or launch a match.

**Not implemented by this policy-only change:** LobbyService friend join/invite UI integration, PartyService runtime, durable cross-server queue repository, queue orchestration, random cohort assembly, atomic claims, MatchAdmissionService, active-match state snapshot, MatchContinuationService integration, client queue UI, or live transfer recovery.

Queue fairness/aging, MMR, region routing, map/pillar preferences, role fallback, queue timeouts, active backfill phase cutoffs, retry budgets and staging timing remain unapproved or unmeasured parameters.

Pure policy boundaries to validate include solo Threat + solo Survivor = 1v1; lone Threat or lone Survivor = no composition; party as Threat = rejection; 11 Survivor seats maximum; party groups are included whole or left queued; duplicate UserIds/TicketIds reject; extra Threat tickets remain unselected. No Luau parser, automated test suite, Roblox Studio session, live DataStore/TeleportService test or multi-server playtest is claimed by this document.


## 13. Current source findings and required migration

A source inspection of the current Waiting Room implementation found these concrete boundaries:

- LobbyService stores lobby membership in process-local tables. GetPublicSnapshots returns only the current server's Open/Public lobbies; JoinLobby joins a lobby known to that same LobbyService instance.
- GrantPrivateInvite / JoinPrivateLobby implement private-lobby invitations. They do not provide a public-lobby friend invitation or a cross-server friend-presence directory.
- WaitingRoomServer currently exposes lobby create/join/leave, private invite, map vote and StartLobby actions. It has no QueueSolo, QueueParty, GetQueueStatus or CancelQueue action.
- MatchCoordinator.AcceptStart and BeginTransfer are keyed by (LobbyId, StartToken) and consume a host-authorized lobby snapshot. This is a whole-lobby start/transfer path, not a queue-ticket/placement path.

### Required public-queue migration

The host-driven StartLobby → MatchCoordinator.AcceptStart → BeginTransfer route must not remain the public matchmaking entry point. Public match rosters must be assembled from independently opted-in solo tickets and complete party tickets, then committed as a 2–12 roster with exactly one Threat Controller.

Preserve the existing transfer store, keys, schemas and legacy recovery behavior while designing the new placement path. Do not repurpose MatchRecordRepository's LobbyId/StartToken transfer aggregate as a global queue or placement repository. Do not introduce two writers to the legacy transfer record. The new queue/placement aggregate needs its own stable TicketId, PlacementId, MatchId and revision ownership.

The legacy host-start path must not transfer all 13–24 occupants of a social lobby as one match. It must be disabled for public queue use when the new queue flow is integrated; any retained non-public use requires a separate approved product rule and explicit isolation from public matchmaking.

### Cross-server friend join and public invitations

A new LobbyPresenceDirectory (logical service; runtime not present) is required to route a player to a friend's current public Waiting Room instance across servers. It must:
- publish only the minimum presence needed to resolve a public lobby join;
- verify friend relationship or explicit invite authorization server-side;
- revalidate target lobby Public/Open state and remaining capacity at destination;
- prevent duplicate lobby membership and stale presence routing;
- avoid exposing private lobby membership, server credentials or hidden presence to unauthorized clients;
- expire stale server presence safely without inventing a numeric TTL here.

Public friend invitations must be distinct from the existing private-lobby invitation mechanism. Party invitations remain PartyService-owned and party membership remains explicit. Joining a friend's lobby does not automatically make the player a party member.

## 14. Required WaitingRoom adapter migration

The WaitingRoom client adapter must add server-validated friend join/public invite and queue actions, including QueueSolo(roleIntent), QueueParty(partyId, expectedPartyRevision), GetQueueStatus(ticketId) and CancelQueue(ticketId, expectedRevision). User identity and party roster are always derived server-side.

StartLobby must no longer be exposed as the public match queue action. The public path is QueueSolo/QueueParty → PartyMatchmakingService. The adapter must not create match rosters or perform matchmaking itself.

The current source has not implemented this migration. LobbyPresenceDirectory, public friend invitations, queue remotes, client UI, global queue, placement coordinator and destination admission remain implementation work.


## 15. Placement-driven launch contract

[[API Contracts/MatchPlacementService - API Contract]] defines the new public matchmaking launch boundary. It is intentionally separate from the current host-driven MatchCoordinator path, which consumes a whole lobby snapshot and is keyed by LobbyId/StartToken. The new public queue must launch from an atomically claimed ticket composition with a fresh MatchId and PlacementId. Preserve the legacy MatchRecordRepository store/key/schema; do not reuse it as the queue or new placement aggregate.
