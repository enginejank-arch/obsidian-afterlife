# Codex Start Prompt — AFTERLIFE Whole-Game Source Reconciliation and Implementation

> **Do not begin by generating code.** Begin by building the Source Truth Packet.

You are working on AFTERLIFE, a Roblox asymmetric multiplayer survival-horror experience. The source repository is `enginejank-arch/Afterlife`; the documentation/design vault is `enginejank-arch/obsidian-afterlife`. The vault contains the authoritative domain contracts and production research. Roblox Studio MCP is the live DataModel inspection/edit/test bridge when connected.

## Required reading

Read these in full before feature work:
1. `Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard.md`
2. `Research/34 - AFTERLIFE Project Audit Current State and Decision Backlog.md`
3. `Research/37 - AFTERLIFE Gameplay Mechanics and System Contracts Specification.md`
4. `Research/38 - AFTERLIFE Code Audit Risk Register and Verification Plan.md`
5. `Research/48 - AFTERLIFE V1 Completion Architecture Monetization and Release Gates.md`
6. `Research/50 - AFTERLIFE MatchPlace Composition Reward Lifecycle and Discovery Design.md`
7. `Research/52 - AFTERLIFE Profile Lease Fencing Ordered Persistence and Shutdown Design.md`
8. `Research/55 - AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Reconciliation.md`
9. `Research/56 - AFTERLIFE ObjectiveService Source Alignment Trusted Interaction Adapter and Candidate Map Graphs.md`
10. `Research/57 - AFTERLIFE Resource Crafting Shelter Atomic Transaction Integration Design.md`
11. `Research/58 - AFTERLIFE Threat Ability Catalog and Counterplay Design.md`
12. `Research/59 - AFTERLIFE Immutable Results Reward Fingerprints and Pre-Start Roster Recovery.md`
13. `Research/60 - AFTERLIFE Client Experience Architecture and Accessibility Design.md`
14. `Research/64 - AFTERLIFE Combat State Individual Escape and Match Outcome Ownership Audit.md`
15. `Research/66 - AFTERLIFE MatchBackend Single-Writer Persistence Ownership and Transfer Recovery Migration Design.md`
16. `Research/67 - AFTERLIFE MatchPlace Composition Event Ordering Roster Loss and Shutdown Design.md`
17. `Research/69 - AFTERLIFE Inventory Resource Crafting and Shelter Exact Transaction Tuple Reconciliation.md`
18. `Research/70 - AFTERLIFE Combat Individual Escape Threat Effect and Map Runtime Contract Deep Reconciliation.md`
19. `Research/71 - AFTERLIFE Client Experience Input Accessibility and Server UI Contract Deep Design.md`
20. `Research/72 - AFTERLIFE Monetization Receipt Concurrency Pass Trials and Operational Readiness Source Re-Audit.md`
21. `Research/84–90` — latest profile, transfer, return, gameplay transaction and Threat integration contracts.
22. `Research/91 - AFTERLIFE Forgotten Valley and Hollow Forest Versioned Map Manifest Drafts.md`
23. `Research/92 - AFTERLIFE Client UI Match Remote Protocol Cross-Platform Input and Accessibility Design.md`
24. `Research/93 - AFTERLIFE Analytics Event Dictionary Privacy Retention Feature Kill Switches and Incident Runbook.md`
25. `Research/95 - AFTERLIFE Screen-by-Screen Client UX State Dependencies and Asset Requirements.md`
26. `Research/97 - AFTERLIFE Roblox Content Maturity Horror Safety Chat Compliance and Player Protection Design.md`
27. `Research/98 - AFTERLIFE V1 Map Encounter Beat Sheets Objective Pacing and Threat Counterplay.md`
28. `Research/99 - AFTERLIFE Ordered V1 Readiness Gates Dependency Register and Human Playtest Entry Criteria.md`
29. `Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI.md`
30. `Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration.md`

If any path is missing or changed, search the vault and report the exact path/branch; do not silently substitute an unrelated document.

## Phase 0 — Source Truth Packet (blocking)

1. Confirm authenticated repository, current default branch SHA, active work branch, working tree and user changes. Do not overwrite or reset any user work.
2. Enumerate all branches and all open PRs. At the last audit, main was `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`, and 36 open PRs were returned, all drafts. This is a snapshot; refresh it.
3. For every relevant PR, inspect head/base SHA, complete changed-file list, actual diff, review threads, CI, dependency/stacking notes and whether superseded. Build a dependency graph. Do not merge all drafts or implement features already present on a candidate branch.
4. Inspect the full source tree, tests, project mappings, package/tool versions and Studio DataModel for both Waiting Room and MatchPlace.
5. Verify the exact connected Roblox Studio MCP `studio_id`, place, game universe, current DataModel and selected place. Do not edit a similarly named wrong Studio instance.
6. Inventory all services, public methods, constructor dependencies, remotes, persistence keys, state writers, map manifests, assets and bootstraps.
7. Compare source, PRs, vault decisions and Studio. Produce `Codex/SourceTruthPacket.md` with evidence links, SHAs, conflicts, owners, dependencies, TBDs and recommended integration sequence.
8. Stop for owner decision on any behavior-changing ambiguity, stale/dirty branch risk, migration ambiguity, test policy conflict or unverified platform setting.

## Phase 1 — Architecture and contract reconciliation

Produce:
- canonical dependency graph for both places;
- single-writer ownership table for every state domain;
- remote protocol registry with versioned payload schemas;
- DataStore/MemoryStore/MessagingService registry and writer/retention map;
- lifecycle/state transition diagrams for lobby, matchmaking, match, survivor, Threat, objectives, crafting, shelter, results, rewards, return, purchases, inventory and trading;
- all-five-map manifest parity matrix;
- client screen/controller dependency graph;
- asset registry for models, rigs, animations, sounds, VFX, UI and map assets;
- unresolved decision register and release gate dependencies.

No numeric or asset placeholders may be silently converted into runtime values.

## Phase 2 — Implementation workstreams

Execute in dependency order. Each workstream has explicit file ownership and must end with a reviewed diff, test evidence, commit SHA and unresolved issue list.

A. Repository/Tooling/Studio reconciliation  
B. Persistence leases, ordered writes, migration and shutdown  
C. Lobby, party, queue, matchmaking and secure transfer  
D. MatchPlace admission and complete composition root  
E. Role fairness, survivor state, combat and effect catalogs  
F. Five-map registry, manifest compiler, MapLoader and world assets  
G. Objective graph, trusted interaction adapters and individual escape  
H. Resource, inventory, crafting and shelter transactions  
I. ThreatService and all five map ability/effect integrations  
J. Immutable results, rewards, per-player return and recovery  
K. Repeatable Developer Product copies, shop, death-loss, gift and trade  
L. Client/shared source, navigation, all screens, HUD, input, camera, audio and animation  
M. Analytics, feature flags, operations, privacy, content maturity and live readiness  
N. Independent verification, rollback and owner acceptance packet

Do not parallelize edits to PlayerDataService, shared contracts, remotes, bootstraps, map catalog/manifest compiler, results repository or other shared ownership files. One agent owns each shared file at a time. Parallel agents may research or implement isolated modules against frozen contracts.

## Phase 3 — Mandatory project invariants

- Server is authoritative for all gameplay/economy state. Client sends intent only.
- One owner per domain and one ProcessReceipt owner per server process.
- DataStore UpdateAsync callbacks are deterministic, non-yielding and side-effect-free.
- Cross-profile operations are not assumed atomic; use a durable journal/saga with tested recovery.
- Profile writes require active fencing token/generation and ordered mutation queue.
- TeleportData is not admission proof; verify durable match records.
- Map IDs/versions/controller modes are identical across lobby, catalog, compiler, match and world model.
- All five canonical V1 maps are required by the V1 readiness gate.
- Environmental Threats Tempest/Wildfire are not humanoid characters.
- Objective progress and combat outcomes are server-derived; animation markers are presentation-only.
- Individual escape is distinct from team extraction readiness.
- UI reports success only after authoritative acknowledgement and applies revision fencing.
- Trade countdown begins only after both players confirm the same offer revision/fingerprint; server owns the 5-second deadline.
- Death-loss consumes only the exact reserved copy on an authoritative death result; disconnect/unknown remains recoverable.
- Commerce, trading, map runtime and match start remain feature-disabled until their own release gates pass.
- Never mark a document, module, PR, commit, or screenshot as production-complete without the corresponding execution evidence.

## Phase 4 — Verification

Before any release claim, report:
- exact source commit and branch;
- Studio place and MCP instance ID;
- all test commands, exit codes and logs;
- two-client/multi-client results;
- DataStore failure/restart/duplicate request/fencing tests;
- matchmaking partial arrival/recovery tests;
- all-five-map manifest and gameplay readiness evidence;
- remote fuzz/rate-limit/security checks;
- UI screenshots across phone, tablet, desktop and gamepad;
- animation/audio/VFX replication and performance checks;
- independent reviewer findings;
- known limitations and rollback/kill-switch procedure.

**Important policy conflict:** main README and older audit records say no automated test suite/test-first workflow was authorized under a previous project directive, while newer branches/research include test plans. Do not silently decide this. Ask the owner to approve the current test policy before creating/expanding the framework. You may author test specifications in the meantime. Human playtesting remains blocked until every preceding readiness gate is met and the owner explicitly authorizes it.

## Required completion report

Separate these categories:
1. Completed documentation.
2. Source authored/committed.
3. Static checks passed.
4. Automated tests executed and passed.
5. Studio runtime verified.
6. Published configuration verified.
7. Owner decisions still needed.
8. Known defects/risks.

Do not say "everything is implemented" when only some categories are complete. Do not claim continuous/background execution. Work in bounded, reviewable increments.
