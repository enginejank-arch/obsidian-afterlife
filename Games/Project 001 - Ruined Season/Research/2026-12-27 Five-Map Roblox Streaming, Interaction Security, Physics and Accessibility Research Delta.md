# Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Research scope:** Five V1 maps, client/server interaction, dynamic props/hazards, streaming, accessibility, mobile performance and asymmetric map readability  
**Status:** Evidence-backed design requirements and cross-reference update; no code, map assets, Studio tests or playtests performed  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`  
**Research method:** Current Roblox Creator Hub documentation reviewed against the current five-map specifications, map manifests, shared catalog, Codex handoff, client/HUD contract, map-loader/compiler contracts and 1v1 greybox plan. Selected game-developer interviews/official updates were used as qualitative design evidence, not as transferable balance numbers.

---

## 1. Executive findings

This research adds six concrete implementation requirements to the five-map program:

1. **Streaming is a gameplay interaction dependency.** Critical proximity interactions must be authored so their interaction anchor and visual prompt are available when a player is legitimately within interaction range. Gameplay code cannot assume a client has all map parts, markers, attachments or descendants replicated.
2. **World interaction security must be independent of UI properties.** A ProximityPrompt is a presentation/input surface, not authorization. The server must validate the actual character, map context, target ID, phase, role, distance, line of sight where required, item/tool state, idempotency and rate limits.
3. **Gameplay-critical physics cannot be delegated casually.** Unanchored assemblies near players may be client-owned. Objective blockers, gates, timber, attraction mechanisms, hazard props and resource objects need anchored state transitions or deliberate server ownership with measured network behavior.
4. **Network reliability must match semantic importance.** Critical objective/hazard transitions require authoritative, recoverable state delivered over reliable channels. Unreliable events are for transient presentation, not the only record of a hazard, objective, route or escape transition.
5. **Accessibility must consume Roblox's actual preference properties.** Use PreferredTextSize, PreferredTransparency and ReducedMotionEnabled where appropriate; supply readable independent audio groups. Preserve map-critical warnings with symbol/shape/text and visual direction, not color/audio alone.
6. **Map fairness requires repeated evidence, not a single route diagram.** Asymmetric-horror developers describe how map size, visibility, cover, choke points, open rooms and recovery spaces shape the game. These are useful design heuristics, not quantitative rules for Ruined Season. Every map must be tested in its own 1v1 configuration.

## 2. Primary platform evidence and implementation impact

### 2.1 Instance streaming affects interactability

Roblox's streaming guidance says Workspace content can stream in and out according to player position, device performance and streaming settings. It improves join time, memory use and performance, but it changes what a client can inspect.

A particularly important documented behavior: BasePart.Touched, ProximityPrompts, DragDetectors and ClickDetectors do not operate for a player whose client does not have the associated part/model streamed in. Client-side spatial queries (raycasts, overlap queries and bounding-box queries) reflect streamed content only. Server-side queries see the full server world.

**Ruined Season design consequences**
- Do not place a mandatory interaction on a distant object and expect the client to interact with it before it streams.
- Do not assume a client-side raycast proves server line-of-sight or absence of an obstacle.
- Do not send an Instance reference to a client and assume it is already replicated. Send stable IDs and a bounded presentation payload instead.
- Server owns the marker registry and all target resolution. A client-side prompt can be created/removed as the nearby world streams in/out, but the authoritative interaction target remains the stable ID in MatchContext.
- Keep critical interactions close to their actual gameplay region and test route entry/exit and revisit behavior.
- Use Persistent models only for rare, small, specifically justified cases. Roblox warns that persistent models are not intended to circumvent streaming and overuse may reduce performance.
- Do not make the complete map persistent merely to preserve prompts or ambient audio.

**Codex rule:** interaction eligibility must be resolvable by server-side MapId + MapVersion + InteractionId. Client UI must tolerate target stream-in/out. Avoid sending references to streamed Instances in remote payloads.

**Recommended test conditions from Roblox:** minimum StreamingTargetRadius (64), complete traversal, movement between distant regions, teleport/revisit where relevant, and streaming debug overlay inspection. The minimum radius is a stress condition, not the default production setting.

### 2.2 ProximityPrompt security

Roblox documents that:
- Clients can trigger prompt events even if the server has disabled the prompt.
- Clients can locally modify Enabled, MaxActivationDistance, RequiresLineOfSight and HoldDuration.
- Only the Triggered event receives a server-side distance check.
- PromptButtonHoldBegan and TriggerEnded have no server-side distance check.
- Client-triggered interactions must be independently validated and rate-limited by the server.
- Unanchored prompt parent assemblies can be client-owned, allowing manipulation of the part's position to defeat proximity assumptions.

**Ruined Season implementation rule**
- Use ProximityPrompt to expose the current action and input modality, not as proof that a valid action occurred.
- The server checks that the registered interaction is available, that the player is a valid admitted participant in the correct role/state/phase, and that the character is actually in range of the server-owned target.
- Re-check line of sight on the server for interactions that require it; never trust the client's raycast.
- Enforce server-side cooldown/rate limiting and a minimum server-measured interaction duration where the design requires work time.
- Do not rely on PromptButtonHoldBegan/TriggerEnded as authoritative hold-duration evidence.
- The server resolves the stable InteractionId to a known target. Do not let the client send arbitrary Instance references, object paths, CFrames, progress amounts, item quantities or completion flags.
- Use anchored interaction anchors. Decorative prop geometry may be separate and stream independently.
- Treat ClickDetector as non-authoritative. Do not use it as the sole trusted trigger for objectives, pickups, escape or controller actions.

### 2.3 Network ownership and world physics

Roblox's network-ownership documentation says the engine can assign nearby unanchored assemblies to clients. A client with ownership can manipulate physics, position, velocity, rotation and Touched event behavior. Roblox recommends manual server ownership for gameplay-critical objects only when required, and cautions that SetNetworkOwner(nil) can produce jitter.

**Map-specific exposure**
- **Hollow Forest:** Root Snare placement/state, decoy emitter, facility doors and any physical salvage/obstruction. A trap's position/state cannot be determined from untrusted client-owned physics.
- **Rookery Fairgrounds:** Ride Reversal mechanisms, carousel/attraction motion, winch, gate and mirror/lure props. Route collision state must be server-authored and must not shift under a player without a safe transition.
- **Ashglass Foundry:** freight obstruction, hoist, shipping gate, steam vent and Breaker collision/impact proxies. Do not make objective clearance depend on a freely simulated pile of client-owned parts.
- **Forgotten Valley:** structural debris, drainage gates, flood barriers and water-state collision. The waterline visual must correspond to server-owned passability state.
- **Cinderline Ridge:** falling timber, firebreak barriers, water caches, pump and any spot-fire collision/damage proxy. The hazard footprint and route state cannot be decided by an untrusted physical assembly.

**Codex default:** use anchored geometry and discrete server-authored state transitions for gates, obstacles, hazard boundaries, fire/flood fronts and objective props. Only use unanchored gameplay assemblies where physical simulation materially improves the game. In that case, assign/validate network ownership intentionally, and test jitter, latency, collision and exploit resistance. Never use a client-owned physics event as the only proof of damage, objective clearance or extraction.

### 2.4 Remote event reliability

Roblox documents RemoteEvent as reliable and ordered for one connection direction. UnreliableRemoteEvent is neither guaranteed to arrive nor ordered, and is suited to ephemeral/high-frequency presentation updates where a dropped packet does not matter.

**Recommended division**
- Reliable RemoteEvent / authoritative snapshot: interaction accepted/rejected, objective progress committed, route state transition, hazard warned/active/recovered, extraction readiness, per-user escape, inventory transaction result.
- UnreliableRemoteEvent: transient dust/ember particles, cosmetic wind/foliage movement parameters, short-lived non-authoritative ambience variation or continuous cosmetic interpolation.
- Any visual channel using unreliable updates must have a recoverable authoritative snapshot/revision so a client that misses an effect can resynchronize.
- Never rely on a single unreliable packet to tell the player a route is now closed, a flood is active, a fire has spread, a rescue is ready or a player escaped.
- Do not make RemoteFunction a synchronous gate for simple visual updates; Roblox notes that yielding invocation and separate ordering can complicate sequencing. Use server-pushed state updates and bounded intent/result patterns.

### 2.5 Accessibility preference integration

Roblox Accessibility Guidelines document:
- `GuiService.PreferredTextSize` supports Medium, Large, Larger and Largest.
- `GuiService.PreferredTransparency` can make UI backgrounds more opaque for readability.
- `GuiService.ReducedMotionEnabled` signals preference to reduce/remove UI motion.
- The platform exposes separate volume controls for audio categories.
- Symbols alongside color improve color-independent differentiation.

**Ruined Season UI requirements**
- Objective, item, hazard, route and controller labels must reflow at all preferred text sizes. Avoid fixed-size text containers that clip at Largest.
- Avoid using TextScaled as a shortcut where it prevents preferred text-size behavior; validate actual TextService sizing/wrapping.
- Apply preferred transparency to HUD panels so weather, fog, darkness or bright scenes do not lower text contrast.
- Respect ReducedMotionEnabled in HUD movement, screen shake, pulsing, camera motion and animated warnings. Preserve information and timing with static/fade alternatives.
- Separate ambience, music, threat cues, world effects and voice/UI speech into controllable audio groups as supported by the chosen client audio architecture.
- Keep a visual/text warning equivalent for critical audio. For sound deception (Warden/Bellman), make accessibility equivalents fair and avoid revealing hidden private information.
- Use unique shape/icon + label + direction/pattern + optional color for warned/active/recovered route and hazard states.

### 2.6 Performance and streaming profiles

Roblox's current guidance recommends designing for performance, using streaming for large worlds, profiling with MicroProfiler and monitoring frame-time consistency. Official documentation equates 16.67 ms to 60 FPS and 33.33 ms to 30 FPS. The MicroProfiler exposes script, physics, animation and rendering tasks at frame granularity.

The current streaming-techniques guide recommends the following baseline profile for many projects: Improved ModelStreamingBehavior, PauseOutsideLoadedArea integrity mode, StreamingMinRadius 64, StreamingTargetRadius 1024 and Opportunistic stream-out. These are platform recommendations, not a guarantee they are the correct final Ruined Season profile.

**Codex requirements**
- Inspect current Workspace streaming settings before changing them.
- Record current values and why a setting is changed.
- Test map traversal with the smallest stream radius and revisit every major region after stream-out.
- Use MicroProfiler on a representative low-end mobile device and a desktop baseline; record p50/p95 or equivalent frame-time distributions, not only average FPS.
- Profile server heartbeat, physics, script time, instance count, replication and client memory separately.
- Keep ReplicatedStorage lean. Store large map packs and state-specific assets in server storage and replicate/stream only what the player needs.
- Use Persistent model mode rarely and document the reason; prefer streaming-tolerant scripts and small client presentation data.
- Do not set a fixed part-count, triangle count, particle count or draw-call cap without an actual representative test.

## 3. Asymmetric map design evidence — what transfers and what does not

The Texas Chain Saw Massacre development team has described its map design in terms of a mixture of shadows/hiding objects, open rooms, choke-point hallways and reprieve spaces. That project's cited match structure is 3 Family versus 4 Victims; these spatial concepts are useful qualitative evidence, but its population, combat balance and numerical pacing cannot be copied into Ruined Season's one-controller-versus-one-Survivor minimum.

Dead by Daylight's developer map updates describe sightline blockers, clearer walkable-vs-blocking geometry and preserving signature map properties such as size and choke-point location while varying other layout elements. Its developers have also stated map balance remains subject to continuous rebalancing using data and community feedback.

**Ruined Season translation**
- Every region should have a recognizable navigational landmark or environmental "touchstone".
- Alternate routes need distinct tactical costs, not simply a second copy of the same hallway.
- Choke points must be legible and must not become unavoidable spawn/objective/extraction kill boxes.
- Sightline design is archetype-specific: Warden uses readable trace and cover breaks; Bellman needs verifiable sound/reflection cues; Breaker needs attack lanes and honest hard cover; Tempest needs high-ground/elevation literacy; Wildfire needs low-fuel corridors and readable fireline edges.
- A route's tactical value includes openness, visibility, cover, exposure, resource access, hazard susceptibility and escape options.
- Build an authored stable landmark/route skeleton for V1. Do not introduce random layout changes until the fixed route graph and balance are validated. Future variants must preserve objective reachability, protected volumes, fallback sources and each map's signature topology.
- Review both player perspectives and every legal spawn candidate. A map that is fair in average paths but unfair from one spawn pair fails.
- Use match logs and controlled test scenarios to find repeated controller camping, Survivor safe loops, unreachable objectives, false cues and routes that never get selected. Do not make balance claims from developer interviews alone.

## 4. New test requirements for the five-map greybox plan

Add the following to the shared acceptance matrix:

| Test | Scenario | Pass condition |
|---|---|---|
| Streaming interaction | Approach every required interaction at minimum streaming radius; leave and revisit | Prompt appears when its target streams in; server interaction remains stable by ID; no nil-reference or duplicate commit |
| Streamed instance payload | Cause an event while referenced world part is not loaded on client | Client handles stable ID/revision without assuming an Instance reference exists |
| Prompt exploit | Trigger disabled/out-of-range/wrong-phase prompt and manipulate prompt hold settings locally | Server rejects without progress/item/state mutation |
| Client spatial query discrepancy | Client raycast lacks a streamed obstacle or target | Server query decides authoritative LOS/eligibility |
| Network ownership | Try to move/rotate/teleport objective/hazard assemblies from a client | Critical server state and route/collision remain authoritative |
| Touched spoof | Fire/omit client-owned Touched around a pickup/obstruction/hazard | No objective, damage or reward is decided solely by that event |
| Remote loss/order | Drop, reorder or suppress cosmetic hazard packets | Authoritative route/objective/hazard snapshot restores correct current state |
| Controller private state | Inspect client replicas for other role's exact hidden traces/target positions | Only authorized coarse information is replicated to the appropriate controller |
| Accessibility properties | Exercise PreferredTextSize variants, PreferredTransparency and ReducedMotionEnabled | No clipping/hidden labels; hazards remain readable; reduced motion does not remove gameplay information |
| Audio groups | Turn down/mute separate audio categories | Essential objectives remain readable; critical threat/hazard information has approved visual/text equivalents |
| Full traversal stream stress | Complete a loop, enter/leave region, revisit, and test on mobile | No missing interaction, stale visual, duplicate effect or memory spike attributable to stream churn |
| Performance baseline | Profile full encounter and peak hazard/particle state | Frame time, memory and server time are recorded against approved device targets; no unsupported pass claim |

## 5. Cross-reference audit and existing design gaps surfaced

### 5.1 Existing documents that this delta extends

- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]
- [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]]
- [[API Contracts/MapLoader - API Contract]]
- [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]]
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]]
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]

### 5.2 Explicit cross-document gaps for future contract migration

1. The interaction registry reserves stable InteractionIds, but the YAML schema and compiler contract must define how they map to target marker/instance identities and how client prompts bind to them.
2. MapLoader's server marker folders must remain available to the server while clients see only the approved visual/prompt projection. Client prompt stream-out cannot delete or recreate server interaction state.
3. A streamed client may not have a target Instance referenced by a remote payload. Prefer InteractionId, MapVersion, state revision and presentation metadata over Instance references.
4. Current map templates use a physical ThreatSpawn requirement. Tempest/Wildfire need a controller-only anchor/context without inventing an embodied character.
5. Critical movable prop behavior needs a collision/state ownership declaration in the asset manifest (anchored, server-owned physics, or decorative-only).
6. Environmental hazard manifests need reliable state revisions and a snapshot/reconciliation path. Cosmetic particles can be unreliable.
7. Accessibility requirements must be expressed as a versioned profile and mapped to Roblox user preference properties, not left as generic "captions/reduced effects" prose.
8. Current asset inventory distinguishes gameplay props from decorative assets but should include an explicit network/collision ownership field before a production compiler accepts assets.
9. Greybox pass/fail should be checked for all spawn-candidate pairings and all critical route variants, not one preferred path through the map.

## 6. Map-by-map change requests from this research

### The Hollow Forest
- Keep tree/leaf/creek ambience tolerant of stream-out; do not set the full forest persistent just to keep the ambience audible.
- Keep Root Snare's authoritative armed/disarmed state in server data. Client-visible trap model can stream; re-entering a region must not recreate/re-arm a trap.
- Scent Trace evidence must remain server-side or be sent only to the Warden as coarse authorized sector data. Never replicate exact hidden trace positions to the Survivor.
- Validate facility interaction and extraction markers after facility/folder stream-out and revisit.

### Rookery Fairgrounds
- Sound lure state is server-authoritative and has a stable cue identity/revision. A visual/audio lure packet may be cosmetic, but the authoritative lure active/expired state must be recoverable.
- Mirror panels and attraction effects must not fabricate real player state or trusted objective events.
- Ride Reversal must use deterministic server-owned collision/state transitions; never let unanchored ride parts shift the route through client physics.
- Public-light circuit is state-based; stream-in does not replay the repair or duplicate optional completion.

### Ashglass Foundry
- Freight clearing must be server-authored and transactional. Do not rely on client-owned physics piles, Touched or client distance to complete the required route objective.
- Breaker hard cover uses server-known tagged geometry/collision proxies. Client raycasts and decorative meshes cannot grant cover.
- Steam warning/effect state must remain separate from Breaker ability state and is recovered through a reliable snapshot.
- Gate/hoist moving assembly network ownership is explicit; anchored/kinematic state is preferred unless physical simulation is required.

### The Forgotten Valley
- Waterline, passability, flood boundary and route enum are one server-owned hazard-state transition; visual water is a projection, not the source of truth.
- Client water and structural raycasts do not decide safe route or shelter status.
- Grid/blackout state updates reliably; decorative lightning/rain variation may be transient/unreliable.
- High-ground and extraction path must be tested after streaming out and revisiting low-ground regions.

### Cinderline Ridge
- Fireline/fuel-region state and route eligibility are server-owned discrete data; flame/smoke particles are projections.
- Falling Timber must be a registered, server-authorized footprint and resolve through controlled movement/collision; not a client-owned unanchored tree drop.
- Wind direction and active fire region have reliable revisioned state; transient embers/smoke interpolation may use unreliable updates with snapshot correction.
- Firebreak interaction must not depend on freeform client terrain edits or untrusted physics.

## 7. Research confidence and limitations

| Finding | Confidence | Reason |
|---|---|---|
| Streaming changes available client Instances and client spatial queries | High | Current official Roblox Creator Hub technical documentation |
| ProximityPrompt properties/events can be abused client-side and require server validation | High | Official Roblox security guide names exact affected properties/events |
| Unanchored network-owned parts can be manipulated by clients | High | Official Roblox physics/security documentation |
| RemoteEvent vs UnreliableRemoteEvent delivery distinction | High | Official Roblox remote documentation |
| Roblox preference properties for text, transparency and reduced motion | High | Official Roblox accessibility documentation |
| Landmark, sightline, cover, choke and reprieve principles are relevant to asymmetric map design | Medium | Developer interviews and official map update notes; qualitative design testimony |
| Exact ideal map sizes, objective durations, safe-zone footprints, attack windows and hazard values | Unresolved | Requires project-specific greybox measurement and 1v1 testing |
| The proposed interaction/asset registry schema is already implemented | False | It remains a design handoff until compiler/source changes exist |

**Limitations:** No Roblox Studio session, live multiplayer session, code change, performance profile, human playtest, or independent player telemetry was performed for this research delta. External game-developer examples use different team sizes and gameplay economies; no match times, ratios, cooldowns or geometry counts are copied from them.

## 8. External source register

All platform pages below are official Roblox Creator Hub material. Accessed 27 December 2026.

1. Roblox Creator Hub — [Instance streaming](https://create.roblox.com/docs/workspace/streaming). Covers stream in/out behavior, streaming integrity, model modes and persistent model restrictions.
2. Roblox Creator Hub — [Streaming techniques and conversion](https://create.roblox.com/docs/workspace/streaming/techniques). Covers streamed descendant lookup, server/client spatial-query differences, prompt/Touch availability after stream-out and realistic minimum-radius testing.
3. Roblox Creator Hub — [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary). Covers remote validation, ProximityPrompt/ClickDetector/DragDetector abuse, rate limits and interaction ownership.
4. Roblox Creator Hub — [Network ownership](https://create.roblox.com/docs/physics/network-ownership). Covers automatic assembly ownership and server ownership tradeoffs.
5. Roblox Creator Hub — [Network ownership, movement validation and physics](https://create.roblox.com/docs/scripting/security/network-ownership). Covers client authority over owned physics, movement validation and latency-sensitive heuristics.
6. Roblox Creator Hub — [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote). Covers RemoteEvent reliability/order and UnreliableRemoteEvent delivery limitations.
7. Roblox Creator Hub — [Accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility). Covers preferred text size, transparency, reduced motion, color non-reliance and audio volume groups.
8. Roblox Creator Hub — [Performance optimization](https://create.roblox.com/docs/performance-optimization). Covers streaming, memory, frame rate and profiling cycle.
9. Roblox Creator Hub — [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler). Covers task/frame timing and frame-time goals.
10. Gun Interactive — [A New Take on Asymmetry](https://www.guninteractive.com/news/tcsm-new-asymmetry). Developer discussion of role-count-driven map space, hiding, choke points and reprieve; different population model from Ruined Season.
11. The Texas Chain Saw Massacre — [The Maps of Texas](https://www.txchainsawgame.com/hub/the-maps-of-texas). Developer discussion of landmark locations, exploration and authored map storytelling.
12. Behaviour Interactive — [Dead by Daylight September 2023 Developer Update](https://forums.bhvr.com/dead-by-daylight/kb/articles/409-developer-update-september-2023). Examples of sightline adjustment, clearer walkable/blocking geometry and retaining signature map properties across variants.
13. Behaviour Interactive — [Dead by Daylight June 7 2023 Reddit AMA (official forum repost)](https://forums.bhvr.com/dead-by-daylight/kb/articles/391-reddit-ama-june-7-2023). Developer statement that map fairness is iterated using data and community feedback.

## 9. Next research queue

1. Verify current API schemas against map/compiler and actual branch-tip source before any schema migration.
2. Build a per-map streaming/interaction matrix with marker and asset IDs, route crossing points and expected client/server visibility.
3. Define the world-state replication envelope: reliable revisions, snapshots, private fields and ephemeral effects.
4. Measure low-end-device frame time and memory on a greybox with peak hazard/effect load.
5. Test spawn-pair symmetry, path/cover values and sightline bands for the 1v1 configuration.
6. Audit every movable map asset for collision class and network ownership.
7. Audit all warning cues against PreferredTextSize, PreferredTransparency and ReducedMotionEnabled.

**Conclusion:** the five-map designs remain structurally sound, but Codex needs streaming-aware interaction, explicit physics ownership, reliable state reconciliation and platform-preference-aware accessibility requirements before map implementation is safe to scale across all five maps.


## 10. Verified game-source branch snapshot — 27 December 2026

The separate Roblox game repository was re-fetched during this research pass. The selected discovery branch is `enginejank-arch/Afterlife` / `feature/ruined-season-five-map-runtime-foundation`. The latest commit returned by GitHub's recent-commit query for that repository was `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`; file-level blob IDs are recorded below. This is a static GitHub snapshot, not proof of a local Codex workspace or active Roblox Studio MCP session.

| Source file | Blob SHA | Research-relevant observation |
|---|---|---|
| `src/server/Services/MapCatalog.lua` | `e8bc1f7ed9662081b2dd28152bc6fd4a5871f899` | Registers all five V1 MapIds and correctly distinguishes EmbodiedHunter from EnvironmentalSystem; every entry remains RuntimeReady=false. |
| `src/server/Services/MapLoader.lua` | `2fa0f32808f7f6edabbd164262f2673f24a3a6ff` | Calls MapCatalog.IsKnown, but still requires a direct `ThreatSpawn` BasePart and legacy template folders. Controller-only Tempest/Wildfire need an explicit map-context/template contract; template assets are not verified present. |
| `src/server/Services/ObjectiveService.lua` | `6cf58331294e03b98fd484dea1b0fa542c2a438e` | Still accepts only ForgottenValley and HollowForest in InitializeObjectives; receives caller-supplied progress amount after an upstream trusted adapter; keeps match-wide FinalEscapeComplete rather than a per-user escape ledger. |
| `src/match/MatchPlaceBootstrap.server.lua` | `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15` | Constructs admission/profile/monetization services, but not the complete match gameplay composition (MapLoader, ObjectiveService, RoleService, MatchService, MatchRuntimeService and related effect/escape owners). |
| `README.md` | `c8c3e82f6090956450b7b7f6ec471630cc099a1d` | States actual map assets are absent and full MatchPlace gameplay runtime is not integrated. |

**Important correction:** this branch's MapCatalog already registers all five maps. Do not repeat the stale claim that MapLoader's known-map allowlist is only the original two maps. The current blocker is the mismatch between ObjectiveService's two-map objective allowlist, MapLoader's physical ThreatSpawn assumption, absent map templates and absent end-to-end MatchPlace composition.

Re-fetch these files before implementation because branch tips can change. Do not update this note to "implemented" from static source presence alone.
