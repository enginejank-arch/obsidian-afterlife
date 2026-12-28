# Ruin Season — Agent 05 Five-Map Objective Parity and Runtime Gameplay Contract

**Document ID:** RS-GAMEPLAY-RECON-003  
**Date:** 28 December 2026  
**Owner:** Agent 05 — Gameplay Design & Systems  
**Status:** Implementation handoff proposal; no canon amendment, numeric approval, test authorization, or release certification  
**Branch:** `agent05/five-map-objective-parity-and-runtime-contract-2026-12-28`

## 1. Purpose

This document converts the current five-map source evidence into an implementation-facing gameplay contract. It focuses on the boundary between map-authored objective intent, physical interaction markers, trusted server interactions, Threat counterplay, and the shared match lifecycle.

It is deliberately based on current open PR heads as evidence. Those branches are not merged into main and must not be described as production runtime. The Obsidian vault remains canonical for design and owner decisions; game-repository source is implementation evidence.

## 2. Evidence snapshot and branch separation

| Evidence | Current finding | Treatment |
|---|---|---|
| Vault main | Existing map dossiers, decision register, traceability and QA/release records | Canonical main baseline |
| Vault PR #141 | OD-070–OD-072 reconstruction; OD-070 allows any party member to be selected as the single Threat Controller during initial formation; OD-072 establishes Ruin Season as current title | Owner-approved evidence recorded in an open draft; controlled synchronization to main remains pending |
| Vault PR #143 | Earlier Agent 05 gameplay reconciliation handoff | Still useful, but predates the latest map/runtime and OD-070 evidence |
| Game PR #66 | Threat, combat, Survivor state, objective and match outcome runtime source | Open draft; tests authored/registered, not executed |
| Game PR #69 | MatchPlace composition, GameplayRuntimeFactory, transfer and runtime integration | Open draft; currently non-mergeable; bootstrap composition and role-policy conflicts remain |
| Game PR #79 | Five-map manifests, map catalog/compiler, interaction resolver and Studio greybox tooling | Open draft; source and CI validation improved, but maps remain design-only |
| Game PR #78 | Independent QA evidence and non-passes | Must be reconciled by Agent 08; do not infer passing tests from other branches |

The current PR #79 description reports a passing GitHub Actions build for its cited head: 187 Luau files compiled, Rojo built default/match/test projects, and 78 merged-project test paths were validated. It explicitly says TestEZ suites were not executed and Studio/map/multiplayer checks were not performed. This is build/manifest evidence, not gameplay validation.

## 3. Five-map identity and gameplay pillar matrix

| Map | Threat | Pillar | Controller mode | Survivor experience anchor |
|---|---|---|---|---|
| Hollow Forest | Warden | Monster Survival | EmbodiedHunter | Search a dense forest/research facility, restore facility access and systems, prepare/activate extraction |
| Forgotten Valley | Tempest | Disaster Survival | EnvironmentController | Restore emergency power/comms, clear and stage an evacuation route while responding to environmental pressure |
| Rookery Fairgrounds | Bellman | Monster Survival | EmbodiedHunter | Navigate public fairground/service spaces, restore infrastructure, recover incident evidence, reach extraction |
| Ashglass Foundry | Breaker | Monster Survival | EmbodiedHunter | Traverse industrial spaces, stabilize systems and clear/release the shipping route |
| Cinderline Ridge | Wildfire | Disaster Survival | EnvironmentController | Maintain survival/evacuation routes through exposed ridge, water and fire-risk spaces |

All five map manifests retain `MapVersion=TBD`, design-only status and `RuntimeReady=false`. The exact 11 Survivor spawn IDs, two ProtectedVolumes IDs, map-specific Threat/controller start identity, six objective interactions and one extraction marker are identity contracts—not proof of physical content or playability.

## 4. Objective graph invariants

The following requirements are common across the five maps:

1. Every required objective must be completable by one Survivor without another player being present or performing a simultaneous action.
2. Optional objectives must never be dependencies of required objectives, final extraction readiness, or the ability to escape.
3. The final objective represents extraction readiness. It does not itself record an individual escape.
4. Individual escape is owned by EscapeCoordinator and recorded through the canonical Survivor state/result path.
5. The final extraction marker must be a dedicated EscapeCoordinator interaction. It must not be implemented as generic ObjectiveService progress.
6. Every non-final objective must have at least one valid objective interaction binding. The final escape objective has no generic interaction binding and instead references its dedicated extraction marker.
7. Objective progress, completion, role, phase, range, line-of-sight, item requirements and cooldown are server-derived or server-validated. Client input is intent only.
8. Objective state and map content must be pinned to a map/version bundle before production activation. A `TBD` version is never a runtime default.

### Required/optional graph acceptance

- The compiler rejects unknown objective dependencies, duplicate IDs, graph cycles, a final objective that is optional, more than one final escape, and required objectives that depend on optional objectives.
- The compiler rejects any final escape objective with generic interaction IDs.
- A required objective with no physical, server-resolvable interaction target is a production blocker.
- The graph must remain completable under the minimum 1 Survivor vs 1 Threat Controller match. No design may assume a second Survivor is available.
- Objective ordering must preserve meaningful parallelism where the authored graph allows it. Do not add forced serial dependencies solely to make a map longer.
- Optional-objective completion must not remove, close or make inaccessible a required objective route.

## 5. Objective interaction parity contract

PR #79's source audit reports six objective interactions per map (30 total), with exact identity parity between YAML, MapManifestCatalog and generated prototype markers. The compiler emits a frozen interaction dictionary and validates stable interaction/target identity, objective and region references, role/phase allowlists, and complete non-final objective coverage.

| Layer | Required identity | Responsibility |
|---|---|---|
| YAML authoring manifest | `interactionId`, `objectiveId`, `regionId`, action semantics | Design crosswalk; not consumed directly by Roblox runtime |
| Lua MapManifestCatalog | `InteractionId`, `TargetStableId`, `IntentType`, `ObjectiveId`, `RegionId`, roles, phases | Runtime source catalog |
| MapManifestCompiler | Frozen dictionary keyed by InteractionId | Validate definition shape, objective coverage and references |
| Studio marker | Stable `MarkerId` / `InteractionId`, objective and region identity, disabled prototype prompt | Physical authoring identity only |
| MapInteractionManifestResolver | Resolve stable IDs to actual server-owned instances | Reject missing, duplicate, mismatched or cross-map references |
| TrustedInteractionAdapter | Validated request envelope and resolved world target | Sole public path from client/prompt intent to domain mutation |
| ObjectiveService | Objective ledger/progress state | Accept only canonical server-authorized progress operation |
| EscapeCoordinator | Extraction marker and individual escape | Separate from generic objective progress |

**Important limitation:** the map compiler currently supports Objective, Resource, Craft/CraftBegin/CraftCommit and ShelterPlace/ShelterCommit/ShelterRepair intent schemas, but the five maps author only objective interactions. Resource/crafting/shelter interactions must not be fabricated from the objective list.

### Server trust boundary

The client may send only a bounded intent and correlation nonce. The server must independently derive/validate:
- player identity and current match membership;
- role and match phase;
- map ID and pinned map version;
- stable interaction ID and actual server-owned instance;
- target/objective/region identity;
- range and line-of-sight;
- cooldown, generation and replay/idempotency state;
- item ownership/consumption where applicable;
- progress amount and completion eligibility.

Never accept client-supplied progress, completion, role, UserId, distance, item ownership, target Instance, or world coordinates as authority.

## 6. Map-specific objective acceptance profiles

These profiles describe intent and acceptance, not numeric tuning.

### Hollow Forest — Warden
- Required progression: discover facility access → restore facility systems → prepare extraction → activate extraction → individual escape.
- Optional branches: recover research; establish a safe route.
- The research branch is informational/rewarding and must not become a hidden prerequisite for extraction.
- The underground/facility loop must preserve a readable return route; Warden tracking/ambush pressure cannot permanently seal the only route.
- The opening Survivor pocket and first-objective interaction protection must be represented by distinct authored ProtectedVolumes identities. Their current geometry/protection behavior is not implemented.

### Forgotten Valley — Tempest
- Required progression: restore power and communications; clear evacuation route; stage evacuation; individual escape.
- Optional branches: rescue survivors; restore beacons.
- The objective graph contains independent branches before evacuation staging. Preserve that parallel structure.
- Environmental effects may pressure routes and timing, but cannot make required interaction targets permanently unreachable or destroy the only solo completion path.
- Disaster control is environmental strategy, not an embodied monster. Tempest's effects must communicate region-level consequences and counterplay.

### Rookery Fairgrounds — Bellman
- Required progression must preserve the authored fairground access/infrastructure route and dedicated extraction sequence.
- Optional incident evidence and public-lighting objectives remain optional unless the owner-approved graph explicitly says otherwise.
- The incident ledger identity requires catalog-owner confirmation: do not treat it as an inventory item or invent a new item alias.
- Bellman must be able to pressure public/service-space routes without permanent denial of the only required objective or extraction path.

### Ashglass Foundry — Breaker
- Required progression must preserve the authored control/furnace/shipping route and dedicated extraction sequence.
- Shift records remain optional unless explicitly approved as required.
- Breaker may create temporary obstruction and force rerouting, but must not permanently block required objective access or the sole extraction route.
- Structural Shock and related obstruction effects must remain limited to explicitly authored eligible blockers; they must not damage shelter structures or arbitrary map geometry.

### Cinderline Ridge — Wildfire
- Required progression must preserve the authored water/evacuation route and dedicated extraction sequence.
- Optional objectives must not gate the required route.
- Fire spread must be deterministic against the pinned authored region graph and must expose readable warning/counterplay.
- Fuel load, spread delay, connected-region data, firebreak behavior and effect profiles remain unapproved; no default values may be invented.
- The controller must not be able to create a permanent fire barrier that makes solo completion impossible.

## 7. Threat and Disaster Controller encounter contract

Each ability/effect must pass the following grammar before production tuning:

1. **Precondition:** exact map, controller mode, role, phase, target and state requirements.
2. **Server validation:** request identity, current match, map version, ability eligibility and resource/cooldown policy.
3. **Telegraph:** readable indication of affected target/region and consequence before meaningful impact.
4. **Counterplay:** at least one practical Survivor response that does not require voice chat, a specific device, or another Survivor.
5. **Bounded effect:** explicit scope, duration/lifecycle and allowed target classes; no unbounded or permanent denial.
6. **Recovery:** expiry, interruption, pause/resume, disconnect and match-end behavior.
7. **Cleanup:** reversible changes restore authored state and remove all owned instances/connections.
8. **Accessibility:** critical cues have visual/audio equivalents and captions where audio conveys required information.
9. **Abuse controls:** server-side rate/cooldown, idempotency and stale-request rejection.

For Monster maps, the Threat is an embodied hunter whose pressure comes from movement, pursuit, positioning and ability timing. For Disaster maps, the Controller strategically manipulates hazards and region pressure; it does not become a monster with different VFX.

### Route integrity invariant

No Threat ability, Disaster effect, hazard, buildable or shelter placement may permanently deny:
- all valid access to a required objective;
- all valid access to a required resource needed for mandatory progression;
- all safe traversal to the final extraction marker;
- the only solo completion route.

Temporary obstruction is allowed only when it is bounded, telegraphed, escapable and has an authored alternate or recovery path.

## 8. OD-070 role-policy reconciliation — P0

Vault PR #141 records OD-070 as owner-approved evidence: any member of an admitted party may be selected as the single Threat Controller during initial match formation; other members of that party become Survivors in the same MatchId. OD-070 supersedes only OD-067's initial Survivor-only party-role restriction. OD-067's Survivor-only active-match public backfill rule remains unchanged.

The current game PR #66 description still says ResultValidator enforces the old OD-067 premade-party Survivor-only rule. PR #69 imports that source and repeats the old rule in its MatchmakingPolicy description. This is a direct policy/source conflict.

**Required implementation reconciliation:**
- Keep party admission and group identity atomic. Do not split the group across matches.
- At initial match formation only, permit the final authoritative roster/RoleService to assign one member of an admitted party as the sole Threat Controller.
- Assign every other participant—including remaining members of that party—as Survivors in the same MatchId.
- Keep active-match public backfill Survivor-only under OD-067.
- Update ResultValidator, matchmaking policy, role assignment, immutable result snapshots, party continuity/requeue rules and all affected tests as one coordinated change.
- Do not infer role from client choice, queue ticket, party leader status or client preference.
- Preserve exactly one Threat Controller and 1–11 Survivors in a valid 2–12 participant match.
- Do not merge a partial policy fix that updates only ResultValidator while queue/party/role/continuity paths still reject or mis-handle the same roster.

PR #141 is open and unmerged; Agent 02 must synchronize the canon record and Agent 01/02 must reconcile source. Agent 05 does not independently amend the decision register.

## 9. MatchPlace integration blockers relevant to gameplay

PR #69's latest description and PR #141's review identify a MatchPlace bootstrap composition blocker: seven required service references are initialized to nil and passed to the startup coordinator without assignments before Start. The PR is currently reported non-mergeable. This prevents treating the presence of a GameplayRuntimeFactory as proof that the complete match graph can start.

Required dependency-order evidence before gameplay runtime is considered integrated:
1. Construct the approved core match services and their exact adapters.
2. Construct the per-match GameplayRuntimeFactory using those canonical service instances; do not duplicate MatchService-owned core services.
3. Construct GameplayRuntimeService with the factory's CreateRuntime boundary.
4. Construct MatchRuntimeService and publication/snapshot services.
5. Subscribe required consumers and establish cleanup ownership.
6. Start the runtime lifecycle only after all mandatory dependencies are non-nil and validated.
7. Start arrival/participant admission only after startup readiness is established.
8. On partial startup failure, unwind in reverse dependency order and retain retryable cleanup failures.

The gameplay service graph must not start with placeholder/nil dependencies or fabricate unapproved PlaceIds, store policy, catalog versions, map versions, numeric tuning or result policy.

## 10. Resource, crafting, shelter and hazard boundaries

These systems are adjacent to gameplay but their catalog/service ownership remains with the designated implementation agents.

- **Resources:** map manifests define stable physical node IDs, while ResourceService requires NodeInstanceId, ResourceId, ItemId, RegionId and positive Quantity. The physical node-to-ResourceId mapping and Quantity are not fully approved. Do not map by guess or use YAML yield as runtime quantity.
- **Crafting:** no map-authored CraftingStations registry or approved station/recipe compatibility is present. A furnace, control room or landmark is not automatically a crafting station.
- **Shelters:** zone IDs and candidate buildables are identity proposals. Approved buildables, placement geometry, bounds, health/repair definitions and structure limits remain unresolved. CandidateAllowedBuildables is not an approved runtime allowlist.
- **Hazards:** stable HazardId/RegionId/Type and region volumes are not equivalent to authored HazardWarnings/HazardEffects or approved effect profiles. Wildfire region fuel/spread/connectivity values remain unresolved.
- **Rookery ledger:** `ITEM_INCIDENT_LEDGER` needs explicit catalog-owner semantics (inventory item versus narrative-only collectible) before use in runtime inventory.

## 11. Gameplay acceptance criteria for each map

A map cannot pass the gameplay gate until all of the following are evidenced:

### Objective and extraction
- All required objectives can be completed solo.
- Optional objectives never gate required progression or extraction.
- All objective interactions resolve to unique, server-owned physical targets.
- Every objective has correct region/phase/role bindings.
- Final extraction is handled by EscapeCoordinator, not generic ObjectiveService.
- Individual escapes and shared extraction readiness remain distinct.

### Threat fairness
- Every ability has a readable telegraph and practical counterplay.
- No permanent exact-location reveal or permanent required-route denial.
- Effects pause/resume and clean up correctly through disconnect, match pause and terminal state.
- Monster and Disaster Controller loops remain mechanically distinct.
- All five map ability ID sets match the canonical catalog and have approved profiles before production.

### World and roster
- Eleven canonical Survivor spawn IDs resolve to physical safe spawn points.
- ThreatSpawn or ControllerAnchor matches the map's controller mode.
- ProtectedVolumes have reviewed geometry and implemented protection behavior.
- Resource, shelter, hazard and objective markers resolve to approved server-side definitions.
- Solo 1v1 and full 12-player roster paths are separately validated.

### Accessibility and readability
- Critical cues have visual and audio equivalents; required audio cues have captions.
- Reduced motion/effects settings do not remove essential telegraphs.
- Objective state and interaction affordances remain legible in dense, dark, flooded, smoky or fire-lit spaces.
- No critical gameplay state relies on voice chat.

## 12. Measurement plan — no approved numeric values implied

Agent 05 recommends recording the following metrics during separately authorized greybox/playtest work. This is a measurement plan, not test authorization.

| Metric | What it reveals | Required breakdown |
|---|---|---|
| Required objective completion rate | Liveness and clarity | Map, party size, role, device |
| Solo objective completion failures | Hidden cooperation dependencies | Each required objective and map |
| Time-to-first-objective and inter-objective travel | Pacing and route friction | Map, Survivor count, route |
| Threat encounter frequency and duration | Pressure vs downtime | Threat archetype, map, roster |
| Telegraph recognition and response rate | Counterplay readability | Ability/effect, device, accessibility setting |
| Permanent/temporary route denial incidents | Fairness and softlocks | Effect, region, objective |
| Optional objective uptake | Optional value without gating | Map, roster, match outcome |
| Individual escape vs extraction readiness | Outcome comprehension | Match size, state, objective completion |
| Disconnect/pause/recovery interruption | Lifecycle integrity | Service state and transition |
| Spawn and first-objective safety | Opening fairness | Spawn identity and Threat/controller mode |

No target thresholds are set here. Targets require owner-approved design goals and actual evidence.

## 13. Cross-agent action register

| Priority | Owner | Action | Completion evidence |
|---|---|---|---|
| P0 | Agent 02 | Synchronize OD-070 and reconcile OD-067 references | Canonical decision register + implementation crosswalk |
| P0 | Agent 01 | Resolve MatchPlace bootstrap's seven nil dependencies and prove dependency-order startup | Source diff + structural tests + authorized runtime evidence |
| P0 | Agent 02 / Agent 01 | Reconcile ResultValidator, MatchmakingPolicy, RoleService, party continuity and tests for OD-070 | Coherent source/tests across initial formation and active backfill |
| P0 | Agent 03 | Preserve exact objective/marker parity and complete physical authoring | Studio validator evidence, physical map inspection and marker bindings |
| P0 | Agent 04 | Ensure Survivor warnings/counterplay are readable across five map lighting/hazard contexts | Presentation contract and approved client integration |
| P0 | Agent 08 | Reconcile PR #78 non-passes and independently classify build vs test vs Studio evidence | QA evidence report, reproducible commands and result classification |
| P1 | Catalog/resource owners | Resolve resource mapping, ledger semantics, buildables, recipes and numeric definitions | Versioned approved catalog contracts |
| P1 | Agent 05 | Maintain objective graph, encounter and balance measurement acceptance | Updated gameplay specs after owner/agent evidence |

## 14. Non-goals and preservation rules

This document does not:
- amend canon or owner decisions;
- approve new mechanics, role policies or numerical tuning;
- authorize tests, Studio execution, playtests, deployment or release;
- change Luau runtime source, YAML manifests, catalogs, map assets or service ownership;
- promote any map, ability, resource, shelter, hazard or objective to production readiness;
- merge, rebase, force-push or rewrite another agent's PR stack.

Preserve the five-map identity, both distinct gameplay pillars, server authority, solo completion, optional-objective independence, individual escape ownership, and fail-closed production gates.

## 15. Current disposition

**Gameplay design handoff: expanded and implementation-ready for owner/agent review.**  
**Five-map production readiness: blocked.**  
**OD-070 runtime reconciliation: blocked.**  
**Complete MatchPlace gameplay composition: blocked.**  
**Studio execution, TestEZ execution and multiplayer playtest: not established by this work.**
