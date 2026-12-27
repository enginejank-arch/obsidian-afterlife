# Ruined Season — Durable Global Matchmaking Queue and Reservation Implementation Record

**Date:** 2026-12-27  
**Canonical authority:** Obsidian vault  
**Implementation branch:** `codex/rs-durable-matchmaking-queue-v1`  
**Status:** Partial source implementation; not integrated or runtime-verified.

## Scope

This implementation wave begins the approved global queue and reservation protocol. It does not claim that global matchmaking is operational.

The canonical module is `Source Code/src/server/Services/MatchmakingQueueRepository.lua`. It uses one authoritative DataStore record per queue key and delegates roster packing to `MatchmakingPolicy`.

## Implemented in source

- Durable party-ticket enqueue and cancellation through DataStore `UpdateAsync`.
- Stable ticket identity, party revision, member snapshot and source-server identity.
- Duplicate-user exclusion across queued tickets and non-terminal reservations.
- Whole-party roster selection through the existing deterministic 12-player packing policy.
- Worker lease ownership with a monotonically increasing fencing token.
- Lease renewal and stale-worker rejection.
- Atomic reservation commit against the current queue revision/state, including the selected ticket set.
- Frozen roster entries containing user, join order, party, ticket and role identity.
- Fail-closed role validation: exactly one `Threat`, at least one `Survivor`, and a non-empty threat subtype.
- Per-source-server durable dispatch outbox entries, rather than assuming one lobby server owns every player.
- Dispatch attempt IDs, worker fencing, lease expiry, source-server acknowledgement and stale-attempt rejection.
- Reservation rollback that restores complete party tickets only when no source dispatch has been acknowledged.
- Idempotent acknowledgement for the same transfer ID.

The queue record is authoritative. MessagingService/MemoryStore notifications, when added, must remain wake-up/acceleration layers; they cannot replace durable ticket, lease, reservation or outbox state.

## Important integration boundary

The repository is not yet connected to a running queue worker or the live transfer pipeline. The following work remains:

1. Implement and bootstrap the queue worker, including lease renewal, periodic polling fallback and MessagingService wake-ups.
2. Implement the source-server dispatch subscriber. It must validate the current outbox attempt, verify that every referenced player is still in the exact source server, and acknowledge only after a durable transfer handoff.
3. Add a MatchBackend/MatchCoordinator queue-reservation path that can create one match identity and reserved destination for a roster distributed across multiple source servers. The current `LaunchTransfer` path expects the complete roster to be present in one server and cannot be reused unchanged.
4. Carry the immutable role assignments and frozen roster through transfer data and durable MatchBackend records, then validate them in MatchArrivalService. Arrival must not trust client-provided roles.
5. Add restart recovery for expired worker and dispatch leases, unknown transfer outcomes, partially dispatched rosters and reservations whose source servers no longer exist.
6. Integrate queue entry/cancellation with WaitingRoomServer and the social-lobby/party lifecycle without transferring all 24 social-lobby members as one match.
7. Add map/pillar compatibility, role preferences/eligibility, party updates and a deterministic queue cohort-generation policy.
8. Define reservation/outbox archival and retention. No data is silently deleted by this implementation.

## Safety constraints

- The social hub remains 1–24 players; a match remains 2–12 players.
- One match requires exactly one human Threat Controller and at least one Survivor.
- Parties are selected whole or deferred whole.
- Full rosters may be selected immediately; underfilled rosters require the approved 30-second fill-window expiry.
- A stale worker cannot mutate a reservation after losing its lease fence.
- A source dispatch acknowledgement must match the exact source server and dispatch attempt.
- Once any source dispatch has been acknowledged, the reservation cannot be rolled back and its tickets cannot be requeued automatically. It requires transfer recovery.
- DataStore errors return pending/unavailable outcomes; they are not treated as proof that an operation did not commit.

## Bounded storage guardrails

The first implementation uses conservative per-queue limits: 128 queued tickets, 32 retained reservation records and 64 dispatch outbox records. Hitting a limit fails closed. These are storage guardrails, not approved product limits or a final scale design. A retention/archive design and load testing are required before production traffic.

## Verification status

- Source files and test harness were committed to the canonical vault branch and synchronized to the derived runtime repository branch.
- The test project JSON was updated to include the repository contract test.
- The repository contract test covers idempotent ticket enqueue, duplicate-user rejection, worker fencing, 12-player frozen-roster role validation, per-source-server outbox creation, exact-attempt acknowledgement, and whole-party rollback/idempotency.
- JSON project mapping validation and static source review are still required after the final sync.
- The Luau test harness has **not** been executed in Roblox Studio or an equivalent Roblox runtime. No passing runtime test result is claimed.
- No live MessagingService, DataStore contention, cross-server teleport, reserved-server arrival or crash-recovery test has been run.

## Next implementation gate

Do not mark global matchmaking complete until the queue worker, source-server dispatch subscriber, MatchBackend/MatchCoordinator integration, MatchArrivalService validation and restart recovery are implemented and verified together. The next source change should introduce the worker/dispatch orchestration against this repository contract, then adapt transfer ownership for distributed source servers.
