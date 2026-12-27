# Ruined Season — ShutdownCoordinator API Contract

**Version:** 1.0  
**Status:** Shutdown policy approved under OD-018/019; participant/parameter reconciliation and implementation pending  
**System:** Server Lifecycle / Persistence / Recovery  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

ShutdownCoordinator is the single owner of persistence-sensitive server shutdown for a running Roblox server process. It freezes new work, drains accepted operations in dependency order, preserves unresolved durable obligations, releases only exact profile leases and destroys registered services safely.

It owns the one BindToClose callback for the server process. Other services must not register independent persistence shutdown callbacks that race one another.

## 2. Ownership

- ShutdownCoordinator owns global Draining state, deadline budget, participant ordering, drain summary and final BindToClose lifecycle.
- PlayerDataService owns profile writes and exact lease-token release.
- PlayerProfileSessionService owns profile admission/loading lifecycle but delegates shutdown release coordination.
- MonetizationService/ReceiptHandler owns receipt callback decisions; unresolved receipts remain NotProcessedYet.
- MatchResultsService owns immutable result finalization.
- MatchResultsRepository owns durable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger.
- RewardService dispatches grant delivery through PlayerDataService under the current profile lease.
- ReturnToHubCoordinator owns per-player return obligations.
- MatchBackend/MatchRecordRepository own transfer records.
- MatchRuntimeService/MatchService own gameplay stop and match-state cleanup.
- No shutdown participant may clear another service's private state.

## 3. Constructor

ShutdownCoordinator.new(dependencies)

Required:
- Players;
- Config with approved shutdown budget policy;
- Clock;
- Logger.

Registered participants may include:
- MatchArrivalService;
- MatchRuntimeService;
- MatchService;
- domain gameplay services;
- ReturnToHubCoordinator;
- RewardService grant dispatcher;
- MonetizationService/ReceiptHandler;
- PlayerProfileSessionService;
- PlayerDataService;
- MatchBackend/MatchRecordRepository.

The exact participant list is place-specific and must be approved. No dependency is optional if its unresolved operations can affect durable player value or match recovery.

## 4. Lifecycle

States:
- Running
- Draining
- Frozen
- DrainingQueues
- PreservingObligations
- ReleasingLeases
- Destroying
- Completed
- DeadlineExceeded
- RecoveryRequired

BeginShutdown(reason) is idempotent. Repeated calls return the same drain operation/status.

## 5. Required order

1. Atomically transition Running → Draining.
2. Reject new matchmaking/admission, gameplay interactions, inventory/crafting/shelter mutations, purchases and return starts.
3. Stop new receipt grants; allow current ProcessReceipt callback to complete if durable, otherwise return NotProcessedYet.
4. Stop match timers and new gameplay state transitions; capture final authoritative state.
5. Finalize or preserve immutable result obligations; do not invent a winner during shutdown.
6. Preserve durable reward outbox and per-player return obligations.
7. Drain accepted per-UserId profile queue operations in FIFO order within the remaining budget.
8. Reconcile known operation outcomes; preserve Pending/Unavailable as unresolved.
9. Release only profiles whose exact Player instance, LeaseToken and LeaseGeneration remain locally and durably owned and whose queue is settled.
10. If a queue remains unresolved, preserve operation identity and allow the lease to expire; never clear a possibly newer lease.
11. Destroy services in reverse dependency order.
12. Emit a sanitized drain summary with counts and correlation IDs.

## 6. Participant interface

A registered participant exposes:
- Freeze(reason) -> status, reason
- Drain(deadlineContext) -> status, summary
- PreservePending(reason) -> status, summary
- Destroy(reason) -> status

Participant IDs are unique per server process. Registration order is explicit and validated before startup. A participant must be registered before its producer is started.

No callback may assume another BindToClose callback will run before/after it.

## 7. Deadline and platform constraints

Roblox documents that multiple BindToClose callbacks run in parallel and the server waits at most 30 seconds before shutdown. The coordinator must use one callback and an internal deadline strictly below the platform bound, leaving time for cleanup. Exact deadline, drain concurrency, queue capacities and per-participant budgets remain owner-approved configuration; do not invent constants here.

## 8. Failure semantics

- A timeout is not proof a DataStore write failed.
- A failed UpdateAsync response may have an unknown commit outcome.
- Unknown profile writes remain Pending until verified or stable-ID replay.
- An unresolved receipt is never acknowledged as granted.
- An unresolved reward obligation remains in the durable outbox.
- An unresolved return remains in the per-player return ledger.
- An uncertain transfer remains Pending/LaunchUnknown.
- A stale lease cannot be released by a previous Player instance or acquisition.
- Cleanup cannot delete unresolved records or mark obligations completed merely because shutdown is occurring.

## 9. Public API proposal

- ShutdownCoordinator.new(dependencies)
- RegisterParticipant(participantId, participant)
- Start()
- BeginShutdown(reason)
- GetShutdownSnapshot()
- IsDraining()
- Destroy()

The BindToClose callback is registered once by the coordinator's bootstrap owner, not by each participant.

## 10. Observability and privacy

Drain snapshot includes state, elapsed budget, participant statuses, queue depth/oldest age, pending receipts/rewards/returns/transfers and sanitized reason codes. Do not include LeaseToken, StartToken, reserved routing credentials, profile payloads or raw receipt data.

## 11. Future ideas

- Read-only shutdown drain panel.
- Participant dependency graph and reverse-order cleanup visualization.
- Recovery handoff report for unresolved operations.
- Per-user queue drain fairness and deadline budget calculator.
- Release readiness gate requiring one registered shutdown owner per place.

## 12. Status

- [x] Single shutdown owner and drain sequence specified.
- [x] Lease-token fencing and unresolved obligation preservation specified.
- [x] Receipt/reward/return/transfer uncertainty semantics specified.
- [x] Roblox shutdown constraints referenced.
- [x] Single owner, bounded/configurable drain and unresolved-work preservation approved under OD-018/019.
- [ ] Exact participant list, numeric deadline/headroom and per-participant budgets.
- [ ] Bootstrap/participant contracts reconciled.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.


---

## Unified result aggregate shutdown handoff — proposed revision 1.1

**Status:** Shutdown policy approved under OD-018/019; exact participant tuples and numeric budgets remain open.

ShutdownCoordinator must preserve the MatchResultsRepository aggregate (immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger) as one durable recovery unit. The separate RewardOutboxRepository is not a second authoritative V1 writer; if later materialized, it must remain replay-safe and subordinate to the aggregate. MatchRecordRepository remains the independent initial transfer record owner.


---

## Return transport and unified aggregate shutdown — proposed revision 1.2

**Status:** Shutdown policy approved under OD-018/019; exact participant tuples and numeric budgets remain open.

ShutdownCoordinator preserves MatchResultsRepository's Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate and any in-flight ReturnTransferBackend attempt identities. ReturnArrivalService is a destination-side consumer and does not own durable state. MatchRecordRepository initial-transfer records remain separately preserved. Unknown return outcomes remain Pending/RecoveryRequired; shutdown never marks a return complete.


## PlayerProfileSessionService participant registration — proposed revision 1.3

Register the single PlayerProfileSessionService instance as one shutdown participant. Its `BeginShutdown(deadlineContext)` is a participant callback only; it does not own global BindToClose, the global deadline, participant order or lease release. ShutdownCoordinator owns those responsibilities and invokes the hook once under its idempotent BeginShutdown operation. PlayerDataService performs exact token-fenced profile writes/releases after the accepted per-user queue is drained. No second ProfileSessionService instance or competing release path may be created.

The shorter `ProfileSessionService` dependency label in some consumer contracts must be cross-checked against constructor injection to prove it is the same PlayerProfileSessionService instance; this ledger records the name-alias check as open until source call sites are verified.


## Owner-approved shutdown policy — OD-018/019 — 27 December 2026

OD-018/019 approve one process-wide ShutdownCoordinator as the sole BindToClose owner, a single ordered participant/drain protocol, bounded/configurable shutdown budgets, and preservation of unresolved durable operations. Participants expose idempotent local hooks; they do not register independent BindToClose callbacks or release leases outside the coordinator's protocol. Deadline expiry never converts Pending/Unknown into success.

The current two place bootstraps still register independent BindToClose callbacks and no ShutdownCoordinator source exists. Exact participant list, numeric deadline/headroom, queue capacity and per-participant budgets remain operational parameters to set from evidence. No source implementation or verification is implied.
