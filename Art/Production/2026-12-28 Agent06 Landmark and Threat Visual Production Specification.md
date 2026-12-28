# Ruined Season — Agent 06 Landmark and Threat Visual Production Specification

**Date:** 2026-12-28  
**Owner:** Agent 06 — Art Direction & Visual Development  
**Status:** Production specification / visual prototype proposal; not owner-approved final asset art  
**Authority:** Canonical vault. Extends OD-061 art direction and OD-063 five-map scope; does not amend gameplay, map, threat, item, shelter or balance decisions.

## 1. Purpose

Convert the five-map portfolio into buildable visual families with unmistakable silhouettes, grounded landmark storytelling, consistent material grammar and explicit integration boundaries. The first Roblox implementation is a non-interactive landmark silhouette study only. The current script authors 17 landmark assemblies comprising 72 static decorative Parts across the five map models. It remains separate from gameplay markers and must not be copied into production map templates.

## 2. Cross-map visual grammar

- Primary read: each map is identifiable at thumbnail scale from architecture and skyline, not hue alone.
- Secondary read: region landmarks provide navigation memory without becoming objective markers.
- Tertiary read: surface wear, signage, cables, vegetation, debris and small props reward close inspection.
- Gameplay clarity: gameplay markers, hazard volumes, interaction targets and controller anchors are separate instances owned by runtime/content agents. Decorative meshes never carry gameplay authority.
- Value hierarchy: silhouette first, broad value blocks second, material variation third, micro-detail last.
- Lighting: motivated practical sources; no global bloom dependency. Landmark silhouettes remain legible in low light, reduced effects and grayscale.
- Weathering: concentrated at joints, edges, impact zones, waterlines, heat exposure, hand contact and neglected maintenance points.
- Scale: prototype dimensions are visual-study placeholders. Final dimensions require traversal and collision evidence.
- Lifecycle: Idea → Research → Candidate → Specification → Prototype → Owner-approved → Integrated → Verified → Released.

## 3. Five-map landmark families

### Hollow Forest — Warden

**Identity:** damp, enclosed woodland surrounding abandoned research infrastructure. Organic canopy masses contrast with hard, vertical research forms.

- Forest edge: split timber trail pylon, broken crossbar and canopy silhouette.
- Research exterior: concrete core, roof lip, antenna mast and side buttress.
- Underground facility: containment arch, paired steel piers, service cabinet and pipework.
- Secondary dressing: root-lifted paving, damp retaining walls, cable trays, numbered field cases and failed perimeter lamps.

**Materials:** wet bark, dark soil, mossed concrete, oxidized steel, cloudy safety glass and old painted timber. Dampness follows drainage and shade rather than random distribution.

**Warden separation:** tall, narrow, controlled asymmetry. Keep the idle/read pose separable from trunks, antennae and gantries. Character art cannot imply different hitboxes or reach.

### Rookery Fairgrounds — Bellman

**Identity:** abandoned midway with decayed showfront, canvas roofs, mirrored attractions and ride structures.

- Main gate: paired tall posts, wide marquee beam and ticket crown.
- Mirror pavilion: broken reflective panels, shallow timber facade and torn canopy.
- Carousel/grandstand: central mast, upper crown, outer rim and stepped rear mass.
- Secondary dressing: ticket booths, faded pennants, ride-control cabinets, queue rails and corroded bulb housings.

**Materials:** faded burgundy paint, stained canvas, old timber, dull brass, cloudy mirror glass and corroded steel. Keep red/amber accents muted and aged.

**Bellman separation:** distinct human-scale head/upper-body read. Do not merge its outline with ride poles, marquee posts or hanging canvas. Effects cannot obscure attack telegraphs.

### Ashglass Foundry — Breaker

**Identity:** decommissioned glass-and-steel industrial complex where furnace, casting, cooling and shipping systems define the skyline.

- Furnace hall: broad furnace body, hot-face opening, exhaust stack and cap.
- Casting floor: overhead gantry, paired supports and hoist block.
- Cooling plant: concrete tower, upper collar, pipe rack and valve housing.
- Secondary dressing: refractory brick, heat-darkened steel, casting molds, slag bins, railings and pressure gauges.

**Materials:** soot-dark steel, refractory brick, heat-stained concrete, dull galvanized metal and restrained furnace amber. Hot surfaces remain localized to credible heat sources.

**Breaker separation:** heavy, low-centred, committed mass. Keep attack wind-up and recovery legible against machinery. Avoid tall spindly appendages competing with gantry frames.

### Forgotten Valley — Tempest

**Identity:** flood-damaged mountain town with civic response infrastructure, utility systems, rising water marks and a route to high ground.

- Civic district: civic plinth, beacon tower, beacon head and notice wing.
- Flood corridor: raised floodgate control house with a strong roofline, gate-machinery housing, pipe run and flood-gauge plate (aligned to ENV3D-FV-001).
- Utility district: pump house, pipe rise/header and flood board.
- Mountain evacuation route: stone base, route pillar and direction wing.
- Secondary dressing: waterline stains, silt fans, displaced furniture, storm shutters, sandbags, emergency radios and flood gauges.

**Materials:** rain-dark concrete, water-stained timber, galvanized steel, algae at persistent wet lines and muted blue-grey paint.

**Tempest is environmental, not humanoid.** Visual states communicate forecast → wind build → rain onset → water rise/flow → peak hazard → recession. Each state needs distinct shape/motion/value cues, not just a color change.

### Cinderline Ridge — Wildfire

**Identity:** remote mountain recreation corridor under wildfire threat. Ranger infrastructure, water supply, firebreaks, quarry, ridge road and lookout define the evacuation landscape.

- Ranger station: station body, roof plate, radio mast and cross antenna.
- Water tank/creek: tank mass, roof, feed pipe and valve block.
- Lookout: four-leg tower, cabin and roof cap.
- North firebreak: spaced posts and crossbeam.
- Secondary dressing: scorched trunks, ash deposits, hose couplings, hose reels, evacuation boards and wind-bent vegetation.

**Materials:** charred wood, ash-grey rock, weathered ranger timber, galvanized water infrastructure, faded safety orange and restrained ember tones. Burn gradients follow exposure and wind.

**Wildfire is environmental, not humanoid.** Visual states communicate ignition → spread front → wind shift → smoke density/visibility → containment effort → recession. Fire and smoke cannot hide critical route cues.

## 4. Threat silhouette contracts

| Threat | Primary silhouette | Pose/read priorities | Environment separation |
|---|---|---|---|
| Warden | Tall, narrow, controlled asymmetry | Stillness, measured orientation, readable anticipation | Separate from trunks, antenna masts and gantries |
| Bellman | Human-scale, distinct upper-body/head read | Clear pre-attack posture and pursuit state | Separate from marquee posts, ride poles and canvas |
| Breaker | Heavy, low-centred mass | Weight shift, committed wind-up, recovery and stagger | Separate from furnace blocks and gantry supports |
| Tempest | No body; environmental field | Forecast, wind vector, precipitation, waterline and recovery | Layered environmental cues and persistent landmarks |
| Wildfire | No body; advancing environmental front | Ignition, spread boundary, wind shift, smoke and containment | Preserve silhouettes and route visibility through smoke |

Character art may exaggerate shape and costume but must not imply different hitbox, reach, movement speed, attack timing, detection radius or counterplay. Those remain gameplay-owned.

## 5. Disaster VFX semantic grammar

Every critical disaster cue must be identifiable in grayscale, readable with reduced effects, represented by shape/motion as well as color, spatially anchored to the affected region, paired with audio/caption equivalents when applicable, and consistent with authoritative hazard bounds and timing.

**Tempest:** wind-direction ribbons/vegetation lean; rain onset as directional density bands; water rise as persistent world-space waterline and gauge change; peak hazard as a bounded flow/surge silhouette; recession as falling gauge/waterline and reduced motion.

**Wildfire:** ignition as localized source and expanding front; spread as a directional advancing edge; wind shift as a clear vector change; smoke as layered density with protected visibility lanes; containment as a visible held boundary; recession as a shrinking active front and settling ash.

No VFX author invents damage radius, timing, damage tick, safe zone, wind force or hazard boundary. Effects visualize authoritative data; they do not define it.

## 6. Prototype implementation boundary

The accompanying Studio script creates LandmarkPass_PrototypeOnly under each of the five greybox map models. It uses anchored decorative Parts with CanCollide, CanTouch and CanQuery false, CastShadow false and PrototypeOnly=true. It creates no gameplay markers, scripts, prompts, sounds or runtime dependencies.

The script replaces only its own output folder. It does not edit the inherited greybox generator, visual-pass script, manifests, runtime MapLoader or gameplay folders. All five maps retain RuntimeReady=false.

## 7. Acceptance checklist

- [ ] Five expected MapIds present exactly once.
- [ ] All configured landmark regions exist in GreyboxRegions.
- [ ] Landmark parts are decorative-only and carry PrototypeOnly=true.
- [ ] No collision, touch, query, prompts, scripts, sounds or gameplay-like names.
- [ ] Landmark skyline remains distinct at thumbnail distance.
- [ ] Warden/Bellman/Breaker silhouettes remain separable from the environment.
- [ ] Tempest/Wildfire remain environmental, not embodied.
- [ ] Critical hazard state can be read without color or audio.
- [ ] Dressing does not obscure spawn, objective, extraction or hazard telegraphs.
- [ ] Mobile and reduced-effects readability reviewed.
- [ ] Owner approval and provenance recorded before production conversion.
- [ ] Studio execution, traversal and multiplayer evidence recorded before runtime readiness.

## 8. Handoff

- **Agent 03:** confirm exact region IDs, greybox hierarchy and prototype import boundary.
- **Agent 05:** provide authoritative ability/phase telegraph states and hazard bounds for all five Threats.
- **Agent 07:** map semantic cue IDs to visual equivalents and caption metadata.
- **Agent 04:** preserve UI token roles and state accessibility.
- **Agent 08:** review acceptance evidence and validation scope; Studio execution remains separately authorized.
- **Owner:** approve or revise final landmark, creature and VFX concepts before production asset promotion.

## Greybox anchor reconciliation — 28 December 2026

Agent 06 checked the exact region IDs against Agent 03's current studio/BuildFiveMapGreyboxes.lua. All configured region IDs exist in the generator. The generator creates each RegionVolume at the authored region center plus 22 studs vertically, with a volume size of 82 × 48 × 72 studs; both Agent 06 builders subtract the same 22-stud offset to recover the authored region center. This is a source-level hierarchy/placement check only, not Studio visual verification.

| Map | Landmark prototype region IDs |
|---|---|
| Hollow Forest | HF_FOREST_EDGE; HF_FACILITY_EXTERIOR; HF_UNDERGROUND_FACILITY |
| Rookery Fairgrounds | RF_MAIN_GATE; RF_MIRROR_PAVILION; RF_CAROUSEL_GRANDSTAND |
| Ashglass Foundry | AF_FURNACE_HALL; AF_CASTING_FLOOR; AF_PUMP_COOLING_PLANT |
| Forgotten Valley | FV_CIVIC_EMERGENCY_DISTRICT; FV_FLOOD_CORRIDOR; FV_UTILITY_DISTRICT; FV_MOUNTAIN_EVAC_ROUTE |
| Cinderline Ridge | CR_RANGER_STATION; CR_WATER_TANK_CREEK; CR_LOOKOUT; CR_NORTH_FIREBREAK |

The Threat presentation anchors are HF_DEEP_WOODLAND, RF_MIDWAY, AF_FURNACE_HALL, FV_FLOOD_CORRIDOR and CR_RIDGE_ROAD, respectively. All five are present in the same generator source.


## Catalog identity handoff

Prototype assembly IDs are mapped to the existing 3D Model Asset Catalog or explicitly marked as proposals in [[Art/Production/2026-12-28 Agent06 Landmark and Threat Prototype to Model Catalog Crosswalk]]. The Forgotten Valley floodgate study uses the existing design ID VAL_Landmark_FloodGate and the generated brief ENV3D-FV-001; OBJ_VAL_FloodGateControl remains a separate objective interaction prop. New Rookery, Ashglass, Cinderline, and additional Valley/Forest IDs remain proposals until the catalog owner reviews them.
