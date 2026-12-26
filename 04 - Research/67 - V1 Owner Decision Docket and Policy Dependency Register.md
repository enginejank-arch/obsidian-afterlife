# AFTERLIFE V1 Owner Decision Docket and Policy Dependency Register

Date: 2026-12-26
Wave: 50
Status: GitHub-only design synthesis; owner decisions remain unapproved unless explicitly recorded
Scope: Product, multiplayer, gameplay, content, persistence, progression, monetization, operations, support, and V1 release decisions
Authority: This docket records questions and consequences. It does not make decisions on the owner's behalf.

## 1. Executive summary

Waves 32–49 established a substantial source-backed architecture baseline and repeatedly identified unresolved owner policy. Wave 50 consolidates those open questions into one decision register so that future design does not silently turn assumptions into product rules.

The most important conclusion is that AFTERLIFE's V1 critical path is constrained by a small set of policy clusters:
1. canonical player/roster and party rules;
2. match lifecycle, disconnect, rejoin, cancellation, and terminal outcome policy;
3. map content, objective, escape, and threat-controller rules;
4. reward/progression/economy and monetization policy;
5. persistence, transfer, receipt, and recovery ownership;
6. production configuration and release acceptance.

The docket deliberately does not select options, invent values, or convert current source defaults into owner approvals. Existing source behavior is evidence of current behavior only. Where the source has a conservative guard or provisional value, it remains a guard/default until the owner explicitly approves the product policy.

V1 remains incomplete, operationally unverified, and not monetized. No implementation, tests, Studio session, runtime simulation, publishing, deployment, or playtesting occurred. Human playtesting remains deferred until a complete, operational, monetized V1 exists and the owner explicitly authorizes that gate.

## 2. Evidence and status vocabulary

### 2.1 Evidence classes
- **Source fact** — directly visible in the reviewed game repository at the cited revision.
- **Vault design** — an existing proposal or contract, not necessarily approved.
- **Owner decision required** — product or operational policy cannot be inferred safely.
- **Platform constraint** — external platform behavior that the design must respect; it does not decide product policy.
- **Unknown** — evidence is insufficient; do not fill the gap by assumption.

### 2.2 Decision lifecycle
- **Unresolved** — no owner selection is recorded.
- **Discussed** — options and consequences have been documented.
- **Selected** — owner has expressed a choice, but the decision record is not yet fully versioned.
- **Approved** — explicit approval, approver, date, scope, and rationale are recorded.
- **Versioned** — immutable policy revision and effective boundary are recorded.
- **Designed** — dependent contract/design has been updated.
- **Implementation-authorized** — separate explicit authorization exists to change source. This status is not granted by this docket.
- **Implemented / Operationally observed / Release accepted** — evidence-based delivery states; none are asserted by this review.

A decision may be Approved without being Implemented. A design may be complete while its policy remains Unresolved. A source constant, README statement, or existing runtime behavior is never treated as owner approval by itself.

## 3. Decision register

### 3.1 Product scope and multiplayer shape

#### OWNER-001 — Canonical V1 roster size
- **Question:** Is the canonical total match size the earlier 5–9 players or the later 8–12 players?
- **Evidence:** Wave 45 records conflicting legacy GDD and later architecture/source targets. Current MultiplayerConfig contains provisional limits; README calls several values provisional.
- **Options:** Retain 5–9; adopt 8–12; choose another explicitly specified range; defer exact range while designing variable-roster contracts.
- **Dependencies:** LobbyPolicy, MultiplayerConfig, MapVoteService, MatchBackend roster validation, MatchArrivalService, RoleService, ObjectiveService, map capacity, UI, balancing, server performance budget.
- **Blocks:** Final lobby constraints, role ratios, objective participant thresholds, map capacity, matchmaking promises, release configuration.
- **Can proceed without answer:** Abstract roster cardinality, exact-roster transfer integrity, configurable thresholds, and validation rules.
- **Required approval:** Product owner. Must be versioned before final V1 capacity configuration.

#### OWNER-002 — Threat role assignment model
- **Question:** Is exactly one player-controlled Threat mandatory for every V1 match, and what happens when the eligible roster cannot supply one?
- **Evidence:** MatchService currently validates exactly one Threat; RoleService commits assignments through durable history. Older GDD mentions AI threat fallback; newer architecture does not reconcile it.
- **Options:** Require one human Threat and delay/cancel if unavailable; provide an AI Threat fallback; support a declared alternate mode; other owner-defined policy.
- **Dependencies:** RoleService, RoleHistoryStore, MatchService, MatchRuntimeService, Threat controller, matchmaking, disconnect/rejoin policy, map balance.
- **Blocks:** Role readiness, minimum viable roster, match start and cancellation behavior.
- **Can proceed without answer:** Role assignment persistence and fairness primitives; explicit “no fallback selected” state.
- **Required approval:** Product owner and gameplay owner.

#### OWNER-003 — Party continuity and matchmaking boundaries
- **Question:** Must a party remain together across lobby creation, transfer, disconnect, rejoin, and return-to-lobby?
- **Evidence:** Wave 44 identifies party continuity as unresolved; original design mentions private-group between-match voting and personal homes, not complete in current source.
- **Options:** Preserve full party where possible; preserve only original lobby roster; split on capacity/failure; treat parties as lobby-only; defer party support from V1.
- **Dependencies:** LobbyService, MatchBackend roster snapshot, transfer retry, MatchArrivalService, return routing, matchmaking.
- **Blocks:** Group guarantees and failure messaging; not the basic durable transfer contract.
- **Can proceed without answer:** Roster snapshot immutability and per-player admission identity.
- **Required approval:** Product owner.

#### OWNER-004 — Empty lobby and host lifecycle
- **Question:** What happens when the last member leaves an Open lobby, and what happens when a lobby becomes empty while Transferring?
- **Evidence:** README says empty Open lobby closes; empty Transferring lobby remains Transferring with no host until trusted completion. Wave 31 records this as existing behavior, not necessarily approved policy.
- **Options:** Keep current behavior; close/delete empty lobby in both phases; retain a recoverable transfer record while closing the lobby projection; another explicit lifecycle.
- **Dependencies:** LobbyService, MatchCoordinator, MatchBackend, host migration, cleanup, lobby UI.
- **Blocks:** Final membership/host lifecycle contract and recovery edge cases.
- **Can proceed without answer:** Preserve current behavior in design examples and keep transition handling explicit.
- **Required approval:** Product owner. No behavior change without approval.

#### OWNER-005 — Closed lobby retention and pruning
- **Question:** How long should closed lobby records remain available for diagnostics, idempotency, and support?
- **Evidence:** Earlier lobby contract leaves retention indefinite versus approved interval unresolved.
- **Options:** Indefinite retention; fixed TTL; tiered retention by terminal state; bounded count/age with durable audit elsewhere.
- **Dependencies:** Lobby persistence (if introduced), diagnostics, privacy/retention policy, support, recovery index.
- **Blocks:** Retention configuration and long-term storage budget, not in-memory lobby correctness.
- **Can proceed without answer:** Define record lifecycle and deletion authority without a numeric retention value.
- **Required approval:** Product/operations owner, with privacy review as applicable.

#### OWNER-006 — Readiness and match-start authorization
- **Question:** Is AllReady the final V1 readiness policy, and what should happen when a player becomes unready, leaves, or fails readiness during the start lock?
- **Evidence:** README says ReadinessPolicy="AllReady" is explicitly injected as a conservative startup gate, not an approved design. AllReady, invitation TTL, timings, and rate limits are provisional.
- **Options:** AllReady; host-start with minimum readiness; countdown/majority; another policy. Separately define start-lock behavior.
- **Dependencies:** LobbyPolicy, LobbyService, WaitingRoomServer, UI, roster lock, transfer coordinator.
- **Blocks:** Final start UX and configuration.
- **Can proceed without answer:** Server-authoritative readiness state and transition monotonicity.
- **Required approval:** Product owner.

### 3.2 Match lifecycle and participant policy

#### OWNER-007 — Missing arrival and partial-roster handling
- **Question:** If a roster member does not arrive, should the match wait, retry, start short-handed, replace the member, or cancel?
- **Evidence:** Waves 33, 44, and 48 define durable transfer and admission barriers but identify missing-arrival disposition as unresolved.
- **Options:** Bounded wait then cancel; bounded wait then start eligible roster; owner-defined minimum quorum; replacement/requeue; per-map policy.
- **Dependencies:** MatchBackend recovery, MatchArrivalService, MatchRuntimeService, roster barrier, role assignment, map objective thresholds, refund/reward policy.
- **Blocks:** Match startup terminal decision and reliable user journey.
- **Can proceed without answer:** Track exact expected/arrived/failed roster and preserve immutable transfer identity.
- **Required approval:** Product and multiplayer owners.

#### OWNER-008 — Disconnect policy by role and phase
- **Question:** What happens when Survivor or Threat disconnects in each match phase?
- **Evidence:** Wave 36 identifies missing canonical ParticipantStateService and unresolved DisconnectPolicy. MatchService requires a DisconnectPolicy function. Wave 49 confirms this mandatory constructor input is unavailable.
- **Options:** Pause/grace period; AI takeover; role-specific replacement; continue with adjusted win condition; terminate/refund; combinations by phase.
- **Dependencies:** ParticipantStateService, MatchService, MatchRuntimeService, Threat controller, objectives, escape, settlement, rewards, return routing.
- **Blocks:** Completing the MatchService dependency graph and defining fair terminal outcomes.
- **Can proceed without answer:** Canonical participant state vocabulary, event identity, and audit trail.
- **Required approval:** Product/gameplay owner; economy owner for compensation effects.

#### OWNER-009 — Rejoin eligibility and grace window
- **Question:** Can a disconnected player rejoin the same match, and under what identity, timing, role, and state conditions?
- **Evidence:** Wave 36 notes no rejoin grace/rejoin state. Match arrival is bound to durable transfer identity; a reconnect is not automatically the same as an authorized rejoin.
- **Options:** No rejoin; same-server-only reconnect; reserved-server rejoin within a grace window; owner-defined phase-specific policy.
- **Dependencies:** Admission authorization, participant state, profile lease, role history, map state, anti-duplication, reward eligibility.
- **Blocks:** Rejoin product promise and reconnect implementation design details.
- **Can proceed without answer:** Model rejoin as a distinct authenticated transition, never as fresh roster admission.
- **Required approval:** Product/security/multiplayer owners.

#### OWNER-010 — Match cancellation and compensation
- **Question:** Which failures cancel a match, who may authorize cancellation, and what (if anything) is compensated?
- **Evidence:** Wave 44 lists match cancellation unresolved; Wave 47 prohibits fabricated receipts and unreviewed admin mutation; RewardPolicy absent.
- **Options:** Automatic cancellation for defined pre-start failures; manual owner/operator authorization for incident cases; phase-specific termination; compensation only under a versioned policy.
- **Dependencies:** MatchService phases, transfer recovery, RewardService, receipt handling, support case workflow, settlement.
- **Blocks:** Terminal-state completeness, recovery playbooks, support explanations.
- **Can proceed without answer:** Distinguish Cancelled, Aborted, FailedToStart, and Completed as candidate terminal categories; do not assign compensation.
- **Required approval:** Product, operations, and economy owners.

#### OWNER-011 — Canonical match phase and terminal vocabulary
- **Question:** What is the canonical phase graph across lobby, transfer, admission, gameplay, escape, settlement, and return?
- **Evidence:** README says MatchService phase vocabulary must be reconciled with architecture lifecycle. Wave 44 separates these state machines; Wave 49 defines readiness barriers but does not approve the canonical product phase model.
- **Options:** Keep separate bounded state machines with a correlated journey projection; unify under one orchestrator; another explicit model.
- **Dependencies:** MatchService, MatchRuntimeService, client journey UI, telemetry, settlement, recovery.
- **Blocks:** Shared API and client state contract.
- **Can proceed without answer:** Keep subsystem-local states and forbid conflating lobby, transfer, and gameplay states.
- **Required approval:** Architecture owner, with product owner sign-off.

#### OWNER-012 — Return destination and post-match flow
- **Question:** Where does each player go after match completion, cancellation, disconnect resolution, or support recovery?
- **Evidence:** Wave 44 identifies return destination and idempotent return routing as unresolved.
- **Options:** Original lobby; public waiting room; personal home; party-preserving lobby; menu; phase/failure-specific routes.
- **Dependencies:** Teleport routing, party continuity, match settlement, profile lease release, client presentation.
- **Blocks:** Complete player journey and return UX.
- **Can proceed without answer:** Define terminal return intent and idempotent routing record without selecting a destination.
- **Required approval:** Product owner.

### 3.3 Maps, objectives, Threat controllers, and outcome

#### OWNER-013 — Map roster capacity and minimum playable roster
- **Question:** What roster sizes are supported by each map and each selected Threat mode?
- **Evidence:** OWNER-001 conflict; MapLoader requires structured map templates; no actual assets exist.
- **Options:** One shared capacity range; map-specific capacity; mode-specific capacity; staged capacity across V1.
- **Dependencies:** Map manifests, spawn points, role assignment, objective required-player thresholds, performance budget.
- **Blocks:** Final map manifest validation and matchmaking capacity.
- **Can proceed without answer:** Manifest schema can include min/max/ideal roster fields as required owner-supplied values.
- **Required approval:** Product and map/gameplay owners.

#### OWNER-014 — Forgotten Valley objective and outcome policy
- **Question:** What exact objective graph, disaster progression, resource/shelter requirements, evacuation threshold, and victory conditions define the map?
- **Evidence:** Wave 45 proposes disaster/flooding/infrastructure/evacuation identity but exact objective chain and escape threshold remain unresolved.
- **Options:** Owner-authored fixed graph; parameterized graph with map variants; staged V1 objective subset; other.
- **Dependencies:** ObjectiveService, MapContentManifest, Disaster Controller, ResourceNode/Inventory/Crafting/Shelter services, EscapeSession, OutcomePolicy, UI.
- **Blocks:** Complete Forgotten Valley content and victory policy.
- **Can proceed without answer:** Define graph schema, validation, server-authoritative progress, dependency-failure behavior.
- **Required approval:** Product and map/gameplay owners.

#### OWNER-015 — Hollow Forest objective and outcome policy
- **Question:** What exact Warden behavior, research-facility discovery, survival counterplay, objective chain, escape threshold, and victory conditions define the map?
- **Evidence:** Wave 45 proposes Warden/research-facility/forest escape identity; exact chains and policy remain unresolved.
- **Options:** Owner-authored fixed graph; modular objective branches; staged V1 subset; other.
- **Dependencies:** ObjectiveService, MapContentManifest, Warden controller, Survivor condition/resources, EscapeSession, OutcomePolicy, UI.
- **Blocks:** Complete Hollow Forest content and victory policy.
- **Can proceed without answer:** Define manifest schema, threat ability slots, trusted interaction contract, graph reachability checks.
- **Required approval:** Product and map/gameplay owners.

#### OWNER-016 — Per-player escape and aggregate victory rules
- **Question:** Does one escape, a threshold, a majority, all survivors, or another condition determine SurvivorVictory? How are individual escape rewards distinguished from team outcome?
- **Evidence:** Current ObjectiveService exposes a global FinalEscapeComplete boolean and MatchService resolves SurvivorVictory from it. Wave 45 identifies missing per-player verified escape evidence and explicit map-owned OutcomePolicy.
- **Options:** Any one verified escape; fixed count; percentage/quorum; all eligible survivors; map-specific policy; separate team and individual outcomes.
- **Dependencies:** EscapeSession, ObjectiveService, MatchService, RewardPolicy, achievements, analytics, disconnect policy.
- **Blocks:** Correct outcome calculation and escape reward eligibility.
- **Can proceed without answer:** Design immutable per-player escape records and keep aggregate outcome as an injected policy.
- **Required approval:** Product/gameplay/economy owners.

#### OWNER-017 — Objective failure and recovery semantics
- **Question:** What happens when a required objective becomes impossible because of player loss, destroyed interaction target, timer expiry, or dependency failure?
- **Evidence:** Waves 34 and 45 identify dependency softlocks and missing dependency failure strategies.
- **Options:** Fail downstream branch; substitute alternate objective; lower requirement under approved policy; cancel match; map-specific recovery.
- **Dependencies:** Objective graph validator, MapContentManifest, ParticipantStateService, EscapeSession, OutcomePolicy.
- **Blocks:** Proof that every shipped map has reachable terminal outcomes.
- **Can proceed without answer:** Encode explicit failure strategy in each objective definition; reject unspecified required-node failure behavior.
- **Required approval:** Map/gameplay owner.

#### OWNER-018 — Blackout/day-night and shared phase behavior
- **Question:** What are the exact day/night and Blackout phase rules, timing, map differences, and effects on abilities/objectives?
- **Evidence:** README and Wave 45 state behavior and exact win conditions remain unresolved; no timing values approved.
- **Options:** Shared global schedule; map-specific schedule; event-triggered Blackout; omit Blackout from V1; combinations.
- **Dependencies:** Match phase clock, map manifest, objective gating, Threat controller, lighting/audio/UI, accessibility.
- **Blocks:** Phase-dependent content and map polish; not core transfer architecture.
- **Can proceed without answer:** Shared phase event interface and immutable match clock contract.
- **Required approval:** Product/map/gameplay owner.

#### OWNER-019 — AI Threat fallback and takeover policy
- **Question:** Is AI Threat a V1 fallback, a permanent mode, or excluded?
- **Evidence:** Older GDD requires fallback; later architecture/source does not reconcile it. OWNER-002 and OWNER-008 materially affect this choice.
- **Options:** No AI fallback; AI only when no human Threat; AI takeover after disconnect; separate AI mode.
- **Dependencies:** Threat controller, fairness, role history, match start, disconnect policy, map-specific AI, matchmaking.
- **Blocks:** Final role failure/replacement design.
- **Can proceed without answer:** Define ThreatController interface so human and future AI implementations are separable; do not build an AI implementation.
- **Required approval:** Product/gameplay owner.

### 3.4 Persistence, transfer, settlement, and progression

#### OWNER-020 — Profile and receipt ownership across places
- **Question:** Which place/service owns profile lease transitions, ProcessReceipt, and entitlement projection when a player moves between LobbyPlace and MatchPlace?
- **Evidence:** Both bootstraps wire PlayerData/profile and MonetizationService. Wave 35 defines one ProcessReceipt owner per server; Wave 49 notes profile/receipt ownership and release sequencing must remain explicit.
- **Options:** One processor per server with durable idempotency; centralized receipt service; other platform-compliant arrangement. Profile lease remains exclusive per player.
- **Dependencies:** PlayerDataService, PlayerProfileSessionService, MonetizationService, transfer arrival, profile release, receipt reconciliation.
- **Blocks:** Final cross-place persistence and receipt architecture.
- **Can proceed without answer:** Preserve single-owner receipt semantics per server, exclusive profile lease, and idempotent durable grant contract.
- **Required approval:** Technical/platform owner; no product choice can override platform receipt requirements.

#### OWNER-021 — Match settlement authority and exactly-once effect model
- **Question:** What durable record is authoritative for final match result, per-player rewards, progression events, and role-history finalization?
- **Evidence:** Waves 42, 46, 48 define gaps; RewardService requires absent RewardPolicy; progression bridge not integrated.
- **Options:** Immutable MatchSettlementManifest as canonical intent with independently idempotent profile effects; transactional coordinator with durable outbox; owner-approved alternative.
- **Dependencies:** MatchService, EscapeSession, OutcomePolicy, RewardService, PlayerDataService, ProgressionService, AchievementService, RoleHistoryStore.
- **Blocks:** Reliable match rewards and achievement progression.
- **Can proceed without answer:** Design settlement as immutable, versioned, replayable intent; never claim a distributed transaction exists.
- **Required approval:** Architecture and economy owners.

#### OWNER-022 — RewardPolicy, XP curve, levels, and progression values
- **Question:** What are the reward formulas, XP grants, level thresholds, stat deltas, achievements, and progression pacing?
- **Evidence:** README says reward formulas/progression rules missing. Wave 42 notes XP does not derive Level; Wave 46 defines event/curve architecture but intentionally invents no values.
- **Options:** Owner-authored deterministic tables; formula-driven versioned curve; staged minimal V1 progression; defer nonessential long-term systems.
- **Dependencies:** RewardService, ProgressionService, PlayerDataService, MatchSettlementManifest, achievement catalog, UI, economy.
- **Blocks:** RewardService constructor completion, persistent progression completeness, reward UX.
- **Can proceed without answer:** Define schema, versioning, validation, deterministic calculation interface, no numeric tuning.
- **Required approval:** Product/economy owner.

#### OWNER-023 — Role-history finalization on abnormal termination
- **Question:** Does a cancelled, partially started, or aborted match count toward Threat history/fairness rotation?
- **Evidence:** RoleHistoryStore commits assignments; RoleService exposes FinalizeMatch. Wave 49 notes durable role history finalization failure must be visible/recoverable; terminal policy not fully settled.
- **Options:** Count assignment once committed; count only started matches; count completed matches; phase-dependent explicit rule.
- **Dependencies:** RoleService, RoleHistoryStore, MatchService terminal transitions, cancellation and recovery.
- **Blocks:** Fairness semantics across failed/aborted matches.
- **Can proceed without answer:** Idempotent finalization identity and durable operation record.
- **Required approval:** Gameplay/architecture owner.

### 3.5 Monetization and economy

#### OWNER-024 — V1 monetization scope and catalog
- **Question:** Which developer products, gamepasses, subscriptions, or other supported monetization surfaces are in V1, and what player benefit does each provide?
- **Evidence:** MonetizationCatalog is intentionally empty; README says no real product IDs; MonetizationService receipt path exists but this is not active monetization.
- **Options:** Cosmetic-only catalog; convenience/noncompetitive products; private-server/social products; no paid V1 until catalog approved; other compliant mix.
- **Dependencies:** MonetizationCatalog, MonetizationService, receipt support, entitlement projection, UI/storefront, pricing, refund/support.
- **Blocks:** Monetized V1 release gate and receipt end-to-end product definition.
- **Can proceed without answer:** Catalog schema, immutable SKU fingerprint, receipt idempotency, fail-closed unknown-product behavior.
- **Required approval:** Product/economy owner and platform policy review.

#### OWNER-025 — Product IDs, prices, and entitlement benefits
- **Question:** What are the actual published Creator Hub IDs, prices, regional/price configuration, and exact benefits for each SKU?
- **Evidence:** IDs and catalog entries are absent; must not fabricate.
- **Options:** Only real published catalog entries; defer SKU until product definition is approved; launch with a narrower catalog.
- **Dependencies:** OWNER-024, MonetizationCatalog, receipt grants, gamepass ownership checks, UI and support.
- **Blocks:** Configured monetization and operational purchase fulfillment.
- **Can proceed without answer:** Use placeholders in design schemas only; do not treat them as sellable products.
- **Required approval:** Product/economy owner; actual platform configuration must be supplied by authorized owner.

#### OWNER-026 — Competitive fairness and paid power boundary
- **Question:** Are paid benefits strictly cosmetic/social, or may they affect convenience, information, progression speed, or match capability?
- **Evidence:** Wave 43 security and Wave 46 retention design prohibit client authority and manipulative progression; exact monetization boundary remains owner policy.
- **Options:** Cosmetic-only; social convenience; noncompetitive account convenience; narrowly bounded gameplay convenience; no paid gameplay advantage.
- **Dependencies:** SKU benefits, map balance, threat/survivor fairness, matchmaking, progression, disclosure.
- **Blocks:** SKU design and competitive balance policy.
- **Can proceed without answer:** Maintain server authority, never sell direct outcome manipulation or hidden competitive advantage.
- **Required approval:** Product owner.

### 3.6 Operations, safety, support, and release

#### OWNER-027 — Shutdown deadline and undelivered work policy
- **Question:** How much of the shutdown budget is reserved for draining work, and what happens to queued BindableEvent:Fire() calls or other work not attempted before deadline?
- **Evidence:** Earlier lobby contract leaves “wait until queued Fire calls attempted” versus bounded timeout/report unresolved. Waves 47–49 require bounded cleanup and aggregate reports. Roblox BindToClose platform wait is finite; see platform docs in Wave 48.
- **Options:** Bounded drain then report undelivered; drain to platform deadline; stop accepting work early and persist reconciliation intents; other bounded policy.
- **Dependencies:** Both bootstraps, lifecycle coordinator, cleanup receipts, recovery cases, profile release, transfer/receipt operations.
- **Blocks:** Production-safe shutdown and truthful shutdown report.
- **Can proceed without answer:** Design deadline-aware phases, cancellation tokens, aggregate report, and recoverable pending-work inventory.
- **Required approval:** Operations/architecture owner.

#### OWNER-028 — Recovery and operator authority
- **Question:** Who can inspect, recommend, approve, and execute recovery actions, and which actions require dual approval?
- **Evidence:** Wave 47 defines RecoveryCases, least-privilege capabilities, append-only audit, but staffing/quorum/thresholds remain unapproved.
- **Options:** Owner-only; named operator roles; dual approval for irreversible actions; read-only support with escalation; combinations by action risk.
- **Dependencies:** RecoveryCase, MatchBackend reconciliation, profile/receipt cases, support workflow, audit log, access control.
- **Blocks:** Production operator workflow and incident response.
- **Can proceed without answer:** Separate observation from mutation; require durable evidence and action idempotency.
- **Required approval:** Project owner/operations owner.

#### OWNER-029 — Incident thresholds, alerts, and retention
- **Question:** What failures/ages/volumes trigger alerts, who receives them, and how long are diagnostic/audit records retained?
- **Evidence:** Wave 47 notes no common alert thresholds, SLOs, staffing, or retention periods.
- **Options:** Owner-defined severity/age thresholds; phased operational targets; no automated paging initially with explicit manual review.
- **Dependencies:** Correlation envelope, metrics, RecoveryCases, support cases, privacy/redaction, staffing.
- **Blocks:** Alert configuration and operational readiness evidence.
- **Can proceed without answer:** Define event taxonomy and redaction; do not invent SLOs or thresholds.
- **Required approval:** Operations owner.

#### OWNER-030 — Customer support, refunds, and purchase reconciliation
- **Question:** What is the support intake, response ownership, evidence standard, escalation path, and refund guidance for pending/failed purchases?
- **Evidence:** MonetizationService is fail-closed; no support case or customer reconciliation workflow exists. Wave 47 prohibits game-side fabricated receipt grants and unsupported refund promises.
- **Options:** Owner-operated support; platform-supported self-service plus escalation; staged manual workflow; other.
- **Dependencies:** ReceiptCase, SupportCase, purchase correlation, audit trail, platform policy, privacy.
- **Blocks:** Complete monetized production support readiness.
- **Can proceed without answer:** Read-only receipt status projection and evidence capture contract.
- **Required approval:** Operations/economy owner.

#### OWNER-031 — Production place configuration and access ownership
- **Question:** Who supplies and verifies published LobbyPlaceId/MatchPlaceId, universe identity, reserved-server configuration, DataStore access, API permissions, and production environment separation?
- **Evidence:** README has zero sentinel PlaceIds and startup guards; no real published IDs are recorded.
- **Options:** Owner-managed release checklist; designated release operator; controlled environment promotion with approval.
- **Dependencies:** MultiplayerConfig, MatchBackend, arrival validation, Creator Hub settings, recovery access, receipt processing.
- **Blocks:** Operational startup and release configuration.
- **Can proceed without answer:** Keep sentinel guards and define configuration schema/verification evidence.
- **Required approval:** Experience owner/release operator.

#### OWNER-032 — V1 release acceptance and post-V1 human playtesting gate
- **Question:** What evidence and explicit owner sign-off constitute V1 complete, operational, and monetized, and who authorizes human playtesting afterward?
- **Evidence:** Wave 39/48 define ordered release gates; current README states project is not production-ready; user directive reserves humans as playtesters only after fully functional, operational, monetized V1.
- **Options:** Owner-approved checklist across all eight gates; staged launch acceptance with explicit risk; other documented release model. Human playtesting remains after all mandatory gates.
- **Dependencies:** All prior owner decisions, integration, content, client journey, economy, operations, release evidence.
- **Blocks:** Release acceptance and permission to begin human playtesting.
- **Can proceed without answer:** Maintain evidence vocabulary and gate definitions; no test/playtest activity.
- **Required approval:** Project owner. Human playtesting requires a separate explicit authorization after the stated V1 condition is met.

## 4. Dependency and criticality matrix

### 4.1 Must be resolved before final V1 design can be frozen
- OWNER-001 roster size, OWNER-002 Threat model, OWNER-006 readiness.
- OWNER-007 missing arrivals, OWNER-008 disconnect, OWNER-009 rejoin, OWNER-010 cancellation, OWNER-011 phase graph, OWNER-012 return destination.
- OWNER-014/015 map objective/outcome definitions, OWNER-016 escape aggregation, OWNER-017 objective failure.
- OWNER-020 profile/receipt ownership, OWNER-021 settlement authority, OWNER-022 RewardPolicy/progression.
- OWNER-024/025 monetization scope and real catalog, OWNER-026 paid-power boundary.
- OWNER-027 shutdown policy, OWNER-028 recovery authority, OWNER-031 production configuration, OWNER-032 release acceptance.

### 4.2 Can remain parameterized while architecture proceeds
- OWNER-003 party continuity can be isolated behind roster/return policy.
- OWNER-004/005 empty lobby and retention can remain explicit lifecycle/retention policy inputs.
- OWNER-013 map capacities can be manifest fields pending final roster.
- OWNER-018 phase schedule can be a versioned map policy.
- OWNER-019 AI fallback can remain an interface boundary, not an implementation.
- OWNER-023 role-history finalization can be an explicit policy hook.
- OWNER-029 alert thresholds and OWNER-030 support staffing can be deferred while event/case schemas are designed.

### 4.3 Hard dependency clusters
1. **Roster and roles:** OWNER-001 → OWNER-002/003/006/007/013/019 → role readiness and objective thresholds.
2. **Participant lifecycle:** OWNER-007/008/009/010/011/012 → ParticipantState, MatchRuntime, terminal resolution, return.
3. **Map and outcome:** OWNER-013/014/015/016/017/018/019 → manifest, objective graph, EscapeSession, OutcomePolicy, map controllers.
4. **Settlement and economy:** OWNER-008/010/016/020/021/022/023 → settlement manifest, profile effects, progression, achievements.
5. **Monetization:** OWNER-020/024/025/026/030 → SKU catalog, receipt processing, entitlement, support.
6. **Production:** OWNER-020/027/028/029/030/031/032 → shutdown, recovery, audit, support, operational release.

### 4.4 Decision sequencing recommendation (not an approval)
Resolve policy in this order to minimize redesign:
1. Roster, Threat model, readiness, party boundary.
2. Missing-arrival, disconnect, rejoin, cancellation, phase graph, return.
3. Map-specific objective/outcome and escape aggregation.
4. Settlement, RewardPolicy, progression, role-history finalization.
5. Monetization scope, SKU benefits, paid-power boundary, support.
6. Shutdown, operator authority, alerts/retention, production configuration.
7. V1 acceptance checklist and separate playtesting authorization.

This order is a dependency recommendation, not a claim that earlier decisions have been made.

## 5. Cross-wave reconciliation and non-duplication

The docket consolidates rather than replaces existing findings:
- Waves 32–33: profile lease, schema, transfer monotonicity, attempt ownership, restart recovery.
- Waves 34–36: objective graph, map manifests, participant states, disconnect/rejoin.
- Waves 35 and 42: monetization catalog, receipt integrity, entitlement, RewardPolicy, progression.
- Waves 37 and 44: client journey, remote protocol, lobby-to-match and return routing.
- Waves 38 and 47: production operations, shutdown, recovery, support, incident authority.
- Waves 39 and 48: release gates and evidence maturity.
- Waves 40 and 45: map-specific Threat, objective, escape, victory, and fairness.
- Waves 41 and 46: survivor resource loop, progression, achievements, retention.
- Wave 49: exact MatchPlace composition, readiness barriers, lifecycle generation, cleanup receipts.

Existing source behavior must be preserved unless the owner approves a change. A current provisional value is not a design decision. A design proposal is not implementation authorization.

## 6. Owner decision response template

For each decision, record:
- Decision ID:
- Selected option (quote the option or write a new explicit option):
- Rationale:
- Scope (V1 / post-V1 / map-specific / environment-specific):
- Approved by:
- Approval date:
- Effective policy version:
- Effective boundary (new matches only / new sessions / immediate / migration required):
- Compatibility and migration notes:
- Supersedes:
- Explicitly deferred consequences:
- Does this authorize source implementation? (Default: No; requires separate instruction.)

No entry is Approved until the owner explicitly supplies and confirms the selection and approval metadata. If a user response is ambiguous, retain Unresolved and ask only the smallest necessary clarification.

## 7. Deferred idea backlog

These are future design opportunities, not V1 commitments:
- Per-map manifest editor/schema tooling with dependency graph visualization.
- Match journey timeline for support-safe player-facing status.
- Rebuildable recovery index and operator case inbox.
- Immutable policy diff viewer and match policy snapshot inspector.
- Match replay/event timeline using privacy-minimized facts, not raw player surveillance.
- Cosmetic collection sets and noncompetitive social identity.
- Opt-in community goals and cooperative milestones without punitive streak loss.
- Seasonal/event progression only after the base economy and settlement are stable.
- Accessibility presets for high-contrast objective states, reduced motion, subtitle/audio cues, and input remapping.
- Low-end device content/performance budgets per map.
- Threat ability telemetry focused on fairness and readability rather than player profiling.
- Content authoring conventions for map variants and safe objective substitutions.
- Post-V1 private homes, group between-match voting, and other original-scope features.
- Ethical monetization review checklist for every SKU: clarity, fairness, age-appropriate presentation, no coercive urgency, and no paid match outcome.

## 8. Explicit non-actions

This wave did not:
- choose any OWNER decision;
- alter game source or runtime behavior;
- implement any service, policy, catalog, map, UI, admin workflow, or monetization product;
- add numeric prices, XP curves, reward amounts, thresholds, retention targets, SLOs, alert thresholds, staffing, or retention periods;
- run tests, Studio, simulations, publishing, deployment, or playtesting;
- authorize human playtesting.

## 9. Next design work

Wave 51 should convert the approved-or-unresolved decision landscape into a **V1 data ownership and persistence topology**: record-by-record source of truth, writer authority, immutable snapshots, lease/claim boundary, idempotency key, revision/fencing model, retention class, reconciliation owner, and cross-place handoff. It must mark every policy-dependent field as unresolved rather than inventing values. In parallel, a later focused wave can create a traceability matrix mapping each owner decision to every affected source module, API contract, UI surface, content manifest, and release gate.
