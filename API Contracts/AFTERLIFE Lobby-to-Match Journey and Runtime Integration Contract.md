# AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract

Version: 1.0
Wave: 44
Status: Proposed design contract — implementation not authorized
Related: [[Lobby-to-Match Player Journey and Integration Architecture Review]], [[AFTERLIFE Client Protocol and Presentation Contract]], [[AFTERLIFE Security and Remote Authorization Contract]], [[AFTERLIFE Production Operations and Recovery Contract]], [[AFTERLIFE V1 Readiness and Release Gate Contract]]

## 1. Scope and non-goals

Defines the end-to-end journey from Waiting Room entry through lobby, map vote, transfer, MatchPlace admission, gameplay initialization, match outcome, reward delivery, results, and return. It does not prescribe implementation code or approve unresolved product policies.

## 2. Independent state machines

Do not collapse all journey states into one mutable global enum. Maintain distinct authoritative state machines:

- Lobby: Open, Starting, Transferring, Closed (exact vocabulary remains owned by LobbyService).
- Transfer: Prepared, LaunchPending, Launched, ArrivalPending, Completed, Failed/RecoveryRequired (backend-owned; terminal monotonicity required).
- Admission: Unverified, Pending, Accepted, Rejected (MatchArrivalService/backend-owned).
- Profile: NotLoaded, Loading, Loaded, ReleasePending, Failed (profile session owner).
- Match runtime: WaitingForRoster, WaitingForProfiles, Initializing, Ready, Starting, Running, Concluding, Returning, Closed, RecoveryRequired.
- Match phase: Lobby, Preparation, Active, Escalation, FinalObjective, Results, Returning, Closed (MatchService-owned).
- Per-player presentation: Loading, Lobby, Voting, TransferPending, MatchLoading, RoleReveal, InMatch, Results, ReturnPending, Recovered/Error.

A player-facing JourneyStatus is a read-only projection from these state machines. It never becomes a second authority store.

## 3. Correlation envelope

Every stage carries:
- JourneyId: server-issued correlation identity.
- LobbyId: authoritative lobby reference.
- MatchId: durable match identity when prepared.
- TransferOperationId: durable retry identity.
- UserId: restricted server/operator field; never accepted from client as caller identity.
- Stage and StageRevision: current stage and monotonic revision.
- ReasonCode: stable sanitized status.
- CreatedAt / UpdatedAt: server timestamps.

RequestId is per request/response exchange and is not the durable transfer or reward operation identity.

## 4. Required stage contracts

### A. Waiting Room entry and lobby
- Profile session must be Loaded before profile-dependent lobby commands.
- LobbyService owns membership, host, privacy, capacity, settings, ready state, and revision.
- Client commands express intent only and are authorized by current server state.
- Public lobby discovery returns only public, open projections.
- Private lobby membership requires a server-held valid invitation.

### B. Map vote
- Host authorization is required to start/cancel a vote where applicable.
- Only current lobby members may cast a vote.
- A member has one current vote; changing it replaces their previous vote.
- Finalization rechecks current membership and lobby state.
- Tie resolution must be documented as a policy and represented in result metadata; random tie selection is currently source behavior, not an owner-approved product rule.
- No-vote behavior must return to an explicit retry or host-selection state; it must not silently invent a map.

### C. Start and transfer
- Start request validates host and expected lobby revision through LobbyService.
- MatchCoordinator owns the start operation and backend preparation.
- MatchBackend owns durable roster and reserved server identity.
- TeleportData is only a lookup hint.
- A stale failure/retry must not regress a verified arrival or completed transfer.
- Partial transfer and process restart require a durable reconciliation path.

### D. Match admission and profile barrier
- Every arriving player must pass source place/game, destination place, reserved-server, MatchId, and durable roster validation.
- A Pending backend response remains unadmitted and may retry within an explicit bounded policy.
- The roster barrier opens only when every durable roster member is admitted.
- The profile barrier opens only when every roster member is present and has a loaded profile session.
- The two barriers are distinct; neither is inferred from client acknowledgment.
- Missing member timeout, removal, and partial-roster disposition require owner-approved policy.

### E. Match runtime initialization
- MatchPlace composition root owns dependency construction and startup ordering.
- Runtime initialization sequence: load map; initialize objective graph; assign roles; set objective roster; validate exactly one Threat and required Survivor roster; initialize match snapshot; establish spawn plan; publish Ready state.
- Each step must have a compensating cleanup action and a stable failure reason.
- One reserved server accepts one MatchId unless multi-match server behavior is explicitly redesigned.
- Runtime must be idempotent against duplicate roster-completion notifications.

### F. Presentation readiness and gameplay
- Role, map, phase, objective, and participant state are server-owned.
- Client acknowledgment is not proof of game state and cannot grant a role or objective completion.
- Role reveal must not expose hidden Threat identity to unauthorized clients.
- Spawn and ability controls unlock only after server-authoritative readiness.
- Objective interactions are server-validated against trusted map registries, world constraints, phase, role, cooldown, and contribution rules.
- Map-specific Threat ability and survivor counterplay contracts are mandatory.

### G. Outcome, reward, and results
- MatchService owns terminal outcome selection.
- Outcome must be derived from verified match conditions and explicit map-specific win rules.
- RewardPolicy is immutable and versioned for a match; RewardService computes per-player grants from server-owned match facts.
- PlayerDataService owns persistent transaction idempotency and profile lease validation.
- Result snapshot includes outcome, policy/catalog revision, per-player reward delivery state, and reason-coded pending status.
- A match is not reward-complete merely because the result UI was displayed.

### H. Return and cleanup
- Proposed MatchConclusionCoordinator owns return eligibility, operation identity, retry/reconciliation, and party continuity.
- Match cleanup must not erase durable transfer/reward recovery facts.
- Return must be idempotent per player and match conclusion.
- Failed return leaves a recoverable state; it must not award duplicate rewards or relaunch a completed match.
- The destination policy (same lobby, new lobby, personal home, queue) requires owner approval.

## 5. Public client protocol projections

Client-facing status is limited to:
- JourneyId opaque correlation token.
- Stage and StageRevision.
- Public lobby/match snapshot fields permitted by privacy.
- Player's own role and own reward state.
- Public objective states and allowed map information.
- Stable public reason codes and retry guidance.

Never expose lease tokens, backend keys, reserved server identifiers, private invite tokens, other players' private profile/economy data, internal exception text, or operator diagnostics.

## 6. Failure ownership matrix

| Failure | Owner | Required behavior |
|---|---|---|
| Lobby command invalid | WaitingRoomServer + LobbyService | Reject without mutation |
| Vote finalization conflict | MapVoteService + LobbyService | Preserve current selection; return conflict |
| Start preparation uncertain | MatchCoordinator + MatchBackend | Reconcile same operation; no duplicate start |
| Partial teleport | MatchBackend | Reconcile arrivals and bounded retry |
| Invalid arrival | MatchArrivalService | Deny admission and record reason |
| Backend temporarily unavailable | MatchArrivalService | Keep unadmitted; bounded retry and operator signal |
| Profile not ready | ProfileSessionService + MatchRuntimeService | Wait/recover within policy |
| Map/objective initialization fails | Match runtime composition | Compensate partial state; terminal reason |
| Role history persistence pending | RoleService/RoleHistoryStore | Retry same assignment operation; no reroll |
| Client fails to load UI | Client presentation | Server gameplay remains authoritative; fallback/reconnect policy |
| Reward persistence pending | RewardService/PlayerDataService | Retry same immutable transaction |
| Return transfer uncertain | MatchConclusionCoordinator | Reconcile same operation; preserve results |

## 7. Service exposure and lifecycle

- MatchRuntimeService and MatchService are server-internal.
- MatchBackend mutation and reconciliation are server-internal.
- No client may invoke runtime initialization, role assignment, objective completion, outcome resolution, reward grant, cleanup, or return reconciliation.
- Every service dependency is constructed once by its owning place composition root.
- Startup is all-or-explicitly-degraded; partial construction must roll back in reverse ownership order.
- Shutdown preserves durable state and reports unresolved operations through the operations contract.

## 8. Required product-owner decisions

- Minimum/maximum player count and what happens when a member never arrives.
- Vote duration, tie policy, no-vote fallback, and whether host may override.
- Match loading timeout and client readiness fallback.
- Disconnect/rejoin windows by role and match phase.
- Whether results permit rematch, new lobby, personal home, or queue.
- Party continuity and private-group between-match voting.
- Spectator and late-arrival policy.
- Match cancellation and refund policy.
- Exact map-specific victory and escape conditions.

No policy values are invented or approved in this contract.

## 9. Acceptance evidence before human playtesting

- All stages have a named authoritative owner and correlation identity.
- MatchPlace composition includes the full gameplay runtime and cleanup graph.
- Both maps have complete content and interaction manifests.
- Client experience covers every stage and recoverable failure state.
- Outcome and reward rules are approved, immutable, and persistently recoverable.
- Return journey and party continuity are operational.
- Monetization catalog and entitlements are configured and operational.
- Production operations, alerts, support, privacy, and rollback are ready.
- V1 is fully functional, operational, and monetized.
- Human playtesting begins only after the owner explicitly opens that gate.

This contract is a design artifact only; it does not claim any integration or runtime verification.
