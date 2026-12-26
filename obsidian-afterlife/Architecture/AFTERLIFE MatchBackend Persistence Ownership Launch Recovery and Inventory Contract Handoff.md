# AFTERLIFE — MatchBackend Persistence Ownership, Launch Recovery and Inventory Contract Handoff

**Date:** 2026-12-26  
**Lifecycle:** Historical handoff; use [[Architecture/AFTERLIFE Architecture Canonical Authority and Conflict Register]] and the P0-A exact transfer reconciliations for current authority.  
**Repositories:** `enginejank-arch/obsidian-afterlife`, `enginejank-arch/Afterlife`  
**Branch:** `main`  
**Mode:** Static source/contract review and design reconciliation only.

## Work completed in dependency order

### 1. InventoryService contract reconciliation

The base InventoryService contract and its atomic transaction addendum previously described compatible concepts in separate places. The base contract now includes the atomic transaction API, exact proposed result vocabulary, candidate-state commit rules, payload fingerprint idempotency, two-player transfer semantics, item-use handoff and consumer obligations.

Updated:
- `API Contracts/InventoryService - API Contract.md`
- `API Contracts/InventoryService Atomic Transactions - Contract Addendum.md`

The key rule is that crafting, resource collection, shelter repair and transfers cannot be implemented as a sequence of RemoveItem/AddItem calls. They require one atomic InventoryService transaction or a disabled feature. This is still a proposed API contract, not an existing source module.

### 2. MatchBackend / MatchRecordRepository reconciliation

Current source `src/server/Services/MatchBackend.lua` directly constructs `AFTERLIFE_MatchTransfers_v1`, builds `L_<LobbyId>` keys and owns DataStore reads/UpdateAsync transitions. The vault MatchBackend contract expects MatchRecordRepository as a dependency, and MatchRecordRepository is specified as the only durable record writer.

Recommended design remains:
- MatchBackend is the stable public orchestration facade.
- MatchRecordRepository is the sole private durable persistence owner.
- MatchArrivalService uses MatchBackend's public facade; it must not call MatchRecordRepository directly.
- Preserve current record schema/key compatibility during initial extraction.
- No dual-write or concurrent incompatible writer.
- Add indexes/staged commits only with recovery enumeration and explicit migration/rollback.

### 3. Teleport launch uncertainty

The current MatchBackend persists LaunchRequested before calling TeleportAsync and conservatively returns Pending if it sees an existing LaunchRequested state. This is correct in spirit: DataStore cannot atomically commit with an external TeleportAsync call, so exactly-once teleport invocation cannot be promised by the record alone.

Future lifecycle vocabulary and recovery rules are detailed in source Research/55. Uncertain invocation must never be reclassified as NotLaunched only because a timer expires. Preserve the same MatchId, TransferId and ReservedServerId for any approved continuation.

## Research basis

Roblox's current player-data guide explicitly documents why per-key retry ordering matters and shows retries remaining inside the key queue before later operations run. The current best-practices guide recommends bounded exponential backoff with jitter and warns about unknown write outcomes. UpdateAsync callbacks can run more than once and cannot yield.

Sources:
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits

## Later ideas

- Safe repository operation journal and per-key queue telemetry.
- Terminal-transfer archive and unresolved-transfer quarantine.
- Launch uncertainty support workflow.
- Inventory operation ledger viewer with safe payload fingerprints.
- Shared stash reservations and quick-transfer UX.
- Resource generation IDs, crafting preview and shelter placement ghost.
- Map manifest authoring metadata and cross-reference validation.

## Status and next handoff

No Lua source was changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.

Next P0: finish profile lease/queue/outbox contract, then formalize MatchBackend/MatchRecordRepository migration and result/return ownership. Next P1: align Resource/Crafting/Shelter contracts to InventoryService, author map manifests and trusted objective adapters, then threat/client designs. All mechanics and migration details remain proposals pending owner approval.


---

## Current-source transfer state and teleport event re-audit — 2026-12-26

Research/85 adds a detailed transfer state machine and two-phase repository migration.

New source findings:
- TeleportInitFailed callback ignores the event's TeleportOptions argument and correlates by UserId only.
- TeleportData includes MatchId/LobbyId but omits StartToken and launch/per-player attempt IDs.
- Aggregate all-failed handling may write NotLaunched while RecordArrival only accepts LaunchRequested/Launched/Pending; a late valid arrival can be rejected.
- Process restart after LaunchRequested can remain Pending indefinitely because retry code does not accept LaunchRequested.
- One L_{LobbyId} record can overwrite prior terminal attempt history.
- MatchBackend directly owns DataStore persistence despite the vault MatchRecordRepository contract.

Official Roblox docs say TeleportInitFailed fires once per player for group failures and includes the TeleportOptions used for that failed attempt. Use that event data to correlate the exact player/launch attempt. Reuse the same ReservedServerId for retries to keep players in one match server, but give each retry a new per-player attempt ID. An arrival is monotonic and cannot be invalidated by an aggregate failure.

Phase A: extract MatchRecordRepository as sole writer while preserving current key/schema. Phase B: optional MatchId attempt record + LobbyId pointer staged migration. No dual-write.
