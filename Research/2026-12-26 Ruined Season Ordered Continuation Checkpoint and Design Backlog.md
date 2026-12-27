# Ruined Season — Ordered Continuation Checkpoint and Design Backlog

**Date:** 26 December 2026  
**Vault:** `enginejank-arch/obsidian-afterlife` · `main`  
**Source reference:** `enginejank-arch/Afterlife` · `main`  
**Status:** Static review and proposed design backlog; no owner decisions or runtime claims  
**Execution boundary:** Vault documentation/design only. No source-repository edits, tests, playtests, Roblox Studio execution, publishing or deployment.

## 1. Continuation authority and scope

The Project Dashboard and Repository Review/Continuation Plan remain authoritative for project direction and execution boundaries. This note is a dated continuation checkpoint, not a replacement for those documents.

Ruined Season remains a Roblox asymmetric multiplayer survival-horror project with two modes sharing one multiplayer foundation:
- The Forgotten Valley — player-controlled environmental disaster.
- The Hollow Forest — player-controlled monster.

Historical design/source targets include 8 minimum / 10 preferred / 12 maximum players, one threat and 7–11 Survivors. These are not approved V1 population requirements. OD-064 now approves one Survivor + one human controller as the minimum supported start for each map; At the time of this checkpoint OD-060 remained pending; its subsequent approval requires scale-up beyond the 1+1 floor, with exact maximum and role distribution still TBD. The current lobby source still enforces legacy 8–12 admission and must be migrated before the 1v1 requirement is runtime-supported.

**Important scope correction:** the current owner directive recorded in the Dashboard and the latest project governance is design/documentation only. The separate game source repository is inspected as evidence, but not modified in this phase. Do not infer authorization to implement from a request to continue the backlog.

## 2. Evidence baseline

Repositories reviewed:
- Vault: `enginejank-arch/obsidian-afterlife`, branch `main`.
- Game source: `enginejank-arch/Afterlife`, branch `main`.

The Vault dashboard, Unified Knowledge Map, MatchPlace composition contract, match readiness contract, transaction ownership design, map manifest design, atomic inventory addendum and Deep Research Navigation were reviewed. The source README and source search results were used to cross-check the recorded integration state.

### Confirmed from the existing repository record

1. A committed server-side Luau foundation exists in the separate source repository. This does not establish runtime correctness.
2. The source README and static review notes report that MatchPlaceBootstrap currently constructs the transfer/backend, profile, admission and monetization primitives, but does not compose/start the complete gameplay dependency graph or MatchRuntimeService.
3. RewardPolicy and DisconnectPolicy are recorded as missing source dependencies.
4. InventoryService, ResourceService, CraftingService, ShelterService, ThreatService and RewardService are contract/design targets without corresponding complete runtime implementations in the source state documented by the Vault.
5. MapLoader/ObjectiveService require validated, authored map templates and server-owned objective/resource/shelter markers; the Vault records those map assets as absent.
6. The reviewed source tree is recorded as lacking `src/client`, `src/shared`, a client HUD/input/camera/audio/animation implementation, and authored map assets.
7. MonetizationCatalog is intentionally empty until actual Creator Hub product identifiers, approved grants and policy decisions exist. Production PlaceIds must come from the published experience configuration. Never invent either.
8. Existing design material is extensive: API contracts, map graph drafts, transaction ownership, profile persistence/recovery designs, HUD/UI concept packs, animation/model/audio briefs, product proposals, research banks and V1 readiness gates already exist. Continue and reconcile these canonical artifacts instead of creating duplicate idea banks or duplicate IDs.

### Evidence-status discipline

- **Owner-approved** is reserved for explicit human approval.
- **Documented decision** means recorded in a contract; it is not automatically owner-approved.
- **Proposed** means awaiting approval/reconciliation.
- **Committed** means present in Git, not proven to run.
- **Statically reviewed** means source was read and compared; no runtime proof.
- **Runtime-verified** requires actual execution evidence in the intended Roblox environment.
- **Unknown / unresolved** must remain visible until evidence or owner input resolves it.

No code was run and no tests were performed for this checkpoint.

## 3. Ordered design continuation

Work in this order. A downstream design must not conceal an unresolved upstream dependency.

### P0-A — Single-writer persistence and transfer ownership
Reconcile MatchBackend, MatchRecordRepository, MatchArrivalService and the LobbyService/MatchCoordinator contracts around one durable-record writer, stable transfer identity, reservation/attempt correlation, partial arrival, retry and recovery semantics.

Required outputs:
- One canonical ownership table for every durable record and key namespace.
- Exact public operation/result tuples and error/status vocabulary.
- A migration/compatibility note for existing records.
- Explicit separation of durable facts from temporary coordination/lease data.

Do not select record retention, lease duration, retry limits or partial-roster policy without owner approval.

### P0-B — Profile lease, ordered writes and shutdown
Reconcile PlayerDataService, PlayerProfileSessionService, EconomyService, MonetizationService/ReceiptHandler, RoleService and RewardService around one profile session owner and serialized per-player mutations.

Required outputs:
- Lease generation/token fencing and stale-session protection.
- One ordered queue for profile reads/mutations, retries and publication.
- Receipt and reward idempotency namespaces kept separate.
- A shutdown coordinator design that freezes new writes, drains bounded work, preserves unresolved obligations and releases only the matching lease.
- A clear policy for grants to departed participants.

Do not invent timeouts, lease durations, retry counts, retention or compensation limits.

### P0-C — Inventory transaction and gameplay service handoffs
Use the existing InventoryService Atomic Transaction Addendum and Gameplay Transaction Ownership and Idempotency Design as canonical starting points. Reconcile the main InventoryService, ResourceService, CraftingService and ShelterService contracts to one exact transaction envelope.

Required outputs:
- Exact status/result tuples for Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable and CompensationRequired.
- Stable server-generated operation IDs and canonical payload fingerprints.
- All-or-nothing inventory mutation; no sequential remove-then-add pseudo-atomicity.
- Resource node claim/release behavior while inventory outcome is uncertain.
- Craft reservation/commit/cancel lifecycle.
- Shelter placement/repair compensation and reconciliation ownership.
- Objective event ingestion that cannot be triggered authoritatively by client claims.

Pending and Unavailable are not proof of failure. Retries must use the same operation ID and semantic payload.

### P0-D — MatchPlace composition, admission and lifecycle
Reconcile the MatchPlace composition design, MatchPlaceBootstrap contract and Match Gameplay Integration and Readiness Contract against the actual source constructors and event order.

Required outputs:
- A source-aligned dependency graph and construction sequence.
- Consumer-before-producer event subscription order.
- Admission lock until every durable roster member is present and profile-loaded.
- Pre-start roster-loss behavior, active departure behavior and abort/recovery boundaries.
- Required-service readiness acknowledgements bound to MatchId and context revision.
- Shutdown ownership for gameplay, result/reward outbox, receipts and profile sessions.

Do not write a bootstrap implementation in this design-only phase. Do not choose a reduced-roster start policy, timeout or return policy on the owner's behalf.

### P0-E — Immutable results, reward outbox and return-to-hub
Reconcile MatchResults/ReturnToHub, MatchResultsService, RewardService, RewardOutbox and MatchBackend/MatchRecordRepository ownership.

Required outputs:
- Immutable result envelope and deterministic result fingerprint.
- One reward identity per MatchId + UserId + reward-definition version.
- Durable per-player grant state and independent return state.
- Partial return, retry and reconnect/recovery semantics.
- Exact rule separating winner determination, individual escape, reward eligibility and return completion.

Do not decide survivor-victory thresholds, disconnect consequences, reward amounts or retention policies without owner approval.

### P1-A — Map manifests and gameplay content catalogs
Extend the existing Map Manifest and Objective Graph Design rather than creating a second schema.

Required outputs for each map:
- Versioned manifest and required-service declarations.
- Validated spawn, objective, resource, shelter and interaction marker identifiers.
- Objective dependency graph, optional branches and failure propagation.
- Resource node set, item definitions, buildable/shelter catalog and recipe catalog.
- Threat ability catalog with telegraph, effect window, counterplay and recovery.
- Streaming classifications, mobile performance tiers, audio/lighting profiles and accessibility cues.
- Map-version binding to the prepared match record.

Keep exact coordinates, asset IDs, quantities, damage, durations and balance values unresolved until supported by approved project data.

### P1-B — Threat, combat, survivor state and individual escape
Reconcile the existing combat/survivor/escape handoff and threat ability research with MatchService ownership.

Required outputs:
- One owner for each health/condition, downed, rescue, elimination, spectating and escape state.
- Server-authoritative ability activation, cooldown/resource cost and telegraph lifecycle.
- Survivor counterplay and readable warning channels.
- Individual escape ledger and deterministic match outcome inputs.
- Disconnect/reconnect policy explicitly marked owner-pending where unresolved.

Do not add a health model, weapon/equipment effects or win condition that conflicts with existing approved design.

### P1-C — Client/shared protocol and experience design
Use the existing client architecture, HUD/UI system documents and screen concept packs.

Required outputs:
- Shared typed remote/request/response/event protocol and versioning.
- Client state model based on server snapshots and stable event IDs.
- Screen-by-screen flow for lobby, admission/loading, match, inventory/interactions, objectives, results, rewards and return/reconnect.
- Keyboard, gamepad and touch input mapping with safe-area and target-size rules.
- Accessibility settings, captions/visual equivalents, reduced motion/effects and color-independent state grammar.
- UI behavior for Pending, Rejected, Conflict and reconnect/reconciliation states.

HUD concepts must not expose hidden threat information or imply unapproved gameplay values.

### P1-D — Monetization and progression governance
Continue from the existing economy, receipt and product specification documents.

Required outputs:
- Cosmetics-first catalog governance and explicit gameplay parity boundaries.
- Product/entitlement definitions only after owner approval.
- Purchase receipt identity, idempotent grant and refund/revocation policy.
- Pricing research with dated sources, geography, currency and uncertainty.
- Progression/currency sinks and sources, exploit/abuse considerations and analytics.
- Place-specific receipt callback ownership and profile-session readiness.

Keep the catalog empty and product IDs unset until real Creator Hub IDs and approved grant definitions exist. No pay-to-win advantages.

### P1-E — Analytics, privacy, operations and support
Continue from Research/93 and the existing analytics/retention corpus.

Required outputs:
- Event dictionary with actor, match, map/content version, event ID, timestamp, properties and privacy classification.
- Funnel and reliability measures for lobby, transfer, admission, match start, objective progress, individual escape, result, reward and return.
- Explicit distinction between public activity proxies and private cohort retention.
- Data minimization, access, retention/deletion and incident-response rules.
- Feature flags/kill switches, safe rollback, support diagnostics and sanitized correlation IDs.

No private retention, revenue or conversion values may be fabricated.

### P2 — Art, animation, models, sound and production asset specifications
Continue from the Creative Production & Code Index, canonical idea libraries, product specifications and generated asset packs.

Required outputs:
- Reuse existing IDs and canonical registries; no duplicate idea banks.
- Convert highest-priority briefs into rig/mesh/material/texture/LOD budgets and map placement constraints.
- Define animation state machines, interruption/priority rules, replication ownership and mobile cost.
- Define semantic audio cue IDs, spatialization, priority/ducking, captions and visual equivalents.
- Align VFX/audio cues with authoritative threat telegraphs and HUD state.
- Keep every asset at its true lifecycle status: idea, research, candidate, specification, prototype, approved, integrated, verified or released.

Do not claim that a written brief is a generated, integrated or tested asset.

### P2 — Production/release readiness design
Complete the existing V1 readiness gates and incident/release documentation:
- Configuration and place-access checklist, without invented PlaceIds.
- Content and manifest validation requirements.
- Data migration/backup/restore and rollback plan.
- Observability, support and incident escalation.
- Localization, accessibility and platform compliance review.
- Human playtest entry criteria only after the V1 is fully implemented, monetized, operational and separately authorized.

The current phase does not include running those gates or playtesting.

## 4. Owner decisions that must remain open

Carry these into a concise owner-decision register. Do not resolve by assumption:
- Partial initial roster arrival and pre-start departure.
- Partial return-to-hub and party continuity.
- Disconnect/reconnect consequences and survivor victory policy.
- Match result/reward eligibility and grant timing.
- Durable record, operation-ledger and notification retention.
- Retry, timeout, lease and shutdown budgets.
- Persistent personal housing scope versus match-local shelters.
- AI threat fallback in V1 versus later.
- Exact objective/extraction fiction and win thresholds.
- Final PlaceIds, Creator Hub product IDs, prices and monetization grants.
- Any balance values not already explicitly approved.

## 5. Existing canonical notes to continue

- [[Development Intelligence/Portfolio Dashboard]]
- [[Development Intelligence/Portfolio Knowledge Map]]
- [[AFTERLIFE - Repository Review and Continuation Plan 2026-12-26]]
- [[MatchPlace Composition and Lifecycle Design]]
- [[Match Gameplay Integration and Readiness Contract]]
- [[Gameplay Transaction Ownership and Idempotency Design]]
- [[InventoryService Atomic Transactions - Contract Addendum]]
- [[Map Manifest and Objective Graph Design]]
- [[Design Reconciliation and Owner Decisions]]
- [[Ruined Season Combat State Individual Escape and Match Outcome Handoff]]
- [[Ruined Season Immutable Result Reward Fingerprint and Roster Recovery Handoff]]
- [[Architecture/Ruined Season Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Ruined Season MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]]
- [[Research/00 - Deep Research Navigation]]
- [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]]

## 6. Source references

These links identify the separate source repository and are evidence references, not authorization to modify it:
- [Source README](https://github.com/enginejank-arch/Afterlife/blob/main/README.md)
- [MatchPlaceBootstrap](https://github.com/enginejank-arch/Afterlife/blob/main/src/match/MatchPlaceBootstrap.server.lua)
- [V1 completion architecture and release gates](https://github.com/enginejank-arch/Afterlife/blob/main/Research/48%20-%20AFTERLIFE%20V1%20Completion%20Architecture%20Monetization%20and%20Release%20Gates.md)
- [MatchPlace lifecycle and roster recovery design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/86%20-%20AFTERLIFE%20MatchPlace%20Composition%20Admission%20Event%20Ordering%20Pre-Start%20Roster%20Loss%20and%20Return%20Recovery%20Design.md)
- [Ordered V1 readiness gates](https://github.com/enginejank-arch/Afterlife/blob/main/Research/99%20-%20AFTERLIFE%20Ordered%20V1%20Readiness%20Gates%20Dependency%20Register%20and%20Human%20Playtest%20Entry%20Criteria.md)

## 7. Checkpoint status

- [x] Correct Vault repository located and reviewed.
- [x] Separate game source repository identified and reviewed through static evidence.
- [x] Existing design-only execution boundary confirmed.
- [x] Existing canonical artifacts and ordered dependencies mapped.
- [x] Owner-only decisions preserved as unresolved.
- [x] Continuation backlog recorded in the Vault.
- [ ] P0-A persistence/transfer ownership design reconciled.
- [ ] P0-B profile lease and shutdown design reconciled.
- [ ] P0-C gameplay transaction contracts fully reconciled.
- [ ] P0-D MatchPlace lifecycle and composition design reconciled.
- [ ] P0-E immutable results/reward/return design reconciled.
- [ ] P1 map/content, threat/combat, client, economy and operations designs reconciled.
- [ ] P2 asset production and release-readiness specifications reconciled.

**No source implementation, tests, playtests, Studio execution, publishing or deployment were performed.**

Ruined Season — Continue from the canonical record. One owner per state. One stable identity per operation. No invented decisions.


## Progress update — P0-A and P0-B design synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P0 Persistence Transfer and Profile Integrity Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. This advances the first two ordered work packages with source-aligned transfer-record ownership, TeleportInitFailed attempt correlation, monotonic arrival/LaunchUnknown recovery, profile lease fencing, ordered per-user mutations, reward outbox and shutdown design. Official Roblox Creator Hub references were refreshed.

Status distinction: the design synthesis is authored, but owner decisions and final API-contract reconciliation remain open. No source code was modified, and no tests, Studio execution or playtests were performed.


## Progress update — P0-C gameplay transaction design synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P0 Gameplay Transaction and Trusted Interaction Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. This advances P0-C using source Research/89 and the canonical Vault contracts. It consolidates exact transaction ownership/status rules, ResourceService claims, atomic crafting, BuildableKit placement/compensation, trusted interaction validation, ObjectiveService domain-event ingestion and map manifest compilation requirements.

Design status only: owner approval and final cross-contract revisions remain pending. No game source was changed and no tests, Studio execution or playtests were performed.


## Progress update — P0-D and P0-E lifecycle synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P0 MatchPlace Results Rewards and Return Lifecycle Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. It consolidates MatchPlace composition and event order, readiness, pre-start roster-loss handling, immutable results, participant-complete reward obligations, individual escape distinctions and per-player return recovery. Owner-only policies remain unresolved.

P0-A through P0-E now have cross-contract design synthesis in the Vault. This does not mean V1 is implemented or operational: source implementation remains outside the current design-only directive, and all verification/playtesting remains prohibited in this phase.


## Progress update — P1 map and gameplay-state design synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. It consolidates the existing Forgotten Valley/Hollow Forest manifest drafts, encounter beat sheets, MapLoader runtime schema, ObjectiveService limitations, threat counterplay, CombatService/SurvivorStateService ownership and individual EscapeCoordinator flow. Coordinates, assets, balance values and owner policies remain unresolved by design.


## Progress update — P1 client/HUD/accessibility synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. It consolidates the existing 17-screen UX specification, HUD system, client/shared protocol needs, input parity, accessibility, privacy and audio/animation cue integration. The absent src/client/src/shared source trees and vault-only AudioController prototype status remain explicit.


## Progress update — P1 monetization and operations synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]] and indexed it in the Deep Research Navigation and Architecture README. It refreshes current Roblox MarketplaceService receipt semantics, paid-random-item policy, analytics event limits, cohort measurement, privacy, support and kill-switch requirements. The monetization catalog remains empty and zero PlaceId sentinels remain unresolved; no IDs, prices or product entries were invented.


## Progress update — P2 asset production specification synthesis (2026-12-26)

Added [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and indexed it in Deep Research Navigation, Architecture README and Creative Production & Code Index. It consolidates existing asset packs and registries into a gameplay-readability-first production order and records model, animation, audio, VFX, fairness and accessibility constraints. No binary assets, uploads or source changes were made.


## Progress update — V1 release/playtest gate reconciliation (2026-12-26)

Added [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] and indexed it in Deep Research Navigation and Architecture README. It aligns the current Vault design progress with source Research/99 G1–G9 readiness gates. Human playtesting remains blocked until V1 is fully functional, operational and monetized, prior gates are completed and the owner explicitly authorizes playtesting.


## Research continuation — competitor update and creator evidence refresh (2026-12-26)

Added [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Competitor Update Cadence and Creator Evidence Refresh]]. It supplements the existing completed 50-rank/44-distinct competitor baseline and Research/94/96 creator samples with fresh first-party Roblox page snapshots and one official verified studio devlog. Public visits/current players/video views remain public activity signals, not private retention or revenue.


## Research continuation — competitor shop and monetization patterns (2026-12-26)

Added [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Competitor Shop and Monetization Pattern Audit Batch 2]]. This batch compares publicly observable shop structures across 99 Nights in the Forest, DOORS, Pressure and Forsaken. First-party experience-page evidence is separated from secondary shop/pass trackers; current prices and availability are not treated as authoritative. Ruined Season proposals prioritize cosmetics and lobby-only purchasing while explicitly flagging paid revives, escape continuation, threat power, resource multipliers and other competitive advantages as high-risk. Product categories, IDs, prices, grants and policies remain owner-pending.

**Next ordered work:** (1) continue first-party catalog verification where accessible; (2) complete remaining competitor shop audit; (3) continue static source/API drift audit for service contracts not yet reconciled; (4) maintain asset brief/cue registry deduplication; (5) keep private metrics and owner decisions marked Unknown/Pending. No source changes, tests or runtime activity.


## Progress update — P0-F lobby, map vote and map loader audit (2026-12-26)

Added [[Architecture/2026-12-26 P0-F Lobby Configuration Map Vote and MapLoader Source Drift Audit]]. The audit records current source behavior and contract gaps: duplicated player-limit constants, provisional AllReady/recovery/timing/rate values, LobbyId-only vote generation, no-vote finalization with nil MapId, no pinned eligible roster/VoteId/revision, MapLoader constructor mismatch, map identifier normalization and missing MapVersion/content validation. It also confirms the monetization catalog remains empty and MatchService requires the absent DisconnectPolicy. Owner decisions remain Pending. No source changes or tests.

**Next ordered work:** continue remaining service-by-service static source/API drift audit; then reconcile any contract drift, update ordered V1 gates, and continue dated first-party competitor shop verification. Keep all source implementation and runtime verification outside this design-only phase.


## Progress update — P0-G MatchService source audit (2026-12-26)

Added [[Architecture/2026-12-26 P0-G MatchService Phase Outcome and Disconnect Source Drift Audit]]. The full source review records the actual Lobby→Preparation→Active→Escalation→FinalObjective→Results→Returning→Closed graph, pre-phase map loading, required DisconnectPolicy dependency, reward-before-Results ordering, bounded reward retry exhaustion, immediate survivor disconnect decrement, threat disconnect policy failure, and different normal-close vs shutdown cleanup. It also defines the needed result-aggregate and participant-state separation. Owner policies remain pending; no source changes or tests.

**Next ordered work:** reconcile the canonical MatchService contract with this source audit; align result/reward persistence and participant terminal-state ownership; then continue the remaining service-by-service source/API drift review and first-party competitor shop verification.


## Progress update — MatchService contract reconciliation (2026-12-26)

Updated [[API Contracts/MatchService - API Contract.]] with a source-reconciliation addendum: exact constructor dependencies, verified roster initialization tuple, actual phase graph, pre-phase map load, reward-before-Results legacy behavior, retry exhaustion, disconnect handling, normal-close versus shutdown cleanup, and the target immutable-result/return ownership split. The contract explicitly distinguishes observed source from target V1 requirements. Owner disconnect/reconnect policies remain Pending. No source code or tests.


## Progress update — P0-H lobby and transfer recovery audit (2026-12-26)

Added [[Architecture/2026-12-26 P0-H Lobby Membership and Cross-Server Transfer Recovery Source Drift Audit]] and reconciled source addenda into LobbyService, MatchBackend, MatchCoordinator and MatchArrivalService contracts. Critical finding: MatchBackend persists LaunchRequested before TeleportAsync, but ReconcileTransfer returns Pending for that state and RetryFailedPlayers cannot process it. Without a claimant lease/owner generation or durable transport invocation journal, a crashed claimant can leave the transfer indefinitely ambiguous. A timeout-only reset is unsafe because TeleportAsync may already have succeeded. Additional gaps include bounded coordinator watchers without restart enumeration, RetryLimitReached leaving the lobby Transferring, process-local teleport failure correlation, missing admission staging, no internal HandlePlayerAdded concurrency guard, and indefinite outer admission retry. No source changes or tests.

**Next ordered work:** (1) reconcile the P0 transfer contracts and V1 gate register around safe LaunchRequested resolution; (2) audit remaining persistence/profile/reward source interactions against this finding; (3) continue remaining service/API drift and client/shared/map absence register; (4) continue first-party competitor catalog evidence. Owner policies for partial transfer, retry exhaustion, operator resolution and reconnect remain Pending.


## Progress update — P0-I MatchPlace bootstrap composition audit (2026-12-26)

Added [[Architecture/2026-12-26 P0-I MatchPlace Bootstrap Event Wiring and Gameplay Admission Composition Audit]] and updated [[API Contracts/MatchPlaceBootstrap]] and [[API Contracts/MatchRuntimeService - API Contract]]. Current MatchPlaceBootstrap constructs five services only, subscribes ProfileSessionService to PlayerAdmitted before arrival Start, but does not subscribe to RosterCompleted or construct/start MatchRuntimeService or any gameplay dependency graph. Thus completed arrivals have no current gameplay handoff. Target ordering now explicitly requires pre-Start complete-roster subscription, all profile leases ready, non-interactive staging, full runtime composition, generation-fenced activation and partial cleanup. No source changes or tests.

**Next ordered work:** reconcile V1 gate dependencies across transfer recovery, admission-to-runtime handoff, persistence, result/reward/return; continue static source/API drift and missing client/shared/map/asset register. Owner abort/return and profile readiness policies remain Pending.


## Progress update — V1 blocking gate reconciliation (2026-12-26)

Added [[Research/2026-12-26 Ruined Season V1 Blocking Gate Reconciliation P0-H P0-I]] consolidating G0–G9 from published configuration through human playtest authorization. Fresh recursive source-tree review confirms 19 server service modules, two bootstraps, no src/client/src/shared, no authored map template binaries, only YAML map/catalog drafts and encounter-flow documents. MatchPlaceBootstrap has no RosterCompleted consumer and no gameplay runtime composition. P0-H and P0-I are now explicit release blockers. No source implementation, tests or runtime execution.

**Next ordered work:** resolve the safe transfer-recovery design and durable roster-to-runtime handoff; continue remaining persistence and service/API drift; keep each gate evidence-backed and owner decisions Pending until actually approved.


## 15. P0-J continuation — profile/reward/objective/map/vote re-audit

Created [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]] after a fresh static read of PlayerDataService, PlayerProfileSessionService, RewardService, ObjectiveService, MapLoader, MapVoteService, WaitingRoomServer, MatchRuntimeService and MatchPlaceBootstrap.

Newly confirmed:
- Player profile locks are JobId-only, without distributed lease-token/generation fencing; mutations are not serialized through a per-user FIFO queue; cache publication can follow asynchronous completion order.
- Profile release and shutdown ignore durable failures after local state is cleared; in-flight profile loading can race player removal.
- RewardService requires absent RewardPolicy, accepts mutable snapshots, has no immutable-result input or durable grant-delivery ledger, and cannot reliably grant after a participant's profile session is gone.
- Objective progress trusts its server caller's amount/interaction ID without a bound trusted interaction proof; RequiredPlayers counts lifetime contributors; failure propagation is incomplete; escape is team-level only.
- MapLoader does not consume/pin versioned manifests or content hashes and does not deeply validate marker schemas.
- MapVoteService/WaitingRoomServer lack vote-generation correlation; stale delayed finalization can target a replacement vote, and no-vote finalization leaves the lobby MapId unset.
- MatchRuntimeService has pre-start roster-loss, kick-only failure and async shutdown fencing gaps.
- Source prototypes under prototypes/ do not count as production src/client or src/shared implementation.

**Next order:** reconcile one canonical PlayerDataService/ProfileSession lease-and-queue contract; reconcile immutable result/reward/return with RewardService; complete trusted objective proof and individual escape; pin MapLoader to versioned manifest provenance; reconcile VoteId/no-vote invariants; extend MatchPlace lifecycle abort/recovery. Re-evaluate G0–G9 after each design milestone. No source files changed and no tests/runtime work performed.


## 16. P0-K — canonical profile/reward/shutdown lifecycle design

Created [[2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] to consolidate the P0-J findings into one end-to-end contract:
- One PlayerDataService owner for token/generation-fenced leases and per-UserId FIFO mutation execution.
- PlayerProfileSessionService owns lifecycle orchestration, not independent lease release.
- Separate reward, economy-spend and platform-receipt idempotency namespaces with semantic-payload fingerprints.
- MatchResultsRepository remains the single V1 aggregate for immutable Result, versioned RewardPlan, GrantDeliveryLedger and ReturnLedger.
- Disconnected reward targets remain durable Pending rather than being silently dropped.
- One bootstrap-owned shutdown coordinator freezes work, drains queues, releases only matching leases and preserves unresolved obligations.

All lease durations, retries, deadlines, retention, disconnected-player grant policy and shutdown budgets remain owner-pending. This is a design artifact only; source remains unchanged.


## Current V1 scope supersession — 2026-12-27

The prior two-map workplan is preserved as historical sequencing context. OD-063 now approves five V1 map/threat combinations across monster and disaster survival. OD-064 requires 1 Survivor + 1 human controller on every map as the minimum supported match start. See [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].

Current priority changes: the first two greyboxes should still prove the pillar difference (Hollow Forest/Warden, Forgotten Valley/Tempest), but the final scope contains three additional map/threat pairings. The current lobby source's 8–12 capacity requirement is still implemented and must not be reported as compliant with the new 1v1 scope until separately authorized source changes and runtime verification are complete.


## Owner decision amendment — 27 December 2026

The earlier population and art-authority status in this checkpoint is a historical snapshot. Current Project 001 owner register status is **0 Pending / 64 Approved / 0 Rejected**.

- OD-060 now approves exactly two players as the supported match-start minimum (one Survivor and one human-controlled Threat Controller) and requires the match to scale up with more players. Maximum population, role ratio, additional human-controller policy and exact scaling rules remain unspecified. Historical 5–9 and 8–12 proposals are not approved population limits.
- OD-061 establishes [[Art/Ruined Season Art Direction Bible]] as the governing art authority, adapted from the preserved historical AFTERLIFE Bible.
- OD-062 establishes [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]] as the separated material authorities.

The source implementation and verification boundaries recorded in this backlog remain unchanged; owner approval of requirements is not implementation authorization.
