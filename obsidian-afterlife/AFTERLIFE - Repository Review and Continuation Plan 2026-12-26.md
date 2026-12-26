# AFTERLIFE — Repository Review and Continuation Plan

**Review date:** 2026-12-26  
**Repository:** enginejank-arch/obsidian-afterlife  
**Branch reviewed:** main  
**Review type:** Documentation, architecture and project-state review  
**Execution boundary:** No testing, no playtesting, no Roblox deployment, and no claim of operational readiness.

> **Historical snapshot — superseded continuation order:** This 26 December 2026 review preserves earlier repository findings and dated continuation states. Its embedded “Current next actionable item” (Order 1: source-of-truth register) is no longer the current work order; that register and later P0/P1 reconciliations now exist. Use [[AFTERLIFE - Project Dashboard]], [[2026-12-26 AFTERLIFE Current Continuation Checkpoint — Source and Vault Reconciliation]] and [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]] for current status and next actions. Preserve the original text below as historical provenance; do not treat its earlier queue as active.

---

## 1. Authoritative project state

The project dashboard identifies AFTERLIFE as a Roblox asymmetric multiplayer survival horror experience. Its approved concept includes:

- The Forgotten Valley: a player-controlled catastrophic environmental threat.
- The Hollow Forest: a player-controlled monster threat.
- One shared multiplayer foundation supporting both maps.
- 8-player minimum, 10-player preferred, 12-player maximum.
- One threat player and 7–11 survivors.
- Server-authoritative gameplay, fair threat rotation, and safe match transfer.

The dashboard and architecture documents describe design approval with implementation pending. API contracts are proposed specifications, not proof of functioning modules.

## 2. Repository state observed

The repository root contains project overview, game design, architecture, API Contracts, and Research material. The root listing reviewed did not contain a Source Code directory. The project overview also marks Source Code as not yet created.

The API Contracts directory contains contracts for the multiplayer foundation and additional systems, including LobbyPolicy, LobbyService, MatchCoordinator, MatchBackend, WaitingRoomServer, Bootstrap, InventoryService and MatchService.

No actual Lua source was established by this review. Do not infer that a module exists from its contract or filename reference.

## 3. Current continuation point

The immediate documented development phase is the Multiplayer Foundation. The intended dependency/ownership model is:

1. LobbyPolicy — validation rules and policy decisions.
2. LobbyService — authoritative lobby state, membership, host, readiness, invitations, revisions and start lifecycle.
3. MatchBackend — reserved match preparation, durable records and transfer reconciliation.
4. MatchCoordinator — start orchestration, reconciliation and transfer coordination.
5. WaitingRoomServer — remote interface, request validation, rate limits and client-safe notifications.
6. Bootstrap — one shared instance of each service, dependency injection and controlled lifecycle.

The same LobbyService and MatchCoordinator instances must be shared across the server components. No component should create competing service instances or mutate another component's private state.

## 4. Existing decisions recorded in current contracts

The current LobbyService contract specifies:

- An empty Open lobby is closed.
- An empty Transferring lobby remains Transferring with HostUserId nil until trusted transfer completion.
- Host succession selects the earliest eligible JoinOrder, with UserId as deterministic tie-breaker.
- A start requires at least eight eligible connected players and cannot exceed capacity or twelve.
- StartToken is server-only and must never be exposed to clients.
- A stale cancellation cannot cancel a later attempt.
- Cancellation cannot reopen a Transferring lobby.
- Unknown, timed-out or exceptional transfer outcomes remain uncertain and require reconciliation.
- Transfer completion requires authoritative backend confirmation and must be idempotent.

These are recorded contract rules. This review does not convert them into newly approved human decisions.

## 5. Unresolved human decisions — preserve for approval

The following questions remain open in the continuation record:

1. **Closed lobby retention:** define whether Closed records are retained indefinitely or expire after an explicitly approved interval. No retention interval is assumed.
2. **Notification shutdown:** decide whether shutdown drains queued notification work until delivery attempts complete or uses a bounded timeout and reports undelivered notifications.
3. **Empty lobby behavior confirmation:** the current contract says an empty Open lobby closes. Confirm this remains the intended product behavior before implementation.

Do not silently change these contract decisions or choose answers on the owner's behalf.

## 6. Architecture gaps to resolve in design

### 6.1 Match lifecycle ownership
The architecture document describes the complete lifecycle from lobby through voting, role assignment, map loading, active play, results and return to hub. The current service contracts concentrate on lobby and transfer responsibilities. The remaining MatchPlace state machine, map lifecycle, role assignment, results and return-to-hub contracts must connect without duplicating ownership.

### 6.2 Match arrival and transfer trust
Specify the complete destination-side validation contract: expected MatchId, reserved server association, player UserId, roster membership, transfer association, duplicate arrival handling and recovery when only part of the roster arrives.

### 6.3 Persistence and idempotency
Define durable record ownership, keys, expiry semantics, concurrent reconciliation behavior, restart recovery and duplicate reward prevention. Temporary coordination data must not be treated as permanent proof of completion.

### 6.4 Public matchmaking and map voting
The architecture includes public matchmaking, public pre-match map voting, private initial voting and private between-match voting. Ensure the contracts define who owns queue membership, vote eligibility, tie resolution, vote closure, roster lock and post-match party continuity.

### 6.5 Monetization and economy
The reviewed project overview and multiplayer architecture do not yet provide a complete approved monetization specification. Design a fair, non-pay-to-win economy before implementation: cosmetic ownership, character expression, optional convenience boundaries, private-server policy, product catalog, pricing research, purchase grants, refunds/receipt idempotency, entitlements and platform compliance. No monetization feature is considered operational merely because it is designed.

### 6.6 Operations and observability
Define structured server logs, correlation IDs, transfer-state metrics, match lifecycle metrics, error taxonomies, alert thresholds, privacy boundaries, data retention and operator recovery procedures. Never log secret tokens, reserved access codes or sensitive player data.

## 7. Research vault state

The Research folder already contains broad 2019–2026 trend history, Roblox/YouTube/TikTok research, visual and audio idea libraries, retention intelligence, a Top 50 comparative database, and dated December 26, 2026 research sprints.

The Top 50 Competitor Intelligence document explicitly remains an active baseline and identifies further collection work:
- Current catalogs and prices per title.
- Dated official update histories.
- Real creator samples with exact URLs and publication dates.
- Dated public activity series and clearly labeled retention proxies.
- Creator concentration and repeat sampling at 7/30/90 days.
- Explicit unknown/unavailable fields and evidence confidence.

Do not describe public CCU, visits, likes or views as D1/D7/D30 retention. Keep private cohort metrics unavailable unless directly disclosed or authorized.

## 8. Prioritized design and documentation queue

### P0 — Multiplayer foundation coherence
- Reconcile the service contracts against the approved architecture.
- Finalize the two unresolved operational policy decisions above.
- Define complete public interfaces, ownership, return tuples and error taxonomies.
- Specify MatchPlace arrival validation and partial-transfer recovery.
- Specify match state transitions and return-to-hub behavior.
- Specify persistence, idempotency and restart recovery.

### P1 — Production system designs
- Define progression and inventory ownership boundaries.
- Define reward calculation and duplicate-grant protection.
- Define cosmetic/economy and monetization architecture.
- Define analytics, logging, monitoring and operator recovery.
- Define privacy, data retention and abuse-prevention policies.

### P2 — Experience and content designs
- Complete Hollow Forest objectives and win/loss conditions.
- Detail Forgotten Valley disaster phases, survivor counterplay and evacuation.
- Define shared resource, shelter, crafting and day/night systems.
- Complete UI/HUD, mobile interaction, accessibility and feedback specifications.
- Define animation state libraries, rig constraints, audio states and asset budgets.
- Tie content cadence to a sustainable small-team production plan.

### P3 — Evidence and market intelligence
- Continue the dated Top 50 catalog/update/creator audit.
- Track official Roblox platform changes and creator distribution patterns.
- Keep evidence, inference and forecasts visibly separate.
- Convert useful research into AFTERLIFE-specific design proposals only after documenting trade-offs.

## 9. Future ideas register — not approved requirements

Preserve these as proposals for later evaluation; do not silently promote them into approved scope:

- Match transfer incident timeline with per-player arrival state and operator-readable reconciliation.
- Versioned lobby and match snapshots with explicit schema migration policy.
- Deterministic match replay/event ledger for support investigations, with privacy-safe retention.
- Cosmetic preview and entitlement state separated from gameplay authority.
- Creator-ready spectator/replay moments that do not expose hidden survivor information.
- Map-specific event modifiers using shared, data-driven interfaces.
- Accessibility profiles for camera shake, audio intensity, subtitles, contrast and input complexity.
- Content/update manifest linking each release to assets, configuration, localization and rollback notes.
- Economy simulation and price sensitivity research before any paid catalog is finalized.
- Operational kill switches for economy grants, matchmaking, map rotation and risky content releases.

## 10. Execution rules for the next work sessions

- Use this repository as the authoritative project source.
- Inspect existing files before editing them; preserve established decisions and history.
- Keep proposed, authored, reviewed, tested and production-approved statuses distinct.
- Do not run tests, playtests, Studio sessions, deployment or production operations under the current owner directive.
- Do not claim untested or unimplemented systems are functional.
- Make code/design changes only when supported by the current project state and record meaningful decisions and future ideas in the vault.
- Never delete ideas merely because they are not in the current release scope.
- Do not modify the master rules file without human approval.

---

**Review outcome:** The project is in a substantial design and research phase. The next correct step is to close architecture and contract gaps, resolve the explicitly open human decisions, and then author source modules against the approved contracts when authorized. No tests or implementation were performed as part of this review.


---

## 11. Continuation update — platform research and contract reconciliation

**Updated:** 2026-12-26  
**Work performed:** Official Roblox documentation research and design-contract updates only.

### Platform compatibility correction

The prior MatchBackend 1.0 draft described the legacy reserved-server access-code flow. Roblox's current Creator Hub recommends server-generated ReservedServerId values with TeleportOptions and TeleportService:TeleportAsync(). The legacy ReserveServer/ReserveServerAsync and ReservedServerAccessCode APIs are deprecated.

The contract has been revised to MatchBackend 1.1:
- Use HttpService:GenerateGUID(false) to create ReservedServerId server-side.
- Use TeleportOptions.ReservedServerId and TeleportAsync.
- Keep routing metadata and start tokens server-side.
- Treat TeleportData as untrusted correlation metadata, never authorization.
- Validate destination arrivals against the server's own reserved-server identity and durable match/roster records.
- Track transfer state per player and represent Partial arrival explicitly.
- Use DataStoreService for durable match/transfer records; MemoryStoreService only for ephemeral coordination.
- Use MessagingService only as best-effort notification, never as authoritative completion evidence.

### Contract handoff correction

Review exposed an interface mismatch in the prior contracts: WaitingRoomServer was required to call BeginTransfer with a preparedMatch, but MatchCoordinator's AcceptStart return contract did not actually return that preparedMatch.

The contracts now align at version 1.1:
- MatchCoordinator.AcceptStart returns a strict Accepted/Rejected/Pending status tuple.
- Accepted includes a validated preparedMatch.
- WaitingRoomServer may call BeginTransfer only after receiving Accepted plus a valid preparedMatch.
- MatchCoordinator's transfer reconciliation includes Partial and cannot mark a partial roster as complete.
- WaitingRoomServer remains the sole initial transfer invocation owner; it does not independently launch teleports or create reserved servers.

### New architecture document

See [[Roblox Platform Services and Production Architecture]] for the service responsibility matrix, transfer protocol, persistence boundaries, developer-product receipt design, fair monetization principles, analytics/observability, privacy boundaries and future ideas.

### Official platform sources consulted

- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers
- https://create.roblox.com/docs/reference/engine/classes/TeleportService
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores
- https://create.roblox.com/docs/cloud-services/cross-server-messaging
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/production/monetization/developer-products

### Still unresolved

- Closed lobby record retention.
- Notification queue shutdown policy.
- Confirmation of empty Open lobby closure.
- Partial roster arrival policy: wait duration, reduced-roster start eligibility, failed-player recovery and source-lobby release.
- Durable match/transfer record retention and archival policy.
- Actual PlaceIds and published experience configuration.
- Approved V1 monetization catalog, price policy and private-server scope.

### Execution boundary

No Roblox Lua implementation was authored, no Roblox Studio session was opened, no tests or playtests were run, and nothing was deployed. The API contracts and architecture documents remain proposed design artifacts. The code-search index did not return additional matches for the deprecated API names; this is not proof that no other stale references exist, so future contract review must continue by direct file inspection.


### Destination admission design added

A new [[MatchArrivalService - API Contract]] defines server-side destination admission:
- Read Player:GetJoinData() on the server.
- Validate SourceGameId and approved SourcePlaceId.
- Treat TeleportData as correlation metadata only, not authorization.
- Compare game.PrivateServerId and game.PlaceId with the durable match record.
- Validate UserId against the locked roster.
- Record each arrival idempotently before enabling match gameplay.
- Keep unresolved arrivals out of active gameplay.
- Configure secure place access for restricted MatchPlace subplaces, because server-side kick logic alone may occur after content replication begins.

Roblox's GetJoinData documentation provides source-place and source-experience metadata but still cautions against treating TeleportData as trusted game state. The secure place access documentation also warns that direct subplace access can expose content before server-side rejection.

### Next missing contract dependency

MatchArrivalService depends on MatchRecordRepository, whose exact key/index strategy, durable record transitions, schema migration and retention rules are not yet documented. This is now the next P0 design item, followed by MatchPlaceBootstrap and a decision on partial-roster recovery.


### Durable repository contract added

[[MatchRecordRepository - API Contract]] now defines the persistence boundary shared by MatchBackend and MatchArrivalService:
- A durable match record schema and version.
- A source-side attempt index and destination-side MatchId lookup.
- A recoverable staged-commit protocol because DataStore does not provide a transaction across multiple keys.
- Idempotent launch claims, per-player transfer state and arrival records.
- Concurrency-safe record revisions and restart recovery enumeration.
- Explicit retention/cleanup approval rather than invented TTLs.

MatchBackend's dependency contract now delegates durable match record ownership to MatchRecordRepository. It must not independently define DataStore keys or write records outside that API.

The next P0 design task is to reconcile LobbyService's start-attempt identity with the repository's AttemptKey/StartAttemptId model, then specify MatchPlaceBootstrap and the partial-roster recovery policy.


### MatchPlace, MatchService and map-loading alignment

Further contract inspection found that the repository already had MatchService and RoleService contracts, so a separate MatchRuntime abstraction would duplicate ownership. The new MatchPlaceBootstrap and MatchArrivalService documents have been aligned to the existing MatchService.

Additional corrections:
- Removed the circular dependency where RoleService listed MatchService as a dependency even though MatchService already depends on RoleService. RoleService now receives validated match context through its public API.
- Updated MatchService to require an admitted, durably finalized roster before initialization and to use the phase sequence Lobby → LoadingMap → Preparation → Active → Escalation → FinalObjective → Results → Returning.
- Added [[MapLoader - API Contract]] for the shared Forgotten Valley/Hollow Forest map lifecycle, server-side manifests, match-owned clones, readiness and cleanup.
- MatchPlaceBootstrap now constructs MatchRecordRepository, MatchArrivalService, RoleService, MapLoader and MatchService in dependency order, and holds players outside gameplay until transfer admission is finalized.

### Remaining design dependencies

- MatchBackend generates StartAttemptId on the first accepted preparation; MatchRecordRepository preserves the canonical value in the durable attempt index. LobbyService continues to own its secret StartToken and does not need to expose StartAttemptId to clients.
- MatchRecordRepository's staged index design and MatchBackend/MatchArrivalService API integration need a final consistency pass.
- Map manifests, exact map content hierarchy and MapLoader readiness acknowledgements remain to be authored.
- MatchService's dependency and readiness interface to ObjectiveService, ResourceService, ThreatService, RewardService and return-to-hub coordination still needs reconciliation.
- Partial-roster start/recovery policy remains an owner decision.


---

## 12. Continuation update — gameplay readiness and economy contract pass

**Updated:** 2026-12-26  
**Repository:** enginejank-arch/obsidian-afterlife, main  
**Work performed:** Direct repository review and design-contract authoring only.

### New artifacts

- [[Match Gameplay Integration and Readiness Contract]] defines single-owner service boundaries, dependency direction, immutable match context, revision-bound readiness acknowledgements, match phase gates, resource/crafting/shelter/threat/objective invariants, failure recovery and future ideas.
- [[EconomyService and ReceiptHandler - API Contract]] defines cosmetic-first monetization, catalog governance, a singleton receipt owner, durable PurchaseId idempotency, pass entitlement checks, currency ledger rules, analytics and support boundaries.

### Repository findings

- The repository has contracts for ObjectiveService and InventoryService.
- The reviewed tree does not contain ResourceService, ThreatService, RewardService, ShelterService, CraftingService, EconomyService or a dedicated return-to-hub contract.
- The Source Code directory is still absent from the reviewed repository tree. Contract documents are not implementation.
- The research folder already contains large visual/audio idea libraries and 2019–2026 trend, competitor and retention material. Continue by adding sourced, dated evidence and AFTERLIFE-specific decisions rather than duplicating existing idea counts.

### New technical decisions proposed, not owner-approved

- MatchService remains the only match phase state-machine owner.
- Domain services expose revision-bound readiness acknowledgements; a stale Ready response cannot unlock Preparation.
- A shared immutable match context binds MatchId, TransferId, MapId/MapVersion, config version and roster revision.
- Resource claims, inventory grants, crafting costs, shelter placement and reward grants require explicit idempotency/compensation boundaries.
- Purchase receipts and match-earned rewards use separate idempotency namespaces.
- V1 monetization should emphasize identity and expression, not competitive power.

### Official Roblox documentation research added

- Analytics and retention/engagement/monetization overview: https://create.roblox.com/docs/production/analytics
- Monetization metrics: https://create.roblox.com/docs/production/analytics/monetization
- Developer product receipt guidance: https://create.roblox.com/docs/production/monetization/developer-products
- Passes: https://create.roblox.com/docs/production/monetization/passes
- Subscriptions: https://create.roblox.com/docs/production/monetization/subscriptions
- Server-side economy events: https://create.roblox.com/docs/production/analytics/economy-events
- Durable data stores: https://create.roblox.com/docs/cloud-services/data-stores

Creator Analytics distinguishes D1/D7/D30 retention, session time, payer conversion and ARPPU; Roblox economy events model currency sources and sinks. These are future instrumentation requirements, not current AFTERLIFE measurements. Public competitor activity remains a proxy and cannot be labeled private cohort retention.

### Next design queue

1. Reconcile PlayerDataService, Bootstrap and ReceiptHandler ownership.
2. Author ResourceService and ThreatService contracts.
3. Author RewardService, ShelterService and CraftingService contracts.
4. Complete map manifests and objective graphs for both maps.
5. Define match result persistence and return-to-hub recovery.
6. Reconcile LobbyService/MatchRecordRepository identity and unresolved transfer policy.
7. Continue dated catalog, update-history and creator-source collection.

### Owner decisions still open

- Closed lobby record retention.
- Notification queue shutdown policy.
- Confirmation of empty Open lobby closure.
- Partial-roster wait/reduced-roster/recovery policy.
- Durable match record retention and archival.
- Actual PlaceIds and secure published-place configuration.
- V1 product catalog, pricing, refunds and private-server scope.

### Execution boundary

No Lua source implementation, Studio execution, tests, playtests or deployment occurred. No operational or monetization readiness is claimed.


---

## 13. Continuation update — core gameplay domain contracts

**Updated:** 2026-12-26  
**Work performed:** Contract authoring and repository documentation only.

New proposed contracts:
- [[ResourceService - API Contract]] — authoritative resource-node lifecycle, server-validated collection, node claim revisions, InventoryService grant handoff and uncertain-operation reconciliation.
- [[ThreatService - API Contract]] — DisasterController and Warden archetype boundary, server-authoritative ability activation, cooldown/target validation, readable telegraphs and effect-service ownership.
- [[RewardService - API Contract]] — immutable match result input, versioned reward calculation, durable idempotency keys and recovery after player departure or server shutdown.

The dashboard now links these contracts and records the remaining missing service designs: ShelterService, CraftingService, match result/return-to-hub integration and full PlayerDataService/EconomyService reconciliation.

No source modules were authored. No tests, Studio execution, playtests or deployment occurred. The new contracts are proposed, not approved for production.

**Next design queue:** ShelterService; CraftingService; MatchResults/ReturnToHub; PlayerDataService; exact per-map objective/resource/shelter/threat manifests; and remaining lobby/transfer owner decisions.


---

## 14. Continuation update — design contracts and deep platform research (2026-12-26)

**Repository:** enginejank-arch/obsidian-afterlife  
**Branch:** main  
**Work performed:** GitHub repository review, official Roblox platform research, new API-contract design and vault documentation updates only.

### New design artifacts authored

- [[ShelterService - API Contract]] — match-local shelter placement, structure state, damage, repair, protection calculation, idempotency and cleanup.
- [[CraftingService - API Contract]] — versioned recipe schema, crafting operation state machine, atomic inventory transaction requirement and recovery.
- [[PlayerDataService - API Contract]] — authoritative persistent profile ownership, session locking, revision fencing, idempotent profile transactions, schema migration and shutdown.
- [[MatchResults and ReturnToHub - API Contract]] — canonical immutable result, reward sequencing, per-player return state and partial-return recovery.
- [[2026-12-26 AFTERLIFE Platform Product and Systems Research]] — dated official Roblox evidence and product/system implications.

### Research conclusions

- Roblox's 2026 Replay reports over 130M DAU, 90B hours, approximately 18 new experiences tried per player per month, 476M daily avatar appearance updates and a 24% year-over-year increase in searches for horror. These are platform-wide signals, not forecasts or AFTERLIFE retention measurements.
- Current Roblox guidance reinforces strict server validation, in-memory session profile patterns, session locking, atomic purchase handling and separation of durable DataStore state from ephemeral MemoryStore coordination.
- Current reserved-server routing uses a generated GUID as TeleportOptions.ReservedServerId with TeleportService:TeleportAsync; MatchBackend 1.1 already reflects this direction.
- ProcessReceipt, not purchase-prompt completion events, is the developer-product grant authority. PurchaseId and the benefit need durable idempotent treatment.
- Instance streaming can improve join time, memory and replication performance; MapLoader manifests need explicit critical/optional content classifications and streaming-aware entity identity.
- Roblox Creator Analytics provides cohort retention and economy source/sink measures. Public competitor visits, CCU, likes and views remain proxies and must not be mislabeled as private retention.

### Repository-state confirmation

- The reviewed main-branch tree contains 50 entries and no Lua/Luau source implementation files.
- No Source Code directory is present.
- The work remains in design/contract authoring. Proposed contracts do not establish implementation, testing or production readiness.
- The master rules file was not modified.

### New cross-contract issues identified

1. InventoryService must expose a true atomic multi-item transaction or an explicit compensation contract before CraftingService and ShelterService can safely consume and grant multiple items.
2. PlayerDataService must be the single profile mutation boundary. EconomyService, ReceiptHandler, RewardService and RoleService need reconciled APIs and Bootstrap lifecycle ownership.
3. MatchResults/ReturnToHub must use MatchRecordRepository/MatchBackend public APIs and preserve per-player partial outcomes; it must not duplicate durable record ownership.
4. Map manifests and exact objective/resource/shelter/recipe/threat catalogs remain un-authored.
5. Partial initial transfer, partial return, private-party continuity, record retention, shutdown queue behavior, PlaceIds and V1 catalog/pricing remain owner decisions.

### Next work queue

**P0**
- Reconcile LobbyService, MatchBackend and MatchRecordRepository attempt identity and transfer recovery.
- Reconcile MatchResults/ReturnToHub with durable record ownership and LobbyService party continuity.
- Author an InventoryService atomic transaction contract amendment and align CraftingService/ShelterService.
- Reconcile PlayerDataService, Bootstrap, EconomyService, ReceiptHandler, RewardService and RoleService.
- Prepare explicit owner-decision briefs for unresolved transfer and retention policies.

**P1**
- Author versioned Forgotten Valley and Hollow Forest map manifests and objective graphs.
- Author item, resource-node, shelter/buildable, recipe and threat ability catalogs.
- Define analytics event dictionary, incident taxonomy, privacy classes and retention matrix.

**P2**
- Complete first-session onboarding, role reveal, mobile UI/HUD, accessibility, visual/audio/animation state libraries and creator-safe recap design.
- Continue the Top 50 dated catalog/update/creator audit.

### Execution boundary

No Lua source implementation, tests, playtests, Roblox Studio execution, deployment or production operations were performed. No claim of operational v1 or monetization readiness is made. Continue using the repository as the authoritative project source and preserve every future idea in the vault.


---

## 13. Continuation review — current repository state reconciliation

**Review date:** 2026-12-26  
**Branch:** `main`  
**Work performed:** Obsidian-vault-only review and documentation status reconciliation. No external sources were used for this review.  
**Execution boundary:** No tests, playtests, Roblox Studio execution, runtime implementation or deployment.

### 13.1 Confirmed repository state

- The connected repository is `enginejank-arch/obsidian-afterlife`; `main` is the default branch. The repository also contains `research/phase-1-foundation`.
- The latest project documents identify AFTERLIFE as a Roblox asymmetric multiplayer survival-horror experience with The Forgotten Valley (player-controlled environmental disaster) and The Hollow Forest (player-controlled monster).
- The project remains design-approved / implementation-pending. The reviewed root tree contains project overview, game design, architecture, API Contracts and Research material; no Source Code directory was present in the reviewed tree.
- The repository contains a current continuation review, project dashboard, match gameplay readiness contract, Roblox platform architecture document, and API contracts for ResourceService, ThreatService, RewardService, ShelterService and CraftingService.
- Those service contracts are proposed design artifacts. Their presence does not establish that corresponding Lua modules exist or work.

### 13.2 Correction to prior continuation wording

The earlier continuation queue described ResourceService, ThreatService, RewardService, ShelterService and CraftingService contracts as missing. Direct review confirms that proposed contracts for all five now exist. The dashboard has been updated to reflect this. Their remaining work is contract reconciliation and authored content/configuration, not initial contract creation.

### 13.3 Current highest-priority design work

1. **Persistence/economy ownership reconciliation:** compare PlayerDataService, InventoryService, Bootstrap, EconomyService and ReceiptHandler contracts. Resolve the single owner for profile writes, earned currency, paid currency, receipt grants, entitlements and durable grant history. Keep purchase receipt idempotency separate from match reward idempotency.
2. **Atomic inventory transaction boundary:** CraftingService requires atomic input consumption/output grant; ResourceService requires idempotent inventory grant after node claim; ShelterService requires a safe craft-to-placement handoff. Reconcile all three against the actual InventoryService API before defining implementation-ready signatures.
3. **Match result and return recovery:** specify immutable result persistence, reward grant completion/recoverability, per-player return state, partial return failures and restart reconciliation without allowing a return failure to rewrite the match result.
4. **Map manifests and objective graphs:** author versioned manifests for both maps, including required/optional services, objective dependencies, resource nodes, shelter regions, threat archetype/ability registry, escalation schedule, final objective and extraction rules. Keep numeric balance unapproved until explicitly authored and approved.
5. **Readiness integration:** reconcile each domain service's readiness tuple, context revision, failure reason and cleanup contract with MatchService and MatchPlaceBootstrap. MatchService remains the sole match-phase owner.
6. **Open owner decisions:** do not select policy values for closed-lobby retention, notification shutdown, empty-open-lobby behavior, partial-roster recovery, durable match-record retention, PlaceIds, V1 monetization catalog/pricing or private-server scope without owner approval.

### 13.4 Contract-specific gaps surfaced by this pass

- CraftingService explicitly depends on an atomic InventoryService transaction API; the contract says this must be reconciled before implementation.
- ResourceService's claim/grant/commit sequence needs to be reconciled with the same inventory transaction/idempotency model.
- ShelterService's placement reservation and craft/inventory handoff still needs a single agreed commit/compensation protocol.
- RewardService's durable grant protocol depends on PlayerDataService/EconomyService APIs that still require reconciliation.
- Match Gameplay Integration and Readiness Contract is present. A separate MatchResults and ReturnToHub contract is also present; both require integration reconciliation with MatchRecordRepository, MatchBackend and LobbyService. Map manifests/objective graphs and owner decisions remain open.
- The approved project dashboard and individual contracts must continue to distinguish proposed, authored, reviewed, tested and production-approved states. Under the current directive, testing and production approval remain out of scope.

### 13.5 Future ideas — preserve as proposals, not requirements

- A single transaction-sequence diagram shared by resource collection, crafting, shelter placement and match rewards, showing operation IDs, durable boundaries, retries and compensation ownership.
- A versioned economy/catalog decision record that separates earned currency, purchased currency, cosmetic entitlements and match-local inventory.
- A match-return incident ledger keyed by MatchId and UserId, with independently recoverable result, reward and return states.
- A map-manifest authoring checklist that cross-links objective graph nodes, resource regions, shelter build regions, threat ability IDs, audio/lighting profiles and accessibility cues.
- A dependency/readiness matrix generated from the authored contracts, while retaining the Markdown contracts as the source of truth.

These ideas are additions for later evaluation only. Existing ideas and unresolved decisions must not be removed.

### 13.6 Immediate next artifact — authored

[[Inventory, Progression and Economy Ownership Reconciliation]] has now been authored. It compares the existing PlayerDataService, InventoryService, EconomyService, ReceiptHandler, RewardService, CraftingService, ResourceService and ShelterService contracts; identifies the missing atomic InventoryService transaction/idempotency surface, the PlayerDataService/EconomyService envelope mapping gap, the ReceiptHandler bootstrap lifecycle gap, and the already-existing MatchResults/ReturnToHub contract's integration work. It records proposed boundaries and owner decisions without approving them.

The next design pass should reconcile InventoryService's atomic transaction API against its three match-local consumers, then map EconomyService's typed mutations to PlayerDataService's durable transaction envelope. Do not author Lua runtime modules, run tests, open Studio or deploy under the current no-implementation directive.

**Review outcome:** The project has moved beyond the initial five gameplay service contracts. The next bottleneck is cross-service transaction and persistence coherence, followed by content manifests and terminal match recovery. No runtime code was implemented or tested in this review.


---

## 15. Continuation update — inventory atomicity, map design and decision reconciliation (2026-12-26)

New proposed artifacts:
- [[InventoryService Atomic Transactions - Contract Addendum]] — idempotent all-or-nothing inventory transaction semantics and revision conflict handling.
- [[Map Manifest and Objective Graph Design]] — first-pass Forgotten Valley and Hollow Forest objective chains, shared manifest schema, streaming/mobile content classification and unresolved content decisions.
- [[Design Reconciliation and Owner Decisions]] — canonical architecture values, superseded older draft conflicts, owner-only policy list and persistent personal-housing gap.

### Important reconciliation findings

- The older Game Design Document's initial 5–9 player proposal and multiple-disaster-controller wording conflict with the later approved architecture. Carry forward the newer 8–12 player / exactly-one-threat design; preserve the old text until a deliberate revision is made.
- Match-local ShelterService is not persistent personal housing. The GDD describes both temporary match shelters and persistent personal homes. If personal homes remain in V1, author a separate HousingService contract; otherwise explicitly defer the feature.
- InventoryService needs a multi-input/multi-output atomic transaction API. Sequential RemoveItem/AddItem calls are not safe enough for crafting and shelter placement.
- Map objective chains now have first-pass proposals, but exact graph edges, extraction fiction, markers, asset IDs, quantities and timers remain unapproved.

### Updated next work queue

**P0 — contract coherence**
1. Reconcile InventoryService main API with the atomic transaction addendum; align ResourceService, CraftingService and ShelterService.
2. Reconcile PlayerDataService, EconomyService, ReceiptHandler, RewardService and RoleService with LobbyPlace and MatchPlace bootstrap ownership.
3. Reconcile MatchResults/ReturnToHub with MatchRecordRepository, MatchBackend and LobbyService, preserving per-player partial states.
4. Produce owner decision briefs for partial initial transfer, partial return, private-party continuity, retention, notification shutdown and V1 product policy.

**P1 — content definition**
1. Convert both map objective proposals into reviewed, versioned graphs.
2. Author exact map markers, required assets, resource nodes, shelter regions, recipes, item definitions and threat ability catalogs.
3. Decide whether persistent personal homes and AI threat fallback are V1 requirements or deferred scope.
4. Define analytics event dictionary, incident taxonomy, privacy classes and retention matrix.

**P2 — experience and market intelligence**
1. Complete first-session role onboarding, mobile UI/HUD, accessibility, visual/audio/animation state libraries and creator-safe recap design.
2. Continue the dated Top 50 catalog/update/creator audit, beginning with the highest-priority current live titles; capture exact URLs, dates and evidence confidence.

### Execution boundary

No source code was authored, no tests or playtests were run, no Studio session was opened and nothing was deployed. The project remains in design and contract reconciliation. Human playtesting remains outside the current work phase and is not to be initiated until the owner's stated v1 readiness gate is met.


---

## 16. Continuation update — competitor spot audit (2026-12-26)

The platform research note now includes a dated public-evidence spot audit of 99 Nights in the Forest, DOORS, Forsaken and Dandy's World. The analysis separates public listing snapshots, official creator/platform statements and design inference. Public active-player counts are volatile snapshots; visits, badges and likes are not private retention or revenue data. The spot audit is not a replacement for the existing 50-title shop/update/creator collection protocol.

### AFTERLIFE-specific design signals
- 99 Nights: camp as social anchor, memorable threat mascot, thematic multi-part events and visible update-party community ritual.
- DOORS: learnable failure, friend-play milestones, modular content additions and a useful pre-run surface.
- Forsaken: direct 1-vs-all benchmark for role clarity, teamwork, objectives and timer pressure; AFTERLIFE must differentiate through map-specific threat forms and construction/shelter gameplay.
- Dandy's World: version launch packaging through devlog, cinematic trailer and release event; use a creator-ready calendar only after a real launch date is approved.

### Next market-intelligence work
- Continue the current live Top 50 baseline audit in rank-priority order.
- Capture exact current shop items/prices, last 10 dated official updates, dated 20/20/20 creator samples and 28-day public activity series.
- Keep live Top 50 and cross-era strategic benchmark panels separate.
- Do not infer private D1/D7/D30 retention, conversion or revenue from public metrics.
- Convert only evidence-backed patterns into AFTERLIFE proposals and record trade-offs in the vault.



---

## 17. GitHub-connected source repository checkpoint — 2026-12-26

**Vault repository:** `enginejank-arch/obsidian-afterlife`  
**Vault branch:** `main`  
**Source repository:** `enginejank-arch/Afterlife`  
**Source branch:** `main`  
**Latest source commit reviewed:** `d8a0e177bc54890bbeb5e92f9f7dc16f40626100` — `docs: complete service inventory and MatchPlace event-order design`  
**Latest vault checkpoint observed:** `2f73bc731ad6c213b465d4d5b1d650cde0d40bc3` — `docs: add expanded source integration findings to dashboard`

### 17.1 Connection and review scope

The GitHub connection can read both private repositories. The Obsidian vault and Roblox source are separate repositories; the vault remains the project documentation home and `enginejank-arch/Afterlife` remains the source-code home.

This checkpoint directly inspected the source README, master research index, current project audit, client architecture bible, code risk register, core source audit, MatchPlace bootstrap, MatchRuntimeService, MatchService, MapLoader, ObjectiveService and MultiplayerConfig. This was a read-only/static review, not a runtime verification.

### 17.2 Current source inventory

The source repository contains a server-side foundation with 19 service modules, two server bootstraps and two Rojo mappings. The tracked project still has no `src/client` or `src/shared` tree, no authored map templates and no automated test suite.

Present source areas include lobby/matchmaking, voting, transfer and destination admission, role history/assignment, match phase and objective primitives, player profiles, reward orchestration and the monetization receipt primitive.

The following remain absent or incomplete:
- MatchPlace composition: MatchPlaceBootstrap constructs transfer admission, player profile sessions and monetization, but does not construct/start MatchRuntimeService or the gameplay service graph.
- RewardPolicy and DisconnectPolicy: required injected policies are not yet authored/approved.
- Inventory, resource, threat ability, shelter and crafting runtime modules: contracts/design only.
- Client UI, input, camera, audio and animation presentation source.
- Forgotten Valley and Hollow Forest map templates, objective content and authored world assets.
- Production PlaceIds and approved readiness configuration.
- Approved reward formulas, product catalog and monetization benefits.

### 17.3 Critical integration ordering

The next MatchPlace design must preserve event subscription order:
1. Construct the shared backend and persistent profile owner.
2. Construct MatchArrivalService.
3. Construct and start PlayerProfileSessionService so it subscribes to PlayerAdmitted.
4. Construct the complete gameplay dependency graph, including MatchService and MatchRuntimeService.
5. Start MatchRuntimeService so it subscribes to RosterCompleted.
6. Start MatchArrivalService only after all consumers are subscribed.

The exact dependency graph, startup rollback, readiness gates and reverse-order cleanup must be specified before any implementation is authorized. Do not create competing service instances or move ownership of durable match/profile state.

### 17.4 Additional source-level risks to preserve

- MatchRuntimeService currently rejects/kicks the connected roster after a non-retryable initialization failure. The owner-approved recovery behavior is unresolved.
- MapLoader's required template schema exists in code, but the referenced map assets are absent. Its server-storage template references and Workspace clone must remain distinct in the world-adapter design.
- ObjectiveService is not a complete interaction system. A trusted server-owned map/action adapter must validate world state and derive progress; clients must never supply authoritative progress amounts.
- Objective dependency failure propagation and the ActiveSurvivorCount outcome contract need reconciliation.
- MultiplayerConfig marks AllReady as provisional while validation checks the value, not an approved status. Do not convert provisional policy to approved without owner authorization.
- MultiplayerConfig and LobbyPolicy both encode the 8–12 player / one-threat assumptions; any future tuning must update both consistently.
- MonetizationCatalog is intentionally empty. No product IDs, benefits or prices should be invented.
- MatchRuntimeService and the MatchPlace bootstrap are source artifacts, not evidence of an operational match.

### 17.5 Next design-only sequence

**P0**
1. Complete the MatchPlace dependency graph, event subscription timeline, readiness gates, startup rollback and reverse cleanup design.
2. Reconcile MatchService phases, ObjectiveService outcomes and MatchResults/ReturnToHub ownership.
3. Define the trusted objective/action adapter, server-owned action catalog and objective dependency-failure semantics.
4. Define a strict, versioned map-template/manifest schema for both maps.
5. Reconcile RewardPolicy, DisconnectPolicy, profile ownership and receipt/reward idempotency without inventing owner-controlled values.

**P1**
1. Author both map objective graphs and the required resource, shelter, recipe and threat-ability catalogs.
2. Complete client/server remote contracts and the client source architecture before any client implementation.
3. Define operations, privacy, incident recovery and release-manifest design.

**P2**
1. Continue evidence-led competitor shop/update/creator collection.
2. Preserve accessibility, animation, audio, creator-safe recap and future map-modifier ideas as proposals.

### 17.6 Future ideas — proposals only

- A MatchPlace startup dependency graph with explicit event-subscription barriers and owner-specific failure recovery.
- A versioned map-content schema validator specification that reports missing IDs, invalid dependencies and incompatible content versions before a match can be admitted.
- A single operation trace model linking resource claims, inventory transactions, crafting, shelter placement, rewards and receipts without conflating their idempotency domains.
- A player-safe match recovery state that distinguishes temporary initialization delay, reconnectable admission, return-to-lobby and terminal failure.
- A release manifest binding source commit, Rojo mapping, map-content revision, PlaceIds, product-catalog revision and approved policy versions.

These are future design proposals, not approved requirements.

### 17.7 Execution boundary

No source code was modified. No tests, playtests, Studio sessions, builds, deployments or production operations were run. This checkpoint does not establish that any code is functional or that V1 is operational/monetized. Human playtesting remains gated until the owner-defined complete, operational and monetized V1 threshold is met.

**Review outcome:** The current bottleneck is no longer initial lobby/transfer scaffolding. It is the complete MatchPlace composition and its trusted gameplay/content dependencies, followed by client presentation, authored maps, approved policies and end-to-end V1 readiness.


---

## 16. Continuation update — GitHub source/vault reconciliation (2026-12-26)

**Repositories reviewed**
- Obsidian vault: `enginejank-arch/obsidian-afterlife`, branch `main`.
- Roblox source: `enginejank-arch/Afterlife`, branch `main`.
- Source baseline at review: `d8a0e177bc54890bbeb5e92f9f7dc16f40626100`.

**New artifacts authored in the vault**
- [[2026-12-26 AFTERLIFE Static Source and Contract Reconciliation]] — source inventory, bootstrap/readiness gaps, reward idempotency mismatch, durable-record ownership mismatch and next design sequence.
- [[2026-12-26 AFTERLIFE Discovery and Receipt Evidence Refresh]] — official Roblox discovery, analytics and receipt-processing evidence with AFTERLIFE design implications.

**Fresh static findings**
1. MatchPlaceBootstrap still does not construct/start MatchRuntimeService or the match gameplay dependency graph.
2. MatchRuntimeService waits for roster completion and profile readiness, but the full required-service readiness protocol is not integrated.
3. ObjectiveService progress mutation depends on a trusted server-side action adapter that is absent from the source tree.
4. RewardService source currently uses `MatchId:UserId` as its transaction key, while the proposed design expects an immutable result identity plus reward definition version/category. RewardPolicy is also absent.
5. Source MatchBackend currently owns the durable transfer DataStore implementation; the vault architecture describes a MatchRecordRepository owner, but no such source module exists. This needs one explicit ownership decision before further implementation.
6. Source contains no client/shared tree, map templates, world adapters, inventory/resource/crafting/shelter/threat modules, RewardPolicy or DisconnectPolicy.
7. MonetizationService is constructed in each place's separate server process. Preserve the rule as one receipt callback owner per process. Roblox documents concurrent same-PurchaseId callbacks across servers and no time-based retry for unresolved ProcessReceipt purchases.

**Research update**
- Roblox discovery guidance identifies play-through rate, first-play bounce, play days and playtime as leading Home recommendation signals, with co-play and spend signals also relevant.
- Accurate metadata and a custom thumbnail are release packaging requirements; misleading or repetitive packaging can reduce exposure.
- Acquisition source and retention cohorts must be separated. Public competitor activity remains a proxy, not private retention.
- BindReceiptHandler is now documented as an alternative receipt routing API; evaluate it as an option, not an automatic rewrite.

**Next exact design sequence**
- Resolve MatchBackend/MatchRecordRepository durable ownership.
- Complete MatchPlace composition-root and readiness contract.
- Reconcile MatchResults, RewardService idempotency and per-player return recovery.
- Specify trusted objective/action adapter and failure semantics.
- Complete map manifests and versioned item/resource/buildable/recipe/threat catalogs.
- Reconcile receipt concurrency, retry, support and catalog governance.
- Complete client architecture and analytics/privacy/operations design.

**Execution boundary:** No source code was modified. No tests, playtests, Studio execution, deployment or production operations were performed. All new work is documentation/research only.


---

## 2026-12-26 — Cross-repository source correction and continuation

A fresh joint review of both repositories resolves ambiguity in the earlier wording. The vault repository contains design documentation and contracts; the separate game repository `enginejank-arch/Afterlife` contains 21 tracked Lua files, including 19 service modules. Therefore, the statement in earlier sections that no Lua source was established must be scoped to the vault repository only. It must not be used to imply that the separate game repository has no code.

The source is substantial but incomplete. MatchPlaceBootstrap currently starts MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService; it does not compose/start MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService. RewardPolicy and an approved DisconnectPolicy are absent. InventoryService, ResourceService, ThreatService, ShelterService, CraftingService and MatchRecordRepository are not present as tracked runtime modules. Map templates, trusted objective adapters and client UI/input/camera/audio/animation source are also absent. MonetizationCatalog is intentionally empty. PlaceIds remain zero sentinels and several operational/gameplay policies remain provisional or owner-controlled.

Official platform research refreshed the design baseline: current Roblox Discovery uses long-term retention and monetization signals over a 28-day horizon; Roblox Replay 2026 reports horror search interest up 24% year over year; current reserved-server routing uses TeleportAsync + ReservedServerId; ProcessReceipt is the developer-product grant authority; DataStoreService is durable storage while MemoryStoreService is temporary coordination; and instance streaming requires streaming-aware client logic.

**Next continuation:** complete InventoryService atomic transaction design and persistent economy ownership mapping; reconcile MatchBackend/MatchRecordRepository/MatchArrivalService/ReturnToHub; define MatchPlace composition/event order and shutdown; author both map manifests/objective graphs and the missing gameplay/client designs; close owner decisions before source implementation.

**Execution boundary:** no Lua modules changed, no tests/playtests/Studio/runtime execution, no publishing or deployment. The explicit no-implementation directive remains active. See [[AFTERLIFE Cross-Repository Current State and V1 Design Handoff]] and the game repository's Research/49.


---

## 18. Latest design artifact — gameplay transaction ownership

[[Gameplay Transaction Ownership and Idempotency Design]] now defines a single cross-service transaction vocabulary for resource collection, crafting, shelter placement/repair, objective event ingestion, match rewards and purchase receipts. It explicitly prohibits sequential inventory mutations as a substitute for atomicity, requires stable IDs across retries, and distinguishes Pending/Unavailable from definitive Rejected. It also specifies a linked compensation obligation for uncertain or failed world placement after inventory commit.

Next contract work: reconcile exact public tuples and state transitions across InventoryService, ResourceService, CraftingService, ShelterService and ObjectiveService. Do not author these missing runtime modules until owner decisions and contracts are stable.


---

## 2026-12-26 — Durable reward outbox and MatchPlace lifecycle checkpoint

Latest verified heads after this update: vault `559aa5695d1552f090550990693df0684f912731`; game source `dd271be9c7de115bcbe3b589541a00ece764b47d`. Game-source compare from the prior checkpoint `591ec2adbf6d1880f5cb1466d41c02112cfcf832` shows documentation-only changes (README, Research/00, Research/49, Research/51); no Lua source paths changed.

New artifacts: [[Disconnected Reward Outbox and Profile Reconciliation Design]] and source [Research/51](https://github.com/enginejank-arch/Afterlife/blob/main/Research/51%20-%20AFTERLIFE%20Durable%20Reward%20Outbox%20and%20MatchPlace%20Lifecycle%20Reconciliation.md). Related PlayerDataService, RewardService, MatchPlaceBootstrap, MatchResults/ReturnToHub, MatchRecordRepository and MatchPlace lifecycle documents now carry the addenda.

New P0 findings: pre-start roster departure can strand MatchRuntimeService before profile readiness; MatchService currently passes a mutable snapshot rather than an immutable finalized result; duplicate reward transaction IDs do not compare grant payload fingerprints. Recommended design is a durable per-participant outbox, profile-side GrantId/fingerprint tombstone and session-fenced application through PlayerDataService. MatchBackend remains the proposed orchestration facade with MatchRecordRepository as the sole persistence owner.

Next: owner approval of the outbox/result/recovery model; finalize roster-loss/disconnect/partial-return policies; reconcile MatchPlace composition and shutdown; author map manifest/objective content; continue the Top 50 dated evidence audit. All recommendations remain design proposals.

**Boundary:** no implementation, tests, playtests, Studio/runtime execution, publishing or deployment. No Lua source changed. V1 remains incomplete, non-operational and not monetized.

---
## 2026-12-26 — Profile lease fencing and ordered persistence checkpoint

A new static source review identified a P0 profile-integrity concern: current SessionLock uses JobId + ExpiresAt only, _updateOwnedSession checks an expiry timestamp captured before a yielding UpdateAsync, and ReleaseProfile clears the lock by JobId. There is no unique token per profile acquisition. Delayed work from an old Player instance can potentially collide with a new same-server acquisition for the same UserId. This is a static risk inference, not an executed race.

New design artifact: [[Profile Lease Fencing Ordered Persistence and Shutdown Design]]; source companion [Research/52](https://github.com/enginejank-arch/Afterlife/blob/main/Research/52%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Shutdown%20Design.md).

Proposed corrections: fresh per-acquisition LeaseToken/generation, token and current-expiry checks inside every UpdateAsync transform, token-aware release, per-user serialized queue covering all mutations/retries/cache publication, outbox tombstone replay-horizon policy, and one shutdown coordinator with a bounded drain below Roblox's 30-second BindToClose wait.

Current game source compare from previous checkpoint dd271be9c7de115bcbe3b589541a00ece764b47d to 3dfaa3271b89be554be8674400f97fa41dda239d contained one added research document only (Research/Build an AI Competitive Evidence Profile and December 2026 Update Audit.md); no Lua paths changed. This new file is cross-genre tycoon/progression research, not a direct horror competitor. Transfer only carefully bounded lessons about visible progression, event cadence, creator education and fair acceleration.

**P0 sequence:** acquisition-scoped lease fence; ordered per-user mutation queue; reward outbox + tombstone replay horizon; shutdown drain; then MatchPlace composition and immutable result/reward/return lifecycle. No implementation, tests, playtests, Studio/runtime execution, publishing or deployment occurred.


---

## 2026-12-26 — Fresh static source re-audit and V1 handoff

Added [[AFTERLIFE December 26 Source Re-Audit and V1 Design Handoff]] in the vault and source [Research/54](https://github.com/enginejank-arch/Afterlife/blob/main/Research/54%20-%20AFTERLIFE%20December%2026%20Static%20Source%20Re-Audit%20Persistence%20Integrity%20and%20V1%20Research%20Update.md).

The re-audit confirms the acquisition-token lease gap in PlayerDataService, missing per-user ordered persistence queue, PlayerRemoving/profile-release versus match reward conflict, and incomplete MatchPlace composition root. It adds current Roblox DataStore retry/ordering and ProcessReceipt evidence, plus the December 2026 platform horror/co-play signals. These are source-derived risks and design implications, not executed failures or guaranteed market outcomes.

**Next P0:** acquisition-scoped lease fencing; serialized per-user mutations/retries/cache publication; durable reward outbox and replay-horizon tombstones; bounded shutdown; roster-loss/reward lifecycle; single MatchRecordRepository persistence owner; complete MatchPlace dependency and listener ordering; immutable result and return ownership.

**Boundary:** no Lua source changed, no tests/playtests/Studio/runtime execution, no publishing/deployment. V1 remains incomplete, non-operational and not monetized.


---

## 2026-12-26 — Inventory transaction and MatchBackend ownership continuation

Updated the InventoryService main contract and atomic transaction addendum to reconcile the required ApplyInventoryTransaction/GetTransactionStatus API, canonical payload fingerprint, same-operation replay, all-or-nothing candidate commit, two-player transfer boundary, item-use handoff and dependent-service ledger retention.

Added [[AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]] and source [Research/55](https://github.com/enginejank-arch/Afterlife/blob/main/Research/55%20-%20AFTERLIFE%20MatchBackend%20Persistence%20Ownership%20Launch%20Recovery%20and%20Inventory%20Contract%20Reconciliation.md). Static source confirms MatchBackend currently owns the MatchTransfers DataStore, lobby key construction and UpdateAsync transitions, while its contract expects MatchRecordRepository. The proposed migration preserves MatchBackend as orchestration facade and makes MatchRecordRepository the sole durable writer, with a schema-compatible first extraction and no dual-write.

TeleportAsync launch remains a distributed side effect that cannot be atomically committed with DataStore. Preserve Pending for uncertain invocation; do not claim exactly-once launch or relaunch on timeout alone.

**Boundary:** no Lua source changes, tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Objective adapter and map graph continuation

Updated [[Map Manifest and Objective Graph Design]] with stable candidate objective IDs and dependency graphs for Forgotten Valley and Hollow Forest, plus the current ObjectiveService runtime attribute projection. Updated [[API Contracts/ObjectiveService - API Contract.]] to separate trusted world interaction authorization from objective state ownership.

Added [[AFTERLIFE Objective Interaction Adapter and Map Graph Design Handoff]] and source [Research/56](https://github.com/enginejank-arch/Afterlife/blob/main/Research/56%20-%20AFTERLIFE%20ObjectiveService%20Source%20Alignment%20Trusted%20Interaction%20Adapter%20and%20Candidate%20Map%20Graphs.md). Static review found that current ObjectiveService exposes UpdateProgress but not the contract's InteractWithObjective, lacks phase/spatial/line-of-sight validation itself, and has fixed per-player/per-objective interaction-ledger ceilings. Candidate graphs remain unapproved content proposals; no map assets or Lua source were created.

**Boundary:** design/research only. No tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Resource, crafting and shelter transaction integration

Updated InventoryService, ResourceService, CraftingService and ShelterService contracts to use one atomic inventory mutation boundary. ExpectedRevision is a concurrency precondition, not part of the semantic payload fingerprint. Resource collection uses node generations; craft commit consumes all inputs and grants all outputs at once; shelter placement consumes one BuildableKit and uses a linked compensation obligation only after definitive failure.

Added [[AFTERLIFE Resource Crafting Shelter Transaction Handoff]] and source [Research/57](https://github.com/enginejank-arch/Afterlife/blob/main/Research/57%20-%20AFTERLIFE%20Resource%20Crafting%20Shelter%20Atomic%20Transaction%20Integration%20Design.md). All numeric catalogs, reservation TTLs and final public tuples remain design gates.

**Boundary:** no Lua source modules were authored or modified; no tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Threat ability catalog and counterplay continuation

Updated [[ThreatService - API Contract]] with candidate stable ability IDs for DisasterController and Warden, bounded threat resource policy, telegraph/recovery grammar, counterplay, spawn/objective/extraction exclusions, accessibility parity and no-pay-to-win constraints. Added [[AFTERLIFE Threat Ability Catalog and Counterplay Handoff]] and source [Research/58](https://github.com/enginejank-arch/Afterlife/blob/main/Research/58%20-%20AFTERLIFE%20Threat%20Ability%20Catalog%20and%20Counterplay%20Design.md).

**Boundary:** ability content is proposed only; no ThreatService Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.


---

## 2026-12-26 — Immutable result, reward fingerprint and pre-start roster recovery

Added [[AFTERLIFE Immutable Result Reward Fingerprint and Roster Recovery Handoff]] and source [Research/59](https://github.com/enginejank-arch/Afterlife/blob/main/Research/59%20-%20AFTERLIFE%20Immutable%20Results%20Reward%20Fingerprints%20and%20Pre-Start%20Roster%20Recovery.md). Updated RewardService, PlayerDataService, MatchPlaceBootstrap and MatchResults/ReturnToHub contracts.

Static source review confirms RewardService currently grants from a mutable match snapshot; PlayerDataService reward tombstones do not compare grant payload fingerprints or RewardDefinitionVersion; departed participants can lose live-session access before grants apply; and MatchRuntimeService can wait indefinitely after a pre-start roster departure. The design now requires a versioned GrantId/fingerprint, durable participant outbox, lease-owned profile application and explicit pre-start roster-loss state.

**Boundary:** no Lua source changes, tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Client, monetization and operations design continuation

Added [[AFTERLIFE Client Experience Architecture and Accessibility Handoff]] with source [Research/60](https://github.com/enginejank-arch/Afterlife/blob/main/Research/60%20-%20AFTERLIFE%20Client%20Experience%20Architecture%20and%20Accessibility%20Design.md). It defines the client composition root, screen flows, role reveal, HUD, input abstraction, camera/audio/animation and accessibility requirements.

Updated [[EconomyService and ReceiptHandler - API Contract]] with PurchaseId payload fingerprints, immutable ProductId/grant-version mapping, one receipt authority, and permanent pass versus free-trial ownership semantics. Added [[AFTERLIFE Monetization Analytics Privacy and Operations Handoff]] and source [Research/61](https://github.com/enginejank-arch/Afterlife/blob/main/Research/61%20-%20AFTERLIFE%20Fair%20Monetization%20Operational%20Readiness%20Analytics%20and%20Privacy%20Design.md). It defines cosmetic-first policy, event dictionary, D1/D7/D30 funnel questions, privacy/retention classes, kill switches, support and rollback.

**Boundary:** no client/server Lua implementation, tests, Studio/runtime execution, product creation, publishing, deployment or human playtesting.


---

## 2026-12-26 — December horror competitor research update

Added [[Research/AFTERLIFE December 2026 Horror Competitor Snapshot and Design Implications]] and source [Research/62](https://github.com/enginejank-arch/Afterlife/blob/main/Research/62%20-%20AFTERLIFE%20December%202026%20Roblox%20Horror%20Competitor%20Snapshot%20Update%20Cadence%20and%20Design%20Implications.md). It captures Roblox Replay's 2026 horror/co-play signals, current official Horror Spotlight titles, a Dandy's World official page snapshot and secondary 99 Nights/Pressure/Forsaken update/community evidence with explicit source grades.

Design implications: visible team contribution, voice-independent communication, readable threat telegraphs, party continuity, fast onboarding and cosmetic expression. Public visits/favorites/active users are not D1/D7/D30 retention, payer conversion or revenue. The Top 50 title-level shop/update/creator evidence audit remains open.


---

## 2026-12-26 — Map resource, item, recipe and shelter catalogs

Added [[AFTERLIFE Map Resource Item Recipe and Shelter Catalog Handoff]] and source [Research/63](https://github.com/enginejank-arch/Afterlife/blob/main/Research/63%20-%20AFTERLIFE%20Map%20Resource%20Item%20Recipe%20and%20Shelter%20Catalog%20Design.md). It defines candidate shared item IDs, map-specific resource regions, recipe IDs, BuildableKits, objective dependencies and rules against paid/unique-random required resources. Quantities, stack/weight limits, yields, respawn, buildable footprints, durability and numeric balance remain pending.

**Boundary:** design only; no source modules, map assets, tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Combat state and individual escape ownership

Added [[AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]] and source [Research/64](https://github.com/enginejank-arch/Afterlife/blob/main/Research/64%20-%20AFTERLIFE%20Combat%20State%20Individual%20Escape%20and%20Match%20Outcome%20Ownership%20Audit.md). Updated ObjectiveService and MatchService contracts and created [[CombatService and SurvivorStateService - API Contract]]. Static review confirms ObjectiveService currently tracks final escape as a team boolean, MatchService resolves SurvivorVictory from that boolean and maintains its own ActiveSurvivorCount; no CombatService/SurvivorStateService/HealthService module was found. Individual escape, damage/downed/revive, elimination and disconnect/rejoin state now have explicit proposed owners.

**Boundary:** design only; no source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — P0 persistence and transfer ownership deep re-audit

Reconnected to both private GitHub repositories and re-read the current source and vault state. Latest heads at review:
- obsidian-afterlife main: 2684b2639328f4aabe406c354c930a9177eed3aa
- Afterlife main: 0fbd0c26dd4c3246ad910303383e6b9cbdb519d0

### Completed in this design pass

- Source Research/65 refines acquisition-token fencing, per-user ordered queues, reward fingerprints/outbox, tombstone replay horizon, legacy schema migration, mixed-version safety and one shutdown coordinator.
- Source Research/66 refines MatchBackend/MatchRecordRepository single-writer ownership, compatibility-first extraction, staged future indexing, launch uncertainty and monotonic arrival/failure recovery.
- Vault [[Architecture/Profile Lease Fencing Ordered Persistence and Shutdown Design]] updated with source-grounded findings.
- Dashboard and research indexes updated.

### Fresh source facts

- PlayerDataService still uses JobId + ExpiresAt only; renewal/release are not fenced by a unique acquisition token.
- PlayerDataService has no per-user queue spanning writes, retries and cache publication; reward tombstones do not fingerprint payloads.
- MatchBackend owns AFTERLIFE_MatchTransfers_v1 and L_<LobbyId> directly; no MatchRecordRepository source module exists.
- MatchBackend has one current record per lobby and can replace a terminal record; historical attempt retention needs a separate archive policy.
- MatchBackend aggregate failure handling can race a late RecordArrival because NotLaunched is not an accepted arrival state.
- MatchPlaceBootstrap still starts only arrival/profile/monetization; it does not compose the complete match gameplay graph.

### Ordered remaining P0 queue

1. Finish profile lease/outbox contract tuples and policy decisions without inventing production values.
2. Finish MatchBackend/MatchRecordRepository public tuples, schema/revision model and migration/retention rules.
3. Finish MatchPlace composition order, event subscription order, pre-start roster loss, shutdown drain and return-to-hub ownership.
4. Finalize provisional RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy recommendations; preserve owner approval gates.
5. Finish Inventory/Resource/Crafting/Shelter exact transaction tuples and compensation rules.

P1 then continues with combat/individual escape, threat effect integration, trusted objective adapters and map manifests, client experience/accessibility, monetization and operations. P2 competitor Top 50 evidence audit remains open.

**Execution boundary:** no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment. Human playtesting remains gated until a fully functional, operational and monetized V1 exists.


---

## 2026-12-26 — MatchPlace lifecycle and provisional policy design

Added source Research/67 and Research/68:
- Research/67: exact MatchPlace construction/start order, final arrival event ordering, pre-start roster-loss recovery, immutable result/reward/return sequencing and single shutdown coordinator.
- Research/68: provisional RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy recommendations, including AtLeastOneEscaped as a proposed initial team rule, individual outcome preservation, reconnect grace states and anti-farm reward constraints.

The policy recommendations do not invent numeric values. Owner approval remains required before production use. The conservative pre-start roster-loss recommendation remains abort-to-return; no silent roster shrink.

**Boundary:** no Lua implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Inventory and gameplay transaction tuple reconciliation

Added source Research/69 and updated the InventoryService, ResourceService, CraftingService and ShelterService vault contracts. The exact public mutation tuples now share stable status semantics and distinguish client request correlation from server-owned operation IDs. Crafting uses one atomic inventory transaction; shelter placement consumes a BuildableKit rather than charging recipe ingredients twice; compensation is prohibited while the original operation is uncertain.

Numeric item/stack/weight limits, resource yields/respawns, recipe costs/timings, shelter reservation TTL and structure balance remain open owner-controlled values.

**Boundary:** contract/design updates only; no source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.


---

## 2026-12-26 — Combat, threat, objective and map runtime design

Added source Research/70 and the vault EscapeCoordinator contract. Refined CombatService/SurvivorStateService exact status tuples, ThreatService ability/effect routing, ObjectiveService extraction readiness versus individual escape, and map manifest compilation into current runtime hierarchy.

Fresh source findings include missing server-side world interaction validation in ObjectiveService, fixed interaction ledger caps, missing dependency failure propagation, team-level final escape boolean and no canonical participant state owner. MapLoader's exact required template hierarchy is documented; no map templates exist.

P1 remaining order:
1. CombatService/SurvivorStateService and EscapeCoordinator contract approval.
2. Threat ability effect adapters and map-specific effect routing.
3. Trusted objective interaction adapter and dependency-failure handling.
4. Exact map manifests and map assets, preserving numeric tuning as owner-approved data.
5. Client combat/extraction HUD and accessibility integration.
6. Monetization/operations follow-through and Top 50 competitor evidence audit.

**Boundary:** design/contract updates only. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Client experience and accessibility re-audit

Added source Research/71 and updated the client architecture handoff. Confirmed both Rojo project mappings remain server-only, no src/client or src/shared tree exists, and WaitingRoomServer is the only current client-facing remote owner. Research/71 defines the client controller graph, all major screen flows, lobby compatibility, MatchPlace request protocol requirements, cross-platform Input Action System, accessibility and streaming constraints.

Official Roblox Creator Hub research is cited in Research/71. No client source or project mapping was created.

**Boundary:** design/research only; no implementation, testing, Studio/runtime execution, publishing, deployment or playtesting.


---

## 2026-12-26 — Monetization receipt and operations source re-audit

Added source Research/72 and updated EconomyService/ReceiptHandler and the monetization operations handoff. Direct source review confirms empty product/pass catalogs, zero PlaceId sentinels, current ProcessReceipt ownership, PurchaseId/ProductId-only profile tombstones and UserOwnsGamePassAsync-only pass checks.

Official Creator Hub research confirms concurrent receipt callbacks across servers, no time-based NotProcessedYet retry, BindReceiptHandler as an alternative routing system, and separate temporary trial Active versus permanent Owned pass semantics. The profile lease/queue/fingerprint design is a prerequisite to monetized V1.

No product IDs/prices or products were created. No implementation, testing, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 1

Added source Research/73 and a dated appendix to the vault Top 50 Comparative Database. Five titles audited: 99 Nights in the Forest, DOORS, Pressure, Forsaken and Dandy's World. The appendix separates official game-page/update evidence from secondary shop trackers and third-party creator samples. It records current activity as snapshots only, not retention.

The remaining 45 title-level shop/update/creator audits and repeat 7/30/90-day samples remain open. Private competitor D1/D7/D30, payer conversion and revenue are not inferred.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 2

Added source Research/74 and a second dated appendix to the vault Top 50 Comparative Database. New titles: Natural Disaster Survival, Piggy, Evade, The Mimic and Survive the Killer. Total title-level audit coverage is now 10 of 50.

The shop audit records role/progression/movement advantages visible in some competitors (e.g., paid killer chance, double-jump, paid revives and progression skips) as patterns AFTERLIFE should not copy. Evidence gaps remain for The Mimic and Survive the Killer creator samples. Forty titles remain.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 3

Added source Research/75 and the vault Top 50 database appendix for curated ranks 11–15. New audits: Jailbreak, Royale High, Tower of Hell and BedWars. Piggy is cross-referenced to Research/74 rather than duplicated. Total unique title-level coverage is now 14/50, with 36 remaining.

AFTERLIFE implications: one short next-action objective per phase; visible shared progress; optional seasonal world dressing; cosmetic identity; no paid competitive kits; short retry/return flow; mobile performance; and a sustainable update cadence.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 4

Added source Research/76 and the vault Top 50 database appendix for curated ranks 16–20. New audits: MeepCity, Welcome to Bloxburg, Work at a Pizza Place and Arsenal. Natural Disaster Survival cross-references Research/74. Unique title-level coverage is now 18/50, with 32 remaining.

AFTERLIFE implications: visible survivor jobs and shared progress, a low-friction social hub, earnable shelter functionality, optional seasonal activities, transparent contribution rewards, forgiving event calendars, mobile performance and no paid competitive power. MeepCity evidence is sparse; do not infer causes of decline from public activity alone.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 5

Added source Research/77 and the vault Top 50 database appendix for curated ranks 21–25. New audits: RIVALS, Blade Ball, Evade and Rainbow Friends. The Mimic cross-references Research/74. Unique title-level coverage is now 22/50, with 28 remaining.

AFTERLIFE implications: no paid weapons or combat kits, readable threat telegraphs/counterplay, visible voice-independent rescue, free seasonal participation without Robux-linked event pressure, accessible horror cues and accurate playable-content announcements. Rainbow Friends Chapter 3 source discrepancy is explicitly flagged.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 6

Added source Research/78 and the vault Top 50 database appendix for curated ranks 26–30. New audits: The Strongest Battlegrounds, Shindo Life, All Star Tower Defense [OG], Tower Defense Simulator and Pet Simulator 99. Unique title-level coverage is now 27/50, with 23 remaining.

AFTERLIFE implications: no paid combat power or early access to competitive abilities; all required utility earnable; shared objectives credit solo and group contribution fairly; hazard telegraphs and recovery; deterministic cosmetic reward paths; no paid automation, resource multipliers or inventory capacity. Pet Simulator 99's solo-equal shared objective contribution is a useful social/co-op pattern.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 7

Added source Research/79 and the vault Top 50 database appendix for curated ranks 31–35. New audits: Anime Adventures, Anime Defenders, Blue Lock: Rivals and Bee Swarm Simulator. Dandy's World cross-references Research/73. Unique title-level coverage is now 31/50, with 19 remaining.

AFTERLIFE implications: no paid role capability, damage, health, escape, crafting speed, resource yield, objective speed, randomized ability odds, reroll tokens or exclusive team utility; seasonal quests remain optional; show shared and individual contribution; support solo players; keep cosmetics readable. Fan-made/unofficial IP status and changing Beesmas soft-launch details are explicitly caveated.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 8

Added source Research/80 and the vault Top 50 database appendix for curated ranks 36–40. New audits: The Forge, Phantom Forces, Escape Tsunami for Brainrots and Steal An Egg. Forsaken cross-references Research/73. Unique title-level coverage is now 35/50, with 15 remaining.

AFTERLIFE implications: no paid survival/counterplay power; no paid crafting speed, quality, capacity or resource multipliers; weapons earned through progression; hazards readable; seasonal content optional; social conflict requires fair protection/recovery; no exclusive gameplay rewards gated behind bundle purchases. Phantom Forces is a contrast case for earned rank-based weapons and no known gamepasses.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 9

Added source Research/81 and the vault Top 50 database appendix for curated ranks 41–45. New audits: Mining Simulator 2, Murderers VS Sheriffs, Hypershot, Speed Run 4 and Restaurant Tycoon 2. Unique title-level coverage is now 40/50, with 10 remaining.

AFTERLIFE implications: no paid resource/crafting capacity, weapons or case-luck; no paid movement/flight or skip-to-win; shared server goals should reward solo and party contribution; deterministic free seasonal paths; save recovery and save-on-exit are core data-integrity UX. Conflicting shop snapshots are date-labeled, not normalized into invented canonical prices.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Competitor Top 50 title-level audit batch 10 — all ranks complete

Added source Research/82 and the vault Top 50 database appendix for curated ranks 46–50. New audits: Theme Park Tycoon 2, Build A Boat For Treasure, Mad City: Chapter 2 and Epic Minigames. Survive the Killer cross-references Research/74.

**All 50 curated rank positions are now accounted for.** Six titles repeat across the ranking list, so the work covers 44 distinct experiences. This completes the initial title-level audit phase, not the deeper competitor intelligence program. Remaining work: evidence-quality re-audit, full store prompt captures, 90-day update timelines, top-20 YouTube/Shorts/TikTok creator samples and 7/30/90-day repeat creator sampling. Private retention/revenue remains unavailable without developer disclosure.

**Boundary:** research/design only; no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — Current source static re-audit and competitor scan closure

Added source Research/83 and updated the unified knowledge map. Current source tree: 123 tracked entries and 21 Luau files (19 services, two bootstraps), no client/shared tree and no map assets. Research/83 records the exact persistence, MatchPlace, reward, objective, escape, map and monetization blockers.

All 50 curated rank positions are accounted for; six repeated titles mean 44 distinct experiences. The deeper competitor program remains open for in-game store capture, 90-day update timelines, top-20 creator samples and repeat 7/30/90-day creator sampling.

Next queue:
1. Reconcile source README, vault dashboard, knowledge map and contracts to exact source truth.
2. Complete profile lease fencing, per-user queue, durable reward outbox, receipt fingerprint and shutdown design.
3. Complete MatchBackend/MatchRecordRepository single-writer ownership and launch recovery.
4. Complete MatchPlace composition, event ordering, pre-start roster loss, immutable results and return flow.
5. Finalize provisional RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy for owner review.
6. Complete exact gameplay API tuples and trusted interaction adapters.
7. Continue map/client/monetization/analytics/operations design.
8. Deepen competitor evidence quality and creator/update sampling.

**Boundary:** no implementation, testing, playtesting, Studio/runtime execution, publishing or deployment.


---

## 2026-12-26 — P0 profile persistence protocol deepening

Added source Research/84 and reconciled the PlayerDataService API contract and Profile Lease architecture. Next P0 work remains MatchBackend/MatchRecordRepository single-writer ownership and migration/recovery; then MatchPlace lifecycle/event ordering/pre-start roster loss; then immutable results/outbox and policy approval. No implementation/testing.


---

## 2026-12-26 — P0 MatchBackend ownership and transfer recovery deepening

Added source Research/85 and updated MatchRecordRepository/MatchBackend contracts and architecture handoff. Next P0 after this is MatchPlace lifecycle: consumer/producer event ordering, pre-start roster loss, all-profile readiness, immutable results and return-to-hub. Then finalize RewardPolicy/DisconnectPolicy/SurvivorVictoryPolicy and exact gameplay API tuples.

**Boundary:** design only; no implementation, testing, Studio/runtime, publishing or deployment.


---

## 2026-12-26 — P0 MatchPlace lifecycle and pre-start recovery

Added source Research/86 and the MatchRuntimeService API contract. Next sequence: finalize RewardPolicy/DisconnectPolicy/SurvivorVictoryPolicy; reconcile immutable results/outbox/return contracts; then exact gameplay API tuples and trusted interaction boundaries. No implementation/testing.


---

## 2026-12-26 — P0 outcome policy exact tuples

Added source Research/87 and Match Outcome Policies API contract; updated RewardService, Combat/SurvivorStateService, MatchService and MatchResults/ReturnToHub contracts. Next P0 is to reconcile immutable result/outbox/return data model and exact transaction API, then exact Inventory/Resource/Crafting/Shelter tuples. Numeric reward/grace/timing values remain owner decisions. No implementation/testing.


---

## 2026-12-26 — P0 immutable result, reward outbox and return ledger

Added source Research/88 and updated MatchResults, RewardService, MatchService and MatchPlace bootstrap contracts. Next P0 is exact Inventory/Resource/Crafting/Shelter/Combat/Threat/Escape transaction tuples and trusted server interaction boundaries, followed by map manifests/client accessibility. The MatchResultsRepository aggregate ownership and return target remain owner decisions. No implementation/testing.


---

## 2026-12-26 — Gameplay transaction and trusted interaction boundary

Added source Research/89 and TrustedInteractionAdapter API contract; updated ObjectiveService, InventoryService, ResourceService, CraftingService, ShelterService and Map Manifest contracts. Next queue: finalize ThreatService/CombatService effect tuples and map-specific objective/resource/shelter manifest; then client UI/input/accessibility. No implementation/testing.


---

## 2026-12-26 — Threat/combat effect ownership and exact tuples

Added source Research/90 and updated ThreatService, Combat/SurvivorStateService and EscapeCoordinator contracts plus map manifest architecture. Next queue: complete map-specific manifest authoring (objective/resource/shelter/interaction/extraction IDs) without inventing numeric balance; then client UI/input/accessibility and operational/analytics design. No implementation/testing.


---

## 2026-12-26 — Versioned map manifest drafts

Added Research/91 and source Design/Maps YAML drafts for Forgotten Valley, Hollow Forest and shared item/recipe/buildable catalog. Next: resolve map story/graph and item/recipe ownership with owner approval, then build the non-runtime manifest compiler specification and content validation checklist. Numeric yields/costs/limits/asset IDs remain TBD. No assets or implementation.


---

## 2026-12-26 — Client UI, remote protocol and accessibility design

Added source Research/92, Design/Client/ClientArchitecture.md, Design/Client/MatchRemoteProtocol.md and vault Match Client/Remote API contract. Next queue: continue client screen-by-screen specifications and asset requirements, then analytics/privacy/operations and deeper competitor evidence. No client code, Rojo mappings, tests or runtime work.


---

## 2026-12-26 — Analytics, privacy and operations design

Added Research/93 plus Design/Operations/AnalyticsEventSchema.yaml, FeatureFlagRegistry.yaml and IncidentRunbook.md. Roblox custom-event constraints are recorded (server-only, published game, 100 names, 3 fields, rate limit 120 + 20×CCU/min, 90-day roll-off). Next queue: full competitor evidence normalization and 90-day update/creator sampling; then complete remaining map/client/monetization owner decisions. No analytics or ops implementation/testing.


---

## 2026-12-26 — Direct horror competitor 90-day timelines and creator sample

Added source Research/94 and vault Top 50 database appendix for ten direct competitors. Next research queue: fill creator gaps, collect top-20 YouTube/Shorts/TikTok samples, repeat 7/30/90-day capture and verify full in-game purchase prompts. Do not infer private retention/revenue. Continue map/client/operations design in parallel. No implementation/testing.


---

## 2026-12-26 — Map manifest extraction semantics correction

Updated both map YAML drafts and Map Manifest architecture: IsFinalEscape is only a legacy projection for extraction readiness; individual escape is a per-player EscapeCoordinator/SurvivorStateService transition. Current ObjectiveService boolean is not sufficient. Runtime integration remains blocked; no implementation/testing.


---

## 2026-12-26 — Client screen-by-screen specifications

Added Research/95, Design/Client/ScreenSpecifications.md and AssetRequirements.md; updated the vault client architecture handoff. Next: finish client navigation and accessibility acceptance matrix, then creator sampling and store-prompt evidence. No client implementation/assets/testing.


---

## 2026-12-26 — Creator discovery sample batch 2

Added Research/96 and updated the vault Top 50 database. Continue toward a true top-20 YouTube long-form/Shorts/TikTok sample per direct title, with consistent date/view/like capture and channel-level deduplication. Prioritize Pressure, The Mimic and Survive the Killer evidence gaps. Repeat 7/30/90-day sampling remains open. No private metrics inferred.


---

## 2026-12-26 — Roblox safety and content maturity design

Added Research/97 and Design/Client/CommunicationAndSafety.md. Next queue: continue creator/store evidence, finalize content maturity questionnaire after assets, and keep player communication on TextChatService. No custom chat or moderation implementation/testing.


---

## 2026-12-26 — V1 map encounter beat sheets

Added Research/98 and Design/Maps encounter-flow drafts for Forgotten Valley and Hollow Forest. Next: reconcile map story/graph with owner decisions, then continue creator/store evidence and finalize remaining operational readiness decisions. No map assets or implementation.


---

## 2026-12-26 — V1 readiness master gate register

Added Research/99 and Design/Operations/V1ReadinessGate.md. Use G0–G9 as the ordered go/no-go checklist. Current state: G0 complete; G1 in progress; G2–G7 incomplete; G8 design-only; G9 blocked. Human playtesting only after all prior gates and explicit owner authorization. No implementation/testing.


---

## 2026-12-26 — Latest vault additions and AudioController static review

Added Research/100. The new HUD, asset, animation and product briefs are design-only. At the time of this checkpoint, AudioController was a vault-only prototype; it has since been preserved in the source repository at `prototypes/audio/AFTERLIFEAudioController.lua` and remains excluded from runtime until Audio API modernization, privacy-safe threat bands, deterministic ducking, bus/volume routing, cleanup and caption/visual event contracts are resolved. No testing or implementation.


**Audio prototype review correction:** static findings live in [[Audio/AFTERLIFE Audio Controller Prototype Review]]. The old vault path is historical; the preserved prototype now lives at [prototypes/audio/AFTERLIFEAudioController.lua](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/audio/AFTERLIFEAudioController.lua), excluded from runtime. No review prose is embedded in the Luau file.


---

## Current continuation checkpoint — source/Vault reconciliation (2026-12-26)

**Status:** Design/documentation only. **No source implementation, tests, playtests, Roblox Studio execution, deployment or production operations.** This checkpoint updates the continuation record after reading the connected Vault and source repositories. It does not promote proposed contracts to owner-approved decisions or production-ready state.

### Repositories and evidence reviewed

- Vault: `enginejank-arch/obsidian-afterlife`, branch `main`.
- Game source: `enginejank-arch/Afterlife`, branch `main`.
- Source baseline reviewed at commit `4902e9a5d43ac4eb25a889bb10dc56665f05e950`.
- Vault source pointers and static reviews were used as evidence; no runtime behavior was inferred.

### Confirmed source state

1. **Multiplayer foundation:** committed server-side lobby, matchmaking, transfer and profile primitives exist. The two bootstrap boundaries and Rojo mappings are server-only.
2. **MatchPlace composition:** `src/match/MatchPlaceBootstrap.server.lua` currently constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not compose/start the complete gameplay graph or MatchRuntimeService.
3. **Unwired existing services:** MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RoleService, RoleHistoryStore and RewardService are present as source modules but not constructed as the complete MatchPlace graph in the current bootstrap.
4. **Missing policy dependencies:** MatchService requires RewardService and a DisconnectPolicy; RewardService requires a RewardPolicy. The policy modules are not tracked in source. The exact policy recommendations in Research/68 and the outcome-policy contracts remain proposals until owner approval.
5. **Missing gameplay source:** InventoryService, ResourceService, CraftingService, ShelterService, ThreatService, MatchResultsService, ReturnToHubCoordinator, MatchRecordRepository and trusted world-interaction adapters are not present as runtime source modules. Their Vault contracts/designs are not implementation.
6. **Client/shared absence:** no `src/client` or `src/shared` runtime tree or client Rojo mapping is present. The existing client architecture, HUD, input, camera, animation and audio notes remain design material; the AudioController prototype review records its own static lifecycle/accessibility gaps.
7. **Maps/content:** server-side MapLoader expects authored map templates and stable marker folders; both maps' production templates/assets and fully reconciled content catalogs are not present in source.
8. **Configuration/monetization:** zero PlaceId sentinels are still described in the source README. The MonetizationCatalog's empty DeveloperProducts/GamePasses tables are intentional and must remain empty until real published Creator Hub identifiers and approved grant definitions exist.
9. **Durability/integration risks:** MatchBackend and MatchRecordRepository ownership/tuple semantics require reconciliation; disconnected-player reward durability conflicts with profile-session release; the result/reward/return outbox and pre-start roster-loss policies require final cross-contract alignment.
10. **No runtime claims:** this is a static, repository-based design checkpoint. Nothing in this note means the game has compiled, run, been tested, or is ready for players.

### Ordered continuation queue

The order below is dependency-driven. Each task is design/reconciliation only under the current directive.

| Order | Priority | Work package | Required output / exit condition |
|---:|---|---|---|
| 1 | P0 | Establish one source-of-truth register | Record each system's owner, contract version, source status, evidence link, unresolved conflict and owner approval state. Preserve committed code as evidence; do not claim runtime behavior. |
| 2 | P0 | Reconcile MatchBackend and MatchRecordRepository | One durable record writer/owner; canonical identity, transfer/reconciliation tuples, partial arrival, expiry and restart recovery. Preserve unknown/uncertain outcomes. |
| 3 | P0 | Finalize MatchPlace dependency/readiness design | Constructor dependency matrix for every existing/missing service; consumer-before-producer event order; readiness gates; startup failure and reverse shutdown sequence; pre-start roster-loss state. |
| 4 | P0 | Align profile ownership, rewards and receipts | PlayerDataService/profile lease fencing, reward outbox, disconnected-player grant recovery, receipt callback ownership and shutdown drain; no duplicate writers or speculative release. |
| 5 | P0 | Reconcile match result and return records | Immutable result fingerprint/version, per-player reward grant, partial return ledger, idempotent replay and recovery using the canonical backend owner. |
| 6 | P0 | Reconcile gameplay transaction contracts | Inventory atomic transaction envelope and exact result tuples aligned across resource collection, crafting, shelter placement/repair and objective event ingestion. Pending/Unavailable remain uncertain. |
| 7 | P0 | Preserve and complete owner-decision brief | Explicit alternatives and consequences for disconnect/rejoin, partial roster/return, retention/expiry, shutdown budgets, survivor victory, reward values, private party continuation, PlaceIds and personal housing V1 scope. Do not select for the owner. |
| 8 | P1 | Author versioned map/content manifests | Align both map manifests to MapLoader/ObjectiveService schema; objective graph, resource nodes, shelter regions, item/recipe/buildable catalog, threat abilities, stable interaction marker IDs and streaming classes. Exact balances/assets remain TBD until approved. |
| 9 | P1 | Specify threat/combat/survivor/escape | Single owner per state/effect; threat ability telegraphs and counterplay; combat effect ledger; individual escape; survivor status transitions and disconnect/rejoin interaction. No numeric balance invented. |
| 10 | P1 | Complete client/shared experience design | Client snapshot/intent protocol, remote schema, input action map, screen/HUD state matrix, accessibility, camera, audio/captions and animation-state contracts. Keep hidden threat/player data server-only. |
| 11 | P1 | Complete fair monetization/economy design | Cosmetic-first catalog specification, entitlement and receipt ledger fields, refund/support flow, analytics, privacy, kill switches and pricing research. Do not add fake IDs or pay-to-win advantages. |
| 12 | P1 | Complete operations/analytics design | Event dictionary, privacy/retention matrix, correlation IDs, incident taxonomy, recovery runbook, config/version governance and rollback plan. |
| 13 | P2 | Expand evidence-backed content and production pipeline | Continue dated competitor/update/creator research only where the Vault has coverage gaps; translate strongest ideas into map-specific asset briefs and production dependencies without duplicating existing idea banks. |
| 14 | Release gate | Record human-playtest entry criteria | Keep human playtesting blocked until a complete, operational, monetized V1 has been separately implemented and verified by authorized humans. This design-only checkpoint does not satisfy that gate. |

### Current next actionable item

Proceed with **Order 1: source-of-truth register**, then Order 2: MatchBackend/MatchRecordRepository single-writer reconciliation. Existing work in Research/66, 84–89 and the corresponding Vault architecture/contracts must be reconciled rather than duplicated. Record exact source paths and contract versions, identify conflicts line-by-line, and preserve every owner-only decision as unresolved.

### Governance

- Vault repository is the target for this phase. Game source repository is read-only evidence for this checkpoint.
- No tests, test scripts, test execution, playtests, Studio execution, implementation or deployment.
- Do not claim a multi-agent swarm; use a multi-lens review register if several review perspectives are valuable.
- Every new concept is a proposal unless the owner explicitly approves it.
- Maintain the user's required order; do not skip ahead around dependencies.
