# 2026-12-26 AFTERLIFE V1 Blocking Gate Reconciliation — P0-H and P0-I

**Purpose:** Consolidate the latest transfer-recovery and MatchPlace-composition findings into the ordered V1 release gate.  
**Authority:** Source repository remains read-only under the current design-only instruction.  
**Status:** V1 is NOT functional, operational or monetized. No human playtest authorization is active.

## 1. Current repository evidence

A fresh recursive source-tree review confirms:
- 19 server service modules and two server bootstrap scripts.
- No src/client or src/shared source paths.
- No authored map template binaries (.rbxm/.rbxmx) or runtime map templates in the source tree.
- Three map/catalog YAML design manifests and two encounter-flow design documents exist under Design/Maps.
- MatchPlaceBootstrap currently constructs only MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService.
- MatchPlaceBootstrap does not subscribe to RosterCompleted and does not construct or start MatchRuntimeService or the gameplay dependency graph.
- Config has zero PlaceId sentinels; MonetizationCatalog is empty.
- Current source remains server-side foundations, not a complete game.

## 2. Ordered blocking gates

### G0 — Published experience configuration
- Real, distinct, owner-supplied LobbyPlaceId and MatchPlaceId.
- Production configuration validation and reserved-server settings.
- No fabricated IDs or inferred values.

### G1 — Durable player and transfer integrity
- Exact profile lease fencing, serialized per-user mutations and safe release/shutdown lifecycle.
- Safe LaunchRequested resolution without duplicate teleport risk.
- Durable restart reconciliation for Prepared/LaunchRequested/Launched/Pending/partial records.
- Per-player transfer state, retry owner/generation fencing and terminal outcomes.
- Explicit retry exhaustion, partial transfer, reconnect and operator-resolution policies.
- Schema migration and MapVersion/content provenance.

### G2 — Verified admission and runtime handoff
- Durable complete-roster transition observable after process restart.
- RosterCompleted consumer subscribed before MatchArrivalService starts.
- All profiles loaded and lease-owned before gameplay.
- Non-interactive staging while roster/profile readiness is incomplete.
- Generation-fenced initialization and partial rollback.

### G3 — Complete MatchPlace runtime composition
- MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService, RewardService, threat, combat, survivor-state, escape, results and return services wired in consumer-before-producer order.
- Missing required policies (including DisconnectPolicy and RewardPolicy) approved and supplied.
- No kick-only or indefinite Pending path without durable abort/return ownership.
- Normal completion, shutdown interruption and partial initialization each produce deterministic durable lifecycle outcomes.

### G4 — Complete gameplay domains
- Inventory, resources, crafting, shelter, objectives, threat abilities, combat, survivor state, individual escape and result state implemented.
- Trusted world-interaction proof and server-authoritative transaction IDs.
- Map/objective/resource/buildable manifests validated and version-pinned.
- Individual escape and participant terminal states are distinct from team-level extraction readiness.

### G5 — Client and shared layer
- Client bootstrap, shared schemas/protocols, remotes, HUD, input, camera, audio/animation presentation, accessibility and reconnect/staging UI.
- Remote request correlation, authoritative snapshots, revisions and event IDs.
- No client authority over inventory, resource amount, distance, role, damage, objective completion or escape eligibility.

### G6 — Authored content and production assets
- Runtime map templates for both modes, spawn zones, objective/resource/shelter placement, collision/navigation, lighting and environmental hazards.
- Model/animation/VFX/audio/HUD/accessibility assets authored, integrated and linked to stable catalog IDs.
- Content manifests and assets pinned to immutable versions.

### G7 — Immutable results, reward and return
- MatchResultsRepository as canonical V1 aggregate for immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger.
- Pure versioned RewardPolicy and per-player idempotent grant delivery.
- Per-player return transport, lobby-side arrival verification and durable retries.
- No result phase completion dependent on transient grant delivery.

### G8 — Monetization and operations
- Approved product categories and fair cosmetics-first catalog.
- Real Creator Hub product/pass IDs, prices and grants supplied by owner; no placeholders promoted to production.
- Receipt concurrency/idempotency, entitlement/revocation/refund behavior, support and kill-switch policies.
- Production analytics, observability, privacy and incident/recovery procedures.
- PlaceIds and catalog must be real; empty catalog does not satisfy monetization.

### G9 — Release readiness and human playtest authorization
- All preceding gates complete and evidenced.
- Fully functional, operational and monetized V1.
- Owner explicitly authorizes human playtesting after the above is achieved.
- Playtest results are not used to substitute for missing implementation or readiness gates.

## 3. Critical new blockers

### P0-H — Transfer recovery
LaunchRequested is persisted before TeleportAsync. Current reconciliation reports Pending for this state and cannot safely determine whether transport was invoked after a crash. There is no claimant lease/owner generation or durable invocation journal. Timeout-only reset is unsafe. RetryLimitReached can stop the coordinator watcher while the lobby remains Transferring.

### P0-I — Admission-to-gameplay handoff
Current MatchPlaceBootstrap does not subscribe to RosterCompleted and does not construct MatchRuntimeService or gameplay services. Even if every player arrives, there is no current bootstrap path that turns the completed roster into a match. This is a direct V1 blocker.

## 4. Design-only work completed in this continuation

- P0-H source audit created.
- LobbyService, MatchBackend, MatchCoordinator and MatchArrivalService contracts updated with source-reconciliation addenda.
- P0-I source audit created.
- MatchPlaceBootstrap and MatchRuntimeService contracts updated.
- Dashboard, Deep Research Navigation and ordered continuation checkpoint updated.
- No source code changed. No tests, Studio execution or playtests.

## 5. Decision and execution policy

The user's instruction to assume authorized items are already implemented is not evidence that source files or runtime behavior exist. This register therefore treats only explicit owner approvals as approved design inputs, and never marks an absent module, product ID, map asset, PlaceId or runtime integration as implemented. No further clarification is requested unless a genuine blocking error or owner-only decision is reached.

**Next work in order:** close P0 transfer and admission design, continue remaining static source/contract drift, reconcile the full release gate register, then continue competitor first-party catalog evidence and production asset specifications. No implementation or tests under current instruction.