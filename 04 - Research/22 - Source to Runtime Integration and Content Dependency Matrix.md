# AFTERLIFE — Source-to-Runtime Integration and Content Dependency Matrix

Audit date: 2026-12-26
Source repository: `enginejank-arch/Afterlife`, `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`.
Method: GitHub-only source-tree, Rojo mapping, bootstrap, README, and contract reconciliation.
Boundary: static design/research only. No tests, Studio, runtime simulation, playtesting, deployment, publishing, or source edits.

## Executive status

The repository contains 24 tracked files: README, two Rojo project mappings, two server bootstraps, and 19 service modules. It contains no tracked map asset models, objective manifests, UI/client source, inventory/resource/crafting/shelter implementations, threat ability implementations, or RewardPolicy module. The Rojo mappings describe server code only; they do not supply the missing content or runtime integrations.

## Place mapping

| Mapping | Source mapping | Bootstrap | Current source status |
|---|---|---|---|
| `default.project.json` | `src/server` → `ServerScriptService/Afterlife` | `src/server/WaitingRoomBootstrap.server.lua` | Waiting Room service construction exists; startup is gated by real distinct PlaceIds and validated config. |
| `match.project.json` | `src/server/Services` → `ServerScriptService/AfterlifeServices`; `src/match/MatchPlaceBootstrap.server.lua` → `ServerScriptService/MatchPlaceBootstrap` | MatchPlace bootstrap | Admission, profile session, and receipt infrastructure are constructed; full gameplay runtime is not wired. |

## Service-to-bootstrap matrix

| Service/module | Waiting Room bootstrap | MatchPlace bootstrap | Dependency / gap |
|---|---|---|---|
| MultiplayerConfig | Required | Required | Provisional values remain; PlaceIds are zero sentinels. |
| LobbyPolicy | Used by LobbyService | — | Lobby constraints authored. |
| LobbyService | Constructed | — | In-memory lobby records; retention and vote lifecycle remain design concerns. |
| MapVoteService | Constructed and injected | — | Vote lifecycle cleanup must be called on lobby close; map-vote UI absent. |
| PlayerDataService | Constructed | Constructed | Profile schema/lease/ledger design findings DATA-002–004. |
| PlayerProfileSessionService | Started | Started before arrival service | Match mode listens to verified admission; worker ownership race SESSION-002 remains open. |
| MonetizationService | Started | Started | Catalog intentionally empty; no active monetized products or passes. |
| MatchBackend | Constructed | Constructed | Durable transfer and arrival verification exist in source; operator/restart recovery incomplete. |
| MatchCoordinator | Constructed | — | Transfer watchers are process-local and teardown cancellation needs explicit generation ownership. |
| WaitingRoomServer | Constructed and started | — | Server remote adapter exists; UI/client code absent from repository. |
| MatchArrivalService | — | Constructed and started | Admission only; profile listener is started before arrival listener. |
| RoleHistoryStore | — | Not constructed | Durable role fairness module exists but not integrated into MatchPlace bootstrap. |
| RoleService | — | Not constructed | Depends on RoleHistoryStore; role assignment not integrated. |
| MapLoader | — | Not constructed | Requires ServerStorage/AfterlifeMaps templates, none tracked in this source tree. |
| ObjectiveService | — | Not constructed | Requires map-owned objective definitions and trusted interaction adapters, absent. |
| MatchService | — | Not constructed | Requires ObjectiveService, RoleService, MapLoader, RewardService, and approved DisconnectPolicy. |
| RewardService | — | Not constructed | Requires approved RewardPolicy and PlayerDataService; RewardPolicy is absent. |
| MatchRuntimeService | — | Not constructed | Intended to wait for full admission/profile readiness and start MatchService; absent from bootstrap. |

## Content dependency manifest

### Forgotten Valley / Disaster Controller
- MapLoader expects a Model under `ServerStorage/AfterlifeMaps/ForgottenValley`.
- Required direct children: `SurvivorSpawns` Folder with at least one BasePart, `ThreatSpawn` BasePart, `ObjectiveDefinitions` Folder, `ResourceSpawns` Folder, and `ShelterZones` Folder.
- Map-specific objective graph, resource nodes, shelter zones, trusted interaction adapters, escape definition, and Disaster Controller abilities are not represented by tracked content in this repository.

### Hollow Forest / Warden
- MapLoader expects a Model under `ServerStorage/AfterlifeMaps/HollowForest` with the same required structural children.
- Map-specific objective graph, resource nodes, shelter zones, trusted interaction adapters, escape definition, and Warden abilities are not represented by tracked content in this repository.

### Shared gameplay systems
- Inventory, resources, crafting, construction, shelter integrity, health/damage, incapacitation, rescue, day/night, Blackout, and player homes have no corresponding service modules in the tracked source tree.
- ObjectiveService is an engine for server-owned objective state, not a completed content pack or world interaction system.
- MatchService is a phase/outcome engine, not a complete gameplay runtime until its dependencies are instantiated and connected.

## Integration sequencing design

1. **Configuration and Place mapping:** owner supplies published LobbyPlaceId and MatchPlaceId; reconcile all provisional values and map startup gates. No fabricated IDs.
2. **Content manifests:** define both map manifests, required instances, objective IDs/dependencies, contributor requirements, final escape cardinality, spawn validation, resource/shelter manifests, and content version identity.
3. **Trusted gameplay adapters:** define server-owned interaction adapters and ownership boundaries for every objective/resource/crafting/building action. Client payloads remain untrusted.
4. **MatchPlace composition root:** construct RoleHistoryStore → RoleService, MapLoader, ObjectiveService, PlayerData/Profile sessions, approved RewardPolicy → RewardService, DisconnectPolicy, MatchService, and MatchRuntimeService with explicit reverse-order teardown ownership.
5. **Admission-to-start handshake:** require exact durable roster admission, unique connected Player instances, profile session ownership, loaded map/content validation, objective graph feasibility, role assignment commit, and only then StartMatch.
6. **Outcome and recovery:** bind immutable match outcome and reward policy version to reward transactions; keep cleanup, role-history finalization, transfer, and return-to-lobby work separately recoverable.
7. **Product completion:** author the two threat kits and shared survivor systems, then connect progression, UI, accessibility, moderation, telemetry, and approved cosmetic-first monetization.

## Owner decisions still required
- Confirm whether AI threat fallback is V1 or later; the older GDD and newer architecture conflict.
- Approve or revise AllReady, invite TTL, match timings, and rate limits; source labels these provisional.
- Approve threat disconnect/rejoin policy, survivor disconnect behavior, and return-to-lobby failure handling.
- Approve each map's final escape objective and failure/dependency propagation rules.
- Decide personal homes and private-group continuity scope; README treats them as original design scope but not implemented.
- Approve RewardPolicy, progression curve, monetization products, and support/refund operations.

## Status vocabulary

- **Source-authored:** module exists in GitHub.
- **Statically reviewed:** source and contract inspected without execution.
- **Integrated:** instantiated and connected by the correct bootstrap.
- **Platform-configured:** real published place/product IDs and platform settings supplied.
- **Operationally observed:** actual published Roblox services have been observed functioning. Not claimed here.
- **Unverified:** no runtime/Studio/production evidence is asserted.

## Explicit non-claims
- This matrix is not a test plan and does not authorize testing.
- No human playtesting before complete functional, operational, monetized V1.
- No source code or gameplay behavior was changed.
- No V1 completion, operational readiness, or monetization claim is made.

## Dashboard finding identifiers

- **RUNTIME-003:** MatchPlace bootstrap does not construct the role-history, role assignment, map loading, objective, reward, match lifecycle, or match runtime services.
- **CONTENT-001:** The required map-template hierarchy and map-specific objective/resource/shelter content are not tracked in the current source repository.
- **GAMEPLAY-001:** Shared survivor gameplay systems, both threat ability kits, and client UI are absent from the tracked source tree.

These identifiers are the dashboard references for the gaps described in the matrix above. They are source inventory findings, not test results.


## Repository inventory refresh — 2026-12-26 (current branch reconciliation)

The game repository has since advanced to `main` at `9733b942f10268550db2de0096c1ddced47c277f`. A fresh recursive Git tree reports **38 tracked files**, not the 24-file count in the original audit:

- 1 README.
- 2 Rojo project mappings.
- 2 server bootstraps.
- 19 server service modules.
- 14 research documents (Research/00 through Research/13).

The additional tracked files are research artifacts; they do not close the previously documented missing runtime/content integrations. The latest inspected game commit adds late-2026 source references to Research/08. The current Research/13 document synthesizes platform signals and competitor hypotheses, but its linked sources were not independently opened in this vault-only pass. No new client/UI source, map assets, objective manifests, or missing gameplay service modules were identified in the current tree listing.

The original service-to-bootstrap and content dependency matrix remains applicable as a static inventory, with the important caveat that its file count and baseline SHA above are historical. Use the current tree for repository inventory and do not infer that 38 files means V1 completeness. No source file was edited by this audit.


## Repository inventory refresh — 2026-12-26 (40-file tree)

The game repository has advanced to `main` at `c90ddd4e9efc713c04119c12132262f6cb5faf3f`. A fresh recursive Git tree reports **40 tracked files**:

- 1 README.
- 2 Rojo project mappings.
- 2 server bootstraps.
- 19 server service modules.
- 16 research documents (Research/00 through Research/15).

The two additions since the prior 38-file inventory are Research/14 (YouTube gaming creator culture and monetization) and Research/15 (100 cross-platform Roblox/YouTube/TikTok ideas). The latest game commit updates Research/13 with Roblox Replay December 2026 signals. No gameplay source files changed in that latest commit. The prior runtime/content integration gaps remain; the larger research library does not imply gameplay integration or V1 readiness.


## Repository inventory refresh — 2026-12-26 (41-file tree)

The game repository has advanced to `main` at `ca949969718a2d8956d2b64d8e67f91367edcc75`. The latest recursive tree contains **41 tracked files**: README, two Rojo mappings, two server bootstraps, 19 server service modules, and 17 research documents (Research/00–16). The additional file since the prior 40-file snapshot is Research/16, a December 2026 cross-platform data brief and proposed 2027 experiments. The latest inspected commit changes only Research/00 (indexing Research/16); no gameplay source files changed in that commit. The full MatchPlace integration and content gaps remain unchanged.


## Repository inventory refresh — 2026-12-26 (42-file tree)

The game repository has advanced to `main` at `26d25ae9ab95df2afa58d5583ca7926c89ec6d0a`. Its current recursive tree contains **42 tracked files**: README, two Rojo mappings, two server bootstraps, 19 server service modules, and 18 research documents (Research/00–17). Research/17 adds a 2027 trend intelligence update and cross-platform retention playbook. The latest inspected game commit changes only Research/14 with additional YouTube creator-discovery findings; no gameplay source files changed in that commit. MatchPlace integration and missing content/system gaps remain unchanged.


## Repository inventory refresh — 2026-12-26 (43-file tree)

The game repository has advanced to `main` at `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`. Current recursive tree: **43 tracked files** — README, two Rojo mappings, two server bootstraps, 19 server service modules, and 19 research documents (Research/00–18). Research/18 adds a comparable-data appendix for Roblox scale, YouTube/TikTok gaming views, and platform-native retention. The latest inspected game commit changes only Research/11 with cross-platform comparability notes; no gameplay source files changed in that commit. The runtime/content integration gaps remain unchanged.


## MatchPlace and post-yield ownership review — 2026-12-26

At the current game source baseline `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`, the MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, and MonetizationService only. It does not instantiate RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService. MatchService additionally requires an approved DisconnectPolicy; RewardService requires an approved RewardPolicy. This confirms that destination admission/profile loading is not a complete match runtime.

New static-review refinements are MATCH-005 (reward settlement continuation can resume after MatchService Destroy and access cleared match state) and DATA-007 (same-JobId reconnect can let a delayed stale Player mutation pass the durable JobId-only lock check; a later local identity check cannot reverse the committed write). See Research/38 and the corresponding API contract addenda.

Design-only integration ordering: construct all dependencies, connect profile and runtime listeners before starting arrival admission, and publish composition readiness only after all required services start. Shutdown must fence start/settlement workers and preserve unresolved durable work for reconciliation. No code source was changed and no execution occurred.


## Repository inventory refresh — 2026-12-26 (46-file tree)

The game repository has advanced to main at `347d436050b5834de504fba2a28e08b5e93b1f77`. A fresh recursive tree contains **46 tracked files**: README, two Rojo project mappings, two server bootstraps, 19 server service modules, and 22 research documents (Research/00–21). Research/19 adds a curated 50-experience competitor sample; Research/20 adds 100 future concepts and 100 monetization tactics; Research/21 adds a cross-platform retention/cohort manual. The latest game commit changes only Research/00 to index these documents. No gameplay source changed in that commit. These research additions do not close the MatchPlace composition, map-content, gameplay-system, UI, configuration, or monetization gaps.

Research/19 explicitly labels its sample curated rather than ranked and warns that current shops/cadence require live audit. Research/20 is an idea generator with generic prototype-test templates; no prototypes or tests are authorized. Research/21's event names and instrumentation are proposals, not evidence of implemented telemetry. See vault Research/39 for the Afterlife-specific fit and differentiation review.


## Latest source-head reconciliation — 2026-12-26

A subsequent game-repository commit advanced main to `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. Its only changed file is `Research/20 - Top 100 Future Viral Roblox Game Concepts and Monetization Experiments.md`; it consolidates the monetization tactic list at exactly 100 numbered entries and moves three guardrails into an always-on note. The recursive tree remains 46 files: 22 research docs, 19 server services, two bootstraps, two Rojo mappings, and README. No gameplay source changed. This is a research-only update; no prototype, test, monetization experiment, or implementation was run or authorized.


## Map/content contract addendum — Wave 23

Reviewed current MapLoader and ObjectiveService source blobs on game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`: MapLoader `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`; ObjectiveService `6cf58331294e03b98fd484dea1b0fa542c2a438e`.

New design blockers:
- MAP-003: no versioned map manifest/content fingerprint or schema compatibility boundary.
- MAP-002 refined: one direct-child survivor spawn is insufficient evidence for up to eleven survivors; resource/shelter folder presence does not prove usable content; direct-child counting and authoring rules must agree.
- OBJ-005 refined: no graph node/edge/fan-in/depth budget or all-required-node reachability contract; recursive validation is not bounded by authored graph limits.
- OBJ-002 refined: RequiredPlayers is not compared with eligible admitted roster size at roster binding.
- OBJ-003 refined: failed prerequisite propagation/alternate/recovery semantics are absent; dependents can remain Locked.
- OBJ-004 refined: final-escape cardinality and outcome semantics are not map-level constrained.
- INTERACTION-001: ObjectiveService requires trusted adapters; no tracked adapter implementation exists. Proximity, LOS, tool/resource, phase, cooldown, and server-derived progress must be validated before calling UpdateProgress.

Research/40 specifies the proposed manifest, spawn, graph, resource/shelter, and trust boundaries. The proposed 64-node / 128-edge / 8-fan-in / 16-depth ceilings are draft content guardrails only, not approved performance limits. No map assets, validator, source code, or runtime integration were created.


## Transfer state monotonicity addendum — Wave 25

Reviewed MatchBackend blob `d4d8e581b1ebe3cde596a06b159c9cc747c73732`, MatchCoordinator blob `f920868092cd3fde3b323773463f258792b4d814`, and MatchArrivalService blob `d1b75d94b0f9542351466e307cba886d647515c4` at game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`.

TRANSFER-007: TeleportAsync exception paths can set the transfer State to Pending when StartToken matches without checking if all arrivals already made the record Completed. Require monotonic terminal state and per-attempt dispatch outcomes. Refined TRANSFER-002/003/006 and ARRIVAL-002 with unique retry claim tokens/generations, ambiguity-safe dispatch, arrival precedence, durable recovery discovery, and post-yield generation checks. See Research/42 and MatchBackend Transfer Recovery API Contract v1. No source edits or runtime validation.


## Shared gameplay domain design addendum — Wave 26

The current game README identifies inventory, resources, crafting, shelters, day/night, Disaster Controller/Warden abilities, and progression as missing V1 systems. Research/43 and Shared Gameplay Domain API Contract v1 define conceptual ownership and integration order only: PlayerCondition, Inventory, ResourceNodes, Crafting, Shelter, Environment, map-specific ThreatController, trusted objective adapters, and a strict match-vs-profile persistence boundary. These systems are not Source-authored or Integrated. Exact item catalogs, capacity, recipes, health/damage, construction limits, threat abilities, and phase policies remain owner decisions. No source implementation or assets were created.


## Wave 53 — Client journey, remote protocol, and presentation coverage

Game main checkpoint `fae4bcc9d73f7430225e8618cb3d889e950fb9b0` contains 59 tracked files. Game Research/33 already covers broad Creator Hub engineering and presentation; Research/34 records the client gap. Both Rojo mappings and the tracked source tree remain server-only: no client/shared mapping, HUD, GUI, input controller, animation presentation, or camera/audio controller is present.

Vault Research/71–73 plus descriptive-path engineering, animation, UI/HUD, and gameplay references add detailed design references for the boot-to-return journey, remote families/authorization, Luau/runtime/physics/performance, animation/camera/audio, responsive UI/HUD/input/accessibility, and Survivor/Threat match loops. New API contracts define client presentation ownership and UI/input invariants. These artifacts are Designed only, not Source-authored or Integrated.

Captured platform requirements: RemoteEvent as default asynchronous transport, RemoteFunction only with explicit yielding semantics, UnreliableRemoteEvent only for disposable high-frequency presentation; server-authoritative outcomes; revisioned snapshots; streaming-safe client references; deliberate physics ownership; Animator-based animation loading; markers only for presentation; semantic input abstraction; mobile reserved/thumb zones; and accessibility/localization. The captured Input Action System docs include a BetaAlert, so it is not an unconditional dependency.


## Cross-repository Creator research reconciliation — Wave 53

The latest game main tree at `fae4bcc9d73f7430225e8618cb3d889e950fb9b0` contains 76 tracked files (52 Research docs, 19 server services, 2 bootstraps, 2 Rojo mappings). It includes project-specific Research/35 (client/UI/HUD Bible), Research/36 (animation/audio/VFX Bible), Research/37 (mechanics/system contracts), Research/38 (code audit/risk register), and a descriptive-path engineering deep reference/source audit. Research/23 and Research/24 contain 1,030 visual and 1,020 audio prompt ideas. The game repo remains server-only in source mapping; no client/shared source is present.

Vault The descriptive-path Creator Research Catalog catalogs these cross-repository sources and maps them to Research/71–75. Prompt banks are ideation inputs, not approved or validated assets. The 71–75 documents are designed supplements; they do not imply implementation, asset publication, or visual validation.


## Wave 54 — Lobby snapshot and map-vote projection evidence

Static review of LobbyService, MapVoteService, LobbyPolicy, MultiplayerConfig, and WaitingRoomServer identified exact source projections and client gaps. Lobby snapshot fields: Id, HostUserId, Privacy, Capacity, MapId, State, Revision, Members, CreatedAt, UpdatedAt. Member fields: UserId, JoinOrder, JoinedAt, Ready. Map vote snapshot fields: LobbyId, StartedAt, EndsAt, VoteCounts, Finalized, SelectedMapId. The winner-finalization response differs from GetVoteSnapshot; NoVotes is terminal with no selected map.

New PROJ-001–PROJ-010 include: Lobby Revision increments for lobby mutations but CastVote does not increment it; LobbyNotification does not publish vote counts or vote lifecycle; StartMapVote's delayed finalization is not surfaced as a dedicated completion event; current adapter GetMapVote is the aggregate-count recovery query; timestamps use mixed clock domains (os.clock, os.time, server-local monotonic time); client countdown is advisory; rate defaults are active but provisional. No polling interval, timestamp migration, VoteRevision, or vote push protocol is approved. See Research/73 and the Map Vote Projection Contract.


## Wave 55 — Trend/retention research and latest source inventory

Vault Research/74–79 add cross-platform trend evidence, retention definitions and ethical measurement, separate visual/audio prompt libraries, 2026 signals, and AFTERLIFE design prioritization. Game Research/39–47 add cross-platform evidence, visual/audio quality, retention cohort playbook, and Top 50 competitive profiles through rank 50. The two Research/44 files in the game repository have distinct titles despite sharing the numeric prefix.

Latest game main `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6`: 81 tracked files (57 Research docs, 19 server services, 2 bootstraps, 2 Rojo mappings); no client/shared source. The vault's 1,000 visual + 1,000 audio prompt banks are separate from the game repository's 1,030 + 1,020 prompt banks. No count should be treated as validated design effectiveness.
