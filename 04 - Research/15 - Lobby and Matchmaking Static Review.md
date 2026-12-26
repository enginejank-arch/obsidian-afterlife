# AFTERLIFE — Lobby and Matchmaking Static Review

Review date: 2026-12-26
Source repository: `enginejank-arch/Afterlife`, branch `main`.
Vault branch: `research/phase-1-foundation`.
Evidence: GitHub source and project design documents only.
Work mode: Static review and design documentation. No tests, implementation, runtime execution, Studio use, publishing, or deployment.

## Executive state

The lobby/matchmaking source is materially implemented, but several vault contracts still label it "implementation pending". That is documentation drift: the source contains LobbyService, LobbyPolicy, WaitingRoomServer, MapVoteService, MatchCoordinator, MatchBackend, and MatchArrivalService. The implementation has not been operationally verified, and the contracts need reconciliation against exact current source signatures and behavior.

The strongest newly identified issue is unbounded in-memory retention of closed lobby and map-vote records. This is not proof of an immediate outage, but it is a long-lived waiting-room server memory-growth risk. The product owner has not approved a closed-lobby retention interval, so no deletion policy should be invented.

## Scope

Static source reviewed:
- `src/server/Services/LobbyService.lua`
- `src/server/Services/LobbyPolicy.lua`
- `src/server/Services/WaitingRoomServer.lua`
- `src/server/Services/MapVoteService.lua`
- `src/server/Services/MatchCoordinator.lua`
- `src/server/Services/MatchBackend.lua`
- `src/server/Services/MatchArrivalService.lua`

Design reviewed:
- `04 - Research/02 - Product Decisions and Conflicts.md`
- `04 - Research/04 - Lobby Matchmaking and Transfer Architecture.md`
- `API Contracts/LobbyService - API Contract.md`
- `API Contracts/LobbyPolicy - API Contract.md`
- `API Contracts/MatchCoordinator - API Contract v1.1.md`
- `API Contracts/MatchBackend - API Contract v1.1.md`
- `API Contracts/WaitingRoomServer - API Contract.md`
- `API Contracts/MapVoteService - API Contract v1.md`

## New findings

### LOBBY-001 — Closed lobby records have no retention or pruning path

Source: `LobbyService.lua`, `LeaveLobby`, `PlayerRemoving`, `CompleteTransfer`.

When the last member leaves an Open lobby, the source changes its state to Closed and clears HostUserId. A successfully transferred lobby is also marked Closed. Both records remain in the service's `_lobbies` table. No retention timestamp, pruning method, cap, or periodic cleanup is present in the reviewed module.

Impact:
- Every lobby created during the server lifetime can remain resident after closure.
- The issue compounds with map-vote state retention (LOBBY-002).
- A high-churn public waiting room may accumulate records for its entire process lifetime.

Required owner decision:
- Choose a retention interval, or explicitly approve immediate in-memory deletion after required notifications/reconciliation are complete.
- Decide whether a bounded recent closed-lobby diagnostic history is needed.
- Define what happens to late requests and duplicate completion calls after pruning.
- Ensure pruning never deletes active, Locked, or Transferring records and never deletes backend transfer evidence.

No retention duration is assumed or invented in this review.

### LOBBY-002 — MapVoteService never releases a lobby's vote state on lobby closure

Source: `MapVoteService.lua`, `StartVote`, `FinalizeVote`, `Destroy`.

The service stores vote state in `_votes[lobbyId]`. It has no LobbyChanged subscription, explicit lobby-removal method, or per-lobby cleanup hook. Vote state is only cleared when the entire service is destroyed. If a lobby closes during an active vote, FinalizeVote returns LobbyNotOpen but leaves the vote unfinalized and resident.

Impact:
- One retained vote record can remain for every lobby that starts a vote.
- Closed-lobby cleanup alone would not release the associated vote record unless the lifecycle contract includes it.

Design correction:
- Define a single lobby-closure event contract.
- On authoritative Closed, cancel and release any vote state for that lobby.
- Make cleanup idempotent and safe if vote finalization races with lobby closure.
- Preserve only bounded diagnostic metadata if product/operations explicitly need it.

### LOBBY-003 — Contract status and source status disagree

The LobbyService and LobbyPolicy contracts still say "implementation pending", while matching source modules exist on `main`. The MatchCoordinator, MatchBackend, WaitingRoomServer, MapVoteService, and MatchArrivalService contracts may also have signature or behavior drift.

Correction required:
- Use explicit status vocabulary: Designed, Source-authored, Static-reviewed, Integrated, Platform-configured, Operationally observed, Unverified.
- Update contract headers only after exact signature and behavior comparison.
- Do not use "implemented" as shorthand for integrated or operational.
- Preserve all unverified labels because no testing/runtime inspection is authorized.

### LOBBY-004 — MatchCoordinator teardown does not cancel in-flight work

Source: `MatchCoordinator.lua`, `_watchStart`, `_watchTransfer`, `AcceptStart`, `BeginTransfer`, `Destroy`.

Destroy marks the coordinator destroyed and clears in-memory maps, but it does not cancel asynchronous watcher tasks or prevent an already-entered operation from resuming after a yielding backend/service call. Watcher loops check availability between iterations, which is useful, but a worker already inside a yielding call needs a post-yield lifecycle check before starting another side effect.

Design correction:
- Add lifecycle generation/cancellation semantics to coordinator workers.
- Recheck generation after every yielding dependency operation and immediately before each new external side effect.
- Distinguish a stopped watcher from a durably resolved transfer.
- Keep durable backend state untouched during Destroy.
- Ensure a late worker cannot launch another transfer or close a lobby after teardown begins.

### LOBBY-005 — Retry-limit states stop automatic watchers but lack an operator queue

Source: `MatchCoordinator.lua`, `_watchTransfer`; `MatchBackend.lua`, `RetryFailedPlayers`, `ReconcileTransfer`.

When reconciliation returns RetryLimitReached, the coordinator logs and ends the watcher. This is a reasonable bounded-loop safety property, but the reviewed code does not provide an operator-facing recovery queue or terminal disposition workflow. The durable record remains the evidence source; automatic work stopping must not be confused with successful completion.

Design correction:
- Preserve the state as RecoveryRequired rather than silently treating it as done.
- Record allowlisted reason, attempts, age, arrivals, and outstanding roster count.
- Define authorized manual reconciliation actions and audit trail.
- Reuse the Transfer Recovery State Machine contract; do not create a second competing transfer state machine.

## Existing behavior that should remain explicit

- Match sizes: 8–12, preferred 10; exactly one threat.
- Empty forming lobbies may close when their final member leaves in current source.
- Locked lobby departure invalidates the pre-transfer start attempt and returns the lobby to Open unless it becomes empty.
- Transferring roster is frozen; host is not reassigned during transfer.
- Public lobby snapshots expose only Open/Public lobbies.
- Private lobby snapshots are gated by membership in the waiting-room adapter.
- StartToken and internal Player references are not part of safe snapshots.
- Map selection must be committed before StartLobby.
- Transfer completion requires backend confirmation.
- Uncertain transfers are not reset to Open merely because a timeout elapsed.

These are observations of current source/design, not new owner approvals.

## Unresolved product decisions — still require owner approval

1. Last member leaves: close the lobby (current source behavior) or retain an empty lobby?
2. Closed lobby retention: indefinite (current source memory behavior) or an approved bounded interval?
3. Shutdown: what is the approved handling contract for pending BindableEvent notifications and unresolved transfer reconciliation?
4. Should no-vote map selection require a new vote, host selection, or an explicitly approved deterministic default?
5. Should map vote state be retained for post-match diagnostics, and if so, for how long?

The first two questions were previously raised but not answered. Current source behavior must not be mistaken for approval.

## Documentation drift and follow-up plan

- Update LobbyService/LobbyPolicy contract status from "implementation pending" to "source exists; static review required; operationally unverified" after reconciliation.
- Compare all service contract signatures to current source and add an API drift table.
- Add an explicit lifecycle event and retention design for lobby and map-vote records.
- Add a coordinator cancellation design note that aligns with the MatchRuntimeService lifecycle finding.
- Keep source implementation unchanged until the owner explicitly authorizes implementation and the retention/notification decisions are resolved.

## No-testing / no-implementation boundary

This artifact records source observations and design requirements only. No source code was changed. No tests, runtime sessions, Studio operations, deployment, or publishing occurred.


## API contract coverage gap

The current source contains MapVoteService.CancelVote(lobbyId), which can dispose a lobby's vote record, but the reviewed WaitingRoomServer/LobbyService lifecycle does not call it when the lobby closes. This narrows the correction: the cleanup primitive exists; lifecycle ownership and invocation are missing. A generation/serialization rule is still required to avoid racing cancellation against FinalizeVote.

The existing canonical `API Contracts/MapVoteService - API Contract.md` was reconciled against current source; no duplicate contract is retained.
