# AFTERLIFE V1 Traceability, Coverage, and Evidence Matrix Review

Date: 2026-12-26
Wave: 52
Status: GitHub-only static repository and vault reconciliation
Scope: Requirements, owner decisions, source modules, contracts, client surfaces, map content, persistence, release gates, and evidence maturity
No testing / no implementation

## 1. Executive assessment

Wave 52 creates a traceability spine between the Wave 50 owner decision docket, Wave 51 persistence topology, Waves 32–49 research/contracts, and the current `enginejank-arch/Afterlife` source repository.

The source README identifies a server-side multiplayer foundation, not a complete V1. The reviewed repository has 20 named service modules plus two place bootstraps and two Rojo project mappings. The current README explicitly says:
- MatchPlace runtime is not fully integrated: MapLoader, ObjectiveService, MatchService, and RewardService exist but are not composed into the full MatchPlace runtime.
- Actual map assets are absent.
- LobbyPlaceId and MatchPlaceId are zero sentinels.
- RewardPolicy, real monetization catalog entries, full map gameplay, Warden/Disaster Controller abilities, inventory/resources/crafting/shelters, objective interaction adapters, and progression/level rules remain missing.
- The source has provisional readiness, invite TTL, timings, and rate limits.
- No automated test-first workflow is authorized by the project directive; committed code is not Studio/production-verified.

The audit therefore separates five states that must never be conflated:
1. **Documented** — requirement/design exists in vault.
2. **Source present** — module or partial behavior exists in Git.
3. **Integrated** — dependencies are composed into the intended runtime journey.
4. **Operationally configured/observed** — real environment values and operational evidence exist.
5. **Release accepted** — owner has accepted the full V1 evidence package.

A module can be source-present without being integrated. A service constructor can exist without a configured policy. A README can describe intended behavior without proving production operation.

## 2. Repository and evidence baseline

### 2.1 Repositories
- Game source: `enginejank-arch/Afterlife`, branch `main`.
- Obsidian vault: `enginejank-arch/obsidian-afterlife`, branch `research/phase-1-foundation`.

### 2.2 Reviewed source files and revisions

| Source path | Reviewed blob SHA | Traceability responsibility |
|---|---|---|
| `README.md` | `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345` | Repository status, source inventory, integration gaps, V1 omissions |
| `src/server/WaitingRoomBootstrap.server.lua` | `4c62d1f01f605fed2f431e532476ab82460f7cc8` | Lobby-place composition and shutdown |
| `src/match/MatchPlaceBootstrap.server.lua` | `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15` | Match-place admission/bootstrap; gameplay composition gap |
| `src/server/Services/MultiplayerConfig.lua` | `3cacff933d2cc41a58e73092adb052ab102d9a58` | Provisional limits, readiness, PlaceId sentinels |
| `src/server/Services/LobbyPolicy.lua` | `5f6a7412e350736fbb62827c11c5814541df8a55` | Lobby constraints and roster validation |
| `src/server/Services/LobbyService.lua` | `7a26d1dbfe7de81c324168119a7e824b07d2c2d9` | In-memory lobby authority and lifecycle |
| `src/server/Services/MapVoteService.lua` | `5827da1724bfe8287262e477e420a7c53d8434e2` | Server-authoritative map voting |
| `src/server/Services/MatchBackend.lua` | `d4d8e581b1ebe3cde596a06b159c9cc747c73732` | Durable transfer records, reserved-server routing, arrival reconciliation |
| `src/server/Services/MatchCoordinator.lua` | `f920868092cd3fde3b323773463f258792b4d814` | Start authorization, transfer guards, reconciliation |
| `src/server/Services/WaitingRoomServer.lua` | `1d7f082c91527968638430ca6315ddcc763b6c0d` | Remote schema, authorization, rate limiting, client-safe responses |
| `src/server/Services/MatchArrivalService.lua` | `d1b75d94b0f9542351466e307cba886d647515c4` | MatchPlace admission against transfer authority |
| `src/server/Services/RoleHistoryStore.lua` | `7115464b6ed993e3a9017a5c3a8e4db6b6771857` | Durable role fairness and per-match history |
| `src/server/Services/RoleService.lua` | `4066f18cebda284f7454a3d0e035ac3d2450052f` | Threat assignment and fairness orchestration |
| `src/server/Services/MapLoader.lua` | `2fa886737fa2f2d3658de8d5389171ae3b9bcc10` | Server-authored map template validation and cloning |
| `src/server/Services/MatchService.lua` | `81c9bb8f67cd159eed530d6d357f818d2c0f76f6` | Match phase, timers, outcomes, disconnect-policy injection |
| `src/server/Services/MatchRuntimeService.lua` | `f5f758f3478aa0b71145fe420d28b94d79080246` | Roster/profile readiness barrier and match startup |
| `src/server/Services/ObjectiveService.lua` | `6cf58331294e03b98fd484dea1b0fa542c2a438e` | Objective graph, progress, escape state, interaction idempotency |
| `src/server/Services/PlayerDataService.lua` | `39db028aaa85765a59c258b491f8d1ef3152cce1` | Profile aggregate, lease, reward and receipt ledgers |
| `src/server/Services/PlayerProfileSessionService.lua` | `23253db096c548faabc447a7f26d6404f0d908e6` | Per-place profile session coordination |
| `src/server/Services/RewardService.lua` | `e0ff47e3291d6496f44963cdd706b6e1a11c5de7` | Match reward orchestration; requires injected RewardPolicy |
| `src/server/Services/MonetizationService.lua` | `0b28a7635a68b47e08b1a06be74638eefd1d7eec` | ProcessReceipt ownership and server-side gamepass checks |
| `src/server/Services/MonetizationCatalog.lua` | `38c9c189dd198b6190bc68a8b7802328eb05a166` | Empty catalog pending real published IDs |
| `match.project.json` | current source mapping reviewed | Rojo MatchPlace mapping |
| `default.project.json` | current source mapping reviewed | Rojo LobbyPlace mapping |

These SHAs identify the source snapshots inspected for this review, not runtime validation.

## 3. Traceability model

The companion matrix in `04 - Research/70 - V1 Requirement-to-Source Traceability Matrix.md` maps:
- all OWNER-001 through OWNER-032;
- all eight V1 release gates from Waves 39/48;
- source modules and their responsibility boundaries;
- vault research and API contracts;
- missing client/content/configuration/operations artifacts;
- current evidence status and next design dependency.

### 3.1 Status vocabulary
- **Present** — source artifact exists; behavior scope may be partial.
- **Partial** — some behavior exists, but a required capability or policy is absent.
- **Not present** — no source artifact was identified in the reviewed inventory.
- **Not integrated** — module exists but is not composed into the target runtime.
- **Provisional** — value exists but is explicitly not owner-approved.
- **Unknown** — source evidence does not establish the state.
- **Designed** — vault contract exists; does not imply source or runtime delivery.
- **Blocked** — required decision, artifact, integration, or evidence is absent.

### 3.2 Traceability invariants
1. Every owner decision must link to all affected source modules and contracts.
2. Every source module must map to a requirement, domain authority, or explicitly deferred capability.
3. Every API contract must have an owner and an implementation/integration target.
4. Every client-visible journey state must map to a server-authoritative source and safe presentation projection.
5. Every map-specific objective/outcome must map to a versioned content manifest and trusted interaction adapter.
6. Every durable record must map to one writer authority, fencing rule, retention class, and recovery owner.
7. Every release gate must have objective evidence and an explicit acceptance authority.
8. No source-present status may be upgraded to integrated, operationally observed, recoverable, or release-accepted without separate evidence.

## 4. Coverage findings

### 4.1 Server foundation
The source inventory has a coherent initial split between lobby policy/state, transfer/admission, profile persistence, role fairness, match domain services, objective runtime, rewards, and monetization. The vault contains architecture and contracts for these domains. This is a substantial foundation, but it is not a complete user-facing game.

### 4.2 Runtime composition
WaitingRoomBootstrap is the lobby composition root. MatchPlaceBootstrap currently wires backend, arrival, profile-session, and monetization primitives. README and Wave 49 explicitly identify that the MatchPlace gameplay dependency graph remains uncomposed. MapLoader, RoleHistoryStore/RoleService, ObjectiveService, RewardService, MatchService, and MatchRuntimeService must be treated as separate source-present modules, not as an operational match runtime.

### 4.3 Client presentation and journey
The reviewed source inventory is server-side. WaitingRoomServer exposes remotes and safe notifications, but no tracked client controller/UI layer appears in the README source layout. No complete lobby HUD, match HUD, objective UI, role-specific Threat controls, results/rewards UI, reconnect UI, support UI, or return-flow presentation is established by this audit. These are design requirements, not implemented surfaces.

### 4.4 Maps and gameplay content
MapLoader validates expected folders and clones server-authored templates. Actual map assets are absent per README. Forgotten Valley and Hollow Forest are map identifiers and role mappings, not complete playable content. Objective graph schema, trusted adapters, EscapeSession, OutcomePolicy, resource/crafting/shelter systems, Disaster Controller, and Warden gameplay remain incomplete or design-only.

### 4.5 Persistence and economy
Three durable stores are identified in Wave 51: PlayerProfiles, MatchTransfers, and RoleHistory. Lobby state is in-memory. There is no established durable settlement manifest, progression event pipeline, achievement authority, or recovery case index in the reviewed source. MonetizationService is present but catalog is empty; this is not active monetization. RewardService is present but requires a RewardPolicy that has not been supplied.

### 4.6 Operations and release evidence
Place IDs remain zero sentinels; production configuration and access evidence are absent. Shutdown/recovery/support designs exist in the vault, but operator tooling, alert thresholds, staffing, and incident execution evidence are not established. No testing or playtesting was performed or is authorized by this wave.

## 5. Critical dependency graph

```mermaid
flowchart TD
  A[Owner decisions 001-006] --> B[Roster and lobby policy]
  B --> C[Transfer and admission policy 007-012]
  C --> D[Participant lifecycle and MatchPlace composition]
  D --> E[Map policies 013-019]
  E --> F[Map manifests, objectives, Threat gameplay]
  F --> G[Verified terminal facts and EscapeSession]
  G --> H[Settlement authority 020-023]
  H --> I[RewardPolicy, progression, role finalization]
  I --> J[Monetization 024-026]
  J --> K[Operations and support 027-031]
  K --> L[Release acceptance 032]
```

This is a dependency model, not a claim that each decision must be resolved in strict serial order. The detailed matrix distinguishes architecture that can continue with policy inputs from capabilities blocked by unresolved policy.

## 6. Highest-risk traceability breaks

1. **Source module to runtime composition:** MatchPlaceBootstrap does not yet compose the gameplay services. A future design needs a single dependency graph and lifecycle owner.
2. **Server protocol to client surfaces:** remotes exist but the client-side journey and HUD contracts do not have corresponding tracked source artifacts.
3. **Map identifiers to actual content:** map IDs and loader contracts exist, but actual map assets and manifests are absent.
4. **Objective progress to trusted world interaction:** ObjectiveService is present; trusted adapters and map-specific authored interactions are absent.
5. **Escape evidence to match outcome:** current global completion signal is insufficient for per-player escape attribution and policy-defined aggregate outcome.
6. **Match terminal facts to durable settlement:** RewardService exists, but settlement manifest, policy, and full progression pipeline do not.
7. **Monetization service to sellable product:** receipt processor exists, catalog is empty, and no real product IDs/benefits are configured.
8. **Design contracts to operational evidence:** PlaceIds are zero, no production access/config evidence, and no operator recovery evidence.
9. **Owner decision to code constants:** current 8–12 roster and AllReady values are source/provisional values, not approvals; matrix keeps these explicitly unresolved.
10. **Retention/idempotency to support:** durable ledgers and records need owner-approved retention and replay-safe compaction, not arbitrary pruning.

## 7. Design-only work that can proceed without approvals

- Complete source-to-contract links and dependency maps.
- Define MatchPlace composition order and lifecycle report schemas.
- Define client protocol and UI state projection contracts without final visual styling.
- Define per-map manifest schema and static content validation rules without inventing actual map values.
- Define trusted interaction adapter interfaces and server-side validation envelope.
- Define settlement intent schema and per-effect status model without reward amounts.
- Define catalog schema, SKU fingerprint, receipt reconciliation, and entitlement projection without products/IDs/prices.
- Define production configuration manifest with zero/unset sentinels and owner evidence fields.
- Define release evidence index, incident event taxonomy, and operator dry-run report.
- Expand deferred ideas backlog and label all non-V1 concepts.

## 8. Next wave recommendation

**Wave 53 — Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint.**

Reason: the largest user-facing traceability gap is between server-side lobby/remotes and a fully specified client journey. The next wave should produce:
- screen/state inventory from boot through lobby, invitations, ready state, map vote, queue/transfer, arrival, loading, role reveal, match HUD, objectives, Threat controls, results, rewards, disconnect/rejoin, return;
- remote request/response/event catalog with server authority, schema, rate-limit, authorization, and error projection;
- controller/view-model ownership and state reconciliation;
- accessibility, mobile safe-area, low-end performance, and localization requirements;
- server event to client UI traceability;
- deferred vs mandatory V1 surface classification.

No client source implementation or visual testing should occur. Preserve owner decisions and map/economy values as explicit policy inputs.

## 9. Deferred idea backlog

- Generate a machine-readable CSV/JSON traceability export from the Markdown matrix.
- Add a contract coverage heatmap by domain and release gate.
- Add a per-module ownership card: invariants, constructor dependencies, lifecycle, cleanup, durable writes, remotes, errors.
- Add an Obsidian graph dashboard linking OWNER IDs to source paths and release gates.
- Create a static map manifest lint specification and authoring guide.
- Create a remote protocol catalog with generated documentation targets.
- Add a policy drift report comparing source constants with approved policy revisions.
- Add an operations evidence index and recovery runbook links.
- Add a content asset manifest and build/release provenance ledger.
- Add a client telemetry schema with privacy minimization and no raw behavioral surveillance.

## 10. Explicit non-actions

No game source or client code changed. No tests, Studio sessions, runtime simulations, visual tests, publishing, deployment, monetization setup, or playtesting occurred. No owner decisions were approved. No map assets, UI, products, prices, reward values, PlaceIds, SLOs, retention periods, or operational thresholds were invented. Wave 52 adds traceability and coverage design only.
