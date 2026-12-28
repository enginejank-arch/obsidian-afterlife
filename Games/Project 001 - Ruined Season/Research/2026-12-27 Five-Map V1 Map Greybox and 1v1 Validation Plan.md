# Five-Map V1 Greybox and 1v1 Validation Plan

**Project:** Ruined Season · Project 001  
**Date:** 2026-12-27  
**Status:** Proposed validation plan; not executed  
**Requirement authority:** OD-063 and OD-064  
**Purpose:** Validate that all five maps express the two pillars distinctly and that each full match is viable with one Survivor and one human-controlled controller.

## 1. Validation principles

1. Validate the minimum 1v1 configuration first. A map that only works when Survivors split tasks is not V1-compliant.
2. Test Survivor and controller perspectives separately, then together.
3. Use greybox geometry before final models, VFX or expensive environment dressing.
4. Keep required objective clarity deterministic. Randomization may change resource placement within a safe envelope, but cannot remove all valid paths.
5. Separate usability, encounter fairness, balance, performance, accessibility and technical defects in observations.
6. Do not turn an untested target into an achieved result. Record build, manifest revision, map revision, configuration and test conditions.

## 2. Required scenario matrix

| Scenario | Setup | Pass condition |
|---|---|---|
| Minimum admission | One Survivor + one correct human controller | Match enters Preparation/Active without waiting for a second Survivor or controller |
| Solo critical path | One Survivor completes each required objective sequentially | Every required node can be completed without simultaneous actors |
| Resource depletion | Remove/deny one mandatory-looking cache | Deterministic alternate route exists; graph does not soft-lock |
| Optional omission | Ignore all optional objectives | Extraction readiness remains reachable |
| Ability counterplay | Controller uses each ability under valid conditions | Warning is perceivable and a feasible Survivor response exists |
| Route preservation | Apply every allowed hazard/route ability to candidate paths | At least one complete route to each required interaction and extraction remains |
| Spawn safety | Select each spawn candidate and exercise opening pressure | No immediate unavoidable hit, trap or controller attack |
| Disconnect safety | Disconnect Survivor or controller at each lifecycle phase | Match resolves under the approved disconnect policy; no indefinite hanging state |
| Individual escape | Complete readiness then escape | One user's Escaped state does not rewrite another user's state |
| Accessibility | Mute audio, reduce effects, use captions and alternate input | Critical warning meaning and objective instructions remain available |
| Streaming/mobile | Traverse all route regions on target device tiers | Required state and interaction remain valid when nearby geometry streams in/out |

## 3. Map-specific questions

### Hollow Forest / Warden
- Can a solo Survivor understand the first access clue without searching every part of the forest?
- Does Scent Trace provide useful but non-exact information?
- Can the Survivor identify and avoid/disarm Root Snare?
- Does Pounce reward a correct commitment and create a punishable recovery?
- Does Shadow Step preserve a readable exit cue?

### Forgotten Valley / Tempest
- Can a solo Survivor restore utility and clear the evacuation route sequentially?
- Do waterline and wind cues give actionable direction/timing?
- Can a flood remove one route without removing every route?
- Does blackout preserve objective and hazard readability?
- Are shelter/barrier choices useful but non-mandatory?

### Rookery Fairgrounds / Bellman
- Can a player distinguish a lure from trusted objective/UI feedback?
- Does misdirection create uncertainty without becoming arbitrary?
- Does Ride Reversal leave a route and communicate the changed state?
- Can one Survivor complete the maintenance/power/gate/signal path while being hunted?

### Ashglass Foundry / Breaker
- Are attack lanes, wind-ups and recovery windows legible on mobile and desktop?
- Does cover work consistently without making objective areas safe forever?
- Can one player complete both branches sequentially?
- Do ambient machinery hazards remain separate from and readable alongside Breaker abilities?

### Cinderline Ridge / Wildfire
- Can the player infer changing wind direction?
- Do spot-fire cues show where and when ignition is likely?
- Does smoke retain navigation and objective cues?
- Can firebreak and route branches be completed sequentially?
- Does at least one route and one water/suppression path remain viable?

## 4. Measurement plan

Capture, but do not pre-approve numeric thresholds for:
- time from spawn to first understood action;
- time between objective nodes and total critical-path time;
- route options at each required node;
- number of deterministic acquisition paths for each required item;
- ability telegraph comprehension and response latency;
- successful counterplay rate;
- route/shelter availability under worst legal ability sequence;
- extraction readiness and individual escape completion;
- idle time with no viable Survivor action;
- controller time with no meaningful strategic choice;
- performance frame time, memory, streaming stalls and interaction failures;
- comprehension with audio muted and reduced-effects mode.

Set target bands only after first greybox baselines and explicit owner review.

## 5. Event instrumentation proposal

For authorized production telemetry, consider low-cardinality server events:
- MatchStarted / MatchEnded: MapId, MapVersion, pillar, controller archetype, participant-count bucket.
- ObjectiveStarted / Completed / Failed: ObjectiveId, outcome reason, phase.
- AbilityTelegraphed / AbilityResolved / AbilityCountered: AbilityId, result category.
- HazardActivated / Mitigated / Expired: AbilityId, region ID.
- ResourceCollected / CraftCommitted / ShelterPlaced / ShelterRepaired.
- ExtractionReady / SurvivorEscaped / SurvivorEliminated / MatchForfeit.

Use server-authored values. Do not include raw chat, unnecessary personal data or unvalidated client payload. Roblox custom event data is server-originated; D1/D7/D30 cohorts are based on first-play date and D7/D30 require cohort maturation. Use analytics to investigate patterns, not to claim immediate causal proof.

## 6. Test execution gate

This document authorizes no tests. Before a test is run, separately authorize the scope and environment. Test execution should record:
- exact code commit and manifest/map version;
- server configuration and platform/device;
- participants and roles;
- seed/spawn selection where applicable;
- scenario and expected result;
- raw observations and defects;
- severity/frequency and reproduction steps;
- decision: pass, revise, retest or block.

## 7. Status checklist

- [x] Five map specifications contain a solo completion path and counterplay rules.
- [x] Design-only manifests mark RequiredPlayers=1 on all required objectives.
- [x] Test scenarios defined for all five maps.
- [ ] Greybox geometry authored.
- [ ] Numerical pass criteria established after baseline measurement.
- [ ] Human playtest authorization obtained.
- [ ] Studio/runtime tests performed and evidence recorded.
- [ ] Five maps independently pass the minimum match floor.
undefined

## 4. 1v1 spatial fairness and map-comprehension research extension

This extension complements the existing scenario matrix. It translates qualitative asymmetric-horror developer design commentary into tests for Ruined Season's different 1v1 minimum.

For each valid spawn candidate pair and each map, record:
- first landmark identification and first objective discovery;
- route choice under no pressure and after first controller warning;
- controller's time and route access to pressure each mandatory interaction;
- Survivor's opportunity to disengage/reorient after each counterable ability;
- open-space exposure, cover/sightline breaks and whether cover functions as visually promised;
- chokepoint alternatives and whether a controller can camp the only mandatory passage;
- whether optional detours have a measurable risk/reward rather than being mandatory or pointless;
- whether each map's core mechanic changes player choices rather than merely changing VFX or environment art.

A map variant is not approved for V1 simply because it is visually distinct. It must preserve stable objective IDs, protected volumes, deterministic fallback sources, complete solo paths, extraction routes and the map's signature spatial identity. Keep V1 layouts authored and stable until their baseline is validated.


## 5. Spawn distribution, topology and physical traversal research extension

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

| New test | Scenario | Pass condition |
|---|---|---|
| 11-marker contract | Validate each map template and manifest | Exactly eleven unique direct Survivor spawn BaseParts and matching stable IDs |
| 1v1 spawn rotation | Run repeated 1-Survivor matches on the same map/version | Server-owned reproducible spawn plan exercises every approved candidate over the test set; no client choice; no always-`01` bias |
| Spawn pair sweep | Test each of 11 Survivor positions vs the map's valid embodied Threat start or Environmental Controller opening window | No immediate unavoidable attack, hazard, trap, direct attack lane or inaccessible first objective |
| Full roster spawn | Place all eleven Survivors simultaneously | No overlapping character footprints, unsafe ground, blocked camera or opening exit congestion |
| Abstract vs physical route | Compare route-edge graph, Studio navmesh and actual character traversal | Every required edge physically connects; doors, stairs, ramps, bridges and gaps are usable |
| Route-state matrix | Traverse required paths after each legal ability/hazard state | At least one physical required path and one escape approach remain |
| Interaction exposure | Repeat task interactions from legal controller positions | No single position can permanently camp every approach; measured exposure is recorded |
| Dynamic obstacle recovery | Test gates, rides, freight, flood and fireline changes | Route state and collision agree; a closed path is recoverable and alternates remain usable |
| Navigation streaming | Stream region out/in then revisit routes and objective markers | No stale route/marker, blocked-path desync or interaction reset |

The generator's eleven spawn offsets are provisional layout, not evidence of spacing or safe egress. Test the full group in Studio on each map. No measurements are considered passing until recorded against MapVersion, geometry revision, input, platform and roster.


## 6. Roblox physical topology and hardware test protocol

Reference [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

For every map:
1. Enable Studio Navigation Mesh and Pathfinding Modifier overlays; use an agent configuration matching the Survivor rig.
2. Record unwalkable gaps, unexpected jump links, broken floors, missing ramp/stair connections and regions that are walkable only due to a navmesh approximation.
3. Test route graph edges physically with the actual Survivor rig and input methods.
4. For moving/temporary route blockers, test before/during/after state and assert physical collision agrees with server route state.
5. If any NPC/AI pathing is later added, handle Path.Blocked and recompute when an obstruction is ahead; do not stop for obstructions behind the agent.
6. Repeat key traversals after streaming regions out and revisiting them.
7. Treat Studio emulation as layout/input preflight. Final performance validation uses physical low-end mobile devices and desktop baseline.

Measure spawn-to-first-action, physical traversal, route selection, interaction exposure, blocked-route recovery, full-roster congestion, frame-time distribution, memory, load time, input latency and thermal degradation. No numeric pass threshold is assumed here; approve after baseline evidence is collected.
