# Agent 03 — GitHub and Repository Integration Audit

**Project:** Project 001 — Ruined Season (formerly Afterlife)  
**Audit date:** 2026-12-28  
**Owner:** Agent 03 — GitHub and Repository Auditor  
**Status:** Initial comprehensive inventory and high-risk integration review; follow-up branch-level reviews remain open  
**Authority:** Obsidian vault is canonical for project requirements, decisions, research and executable source. The Afterlife repository is a derived export/synchronization target.

## 1. Executive finding

The development organization has substantial implementation work, but the two repositories are not synchronized and the open pull-request graph is heavily stacked.

Latest live inventory (refreshed 2026-12-28 during active branch updates):

| Repository | Default branch | Branches | Open PRs | Draft open PRs | Default-branch blobs |
|---|---|---:|---:|---:|---:|
| enginejank-arch/Afterlife | main | 109 | 67 | 67 | 207 |
| enginejank-arch/obsidian-afterlife | main | 178 | 42 | 42 | 1,099 |

All open PRs returned in the latest inventory are drafts. The game repository has 40 branches without an open PR head; the vault repository has 136 (these counts include each main branch). These branches are not automatically abandoned and must be reviewed by history and unique contribution before any cleanup.

The complete 287-row branch/head-SHA/open-PR mapping is recorded in [[Games/Project 001 - Ruined Season/Technical/2026-12-28 Agent 03 Branch and PR Inventory.csv]].

The 14-item cross-agent blocker and dependency register is recorded in [[Games/Project 001 - Ruined Season/Technical/2026-12-28 Agent 03 Integration Blocker Register.csv]].

Main-branch commit snapshots inspected:

- Afterlife main: 0016b9f2b93fc057196e621238bb911416a5853a
- Obsidian vault main: 72ee67b3dc8f16fe9c344e48552d8dc9058b67eb

The counts supersede the earlier quick-pass inventory. Branch and PR counts changed while the live investigation was running.

## 2. Repository authority and inventory

### 2.1 Game repository

Repository: https://github.com/enginejank-arch/Afterlife

The main tree contains 207 files:

| Root path / extension | Count |
|---|---:|
| Design | 15 |
| Research | 113 |
| prototypes | 46 |
| src | 24 |
| tests | 6 |
| Markdown | 133 |
| Lua | 47 |
| Luau | 19 |
| YAML | 5 |
| JSON | 3 |

The default branch contains no .github workflow directory. CI and QA workflows are present on development branches, not on main.

The repository contains no physical Roblox map packages or conventional 3D/audio source assets in its current default-branch tree. The current files are primarily source, documentation, configuration and prototypes.

### 2.2 Obsidian vault repository

Repository: https://github.com/enginejank-arch/obsidian-afterlife

The current tree contains 1,099 files. Of these, 742 are at the vault root and 357 are inside the nested obsidian-afterlife/ directory.

Root-level inventory:

| Extension | Count |
|---|---:|
| Markdown | 630 |
| Lua | 42 |
| Luau | 19 |
| SVG | 38 |
| YAML | 6 |
| JSON | 4 |
| CSV | 3 |
| Total | 741 |

The nested obsidian-afterlife/ tree contains 357 files. Every nested path has a corresponding root-level path. Only 3 of the 357 file pairs have identical Git blob hashes; 354 pairs differ. This is a divergent second corpus, not a byte-identical mirror.

**Preservation decision:** do not delete, overwrite or bulk-consolidate the nested corpus. Its intended lifecycle and unique historical value require a separate content and provenance audit. The canonicalization register's 353-file count is a dated historical baseline, not the current root inventory.

### 2.3 Authority boundary

There is a material source-authority conflict that requires the project owner's explicit direction:

- The vault's canonicalization register and Source Code README establish the Obsidian vault as the canonical executable source home and describe Afterlife as a derived export/synchronization target.
- The current Agent 03 activation prompt describes Afterlife as the game development repository and Obsidian as the project knowledge vault, but does not explicitly state which repository owns canonical executable source.
- The current Agent 01 audit also records this conflict.
- Afterlife PR #69 now contains OD-070 source modules and integration changes that are absent from vault main. Vault main does not contain MatchmakingPolicy.lua, ResultValidator.lua or PartyContinuityPolicy.lua at the canonical Source Code path, and its MatchService remains the older two-map implementation.

Until the owner resolves the authority direction, treat the vault main register as the existing documented authority, but do not claim the newer Afterlife source is canonical or merely a derived export. Do not copy, overwrite or bulk-sync either repository. Preserve the branch-level provenance and use reviewable PRs. A commit in either repository is not proof that the other was synchronized.

A static source audit is not runtime verification. A prototype or design-only manifest is not a production-ready map.

## 3. Approved requirements governing implementation

The canonical owner-decision register currently records OD-001 through OD-069 as approved. The relevant matchmaking and map decisions are:

- OD-063: five V1 map/threat combinations across distinct Monster and Disaster pillars.
- OD-064: every map supports one Survivor against one human Threat Controller.
- OD-065: whole queued groups remain indivisible; compatible Forming matches are filled before new matches.
- OD-066: social lobby capacity is 1–24, separate from match capacity.
- OD-067: parties of 2 or 3 are atomic Survivor groups; active backfill is Survivor-only and explicitly server-authorized.
- OD-068: post-match continuation and regrouping are opt-in and per-player.
- OD-069: one unified population-first queue, server-assigned roles, a target 12-player fill within approximately 30 seconds, and launch of a valid roster of at least two at fill-window expiry.

The source implementation authorization recorded in the canonical register permits canonical vault source edits for already-approved requirements, together with related contracts, traceability and source-manifest updates. It does not authorize invented unresolved parameters, Studio/live-place execution, publishing, deployment or playtesting.

Agent 02's current draft PR #141 (branch agent02/canon-reconstruction-od001-072-2026-12-28, tip a25d49f8fbc3409af2595aed342da674740118ce) records OD-070, OD-071 and OD-072 as owner-approved. It is 12 commits ahead / 1 behind main and changes six canonical documentation files. The current Agent 01 PR #69 source branch has subsequently added Design/OD-070-PartyRoleEligibilityReconciliation.md and implements OD-070 across matchmaking, result validation and party continuity. Agent 08's QA branch adds focused OD-070 tests. Agent 01's 10:43 Research/108 audit still describes OD-070 as unsupported, but that file predates the later PR #69 source reconciliation and PR #141; treat that specific status as stale. The canonical vault main register still ends at OD-069, so the remaining issue is controlled authority/source synchronization, not absence of approval evidence. OD-072 records Ruin Season as the current title; main still uses Ruined Season.

OD-070 is recorded as owner-approved in PR #141 and the Agent 02 decision reconstruction; the current Agent 01 PR #69 source branch implements it. Any member of an admitted intact party may become the match's sole Threat Controller during initial formation, with the other party members remaining Survivors in the same MatchId. It supersedes OD-067's initial Survivor-only party-role restriction while retaining party atomicity and Survivor-only active backfill. The older Agent 01 Research/108 audit still says approval is unsupported, but its 10:43 status predates PR #141 and the later PR #69 source reconciliation. The canonical vault main register and source tree have not yet been synchronized, so implementation on the Afterlife draft branch is not canonical-vault implementation or release verification.

OD-071 is recorded as owner-approved in PR #141 and its supporting PR #132, but remains unmerged and requires controlled canonical synchronization. It approves the existing Match Client and Remote Protocol baseline while leaving final per-domain payload schemas, RequestId retention/encoding, numeric rate limits and reason-code registry to service-owner coordination. OD-072 records the current title as Ruin Season; it does not authorize bulk path, repository, asset or persistent storage renames. The title discrepancy likewise requires controlled canon synchronization.

## 4. High-risk game repository PR and branch families

### 4.1 Agent 01 — runtime integration

PR #69: https://github.com/enginejank-arch/Afterlife/pull/69

- Head: codex/agent1-gameplay-runtime-factory-20261228
- Head SHA inspected: 1515dacef45d99291a40c791f9bff240fc9d2269
- Base: codex/afterlife-policy-results-port-v1
- Draft, open, unmerged.
- GitHub reports the branch mergeable against its declared base.
- Latest Luau syntax and project validation and AFTERLIFE QA workflows are both in progress on this head; no completed current-head result is established.
- Compare against main: 928 commits ahead and 11 behind, 254 changed files.

This is a large stacked integration branch, not a small standalone PR. It includes MatchPlace startup coordination, GameplayRuntimeFactory, MatchRuntimeService, durable transfer-attempt work, selected matchmaking worker modules and imports from Agent 02.

The latest MatchPlaceBootstrap still declares the core runtime, publisher, results, reward, return and gameplay runtime variables without constructing them. MatchPlaceStartupCoordinator requires those services and fails closed when they are absent. This is an intentional safety gate, not proof of a completed MatchPlace runtime.

The MatchPlaceReadinessGate also requires the complete module graph and runtime-ready map catalog. The five map entries remain not runtime-ready, so the destination is not launchable.

### 4.2 Agent 02 — Threat and match completion

PR #66: https://github.com/enginejank-arch/Afterlife/pull/66

- Head: codex/agent2-threat-runtime-match-completion
- Head SHA inspected: 042d9e7b014898b72868d262798f80e689df322d
- Draft, open.
- Compare against main: 803 commits ahead and 11 behind, 162 changed files.
- Latest Luau syntax and project validation check passed.

The branch contains Threat ability/runtime work, combat and Survivor state services, match outcome and result-related modules. Agent 01 has selectively imported parts of this work. The source conflict register still records unresolved outcome-authority and disconnect-replay issues.

Agent 03 does not approve combat policy, outcome semantics or numeric tuning. Agent 02 owns those decisions; Agent 01 owns runtime composition.

### 4.3 Agent 03 — five-map implementation

PR #79: https://github.com/enginejank-arch/Afterlife/pull/79

- Head: agent3/map-content-runtime-integration-20261228
- Head SHA inspected: f0b5c3f987d2189526a64683a27e3ed05fdb21b7
- Base: codex/agent1-gameplay-runtime-factory-20261228 at an older base SHA.
- Draft, open; no check runs were returned for the current head.
- Compared with the current PR #69 head: 140 commits ahead and 210 behind, 31 changed files. GitHub currently reports this PR branch non-mergeable.

The PR adds a large map-content tranche: map manifest projection, compiler, resource definition compiler, interaction resolver, MapLoader validation, Studio greybox authoring scripts and associated tests. It does not provide physical Roblox map assets or Studio verification.

The PR body explicitly states that all five maps remain DesignOnly, MapVersion is TBD and RuntimeReady is false. Resource, shelter, hazard, ability and physical asset gaps remain.

**Integration treatment:** conflicted/stale base. Reconcile against the current Agent 01 head before proposing any merge. Do not merge it directly into the older base SHA.

### 4.4 Agent 04 — client experience

PR #71: https://github.com/enginejank-arch/Afterlife/pull/71

- Head: codex/agent4-client-experience-completion-2026-12-28
- Head SHA inspected: e065d53d71355601e9441b4f60a05b06f26a6bdf
- Draft, open.
- Compare against main: 533 commits ahead and 11 behind, 129 changed files; 151 ahead / 546 behind current Agent 01 head, 31 changed files.
- Latest observed compile checks passed.

The branch contains Survivor and Threat client experience, role-reveal, notification and state-fencing improvements. The vault traceability record says the latest client work still needs integration into Agent 01's MatchPlace composition, including remote provisioning, providers and publication bridge setup.

Client code is not integrated merely because the branch compiles.

### 4.5 Agent 05 — QA and release validation

PR #78: https://github.com/enginejank-arch/Afterlife/pull/78

- Head: qa/agent5-release-validation-20261228
- Head SHA inspected: 91c6c7bccecf0dbc781cbc100446975fd7a31035
- Draft, open.
- Compared with current PR #69 head: 0 commits ahead and 163 behind; this QA branch is a stale snapshot of Agent 01 integration.

Latest observed checks:
- Rojo mapping and registered-test inventory: passed.
- Luau parser and bytecode compilation: passed.
- Rojo builds for all three projects: passed.
- Advisory static diagnostics: completed.
- Lune script execution: failed; 35/79 passed, 22 failed and 22 blocked.

The QA branch's release-readiness report records a NO-GO assessment. The latest run for the PR #78 head is workflow run 52277087585, job 161667889660; that branch is now 99 commits behind current PR #69 and is not current integration-head QA. Its artifact afterlife-qa-lune-tests records **35/79 passed, 22 failed and 22 blocked**. Classification is exact:
- 2 failed table-freeze/immutability tests;
- 13 failed assertion/contract tests;
- 7 failed runtime tests;
- 18 blocked by unsupported fake Roblox Instance classes;
- 4 blocked by Lune scheduler emulation.

The failed suites include CombatServiceTest, GameplayCatalogTest, GameplayRuntimeFactoryTest, GameplayRuntimeServiceTest, MapInteractionManifestResolverTest, MapLoaderFiveMapTemplateContractTest, MapLoaderRuntimeReadinessTest, MapResourceDefinitionCompilerTest, MatchBackendTransferAttemptTest, MatchOutcomeCoordinatorTest, MatchResultsRewardIntegrationTest, MatchResultsServiceTest, RewardServiceTest, ThreatAbilityAllRoutesTest, ThreatAbilityRuntimeTest, MatchResultSnapshotBuilderTest, MatchSnapshotPublisherTest, RoleServiceAssignmentCoverageTest, SurvivorStateServiceTest, ThreatFiveMapOrchestrationTest and ThreatServiceTest. The blocked suites include engine-dependent map hazard, remote provisioner, match lifecycle, party snapshot, return lifecycle, client publication, shelter/objective and Threat movement/effect tests.

The earlier Agent 01 audit records 33/78 for a prior run. That result is superseded by the latest 35/79 artifact. The current latest artifact and job log are available at https://github.com/enginejank-arch/Afterlife/actions/runs/52277087585.

No TestEZ, Roblox Studio, device, multiplayer, live-service, publish or deployment verification is established by the CI evidence.

### 4.6 Agent 06 — security and composition hardening

Relevant PRs:
- PR #74: https://github.com/enginejank-arch/Afterlife/pull/74
- PR #75: https://github.com/enginejank-arch/Afterlife/pull/75
- PR #81: https://github.com/enginejank-arch/Afterlife/pull/81

PR #74 and PR #75 have successful compile checks. PR #81 has no check run returned for its inspected head and is 32 commits ahead / 44 behind the current Agent 01 head.

These are stacked security changes, not independent merge candidates. Preserve their exact parent relationships and re-evaluate them after Agent 01's composition branch is reconciled.

### 4.7 Agent 07 — persistence and transfer recovery

PR #80: https://github.com/enginejank-arch/Afterlife/pull/80

- Head: codex/agent7-transfer-attempt-hardening-2026-12-28
- Base: codex/rs-matchplace-results-return-port
- Draft, open.
- No check run returned for the inspected head.

This branch must be reconciled with the existing Phase A transfer-attempt identity and the still-unresolved Phase B durable map/roster identity tuple. Do not overwrite or re-key existing transfer data.

## 4.8 Current parallel-agent PRs and branch families

The latest open draft PR graph now includes parallel agent deliverables:

| PR | Owner | Current branch comparison | Evidence and treatment |
|---|---|---|---|
| Obsidian #141 | Agent 02 | 12 ahead / 1 behind main; 6 files | OD-070–OD-072 owner-decision reconstruction. Main sync pending; current authority update candidate. |
| Obsidian #142 | Agent 01 | 8 ahead / 0 behind main; 3 files | Live integration audit. Its Research/108 file still carries the 10:43 OD-070-unsupported status and predates PR #141 and current PR #69 source reconciliation; update before treating it as current. |
| Obsidian #144 | Agent 06 | 52 ahead / 1 behind main; 16 files | Visual asset reconciliation, Studio-only landmark/Threat prototype builders and validator, visual safety contract. No production model package or Studio execution evidence. |
| Obsidian #145 | Agent 03 | 56 ahead / 1 behind main; 4 files | This repository audit, 287-row branch inventory and 14-item blocker register. Draft, not merged. |
| Obsidian #146 | Agent 08 | 38 ahead / 1 behind main; 24 files | Performance diagnostics, objective/lobby indexing and operational instrumentation. Tests authored, not executed; no measured performance baseline. Queue service remains unintegrated. |
| Obsidian #147 | Agent 05 | 1 ahead / 1 behind main; 1 file | Five-map objective parity and runtime gameplay contract. Explicitly a handoff proposal, not canon amendment or test authorization. |
| Afterlife #92 | Agent 08 QA | CLOSED UNMERGED; 7 ahead / 54 behind current PR #69; 6 files | Earlier OD-070 focused test/document changes; closed 11:03 UTC and superseded by newer PR #94 test update. Branch preserved in inventory. |
| Afterlife #93 | Agent 08 QA | 1 ahead / 30 behind current PR #69; 32 files | Vendored Apache-2.0 Lune compatibility runner; 84 tests, 44 passed, 38 failed, 2 blocked. More tests execute, but full gate remains NO-GO. |
| Afterlife #94 | Agent 08 QA | 5 ahead / 26 behind current PR #69; 5 files | Adds explicit OD-070 two-player party result validation; latest run 52281388900: 39/83 passed, 26 failed, 18 blocked. Rebase and rerun. |

The Agent 02 PR #141 register records 72 approved decisions and zero known rejected decisions. Agent 01's Research/108 file in PR #142 still says OD-070 is unsupported, but its latest content is timestamped 10:43 and predates the later PR #69 source reconciliation and PR #141. Treat the stale audit paragraph as a documentation update task, not a current policy veto.

### Agent 08 performance branch lineage

- Earlier unlinked branch agent-8/canonical-performance-implementation: 42 ahead / 7 behind main, 24 files.
- Current PR #146 branch agent-8/canonical-performance-implementation-v2: 38 ahead / 1 behind main, 24 files.
- Compared with the earlier branch, v2 is 44 ahead / 42 behind with 27 changed files (8 added, 19 modified). This is not a simple fast-forward.
- Afterlife's unlinked agent-8/performance-baseline-objective-index branch is 21 ahead / 0 behind main, 8 files. Its PerformanceDiagnostics, ObjectiveService, LobbyService and PerformanceBaseline blob SHAs differ from the vault Agent 08 versions. The performance code is not synchronized across repositories.

Agent 08's PerformanceDiagnostics is disabled by default and bounded. The canonical handoff explicitly says no server frame time, client FPS, memory, clone duration, network throughput, DataStore latency or live concurrency target has been measured. The v2 branch also contains a 767-line MatchmakingQueueService, but WaitingRoomBootstrap does not require, construct or start it; it constructs MatchCoordinator and passes that directly to WaitingRoomServer. The branch does not include MatchmakingQueueRepository, MatchmakingAllocator or CompositeMatchTransfer. Treat the queue service as unintegrated until its full dependency graph is supplied and wired.

### Unlinked QA tooling branch

The Afterlife branch agent01/qa-tooling-on-current-runtime-integration-2026-12-28 is an unlinked earlier QA/runtime snapshot: 798 ahead / 11 behind main, 233 changed files, and 92 commits behind the current Agent 01 PR #69 head. It contains the Luau/QA workflows, test runner and runtime research that are now present in the current Agent 01 branch. It is not a separate current integration target. The PR #78 QA branch is also stale against the current Agent 01 head; its failed Lune artifact remains valid evidence for that branch snapshot, not a pass/fail result for the current head.

### Historical map branch family

The Afterlife repository has multiple unlinked Agent 03 map branches:
- agent3/interaction-manifest-resolver-20261228 — 618 ahead / 11 behind main, 183 changed files.
- agent3/interaction-resolver-current-20261228 — 679 ahead / 11 behind main, 185 changed files.
- agent3/manifest-compiler-catalog-integration-20261228 — 625 ahead / 11 behind main, 183 changed files.
- agent3/map-content-runtime-integration-20261228 — current PR #79 head; 31 changed files, but 140 ahead / 210 behind current Agent 01 head.
- codex/rs-map-manifest-identity-parity — 273 ahead / 11 behind main, 62 changed files.
- codex/rs-three-map-manifest-authoring — 270 ahead / 11 behind main, 61 changed files.
- implementation/five-map-runtime-registration — 118 ahead / 11 behind main, 23 changed files.
- implementation/five-map-greybox-authoring — 222 ahead / 11 behind main, 51 changed files.
- agent06/five-map-visual-safety-2026-12-28 — 557 ahead / 11 behind main, 145 changed files; 214 ahead / 468 behind PR #79, 67 changed files. It contains a separate visual-safety validation contract and content-deficiency reports, not physical map assets or Studio validation.

These are separate branch tips, not a single linear history. Pairwise comparisons show the current PR #79 branch is a later map-content tranche relative to the manifest/compiler branches, but it has diverged from the current Agent 01 base. Preserve all branches and reuse only after file-level provenance comparison.

### Historical matchmaking branch family

- codex/rs-durable-matchmaking-queue-v1 through v5 are distinct successive tips, not identical aliases.
- The current Agent 01 queue repository and worker are expanded from the older v5 shape: current repository 1,033 lines versus v5 844; current worker 381 lines versus v5 306. Their current branches are heavily diverged, so do not overwrite the current versions with v5.
- codex/rs-matchmaking-matchplace-implementation and its v2, v3 and v4 aliases in Afterlife all point to the exact same commit SHA 95da12c5585d7e731df794c2332150756fac4478. They are duplicate branch refs, not four independent implementations. Preserve until an authorized branch archival pass.
- The corresponding vault v1–v4 branches have distinct commit SHAs and must not be treated as identical merely because their names are similar.

### Historical vault cleanup and reorganization branches

The vault contains older unlinked cleanup and canonicalization branches. Their histories are substantially behind current main and must not be replayed blindly:

- cleanup/redundancy-and-legacy-prune-2026-12-27: 6 ahead / 712 behind, 4 changed files, one deletion.
- cleanup/redundancy-and-legacy-prune-2026-12-27-v2: 7 ahead / 702 behind, 5 changed files, one deletion.
- cleanup/redundancy-and-legacy-prune-2026-12-27-v3: 12 ahead / 698 behind, 9 changed files, one deletion.
- codex/full-vault-document-reorganization-2026-12-26: 2 ahead / 1,884 behind, 86 changed files, 61 deletions, 7 additions and 18 modifications.
- codex/full-vault-domain-canonicalization-2026-12-26: 1 ahead / 1,883 behind, 9 modified files.
- codex/whole-vault-link-repair-2026-12-26: 1 ahead / 1,877 behind, 25 modified files.
- audit/wave-135-ledger-coverage-2026-12-27 and audit/wave-137-ledger-coverage variants are 240–264 commits behind current main and update dated inventory/disposition ledgers.

The full-vault reorganization branch deletes 61 historical Lua/Luau copies across Audio, Code/Audio, Code/Client/UI and Design/Client/Implementation, while adding legacy source documents. This is historical reorganization work, not a current cleanup candidate. Current main already has a canonical Source Code folder and a separate prototype archive. Do not reapply those deletions or merge this branch onto current main. The smaller cleanup branches remove an underscore-named compatibility path and alter navigation/work-order documents; their changes should be evaluated individually, not as a bulk prune.

## 5. Matchmaking architecture comparison

### 5.1 Latest owner-approved behavior

OD-065 through OD-070 govern current matchmaking behavior. OD-070 is recorded as owner-approved in Agent 02 PR #141 and implemented on the current Agent 01 PR #69 source branch. Main-register synchronization remains pending.

- Parties of 2 or 3 remain atomic groups; any member may be selected as the single Threat Controller during initial formation, and the other members remain Survivors in the same MatchId.
- Solo participants remain eligible for the single Threat role or Survivor role through server-side RoleService.
- The standard roster remains exactly one human Threat Controller and 1–11 Survivors, with 2–12 total participants.
- OD-067 party atomicity remains; OD-070 supersedes only the initial Survivor-only party-role restriction.
- Active public backfill remains Survivor-only and requires explicit server-owned BackfillOpen, an existing sole Threat Controller and available capacity.
- No player role choice, ticket, client preference or opt-in/out is accepted.
- Compatible Forming matches are filled before creating new matches.
- No party splitting or silent role reassignment is permitted.
- OD-068 post-match continuation remains opt-in and uses fresh MatchIds and fresh role assignment.

### 5.2 Afterlife PR #69 queue and OD-070 implementation

Current Agent 01 PR #69 head: 68e6f9f6c75071b91ca282c3a8e47ba144ac9af4.

The queue architecture uses separate components:
- MatchmakingQueueRepository — durable global ledger;
- MatchmakingQueueWorker — single-writer reservation and fill orchestration;
- MatchmakingQueueMessagingAdapter — source-server lock/unlock transport;
- MatchmakingQueueAdmissionService — queue admission and cancellation;
- MatchmakingPolicy — group validation, Forming-match selection and roster construction.

The current PR #69 source now implements OD-070 across the cross-layer role and continuity path:
- MatchmakingPolicy normalizes complete parties, including legacy SurvivorOnly queue tickets, to ControllerOrSurvivor for initial formation.
- PartyService emits controller-eligible metadata while preserving GroupId, generation, revision and complete party membership.
- MatchService validates group identity and normalizes legacy party metadata before final roster role eligibility.
- RoleService selects exactly one Threat from the authoritative final roster using persistent role-history/fairness logic.
- ResultValidator preserves exact PartyGroups and roster identity while allowing one Threat member inside an intact party.
- PartyContinuityPolicy permits a complete returned party to continue regardless of whether a member was the prior Threat or Survivor; all member identities and completed return obligations remain required.

The dedicated reconciliation document is Design/OD-070-PartyRoleEligibilityReconciliation.md. It explicitly preserves the Survivor-only active-backfill gate and does not introduce client role choice.

The remaining critical queue blocker is dispatch consumption. MatchmakingQueueAdmissionService defaults DispatchConsumerReady to false; WaitingRoom admission fails closed with MatchmakingDispatchConsumerUnavailable. The durable worker/outbox is not an operational queue path until a complete transfer consumer is composed and recovery-tested.

The current PR #69 head is 28 commits ahead of the earlier source head c349b3c5 used by Agent 08's OD-070 QA run. Luau syntax/project validation passed on the current head; its full AFTERLIFE QA workflow is queued, not completed.

### 5.3 Obsidian PR #118–#126 alternative queue stack

Stack:
- PR #118 — PartyService queue and composite-transfer contracts.
- PR #119 — durable FormingMatch index and append transactions.
- PR #121 — PartyService group-scoped composite transfer.
- PR #123 — FormingMatch cancellation and allocator foundations.
- PR #125 — PartyService group queue worker.
- PR #126 — WaitingRoom queue wiring.

Relevant links:
- https://github.com/enginejank-arch/obsidian-afterlife/pull/118
- https://github.com/enginejank-arch/obsidian-afterlife/pull/119
- https://github.com/enginejank-arch/obsidian-afterlife/pull/121
- https://github.com/enginejank-arch/obsidian-afterlife/pull/123
- https://github.com/enginejank-arch/obsidian-afterlife/pull/125
- https://github.com/enginejank-arch/obsidian-afterlife/pull/126

The PR #125 head contains a 1,429-line MatchmakingQueueRepository, 696-line MatchmakingQueueService, 263-line MatchmakingAllocator and 502-line CompositeMatchTransfer. It adds a FormingMatch index and group-scoped composite transfer. PR #126 wires MatchmakingQueueService into WaitingRoomBootstrap, starts it, and passes it to WaitingRoomServer; this is a more complete lobby composition than the Agent 01 queue admission path currently has. PR #126 is 145 commits ahead / 153 behind main with 60 changed files, is based on PR #125, and has no workflow runs returned for its current head.

The PR #125 MatchmakingPolicy and RoleService implement OD-070 party Threat eligibility. However, the stack uses CompositeMatchTransfer Version 2 and separate ReadMatch/UpdateMatch operations with PartyGroups persistence. That Phase B transfer schema is not established by the current canonical Phase A transfer contract. The PR #125 branch also does not contain ResultValidator or PartyContinuityPolicy; those responsibilities currently exist in the Agent 01 source branch.

**Integration treatment:** blocked pending the Phase B transfer-schema decision and reconciliation with the current Agent 01 results/continuity path. The FormingMatch index, allocator and queue orchestration may contain reusable work, but this is not a drop-in replacement for the Phase A queue worker/admission/repository architecture.

### 5.4 Matchmaking recommendation

Treat the OD-070 role policy as owner-approved, but do not treat the Phase B CompositeMatchTransfer V2 schema as approved by implication. Agent 01 should retain one queue architecture and complete the Phase A dispatch consumer, unless the owner explicitly approves the Phase B migration. Do not run both queue services in parallel.

The Obsidian PR #125 FormingMatch index and allocator are candidates for reuse only after their state schema, lease fencing, reservation transitions, outbox, cancellation and recovery semantics are reconciled with the selected queue. Preserve the Agent 01 OD-070 ResultValidator and PartyContinuityPolicy behavior or port equivalent coverage into the selected implementation. Rebase PR #92's OD-070 test updates onto the current PR #69 head and rerun the full suite before claiming current verification.

## 6. Map and controller integration conflicts

### 6.1 Canonical target vocabulary

The current Obsidian MapLoader API contract defines:
- EmbodiedHunter for Warden, Bellman and Breaker.
- EnvironmentController for Tempest and Wildfire.

The current canonical main RoleService maps ForgottenValley to DisasterController and HollowForest to Warden. The five-map registry must preserve the distinction between:
- broad role: Threat;
- controller role/type: DisasterController for both disaster maps;
- threat archetype: TEMPEST or WILDFIRE;
- controller mode: EnvironmentController.

### 6.2 Conflicting source implementations

Obsidian PR #127's MapCatalog:
- uses ThreatRole=DisasterController for both disaster maps;
- uses ControllerMode=EnvironmentalSystem, which differs from the current MapLoader API contract's EnvironmentController.

Afterlife PR #79's MapCatalog:
- uses ControllerMode=EnvironmentController;
- uses ThreatRole=Tempest and ThreatRole=Wildfire for disaster maps, which differs from the current canonical RoleService's DisasterController mapping.

These are two competing interpretations. Do not merge either catalog without reconciling both fields. The likely safe contract shape is one shared DisasterController role plus a separate ThreatArchetypeId for Tempest/Wildfire, with EnvironmentController as the mode name; Agent 04 should confirm the exact architecture before source integration.

### 6.3 Manifest authority mismatch

The canonical vault main contains five design-only manifests under:
Games/Project 001 - Ruined Season/Design/Maps/Manifests/

All five have RuntimeReady=false and unresolved version, tuning, asset and content values.

Afterlife PR #79 adds a separate root-level Design/Maps manifest set with a different schema and substantially different contents. The external files are roughly 313–326 lines each, while the canonical vault files are roughly 177–209 lines each. They must not be treated as synchronized copies.

The vault's MapManifestCompiler API contract remains Proposed / owner approval pending and states design-only. PR #79 contains a partial compiler implementation in the derived repository. This is an authority mismatch: implementation exists outside the canonical source while the canonical contract and source remain unpromoted.

**Required action:** Agent 03 and Agent 04 must establish one canonical manifest schema and a deterministic YAML-to-Lua projection/parity check. Do not silently replace the vault manifests with the derived repository versions.

### 6.4 Physical map readiness

The five map entries are not production-ready. The repositories do not contain physical Roblox map model packages. The PR #79 Studio scripts are authoring tools, not evidence that greyboxes were generated or inspected.

No map can be represented as playable because a MapCatalog entry, manifest, lobby card or greybox generator exists.

## 7. MatchPlace, results, rewards and return lifecycle

The default-branch MatchPlaceBootstrap constructs transfer repository/backend, player data, arrival, profile session and monetization services. It does not construct the complete gameplay runtime.

The Agent 01 branch contains:
- MatchPlaceStartupCoordinator;
- MatchRuntimeService;
- GameplayRuntimeFactory;
- GameplayRuntimeService;
- a structural MatchPlaceReadinessGate.

The bootstrap currently leaves core MatchService, MatchRuntimeService, MatchSnapshotPublisher, MatchResultsService, RewardService, ReturnToHubCoordinator and GameplayRuntimeService unconstructed. StartupCoordinator requires them and blocks startup.

The Agent 01 conflict register records:
- C1: Phase A transfer attempt identity exists, but durable MapVersion, MapVersionBundle and RosterRevision are absent. The exact Phase B transfer tuple remains unresolved; the factory fails closed.
- C2: source-template versus active-clone ownership required reconciliation for ResourceSpawns and ProtectedVolumes.
- C3: interaction manifests must resolve stable authored markers to actual server-owned instances; client-provided world instances are not accepted.
- C4: combat revive-validator function/object shape mismatch needs a composition adapter and Agent 02 confirmation.
- C5: MatchOutcomeCoordinator exists but is not yet the canonical MatchService outcome authority.
- C6: MatchPlaceBootstrap does not yet construct and wire the complete runtime graph.

The current Agent 01 GameplayRuntimeFactory is designed to own the auxiliary Inventory, Resource, Crafting, Shelter and TrustedInteraction graph. MatchService.InitializeMatch owns the core role, combat, Survivor, Threat, objective, hazard, controller and outcome initialization. Avoid constructing duplicate core services in the factory.

The result/reward/return modules are present across stacked branches, but module presence and registered tests do not prove runtime composition or durable end-to-end behavior.

## 8. CI and verification evidence

| Branch / PR | Evidence observed | Result |
|---|---|---|
| Afterlife PR #69 current head 1515dace | Luau syntax/project validation and AFTERLIFE QA workflows | In progress; no completed current-head result |
| Afterlife PR #66 current head | Luau syntax and project validation | Pass |
| Afterlife PR #71 current head | Luau compile checks | Pass |
| Afterlife PR #74 | Luau compile check | Pass |
| Afterlife PR #75 | Luau compile checks | Pass |
| Afterlife PR #78 | Earlier Lune run 52277087585: 35/79 passed, 22 failed, 22 blocked | Fail; stale branch |
| Afterlife PR #92 / Agent 08 run 185 | 37/82 passed, 24 failed, 21 blocked; three OD-070-focused test updates passed | Fail; source head c349b3c, 54 commits behind current PR #69 |
| Afterlife PR #93 / compatibility runner | Run 52280745405: 44/84 passed, 38 failed, 2 blocked | Fail; expanded emulation coverage, still NO-GO |
| Afterlife PR #94 / OD-070 1v1 | Run 52281388900: 39/83 passed, 26 failed, 18 blocked | Fail; explicit 1v1 result case included; source branch 26 commits behind current PR #69 |
| Obsidian PR #141 | Documentation-only owner-decision synchronization | No code CI applicable |
| Obsidian PR #144 | Studio authoring/validation scripts and docs | No CI or Studio execution evidence |
| Obsidian PR #146 | Performance instrumentation and queue-service changes | No workflow runs returned |
| Obsidian PR #147 | Design/contract handoff document | No code CI applicable |

### QA failure and harness analysis

Run 52280745405 uses the vendored lune-test 0.3.2 compatibility runner pinned to upstream commit 044b7da9c1b28f9b8a8d59d1b1e7c2f98a6f5c11, with Apache-2.0 license and upstream provenance included. It adds fake BindableEvent, ValueBase/StringValue/IntValue/BoolValue/ObjectValue, Humanoid, ParticleEmitter, Sound, PointLight and TeleportOptions behavior, plus bounded scheduler draining. It reduces blocked tests to two, but exposes 38 failures: 20 assertion/contract, 16 runtime and 2 immutability. The remaining blocked tests are MapLoaderFiveMapTemplateContractTest and ProximityPromptMovementSecurityTest. This is improved emulation coverage, not Roblox runtime fidelity.

Run 52281388900 on PR #94 reports 39 passed, 26 failed and 18 blocked. Its blocked tests remain emulator limitations; the explicit 1v1 result validation test is included and passed. MatchmakingPolicyTest, PartyContinuityPolicyTest and ResultBuilderValidatorTest passed in both runs 52280745405 and 52281388900. Run 52281032737 on the same test family reported 39 passed, 27 failed and 17 blocked; it is an earlier run. Run 52279809811 on PR #92 reported 37 passed, 24 failed and 21 blocked; it is older still.

The latest completed QA evidence is not current-head evidence. PR #93 is 30 commits behind current PR #69, PR #94 is 26 behind, and PR #92 is 54 behind. The current PR #69 full QA workflow is in progress. Do not combine counts from different harness versions as if they were one comparable test run.

No Roblox Studio, live DataStore, TeleportService, MessagingService, multiplayer, physical map, publish or deployment verification is claimed.

## 9. Integration classification

| PR / branch | Classification | Reason |
|---|---|---|
| Afterlife #69 Agent 01 runtime | READY WITH CONDITIONS | Current source implements OD-070 across matchmaking/results/continuity; Luau and project validation pass; full QA queued; dispatch consumer and complete MatchPlace composition remain blocked |
| Afterlife #66 Agent 02 Threat/runtime | BLOCKED | Compile passes, but branch is 460 ahead / 559 behind current PR #69; outcome/disconnect integration remains unresolved |
| Afterlife #71 Agent 04 client | READY WITH CONDITIONS | Compile passes; 151 ahead / 520 behind current PR #69; not composed into current runtime |
| Afterlife #78 Agent 05 QA | BLOCKED / STALE | Lune gate fails and branch is 137 commits behind current PR #69 |
| Afterlife #79 Agent 03 maps | CONFLICTED | 123 ahead / 213 behind current PR #69; non-mergeable; controller role/mode mismatch and manifest divergence |
| Afterlife #74/#75 Agent 06 security | READY WITH CONDITIONS | Compile checks pass; stacked dependencies require rebase/review |
| Afterlife #80 Agent 07 transfer | UNKNOWN | No current-head checks returned; transfer tuple remains unresolved |
| Afterlife #81 Agent 06 composition security | UNKNOWN / STALE | No current-head checks returned; 32 ahead / 152 behind current PR #69 |
| Afterlife #92 Agent 08 OD-070 QA | CLOSED / SUPERSEDED | Closed unmerged; earlier OD-070 tests; PR #94 is the newer 1v1 test branch |
| Afterlife #93 Agent 08 Lune compatibility | EXPERIMENTAL / BLOCKED | Vendored Apache-2.0 Lune harness; 44/84 passed, 38 failed, 2 blocked; 30 behind current PR #69 |
| Afterlife #94 Agent 08 OD-070 1v1 | READY WITH CONDITIONS / STALE | 1v1 result test included; 39/83 passed, 26 failed, 18 blocked; 26 behind current PR #69 |
| Obsidian #141 Agent 02 canon reconstruction | READY WITH CONDITIONS | OD-070–OD-072 recorded owner-approved; 12 ahead / 1 behind main; canonical main sync pending |
| Obsidian #142 Agent 01 audit | READY WITH CONDITIONS / STALE | 8 ahead / 0 behind main, but Research/108 still contains the pre-PR141 OD-070 status |
| Obsidian #144 Agent 06 visual assets | EXPERIMENTAL / READY WITH CONDITIONS | Studio authoring scripts and validation contract exist; no committed production model package or Studio execution evidence |
| Obsidian #145 Agent 03 repository audit | READY WITH CONDITIONS | Draft audit artifacts; 36 ahead / 1 behind main |
| Obsidian #146 Agent 08 performance | EXPERIMENTAL / BLOCKED | No measured runtime performance evidence; queue service not constructed or started |
| Obsidian #147 Agent 05 objective parity | EXPERIMENTAL | Handoff proposal, not an approved canon amendment or test authorization |
| Obsidian #125/#126 queue stack | BLOCKED | Phase B CompositeMatchTransfer V2 schema remains an owner/architecture gate; integration with current result/continuity path is incomplete |
| Obsidian #127 five-map foundation | CONFLICTED | Stale branch; EnvironmentalSystem mode differs from canonical contract |
| Obsidian #130 Agent 03 content log | READY WITH CONDITIONS | Documentation evidence useful; base is behind current main and requires rebase |
| Obsidian #90–#93 policy branches | ARCHIVAL / REFERENCE | Their approved OD-065–OD-069 requirements are now in canonical main; source branches remain unmerged |
| Obsidian #132 OD-071 protocol | READY WITH CONDITIONS / PENDING SYNC | OD-071 is included in PR #141; protocol details still require controlled canonical synchronization |

Classification does not authorize a merge.

## 10. Dependency and conflict map

### Matchmaking dependency chain

PartyService and LobbyService
→ queue admission and party revision snapshot
→ durable queue repository
→ worker lease and reservation
→ source-group lock acknowledgements
→ FormingMatch fill / whole-group allocation
→ immutable roster and RoleService assignment
→ durable transfer preparation
→ dispatch consumer
→ MatchPlace arrival verification
→ complete roster/profile readiness
→ MatchRuntimeService and gameplay initialization.

Current blocking boundary: dispatch consumer and complete transfer/runtime integration. Do not activate queue admission before the dispatch consumer is ready.

### MatchPlace dependency chain

MatchRecordRepository / MatchBackend
→ MatchArrivalService
→ profile session readiness
→ complete roster event
→ MatchService.InitializeMatch
→ core gameplay services and map context
→ GameplayRuntimeFactory auxiliary services
→ client-safe snapshot publication
→ results and reward finalization
→ per-player return obligations
→ return arrival and opt-in continuation.

Current blocking boundaries: missing durable Phase B map/roster identity, missing complete bootstrap composition, missing outcome authority integration, map content readiness and QA execution.

### Map dependency chain

Approved map portfolio and canonical map manifests
→ MapCatalog identity/role/mode registry
→ manifest projection/compiler and parity check
→ MapLoader template and marker validation
→ map-specific objective/resource/shelter/hazard/interaction services
→ MatchService initialization barrier
→ Studio physical validation
→ production readiness approval.

Current blocking boundaries: controller naming conflict, canonical manifest schema parity, unresolved values/assets, no physical map models and no Studio verification.

## 11. Recommended coordinated actions

1. **Agent 02 + Agent 01:** synchronize approved OD-070, OD-071 and OD-072 into the canonical main decision register and current specification indexes. Update the stale 10:43 OD-070 status in Agent 01 Research/108.
2. **Project Owner + Agent 01 + Agent 03:** resolve the source-authority direction. Existing vault governance says the vault is canonical executable source; the current Agent 03 activation describes Afterlife as the game-development repository. Define the authoritative source and one-way synchronization direction before copying or overwriting source.
3. **Agent 01:** designate the current integration base and publish its exact SHA. PR #69 is the active runtime source branch; PR #79, #78, #81 and #92 are stale against it. Rebase or port only after conflict review.
4. **Agent 01:** finish the durable queue dispatch consumer and recovery path. Keep admission fail-closed until a real consumer is composed and recovery-tested.
5. **Agent 01 + Agent 04:** select one queue architecture. Retain the current Phase A transfer contract unless the owner explicitly approves the Phase B CompositeMatchTransfer V2 schema. Do not run both queue services in parallel.
6. **Agent 04:** settle the canonical ControllerMode and ThreatRole/ThreatArchetypeId projection. Reconcile MapLoader API contract, MapCatalog, RoleService and the five-map manifests.
7. **Agent 01 + Agent 03:** establish one canonical map-manifest schema and deterministic projection/parity process. Do not maintain divergent root-level manifest copies in Afterlife.
8. **Agent 01 + Agent 02:** complete the durable transfer identity boundary and MatchOutcomeCoordinator integration without inventing Phase B schema or outcome policy.
9. **Agent 02:** close the disconnect Pending/replay path and preserve OD-070 party role continuity across result validation and requeue.
10. **Agent 05 + Agent 06:** complete five-map objective parity, authored map templates, landmark/Threat presentation prototypes and the Studio verification path. Treat PR #144 scripts as authoring tools, not delivered production assets.
11. **Agent 05 + Agent 08:** triage run 52280745405's 38 failures and two remaining emulator blocks, plus PR #94 run 52281388900's 26 failures and 18 blocks. Rebase the current OD-070 1v1 tests and the Apache-2.0 compatibility runner onto current PR #69, then rerun the full suite. Current PR #69 QA is in progress.
12. **Agent 08:** gather real performance baselines before performance claims; reconcile PR #146 queue dependencies and preserve the branch lineage, CI evidence and superseded implementation lessons.

## 12. Preservation requirements

- Preserve all 107 Afterlife branches and 178 vault branches until history and unique functionality are reviewed.
- Preserve every open PR and its branch ancestry.
- Do not force-push, delete, close or merge any branch as part of this audit.
- Preserve legacy DataStore names, keys and schemas.
- Keep design-only map manifests, Studio authoring scripts and prototypes visibly non-production.
- Preserve the nested 357-file vault corpus pending a separate provenance audit.
- Keep failed QA evidence and CI logs; do not replace failed evidence with source-presence claims.
- Preserve the current Agent 01 OD-070 source branch and the Agent 08 OD-070 test branch until the decision register and source-authority direction are synchronized.

## 13. Verification and remaining uncertainties

Verified through live GitHub repository metadata, recursive trees, branch inventories, PR metadata, PR file lists, selected source-file reads, compare-commit results and CI check-run metadata.

Not performed:
- No code changes in either game source repository.
- No merge, close, delete, branch rewrite or force-push.
- No automated test execution from this audit.
- No Luau/Studio execution outside the existing GitHub Actions evidence.
- No live service or multiplayer testing.
- No physical map inspection.

Remaining uncertainties:
- 42 Afterlife and 136 vault branches (including each main branch) have no open PR head; the 287-row tip-SHA/PR mapping is recorded in the branch inventory, but every unlinked branch still requires last-commit and unique-contribution review before archival classification.
- Agent 02's PR #141 is 12 commits ahead / 1 behind main and records OD-070–OD-072 owner-approved; canonical main synchronization remains pending.
- Agent 01's PR #142 still contains the older 10:43 audit paragraph that says OD-070 is unsupported; it needs an update to reflect PR #141 and current PR #69 source reconciliation.
- Current PR #69 head 1515dace has OD-070 source implementation; Luau/project validation and full QA are in progress. Latest completed runs are stale: PR #93's new harness run 52280745405 (44/84 pass, 38 fail, 2 blocked; 30 commits behind current PR #69) and PR #94 run 52281388900 (39/83 pass, 26 fail, 18 blocked; 26 commits behind).
- PR #92 was closed unmerged and its branch remains preserved; PR #94 is the newer 1v1 test branch but remains 26 commits behind. No completed QA result is current to PR #69 head.
- The source-authority direction between Afterlife and the Obsidian vault remains unresolved; canonical vault main still has the older source tree.
- The nested vault corpus's intended role and provenance are not yet established.
- Exact Phase B transfer schema remains outside Agent 03's authority.
- The five-map Studio authoring scripts and objective parity proposal do not establish physical production maps or runtime readiness.
- The full historical PR/commit lineage for all branches is not yet fully enumerated.

## 14. Agent 03 disposition

The highest-risk integration issue is not a lack of code. It is competing implementations and divergent histories across two repositories with a strict canonical-source boundary.

Agent 03 recommends preserving the existing work, choosing one integration base, resolving the source-authority direction, synchronizing approved decisions, reconciling policy and API ownership, and establishing a deterministic source export in the owner-approved direction.

No one-time discretionary override has been used.
