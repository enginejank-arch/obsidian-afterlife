# AFTERLIFE

Roblox asymmetric multiplayer survival horror.

## Repository status

This repository contains the initial server-side multiplayer foundation. It is not a complete or production-ready V1.

## Source layout

- `src/server/Services/MultiplayerConfig.lua` — centralized multiplayer limits, provisional readiness/rate-limit values, and startup validation gates.
- `src/server/Services/LobbyPolicy.lua` — shared lobby constraints and structural validation.
- `src/server/Services/LobbyService.lua` — authoritative in-memory lobby lifecycle, membership, invitations, readiness, map selection, start locking, and transfer-state transitions.
- `src/server/Services/MapVoteService.lua` — server-authoritative map voting and tie resolution.
- `src/server/Services/MatchBackend.lua` — durable transfer records, ReservedServerId routing, and arrival reconciliation.
- `src/server/Services/MatchCoordinator.lua` — start authorization, transfer guards, and reconciliation.
- `src/server/Services/WaitingRoomServer.lua` — strict remote schemas, rate limiting, and safe client notifications.
- `src/server/Services/MatchArrivalService.lua` — MatchPlace admission against durable transfer records.
- `src/server/Services/RoleHistoryStore.lua` — persistent per-user role history with compare-and-commit and per-match idempotency.
- `src/server/Services/RoleService.lua` — fair threat assignment using the atomic history store.
- `src/server/Services/MapLoader.lua` — validates and clones server-owned map templates.
- `src/server/Services/MatchService.lua` — authoritative match phases, timers, outcomes, and disconnect-policy injection.
- `src/server/Services/MatchRuntimeService.lua` — waits for full roster admission and profile readiness before starting a match.
- `src/server/Services/ObjectiveService.lua` — server-owned objective graph, role-gated progress, escape state, and bounded per-player interaction idempotency.
- `src/server/Services/PlayerDataService.lua` — versioned profiles, session leases, and idempotent reward/purchase ledgers; all economy mutations require the current server-owned profile lease.
- `src/server/Services/PlayerProfileSessionService.lua` — profile loading after lobby join or verified MatchPlace admission.
- `src/server/Services/RewardService.lua` — idempotent match reward orchestration using an injected RewardPolicy.
- `src/server/Services/MonetizationService.lua` — single-owner developer product receipt processing and server-side gamepass checks.
- `src/server/Services/MonetizationCatalog.lua` — intentionally empty until real Creator Hub product IDs exist.
- `src/server/WaitingRoomBootstrap.server.lua` — shared service construction and shutdown.
- `src/match/MatchPlaceBootstrap.server.lua` — reserved MatchPlace arrival bootstrap.
- `match.project.json` — separate Rojo MatchPlace mapping.
- `default.project.json` — Rojo mapping for the server source tree.

## Runtime integration boundary

The lobby service is constructed by a server bootstrap and receives Roblox services through dependency injection. MatchBackend uses ReservedServerId + TeleportAsync, durable transfer records, and backend-verified arrival metadata. RoleService uses the committed RoleHistoryStore for cross-server fairness. PlayerDataService, profile session coordination, and the receipt processor are now wired into both place bootstraps. MapLoader, ObjectiveService, MatchService, and RewardService are committed but the full MatchPlace runtime is not yet integrated. The current configuration intentionally uses provisional AllReady, invitation TTL, match timings, and rate limits. Both LobbyPlaceId and MatchPlaceId are invalid zero sentinels and must be replaced with the published place IDs before operational startup. Actual map assets are not yet present. Remaining V1 systems include approved RewardPolicy and product catalog entries, full map assets/gameplay, Warden and Disaster Controller abilities, inventory/resources/crafting/shelters, MatchService bootstrap integration, objective interaction adapters, and progression/level rules.

LobbyService itself does not reserve servers or teleport players. MatchBackend owns transfer records and TeleportAsync; RoleService owns assignments; RoleHistoryStore owns persistent threat rotation. Reward orchestration and persistent profile primitives exist, but approved reward formulas, progression rules, product IDs, and the complete gameplay integration remain unimplemented.

## Explicit unresolved decisions

- Readiness: the service refuses to start until `ReadinessPolicy = "AllReady"` is explicitly injected. This is a conservative implementation gate, not a claim that the design owner approved the policy.
- Production PlaceIds: both LobbyPlaceId and MatchPlaceId must come from the published Roblox experience; none are fabricated.
- Transfer recovery: durable idempotency exists, but bounded missing-player retry and live-server reconciliation are implemented; process-restart recovery and operator tooling remain incomplete.
- Empty-lobby behavior: an empty Open lobby closes; an empty Transferring lobby remains Transferring with no host until trusted completion.
- AI threat fallback is required by the older GDD but not reconciled with the newer architecture.
- Blackout/day-night behavior and exact Forgotten Valley/Hollow Forest win conditions remain unresolved.
- Personal homes and private-group between-match voting are part of the original design scope but are not implemented.
- The MatchService phase vocabulary must be reconciled with the architecture lifecycle before gameplay integration.
- Reward formulas, threat disconnect/rejoin policy, and real monetization product IDs remain unapproved.

## Development policy

No automated test suite or test-first workflow is being added under the current project directive. Code status must be described honestly: committed does not mean executed in Roblox Studio or production-verified. Human playtesting is reserved for after a complete, operational, monetized V1 exists.


## Latest design-only continuation — 2026-12-26

The current static source baseline and MatchPlace composition/reward lifecycle analysis are recorded in [[Research/Legacy Source Archive/49 - AFTERLIFE Cross-Repository Static Readiness and 2026 Platform Research|Research/49]] and [[Research/Legacy Source Archive/50 - AFTERLIFE MatchPlace Composition Reward Lifecycle and Discovery Design|Research/50]].

Key unresolved blockers: MatchPlaceBootstrap does not yet compose MatchRuntimeService and its required gameplay graph; RewardPolicy and DisconnectPolicy are absent; disconnected-player reward durability conflicts with profile release on PlayerRemoving; MatchBackend and the proposed MatchRecordRepository contract disagree on durable record ownership; map templates and client/gameplay systems remain absent. The monetization catalog remains intentionally empty until real Creator Hub product identifiers and approved grants exist.

**Development boundary:** architecture, research and documentation only. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment. Do not claim the game is integrated, tested, operational or monetized.


## Durable reward and MatchPlace lifecycle design — 2026-12-26

[[Research/Legacy Source Archive/51 - AFTERLIFE Durable Reward Outbox and MatchPlace Lifecycle Reconciliation|Research/51 — Durable Reward Outbox and MatchPlace Lifecycle Reconciliation]] records the current source baseline, disconnected-player reward failure path, proposed durable grant outbox, profile-side payload fingerprinting, MatchPlace composition/startup/shutdown order, platform persistence/security guidance, and a dated public competitor snapshot.

**No Lua source was changed.** The outbox, repository ownership and lifecycle changes are design proposals only. No tests, playtests, Studio/runtime execution, publishing or deployment occurred.

## Profile lease fencing and persistence design — 2026-12-26

[[Research/Legacy Source Archive/52 - AFTERLIFE Profile Lease Fencing Ordered Persistence and Shutdown Design|Research/52 — Profile Lease Fencing, Ordered Persistence and Shutdown Design]] documents a new static-source risk: the current profile lease is JobId-scoped rather than acquisition-token-scoped. It proposes a unique per-acquisition fence, per-user serialized DataStore operations, durable outbox/tombstone retention rules and one bounded shutdown coordinator. This is design research only; no Lua source was changed or executed.


[[Research/Legacy Source Archive/53 - AFTERLIFE Asymmetric Horror and Co-op Survival Community Friction Research|Research/53 — Asymmetric Horror and Co-op Survival Community Friction]] records a small, dated public community sample and translates anecdotal role-balance, teamwork, skill-gap, repetition and shared-resource friction into AFTERLIFE design hypotheses. It is not representative evidence or telemetry.


## Static source re-audit and V1 design update — 2026-12-26

[[Research/Legacy Source Archive/54 - AFTERLIFE December 26 Static Source Re-Audit Persistence Integrity and V1 Research Update|Research/54 — December 26 Static Source Re-Audit, Persistence Integrity and V1 Research Update]] re-inspects PlayerDataService lease fencing, per-user DataStore ordering, MatchPlace composition, profile departure/reward lifecycle, empty monetization catalog and missing V1 content. It adds current Roblox Creator Hub and December 2026 platform evidence plus a prioritized design queue. No Lua source changed; no tests, Studio/runtime execution, publishing or deployment occurred.


## Inventory transaction and transfer persistence reconciliation — 2026-12-26

[[Research/Legacy Source Archive/55 - AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Reconciliation|Research/55 — MatchBackend Persistence Ownership, Launch Recovery and Inventory Contract Reconciliation]] records the current MatchBackend/MatchRecordRepository source-contract mismatch, conservative TeleportAsync uncertainty rules, per-key ordering requirements and the normalized InventoryService atomic transaction contract. No Lua source changed; this is design/research only.


## Objective adapter and map graph design — 2026-12-26

[[Research/Legacy Source Archive/56 - AFTERLIFE ObjectiveService Source Alignment Trusted Interaction Adapter and Candidate Map Graphs|Research/56 — ObjectiveService Source Alignment, Trusted Interaction Adapter and Candidate Map Graphs]] records the source/API gap between UpdateProgress and the proposed interaction API, missing world/phase validation boundary, fixed interaction-ledger ceilings, and candidate stable objective graphs for both maps. Design only; no Lua source changed.


## Resource, crafting and shelter transaction alignment — 2026-12-26

[[Research/Legacy Source Archive/57 - AFTERLIFE Resource Crafting Shelter Atomic Transaction Integration Design|Research/57 — Resource, Crafting, Shelter Atomic Transaction Integration Design]] records the aligned node-claim/item-grant, atomic craft, BuildableKit placement and linked compensation flows. It is contract research only; no gameplay service source modules were added.


## Threat ability and counterplay design — 2026-12-26

[[Research/Legacy Source Archive/58 - AFTERLIFE Threat Ability Catalog and Counterplay Design|Research/58 — Threat Ability Catalog and Counterplay Design]] records candidate DisasterController and Warden ability kits, readable telegraphs, survivor counterplay, accessibility and competitive fairness constraints. Design only; no ThreatService source module exists in this pass.


## Immutable result and departed-player reward recovery — 2026-12-26

[[Research/Legacy Source Archive/59 - AFTERLIFE Immutable Results Reward Fingerprints and Pre-Start Roster Recovery|Research/59 — Immutable Results, Reward Fingerprints and Pre-Start Roster Recovery]] records the mutable-result/reward source gap, missing grant payload fingerprint, departed participant recovery and pre-start roster-loss liveness issue. Design only; no Lua source changed.


## Client, accessibility, monetization and operations design — 2026-12-26

[[Research/Legacy Source Archive/60 - AFTERLIFE Client Experience Architecture and Accessibility Design|Research/60 — Client Experience Architecture and Accessibility Design]] defines the client module graph, screen lifecycle, device input, HUD, camera/audio/animation and accessibility requirements. [[Research/Legacy Source Archive/61 - AFTERLIFE Fair Monetization Operational Readiness Analytics and Privacy Design|Research/61 — Fair Monetization, Operational Readiness, Analytics and Privacy Design]] defines cosmetic-first monetization, receipt fingerprints, event taxonomy, privacy and operational controls. Both are design/research only; no client source or monetization implementation was added.


## December 2026 horror competitor research — 2026-12-26

[[Research/Legacy Source Archive/62 - AFTERLIFE December 2026 Roblox Horror Competitor Snapshot Update Cadence and Design Implications|Research/62 — December 2026 Roblox Horror Competitor Snapshot, Update Cadence and Design Implications]] records current Roblox Replay/Spotlight evidence, Dandy's World page snapshot, secondary update-cadence reporting and community limitations. It translates evidence into AFTERLIFE design hypotheses without inferring private competitor retention or revenue.


## Map resource, item, recipe and shelter catalogs — 2026-12-26

[[Research/Legacy Source Archive/63 - AFTERLIFE Map Resource Item Recipe and Shelter Catalog Design|Research/63 — Map Resource, Item, Recipe and Shelter Catalog Design]] records candidate shared item IDs, map-specific resource regions, recipe IDs, BuildableKits and objective/resource dependencies. Numeric quantities, weights, costs, yields and map assets remain unapproved; no source modules were added.


## Combat state and individual escape design — 2026-12-26

[[Research/Legacy Source Archive/64 - AFTERLIFE Combat State Individual Escape and Match Outcome Ownership Audit|Research/64 — Combat State, Individual Escape and Match Outcome Ownership Audit]] records the ObjectiveService final-escape boolean versus individual participant outcome gap, MatchService active-survivor counter ownership gap and missing CombatService/SurvivorStateService. Design only; no Lua source changed.


## P0 persistence and transfer design re-audit — 2026-12-26

The latest static source review and design refinements are recorded in:
- [[Research/Legacy Source Archive/65 - AFTERLIFE Profile Lease Fencing Ordered Persistence and Reward Replay Integrity Deep Design|Research/65 — Profile Lease Fencing, Ordered Persistence and Reward Replay Integrity]]
- [[Research/Legacy Source Archive/66 - AFTERLIFE MatchBackend Single-Writer Persistence Ownership and Transfer Recovery Migration Design|Research/66 — MatchBackend Single-Writer Persistence Ownership and Transfer Recovery Migration]]

These notes are design-only. The current PlayerDataService still lacks acquisition-token fencing and a per-user ordered mutation queue. MatchBackend still owns its DataStore directly; MatchRecordRepository remains a contract proposal. The MatchPlace gameplay graph, immutable result/outbox flow, combat/individual escape, map assets, client source and monetization catalog remain incomplete.

**Current execution boundary:** no implementation, tests, playtests, Studio/runtime execution, publishing or deployment. Do not claim the project is operational or monetized.


## MatchPlace lifecycle and policy design — 2026-12-26

See [[Research/Legacy Source Archive/67 - AFTERLIFE MatchPlace Composition Event Ordering Roster Loss and Shutdown Design|Research/67]] for the current bootstrap dependency graph, exact arrival event order, pre-start roster-loss recovery and shutdown coordination. See [[Research/Legacy Source Archive/68 - AFTERLIFE Provisional Reward Disconnect and Survivor Victory Policy Recommendations|Research/68]] for provisional versioned policy recommendations. Numeric reward values, grace durations and owner policy approvals remain open. These are design artifacts only; no Lua source or tests were changed.


## Inventory and gameplay transaction contract reconciliation — 2026-12-26

Source [[Research/Legacy Source Archive/69 - AFTERLIFE Inventory Resource Crafting and Shelter Exact Transaction Tuple Reconciliation|Research/69]] and the Obsidian vault service contracts now define shared mutation statuses and exact public return tuples for InventoryService, ResourceService, CraftingService and ShelterService. These remain proposed contracts; no corresponding gameplay service source modules are tracked or implemented.


## Combat, threat, objective and map runtime design — 2026-12-26

Source [[Research/Legacy Source Archive/70 - AFTERLIFE Combat Individual Escape Threat Effect and Map Runtime Contract Deep Reconciliation|Research/70]] refines CombatService/SurvivorStateService, individual escape, threat effect routing, trusted objective interactions and manifest/runtime alignment. The current source still lacks these modules and both map templates. No implementation or testing was performed.


## Client experience and accessibility design — 2026-12-26

Source [[Research/Legacy Source Archive/71 - AFTERLIFE Client Experience Input Accessibility and Server UI Contract Deep Design|Research/71]] records the current client-source gap and proposed UI/controller graph, lobby and MatchPlace remote requirements, Roblox Input Action System, accessibility and streaming constraints. The source repository still has no client/shared modules. No implementation or testing was performed.


## Monetization receipt and operations re-audit — 2026-12-26

Source [[Research/Legacy Source Archive/72 - AFTERLIFE Monetization Receipt Concurrency Pass Trials and Operational Readiness Source Re-Audit|Research/72]] records the empty product catalog/zero PlaceId gate, receipt concurrency and retry semantics, pass trial versus permanent ownership, and operational readiness requirements. No product IDs/prices were invented and no monetization implementation or testing occurred.


## Competitor Top 50 audit batch 1 — 2026-12-26

Source [[Research/Legacy Source Archive/73 - AFTERLIFE Horror Competitor Title Audit Batch 1 99 Nights DOORS Pressure Forsaken and Dandy's World|Research/73]] records the first dated title-level audit of 99 Nights in the Forest, DOORS, Pressure, Forsaken and Dandy's World. The vault Top 50 Comparative Database has the same appendix. Remaining 45 title audits and 7/30/90-day creator samples are still open; private competitor retention/revenue is not inferred.


## Competitor Top 50 audit batch 2 — 2026-12-26

Source [[Research/Legacy Source Archive/74 - AFTERLIFE Horror Competitor Title Audit Batch 2 Natural Disaster Survival Piggy Evade The Mimic and Survive the Killer|Research/74]] and the vault Top 50 database now cover five more titles: Natural Disaster Survival, Piggy, Evade, The Mimic and Survive the Killer. Total dated title-level coverage is 10/50; 40 remain. No private retention/revenue is inferred.


## Competitor Top 50 audit batch 3 — 2026-12-26

Source [[Research/Legacy Source Archive/75 - AFTERLIFE Horror Competitor Title Audit Batch 3 Jailbreak Royale High Tower of Hell BedWars and Piggy|Research/75]] and the vault Top 50 database cover curated ranks 11–15. New title-level audits: Jailbreak, Royale High, Tower of Hell and BedWars. Piggy is reused from Research/74. Unique title-level coverage is 14/50; 36 remain.


## Competitor Top 50 audit batch 4 — 2026-12-26

Source [[Research/Legacy Source Archive/76 - AFTERLIFE Horror Competitor Title Audit Batch 4 MeepCity Welcome to Bloxburg Work at a Pizza Place Natural Disaster Survival and Arsenal|Research/76]] and the vault Top 50 database cover curated ranks 16–20. New audits: MeepCity, Welcome to Bloxburg, Work at a Pizza Place and Arsenal. Natural Disaster Survival is reused from Research/74. Unique title-level coverage is 18/50; 32 remain.


## Competitor Top 50 audit batch 5 — 2026-12-26

Source [[Research/Legacy Source Archive/77 - AFTERLIFE Horror Competitor Title Audit Batch 5 RIVALS Blade Ball Evade Rainbow Friends and The Mimic|Research/77]] and the vault Top 50 database cover curated ranks 21–25. New audits: RIVALS, Blade Ball, Evade and Rainbow Friends. The Mimic is reused from Research/74. Unique title-level coverage is 22/50; 28 remain.


## Competitor Top 50 audit batch 6 — 2026-12-26

Source [[Research/Legacy Source Archive/78 - AFTERLIFE Horror Competitor Title Audit Batch 6 The Strongest Battlegrounds Shindo Life All Star Tower Defense Tower Defense Simulator and Pet Simulator 99|Research/78]] and the vault Top 50 database cover curated ranks 26–30. New title audits: The Strongest Battlegrounds, Shindo Life, All Star Tower Defense [OG], Tower Defense Simulator and Pet Simulator 99. Unique title-level coverage is 27/50; 23 remain.


## Competitor Top 50 audit batch 7 — 2026-12-26

Source [[Research/Legacy Source Archive/79 - AFTERLIFE Horror Competitor Title Audit Batch 7 Anime Adventures Anime Defenders Blue Lock Rivals Bee Swarm Simulator and Dandys World|Research/79]] and the vault Top 50 database cover curated ranks 31–35. New audits: Anime Adventures, Anime Defenders, Blue Lock: Rivals and Bee Swarm Simulator. Dandy's World is reused from Research/73. Unique title-level coverage is 31/50; 19 remain.


## Competitor Top 50 audit batch 8 — 2026-12-26

Source [[Research/Legacy Source Archive/80 - AFTERLIFE Horror Competitor Title Audit Batch 8 The Forge Phantom Forces Escape Tsunami for Brainrots Steal An Egg and Forsaken|Research/80]] and the vault Top 50 database cover curated ranks 36–40. New audits: The Forge, Phantom Forces, Escape Tsunami for Brainrots and Steal An Egg. Forsaken is reused from Research/73. Unique title-level coverage is 35/50; 15 remain.


## Competitor Top 50 audit batch 9 — 2026-12-26

Source [[Research/Legacy Source Archive/81 - AFTERLIFE Horror Competitor Title Audit Batch 9 Mining Simulator 2 Murderers VS Sheriffs Hypershot Speed Run 4 and Restaurant Tycoon 2|Research/81]] and the vault Top 50 database cover curated ranks 41–45. New audits: Mining Simulator 2, Murderers VS Sheriffs, Hypershot, Speed Run 4 and Restaurant Tycoon 2. Unique title-level coverage is 40/50; 10 remain.


## Competitor Top 50 audit — all ranked positions complete — 2026-12-26

Source [[Research/Legacy Source Archive/82 - AFTERLIFE Horror Competitor Title Audit Batch 10 Theme Park Tycoon 2 Build A Boat For Treasure Mad City Epic Minigames and Survive the Killer|Research/82]] and the vault Top 50 database complete all 50 curated rank positions. New audits: Theme Park Tycoon 2, Build A Boat For Treasure, Mad City: Chapter 2 and Epic Minigames. Survive the Killer is reused from Research/74. Six repeated titles mean 44 distinct experiences. Deeper evidence normalization, full store captures, 90-day update timelines and creator sampling remain open.


## Current source static re-audit and competitor scan closure — 2026-12-26

[[Research/Legacy Source Archive/83 - AFTERLIFE Current Source Static Re-Audit V1 Readiness Truth and Completed Competitor Top 50|Research/83]] records the current 21-file Luau source re-audit and confirms the project is not a functional V1. All 50 curated competitor rank positions are now accounted for across Research/73–82; six repeated entries mean 44 distinct experiences. Deeper store, update and creator evidence work remains open. No implementation or testing occurred.


## P0 profile persistence protocol — 2026-12-26

[[Research/Legacy Source Archive/84 - AFTERLIFE Profile Lease Protocol Ordered Persistence Queue Receipt Reward Idempotency and Shutdown Design|Research/84]] defines the detailed acquisition-token lease, per-user ordered queue, unknown-write recovery, durable reward/receipt identity, migration and shutdown protocol. This is design only; no Lua source changed or tests were run.


## P0 MatchBackend ownership and transfer recovery — 2026-12-26

[[Research/Legacy Source Archive/85 - AFTERLIFE MatchBackend Single Writer Repository Teleport Attempt Correlation and Partial Arrival Recovery Design|Research/85]] records the current MatchBackend/MatchRecordRepository ownership mismatch, direct DataStore calls, missing per-key queue, attempt-correlation gap, late-arrival race and LaunchRequested crash-recovery gap. It specifies a facade-preserving single-writer extraction and attempt-scoped transfer state machine. Design only; no source implementation or testing.


## P0 MatchPlace lifecycle and pre-start recovery — 2026-12-26

[[Research/Legacy Source Archive/86 - AFTERLIFE MatchPlace Composition Admission Event Ordering Pre-Start Roster Loss and Return Recovery Design|Research/86]] and the vault MatchRuntimeService contract define consumer-before-producer startup, pre-start roster-loss abort, profile readiness barrier, async cancellation/revalidation and durable return obligations. Design only; no Lua source changed or tested.


## P0 outcome policies and reward tuples — 2026-12-26

[[Research/Legacy Source Archive/87 - AFTERLIFE Versioned Reward Disconnect and Survivor Victory Policies Exact Tuples and V1 Recommendations|Research/87]] and the vault Match Outcome Policies contract define exact deterministic RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy tuples, disconnected reward eligibility, reconnect prerequisites and the provisional AtLeastOneEscaped rule. Numeric values remain owner decisions; no implementation or tests occurred.


## P0 immutable result, reward outbox and return ledger — 2026-12-26

[[Research/Legacy Source Archive/88 - AFTERLIFE Immutable Match Result Reward Outbox and Per-Player Return Ledger Source-Aligned Data Model|Research/88]] defines a source-aligned immutable result + reward plan + per-player grant/return ledger. Current source still grants before Results and lacks immutable results/return coordination; no implementation or testing occurred.


## Gameplay transaction and trusted interaction boundary — 2026-12-26

[[Research/Legacy Source Archive/89 - AFTERLIFE Gameplay Transaction Tuple and Trusted Interaction Boundary Reconciliation|Research/89]] consolidates Inventory/Resource/Crafting/Shelter exact API tuples and defines the missing TrustedInteractionAdapter, domain event ingestion and map manifest compiler rules. Design only; no source implementation or testing.


## Threat/combat effect ownership and exact tuples — 2026-12-26

[[Research/Legacy Source Archive/90 - AFTERLIFE Threat Ability Combat Effect and Individual Escape Integration Contract|Research/90]] defines server-generated ability/effect envelopes and routes character effects to CombatService, structure damage to ShelterService, environmental effects to the proposed MapHazardService and individual escape to EscapeCoordinator. Design only; no source implementation or testing.


## Versioned map manifest drafts — 2026-12-26

[[Research/Legacy Source Archive/91 - AFTERLIFE Forgotten Valley and Hollow Forest Versioned Map Manifest Drafts|Research/91]] and source Design/Maps YAML drafts define candidate objective graphs, resources, shelter zones, interactions, extraction markers and shared item/recipe IDs. They are design-only, not runtime consumed; all numeric and asset values remain TBD.


## Client UI, remote protocol and accessibility — 2026-12-26

[[Research/Legacy Source Archive/92 - AFTERLIFE Client UI Match Remote Protocol Cross-Platform Input and Accessibility Design|Research/92]] and Design/Client drafts define the client module graph, MatchIntent/snapshot protocol, semantic input actions, accessibility, streaming and privacy. No src/client/src/shared code or Rojo mappings were added; no implementation/testing occurred.


## Analytics, privacy and operations design — 2026-12-26

[[Research/Legacy Source Archive/93 - AFTERLIFE Analytics Event Dictionary Privacy Retention Feature Kill Switches and Incident Runbook|Research/93]] and Design/Operations drafts define a 13-event low-cardinality analytics schema, Roblox event limits/retention, privacy, feature kill switches, rollback metadata and support/refund incident runbook. Design only; no analytics or operations code was implemented.


## Direct horror competitor 90-day update and creator sample — 2026-12-26

[[Research/Legacy Source Archive/94 - AFTERLIFE Direct Horror Competitor 90-Day Update Timelines and Creator Sample 10-Title Deep Pass|Research/94]] adds a dated 90-day update timeline and creator discovery sample for ten direct horror/survival competitors. It separates official event evidence from secondary trackers and marks creator gaps; no private retention/revenue is inferred.


## Client screen-by-screen specifications — 2026-12-26

[[Research/Legacy Source Archive/95 - AFTERLIFE Screen-by-Screen Client UX State Dependencies and Asset Requirements|Research/95]] and Design/Client drafts define 17 screens, server state dependencies, pending/recovery behavior and visual/audio/animation/localization asset requirements. Design only; no client source or assets were created.


## Direct horror creator discovery sample batch 2 — 2026-12-26

[[Research/Legacy Source Archive/96 - AFTERLIFE Direct Horror Competitor Creator Discovery Sample Batch 2 10 Titles Dated Videos and Reach Caveats|Research/96]] adds dated creator/video examples across ten direct horror competitors and compares update walkthrough, guide, base-build, ability and challenge formats. It remains a discovery sample, not a top-20 census; no private retention/revenue is inferred.


## Roblox safety and content maturity design — 2026-12-26

[[Research/Legacy Source Archive/97 - AFTERLIFE Roblox Content Maturity Horror Safety Chat Compliance and Player Protection Design|Research/97]] and Design/Client/CommunicationAndSafety.md define TextChatService-only player chat, preset pings, editable-text filtering/rate limits, content maturity questionnaire, moderation and horror accessibility guardrails. Design only; no custom chat or moderation code was created.


## V1 map encounter beat sheets — 2026-12-26

[[Research/Legacy Source Archive/98 - AFTERLIFE V1 Map Encounter Beat Sheets Objective Pacing and Threat Counterplay|Research/98]] and Design/Maps encounter-flow drafts define phase-by-phase V1 flows for Forgotten Valley and Hollow Forest, optional objectives, threat counterplay and resource/shelter regions. Numeric tuning and assets remain TBD; no implementation occurred.


## V1 readiness master gate register — 2026-12-26

[[Research/Legacy Source Archive/99 - AFTERLIFE Ordered V1 Readiness Gates Dependency Register and Human Playtest Entry Criteria|Research/99]] and Design/Operations/V1ReadinessGate.md consolidate the ordered V1 gates. Current status remains non-functional/non-operational/non-monetized; human playtesting is blocked until all prior gates and explicit owner authorization.


## Latest vault additions and AudioController static review — 2026-12-26

[[Research/Legacy Source Archive/100 - AFTERLIFE Latest Vault Additions Review and Audio Controller Prototype Static Audit|Research/100]] records the latest vault additions and static risks in the vault-only AudioController prototype. It is not integrated in game source or Rojo; no audio assets, tests or runtime verification exist.


## Expandable prototype library

Vault-authored Lua/Luau prototypes are preserved under [[Games/Project 001 - Ruined Season/Source Code/prototypes/README - Prototype Library Index|`prototypes/`]]. These files are source-controlled but deliberately excluded from the Rojo runtime mappings until reviewed and promoted into `src/`. See the prototype index for the intake, review, and promotion workflow.


## Historical research reference restoration and current authority

The 52 research notes formerly linked as `Research/49` through `Research/100` have been preserved verbatim in [[Research/Legacy Source Archive/README - Legacy Source Research Archive]]. Their content is historical source research, not current product approval. Links above now resolve to the archived copies inside this vault.

**Current authority:** The Obsidian vault is the single source of truth, including Project 001 source code. The former `enginejank-arch/Afterlife` repository is historical import provenance only. The `enginejank-arch/obsidian-afterlife` repository is the designated vault synchronization/version-control channel. For current requirements and implementation, use [[Games/Project 001 - Ruined Season/README - Project 001]], [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]], [[Games/Project 001 - Ruined Season/Source Code/VAULT SOURCE AUTHORITY]] and the current Project 001 decision/release registers.

This file remains a historical README snapshot; its original contents and former-title references are retained except where local links were redirected to their preserved archive copies.
