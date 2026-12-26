# AFTERLIFE — Unified Knowledge Map

> [!info] Purpose
> This is the navigation and truth-status map for the AFTERLIFE project. It connects the Obsidian design vault to the separate Roblox/Luau source repository, identifies the authoritative record for each subject, and distinguishes decisions, proposals, committed source, and runtime-verified behavior.
>
> **Last mapped:** 2026-12-26  
> **Vault:** `enginejank-arch/obsidian-afterlife` · `main`  
> **Source:** `enginejank-arch/Afterlife` · `main`  
> **Scope:** static repository inventory and document cross-reference. This map does not claim that code has been run or tested.

## Start here
0. [[00 - Vault Home]] — single entry point and filing standards for the entire vault.

1. [[AFTERLIFE - Project Dashboard]] — project vision, approved direction, priorities and current phase.
2. [[AFTERLIFE - Repository Review and Continuation Plan 2026-12-26]] — latest cross-repository status review and continuation queue.
3. [[2026-12-26 AFTERLIFE Static Source and Contract Reconciliation]] — source-to-contract evidence and integration gaps.
4. [[Design Reconciliation and Owner Decisions]] — decisions that must remain with the project owner.
5. [[00 - Deep Research Navigation]] — research index and evidence navigation.
6. [[Always follow this rule no matter what]] — project governance and agent boundaries.

## Truth labels

Use these labels consistently in every future note and handoff:

| Label | Meaning |
|---|---|
| **Owner-approved** | Explicitly approved by the project owner. |
| **Documented decision** | Recorded in a contract or architecture note; do not assume it is owner-approved unless stated. |
| **Proposed** | A design recommendation awaiting approval or reconciliation. |
| **Committed** | Present in the Git repository. This does not mean it runs correctly. |
| **Statically reviewed** | Read from source and compared with contracts; no runtime proof implied. |
| **Runtime-verified** | Actually executed in the intended Roblox environment with recorded evidence. |
| **Unknown / unresolved** | Evidence is missing, conflicting, or awaiting an owner decision. |

**Critical distinction:** a contract is not an implementation; committed Luau is not proof of runtime correctness; a research hypothesis is not a product decision; public activity proxies are not private retention metrics.

## Project identity and shared game loop

AFTERLIFE is a Roblox asymmetric multiplayer survival-horror project. Two modes share one multiplayer foundation:

- **The Forgotten Valley:** one player controls a catastrophic environmental disaster; the other players cooperate to survive.
- **The Hollow Forest:** one player controls a dangerous monster; the other players cooperate to survive.

The dashboard records a target of 8 minimum, 10 preferred, 12 maximum, one player-controlled threat, and 7–11 survivors. These are the documented design targets, not measured matchmaking outcomes.

Core experience pillars: teamwork, readable threat counterplay, resource management, shelter/crafting, suspense, replayability, strong atmosphere, and fair role rotation.

## System map

### A. Multiplayer foundation and server lifecycle

**Purpose:** move a valid party from lobby to a reserved match, admit only the expected roster, initialize a match safely, resolve outcomes, and return players with recoverable records.

Vault authority:
- [[LobbyPolicy - API Contract]]
- [[LobbyService - API Contract]]
- [[MatchCoordinator - API Contract]]
- [[MatchBackend - API Contract.]]
- [[WaitingRoomServer - API Contract]]
- [[Bootstrap]]
- [[MultiplayerConfig - API Contract]]
- [[MatchArrivalService - API Contract]]
- [[MatchRecordRepository - API Contract]]
- [[MatchPlaceBootstrap]]
- [[MatchPlace Composition and Lifecycle Design]]
- [[Match Gameplay Integration and Readiness Contract]]

Source modules:
- [LobbyPolicy.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/LobbyPolicy.lua)
- [LobbyService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/LobbyService.lua)
- [MapVoteService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MapVoteService.lua)
- [MatchBackend.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchBackend.lua)
- [MatchCoordinator.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchCoordinator.lua)
- [WaitingRoomServer.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/WaitingRoomServer.lua)
- [MatchArrivalService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchArrivalService.lua)
- [MultiplayerConfig.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MultiplayerConfig.lua)
- [WaitingRoomBootstrap.server.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/WaitingRoomBootstrap.server.lua)
- [MatchPlaceBootstrap.server.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/match/MatchPlaceBootstrap.server.lua)

**Known integration truth:** lobby and transfer foundations are committed. The source README and latest static reviews say MatchPlace still does not compose the full gameplay dependency graph or start MatchRuntimeService. MatchPlace lifecycle, roster-loss handling, startup ordering, shutdown, and transfer recovery remain design/integration work.

### B. Match runtime, roles, maps and objectives

**Purpose:** assign the threat fairly, load the correct map, start only after all readiness gates pass, run objectives and combat, track individual escape, freeze results, and resolve a match.

Vault authority:
- [[RoleService - API Contract]]
- [[MapLoader - API Contract]]
- [[ObjectiveService - API Contract]]
- [[EscapeCoordinator - API Contract]]
- [[CombatService and SurvivorStateService - API Contract]]
- [[MatchService - API Contract.]]
- [[MatchResults and ReturnToHub - API Contract]]
- [[Map Manifest and Objective Graph Design]]
- [[AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]]
- [[AFTERLIFE Objective Interaction Adapter and Map Graph Design]]
- [[AFTERLIFE Threat Ability Catalog and Counterplay Handoff]]

Source modules:
- [RoleHistoryStore.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/RoleHistoryStore.lua)
- [RoleService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/RoleService.lua)
- [MapLoader.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MapLoader.lua)
- [MatchService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchService.lua)
- [MatchRuntimeService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchRuntimeService.lua)
- [ObjectiveService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/ObjectiveService.lua)

**Known gaps:** no authored map templates or objective world adapters are recorded in source. Threat ability kits, trusted interaction adapters, final win conditions, individual escape behavior, disconnect policy, and full runtime composition need completion and reconciliation.

### C. Player profiles, inventory, resources, crafting and shelters

**Purpose:** define who owns player data, safely persist profile changes, collect resources, transact inventory changes, craft items, and place/damage/repair shelters.

Vault authority:
- [[PlayerDataService - API Contract]]
- [[InventoryService - API Contract]]
- [[InventoryService Atomic Transactions - Contract Addendum]]
- [[ResourceService - API Contract]]
- [[CraftingService - API Contract]]
- [[ShelterService - API Contract]]
- [[Profile Lease Fencing Ordered Persistence and Shutdown Design]]
- [[Gameplay Transaction Ownership and Idempotency Design]]
- [[Inventory, Progression and Economy Ownership Reconciliation]]
- [[Disconnected Reward Outbox and Profile Reconciliation Design]]
- [[AFTERLIFE Resource Crafting Shelter Transaction Handoff]]
- [[AFTERLIFE Map Resource Item Recipe and Shelter Catalog Handoff]]

Source modules:
- [PlayerDataService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/PlayerDataService.lua)
- [PlayerProfileSessionService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/PlayerProfileSessionService.lua)

**Known gaps:** PlayerDataService and profile-session primitives exist, but InventoryService, ResourceService, CraftingService and ShelterService have no corresponding source modules in the current source tree. Atomic inventory transaction behavior, single-writer persistence ownership, per-user write ordering, lease fencing, and recovery need to be finalized before implementation.

### D. Rewards, progression, economy and monetization

**Purpose:** calculate fair match outcomes, grant durable rewards exactly once, handle player departures and receipt retries, and keep paid benefits within approved fairness boundaries.

Vault authority:
- [[RewardService - API Contract]]
- [[EconomyService and ReceiptHandler - API Contract]]
- [[MatchResults and ReturnToHub - API Contract]]
- [[AFTERLIFE Monetization Analytics Privacy and Operations Handoff]]
- [[Disconnected Reward Outbox and Profile Reconciliation Design]]
- [[Gameplay Transaction Ownership and Idempotency Design]]
- [[Design Reconciliation and Owner Decisions]]

Source modules:
- [RewardService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/RewardService.lua)
- [MonetizationService.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MonetizationService.lua)
- [MonetizationCatalog.lua](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MonetizationCatalog.lua)

**Known gaps:** RewardPolicy is not present in source; MonetizationCatalog is intentionally empty; product IDs, approved grants and pricing are not finalized. The mutable-result/fingerprint, disconnected-player reward durability, profile-release ordering and single-writer ownership issues remain important blockers. Do not describe monetization or rewards as production-ready.

### E. Client experience, accessibility, audiovisual identity

**Purpose:** deliver clear onboarding, readable HUD and objectives, device-appropriate input, fair telegraphs, camera/audio/animation feedback, and accessibility options.

Vault authority:
- [[AFTERLIFE Client Experience Architecture and Accessibility Handoff]]
- [[AFTERLIFE - Art Direction Bible]]
- [[AFTERLIFE Animation Audio and Visual Effects Production Bible]] (see source research repository)
- [[AFTERLIFE Client Experience Input Accessibility and Server UI Contract Deep Design]] (see source research repository)
- [[AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]]

**Known gaps:** the current source tree has no `src/client` or `src/shared` tree. Client UI, input, camera, audio, animation and accessibility are design requirements, not implemented client modules.

### F. Platform operations, security, privacy and release

Vault authority:
- [[Roblox Platform Services and Production Architecture]]
- [[AFTERLIFE Monetization Analytics Privacy and Operations Handoff]]
- [[AFTERLIFE - Repository Review and Continuation Plan 2026-12-26]]
- [[48 - AFTERLIFE V1 Completion Architecture Monetization and Release Gates]] (see source research repository)

**Known gaps:** production place IDs remain zero sentinels in the README; readiness/timing/rate-limit values include provisional configuration; restart recovery and operator tooling are incomplete. No tests, Studio execution, playtests, publishing or deployment are claimed in this review.

## Research map

The vault's Research folder contains the primary trend and product research. The source repository has its own numbered engineering/design research series. Treat the two collections as related but separate.

### Vault research entry points
- [[00 - Deep Research Navigation]]
- [[README - Trend Intelligence Vault]]
- [[Sources and Research Method]]
- [[2019-2026 Platform Trend History]]
- [[2019-2026 Cross-Platform Trends - AFTERLIFE Decision Brief]]
- [[2019-2026 Roblox Retention Benchmarks and AFTERLIFE Measurement]]
- [[2019-2026 Roblox YouTube TikTok Trend Intelligence]]
- [[2026-12-26 Cross-Platform Trend Deep Research - 2019 to 2026]]
- [[2026-12-26 Eight-Year Trend Synthesis and AFTERLIFE Design Translation]]
- [[2026-12-26 Player Retention Data and AFTERLIFE Instrumentation Plan]]
- [[Retention Data Dictionary and Instrumentation Blueprint]]
- [[Player Retention Intelligence - Metrics and Playbook]]
- [[Top 50 Roblox Experiences - Comparative Database]]
- [[2026-12-26 Top 50 Competitor Intelligence - Shop Updates Creators and Retention Proxies]]
- [[2026-12-26 Current Market Signals and Top 50 Audit Sprint]]
- [[2026-12-26 Visual Design Research and AFTERLIFE Priority Index]]
- [[2026-12-26 Audio Design Research and AFTERLIFE Priority Index]]
- [[AFTERLIFE Visual Design Audit - All 1000 Ranked]]
- [[AFTERLIFE Audio Design Audit - All 1000 Ranked]]
- [[AFTERLIFE Asymmetric Horror and Co-op Survival Community Friction]]

The 1,000-item visual and audio libraries are idea banks, not approved content lists. Use the priority/audit notes to select and validate concepts; do not bulk-implement them.

### Source repository engineering research
- [Research master index](https://github.com/enginejank-arch/Afterlife/blob/main/Research/00%20-%20Research%20Master%20Index.md)
- [Research 48 — V1 completion and release gates](https://github.com/enginejank-arch/Afterlife/blob/main/Research/48%20-%20AFTERLIFE%20V1%20Completion%20Architecture%20Monetization%20and%20Release%20Gates.md)
- [Research 49 — cross-repository static readiness](https://github.com/enginejank-arch/Afterlife/blob/main/Research/49%20-%20AFTERLIFE%20Cross-Repository%20Static%20Readiness%20and%202026%20Platform%20Research.md)
- [Research 50 — MatchPlace composition and rewards](https://github.com/enginejank-arch/Afterlife/blob/main/Research/50%20-%20AFTERLIFE%20MatchPlace%20Composition%20Reward%20Lifecycle%20and%20Discovery%20Design.md)
- [Research 51 — durable reward outbox](https://github.com/enginejank-arch/Afterlife/blob/main/Research/51%20-%20AFTERLIFE%20Durable%20Reward%20Outbox%20and%20MatchPlace%20Lifecycle%20Reconciliation.md)
- [Research 52 — profile lease fencing](https://github.com/enginejank-arch/Afterlife/blob/main/Research/52%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Shutdown%20Design.md)
- [Research 55 — persistence ownership and inventory transactions](https://github.com/enginejank-arch/Afterlife/blob/main/Research/55%20-%20AFTERLIFE%20MatchBackend%20Persistence%20Ownership%20Launch%20Recovery%20and%20Inventory%20Contract%20Reconciliation.md)
- [Research 56 — objective adapter and map graphs](https://github.com/enginejank-arch/Afterlife/blob/main/Research/56%20-%20AFTERLIFE%20ObjectiveService%20Source%20Alignment%20Trusted%20Interaction%20Adapter%20and%20Candidate%20Map%20Graphs.md)
- [Research 57 — resource, crafting and shelter transactions](https://github.com/enginejank-arch/Afterlife/blob/main/Research/57%20-%20AFTERLIFE%20Resource%20Crafting%20Shelter%20Atomic%20Transaction%20Integration%20Design.md)
- [Research 58 — threat abilities and counterplay](https://github.com/enginejank-arch/Afterlife/blob/main/Research/58%20-%20AFTERLIFE%20Threat%20Ability%20Catalog%20and%20Counterplay%20Design.md)
- [Research 59 — immutable results and reward recovery](https://github.com/enginejank-arch/Afterlife/blob/main/Research/59%20-%20AFTERLIFE%20Immutable%20Results%20Reward%20Fingerprints%20and%20Pre-Start%20Roster%20Recovery.md)
- [Research 60 — client experience and accessibility](https://github.com/enginejank-arch/Afterlife/blob/main/Research/60%20-%20AFTERLIFE%20Client%20Experience%20Architecture%20and%20Accessibility%20Design.md)
- [Research 61 — monetization and operations](https://github.com/enginejank-arch/Afterlife/blob/main/Research/61%20-%20AFTERLIFE%20Fair%20Monetization%20Operational%20Readiness%20Analytics%20and%20Privacy%20Design.md)
- [Research 63 — map and content catalogs](https://github.com/enginejank-arch/Afterlife/blob/main/Research/63%20-%20AFTERLIFE%20Map%20Resource%20Item%20Recipe%20and%20Shelter%20Catalog%20Design.md)
- [Research 64 — combat and match outcomes](https://github.com/enginejank-arch/Afterlife/blob/main/Research/64%20-%20AFTERLIFE%20Combat%20State%20Individual%20Escape%20and%20Match%20Outcome%20Ownership%20Audit.md)
- [Research 65 — persistence and reward replay](https://github.com/enginejank-arch/Afterlife/blob/main/Research/65%20-%20AFTERLIFE%20Profile%20Lease%20Fencing%20Ordered%20Persistence%20and%20Reward%20Replay%20Integrity%20Deep%20Design.md)
- [Research 66 — MatchBackend single-writer ownership](https://github.com/enginejank-arch/Afterlife/blob/main/Research/66%20-%20AFTERLIFE%20MatchBackend%20Single-Writer%20Persistence%20Ownership%20and%20Transfer%20Recovery%20Migration%20Design.md)
- [Research 67 — MatchPlace event ordering](https://github.com/enginejank-arch/Afterlife/blob/main/Research/67%20-%20AFTERLIFE%20MatchPlace%20Composition%20Event%20Ordering%20Roster%20Loss%20and%20Shutdown%20Design.md)
- [Research 68 — provisional reward/disconnect policies](https://github.com/enginejank-arch/Afterlife/blob/main/Research/68%20-%20AFTERLIFE%20Provisional%20Reward%20Disconnect%20and%20Survivor%20Victory%20Policy%20Recommendations.md)
- [Research 69 — exact inventory transaction tuples](https://github.com/enginejank-arch/Afterlife/blob/main/Research/69%20-%20AFTERLIFE%20Inventory%20Resource%20Crafting%20and%20Shelter%20Exact%20Transaction%20Tuple%20Reconciliation.md)
- [Research 70 — combat and map runtime contracts](https://github.com/enginejank-arch/Afterlife/blob/main/Research/70%20-%20AFTERLIFE%20Combat%20Individual%20Escape%20Threat%20Effect%20and%20Map%20Runtime%20Contract%20Deep%20Reconciliation.md)
- [Research 71 — client experience contracts](https://github.com/enginejank-arch/Afterlife/blob/main/Research/71%20-%20AFTERLIFE%20Client%20Experience%20Input%20Accessibility%20and%20Server%20UI%20Contract%20Deep%20Design.md)
- [Research 72 — monetization and source re-audit](https://github.com/enginejank-arch/Afterlife/blob/main/Research/72%20-%20AFTERLIFE%20Monetization%20Receipt%20Concurrency%20Pass%20Trials%20and%20Operational%20Readiness%20Source%20Re-Audit.md)
- [Research 73 — horror competitor audit batch 1](https://github.com/enginejank-arch/Afterlife/blob/main/Research/73%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%201%2099%20Nights%20DOORS%20Pressure%20Forsaken%20and%20Dandy%27s%20World.md)
- [Research 74 — horror competitor audit batch 2](https://github.com/enginejank-arch/Afterlife/blob/main/Research/74%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%202%20Natural%20Disaster%20Survival%20Piggy%20Evade%20The%20Mimic%20and%20Survive%20the%20Killer.md)

## Open decisions and blockers

These must not be silently decided by an assistant or coding agent. Check [[Design Reconciliation and Owner Decisions]] and the latest continuation plan before changing them.

- Closed-lobby retention and empty-lobby behavior confirmation.
- Notification shutdown drain versus bounded timeout policy.
- Partial roster arrival, departure and return handling.
- Threat disconnect/rejoin and any AI fallback policy.
- Reward eligibility, immutable result rules and departed-player grant recovery.
- RewardPolicy and DisconnectPolicy approval.
- Canonical durable match-record owner: MatchBackend versus MatchRecordRepository contract.
- Profile lease fencing, per-user serialized writes and shutdown ordering.
- Inventory atomic transaction ownership and exact transaction tuples.
- Final map manifests, objective graphs, resource nodes, shelter regions, recipes and ability kits.
- MatchService phase vocabulary and complete MatchPlace composition.
- Final win/loss rules and individual escape outcomes for both modes.
- Readiness policy, production PlaceIds, timing/rate-limit values.
- Product catalog, product identifiers, pricing and permitted benefits.
- Client implementation, mobile input, accessibility and audio/animation delivery.

## Recommended dependency order

This is a sequencing aid, not approval to implement. Follow the latest owner directive and current phase boundary.

1. **Resolve owner decisions and truth conflicts.** Reconcile the dashboard, owner-decision log, contracts, source README and latest static review.
2. **Lock durable ownership.** Decide the single writer for match records, profile mutations, inventory transactions and reward obligations.
3. **Close the match lifecycle contract.** Define arrival, roster readiness, pre-start loss, active match, immutable result, return and restart recovery.
4. **Finish the gameplay data contracts.** Map manifests/objective graphs, trusted interaction adapters, threat ability catalogs, resource/item/recipe/shelter catalogs.
5. **Complete MatchPlace composition design.** Dependency graph, event subscription order, readiness gates, failure paths and bounded shutdown.
6. **Complete client and accessibility design.** UI/HUD, input, camera, audio, animation, mobile and accessibility.
7. **Approve economy and operations.** Reward policies, receipt catalog, privacy, analytics, monitoring, support and rollback.
8. **Only then move to implementation under explicit owner authorization.** Keep runtime testing and deployment separately gated.

## Source inventory snapshot

The repository tree snapshot contains:
- **Vault:** 95 tracked files, including the dashboard, continuation plan, API contracts, architecture handoffs and research notes.
- **Source repository:** 110 tracked files, including README, project mappings, research notes and code.
- **Luau source:** 19 server service modules plus 2 server bootstraps.
- **Client/shared source:** no `src/client` or `src/shared` tree in the reviewed source snapshot.
- **Map assets:** no authored map templates in the reviewed source snapshot.

The 19 service modules are: LobbyPolicy, LobbyService, MapLoader, MapVoteService, MatchArrivalService, MatchBackend, MatchCoordinator, MatchRuntimeService, MatchService, MonetizationCatalog, MonetizationService, MultiplayerConfig, ObjectiveService, PlayerDataService, PlayerProfileSessionService, RewardService, RoleHistoryStore, RoleService and WaitingRoomServer.

## Maintenance rules for this map

- Update this map when a major note, contract, source module, decision or phase changes.
- Link to existing source notes; do not duplicate their full contents here.
- Record the evidence date and repository branch/head for each new audit.
- Keep proposed ideas separate from approved requirements.
- When a contract and source disagree, document the exact mismatch and preserve both references until reconciled.
- Do not claim tests, playtests, Studio execution, publishing or deployment unless a dated record proves they happened.
- Never convert public visits, concurrent users, likes or views into D1/D7/D30 retention claims.
- Preserve owner-only decisions for explicit approval.

## Repository links

- [Obsidian vault repository](https://github.com/enginejank-arch/obsidian-afterlife)
- [AFTERLIFE source repository](https://github.com/enginejank-arch/Afterlife)
- [Source README and module status](https://github.com/enginejank-arch/Afterlife/blob/main/README.md)
- [Vault dashboard](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/AFTERLIFE%20-%20Project%20Dashboard.md)
- [Latest continuation plan](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/AFTERLIFE%20-%20Repository%20Review%20and%20Continuation%20Plan%202026-12-26.md)


## Latest research swarm refresh — 2026-12-26
The research library already contains four large generated idea banks: 1,000 canonical visual prompts, 1,000 generated distinct visual concepts, 1,000 canonical audio prompts and 1,000 generated distinct audio concepts. Existing visual/audio audit notes rank 1,000 entries each using explicit heuristics. These rankings are editorial prioritization, not statistically measured popularity or retention lift.

New consolidated research:
- [[Research/2026-12-26 Eight-Year Roblox YouTube TikTok Trend Atlas 2019-2026]] — eight-year timeline, platform metrics, visual/audio translation, creator formats, trend-to-test matrix and source register.
- [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — official D1/D7/D30 definitions, discovery signals, cohort/event taxonomy, dashboard and experiments. No private AFTERLIFE retention data was supplied.
- [[Research/2026-12-26 Maximum Research Swarm Synthesis]] — cross-workstream summary, idea-bank audit, priority findings and open research gaps.
- [[Research/00 - Deep Research Navigation]] — updated research index.

**Evidence boundary:** 2018–2023 Roblox annual averages/totals and selected 2024–2026 snapshots are not one perfectly comparable time series. YouTube/TikTok reporting is intermittent; missing years must not be interpolated. Public visits, CCU, video views and session-time estimates are not D1/D7/D30. Use Roblox Creator Hub's live similar-game benchmarks when eligible, and measure AFTERLIFE only from its own mature cohorts.


## December 2026 retention research refresh
The retention atlas now includes the June 2026 RFY shift to a 28-day measurement horizon and the October 12, 2026 discovery event-pipeline change. It separates official ranking signals from AFTERLIFE's own telemetry and proposed experiments. No private AFTERLIFE performance data or guaranteed algorithm weights are asserted.


---

## Latest source and competitor research re-audit — 2026-12-26

**Current source tree:** 123 tracked entries; 21 Luau files (19 services and two bootstraps); no client/shared tree and no authored map assets. The source remains a partial server-side foundation, not a V1.

**Competitor Top 50:** all 50 curated rank positions are accounted for in Research/73–82. Six titles repeat across ranks, so the list contains 44 distinct experiences. This completes the initial title-level scan only; full in-game store captures, 90-day update timelines, top-20 creator samples and 7/30/90-day repeat sampling remain open.

Current detailed static re-audit: [Research/83 — Source Static Re-Audit, V1 Readiness Truth and Completed Competitor Top 50](https://github.com/enginejank-arch/Afterlife/blob/main/Research/83%20-%20AFTERLIFE%20Current%20Source%20Static%20Re-Audit%20V1%20Readiness%20Truth%20and%20Completed%20Competitor%20Top%2050.md).

### Competitor research batches
- [Research/73 — batch 1](https://github.com/enginejank-arch/Afterlife/blob/main/Research/73%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%201%2099%20Nights%20DOORS%20Pressure%20Forsaken%20and%20Dandy%27s%20World.md)
- [Research/74 — batch 2](https://github.com/enginejank-arch/Afterlife/blob/main/Research/74%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%202%20Natural%20Disaster%20Survival%20Piggy%20Evade%20The%20Mimic%20and%20Survive%20the%20Killer.md)
- [Research/75 — batch 3](https://github.com/enginejank-arch/Afterlife/blob/main/Research/75%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%203%20Jailbreak%20Royale%20High%20Tower%20of%20Hell%20BedWars%20and%20Piggy.md)
- [Research/76 — batch 4](https://github.com/enginejank-arch/Afterlife/blob/main/Research/76%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%204%20MeepCity%20Welcome%20to%20Bloxburg%20Work%20at%20a%20Pizza%20Place%20Natural%20Disaster%20Survival%20and%20Arsenal.md)
- [Research/77 — batch 5](https://github.com/enginejank-arch/Afterlife/blob/main/Research/77%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%205%20RIVALS%20Blade%20Ball%20Evade%20Rainbow%20Friends%20and%20The%20Mimic.md)
- [Research/78 — batch 6](https://github.com/enginejank-arch/Afterlife/blob/main/Research/78%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%206%20The%20Strongest%20Battlegrounds%20Shindo%20Life%20All%20Star%20Tower%20Defense%20Tower%20Defense%20Simulator%20and%20Pet%20Simulator%2099.md)
- [Research/79 — batch 7](https://github.com/enginejank-arch/Afterlife/blob/main/Research/79%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%207%20Anime%20Adventures%20Anime%20Defenders%20Blue%20Lock%20Rivals%20Bee%20Swarm%20Simulator%20and%20Dandy%27s%20World.md)
- [Research/80 — batch 8](https://github.com/enginejank-arch/Afterlife/blob/main/Research/80%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%208%20The%20Forge%20Phantom%20Forces%20Escape%20Tsunami%20for%20Brainrots%20Steal%20An%20Egg%20and%20Forsaken.md)
- [Research/81 — batch 9](https://github.com/enginejank-arch/Afterlife/blob/main/Research/81%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%209%20Mining%20Simulator%202%20Murderers%20VS%20Sheriffs%20Hypershot%20Speed%20Run%204%20and%20Restaurant%20Tycoon%202.md)
- [Research/82 — batch 10](https://github.com/enginejank-arch/Afterlife/blob/main/Research/82%20-%20AFTERLIFE%20Horror%20Competitor%20Title%20Audit%20Batch%2010%20Theme%20Park%20Tycoon%202%20Build%20A%20Boat%20For%20Treasure%20Mad%20City%20Epic%20Minigames%20and%20Survive%20the%20Killer.md)

**Boundary:** research/design only; no implementation, testing, Studio/runtime, publishing, deployment or human playtesting.


## Visual/audio productization and retention research — 2026-12-26

- [[Products/AFTERLIFE Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] — curated 8 visual-forward and 4 audio-forward product proposals derived from the 1,000-item idea banks and ranked audits. Proposals only; no live Roblox products, IDs, prices or grants created.
- [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — updated to distinguish RFY acquisition cohorts from other sources and separate product conversion from causal retention.
- [[Research/2026-12-26 Maximum Research Swarm Synthesis]] — consolidated research/productization workstream record.

**Approval boundary:** AFTERLIFE monetization remains a proposal until the owner explicitly approves the scope and exact catalog. All shortlisted candidates are cosmetic/presentation only; critical gameplay information and competitive power remain free and unchanged.


## Product research
- [[Products/AFTERLIFE Visual and Audio Product Portfolio]] — research-selected product candidates promoted from visual/audio audits; proposals only.


## Latest visual/audio product and evidence links

- [[Products/AFTERLIFE Visual and Audio Product Portfolio]] — primary destination for 8 visual and 4 audio feature packages promoted from the research banks/audits; proposals with acceptance checks, not approved implementation.
- [[Research/2026-12-26 AFTERLIFE Replay and Creator Hub Research Delta]] — December 2026 official Roblox Replay and Creator Hub cross-check, visual/audio design implications and retention evidence boundaries.
- [[Products/AFTERLIFE Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] — separate cosmetic/presentation monetization proposal; not the feature portfolio and not approved/live.


## Visual/audio/product/retention research expansion — 2026-12-26

- [[Research/2026-12-26 Visual Audio Product and Retention Deep Research Expansion]] — current cross-disciplinary evidence synthesis and prioritized visual/audio/retention work.
- [[Products/AFTERLIFE Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] — eight visual and four audio cosmetic/presentation proposals with fairness and approval gates.
- Existing 1,000-item canonical visual/audio prompt banks, 1,000-item generated visual/audio concept banks and both 1,000-entry heuristic audits remain intact. Do not describe their rankings as measured audience winners.
- Retention evidence remains public/platform/third-party context until AFTERLIFE has mature first-party cohorts. No private AFTERLIFE retention values are asserted.


## Visual/audio productization and validation

- [[Products/AFTERLIFE Visual and Audio Product Portfolio]] — the 8 visual + 4 audio product candidates.
- [[Products/AFTERLIFE Visual and Audio Product Specification Pack]] — bounded scope, production briefs, dependencies, acceptance tests, analytics, accessibility/performance gates and rollback for all 12 candidates.
- [[Research/AFTERLIFE Visual Audio Validation and Retention Experiment Plan]] — preregistered experiment design, event contract, guardrails and measurement rules.
- [[Research/AFTERLIFE Product Validation Swarm Workboard]] — 12 specialist review lanes and four sequential work waves.
- [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — authoritative public evidence boundaries and AFTERLIFE telemetry plan.

**Status note:** these additions create design specifications and research governance only. They do not authorize implementation, asset upload, live experiments, publishing or deployment. Existing owner decisions and P0 source-correctness priorities remain authoritative.


## 2026-12-26 vault-only visual/audio/retention curation update

The existing 1,000-item canonical and generated visual/audio libraries and their 1,000-entry heuristic audits remain intact. New additive research notes:
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]] — 25 visual and 25 audio directions selected against the approved Art Direction Bible, gameplay fairness, accessibility, mobile performance and map identity.
- [[Products/AFTERLIFE Productization Addendum - Top Visual Audio Candidates]] — refinements to the existing proposed catalog, with overlap control and explicit exclusions for gameplay-critical information.
- [[Research/2026-12-26 Player Retention Data Pack and Cohort Operating Model]] — metric definitions, benchmark caveats, cohort/event model, dashboard and intake template. No actual AFTERLIFE cohort results were present; game-specific D1/D7/D28/D30 remain not measured.
- [[Research/2026-12-26 Maximum Research Swarm Review and Work Package Register]] — vault-only multi-lens review and next work-package register.

This is research and proposal work only. It does not change approved design, resolve owner-only decisions, authorize monetization, or override the current design-only execution boundary.


## Visual/audio product specifications and retention experiments
- [[Products/AFTERLIFE Visual and Audio Product Portfolio]] — promoted candidate portfolio.
- [[Products/AFTERLIFE Visual and Audio Product Specifications]] — 12 detailed product specifications and dependency order.
- [[Research/AFTERLIFE Visual Audio Product Experiment Plan]] — E-01–E-12 hypotheses, variants, primary outcomes, guardrails and statistical requirements.
- [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — official retention definitions, cohort rules and product-to-retention crosswalk.

**Boundary:** these documents are design artifacts. They do not authorize implementation, testing, playtesting, Studio execution or deployment.


## Visual/audio ranking integrity and product promotion re-audit — 26 December 2026
- [[Research/2026-12-26 Visual Audio Ranking Integrity and Product Promotion Re-Audit]] — spot-checks the full-bank P0 rankings, records templated-score limitations, defines constraints-first promotion gates, reconciles the 8 visual + 4 audio feature portfolio with separate cosmetic proposals, and preserves the retention-data truth boundary.


## Latest Creator Hub deep research — visual, audio and retention
- [[Research/2026-12-26 AFTERLIFE Visual Audio Retention Deep Research Delta]] — fresh official Roblox guidance on contextual UI, adaptive design, onboarding, performance/streaming, audio mix architecture and cohort analytics.
- [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] — updated cohort definitions, maturity rules and AFTERLIFE data-availability ledger.
- [[Research/AFTERLIFE Product Validation Swarm Workboard]] — parallel documentation review lanes and hard authorization gates.
- [[Products/AFTERLIFE Visual and Audio Product Specification Pack]] — appended Creator Hub acceptance refinements for V-04, V-03, V-01/V-05, A-01, A-02 and A-04.

**Evidence boundary:** actual AFTERLIFE D1/D7/D30 and private cohort tables remain unknown/not measured. Public platform data is not a substitute. The current project design-only restriction remains authoritative.


## Q3 2026 discovery and cross-device research
- [[Research/2026-12-26 Q3 Roblox Discovery and Cross-Device Design Evidence Delta]] — Q3 2026 Roblox recommendation update, organic RFY cohort boundary, device-mix/session benchmark caveats, and adaptive visual/audio QA implications.


---

## P0/P1 continuation and competitor evidence — 2026-12-26

Current source tree snapshot: 147 tracked entries and 21 Luau files. The new additions since the source re-audit are design-only:
- Research/84 — profile lease token, ordered queue, receipt/reward fingerprints, outbox and shutdown protocol.
- Research/85 — MatchBackend single-writer ownership, TeleportInitFailed correlation and partial-arrival recovery.
- Research/86 — MatchPlace consumer-before-producer order, pre-start roster abort and return flow.
- Research/87 — exact RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy tuples.
- Research/88 — immutable Result + RewardPlan + per-player grant/return ledger.
- Research/89 — exact Inventory/Resource/Crafting/Shelter tuples and trusted interaction adapter.
- Research/90 — Threat/Combat/SurvivorState/Escape effect ownership and MapHazardService.
- Research/91 — Forgotten Valley and Hollow Forest versioned manifest drafts.
- Research/92 — client remote protocol, input, HUD and accessibility.
- Research/93 — analytics event dictionary, privacy, feature flags and incident runbook.
- Research/94 — 90-day timeline and creator sample for ten direct horror competitors.

Source design directories now contain:
- Design/Maps: Forgotten Valley, Hollow Forest and SharedCatalog YAML drafts.
- Design/Client: client architecture and MatchPlace remote protocol drafts.
- Design/Operations: analytics schema, feature flag registry and incident runbook drafts.

All YAML/Markdown files are design-only; there is still no src/client/src/shared code, no map assets, no new Luau modules and no operational/monetized V1.

**Competitor audit:** all 50 curated rank positions are accounted for; six duplicate entries mean 44 distinct experiences. Research/94 adds the first 90-day update timeline and creator discovery pass for ten direct horror competitors. Full in-game purchase prompt capture, top-20 YouTube/Shorts/TikTok samples and repeat 7/30/90-day creator sampling remain open.

**Next P0/P1 order:** finalize exact result/reward/return and MatchPlace lifecycle contracts; complete map/client/operations design; fill competitor creator/shop evidence gaps. No implementation, testing, Studio/runtime execution, publishing or deployment.


## Decision-grade visual/audio/retention deep dive — 26 December 2026
- [[Research/2026-12-26 AFTERLIFE Visual Audio and Retention Decision-Grade Deep Dive]] — consolidates 12 core feature packages into a dependency-aware product sequence; defines shared cross-modal event semantics, accessibility/fairness/performance acceptance checks, testable retention hypotheses and the first-party data intake contract. Cosmetic proposals remain separate and unapproved.



### Map manifest extraction semantic guardrail
Forgotten Valley/Hollow Forest final objective nodes represent extraction readiness only. Individual escape is a per-player EscapeCoordinator -> SurvivorStateService transition. The current ObjectiveService boolean is insufficient and remains a source/contract mismatch; the YAML manifests are design-only/runtimeReady=false.


## Latest continuation: client screen specifications — 2026-12-26

Research/95 and source Design/Client/ScreenSpecifications.md + AssetRequirements.md define 17 screen flows, authoritative state dependencies, pending/recovery behavior, and visual/audio/animation/localization requirements. No client source or assets exist. Current source tree still has 21 Luau files and no src/client/src/shared folder.

Research/84–95 are now indexed in the source Research Master Index and linked from the project dashboard/continuation plan. Research/94 begins the deeper 90-day competitor update/creator sample; top-20 creator samples and full purchase-prompt capture remain open.


## Competitor creator discovery batch 2 — 2026-12-26

Research/96 adds dated YouTube creator/video examples across ten direct horror competitors. Stronger samples now exist for 99 Nights, DOORS, Forsaken, Dandy's World, Piggy and Evade; Pressure, The Mimic and Survive the Killer remain low-confidence. A Nov 27 Thinknoodles Chapter 3 walkthrough supports Rainbow Friends Chapter 3 being playable despite a stale version tracker. This is still not a top-20-per-title census; TikTok and repeat 7/30/90-day sampling remain open.


## Safety and content maturity research — 2026-12-26

Research/97 and Design/Client/CommunicationAndSafety.md document Roblox chat/text filtering, content maturity, reporting/blocking and horror sensory guardrails. V1 communication recommendation is native TextChatService plus fixed voice-independent pings; no custom rapid chat or editable text. Final content rating remains pending actual assets.


## Map encounter beat sheets — 2026-12-26

Research/98 and Design/Maps encounter-flow drafts define phase-by-phase gameplay for Forgotten Valley and Hollow Forest, including required/optional objective sequencing, threat telegraph/counterplay and resource/shelter region placement. Final extraction readiness is separate from individual escape. Numeric values, coordinates and assets remain TBD.


## V1 readiness gates — 2026-12-26

Research/99 and Design/Operations/V1ReadinessGate.md consolidate the ordered G0–G9 readiness gates. Current status: G0 complete, G1 design/owner approval in progress, G2–G7 incomplete, G8 design-only and G9 human playtest blocked until fully functional, operational and monetized V1 plus explicit owner authorization.


### Vault-side audio prototype
Audio/AFTERLIFEAudioController.lua is a vault-only Luau prototype, not in the game source/Rojo. Static findings are recorded in Audio/AFTERLIFE Audio Controller Prototype Review.md and Research/100. No audio assets or runtime integration exist.


## Latest continuation checkpoint — 2026-12-26

- [[2026-12-26 AFTERLIFE Current Continuation Checkpoint — Source and Vault Reconciliation]] — authoritative latest source/Vault static checkpoint and dependency-ordered continuation queue. Source code is read-only evidence during the current design-only phase. No runtime readiness is implied.


## Cross-repository source-of-truth register — 26 December 2026

[[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]] is the current cross-repository system/contract matrix. It records committed source versus missing modules, contract authority, blob evidence, source/contract conflicts and the next ordered P0 task. Static review only; no runtime claims.


## Immutable result/reward/return durable authority — 26 December 2026

[[API Contracts/MatchResultsRepository - API Contract]] is the proposed single durable owner of Result + RewardPlan + GrantDeliveryLedger + ReturnLedger per MatchId. [[API Contracts/RewardOutboxRepository and Dispatcher - API Contract]] is retained as a future alternative only, not a second V1 source of truth. Initial lobby-to-match transfer remains owned by MatchRecordRepository.


## Result finalization and return transport — 26 December 2026

[[API Contracts/MatchResultsRepository - API Contract]] owns the immutable result aggregate; [[API Contracts/ReturnTransferBackend - API Contract]] and [[API Contracts/ReturnArrivalService - API Contract]] define the proposed return transport and destination admission boundary. Current source has none of these modules; all remain design proposals.


## Lobby map voting and provisional config

[[API Contracts/MapVoteService - API Contract]] is the proposed contract for the existing committed MapVoteService. [[Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] records source/contract drift and provisional readiness/PlaceId/retry values. The current source implements one initial lobby vote only.


## Role fairness persistence ownership

RoleService uses [[API Contracts/RoleHistoryStore - API Contract]] for dedicated threat-fairness history. PlayerDataService remains the profile owner. These are separate persistent domains and must not become competing writers for the same record.
