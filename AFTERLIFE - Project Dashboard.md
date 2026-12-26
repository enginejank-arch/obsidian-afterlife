AFTERLIFE — Project Dashboard

«Project: AFTERLIFE
Platform: Roblox
Genre: Asymmetric Multiplayer Survival Horror
Project Status: Foundation implementation started — V1 incomplete
Current Phase: Multiplayer Foundation»

---

1. Project Vision

AFTERLIFE is a cinematic, atmospheric multiplayer survival horror game where real players control the dangers survivors must overcome.

Two distinct experiences share one multiplayer foundation:

- The Forgotten Valley: One player controls a catastrophic environmental disaster.
- The Hollow Forest: One player physically controls a dangerous monster.

The game emphasizes teamwork, strategy, resource management, shelter construction, suspense, and replayability.

2. Approved Design Documents

Document| Version| Status
Game Design Document| 1.0| Approved
Multiplayer Foundation Architecture| 1.1| Approved
Asymmetric Multiplayer Specification| 1.0| Approved
Art Direction Bible| 1.0| Approved

3. Core Multiplayer Configuration

- Minimum players: 8
- Preferred players: 10
- Maximum players: 12
- Threat players: 1
- Survivors: 7–11
- Threat selection: Server-authoritative random fair rotation
- Maps: The Forgotten Valley and The Hollow Forest

4. Project Folder Structure

- Project Overview
- Game Design
- Architecture
- Source Code
- API Contracts
- Bug Tracking
- Development Log
- Release History
- Backups

5. Development Priorities

6. Waiting Room and multiplayer lobby.
7. Match state machine.
8. Fair threat-role selection.
9. Survivor spawning and movement.
10. Warden monster spawning and movement.
11. Monster abilities and attacks.
12. Trap placement.
13. Resources and inventory.
14. Shelter construction.
15. Day/night cycle.
16. Disaster Controller.
17. Objectives and escape.
18. Match results and rewards.
19. Disconnect handling and security.

20. Official Visual Identity

Approved aesthetic: Premium cinematic stylized survival horror.

Visual pillars:

- Atmosphere.
- Beautiful environments.
- Memorable characters.
- Polished colors.
- Mystery and danger.

Primary palette: midnight blue, deep charcoal, storm grey, muted teal, weathered green, and ash grey.

Accent palette: ember orange, warm amber, muted red, and pale moonlight.

7. Development Rules

- Preserve working source before replacing it.
- Document every important module API.
- Keep server authority over gameplay-critical state.
- Validate every client request.
- Track bugs and release blockers.
- Do not create or run testing workflows under the current owner directive.
- Human playtesting is deferred until V1 is fully functional, operational, and monetized.
- Clearly label implementation status and unresolved decisions; commits are not proof of runtime readiness.
- Maintain backups before major changes.

8. Current Implementation Status

- [x] Initial project documentation structure created.
- [x] Core game design documented.
- [x] Multiplayer architecture documented.
- [x] Asymmetric threat specification documented.
- [x] Art direction approved.
- [x] Initial Rojo server project mapping created in the game repository.
- [x] MultiplayerConfig, LobbyPolicy, LobbyService, and MapVoteService initial implementations committed.
- [~] MatchBackend and MatchCoordinator committed; bounded partial-arrival retry and live-server reconciliation exist, but process-restart recovery and operator tooling remain incomplete.
- [~] WaitingRoomServer strict remote adapter and WaitingRoomBootstrap committed; startup is blocked until both published PlaceIds are configured.
- [~] MatchArrivalService and MatchPlaceBootstrap committed; source place, universe, roster, and reserved-server identity are validated.
- [x] RoleService and RoleHistoryStore committed; per-user compare-and-commit and per-match idempotency are implemented but not wired into MatchPlace runtime.
- [~] MatchService, MatchRuntimeService, MapLoader, and ObjectiveService committed; full runtime is not wired because reward policy, disconnect policy, and map assets are unresolved.
- [x] PlayerDataService and PlayerProfileSessionService committed and wired into both place bootstraps.
- [~] RewardService and MonetizationService committed; reward formulas and actual Creator Hub product/pass IDs are still missing. Monetization catalog is intentionally empty.
- [ ] Threat gameplay, inventory, resources, crafting, shelters, full map objectives, and return-to-lobby flow implemented.
- [ ] First playable multiplayer prototype completed.

9. Current Development Phase

Phase 1 — Multiplayer Foundation

The immediate goal is to establish a reliable multiplayer foundation before building the complete maps or advanced gameplay systems.

Next milestone: complete process-restart transfer recovery and operator tooling, author both map assets, approve reward and disconnect policies, and wire MatchRuntimeService with the complete dependency graph. Then implement Warden/Disaster Controller gameplay, inventory/resources/crafting/shelters, progression, return flow, and populate the monetization catalog with verified published product IDs. Both published PlaceIds remain hard startup gates.

---

Implementation repository: https://github.com/enginejank-arch/Afterlife
Current code also includes RoleHistoryStore, MapLoader, ObjectiveService, MatchService, MatchRuntimeService, PlayerDataService, PlayerProfileSessionService, RewardService, and MonetizationService. The profile and receipt services are wired into both bootstraps; the match gameplay dependency graph is not yet wired. See the implementation repository commit history for exact revisions.

AFTERLIFE — The danger is controlled by another player.

## Design decisions still blocking full V1

- Newer 8–12 player architecture is implemented; older GDD 5–9 proposal is superseded for current code but should be explicitly confirmed.
- AI threat fallback is required by the older GDD but not specified in the newer architecture and is not implemented.
- Current MatchService phases differ from the architecture's canonical state machine; reconcile before gameplay integration.
- Private-group between-match voting and persistent group continuity are not implemented.
- Exact Forgotten Valley evacuation and Hollow Forest capture/elimination outcomes are not finalized.
- Day/night, Blackout, and persistent personal homes remain gameplay scope requirements/proposals from the original design and are not implemented.
- See `Research/Design Contradictions and V1 Decisions Required.md` for source-by-source conflicts and owner decisions.


## Latest source review — 2026-12-26

- [x] Added current-server profile lease enforcement to all economy mutation methods.
- [x] Bounded ObjectiveService interaction idempotency per player and per objective.
- [x] Updated PlayerDataService and ObjectiveService API contracts.
- [x] Added Roblox discovery and TikTok growth strategy research.
- [x] Added current static integration blocker inventory.
- [ ] MatchPlace runtime dependency graph still not wired.
- [ ] RewardPolicy and approved disconnect policy still missing.
- [ ] Actual map assets, objective definitions, and world interaction adapters still missing.
- [ ] Inventory, crafting, resources, shelter, persistent homes, and map-specific threat gameplay still missing.
- [ ] Real place IDs and monetization catalog IDs still required.
- [ ] No runtime verification performed; no tests were run or added.

The current MatchPlace bootstrap starts transfer admission, profile sessions, and receipt processing only. It does not yet start the match gameplay runtime. See `04 - Research/12 - Current Static Review Findings.md`.

## Latest review — 2026-12-26

Review mode: GitHub-only static source/design review. No tests, implementation, Studio, runtime execution, publishing, or deployment.

New review artifact: 04 - Research/14 - Fresh Static Architecture Review.md.

### New static findings requiring source follow-up
- [ ] PlayerDataService captures lease-check time before UpdateAsync; check current time inside each transform invocation.
- [ ] MatchService marks Threat disconnect handled before disconnect policy succeeds; failed policy cannot naturally retry.
- [ ] MatchRuntimeService in-flight startup worker can outlive Destroy; add lifecycle cancellation/generation semantics.
- [ ] MatchService cleanup marks itself cleaned before durable role-history finalization succeeds; cleanup failures lack retry/visibility.
- [ ] Receipt deferrals are fail-closed, but operator diagnosis and catalog activation controls need a design.

### New platform requirements
- [ ] Design for Roblox platform-integrated chat; May 2027 requirement, no custom player-to-player messaging outside TextChatService.
- [ ] Never make gameplay depend on reading chat text; use pings and fixed callouts.
- [ ] Custom thumbnail is required for Roblox Home recommendation impressions.
- [ ] Separate TikTok/share-link acquisition cohorts from organic Roblox Home recommendation cohorts.
- [ ] TikTok mobile SDKs are not Roblox Lua integrations; V1 content publishing remains manual and human-reviewed.

Current implementation status is unchanged. This review updated research/design artifacts only; no game source behavior was changed.
### Additional high-severity static findings
- [ ] MatchBackend can remain in ambiguous LaunchRequested after process crash; durable claim lease and operator reconciliation design required.
- [ ] MatchService reward retry exhaustion can leave an immutable pending outcome with no active timer or durable settlement recovery path.

See STATIC-007 and STATIC-008 in 04 - Research/14 - Fresh Static Architecture Review.md.

### New recovery designs authored
- [x] Transfer Recovery State Machine contract: durable launch claims, crash ambiguity, partial arrival safety, and operator recovery.
- [x] Reward Settlement Recovery contract: immutable outcomes and durable idempotent grants independent of match timers.

These are design artifacts only; no source implementation or tests were performed.


### Lobby/matchmaking static review — 2026-12-26
- [ ] LOBBY-001: closed lobby records have no retention/pruning path; owner must approve retention.
- [ ] LOBBY-002: MapVoteService retains vote state after lobby closure.
- [ ] LOBBY-003: several vault contracts say implementation pending although source modules exist; reconcile statuses and signatures.
- [ ] LOBBY-004: MatchCoordinator teardown does not cancel already-running yielding workers.
- [ ] LOBBY-005: retry-limit watcher termination needs an operator recovery queue.
- [ ] Resolve last-member behavior, closed-record retention, and shutdown notification semantics; prior questions remain unanswered.

See 04 - Research/15 - Lobby and Matchmaking Static Review.md. Source code was not changed in this review pass.

- [x] Reconciled the existing MapVoteService API contract; CancelVote exists but is not connected to lobby closure.


### Additional product/configuration blockers
- [ ] CONFIG-001: AllReady is marked provisional but enforced as the only accepted start policy.
- [ ] CONFIG-002: 1,180-second aggregate phase schedule is provisional while map timings remain open.
- [ ] CONFIG-003: 120-second invite TTL and action rate limits are active provisional values without operational telemetry.
- [ ] CONFIG-004: retry budgets are active but terminal recovery disposition is incomplete.
- [ ] CONFIG-005: no-vote finalizes without a map; match start remains blocked.
- [ ] CONFIG-006: PlaceId zero sentinels intentionally block configured startup pending platform setup.

See 04 - Research/16 - Configuration and Product Decision Static Review.md and the updated decision register.


### Role assignment/history review
- [ ] ROLE-001: document and reconcile crash points across per-match and per-user DataStore keys.
- [ ] ROLE-002: MatchHistory finalization removes the durable MatchId selection idempotency key; define terminal retention or prove duplicate assignment impossible.
- [ ] ROLE-003: Pending role-selection claims are only reconciled by a later AssignRoles call.
- [ ] ROLE-004: durable role-history finalization must not be hidden by best-effort match cleanup.

See 04 - Research/17 - Role Assignment and History Static Review.md. No source changes were made.

### Match runtime, reward integrity, and monetization review — 2026-12-26
- [ ] RUNTIME-001: MatchPlaceBootstrap starts transfer/profile/receipt services only; match gameplay dependency graph is not bootstrapped.
- [ ] RUNTIME-002: MatchRuntimeService in-flight startup worker is not invalidated by Destroy; lifecycle generation and compensation design required.
- [ ] REWARD-001: reward transaction key is not bound to immutable outcome/policy/grant fingerprint; conflicting retry payload can be mistaken for idempotent success.
- [ ] REWARD-002: partial participant settlement has no durable per-player status/operator queue in RewardService.
- [ ] MON-001: MonetizationCatalog is empty; receipt infrastructure is not active monetization.
- [ ] MON-002: gamepass lookup exists, but no active entitlement catalog/application path is configured.
- [ ] OBJ-001: ObjectiveService has no committed map definitions or trusted world interaction adapters.
- [ ] DATA-001 reconfirmed: owned-session lease expiry comparison uses time captured before UpdateAsync transform invocation.
- [ ] TRANSFER-001: process-local coordinator watchers and no restart enumeration remain recovery gaps.

See `04 - Research/18 - Match Runtime Reward and Monetization Static Review.md`. No source code changes, tests, Studio, runtime execution, deployment, or playtesting were performed.

### Admission, profile lifecycle, and objective graph review — 2026-12-26
- [ ] ARRIVAL-002: in-flight MatchArrivalService admission worker can resume after Destroy and publish to destroyed events.
- [ ] SESSION-002: UserId boolean loading marker can be cleared by an older reconnect worker; use generation/token ownership bound to Player instance.
- [ ] OBJ-002: objective RequiredPlayers is not bounded by admitted roster size.
- [ ] OBJ-003: failed prerequisites do not resolve dependent objectives; define recursive failure/alternate branch/recovery behavior.
- [ ] OBJ-004: objective graph permits zero or multiple final-escape objectives; define per-map win-condition cardinality.

See `04 - Research/19 - Admission Profile and Objective Graph Static Review.md`. Contracts and integration design updated; no game source code was changed.


### Match outcome, cleanup, and contract hygiene review — 2026-12-26
- [ ] MATCH-001: disconnect marker is committed before policy/outcome success; transient failures can suppress retry.
- [ ] MATCH-002: `_cleanupMatch` marks completion before subsystem cleanup succeeds and discards cleanup results; durable role-history finalization can remain pending invisibly.
- [ ] CONTRACT-001: legacy unversioned MatchService and RoleService contracts conflict with canonical v1.1 source-reconciled contracts and need explicit archive/superseded labels.

See `04 - Research/20 - Match Outcome and Cleanup Integrity Static Review.md`. No game source changes, tests, runtime execution, or playtesting occurred.


### Profile lease and transaction idempotency review — 2026-12-26
- [ ] DATA-002: JobId-only SessionLock does not fence an already-yielding old heartbeat from a newer reconnect/release generation; design a unique durable lease token.
- [ ] DATA-003: Reward transaction replay checks only transaction Type, not immutable grant payload; changed payload can be reported as duplicate success.
- [ ] MON-003: Purchase receipt replay checks ProductId, not immutable grant/catalog version; changed benefit can be hidden by duplicate success.
- [ ] DATA-004: profile dynamic maps are shallow-cloned without schema/cardinality/size validation and idempotency ledgers have no bounded storage/retention design.

See `04 - Research/21 - Profile Lease and Transaction Idempotency Static Review.md`. Source unchanged; no tests or runtime execution.


### Source-to-runtime and content dependency matrix — 2026-12-26
- [ ] RUNTIME-003: MatchPlace bootstrap currently constructs admission, profile, and receipt services only; it does not instantiate RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService.
- [ ] CONTENT-001: no tracked map models/manifests, objective content, trusted world adapters, or resource/shelter content exist in the source tree; MapLoader's required ServerStorage structure is a contract, not supplied content.
- [ ] GAMEPLAY-001: inventory, resources, crafting, construction, shelter, health/damage, rescue, day/night, Blackout, threat abilities, player homes, and client UI are not represented by tracked implementation modules.

See `04 - Research/22 - Source to Runtime Integration and Content Dependency Matrix.md` for the two-place module matrix, map manifest requirements, dependency order, and owner decisions. This is static design inventory only.


### Transfer recovery and lobby commitment review — 2026-12-26
- [ ] TRANSFER-002: retry lease has expiry but no unique cross-process owner token/fencing; a yielding teleport can outlive the lease.
- [ ] TRANSFER-003: LaunchRequested is an ambiguous durable state with no claim lease, restart enumerator, or operator disposition.
- [ ] TRANSFER-004: TeleportInitFailed is attributed through process-local UserId mapping without event-correlated operation identity.
- [ ] LOBBY-006: LeaveLobby/PlayerRemoving can remove a member during Transferring while durable backend roster remains frozen; commitment policy unresolved.

See `04 - Research/23 - Transfer Recovery and Lobby Commitment Static Review.md`. Static source review only; no behavior changed.


### Match initialization and shutdown fencing — 2026-12-26
- [ ] MATCH-003: MatchService initialization can resume after Destroy and publish `_match`; MatchRuntimeService can proceed to StartMatch after its owner is destroyed.
- [ ] SHUTDOWN-001: BindToClose cleanup discards Destroy errors; profile lease release can yield/fail without surfaced outcome or shared shutdown budget.
- SESSION-002 remains tracked from research 19: profile loading boolean can be cleared by a stale worker. Research 24 deepens its worker-token design; it is not a duplicate new finding.

See `04 - Research/24 - Match Initialization and Shutdown Fencing Static Review.md`. Static review only; no source changes.


### Retry lease clock and ownership review — 2026-12-26
- [ ] TRANSFER-005: MatchBackend captures retry lease time before UpdateAsync; transform retries can commit a lease with shortened or expired remaining lifetime. Compute time inside each transform invocation.
- [ ] Add unique per-user retry claim token/generation and fence every post-yield result update; this extends TRANSFER-002.
- [ ] Preserve verified arrival as authoritative against stale failure/retry callbacks.

See `04 - Research/25 - Retry Lease Clock Semantics and Recovery Ownership Static Review.md`. Static review only; no source changes or tests.


### Profile and role-selection fencing review — 2026-12-26
- [ ] SESSION-003: profile loading marker is keyed only by UserId; stale workers can clear a reconnect's loading marker. Fence every post-yield action by worker token and exact Player instance.
- [ ] DATA-005: profile renew/release compare JobId only; exact durable lease token/generation and Player-instance ownership are required.
- [ ] ROLE-005: Retryable role-selection claims can be reclaimed without fencing an earlier pending worker; stale finalization/reset can mutate successor state.
- [ ] ROLE-006: two-key role-history saga lacks an independent durable reconciliation owner for abandoned Pending records.

See `04 - Research/26 - Profile Worker and Role Selection Fencing Static Review.md`. Static review only; no source changes or tests.


### Objective graph capacity and reward replay review — 2026-12-26
- [ ] OBJ-005: authored objective graphs have no explicit node/edge/fan-in/depth budget; define bounded content limits and safe validation.
- [ ] REWARD-003: RewardService recalculates grants on retries while profile idempotency stores no grant fingerprint; partial settlement can split one match across policy revisions. Freeze and persist an immutable per-match reward manifest.

See `04 - Research/27 - Objective Graph Capacity and Reward Policy Replay Static Review.md`. This pass was static review and design documentation only; game source was not changed and no tests/runtime work occurred.


### Map content, reward diagnostics, and survivor disconnect review — 2026-12-26
- [ ] MAP-002: MapLoader accepts one survivor spawn marker for a roster that can contain eleven survivors and checks resource/shelter folder presence without validating usable marker contents. Define versioned per-map content manifests and roster-capable validation.
- [ ] MATCH-004: Survivor disconnect currently decrements active survivor count immediately, unlike the injected Threat disconnect policy path. Decide immediate elimination versus bounded rejoin grace before treating this as approved design.
- [ ] REWARD-002 refinement: RewardService returns generic RewardPending and retains only one last failure reason; add durable per-user settlement states and operator-safe reconciliation output alongside the immutable manifest/fingerprint design.

See `04 - Research/28 - Map Template Capacity and Settlement Diagnostics Static Review.md`. No game source changed; no testing, Studio, runtime execution, playtesting, publishing, or deployment occurred.


### Transfer arrival precedence and recovery exhaustion review — 2026-12-26
- [ ] TRANSFER-006: asynchronous teleport-failure recording can re-add FailedUserIds after RecordArrival has recorded the same user as arrived. Make arrival authoritative and enforce monotonic per-user transfer states inside durable transforms.
- [ ] TRANSFER-002/005 refinement: retry leases need unique owner token/generation and transform-local time; stale workers must recheck ownership before TeleportAsync and after yields.
- [ ] TRANSFER-001/LOBBY-005 refinement: bounded coordinator watcher exhaustion needs durable restart-safe operator reconciliation, not only a log entry and local watcher cleanup.
- [ ] ARRIVAL-002 refinement: after yielding admission retries, recheck service generation, exact Player instance, and parent membership before attributes/events/kick.

See `04 - Research/29 - Transfer Arrival Precedence and Recovery Exhaustion Static Review.md`. No source implementation or runtime validation was performed.


### Repository research library and verification gate alignment — 2026-12-26
- [ ] Research governance: track claims by source retrieval/read/cross-check/application status; a URL inventory is not completed research.
- [ ] Benchmark governance: retain cohort, geography, population, period, metric definition, and caveats; do not turn illustrative examples into universal launch targets.
- [ ] Playtest framework is deferred planning only. Current authorization remains no testing, no Studio, no runtime simulation, and no human playtesting until the user-defined V1 gate and explicit authorization.
- [ ] Maintain separate Designed, Source-authored, Static-reviewed, Integrated, Platform-configured, Operationally observed, Playtest-authorized, Verified, and Unverified statuses.

See `04 - Research/30 - Repository Research Library and Verification Gate Alignment.md`.


### Receipt grant schema and profile ledger integrity review — 2026-12-26
- [ ] DATA-006: dynamic profile maps are shallow-cloned without entry-level validation; malformed RewardTransactions/Receipts values can throw inside UpdateAsync callbacks. Define strict bounded schemas, quarantine/repair semantics, and preserve idempotency evidence.
- [ ] MON-004: MonetizationService accepts unsupported grant fields while GrantPurchase ignores Stats; define one strict versioned catalog/fulfillment schema and reject unsupported fields.
- [ ] MON-005: ProcessReceipt loses the thrown pcall error because its logger records the third return value rather than distinguishing an exception from a normal false result.
- [ ] MON-003 refinement: persist canonical grant fingerprint and catalog revision with receipt identity; replay success requires exact grant identity.
- [ ] DATA-002/DATA-005 refinement: require exact local profile owner plus durable unique lease token/generation in renewal, release, and mutation transforms.
- [ ] SESSION-003 refinement: replace shared boolean load markers with Player-bound worker tokens/generations.

See `04 - Research/31 - Receipt Grant Schema and Profile Ledger Integrity Static Review.md`. No source implementation or runtime validation was performed.


### Research-to-product hypothesis synthesis — 2026-12-26
- [ ] P0: create a role/map comparison design sheet and first-session explanation contract; no abilities or balance values approved.
- [ ] P0: define clear survivor teamwork and result-screen contribution vocabulary, pending approved RewardPolicy.
- [ ] P1: map mobile-first interaction, accessibility, and low-bandwidth requirements to both maps and roles.
- [ ] P1: specify privacy-safe post-match recap data and consent/retention rules before any sharing feature.
- [ ] P1: preserve strict separation of match resources, persistent currency, home inventory, platform entitlements, and reward settlement.
- [ ] P2: defer creator distribution until operational readiness and retention evidence; evaluate cohort quality, not views alone.
- [ ] Research quality: cross-check D7 definition, 2025 audience mix, 2026 discovery metric break, and monetization policy from primary sources before using as project targets.

See `04 - Research/32 - Research-to-Product Hypothesis Matrix and Deferred Design Priorities.md`. All are proposed, unapproved design hypotheses.


### Current repository inventory refresh — 2026-12-26
- [ ] The game repository tree now contains 38 tracked files: README, two Rojo mappings, two server bootstraps, 19 server service modules, and 14 research documents. The old 24-file count is historical.
- [ ] Research/13 synthesizes 2026 platform signals and competitor opportunities; its external URLs remain source-listed, not independently cross-checked in this pass.
- [ ] Research/22 has a current inventory addendum. The research file count does not change the documented missing runtime integrations, map content, client UI, or gameplay systems.

See Research/22 and Research/30. No source implementation or testing was performed.


### V1 release gate traceability — 2026-12-26
- [ ] Keep each release gate status distinct: Source-authored, Static-reviewed, Integrated, Platform-configured, Operationally observed, Playtest-authorized, Verified, or Unverified.
- [ ] MatchPlace gameplay remains not integrated; map assets/content and client UI are absent from the current tracked tree; reward/disconnect policies remain unapproved; monetization catalog remains empty.
- [ ] Platform PlaceIds and product IDs remain owner/platform configuration blockers.
- [ ] Human playtesting remains unauthorized until the full V1 operational and monetization gate is met and explicitly authorized.

See `04 - Research/33 - V1 Release Gate Traceability and Evidence Ledger.md`.


### Cross-platform creator enablement design — 2026-12-26
- [ ] Treat Roblox as product/community, YouTube as searchable/long-form/live fandom, and TikTok as fast discovery/remix/search; adapt content natively rather than reposting identical assets.
- [ ] Do not promote features, abilities, maps, events, or cosmetics that are not actually available in the published build.
- [ ] Creator kits depend on V1 readiness, safe private-server permissions, spectator information boundaries, player consent, moderation, rights clearance, and support operations.
- [ ] No campaigns, creator partnerships, replay/spectator features, capture systems, or affiliate programs are approved.

See `04 - Research/34 - Cross-Platform Creator Enablement and Content Safety Design.md`. No implementation or testing authorized.


### 2027 experiment readiness design — 2026-12-26
- [ ] Research/16's 12 proposed experiments are all Blocked / Not authorized under the current V1 gate.
- [ ] Define server-authoritative metric events before any future dashboard; lobby arrival, client button press, invite click, raw view, and purchase prompt are not qualified gameplay outcomes.
- [ ] Preserve separate Roblox cohort windows (D1, D2–7, D8–28), platform view definitions, creator attribution, and monetization guardrails.
- [ ] Resolve the MatchPlace composition, map/content, UI, survivor/threat, policy, platform configuration, monetization and operations blockers before considering experiments.
- [ ] Human playtesting remains closed until fully functional, operational, monetized V1 and explicit owner authorization.

See `04 - Research/35 - 2027 Experiment Readiness and Measurement Contract Design Only.md`.


### Serial content and retained-audience design — 2026-12-26
- [ ] Shorts/TikTok can serve discovery; searchable long-form and live can serve explanation/community depth. Do not assume raw reach produces a retained game cohort.
- [ ] Any future series must use truthful live-build footage, versioned map/ruleset context, rights-cleared assets, player consent, moderation, and privacy boundaries.
- [ ] Warden/Disaster Controller parallel series remain editorial hypotheses; no abilities, lore, or feature availability are invented or approved.
- [ ] No replay, spectator, automatic capture, creator live event, or player submission workflow is approved.
- [ ] Research/16's 12 ideas and Research/17's 15 ideas are separate future proposal lists; none were run.

See `04 - Research/36 - Serial Story Content Architecture and Retained Audience Design.md`.


### Cross-platform evidence quality register — 2026-12-26
- [ ] Keep Roblox annual SEC metrics, Replay figures, Creator Hub retention, YouTube views/watch-time/returning viewers, TikTok views/ad reach/MAU, third-party estimates, surveys, and forecasts as distinct evidence classes.
- [ ] Never treat TikTok ad reach as MAU, YouTube views as unique players, Roblox Replay scale as annual average, or a similar-game D1 example as a universal target.
- [ ] Resolve source URLs, dates, geography, denominator, method, and metric definition before using any figure in public forecasts or product decisions.
- [ ] No cross-platform D1/D7/D30 equivalence exists; use native platform analytics and a documented qualified-visit funnel.

See `04 - Research/37 - Cross-Platform Evidence Quality and Forecast Confidence Register.md`.


## Wave 21 — MatchPlace composition and post-yield ownership fencing

The latest static pass re-read MatchPlaceBootstrap, MatchRuntimeService, MatchService, ObjectiveService, PlayerProfileSessionService, PlayerDataService, RoleHistoryStore, RewardService, MapLoader, and transfer/lobby services at game main `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`.

Created `04 - Research/38 - MatchPlace Composition and Post-Yield Ownership Fencing Review.md`.

New/refined findings:
- MATCH-005: ResolveMatch yields through AwardMatchRewards, then writes to self._match without verifying service/match ownership after the yield. Destroy can clear `_match` while settlement is in flight. Design generation/reference fencing and an explicit bounded shutdown or durable reconciliation contract.
- DATA-007: a delayed owned-profile mutation can commit under the same JobId after the local Player changes on reconnect. Post-write identity validation cannot undo a stale durable write. Require persisted LeaseToken + LeaseGeneration in all mutation/renew/release transforms.
- RUNTIME-003 reaffirmed: MatchPlaceBootstrap creates backend, profile data/session, arrival, and monetization only. It does not compose RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService. The match module set is not an integrated gameplay runtime.

The review distinguishes new refinements from previously known RUNTIME-002, MATCH-001/002/003, DATA-002/005/006, SESSION-003, REWARD-002/003, ROLE-006, CONTENT-001, and RUNTIME-003 findings. No game source was edited. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Competitive landscape and V1 differentiation — 2026-12-26

Game main advanced to `347d436050b5834de504fba2a28e08b5e93b1f77`; current tree contains 46 tracked files (README, two Rojo mappings, two bootstraps, 19 services, 22 research docs). Research/19–21 add a 50-experience competitive sample, 100 future concepts/100 monetization tactics, and a cross-platform retention manual. These are repository research inputs, not evidence of Afterlife demand or current competitor retention/revenue.

Created `04 - Research/39 - Competitive Landscape and Product Differentiation Design.md`. The strategic recommendation is to differentiate through player-controlled asymmetric threat agency, interdependent survivor objectives/resources/shelter, map-specific threat identity, fair role continuity, and readable match stories. It triages the few adjacent concepts, defers high-operations features, and defines monetization fairness boundaries. No features or SKUs are approved. MatchPlace remains admission/profile/receipt only; the complete match runtime is not composed.


## Latest source-head reconciliation — 2026-12-26

A subsequent game-repository commit advanced main to `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. Its only changed file is `Research/20 - Top 100 Future Viral Roblox Game Concepts and Monetization Experiments.md`; it consolidates the monetization tactic list at exactly 100 numbered entries and moves three guardrails into an always-on note. The recursive tree remains 46 files: 22 research docs, 19 server services, two bootstraps, two Rojo mappings, and README. No gameplay source changed. This is a research-only update; no prototype, test, monetization experiment, or implementation was run or authorized.


## Wave 23 — Map content and trusted interaction design — 2026-12-26

Created Research/40 and API Contracts/MapLoader - API Contract v1. Static-reviewed MapLoader and ObjectiveService at game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b` (source blobs: MapLoader `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`; ObjectiveService `6cf58331294e03b98fd484dea1b0fa542c2a438e`). New MAP-003 and INTERACTION-001 plus refinements to MAP-002 and OBJ-002–005 define versioned content fingerprints, eleven-survivor spawn capacity, graph budgets/reachability, failure propagation, final-escape cardinality, resource/shelter schemas, and trusted server-side interaction adapters. Proposed graph ceilings are explicitly unapproved design proposals. No game source or map assets changed; no tests, Studio, runtime, implementation, publishing, deployment, or playtesting. V1 remains incomplete, not fully integrated, operationally unverified, and not monetized.


## Wave 24 — Role-history saga recovery and ownership — 2026-12-26

Created Research/41 and API Contracts/RoleHistoryStore - API Contract v1 after static review of RoleHistoryStore and RoleService at game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b` (blobs `7115464b6ed993e3a9017a5c3a8e4db6b6771857` and `4066f18cebda284f7454a3d0e035ac3d2450052f`). Refined ROLE-005/006 and ROLE-001/002/004; added ROLE-008 (permissive malformed-record normalization) and ROLE-009 (post-yield continuation after Destroy). The design requires ClaimToken + ClaimGeneration fencing, independent Pending-claim discovery, terminal MatchId retention, schema quarantine/migration, and service-generation checks. No source code changed. Role services remain unintegrated into MatchPlace. No testing, Studio, runtime, publishing, deployment, or playtesting. V1 remains incomplete and not monetized.


## Wave 25 — Transfer retry ownership and monotonic recovery — 2026-12-26

Created Research/42 and MatchBackend Transfer Recovery API Contract v1 after reviewing MatchBackend, MatchCoordinator, and MatchArrivalService on game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. New TRANSFER-007: TeleportAsync exception handling can write State = Pending based only on StartToken without protecting terminal Completed. Refined TRANSFER-002/003/006 and ARRIVAL-002: require retry claim tokens/generations, per-attempt dispatch state, arrival precedence, durable recovery discovery, and post-yield lifecycle fencing. No source code changed. No tests, Studio, runtime, implementation, publishing, deployment, or playtesting. V1 remains incomplete and not monetized.


## Wave 26 — Shared Survivor and map-specific Threat architecture — 2026-12-26

Created Research/43 and Shared Gameplay Domain API Contract v1 from the current game README and DisconnectPolicy contract. The design defines match-scoped PlayerCondition, Inventory, ResourceNodes, Crafting, Shelter, Environment, and map-specific ThreatController boundaries; establishes transaction/idempotency and objective integration rules; and separates ephemeral match state from persistent profiles and reward settlement. This is Designed only: all balance values and owner policies remain unresolved, and no source modules or assets were created. MatchPlace gameplay remains unintegrated. No tests, Studio, runtime, publishing, deployment, or playtesting. V1 remains incomplete and not monetized.


## Wave 27 — Lobby lifecycle retention and shutdown notification design

Reviewed LobbyService on game main at source blob `7a26d1dbfe7de81c324168119a7e824b07d2c2d9` and reconciled the existing API contract with source behavior. Created `04 - Research/44 - Lobby Lifecycle Retention and Shutdown Notification Design.md`.

Findings:
- Empty Open lobbies close but remain in the in-memory table; empty Transferring lobbies remain Transferring pending trusted completion.
- Closed records have process-lifetime retention, with no TTL or durable lobby archive.
- Deferred `LobbyChanged` notifications can be suppressed by Destroy; no queue drain guarantee or delivery accounting exists.
- Event and callback channels share a deferred closure and are not independently accounted.

The design separates live lobby state, terminal in-memory projections, and durable MatchBackend transfer records; defines notification lifecycle/accounting invariants; and records three unresolved owner decisions: empty-lobby policy, closed-record retention, and shutdown notification drain/drop policy. Recommendations are explicitly unapproved. No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, unverified, and not monetized.


## Wave 28 — V1 runtime composition and release dependency design

Re-read MatchPlaceBootstrap, MatchRuntimeService, MonetizationCatalog, and RewardService on game main. Created `04 - Research/45 - V1 Runtime Composition and Release Dependency Design.md`.

The source-backed inventory confirms MatchPlaceBootstrap currently composes transfer admission, player data/profile sessions, and monetization receipt handling only. It does not construct MatchRuntimeService, MatchService, RoleHistoryStore, RoleService, MapLoader, ObjectiveService, or RewardService. MonetizationCatalog remains empty and RewardService still requires an unapproved RewardPolicy. Production map assets and approved platform IDs remain absent.

Research/45 records a conceptual composition graph, dependency gates, integration risks, and staged sequencing. It is a design plan only; no implementation or testing was authorized or performed. V1 remains incomplete, not operationally verified, and not monetized.


## Wave 29 — MatchService lifecycle, settlement, and runtime ownership

Reconciled the MatchService API contract against current game main source. Created `04 - Research/46 - MatchService Lifecycle, Settlement, and Runtime Ownership Review.md` and added a source-reconciled MatchService contract copy under API Contracts.

Current MatchService source is authored, with direct source integrations to RoleService, MapLoader, ObjectiveService, and RewardService. The previous contract incorrectly said the module was pending implementation. The correction distinguishes source-authored from MatchPlace-integrated and operationally verified.

Wave 29 adds/refines MATCH-008 through MATCH-018: initialization and reward continuations after Destroy, public phase bypass, cleanup false-completion, startup worker lifecycle fencing, setup-time roster disconnect, objective phase gating, incomplete participant-state/outcome projection, reward retry exhaustion, and durable role-selection finalization. It proposes an aggregate state model and ownership split.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, not integrated, operationally unverified, and not monetized.


## Wave 30 — MatchPlace bootstrap composition and shutdown contract

Created `04 - Research/47 - MatchPlace Bootstrap Composition and Shutdown Contract Design.md` and `API Contracts/MatchPlaceBootstrap - Composition and Shutdown Contract.md`.

Reconciled constructor dependencies and event subscriptions for MatchArrivalService, PlayerProfileSessionService, MonetizationService, RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, and MatchRuntimeService. The design defines a dependency-ordered constructor graph, listener-before-arrival startup sequence, reverse dependency teardown, one shutdown budget, and per-service cleanup outcomes.

New blocker confirmation: RewardPolicy and DisconnectPolicy are not approved/available; PlaceIds remain zero sentinels; map assets and objective adapters are absent. No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.


## Wave 31 — Reward settlement identity and profile ledger contract

Created `04 - Research/48 - Reward Settlement Identity and Player Profile Ledger Contract Review.md` and `API Contracts/Reward Settlement and Profile Ledger Contract.md` after static review of PlayerDataService and RewardService.

New/refined findings: REWARD-004 (reward transaction idempotency key is not bound to grant fingerprint), REWARD-005 (policy recalculation can drift across retries), MON-006 (receipt identity is not bound to fulfillment fingerprint/catalog revision), MON-007 (purchase fulfillment schema differs across layers), and DATA-008 (ledger entries are shallow-cloned without deep schema validation). The design defines immutable grant manifests, per-user fingerprint-bound transactions, durable saga recovery, profile lease requirements, and privacy-safe settlement diagnostics.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. RewardPolicy and catalog policy remain unapproved; V1 remains incomplete and not monetized.


## Wave 32 — PlayerDataService lease ownership and profile integrity

Reviewed current game main source blobs: PlayerDataService `39db028aaa85765a59c258b491f8d1ef3152cce1`, PlayerProfileSessionService `23253db096c548faabc447a7f26d6404f0d908e6`, MatchPlaceBootstrap `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`. Created `04 - Research/49 - PlayerDataService Lease Ownership, Profile Integrity, and Recovery Review.md` and `API Contracts/PlayerDataService - Lease Ownership and Profile Integrity Contract.md`.

New/refined findings DATA-009–DATA-015 and SHUTDOWN-002 cover same-JobId lease ambiguity/expired renewal, Player-instance lease fencing, load/shutdown lifecycle fencing, lossy schema normalization, local cache revision regression, mutable mutation commands across yielding persistence, unbounded profile/idempotency ledger growth, and unreported release failures. The design specifies LeaseToken + LeaseGeneration, explicit schema migration/quarantine, immutable mutation envelopes, monotonic cache revisions, and structured shutdown outcomes.

Source status correction: PlayerDataService is wired into both place bootstraps through PlayerProfileSessionService. The current implementation does perform JobId/expiry checks for economy mutations, but JobId is not a unique lease fence; RenewSession and ReleaseProfile remain weaker. This does not make MatchPlace gameplay runtime integrated.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 33 — MatchBackend transfer monotonicity and attempt ownership

Reviewed current game main blobs: MatchBackend `d4d8e581b1ebe3cde596a06b159c9cc747c73732`, MatchCoordinator `f920868092cd3fde3b323773463f258792b4d814`, MatchArrivalService `d1b75d94b0f9542351466e307cba886d647515c4`. Created `04 - Research/50 - MatchBackend Transfer Monotonicity, Attempt Ownership, and Restart Recovery Review.md` and `API Contracts/MatchBackend - Transfer Attempt Ownership and Monotonic Recovery Contract.md`.

New/refined findings TRANSFER-008–TRANSFER-014: full-launch and retry exception handlers can downgrade Completed to Pending; TeleportInitFailed lacks exact attempt correlation; retry leases lack unique claim tokens/generations; backend/coordinator yielding workers can continue after Destroy; process-local watchers do not provide restart discovery; and ambiguous/retry-exhausted states lack a durable operator disposition. The design makes Completed absorbing, separates StartToken from per-attempt identity, defines dispatch ambiguity, and adds durable recovery indexing.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 34 — Objective graph authority and map content manifests

Reviewed current game main source: ObjectiveService `6cf58331294e03e98fd484dea1b0fa542c2a438e`, MapLoader `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`, MatchService `81c9bb8f67cd159eed530d6d357f818d2c0f76f6`. Created `04 - Research/51 - Objective Graph Runtime Authority and Map Content Manifest Review.md` and `API Contracts/ObjectiveService and Map Content - Runtime Authority Contract.md`.

New/refined findings OBJ-006–OBJ-008, MAP-004–MAP-006, and CONTENT-002 cover objective command authority/phase policy, failed dependency propagation, immutable content manifest identity, map clone cleanup false-completion, shallow map validation, lifecycle fencing, and absence of production map templates/manifests. The design defines versioned map manifests, objective command envelopes, graph failure policies, map lifecycle states, and content release gates.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 35 — Monetization catalog, receipt integrity, and entitlement architecture

Reviewed current game main blobs: MonetizationService `0b28a7635a68b47e08b1a06be74638eefd1d7eec`, MonetizationCatalog `38c9c189dd198b6190bc68a8b7802328eb05a166`, PlayerDataService `39db028aaa85765a59c258b491f8d1ef3152cce1`, RewardService `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`. Created `04 - Research/52 - Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review.md` and `API Contracts/Monetization Catalog, Receipt, and Entitlement Contract.md`.

New/refined findings MON-008–MON-012 cover incomplete catalog validation/revision identity, absence of a full game-pass entitlement lifecycle, missing operator receipt reconciliation, noncanonical catalog/profile fulfillment schemas, and conflated monetization readiness states. The design defines immutable catalogs, fingerprint-bound receipts, entitlement ownership states, fairness boundaries, and explicit release gates.

MonetizationCatalog remains intentionally empty. No IDs, prices, products, or revenue claims were invented. No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete and monetization is inactive.


## Wave 36 — Participant state, disconnect resolution, and rejoin architecture

Reviewed MatchService disconnect and outcome paths at game main blob `81c9bb8f67cd159eed530d6d357f818d2c0f76f6`. Created `04 - Research/53 - Match Participant State, Disconnect Resolution, and Rejoin Architecture Review.md` and `API Contracts/ParticipantStateService and DisconnectPolicy Contract.md`.

New/refined findings MATCH-019–MATCH-024 cover the absence of a canonical participant state machine, Threat disconnect marker committed before policy success, hard-coded immediate Survivor elimination, missing rejoin protocol, mutable ActiveSurvivorCount projection, and outcome commits not bound to coherent participant/objective/phase revisions. The design defines participant states, disconnect operation lifecycle, rejoin claim, versioned snapshots, and unresolved owner policy decisions.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 37 — Client experience, remote protocol, and server-authoritative UI

Reviewed README `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345`, default.project.json `a16712a860af11e6c1ce07522fde215b3c22935b`, match.project.json `7cd88310c7c29165c2269447cad3e75013c8bb50`, and WaitingRoomServer. Created `04 - Research/54 - Client Experience, Remote Protocol, and Server-Authoritative UI Architecture Review.md` and `API Contracts/AFTERLIFE Client Protocol and Presentation Contract.md`.

New findings CLIENT-001–CLIENT-005 cover absent client project/UI source, server-local-only remote schema, missing request correlation/snapshot ordering contract, no match gameplay client protocol, and missing end-to-end player journey. The design defines client controllers, strict versioned request/response/notification envelopes, authoritative projections, accessibility requirements, and use of platform-integrated chat.

No client code, UI, remotes, or project mappings were added. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 38 — Production operations, observability, recovery, and support

Reviewed current service inventory, logger injection points, transfer/reward/profile recovery designs, and both bootstrap cleanup paths. Created `04 - Research/55 - V1 Production Operations, Observability, Recovery, and Support Architecture Review.md` and `API Contracts/AFTERLIFE Production Operations and Recovery Contract.md`.

New findings OPS-001–OPS-007 cover fragmented recovery ownership, missing common correlation envelopes, absent alert/age policy, untrustworthy aggregate shutdown status, missing restricted operator recovery model, missing player support/purchase dispute workflows, and incomplete release/rollback ownership. The design specifies event taxonomy, privacy-safe metrics, durable recovery work items, operator audit, support operations, and release gates.

No game source, telemetry, admin tools, dashboards, recovery queues, support systems, or release automation were implemented. No tests, Studio, runtime execution, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.


## Wave 39 — V1 readiness dependency graph and release gate register

Created `04 - Research/56 - V1 Readiness Dependency Graph, Critical Path, and Release Gate Register.md` and `API Contracts/AFTERLIFE V1 Readiness and Release Gate Contract.md`.

Consolidated source-authored vs integrated status, current critical blockers, dependency order, owner decisions, and release gates across Waves 29–38. Explicitly records that Lobby foundation is partially integrated; MatchPlace gameplay is not integrated; content and client layers are incomplete; monetization is inactive; and production operations are design-only. Human playtesting remains gated until V1 is complete, operational, monetized, and explicitly authorized.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred.


## Wave 40 — Map-specific Threat Controller and competitive fairness architecture

Created `04 - Research/57 - Map-Specific Threat Controller Architecture and Competitive Fairness Review.md` and `API Contracts/Map-Specific ThreatController Contract.md`.

Expanded the two distinct player-controlled Threat fantasies: Forgotten Valley Disaster Controller and Hollow Forest Warden Controller. Defined shared authority/lifecycle interfaces, map-specific subsystem boundaries, command envelopes, phase policy, survivor counterplay, fairness invariants, telemetry, cleanup, and unresolved AI fallback/ability/balance decisions.

No game source changed. No Threat modules, abilities, maps, assets, balance values, or UI controls were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.


## Wave 41 — Survivor inventory, resources, crafting, and shelter architecture

Created `04 - Research/58 - Survivor Inventory, Resource, Crafting, and Shelter Domain Architecture.md` and `API Contracts/Survivor Inventory, Resource, Crafting, and Shelter API Contract.md`.

Expanded the Survivor gameplay economy into match-scoped InventoryService, ResourceNodeService, CraftingService, ShelterService, immutable item/recipe catalogs, SurvivorConditionService, and MatchTransactionCoordinator. Defined revisioned commands, atomic reservation/commit/rollback, objective/Threat integration, exploit prevention, cleanup, and unresolved owner balance policies.

No game source modules, catalogs, recipes, resources, shelters, assets, or UI were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.


## Wave 42 — Progression, reward policy, and cosmetic economy

Reviewed PlayerDataService, RewardService, and MonetizationCatalog source. Created `04 - Research/59 - Progression, Reward Policy, and Cosmetic Economy Architecture Review.md` and `API Contracts/ProgressionService, RewardPolicy, and Cosmetic Economy Contract.md`.

New findings PROG-001–PROG-006: Experience grants do not derive/update Level; RewardPolicy is absent/unapproved; spend idempotency is not bound to purchase purpose; cosmetic slots/catalog compatibility are unconstrained; stats/achievements lack a canonical event source; and match-scoped rewards lack a formal persistent progression boundary. Design defines LevelCurve revisions, immutable reward manifests, purpose-bound spend commands, cosmetic catalog, and server-owned progression events.

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. No XP values, reward formulas, products, or prices were invented. V1 remains incomplete and not monetized.


## Wave 43 — Security, exploit prevention, and trust boundaries

Reviewed the current WaitingRoomServer, MatchArrivalService, MatchCoordinator, MultiplayerConfig, PlayerDataService, ObjectiveService, MonetizationService, and source inventory. Created `04 - Research/60 - Security, Exploit Prevention, and Trust Boundary Architecture Review.md` and `API Contracts/AFTERLIFE Security and Remote Authorization Contract.md`.

The review records SEC-001–SEC-009: no canonical authorization envelope; nested payload bounds are not standardized; commit-time authorization must be revalidated after yields; objective progress lacks a trusted world-interaction adapter and server-derived contribution bound; economy idempotency is not bound to complete immutable payload fingerprints; teleport admission must remain bound to durable transfer authority and lifecycle ownership; privileged internal service methods must never be exposed through generic remotes; rate limits need action-cost and aggregate budgets; and abuse detection/enforcement requires evidence, proportionality, and privacy controls.

The design preserves the existing positive controls: WaitingRoomServer's strict action/key allowlists, player validation, profile-loaded gate, per-action token buckets, host checks, sanitized responses, and MatchArrivalService's source/place checks plus durable MatchBackend roster and reserved-server validation. It explicitly prohibits trusting client-supplied identity, role, phase, position, progress amount, reward, currency, entitlement, or completion state.

No game source changed. No remotes, security modules, anti-cheat, telemetry, moderation, operator tooling, or gameplay adapters were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 44 — Lobby-to-match player journey and runtime integration

Reviewed the current Waiting Room and MatchPlace source composition, lobby and map vote services, transfer coordinator/backend, arrival admission, profile readiness barrier, MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RewardService, and README integration inventory. Created `04 - Research/61 - Lobby-to-Match Player Journey and Integration Architecture Review.md` and `API Contracts/AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract.md`.

The review records FLOW-001–FLOW-008. The most important source-backed blocker is that the current `MatchPlaceBootstrap.server.lua` constructs and starts backend, profile, monetization, and arrival services but does not compose MapLoader, RoleHistoryStore/RoleService, ObjectiveService, RewardService, MatchService, or MatchRuntimeService. README independently confirms that the full MatchPlace runtime is not integrated. A complete tracked client presentation/controller layer is also absent. Thus, durable transfer admission is not yet a complete playable match journey.

The design separates lobby, transfer, admission, profile, runtime, match-phase, and presentation state machines; defines a correlated JourneyStatus projection; specifies roster/profile barriers, match initialization ordering, role/spawn readiness, objective and escape trust, result/reward persistence, and idempotent return routing. It records deferred owner decisions for missing arrivals, tie policy, rejoin, match cancellation, party continuity, return destination, and map-specific victory rules.

No game source changed. No MatchPlace runtime composition, client UI, gameplay adapters, conclusion coordinator, or other implementation was added. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 45 — Map-specific objective graph, escape, and victory architecture

Reconciled the original project overview, two Game Design drafts, multiplayer architecture, ObjectiveService contract, MatchService contract, and current ObjectiveService/MatchService/MapLoader source. Created `04 - Research/62 - Map-Specific Objective Graph, Escape, and Victory Architecture Review.md` and `API Contracts/AFTERLIFE Map Objective, Escape, and Outcome Policy Contract.md`.

The review records MAPOBJ-001–MAPOBJ-009. The critical source-backed correctness concern is that ObjectiveService exposes one global `FinalEscapeComplete` boolean and MatchService resolves SurvivorVictory from it; there is no per-player verified escape record or explicit map-specific aggregate victory policy. Additional gaps include absent map manifests/assets, unintegrated trusted world interaction adapters, dependency-failure softlocks, missing graph reachability checks, objective phase/event policy, and inconsistent legacy roster targets (early 5–9 versus later 8–12).

The design preserves the distinct map identities: Forgotten Valley's disaster/flooding/infrastructure/evacuation loop and Hollow Forest's Warden/research-facility/forest-escape loop. It proposes immutable versioned map manifests, dependency failure strategies, server-derived interaction progress, EscapeSession and per-player escape states, shared day/night and Blackout policy, and map-owned outcome policies. Exact objective chains, escape thresholds, map content, roster target, and AI threat fallback remain owner decisions.

No game source changed. No map assets, objective definitions, manifests, interaction adapters, escape controller, or outcome policy were implemented. No tests, Studio, simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 46 — Progression, achievement, retention, and long-term reward architecture

Reviewed the current PlayerDataService, RewardService, MonetizationService source inventory, README integration status, Wave 42 progression/reward/cosmetic contract, Wave 43 security contract, Wave 44 player journey, Wave 45 verified escape/outcome design, and the project's existing Roblox retention research. Created `04 - Research/63 - Progression, Achievement, Retention, and Long-Term Reward Architecture Review.md` and `API Contracts/AFTERLIFE Progression, Achievement, and Retention Event Contract.md`.

The review records RET-001–RET-010. It confirms that Experience, Level, lifetime Stats, cosmetics, reward transactions, and receipts are persisted, but they do not yet form a complete progression system. GrantRewardTransaction and GrantPurchase add Experience without deriving Level; no authoritative ProgressionService or AchievementService is present; the fixed Stats allowlist has no canonical verified event mapping; RewardPolicy remains absent; RewardService is not integrated into the MatchPlace runtime; and Wave 45's per-player escape evidence is a required source for any legitimate escape milestone.

The design defines a server-owned progression event envelope with stable EventId and immutable payload fingerprint, a MatchSettlementManifest as the sole match-to-profile bridge, deterministic versioned LevelCurve, immutable achievement definitions and award identities, separated Lifetime/Season/Event scopes, optional non-coercive challenges, resumable reward/season settlement, and a privacy-minimized analytics metric dictionary. It explicitly prohibits client-authored totals, achievements from unverified client telemetry, punitive streak-loss mechanics, pay-to-win progression, and analytics as a reward authority. No XP curve, achievement threshold, season schedule, reward amount, retention target, or leaderboard policy was invented.

No game source changed. No ProgressionService, AchievementService, ChallengeService, analytics adapter, UI, reward formula, level curve, achievement threshold, season, or monetization feature was implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 47 — Production recovery, administration, support, and incident workflows

Reviewed MatchBackend, MatchCoordinator, MonetizationService, WaitingRoomBootstrap, MatchPlaceBootstrap, and README production readiness statements. Created `04 - Research/64 - Production Recovery, Administration, Support, and Incident Workflow Architecture Review.md` and `API Contracts/AFTERLIFE Production Operations, Recovery, and Support Contract.md`.

The review records OPS47-001–OPS47-009. README confirms process-restart transfer recovery and operator tooling remain incomplete. MatchBackend explicitly treats LaunchRequested as ambiguous after a possible process crash; MatchCoordinator recovery watchers are process-local. Both bootstrap cleanup paths suppress individual Destroy errors rather than publishing a consolidated shutdown result. MonetizationService correctly fails closed by returning NotProcessedYet when player/profile/grant conditions are not satisfied, but the project has no defined receipt support case or customer reconciliation workflow. The catalog remains empty.

The design establishes durable discoverable RecoveryCases, a common redacted correlation envelope, bounded shutdown coordination and ShutdownReport, read-only ReceiptCase and SupportCase projections, incident lifecycle/ownership, least-privilege operator capabilities, revision/fencing-protected recovery actions, append-only audit records, and operational readiness evidence states. It prohibits generic admin remotes, fabricated receipts, direct support-side currency grants, forced match outcomes, and unreviewed high-impact mutation. Thresholds, SLOs, staffing, retention periods, and approval quorum remain owner decisions.

No game source changed. No admin panel, operator command, recovery worker, incident service, support system, dashboard, alert, refund workflow, or production action was implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 48 — V1 integration dependency reconciliation and critical path

Re-fetched the latest project dashboard, current game README, both place bootstraps, MatchBackend, MatchCoordinator, PlayerDataService, RewardService, and MonetizationService from GitHub. Created `04 - Research/65 - V1 Integration Dependency Reconciliation and Critical Path Review.md` and `API Contracts/AFTERLIFE V1 System Integration and Release Gate Contract.md`.

The review reconciles Waves 32–47 into an evidence-based capability maturity model: Designed, SourcePresent, Integrated, Configured, OperationallyObserved, Recoverable, ReleaseAccepted. It confirms the LobbyPlace is partially integrated; the MatchPlace bootstrap still composes admission/profile/receipt services only and does not start MapLoader, role history, ObjectiveService, RewardService, MatchService, or MatchRuntimeService. README independently confirms full MatchPlace runtime composition is missing, map assets are absent, PlaceIds remain zero sentinels, RewardPolicy and real monetization catalog entries are missing, and process-restart transfer recovery/operator tooling remain incomplete.

Wave 48 defines eight ordered V1 gates: product/policy closure; durable multiplayer/profile integrity; MatchPlace integration architecture; map/gameplay content; complete client journey; economy/monetization; production operations/recoverability; and owner release acceptance. It binds a required MatchPlace dependency graph, startup readiness barriers, lifecycle generation ownership, reverse-order cleanup and aggregate reports, immutable match settlement, per-player verified escape evidence, configuration/content requirements, and the explicit post-V1 human playtesting gate.

Platform-specific architecture constraints are recorded from Roblox Creator Hub: BindToClose has a 30-second shutdown wait and multiple callbacks run in parallel; UpdateAsync transforms can be retried and cannot yield; UpdateAsync consumes read and write request budgets; failed writes may have unknown final outcomes and require reconciliation; recovery/Open Cloud activity must be budget-aware. References are linked in the Wave 48 research document.

No game source changed. No bootstrap wiring, gameplay, map content, UI, monetization configuration, recovery tool, test, Studio session, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 49 — MatchPlace composition blueprint and lifecycle ownership

Performed a constructor/API audit of MatchArrivalService, PlayerProfileSessionService, MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RoleService, RoleHistoryStore, and RewardService. Created `04 - Research/66 - MatchPlace Composition Blueprint and Lifecycle Ownership Review.md` and `API Contracts/AFTERLIFE MatchPlace Composition and Lifecycle Ownership Contract.md`.

Wave 49 records the exact required constructor inputs and the existing MatchService initialization sequence. It identifies the event-safe startup order: construct all dependencies, start Match ProfileSessionService, start MatchRuntimeService subscribers, then start MatchArrivalService so current-player admission cannot publish before consumers are connected. It defines B0–B7 readiness barriers, lifecycle generation fencing, per-resource cleanup receipts, initialization compensation, reverse dependency teardown, MatchStartupReport, and MatchTeardownReport.

Important source-backed integration details: MatchRuntimeService already waits for RosterCompleted and all profiles before calling MatchService.InitializeMatch/StartMatch; MatchService itself loads map, initializes objectives, assigns roles, sets objective roster and validates exactly one Threat. But MatchPlaceBootstrap still does not compose this graph. RewardPolicy and DisconnectPolicy are mandatory constructor inputs and remain unresolved. MapLoader requires five folders in each map template, while actual map assets are absent. MatchRuntimeService's spawned startup worker and delayed retry lack generation fencing; arrival/profile workers also need exact worker ownership. Existing best-effort cleanup remains a blocker.

No game source changed. No bootstrap composition, module implementation, map asset, UI, runtime adapter, test, Studio session, simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 50 — V1 owner decision docket and policy versioning

Reconciled the unresolved product, gameplay, persistence, progression, monetization, support, operations, and release decisions from Waves 32–49 against the current game README and latest MatchPlace composition review. Created `04 - Research/67 - V1 Owner Decision Docket and Policy Dependency Register.md` and `API Contracts/AFTERLIFE Owner Decision and Policy Versioning Contract.md`.

The docket consolidates 32 explicit owner decisions (OWNER-001–OWNER-032): canonical roster size; Threat role/fallback; party continuity; empty-lobby and retention policy; readiness; missing arrivals; disconnect/rejoin; cancellation/compensation; phase vocabulary; return routing; map capacities; Forgotten Valley and Hollow Forest objective/outcome policies; per-player escape aggregation; objective failure; Blackout/day-night; AI Threat fallback; profile/receipt ownership; settlement authority; RewardPolicy/XP/achievements; role-history finalization; monetization scope/catalog/SKU IDs/prices/benefits/fairness; shutdown deadline; operator authority; alert/retention thresholds; support/refunds; production configuration; and V1 acceptance/human playtesting authorization.

Each entry records evidence, neutral options, dependent systems, what it blocks, what can proceed without a decision, and the required approval authority. The docket distinguishes unresolved, discussed, selected, approved, versioned, designed, implementation-authorized, implemented, operationally observed, and release-accepted states. No decision was selected or approved by this wave; existing source behavior and provisional defaults remain evidence, not owner approval.

The policy contract defines immutable decision records, policy versioning, effective boundaries, match-scoped policy snapshots, conflict/supersession behavior, cross-system policy binding, settlement/receipt correlation, and the strict separation between policy approval and source implementation authorization. In-flight matches must retain their captured policy snapshot; missing/conflicting historical policy must not silently fall back to current defaults.

The recommended next design unit is Wave 51: V1 data ownership and persistence topology, mapping every durable record to its source of truth, writer authority, immutable snapshot, lease/claim, idempotency key, revision/fencing model, retention class, and reconciliation owner. All unresolved policy-dependent fields must remain explicit.

No game source changed. No owner decisions were made on the owner's behalf. No implementation, tests, Studio session, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized. Human playtesting remains deferred until a complete, operational, monetized V1 exists and the owner separately authorizes it.


## Wave 51 — V1 data ownership and persistence topology

Performed a record-centric static audit of PlayerDataService, MatchBackend, LobbyService, RoleHistoryStore, MonetizationService, MatchCoordinator, ObjectiveService, RewardService, and README. Created `04 - Research/68 - V1 Data Ownership and Persistence Topology Review.md` and `API Contracts/AFTERLIFE Durable Record Ownership, Fencing, and Reconciliation Contract.md`.

The source-backed durable inventory is now explicit: `AFTERLIFE_PlayerProfiles_v1` is owned by PlayerDataService; `AFTERLIFE_MatchTransfers_v1` is owned by MatchBackend; and `AFTERLIFE_RoleHistory_v1` is owned by RoleHistoryStore, with per-user and per-match records. LobbyService is explicitly in-memory. Match/Objective runtime state is process-local; a durable MatchSettlementManifest and restart-recoverable settlement topology are not present in the reviewed baseline. MonetizationService owns ProcessReceipt callback semantics while PlayerDataService owns durable profile receipt/grant effects.

Wave 51 defines a proposed record authority matrix, immutable policy/content snapshot references, single-writer boundaries, lease generation/fencing, deterministic non-yielding UpdateAsync transforms, stable operation identity plus payload fingerprints, cross-place transfer handoff, settlement-intent/effect separation, rebuildable RecoveryCase indexes, and retention/compaction constraints. It explicitly distinguishes current source facts from proposed future records/services. No DataStore names, keys, TTLs, partitions, retention periods, migrations, or new authorities were invented.

Unresolved Wave 50 decisions remain dependencies, especially OWNER-004/005 lobby retention; OWNER-007–012 participant and transfer lifecycle; OWNER-016/017 outcome and objective evidence; OWNER-020–023 profile/receipt/settlement/progression/role finalization; and OWNER-027–032 operations and release authority.

No game source, DataStore, schema, key, migration, index, or service changed. No implementation, tests, Studio session, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 52 — V1 traceability, coverage, and evidence matrix

Reconciled the 32-decision Wave 50 docket, Wave 51 persistence topology, Waves 32–49 contracts/research, and the current game repository source inventory. Created `04 - Research/69 - V1 Traceability, Coverage, and Evidence Matrix Review.md` and `04 - Research/70 - V1 Requirement-to-Source Traceability Matrix.md`.

Wave 52 records source revisions and maps every OWNER-001–OWNER-032 decision to primary modules, vault contracts, client/content/operations surfaces, current evidence state, and next dependency. It also maps all eight V1 release gates to required evidence, source/design owners, current state, and blocking gaps; inventories all named source modules; reconciles vault contract coverage; and records 20 missing/unfinished artifacts (GAP-001–GAP-020).

Key evidence remains unchanged: source has an initial multiplayer foundation, but MatchPlace gameplay composition is incomplete; actual map assets and trusted objective interaction adapters are absent; no tracked client UI/controller layer is established by the reviewed README/source inventory; RewardPolicy is missing; MonetizationCatalog is intentionally empty; production PlaceIds remain zero sentinels; and complete production operator/support/recovery evidence is absent. The matrix explicitly distinguishes documented, source-present, integrated, configured, operationally observed, recoverable, and release-accepted states.

The next recommended design unit is Wave 53: Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint, mapping boot-to-return player journey states to server-authoritative remotes, schemas, authorization, rate limits, error projections, UI/controller ownership, mobile safe areas, accessibility, localization, and low-end performance requirements. This remains design-only; no client implementation or visual testing.

No game source or client code changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decisions were approved. V1 remains incomplete, operationally unverified, and not monetized; human playtesting remains deferred until all mandatory V1 conditions are met and the owner separately authorizes it.


## Wave 53 — Roblox Creator engineering, animation, UI/HUD, and mechanics coverage — 2026-12-26

Reviewed game main at `fae4bcc9d73f7430225e8618cb3d889e950fb9b0`: 59 tracked files, including Research/33 (Roblox Engineering, Animation, UI, Audio and Gameplay Field Guide) and Research/34 (project audit). Both Rojo mappings remain server-only; no client/shared source tree, client UI, HUD, input controller, animation presentation, or camera/audio controller is tracked.

Reviewed the live vault through Wave 52. Existing Research/54 and 57–70 already cover client architecture, security, Threat mechanics, Survivor systems, progression, operations, persistence, and traceability. This wave extends rather than duplicates that work. Integrated Research/71–72 and added the Luau engineering reference, Research/73–75, and two API contracts covering the boot-to-return client journey and remote/HUD coverage; Luau/runtime/networking/physics/performance; animation/character/camera/audio; UI/HUD/input/UX/accessibility; and core gameplay loops/game feel.

Official Roblox Creator Docs source revisions are recorded by blob SHA. Added design requirements for semantic input independent of the beta-documented Input Action System, animation markers strictly presentational, Animator-based loading, responsive layout and mobile thumb zones, snapshot revision handling, physics ownership, streaming-safe client references, modular audio, and server-authoritative mechanic resolution.

Updated the index, source-to-runtime matrix, evidence ledger, backlog, development log, and client protocol contract. No game source, Rojo mapping, client script, UI, animation, or gameplay module changed. No tests, Studio, visual validation, runtime simulation, publishing, deployment, monetization setup, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized. Human playtesting remains closed pending fully functional, operational, monetized V1 and explicit authorization.


## Wave 53 — Client journey, remote protocol, and HUD surface coverage

Reviewed the full tracked `WaitingRoomServer.lua` adapter (SHA `1d7f082c91527968638430ca6315ddcc763b6c0d`), the game README, existing client protocol and security contracts, and the Wave 52 source/requirement matrix. Created `04 - Research/71 - Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint.md` and `04 - Research/72 - Client Surface and Remote Traceability Matrix.md`.

The source-observed lobby transport is `ReplicatedStorage.AfterlifeRemotes.LobbyRequest` (RemoteFunction) and `LobbyNotification` (RemoteEvent). The request adapter accepts 14 actions: CreateLobby, JoinLobby, JoinPrivateLobby, LeaveLobby, UpdateLobbySettings, SetReady, GrantPrivateInvite, StartMapVote, CastMapVote, GetMapVote, GetPublicLobbies, GetLobbySnapshot, StartLobby, and CancelStart. It enforces connected Player identity, profile readiness, exact top-level request keys, per-action rate limits, and sanitized public reasons. Its current response is Success/Snapshot/Reason; its notification is Type/Snapshot. The inspected adapter does not add ProtocolVersion, RequestId, EventId, OperationId, or a standalone revision envelope. These are target-contract fields, not existing implementation facts.

The reviewed README and bounded repository searches still show no tracked client controller, LocalScript, ScreenGui, or remote consumer. Wave 53 maps the full boot-to-return journey (J00–J19), identifies each server authority and client responsibility, distinguishes existing lobby actions from proposed match/gameplay surfaces, defines pending/error/reconciliation behavior, and links each surface to the eight V1 release gates. It adds mobile safe-area, accessibility, localization, performance, audio/visual pairing, privacy-minimized telemetry, and screen/controller ownership requirements. It also records 12 UI/protocol traceability gaps (UI-001–UI-012) without claiming they are implemented.

The design preserves the mismatch between the existing lobby wire format and the older proposed versioned client contract. Snapshot revision semantics, event replay/resync, invitation delivery, transfer presentation, gameplay projections, settlement states, and reconnect UI remain design dependencies. No new protocol fields, gameplay actions, screen assets, reward values, abilities, performance thresholds, or owner policies are treated as approved.

No game source, client source, Rojo mapping, remote implementation, Studio asset, UI asset, product catalog, or platform configuration changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decisions were approved. V1 remains incomplete, operationally unverified, and not monetized; human playtesting remains deferred until a fully functional, operational, monetized V1 exists and the owner separately authorizes it.



## Cross-repository research reconciliation — 2026-12-26

Latest game main observed at `fae4bcc9d73f7430225e8618cb3d889e950fb9b0`; recursive tree contains 76 tracked files, including 52 research documents, 19 server services, 2 bootstraps, 2 Rojo mappings, and no tracked client/shared source. Main now includes project-specific production bibles Research/35 (client/UI/HUD), Research/36 (animation/audio/VFX), Research/37 (mechanics/system contracts), Research/38 (code audit/risk register), plus the descriptive-path Roblox Production Engineering Deep Reference and Core Server Source Audit Pass 1. Research/23 and Research/24 contain 1,030 visual and 1,020 audio idea prompts respectively; these are not approved/validated assets.

Created vault the descriptive-path Creator Research Catalog as the cross-repository catalog and coverage map. It connects those game-repository documents to vault Research/71–75 and existing Research/54, 57–70. The catalog explicitly distinguishes Creator Docs platform facts, project source observations, design proposals, and prompt-style idea banks. No game source code changed. No Studio, testing, visual validation, runtime simulation, publishing, deployment, or playtesting occurred.


## Wave 54 — Lobby snapshot, map vote, and client projection contract

Reviewed the full source of LobbyService, MapVoteService, LobbyPolicy, MultiplayerConfig, and WaitingRoomServer. Created `04 - Research/73 - Lobby Snapshot, Map Vote, and Client Projection Contract Review.md` and `API Contracts/AFTERLIFE Lobby Snapshot and Map Vote Projection Contract.md`.

Wave 54 records the exact LobbyService snapshot shape (Id, HostUserId, Privacy, Capacity, MapId, State, Revision, Members, CreatedAt, UpdatedAt) and member projection (UserId, JoinOrder, JoinedAt, Ready). It records the exact MapVoteService projection (LobbyId, StartedAt, EndsAt, VoteCounts, Finalized, SelectedMapId), plus the distinct winner-finalization response shape and the NoVotes terminal path.

Important source-level findings:
- Lobby revision increments on lobby mutations, but CastVote changes vote counts without changing Lobby Revision.
- LobbyNotification sends lobby change type and lobby snapshot; it does not send vote counts or vote lifecycle events.
- StartMapVote schedules finalization but the delayed result is not surfaced through a dedicated vote completion event.
- The client must use GetMapVote for current aggregate vote counts under the existing adapter; no high-frequency polling interval is approved.
- Lobby CreatedAt/UpdatedAt use the default os.clock domain, while member JoinedAt uses os.time. MapVote StartedAt/EndsAt use the server-local monotonic clock. These fields must not be compared as if they were all UTC timestamps.
- Successful vote finalization returns a different shape from GetVoteSnapshot; NoVotes finalizes without a selected map.
- Current rate-limit defaults are source-active but explicitly provisional.

The review adds PROJ-001–PROJ-010 and keeps all protocol normalization, timestamp migration, vote push events, map catalog revisions, refresh budgets, and retention rules as future design work. No source behavior was changed and no client implementation was authored.

No game source/client code, remote, schema, Rojo mapping, UI asset, map catalog, configuration, or platform setting changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decisions were approved. V1 remains incomplete, operationally unverified, and not monetized; human playtesting remains deferred until a complete, operational, monetized V1 exists and the owner separately authorizes it.



## Wave 53/54 cross-reference reconciliation

The canonical Wave 53 client blueprint and remote traceability matrix are the existing numbered Research/71 and Research/72 documents. The separate Roblox Luau engineering reference and the animation, UI/HUD, and gameplay design supplements use descriptive paths to avoid colliding with Wave 54's numbered Research/73 Lobby Snapshot and Map Vote review. Research/76 was renamed to a descriptive-path cross-repository catalog. The Wave 54 source review is preserved below this dashboard section and remains design-only.


## Game repository evidence-count correction — 2026-12-26

Latest game main is `fae4bcc9d73f7430225e8618cb3d889e950fb9b0`. Research/23 contains 1,030 uniquely numbered visual prompts and Research/24 contains 1,020 uniquely numbered audio prompts, as corrected in the game audit. These remain ideation prompts, not validated assets or approved production selections. The current game tree remains 76 files with 49 research docs, 19 server services, two bootstraps, two Rojo mappings, and no tracked client/shared source.


## Wave 55 — Eight-year creator trends, 2,000 design prompts, and retention intelligence

Expanded the vault with the cross-platform research library and Afterlife-specific prioritization layer. Added:

- `04 - Research/74 - Eight-Year Roblox, YouTube, and TikTok Trend Intelligence.md` — 2019–2026 annual trend synthesis with a 2018 baseline note, public platform metrics, creator formats, Roblox genre patterns, caveats, and source register.
- `04 - Research/75 - Player Retention Intelligence, Metrics, and Playbook.md` — D1/D7/D30 definitions, public/private metric boundaries, discovery signals, lifecycle levers, cohort analysis and ethical retention guardrails.
- `04 - Research/76 - 1,000 Visual Design Ideas for Roblox Experiences.md` — 1,000 uniquely numbered visual prompts across 25 categories.
- `04 - Research/77 - 1,000 Audio Design Ideas for Roblox Experiences.md` — 1,000 uniquely numbered audio prompts across 25 categories.
- `04 - Research/78 - 2026 Visual, Audio, Creator, and Retention Signal Update.md` — late-2026 platform signals, prototype scorecards, creator format and retention research.
- `04 - Research/79 - Afterlife Trend-to-Design Prioritization and Retention Research.md` — map/role-specific visual and audio priorities, weighted idea-ranking rubric, proposed retention event taxonomy, lifecycle hypotheses, ethical monetization guardrails and next swarm targets.

The visual and audio banks were audited at 1,000 numbered entries each, with 1,000 unique numbered lines per bank. They are prompt libraries, not a verified ranking of the 1,000 best-performing interventions; each candidate remains a hypothesis until owner-authorized future evaluation. Public views, visits, CCU, searches and social coverage are not substitutes for private D1/D7/D30 retention, conversion or LTV.

Trend coverage spans the eight-year window 2019–2026, with a 2018 platform-emergence baseline. Historical annual metrics are sparse and not directly comparable across units, platforms or definitions; missing data is not interpolated. First-party platform statements and third-party estimates are labeled separately.

No game source code, client source, configuration, monetization catalog, or production assets changed. No tests, Studio work, runtime validation, playtesting, publishing, deployment, or monetization setup occurred. No owner decisions were approved. V1 remains incomplete, operationally unverified, and not monetized; human playtesting remains deferred until the owner’s V1 conditions and explicit authorization are satisfied.


## Wave 55 / latest source-head reconciliation — 2026-12-26

The vault now includes Research/74–79: eight-year Roblox/YouTube/TikTok trend intelligence, retention metrics/playbook, separate 1,000-entry visual and audio prompt banks, a late-2026 signal update, and AFTERLIFE-specific trend-to-design prioritization. These vault prompt banks are separate inventories from the game repository's Research/23–24, which currently report 1,030 visual and 1,020 audio prompts; do not assume they are identical or add their counts as unique ideas without deduplication.

Latest game main observed: `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6`. Recursive tree: 81 tracked files, 57 Research docs, 19 server services, 2 bootstraps, 2 Rojo mappings, zero tracked client/shared files. Game Research/39–47 extend the trend/retention/competitive library; ranks 46–50 now have profiles, but full shop/update/creator evidence remains incomplete. No client implementation or gameplay source changes are claimed.
