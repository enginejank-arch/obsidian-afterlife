# 98 - AFTERLIFE V1 Map Encounter Beat Sheets, Objective Pacing and Threat Counterplay

**Date:** 2026-12-26  
**Phase:** Map/gameplay design only.  
**Baseline:** Research/56, 58, 63, 89–91 and current MapLoader/ObjectiveService contracts.  
**No assets, scripts, tests, Studio/runtime execution or playtesting.**

## 1. Shared map pacing principles

- Every map starts with an immediately understandable first action and at least one safe orientation moment.
- The required objective graph has a clear critical path; optional objectives never gate extraction.
- Main objectives are distributed across regions so survivors make meaningful route choices.
- Threat pressure escalates through telegraphed, counterable abilities rather than arbitrary damage spikes.
- Voice chat is optional. Pings and objective board carry all critical coordination.
- Required routes cannot be permanently blocked by flood, traps, shelter placement, random resource spawns or threat effects.
- The server owns phase, objective state, map version, resource nodes, structure legality and extraction readiness.
- Extraction readiness is a team/map condition; each survivor's escape is an individual server-recorded transition.
- Match length, phase timers, objective progress, number of required players, resource yields, ability costs and cooldowns remain TBD.
- Every objective must have at least one viable completion path if optional resources are depleted or a player disconnects.
- No mechanic should require a specific paid item, paid cosmetic or voice communication.

## 2. Forgotten Valley — encounter beat sheet

### Map fantasy
A mountain town damaged by a severe storm and flood. Survivors restore essential services, clear an evacuation route and stage a coordinated evacuation while a disaster controller applies environmental pressure.

### Beat A — Arrival and orientation
- Survivors identify the town safe area, map regions, resource markers and main evacuation direction.
- First objective board reveals Restore Power, Restore Communications and Clear Evacuation Route.
- First threat cue is a broad forecast/pressure warning, not an unavoidable attack.
- Teach pings, shelter/cover and visual/audio warning grammar.
- Threat player receives Pressure Front as an initial area-pressure option only after the opening safe-read period; exact timing TBD.

### Beat B — Split the cooperative work
- Restore Power is the primary utility branch.
- Clear Evacuation Route is an independent parallel branch.
- Survivors can divide tasks without mandatory voice.
- Resource nodes support repair and basic shelter needs; no single node is required for the main path.
- Optional Rescue Survivors creates a visible side objective and contribution path.
- Threat uses Pressure Front to displace/pressure routes, not to erase objective progress.

### Beat C — Restore communications and prepare
- Restore Communications depends on Restore Power.
- Power restoration enables communications/beacon infrastructure and visible map state change.
- Optional Restore Beacons can provide navigation/early warning but cannot be mandatory for escape.
- Grid Blackout is countered by Backup Battery/Emergency Light and visible status indicators.
- Resource/shelter crafting can support flood or structural counterplay but cannot be a hard requirement unless an earnable alternate exists.

### Beat D — Flood and structural escalation
- Flash Flood warns with a visible waterline/direction cue and gives survivors time to reach high ground or an alternate route.
- Flood Barrier Kit can mitigate a chosen zone but must not be the only route to extraction.
- Structural Shock uses visible crack/dust/creak cues; survivors can evacuate the marked area or reinforce it.
- The disaster cannot destroy all shelter zones or permanently remove the final route.
- Threat effects route through MapHazardService/ShelterService/CombatService; no direct objective completion mutation.

### Beat E — Stage evacuation
- Stage Evacuation unlocks only when Restore Communications and Clear Evacuation Route are complete.
- Survivors move supplies/repair the staging point using server-authorized interactions.
- A Signal Beacon/Emergency Light can provide optional team visibility, but default UI remains sufficient.
- Threat can contest the staging region with telegraphed pressure, not a permanent lockdown.

### Beat F — Final evacuation readiness and individual escape
- FV_FINAL_EVAC represents extraction readiness only.
- Once readiness is true, EscapeCoordinator validates each survivor at FV_EXTRACTION_MARKER_01.
- SurvivorStateService marks only the individual player Escaped.
- Other survivors remain Active/Downed/Eliminated/Disconnected until their own state resolves.
- Team outcome follows approved SurvivorVictoryPolicy; the first escape does not rewrite other outcomes.

### Optional content
- Rescue Survivors: optional rescue interaction with visible contribution.
- Restore Beacons: optional navigation/early warning.
- Optional tasks add contribution/lore/cosmetic progress but do not gate the required chain.

### Resource and shelter placement
- ResidentialDistrict: wood, scrap, cloth and food.
- CivicEmergencyDistrict: medical supplies and rescue context.
- UtilityDistrict: metal, electrical parts and fuel.
- FloodCorridor: risk/reward resources and flood barrier counterplay.
- MountainEvacuationRoute: extraction route and beacon opportunity.
- HighGroundShelterZones: protected shelter placement.
All node counts, yields, respawn and coordinates remain TBD.

## 3. Hollow Forest — encounter beat sheet

### Map fantasy
A dense forest surrounds an abandoned research facility. Survivors discover facility access, restore systems and prepare an extraction route while the Warden tracks noise and punishes predictable movement.

### Beat A — Forest orientation
- Survivors identify forest edge, safe clearing, facility exterior and route landmarks.
- First task is Discover Facility Access.
- Teach voice-independent pings and visual threat direction.
- Warden's Scent Trace reveals a broad recent-trail sector, never exact persistent survivor location.
- First threat warning is a readable environmental cue, not an instant attack.

### Beat B — Discover and enter
- Discover Access opens the facility route.
- Survivors can gather forest materials and optional research evidence.
- Warden uses Echo Howl to infer a rough activity sector; quiet movement or Noise Decoy provides counterplay.
- Noise information is temporary and coarse; no exact position reveal or wall tracking.

### Beat C — Restore facility systems
- Restore Facility depends on Discover Access.
- Survivors repair power/door/control systems using electrical parts, scrap and Facility Components.
- Optional Recover Research provides lore/contribution but is not required.
- Warden uses Root Snare in readable, discoverable zones; survivors can spot/disarm/route around.
- Pounce has a clear wind-up and recovery; cover/sidestep are valid counterplay.

### Beat D — Prepare extraction
- Prepare Extraction depends on Restore Facility.
- Survivors gather/assemble required earnable components and clear an alternate route.
- Concealed Shelter/Noise Dampener/Noise Decoy are optional tools; no required counterplay is paid.
- Warden can contest routes but cannot permanently seal every path.
- Shadow Step has a distinct cue and cannot attack while fully concealed; exit attack has a readable tell.

### Beat E — Activate extraction
- Activate Extraction depends on Prepare Extraction.
- The facility visibly changes state; extraction marker becomes available.
- Survivors receive clear objective-board and visual status, not hidden voice-only instructions.
- Warden's pressure can force a route choice but not erase completed prerequisites.

### Beat F — Final escape
- HF_FINAL_ESCAPE is extraction readiness only.
- EscapeCoordinator validates each player at HF_EXTRACTION_MARKER_01.
- SurvivorStateService commits per-player Escaped state.
- Team victory and individual outcomes follow SurvivorVictoryPolicy.
- No final result until all remaining participants are terminal, the deadline resolves or a threat-forfeit condition is confirmed.

### Optional content
- Recover Research: optional lore/contribution.
- Establish Safe Route: optional safer route/utility.
- Neither optional objective gates final escape.

### Resource and shelter placement
- ForestEdge: wood and basic materials.
- DeepWoodland: optional decoy materials, risk/reward.
- FacilityExterior: scrap and repair components.
- FacilityInterior: cloth, medical and research.
- UndergroundFacility: metal/electrical components.
- ShelterClearings: legal concealed shelter placement.
- ExtractionCorridor: protected route, no shelter blocking.
All node counts, yields, respawn and coordinates remain TBD.

## 4. Threat ability counterplay matrix

| Map | Ability | Telegraph | Survivor counterplay | Hard constraint |
|---|---|---|---|---|
| Forgotten Valley | Pressure Front | Forecast band/wind cue | Cover, shelter, secure supplies, alternate route | Cannot erase all route access |
| Forgotten Valley | Flash Flood | Visible waterline/direction | High ground, flood barrier, alternate path | Never global unavoidable wipe |
| Forgotten Valley | Grid Blackout | Flicker/status warning | Backup Battery, Emergency Light, UI status | No paid visibility |
| Forgotten Valley | Structural Shock | Creak/dust/crack zone | Evacuate marked area or reinforce | Cannot destroy all shelters |
| Hollow Forest | Scent Trace | Trail/sector indicator | Decoy, quiet movement, route change | No exact permanent location reveal |
| Hollow Forest | Pounce | Wind-up/attack tell | Sidestep, cover, recovery punish | No unavoidable instant hit |
| Hollow Forest | Root Snare | Visible/discoverable ground cue | Spot, disarm, route around | No permanent route lock |
| Hollow Forest | Echo Howl | Directional sound + UI sector | Quiet, decoy, reposition | No voice requirement |
| Hollow Forest | Shadow Step | Distinct conceal/exit cue | Watch exit tell, reposition | No attack during concealment |

## 5. Content and map validation gates

- Each required objective is reachable from spawn without optional content.
- Each map has at least one alternate traversal route around a contested region.
- Spawn points do not permit immediate threat spawn camping.
- Resource distribution has multiple fallback nodes for critical recipes.
- Shelter placement cannot block objective, spawn, rescue or extraction paths.
- Threat abilities cannot permanently disable required interactions.
- Extraction marker and readiness state are separate from individual escape.
- Critical warnings have audio, visual and caption equivalents.
- Map-specific sound/lighting never hides objective status or player silhouettes.
- All assets/coordinates/values are pinned to MapVersion and do not hot-swap mid-match.

## 6. Owner decisions

Map story/identity; objective order and optional content; required player counts; phase transitions/timers; resource node count/yield/respawn; recipe costs; shelter bounds/health/protection; ability resource/cooldown/range/duration; extraction fiction and deadline; map coordinates/assets; survivor/threat balance.

## 7. Status

- [x] Both maps have full phase-by-phase encounter beats.
- [x] Required and optional objective roles distinguished.
- [x] Threat telegraphs/counterplay mapped to map content.
- [x] Resource/shelter regions assigned.
- [x] Individual escape separated from extraction readiness.
- [ ] Owner approval of map narrative/graphs.
- [ ] Numeric tuning and assets.
- [ ] Manifest compiler/runtime integration separately authorized.
- [ ] Testing separately authorized.

No map assets or implementation were created.
