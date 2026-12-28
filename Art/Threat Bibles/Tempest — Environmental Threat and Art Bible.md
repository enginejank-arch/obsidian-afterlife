# The Tempest — Environmental Threat and Art Bible

**Map:** The Forgotten Valley  
**Pillar:** Disaster survival — human-controlled environmental Threat  
**Identity:** Storm fronts, flooding, electrical interruption and structural pressure  
**Authority:** [[Art/Ruined Season Art Direction Bible]] v1.0; [[Art/Ruined Season Material Palette and Damage-State Mapping]]  
**Status:** Production visual brief. Environmental presentation is proposed; hazard timings, bounds and runtime behavior require greybox and technical validation.

## 1. Design thesis
The Tempest is not a creature. It is a player-directed storm system that makes the valley itself hostile. There is no monster body, humanoid avatar, face, claws or melee animation. The controller's identity is expressed through a coherent environmental signature: **pressure front, wind direction, rising water, electrical instability and structural stress**.

The player should be able to read where pressure is forming, what system is affected, how severe it is and where a viable response remains.

## 2. Environmental signature
Build a consistent storm vocabulary from broad cloud structure, directional rain, wind-driven loose debris, water movement, utility-light behavior and controlled structural motion. The overall storm may dominate the skyline, but critical hazard zones must remain localized and interpretable. Avoid a permanent tornado/vortex as the only identity; the map's storm should feel like a system with changing fronts, not a single static skybox graphic.

## 3. Visual grammar by hazard phase
| Phase | Environmental presentation | Player information |
|---|---|---|
| Forecast | Cloud/front movement, wind direction, subtle pressure shift | Affected region and likely direction |
| Warning | Stronger directional rain/wind, readable boundary or forecast band | Time to respond and safe route options |
| Active | Bounded water/blackout/structural effect with clear edge and direction | Actual affected space and available counterplay |
| Recovery | Flow recedes, power returns or debris settles | Hazard no longer active; route status updates |
Visual transitions must be state-bound. Decorative lightning or rain cannot imply a damaging event.

## 4. Hazard-specific art direction
- Pressure front: layered cloud band, wind vector through flags/foliage and bounded atmospheric shift. Do not obscure route landmarks.
- Flash flood: visible waterline, current direction, debris flow and sediment edge. Water depth and passability must match actual collision/gameplay state.
- Grid blackout: localized power-state changes and emergency lighting; objective UI, route cues and essential navigation remain visible.
- Structural stress: authored creak, dust, small deformation or warning markers on eligible structures. Do not visually imply collapse where geometry remains safe.
Every damaging effect requires a non-color cue and a consistent boundary. Water, rain and darkness cannot hide the Survivor or required interactions.

## 5. Palette and materials
Use the Forgotten Valley palette: storm grey, muted teal, weathered greens, rain-darkened timber, stained concrete and restrained warm shelter practicals. Lightning is a brief, bounded highlight—not continuous exposure flicker. Water uses controlled specular response and low-cost surface motion; do not depend on expensive transparent layers. Wetness and sediment are visual only unless tied to authoritative world state.

## 6. Scale, composition and landmarks
The storm signature must read at three scales:
- Skyline: recognizable valley cloud/front mass and ridgeline relationship.
- Mid-distance: rain curtains, wind direction, utility poles and water corridors.
- Gameplay distance: hazard boundary, flow direction, warning marker and traversable route.
Use civic infrastructure and high-ground silhouettes to orient the Survivor. Do not let the storm hide the evacuation route or make every region look equally dangerous.

## 7. Controller presentation
The Disaster Controller is command-only in the design. Represent control through a restrained forecast/command interface, not a physical avatar. UI concepts may use radar-like region cards, front direction, hazard opportunity and cooldown/state labels only when backed by authoritative runtime data. Never show exact values or controls that the system does not expose. The controller UI and world effect must agree.

## 8. Audio and accessibility
Use original layered weather, wind, water, utility hum and structural stress. Critical warnings receive concise captions, directional visual indicators and clear world cues. Do not require stereo separation or headphones. Avoid strobing lightning, continuous camera shake, oppressive low-frequency masking and rapid exposure shifts. Reduced-effects mode must preserve hazard edge, direction, severity and state.

## 9. Roblox technical-art requirements
- Prefer authored cloud cards/meshes, bounded particles and low-cost directional rain over expensive volumetric simulation.
- Use server-authoritative hazard state to drive client presentation; clients do not invent hazard position or severity.
- Separate visual water from authoritative passability/collision.
- Use region volumes and simple overlays for warning/active boundaries.
- Keep dynamic lights, transparent layers, particles and animated debris within profiled budgets.
- Provide low-effects fallbacks for cloud, rain, water and debris.
- Validate at daylight/night variants, mobile resolution and low graphics.
No numeric budgets are assigned without target-device profiling.

## 10. Forbidden visual directions
No humanoid Tempest monster, giant face in clouds, lightning creature, tentacle, melee weapon, arbitrary tornado that permanently covers the map, global damage wash, fake safe zone, misleading waterline, or storm VFX that conceals objectives and escape. Do not conflate Tempest with Wildfire's smoke/ember/fireline language.

## 11. Concept-sheet deliverables
Skyline storm-front studies; cloud/front silhouette variants; wind-direction flag and foliage studies; forecast/warning/active/recovery sequence; floodline and flow-direction sheet; blackout lighting comparison; structural-stress progression; controller UI/world-state pairing; mobile/low-effects comparison; technical effect budget proposal.

## 12. Acceptance checklist
- [ ] Clearly reads as an environmental Threat, not a monster.
- [ ] Forecast, warning, active and recovery states are distinct.
- [ ] Wind, flood and affected regions have readable direction/bounds.
- [ ] Water appearance matches actual passability.
- [ ] Blackout preserves essential navigation and objective information.
- [ ] No effect blocks both viable routes or all shelter options.
- [ ] Captions and visual equivalents cover critical audio.
- [ ] Low-effects/mobile settings preserve counterplay.

**Boundary:** This is an environmental art brief, not an approved runtime hazard system or proof of generated/imported VFX assets.


## Audio event implementation dependency

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] for Tempest's forecast/warning/active/recovery cues. Audio should follow server-authoritative pressure, water, power and structural state. Flood sound and warning must agree with the actual FloodSurface collision/passability state; blackout must preserve essential UI warnings; structural stress must not sound like confirmed collapse unless collapse is implemented. All cues retain directional/visual/caption equivalents.


## Threat runtime profile and audio integration audit

Before implementation, follow [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]. PR #40 defines the four Tempest abilities but does not yet implement their AbilityRuntime effects or approved AudioProfiles. FV_STRUCTURAL_SHOCK currently uses EffectRoute=Shelter; its true environmental effect owner must be explicitly resolved before audio wiring. Flood cues must still track actual authoritative passability.
