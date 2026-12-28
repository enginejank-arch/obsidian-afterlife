# Deep Research — Ruined Season Five-Map V1 Scope Expansion

**Date:** 2026-12-27  
**Project:** Project 001 — Ruined Season  
**Authority:** Obsidian vault is the single source of truth; this is supporting research, not a replacement for project canon.  
**Status:** Synthesized design research and requirements analysis; no independent human swarm, live gameplay telemetry, Studio verification or playtest was performed.  
**Design scope:** five dedicated maps, three monster/hunter experiences, two player-controlled disaster experiences, every map capable of 1 Survivor + 1 controller.

## 1. Executive synthesis

The five-map proposal is viable as a content architecture only if the two survival pillars are different at the mechanic, UI and content-ownership levels. Merely changing map art while reusing the same hunt loop would weaken the project identity and inflate the amount of content that must be balanced.

The strongest sequence is:
- keep Hollow Forest as the benchmark for sensory pursuit and stealth;
- retain Forgotten Valley as the benchmark for distributed environmental pressure and infrastructure recovery;
- use Rookery Fairgrounds and Ashglass Foundry to diversify monster threat grammar (deception/prediction versus committed heavy attacks);
- use Cinderline Ridge to diversify disaster grammar (fuel/fireline/wind/smoke versus flood/storm/power/structural damage).

The major constraint is the required 1v1 minimum. Every critical objective, resource chain, shelter interaction and hazard-counterplay loop must work for one Survivor. Larger groups may improve efficiency or offer role distribution, but cannot be assumed for core completion.

## 2. Vault research synthesized

The existing vault contains substantial historical and current-facing Ruined Season material: the two-map project overview, two versioned map-manifest drafts, map encounter beat sheets, candidate threat abilities and counterplay, resource/item/recipe/shelter catalogs, objective and interaction contracts, MapLoader/ObjectiveService source, MapManifestCompiler contract, match lifecycle and release-gate audits, device/accessibility work and competitor research.

Important preserved results:
- Forgotten Valley's existing graph is Restore Power → Restore Communications, with Clear Evacuation Route as a parallel branch, then Stage Evacuation and final extraction readiness.
- Hollow Forest's existing graph is Discover Access → Restore Facility → Prepare Extraction → Activate Extraction → final extraction readiness.
- Both use optional side objectives that must not gate the main escape chain.
- Existing threat catalog defines a readable storm kit and a Warden kit with coarse sensory clues, a committed pounce, discoverable snare, directional howl and non-attacking conceal/reposition.
- Existing resource/catalog research explicitly warns against conflating ItemId, BuildableId, KitItemId and RecipeId.
- Current MapLoader only recognizes two MapIds. Its required template shape is fixed, and it does not consume the rich YAML manifest.
- Current ObjectiveService has no complete trusted interaction adapter, stores team-level final-escape completion rather than individual escape, and has fixed interaction ledger caps.
- The official release audit says the V1 is not functional, operational or monetized. Static presence of service modules is not proof of end-to-end runtime behavior.

The new scope does not erase the two-map research. It extends the content layer while preserving current technical gaps and existing stable objective IDs.

## 3. Parallel specialist-lane synthesis

### Lane A — Product identity and player experience

Decision: retain two experience pillars with separate play promises.

Monster survival is a physical predator experience: track, pressure, commit, recover, evade, use cover and finish objectives during opportunity windows.

Disaster survival is an environmental strategy experience: forecast, redirect pressure, maintain infrastructure, manage route/shelter decisions, and evacuate.

Design implication: the Disaster Controller requires a control UI and server-side environmental authority. Giving it a conventional melee avatar would collapse the distinction and conflict with the current MapLoader's singular ThreatSpawn assumption.

### Lane B — 1v1 viability and objective graph integrity

Every required objective should be completable by one Survivor acting sequentially. A graph may include independent branches for route choice, but must never demand simultaneous contributions, two key carriers, multiple switches held at once, or parallel timers.

Current ObjectiveService RequiredPlayers counts distinct contributors over the objective lifetime, not simultaneous participants. Every V1 required node should be configured with RequiredPlayers=1. The UI and manifest should not imply that RequiredPlayers means simultaneous cooperation.

At least one deterministic supply/recovery path must exist for every mandatory item. A single missing random node, trapped resource, destroyed shelter or hazard-blocked route must not soft-lock the match.

### Lane C — Map topology and encounter design

Each map needs landmarks, route loops, protected spawn/first-action spaces, alternate paths, risk-reward resource regions, shelter placement bounds and extraction corridors. The written region graph should be validated against greybox geometry.

The five maps should not all use the same critical-path shape:
- Hollow Forest: linear facility progression with optional exploration and multiple approaches.
- Forgotten Valley: power and route branches that one Survivor can execute sequentially.
- Rookery Fairgrounds: linear utility-to-gate sequence with route deception and alternative paths.
- Ashglass Foundry: two sequentially completable branches converging at the outbound gate.
- Cinderline Ridge: water restoration followed by firebreak and route-clearance branches, then staging.

### Lane D — Threat counterplay and fairness

Each powerful action needs a warning, anticipation interval, bounded active state, counterplay and recovery/expiry. Ability cues must have audio, caption and visual equivalents. No warning should rely on color alone or stereo-only audio.

Monster maps need ability recovery windows so the Survivor can safely advance objectives. Disaster maps need forecast and hazard-boundary cues so the Survivor can change routes or mitigate a threat. No ability may permanently lock the only required route, damage every shelter or chain into indefinite action denial.

### Lane E — Engineering and content manifests

The current MapLoader recognizes only ForgottenValley and HollowForest. It clones templates only after fixed folders/markers exist. MapVersion and catalog versions are not bound into the runtime context. The current ObjectiveService does not validate physical interaction distance, line of sight, phase or world-instance provenance itself; that must be owned by a trusted server adapter.

Before any manifest is production-ready:
- register all MapIds and ThreatArchetypeIds in a versioned catalog;
- author the five map templates and marker hierarchies;
- create a deterministic compiler that rejects all unresolved required values;
- pin the manifest, objective graph and catalogs into MatchContext;
- route environment, character and shelter effects to their owning services;
- split extraction readiness from per-UserId escape;
- resolve disaster-controller role/anchor separately from embodied threat spawn.

### Lane F — Platform, accessibility and analytics

Official Roblox guidance supports instance streaming as a way to dynamically load/unload Workspace content to reduce initial load, memory usage and synchronization. Clients must not assume every distant map instance is loaded at all times. Atomic model grouping should be reserved for objects that must arrive as one unit; Persistent models are intended for rare exceptional cases, not for making a whole map permanently resident. Sources: Roblox Creator Hub, Instance streaming and model streaming references (accessed 2026-12-27).

Official Roblox security guidance warns that client-triggered instances and remotes must be validated on the server. ProximityPrompt properties such as Enabled, MaxActivationDistance and RequiresLineOfSight may be changed by clients; the server must validate eligibility, range, phase, line of sight, target and rate limits. This applies to objective interactions, pickups, switches, build placement and threat abilities.

The shared interface must support touch, gamepad and keyboard/mouse. Every essential threat warning needs equivalent cues independent of audio, color discrimination and high visual effects. The five maps need a low-effects option that preserves hazard meaning and timing.

For post-release evaluation, define server event instrumentation by MapId, pillar, ThreatArchetypeId, outcome and participant configuration. Roblox's retention dashboards use first-play-date cohorts; D7/D30 data is incomplete until the relevant cohort matures. Custom events are server-originated and aggregated, so use them to monitor funnel and counterplay trends rather than claim instant causal results.

## 4. Proposed shared 1v1 acceptance contract

A map passes the 1v1 design gate only if:
1. Match admission accepts one Survivor and one correct human controller.
2. One Survivor can complete every required node in a valid sequence.
3. No objective requires simultaneous contributors or a second role/player.
4. Required resources have deterministic fallback acquisition.
5. The controller can create meaningful pressure with one target.
6. There is no requirement for threat AI takeover or a second controller.
7. Spawn protection and first objective access are valid.
8. Every ability has a feasible counterplay action for one player.
9. One route to extraction remains viable through every allowed hazard/ability state.
10. Individual escape, disconnect, deadline and final outcomes can terminate without a second Survivor.

These are content acceptance requirements. The current code does not yet prove they are implemented.

## 5. Proposed map differentiation matrix

| Map | Pillar | Main pressure | Survivor response | Threat grammar |
|---|---|---|---|---|
| Hollow Forest | Monster | Sensory pursuit and traps | Break trail, decoy, route around, exploit recovery | Tracking inference |
| Rookery Fairgrounds | Monster | Sound/mirror misdirection | Verify cues, avoid staged lanes, choose alternate route | Deception and prediction |
| Ashglass Foundry | Monster | Heavy committed attacks | Read wind-up, dodge lanes, use hard cover | Force and recovery |
| Forgotten Valley | Disaster | Storm/flood/power/structural pressure | Forecast, repair, high ground, shelter, evacuate | Distributed environment control |
| Cinderline Ridge | Disaster | Wind/fireline/smoke/spot-fire pressure | Firebreak, water, clear air, route choice | Spatial fire/wind control |

The table describes design identity proposals, not tested balance.

## 6. Validation plan and metrics

### Greybox metrics

- Spawn-to-first-action time.
- Time between required objective nodes.
- Number of valid routes to each critical node.
- Required resource acquisition path count.
- Critical-route availability under every hazard/ability.
- Threat warning comprehension and response time.
- Successful counterplay frequency by ability.
- Extraction readiness-to-individual-escape time.
- Time spent idle because the player has no viable action.
- 1v1 survivor and controller completion/outcome rates.

Do not use target numeric thresholds until an initial greybox test produces a baseline and the project owner approves the pass criteria.

### Live analytics after authorization

Use server-side event families such as:
- MatchStarted / MatchEnded with map, pillar, configuration and version.
- ObjectiveStarted / ObjectiveCompleted / ObjectiveFailed.
- ThreatAbilityTelegraphed / AbilityResolved / AbilityCountered.
- HazardActivated / HazardMitigated / RouteClosed / RouteRestored.
- ResourceCollected / CraftCommitted / ShelterPlaced / ShelterDamaged.
- ExtractionReady / SurvivorEscaped / SurvivorEliminated / MatchForfeit.

Keep identifiers low-cardinality and avoid raw chat, unnecessary player identifiers or sensitive client payloads. Analyze each map separately before combining them into the two pillar-level cohorts.

## 7. Primary sources and evidence

1. Roblox Creator Hub — Instance streaming: https://create.roblox.com/docs/workspace/streaming  
   Establishes dynamic loading/unloading benefits and client streaming considerations.
2. Roblox Creator Hub — ModelStreamingMode: https://create.roblox.com/docs/reference/engine/enums/ModelStreamingMode  
   Defines Atomic, Persistent and other streaming behaviors.
3. Roblox Creator Hub — Securing the client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary  
   Establishes server-side validation and prompt security requirements.
4. Roblox Creator Hub — Retention: https://create.roblox.com/docs/production/analytics/retention  
   Defines D1/D7/D30 cohorts and maturation.
5. Roblox Creator Hub — Custom events: https://create.roblox.com/docs/production/analytics/custom-events  
   Defines server-side custom event tracking limits and use.
6. Gun Interactive — A New Take on Asymmetry: https://www.guninteractive.com/news/tcsm-new-asymmetry  
   Developer explanation of role count as a determinant of level design, hiding opportunities, chokepoints and pacing.
7. Existing vault Research/91 — versioned Forgotten Valley/Hollow Forest manifest drafts; Research/98 — map encounter beat sheets; Research/58 — threat counterplay catalog; Research/63 — item/resource/recipe/shelter catalog; current MapLoader and ObjectiveService source and contracts.

## 8. Limits and confidence

- High confidence: current source restrictions listed above, because they were verified from current vault source files; static inspection is not runtime verification.
- High confidence: Roblox platform behaviors stated above, because they are documented by official Creator Hub sources accessed 2026-12-27.
- Medium confidence: five-map pillar differentiation as a design structure; it requires greybox/player validation.
- Low/unverified: exact map scale, ability tuning, pacing, population beyond 1v1, asset production cost, session duration and long-term replayability.

No independent human research swarm, player telemetry analysis, Studio runtime session, automated test run or playtest was performed. The work was separated into parallel research lanes and synthesized against the existing vault and official platform sources.


## 8. External developer evidence — asymmetry and minimum-roster risk

### Dead by Daylight — two different player experiences

Behaviour Interactive described its design as deliberately embracing two substantially different games: the killer's stalking experience and the Survivor team's objective/survival experience. Its early hide-and-seek prototype evolved to support a range of horror archetypes, while the developer also described continuing balance changes as the arms race between unique killer powers and Survivor tools. Source: GameDeveloper, 18 August 2016, [Crafting an asymmetric multiplayer horror experience in Dead by Daylight](https://www.gamedeveloper.com/design/crafting-an-asymmetrical-multiplayer-horror-experience-in-i-dead-by-daylight-i-).

**Ruined Season implication:** Keep monster and disaster experiences different at the verb/decision level, not only in theme. Every threat needs a unique action grammar, but every Survivor kit needs a readable answer. This is a design principle, not proof of a balance formula.

### The Texas Chain Saw Massacre — structure drives level design

Gun Interactive explained that it selected a 3v4 structure because multiple members of the family were central to that fiction. Its developer account states that the role structure materially affected level design: cover, open rooms, chokepoints and spaces to recover all had to be considered together. Source: [Gun Interactive — A New Take on Asymmetry](https://www.guninteractive.com/news/tcsm-new-asymmetry).

**Ruined Season implication:** Map geometry must be authored for the approved role structure, and a new threat cannot simply be dropped into the old map without rechecking route density, safe spaces and encounter pressure. For minimum 1v1, this means preserving enough cover and alternate routes for one Survivor, not designing for an absent second teammate.

### Level Zero — small-group monster power can create a harsh solo experience

Doghowl Games described starting Level Zero with a 2v2 concept, then increasing the number of human Survivors because the monster was much stronger than one Survivor. The developer also discussed the social/emotional difference between having someone to share the experience with and facing the monster alone. Source: Unreal Engine, [Inside Level Zero's war-torn game development](https://www.unrealengine.com/developer-interviews/inside-level-zero-s-war-torn-game-development?lang=en-US).

**Ruined Season implication:** This is direct counter-evidence to assuming that 1v1 will automatically be enjoyable or balanced. OD-064 makes 1v1 a required supported configuration, so the design must prove the solo experience with shorter/solo-scaled objective workload, meaningful but fair controller action choices, recovery windows and individual escape. The evidence does not authorize a larger minimum or permit the game to require a second Survivor.

### Reconciled conclusion

These developer accounts do not reveal a universal correct player count. They show that population, threat power, map geometry, team emotion and balance are tightly coupled. Ruined Season's approved approach is therefore:
1. Treat one Survivor plus one human controller as a hard V1 support requirement.
2. Keep maximum roster and larger population ratios unresolved.
3. Greybox the 1v1 experience on each map before committing to larger-team scaling.
4. Do not borrow competitor player counts as a default.
5. Separate controller experience quality from win-rate balancing; both roles need a meaningful match even when their outcome is a loss.



## Draft source update — 27 December 2026

The current draft source audit corrects several claims made by this earlier scope expansion:
- MapCatalog already contains the five canonical MapIds.
- PR #24/#35 contain mode-aware ThreatSpawn/ControllerAnchor logic and eleven spawn markers.
- PR #34/#35 contain a fail-closed typed Luau manifest compiler.
- The PR #35 ObjectiveService already records per-user escape operations; PR #36 adds a canonical SurvivorStateService.

These are draft branches, not a merged or verified runtime. All five maps remain design-only/not runtime-ready; the full MatchPlace composition and Studio evidence remain outstanding. See [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]].
