# Ruined Season — MatchPlacementService API Contract

**System:** Placement-driven public match reservation, transfer and admission handoff  
**Version:** 1.0  
**Status:** Proposed contract; runtime service absent  
**Authority:** OD-065, OD-066, OD-067, OD-068 and OD-069

## 1. Responsibility

MatchPlacementService converts a durable, atomically claimed matchmaking composition into one new public match instance. It owns match reservation/launch/reconciliation for a queue-created roster, keyed by PlacementId and MatchId.

It does not own lobby membership, party membership, queue ticket selection, match gameplay, results/rewards or per-player return obligations.

- PartyMatchmakingService owns queue tickets and atomic claims.
- MatchPlacementService owns placement preparation, reserved destination, transfer attempts and reconciliation.
- MatchAdmissionService owns destination-side validation and admission.
- MatchResultsRepository owns immutable results/rewards/return obligations.
- Legacy MatchCoordinator / MatchRecordRepository continue to own the old LobbyId/StartToken transfer path until separately migrated; that path is not the public queue entry.

## 2. Placement invariants

Every committed placement must contain:
- a unique PlacementId and a fresh MatchId;
- a unique placement revision and schema version;
- exactly one Threat Controller UserId;
- 1–11 Survivor UserIds;
- 2–12 total distinct UserIds;
- complete party subgroups with party revision references;
- the exact set of selected queue TicketIds and ticket revisions;
- the selected map/threat pairing and destination PlaceId;
- an idempotency/operation identity and payload fingerprint.

A public social lobby ID is not a match roster identity. MatchPlacementService must never derive the match roster by copying all occupants of a 1–24 player lobby.

## 3. Required operations

Logical operations required; exact runtime method signatures and result tuples remain to be reconciled with the source/bootstrap before implementation:

- PreparePlacement — validate the durable placement claim and reserve exactly one destination for its MatchId.
- LaunchPlacement — initiate transfer for the committed roster using the same PlacementId/operation identity.
- ReconcilePlacement — resolve uncertain preparation, launch, partial arrival and completion state from durable records.
- CancelPlacement — release a placement only when authoritative evidence proves launch has not committed and the queue tickets can be safely restored.
- CompletePlacement — finalize transfer only after destination-side arrival validation confirms the required roster/role state.

No operation may silently create a second MatchId or a second reserved destination for the same committed PlacementId.

## 4. Persistence and compatibility

The new placement aggregate must have its own durable repository/record ownership. It must not reuse:
- MatchRecordRepository's legacy LobbyId key;
- the legacy L_<LobbyId> key prefix;
- the existing LobbyId/StartToken transfer schema;
- local LobbyService membership tables.

Preserve the existing legacy store name, key, schema and single-writer boundary until a separately approved migration is designed. Do not introduce dual writers.

Queue tickets remain owned by MatchmakingQueueRepository. Placement records are a separate aggregate with independent revisions and retention policy. Numeric retention, retry and timeout values remain TBD.

## 5. Transfer and recovery

- Persist the placement claim and payload fingerprint before initiating teleport.
- Reconcile the same PlacementId after timeout, server restart or uncertain write.
- A request submission is not proof of arrival.
- TeleportData is correlation-only, never authorization.
- Destination MatchAdmissionService must validate PlacementId, MatchId, source queue ticket identities, exact UserId roster, ThreatUserId, role composition, schema and destination.
- Duplicate arrivals and callbacks are idempotent.
- A partial party arrival is not successful full-party admission; preserve the party unit and enter explicit recovery.
- Never blindly relaunch the whole roster after LaunchUnknown/Partial.
- An active match is eligible for Survivor backfill only after its phase policy sets BackfillOpen=true and destination-side snapshot/privacy/objective accounting is verified.

## 6. Lobby and queue separation

- A player may join a friend's public lobby or form a party there, but queueing is an explicit separate action.
- Solo tickets and complete party tickets are independent of lobby membership.
- Post-match requeue creates new queue tickets after the old result is finalized; it does not require a return to the public lobby.
- A 13–24 player lobby is never launched as one match.
- Public match creation requires one solo Threat ticket plus at least one Survivor ticket/group; no empty or one-sided match is reserved.

## 7. Failure and idempotency

- Duplicate PreparePlacement/LaunchPlacement calls for the same PlacementId reconcile the same operation.
- Stale queue or placement revisions reject.
- Candidate/claim conflict returns tickets to queued state only after authoritative claim reconciliation.
- An uncertain teleport is not treated as NotLaunched.
- A party is either fully admitted or explicitly recovered as a whole; no partial success state.
- If one solo player's transfer fails, reconcile that player's state independently without duplicating the rest of the roster.
- A new placement never changes the old match's immutable result/reward/return records.

## 8. Required verification

Test:
- solo Threat + solo Survivor creates one 1v1 placement;
- party + random solo Survivor composition;
- exact 12-player ceiling and 11 Survivor cap;
- party overflow leaves the party intact;
- duplicate TicketId/UserId rejection;
- stale revision and concurrent claim races;
- duplicate preparation/launch callbacks;
- server restart during preparation/launch;
- partial party arrival and per-player recovery;
- destination spoofing and invalid TeleportData;
- no lobby-wide roster transfer;
- old LobbyId/StartToken store remains single-writer and unchanged;
- direct Results→Requeue uses new tickets and a new MatchId.

No runtime implementation, parser, Studio, live DataStore/TeleportService or multi-server verification is claimed.
