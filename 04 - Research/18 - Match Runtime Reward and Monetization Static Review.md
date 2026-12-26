# AFTERLIFE — Match Runtime, Reward Integrity, and Monetization Static Review

Audit date: 2026-12-26
Repositories: enginejank-arch/Afterlife (main) and this vault branch.
Method: GitHub-only source inspection and cross-module contract review.
Execution boundary: no tests, Studio, runtime simulation, playtesting, deployment, or gameplay implementation.

## Scope inspected
- src/match/MatchPlaceBootstrap.server.lua
- src/server/Services/MatchRuntimeService.lua
- src/server/Services/MatchService.lua
- src/server/Services/RewardService.lua
- src/server/Services/PlayerDataService.lua
- src/server/Services/ObjectiveService.lua
- src/server/Services/MonetizationService.lua
- src/server/Services/MonetizationCatalog.lua
- src/server/Services/MatchBackend.lua
- src/server/Services/MatchCoordinator.lua

## Findings

### RUNTIME-001 — Match runtime dependency graph is not bootstrapped
Evidence: MatchPlaceBootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, and MonetizationService. It starts profile sessions, receipt processing, and arrival admission. It does not construct RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService.
Impact: Verified transfer admission and profile loading do not start an actual match. Source module presence is not runtime integration.
Design follow-up: Maintain one explicit dependency graph and startup sequence. Resolve RewardPolicy, DisconnectPolicy, map templates/objective definitions, and trusted world adapters before authoring any integration change. Define reverse-order teardown and failure rollback. Do not silently stub missing dependencies.
Status: Source-authored modules exist; runtime integration absent; operational behavior unverified.

### RUNTIME-002 — MatchRuntimeService startup worker survives Destroy
Evidence: _tryStart sets _starting and spawns a worker that may yield in MatchService initialization/start. Destroy marks the service destroyed and disconnects event connections, but does not invalidate an in-flight worker. The worker does not re-check a generation/destroyed token before invoking StartMatch or before publishing success/rejection side effects.
Impact: Teardown can race a startup worker. A worker that has already passed its initial checks may continue into match startup after the owning service has been destroyed.
Design follow-up: Add a lifecycle generation captured by each worker; increment it on Destroy and before superseding work. Re-check generation and destroyed state after every yielding boundary and immediately before state-changing calls. Define ownership/compensation if InitializeMatch succeeds but cancellation occurs before StartMatch. Design only; no code changed.
Status: Static finding; unverified at runtime.

### REWARD-001 — Reward idempotency key is not bound to grant payload
Evidence: RewardService derives the transaction key as MatchId .. ':' .. UserId. PlayerDataService GrantRewardTransaction treats an existing record with Type == Reward as an idempotent success. The stored transaction record contains type and application timestamp, but does not bind the original outcome, policy version, or grant payload/hash. A later call using the same key but a different reward payload can therefore be accepted as already granted without detecting the mismatch.
Impact: The current key prevents duplicate application of a reward transaction, but does not independently prove retries use the same immutable reward decision. If a match is reconstructed with a different outcome or policy result, the same transaction key can mask a conflicting grant request.
Design follow-up: Define an immutable reward settlement record containing MatchId, outcome, policy/version identifier, participant identity, and canonical grant fingerprint. Repeated settlement must compare the fingerprint and return a conflict on mismatch. Preserve durable settlement state independently of in-memory MatchService timers. Coordinate with Reward Settlement Recovery before implementation.
Status: Static cross-module finding; no source changes.

### REWARD-002 — Partial multi-player settlement needs explicit per-player recovery visibility
Evidence: RewardService loops over participants, grants each player independently, counts failures, and returns RewardPending if any grant fails. Successful grants are idempotent on retry, but the module retains only a last failure reason in memory and exposes no durable per-participant settlement status or operator-facing queue.
Impact: A retry can safely revisit prior successful grants, but an operator cannot use this module alone to identify which participants remain unsettled after retry exhaustion or process restart.
Design follow-up: Use the existing Reward Settlement Recovery design: immutable outcome, per-player Pending/Granted/Conflict state, durable retry scheduling, bounded operator review, and auditable terminal disposition. Do not treat local match cleanup as proof of complete settlement.
Status: Static finding; design contract exists; operational recovery absent.

### MON-001 — Monetization service is wired but catalog is empty
Evidence: MonetizationCatalog returns empty DeveloperProducts and GamePasses tables. MonetizationService validates catalog entries, owns the single ProcessReceipt callback, waits for the current profile session, and returns NotProcessedYet when delivery cannot be confirmed. The bootstrap starts this service, but there are no configured product/pass IDs or grants.
Impact: Receipt-processing infrastructure exists, but no products can be sold or granted from the current catalog. This is not active/operational monetization and does not satisfy the V1 monetization gate.
Design follow-up: Keep the catalog empty until Creator Hub products and passes exist and their IDs, prices, benefits, entitlement scope, refund/support policy, and purchase UI are approved. Add operator receipt reconciliation for unknown ProductIds, long-lived NotProcessedYet receipts, profile lock failures, and grant conflicts. Never fabricate IDs or acknowledge an undelivered purchase.
Status: Source-authored and wired in both place bootstraps; catalog empty; monetization not operational.

### MON-002 — Gamepass ownership is queried but entitlement application is not demonstrated
Evidence: MonetizationService exposes HasGamePass and GetGamePassBenefit, but MatchPlace bootstrap does not wire an entitlement application service or catalog entries. The current catalog is empty.
Impact: Ownership query capability alone does not establish that benefits are applied consistently across LobbyPlace and MatchPlace, persisted where appropriate, or refreshed safely.
Design follow-up: Before any pass is offered, define a shared server-owned entitlement contract, place parity, benefit refresh policy, cache lifetime, and failure behavior. Keep benefits cosmetic/non-power unless separately approved.
Status: Interface authored; no active entitlements.

### OBJ-001 — Objective state service is not a complete world-interaction system
Evidence: ObjectiveService loads ObjectiveDefinitions from map templates and accepts UpdateProgress from trusted server code. The module assigns world-interaction validation to adapters. No map templates or ObjectiveDefinitions are committed in the inspected source tree, and no trusted interaction adapters are present.
Impact: Objective graph/progress state exists as a service, but no player-facing objective loop is integrated. Client intent must never directly determine progress or completion.
Design follow-up: Keep ObjectiveInteractionAdapter as the required boundary. Each adapter must validate match membership, role, distance, line of sight, tool/item state, cooldown, interaction token, objective availability, and server-owned action conditions. Map content needs a versioned manifest and authored objective graph before integration.
Status: Source-authored state service; map content/adapters/integration absent.

### DATA-001 — Profile lease time is captured before UpdateAsync transform
Evidence: _updateOwnedSession captures now before invoking UpdateAsync and compares stored lease expiry against that captured value inside the transform callback. UpdateAsync may re-invoke its transform, so the comparison can use a stale timestamp on a later invocation.
Impact: A retried transform can evaluate lease freshness against an earlier time than the actual retry. This was already tracked in Fresh Static Architecture Review and is reconfirmed against current main source.
Design follow-up: Re-evaluate the clock inside each transform invocation and retain explicit ownership/expiry checks. Source correction candidate only; not performed under the no-implementation directive.
Status: Previously recorded finding, reconfirmed.

### TRANSFER-001 — Transfer recovery remains process-local at the coordinator layer
Evidence: MatchCoordinator start/transfer watchers are bounded in-memory workers. Destroy clears watcher maps but does not cancel workers already inside yielding calls. MatchBackend stores durable records and can reconcile a known LobbyId/StartToken, but source does not provide process-restart enumeration/queue for unresolved records.
Impact: Durable records survive, but a new source server does not automatically discover and resume every unresolved transfer. Existing retry-limit and process-restart findings remain active.
Design follow-up: Continue Transfer Recovery State Machine: discoverable pending records, lease ownership, safe distinction between pre-call and ambiguous TeleportAsync state, partial-arrival reconciliation, bounded retries, and operator escalation. Never expose StartToken or ReservedServerId to clients.
Status: Partially source-authored; restart discovery and operator tooling absent.

## Cross-module readiness matrix
| Capability | Source exists | Bootstrap integration | Required external/content inputs | Operational status |
|---|---:|---:|---|---|
| Transfer admission | Yes | Yes | Published PlaceIds and live platform configuration | Unverified |
| Profile sessions | Yes | Yes | DataStore availability and configured universe | Unverified |
| Receipt processor | Yes | Yes | Non-empty real product catalog and purchase UI | Not monetized |
| Match runtime | Yes | No | RewardPolicy, DisconnectPolicy, maps, objective definitions, adapters | Not integrated |
| Reward settlement | Yes | No | Approved RewardPolicy and durable recovery operations | Not integrated |
| Objective state | Yes | No | Map content and trusted interaction adapters | Not integrated |
| Role assignment/history | Yes | No | Runtime wiring and recovery contract | Not integrated |
| Map loading | Yes | No | Authored ServerStorage map templates | Not integrated |

## Priority design queue
1. Resolve owner decisions already recorded in the product decision register; do not infer approval.
2. Reconcile immutable reward settlement identity and durable per-player settlement state.
3. Define MatchRuntimeService cancellation semantics and partial initialization compensation.
4. Complete MatchPlace dependency graph design only after policies and content dependencies are approved.
5. Design receipt and entitlement operations before catalog activation.
6. Author map content contracts and trusted interaction adapters before gameplay integration.
7. Preserve explicit source/integration/platform/operations status vocabulary.

## Explicit non-claims
- No tests or simulations were run.
- No human playtesting was performed.
- No gameplay implementation or source-code edits were made in this review.
- No published experience, live operations, or active monetization is claimed.
- V1 remains incomplete.