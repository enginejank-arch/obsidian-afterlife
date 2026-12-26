# AFTERLIFE — Admission, Profile Lifecycle, and Objective Graph Static Review

Audit date: 2026-12-26
Source: enginejank-arch/Afterlife, main at 5f756b938e37bebaab95fc9e590323c38f7ff552.
Method: GitHub-only static inspection. No execution or tests.

## Scope
- MatchArrivalService.lua
- PlayerProfileSessionService.lua
- ObjectiveService.lua
- MapLoader.lua
- MatchService.lua
- MatchPlaceBootstrap.server.lua
- Existing MatchArrivalService, PlayerProfileSessionService, MapLoader, ObjectiveService, and MatchPlace bootstrap design contracts.

## Findings

### ARRIVAL-002 — In-flight admission worker can outlive service destruction
Evidence: MatchArrivalService.Start creates asynchronous admission workers. Each worker checks _destroyed before beginning, then calls HandlePlayerAdded, which may yield during backend retries. After that call returns, the worker clears _admitting and, on success, sets the Accepted attribute and fires PlayerAdmitted without rechecking _destroyed. Destroy sets _destroyed, clears _admitting, disconnects PlayerAdded, and destroys PlayerAdmitted and RosterCompleted.
Impact: A worker already inside HandlePlayerAdded can resume after Destroy and attempt to fire a destroyed BindableEvent or publish admission state after teardown. Clearing _admitting does not cancel the worker.
Design: Add a lifecycle generation captured by each admission worker. Invalidate on Destroy. Re-check generation, destroyed state, and player identity after every yielding backend call and immediately before event publication. Keep event destruction ordered after worker cancellation/settlement or use a safe non-publishing exit. Delayed retry callbacks must carry the same generation.
Status: Static lifecycle race; no code changed.

### SESSION-002 — UserId boolean loading flag is vulnerable to reconnect worker overlap
Evidence: PlayerProfileSessionService uses _loading[userId] = true. PlayerRemoving unconditionally clears this key. A later PlayerAdded for the same UserId can start a new worker and set it true. An older worker that eventually finishes unconditionally sets _loading[userId] = nil, potentially clearing the newer worker's flag.
Impact: Multiple load workers for the same user can overlap after reconnect. PlayerDataService's own session ownership checks provide additional protection, but the profile-session coordinator's in-flight ownership bookkeeping is not generation-safe.
Design: Replace the boolean ownership marker with a monotonically increasing per-user generation or unique worker token. Each worker may clear the slot only if it still owns that exact token. Bind the token to the Player instance so an old Player object cannot publish state for a replacement session. Invalidate on PlayerRemoving and Destroy.
Status: Static race condition; no code changed.

### OBJ-002 — Required contributor count is not checked against the admitted roster
Evidence: ObjectiveService validates RequiredPlayers as a positive integer when parsing definitions. SetRoster validates unique positive UserIds but does not verify that any objective's RequiredPlayers is less than or equal to the roster size.
Impact: A malformed or mismatched map definition can require more contributors than can ever be present in the match. The objective remains structurally valid but cannot complete.
Design: During SetRoster or a dedicated map preflight, validate every objective's RequiredPlayers against the admitted roster size. Return a precise configuration error identifying the objective. Do not silently lower the authored requirement.
Status: Static content-validation gap.

### OBJ-003 — Failed prerequisites do not resolve dependent objectives
Evidence: _unlockDependents unlocks a Locked objective only when all dependencies are Completed. FailObjective marks the selected objective Failed and emits a Failed event, but does not mark dependent objectives Failed, blocked, or otherwise terminal.
Impact: Any downstream objective depending on a failed objective can remain Locked for the rest of the match. There is no explicit dependency-failure propagation or recovery policy in the current objective state model.
Design: Decide whether dependency failure should recursively fail descendants, unlock alternate branches, or require an explicit recovery objective. Encode the choice in the map/objective contract. Ensure no objective silently remains permanently Locked after an unrecoverable prerequisite failure.
Status: Static behavior; product/map policy unresolved.

### OBJ-004 — Objective graph does not require a final-escape objective
Evidence: InitializeObjectives rejects an empty objective folder and validates objective attributes, dependencies, duplicate IDs, missing dependencies, and cycles. It does not require any objective to have IsFinalEscape=true or ObjectiveType=FinalEscape. GetOutcomeSnapshot reports SurvivorEscapeComplete only from match.FinalEscapeComplete, which becomes true only when a completed objective is marked final escape.
Impact: A map with no final-escape objective can never produce SurvivorEscapeComplete through ObjectiveService. Conversely, multiple final-escape objectives are accepted without an explicit policy describing whether any or all are required.
Design: Resolve each map's win condition, then make the content contract validate the required final-objective cardinality and dependency placement. Do not invent a final escape mechanic or decide whether multiple exits are allowed without product approval.
Status: Static validation gap plus unresolved map-specific win-condition decision.

## Confirmed positive behavior
- ObjectiveService rejects duplicate objective IDs, malformed dependencies, missing dependency references, self-dependencies, and dependency cycles.
- Objective progress is role-gated and interaction IDs are bounded per player and per objective.
- MatchArrivalService treats TeleportData as a lookup hint and relies on MatchBackend to validate durable roster and reserved-server identity.
- PlayerProfileSessionService starts its Match-mode listener before MatchArrivalService.Start in MatchPlaceBootstrap, avoiding the basic missed-event ordering problem.
- MapLoader keeps spawn/objective/resource/shelter metadata in ServerStorage and strips those named folders/parts from the Workspace clone.

## Contract/design updates required
1. MatchArrivalService: specify generation-based cancellation and no event publication after Destroy.
2. PlayerProfileSessionService: specify token-owned load workers and reconnect-safe invalidation.
3. ObjectiveService: validate RequiredPlayers against roster size.
4. Objective graph: define dependency failure propagation and final-escape cardinality per map.
5. MapLoader/map content: add a complete preflight manifest for all required markers and gameplay assets, while keeping authored map content absent until supplied.

## Explicit non-claims
- No tests, Studio sessions, runtime simulations, or playtests were run.
- No game source code was changed.
- No new gameplay behavior was implemented.
- No deployment or publishing occurred.
- These findings do not resolve owner decisions about map-specific win conditions.