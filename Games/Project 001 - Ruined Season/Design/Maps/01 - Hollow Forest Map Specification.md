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

 
## 11. Expanded encounter grammar — trail, uncertainty and recovery

**Status:** Creative design proposal; retain existing objective IDs and approved scope.

### Trail information model
Treat Warden tracking as evidence interpretation, not a direct locator:
- Fresh evidence is more actionable but short-lived.
- Aging evidence becomes less precise and should lose value as the Survivor changes route or terrain.
- Deliberate decoys create a competing lead, but should carry a recognizable cost or tell so they are not a free invisibility button.
- Environmental clues (disturbed ground, snapped vegetation, displaced objects, sound) should be consistent enough that a player can learn the vocabulary.
- The Warden receives coarse sectors and confidence cues, not wall positions or continuous exact tracking.

### Proposed encounter beats
1. **First sign:** a low-risk clue teaches that movement leaves evidence.
2. **False lead:** the Survivor encounters a decoy opportunity before the Warden's strongest commitment.
3. **Facility exposure:** objective progress creates a meaningful trace or sound trade-off; the player can choose timing and route.
4. **Pursuit reversal:** a committed pounce or trap read creates a recovery opportunity for one side.
5. **Extraction approach:** the Warden can pressure the approach but cannot permanently trap the marker or the only corridor.

### Fairness edge cases
- A decoy cannot overwrite authoritative objective, damage or extraction UI.
- Re-entering a previously traversed region must not generate an impossible loop of stale evidence.
- Trap tells remain discoverable under low graphics, low contrast and mobile camera constraints.
- The Warden cannot place traps in protected spawn, objective interaction or extraction exclusion volumes.
- The Survivor must have at least one recovery action after a correctly read Warden commitment; exact costs and timings remain TBD.

### Additional greybox observations
Record false-trail success, stale-evidence confusion, route repetition, trap detection/disarm, Warden information-to-action delay, and whether both players can explain why a tracking inference was correct or incorrect.
