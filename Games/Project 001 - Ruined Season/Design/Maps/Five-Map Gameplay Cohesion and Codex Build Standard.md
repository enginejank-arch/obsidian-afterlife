# Ruined Season — Five-Map Gameplay Cohesion and Codex Build Standard

**Scope:** Five V1 map/threat combinations only  
**Status:** Detailed design baseline for Codex; proposals require greybox/runtime proof  
**Parent:** [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]  
**Per-map blueprints:** [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/01 - The Hollow Forest Complete Gameplay Blueprint]], [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/02 - The Forgotten Valley Complete Gameplay Blueprint]], [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/03 - Rookery Fairgrounds Complete Gameplay Blueprint]], [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/04 - Ashglass Foundry Complete Gameplay Blueprint]], [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/05 - Cinderline Ridge Complete Gameplay Blueprint]]

## 1. The five maps must offer five different games

| Map | Unique player skill | Main source of pressure | Survivor's key counterplay | Do not turn it into |
|---|---|---|---|---|
| Hollow Forest / Warden | Trace-reading and route discipline | Physical pursuit and inference | Break trail continuity, use cover/decoy, punish committed attack | Generic dark forest chase |
| Rookery Fairgrounds / Bellman | Cue verification and attention control | Bounded sensory misdirection and attraction route pressure | Verify through stable signatures and choose a different route | Random jumpscare/false UI game |
| Ashglass Foundry / Breaker | Spatial timing and cover reading | Heavy committed attacks | Leave a marked lane, use validated hard cover and exploit recovery | Environmental disaster mode or stun-lock brawler |
| Forgotten Valley / Tempest | Forecasting, infrastructure and elevation | Storm, flood, blackout and structural pressure | High ground, service restoration, drainage and route choice | Monster chase with weather VFX |
| Cinderline Ridge / Wildfire | Fuel graph, wind and fireline planning | Localized ignition, wind and smoke | Water, suppression, connected firebreak and low-fuel bypass | Unbounded realistic fire simulation |

A map mechanic is not unique just because it has a different skin, sound or effect. Each map must change the choices players make.

## 2. Shared match contract

- Minimum roster: exactly one Survivor and one human-controlled map controller. Each required task is solo sequential.
- Scale-up uses the currently approved roster contract; do not infer another maximum or controller ratio in map-specific code.
- Monster controllers are embodied player characters. Tempest and Wildfire are controller-only roles with command interfaces and no accidental humanoid Threat body.
- Each map has its own MapId and versioned content manifest. A running match pins the map and catalog versions at admission.
- Extraction readiness does not equal escape. Every Survivor has an independent escape state and idempotent commit.
- Optional content never gates extraction. No paid entitlement, rare random drop, extra player, voice chat or simultaneous switch is required.
- No map action may permanently destroy every critical route, all shelters or the only remaining mandatory resource path.
- Every controller action has eligibility, warning, active state, response, recovery/expiry and cleanup.

## 3. Shared encounter lifecycle

| State | Survivor experience | Controller experience | Exit condition |
|---|---|---|---|
| Arrival | Safe spawn, map orientation, first objective and first landmark | Controller is admitted and can observe/prepare without spawn attack | Opening protection ends under approved match phase |
| Setup | Collect basic supplies and choose an initial route | Select a legal opening position/region or first action | Survivor reaches first required task area |
| Main objective work | Perform repair/clearance stages and manage resources | Read pressure opportunity and commit a bounded action | Required branches reach their terminal prerequisites |
| Escalation | Complete exposed final preparation and preserve a route | Apply a higher-stakes but still counterable choice | Extraction readiness is achieved |
| Escape | Navigate to marker and commit individually | Make a final legal pressure choice, then recover | Per-user outcome is recorded |
| Results/cleanup | See personal result and match outcome | See controller result | All map effects and per-match state are cleaned |

Do not hard-code a global timer into a map blueprint. A 8–12 minute band is an initial pacing hypothesis only; measure a complete greybox and tune in versioned configuration.

## 4. Spatial and greybox content standard

Every map's greybox must include:
- Exactly eleven unique authored Survivor spawn markers per map, supporting the approved maximum of eleven Survivors. All eleven are validated even in 1v1; the active roster receives a unique subset.
- A physical controller start marker for Warden/Bellman/Breaker, or a controller-only context/anchor for Tempest/Wildfire.
- Named regions with server-owned IDs, unique landmarks and an adjacency/route graph.
- A main route and a viable alternate route to required late-game objectives and extraction.
- A protected opening path and first meaningful interaction volume.
- Protected required-objective, mandatory resource, shelter and extraction volumes.
- Main objectives, optional objectives, resource caches, fallback sources and legal buildable placement zones.
- Server-owned interaction markers and route/hazard state markers.
- Streaming-safe region boundaries and low-detail distant silhouettes.

**Initial content-density target (not final numeric balance):** aim for 6–8 named gameplay regions per map, exactly 11 unique Survivor spawn markers, at least one main loop, two extraction approaches, one primary resource cache plus one deterministic fallback for each mandatory input, and at least one safe recovery/shelter option. If the greybox shows a reason to change a target, record the evidence and update the content revision instead of forcing the count.

## 5. Item semantics and transaction contract

Keep namespaces distinct:

- `ItemId`: inventory object.
- `KitItemId`: inventory kit consumed to place a structure.
- `BuildableId`: world structure definition.
- `RecipeId`: atomic recipe outputting an item or kit.
- `ResourceId`: server-owned resource node definition.
- `InteractionId`: registered player action against a server-owned target.
- `ObjectiveId`: progress node in the map DAG.
- `AbilityId`: server-owned controller action.

**Proposed use semantics for content authoring**
- Electrical component, fuel cell, metal/wood/materials, food/medical supply and water canisters are committed inputs when the objective explicitly installs or delivers them.
- `ITEM_REPAIR_KIT` is a reusable tool requirement for repair interactions; it is not consumed on every repair stage unless the inventory contract explicitly models a charge.
- A placed structure consumes its matching KitItemId exactly once when placement commits. Its BuildableId is the world result; RecipeId governs crafting the kit.
- A noise decoy is a bounded consumable/utility effect and is not the same object as a placeable decoy-emitter kit.
- Recovery supplies use the shared Survivor/combat contract; map-specific props cannot create extra health rules.

**Important schema gap:** current manifests mostly express `itemRequirements`, not separate required-tool, consumed-input and optional-input lists. Codex must propose a versioned manifest/compiler extension rather than guessing consumption. Required runtime compile fails closed until every input has explicit semantics.

## 6. Resource and fallback standard

For each mandatory item:
1. Define a primary server-owned source in a named region.
2. Define a deterministic alternate source that does not depend on a rare random drop.
3. Ensure both paths are reachable by one Survivor and cannot both be removed by one legal controller action.
4. Define whether the source is one-time, regenerating or match-reserved; no shared mutable cache exploit.
5. Define exact yield, capacity, claim identity and transaction semantics in versioned catalog data after inventory contract alignment.
6. Test the match with the primary source disabled, depleted, streamed out on the client and destroyed by an invalid/untrusted request.

No mandatory item should spawn exclusively in an optional high-risk or inaccessible area.

## 7. Route, shelter and hazard invariants

Each map compiler/test suite must calculate or verify:
- Spawn → first objective reachability.
- Each objective's dependency and route reachability.
- Mandatory fallback-source → consuming-objective reachability.
- Every required objective → extraction reachability.
- At least one fully traversable extraction route under every legal combination of map-specific hazard/ability states.
- At least one valid shelter/recovery location where the map design requires one.
- No legal buildable placement intersects a spawn, objective, interaction, hazard warning, critical corridor or extraction protected volume.
- No single controller action permanently disconnects the required graph.

For monster maps, route pressure is temporary and physical; do not let traps or door locks become permanent graph edits. For disaster maps, hazard state may temporarily make a region unsafe; route geometry remains intact and returns to a known state.

## 8. Map state and presentation ownership

Gameplay data is authoritative; visuals project state:
- An objective's world prop changes only after server state transitions.
- Power lights do not imply repair completion unless the power state says Powered.
- Water depth/collision/passability correspond to the flood state.
- Smoke, flame and char are not authoritative proof of safe/unsafe state.
- Attraction rotation cannot change collision while a player is occupying the segment without a safe transition.
- Breaker cover validity is tied to authored gameplay geometry, not the decorative mesh alone.
- Warden trace and Bellman lure data remain private to the relevant controller/interaction rules.

## 9. Shared HUD and presentation

All maps use one consistent HUD hierarchy:
1. Immediate warning or current actionable objective.
2. Current objective progress and named region.
3. Compact map/landmark orientation.
4. Contextual inventory and item feedback.
5. Personal escape/result state.

Context-specific additions:
- Warden: trace feedback to Survivor; coarse evidence only to Warden.
- Bellman: lure/attraction verification and route state.
- Breaker: marked attack lane, impact boundary and valid-cover feedback.
- Tempest: storm phase, wind vector, affected region, waterline and grid state.
- Wildfire: wind, fire perimeter, fuel-region state, suppression reserve and smoke edge.

Progressive disclosure keeps the HUD clean. Touch controls cannot cover the objective prompt; gamepad focus must be deterministic. Every critical cue has a caption/text and visual equivalent. Color alone is never the signal.

## 10. Performance and streaming

Maps should be built from streamable regions and authored distant landmark silhouettes. Keep large models grouped only where they must arrive together; avoid making the entire map one persistent model. Server gameplay logic must not assume a client has a distant Workspace Instance loaded. Server-owned IDs and state survive client stream-in/out.

Do not raise streaming radii or add extra replication foci without profiling. Keep replicated storage lean and load large assets where/when needed.

Roblox technical references for Codex:
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)

These references explain current platform behavior; they do not replace project API contracts or server validation.

## 11. Cross-map acceptance suite

Run the same suite for all five maps:
- 1 Survivor + 1 human controller completes the full required graph.
- Larger approved rosters do not introduce simultaneous gates or duplicate progress.
- Primary mandatory cache unavailable; fallback works.
- Every required item transaction is idempotent and cannot be duplicated or lost on retry.
- Invalid role, wrong phase, stale MapVersion, wrong target, out-of-range action, malformed request and duplicate nonce are rejected.
- Optional objectives remain optional.
- Extraction readiness is separate from personal escape.
- Controller disconnect, Survivor disconnect, no eligible target and cleanup follow approved policies.
- Streaming enabled: gameplay survives client-side region stream-out/in.
- Keyboard/mouse, touch and gamepad prompts match; safe areas and focus order work.
- Reduced-effects and audio-muted modes preserve danger information.
- Server/client performance is profiled on a low-end representative mobile device before final asset density lock.

## 12. What is complete in design and what remains evidence-dependent

**Design-complete once these documents are accepted:** map fantasy, region/route graph, required objective sequence, optional activities, controller action grammar, counterplay, resource semantics, fallback paths, HUD/audio/accessibility, asset inventory, greybox order and adversarial test plan.

**Cannot be declared complete from documentation:** final coordinates, collision dimensions, traversal seconds, network/streaming profiles, final resource yields, ability damage/cooldowns, animation timings, performance thresholds, Roblox asset IDs, live Studio behavior and human playtest outcomes. These require the actual game workspace, approved source/API contracts and measurement. Treat them as evidence-dependent values, not permission for Codex to invent production constants.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] — detailed per-map environment kits, landmarks, interactive props, state variants, audio, VFX, HUD assets, performance and provenance requirements.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]] — full optional objectives, environmental storytelling, risk/reward steps and non-blocking InteractionIds for all five maps.


## 13. Roblox streaming, interaction security, physics ownership and accessibility — 27 December research update

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] before implementation.

**Binding implementation requirements added by this research**
- Every client-facing prompt is a local/presentation surface for a stable server-owned InteractionId. Client stream-out removes only the local affordance; it does not remove or reset server interaction state.
- Remote payloads use stable IDs and revisions, not arbitrary target Instances or hierarchy paths. Server resolves marker/target using pinned MapId + MapVersion.
- All interaction requests are server-validated for admitted participant, role, phase, objective state, target ID, server-measured range, LOS where specified, item/tool semantics, cooldown, rate limit, nonce/idempotency and server-derived progress.
- ProximityPrompt Enabled, MaxActivationDistance, RequiresLineOfSight and HoldDuration are not authorization. Do not use PromptButtonHoldBegan or TriggerEnded as trusted proof of range or elapsed work.
- Client spatial queries are presentation hints. Server queries decide authoritative LOS, cover, hazard overlap and route/placement rules.
- Every gameplay-relevant prop declares collision class, physics ownership policy and state authority. Prefer anchored, discrete server state transitions. Use SetNetworkOwner(nil) only for assemblies that truly require physics simulation and after responsiveness profiling.
- Reliable state events/snapshots carry objective, route, hazard, interaction, inventory, extraction and result revisions. Unreliable events may carry only ephemeral VFX/audio/interpolation whose loss is safe.
- Validate each map under streaming stress: minimum StreamingTargetRadius 64, full route traversal, stream out/in, region revisit and interaction retry. Persistent models are rare exceptions, never a map-wide workaround.
- UI must respect PreferredTextSize, PreferredTransparency and ReducedMotionEnabled; provide text/symbol equivalents and audio category controls.
- Performance claims require MicroProfiler and memory evidence from representative low-end devices.

Do not mark these requirements as runtime implemented until source, Studio behavior and test evidence exist.


## 14. 1v1 map-fairness and readable-topology research integration

Developer interviews from asymmetric-horror projects describe how open rooms, choke-point hallways, hiding cover, sightlines and reprieve locations shape the moment-to-moment experience. Those games use different player counts; their numeric layouts and ratios are not Ruined Season rules. Use their testimony as qualitative design input only. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].

For each map, Codex and level design must now record:
- **Landmark touchstones:** distinct visual anchors at region transitions and at least one long-range silhouette relationship. A map board alone is insufficient.
- **Sightline bands:** record where the controller can see long distances, where cover interrupts vision and where the Survivor can safely reorient. Do not solve every map with identical fog.
- **Open/exposed vs constrained/covered spaces:** alternate these intentionally so tasks create pressure but do not become guaranteed hits.
- **Chokepoint purpose:** a chokepoint can create a decision or pressure window, but must not become the sole unavoidable route to a required objective or escape.
- **Reprieve spaces:** give the Survivor short opportunities to inspect, plan or break immediate pressure. They are not permanent invulnerability zones and must preserve controller agency.
- **Route choice quality:** each alternate route has a deliberate tradeoff in exposure, traversal, resources, information or hazard susceptibility. Avoid a strictly dominant route unless it is explicitly temporary.
- **Spawn-pair fairness:** test every valid Survivor spawn candidate against every legal embodied-controller start/initial pressure position. For disaster controllers, test command selection against every valid spawn and first-action protection envelope.
- **Repeated evidence:** record route selection, time exposed at mandatory interactions, ability counterplay outcomes, controller pressure opportunities, safe-route availability and extraction success. Do not rebalance from a single anecdotal run.

Do not copy Dead by Daylight or Texas Chain Saw match population, chase timings, map sizes, objective counts or numerical balance. Ruined Season's 1 Survivor + 1 controller minimum is its own design constraint.


## 14. Eleven-spawn distribution and 1v1 assignment rule

Research source: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

The standard V1 roster is one human controller and 1–11 Survivors. Each production map has exactly eleven unique Survivor spawn markers. A spawn marker count check is necessary but not sufficient:
- every marker must have safe ground, collision clearance, character footprint separation, camera/orientation, protected opening and first-action egress;
- in a full 11-Survivor match, all eleven are assigned once without overlap or spawn congestion;
- in a 1v1 match, the single Survivor must not always receive marker `01`;
- the server creates a deterministic/reproducible per-match spawn plan and selects a unique subset without replacement for the admitted Survivor count;
- selection is derived from server MatchId/MapVersion seed or other server-owned deterministic plan, never from a client-selected marker;
- record selected marker IDs and spawn-plan revision in match diagnostics so spawn defects can be reproduced;
- a reconnect follows the approved participant-recovery policy; do not silently reroll the user's spawn.

The existing generator places the eleven prototype markers in the first region using a fixed offset ring. Their exact geometry must be reviewed and may be redesigned before a production template. The current A/B marker names in older design specs conflict with the numbered IDs in PR #21 manifests; use a versioned migration/alias report before runtime compile.

## 15. Physical topology is separate from graph connectivity

Every map must pass all three graphs:
1. Objective DAG: logical prerequisites, optional isolation and extraction readiness.
2. Region adjacency graph: abstract authored route edges.
3. Physical traversal graph: actual walkable collision/navmesh and human-character movement.

A connected abstract route graph does not prove that a door, stair, ramp, ledge, corridor, water crossing or dynamic gate is traversable. Use Studio Navigation Mesh visualization and pathfinding diagnostics as one signal; then walk the routes with actual Survivor/controller rigs, input modes and collision/hazard states. Pathfinding must not become a production gameplay authority or substitute for human traversal QA.

The complete spawn, route, exposure, chokepoint, reprieve, pathfinding and per-map fairness protocol is in [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


## 16. Roblox pathfinding and hardware-validation precision

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]] before greybox approval.

- Use Studio Navigation Mesh and Pathfinding Modifier overlays as a physical-topology preflight. Set agent dimensions/jump capability to the relevant rig.
- Keep abstract region adjacency separate from navmesh reachability and actual Survivor/controller traversal.
- PathfindingService returns the shortest path by default. PathfindingModifier costs may assist future AI or diagnostic route-cost tests, but do not define human route balance or replace timed traversal.
- If AI navigation is later added, dynamic route changes must handle Path.Blocked and recompute only when a blockage is ahead of the agent; player traversal still receives separate QA.
- Streaming can change client-computed path availability. The server owns route and hazard state; client path previews are not proof of objective reachability.
- Studio device emulation is a layout preflight, not performance sign-off. Capture real low-end phone/tablet frame time, memory, load time, latency and input behavior; run sustained mobile sessions long enough to detect thermal throttling.


## 17. Three-source catalog parity requirement

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]].

The canonical Obsidian YAML, game-repository map YAML and code-side Luau MapManifestCatalog/SharedCatalog are not yet proven equivalent. PR #21 YAML has 11 numbered spawns/map; PR #35 typed Luau catalog still has two legacy A/B candidates/map; compiler accepts a non-empty unique candidate array but does not enforce count 11. The loader checks template count but does not compare the full ID set to the compiled candidate set.

Before implementation:
- generate the code-side Luau projection from canonical source or enforce full field-level parity;
- require exactly 11 spawn IDs in all three sources and exact template-set equality;
- crosswalk MAT/SUPPLY/TOOL/KIT to ItemId/KitItemId/BuildableId/RecipeId without semantic guessing;
- validate every map-specific item, kit, recipe, resource and buildable reference;
- keep all runtime compile gates fail-closed until owner-approved version and values exist.

## 17. Greybox generator review gate

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]] adds confirmed generator issues and prototype limits. Do not mark greybox review ready until the extraction marker is positioned from explicit final-objective region data; Rookery's shelter candidate is explicit at First Aid Pavilion; opening protection is either implemented by server-owned exclusion rules or visibly treated as review-only; disabled interaction prompts are not mistaken for working objectives; and the flat route strips have been replaced/refined into map-specific physical routes that pass actual character traversal.


# 20. Greybox validator enhancement — implementation requirements

Codex must read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].

The current Studio validator checks abstract region adjacency and one extraction marker count. It does not verify:
1. extraction marker is in the explicit final objective region;
2. exact spawn marker IDs match the map manifest/projection/template;
3. resource/shelter folders and marker identities;
4. objective prompts are enabled or connected to any trusted handler;
5. physical route strips intersect region access surfaces or are physically traversable;
6. spawn grounding, pair clearance, camera/egress or hazard/protection overlaps;
7. route/shelter invariants under abilities/hazards.

Do not broaden the current validator's PASS claim. Add these checks in a versioned validator revision and preserve separate mandatory human Studio traversal and performance gates.


## 19. Objective point/region parity source issue

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]] records three confirmed source defects: the Rookery, Ashglass and Cinderline YAML objectivePoints arrays copy the first objective/region across all six points. Their objective DAGs remain broadly aligned, but the world target points would be misowned/misplaced. Hollow Forest preparation point has an unresolved Radio Room vs exterior antenna region split.

Require a schema distinction between physical InteractionPointId and discrete InteractionId, because a single station can host several sequential interactions. No production map compile should consume these point rows until corrected and parity-tested against the approved blueprint and target marker manifest.


## 15. Physical point and multi-stage interaction registry

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]] — proposed InteractionPointId/InteractionId/ObjectiveId/RegionId/StageId crosswalk across all five maps.
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]] — confirmed YAML point ownership/region defects and unresolved point sublocations.


## 23. Runtime objective source parity — mandatory integration gate

The PR #35 source audit shows that MapManifestCompiler validates the typed Luau objective graph with RequiredPlayers=1, but ObjectiveService independently constructs its active graph from template ObjectiveDefinitions attributes. The MapLoader does not compare the exact graph/attribute set in the inspected branch. Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]].

Do not assume compiler solo checks protect runtime. Use the MatchId-pinned compiled graph as ObjectiveService input or fail closed on a complete objective/template parity check. Verify one Survivor can finish every required objective in a real integration test.


## 18. Multi-stage objective execution

Every required multi-stage objective has an ordered server stage sequence. The current ObjectiveService progress counter does not enforce order; the legacy prompt adapter can add ProgressAmount directly for any active objective point. Production must include an ExpectedStageId/StageOrder owner, atomic item + stage commit, retry idempotency and a sanitized state snapshot. Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]].


## 14. Interaction adapter branch status

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

Both ObjectiveInteractionAdapter and TrustedInteractionAdapter source modules exist in the transaction-port and compiler-integration branches. MatchService is wired to the older ObjectiveInteractionAdapter, not TrustedInteractionAdapter. The compiler branch still lacks Interactions output; the readiness gate only checks the module names. The Trusted adapter's policy and context callbacks are not supplied in the inspected composition. No client gateway is implemented. This is an outstanding integration blocker, not a solved boundary.


## 19. Threat ability runtime and effect-owner reconciliation

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]].

The 21 IDs match the vault, but the implementation source has overlapping orchestration modules. Resolve generic ThreatService versus specialized Monster/Disaster controller service ownership, MatchService phase propagation and AbilityRuntime injection. Author per-ability phase allowlists for Active/Escalation/FinalObjective; clarify Shelter vs MapHazard ownership for structural shock/falling timber; ensure every counterplay interaction is registered. Do not treat an EffectRoute string or catalog entry as implemented gameplay.
