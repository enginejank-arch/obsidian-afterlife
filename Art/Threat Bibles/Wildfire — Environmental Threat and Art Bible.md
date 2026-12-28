# The Wildfire — Environmental Threat and Art Bible

**Map:** Cinderline Ridge  
**Pillar:** Disaster survival — human-controlled environmental Threat  
**Identity:** Wind shifts, fireline pressure, smoke and localized ignition  
**Authority:** [[Art/Ruined Season Art Direction Bible]] v1.0; [[Art/Ruined Season Material Palette and Damage-State Mapping]]  
**Status:** Production visual brief. Environmental presentation is proposed; hazard bounds, timing, spread and runtime behavior require greybox and technical validation.

## 1. Design thesis
Wildfire is not a fire creature. It is a player-directed environmental system expressed through **fuel, wind, ember transport, localized ignition, smoke movement and firebreaks**. The controller is a command-only disaster role, not a humanoid avatar. The Survivor reads the fire perimeter and wind, restores water infrastructure, establishes cleared ground and chooses a viable evacuation route.

The visual identity must be distinct from Tempest: Tempest is storm/flood/power pressure in a valley town; Wildfire is a moving fireline across a dry ridgeline.

## 2. Fire behavior as visual information
Establish a consistent hierarchy:
- Perimeter: readable continuous or segmented fire edge with an unmistakable boundary.
- Wind: flags, grass, treetops, ember drift and smoke lean in a consistent direction.
- Fuel: vegetation density and authored fuel bands distinguish eligible ignition regions.
- Firebreak: visibly cleared/low-fuel ground with a clear edge and persistent landmarks.
- Smoke: directional, bounded and layered; it communicates movement without erasing navigation.
Never imply unconstrained realistic simulation. Fire spread is bounded and deterministic enough for counterplay; visual propagation must follow authoritative hazard state.

## 3. Visual grammar by hazard phase
| Phase | Environmental presentation | Player information |
|---|---|---|
| Forecast | Wind indicators, current perimeter and dry-fuel emphasis | Prevailing wind and likely pressure direction |
| Warning | Ember fall, localized ignition patch and clear countdown/edge | Exact affected patch and response window |
| Active | Bounded flame front/spot fire/smoke region | Actual affected space and safe route options |
| Recovery | Flame reduction, ember fade and smoke clearing | Whether the region is safe or still hazardous |
A charred surface alone does not mean active fire. A green surface alone does not guarantee safety. The authoritative hazard state owns safe/unsafe status.

## 4. Hazard-specific art direction
- Wind shift: windsocks, flags, grass and smoke direction update together; avoid conflicting motion cues.
- Spot fire: localized ember fall and marked ignition patch before ignition; no surprise fire under a Survivor or on a required interaction.
- Smoke surge: a moving front with a visible edge and persistent landmark/navigation cues. Smoke cannot remove all objective or HUD information.
- Falling timber: clear creak/crack, projected fall direction and marked landing zone; debris cannot destroy unique mandatory routes or both escape paths.
- Firebreak: stable, visually distinct cleared ground; its function is confirmed by game state, not inferred from color alone.
Flame height, spread speed and heat distortion must remain consistent with the actual hazard footprint and collision.

## 5. Palette and materials
Use Cinderline Ridge's dry earth, stone, ash, weathered/charred timber and oxidized metal. Ember and flame are controlled orange/amber accents reserved for actual hazard state. Ordinary sunset, rust, lanterns and decorative warmth must not imitate ignition warnings. Char is a material history, not proof of current danger. Keep Survivor, objective and route silhouettes distinct against smoke and flame.

## 6. Scale and composition
- Skyline: ridge profile, smoke column/front and wind direction.
- Mid-distance: fireline segments, cleared breaks, creek/quarry corridors and ranger/utility landmarks.
- Gameplay distance: ignition patch, smoke edge, fall zone and route-state indicator.
Preserve at least one viable evacuation path at all times; the map design requires main ridge road and quarry/creek bypass options. Smoke must not erase all navigation information.

## 7. Controller presentation
The Disaster Controller is command-only. Use a restrained environmental command/forecast presentation with current perimeter, wind direction and eligible bounded hazard opportunities only when supported by runtime state. No humanoid fire avatar, fire demon or monster UI. Controller commands cannot select arbitrary client coordinates or directly edit geometry; world presentation must be driven by validated hazard state.

## 8. Audio, VFX and accessibility
Use original fire crackle, wind, ember hiss, timber stress and suppression audio. Critical cues have caption and visual equivalents. Avoid continuous flame flicker, strobe-like ember bursts, excessive camera shake or smoke overlays that compromise comfort. Low-effects mode must preserve perimeter, wind direction, ignition patch, falling-timber zone and safe-route comprehension.

## 9. Roblox technical-art requirements
- Use bounded flame emitters, authored flame cards/meshes and controlled smoke volumes rather than unconstrained particle propagation.
- Fire spread and affected regions are server-authoritative; visual simulation follows replicated state.
- Keep fire, smoke and heat distortion separate from collision/passability.
- Use deterministic fuel/region authoring and simple hazard boundaries.
- Provide low-effects fallbacks with equivalent warning shapes, direction indicators and labels.
- Profile transparent overdraw, particle count, dynamic lights and animated foliage on target devices.
- Ensure fire VFX cannot obscure objective prompts, Survivor silhouettes or extraction markers.
Numeric budgets remain TBD pending profiling.

## 10. Forbidden visual directions
No humanoid Wildfire monster, fire giant, flaming beast, sentient face in smoke, arbitrary procedural fire spread, permanent map-wide flame wall, misleading char states, false firebreaks, or effects that close both evacuation routes. Do not reuse Tempest's rain/flood/blackout grammar.

## 11. Concept-sheet deliverables
Ridge skyline and smoke-front studies; wind-direction language sheet; perimeter/firebreak comparison; forecast/warning/active/recovery sequence; spot-fire warning and ignition progression; smoke density/edge tests; falling-timber telegraph; controller UI/world-state pairing; material swatches; mobile/low-effects comparison; technical VFX budget proposal.

## 12. Acceptance checklist
- [ ] Clearly reads as environmental disaster, not a creature.
- [ ] Fireline and wind direction remain readable at gameplay distance.
- [ ] Ignition has warning and response window.
- [ ] Smoke does not erase navigation, objectives or routes.
- [ ] Firebreaks and safe routes match authoritative state.
- [ ] At least one viable evacuation route remains open.
- [ ] Char, rust and warm lighting do not fake active hazard state.
- [ ] Reduced-effects/mobile settings preserve counterplay.

**Boundary:** This is an environmental art brief, not an approved runtime hazard system or proof of generated/imported VFX assets.


## Audio event implementation dependency

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] for wind shift, spot ignition, spread, smoke and falling-timber cues. The current effect catalog has no verified FallingTimber effect; Emberfall is not a substitute. Add explicit cause/origin metadata to distinguish controller ignition from deterministic neighbor spread, and avoid repeating full stingers for every propagation. Preserve bounded smoke and at least one readable evacuation path.


## Threat runtime profile and audio integration audit

Before implementation, follow [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]. PR #40 defines Wind Shift/Spot Fire/Smoke Surge/Falling Timber but has not delivered the AbilityRuntime implementation or approved audio profiles. CR_FALLING_TIMBER uses EffectRoute=Shelter and needs an explicit effect owner. Controller ignition and propagated spread need separate cause metadata and audio concurrency handling.
