# Research Addendum — Five-Map Runtime Contracts, Streaming and Navigation

**Document ID:** RS-RESEARCH-MAP-RUNTIME-003  
**Review date:** 2026-12-27  
**Status:** Cross-repository static reconciliation and implementation guidance; no Studio connection, map authoring, runtime test or publishing performed.  
**Scope:** The Hollow Forest, Rookery Fairgrounds, Ashglass Foundry, The Forgotten Valley and Cinderline Ridge.  
**Authority:** Owner-approved V1 map portfolio, OD-061 Art Direction Bible, current gameplay contracts and source repository snapshot.

## 1. Executive conclusion

The five-map portfolio is approved as V1 content scope, but the inspected Roblox source still accepts only two MapIds in several core services. This is a hard integration mismatch, not a map-art task. Codex must not begin bulk map production as though the runtime can already load all five maps.

The map asset pipeline must be designed around one shared, versioned MapManifest contract consumed by map validation, voting, loading, objective initialization, spawn selection, disaster/Threat systems, UI previews and QA. Avoid five independent bespoke loader implementations or duplicated allowlists.

Roblox instance streaming and pathfinding add further constraints: clients cannot assume every Workspace instance is present; models can stream partially unless their streaming mode is configured; and paths can become blocked when streamed geometry appears. Any client-side map interaction, objective UI, navigation hint, map hazard presentation or camera controller must tolerate instances appearing/disappearing and must reacquire them through stable IDs/tags rather than retaining stale Instance references.

## 2. Cross-repository facts confirmed

### Vault authority
The canonical V1 map portfolio specifies exactly five dedicated map/Threat combinations:
- `HollowForest` — The Hollow Forest / Warden.
- `RookeryFairgrounds` — Rookery Fairgrounds / Bellman.
- `AshglassFoundry` — Ashglass Foundry / Breaker.
- `ForgottenValley` — The Forgotten Valley / Tempest.
- `CinderlineRidge` — Cinderline Ridge / Wildfire.

The portfolio requires every map to support exactly one human Threat Controller and at least one Survivor (1v1 minimum); required objectives must be completable solo. No objective may secretly require a second Survivor, voice chat, trading, paid items, simultaneous co-op or a rare drop. RequiredPlayers means distinct lifetime contributors in the existing ObjectiveService semantics, not simultaneous participants.

The Art Direction Bible requires clear actor/Threat silhouettes, route and objective legibility, restrained effects, low-effects/low-graphics fallbacks and gameplay-critical value contrast. Atmospheric fog, weather, smoke, particles and darkness must not conceal objective, escape, hazard, player or Threat telegraphs.

### Game source (static GitHub snapshot, main)
- `src/server/Services/MapLoader.lua` has a two-entry `MAP_IDS` allowlist: `ForgottenValley` and `HollowForest`.
- `src/server/Services/MatchService.lua` has the same two-map allowlist.
- The current static audit records that LobbyPolicy, LobbyService, MapVoteService, MatchService, MapLoader, ObjectiveService and RoleService still have two-map legacy allowlists or map enumeration that must be reconciled together.
- MapLoader expects templates under ServerStorage/AfterlifeMaps, each a Model with SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. It clones the template into Workspace and removes those server-only definition/spawn folders from the visible clone.
- The source README says actual map assets are absent and the full MatchPlace runtime is incomplete.
- The prototype directory is not runtime-integrated and is excluded from Rojo mappings. Do not treat a prototype or vault brief as a live map.
- The current MatchRemoteProtocol is a design draft, not an implemented client/server protocol.

**Implication:** map IDs and contracts must be reconciled in one controlled integration change across every consumer. Adding models alone will not make a map selectable or playable.

## 3. Required MapManifest contract

Codex should create one shared schema and five data-only manifests. Do not duplicate hard-coded map allowlists in each service.

Recommended manifest fields (all IDs stable, validated, and versioned):

| Field | Purpose |
|---|---|
| MapId | Stable canonical identifier; exact case and spelling. |
| MapVersion | Incremented on gameplay-relevant geometry/objective changes. |
| DisplayName | Owner-approved display name. |
| ThreatId / ThreatType | Warden/Bellman/Breaker/Tempest/Wildfire; character vs environmental controller. |
| TemplatePath | Exact server-owned template path. |
| ManifestVersion | Schema version, distinct from MapVersion. |
| SpawnSets | Survivor spawn IDs, Threat spawn ID, safe fallback and validation constraints. |
| ObjectiveGraphRef | Canonical objective graph, dependencies and solo completion proof. |
| ResourceSpawnSetRef | Resource spawn definitions and quantity caps. |
| ShelterZoneSetRef | Shelter IDs, bounds, capacity and access rules. |
| ExitSetRef | Extraction/escape routes, prerequisites and server-owned state. |
| HazardSystemRef | Threat-specific system contract and hazard boundaries. |
| NavigationProfile | Agent dimensions, costs, blocked-path policy, route exclusions. |
| InteractionRegistry | Stable interactable IDs, server-side adapter keys and allowed roles. |
| LandmarkRegistry | Stable IDs for map callouts, UI preview, navigation and telemetry. |
| StreamingProfile | ModelStreamingMode decisions and persistent landmarks. |
| CollisionProfile | Collision group names and expected pairwise collision policy. |
| PerformanceProfile | Measured target device budgets and stress scene identifiers. |
| ArtProfile | Lighting/material/effect profile and accessibility fallbacks. |
| AssetManifestRef | Model, texture, audio, VFX and animation dependencies with provenance. |
| AcceptanceEvidence | Required tests/screenshots/metrics and acceptance state. |

Every map-specific manifest must validate against a shared schema before it is selectable. Unknown fields should be rejected or explicitly version-gated; missing mandatory fields should fail closed with a safe map-unavailable result, not silently fall back to another map.

## 4. Runtime integration order

1. **Canonical IDs and schema:** one MapId registry and schema in shared source; no copied allowlists.
2. **Voting and selection:** MapVoteService consumes the same map catalog; tie/no-vote/disconnect behavior remains deterministic.
3. **Admission and validation:** LobbyPolicy, LobbyService, MatchService, RoleService and ObjectiveService validate against the same catalog. Ensure a map's Threat type agrees with role assignment.
4. **Template validation:** MapLoader validates template path, manifest version, required folders, spawn counts, bounds and references before cloning.
5. **Match composition:** MatchPlace bootstrap constructs MapLoader, ObjectiveService, RoleService, MatchService and their adapters through one composition root with startup gates and cleanup.
6. **World adapters:** each interactable stable ID resolves to a server-owned adapter; no client-provided arbitrary Instance path or authoritative transform.
7. **Client presentation:** map preview, loading card, objective board, HUD and threat telegraphs consume safe snapshots and stable IDs, not hidden server definitions.
8. **Five-map regression:** run 1v1 and full-roster tests, objective graph validation, extraction, disconnects, map load failure and cleanup for every map.

Do not change multiple allowlists independently in parallel. The catalog/schema and each integration consumer require a single owner and one atomic PR/change set with regression coverage.

## 5. Streaming design rules

Official Roblox documentation states that instance streaming loads/unloads Workspace descendants dynamically. This has direct consequences for Ruined Season:

- `Workspace.StreamingEnabled` is a Studio property, not a script toggle. Confirm the live place setting during preflight.
- Default model streaming can load individual parts; a client may see a partial model. Use `ModelStreamingMode.Atomic` for discrete models that must appear complete (e.g. character/vehicle-like assemblies or self-contained interactable rigs), subject to actual testing.
- Use Persistent only for a very small set of landmarks or structures that genuinely must always be present; persistent content increases memory and should not be the default for all objectives.
- PersistentPerPlayer is available for content only selected players need, but verify the precise lifecycle and player membership logic before use.
- ReplicatedStorage does not stream. Keep it lean; large map kits and optional visual assets should not be placed there simply to make them easy to find.
- Do not hold long-lived client references to streamed Workspace instances. Resolve by stable ID/tag on demand, handle nil/removed/re-added instances, and reconnect listeners after stream-in.
- Do not add many replication foci to keep all map content loaded. Each focus adds server streaming work and client memory pressure.
- StreamingEnabled changes what is available on clients at join. Any client code that scans Workspace once at startup is suspect and must be tested with delayed/partial stream-in and stream-out.
- Use persistent data-only map identity/metadata separately from the streamable visual model.

Recommended streaming classification (candidate policy, validate in Studio):
- Persistent: lobby-independent match identity data, map-independent UI assets and only a few essential global anchors if proven necessary.
- Atomic: discrete Threat rigs, Survivor rigs, moving assemblies, self-contained objective machinery whose parts/constraints must arrive together.
- Default: static environment chunks that can stream independently.
- PersistentPerPlayer: only where a concrete private per-player presentation requirement justifies it.

Do not apply streaming modes by blanket rule; measure memory, join time, missing-object behavior and route continuity on low-end devices.

## 6. Navigation and pathfinding constraints

Roblox PathfindingService documentation explicitly warns that streaming can cause paths to become blocked or unblocked as geometry streams in/out. For server-controlled Threat navigation:
- Compute paths against server-visible world geometry.
- Subscribe to path blocked signals and recompute when a relevant waypoint/path segment is blocked.
- Bound retries and use a deterministic fallback (replan, stop/telegraph, or choose a known safe route); never let the Threat teleport through walls or hazards.
- Use map-authored navigation modifiers/costs for water, fire, narrow routes, shelters and non-traversable spaces; ensure those costs are consistent with actual gameplay state.
- Distinguish static geometry blockage from dynamic hazard state. A flood or fire route change must update the authoritative navigation profile and the player-readable route state.
- For client navigation previews or hints, do not compute against object instances that may not be streamed. Use stable coordinates/IDs or server-issued safe route data.
- Validate agent radius/height/jump/climb capabilities against actual corridors, doors, hatches, stairs, bridges and evacuation paths.
- Test route failure, partial obstruction, streamed-in obstacle, moving obstacle, hazard escalation, respawn and network delay.

Threat counterplay is a hard gate: no pathing implementation may grant omniscience, teleportation, impossible tracking or untelegraphed route denial.

## 7. Collision and interaction contract

Build explicit collision groups and test the full pairwise matrix. Do not rely on ad hoc `CanCollide` toggles across generated assets.

Candidate collision classes:
- SurvivorCharacter
- ThreatCharacter
- WorldSolid
- WorldNonBlocking
- Interactable
- HazardVolume
- ProjectileOrThrownObject (only if approved)
- CosmeticOnly
- TriggerOnly

For every interactable, specify:
- stable InteractableId;
- server-owned adapter key and allowed role/phase;
- proximity/range/line-of-sight validation;
- collision/query/touch policy;
- authoritative state and revision;
- prompt presentation text/icon and accessibility label;
- cancellation/timeout/duplicate request handling;
- stream-out/stream-in reacquisition;
- test for exploit-triggered prompt activation at invalid distance.

The client can request intent; the server derives distance, LOS, state, role, costs, progress and success. Do not trust client Instance references, ProximityPrompt activation or client transforms.

## 8. Per-map model and gameplay acceptance

All five maps must pass these shared gates:
- canonical MapId and manifest schema validation;
- one Survivor + one human Threat Controller can start;
- required objective graph completes with one Survivor alone;
- all required resources are reachable and no rare/paid dependency exists;
- objective and escape routes remain understandable under normal and reduced effects;
- Threat counterplay is legible and no false route or misleading landmark is created;
- collision proxies match authored geometry and do not block valid routes;
- doors, gates, hatches, bridges, barriers and extraction points have authoritative state adapters;
- map can load, fail safely, unload and clean up without stale match state;
- streaming partial-load tests do not break HUD, prompts, objectives, pathfinding or character rigs;
- performance stress scenes are measured on target mobile and desktop devices;
- screenshots capture normal, peak-hazard, reduced-effects and low-graphics states;
- all generated/inserted assets have ownership, permissions, provenance and stable registry entries.

### Map-specific technical stress scenes

| Map | Critical stress scene | Required route/counterplay proof |
|---|---|---|
| The Hollow Forest | Dense canopy + research facility interior + Warden trace evidence | Evidence tracking remains local/legible; Survivor has multiple readable route choices; Warden cannot infer hidden player state. |
| Rookery Fairgrounds | Midway sightlines + ride structures + Bellman misdirection props | Visual misdirection never changes actual collision/navigation truth; Bellman signals remain readable. |
| Ashglass Foundry | Dense machinery + gantries + heat/industrial hazard presentation | Heavy attacks are readable; collision proxies preserve traversal; no precision mesh collision everywhere. |
| The Forgotten Valley | Flooded route + bridge/gate + changing water level + storm effects | High ground and evacuation route remain available; flood flow does not trap 1v1 Survivor without counterplay. |
| Cinderline Ridge | Smoke + wind + bounded fire front + firebreak/evac corridor | Smoke does not hide hazard boundary or exit; fire spread is bounded and warned; route remains viable. |

## 9. Codex and agent execution safeguards

- Read this addendum, the V1 Map Portfolio, map-specific specs, Art Direction Bible, runtime audit and current game source before authoring.
- First output a map-by-map GapRegister: approved requirement, source implementation, live Studio evidence, missing dependency, test and owner gate.
- Generate one representative map chunk and one interactive fixture before batch generation.
- Use separate agents for read-only map spec extraction, source dependency audit, asset inventory and performance research. One integration owner controls MapManifest schema, central catalog, map loader, bootstrap and shared UI contracts.
- Do not let five agents create independent definitions of MapId, objective graph or spawn policy.
- Preserve all owner-approved map names, five-map scope and threat identities. No sixth map or renamed MapId.
- Do not claim a map is implemented because its model is generated. Separate CandidateGenerated, Imported, Integrated, Playtested and OwnerAccepted.
- Stop if map geometry conflicts with the approved objective graph, Threat counterplay, solo completion or evacuation design.

## 10. Official references

- Instance streaming: https://create.roblox.com/docs/workspace/streaming
- Pathfinding: https://create.roblox.com/docs/characters/pathfinding
- Model streaming modes and client/server onboarding: https://create.roblox.com/docs/onboarding/developers
- Performance optimization: https://create.roblox.com/docs/performance-optimization/improve
- Performance design: https://create.roblox.com/docs/performance-optimization/design
- Collision groups: https://create.roblox.com/docs/workspace/collisions
- Client-server runtime: https://create.roblox.com/docs/projects/client-server
- Securing client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Security tactics: https://create.roblox.com/docs/scripting/security/security-tactics
- Server authority model: https://create.roblox.com/docs/projects/server-authority

## 11. Cross-reference map

Vault authority:
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Art/Ruined Season Art Direction Bible]]
- [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Model Build Matrix]]
- [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Animation Production Matrix]]
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]]
- [[Production/Ruined Season Model and Animation Production/Codex Start Prompt - Complete Models and Animations via Studio MCP]]

Game source:
- https://github.com/enginejank-arch/Afterlife/blob/main/README.md
- https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MapLoader.lua
- https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MatchService.lua
- https://github.com/enginejank-arch/Afterlife/blob/main/Design/Client/MatchRemoteProtocol.md
- https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/README.md

## 12. Current disposition

- Five-map owner-approved content scope: confirmed in vault.
- Five-map runtime allowlist: not complete in inspected source; two legacy IDs confirmed in MapLoader and MatchService.
- Actual map models: absent according to source README/static audit; not Studio-inspected in this pass.
- MapManifest schema: recommended contract in this addendum; not yet implemented.
- StreamingEnabled and ModelStreamingMode in live place: not verified.
- Pathfinding, collision groups and map interaction adapters: runtime verification pending.
- Map assets generated/imported: none in this pass.
- Playtests/performance captures: none in this pass.
- Owner acceptance of implementation: pending.


## Branch-scope clarification — 27 December 2026

The source status in this earlier addendum's baseline comparison refers to the canonical Afterlife main branch snapshot. A subsequent cross-branch review found substantial five-map catalog, map-loader, compiler, controller, interaction and greybox work in divergent draft branches, especially codex/rs-enforce-five-map-runtime-readiness. Those changes are not merged into main and remain unverified in Studio. Do not read the two-map allowlist statement as proof that no five-map implementation work exists anywhere in the repository. Conversely, do not treat the alternate branch work as shipped or production ready: all five entries still have RuntimeReady=false and TBD version bundles. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Branch Reconciliation Objective Transactions and Runtime Readiness]] for the latest branch, objective, interaction-contract and MatchPlace composition audit.

## MatchPlace composition and event ordering

The deeper service ownership and lifecycle audit is in [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]. Apply it alongside this map runtime/streaming research. In particular, the runtime must consume one compiled objective graph, one canonical participant state service, one Threat orchestration path, and stable server-owned interaction identities across streaming.