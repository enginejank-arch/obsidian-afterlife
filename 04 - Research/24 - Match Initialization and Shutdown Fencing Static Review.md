# AFTERLIFE — Match Initialization and Shutdown Fencing Static Review

Audit date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`, tree `5f756b938e37bebaab95fc9e590323c38f7ff552`.
Method: GitHub-only static review of MatchService, MatchRuntimeService, PlayerProfileSessionService, PlayerDataService, both place bootstraps, and WaitingRoomServer teardown.
Boundary: static inspection only. No tests, Studio, runtime simulation, playtesting, deployment, publishing, or game-source edits.

## New finding

### MATCH-003 — Match initialization can publish live state after service destruction
Evidence: MatchService:InitializeMatch checks `_destroyed` only at method entry. It then calls yielding dependencies in sequence: MapLoader:LoadMap, ObjectiveService:InitializeObjectives, RoleService:AssignRoles, and ObjectiveService:SetRoster. There are no destruction-generation checks after these calls. MatchService:Destroy sets `_destroyed = true`, clears any currently published `_match`, and tears down known dependencies, but it cannot cancel an InitializeMatch worker that is suspended inside one of those calls. If that worker resumes after Destroy, it can continue configuring roles/objectives and assign `self._match` at the end, even though the service is destroyed.
Impact: teardown can finish while a stale initialization worker later republishes an active match record or leaves map/objective/role resources allocated. The existing MatchRuntimeService can also continue its startup worker after Destroy: `_tryStart` invokes InitializeMatch, then if it returns successfully it proceeds to StartMatch without rechecking `_destroyed`. This can cause a start attempt after the runtime owner has been destroyed.
Design: add a monotonically increasing lifecycle generation captured at initialization start. After every yielding dependency call, verify the service is still live and the generation still matches before performing the next side effect or publishing `_match`. On invalidation, execute idempotent compensating cleanup for only the resources acquired by that generation. MatchRuntimeService must capture its own generation and recheck it after InitializeMatch, before StartMatch, before publishing `_started`, and inside delayed retry callbacks. Destruction invalidates the generation before disconnecting/tearing down dependencies.
Status: Static source finding. Related to RUNTIME-002 (MatchRuntimeService startup worker after Destroy), but MATCH-003 identifies the deeper MatchService initialization publication race.

## Related lifecycle observations

### SESSION-003 — profile load workers are not individually fenced by worker identity
PlayerProfileSessionService uses `_loading[userId]` as a boolean. PlayerRemoving clears it, permitting a replacement Player instance with the same UserId to start another load worker. The older worker unconditionally clears `_loading[userId]` when it finishes, potentially clearing the newer worker's marker. This is already recorded as SESSION-002 in research 19; retain that finding and do not duplicate it as a new dashboard item.

### SHUTDOWN-001 — BindToClose cleanup is synchronous but has no explicit completion budget or surfaced release failures
WaitingRoomBootstrap calls cleanup from BindToClose. Cleanup destroys services in reverse construction order and wraps each Destroy call in pcall, but discards errors and has no shared deadline or durable shutdown report. PlayerProfileSessionService:Destroy and PlayerDataService:Destroy perform profile releases that call DataStore UpdateAsync; PlayerDataService:Destroy ignores individual ReleaseProfile return values. MatchPlace cleanup has the same pattern and no shared bounded shutdown coordinator. This is a visibility/reliability gap: a shutdown can finish with unresolved profile lease release failures that are not surfaced to an operator. Roblox shutdown time is finite; design must choose an explicit bounded policy rather than assuming all yielding release calls finish.
Design: define a shared shutdown deadline, per-service cleanup result contract, and durable/observable list of unresolved releases. Stop accepting new work first, invalidate worker generations, stop heartbeat renewals, then attempt owned lease releases within the remaining budget. Do not clear local ownership metadata or report clean shutdown as though persistence succeeded when release failed. A later server must safely reclaim expired leases. Any timeout policy and player-facing behavior requires owner approval.

## Existing positive controls
- MatchService timer callbacks are fenced by timer generation and MatchId.
- MatchRuntimeService delayed retry callbacks call `_tryStart`, which checks `_destroyed` at entry.
- PlayerDataService heartbeat loops stop when destroyed, the Player leaves, or the session generation changes.
- Both bootstraps destroy owned services in reverse construction order (Waiting Room) or explicit dependency-aware order (Match Place).
- MatchService.Destroy intentionally preserves durable role selection records for an interrupted active match rather than finalizing them.

## Contract and backlog implications
1. MatchService: lifecycle generation for InitializeMatch; post-yield validation; compensating cleanup for stale initialization.
2. MatchRuntimeService: lifecycle generation and post-await checks before StartMatch and `_started` publication.
3. PlayerProfileSessionService: per-Player worker token/generation (existing SESSION-002; deepen implementation design only).
4. Both bootstraps: bounded shutdown deadline, cleanup outcome reporting, and unresolved profile lease recovery.
5. PlayerDataService: distinguish attempted profile release from confirmed durable lease release; no silent discard of failures.

## Explicit non-claims
- No tests, Studio, runtime simulations, or human playtests were run.
- No game source code was changed.
- No runtime behavior or gameplay implementation was changed.
- No deployment or publishing occurred.
- V1 is not complete, operationally verified, or monetized.