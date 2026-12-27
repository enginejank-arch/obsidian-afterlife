# Ruined Season — PartyMatchmakingService API Contract

**System:** Unified public matchmaking, lobby queue and post-match continuation  
**Version:** 1.1  
**Status:** Proposed contract; pure candidate policy is authored, operational queue services remain incomplete  
**Authority:** OD-067, OD-068, OD-069 and [[Architecture/Ruined Season Unified Social Lobby and Population-First Matchmaking]]

## Responsibility

PartyMatchmakingService is the single global matchmaking coordinator for both initial lobby queue entry and post-match requeue. It coordinates durable solo/party tickets, candidate discovery, role-compatible queue composition, atomic candidate claims, placement, cancellation and recovery.

It does not own local lobby membership, party membership, match results/rewards, player return obligations or destination-side gameplay admission.

## Required operations

- QueueParty(partyId, expectedPartyRevision) — queues the complete 2- or 3-member party as one Survivor unit.
- QueueSolo(userId, roleIntent) — queues one player with explicit role intent: Survivor or ThreatController.
- CancelTicket(ticketId, expectedRevision) — idempotent cancellation before placement commitment.
- GetTicket(ticketId) — returns caller-authorized ticket state.
- FindCandidates(ticketId) — discovers compatible public matches and returns candidates in the mandatory population-first tier order below.
- ClaimPlacement(ticketId, matchId, expectedTicketRevision, expectedMatchRevision) — atomically claims the complete unit, role and capacity.
- AssembleQueuedMatch(candidateTicketIds) — creates a new match only from exactly one solo ThreatController ticket plus at least one Survivor ticket/group, with no more than 12 total players.
- ReconcilePlacement(placementId) — resolves uncertain writes and teleport/admission outcomes by stable operation identity.
- CompletePlacement(placementId, admittedUserIds) — confirms complete party admission or records recoverable whole-party failure; partial party admission is never success.
- ReleasePlacement(placementId, reason) — releases stale claims only after authoritative reconciliation.

## Queue entry and party rules

- The public Waiting Room is a social lobby with 1–24 occupants; it is not the global queue.
- Players may enter alone, join a friend's public lobby, invite friends, meet random players and explicitly form a party.
- A player may queue solo as Survivor or ThreatController.
- A premade party of 2 or 3 queues as a single Survivor unit. It cannot queue as ThreatController, be split, or cross the Threat/Survivor boundary.
- Solo Survivor tickets may be grouped with other solo Survivor tickets and complete parties to fill public matches.
- A party is admitted only if every member is eligible and the entire group fits.
- Lobby occupants are not automatically enqueued. Each solo player or complete party explicitly chooses to queue.
- A 13–24-player lobby is not transferred as one match and is not automatically split into multiple match rosters.
- Lobby queue and post-match requeue use the same ticket, candidate, claim and admission pipeline. Requeue does not require a public-lobby transition.

## Mandatory candidate priority

1. **Active Public match with safe backfill:** BackfillOpen=true, exactly one existing ThreatController, Survivor-only admission, safe server-authored snapshot, complete-group capacity.
2. **Forming/Open/Preparing Public match:** admit a compatible Survivor unit; if ThreatController is unassigned, reserve one of 12 slots and fill it only from one solo ThreatController ticket.
3. **New match assembly:** only when no existing candidate accepts; require exactly one solo ThreatController and at least one Survivor ticket/group, with total roster 2–12.

Within each tier, preserve the candidate provider's authoritative order. Do not introduce MMR, skill ranking, region routing, map weighting, paid priority, timeout or retry numbers without separate approval/evidence.

No valid Threat+Survivor composition means no new match creation. Keep unmatched tickets queued or honor cancellation.

## Match and role invariants

- Every match contains exactly one human ThreatController and 1–11 Survivors.
- Match total is 2–12; lobby total is independently 1–24.
- A forming match without a Threat reserves one slot for that role.
- Active backfill never adds or replaces a ThreatController.
- Every new match has a fresh MatchId, roster revision and role assignment.
- Old Threat role assignments do not carry forward.
- No party is split; no UserId appears in more than one active queue/placement/match state.

## Persistence and concurrency

Queue tickets, candidate claims, placements and cancellation state require durable cross-server arbitration. Use compare-and-set/lease semantics or an equivalent atomic coordinator. Process-local tables are not authoritative.

Stable TicketId, TicketRevision, PlacementId, operation identity, payload fingerprint, PartyRevision and MatchRevision are required for idempotent retries. Do not reuse MatchRecordRepository's legacy transfer record as a matchmaking queue store.

The queue must be shared across all lobby servers and post-match requeue entry points. LobbyService remains local to the Waiting Room instance.

## Failure behavior

- Candidate fills before claim: Conflict; retry discovery in tier order.
- Party membership changes: reject stale PartyRevision.
- Party member disconnects before lock: hold/cancel the whole party; never place the connected subset.
- Solo disconnects before lock: invalidate or suspend that solo ticket according to an explicitly specified reconnect policy; do not invent grace values.
- Teleport outcome uncertain: reconcile the same PlacementId; do not issue blind duplicate placement.
- Destination rejects one party member: record Partial/RecoveryPending and restore/reconcile the complete party placement state.
- Queue service restart: reconstruct active tickets and leases from durable state.
- Cancel after placement commitment: return Conflict/TooLate and reconcile the existing placement rather than creating a second ticket.

## GDD late-join compatibility

The match must not depend on late join to start, complete objectives or produce a result. Active backfill is optional and allowed only under explicit BackfillOpen=true, exactly one existing ThreatController, safe admission snapshot, privacy boundary and atomic roster claim. Until implemented and verified, active matches must keep BackfillOpen=false. Pre-admission objectives/events are not credited to joining Survivors.

## Verification

Test:
- solo Survivor + solo Threat forms the minimum 1v1;
- lone role tickets do not create invalid matches;
- friend join, party creation, invite and lobby capacity;
- party+random solo fill, atomic party placement and no auto lobby splitting;
- active safe-backfill before forming-match selection;
- forming match before new match assembly;
- 9/12 + party of 3 succeeds; 10/12 + party of 3 rejects;
- reserved Threat slot in forming matches;
- concurrent placement claims, duplicate tickets, cancel/commit race and queue restart;
- direct Results→Requeue without public lobby transition;
- old Threat role is not inherited and old result/reward records remain immutable.

No operational queue service, end-to-end test, Luau parser, Studio or live multi-server verification is implied by this contract.
