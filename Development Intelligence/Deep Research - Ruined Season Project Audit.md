# Deep Research — Ruined Season Project Audit

**Review date:** 2026-12-26  
**Scope:** available vault governance, current project specification indexes, source repository tree and README, selected implementation modules, and current Roblox Creator Hub guidance.  
**Evidence class:** static/documentary review. No Roblox Studio execution, automated test run, live experience inspection or playtest was performed.

## 1. Identity and authority
- Official game title: **Ruined Season**. “Ruin Season” is a prior misspelling; “Afterlife” is historical provenance.
- The Obsidian vault is the single source of truth for portfolio knowledge, requirements, decisions, canonical implementation and history.
- GitHub is the designated synchronization/version-control channel for the vault. A successful update to the correct vault repository is evidence that the sync target accepted the change.
- The former game repository is treated as an import source/provenance snapshot during this migration, not as an independent authority over the vault.
- Game-specific requirements and implementation remain inside Ruined Season's project boundary. Portfolio-wide lessons must be explicitly classified before promotion.

## 2. Repository/source inventory observed
At the reviewed source snapshot:
- Game repository: enginejank-arch/Afterlife, branch main, commit c3ead1ce57277879550c4d96e1f05c16aef8cee3.
- 57 Lua/Luau files: 21 runtime files under src/ and 36 prototype modules under prototypes/.
- Four supporting metadata/document files imported with the code: README.md, default.project.json, match.project.json, and prototypes/catalog.json.
- Runtime source is server-heavy. The prototype library contains substantial audio and UI experiments; prototype presence does not imply runtime integration.
- Vault source folder was empty of Lua/Luau files before this migration. The 61-file source snapshot is imported under [[Games/Project 001 - Ruined Season/Source Code/VAULT SOURCE AUTHORITY]] and verified against the historical source commit. The [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]] records all 57 code-file and three JSON metadata blob hashes.

The source import is a byte-preserving baseline snapshot. The imported files should not be silently reformatted or behaviorally changed during a naming migration.

## 3. Current product/implementation assessment
The source README describes the repository as an initial server-side multiplayer foundation, not a complete or production-ready V1. It identifies:
- Lobby lifecycle, readiness, invitation and map selection foundations.
- Match transfer records, reserved-server routing and arrival reconciliation.
- Role history and threat assignment.
- Map loading, match phases, objective state, player data/profile sessions and reward orchestration.
- Monetization service scaffolding with an intentionally empty catalog.

The same README lists major gaps: incomplete MatchPlace composition; missing or unapproved reward/disconnect policies; missing inventory, resources, crafting, shelters and full threat abilities; absent authored map assets; missing client/gameplay layers; unresolved progression and win-condition decisions; zero PlaceId sentinels; and no automated test/Studio/playtest evidence.

Static code review of selected modules reinforces several important boundaries:
- ObjectiveService owns objective graph/progress state but explicitly expects trusted map/gameplay adapters to validate world interactions before calling it.
- RewardService requires an injected RewardPolicy; it does not invent reward amounts. A committed orchestration module is not proof of a complete reward system.
- MapVoteService validates membership and map choice on the server, but its current source should be reviewed against the latest decision/reconciliation records before treating vote lifecycle edge cases as resolved.
- MatchPlaceBootstrap composes selected arrival/profile/monetization services, but the project README states the complete match runtime/gameplay graph is not yet integrated.
- PlayerDataService and profile session modules require a deeper audit of lease fencing, serialized writes, shutdown and durable grant delivery before production claims.

**Conclusion:** this is a substantial architectural foundation and prototype library, not a finished or verified live game. Do not label the game playable, operational, monetized or production-ready from repository presence alone.

## 4. Engineering principles to test and preserve
The following are evidence-backed review principles, not blanket adoption decisions for future games:
1. **Server validation:** every client-triggered state change must be validated for type, range, permission, context, distance, rate and ownership as applicable. Roblox explicitly warns that client input and remote calls are untrusted.
2. **Durable vs ephemeral state:** use durable persistence for cross-session player progress and temporary high-throughput stores for ephemeral cross-server coordination; do not confuse the two.
3. **Transfer security:** treat teleport data as client-visible/untrusted. Secure currency, inventory and authoritative state must be recovered from server-side persistence or trusted backend records.
4. **Idempotency and transaction boundaries:** retries, duplicate requests, disconnects and partial completion must not duplicate rewards or corrupt inventory. Define transaction IDs, durable ownership and recovery semantics.
5. **Lifecycle composition:** startup, admission, readiness, match start, player departure, shutdown and recovery need explicit dependency order and bounded failure handling.
6. **Prototype lifecycle:** prototype → review → approved integration plan → source integration → automated/static checks → Studio verification → playtest → release approval. Never treat a prototype as runtime code.
7. **Evidence discipline:** committed source proves presence at a commit, not execution, correctness or production behavior.

## 5. Current Roblox platform references
- [Security and cheat mitigation](https://create.roblox.com/docs/scripting/security/security-tactics): client-supplied data must be treated as manipulable; critical logic and validation belong server-side.
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary): validate remote inputs, permissions and data-store payloads; server should gate client-to-client relays.
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote): choose RemoteEvents/RemoteFunctions according to one-way/two-way semantics; do not trust client arguments.
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores): persistent player data belongs in DataStoreService; Studio access can affect live data, so use a separate test version.
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores): high-throughput, temporary cross-server coordination is a different problem from durable persistence.
- [Teleport between places](https://create.roblox.com/docs/projects/teleport): TeleportAsync is server-side; teleport data is visible to clients and must not carry secure currency/inventory.
- [Matchmaking](https://create.roblox.com/docs/matchmaking): eligible-server filtering and scoring are separate concerns from custom lobby and match state.
- [Retention analytics](https://create.roblox.com/docs/production/analytics/retention): evaluate D1/D7/D30 using cohorts, not aggregate return counts alone.
- [Discovery](https://create.roblox.com/docs/discovery): Roblox discovery signals include engagement, retention and monetization; these are platform signals, not guarantees or a shortcut around player value.
- [Performance optimization](https://create.roblox.com/docs/performance-optimization/improve): high-frequency events and expensive synchronous work require profiling and budgets.

## 6. Workstreams for the next deep-review wave
| Workstream | Review questions | Required output |
|---|---|---|
| Game design and player loop | What is the primary fantasy, moment-to-moment loop, role balance, fairness, win/lose clarity and session arc? | Approved game design map, contradictions and playtest hypotheses |
| Multiplayer lifecycle | Who owns lobby, transfer, admission, roster, match record, disconnect and shutdown state? | Sequence/state diagrams and fault-injection matrix |
| Persistence and economy | Are leases fenced, writes serialized, grants durable/idempotent, receipts single-owner and recovery safe? | Data lifecycle contract and failure/retry tests |
| Gameplay systems | Are inventory, resources, crafting, shelters, threat abilities, combat and escape implemented end-to-end? | Feature matrix linking requirement → code → tests → runtime evidence |
| Client and accessibility | What client/shared tree, HUD, input, screen-state and accessibility work is actually present? | Screen-state map, device matrix and implementation plan |
| Maps and content | Are manifests, templates, catalogs, objective markers and authored assets aligned and validated? | Asset/content inventory and map validation gate |
| Audio/visual production | Which prototype ideas are usable, what budgets/accessibility rules apply, and what assets are actually authored? | Production standards and prototype dispositions |
| Research and market | Are competitor observations dated, reproducible and separated from private performance data? | Evidence-quality audit and experiment backlog |
| Operations and release | What analytics, moderation, incident, privacy, rollout, rollback and release gates are required? | Operational readiness checklist |

## 7. Transferability candidates (not yet promoted)
- Server-side validation and trust boundaries: **Directly reusable** as a general security principle, subject to platform/game-specific implementation.
- Idempotent transaction and recovery design: **Adaptable pattern**; transaction ownership and persistence APIs differ by game.
- Explicit lifecycle state machines and dependency composition: **Adaptable pattern**; state vocabulary must fit each game.
- Ruined Season's five-map/two-pillar setting, threat roles, survival loop, named services and map/objective schemas: **Project-specific case study** or **not transferable without redesign**.
- Existing audio/UI prototypes: **Project-specific case studies** until isolated dependencies, quality, accessibility, licensing and runtime suitability are reviewed.

No candidate above is automatically accepted as a portfolio standard. Create individual lesson records only after source-level review and evidence capture.

## 8. Important unknowns
- Current live Roblox experience/place configuration and actual PlaceIds.
- Whether any code has been manually changed outside the reviewed source snapshot.
- Full dependency correctness and runtime startup behavior.
- Current state of every vault research document and its external links.
- Full project design approval status and unresolved owner decisions.
- Actual retention, engagement, monetization, performance or player-satisfaction data.
- Whether local Obsidian has unsynced files, canvases, attachments or settings absent from the Git-tracked tree.

## 9. Evidence and limits
This audit uses the project README, source tree metadata, selected Lua/Luau modules, existing vault governance/project indexes and official Roblox Creator Hub documentation. It is a static/documentary review only. It does not certify code correctness, platform behavior, test coverage, user metrics or live deployment.

## 10. Next exact actions
1. Complete the full source-to-vault import manifest and re-run hash checks after any future code synchronization.
2. Continue the old project-name audit, classifying each reference as current identity, historical provenance, path/repository compatibility or internal identifier.
3. Resolve the root/nested snapshot divergence with a documented authority map before deleting, excluding or overwriting anything.
4. Deep-review all nine project workstreams and record findings, accepted/denied decisions and evidence in the correct project or portfolio authority.
5. Build the implementation traceability matrix from requirement → contract → source file → static validation → Studio/runtime evidence.


## 3.1 Runtime source inventory and critical static findings

All 21 runtime Lua files were inventoried by path, blob SHA, line count, function surface and service dependencies. This is static inspection of the imported vault source, not execution.

| Area | Current source evidence | Finding / consequence | Priority |
|---|---|---|---|
| Lobby bootstrap | WaitingRoomBootstrap.server.lua; LobbyService; WaitingRoomServer | Waiting Room composition exists. Lobby state is in-memory; the bootstrap owns service construction and shutdown. | High |
| Lobby/client boundary | WaitingRoomServer | Strict action schema, allowed-field validation, profile-loaded gate, token-bucket rate limits and server-side host/member checks are present. Continue reviewing each action's authorization and payload bounds. | Positive foundation |
| Match transfer | MatchBackend; MatchCoordinator; MatchArrivalService | Durable transfer record and reserved-server admission foundations exist. Phase A MatchRecordRepository now owns the legacy DataStore/key and read/write operations; MatchBackend is the public facade. Transform callbacks remain in MatchBackend, and attempt-scoped recovery/revision/retry behavior is still incomplete. | High |
| MatchPlace composition | MatchPlaceBootstrap; MatchRuntimeService; MatchService | MatchPlaceBootstrap does not construct MatchService, RoleService, MapLoader, ObjectiveService, RewardService, DisconnectPolicy or MatchRuntimeService. MatchRuntimeService exists but is not wired into the bootstrap. Admission/profile loading therefore does not prove the match gameplay graph starts. | Critical |
| Profile persistence | PlayerDataService; PlayerProfileSessionService | Session lock is JobId-scoped. The lock has no unique per-acquisition token/fence; writes and release compare JobId, not an acquisition generation. The current design also needs explicit per-user operation serialization and shutdown drain semantics. | Critical |
| Rewards | RewardService; PlayerDataService | RewardService requires an injected RewardPolicy. GrantRewardTransaction requires a loaded owned profile session, so disconnected-user delivery and durable retry after profile release need an explicit outbox/ownership design. | Critical |
| Map voting | MapVoteService; WaitingRoomServer | Vote state is keyed by LobbyId and has no VoteId/generation. WaitingRoomServer schedules delayed FinalizeVote by LobbyId only. A delayed callback from an older vote can target a newer vote for the same lobby. Zero votes finalize with no map selection. | High |
| Objectives | ObjectiveService | Objective graph validation includes missing-dependency and cycle checks plus bounded per-player interaction IDs. The module expects a trusted interaction adapter; UpdateProgress alone is not proof that world distance, prompt ownership, line-of-sight or interaction authenticity were validated. | High |
| Maps | MapLoader | Server-owned template loading exists, but authored map templates/assets and manifest-hash provenance remain absent/incomplete in the reviewed baseline. | High |
| Monetization | MonetizationService; MonetizationCatalog | Receipt-processing scaffolding exists, but the product/gamepass catalogs are intentionally empty. No real product IDs, prices or grants are approved. | Blocker for monetized release |
| Client/shared | Project source tree | No production src/client or src/shared tree is present in the imported source snapshot. UI modules are prototypes, not integrated client runtime. | High |
| Runtime configuration | MultiplayerConfig; project JSON mappings | LobbyPlace and MatchPlace IDs remain zero sentinels in the reviewed baseline. The default and MatchPlace Rojo mappings are separate; preserve their distinct place responsibilities during any rename. | Release blocker |

### Positive engineering foundations worth preserving

- WaitingRoomServer rejects unknown request keys, validates the action schema and applies per-action rate limits.
- LobbyService centralizes lobby membership/state transitions rather than allowing the remote adapter to own state.
- MatchBackend verifies the prepared roster against the current lobby snapshot before launch.
- MatchArrivalService validates reserved-server and durable-record context before admission.
- PlayerDataService uses UpdateAsync-based profile mutations and idempotent transaction/receipt records, but its lease ownership model still needs fencing and ordered mutation.
- ObjectiveService validates objective dependency existence and cycles and bounds processed interaction IDs.
- MatchService has an explicit phase transition table and generation-guarded phase timers.

These are implementation observations, not proof of correctness or portfolio-wide approval.

## 3.2 Project design and authority questions

The historical design/source corpus includes a one-threat / 7–11 Survivor and 8–12 total-player proposal, plus the original two-map concept. Those values are not owner-approved policy. As of 27 December 2026, OD-063 approves five dedicated map/threat combinations across two pillars, and OD-064 approves one Survivor + one human-controlled controller as the minimum supported match start on every map. At the time of this historical source review, OD-060 had not yet been approved; its subsequent 27 December approval requires scale-up beyond the 1+1 floor, while maximum population, role ratio and additional human-controller policy remain TBD. The current source still contains legacy 8–12 admission/capacity behavior; this is an implementation constraint to revise, not the approved V1 minimum. Other unresolved choices include match timing, numeric map tuning, resource quantities, shelter values, AI threat fallback, PlaceIds and asset hierarchy.

## 3.3 Architecture implications for the next engineering pass

1. Do not build new gameplay features on top of an uncomposed MatchPlace bootstrap. First reconcile constructor dependencies, event order, roster admission, profile readiness, match initialization, recovery and shutdown.
2. Resolve the durable record owner before changing MatchBackend persistence. Do not create a second writer.
3. Introduce per-acquisition profile lease fencing and per-user ordered persistence operations before relying on the current profile lock for production concurrency.
4. Design reward finalization around immutable match results and durable per-player grant delivery. Do not require an online profile session for a grant that must survive disconnects.
5. Correlate every delayed map-vote finalizer with an immutable VoteId/generation and reject stale callbacks.
6. Define a trusted world-interaction envelope before allowing client-triggered objective progress.
7. Add authored map templates/manifests and validate them against objective/catalog contracts.
8. Add client/shared runtime only after the server-owned protocol and screen-state contracts are reconciled.



## 2.1 Game design and production synthesis

### Core experience (documented design direction)

Ruined Season is documented as a Roblox asymmetric multiplayer survival-horror experience with five dedicated V1 map/threat combinations sharing one match foundation across two mechanically distinct survival pillars:

**Monster survival — embodied hunters**
- **The Hollow Forest / Warden:** sensory pursuit, route prediction, discoverable traps, forest/facility exploration and extraction.
- **Rookery Fairgrounds / Bellman:** sound and mirror misdirection, verifiable cues, attraction/service routes and rescue-signal extraction.
- **Ashglass Foundry / Breaker:** committed heavy attacks, attack-lane reads, industrial cover and shipping-route extraction.

**Disaster survival — player-controlled environmental systems**
- **The Forgotten Valley / Tempest:** storm, flooding, power and structural pressure; restore services and evacuate via a high-ground route.
- **Cinderline Ridge / Wildfire:** wind, spot fires, smoke and fireline pressure; restore water, establish a firebreak and evacuate.

The player fantasy, threat kits, map objectives and timings beyond the scope baseline remain proposals pending greybox/player validation. **OD-063** approves the five-map/two-pillar content scope; **OD-064** approves one Survivor plus one human-controlled controller as the minimum supported match start on every map. Larger Survivor counts, maximum population, role ratio and additional simultaneous controller count remain pending under **OD-060**. Shared lobby/match infrastructure, server-owned gameplay state, results and return-to-hub remain broader architecture work.
- **Documented session flow:** Waiting Room → public/private lobby → map vote → roster/readiness lock → reserved MatchPlace transfer → arrival validation → role/map setup → preparation → active match → escalation/final objective → results/rewards → return/rematch.
- **Additional design concepts:** day/night progression, Blackout event, temporary match shelters, persistent personal homes, inventory, resources, crafting, role-specific progression and AI threat fallback appear in early design material. Their current approval and V1 scope must be checked against the latest owner-decision register; do not assume they are all approved or implemented.

### Design-history conflict and current treatment

The preserved initial GDD v1.0 proposes 5–9 total players, 4–8 survivors and AI threat fallback. Later multiplayer foundation v1.1 and asymmetric mechanics specifications describe 8–12 total players, one player-controlled threat and 7–11 survivors. These remain competing historical proposals for a larger roster; neither is selected as the current V1 population envelope. OD-064 separately approves the minimum 1 Survivor + 1 human controller start on every map. At the time of that historical section, OD-060 was pending. Its later approval requires scale-up beyond the 1+1 minimum; exact population, role distribution and additional-controller policy remain TBD.

The later multiplayer foundation is stored under the AFTERLIFE Legacy path; its internal “approved” label is historical and does not establish current Ruined Season owner approval. OD-064 supersedes the old minimum population for the V1 design floor only; it does not validate 5–9 or 8–12 as a larger roster. Match timing, numeric map tuning, resources/shelters, AI fallback and several outcome policies remain unresolved or require owner approval.

### Production and content maturity

- The source snapshot contains server-side runtime modules and audio/UI prototypes, but no integrated client/shared runtime tree.
- Map manifests and design documents exist, but authored runtime map templates/assets are incomplete or absent in the reviewed source baseline.
- The audio prototype library contains a large set of experiments and policy modules. Their presence is not evidence of recordings, imported assets, or runtime wiring.
- Art, animation, audio and UI documentation is mostly specification/brief material unless a separate binary asset, provenance record and import/runtime record proves otherwise.
- Product records describe candidate experience-quality packages and cosmetic concepts. They are not live products, approved entitlements, priced offers or a monetization catalog.

## 2.2 Research and market synthesis

The existing research corpus is unusually broad and should be preserved as a portfolio research asset, not mistaken for measured game performance:
- Eight-year Roblox/YouTube/TikTok trend syntheses and dated official-source refreshes.
- Competitor snapshots and update/creator/monetization pattern audits.
- Canonical and generated visual/audio idea banks, each with separate heuristic ranking artifacts.
- A retention evidence atlas and proposed event taxonomy.
- Future Roblox concept/opportunity collections.

The existing research synthesis explicitly distinguishes official platform metrics from interpretation, and heuristic idea rankings from measured player preference. The current retention plan correctly separates D1/D7/D30 cohorts from visits, CCU, favorites, views and session length. No Ruined Season first-party retention, monetization, preference or cohort outcome is established in the reviewed corpus.

### Market implications (hypotheses, not requirements)

1. The first session must communicate the asymmetric fantasy, role and first meaningful action quickly. A long or confusing lobby sequence risks losing new players before the core loop.
2. A match should create a complete story arc with a legible beginning, escalation, climax and outcome. This supports player satisfaction and creator storytelling, but requires playtest validation.
3. Map identity, threat silhouettes and danger telegraphs must remain readable on mobile-sized screens and across audio/accessibility settings.
4. Social continuity, party rematches and role variety are plausible retention levers. Measure them rather than assuming they work.
5. Content variation should deepen replayability without creating unfair randomness or unbounded production costs.
6. Cosmetic monetization must not compromise gameplay readability, threat telegraphs, accessibility or fair counterplay.

### Evidence gaps

- No actual Ruined Season D1/D7/D30 cohort data.
- No validated first-session funnel or match completion/rematch data.
- No controlled visual/audio preference tests on target devices.
- No measured creator conversion or attributable acquisition data.
- No verified competitor private retention/LTV data.
- No live product catalog, receipts, approved pricing or revenue data.
- No complete playtest evidence for match fairness, role satisfaction, solo viability or social continuity.

The next research cycle should turn these hypotheses into test cards with population, variant, metric definition, sample/decision threshold, guardrails and owner approval before running experiments.

## 2.3 Portfolio extraction boundary

The following can inform future games only after explicit transferability review:
- Server trust boundaries, state-machine discipline, idempotent transactions, dependency-graph validation, data lifecycle separation, cohort measurement and production acceptance gates are plausible reusable principles.
- Ruined Season's named maps, Warden/Disaster Controller roles, survival loop, objective graphs, map-specific hazards, economy values, lore, aesthetic palette and Roblox-specific service wiring remain Project 001 material unless a second project demonstrates a real reuse case.
- The visual/audio idea banks may inform general creative methods, but their Ruined Season-specific selections and rankings must not be copied into a future game's art direction without a fresh brief and validation.


## 5.1 Current Roblox platform guidance refresh — reviewed 2026-12-26

This section rechecks platform-specific assumptions against current Roblox Creator Hub documentation. Platform documentation describes current service behavior; it does not approve Ruined Season design choices or prove the code is correct.

### Security and client/server boundary
- Roblox states that data sent by a client must be validated on the server, including RemoteEvent/RemoteFunction arguments and interactions such as ProximityPrompt. Validation should include permission/context and expected object class/location, not merely data type.
- Roblox's server-authority guidance describes the server as the source of truth for state, with clients reporting inputs; the feature is an engine netcode model distinct from the broader principle of server-owned game rules.
- Ruined Season's WaitingRoomServer demonstrates a useful request-adapter baseline: an allowlisted action schema, rejection of extra keys, profile-loaded gate, server-side authorization, bounded values and per-action rate limiting. The current project has no production gameplay interaction adapter/client runtime, so do not generalize this coverage to future combat, inventory, crafting, shelter or objective remotes.

Sources:
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Security and cheat mitigation tactics](https://create.roblox.com/docs/scripting/security/security-tactics)
- [Server authority model](https://create.roblox.com/docs/projects/server-authority)

### Persistent and ephemeral data
- Roblox DataStores are the persistent cross-session store; every place in an experience can access the same DataStore. MemoryStores are intended for high-throughput, low-latency temporary data that expires and is not durable.
- UpdateAsync is safer than unconditional SetAsync for concurrent writers, but consumes both read and write request budgets. Its callback cannot yield and may be invoked again during conflict resolution. A failed request does not always prove that no backend write occurred; state may need a follow-up read to reconcile.
- Ruined Season's PlayerDataService and the new MatchRecordRepository use UpdateAsync, which is directionally appropriate for contention. They still need fencing, operation ordering, error-state reconciliation, bounded retries and recovery tests before production reliance.
- Do not move player profiles or durable reward obligations into MemoryStore. Consider MemoryStore only for short-lived cross-server coordination after a measured need and explicit expiry/failure design.

Sources:
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)
- [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [Data store versioning, listing and caching](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching)

### Secure teleport and reserved-server transfer
- TeleportAsync is server-only. ReservedServerId routes a group to the same reserved server when the same ID is reused.
- TeleportData is visible to the client and can be manipulated. It must carry only non-secret routing hints; secure currency, inventory and authoritative state must come from trusted server storage.
- Ruined Season's MatchBackend sends LobbyId and MatchId as lookup hints. MatchArrivalService verifies source place/game identity, reserved-server context and roster/match identity through the durable MatchBackend record before admission. This is a strong architecture direction; it still requires failure-injection and live teleport tests.
- The reserved-server access model in Creator Hub must be checked against published place settings before launch. The reviewed source has zero PlaceId sentinels, so no live transfer can be considered verified.

Sources:
- [Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers)
- [Player join data and source identity](https://create.roblox.com/docs/reference/engine/classes/Player)

### Developer-product receipt handling
- Roblox recommends ProcessReceipt for developer-product grants, rather than the purchase-finished prompt event. A purchase handler should record the PurchaseId and grant idempotently before acknowledging it.
- The receipt callback must have one owner per server execution context. Roblox notes that the same receipt may be processed on two servers at once, unresolved receipts are retried when the player rejoins or initiates another purchase, and failed acknowledgement is not simply a timed retry loop.
- Ruined Season's MonetizationService is designed as the single receipt owner within each place server, and PlayerDataService records receipt identity in the profile. The catalogs are empty and actual IDs/grants are not approved. Cross-place behavior and concurrent receipt replay still need integration tests against the real experience.
- Keep receipt history durable and make the grant operation idempotent. Never assume one callback invocation or a stable callback order.

Sources:
- [MarketplaceService receipt processing](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [Developer products](https://create.roblox.com/docs/production/monetization/developer-products)
- [Player data and purchasing systems](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)

### Native matchmaking versus custom lobby flow
- Roblox's matchmaking documentation describes eligible-server filtering and scoring across characteristics such as player age, language, skill and gameplay preferences. The service filters out full, private, reserved and shutting-down servers before scoring candidates.
- Ruined Season currently implements its own host-led lobby, private invitations, readiness, map vote and reserved-server transfer. This custom flow has real game-specific responsibilities and is not automatically replaced by native matchmaking.
- The design review should explicitly compare native matchmaking, custom party/lobby semantics and any hybrid option. A future native-matching integration should be considered only where its eligibility/scoring improves player grouping without weakening host control, party continuity, asymmetric role fairness or the exact reserved-server transfer contract.

Source:
- [Roblox matchmaking](https://create.roblox.com/docs/matchmaking)

### Discovery, retention and analytics
- Roblox's current Recommended for You documentation separates retrieval from ranking. It identifies play-through rate, first-play bounce rate, play days per user and playtime per user among the important signals; signal definitions and relative importance can change.
- The discovery ranking stage uses organic users acquired from the Recommended for You surface. Other acquisition sources should be analyzed separately rather than mixed into the RFY ranking cohort.
- Creator Analytics defines D1, D7 and D30 retention through user cohorts based on first-play dates. Recent cohorts may not yet have mature D7/D30 values. It also exposes down-funnel cohort metrics such as playtime and revenue per user.
- For Ruined Season, build an instrumented funnel before launch: impression → play-through → first join → first actionable moment → lobby formation → match admission → first objective → match completion → return. Segment by acquisition source, platform/device, party size, map and role. Track disconnect/transfer failures and fairness signals, not just revenue.
- No Ruined Season retention, acquisition, engagement, monetization or player-satisfaction outcome is established in the current vault. The existing competitor and public platform datasets are reference evidence, not private game telemetry.

Sources:
- [Discovery](https://create.roblox.com/docs/discovery)
- [Discovery FAQ](https://create.roblox.com/docs/discovery-faq)
- [Retention analytics](https://create.roblox.com/docs/production/analytics/retention)
- [Get started with analytics](https://create.roblox.com/docs/production/analytics/get-started)
- [Analytics](https://create.roblox.com/docs/production/analytics)

### Performance and device coverage
Roblox recommends a continuous identify → improve → monitor optimization loop. Ruined Season should set explicit mobile-first budgets for map streaming, memory, rendering, network traffic, audio event rate, replicated state and server frame time before the content volume expands. There is no measured performance baseline in this audit.

Source:
- [Roblox performance optimization](https://create.roblox.com/docs/performance-optimization)

## 5.2 Research interpretation and product implications

The design and research corpus already contains extensive concept banks, competitor snapshots, retention atlases, visual/audio heuristics and generated asset briefs. Its value is primarily as a hypothesis and production-planning library. The project does not yet have player tests, live telemetry or measured asset preference, so:
- Do not select features solely because a heuristic rank is high.
- Do not translate public activity or competitor estimates into private retention projections.
- Do not monetize unproven utility or competitive advantage. The current proposed cosmetic/presentation-only boundary and owner-approval status remain in the Products authority documents.
- Validate the first-session loop before expanding the content and cosmetic catalogue.
- Define a controlled experiment, cohort, success metric, sample size and decision rule before claiming uplift.

## 5.3 Current code identity migration — vault commit 96800b83778b33e78a07eedb448304ef10d515a3

The current Ruined Season code snapshot has been renamed within the canonical vault:
- Project mappings now use `RuinedSeason` and `RuinedSeasonServices`.
- Runtime folders/locks, remotes, player attributes, map instance prefixes and module headers now use Ruined Season naming.
- The two legacy audio prototype filenames were renamed to `RuinedSeasonAudioController.lua` and `RuinedSeason_SoundDesignCatalog.lua`; catalog paths now point to the current names while preserving original source paths.
- The only remaining old-name runtime references are deliberate compatibility exceptions: the three persistent DataStore keys and the fallback map folder `AfterlifeMaps`. These are documented in [[Games/Project 001 - Ruined Season/Source Code/README]].
- No game-specific data-store key was renamed. No runtime feature behavior was intentionally changed beyond internal identifiers and the map-folder default/fallback.

No Luau syntax check, automated tests, Roblox Studio execution, teleport test, receipt replay test, live gameplay session or release verification was performed after the rename.



## 5.4 Precision notes from current Creator Hub verification — 2026-12-26

This addendum sharpens the operational caveats after checking the current reference pages directly.

### UpdateAsync and per-key mutation ordering
Roblox documents that:
- The UpdateAsync transform callback cannot yield.
- UpdateAsync counts against both read and write request budgets.
- The transform function may be called more than once while the engine attempts to save a value or until the callback cancels the write.
- UpdateAsync is safer than SetAsync when multiple servers may mutate the same key, but it is slower and uses both request budgets.

Ruined Season should keep transform callbacks deterministic, bounded and free of side effects that would become unsafe if repeated. A per-user serial queue remains a useful design requirement because lease checks alone do not order concurrent local writes/cache publication. Roblox's player data/purchasing example describes a per-key request queue with retries/backoff as one reference implementation pattern; it is guidance, not a mandate to adopt that exact wrapper.

Sources:
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [GlobalDataStore:UpdateAsync](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore)
- [Implement player data and purchasing systems](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)

### MemoryStore and retry semantics
MemoryStore is explicitly temporary, high-throughput, low-latency storage. Items expire, and TTL/quota behavior must be part of the design. A MemoryStoreQueue consumer can process the same item more than once if a DataStore update or queue removal fails; this reinforces the need for idempotent consumers and durable acknowledgements.

Sources:
- [Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)
- [MemoryStoreQueue](https://create.roblox.com/docs/reference/engine/classes/MemoryStoreQueue)
- [Choose between cloud services](https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores)

### Developer-product receipt behavior
The current MarketplaceService reference states that ProcessReceipt should be assigned once in a single server-side Script and should handle all developer products. Unresolved receipts are invoked when a player joins or successfully initiates another purchase; there is no time-based retry mechanism. A purchase's callback can run on two different servers at the same time if a player changes servers before the first call returns. Even after PurchaseGranted is returned, backend recording may still fail and the receipt can remain unresolved.

Implication for Ruined Season:
- The existing one-owner MonetizationService pattern is a good starting boundary.
- Grants must be durable and idempotent by PurchaseId across servers, not just within one in-memory process.
- Do not treat a local successful grant call as proof Roblox has acknowledged the receipt.
- Add tests for concurrent same-PurchaseId callbacks, player departure, rejoin, DataStore throttling, profile lease loss and a successful grant whose acknowledgement remains unresolved.

Source:
- [MarketplaceService — ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)

### Discovery measurement boundaries
Roblox currently describes Recommended for You as two stages: retrieval and ranking. Ranking signals are based on users who organically joined from Recommended for You. Other acquisition channels such as ads, search, friends and social sharing can help a game enter consideration, but their acquired users are not included in the RFY ranking cohort. The published key signals include play-through rate, first-play bounce rate, play days per user and playtime per user, with intentional co-play, qualified sessions and spend signals also relevant. Roblox notes that the signal set and relative influence can change.

Implication for Ruined Season:
- Instrument acquisition source before launch.
- Separate RFY organic cohorts from paid, friend, search, notification and creator/social acquisition.
- Do not claim that all-source D1/D7/D30 directly measures RFY performance.
- Preserve both broad product-health cohort retention and RFY-only discovery cohorts.

Sources:
- [Discovery](https://create.roblox.com/docs/discovery)
- [Discovery FAQ](https://create.roblox.com/docs/discovery-faq)
- [Retention analytics](https://create.roblox.com/docs/production/analytics/retention)

### Server authority is not identical to a server-only input loop
Roblox distinguishes the broad security rule that the server owns game rules and critical state from its Server Authority netcode model. The latter also uses client prediction, reconciliation, rollback and resimulation to compensate for latency. Ruined Season should keep gameplay decisions authoritative and remote inputs untrusted, but any later adoption of the engine Server Authority feature needs a separate movement/combat latency, prediction and rollback design. Do not equate "server-authoritative" with "clients wait for a round trip before every action."

Sources:
- [Security and cheat mitigation tactics](https://create.roblox.com/docs/scripting/security/security-tactics)
- [Server authority model](https://create.roblox.com/docs/projects/server-authority)
- [Client-server runtime](https://create.roblox.com/docs/projects/client-server)


## 5.5 External market and platform evidence delta

The detailed dated source review is in [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]]. The most relevant additions are:
- Roblox Replay (published 15 December 2026) places horror seventh among 2026 search queries (+24% YoY), reports about 18 new experiences tried and 26 total played per month on average, and more than 3B monthly hours played with friends. These are platform-level observations, not Ruined Season forecasts.
- GameAnalytics' 2026 report covers 500+ experiences at 1M+ MAU; median D1/D7/D30 are 10.3%/1.6%/0.5%, while median per-game daily session length is 9.8 minutes. Device coverage (44% PC+mobile) comes from a different 17,000+ integration pool. These are selected mature-game benchmarks, not new-launch targets.
- Current Roblox guidance reinforces server validation for remotes and world interactions, UpdateAsync constraints/budgets, non-secure teleport data, receipt concurrency/retry caveats, and the availability of native server matchmaking.
- The project's custom host-led lobby and reserved-server flow may still be justified by party and asymmetric-role requirements, but the native/custom/hybrid choice should be evaluated against the approved player-party and match policies.
- The next product research step is validated first-session/role-comprehension/threat-readability/co-play testing, not another large concept-bank expansion.

No project-specific product decision, player count, monetization policy, match policy or runtime architecture is approved by this research update.


## 5.6 Asymmetric horror competitive positioning

The latest comparator study is [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]]. Its main conclusion is that 1-vs-all horror is an existing Roblox category. Official listings for Forsaken and Violence District describe survivor teams opposing a killer; Roblox has also presented Monster in the Mansion as an asymmetrical survival-horror title for its winter 2026 slate.

The V1 differentiation hypothesis is a five-map/two-pillar portfolio: three embodied monster hunters (Warden, Bellman, Breaker) and two player-controlled environmental systems (Tempest, Wildfire). Each pillar must offer a distinct player promise and distinct Survivor decision grammar. This is positioning/design intent, not validated market advantage. Test player comprehension, mode distinction, perceived fairness, solo experience and rematch choice before treating it as a product advantage.

The Roblox creator spotlight for 99 Nights in the Forest provides a useful production lesson: a small team can learn quickly through bounded iteration, update rituals and uncoached player observation. The creators specifically described the challenge of balancing casual and highly optimized play styles. This supports a validation method, not copying the game's survival loop or release cadence.


## 5.7 Integrated Wave 20 market, discovery and competitor implications — 26 December 2026

The current evidence is consolidated in:
- [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]] — Roblox Replay methodology, current Home Recommended for You (RFY) semantics, cohort separation and project measurement plan.
- [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]] — official Roblox listing spot-check and testable positioning hypotheses.
- [[Research/00 - Research Authority and Evidence Map]] — authority, dates, evidence classes and limits.
- [[Development Intelligence/Transferability and Lessons Library]] — transferable lesson DI-LESSON-0026.

### 5.7.1 Evidence that is useful, with its boundaries

| Evidence | What it supports | What it does not prove |
|---|---|---|
| Roblox's 2026 Replay reports horror as the seventh-most-searched query, up 24% year over year. Search analysis covers Jan 1–Oct 31, 2026 and top-search analysis uses a 1% random sample. | Horror is visible in Roblox-wide search behavior during the measured window. | Ruined Season demand, market share, likely CCU, acquisition cost or commercial success. |
| Replay reports roughly 18 new games tried and 26 total games played per player each month across four or more genres. | A crowded choice environment makes an accurate promise and clear first session important hypotheses. | That every player behaves this way or that short sessions alone cause churn. |
| Replay reports more than 3B monthly hours played with friends. | Co-play is a substantial platform behavior worth designing and testing. | Ruined Season party conversion, friend retention or solo viability. |
| June 2026 Roblox discovery update and current Creator Hub docs describe PTR, first-play bounce, and D1 / D2–7 / D8–28 signals for organic Home RFY users. | A clear measurement model for organic Home acquisition and subsequent cohort behavior. | A project ranking target, a guarantee of distribution, or equivalent behavior for ads/search/friend sources. |
| Official Forsaken and Violence District descriptions show existing survivor-versus-killer objectives, timer/escape loops and limited counterplay. | The basic 1-vs-all structure is an established category convention. | Their private satisfaction, fairness, retention, balance or current active population. |
| The current Forsaken and Violence District page captures rendered “There are currently no running experiences.” | A dated observation about those page renders only. | A market signal, shutdown claim, or reliable activity/CCU estimate. |

Roblox's Replay article was published 15 December 2026. Its headline platform-scale DAU/hour figure is footnoted as of 30 September 2026; search activity covers 1 January–31 October 2026; the 83% U.S. Gen Z socializing statement comes from a separately described survey, not the entire Roblox population. The article's AI-tool usage figure is observational and is not causal evidence of success. Preserve these source windows whenever the statistics are reused.

### 5.7.2 Product hypotheses and validation

**Hypothesis A — the two survival pillars can be understood as distinct experiences.** Monster survival uses embodied hunting, pursuit, attack commitment and recovery; disaster survival uses forecasting, environmental pressure, infrastructure restoration and route management. Validate the distinction across all five maps, including the Warden/Bellman/Breaker and Tempest/Wildfire, rather than assuming it from the concept description.

**Hypothesis B — first-session clarity protects the discovery promise.** The selected mode, player role, immediate objective, available counterplay and first useful action should be understandable without developer coaching. Validate the path from discovery presentation to mode selection, join, role assignment, first objective and first threat interaction.

**Hypothesis C — co-play value depends on working lifecycle systems.** Party invite/join, host continuity, mixed-experience roles, disconnect/rejoin and post-match continuation must work in the actual runtime before co-play can be claimed as a product strength.

**Hypothesis D — accessibility is part of readable counterplay.** Gameplay-critical threat warnings and objective information need audio-independent alternatives, readable visual cues, reduced-motion options and touch/controller parity. A competitor's flashing/audio warning is a risk signal to examine, not a style reference to copy.

For future uncoached tests:
1. Before joining, ask what the player expects from the selected mode and what role they think they may play.
2. During the first session, observe the first wrong interpretation, stalled decision, failed interaction, threat read and self-correction.
3. At the end of a complete match, ask what decision mattered, what felt unfair/confusing and whether they would replay the same or other mode.
4. Analyze the two modes, player roles, party sizes, device/input and network conditions separately where the sample supports it.

These are proposed methods, not completed tests. No numerical target or product requirement is created by this audit.

### 5.7.3 Current measurement truth

- Private Creator Analytics for Ruined Season: **not available in this review**.
- Live acquisition source mix and RFY cohort metrics: **not measured**.
- First-play bounce, first meaningful action and role/mode comprehension: **not measured**.
- Mode preference, perceived fairness, co-play and rematch intent: **not measured**.
- Retention, monetization and cohort outcomes: **not measured**.

When the game is operational, preserve the RFY cohort boundary. PTR and first-play bounce refer to first-session users organically acquired from Home RFY. D1, D2–7 and D8–28 track that original acquired cohort's later behavior, even if users return through another surface. Search, ads, social/external and friend/private-server acquisition must remain distinct in the project's analytics interpretation.

### 5.7.4 Build priority remains engineering-first

The market evidence does not change the current P0 sequence:
1. Close the profile lease fencing and per-user ordered persistence design.
2. Establish one durable match/transfer/result persistence owner.
3. Resolve departure, immutable result and disconnected-player reward delivery.
4. Compose and fault-test the entire MatchPlace runtime lifecycle.
5. Implement and validate a complete map/objective/gameplay vertical slice with trusted interaction adapters.
6. Complete client/shared runtime, accessibility and device/network behavior.
7. Instrument analytics only once event semantics and server-authoritative outcomes are defined.
8. Conduct uncoached tests and mature cohort analysis before positioning or retention claims.

**Authority:** this section is a research synthesis and validation plan. It does not alter the approved specification, set player count/role ratios, approve mechanics, authorize spending, create live monetization IDs, or approve release.


## 5.8 Historical source research archive and evidence preservation — 26 December 2026

The [[Research/Legacy Source Archive/README - Legacy Source Research Archive]] now preserves the 52 notes (49–100) referenced by the imported source snapshot README. The archive adds substantial historical detail around profile lease fencing, ordered persistence, durable reward outbox, MatchPlace composition and recovery, trusted gameplay transactions, maps/objective graphs, threat counterplay, cross-platform client/accessibility, monetization/privacy/analytics, competitors and V1 release gates.

This is a preservation and reconciliation input, not a new requirements baseline. The 52 files were initially copied with exact blob matches to the historical source commit; one note's old cross-repository links were subsequently normalized to in-vault paths. The archived notes remain subject to semantic comparison against current canonical contracts, code, specifications and the 98 current-corpus research records. Historical proposals do not approve mechanics, role ratios, monetization, release criteria or owner decisions.

**Current audit precedence:** use the current Ruined Season project specification, owner decision register, current API/architecture contracts, canonical vault source and implementation traceability matrix. Promote only still-valid findings with current evidence and explicit traceability. Preserve the archive unchanged except for documented navigation repair.


## 5.9 Current vault source re-audit and platform-policy delta — 26 December 2026

**Authority:** the source inspected below is the canonical Obsidian vault code. The former game repository is historical import provenance only. This is static source reading; no code was changed or executed.

### 5.9.1 Exact source re-audit

| Source module | Current source fact | Consequence |
|---|---|---|
| MatchPlaceBootstrap.server.lua | Constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It never requires, constructs or starts MatchRuntimeService or the MatchService/gameplay graph. | Roster arrival is not a composed running match. The existing MatchRuntimeService module is not live simply because it exists in the source tree. |
| MatchRuntimeService.lua | Exists and subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving only when Start is called. PlayerRemoving is acted on only after _started. | A roster member leaving before all profiles load can leave readiness unresolved. No durable abort/return owner is wired. |
| PlayerDataService.lua | Durable SessionLock contains JobId and ExpiresAt, not an acquisition LeaseToken/LeaseGeneration. | A JobId match cannot distinguish successive acquisitions in one server. |
| PlayerDataService local session generation | The process-local generation cancels/stops a heartbeat loop; it is not persisted and is not checked by every durable mutation. | It is not a distributed fencing token and cannot protect a delayed release/mutation against a replacement acquisition from the same JobId. |
| PlayerDataService update path | Each call may issue UpdateAsync with fixed three attempts; no per-UserId FIFO spans load, renew, purchases, rewards, spend, release and cache publication. The owned-session check captures time before the yielding request and compares JobId/expiry. | Same-key ordering, current lease proof, uncertain writes and stale cache publication remain P0 design gaps. ReleaseProfile clears local maps even when durable release returns failure. |
| RewardService.lua | Constructor requires injected RewardPolicy, but no RewardPolicy module is present or constructed by MatchPlace bootstrap. AwardMatchRewards consumes a mutable match snapshot and requires the profile writer to have a loaded session. | RewardService is not a durable immutable-result pipeline; departed participants cannot be reliably granted after profile release. |
| MatchService.lua | ResolveMatch asks RewardService to award the roster before setting Outcome and entering Results. Retries live in MatchService process memory. | A transient grant failure can block Results; immutable Result + RewardPlan + GrantDeliveryLedger must be committed independently under the P0-E proposal. |
| MatchBackend.lua / MatchRecordRepository.lua | MatchRecordRepository now owns AFTERLIFE_MatchTransfers_v1, L_<LobbyId>, GetAsync/UpdateAsync and same-LobbyId in-process FIFO; MatchBackend delegates reads/writes. | Phase A extraction is partial: transform callbacks remain in MatchBackend; retry/revision/attempt correlation/unknown-write recovery remain open. No dual writer or schema migration was introduced. |
| MapVoteService.lua | Vote state and finalize/cancel APIs are keyed by LobbyId; there is no VoteId/VoteRevision. | A stale delayed finalize callback can target a later vote for a reused LobbyId. |
| ObjectiveService.lua | Validates player membership, roster, state, role, positive amount and interaction dedupe/capacity. UpdateProgress still accepts caller-supplied progress amount and has no server-authored world-interaction proof. | A trusted map/prompt/target/range/line-of-sight/cooldown adapter remains missing. Final escape is still one match-level boolean, not individual escape outcomes. |

### 5.9.2 Current P0 alignment

1. **Profile ownership:** P0-K remains the canonical target for LeaseToken + LeaseGeneration, exact-token renew/mutate/release, a per-UserId FIFO and one coordinated shutdown path. Current source does not implement this target.
2. **Transfer ownership:** P0-A remains the proposal for MatchBackend facade plus one MatchRecordRepository writer. OD-001/OD-002 and related migration choices remain Pending.
3. **Results/rewards/returns:** P0-E is the current proposal for one MatchResultsRepository aggregate per MatchId containing immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger. Do not revive the old standalone RewardOutboxRepository as a second V1 authority.
4. **MatchPlace composition:** P0-I/P0-D govern consumer-before-producer wiring and the readiness barrier. MatchRuntimeService must be constructed and started before MatchArrivalService starts, but the exact graph and failure/abort policies are not owner-approved.
5. **Gameplay authority:** P0-C/P1 threat-combat-map contracts govern trusted interaction, objective event ingestion, individual participant state and manifest mapping. These systems are not implemented by ObjectiveService alone.

### 5.9.3 Platform-policy update

Roblox's current documentation confirms:
- DataStore retry calls should be ordered per key; transient failures use bounded exponential backoff with jitter; an error response can leave the backend write outcome unknown; UpdateAsync is the multi-writer read-modify-write tool and callbacks cannot yield.
- Player-to-player back-and-forth text in under 60 seconds must use TextChatService. Fixed gameplay-intent preset phrases are a limited alternative, not a way to recreate free-form chat; Roblox's preset rules require filtered, finite, clearly labeled presets, a 10-second send rate limit and no more than 12 presets.
- Editable player text visible to others must be filtered and rate-limited to at least one minute per player, and cannot support reply chains outside TextChatService.
- Content-rating answers must reflect the most mature content players can encounter and its frequency. Fear, including horror intensity/frequency, and violence against humans/non-humans (including monsters) must be disclosed accurately.
- MarketplaceService documents both ProcessReceipt and BindReceiptHandler. Developer Products guidance still explicitly directs creators to ProcessReceipt; BindReceiptHandler is an alternative with filtered/catch-all handling, precedence and fallback behavior. The current source remains on ProcessReceipt. OD-050 still governs whether and how to standardize this path; no migration is made by this research.

Sources are linked in [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]], section 14.

### 5.9.4 Truth boundary

The source review is static. No Lua/Luau parser, automated tests, Studio, multiplayer session, purchase receipt, data-store outage simulation, content-rating questionnaire, chat flow or live analytics were exercised. Source module presence is not system composition or runtime proof. These findings change no owner approval or release status.


## 12. Owner-approved five-map scope update — 2026-12-27

OD-063 and OD-064 supersede the earlier two-map/minimum-roster statements in this historical audit:
- Five V1 map/threat combinations are approved for content scope: Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker, Forgotten Valley/Tempest and Cinderline Ridge/Wildfire.
- Every map must support one Survivor versus one human-controlled controller. Required objectives and counterplay must work with one Survivor.
- Larger team sizes, maximum Survivor count, role ratios and additional simultaneous threat controllers remain pending under OD-060.
- Legacy LobbyPolicy/LobbyService and MatchService/MapLoader source still reflect a two-map and 8–12 capacity/role baseline. These are source facts, not proof of compliance with OD-063/OD-064. The runtime integration backlog records the required migrations.

See [[Development Intelligence/Deep Research - Ruined Season Five-Map V1 Scope Expansion 2026-12-27]], [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].


## 13. Current owner-approved scope clarification — 2026-12-27

This audit's original two-map and larger-lobby statements are historical. OD-063 approves five dedicated V1 map/threat combinations across monster survival and disaster survival. OD-064 approves one Survivor + one human-controlled controller as the minimum supported match start on each map. Neither decision approves a maximum Survivor population, larger team ratio, AI replacement, simultaneous multi-threat match or numerical balance.

See the current Project 001 map portfolio and five-map runtime integration backlog for the authoritative scope and implementation gaps.


## 14. Final owner-decision correction — 27 December 2026

The earlier statements in this audit that OD-060 was Pending are historical and superseded. The current canonical owner register is **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves the two-player 1+1 start floor and scale-up beyond it; exact maximum population, role ratio, additional human-controller policy and scaling curve remain TBD. OD-061 establishes [[Art/Ruined Season Art Direction Bible]] as governing authority. OD-062 establishes [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]] as separate authorities. The source's legacy 8–12 bounds and two-map implementation remain runtime blockers, not approved design policy.
