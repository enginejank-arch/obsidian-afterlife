# Map Specification — The Hollow Forest

**MapId:** HollowForest  
**Project:** Ruined Season · V1  
**Pillar:** Monster survival  
**Controller:** The Warden (human-controlled hunter)  
**Status:** Existing graph retained; expanded map spec proposed; not runtime-ready  
**Sources:** Existing Research/91 map manifest draft, Research/98 encounter beat sheet, ThreatService candidate catalog and source MapLoader/ObjectiveService contracts.

## 1. Player promise

The Survivor enters a moonlit research forest and must uncover access to an abandoned facility, restore its systems and prepare an extraction route while a patient, intelligent predator reads traces of activity. The Warden is dangerous because it anticipates, pressures and commits—not because it sees the Survivor through every wall.

This map is the reference monster-hunt experience. Its identity is stealth, route discipline, sensory uncertainty and committed pursuit.

## 2. Region plan

| RegionId | Purpose | Risk profile | Key gameplay content |
|---|---|---|---|
| HF_FOREST_EDGE | Arrival/orientation and first supplies | Lower | Trail signs, first resource caches, initial access clue |
| HF_DEEP_WOODLAND | Risk/reward traversal and Warden hunting ground | High | Decoy materials, traps with discoverable tells, alternate trails |
| HF_FACILITY_EXTERIOR | Access and landmark transition | Medium | Service entrances, exterior power and cover |
| HF_FACILITY_INTERIOR | Required repair space | High but legible | Power/control rooms, medical/utility caches |
| HF_UNDERGROUND_FACILITY | Optional high-risk exploration | High | Research evidence and alternate resource fallback |
| HF_SHELTER_CLEARINGS | Temporary recovery and concealment | Variable | Legal shelter placement, sightline breaks |
| HF_EXTRACTION_CORRIDOR | Final approach | High | Extraction marker and protected traversable corridor |

Required regions must connect as a loop, not a single dead-end corridor. The extraction corridor must have a second approach or emergency bypass. Optional underground exploration must never be required to finish the match.

## 3. Spawn and opening plan

- Provide multiple authored Survivor spawn candidates in the forest-edge/clearing band; select one server-side per match from the safe candidate set.
- The Warden start is in a concealed den/woodland start pocket with no direct spawn-to-spawn line of sight and no immediate pounce path into the Survivor's opening interaction.
- Spawn exclusion volumes protect the opening route, first objective interaction and first safe orientation moment from traps and active abilities.
- The Warden can move during the opening only under the approved preparation/phase rule; no surprise damage before the Survivor can read the first warning.
- Exact coordinates and spawn counts remain TBD until greybox traversal tests.

Suggested marker IDs: HF_SURVIVOR_SPAWN_EDGE_A, HF_SURVIVOR_SPAWN_EDGE_B, HF_WARDEN_START_DEN, HF_EXTRACTION_MARKER_01.

## 4. Required objective graph

| ObjectiveId | Objective | Dependencies | Solo requirement | Design notes |
|---|---|---|---|---|
| HF_DISCOVER_ACCESS | Discover facility access | None | One Survivor | Find and reveal a valid entry route; not a paid/key-only lock |
| HF_RESTORE_FACILITY | Restore facility systems | HF_DISCOVER_ACCESS | One Survivor | One required repair path with deterministic fallback components |
| HF_PREPARE_EXTRACTION | Prepare extraction equipment/route | HF_RESTORE_FACILITY | One Survivor | Gather and install the required earnable components; no simultaneous helper |
| HF_ACTIVATE_EXTRACTION | Activate the map's extraction system | HF_PREPARE_EXTRACTION | One Survivor | Server-authorized activation; exact extraction fiction still requires content approval |
| HF_FINAL_ESCAPE | Extraction readiness | HF_ACTIVATE_EXTRACTION | Individual escape handled separately | This node means the escape marker becomes usable; it does not mean a player has escaped |

Optional nodes:
- HF_RECOVER_RESEARCH — narrative evidence and contribution only.
- HF_ESTABLISH_SAFE_ROUTE — optional route improvement after access discovery.

Every required objective has RequiredPlayers=1 in the design-only manifest. RequiredProgress, exact item quantities, durations and phase limits remain TBD. One Survivor must be able to perform all objective steps sequentially. No objective uses simultaneous switches or a second-person gate.

## 5. Warden behavior and counterplay

The Warden is a physical hunter. Abilities must be activated by the server after validating role, phase, target, resource/cooldown budget and effect identity.

| AbilityId | Fantasy / function | Warning | Survivor response | Hard limit |
|---|---|---|---|---|
| HF_SCENT_TRACE | Brief broad recent-trail sector | Directional scent/tell and temporary sector cue | Break route predictability, pause, use a decoy or change elevation | Never exact persistent tracking or wallhack |
| HF_POUNCE | Committed gap-close attack | Distinct body wind-up, launch tell and attack lane | Sidestep, use cover, bait the commitment | Miss creates a readable recovery window |
| HF_ROOT_SNARE | Limited route trap | Ground/root disturbance and visibility | Spot, disarm or route around | Cannot occupy protected spawn, objective or extraction marker volumes |
| HF_ECHO_HOWL | Infer a rough recent activity sector | Directional wind-up and audio/visual equivalent | Stop noisy action, decoy or reposition | No exact position reveal; no voice-chat dependency |
| HF_SHADOW_STEP | Brief reposition/concealment | Entry/exit cue with directional clue | Watch exit, reposition and punish recovery | Cannot deal damage while concealed; reveal/attack transition is telegraphed |

Warden AI is not a V1 replacement controller. Disconnect behavior follows an explicitly approved threat-disconnect policy; it must not silently become AI control.

## 6. Resource and structure plan

Reuse the current candidate item families: wood, scrap, metal, cloth, food, medical supplies, electrical components, fuel, repair kit, medkit, research sample and noise decoy. The exact ItemId definitions and their ownership/use rules must be resolved through the catalog crosswalk before production.

Resource placement:
- HF_FOREST_EDGE: low-risk wood/cloth/basic supplies.
- HF_DEEP_WOODLAND: limited decoy materials and higher-risk salvage, with at least one fallback supply source.
- HF_FACILITY_EXTERIOR: scrap and facility repair components.
- HF_FACILITY_INTERIOR: medical/cloth and electrical components.
- HF_UNDERGROUND_FACILITY: optional high-risk research/electrical components.
- HF_SHELTER_CLEARINGS: approved buildable placement only.
- HF_EXTRACTION_CORRIDOR: no shelter or buildable may obstruct the marker or its approach.

Candidate buildables: BUILDABLE_CONCEALED_SHELTER, BUILDABLE_NOISE_DAMPENING_SCREEN, BUILDABLE_DECOY_EMITTER and BUILDABLE_ROUTE_MARKER. Each must map to a separately defined KitItemId and RecipeId. Structures provide temporary tactical advantages, never invulnerability or permanent invisibility.

## 7. Extraction and escape

HF_FINAL_ESCAPE records extraction readiness only. Once ready, the server validates each Survivor against HF_EXTRACTION_MARKER_01, their current participant state, phase, map version and eligibility. Escape is committed per UserId by the dedicated escape owner. Do not infer personal escape from ObjectiveService's legacy match-wide boolean.

The exact physical extraction prop/fiction remains a named content decision, not an assumed vehicle, lift or gate.

## 8. Solo 1v1 acceptance tests

- One Survivor can discover access, restore the facility, prepare/activate extraction and individually escape without a second player.
- One Warden can create meaningful pursuit and use every kit ability without a second threat or population-dependent resource.
- The opening is not spawn-campable; the first cue is perceivable without voice chat.
- Scent Trace and Echo Howl return coarse, temporary information only.
- Pounce can be dodged or escaped using route/cover, and has a punishable recovery.
- Root Snare and Shadow Step cannot permanently lock the critical path.
- Optional research and safe-route objectives never gate escape.
- Critical cues are captioned and have visual equivalents; color is not the only warning channel.

## 9. Greybox and validation criteria

Measure spawn-to-first-action time, path-time between required nodes, route choice distribution, Warden contact opportunities, ability warning-to-effect window, counterplay success and extraction approach safety. Do not commit exact values before a greybox and controlled test. Test keyboard/mouse, touch and gamepad; test low-effects and caption-only cue comprehension.

## 10. Unresolved content values

Map dimensions, coordinates, lighting/fog settings, spawn count, resource counts/yields/respawn, required progress, inventory capacity, recipe costs, shelter footprints/health, Warden energy/cooldowns/range/damage, exact extraction fiction, asset IDs, animation/audio/VFX timing and MapVersion remain TBD.

**Implementation status:** design specification only. Current MapLoader supports the MapId but no approved map template or manifest compiler integration exists. Current ObjectiveService still needs trusted interaction, version pinning, ledger strategy and per-player escape integration.

## Owning Threat art bible
[[Art/Threat Bibles/Warden — Threat and Character Art Bible]] — silhouette, anatomy, trace-reading poses, attack tells, materials, animation, VFX/audio and Roblox production requirements.

## Codex gameplay implementation handoff

The complete map-specific gameplay loops, mechanics, controller counterplay, HUD/accessibility requirements, shared runtime rules and phased Codex execution prompts are maintained in [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]. This handoff supplements this map's region/objective/ability specification; it does not mark the map runtime-ready.


## Complete gameplay blueprint and interaction registry

- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/01 - The Hollow Forest Complete Gameplay Blueprint.md]] — detailed gameplay, area layout, objective steps, counterplay, resources, HUD/audio direction, greybox and map-specific QA.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]] — stable InteractionIds and world-state commit rules.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]] — shared item, transaction, routing, streaming and acceptance contracts.


**Shared production inventory:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]].


**Current platform research:** [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] — streaming-aware interaction, server physics ownership, network reliability and accessibility requirements apply to this map.


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `HF_SURVIVOR_SPAWN_01` through `HF_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `HF_SURVIVOR_SPAWN_EDGE_A` and `HF_SURVIVOR_SPAWN_EDGE_B`. A versioned migration may map these to `HF_SURVIVOR_SPAWN_01` and `HF_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].
