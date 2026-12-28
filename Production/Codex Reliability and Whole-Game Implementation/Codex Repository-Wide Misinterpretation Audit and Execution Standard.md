# AFTERLIFE — Codex Repository-Wide Misinterpretation Audit and Execution Standard

**Document ID:** AL-CODEX-RELIABILITY-001  
**Prepared:** 2026-12-27  
**Status:** Research-backed implementation standard and execution contract. It is not evidence of Roblox Studio execution.  
**Game source:** `enginejank-arch/Afterlife`  
**Documentation vault:** `enginejank-arch/obsidian-afterlife`  
**Vault branch:** `production/ruined-season-shop-catalog-expansion`

## 1. Why this document exists

AFTERLIFE is a multi-place, server-authoritative asymmetric survival-horror project with five distinct maps, multiple Threat control modes, durable matchmaking/transfer, profile persistence, match results/rewards/returns, gameplay transactions, monetization, and a full client experience. The repository is not a single isolated code task.

AI coding agents can produce plausible code while misunderstanding project intent, missing dependencies, using incorrect APIs, modifying unrelated files, implementing only a local slice, mishandling tools, or claiming success without execution evidence. These are not solved by a longer prompt alone. Reliability requires repository discovery, explicit ownership, bounded tasks, action controls, durable state, executable acceptance criteria, and independent verification.

Research base:
- OpenAI Codex best practices: goal/context/constraints/done criteria, durable repository instructions, inspect relevant files/tests, smallest complete patch, preserve unrelated changes, run checks, inspect final diff, and report unverified work.
- OpenAI Codex Prompting Guide: ambiguous behavior must be specified as observable behavior and testable outcome; serialize edits to shared files; verify tool arguments and command outputs; preserve state across long tasks; avoid treating a progress update as completion.
- 2026 coding-agent misalignment study of 20,574 real sessions: recurring breakdowns include repository reading, intent interpretation, rule-following, action boundaries, implementation/execution, and reporting. Most visible resolutions still needed explicit developer correction.
- 2026 agent-failure synthesis: tool invocation, planning/constraint satisfaction, long-horizon context degradation, multi-agent coordination, adversarial safety and measurement validity are separate failure clusters; errors compound over long tasks.
- System-level reliability research: the model is only one component; retrieval, execution environment, tool permissions, persistent state, review, observability and recovery determine end-to-end reliability.

This document turns those findings into project-specific controls. It does not claim that any single prompt guarantees defect-free output.

## 2. Critical source-repository discovery — do not skip

### 2.1 Main branch baseline

At this audit, `enginejank-arch/Afterlife` main points to `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`. Its recursive tree contains 222 entries. The source has:
- Server services under `src/server/Services`.
- Waiting Room bootstrap at `src/server/WaitingRoomBootstrap.server.lua`.
- MatchPlace bootstrap at `src/match/MatchPlaceBootstrap.server.lua`.
- Separate `default.project.json` and `match.project.json`.
- No committed `src/client` or `src/shared` source tree on main.
- Only two files under `tests/` in the inspected tree: ReturnArrivalService and ReturnToHubCoordinator tests.
- Prototypes for UI and audio under `prototypes/`; prototypes are not production integration.
- Main README explicitly says this is not a complete or production-ready V1.

Main's README describes a committed server-side foundation, but says the MatchPlace runtime is not fully composed, actual map assets are absent, and several gameplay/client systems remain unimplemented. Main's MapLoader/MatchService baseline recognizes fewer maps than the five-map V1 scope. Do not use main alone as proof of the latest design or branch implementation.

### 2.2 Parallel branch and PR hazard

The GitHub repository currently contains dozens of related feature/Codex branches and 36 open PRs returned by the repository search. All returned PRs were marked draft. Open PRs cover overlapping layers:
- #1, #12, #13: client lobby architecture and implementation.
- #5, #7, #23: Junction shop and storefront.
- #6, #20, #24, #33: map identity/catalog parity.
- #10, #15, #32: durable matchmaking and party continuity.
- #14, #16, #21, #34, #35, #53: five-map runtime, manifests, greybox and readiness.
- #17, #25, #26, #27, #28, #29, #30, #31, #46, #50, #51: MatchPlace composition, gameplay transactions, results/rewards/returns, shutdown, recovery and policy.
- #36, #37, #40, #52: Survivor state, combat, Threat abilities and disconnect behavior.

This is an inventory, not an approval or merge recommendation. PRs may be stacked, superseded, partially overlapping, or dependent on other drafts. Some descriptions explicitly state they are based on other PRs rather than main.

**Mandatory branch rule:** Codex must inspect all open PR metadata, base/head refs, commit SHAs, changed files, dependency statements, review threads and CI status before editing. Build a branch/PR dependency graph. Identify canonical latest implementation for each responsibility. Do not merge all branches, cherry-pick by title, or reimplement modules from main without reviewing relevant PR code. Do not merge a draft PR without owner approval. If two PRs define the same module or contract, compare actual diffs and tests; record one canonical source and explicitly retire/supersede the other.

### 2.3 Repository truth packet — first deliverable

Before feature coding, produce `Codex/SourceTruthPacket.md` with:
1. Exact main SHA, current working branch, clean/dirty state and uncommitted user work.
2. Full branch list and open PR table with head/base SHAs, draft/state, changed files, dependencies, CI and review status.
3. Recursive source tree for main and candidate integration branch.
4. Rojo mappings and resulting expected DataModel tree for each place.
5. Every service's public API, constructor dependencies, state owner, persistence owner and consumers.
6. Every RemoteEvent/RemoteFunction, payload schema, direction and validator.
7. Every DataStore/MemoryStore/MessagingService key/schema, writer and retention policy.
8. All map IDs, versions, manifest schemas, asset/model names and readiness flags.
9. Conflicts between source, vault, PRs, Studio DataModel and owner decisions.
10. A prioritized dependency graph and proposed branch integration order.
11. Exact unknowns/TBDs; no guessed values.
12. Evidence links to file paths, SHAs, PRs, tests and Studio screenshots/logs.

Stop if the current branch is not the intended integration base, the working tree has user changes, a critical dependency is ambiguous, or Studio and Rojo disagree.

## 3. Authority and conflict-resolution hierarchy

Use this order, with explicit reconciliation rather than silent overrides:
1. Latest explicit owner decision in the active conversation.
2. Approved owner decision/decision ledger with a stable decision ID.
3. Canonical current architecture and gameplay contract documents.
4. Current source implementation and its tests, as evidence of what actually runs (not automatic authority over design).
5. Open PRs and feature branches (proposals until reviewed/approved/merged).
6. Research recommendations and prototypes.
7. Codex inference (never a source of new product rules).

When two owner-approved decisions conflict, stop and request resolution. When source conflicts with an approved contract, create a compatibility/migration plan; do not silently change the contract. Research does not approve mechanics, balance values, content, prices or platform setup.

### 3.1 No silent default rule

The following values must not be invented, defaulted to zero/one, or treated as unlimited:
- Match timings, player thresholds, phase deadlines, objective progress, required players.
- Health, damage, status durations, attack ranges, cooldowns, costs, charges, movement speeds, revive windows.
- Resource yields, stack limits, weights, recipes, craft times, shelter limits/health/footprints.
- Spawn positions, map dimensions, interaction distances, LOS tolerance, hazard boundaries.
- Reward formulas, XP/level curve, disconnect/AFK policy, escape/victory policy.
- Asset IDs, animation/audio/VFX IDs, product IDs, pass IDs, prices, creator ownership.
- Place IDs, API settings, DataStore names/versions, retention windows, rate limits.
- Content maturity settings, privacy/retention settings, moderation rules.

Represent unresolved values as explicit `TBD_BLOCKS_<FEATURE>` configuration/manifest validation errors. Never ship a runtime fallback that changes gameplay semantics.

## 4. Failure-mode taxonomy and mandatory countermeasures

| Agent failure / misinterpretation | AFTERLIFE example | Required control |
|---|---|---|
| Incomplete repository reading | Adds second MatchCoordinator or duplicates ProcessReceipt | SourceTruthPacket; search all call sites and writers before editing |
| Context drift / lost decisions | Forgets 5 maps, Threat distinction, or death-loss rules | Stable decision IDs, concise AGENTS.md, links to authoritative specs, per-workstream checkpoint |
| Ambiguous intent | Treats “trade” as menu open, or starts countdown after one confirmation | State machine, event table, acceptance tests and screenshots |
| API hallucination | Calls nonexistent Roblox API or wrong signature | Verify Creator Hub API reference at implementation time; type-check in Studio/luau-analyze |
| Stale branch | Rebuilds feature already in PR branch | PR/branch dependency graph; inspect latest head and diff |
| Wrong file or scope | Edits bootstrap and service concurrently across agents | File ownership locks, one writer per shared file, narrow task scope |
| Partial implementation | Creates module but does not wire it into MatchPlace bootstrap | Composition-root integration test and startup dependency assertions |
| False completion | Says “implemented” after commit only | Evidence levels: authored, static checked, test executed, Studio verified, published verified |
| Race-condition blindness | Two receipts, trades or match departures mutate same profile | Serialized per-user queue, idempotency IDs, fencing, concurrency tests |
| Retry duplication | Retry creates second item/reward/transfer | Stable operation ID + fingerprint + durable tombstone/ledger |
| Failure-path omission | DataStore fails or player disconnects mid-commit | Explicit Pending/Unavailable/RecoveryPending; fault injection at each durable step |
| Client trust | Client supplies damage, objective progress, price or item count | Client sends intent only; server derives identity/context/rules |
| Physics trust | Touched/proximity event treated as proof of hit/interaction | Server range/LOS/state validation; network ownership threat model |
| Streaming assumption | Client assumes all Workspace map parts exist | Streaming-aware re-resolution; server-owned stable IDs and map manifest |
| Stale UI snapshot | Old response overwrites newer trade or objective state | Monotonic revisions, request correlation, reject stale snapshots |
| Multi-agent coordination | Two agents change PlayerDataService or shared contracts | Explicit file ownership, serialized shared edits, integration owner |
| Tool/harness error | Codex uses wrong MCP Studio instance or reports failed command as pass | Persist exact studio_id, inspect output/exit status, bounded calls and explicit errors |
| Measurement error | “Test passed” means require() succeeded | Named test cases, expected assertions, logs and environment metadata |
| Scope creep | Adds new game mechanics to resolve ambiguity | Implement only approved contracts; propose optional ideas separately |
| Destructive cleanup | Rewrites Studio tree or deletes user assets | No broad deletes; inventory and diff first; owner approval for destructive edits |

## 5. Roblox-specific implementation truths agents commonly mishandle

### 5.1 Server/client boundary
- Assume every client argument is manipulated.
- The server owns role, roster, match phase, health, damage, death, objective state, inventory, resources, crafting, shelter placement, escape, rewards, prices, grants and trade outcomes.
- Validate type, structure, lengths, finite numeric bounds, enum membership, actor identity, role, state, phase, map version, distance, line of sight, cooldown, resources, rate and idempotency.
- Client Instance references, ProximityPrompt.Triggered, Touched and client-reported position are not proof of a valid action.
- Use server-gated relay for client-to-client effects. Do not turn the server into a blind remote relay.
- Never expose arbitrary Instance paths, require paths, DataStore keys, profile payloads or server secrets through remotes.

### 5.2 Remote protocol
- RemoteEvents are asynchronous one-way messages; RemoteFunctions yield for responses. Avoid using yielding remote calls as durable transaction completion.
- Define versioned schemas and structured status: Accepted, Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable.
- Every mutating request has RequestId/OperationId and a stable fingerprint where applicable.
- Pending/Unavailable retries reuse the same operation identity; do not create a new semantic action.
- Snapshots carry MatchId, MapId, MapVersion, domain revision and safe payload. Reject stale revisions.
- Subscribe to notifications before requesting the initial snapshot; reconcile gaps with a fresh snapshot.
- Rate-limit on the server. Client cooldowns are UX only.
- Use UnreliableRemoteEvent only for replaceable, non-critical high-frequency presentation data; never for purchases, combat outcomes, objective commits, inventory, results or transfers.

### 5.3 DataStore and durable state
- DataStore calls are network operations and can fail. Use bounded retries, pcall, backoff and explicit failure states.
- UpdateAsync callback must not yield. It may be invoked more than once; callback must be deterministic and side-effect free.
- UpdateAsync serializes a single key; it does not make multiple player profile keys one atomic transaction.
- Session lock must be fenced by a unique lease token/generation, not only JobId. Every mutation checks the current lease inside the durable update.
- One ordered writer queue per profile; drain safely on departure and shutdown. Never clear pending queues when writes are unresolved.
- Persist receipts/rewards/operations with idempotency keys and bounded ledgers/retention.
- Separate production and test experiences/DataStores. Studio API access must never point casually at live player data.
- Use DataStore for durable state; MemoryStore for ephemeral cross-server queues/leases where appropriate; MessagingService for notifications, not durable truth.
- Profile load, migration, lease acquire, heartbeat, mutation, release and shutdown are distinct states with retry/recovery rules.

### 5.4 Teleport and cross-server
- TeleportAsync is server-only; use ReservedServerId/TeleportOptions according to the approved architecture.
- TeleportData is untrusted and is not proof of admission. MatchPlace verifies durable backend records, expected place/game/server identity and roster correlation.
- Model partial arrival, duplicate arrival, missing players, late players, timeout, retry, server restart and return failure.
- A successful TeleportAsync call does not mean all players arrived or were admitted.
- Cross-server queue/party identity and reserved server routing need durable records and correlation IDs.

### 5.5 Physics and interactions
- Network-owned unanchored assemblies can be client manipulated; Touched can be spoofed or suppressed.
- Critical objective/hit checks use server-owned state, distance, LOS, target identity, action timing and rate limits.
- If movable physics objects affect objectives/shelters/hazards, define network ownership, bounds, server reconciliation and failure behavior.
- Do not let client placement transform become final shelter placement; server validates region, footprint, collisions, protected volumes and resources.

### 5.6 Instance streaming and world references
- Workspace descendants may stream in/out on clients; client scripts must not assume the entire map is present.
- Server-side gameplay uses authoritative map instances and stable manifest IDs.
- ReplicatedStorage is not a map asset depot; keep it lean and public-only.
- Avoid long-lived client references to streamed instances without re-resolution and lifecycle cleanup.
- Every objective/resource/shelter/extraction/hazard has stable IDs and a MapVersion.

### 5.7 Animation
- Server creates Animator; replication differs for player characters and NPC/non-player rigs.
- AnimationTrack markers are presentation cues, never authoritative hit/damage/objective timing.
- Use state/priority/blend/interruption matrix. Disconnect marker/event connections on stop, replacement, death, respawn and controller destroy.
- Verify rig hierarchy, animation ownership/permissions, asset IDs, avatar scale, replication, latency and low FPS.

### 5.8 Luau and lifecycle
- Preserve `--!strict`; use explicit exported types/contracts and narrow `any` to boundary adapters.
- Avoid hidden yielding in constructors, UpdateAsync callbacks, locks and state transitions.
- Define who creates/destroys every connection, task, Instance, BindableEvent, remote and service.
- One owner for BindToClose per place. Startup is ordered; failure unwinds started services in reverse order.
- Avoid unbounded task.spawn loops, unbounded tables, unbounded retry, and per-frame remote chatter.
- Avoid requiring modules with side effects during discovery or validation.
- Validate all dependencies and configuration before enabling player actions.

## 6. Canonical game-wide system ownership

Codex must preserve one authoritative owner for each state domain. If the candidate PR architecture changes names, produce an API mapping before implementation.

| Domain | Canonical owner / service responsibility | Other modules must not do |
|---|---|---|
| Lobby constraints | LobbyPolicy | Re-implement host/capacity rules |
| Lobby lifecycle | LobbyService | Directly mutate lobby membership |
| Map vote | MapVoteService | Choose winner client-side |
| Match launch | MatchCoordinator | Start teleport outside coordinator |
| Durable match transfer | MatchBackend / canonical MatchRecordRepository after approved migration | Treat TeleportData as admission |
| Queue/party | approved queue + party coordinator | Split party or admit duplicate members |
| Match arrival | MatchArrivalService | Admit by client claim |
| Profile | PlayerDataService + ProfileSessionService | Write profile table directly |
| Role fairness | RoleHistoryStore + RoleService | Assign role from client or local random |
| Match phases | MatchService / canonical match runtime owner | Independent phase timers |
| Survivor state | SurvivorStateService | Infer death/escape from UI or character removal |
| Combat/effects | CombatService + versioned EffectCatalog | Client-calculated damage |
| Threat abilities | ThreatService + ThreatAbilityCatalog | Per-map scripts mutating match state independently |
| Map/hazards | MapLoader + MapManifestCompiler + MapHazardService | Treat missing assets as optional silently |
| Objectives | ObjectiveService + TrustedInteractionAdapter | Client progress amount or generic proximity |
| Resources | ResourceService | Grant on client pickup |
| Inventory | InventoryService + PlayerDataService | Independent inventory cache as truth |
| Crafting | CraftingService | Consume ingredients in client |
| Shelter | ShelterService | Trust client placement/repair |
| Escape | EscapeCoordinator + SurvivorStateService | One team flag means every survivor escaped |
| Result | immutable MatchResultsService/Repository | Recalculate a different result on retry |
| Reward | RewardService + RewardPolicy + durable per-player grant ledger | Grant directly from result UI |
| Return | ReturnToHubCoordinator + ReturnArrivalService | Assume teleport = return complete |
| Monetization | single MonetizationService ProcessReceipt owner + server catalog | Grant from PromptProductPurchaseFinished/client event |
| Copy trade/gift | InventoryService + TradePolicyService + TradeService + durable transfer journal | Two independent profile writes treated as atomic |
| UI state | client SnapshotStore/controllers | Claim server outcome before acknowledgement |
| Asset presentation | registries/controllers | Let animation/VFX markers grant gameplay outcomes |
| Analytics | event dictionary/telemetry adapter | Log sensitive data or use client events as truth |
| Shutdown | single ShutdownCoordinator per place | Multiple BindToClose owners or false-success cleanup |

## 7. Whole-game implementation coverage map

This section is the required coverage checklist for Codex. Each area needs source modules, integration, remote contracts (if any), UI, asset dependencies, tests and evidence. A written module alone is not completion.

### A. Repository/tooling foundation
- Reconcile all open PRs and feature branches; choose one integration base and record why.
- Inspect `default.project.json`, `match.project.json`, Rojo version/config, Studio hierarchy, package dependencies, test framework and lint/typecheck tools.
- Confirm one source-of-truth per script, UI screen, map model, asset registry and manifest.
- Add project-level `AGENTS.md` only after the source truth packet; keep it concise, durable and linked to this vault standard.
- Create task-specific Codex prompts with Goal, Context, Constraints, Done When, allowed files, forbidden changes and rollback plan.

### B. Waiting Room / lobby / parties
- Lobby creation/join/leave, privacy, host transfer, roster, ready state, invite lifecycle, map vote, map selection, start lock, party/group identity and requeue.
- Server validates capacity, ownership, membership, duplicate requests, invite expiry and profile readiness.
- UI: lobby browser, create/join, roster, ready, map vote, host controls, invite notification, leave confirmation, queue status and recovery.
- Test simultaneous join/leave, host departure, stale vote, duplicate invite, late notification, reconnect, full lobby and start/leave race.
- Do not assume old 8/10/12 values are approved forever; read current approved config and owner decisions.

### C. Matchmaking / launch / transfer / arrival
- Queue admission and removal, party atomicity, match assembly, launch claim, reserved server allocation, teleport attempt correlation, partial arrival, retries, missing-player policy, pre-start abort and recovery.
- MatchPlace validates durable records, expected PlaceId/GameId/PrivateServerId, roster, launch attempt and admission status.
- UI distinguishes Queueing, MatchFound, Launching, TeleportPending, Joining, ProfileLoading, MapLoading, RuntimeReady, Rejected and Reconnecting.
- Test duplicate worker, lease expiry, queue item replay, partial teleport, one player missing, server restart and stale reserved server.

### D. Match composition / phase lifecycle
- Composition root constructs dependencies in declared order, waits for admission and profiles, loads map/manifest, assigns roles, initializes state, wires event adapters, starts phase clock, resolves outcome, finalizes result, delivers obligations and returns players.
- Reverse-order cleanup and one shutdown owner.
- Explicit transition graph: Lobby/Admission -> Preparation -> Active -> Escalation -> FinalObjective -> Results -> Returning -> Closed (or approved canonical equivalent). Never mix competing phase vocabularies.
- Define who owns timers, pause conditions, roster mutations and terminal result freeze.
- Test missing dependency, map load failure, late arrival, player removal during every startup step, repeated Start/Stop, shutdown during each phase.

### E. Role assignment / fairness / Threat selection
- One Threat and remaining Survivors only if this remains the approved policy for every supported lobby size.
- RoleHistoryStore atomic fairness and per-MatchId idempotency.
- Handle Threat disconnect before start, during match, rejoin, policy retry and AI fallback only if owner-approved.
- Role reveal is private; client never assigns role or reveals hidden role data to unauthorized players.
- Test concurrent matches for same player, duplicate role assignment, missing assignment and reconnect.

### F. Five-map registry and manifest pipeline
Canonical V1 roster:
1. `HollowForest` — Warden (embodied monster controller).
2. `RookeryFairgrounds` — Bellman (embodied monster controller).
3. `AshglassFoundry` — Breaker (embodied monster controller).
4. `ForgottenValley` — Tempest (environmental controller).
5. `CinderlineRidge` — Wildfire (environmental controller).

Map identity, Threat identity, Pillar and ControllerMode must match exactly across lobby catalog, MapCatalog, MapManifestCatalog, compiler output, MatchService and map model. No alias or legacy enum without an explicit migration.
- Manifest includes MapId, MapVersion, threat, pillar/controller mode, regions, spawn points, objectives/dependency DAG, interactions, resource nodes, recipes, shelter zones, hazards, ability definitions, extraction markers, protected volumes, audio/lighting/VFX metadata, asset references and runtime readiness.
- Compiler validates unique stable IDs, dense arrays, enum parity, references, graph acyclicity, required folders/instances, safe geometry, protected escape corridors, required assets and schema version.
- Runtime readiness requires all five canonical maps for the approved V1 release gate; no “one ready map means ready” shortcut.
- Each map gets a separate authored model, manifest, objective/interaction test suite, navigation/collision pass, performance budget, lighting/audio pass and screenshots.
- Missing or stale asset is a readiness failure, not a silent fallback to origin/default map.

Map-specific content contracts:
- Hollow Forest / Warden: physical trace-reading predator; no omniscience/teleportation. Forest, facility and extraction regions; objective route and counters must be readable.
- Rookery Fairgrounds / Bellman: deliberate misdirection with a signature tolling prop; no clown/jester shorthand or arbitrary teleport. Audio/visual cues must be learnable and counterable.
- Ashglass Foundry / Breaker: heavy physical hunter with readable windups, collision and recovery; not a walking furnace/robot. Geometry supports counterplay and accessible routes.
- Forgotten Valley / Tempest: pressure front, bounded flood/current, localized grid interruption and structural stress; high ground and evacuation routes remain viable.
- Cinderline Ridge / Wildfire: wind shifts, bounded fuel region, warned ignition, readable perimeter, directional smoke and firebreak/evacuation routes.
- Environmental controllers are not humanoid character skins. Do not apply character rig, humanoid health or character death assumptions to Tempest/Wildfire.

### G. Objectives / interactions / escape
- ObjectiveService owns objective DAG and progress state; TrustedInteractionAdapter resolves stable InteractionId to server-owned instance and derives progress amount.
- Validate match/map version, roster, alive state, role, phase, objective state, distance, LOS, action duration, cooldown, item/resource costs, required player count and idempotency.
- Explicit dependent-objective behavior on failure; no downstream Locked forever without a defined alternate/failure path.
- Optional objectives never gate required escape.
- Final extraction readiness is team/map state; each survivor's escape is an individual server-recorded transition.
- Test duplicate interaction, progress spam, target swapped, object streamed out, player dead/disconnected, phase changed mid-interaction, resource consumed but objective write failed, and all alternate paths.

### H. Survivor state / combat / effects / revive
- SurvivorStateService owns participant state (e.g. Active, Downed, Revived, Escaped, Eliminated, Disconnected, ReconnectPending) with approved transition graph.
- CombatService accepts server-authorized effect envelopes resolved through versioned EffectCatalog. Client never supplies Damage/Amount/Duration/SourceRole as authority.
- Threat hit windows are server-owned; animations only show anticipation/impact/recovery.
- Define target eligibility, range, LOS, cooldown, invulnerability, stacking, refresh, cleanse, damage-over-time, death and attribution.
- Revive only if approved; define rescuer eligibility, target state, distance, duration, interruption, resource cost, safe state, duplicate request and disconnect.
- Physics-based attacks require network ownership threat model and server validation.
- Test latency, simultaneous hits, attack interruption, duplicate effects, dead target, stale phase, revived then eliminated, and disconnect during revive.

### I. Threat abilities and disaster controller
- ThreatAbilityCatalog is immutable/versioned; ThreatService owns authorization, costs, cooldown, charges, target resolution, phase gating, telegraphs and effects.
- Every ability spec contains ID/version, controller/map compatibility, input, targeting, preconditions, cost, cooldown, windup, active duration, recovery, server effect, counterplay, telegraph, cancellation, stacking, UI/audio/VFX and telemetry.
- Embodied Threats (Warden/Bellman/Breaker) use validated character movement/attacks and rig-specific animations.
- Environmental Threats (Tempest/Wildfire) use MapHazardService, bounded region/volume/time state and controller UI; they are not invisible damage scripts.
- No ability may permanently seal every route, silently erase progress, hit without warning or bypass the objective graph.
- Test cooldown race, double activation, invalid target, map mismatch, phase change, disconnect, overlapping hazards, counterplay and low-graphics telegraph readability.

### J. Resource / inventory / crafting / shelter
- ResourceService owns nodes, region, depletion, yields, respawn policy, capacity/weight and immutable collection transactions.
- InventoryService owns slots, stack counts, equipment, item state and match-local versus persistent separation.
- CraftingService owns recipes, station/range/phase checks, ingredient reservation, craft duration/interruption and atomic commit/rollback.
- ShelterService owns legal zones, footprint, collision, protected volumes, placement, ownership, health, repair, damage, destruction and cleanup.
- Use exact transaction tuple: MatchId + MapVersion + UserId + OperationId + target/recipe/item ID + revision + fingerprint.
- No client-supplied yield, ingredient balance, placement transform or successful craft result.
- Paid cosmetics never provide required objective power, resource yield or gameplay advantage.
- Test concurrent pickup, craft with same ingredients, interrupted craft, shelter overlap, protected corridor block, destroyed station, player leaves mid-commit and map unload.

### K. Match results / rewards / progression / return
- Freeze immutable Result once; include MatchId, roster, per-player role/outcome, map/version, objective/escape outcomes, disconnect policy version, result fingerprint and timestamps.
- ResultBuilder/Validator validate schema and consistency; same MatchId cannot finalize a different result on retry.
- RewardPlan is immutable/versioned and per-player GrantId ledger makes delivery idempotent.
- Reward UI reads durable plan and delivery state; it never grants.
- Return ledger tracks each player's return independently; teleport success is not arrival success.
- Define requeue continuity and party identity only through approved policy.
- Test result finalization crash, reward applied but response lost, duplicate grant, player disconnected before delivery, return partial failure, stale return attempt and retry after server restart.

### L. Monetization / repeatable cosmetic copies / gifting / trading / death-loss
- Use current owner-approved SKU crosswalk, but verify each ID, actual Creator Hub product type, ownership and grant before activation.
- Developer Product receipts are repeatable; each distinct PurchaseId grants one copy, same PurchaseId grants once.
- Never grant from client purchase-finished event.
- Inventory uses stack quantities and durable receipt tombstones.
- Death-loss consumes only the exact equipped/match-reserved Survivor outfit or embodied Threat cosmetic after immutable authoritative death result; disconnect/unknown outcome is RecoveryPending, not death. Emotes and banners persist.
- Tempest/Wildfire environmental cosmetics need a separately approved controller/outcome rule; never invent a humanoid death mapping.
- Gift/trade uses platform policy eligibility for both users, friendship/scope restrictions, current price-level checks where applicable, and durable transfer journal. A two-key DataStore transfer is not atomic.
- Recipient invitation is passive; Later keeps it pending; accepting from toast or later pending list opens session.
- Trade countdown begins only after both confirm identical offer revision/fingerprint; server owns 5-second deadline; any edit/cancel/disconnect invalidates it.
- If transfer saga recovery cannot prove full commit or full abort, keep trading disabled.
- Keep CommerceEnabled false and active catalog empty until product IDs/types/grants/assets and owner approval gates pass.

### M. Client UI / HUD / navigation / input
- One client composition root, ScreenRouter, SnapshotStore, IntentGateway, InputRouter and controller lifecycle.
- One source-of-truth per screen: either Studio-authored or code-generated; no duplicate generated and hand-built screen.
- Every async screen has Loading, Ready, Empty, Pending, Disabled, Denied, Failed, Reconnecting and Recovery states as applicable.
- Revision fence every snapshot. Old responses never overwrite newer state.
- UI never reports purchase, equip, objective completion, escape, reward or trade success before authoritative acknowledgement.
- Logical actions map to keyboard/mouse, gamepad and touch; no hover-only required controls.
- Safe area, text scale, focus order, reduced motion, contrast, captions, visual equivalents for critical audio and touch target sizes.
- HUD prioritizes immediate danger/action, objective, phase/time, role, then optional status; do not leak hidden information.
- Trade invites are non-modal and do not steal movement/camera/focus; Exchange is optional.
- Match UI suppresses shop/trade interactions during active match.
- Test phone portrait/landscape, tablet, desktop, gamepad, keyboard/mouse, text scale, long labels, empty states, network loss and reconnect.

### N. Camera / animation / audio / VFX
- CameraController owns mode, sensitivity, shoulder/first-person rules, occlusion, death/results transition and accessibility shake.
- AnimationController uses approved rig/asset registry, priority/interruption matrix and replication policy. Marker callbacks are presentation-only.
- AudioController uses SoundscapeManifest, mix groups, spatial attenuation, occlusion, threat proximity cue policy, variation pools, silence policy and accessibility mix.
- VFX uses server-approved event IDs but local presentation where safe; budget emitters, particles, lights, post effects and replication.
- No copyrighted/unlicensed asset, unverified asset ID or asset upload claim. Registry remains Draft until published/permission checked.
- Ensure low-effects mode preserves gameplay telegraphs; captions/visual cues cover critical audio.
- Test low FPS, mobile thermal budget, streaming, respawn, animation interruption, audio device changes and repeated sound spam.

### O. Analytics / moderation / privacy / live operations
- Use Research/93 event dictionary; stable event IDs, schema version, server-authored facts and sampling/privacy policy.
- Track funnel, queue, join/arrival, match completion, objective abandonment, escape, disconnect, reward delivery, shop conversion, trade, errors and performance.
- Do not send sensitive identifiers, chat content or raw personal data to analytics unless approved and necessary.
- Feature flags/kill switches for matchmaking, map, ability, shop, trade, purchases, crafting, shelter and rewards.
- Incident runbook: severity, player impact, rollback/disable action, data repair, owner notification, evidence retention and postmortem.
- Verify Roblox content maturity, violence/horror descriptions, privacy, chat/voice assumptions and user protection before publishing.
- No moderation bypass, exploit instruction or unsupported claim about platform policy.

## 8. Five-map completeness matrix

Each map must have the same implementation package:
1. Stable MapId + MapVersion + runtime-ready manifest.
2. Authored world model, region anchors, collision/navigation and spawn sets.
3. Required objective DAG + optional branches + failure/alternate path behavior.
4. Trusted interaction registry and server-side adapters.
5. Resource node registry and region balance.
6. Recipe/station definitions and item catalog.
7. Shelter zones/footprints/protected volumes.
8. Threat/controller ability catalog + telegraphs + counterplay.
9. Individual escape marker/validation and protected routes.
10. Lighting/weather/hazard state and map soundscape.
11. Animation/VFX/audio registry with real asset IDs.
12. Client map UI, objective board, warning cues and accessibility equivalents.
13. Performance budgets, streaming rules and device validation.
14. Automated manifest/graph/transaction tests and evidence screenshots.

No map is “done” because a greybox model exists or manifest compiles. Runtime readiness includes gameplay, assets, interaction, counterplay, performance, client readability and all required tests.

## 9. Codex work protocol — mandatory for every task

### 9.1 Task packet
Each task prompt must include:
- Goal: one observable outcome.
- Context: exact authoritative docs/files/PRs and SHAs.
- Constraints: invariants and forbidden changes.
- Allowed files: explicit paths.
- Dependencies: upstream services/policies/assets.
- Done when: executable checks and evidence.
- Rollback: how to revert without damaging user work.

### 9.2 Explore before edit
1. Confirm repo, branch, working tree and Studio instance ID.
2. Read AGENTS.md and authoritative vault docs.
3. Search definitions, call sites, remotes, data writers and tests.
4. Inspect PR branches and current diffs for related implementation.
5. Draw the smallest dependency slice.
6. State assumptions and unresolved questions; stop on behavior-changing ambiguity.

### 9.3 Edit safely
- One agent owns each shared file at a time.
- Parallelize only independent modules with explicit file ownership and interface contract.
- Do not parallel-edit PlayerDataService, shared types, remote registry, bootstrap, map catalog or manifest compiler.
- Make the smallest complete patch; do not reformat or rewrite unrelated files.
- Never delete, replace or mass-move Studio instances without an inventory, diff and owner authorization.
- After each bounded task: inspect diff, type/lint, run focused tests, then integration test.
- Keep commits small and descriptive; record exact SHA and changed paths.

### 9.4 Verify honestly
Use evidence levels:
- **Specified:** written contract only.
- **Authored:** source changed/committed.
- **Static checked:** source and mappings inspected; no runtime claim.
- **Automated tested:** named tests ran with output and exit code.
- **Studio verified:** exact Studio place/session tested; screenshots and server/client logs captured.
- **Published verified:** published environment and live configuration verified.

Never promote a lower evidence level to a higher one. A successful MCP call, commit, require() or screenshot is not proof of gameplay correctness.

### 9.5 Stop conditions
Stop and report, do not guess, if:
- Main branch/PR dependency is unclear.
- User changes or uncommitted files would be overwritten.
- Studio instance/PlaceId is ambiguous.
- A policy or numeric value is TBD.
- A Roblox API cannot be verified.
- DataStore result is uncertain.
- A migration is not reversible/rehearsed.
- A transfer cannot prove commit/abort.
- A module exists but bootstrap ownership is unclear.
- A test fails or required test infrastructure is unavailable.
- The only way forward is to weaken an invariant.

## 10. Testing and verification policy conflict

The current main README and prior project audit state that no automated test suite/test-first workflow was to be added under an earlier project directive; the main tree currently has only two test files. Newer open PRs and research documents include additional automated parity and integration test plans. This is a project-level instruction conflict.

Codex must not silently choose. Before adding or expanding the automated test framework, surface the conflict and ask the owner to approve the updated testing policy. Until resolved, Codex may author test specifications and static verification plans but must not claim unexecuted tests pass. Human playtesting remains blocked until the approved V1 readiness gates are met and the owner explicitly authorizes playtesting.

## 11. Release gates and no-false-green policy

- G0 Source/branch/Studio truth packet complete.
- G1 Owner decisions and policies approved; TBD values block dependent code.
- G2 Server domain services implemented and composition-root integrated.
- G3 Client/shared/UI/input/camera/audio/animation implemented and integrated.
- G4 All five maps, manifests, models, objective graphs, interactions and assets pass readiness.
- G5 Persistence, profile leases, transfers, immutable results, rewards and return recovery verified.
- G6 Security, rate limits, privacy, content maturity and operations pass.
- G7 Monetization IDs/types/grants/prices verified and separately approved.
- G8 Performance, accessibility and device validation pass.
- G9 Independent code review, failure injection, rollback and owner sign-off.
- G10 Human playtest only after all prior gates and explicit owner authorization.

No release gate can be marked complete based only on a document, code generation, PR creation, successful commit or agent self-report.

## 12. Research and primary references

### OpenAI / coding-agent reliability
- OpenAI, Codex best practices: https://learn.chatgpt.com/guides/best-practices
- OpenAI, Codex Prompting Guide: https://developers.openai.com/cookbook/examples/codex/codex_prompting_guide
- Tang et al., *How Coding Agents Fail Their Users: A Large-Scale Analysis of Developer-Agent Misalignment in 20,574 Real-World Sessions* (2026): https://arxiv.org/abs/2605.29442
- Albayaydh et al., *Beyond the Leaderboard: A Synthesis of Tool-Use, Planning, and Reasoning Failures in LLM Agents* (2026): https://arxiv.org/abs/2607.05775
- Jarmak, *Engineering Reliable Coding Agents: Evaluating and Operating the System Around the Model* (2026): https://arxiv.org/abs/2608.13867
- Ge and Assis, *ClayBuddy: A Framework, Evaluation, & Mitigation of Coding Agent Failures* (2026): https://arxiv.org/abs/2606.19380

### Roblox primary engineering documentation
- Security and cheat mitigation: https://create.roblox.com/docs/scripting/security/security-tactics
- Securing client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Remote events and callbacks: https://create.roblox.com/docs/scripting/events/remote
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores
- Memory stores: https://create.roblox.com/docs/cloud-services/memory-stores
- Teleport between places: https://create.roblox.com/docs/projects/teleport
- TeleportService API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
- Instance streaming: https://create.roblox.com/docs/workspace/streaming
- Network ownership: https://create.roblox.com/docs/physics/network-ownership
- Animator API: https://create.roblox.com/docs/reference/engine/classes/Animator
- Performance optimization: https://create.roblox.com/docs/performance-optimization/improve

## 13. AFTERLIFE vault cross-reference map

Read the relevant documents, not just this master standard:
- Research/33 — Roblox Engineering, Animation, UI, Audio and Gameplay Field Guide.
- Research/34 — Project Audit and Current Decision Backlog.
- Research/35 — Client Architecture, UI and HUD Production Bible.
- Research/36 — Animation, Audio and VFX Production Bible.
- Research/37 — Gameplay Mechanics and System Contracts.
- Research/38 — Code Audit Risk Register and Verification Plan.
- Research/48 — V1 Completion Architecture, Monetization and Release Gates.
- Research/49 — Cross-Repository Static Readiness.
- Research/50–55 — MatchPlace composition, durable rewards, profile leases, transfer and recovery.
- Research/56–58 — Objective adapters, resource/crafting/shelter and Threat ability design.
- Research/59–72 — Results, survivor state, combat, client, monetization and exact transaction contracts.
- Research/83–90 — Current source audits, persistence, transfer, return, transaction and Threat integration.
- Research/91 — Existing Forgotten Valley and Hollow Forest map manifest drafts.
- Research/92 — Client UI and Match remote protocol.
- Research/93 — Analytics, privacy, feature flags and incident runbook.
- Research/95 — Screen-by-screen UX dependencies and assets.
- Research/97 — Content maturity, horror safety and player protection.
- Research/98 — V1 map encounter beats and Threat counterplay.
- Research/99 — Ordered V1 readiness gates.
- Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint — Copy Economy Trading and UI.
- Production/Ruined Season Shop Catalog Expansion/Codex Handoff — Roblox Monetization SKU Integration.

This master document governs Codex process reliability and whole-game coverage. The individual research/specification documents govern domain detail. If an item is not approved or source-verified, it remains a blocker—not a Codex invention.

### Current GitHub branch/PR snapshot
See [[Production/Codex Reliability and Whole-Game Implementation/GitHub Source and Open PR Reconciliation Snapshot 2026-12-27]] for the exact main SHA, 36 open draft PR inventory, overlap clusters and branch integration procedure. Refresh this snapshot before Codex starts; it is time-bound.

## 14. Second-pass platform and Codex context corrections

The detailed primary-source delta is maintained in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]]. Key corrections now required in every relevant workstream:

- Receipt handling supports both legacy ProcessReceipt and newer BindReceiptHandler. They have different return enums; filtered bound handlers take precedence over catch-all handlers and may fall through to ProcessReceipt. Choose one documented grant owner per ProductId; do not accidentally double-register.
- ProcessReceipt has no simple timed retry guarantee, pending callbacks are non-deterministically ordered, and a receipt may be processed on two servers concurrently. The PurchaseId grant and tombstone must be fenced/idempotent; writes for a user must preserve order.
- DataStore throttling queues cap at 30 pending requests; a queue overflow can drop requests. A per-key entry is limited to 4 MiB, UpdateAsync consumes read and write budgets, and a failed response can hide a committed backend write. Retain operation fingerprints and bounded ordered retries.
- MemoryStore and MessagingService are ephemeral/best-effort coordination surfaces, never durable ownership or recovery authorities.
- ProximityPrompt, ClickDetector, Touched and client-owned physics are untrusted signals. Validate server position, LOS, state, target, duration, cooldown and physics outcome.
- Player-to-player conversation under 60 seconds must use TextChatService. Keep trading on fixed status/actions and do not add custom rapid free-text chat.
- Roblox permits multiple BindToClose registrations but invokes them in parallel under a 30-second shutdown ceiling. One Afterlife ShutdownCoordinator remains a project-level ordering requirement.
- Studio MCP search tools are bounded (script_search up to 10; script_grep up to 50); treat capped results as incomplete. save_place does not publish; studio_id can change after close/reopen.
- Apply progressive disclosure. The whole-game source audit is broad, but ordinary tasks load only the domain contracts they touch. The updated start prompts and [[Production/Codex Reliability and Whole-Game Implementation/AGENTS.md Starter Draft — AFTERLIFE]] are the concise router; this 46 KB standard is reference material, not a mandatory context dump for every edit.

## 15. Additional replication, cache and script-context controls

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] for source references and exact test details.

- PolicyService GetPolicyInfoForPlayerAsync can query a non-local player only from the server. The trade coordinator must retrieve and validate both participants' IsPaidItemTradingAllowed results server-side; client data is not authoritative.
- Roblox GetAsync has a default four-second local cache. An immediate verification read can be stale; use the committed mutation result/ledger and, only when needed, DataStoreGetOptions.UseCache=false for a fresh read.
- Roblox does not guarantee property/attribute updates are replicated in the same order as RemoteEvents. Carry domain revisions and safe snapshots in protocol messages; clients reconcile by revision, not by assumptions about replication order.
- Inspect Script/LocalScript/ModuleScript type, DataModel location and Script.RunContext before moving or creating scripts. Run Luau in the intended Edit, Server or Client context.

## 16. Smoothness and future communication release controls

The new performance and future policy details are maintained in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §16. For whole-game UI, map, animation/audio and effects work:
- Judge smoothness by consistent frame times and profiler evidence, not a single average FPS screenshot. Use MicroProfiler and Script Profiler in Client and Server contexts.
- Preload only boot-critical and selected starting-area assets; never PreloadAsync the whole Workspace/all five maps. Use stream/on-demand for distant/optional assets and a bounded loading fallback.
- Prioritize first-60-second asset delivery. Defer noncritical friend/shop/social enrichment until the lobby is responsive, without weakening required profile/policy checks.
- Stress-test AutomaticSize, layout constraints, large text and empty/maximum UI states across phone, tablet, desktop and gamepad.
- World pings remain non-chat. Any preset phrases must be reviewed against Roblox Quick Words requirements; any genuine player conversation uses TextChatService/platform-integrated chat. Re-check May 2027 requirements before release.

## 17. Third-pass cross-place, queue and animation engine controls

Detailed source and regression cases: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17.

- TeleportInitFailed fires once per failed player in a group and includes a retry-ready fifth TeleportOptions argument. Separate synchronous TeleportAsync pcall errors from asynchronous failures; correlate exact per-player attempt identity and preserve the retry route.
- Retry only definitively failed players with no ArrivalVerified fact. Preserve MatchId, TransferId and ReservedServerId; assign a new PlayerTransferAttemptId. Never relaunch the entire group because one member failed.
- TeleportData is client-visible and unencrypted. It carries non-secret hints only; durable MatchRecord/TransferRecord authorizes destination admission.
- Distinguish ReservedServerId, PrivateServerId, JobId, ReservedServerAccessCode and VipServerId. Studio Test/Team Test do not reproduce all production reserved-server identity values.
- If MemoryStoreQueue is used for matchmaking, read is an invisibility lease, not deletion. Items may reappear after timeout or disappear on expiry. Process by QueueEntryId + QueueGeneration, reconcile the canonical queue record and make duplicate workers harmless.
- Animator must be server-created and replicated. Non-player Threat rigs require server-started tracks. LoadAnimation always creates a new track; cache/reuse or use GetTrackByAnimationId. Load after Animator is in Workspace. Markers are presentation-only.
- Workspace streaming settings are inspected/configured in Studio, not Luau. Atomic only guarantees initial descendant arrival; dynamic later-added descendants need explicit handling. Test PauseOutsideLoadedArea/GameplayPaused with actual map traversal and UI.

## 18. Fourth-pass asset rights, permission and geometry controls

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19 and [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]].

- An asset brief, source file, imported instance, uploaded Roblox asset ID, moderation approval, experience permission, runtime load and production release are separate states.
- Record asset owner/group, source creator, rights/provenance, exact asset type, privacy/access mode, moderation state, dependent asset IDs and target UniverseId permission evidence.
- Asset Privacy applies only to creation defaults for newly created Images/Decals/Meshes; Audio, Animations, Models, MeshParts, Packages and Videos have separate permission workflows. It is not retroactive.
- Restricted dependencies must be granted to the actual game/universe to load at runtime; collaborator Studio insertion rights are not sufficient.
- A Restricted asset game grant is permanent and cannot be revoked. Test in an isolated development UniverseId and gate production access behind owner approval.
- Inspect all Creator Store model scripts and dependencies before insertion. Disable unreviewed scripts; reject unauthorized Restricted third-party dependencies.
- MeshPart.MeshId is not script-writable. Use imported Studio MeshParts or documented AssetService creation/ApplyMesh APIs with failure fallback.
- Render mesh and collision proxy are separate. CollisionFidelity Precise is not a 1:1 visual match and has highest cost; test custom proxies and actual traversal, not only appearance.
- Verify far LOD maintains map landmarks, Threat silhouettes and hazard warnings. No critical cue may vanish at automatic LOD transitions.
- Every missing/denied asset has a safe fallback and must never block match readiness.

## 19. Asset rights, permission closure and mesh geometry controls

The detailed platform research and release tests are in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19. Apply these controls to map geometry, rigs, animations, audio, UI images, models, VFX and cosmetics:

- Asset lifecycle is not one boolean. Separate authored source, imported Roblox asset, uploaded ID, moderation, ownership/rights, asset privacy, game permission, runtime load, integrated and released.
- Asset Privacy changes defaults only for newly created Images/Decals/Meshes. It is not retroactive and does not configure Audio, Animations, Models, MeshParts, Packages or Videos; those have their own permission workflows.
- A Restricted asset needs explicit permission for the target experience before it loads. Contributor Studio insertion access is not a game permission. Record asset owner, source/rights, exact asset type, all child dependency IDs, moderation state, permission mode and target UniverseId.
- A game-level permission grant for a Restricted asset is permanent and cannot be revoked. Never grant production UniverseId during exploratory testing; validate in isolated development universe and require separate owner approval for production grant.
- Audit full dependency closure: mesh + texture/PBR images + decals + package children + animation rig assets + audio assets. A root model permission does not prove child dependencies load.
- Inspect all Creator Store embedded scripts; disable any unreviewed script and reject unauthorized Restricted third-party dependencies.
- MeshPart.MeshId is not script-writable. Use imported Studio MeshParts or documented AssetService CreateMeshPartAsync/ApplyMesh path with yield/error/fallback handling.
- Render mesh is not physical collision truth. CollisionFidelity PreciseConvexDecomposition is not exact and has highest cost; use Studio collision visualization, player-rig traversal and custom collision proxies where validated.
- Verify RenderFidelity/LOD boundaries preserve landmarks, Threat silhouettes, objective/route affordances and environmental hazard warnings.
- Every absent/denied/removed asset resolves to safe fallback and cannot block matchmaking or match readiness.

## 20. Fifth-pass mesh, animation publishing and package controls

Detailed source and test cases: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §21. Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] for actual records.

- Roblox's 20,000-triangle cap applies to each general Mesh. Avatar body/accessory classes have separate budgets. Classify first; do not treat the cap as a project target. AFTERLIFE's actual budget remains TBD pending device profiling.
- General mesh geometry must be watertight, no exposed holes/backfaces, non-zero thickness/volume; avoid N-gons where possible. Rigged mesh transforms are frozen, root at 0/0/0, max four influences per vertex and no Root-joint weights.
- One FBX mesh/model export contains one animation track; separate clips need separate exports and registry IDs.
- Animation Editor local Save is not a cloud asset. Only Export/Publish yields the Roblox animation asset ID. Group-owned games require the group selected as Creator.
- Archived assets become unavailable to games; never archive until all references/dependencies have been migrated and verified.
- Packages require explicit owner/version/PackageLink/AutoUpdate/dependency records. Ownership transfer is unsupported; changed copies disable AutoUpdate. Review child diffs and affected map regressions before update.

## 22. Studio MCP session, asset API and version-control delivery rules

Mandatory operational references:
- [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]]
- [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]]

- Before writes, list Studio sessions and identify exact studio_id, UniverseId, PlaceId, place mode, Git branch/commit, Rojo mapping and MCP scopes. Re-list after place close/reopen.
- Roblox Studio MCP can read/modify any place the connected account can open; only connect a trusted client. Codex CLI is documented as a Quick Connect client.
- save_place creates a saved version and note but does not publish. A playtest or save is not release evidence.
- MCP Open Cloud scopes are per game/per person. Use least privilege and approved upload folders. Full access and publish/data/monetization scopes are not defaults. Missing scopes are a stop condition.
- execute_luau access to DataStore/MemoryStore can touch live game stores; perform writes only in an isolated development UniverseId.
- The Open Cloud Assets API is beta and type-specific. Do not use it as a universal asset uploader/updater; follow the supported type/format/update table and resolve the published audio-quota conflict before batch planning.
- Choose a partially managed workflow as the current proposal: Git for code/config; Studio for models, terrain, UI and packages. Do not widen Rojo maps without owner approval.
- Rojo Syncback is a one-time snapshot import that can rewrite/delete files. Narrow scope; clean disposable branch; dry-run; review binary files in Studio; full build and round-trip test.
- Use a Git commit + Studio Version History version + asset/package registry + map/manifest digests as the release crosswalk.

## 23. Creator-tool AssetService and Studio AI generation controls

Detailed platform reference and regression matrix: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12. Per-asset record: [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9.

- AssetService:CreatePlatformContentAsync requires AssetCreateUpdate and creator-tool context/permission. It is not a live match-game asset upload service. Verify exact Studio MCP asset:write permission.
- The method returns version-pinned Content and publishes nested assets, but works on a copy; local DataModel references do not change automatically.
- Model nested uploads are non-atomic. Children may remain in inventory when a later nested/root upload fails; a whole-model retry may create duplicate child assets. Use operation ID, immutable source hash, capture errors/output, inspect inventory/root dependencies and reconcile before retry.
- UploadFailed.Retryable=false means backend may have accepted the request; never blindly retry. Retryable=true does not mean previously uploaded nested assets were rolled back.
- Record Output warnings: some derived data can be skipped while root publish succeeds. Essential missing derivation blocks acceptance.
- UpdateTarget supports Model/Plugin/Animation only in Studio context currently; Mesh/Image not yet versionable; Open Cloud Luau tasks cannot currently use UpdateTarget. Use documented CreateAssetVersionAsync for supported CI/CD version updates.
- Studio Assistant generation is an edit-time tool unless an explicit runtime script/system is requested. Classify each task as static authored asset change or runtime behavior.
- generate_mesh accepts either prompt or image in Assistant workflow, not both. A selected Part constrains bounding dimensions/location. The 10,000 triangle default is a generation setting, not AFTERLIFE's performance budget.
- Procedural model quota is 50 per rolling 24 hours. GeneratedFolder and generator source/output remain separated; generated preview is not production asset.
- Assistant model segmentation supports up to eight parts; imported mesh segmentation remains early preview, topology-dependent, up to five names per run. Do not alter collision/gameplay semantics during segmentation.
- generate_animation currently outputs standard humanoid R15 up to 10 seconds or converts R6 to R15. It does not directly support Advanced R15/custom/non-humanoid rigs. Tempest/Wildfire stay environmental systems. Inspect actual rig, key poses, deform, loop/interruption and publish separately.

## 25. Asset version target, Studio TTS and generated-avatar safeguards

- AssetService UpdateTarget identifies an asset by ID; a version query in a version-pinned Content URI is ignored. It does not fork from that historical version. Preserve prior pinned URIs and require owner approval for update operations.
- CreatePlatformContentAsync Audio is Studio-only AudioTextToSpeech, not generic audio-file upload. Keep the authored sound library on its supported import route; TTS is a separate approved use case.
- generate_avatar produces an R15 avatar candidate. It does not automatically replace AFTERLIFE's approved block-proportioned rig, role silhouette, attachments, collision and animation contracts.
- Every generated asset needs exact prompt/tool/version/reference input rights/parameters/output hash/manual edits and candidate review, using [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §10.
