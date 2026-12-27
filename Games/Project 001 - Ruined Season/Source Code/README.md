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

The current static source baseline and MatchPlace composition/reward lifecycle analysis are recorded in [Research/49](Research/49%20-%20AFTERLIFE%20Cross-Repository%20Static%20Readiness%20and%202026%20Platform%20Research.md) and [Research/50](Research/50%20-%20AFTERLIFE%20MatchPlace%20Composition%20Reward%20Lifecycle%20and%202026%20Discovery%20Design.md).

Key unresolved blockers: MatchPlaceBootstrap does not yet compose MatchRuntimeService and its required gameplay graph; RewardPolicy and DisconnectPolicy are absent; disconnected-player reward durability conflicts with profile release on PlayerRemoving; MatchBackend and the proposed MatchRecordRepository contract disagree on durable record ownership; map templates and client/gameplay systems remain absent. The monetization catalog remains intentionally empty until real Creator Hub product identifiers and approved grants exist.

**Development boundary:** architecture, research and documentation only. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment. Do not claim the game is integrated, tested, operational or monetized.


## Durable reward and MatchPlace lifecycle design — 2026-12-26

[Research/51 — Durable Reward Outbox and MatchPlace Lifecycle Reconciliation](Research/51%20-%20AFTERLIFE%20Durable%20Reward%20Outbox%20and%20MatchPlace%20Lifecycle%20Reconciliation.md) records the current source baseline, disconnected-player reward failure path, proposed durable grant outbox, profile-side payload fingerprinting, MatchPlace composition/startup/shutdown order, platform persistence/security guidance, and a dated public competitor snapshot.

**No Lua source was changed.** The outbox, repository ownership and lifecycle changes are design proposals only. No tests, playtests, Studio/runtime execution, publishing or deployment occurred.

## Profile lease fencing and persistence design — 2026-12-26

[Research/52 — Profile Lease Fencing, Ordered Persistence and Shutdown Design](Research/52%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Shutdown%20Design.md) documents a new static-source risk: the current profile lease is JobId-scoped rather than acquisition-token-scoped. It proposes a unique per-acquisition fence, per-user serialized DataStore operations, durable outbox/tombstone retention rules and one bounded shutdown coordinator. This is design research only; no Lua source was changed or executed.


[Research/53 — Asymmetric Horror and Co-op Survival Community Friction](Research/53%20-%20AFTERLIFE%20Asymmetric%20Horror%20and%20Co-op%20Survival%20Community%20Friction%20Research.md) records a small, dated public community sample and translates anecdotal role-balance, teamwork, skill-gap, repetition and shared-resource friction into AFTERLIFE design hypotheses. It is not representative evidence or telemetry.


## Static source re-audit and V1 design update — 2026-12-26

[Research/54 — December 26 Static Source Re-Audit, Persistence Integrity and V1 Research Update](Research/54%20-%20AFTERLIFE%20December%2026%20Static%20Source%20Re-Audit%20Persistence%20Integrity%20and%20V1%20Research%20Update.md) re-inspects PlayerDataService lease fencing, per-user DataStore ordering, MatchPlace composition, profile departure/reward lifecycle, empty monetization catalog and missing V1 content. It adds current Roblox Creator Hub and December 2026 platform evidence plus a prioritized design queue. No Lua source changed; no tests, Studio/runtime execution, publishing or deployment occurred.


## Inventory transaction and transfer persistence reconciliation — 2026-12-26

[Research/55 — MatchBackend Persistence Ownership, Launch Recovery and Inventory Contract Reconciliation](Research/55%20-%20AFTERLIFE%20MatchBackend%20Persistence%20Ownership%20Launch%20Recovery%20and%20Inventory%20Contract%20Reconciliation.md) records the current MatchBackend/MatchRecordRepository source-contract mismatch, conservative TeleportAsync uncertainty rules, per-key ordering requirements and the normalized InventoryService atomic transaction contract. No Lua source changed; this is design/research only.


## Objective adapter and map graph design — 2026-12-26

[Research/56 — ObjectiveService Source Alignment, Trusted Interaction Adapter and Candidate Map Graphs](Research/56%20-%20AFTERLIFE%20ObjectiveService%20Source%20Alignment%20Trusted%20Interaction%20Adapter%20and%20Candidate%20Map%20Graphs.md) records the source/API gap between UpdateProgress and the proposed interaction API, missing world/phase validation boundary, fixed interaction-ledger ceilings, and candidate stable objective graphs for both maps. Design only; no Lua source changed.


## Resource, crafting and shelter transaction alignment — 2026-12-26

[Research/57 — Resource, Crafting, Shelter Atomic Transaction Integration Design](Research/57%20-%20AFTERLIFE%20Resource%20Crafting%20Shelter%20Atomic%20Transaction%20Integration%20Design.md) records the aligned node-claim/item-grant, atomic craft, BuildableKit placement and linked compensation flows. It is contract research only; no gameplay service source modules were added.


## Threat ability and counterplay design — 2026-12-26

[Research/58 — Threat Ability Catalog and Counterplay Design](Research/58%20-%20AFTERLIFE%20Threat%20Ability%20Catalog%20and%20Counterplay%20Design.md) records candidate DisasterController and Warden ability kits, readable telegraphs, survivor counterplay, accessibility and competitive fairness constraints. Design only; no ThreatService source module exists in this pass.


## Immutable result and departed-player reward recovery — 2026-12-26

[Research/59 — Immutable Results, Reward Fingerprints and Pre-Start Roster Recovery](Research/59%20-%20AFTERLIFE%20Immutable%20Results%20Reward%20Fingerprints%20and%20Pre-Start%20Roster%20Recovery.md) records the mutable-result/reward source gap, missing grant payload fingerprint, departed participant recovery and pre-start roster-loss liveness issue. Design only; no Lua source changed.


## Client, accessibility, monetization and operations design — 2026-12-26

[Research/60 — Client Experience Architecture and Accessibility Design](Research/60%20-%20AFTERLIFE%20Client%20Experience%20Architecture%20and%20Accessibility%20Design.md) defines the client module graph, screen lifecycle, device input, HUD, camera/audio/animation and accessibility requirements. [Research/61 — Fair Monetization, Operational Readiness, Analytics and Privacy Design](Research/61%20-%20AFTERLIFE%20Fair%20Monetization%20Operational%20Readiness%20Analytics%20and%20Privacy%20Design.md) defines cosmetic-first monetization, receipt fingerprints, event taxonomy, privacy and operational controls. Both are design/research only; no client source or monetization implementation was added.


## December 2026 horror competitor research — 2026-12-26

[Research/62 — December 2026 Roblox Horror Competitor Snapshot, Update Cadence and Design Implications](Research/62%20-%20AFTERLIFE%20December%202026%20Roblox%20Horror%20Competitor%20Snapshot%20Update%20Cadence%20and%20Design%20Implications.md) records current Roblox Replay/Spotlight evidence, Dandy's World page snapshot, secondary update-cadence reporting and community limitations. It translates evidence into AFTERLIFE design hypotheses without inferring private competitor retention or revenue.


## Map resource, item, recipe and shelter catalogs — 2026-12-26

[Research/63 — Map Resource, Item, Recipe and Shelter Catalog Design](Research/63%20-%20AFTERLIFE%20Map%20Resource%20Item%20Recipe%20and%20Shelter%20Catalog%20Design.md) records candidate shared item IDs, map-specific resource regions, recipe IDs, BuildableKits and objective/resource dependencies. Numeric quantities, weights, costs, yields and map assets remain unapproved; no source modules were added.


## Combat state and individual escape design — 2026-12-26

[Research/64 — Combat State, Individual Escape and Match Outcome Ownership Audit](Research/64%20-%20AFTERLIFE%20Combat%20State%20Individual%20Escape%20and%20Match%20Outcome%20Ownership%20Audit.md) records the ObjectiveService final-escape boolean versus individual participant outcome gap, MatchService active-survivor counter ownership gap and missing CombatService/SurvivorStateService. Design only; no Lua source changed.


## P0 persistence and transfer design re-audit — 2026-12-26

The latest static source review and design refinements are recorded in:
- [Research/65 — Profile Lease Fencing, Ordered Persistence and Reward Replay Integrity](Research/65%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Reward%20Replay%20Integrity%20Deep%20Design.md)
- [Research/66 — MatchBackend Single-Writer Persistence Ownership and Transfer Recovery Migration](Research/66%20-%20AFTERLIFE%20MatchBackend%20Single-Writer%20Persistence%20Ownership%20and%20Transfer%20Recovery%20Migration%20Design.md)

These notes are design-only. The current PlayerDataService still lacks acquisition-token fencing and a per-user ordered mutation queue. MatchBackend still owns its DataStore directly; MatchRecordRepository remains a contract proposal. The MatchPlace gameplay graph, immutable result/outbox flow, combat/individual escape, map assets, client source and monetization catalog remain incomplete.

**Current execution boundary:** no implementation, tests, playtests, Studio/runtime execution, publishing or deployment. Do not claim the project is operational or monetized.


## MatchPlace lifecycle and policy design — 2026-12-26

See [Research/67](Research/67%20-%20AFTERLIFE%20MatchPlace%20Composition%20Event%20Ordering%20Roster%20Loss%20and%20Shutdown%20Design.md) for the current bootstrap dependency graph, exact arrival event order, pre-start roster-loss recovery and shutdown coordination. See [Research/68](Research/68%20-%20AFTERLIFE%20Provisional%20Reward%20Disconnect%20and%20Survivor%20Victory%20Policy%20Recommendations.md) for provisional versioned policy recommendations. Numeric reward values, grace durations and owner policy approvals remain open. These are design artifacts only; no Lua source or tests were changed.


## Inventory and gameplay transaction contract reconciliation — 2026-12-26

Source [Research/69](Research/69%20-%20AFTERLIFE%20Inventory%20Resource%20Crafting%20and%20Shelter%20Exact%20Transaction%20Tuple%20Reconciliation.md) and the Obsidian vault service contracts now define shared mutation statuses and exact public return tuples for InventoryService, ResourceService, CraftingService and ShelterService. These remain proposed contracts; no corresponding gameplay service source modules are tracked or implemented.


## Combat, threat, objective and map runtime design — 2026-12-26

Source [Research/70](Research/70%20-%20AFTERLIFE%20Combat%20Individual%20Escape%20Threat%20Effect%20and%20Map%20Runtime%20Contract%20Deep%20Reconciliation.md) refines CombatService/SurvivorStateService, individual escape, threat effect routing, trusted objective interactions and manifest/runtime alignment. The current source still lacks these modules and both map templates. No implementation or testing was performed.


## Client experience and accessibility design — 2026-12-26

Source [Research/71](Research/71%20-%20AFTERLIFE%20Client%20Experience%20Input%20Accessibility%20and%20Server%20UI%20Contract%20Deep%20Design.md) records the current client-source gap and proposed UI/controller graph, lobby and MatchPlace remote requirements, Roblox Input Action System, accessibility and streaming constraints. The source repository still has no client/shared modules. No implementation or testing was performed.


## Monetization receipt and operations re-audit — 2026-12-26

Source [Research/72](Research/72%20-%20AFTERLIFE%20Monetization%20Receipt%20Concurrency%20Pass%20Trials%20and%20Operational%20Readiness%20Source%20Re-Audit.md) records the empty product catalog/zero PlaceId gate, receipt concurrency and retry semantics, pass trial versus permanent ownership, and operational readiness requirements. No product IDs/prices were invented and no monetization implementation or testing occurred.


## Competitor Top 50 audit batch 1 — 2026-12-26

Source [Research/73](Research/73%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%201%2099%20Nights%20DOORS%20Pressure%20Forsaken%20and%20Dandy's%20World.md) records the first dated title-level audit of 99 Nights in the Forest, DOORS, Pressure, Forsaken and Dandy's World. The vault Top 50 Comparative Database has the same appendix. Remaining 45 title audits and 7/30/90-day creator samples are still open; private competitor retention/revenue is not inferred.


## Competitor Top 50 audit batch 2 — 2026-12-26

Source [Research/74](Research/74%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%202%20Natural%20Disaster%20Survival%20Piggy%20Evade%20The%20Mimic%20and%20Survive%20the%20Killer.md) and the vault Top 50 database now cover five more titles: Natural Disaster Survival, Piggy, Evade, The Mimic and Survive the Killer. Total dated title-level coverage is 10/50; 40 remain. No private retention/revenue is inferred.


## Competitor Top 50 audit batch 3 — 2026-12-26

Source [Research/75](Research/75%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%203%20Jailbreak%20Royale%20High%20Tower%20of%20Hell%20BedWars%20and%20Piggy.md) and the vault Top 50 database cover curated ranks 11–15. New title-level audits: Jailbreak, Royale High, Tower of Hell and BedWars. Piggy is reused from Research/74. Unique title-level coverage is 14/50; 36 remain.


## Competitor Top 50 audit batch 4 — 2026-12-26

Source [Research/76](Research/76%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%204%20MeepCity%20Welcome%20to%20Bloxburg%20Work%20at%20a%20Pizza%20Place%20Natural%20Disaster%20Survival%20and%20Arsenal.md) and the vault Top 50 database cover curated ranks 16–20. New audits: MeepCity, Welcome to Bloxburg, Work at a Pizza Place and Arsenal. Natural Disaster Survival is reused from Research/74. Unique title-level coverage is 18/50; 32 remain.


## Competitor Top 50 audit batch 5 — 2026-12-26

Source [Research/77](Research/77%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%205%20RIVALS%20Blade%20Ball%20Evade%20Rainbow%20Friends%20and%20The%20Mimic.md) and the vault Top 50 database cover curated ranks 21–25. New audits: RIVALS, Blade Ball, Evade and Rainbow Friends. The Mimic is reused from Research/74. Unique title-level coverage is 22/50; 28 remain.


## Competitor Top 50 audit batch 6 — 2026-12-26

Source [Research/78](Research/78%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%206%20The%20Strongest%20Battlegrounds%20Shindo%20Life%20All%20Star%20Tower%20Defense%20Tower%20Defense%20Simulator%20and%20Pet%20Simulator%2099.md) and the vault Top 50 database cover curated ranks 26–30. New title audits: The Strongest Battlegrounds, Shindo Life, All Star Tower Defense [OG], Tower Defense Simulator and Pet Simulator 99. Unique title-level coverage is 27/50; 23 remain.


## Competitor Top 50 audit batch 7 — 2026-12-26

Source [Research/79](Research/79%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%207%20Anime%20Adventures%20Anime%20Defenders%20Blue%20Lock%20Rivals%20Bee%20Swarm%20Simulator%20and%20Dandy's%20World.md) and the vault Top 50 database cover curated ranks 31–35. New audits: Anime Adventures, Anime Defenders, Blue Lock: Rivals and Bee Swarm Simulator. Dandy's World is reused from Research/73. Unique title-level coverage is 31/50; 19 remain.


## Competitor Top 50 audit batch 8 — 2026-12-26

Source [Research/80](Research/80%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%208%20The%20Forge%20Phantom%20Forces%20Escape%20Tsunami%20for%20Brainrots%20Steal%20An%20Egg%20and%20Forsaken.md) and the vault Top 50 database cover curated ranks 36–40. New audits: The Forge, Phantom Forces, Escape Tsunami for Brainrots and Steal An Egg. Forsaken is reused from Research/73. Unique title-level coverage is 35/50; 15 remain.


## Competitor Top 50 audit batch 9 — 2026-12-26

Source [Research/81](Research/81%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%209%20Mining%20Simulator%202%20Murderers%20VS%20Sheriffs%20Hypershot%20Speed%20Run%204%20and%20Restaurant%20Tycoon%202.md) and the vault Top 50 database cover curated ranks 41–45. New audits: Mining Simulator 2, Murderers VS Sheriffs, Hypershot, Speed Run 4 and Restaurant Tycoon 2. Unique title-level coverage is 40/50; 10 remain.


## Competitor Top 50 audit — all ranked positions complete — 2026-12-26

Source [Research/82](Research/82%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%2010%20Theme%20Park%20Tycoon%202%20Build%20A%20Boat%20For%20Treasure%20Mad%20City%20Epic%20Minigames%20and%20Survive%20the%20Killer.md) and the vault Top 50 database complete all 50 curated rank positions. New audits: Theme Park Tycoon 2, Build A Boat For Treasure, Mad City: Chapter 2 and Epic Minigames. Survive the Killer is reused from Research/74. Six repeated titles mean 44 distinct experiences. Deeper evidence normalization, full store captures, 90-day update timelines and creator sampling remain open.


## Current source static re-audit and competitor scan closure — 2026-12-26

[Research/83](Research/83%20-%20AFTERLIFE%20Current%20Source%20Static%20Re-Audit%20V1%20Readiness%20Truth%20and%20Completed%20Competitor%20Top%2050.md) records the current 21-file Luau source re-audit and confirms the project is not a functional V1. All 50 curated competitor rank positions are now accounted for across Research/73–82; six repeated entries mean 44 distinct experiences. Deeper store, update and creator evidence work remains open. No implementation or testing occurred.


## P0 profile persistence protocol — 2026-12-26

[Research/84](Research/84%20-%20AFTERLIFE%20Profile%20Lease%20Protocol%20Ordered%20Persistence%20Queue%20Receipt%20Reward%20Idempotency%20and%20Shutdown%20Design.md) defines the detailed acquisition-token lease, per-user ordered queue, unknown-write recovery, durable reward/receipt identity, migration and shutdown protocol. This is design only; no Lua source changed or tests were run.


## P0 MatchBackend ownership and transfer recovery — 2026-12-26

[Research/85](Research/85%20-%20AFTERLIFE%20MatchBackend%20Single%20Writer%20Repository%20Teleport%20Attempt%20Correlation%20and%20Partial%20Arrival%20Recovery%20Design.md) records the current MatchBackend/MatchRecordRepository ownership mismatch, direct DataStore calls, missing per-key queue, attempt-correlation gap, late-arrival race and LaunchRequested crash-recovery gap. It specifies a facade-preserving single-writer extraction and attempt-scoped transfer state machine. Design only; no source implementation or testing.


## P0 MatchPlace lifecycle and pre-start recovery — 2026-12-26

[Research/86](Research/86%20-%20AFTERLIFE%20MatchPlace%20Composition%20Admission%20Event%20Ordering%20Pre-Start%20Roster%20Loss%20and%20Return%20Recovery%20Design.md) and the vault MatchRuntimeService contract define consumer-before-producer startup, pre-start roster-loss abort, profile readiness barrier, async cancellation/revalidation and durable return obligations. Design only; no Lua source changed or tested.


## P0 outcome policies and reward tuples — 2026-12-26

[Research/87](Research/87%20-%20AFTERLIFE%20Versioned%20Reward%20Disconnect%20and%20Survivor%20Victory%20Policies%20Exact%20Tuples%20and%20V1%20Recommendations.md) and the vault Match Outcome Policies contract define exact deterministic RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy tuples, disconnected reward eligibility, reconnect prerequisites and the provisional AtLeastOneEscaped rule. Numeric values remain owner decisions; no implementation or tests occurred.


## P0 immutable result, reward outbox and return ledger — 2026-12-26

[Research/88](Research/88%20-%20AFTERLIFE%20Immutable%20Match%20Result%20Reward%20Outbox%20and%20Per-Player%20Return%20Ledger%20Source-Aligned%20Data%20Model.md) defines a source-aligned immutable result + reward plan + per-player grant/return ledger. Current source still grants before Results and lacks immutable results/return coordination; no implementation or testing occurred.


## Gameplay transaction and trusted interaction boundary — 2026-12-26

[Research/89](Research/89%20-%20AFTERLIFE%20Gameplay%20Transaction%20Tuple%20and%20Trusted%20Interaction%20Boundary%20Reconciliation.md) consolidates Inventory/Resource/Crafting/Shelter exact API tuples and defines the missing TrustedInteractionAdapter, domain event ingestion and map manifest compiler rules. Design only; no source implementation or testing.


## Threat/combat effect ownership and exact tuples — 2026-12-26

[Research/90](Research/90%20-%20AFTERLIFE%20Threat%20Ability%20Combat%20Effect%20and%20Individual%20Escape%20Integration%20Contract.md) defines server-generated ability/effect envelopes and routes character effects to CombatService, structure damage to ShelterService, environmental effects to the proposed MapHazardService and individual escape to EscapeCoordinator. Design only; no source implementation or testing.


## Versioned map manifest drafts — 2026-12-26

[Research/91](Research/91%20-%20AFTERLIFE%20Forgotten%20Valley%20and%20Hollow%20Forest%20Versioned%20Map%20Manifest%20Drafts.md) and source Design/Maps YAML drafts define candidate objective graphs, resources, shelter zones, interactions, extraction markers and shared item/recipe IDs. They are design-only, not runtime consumed; all numeric and asset values remain TBD.


## Client UI, remote protocol and accessibility — 2026-12-26

[Research/92](Research/92%20-%20AFTERLIFE%20Client%20UI%20Match%20Remote%20Protocol%20Cross-Platform%20Input%20and%20Accessibility%20Design.md) and Design/Client drafts define the client module graph, MatchIntent/snapshot protocol, semantic input actions, accessibility, streaming and privacy. No src/client/src/shared code or Rojo mappings were added; no implementation/testing occurred.


## Analytics, privacy and operations design — 2026-12-26

[Research/93](Research/93%20-%20AFTERLIFE%20Analytics%20Event%20Dictionary%20Privacy%20Retention%20Feature%20Kill%20Switches%20and%20Incident%20Runbook.md) and Design/Operations drafts define a 13-event low-cardinality analytics schema, Roblox event limits/retention, privacy, feature kill switches, rollback metadata and support/refund incident runbook. Design only; no analytics or operations code was implemented.


## Direct horror competitor 90-day update and creator sample — 2026-12-26

[Research/94](Research/94%20-%20AFTERLIFE%20Direct%20Horror%20Competitor%2090-Day%20Update%20Timelines%20and%20Creator%20Sample%2010-Title%20Deep%20Pass.md) adds a dated 90-day update timeline and creator discovery sample for ten direct horror/survival competitors. It separates official event evidence from secondary trackers and marks creator gaps; no private retention/revenue is inferred.


## Client screen-by-screen specifications — 2026-12-26

[Research/95](Research/95%20-%20AFTERLIFE%20Screen-by-Screen%20Client%20UX%20State%20Dependencies%20and%20Asset%20Requirements.md) and Design/Client drafts define 17 screens, server state dependencies, pending/recovery behavior and visual/audio/animation/localization asset requirements. Design only; no client source or assets were created.


## Direct horror creator discovery sample batch 2 — 2026-12-26

[Research/96](Research/96%20-%20AFTERLIFE%20Direct%20Horror%20Competitor%20Creator%20Discovery%20Sample%20Batch%202%2010%20Titles%20Dated%20Videos%20and%20Reach%20Caveats.md) adds dated creator/video examples across ten direct horror competitors and compares update walkthrough, guide, base-build, ability and challenge formats. It remains a discovery sample, not a top-20 census; no private retention/revenue is inferred.


## Roblox safety and content maturity design — 2026-12-26

[Research/97](Research/97%20-%20AFTERLIFE%20Roblox%20Content%20Maturity%20Horror%20Safety%20Chat%20Compliance%20and%20Player%20Protection%20Design.md) and Design/Client/CommunicationAndSafety.md define TextChatService-only player chat, preset pings, editable-text filtering/rate limits, content maturity questionnaire, moderation and horror accessibility guardrails. Design only; no custom chat or moderation code was created.


## V1 map encounter beat sheets — 2026-12-26

[Research/98](Research/98%20-%20AFTERLIFE%20V1%20Map%20Encounter%20Beat%20Sheets%20Objective%20Pacing%20and%20Threat%20Counterplay.md) and Design/Maps encounter-flow drafts define phase-by-phase V1 flows for Forgotten Valley and Hollow Forest, optional objectives, threat counterplay and resource/shelter regions. Numeric tuning and assets remain TBD; no implementation occurred.


## V1 readiness master gate register — 2026-12-26

[Research/99](Research/99%20-%20AFTERLIFE%20Ordered%20V1%20Readiness%20Gates%20Dependency%20Register%20and%20Human%20Playtest%20Entry%20Criteria.md) and Design/Operations/V1ReadinessGate.md consolidate the ordered V1 gates. Current status remains non-functional/non-operational/non-monetized; human playtesting is blocked until all prior gates and explicit owner authorization.


## Latest vault additions and AudioController static review — 2026-12-26

[Research/100](Research/100%20-%20AFTERLIFE%20Latest%20Vault%20Additions%20Review%20and%20Audio%20Controller%20Prototype%20Static%20Audit.md) records the latest vault additions and static risks in the vault-only AudioController prototype. It is not integrated in game source or Rojo; no audio assets, tests or runtime verification exist.


## Expandable prototype library

Vault-authored Lua/Luau prototypes are preserved under [`prototypes/`](prototypes/README.md). These files are source-controlled but deliberately excluded from the Rojo runtime mappings until reviewed and promoted into `src/`. See the prototype index for the intake, review, and promotion workflow.
