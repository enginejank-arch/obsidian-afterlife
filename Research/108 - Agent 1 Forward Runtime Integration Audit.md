# 108 — Agent 1 Forward Runtime Integration: Live PR Graph, Conflicts and Execution Boundary

**Date:** 2026-12-28  
**Status:** Read-only GitHub reconnaissance and cross-repository reconciliation record. This is not a runtime readiness approval or test report.  
**Implementation repository:** `enginejank-arch/Afterlife`  
**Vault snapshot inspected:** `8a8403e74d16cc1bf4bac11dad6d96879488c9a2`

## Authority and entrypoint inspection

The requested files `00_CODEX_ENTRYPOINT.md`, `02_LIVE_REPOSITORY_STATE.md`, and `03_IMPLEMENTATION_ROADMAP.md` were not found at the vault repository root or under the `obsidian-afterlife/` subfolder at the inspected commit. Do not invent them or infer an inspection sequence from their names. The available current navigation/authority path used for this pass was:

- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]]
- [[Architecture/Ruined Season Cross-Repository Current State and V1 Design Handoff]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Research/101 - OD-069 Existing Forming Match Fill Roblox Cross-Reference]]
- [[Architecture/MatchPlace Composition and Lifecycle Design]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]

The implementation repository `main` was refreshed at `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`. The Obsidian repository's inspected latest commit is `8a8403e74d16cc1bf4bac11dad6d96879488c9a2`.

## Current owner decision authority

The current canonical register states OD-001 through OD-069 are approved: 69 approved, zero pending, zero rejected. OD-069 was approved with modification on 27 December 2026.

Binding forward integration rules:

- Social Waiting Room capacity 1–24; standard match capacity 2–12.
- Exactly one human Threat Controller and 1–11 Survivors.
- Target 12 within approximately 30 seconds; launch immediately at 12; at expiry launch a valid roster of at least 2.
- Whole groups remain intact. OD-067 premade parties of 2–3 are Survivor-only; solos are ControllerOrSurvivor candidates.
- Compatible existing Forming matches are considered before new-match creation.
- RoleService alone assigns roles; no client role-choice, role-ticket, preference or opt-in/opt-out.
- OD-068 post-match continuation is separately consented and uses fresh MatchIds/roles.

### OD-070 discrepancy

Afterlife PR #32 claims OD-070 allows a party member to become Threat. The canonical owner register inspected here ends at OD-069, and OD-067 explicitly makes premade parties Survivor-only. Afterlife PR #56 independently records the same discrepancy and preserves OD-067. Treat the PR #32 claim as unsupported unless a later canonical owner decision is actually added to the vault.

## Current source implementation graph

### Queue and transfer stack

- PR #10: durable Q_GLOBAL queue foundation; head `6f631d3f7e237c0cd708a228ef3ba51d862580fc`.
- PR #15: party-scoped queue admission; head `32033b0b318d4dc09e9501929f74ed13479e33fa`.
- PR #56: OD-069 Forming-match fill worker, durable queue lifecycle, source JobId MessagingService adapter, Phase A MatchRecordRepository and per-player transfer attempt/LaunchUnknown safeguards; head `cdfa90de93f3c36d15178ba38322b97917b91886`.

PR #56 still leaves dispatch outbox consumption and composite MatchId / subset-roster transfer incomplete. It records OD-003 Phase B as an explicit migration/evaluation gate. Do not create a second transfer schema or bypass Phase A validation.

### MatchPlace stack A

PR #17 → #24 → #25 → #26 → #27–#35.

- #24 normalizes `Pillar=Monster|Disaster`, `SurvivalPillar=MonsterSurvival|DisasterSurvival`, `ControllerMode=EmbodiedHunter|EnvironmentController`, and 11 distinct Survivor spawn markers.
- #26 ports durable results/reward/return/requeue services but still reports missing policies, store provider and gameplay modules.
- #35 integrates production MapManifestCatalog/Compiler into MapLoader. All five maps remain DesignOnly / RuntimeReady=false.
- #35 has a map-content interface finding: compiler spawn candidate IDs enumerate 11 markers while copied catalog entries expose two. The template root also differs between `AfterlifeMaps` and `RuinedSeasonMaps`. Reconcile IDs and folder contract with Agent 3; do not invent coordinates or mark maps ready.

### MatchPlace stack B

PR #46 → #50 → #51 and #59.

- #50 is a composition contract, not runtime code.
- #51 and #59 are sibling changes to MatchRuntimeService; #59 ports bounded retry/departure fixes but needs path-level reconciliation with #51.
- #59 adds ObjectiveInteractionAdapter hardening, GameplayCatalog and MapResourceDefinitionCompiler, but does not compose the full MatchPlace service graph.

### Gameplay transaction stack

PR #54 → #57 → #58 → #60 → #61.

- #59 and #58 have incompatible ResourceService contracts.
- #54 and #59 overlap ObjectiveInteractionAdapter.
- #59 and #60 disagree on RecipeManifest fields and MapVersion string/integer representation.
- #59 and #61 disagree on BuildableManifest requirements, including StructureTemplateId, roles/phases/maps/regions, caps and placement geometry.
- No implicit coercion, duplicate service, fabricated catalog value or numeric tuning is acceptable.

## Conflict record

| Conflict | PRs / files | Downstream | Required action |
|---|---|---|---|
| Bootstrap / transfer persistence | #56 vs #17/#26; MatchPlaceBootstrap, MatchBackend, MatchRecordRepository | MatchArrivalService, MatchRuntimeService, MatchCoordinator | Keep one Phase A single-writer repository and exact per-player attempt identity; verify before porting. |
| Composition and readiness | #17/#50/#59 vs #26/#35; MatchPlaceBootstrap, MatchPlaceReadinessGate, MapLoader | All match services | One composition root; separate structural, config, adapter, map and runtime readiness. |
| Results/rewards/return | #18/#19/#26 vs #46 | MatchService, results repository/service, PlayerDataService, return services | One aggregate and one lifecycle after exact diff review. |
| Runtime admission races | #51 vs #59 | MatchRuntimeService, MatchStartRetryScheduler | One implementation with merged departure/race/retry tests. |
| Map identity/compiler | #14/#24/#33/#34/#35 vs #59 base | MapCatalog, MapLoader, manifests | One five-map contract and production compiler; reconcile marker IDs/template root. |
| Objective trust | #54 vs #59 | ObjectiveInteractionAdapter | One server-authoritative validator/router. |
| Resource schema | #58 vs #59 | ResourceService, MapResourceDefinitionCompiler | Canonical node definition, constructor and snapshot/event API. |
| Crafting schema | #59 vs #60 | GameplayCatalog, CraftingService, RecipeManifest | Resolve exact fields and MapVersion type with owner. |
| Shelter schema | #59 vs #61 | GameplayCatalog compiler, ShelterService, BuildableManifest | Resolve full placement schema with owner; no guessed world geometry. |
| Party eligibility | #32 vs OD-067/#56 | PartyService, MatchmakingPolicy, RoleService | OD-067 Survivor-only party rule remains binding. |

## PR review and test evidence

The sampled PRs #15, #17, #24, #26, #32, #35, #46, #50, #51, #56, #59, #60 and #61 are open drafts in the inspected inventory. No submitted reviews or inline review threads were returned for the sampled PRs; comments contain relevant cross-agent ownership warnings.

Commit-status lists for #35, #56, #59 and #61 were empty. Empty status is not a pass. The PR descriptions state tests are authored/registered but not executed. No Luau analysis, TestEZ, Roblox Studio, live DataStore/MessagingService/TeleportService, multiplayer, publish or deployment verification is established.

## Reconciliation order

1. Preserve every active branch/PR; do not merge by recency or `mergeable=true`.
2. Verify and port #56 Phase A transfer repository and attempt safeguards against MatchBackend and MatchArrivalService.
3. Reconcile MapCatalog/MapLoader/MapManifestCompiler and all five map interfaces with Agent 3; keep maps fail-closed.
4. Reconcile #51/#59 MatchRuntimeService and tests.
5. Reconcile #54/#58/#60/#61 gameplay contracts with their owners.
6. Reconcile #26/#46 result/reward/return ownership and profile lease lifetime.
7. Construct MatchPlaceBootstrap only after every required module, constructor, adapter, config and policy is present and validated. Start event consumers before producers; MatchArrivalService starts only after all consumers subscribe. Reverse-order unwind; ShutdownCoordinator sole BindToClose owner.
8. Do not consume dispatch outboxes until the approved composite transfer migration gate is satisfied.
9. Keep authored, registered, statically validated, executed, Studio-verified and multiplayer-verified evidence separate.
10. Update traceability/release gates only from verified evidence.

## Execution boundary

GitHub repository operations were available. No Codex agent launcher or Roblox Studio MCP action was exposed in this session. Direct Obsidian application access was not exposed; this record is a proposed GitHub vault-repository update, not a claim of direct app sync. No agent swarm, Studio deployment or runtime verification is claimed.


## Follow-up exact ancestry comparisons — 2026-12-28

Additional compare evidence refines the graph above:

- PR #12 (lobby client architecture) is based at `439c7fb2f019e30a091d5f4602d55e4c1e8663e6`; PR #10's current head is `6f631d3f7e237c0cd708a228ef3ba51d862580fc`. GitHub compare reports PR #10 head is 54 commits ahead and 0 behind the PR #12 base. PR #13 is stacked on #12. Therefore #12/#13 are a stale client branch relative to current #10 and need deliberate port/reconciliation, not blind merge. Their shared LobbyService, MapCatalog, MapVoteService, WaitingRoomServer and bootstrap contracts must be checked against party queue actions and server-owned queue state.
- PR #26 head `504b9989f2fdfae0d75d906f788f72eafaa2e1d4` and PR #46 head `ca01ed6e5611f99b9d2a692c209f85b6ac41da91` are **diverged** (162 commits ahead on the compare side and 1 commit behind). The compare reports overlapping changes in MatchPlaceBootstrap, MapLoader, MapManifestCatalog, MatchBackend, MatchPlaceReadinessGate, MatchResultsRepository, MatchResultsService, MatchRuntimeService, MatchService, MultiplayerConfig, PartyService, PlayerDataService, RewardService, RoleService, WaitingRoomBootstrap and test.project.json, alongside substantial unique services/tests. This is a high-risk merge boundary; choose canonical file owners and reconcile exact APIs/test mappings.
- PR #33/#34 form a separate manifest identity/compiler branch (`codex/rs-three-map-manifest-authoring` → #33 → #34), not the same ancestry as #35. PR #35 is based on PR #32 and independently ports the production manifest compiler into the active loader stack. Compare both implementations before selecting one.
- PR #14 is a separate five-map runtime/greybox branch based on main. PR #20, on the #13 lobby branch, records the older `EmbodiedMonster` identifier. Prefer the canonical `EmbodiedHunter` contract established in the later MatchPlace loader reconciliation (#24/#35) only after checking the exact map catalog/manifest consumers.

These comparisons establish ancestry and file overlap, not runtime compatibility or test success.
