# Ruined Season — PartyMatchmakingService API Contract

**System:** Cross-server public matchmaking and backfill  
**Version:** 1.1  
**Status:** Proposed contract; only the pure PartyMatchmakingPolicy kernel is authored  
**Authority:** OD-067 / OD-070 and [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]]

## Responsibility

PartyMatchmakingService coordinates durable solo/party tickets for Survivor-only active public-match backfill, including candidate discovery, atomic claims, admission placement, cancellation and recovery. It does not own initial match roster formation, party membership, lobby state, match results/rewards or return obligations. Initial match formation applies OD-070 independently: any member of an admitted party may be selected as the sole Threat Controller after the full roster is locked.

## Required operations

- QueueParty(partyId, expectedPartyRevision, roleIntent) — queues the complete 2- or 3-member party as Survivors.
- QueueSolo(userId, roleIntent) — queues one player for Survivor or Threat eligibility.
- CancelTicket(ticketId, expectedRevision) — idempotent cancellation before placement commitment.
- GetTicket(ticketId) — returns the caller-authorized ticket state.
- FindCandidates(ticketId) — queries public, joinable, explicitly backfill-open matches in server-defined priority order.
- ClaimPlacement(ticketId, matchId, expectedTicketRevision, expectedMatchRevision) — atomically claims the complete party and capacity.
- ReconcilePlacement(placementId) — resolves uncertain writes and teleport/admission outcomes by stable operation identity.
- CompletePlacement(placementId, admittedUserIds) — confirms all party members were admitted or records a recoverable partial failure; it must never mark a partial party as successfully placed.
- ReleasePlacement(placementId, reason) — releases stale claims only after authoritative reconciliation.

## Queue and candidate invariants

- A party ticket represents the entire party, not one ticket per player.
- Party membership and queue tickets are mutually exclusive across all servers.
- Candidate match must be Public, nonterminal, BackfillOpen=true and have room for every party member.
- A forming match with no Threat reserves one of the 12 slots for the Threat Controller.
- Active backfill is Survivor-only and requires exactly one existing Threat Controller.
- New party members never replace or displace existing players.
- A match may never exceed 12 and may never contain more than one Threat Controller.
- If no match fits, the entire party remains queued or cancels.
- The candidate list order is supplied by a separately approved queue policy; this contract does not invent skill/MMR, region, map preference or paid-priority ranking.

## Persistence and concurrency

Queue tickets, party placement claims and match roster revisions require durable cross-server arbitration. The implementation must use compare-and-set/lease semantics or an equivalent atomic coordinator. Process-local tables are not authoritative. Stable TicketId, PlacementId, operation identity and payload fingerprint are required for idempotent retries. Do not reuse MatchRecordRepository's legacy transfer record as a matchmaking queue store.

## Failure behavior

- Candidate fills before claim: Conflict; retry discovery.
- Party membership changes: reject stale PartyRevision.
- One party member disconnects before lock: hold/cancel the whole party.
- Teleport outcome uncertain: reconcile the same PlacementId; do not issue blind duplicate placement.
- Destination rejects one party member: record Partial/RecoveryPending and restore or reconcile the entire party's placement state; do not claim successful full-party admission.
- Queue service restart: reconstruct active tickets and leases from durable state.

## Verification

Test concurrent parties racing for the last 2/3 slots, exact 9/12 + 3 fill, rejection at 10/12 + 3, party freeze conflict, duplicate ticket and teleport events, queue restart, active-match backfill, private-match exclusion and 12-player cap.

The current source has no durable queue repository, cross-server atomic claim, PartyService, PartyMatchmakingService or MatchAdmissionService. Do not mark this contract implemented until those components and end-to-end tests exist.
