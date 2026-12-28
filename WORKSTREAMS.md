# Ruined Season — workstream ownership and parallel execution

Ownership is by workstream and file boundary. Where the human/agent identity is not verified, it is explicitly unassigned. The existing store agent retains its established assignment.

| ID | Workstream / owner | Scope | Non-goals and protected ownership | Primary files / modules | Dependencies |
|---|---|---|---|---|---|
| WS-01 | MatchPlace integration — integration owner to assign | Composition root, PR #121 PartyService group-scoped composite V2 admission, readiness gates, lifecycle, dependency order, shutdown and admission integration | Does not rewrite service internals owned by other streams | `src/match/MatchPlaceBootstrap.server.lua`, MatchRuntimeService integration, composition tests | PR #93 composite transfer V2 reconciled with #102; profiles, maps, gameplay contracts |
| WS-02 | Five-map production — map owner to assign | Five environments, manifests, objective/region graph, threat/disaster content, spawns, extraction, authored assets | Does not change shared MapCatalog/MapLoader without integration review | `Design/Maps/**`, map assets, map-specific Studio tools | Map portfolio, shared catalog/compiler, gameplay services |
| WS-03 | Lobby/party/matchmaking — matchmaking owner to assign | Lobby 1–24, PartyService solo/2–3 groups, map vote, Q_GLOBAL queue, PR #93 allocator, MatchmakingPolicy, PR #119/#123 durable FormingMatch create/append/remove/readiness and allocator, PR #121 group-scoped composite transfer; missing MatchmakingQueueService worker, MessagingService polling, source lock orchestration, dispatch outbox processing and recovery | Social lobby is not the match roster; no lobby-wide lock/complete for a party dispatch; no bypass of queue/transfer | LobbyPolicy, LobbyService, PartyService, WaitingRoomServer, queue repository/worker, lobby client queue protocol | OD-approved capacity/role contract, #93 composite V2 transfer, #102 queue repository, issue #113 |
| WS-04 | Store/catalog/purchases — existing designated store agent | Complete launch assortment, SKU approvals/configuration, prices, assets, purchase validation, receipt idempotency, entitlements, ownership and equip | **Do not duplicate or overwrite this agent's work.** Integration consumes the published store interfaces | CosmeticCatalog, MonetizationCatalog/Service, ShopService/Controller, purchase and Junction shop modules | Owner approvals, Creator Hub identifiers, profiles, approved grants |
| WS-05 | Gameplay transactions — gameplay systems owner to assign | Inventory, resource collection, crafting, shelter, trusted world interactions | Does not own map-specific art or catalog pricing; no client-authoritative mutations | InventoryService, ResourceService, CraftingService, ShelterService, TrustedInteractionAdapter | MatchContext, item/recipe/buildable catalogs, map interaction contracts |
| WS-06 | Results/progression/return — persistence owner to assign | Results, reward policy/plan/ledger, durable delivery, per-player returns, continuity and requeue | Does not change MatchBackend facade or profile schema without coordination | MatchResultsRepository, result/reward/return services, ReturnTransferBackend/ArrivalService | Match lifecycle, profile leases, transfer contracts |
| WS-07 | UI/UX — client owner to assign | Lobby, map selection, queue status, shop navigation, Survivor HUD, Monster/Disaster Controller UI, results, accessibility | No server authority or local role/map truth; store presentation follows store owner interface | Client controllers, ScreenRouter, screens, ShopBridge, HUD and controller UI | Sanitized server snapshots/remotes, finalized workflows |
| WS-08 | QA/security/performance — verification owner to assign | Test harness, contract/property/fault tests, queue/allocator/dispatch races, composite arrival, abuse cases, performance and Studio/multiserver evidence | Does not self-certify feature implementation; no fabricated runtime results | `tests/**`, Studio test scripts, validation tools and QA records | Stable interfaces, supported toolchain, test place access |
| WS-09 | Release engineering — release owner to assign | Reproducible toolchain, CI, asset sync, place configuration, release evidence and rollback | No publishing/live commerce/deploy without separate approval | `.github/workflows/**`, toolchain config, release scripts and evidence | Approved IDs/assets/policies and all workstreams |

## File ownership and collision control

- One named owner per workstream must be assigned before parallel edits begin.
- Shared contracts, `MapCatalog`, `MapLoader`, `MatchPlaceBootstrap`, profile schema, MatchBackend and result aggregate each have one integration owner.
- Do not have multiple agents edit the same shared file concurrently. Use separate branches/worktrees and integration PRs.
- Store agent owns all store/catalog/purchase/entitlement internals. WS-01/06/07 may consume contracts but cannot create parallel store implementations.
- Map authoring may proceed in parallel by map folder after shared manifest schema is frozen.
- QA may write tests in parallel against agreed contracts; failing tests should be linked to the owning implementation issue.

## Mandatory handoff packet

Branch/base SHA; assigned owner; scope/non-goals; changed files; interfaces/schema changes; dependencies; tests and exact commands; exit codes/logs; diff-review summary; unresolved risks; next integration dependency; canonical docs/Intelligence updates.
