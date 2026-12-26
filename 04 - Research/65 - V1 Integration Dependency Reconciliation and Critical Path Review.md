# AFTERLIFE V1 Integration Dependency Reconciliation and Critical Path Review

Date: 2026-12-26
Wave: 48
Status: GitHub-only source-to-vault static reconciliation
Scope: V1 dependency graph, integration ownership, critical path, readiness evidence, release gates
Game source reviewed on `main`:
- `README.md` — blob `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345`
- `src/match/MatchPlaceBootstrap.server.lua` — blob `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`
- `src/server/WaitingRoomBootstrap.server.lua` — blob `4c62d1f01f605fed2f431e532476ab82460f7cc8`
- `src/server/Services/MatchBackend.lua` — blob `d4d8e581b1ebe3cde596a06b159c9cc747c73732`
- `src/server/Services/MatchCoordinator.lua` — blob `f920868092cd3fde3b323773463f258792b4d814`
- `src/server/Services/PlayerDataService.lua` — blob `39db028aaa85765a59c258b491f8d1ef3152cce1`
- `src/server/Services/RewardService.lua` — blob `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`
- `src/server/Services/MonetizationService.lua` — blob `0b28a7635a68b47e08b1a06be74638eefd1d7eec`

Vault design baseline: Waves 32–47, especially 39, 42–47; dashboard is the authoritative accumulated status index at review time.

## 1. Executive decision

The V1 critical path is not "write more isolated services." It is to close the cross-system contracts and then compose a complete, observable, recoverable two-place experience with actual map content, client presentation, approved economy, and published platform configuration.

The current codebase is a multiplayer foundation, not a complete or production-ready V1. README says this directly. The current MatchPlace bootstrap starts transfer admission, profile sessions, and receipt processing, but not the match gameplay dependency graph. The monetization service is present but its catalog is empty; receipt infrastructure is not active monetization. The actual maps and gameplay content are absent. These are release blockers, not polish tasks.

This wave reconciles the accumulated architecture into a dependency order and evidence-based release gate. It does not approve implementation, test, Studio, deployment, or playtesting. The user's standing constraint remains: no testing and no source implementation; continue authoring and updating design artifacts only. Human playtesting remains deferred until V1 is fully functional, operational, monetized, and explicitly authorized.

## 2. Readiness vocabulary

Every capability must be assigned exactly one evidence-backed state:
- **Designed** — a reviewed architecture/API contract exists.
- **SourcePresent** — relevant code/content files exist in the repository.
- **Integrated** — the owning bootstrap and runtime dependency graph actually compose it.
- **Configured** — real platform IDs, catalogs, assets, permissions, and policy values are supplied.
- **OperationallyObserved** — authorized live operational evidence shows it works under real platform conditions. No such claim is made in this review.
- **Recoverable** — failure, restart, partial commit, and shutdown states have owned reconciliation paths.
- **ReleaseAccepted** — owner accepts the evidence and unresolved risk for V1.

These are cumulative maturity gates, not synonyms. SourcePresent never implies Integrated; Integrated never implies Configured; Configured never implies OperationallyObserved.

## 3. Source-to-runtime reconciliation

### 3.1 LobbyPlace

**Source present / partially integrated:**
- LobbyService and MapVoteService are constructed by WaitingRoomBootstrap.
- MatchBackend and MatchCoordinator are constructed and injected into the waiting-room adapter.
- WaitingRoomServer adapter is started.
- PlayerDataService and PlayerProfileSessionService are started.
- MonetizationService is started as the receipt owner.

**Not release-ready:**
- Place IDs are zero sentinels and intentionally block operational startup.
- Transfer process-restart discovery/operator disposition remains incomplete.
- MatchBackend LaunchRequested remains ambiguous across process crash; MatchCoordinator's reconciliation watchers are process-local.
- Lobby close/member departure during transfer, retention/pruning, vote cleanup, no-vote behavior, AllReady policy, and group continuity decisions remain unresolved.
- Bootstrap cleanup suppresses per-service Destroy errors; no aggregate ShutdownReport exists.
- Shared correlation/incident/recovery ownership is not integrated.

### 3.2 MatchPlace

**Source present but runtime composition absent:**
- MatchArrivalService validates admission against transfer records.
- PlayerDataService, PlayerProfileSessionService, and MonetizationService are constructed and started.

**Not composed by current MatchPlaceBootstrap:**
- MapLoader.
- RoleHistoryStore and RoleService.
- ObjectiveService.
- RewardService.
- MatchService.
- MatchRuntimeService.
- Map-owned OutcomePolicy / EscapeSession.
- Threat gameplay controller.
- Survivor inventory/resource/crafting/shelter/condition services.
- Match settlement/progression event pipeline.
- Client match presentation and return flow.

The source bootstrap itself confirms this narrow composition. README independently says the full MatchPlace runtime is not integrated.

### 3.3 Persistent profile/economy

Source present:
- PlayerDataService and PlayerProfileSessionService.
- Experience, Level, fixed Stats, currency, cosmetics, reward transaction and receipt maps.
- RewardService with injected RewardPolicy.
- MonetizationService with ProcessReceipt and gamepass lookup.

Still blocked:
- RewardPolicy is absent/unapproved.
- XP grants update Experience but do not derive Level.
- Reward transaction replay checks Type rather than the complete original grant fingerprint.
- Purchase receipt replay checks ProductId rather than the full catalog/grant fingerprint.
- Progression/achievement event source is undefined.
- Catalog is empty; no verified published developer product/gamepass IDs or benefit application.
- Persistent profile lease generation, ledger bounds, and shutdown/recovery concerns remain cross-referenced from Waves 32/42/46.

### 3.4 Content/client

Not present as a complete V1 layer:
- Actual Forgotten Valley and Hollow Forest map models and immutable manifests.
- Trusted world interaction adapters and map-specific objective definitions.
- Server-owned escape records and explicit map outcome policies.
- Warden and Disaster Controller abilities, counterplay, and fallback policy.
- Survivor resources, inventory, crafting, construction, shelter, condition, and rescue loops.
- Day/night and Blackout runtime.
- Complete client UI/controller layer for lobby, match, objectives, inventory, threat controls, results, rewards, and return.
- Personal homes, if retained in V1 scope, require a separate approved persistent-world design and cannot be assumed as a minor extension.

## 4. Canonical dependency graph

The sequence below is dependency order, not a promise of delivery date.

### Gate A — Product and policy closure
Resolve:
- Canonical roster (current 8–12 architecture versus legacy 5–9 GDD).
- Match phase state machine and map timing authority.
- AllReady versus alternate start policy, no-vote behavior, vote tie behavior.
- Missing arrivals, transfer cancellation, rejoin, disconnect and match cancellation policies.
- Map-specific survivor/threat victory and escape cardinality.
- RewardPolicy, LevelCurve, cosmetic catalog, receipt catalog and approved monetization benefits.
- AI threat fallback, if required.
- V1 scope for persistent homes, seasons, leaderboards, and other post-core features.

Exit evidence: versioned owner decisions and policy contracts; no silent defaults for unresolved decisions.

### Gate B — Durable multiplayer and profile integrity
Resolve and contractually close:
- Unique durable lease token/generation and exact worker ownership.
- Profile load/renew/release/reconnect fencing.
- Immutable transaction and receipt fingerprints.
- Bounded ledger/retention and migration/quarantine policy.
- Transfer launch claim ownership and stale callback fencing.
- Process-restart enumeration and durable recovery-case index.
- Per-user retry lease owner tokens and arrival-authoritative reconciliation.
- Role-history multi-key crash recovery and terminal idempotency retention.

Exit evidence: approved data/transfer/role contracts and explicit recovery state machines. Do not treat current partial implementation as closure.

### Gate C — MatchPlace integration architecture
Define the one authoritative composition root and dependency order:
1. Validate runtime place/universe/configuration.
2. Construct shared persistent profile and verified admission dependencies.
3. Admit and freeze the exact match roster.
4. Load and validate immutable map manifest/content.
5. Initialize role history and commit role assignment.
6. Initialize participant lifecycle and match phase state.
7. Construct map objective graph and trusted interaction adapters.
8. Construct map-specific threat controller and survivor systems.
9. Construct MatchService and MatchRuntimeService with explicit lifecycle ownership.
10. Publish match readiness only after all mandatory dependencies are ready.
11. Run terminal outcome, escape verification, settlement, and cleanup.
12. Route participants to the approved return destination with idempotent journey state.

Exit evidence: complete dependency matrix with each service's constructor inputs, lifecycle owner, start barrier, failure disposition, and reverse-order cleanup contract. This review does not wire the runtime.

### Gate D — Map and gameplay content
For each map:
- Immutable versioned MapContentManifest.
- Required model/folder/asset inventory and content fingerprint.
- Objective DAG with reachability and failure/alternate path validation.
- Trusted server interaction adapters with bounded contribution.
- Per-player escape session and exact aggregate outcome policy.
- Threat control objectives, abilities, counterplay, phase rules, fairness budget, and fallback.
- Survivor resource, inventory, crafting, shelter, condition, rescue and extraction interactions.
- Day/night/Blackout timing and transition semantics.
- Spawn, safe zone, collision, streaming and cleanup ownership.

Exit evidence: every required V1 content reference resolves to an authored asset and approved policy. A manifest schema without actual content is not a complete map.

### Gate E — Player experience and journey
Define and compose:
- Lobby onboarding, party/invite, map vote, role disclosure, transfer status.
- Loading/admission and recoverable arrival failure states.
- Survivor and Threat HUD/control presentation.
- Objective, inventory, crafting, shelter, condition, and map event UI.
- Results, individual verified contribution, rewards, progression and achievements.
- Disconnect/rejoin/return states and failure messaging.
- Accessibility, device-safe controls, localization, performance budget and platform-compliant communication.

Exit evidence: every server-authoritative state has a corresponding player-facing state, loading/failure/empty state, and permitted command. UI never becomes authority.

### Gate F — Economy and monetization
- Approved reward and progression policies.
- Immutable match settlement manifests with per-player durable status.
- Purchase catalog with real verified product/pass IDs and immutable grant definitions.
- Receipt replay bound to exact grant/catalog fingerprint.
- Gamepass entitlement application and refresh/reconciliation.
- Cosmetic catalog, ownership/equip compatibility and presentation.
- Clear purchase disclosures, platform-compliant pricing/purchase UX, support diagnosis and refund escalation.
- No pay-to-win competitive advantage or coercive progression.

Exit evidence: all monetized items have verified IDs, server-owned benefits, receipt recovery, support path, and approved policy. A ProcessReceipt callback with an empty catalog does not satisfy this gate.

### Gate G — Production operations and recoverability
- Shared correlation/event schema and redaction.
- Durable recovery cases and restart enumerator.
- Incident severity/ownership/escalation runbooks.
- Read-only support and receipt diagnosis.
- Fenced, audited recovery actions; no generic admin remote.
- Shutdown coordinator and aggregate report.
- Bounded work draining and durable pending state.
- DataStore request budget/throughput awareness and retry jitter.
- Rollback, configuration, release ownership, and operational documentation.

Platform constraints to incorporate:
- Roblox documents a 30-second server wait for BindToClose callbacks; multiple callbacks execute in parallel. The shutdown design therefore needs one coordinated bounded budget, not independent assumptions that each callback receives 30 seconds.
- UpdateAsync transform callbacks can be invoked multiple times and cannot yield. All transforms must be deterministic, side-effect-free, and safe to replay.
- UpdateAsync consumes both read and write request budget. Operational recovery/Open Cloud tooling shares experience-level budget with game servers; recovery work must be rate-limited and prioritized.
- Failed writes can have unknown final outcome; verify authoritative state before replaying non-idempotent work.
- Roblox recommends ordered per-key persistence operations, transient retry with exponential backoff/jitter, and observability/alerting.

Exit evidence: approved operational runbooks, bounded recovery, evidence retention and ownership; no claim of production readiness until live evidence exists.

### Gate H — Release acceptance
Required evidence before the owner may declare V1 complete:
- All A–G gates accepted.
- Both places published and correct PlaceIds configured.
- Full two-place player journey is composed.
- Both maps contain complete playable content and outcome policies.
- Survivor and Threat loops are complete and readable.
- Profile/economy/progression/receipt recovery are coherent.
- Client presentation covers the complete journey.
- Monetization is active with approved catalog and support process.
- Production observability, incident, rollback and recovery owners are ready.
- Operational evidence is recorded and accepted by the owner.

Human playtesting remains after this gate only. This document does not authorize testing.

## 5. Cross-wave reconciliation register

| Domain | Primary references | Current disposition |
|---|---|---|
| Profile lease, schema, ledger | Waves 32, 42, 46 | Designed; source present; integrity/recovery closure outstanding |
| Transfer and lobby journey | Waves 33, 44, 47 | Partially integrated; restart recovery and owner decisions outstanding |
| Role history | Waves 34 and earlier role reviews | Source present; MatchPlace wiring and crash reconciliation outstanding |
| Objective graph/map content | Waves 34, 45 | Source present; content/adapters/escape authority missing |
| Match lifecycle/disconnect/rejoin | Waves 36, 44 | Source present in part; policy and runtime integration incomplete |
| Client protocol/presentation | Wave 37 | Designed; complete client layer absent |
| Production operations | Waves 38, 47 | Designed; tooling and operational evidence absent |
| V1 release gate | Wave 39 and this review | Gate model exists; V1 not accepted |
| Threat gameplay | Wave 40 | Designed; gameplay and map-specific implementation absent |
| Survivor systems | Wave 41 | Designed; gameplay implementation absent |
| Rewards/progression/monetization | Waves 35, 42, 46 | Infrastructure source present; policies/catalog/integration incomplete |
| Security/trust boundaries | Wave 43 | Contract exists; adapters and end-to-end enforcement evidence incomplete |
| MatchPlace composition | Wave 44 | Critical runtime blocker |
| Map outcome/escape | Wave 45 | Critical correctness/content blocker |
| Progression/achievement | Wave 46 | Design contract; authoritative service/event feed absent |
| Recovery/support/incident | Wave 47 | Design contract; production operations capability absent |

## 6. Critical path and parallel work

Strict dependency chain:
1. Owner decisions and policy freeze.
2. Profile/transfer/role durable ownership contracts.
3. MatchPlace composition contract.
4. Map manifests, content and trusted adapters.
5. Match lifecycle, map outcomes and both asymmetric gameplay loops.
6. Match settlement, progression, rewards and monetization.
7. Client presentation and complete return journey.
8. Operations/support/recovery readiness.
9. Configuration and owner release acceptance.
10. Human playtesting only after complete operational monetized V1 and explicit authorization.

Can be designed in parallel without pretending dependencies are resolved:
- Client state/presentation contracts can be designed alongside server domain contracts.
- Map art/content manifests can be authored while runtime composition is specified.
- Threat and Survivor gameplay contracts can be designed in parallel, then converge at MatchService/map policy.
- Operations schemas and support workflows can be designed alongside settlement/receipt contracts.
- Monetization product concepts can be documented, but IDs/prices/benefits require owner approval and actual Creator Hub configuration.

## 7. Explicit owner decision register carried forward

Do not silently resolve:
- 8–12 roster versus legacy 5–9.
- AI Threat fallback requirement.
- Canonical MatchService phase state machine and phase schedule.
- AllReady, no-vote, vote tie, and lobby retention/pruning.
- Last-member lobby behavior and closed-lobby retention.
- Transfer cancellation, frozen roster, missing arrivals, retry terminal state, and late arrival handling.
- Rejoin grace, participant disconnect disposition, and match cancellation.
- Map-specific exact objective chains, escape cardinality, thresholds and outcome policy.
- RewardPolicy, XP/Level curve, stats eligibility and achievement thresholds.
- Product/pass IDs, price points, entitlements and cosmetic benefits.
- Persistent homes in V1 versus post-V1.
- Day/night/Blackout exact timings and interaction with match phases.
- Shutdown deadline, pending operation drain and notification delivery.
- Recovery action allowlist, operator roles, approval quorum and evidence retention.
- Analytics collection, privacy controls and retention.
- Return destination, party continuity and post-match routing.

## 8. Immediate next design work

Wave 49 should close the MatchPlace composition blueprint at a finer level: dependency graph, constructor contracts, start barriers, lifecycle generation ownership, failure compensation, reverse-order shutdown, and the service-to-player-state mapping. It must not modify source or wire runtime. After that, Wave 50 should produce the consolidated owner decision docket with every blocking choice grouped by who/what it affects and the downstream documents it unlocks.

## 9. Explicit non-actions

No source files changed. No runtime service, map, asset, UI, monetization product, recovery worker, or gameplay feature was implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. No production operation was performed. This is a static GitHub source/design reconciliation only. V1 remains incomplete, not operationally verified, and not monetized.

## 10. External platform references

- Roblox Creator Hub — [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- Roblox Creator Hub — [DataModel:BindToClose](https://create.roblox.com/docs/reference/engine/classes/DataModel)
- Roblox Creator Hub — [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- Roblox Creator Hub — [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- Roblox Creator Hub — [Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)

These platform references inform architectural constraints; they do not constitute evidence that AFTERLIFE has been deployed or operationally observed.
