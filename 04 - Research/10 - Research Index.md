# AFTERLIFE Research Vault

Research branch: research/phase-1-foundation  
Audit date: 2026-12-26  
Research policy: GitHub only.

## Pages
- [[00 - Repository Audit]] — repositories, existing documentation, source-of-truth, conflicts.
- [[01 - Roblox Platform Research]] — persistence, MemoryStore, server authority, teleportation, purchases, analytics.
- [[02 - Product Decisions and Conflicts]] — approved baseline and unresolved design decisions.
- [[03 - Asymmetric Gameplay Systems Architecture]] — shared survivor systems and map-specific threat architecture.
- [[04 - Lobby Matchmaking and Transfer Architecture]] — lobby ownership, idempotent transfer, destination validation.
- [[05 - Monetization and Persistent Economy]] — monetization principles, receipt integrity, economy separation.
- [[06 - No Testing Build Constraint]] — approved development constraint and honest status vocabulary.
- [[07 - V1 Implementation Sequence]] — dependency-ordered V1 workstreams.
- [[08 - Security Threat Model]] — assets, abuse cases, remote boundaries, secret handling.
- [[09 - Performance and Device Coverage]] — 8–12 player risks, map-specific performance constraints.
- [[11 - Roblox Discovery and TikTok Growth Strategy]] — official Roblox discovery signals, analytics funnel, TikTok channel design, attribution, and deferred marketing ideas.
- [[12 - Current Static Review Findings]] — current code gaps, session-lease correction, objective ledger bounds, and MatchPlace integration blockers.
- [[13 - Moderation and Player Communication]] — native text chat, filtering, voice eligibility, home UGC, and moderation design.
- [[RewardPolicy - Design Contract]] — deterministic reward calculation boundaries and unresolved economy values.
- [[DisconnectPolicy - Design Contract]] — Threat/Survivor disconnect and rejoin policy alternatives.
- [[ObjectiveInteractionAdapter - Design Contract]] — secure server-side world interaction validation.
- [[MatchPlace Bootstrap Integration Design]] — dependency graph, startup ordering, shutdown, and failure behavior.

## Important distinction
The initial audit's statement that the game repository was empty describes the audit-time baseline only. The game repository now contains an initial server-side foundation. No Roblox runtime behavior, published experience, active monetization, or live operational status is claimed.

## Research coverage still needed
- Roblox text/voice moderation and user-generated content constraints.
- Experience configuration and multi-place release topology.
- Rojo workflow, project mapping, and deployment discipline.
- Detailed DataStore schema, migrations, and receipt ledger design.
- Match rejoin, reconnect, reserved-server recovery, and partial arrival.
- Warden movement/physics ownership and hit validation.
- Flood/weather simulation design within Roblox engine constraints.
- Accessibility and localization.
- Moderation/admin and incident response.
- Economy balance, pricing, and monetization compliance.
- Detailed product decision closure for V1.\n- [[14 - Fresh Static Architecture Review]] — current MatchPlace integration, lease, disconnect, startup cancellation, cleanup, receipts, Roblox discovery/chat, and TikTok SDK findings.\n
- [[Transfer Recovery State Machine - Design Contract]] — durable launch claims, ambiguous TeleportAsync recovery, partial arrivals, and operator escalation.
- [[Reward Settlement Recovery - Design Contract]] — immutable outcomes, durable per-player grants, retry queue, and separation from match lifecycle.

- [[15 - Lobby and Matchmaking Static Review]] — lobby/map-vote record retention, contract drift, coordinator teardown, and transfer retry-limit recovery.

- [[MapVoteService - API Contract]] — current server-authoritative vote API, map selection, tie/no-vote behavior, and missing lobby-close cleanup hook.

- [[16 - Configuration and Product Decision Static Review]] — provisional readiness, match timers, invite/rate limits, retry budgets, no-vote behavior, and place ID gates.

- [[17 - Role Assignment and History Static Review]] — two-key role selection recovery, durable selection idempotency, pending-claim recovery, and finalization retention.

- [[18 - Match Runtime Reward and Monetization Static Review]] — MatchPlace bootstrap gap, startup cancellation, immutable reward idempotency, settlement visibility, empty monetization catalog, objective adapter/content dependencies, and process-restart transfer recovery.

- [[19 - Admission Profile and Objective Graph Static Review]] — admission worker teardown race, reconnect-safe profile load ownership, objective roster feasibility, failed prerequisite propagation, and final-escape validation.

- [[20 - Match Outcome and Cleanup Integrity Static Review]] — disconnect retry suppression, cleanup completion masking, durable role-history finalization, and legacy contract drift.

- [[21 - Profile Lease and Transaction Idempotency Static Review]] — durable lease fencing, immutable reward/purchase grant identity, profile map validation, and idempotency ledger growth.

- [[22 - Source to Runtime Integration and Content Dependency Matrix]] — two-place Rojo mapping, bootstrap integration matrix, map content requirements, gameplay module gaps, and V1 composition sequence.

- [[23 - Transfer Recovery and Lobby Commitment Static Review]] — cross-process retry lease fencing, ambiguous LaunchRequested recovery, teleport failure attribution, and post-commit lobby departure policy.

- [[24 - Match Initialization and Shutdown Fencing Static Review]] — stale initialization after Destroy, runtime startup cancellation, profile worker identity, and bounded shutdown lease-release reporting.

- [[25 - Retry Lease Clock Semantics and Recovery Ownership Static Review]] — UpdateAsync retry-lease clock capture, per-user fencing token requirements, and transfer retry recovery semantics.

- [[26 - Profile Worker and Role Selection Fencing Static Review]] — stale profile workers, JobId-only renew/release ownership, role-claim fencing, and two-key recovery reconciliation.

- [[27 - Objective Graph Capacity and Reward Policy Replay Static Review]] — objective graph complexity budgets and immutable reward-manifest replay consistency.

- [[28 - Map Template Capacity and Settlement Diagnostics Static Review]] — roster-capable spawn capacity, map marker schema, per-player reward reconciliation visibility, and survivor disconnect policy gap.

- [[29 - Transfer Arrival Precedence and Recovery Exhaustion Static Review]] — stale failure callbacks versus verified arrival, retry lease ownership, bounded watcher exhaustion, and post-yield admission fencing.

- [[30 - Repository Research Library and Verification Gate Alignment]] — reviewed the game's research source inventory and future KPI/playtest framework; separates deferred testing plans from current authorization and defines evidence-status governance.

- [[31 - Receipt Grant Schema and Profile Ledger Integrity Static Review]] — strict product grant schema, receipt fingerprint/replay integrity, lost exception diagnostics, malformed dynamic profile ledger entries, and exact session/worker fencing.

- [[32 - Research-to-Product Hypothesis Matrix and Deferred Design Priorities]] — maps Roblox/TikTok research themes to Afterlife's asymmetric survival loop, mobile UX, social continuity, retention, ethical monetization, and creator distribution; all remain hypotheses and gated future work.

- [[22 - Source to Runtime Integration and Content Dependency Matrix]] — inventory refreshed against current game `main` (38 tracked files; 14 research documents, 19 server modules, two bootstraps, two Rojo mappings, README).
- [[30 - Repository Research Library and Verification Gate Alignment]] — source register refreshed for Research/13 and late-2026 source-list additions; linked sources remain unverified until opened and cross-checked.

- [[33 - V1 Release Gate Traceability and Evidence Ledger]] — maps every V1 gate to source/design evidence, current status, missing integration/configuration/operations evidence, and the closed human-playtest gate.

- [[34 - Cross-Platform Creator Enablement and Content Safety Design]] — maps YouTube, TikTok, and Roblox content roles to Afterlife; documents creator prerequisites, privacy/rights/moderation, and a deferred attribution model.

- [[35 - 2027 Experiment Readiness and Measurement Contract Design Only]] — translates Research/16's 12 experiment ideas into blocked prerequisites, metric definitions, guardrails, and explicit no-testing status.

- [[36 - Serial Story Content Architecture and Retained Audience Design]] — maps one real match into truthful, consented YouTube/TikTok story formats; defines canon, privacy, rights, content versioning, and retained-audience prerequisites.

- [[37 - Cross-Platform Evidence Quality and Forecast Confidence Register]] — separates SEC/Creator Hub data, platform recaps, third-party estimates, survey/forecast claims, and project hypotheses; records source audit queue and use restrictions.

- [[38 - MatchPlace Composition and Post-Yield Ownership Fencing Review]] — confirms current MatchPlace admission-only composition; details MATCH-005 stale reward-settlement continuation and DATA-007 same-JobId reconnect mutation race; specifies design-only fencing and composition sequence.

- [[39 - Competitive Landscape and Product Differentiation Design]] — translates the new 50-experience competitor sample, 100 concepts, 100 monetization tactics, and retention manual into Afterlife-specific differentiation, concept-fit triage, ethical monetization boundaries, and V1 priorities.


- [[40 - Map Manifest Objective Graph Spawn Allocation and Trusted Interaction Contract]] — versioned map packages, roster-capable spawn allocation, bounded/reachable objective graphs, explicit failure/escape semantics, resource/shelter schemas, and server-trusted interaction adapters.
- [[MapLoader - API Contract v1]] — proposed MapLoader manifest, content compatibility, capacity, error, and evidence contract.

- [[41 - Role-History Saga Ownership Recovery and Retention Design]] — unique claim-token/generation fencing, independent Pending-claim recovery, terminal retention, schema quarantine, and post-yield lifecycle fencing.
- [[RoleHistoryStore - API Contract v1]] — proposed token-fenced two-key selection saga, recovery, and terminal-state API contract.

- [[42 - Transfer Retry Ownership Monotonic Arrival and Ambiguous Dispatch Contract]] — per-user retry tokens/generations, monotonic Arrived/Completed states, ambiguous TeleportAsync outcomes, durable recovery discovery, and operator disposition.
- [[MatchBackend Transfer Recovery - API Contract v1]] — current transfer operations and required state/ownership invariants.

- [[43 - Shared Survivor Systems and Map-Specific Threat Capability Architecture]] — match-scoped PlayerCondition, Inventory, ResourceNodes, Crafting, Shelter, Environment, map-specific ThreatController, objective transaction integration, and persistent-profile boundaries.
- [[Shared Gameplay Domain - API Contract v1]] — proposed shared domain ownership, invariants, and MatchPlace integration order.


## Wave 27–50 — Runtime, security, gameplay, and release architecture
- [[44 - Lobby Lifecycle Retention and Shutdown Notification Design]] — lobby lifecycle, retention, notification delivery, and shutdown.
- [[45 - V1 Runtime Composition and Release Dependency Design]] — MatchPlace dependencies, readiness gates, and blockers.
- [[46 - MatchService Lifecycle, Settlement, and Runtime Ownership Review]] — lifecycle, settlement, cleanup, and participant gaps.
- [[47 - MatchPlace Bootstrap Composition and Shutdown Contract Design]] — constructor graph, startup order, teardown, and compensation.
- [[48 - Reward Settlement Identity and Player Profile Ledger Contract Review]] — grant identity, receipt fingerprint, ledger schema, and settlement.
- [[49 - PlayerDataService Lease Ownership, Profile Integrity, and Recovery Review]] — lease fencing, migration, cache ordering, and mutation ownership.
- [[50 - MatchBackend Transfer Monotonicity, Attempt Ownership, and Restart Recovery Review]] — transfer attempts, retry ownership, and restart recovery.
- [[51 - Objective Graph Runtime Authority and Map Content Manifest Review]] — objective authority and map manifest binding.
- [[52 - Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review]] — catalog revision, receipt recovery, entitlement lifecycle.
- [[53 - Match Participant State, Disconnect Resolution, and Rejoin Architecture Review]] — participant state and rejoin.
- [[54 - Client Experience, Remote Protocol, and Server-Authoritative UI Architecture Review]] — client architecture, remotes, snapshots, HUD, accessibility.
- [[55 - V1 Production Operations, Observability, Recovery, and Support Architecture Review]] — operations, recovery, admin, support.
- [[56 - V1 Readiness Dependency Graph, Critical Path, and Release Gate Register]] — critical path and release evidence.
- [[57 - Map-Specific Threat Controller Architecture and Competitive Fairness Review]] — Threat roles, telegraphs, counterplay, fairness.
- [[58 - Survivor Inventory, Resource, Crafting, and Shelter Domain Architecture]] — match-scoped Survivor systems.
- [[59 - Progression, Reward Policy, and Cosmetic Economy Architecture Review]] — progression and cosmetic economy boundaries.
- [[60 - Security, Exploit Prevention, and Trust Boundary Architecture Review]] — authorization, payload bounds, rate policy, abuse response.
- [[61 - Lobby-to-Match Player Journey and Integration Architecture Review]] — journey stages and readiness barriers.
- [[62 - Map-Specific Objective Graph, Escape, and Victory Architecture Review]] — escape evidence and map-specific outcomes.
- [[63 - Progression, Achievement, Retention, and Long-Term Reward Architecture Review]] — event ownership and long-term progression.
- [[64 - Production Recovery, Administration, Support, and Incident Workflow Architecture Review]] — incident/support/recovery workflows.
- [[65 - V1 Integration Dependency Reconciliation and Critical Path Review]] — source-to-runtime dependencies and release sequence.
- [[66 - MatchPlace Composition Blueprint and Lifecycle Ownership Review]] — constructor dependencies and lifecycle ownership.
- [[67 - V1 Owner Decision Docket and Policy Dependency Register]] — 32 unresolved owner decisions.
- [[68 - V1 Data Ownership and Persistence Topology Review]] — durable record ownership, fencing, retention, recovery.
- [[69 - V1 Traceability, Coverage, and Evidence Matrix Review]] — source/contract/release gate coverage.
- [[70 - V1 Requirement-to-Source Traceability Matrix]] — owner decision, module, contract, and evidence mapping.

## Wave 53 — Roblox Creator engineering and presentation research
- [[Roblox Luau Engineering, Runtime, Networking, Physics, and Performance Reference]] — strict Luau, service boundaries, remotes, physics ownership, streaming, Rojo, performance.
- [[73 - Roblox Animation, Character Movement, Camera, and Audio Production Reference]] — Animator pipeline, blending, markers, IK, camera, spatial audio, assets.
- [[71 - Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint]] — source-observed lobby remote actions, complete player journey, role-safe snapshots, HUD, accessibility, and privacy.
- [[72 - Client Surface and Remote Traceability Matrix]] — remote/action-to-screen, authority, security, and release-gate traceability.
- [[AFTERLIFE - Roblox Animation, Character Movement, Camera, and Audio Production Reference]] — rig/Animator production, priority/blending, marker authority, IK, camera, audio, asset permissions.
- [[AFTERLIFE - Roblox UI, HUD, Input, UX, and Accessibility Reference]] — responsive layout, mobile safe zones, semantic input, HUD hierarchy, accessibility and localization.
- [[AFTERLIFE - Core Gameplay Mechanics, Game Feel, and Match Loop Design Reference]] — Survivor/Threat loops, mechanic cards, telegraphs, counterplay, onboarding, feedback.
- [[AFTERLIFE - Roblox Creator Research Catalog and Cross-Repository Coverage Map]] — canonical map of game-repository Research/23–42 and vault research; evidence tiers and idea-bank caveats.
- [[AFTERLIFE Character Animation and Presentation Contract]] — client presentation authority, animation state, marker, camera/audio lifecycle.
- [[AFTERLIFE UI HUD and Input Contract v1]] — semantic actions, screen states, safe snapshots, responsive UI, accessibility.


## Cross-repository Roblox Creator and AFTERLIFE production references
- Game repository Research/35 — AFTERLIFE Client Architecture UI and HUD Production Bible: https://github.com/enginejank-arch/Afterlife/blob/main/Research/35%20-%20AFTERLIFE%20Client%20Architecture%20UI%20and%20HUD%20Production%20Bible.md
- Game repository Research/36 — AFTERLIFE Animation Audio and Visual Effects Production Bible: https://github.com/enginejank-arch/Afterlife/blob/main/Research/36%20-%20AFTERLIFE%20Animation%20Audio%20and%20Visual%20Effects%20Production%20Bible.md
- Game repository Research/37 — AFTERLIFE Gameplay Mechanics and System Contracts Specification: https://github.com/enginejank-arch/Afterlife/blob/main/Research/37%20-%20AFTERLIFE%20Gameplay%20Mechanics%20and%20System%20Contracts%20Specification.md
- Game repository Research/38 — AFTERLIFE Code Audit Risk Register and Verification Plan: https://github.com/enginejank-arch/Afterlife/blob/main/Research/38%20-%20AFTERLIFE%20Code%20Audit%20Risk%20Register%20and%20Verification%20Plan.md
- Game repository visual/audio prompt banks: Research/23 (1,030 visual ideas) and Research/24 (1,020 audio ideas). These are prompts, not approved assets or validated outcomes.


## Wave 54 — Lobby snapshot, map vote, and client projection
- [[73 - Lobby Snapshot, Map Vote, and Client Projection Contract Review]] — exact lobby/member/vote snapshot shapes, revision and clock-domain gaps, vote event/resync behavior, no-vote path.
- [[AFTERLIFE Lobby Snapshot and Map Vote Projection Contract]] — source-observed projection and future protocol invariants.


## Wave 55 — Trend, visual/audio, and retention research
- [[74 - Eight-Year Roblox, YouTube, and TikTok Trend Intelligence]] — 2018 baseline and 2019–2026 cross-platform trend evidence with source/confidence boundaries.
- [[75 - Player Retention Intelligence, Metrics, and Playbook]] — D1/D7/D30 cohort definitions, discovery signals, ethical retention, and diagnostics.
- [[76 - 1,000 Visual Design Ideas for Roblox Experiences]] — 1,000 uniquely numbered visual prompts with categories and scorecard; prompts, not proven winners.
- [[77 - 1,000 Audio Design Ideas for Roblox Experiences]] — 1,000 uniquely numbered audio prompts with categories and scorecard; prompts, not proven winners.
- [[78 - 2026 Visual, Audio, Creator, and Retention Signal Update]] — late-2026 platform/creator/retention signals and evaluation guardrails.
- [[79 - Afterlife Trend-to-Design Prioritization and Retention Research]] — map/role-specific design priorities, idea ranking, event taxonomy proposals, and ethical guardrails.


## Latest game-repository research cross-links
- Game Research/39–42: trend timeline, Top 50 evidence ranks 41–45, retention signals, and visual/audio design quality.
- Game Research/43–47: master competitive intelligence, cross-platform trend/retention matrices, normalized creator-funnel data, cohort playbook, and Top 50 ranks 46–50.
- Game Research/44 has two distinct files sharing the numeric prefix; use the full title when linking.
- Latest game main checkpoint in this index refresh: `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6` (81 files, 57 Research docs, 19 services, no client/shared source).
