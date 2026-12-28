# Ruined Season — implementation plan

This is an execution index, not a new product specification. Sequence is dependency-driven; parallelize only behind stable contracts and explicit file ownership.

## Phase 0 — reconcile and protect

- Re-read current owner register, source contracts, launch issues #94–#96/#105 and #110/#113, and child PR stacks #93/#99/#102.
- Inventory branch ancestry, changed files, mergeability, CI and tests.
- Reconcile the overlapping #93/#102 allocator/queue/composite-transfer stacks without merging or dropping history; preserve PartyService group semantics and V1 transfer compatibility.
- Preserve current owner instruction that party membership does not disqualify a Threat candidate; reconcile older OD-067 language before touching role allocation.
- Exit: current-main baseline, dependency graph, ownership and unresolved-decision ledger recorded.

## Phase 1 — Codex harness

- Install concise root guidance, progressive-disclosure project docs, reusable skills and deterministic structural checks.
- Exit: Codex can find authority, scope, interfaces, owners, commands and evidence standards from a clean checkout.

## Phase 2 — shared foundations

- Stabilize capacity/role/group contracts; integrate PR #93 MatchmakingAllocator with PR #102 PartyService/Q_GLOBAL MatchmakingQueueRepository/MatchmakingPolicy; use PR #119/#123 FormingMatch create/append/remove/readiness and allocator plus PR #121 group-scoped composite transfer; implement MatchmakingQueueService worker/outbox, source-server lock orchestration and recovery; resolve config issue #113; preserve profile lease fencing, exact MapId and versioned MatchContext.
- Depends on Phase 0 contract reconciliation.
- Exit: policy and repository tests cover races, retries, duplicates and compatibility.

## Phase 3 — MatchPlace composition

- Integrate the PR #121 PartyService group-scoped composite MatchArrivalService V2 (no lobby-wide Transferring state) and compose required services in dependency order; subscribe to roster completion before arrival starts; require complete roster/profile/map/objective/controller readiness.
- Preserve MatchArrivalService as admission gate and MatchBackend as transfer facade.
- Exit: bootstrap/order/race tests and reserved-server verification pass.

## Phase 4 — five-map production

- Complete each map's production geometry, authored content, objective DAG, resource/fallback paths, shelter, threat/disaster controller, spawn, extraction, assets, captions and version pins.
- Exit: each map independently passes map-specific acceptance and Studio playtests. Never set RuntimeReady from static checks alone.

## Phase 5 — gameplay transactions

- Integrate inventory, resource collection, crafting, shelter and trusted interactions with objective and threat systems.
- Exit: server-authoritative transaction, idempotency, concurrency and recovery tests pass in runtime.

## Phase 6 — results, progression and return

- Complete result validation/building, durable reward plans/ledgers, disconnected-player delivery, per-player returns, continuity and requeue.
- Exit: exactly-once durable result/reward behavior and recovery/return tests pass.

## Phase 7 — complete V1 shop

- Existing store owner completes the approved launch assortment, assets, configuration, purchase flows, entitlements, ownership refresh and equip/unequip.
- Integration agents consume store interfaces; do not duplicate catalog/purchase implementation.
- Exit: every launch item passes acquisition, grant, retry, persistence and equip acceptance; live commerce remains closed until external approvals.

## Phase 8 — production UI/UX

- Integrate lobby, party, queue, map selection, shop, Survivor HUD, Monster and Disaster Controller UI, results and accessibility.
- Exit: client flows use authoritative snapshots/remotes and pass device/input checks.

## Phase 9 — verification and release

- Run static, unit, property, security, fault-injection, Studio, multi-server and full-journey tests.
- Complete external IDs/assets/policies and release approvals.
- Exit: every gate in [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md) has linked evidence and owner sign-off.

## Parallelism policy

Phases 2–8 may overlap only where interfaces are stable and file ownership does not collide. Integration owner controls shared contracts and composition root. Each workstream stops at its own acceptance boundary and hands off evidence; no agent self-certifies overall launch.
