# 103 — AFTERLIFE Codex Swarm Execution Packet

**Status:** Active execution directive  
**Owner:** Codex (repository implementation, Studio deployment and verification)  
**Source of truth:** `enginejank-arch/Afterlife`  
**Knowledge mirror:** `enginejank-arch/obsidian-afterlife`  
**Companion plan:** Research/102, sections 21–23

## Mission

Complete AFTERLIFE as an integrated, secure, polished Roblox multiplayer survival-horror experience. Codex owns implementation in GitHub and deployment/configuration in Roblox Studio through a working Roblox Studio MCP/integration. The owner performs no manual code copying or deployment steps.

Do not stop at documentation, scaffolding, module presence or authored tests. Deliver working vertical slices, integration, executed verification and Studio evidence. Continue repository-side implementation if Studio MCP is unavailable, but explicitly record that deployment gate as blocked rather than claiming success.

## Mandatory first actions

1. Fetch the latest active branch head and re-inventory every open PR, base/head SHA, changed file and dependency. There is a large stacked draft-PR surface; do not create duplicate foundation branches.
2. Build a dependency graph and one integration branch/lead. Identify duplicate/overlapping work and reconcile stack order before merging.
3. Resolve the OD-067 vs OD-070 party/Threat eligibility contradiction using the canonical owner-decision register. Until owner resolution, enforce the canonical OD-067 rule and do not merge the conflicting behavior in PR #32.
4. Re-read Research/102 and the relevant canonical Research/Design/Decisions documents before changing policy, economy, map identity, data schemas or runtime topology.
5. Check actual available Roblox Studio MCP tools and current connected place identity. Never infer live connection from GitHub access or dashboard URLs.

## Parallel work allocation

Use isolated worktrees/branches. Every worker must declare owned files, upstream contract, base SHA, output, tests actually executed and blockers. No concurrent edits to shared bootstrap, catalog, persistence aggregate or canonical policy files.

### Backward acceptance workers

**B0 — Match terminal/recovery**
- Complete per-player escape outcomes, terminal-state policy, disconnect handling, immutable results, reward obligations, durable grant ledger, return ledger, retry/reconciliation and shutdown integration.
- Inspect existing aggregate ownership before adding stores or schemas.
- Add fault-injection tests for duplicate calls, unknown writes, retry after restart, player departure, shutdown deadline and partial return.
- Acceptance: no duplicate grant, no lost obligation, no false success when outcome is unknown.

**B1 — Five-map acceptance**
- Complete canonical map dossiers/manifests for Forgotten Valley, Ashglass Foundry, Rookery Fairgrounds, Hollow Forest and Cinderline Ridge.
- Cross-reference objective DAGs, resource/shelter/extraction markers, spawn safety, traversal routes, threat counterplay, hazards, audio/lighting identity and streaming/performance.
- Generate missing source-authored map templates/assets only where the project's asset workflow supports it. Do not mark RuntimeReady until actual authored templates and required markers validate.
- Acceptance: all five maps pass manifest/structural checks and Studio physical traversal checks. Future placeholders remain excluded.

**B2 — Client acceptance**
- Complete lobby queue status/cancel/recovery, match HUD, role reveal, objective/inventory/crafting feedback, threat controls, results, rewards and requeue.
- Provide keyboard, touch, gamepad, safe-area, scalable text, color-independent state and reduced-motion/audio support.
- Bind every screen to authoritative snapshots and validated intents; never optimistically grant roles, items, currency or outcomes.
- Acceptance: complete player journey has explicit pending/success/failure feedback and no dead-end state.

**B3 — Security/reliability**
- Threat-model every RemoteEvent/RemoteFunction, ProximityPrompt, purchase, movement action, DataStore mutation, queue operation and teleport transition.
- Implement/verify payload schemas, bounds, server rate limits, permission/phase checks, movement validation, prompt anchor ownership, idempotency and replay protection.
- Acceptance: adversarial tests cover malformed payloads, prompt range/frequency spoofing, client movement manipulation, duplicated transactions, queue lease takeover and ambiguous writes.

### Forward implementation workers

**F0 — Integration lead**
- Own PR reconciliation, canonical dependency graph, source mappings, startup composition, readiness gates, shared catalog and merge order.
- No policy invention. No production identifiers invented.

**F1 — Matchmaking/transfer**
- Complete durable dispatch consumption and composite MatchId transfer only after reviewing the Phase-A MatchRecordRepository contract and explicit migration requirements.
- Preserve LaunchUnknown and individual per-player retry semantics; never relaunch the entire roster after ambiguous transfer.
- MessagingService is a best-effort wake-up only; durable queue state and polling/reconciliation remain authoritative.
- Acceptance: multi-lobby dispatch, worker lease takeover, partial teleport failure, server restart and arrival admission tests.

**F2 — MatchPlace composition**
- Implement the actual composition root described by PR #50. Construct every provider/service exactly once, inject required dependencies, enforce startup gates and unwind in reverse dependency order.
- Resolve all missing providers and required policy injections; do not use fake no-op success providers for production paths.
- Acceptance: dependency completeness tests, startup failure tests, teardown/shutdown tests and a complete runtime lifecycle test.

**F3 — Core gameplay**
- Implement MovementValidator, ResourceService, CraftingService, ShelterService, ThreatService, CombatService and SurvivorStateService.
- Integrate ObjectiveInteractionAdapter and InventoryService after ItemCatalog, InventoryRules and movement/security dependencies are complete.
- Preserve server authority and atomic transaction semantics across inventory, resources, crafting, shelter, combat and objectives.
- Acceptance: end-to-end server-side mechanics tests and exploit/fault tests.

**F4 — Map runtime**
- Implement map template loading, manifest validation, all-five map registration, spawn setup, objective/resource/shelter/extraction binding, disaster/threat controller compatibility and cleanup.
- Keep the all-five readiness gate fail-closed until every required map passes.
- Acceptance: each map loads and plays in Studio; no missing marker/template references; mobile navigation and performance checks recorded.

**F5 — Progression/commerce**
- Complete profile progression, passive currency, levels, daily/weekly quests, cosmetic ownership/catalog, developer products, Robux purchase paths, shop UI, preview assets and idempotent receipts/reward recovery.
- Preserve noncompetitive cosmetic constraints and the approved approximate 100x earned-currency pricing direction. Reconcile exact catalog/prices/grants with owner-approved source documents.
- Keep commerce hard-disabled until identifiers, grants, migration and purchase sandbox verification are approved.
- Acceptance: purchase/retry/duplicate receipt/rejoin tests; no duplicate grant or lost entitlement.

**F6 — Studio integration/release**
- Deploy to the correct places using the actual Studio MCP. Verify universe/place identity and place topology before modifying.
- Add runtime logging, DataStore/MemoryStore budget telemetry, matchmaking health, migration/rollback and operational runbooks.
- Acceptance: published staging multiplayer run, fault injection, performance/security review, all-five-map match and explicit owner release approval.

## Roblox implementation rules

- Never trust client arguments, client-reported position, local UI state, ProximityPrompt settings or client-created instances as authority.
- Validate every state-changing action on the server: schema, bounds, permission, phase, ownership, distance, line of sight, cooldown, rate and state transition.
- ProximityPrompt activation is client-triggerable at arbitrary range/frequency. Server-check intended prompt, player state, server-observed distance and rate; ensure interaction anchors cannot be moved by client network ownership.
- Treat character physics/network ownership as a distinct threat boundary. Implement a measured MovementValidator or run a dedicated server-authority movement prototype; do not assume either mode is already active.
- Use UpdateAsync for concurrency-sensitive durable records; transform callbacks must not yield. Serialize per-key writes and retries in order. Use bounded exponential backoff with jitter and durable operation IDs to reconcile unknown outcomes.
- Use MemoryStore for ephemeral high-throughput queue/lease coordination, not durable profiles, result records or rewards. Expiration never replaces reconciliation.
- MessagingService delivery is best effort; never make it the only dispatch or recovery mechanism.
- Prefer Roblox's modular Audio API for new systems. Audio is presentation only and cannot reveal hidden threat location or authoritative state.
- Teleport data is untrusted context, not durable role/roster/reward authority. Handle TeleportAsync errors and TeleportInitFailed with per-player attempt correlation.
- Every test report must separate authored, executed locally, Luau-analyzed, TestEZ-executed, Studio-executed, staging-multiplayer and human-playtested evidence.

## Official Roblox references

- https://create.roblox.com/docs/scripting/security/security-tactics
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/network-ownership
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/memory-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores
- https://create.roblox.com/docs/reference/engine/classes/MessagingService
- https://create.roblox.com/docs/audio/objects
- https://create.roblox.com/docs/projects/server-authority
- https://create.roblox.com/docs/projects/teleport

## Definition of complete

AFTERLIFE is not complete when source files exist. It is complete when:
1. Lobby matchmaking reliably forms and transfers valid groups.
2. Server assigns roles under approved policy.
3. A match loads each of the five production maps correctly.
4. Survivors can gather, craft, shelter, complete objectives and individually escape.
5. Threat controllers have distinct readable, counterable gameplay.
6. Disasters/hazards function with fair telegraphs and recovery windows.
7. Match terminal outcomes, results, rewards and returns are durable and idempotent.
8. Progression, quests, cosmetic economy and purchases work without duplication or loss.
9. Client interfaces, input, accessibility, audiovisual feedback and performance meet acceptance.
10. Tests run; Studio/staging multiplayer evidence exists; unresolved risks are explicit.
11. Codex deploys to the correct Roblox places via Studio MCP and reports verified place IDs, deployed revision and test evidence.
12. No manual code copy or deployment task is assigned to the owner.

## Current known critical blockers from PR descriptions

- PR #56: durable dispatch outbox is not yet consumed; composite MatchId transfer/migration remains deferred; zero PlaceId sentinels; all five maps RuntimeReady=false; queue client controls and MatchPlace gameplay composition incomplete; 58 tests not executed.
- PR #54: ObjectiveInteractionAdapter and InventoryService are not constructed by MatchPlaceBootstrap; ItemCatalog/InventoryRules/MovementValidator missing; Resource/Crafting/Shelter/individual escape/client feedback missing; map templates/markers absent; no runtime verification.
- PR #53: all-five readiness gate exists but no map is made runtime-ready.
- PR #50: composition contract exists, actual composition root remains required.
- PR #32: OD-067/OD-070 conflict must be resolved before integration.

Re-fetch these PRs and current branch state before acting; descriptions can become stale as implementation proceeds.


## Execution update — B3 movement-trust implementation slice (2026-12-27)

A source implementation slice is now authored on `enginejank-arch/Afterlife` branch `codex/afterlife-movement-validator-b3`, as draft PR [#57](https://github.com/enginejank-arch/Afterlife/pull/57), stacked on PR #54.

Implemented in the child branch:
- `MovementValidator.lua`: server-only, injected movement policy, horizontal-plane leaky-bucket budget, explicit burst reserve, finite-value validation, bounded server-authorized exemptions, trust snapshots, fail-closed invalid policy/sample handling and a fail-closed maximum observation gap.
- `ObjectiveInteractionAdapter.lua): constructor now requires MovementValidator and fails closed unless `IsTrusted(player)` returns true before objective progress.
- `tests/MovementValidatorTest.server.lua`: eight deterministic pure-policy cases authored.
- README and Research/104 updated.

Verification status: eight test cases are authored but not registered in an automated test runner and not executed. No Luau parser/type analysis, TestEZ, Roblox Studio, staging multiplayer, live network ownership or human playtest was run. No runtime composition or deployment occurred. PR #54 and PR #57 remain draft; neither is represented as merged or release-ready.

Execution ownership evidence: the connected actions in this session expose GitHub repository operations, but no Codex agent launcher or Roblox Studio MCP action was available. Repository source work was performed directly through the GitHub connection; this is not evidence that Codex was spawned or that Roblox Studio was changed.

### Re-evaluated workorder

1. Continue B3 trust propagation: add the same server movement-trust precondition to resource collection, crafting, shelter placement, combat and escape once those modules exist; define per-state policy inputs from approved mechanics and staging evidence.
2. Continue the forward F3 lane with ResourceService on top of the InventoryService transaction contract; do not invent item yields, node respawn timing or map-specific quantities.
3. Implement CraftingService as preview-only BeginCraft followed by one atomic InventoryService input/output transaction; timed crafting remains deferred without explicit reservation/recovery semantics.
4. Begin backward B2 player-journey acceptance in parallel: inventory the current client UI branch, screen contracts, remote schemas, queue recovery, Match HUD and accessibility, then identify the smallest end-to-end screen slice.
5. Keep F2 MatchPlace composition and B0 terminal outcome/reward/return invariants as top-level release gates. No map becomes RuntimeReady merely because a manifest or graybox exists.


## Execution update — F3 ResourceService implementation (2026-12-27)

Draft PR [#58](https://github.com/enginejank-arch/Afterlife/pull/58) adds `src/server/Services/ResourceService.lua` on child branch `codex/afterlife-resource-service-f3`, stacked on PR #57 (MovementValidator) and PR #54 (InventoryService/ObjectiveInteractionAdapter).

The service implements match/map/version-pinned initialization, approved production-manifest gating, live server-owned node resolution, anchored/queryable marker and generation checks, MovementValidator trust, role/tool/phase policy, range/line-of-sight, injected rate limiting, generation-scoped node claims, stable GUID transaction IDs, client request dedupe, atomic inventory grants, bounded same-operation revision retries, Pending/Unavailable reconciliation, and idempotent ResourceCollected event delivery. Fifteen schema tests are authored, not executed.

Cross-branch review found direct manifest incompatibility:
- PR #21 YAML `resources.nodes[]` records use `nodeId/itemId/regionId`, with yield and respawn still TBD.
- PR #34 MapManifestCompiler emits `Regions` plus `Resources[]` as `ResourceId/RegionId/ItemIds`, not node instances or concrete output quantities/range policy.
- Greybox resource markers are `PrototypeOnly` and use TBD metadata.
- The compiler emits string MapVersion while PR #54 InventoryService expects integer MapVersion.

ResourceService therefore expects an enriched normalized production manifest; the compiler/adapter still needs to reconcile these IDs and versions and may not fill TBD values. All current maps remain non-runtime-ready. See mirrored Research/105.

Execution status: source and tests were committed/fetched back on GitHub, but no Luau parser/type analysis, test-runner execution, Studio, staging multiplayer or live grant verification occurred. No Codex launcher or Roblox Studio MCP action was exposed in this session; direct GitHub work is not live Studio deployment.

### Re-evaluated next workorder

1. Implement CraftingService as preview-only BeginCraft plus one atomic InventoryService input/output commit using stable operation identity; no timed craft or reservation expiry until specified.
2. Define ItemCatalog/InventoryRules and starting inventory without inventing capacities, weights, stack limits or grants.
3. Continue B3 movement trust propagation into shelter, combat and escape when those modules exist.
4. Continue F2 MatchPlace composition and reconcile PR #54 → #57 → #58 with the wider matchmaking/map branch stack.
5. Continue B0 terminal result/reward/return acceptance and B2 client player-journey acceptance in independent workstreams.
6. No map gets RuntimeReady until approved manifests, actual map assets and Studio traversal/acceptance are complete.


## Execution update — F3 CraftingService implementation and parallel branch coordination (2026-12-27)

Draft PR [#60](https://github.com/enginejank-arch/Afterlife/pull/60) adds `InventoryService:PreviewInventoryTransaction` and `CraftingService`, stacked on PR #58 → #57 → #54. BeginCraft is read-only, CommitCraft is one stable-ID atomic input/output inventory transaction, CancelCraft is pre-commit only, and event delivery is idempotent. Eighteen recipe/schema/state-classifier tests are authored, not registered or executed.

A source review fixed three issues before PR creation: Ready status queries no longer probe inventory NotFound (and thus cannot accidentally start crafting); BeginCraft rechecks duplicate client request identity and request-capacity after potentially yielding policy/preview work; Initialize explicitly unpacks the GetReadiness tuple and fails/clears provisional readiness correctly.

Open PR #59 is a concurrent branch from the separate MatchPlace composition stack. It adds GameplayCatalog, MapResourceDefinitionCompiler, ResourceId/RegionId propagation and MatchPlace/MatchRuntime fixes. The recipe compiler output is dictionary-shaped and currently lacks CraftingService's explicit AllowedRoles, StationType and operation schema tuple; MapVersion is string versus integer on this branch. GameplayCatalog remains OwnerReviewRequired/RuntimeReady=false. PR #59 also carries a different ResourceService/ObjectiveInteractionAdapter contract. Do not merge competing service files directly; create one integration branch to reconcile APIs, migration/version types, server movement trust, maps and dependency order.

### Re-evaluated next workorder

1. Implement ShelterService against Research/69 using read-only CanPlace, server-owned placement evaluation/reservation, stable PlacementRequestId and one BuildableKit input transaction. Structure creation must be idempotent; if kit consumption is committed and structure creation definitely fails, create a linked compensation obligation, never an inline rollback. Never compensate while either outcome is uncertain.
2. Continue B3 trust propagation into shelter placement, repair, combat and individual escape.
3. Reconcile the two ResourceService designs with MapResourceDefinitionCompiler, preserving transaction uncertainty and movement trust. Resolve string/integer MapVersion through explicit schema migration.
4. Build the final MatchPlace composition root only after dependencies, item/recipe catalog and map manifests share one canonical contract.
5. Continue B0 outcome/reward/return fault-injection and B2 client journey acceptance in parallel.
6. No RuntimeReady map, production catalog, Studio deployment or production merge is asserted.


## Execution update — B3 ShelterService placement, repair and damage (2026-12-27)

Draft PR [#61](https://github.com/enginejank-arch/Afterlife/pull/61) adds `ShelterService.lua` on child branch `codex/afterlife-shelter-service-f3`, stacked after #60 → #58 → #57 → #54.

The service implements read-only placement validation, slot reservations, source CraftOperationId proof for one BuildableKit, atomic kit consumption, idempotent structure creation, linked compensation after definitive create rejection, server-owned health/revision state, registered-source damage operations, RepairToken transaction/health CAS, repair-token compensation and Pending recovery. It requires explicit server geometry/structure adapters, a production BuildableManifest, structure templates, PrimaryPart/repair-range metadata, ItemCatalog/InventoryRules, and canonical integration with PR #59. Twenty schema/state classifier tests are authored; not registered or executed.

Source review corrections include post-yield damage-ledger race revalidation, mutation locks for same-effect damage and structure repair writes, strict terminal rejected damage IDs, request-ID payload binding, same-map CraftOperation proof, final repair trust/range/LOS revalidation, explicit AlreadyApplied state-write acceptance, and a persistent CompensationRequired state after uncertain repair compensation.

No Luau parser/type tests, Studio, multiplayer, fault injection, actual placement/repair/damage or compensation were run. No Studio deployment or Codex spawn is claimed.

### Re-evaluated next workorder (backward B2 / B0)

1. Inventory and compare client/UI branches against server APIs just authored: interaction request/response, idempotency IDs, Pending/Unavailable polling, inventory revisions, crafting previews, placement reservations, repair/damage state, results, queue cancel/recovery and role/phase gates.
2. Build the smallest end-to-end client journey slice with strict server-generated snapshots and safe status polling; never let UI optimistically claim a committed inventory/structure state.
3. In parallel continue B0 terminal lifecycle acceptance: disconnect during objective/escape, result/reward/return ledger uncertain-write recovery, player departure, server shutdown and rejoin reconciliation.
4. Continue F2 canonical dependency composition only after reconciling the PR #54→#61 stack against PR #59's catalog/compiler/MapVersion and duplicate service files.
5. Do not merge/publish or mark any map RuntimeReady without full evidence.
