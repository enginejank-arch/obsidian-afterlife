# Ruined Season — verified project status

**Canonical baseline inspected:** `enginejank-arch/obsidian-afterlife/main` @ `4708b13408afeca81df7b5400bbcb4c058093a0c`; current main tip `378a8efbd5e32c89534a02089c48b630fc64d221` is a revert-only commit with the same tree.
**Integrated launch gate:** [issue #105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105).
**Evidence level:** GitHub source/PR inspection and structural CI only. No Roblox runtime verification is claimed.

## Current state

- The canonical Obsidian repository contains the source snapshot, architecture, API contracts, five design-only map manifests and owner decision register.
- Source index records WaitingRoom and MatchPlace bootstraps plus service modules. Source presence is not runtime proof.
- `default.project.json` and `match.project.json` exist and map the current source tree. No Rojo build or Studio session was demonstrated in the audit environment.
- Five map manifests exist. All are currently `manifestStatus: design-only` and `runtimeReady: false`; required map/catalog version fields remain TBD. This is correct fail-closed status.
- MatchPlaceBootstrap currently constructs transfer/admission, profile and monetization services, then starts arrival. It does not compose the complete MatchRuntimeService/MatchService/RoleService/MapLoader/ObjectiveService gameplay graph.
- Issue #94 is the OD-065/066 matchmaking umbrella. PR #93 supplies the outer MatchmakingAllocator and composite-transfer V2 foundations; PR #102 supplies PartyService and Q_GLOBAL queue/reservation/outbox primitives. These branches overlap and require coordinated integration.
- Issue #95 remains open: PR #119 supplies Q_GLOBAL FormingMatch create/append/reservation primitives, PR #121 supplies PartyService group-scoped composite transfer through M_<MatchId>, and PR #123 adds cancellation, all-lock readiness and the allocator source module. The remaining blocker is the MatchmakingQueueService worker: allocator/policy orchestration, existing-Forming-first allocation, MessagingService wake-up plus durable polling, source-server lock request/ack, per-group dispatch outbox, LaunchUnknown/restart recovery and WaitingRoomBootstrap wiring. The old PR #93 lobby-wide coordinator must not be used for the new PartyService group flow.
- Issue #96 remains open: canonical MatchPlaceBootstrap does not compose MatchRuntimeService, MatchService, RoleService/RoleHistoryStore, MapLoader or ObjectiveService. Derived Afterlife PRs #17/#24–#31 are subordinate export-target work and do not close the canonical composition gate. Party membership must not prevent a member being selected as Threat.
- Issue #105 is the integrated V1 release gate: five production maps, exact lobby routing, gameplay transactions, results/returns and complete shop. Its latest derived Afterlife stack reports 28/40 MatchPlace structural modules present; 12 remain missing (see below).
- The designated store agent retains ownership of catalog, SKU, pricing, purchase and entitlement implementation.

## Owner decision reconciliation

- OD-001 through OD-068 remain approved; OD-069 remains unapproved.
- The latest explicit owner instruction clarifies that party/group identity is an atomic queue-admission/continuity unit, not a Threat-role exclusion. The canonical decision-register amendment is draft, mergeable-clean PR [#107](https://github.com/enginejank-arch/obsidian-afterlife/pull/107) (OD-070). Until merged, the latest explicit owner instruction still governs implementation; update PartyService/allocator/RoleService contracts together.
- OD-070 preserves whole-group admission and the exact one-Threat/1–11 Survivor match composition. If one party member is Threat, other admitted members are Survivors in the same match.
- Contract reconciliation is being carried in separate stacked PRs: #108 updates party/continuity contracts on #91; #111 updates lobby/MatchPlace/map contracts on #107; #112 updates the five-map portfolio/architecture on #99. All are draft, mergeable-clean children; none is merged.
- The older Obsidian Library notes named "Ruin Season" and dated 26 December are historical context. The current canonical repository identity and latest decision register take precedence. Their knowledge-preservation rule remains applicable: retain original context, provenance, tested status and transferability in Game Development Intelligence.
- Do not implement OD-069 or infer unapproved queue priorities, product data or numeric balance.

## Active implementation inventory

See [IMPLEMENTATION_INVENTORY.md](IMPLEMENTATION_INVENTORY.md) for branch/base/head SHAs, changed-file counts, dependency stacks, mergeability and workstream disposition.

Critical current findings:
- Canonical #90 and #93 are dirty against old base SHAs.
- Canonical #91/#92 are stacked on #90/#91; #92 is OD-069 and unapproved.
- Canonical #93 and #102 are dirty and overlap LobbyPolicy, LobbyService, MatchBackend, MultiplayerConfig, service index and traceability; #93 has allocator/composite V2, while #102 has PartyService/Q_GLOBAL queue primitives. #99 and #102 are also dirty, overlap shared map/matchmaking source and use stale bases. #101 is stacked on #99.
- Canonical #103 is clean against the inspected current main SHA. #104 is clean but stale-base.
- Derived Afterlife PRs #5–#28 are open drafts. Their declared parent stacks must be preserved; #28 is stacked on #27 and wires centralized shutdown ownership.
- Harness PR [#106](https://github.com/enginejank-arch/obsidian-afterlife/pull/106) is clean; GitHub Actions passes the expanded structural workflow: patch hygiene, Python syntax compilation, harness presence, Rojo JSON mapping/source presence and five-map identity validation.
- Decision PR #107 is open; contract PRs #108/#111/#112/#114 and runtime PRs #109/#115/#116 are open children of their existing parent stacks. PR #115 structural assertions passed for config names/values, queue/MatchBackend Party eligibility, MapCatalog role lookup and test registration; tests are authored but not Studio-executed. PR #118/#119/#121 form a clean draft stack for the v2 queue contract, FormingMatch repository and group-scoped composite transfer; worker orchestration and Studio verification remain outstanding. No PR has been merged and no live runtime behavior has changed.

## MatchPlace structural readiness (derived Afterlife stack)

The latest derived chain is `#17 → #24 → #25 → #26 → #27 → #28 → #29 → #30 → #31`. Issue #105 reports 28/40 required structural modules present on this draft stack. The 12 still absent are:

- ThreatService
- CombatService
- SurvivorStateService
- RewardPolicy
- ResultRetryScheduler
- RewardRetryScheduler
- ReturnRetryScheduler
- PartyContinuityPolicy
- ReturnFailurePolicy
- DisconnectPolicy
- SurvivorVictoryPolicy
- MatchResultsStoreProvider

PR #30 adds ResultBuilder/ResultValidator and corrects the readiness-gate dependency name to PartyContinuityPolicy (the actual RequeueCoordinator constructor dependency). PR #31 adds ReturnDestinationPolicy; it is no longer a missing module. The earlier ReturnContinuityPolicy/ReturnDestinationPolicy wording in historical status text must not override the current source contract.

PR #29 fixes a critical shutdown false-success path in PlayerDataService: unresolved mutation queues and failed profile lease releases remain pending and are reported as incomplete; PlayerDataService is the single release owner. PR #30 adds immutable result building/validation without inventing winner or reward policy. PR #31 adds deterministic, allowlisted LobbyPlace return destination selection using existing configured place IDs.

**Critical remaining blocker:** MatchPlaceBootstrap still only starts the arrival handshake. It does not invoke MatchPlaceReadinessGate or compose/start MatchRuntimeService. The 28/40 count is structural presence on a draft derived branch, not runtime composition or launch readiness.

## Verification ledger

| Area | Evidence | Status |
|---|---|---|
| Canonical repo/main baseline | GitHub ref/tree at SHA above | Verified |
| Source and Rojo JSON mapping presence | Current tree and file inspection | Verified structurally |
| Five map identity matrix | Five manifest headers and harness CI | Verified structurally |
| Map runtime readiness | All five manifests explicitly false | Not ready |
| MatchPlace runtime composition | Bootstrap inspection + issue #96 | Incomplete |
| Cross-server matchmaking | Issue #95 and open implementation stacks | Incomplete |
| Shop catalog/purchase journey | Issue #105 and store release gate | Incomplete |
| Harness structural checks | GitHub Actions run [52203185726](https://github.com/enginejank-arch/obsidian-afterlife/actions/runs/52203185726) | Passed |
| Luau parse/type/tests | No Luau toolchain in inspected environment | Not run |
| Rojo builds | Rojo unavailable in inspected environment | Not run |
| Roblox Studio/TestService | Studio unavailable in inspected environment | Not run |
| Multiplayer/teleport/DataStore/commerce | No demonstrated connected test environment | Not run |

## Tooling research and capability boundaries

- Codex supports concise repository `AGENTS.md` instructions and progressive-disclosure skills under `.agents/skills`; the harness follows this structure. See [Codex customization](https://learn.chatgpt.com/docs/customization/overview) and [AGENTS.md guidance](https://learn.chatgpt.com/docs/agent-configuration/agents-md).
- Roblox TestService runs registered Luau tests during playtesting; it is not a substitute for headless static parsing. See [TestService](https://create.roblox.com/docs/reference/engine/classes/TestService).
- Roblox Open Cloud Luau Execution can run Luau against a place DataModel for headless test/configuration workflows, but requires approved universe/place identifiers and credentials. No such connection was demonstrated here. See [Luau Execution](https://create.roblox.com/docs/cloud/reference/features/luau-execution).
- GitHub Actions currently runs only Python structural checks; it does not run Rojo, Luau, Studio, multiplayer or commerce tests.
- Reserved-server transfer uses the current TeleportOptions.ReservedServerId + TeleportAsync flow; legacy access-code APIs are deprecated. The checked Creator Hub behavior and Studio identifier caveats are recorded in [the Roblox teleport API research note](Research/Roblox%20TeleportOptions%20ReservedServerId%20and%20TeleportAsync%20API%20Verification.md).

## Known blockers

1. No local Codex CLI/repository checkout, Rojo, Luau CLI/analyzer, Selene, StyLua, Wally, Aftman, Lune or Roblox Studio was detected in the audit environment.
2. Roblox PlaceIds, production asset approvals, Creator Hub identifiers, SKU/pricing/grant definitions and commercial policies must be supplied/approved; never invent them.
3. Five maps remain design-only until production content, version pins, controller/objective runtime and Studio acceptance are complete.
4. MatchPlace composition, cross-server matchmaking and end-to-end returns remain critical integration paths.
5. Structural validators do not execute Luau or Roblox engine behavior.
6. Environment provisioning is tracked in [issue #110](https://github.com/enginejank-arch/obsidian-afterlife/issues/110): Codex checkout, pinned toolchain, Studio, staging place identifiers, multi-client TestService and authorized external-service test access.
7. Config schema reconciliation is tracked in [issue #113](https://github.com/enginejank-arch/obsidian-afterlife/issues/113); the proposed field names are an engineering recommendation, not a new gameplay decision.

## Resume protocol

Start with the current main ref and open PR/issue state, then compare this ledger and IMPLEMENTATION_INVENTORY.md with fresh evidence. This status is a snapshot, not authority over newer commits, decisions or test results.
