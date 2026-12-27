# Ruined Season — Experience Blueprint and V1 Design Roadmap

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-DESIGN-BLUEPRINT-001 · **Version:** 1.0  
**Status:** Creative synthesis; detailed mechanics are proposals, not owner approvals.  
**Authority:** OD-063 and OD-064 approve five-map/two-pillar scope and the 1 Survivor + 1 human-controller floor. All other policies remain with their canonical decision registers.  
**Implementation boundary:** Documentation only. No source, balance, asset rights, testing, Studio work, playtesting, monetization, publishing or deployment is authorized here.

## 1. Product premise

**Player promise:** Read the threat. Change the plan. Get out.

Ruined Season is an asymmetric survival game where danger is always directed by a human player, but the form of that danger changes. In Monster Survival, the opposing player is an embodied hunter. In Disaster Survival, the opposing player directs a bounded environmental system. The Survivor's shared fantasy is to interpret danger, make consequential choices and earn an escape.

The differentiator is not simply "asymmetric horror". It is **two different survival grammars under one recognizable player promise**. If both pillars reduce to running from an attacker while holding objective prompts, the product distinction has failed.

## 2. Experience principles

1. **Vulnerability with agency:** danger is credible, but the Survivor always has a legible decision or response.
2. **Readable uncertainty:** players may not know the next move, but should understand the signals and why an outcome occurred.
3. **Earned reversals:** route choice, deception, repair, cover or a well-timed response visibly changes the situation.
4. **Asymmetric agency:** the controller has meaningful strategic choices; the Survivor has real counterplay.
5. **A complete match story:** orientation, discovery, pressure, turning point, extraction readiness and individual outcome form one coherent arc.

### Counterplay lifecycle

Every powerful ability or hazard follows **Signal → Anticipation → Commitment → Effect → Recovery/Expiry → Cleanup**. Signals must have visual and text/caption equivalents; color or stereo-only audio cannot carry essential meaning. An effect cannot permanently close the only required route, erase every shelter or chain into indefinite action denial.

### Minimum-roster invariant

The approved V1 floor is one Survivor against one human controller. Each required objective must be sequentially completable by one Survivor. No required step may depend on simultaneous switches, a second key carrier, trading, voice chat, paid items or a unique random drop. Optional tasks never gate escape. OD-060 remains the authority for larger rosters, ratios and additional simultaneous controllers.

## 3. Five map identities

The roster below is approved scope. The detailed design directions are creative proposals and require greybox validation.

| Map | Controller | Core verbs | Distinctive decision |
|---|---|---|---|
| Hollow Forest | Warden | Read / mislead | Break the trail, plant a decoy, or exploit the hunter's commitment window? |
| Forgotten Valley | Tempest | Forecast / restore | Stabilize a service now or preserve a safer evacuation route? |
| Rookery Fairgrounds | Bellman | Verify / reposition | Is this cue trustworthy, and what is the cost of following it? |
| Ashglass Foundry | Breaker | Read / punish | Can a heavy attack be baited into a bad lane, creating a recovery window? |
| Cinderline Ridge | Wildfire | Shape / evacuate | How can a fireline be prevented from controlling every route? |

### Hollow Forest — the reference hunt

The Warden should feel patient and observant, not omniscient. It infers a coarse recent activity sector; it does not track exact player positions through walls. The Survivor can alter route rhythm, leave a false trail or use a noise decoy. Traps and repositioning have discoverable tells. The map's facility, clearings and extraction approach must remain navigable even in darkness and fog.

**Creative test:** can a first-time Survivor explain what clue the Warden followed and what action could have broken the trail?

### Forgotten Valley — the infrastructure crisis

The Tempest directs weather, water and infrastructure pressure through a controller-only command context. The Survivor reads forecasts, chooses which service to restore, protects supplies and maintains a route to evacuation.

**Creative test:** a persistent weather board communicates current front, affected region and next pressure window without exposing every controller choice. Blackout may change utility affordances but never hides authoritative objectives or essential danger cues. Avoid stacking multiple independent hazards into unreadable noise.

### Rookery Fairgrounds — the unreliable signal

The Bellman uses sound, reflections and staged route cues. The Survivor verifies signals against reliable landmarks and authoritative interface state.

**Creative test:** define a strict truth hierarchy. The Bellman may misdirect diegetic sounds, reflections and optional points of interest, but must not falsify objective state, extraction state, player status or critical warnings. Each deception family has a learnable rule and a second-channel verification path. If every cue can be fake, no cue is useful.

### Ashglass Foundry — the committed force

The Breaker creates pressure through heavy committed attacks and dangerous industrial routes. The Survivor reads the wind-up and attack lane, uses cover or movement, then exploits recovery.

**Creative test:** industrial machines create predictable opportunity cycles—temporary access, heat exposure or cover changes—after unmistakable tells. Attacks must remain readable under latency, touch controls and mobile camera constraints; geometry cannot make a dodge impossible.

### Cinderline Ridge — the moving fireline

The Wildfire directs bounded fire and smoke pressure through wind, fuel, suppression and route planning. Fuel geography is the strategic language: prepared ground, cleared lines and water access change the legal spread envelope.

**Creative test:** propagation is deterministic enough to validate and cannot soft-lock required objectives. Wind shifts are forecast and bounded; smoke edges preserve landmarks and objective readability. Mandatory suppression resources have deterministic fallback acquisition.

Detailed map IDs, graphs, items, abilities and regions remain in the five map specifications and versioned manifests, not duplicated here.

## 4. Role and match loops

### Survivor
Orient → investigate → prepare → commit to an objective → respond to pressure → recover/reposition → complete extraction prerequisites → escape individually.

### Embodied hunter
Read coarse information → choose an approach → pressure a region → commit to a telegraphed ability → exploit or recover → reposition. Warden, Bellman and Breaker differ in information and commitment grammar, not merely names and animations.

### Disaster controller
Read forecast/map state → select a legal region and bounded effect → commit a charge/opportunity → observe the Survivor's response → re-plan. Tempest is a weather/water/service network; Wildfire is a fuel/wind/fireline system. Neither role is assumed to have a physical monster body or melee weapon.

### Shared match beats
| Beat | Survivor | Controller | Proof |
|---|---|---|---|
| Arrival | Safe spawn, first action, visible landmark | Clear role and controls | No second-player wait or unavoidable opening hit |
| Survey/setup | Gather clue/supply, choose route | Read state, choose early pressure | Both sides have useful action |
| Main pressure | Progress a branch and counter | Create bounded, telegraphed pressure | Objective work and counterplay coexist |
| Turning point | Unlock route or alter situation | Reassess options | State change is legible |
| Extraction preparation | Complete prerequisites | Contest without hard lock | One complete route remains available |
| Readiness/escape | Readiness then per-user escape | Pressure only within remaining legal options | Readiness is not personal escape |
| After-action | Understand one success/failure | Understand one pressure/counter outcome | Feedback is factual, not blame or hidden skill rating |

The map research mentions an 8–12 minute tuning band. It is a proposal only, not an approved match timer. Baseline actual traversal and objective time before selecting a duration.

## 5. Objective, resource and fairness rules

- Required objective nodes form a validated directed graph and are solo-completable.
- Optional rescue, research, beacon or cache content adds contribution/lore but never gates extraction.
- Required resources have at least two acquisition paths or an approved deterministic recovery.
- Keep ItemId, KitItemId, BuildableId, RecipeId, ResourceId, ObjectiveId and AbilityId as separate identity classes.
- A kit item is not its world structure. Placement is server-authoritative and validates footprint, region, obstruction, capacity, exclusion volumes and phase.
- Structures grant temporary tactical options, not invulnerability, permanent invisibility, a paid route key or a way to block extraction.
- Pin map and catalog versions for a prepared match; never hot-swap rules inside a running match.
- The shared catalog remains design-only. Proposed IDs and recipes with TBD inputs are not approved balance or production grants.

## 6. Replayability and progression hypotheses

### Incident Conditions — future proposal
A future content layer could introduce named, versioned incident variations (weather pattern, power state, wind direction or resource distribution). Each modifies a small declared set of systems. A compatibility matrix must validate objective reachability, fallbacks, accessibility cues and extraction route invariants for every allowed combination. Conditions are visible before a match and pinned to its version. This is not current V1 scope.

### Field Dossier — future proposal
A mastery record could track maps encountered, counterplay learned, recoveries performed and optional evidence discovered. Candidate rewards are expressive (call signs, profile frames, radio treatments, insignia, introductions), not combat power. Persistent progression and reward schedules need separate owner review.

### Incident Files — future proposal
Small narrative clue sets, map challenges and cosmetic themes may create reasons to return. Avoid forced daily attendance, unrecoverable missed-day progression or content that invalidates prior learning. No season cadence, pass or paid track is approved.

## 7. Narrative direction candidate — The Last Dispatch

**Optional creative proposal; not canon and not approved art direction.**

One possible world frame is an emergency response network called **The Last Dispatch**. Each map is an incident zone where a local warning/response system has failed or become unreliable. Survivors reconnect field systems and try to reach evacuation. The controller is the human force shaping the incident—an intelligent hunter or an environmental director.

The frame links five varied places without requiring every controller to be a supernatural monster. Map evidence and field recordings deepen the story, but never gate the core objective chain. The name, timeline, factions, identities and cause of the incidents remain open.

## 8. Onboarding, HUD and accessibility

- A short role card explains the fantasy and one essential control.
- Start in a safe orientation pocket with a visible landmark and first useful action.
- Introduce the first threat cue at low risk; do not stop play for a long tutorial.
- Give visible feedback when the first action changes the world.
- Keep required/optional objectives and extraction readiness distinct on the match board.
- Controller onboarding teaches legal targets, effect envelope, cue lifecycle and recovery.
- Preset pings and the map board communicate essential intent without voice chat.
- Objective state, phase, player state and critical warnings are always truthful. Deception belongs to diegetic cues, not the authoritative UI.
- Critical warnings have visual and caption equivalents; color is never the only channel. Reduced-effects/motion settings preserve timing and meaning. Support touch, gamepad and keyboard/mouse where the device decision requires it.

## 9. Measurement plan

Measure by map, pillar, role, roster configuration, device, latency, first-play cohort, acquisition source and party context. Do not compress the game into one win rate or retention number.

| Layer | Questions | Measures |
|---|---|---|
| Promise | Did the player understand the offer? | Play-through, expectation comprehension, acquisition mix |
| First session | Was the first action understood? | First-play bounce, time to first understood action, role comprehension |
| Core loop | Was there agency and counterplay? | Objective progression, telegraph response, route availability, no-action idle time |
| Outcome | Did the match resolve correctly? | Completion, disconnects, individual escape, result delivery |
| Return | Did players choose to return? | Mature D1/D7/D28-D30 cohorts, play days, qualified sessions |
| Social | Does co-play add value? | Intentional co-play, party return, friend joins |
| Reliability | Does it work across devices/network? | Crashes, load/streaming stalls, failed interactions, latency disputes |
| Trust/economy | Are optional offers safe and clear? | Grant recovery, refunds/complaints, cosmetic use after policy approval |

Roblox Home Recommended for You signals use organic Home-acquired cohorts; keep those separate from ads, search, direct links, friends and creator traffic. Custom events are a compact diagnostic layer, not a transaction ledger or real-time substitute. Do not set numeric targets before a verified vertical-slice baseline. No causal claim from a simple before/after comparison.

## 10. Ordered development roadmap

**Gate A — close experience/ownership ambiguity:** align decisions and contracts for participant state, disconnect, escape, outcomes, objective failure, controller role context and durable record ownership. Approve one bounded vertical-slice brief.

**Gate B — prove the match can run:** compose MatchPlace, admission/readiness/cleanup, trusted interactions, atomic gameplay transactions, survivor/controller state, objectives, extraction readiness, per-user escape, results, rewards and return. Verify the minimum 1v1 lifecycle.

**Gate C — validate one vertical slice:** choose the reference map based on source readiness, geometry and owner priorities; Hollow Forest is a candidate, not a selection. Include greybox routes, one full objective chain, resource fallback, one threat action, HUD/accessibility, escape/result and versioned 1v1 tests.

**Gate D — expand all five maps:** complete remaining archetypes, implement disaster controllers as command-only roles, finish catalog/manifest references and test route/fallback/streaming/accessibility invariants on each map.

**Gate E — release readiness:** finish client, persistence, safety/moderation, privacy, operations, support, asset rights, monetization policy and reproducible tests. Release only after canonical gate evidence and owner sign-off.

No gate is complete because its document exists. Each requires the named artifacts and evidence.

## 11. Decision boundary

| Topic | State | Authority |
|---|---|---|
| Five maps/two pillars | Approved scope | OD-063 |
| One Survivor + one human controller | Approved minimum | OD-064 |
| Larger roster/ratios | Pending | OD-060 |
| Art direction | Pending | OD-061 |
| Shared material-library ownership | Pending | OD-062 |
| Exact timer, win conditions, disconnect/rejoin, downed/revive | Pending/proposed | Owner register |
| Detailed map fiction, abilities, objective specifics | Proposal and validation | Map specs |
| Items, recipe inputs, yields, costs, cooldowns, damage | TBD | SharedCatalog / owner register |
| Incident Conditions, Field Dossier, Incident Files, The Last Dispatch | Creative proposals only | Future review |
| Runtime, tests, playtest, release | Not authorized/verified here | Source and release authorities |

## 12. Canonical references

- [[Games/Project 001 - Ruined Season/Design/README - Project 001 Design Index]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Development Intelligence/Deep Research - Ruined Season Product Positioning and Experience Research 2026-12-27]]

## Change history
| Date | Change | Authority |
|---|---|---|
| 2026-12-27 | Initial experience synthesis, map differentiation and staged V1 roadmap. Approved scope unchanged. | OD-063 / OD-064 |
