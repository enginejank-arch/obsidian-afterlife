# RUINED SEASON — Five-Map Gameplay Systems and Codex Implementation Prompt Pack

**Project:** 001 — Ruined Season  
**Scope:** All five V1 gameplay maps and their human-controlled Threat Controllers  
**Status:** Detailed gameplay design and implementation handoff; proposed until owner review and runtime validation  
**Branch:** production/ruined-season-map-gameplay-expansion  
**Authority:** V1 Map Portfolio, five individual Map Specifications, OD-063/064/060, current API contracts and runtime integration backlog  
**Purpose:** Give Codex a coherent, map-specific implementation brief without requiring it to invent gameplay rules, architecture, numeric tuning, asset provenance or runtime capabilities.

---

## 0. Non-negotiable project constraints

1. V1 contains exactly five map/threat pairings:
   - The Hollow Forest — Warden
   - Rookery Fairgrounds — Bellman
   - Ashglass Foundry — Breaker
   - The Forgotten Valley — Tempest
   - Cinderline Ridge — Wildfire
2. Keep the pillars distinct:
   - **Monster survival:** three embodied hunters. Survivor reads a physical opponent, breaks pursuit, uses cover and completes objectives during pressure/recovery windows.
   - **Disaster survival:** two controller-only environmental systems. Survivor reads forecasts and environmental state, restores infrastructure, changes route and evacuates. Do not give Tempest or Wildfire an accidental melee avatar.
3. Every map must support exactly one Survivor against one human-controlled controller. Every required objective and counterplay path must work for one Survivor acting sequentially.
4. The approved scale-up direction remains in force. Do not infer a new maximum, role ratio or additional controller count from old source constants. Use the current approved matchmaking contract and its versioned configuration.
5. Optional objectives never gate extraction. A required item must have at least two acquisition paths or a deterministic server-authored fallback. No paid item, rare random drop, second player, voice chat or simultaneous switch may gate required progress.
6. Extraction readiness and each player's escape are separate states. A team-level objective flag must never be treated as proof that an individual escaped.
7. Preserve existing MapIds, ObjectiveIds, InteractionIds, ResourceIds, AbilityIds and catalog namespaces. Do not rename or overload IDs without a versioned migration.
8. All map and catalog manifests remain design-only until required values, references, geometry, approved assets, versions and compiler/runtime validation are complete.
9. Do not invent asset IDs, licensed assets, final numeric balance, live production readiness or Studio test results.
10. Keep the established art direction: premium stylized Roblox, readable block-proportioned characters, authored geometry, tactile materials, restrained atmospheric effects and strong landmark silhouettes. Do not let fog, smoke, bloom, darkness or effects conceal essential gameplay information.

## 1. What a complete map implementation must contain

Each map is a playable system, not a set of themed rooms. Codex must deliver or explicitly report the status of:

- **Spatial graph:** regions, landmarks, adjacency, route edges, traversal affordances, alternate routes, loops, dead ends, protected volumes and extraction approaches.
- **Encounter flow:** opening safety, first clue, setup, pressure, escalation, extraction readiness and individual escape.
- **Objective graph:** server-owned dependencies, interaction states, progress rules, failure/recovery behavior, deterministic resource fallbacks and optional objectives.
- **Survivor verbs:** inspect, collect, carry, repair, clear, activate, suppress, barricade/build, hide, reroute, heal/recover and escape as supported by the approved shared systems.
- **Controller verbs:** observe, prepare, telegraph, commit, pressure, reposition, recover and manage a bounded action budget.
- **State presentation:** HUD objective tracker, map/landmark orientation, threat or hazard warning, interaction feedback, resource inventory, accessibility equivalents and result state.
- **World response:** doors, lights, machinery, water, fire, smoke, traps, attraction states and route availability change only through authoritative state transitions.
- **Runtime safety:** server validates identity, role, match phase, map version, world target, range, line-of-sight where relevant, item requirements, cooldown, rate limit and interaction generation.
- **QA:** solo 1v1 walkthrough, larger-roster scaling checks, route-lockout tests, mobile/gamepad/keyboard tests, streaming tests, low-effects tests, audio-muted tests and instrumentation.

### Shared interaction contract

Every required world interaction must have a stable server-authored InteractionId and ObjectiveId. The client sends intent plus an opaque request nonce; it does not send authoritative progress, item quantities, success, target Instance, escape result or arbitrary coordinates. The server resolves the registered target from the pinned map context and validates:

1. participant is admitted and in the correct role/state;
2. match phase and objective dependencies permit the action;
3. target belongs to the active map version and is still valid;
4. player is within server-measured range and any required line of sight;
5. interaction is not rate-limited, duplicated or already committed;
6. inventory requirements are satisfied and atomically consumed where required;
7. progress amount and resulting state are derived server-side;
8. completion is idempotent and recorded against a stable operation identity.

ProximityPrompt settings are presentation, not security. Never trust client-side prompt Enabled, MaxActivationDistance, RequiresLineOfSight, character position claims or client progress.

### Shared match flow

- **Arrival:** protected spawn, map identity, objective one, landmark orientation and first threat cue.
- **Setup:** basic supplies and one meaningful route decision. No damaging opening ambush.
- **Pressure loop:** Survivor performs a task, controller creates bounded pressure, Survivor reads/answers it, controller recovers or changes plan.
- **Escalation:** later work occurs in more exposed regions or under more complex combinations. Never stack effects into an unavoidable hit or permanent lock.
- **Extraction readiness:** all required objective nodes are complete; the extraction marker becomes active.
- **Individual escape:** each Survivor separately validates and commits Escaped. Other participants' state is unchanged.
- **Result:** server resolves escaped, downed/eliminated, disconnected, forfeited and controller outcomes through the approved result policy.

Do not hard-code a match timer or per-action duration before a greybox baseline and owner-approved tuning. Build tuning as versioned configuration, not scattered constants.

---

# 2. The Hollow Forest — Warden

**MapId:** HollowForest  
**Pillar:** Monster survival  
**Core emotion:** being followed by something that understands traces, not being globally visible to it  
**Core loop:** observe signs → choose a route → manage traces/noise → commit to facility work → break pursuit → prepare and activate extraction.

## 2.1 Spatial composition and traversal

Preserve the existing regions: HF_FOREST_EDGE, HF_DEEP_WOODLAND, HF_FACILITY_EXTERIOR, HF_FACILITY_INTERIOR, HF_UNDERGROUND_FACILITY, HF_SHELTER_CLEARINGS and HF_EXTRACTION_CORRIDOR.

Author the map as a forest-to-facility progression with a looping woodland middle:
- Forest Edge is the protected onboarding space. It teaches the trail-sign language and contains a guaranteed basic supply route.
- Deep Woodland is the risky traversal layer. Use multiple sightline breaks, readable trail forks, fallen timber, shallow creek crossings and a limited number of elevated observation points. Do not make it a maze of visually identical trees.
- Facility Exterior is the main orientation pivot. The facility silhouette must be visible from more than one approach.
- Facility Interior is the objective commitment space. Divide it into legible utility subrooms with looped corridors and at least two exits from the primary repair area.
- Underground Facility is optional high-risk exploration. It may provide research evidence or extra supplies but cannot contain a unique required component.
- Shelter Clearings provide temporary tactical staging, not invulnerability.
- Extraction Corridor has a main and alternate approach. Neither can be permanently trapped, blocked by a buildable or sealed by Warden abilities.

The forest should reward route memory. Give important intersections a distinct silhouette, tree grouping, light source, trail marker or terrain feature. Avoid relying on color alone.

## 2.2 Survivor gameplay systems

**Trace discipline:** noisy or hurried actions create short-lived, server-authored trace evidence in a local region. Walking, sprinting, interacting with loose debris and crossing certain surfaces may produce different trace strengths. The Warden receives a coarse inference, not exact player coordinates. Trace evidence expires and is not a permanent wallhack.

**Trace counterplay:** the Survivor can change route, cross a creek/rocky surface, pause in a low-trace pocket, use a decoy or deliberately create a second plausible trail. Decoys must have a bounded signature and expiry; they cannot permanently confuse the Warden or spoof trusted HUD/objective state.

**Facility repair interaction:** the Survivor discovers an entry route, inspects a damaged panel, locates the required components, performs a staged repair (diagnose → fit/route component → confirm power state) and receives visible state feedback. Use one interaction at a time; no multi-person simultaneous wiring puzzle. A deterministic fallback cache or alternate server-authored salvage interaction supplies every mandatory part.

**Extraction preparation:** restore/prepare the extraction equipment through a sequence of distinct, readable tasks. Each completed stage persists. The Survivor should not lose all progress from one hit or controller action. Use the existing HF objective IDs; do not silently create a different required graph.

## 2.3 Warden encounter grammar

- **Scent Trace:** returns a recent sector or trace age/direction, never exact live position. Survivor counterplay is route variation, low-trace terrain or decoy.
- **Pounce:** committed attack with a clear body wind-up, launch lane and post-miss recovery. It cannot bend sharply mid-flight or pass through hard cover.
- **Root Snare:** physical, discoverable trap with a visible ground tell. The Survivor can spot, disarm or route around it. No protected volume, required marker or extraction marker may be trapped.
- **Echo Howl:** coarse recent activity inference with directional cue and expiry. No voice-chat dependence and no exact player reveal.
- **Shadow Step:** brief reposition/concealment with readable entry and exit cues. Cannot deal damage while concealed; the attack transition is telegraphed.

The Warden must choose between information, route denial and committed attack. Do not let every ability be active at once. Implement a server-owned action budget/cooldown model with recoverable windows. The Survivor must have an actionable response to each ability, not merely a warning that damage is inevitable.

## 2.4 Required encounter beat

1. Survivor reads the forest-edge orientation marker and finds facility access.
2. Warden learns the broad opening route through ordinary traces, not spawn wallhacks.
3. Survivor reaches the exterior and commits to facility restoration.
4. Warden chooses whether to pressure the approach, lay a limited trap or infer activity.
5. Survivor repairs the facility using a deterministic item path and can disengage between stages.
6. Survivor prepares extraction, choosing a main or alternate approach.
7. Warden pressures the final corridor but cannot close both routes or camp the marker with an unanswerable ability.
8. Survivor activates readiness and individually escapes.

## 2.5 Required UI and feedback

- Objective tracker shows current stage, dependencies and whether the task is available/in progress/complete.
- Trace warnings describe a coarse threat inference without exposing hidden Warden information to the Survivor.
- Survivor receives a clear cue when their own noise/trace-generating action occurs.
- Trap warning uses shape, motion and text/caption, not only hue.
- Facility panel communicates component slots, missing/installed state and repair stage.
- Map board and preset pings identify named landmarks without voice chat.

## 2.6 Map-specific acceptance

- A single Survivor can finish the full required graph without entering the optional underground region.
- Trace information is coarse, temporary and server-derived.
- A decoy changes the Warden's inference only within its authored rule and expiry.
- Pounce is avoidable using movement/cover and punishable on a miss.
- No trap or concealment effect creates a permanent objective/extraction lock.
- Facility work can be paused and resumed without corrupting progress.
- Main and alternate extraction approaches remain traversable.

---

# 3. Rookery Fairgrounds — Bellman

**MapId:** RookeryFairgrounds  
**Pillar:** Monster survival  
**Core emotion:** uncertainty created by deliberate staging, not arbitrary fake information  
**Core loop:** orient by landmarks → verify cues → use alternate fairground routes → restore power → release gate → signal rescue → escape.

## 3.1 Spatial composition and traversal

Preserve RF_MAIN_GATE, RF_MIDWAY, RF_MIRROR_PAVILION, RF_CAROUSEL_GRANDSTAND, RF_SERVICE_YARD, RF_MAINTENANCE_TUNNEL, RF_FIRST_AID_PAVILION and RF_PERIMETER_GATE.

- Main Gate is the onboarding threshold with a readable fairground map board and first maintenance clue.
- Midway is the central loop. Stalls and booth rows create short sightline breaks but must not become a corridor maze.
- Mirror Pavilion is a bounded misdirection arena. Its reflections must obey consistent geometry and lighting rules; it is not a portal or teleport system.
- Carousel/Grandstand is an exposed landmark arena with discrete cover islands and multiple exits. It must not be a kill box.
- Service Yard contains the required power and gate-control interactions.
- Maintenance Tunnel is a narrow but legible bypass with visible entrances/exits and no precision-jump gate.
- First Aid Pavilion is an optional recovery/resource location and one legal buildable zone.
- Perimeter Gate is the final exit staging area with a protected interaction volume and alternate approach.

Make the midway and maintenance tunnel routes meaningfully different: one has better sightlines and more exposure; the other has constrained visibility and a predictable exit. Do not make one strictly superior.

## 3.2 Survivor gameplay systems

**Cue verification:** every Bellman-created lure has a stable signature and at least two channels by which a careful Survivor can verify it (for example, spatial sound plus reflection behavior). Never fake the actual objective tracker, player identity, system warning, interaction prompt or extraction readiness.

**Sound-source management:** selected optional sound sources can be silenced, rerouted or used as a decoy. This gives the Survivor a choice: spend time reducing noise or exploit it to redirect pressure. Essential UI must never depend on hearing a bell.

**Attraction route state:** one attraction segment may be temporarily reversed, stalled or made noisy. The affected segment is explicitly marked in the world and on the route display. It cannot close all mandatory paths or disable the only access to a required interaction.

**Power repair:** locate service access, obtain components through the main or alternate salvage path, restore power, then operate the gate mechanism. The player sees which systems are powered and which remain locked.

## 3.3 Bellman encounter grammar

- **Tolling Bell:** creates a broad temporary pressure sector. It signals the region/sector, not exact Survivor location. The Survivor can leave the sector, use cover or manipulate optional sound sources.
- **Mirror Lure:** produces a bounded false cue in a registered location. It must be visually/audio distinguishable from authoritative Survivor/objective information.
- **Ride Reversal:** changes one registered attraction/route segment after a warning sequence. One route segment only; the map graph must retain a viable path.
- **Showtime:** committed short-range attack from a readable lane, with spotlight/stance tell and recovery on miss.

The Bellman is a stage manager of a hunt, not a clown or omniscient trickster. Give the controller meaningful choices among staging a lure, applying sector pressure, changing one route segment and committing to an attack. Prevent instant chain pressure by explicit cooldown, recovery and effect limits.

## 3.4 Required encounter beat

1. Survivor enters from Main Gate and reads the map board/maintenance clue.
2. Bellman begins staging sound or mirror pressure only after the protected opening.
3. Survivor chooses Midway or Maintenance Tunnel to find service access.
4. Survivor verifies one or more cues rather than blindly chasing every sound.
5. Survivor restores fairground power in Service Yard.
6. Survivor releases the perimeter gate using the powered mechanism.
7. Survivor activates the rescue signal. Public lights are optional and never required.
8. Survivor approaches the perimeter marker using either route and individually escapes.

## 3.5 Required UI and feedback

- Fairground map board labels all eight regions and at least two main route choices.
- A cue-verification hint teaches the difference between authoritative objective UI and in-world lures.
- Route-state display marks an attraction segment as normal, warned, reversed/stalled or restored.
- Power panel shows the state of the generator, gate mechanism and rescue signal separately.
- Bell direction/sector cues have captions and visual direction markers.
- No fake text, fake player pings or counterfeit objective completion.

## 3.6 Map-specific acceptance

- Survivor can finish without entering Mirror Pavilion.
- Every lure has a consistent, learnable signature and cannot impersonate trusted UI.
- Bell pressure remains meaningful in 1v1; it does not require several survivors making noise.
- Ride Reversal affects only one eligible route segment and never soft-locks required access.
- Showtime is readable, avoidable and punishable on miss.
- Gate and rescue-signal states remain durable across interruption.

---

# 4. Ashglass Foundry — Breaker

**MapId:** AshglassFoundry  
**Pillar:** Monster survival  
**Core emotion:** industrial scale and dangerous commitment; the Breaker wins space through force, not magic  
**Core loop:** read machinery and attack lanes → access control systems → stabilize furnace → clear shipping route → release gate → escape.

## 4.1 Spatial composition and traversal

Preserve AF_RECEIVING_YARD, AF_FURNACE_HALL, AF_CASTING_FLOOR, AF_PUMP_COOLING_PLANT, AF_MAINTENANCE_TUNNEL, AF_CONTROL_LOFT, AF_SHIPPING_BAY and AF_BREAK_ROOM_SHELTER.

- Receiving Yard is a broad, readable orientation and salvage space.
- Furnace Hall is the high-exposure required system area. Use strong floor markings, heat shields and a clearly bounded ambient hazard footprint.
- Casting Floor is the primary encounter arena. Use heavy machinery as cover islands and distinct attack lanes, not a single open rectangle.
- Pump/Cooling Plant provides an alternate utility route and deterministic repair fallback.
- Maintenance Tunnel is the protected bypass; ensure it has visible exits and does not require crouch-jump precision.
- Control Loft is an elevated objective/optional light-control space. A ramp or lift route must make it accessible without a special character ability.
- Shipping Bay is the final staging space with a main and alternate approach.
- Break Room Shelter is outside mandatory lanes and cannot block route clearance.

The foundry should feel large through layered height, crane silhouettes, glass partitions, conveyor lines and overhead structure—not through excessive walking distance.

## 4.2 Survivor gameplay systems

**Industrial controls:** the Survivor can inspect and operate registered machine panels. Each panel has a clear state (offline, damaged, restored, locked, safe-to-operate). No random sequence puzzle or hidden key.

**Furnace stabilization:** inspect the control station, identify a fault, acquire deterministic repair parts, perform a staged repair and confirm the furnace enters a stable safe state. The ambient furnace state is fixed/map-authored and not controlled by Breaker.

**Shipping route clearance:** remove a marked obstruction or restore the shipping mechanism. The main and alternate route must remain viable. Heavy objects use server-owned state transitions rather than unbounded client physics.

**Cover and heat management:** hard cover blocks eligible committed attacks according to geometry. Heat/steam zones are static or locally scripted with predictable warning cycles; they do not combine with Breaker attacks into unavoidable damage.

## 4.3 Breaker encounter grammar

- **Grounding Blow:** bounded impact radius with a clear wind-up and impact marker. Survivor leaves the radius or uses hard cover. Miss produces recovery.
- **Ripper Charge:** committed straight/limited-turn lane attack. It cannot steer instantly through tight turns or pass through heavy machinery.
- **Forge Lock:** temporarily locks one eligible route segment after a visible mechanical sequence. Alternate route or emergency release remains available.
- **Tempered Hide:** visible defensive state that trades mobility for resilience and expires. It is not hidden invulnerability.

Breaker action design must make anticipation and route discipline matter. Avoid stun chains, instant multi-hit locks, unbounded physics impulses and attacks that ignore authored cover. The Breaker does not control the furnace, flood, smoke or other disaster systems.

## 4.4 Required encounter beat

1. Survivor orients in Receiving Yard and locates the control station.
2. Breaker uses space and committed threat actions to pressure the approach.
3. Survivor stabilizes the furnace through the primary or Pump/Cooling Plant fallback.
4. Survivor clears the shipping route in either order relative to the stabilization branch.
5. Survivor releases the gate after both prerequisites are complete.
6. Survivor approaches extraction through the main or maintenance bypass.
7. Breaker can pressure but cannot permanently seal both approaches.
8. Survivor individually escapes.

## 4.5 Required UI and feedback

- Machine panel state and repair stage are explicit.
- Heat/steam hazard has boundary, warning and recovery indicators distinct from Breaker attack cues.
- Heavy attack lane and impact radius use world-space indicators plus captions.
- Gate/route lock state is clearly marked and time-bounded.
- Cover feedback communicates whether the Survivor is actually behind valid hard cover; avoid false confidence from decorative props.

## 4.6 Map-specific acceptance

- All required tasks are reachable without precision jumps or unique character abilities.
- One Survivor can complete both objective branches sequentially.
- Grounding Blow and Ripper Charge cannot be chained into unavoidable stun/death.
- Forge Lock cannot close every required route.
- Ambient hazard cycles are independently readable and do not stack unfairly with attacks.
- Heavy cover behaves consistently and is validated server-side where it affects combat.

---

# 5. The Forgotten Valley — Tempest

**MapId:** ForgottenValley  
**Pillar:** Disaster survival  
**Core emotion:** a town losing services as a storm reshapes the safest route  
**Core loop:** read forecast → restore power → restore communications → clear an evacuation route → stage evacuation → reach high ground and escape.

## 5.1 Spatial composition and traversal

Preserve FV_RESIDENTIAL_DISTRICT, FV_CIVIC_EMERGENCY_DISTRICT, FV_UTILITY_DISTRICT, FV_FLOOD_CORRIDOR, FV_MOUNTAIN_EVAC_ROUTE, FV_HIGH_GROUND_SHELTER_ZONES and FV_UNDERGROUND_SHELTER.

Create a readable valley bowl with a high-ground spine:
- Residential District is the protected arrival and basic-supply region.
- Utility District houses the generator/power restoration system.
- Civic Emergency District houses communications and evacuation coordination.
- Flood Corridor is a low route where water state changes traversal risk.
- Mountain Evac Route is the primary high-ground approach.
- High Ground Shelter Zones remain above the approved flood envelope.
- Underground Shelter is optional and may become temporarily unsafe; it is never the only safe refuge.

Use elevation to communicate risk. From the town, the player should be able to identify at least one high-ground landmark and the main evacuation direction. Flooding may make one low route unavailable only when the alternate route remains valid and warning lead time is meaningful.

## 5.2 Environmental state model

Implement a bounded, discrete state model rather than unconstrained fluid simulation. Each eligible region can carry authored states such as Normal, Forecast, Rising, Active, Receding and Recovered. State transitions are server-owned and versioned. Visual water, wind, lighting and debris must be projections of authoritative state.

**Pressure Front:** localized wind/rain pressure affects exposure and selected traversal regions. It does not globally damage all players or erase visibility.

**Flash Flood:** water rises through eligible low-ground channels with a clear flow direction and forecast. It may temporarily alter route costs or close one low route, but not every critical route or shelter.

**Grid Blackout:** affects registered lights and selected service props. It never hides objective text, hazard markers, captions or navigation UI. Emergency lighting and backup battery interactions provide counterplay.

**Structural Shock:** marks a bounded structure/area, warns through creak/dust/shape cues and resolves into a temporary debris or route state. It cannot destroy a unique required objective, all shelters or both evacuation paths.

## 5.3 Survivor gameplay systems

**Forecast reading:** the map board and HUD show current storm phase, wind direction, affected regions and next warned pressure zone. Forecasts are informative but not exact omniscient previews of every future action.

**Power restoration:** obtain components via the utility route or deterministic residential fallback, repair the generator and confirm power state.

**Communications restoration:** after power, repair the civic radio/dispatch network using a distinct repair interaction. This enables evacuation coordination.

**Route clearance:** independent of power restoration. Survivor clears a marked obstruction using a repair kit or deterministic alternate clearance interaction. No physics-based debris pile may be impossible to move in 1v1.

**Flood mitigation:** optional/utility interactions can open a local drainage gate, place an approved flood barrier or activate a pump. These reduce local pressure; they do not permanently cancel the controller.

**Evacuation staging:** gather the required supplies through more than one source, activate the staging point and make the high-ground marker available.

## 5.4 Tempest controller grammar

- **Pressure Front:** selects a bounded eligible region/pressure envelope and duration. Survivor can relocate, use cover or take another route.
- **Flash Flood:** selects a registered low corridor and raises water through warned states. Survivor moves to high ground, uses an approved barrier or reroutes.
- **Grid Blackout:** temporarily interrupts selected registered grid nodes. Backup light/power counters the navigation and service penalty.
- **Structural Shock:** applies pressure to one eligible structure/region after a clear warning. Survivor evacuates, reinforces or reroutes.

The controller uses a server-authoritative command interface, not a physical monster. Each command validates map, region eligibility, phase, cooldown/action budget and effect bounds. No arbitrary client-supplied coordinates, global wipe or direct objective mutation. Every active effect has expiry and cleanup.

## 5.5 Required encounter beat

1. Survivor arrives in Residential District and reads the forecast/map board.
2. Survivor chooses the utility-first or route-clearance-first branch.
3. Power is restored; communications become available.
4. Survivor restores communications and clears the evacuation route in either order.
5. Tempest pressures low ground with a warned flood/front/blackout/shock decision.
6. Survivor uses high ground, drainage, backup power, shelter or an alternate route.
7. Survivor stages evacuation and reaches the extraction marker.
8. Each Survivor individually escapes; the controller cannot indefinitely delay escape with harmless repeat hazards.

## 5.6 Required UI and feedback

- Persistent forecast panel: storm phase, wind direction, affected region and safe high-ground indicator.
- Region map with current route state: open, warned, hazardous, temporarily closed, recovered.
- Waterline and flow direction shown visually and through text/caption.
- Grid status shows powered, backup, interrupted or restored.
- Structural danger zone has countdown/shape cues and a caption.
- Never rely on sound, color or screen shake alone.

## 5.7 Map-specific acceptance

- One Survivor can complete both objective branches sequentially.
- At least one complete evacuation path and one valid shelter remain available through every legal hazard combination.
- If a resource node is cut off, deterministic fallback remains reachable.
- Blackout never removes essential UI or hazard warnings.
- Flood and structural states expire/recover and cannot permanently alter required geometry.
- Controller interface functions without an embodied Threat character.

---

# 6. Cinderline Ridge — Wildfire

**MapId:** CinderlineRidge  
**Pillar:** Disaster survival  
**Core emotion:** reading wind and fuel before a fireline reaches the evacuation route  
**Core loop:** read wind/fire perimeter → restore water → establish firebreak → clear ridge route → signal evacuation → move through the viable corridor and escape.

## 6.1 Spatial composition and traversal

Preserve CR_RANGER_STATION, CR_WATER_TANK_CREEK, CR_NORTH_FIREBREAK, CR_QUARRY, CR_RIDGE_ROAD, CR_LOOKOUT, CR_CAMPGROUND_SHELTER and CR_EVAC_STAGING.

Build a ridge with a clear low-fuel quarry/creek bypass:
- Ranger Station is the safe arrival, map board and basic supply location.
- Water Tank/Creek is the required water/suppression infrastructure.
- North Firebreak is a strategic cleared-ground line with visible width and endpoints.
- Quarry is the low-fuel alternate route and deterministic salvage fallback.
- Ridge Road is the main evacuation route.
- Lookout is a strong orientation landmark and optional beacon.
- Campground Shelter is an optional recovery/rescue region.
- Evac Staging is the final high-ground extraction area.

Two complete approaches to evacuation staging must exist: Ridge Road and Quarry/Creek bypass. Fire can make one route hazardous or temporarily unavailable, never both at once. Smoke must not erase landmark silhouettes, objective text, hazard boundaries and route arrows simultaneously.

## 6.2 Bounded fire/fuel model

Do not implement unconstrained procedural fire spread. Use a server-authored region/fuel graph with discrete states such as Unburned, Forecast, IgnitionWarned, Burning, Smoldering, Suppressed and BurnedOut. Wind modifies eligible spread edges and smoke direction within defined bounds. Fire visuals are projections of the authoritative state.

Every ignition must:
- target a registered eligible fuel region;
- exclude spawn, first objective, required interaction and extraction protection volumes;
- show ember/spot-fire warning and countdown;
- provide a viable suppression, evacuation or alternate-route response;
- resolve into a defined state and clean up temporary effects.

Burned-out ground can become a lower-fuel route, but do not make the safest route obvious or permanent in every match. Keep deterministic enough for players to learn and for Codex to test.

## 6.3 Survivor gameplay systems

**Wind and perimeter reading:** windsocks, flags, smoke drift, ember fall and HUD arrows communicate prevailing direction and active front. Cues agree with each other; no contradictory VFX.

**Water infrastructure:** repair the pump using electrical components/repair kit from the creek or quarry fallback. Restored water enables suppression interactions and refill points.

**Firebreak establishment:** clear a marked corridor to a validated width, using the pump/water and server-authored work interactions. Do not require freeform digging or physics simulation. The firebreak changes the eligible spread graph and gives the Survivor a predictable safety line.

**Route clearance:** clear a fallen-tree or debris obstruction on Ridge Road, with a deterministic Quarry/Creek bypass path. Falling timber is a warned event, not an arbitrary instant route deletion.

**Suppression:** the Survivor can suppress a warned ignition or active local spot fire with a limited, readable resource. Suppression should buy time or preserve a route, not erase the entire controller's role.

**Evacuation signal:** after firebreak and route clearance, activate the signal and make extraction available.

## 6.4 Wildfire controller grammar

- **Wind Shift:** changes wind direction for a bounded period and only affects registered active fronts/smoke. Survivor reads flags/forecast and re-routes.
- **Spot Fire:** warns and ignites one eligible fuel patch. Survivor suppresses, exits or uses firebreak/low-fuel ground.
- **Smoke Surge:** advances a bounded smoke front with visible edge and direction. Landmark and HUD navigation remains legible.
- **Falling Timber:** selects an eligible tree/limb with projected fall direction. It cannot destroy a unique required route or block both evacuation approaches.

The controller operates through the environment-controller interface. No embodied fire monster, arbitrary geometry edits or direct objective mutations. Effects have explicit budget, cooldown, state transitions, expiry and cleanup.

## 6.5 Required encounter beat

1. Survivor arrives at Ranger Station and reads wind/perimeter.
2. Survivor travels to Water Tank/Creek and restores the pump.
3. Survivor establishes the North Firebreak.
4. Survivor clears Ridge Road; Quarry/Creek remains an alternate route.
5. Wildfire controller changes wind, threatens a fuel patch or applies bounded smoke/timber pressure.
6. Survivor chooses suppression versus route change and uses the low-fuel corridor.
7. Survivor signals evacuation and reaches staging.
8. Survivor individually escapes.

## 6.6 Required UI and feedback

- Wind direction and current fire perimeter are always available in a compact HUD panel.
- Region map differentiates unburned, warned, burning, suppressed and burned-out states.
- Spot-fire countdown is shown in world space and text.
- Firebreak width/endpoints are visually legible.
- Water reserve/suppression availability is explicit.
- Smoke opacity is capped so critical route and hazard cues remain readable in reduced-effects mode.
- Audio-muted players receive the same essential warning timing.

## 6.7 Map-specific acceptance

- One Survivor can restore water, establish firebreak, clear route, signal and escape sequentially.
- A required water resource has a deterministic alternate source.
- Wind and ignition cues arrive before their effect.
- Fire cannot propagate into every safe route or protected objective volume.
- Smoke never obscures all navigation and objective information.
- One complete route and one viable shelter remain available through every legal controller state.
- Fire effects recover/expire deterministically and are cleaned at match end.

---

# 7. Shared Survivor, controller, HUD and accessibility requirements

## 7.1 Survivor state and fairness

Codex must inspect the current approved SurvivorState, Combat, Inventory, Resource, Crafting, Shelter, Objective and Escape contracts before implementation. Do not invent replacement APIs. At minimum, the experience must represent alive/active, interacting, injured/downed if approved by the combat contract, escaped, eliminated and disconnected states. State changes must be server-owned and idempotent.

No objective interaction may trap the Survivor in an uninterruptible animation or lock movement for an unreasonably long, untested period. If interrupted, the interaction must resolve according to a defined policy: retain committed progress, roll back only the uncommitted stage, or enter a recoverable state. Never duplicate item consumption or progress on retries.

## 7.2 Inventory and buildables

- Show inventory capacity and item quantity clearly.
- Distinguish ItemId, KitItemId, BuildableId and RecipeId.
- Crafting/placement is atomic: validate recipe, inventory, placement bounds, match/map version, placement exclusions and structure limit before consuming.
- Structures cannot block spawn, objective, extraction, protected corridors or required traversal.
- Structures are tactical aids, never mandatory paid keys or invulnerability.
- Do not add freeform placement until the current server-authoritative placement contract is understood; use registered placement zones if that is the supported implementation.

## 7.3 Controller experience

Monster controllers receive a clear ability bar with eligibility, cooldown, resource/action budget, target/region constraints and recovery state. Disaster controllers receive a region/forecast command interface with eligible regions, effect envelope, cooldown and state feedback. The interface must explain why an action is unavailable.

Do not reveal hidden Survivor information beyond each archetype's authored inference rules. Do not use fake controls or abilities that silently fail.

## 7.4 Map HUD

Every map HUD must contain:
- current required objective and next actionable step;
- compact region/map orientation with named landmarks;
- interaction progress and result;
- inventory/resource feedback;
- extraction readiness and personal escape state;
- controller-specific warning information;
- accessible text/caption equivalents.

Do not overload the screen with permanent panels. Use progressive disclosure: critical active task and imminent warning first; detailed map/objective information on demand. Touch controls need safe tap targets and must not cover interaction prompts. Gamepad focus order must be deterministic.

## 7.5 Accessibility and presentation

- All critical audio cues have visual and text/caption equivalents.
- Color is never the only way to distinguish safe, warned, active or completed states.
- Reduced-effects mode preserves timing, direction and danger boundaries.
- Audio-muted play must retain all essential information.
- Avoid aggressive camera shake, full-screen flashes, excessive bloom and opaque smoke/fog.
- Use consistent interaction hold/cancel semantics across keyboard/mouse, touch and gamepad.
- Test at mobile aspect ratios and safe areas.

---

# 8. Codex execution instructions

## Phase 0 — repository and toolchain reconnaissance (mandatory)

1. Confirm the actual Ruined Season game repository/workspace and branch. The Afterlife Obsidian vault is the design authority; do not assume the vault itself is the active Roblox game workspace.
2. Inspect repository tree, Rojo/project files, place configuration, package/dependency manifests, current source modules, test framework, Roblox Studio MCP tools and asset pipeline.
3. Identify canonical MapCatalog, MapLoader, MapManifestCompiler, MatchContext, ObjectiveService, TrustedInteractionAdapter, Inventory/Resource/Crafting/Shelter, ThreatService, CombatService, MapHazardService, EscapeCoordinator and client HUD modules. If any do not exist, report the exact gap.
4. Read current API contracts and compare source signatures before editing. Do not fabricate a module or method merely because this prompt names a desired responsibility.
5. Identify current map templates, map IDs, marker folders, region/route representation, streaming settings and server/client boundaries.
6. Record baseline commit, branch, tool versions, test commands and available Studio place. Do not claim Studio is connected unless the MCP connection is verified.
7. Produce a source-to-requirement traceability matrix and dependency graph before implementation.

**Phase 0 exit:** a verified repository/toolchain map, source inventory, gap list and ordered implementation plan. No gameplay implementation until actual project workspace is confirmed.

## Phase 1 — shared architecture before map content

Implement or reconcile in dependency order:
1. Immutable MatchContext with MapId, MapVersion, ContentRevision, ObjectiveGraphVersion and catalog versions.
2. Explicit controller modes: embodied hunter versus controller-only environment system.
3. Deterministic manifest compiler and schema/reference validation; fail closed on unresolved required values.
4. Trusted interaction adapter and idempotent server-owned objective progress.
5. Server-owned inventory/resource/crafting/placement transactions and deterministic fallback checks.
6. Threat ability/effect orchestration with owner-specific effect services.
7. Disaster hazard state owner with bounded region graph, warnings, expiry and cleanup.
8. Survivor state and individual escape coordinator.
9. Shared map HUD and accessible telegraph system.
10. MatchPlace bootstrap/composition and cleanup.

Do not build five isolated implementations of the same inventory, objective, telegraph or extraction logic. Shared systems should be shared; map content should be data-driven and versioned.

## Phase 2 — build and validate maps in vertical slices

Recommended sequence:
- Slice A: Hollow Forest + Warden (embodied-hunter reference).
- Slice B: Forgotten Valley + Tempest (controller-only disaster reference).
- Slice C: Rookery Fairgrounds + Bellman.
- Slice D: Ashglass Foundry + Breaker.
- Slice E: Cinderline Ridge + Wildfire.

For each slice:
1. Validate manifest schema and every cross-reference.
2. Greybox region graph and route alternatives.
3. Author spawn, protection, interaction, resource, shelter and extraction markers.
4. Wire objective graph and deterministic fallback paths.
5. Wire controller abilities/hazards and counterplay.
6. Add HUD, audio/visual/caption cues and map board.
7. Run automated tests, then Studio tests through verified tools.
8. Test 1 Survivor + 1 controller first, then approved larger roster configurations.
9. Record exact commit, MapVersion, config, platform, scenario, expected/actual results, defects and evidence.
10. Only then mark the slice's gate status.

## Phase 3 — required automated and Studio test suites

- Manifest schema, duplicate IDs, unresolved TBD, dependency cycle, unreachable terminal, missing cross-reference and version mismatch.
- Every required objective has RequiredPlayers=1 and a sequential solo path.
- Every required item has two paths or a deterministic fallback; depleted/missing cache cannot soft-lock.
- Protected spawn/first-action/required interaction/extraction volumes reject hazards, traps and buildables.
- Interaction spoofing, range, line-of-sight, stale map version, wrong role, wrong phase, duplicate nonce, rate limit and retry idempotency.
- Inventory atomicity, duplicate consumption prevention, craft rollback, buildable placement bounds and structure limits.
- Threat telegraph-to-effect ordering, cooldown/action budget, recovery, counterplay, cleanup and disconnect handling.
- Disaster effect bounds, hazard overlap, route-availability invariant, shelter invariant and state cleanup.
- Extraction readiness versus per-user escape; one player's escape cannot alter another's state.
- Disconnect/rejoin, controller disconnect, no-survivor and no-controller policies per approved contracts.
- Streaming enabled: interactions remain resolvable when client regions stream in/out; server authority never depends on client-retained Instances.
- Keyboard/mouse, touch, gamepad, mobile safe areas, reduced effects, captions and audio-muted comprehension.
- Performance budgets: profile server and client; measure memory, draw/instance count, replication, physics and frame time on representative low-end devices. Do not invent passing numbers; record baseline and approved thresholds.

## Phase 4 — evidence and handoff

For each map produce:
- final region/route graph and greybox screenshots or captures;
- manifest and catalog versions;
- objective DAG and fallback audit;
- ability/hazard state diagrams;
- spawn/protected volume map;
- interaction/marker registry;
- asset manifest with provenance and real IDs only after upload;
- automated test output and Studio evidence;
- 1v1 walkthrough recording;
- mobile/gamepad/accessibility results;
- known issues and unresolved values;
- Codex summary with files changed, commits, tests actually run and tests not run.

## Hard stop conditions

Stop and report rather than guess if:
- actual game repository/workspace or Studio MCP is unavailable;
- a required API contract conflicts with this prompt;
- an existing ID would need migration;
- a numeric value needs owner approval or greybox measurement;
- asset provenance/license is unknown;
- a map cannot preserve a complete required route/shelter;
- one Survivor cannot finish the required graph;
- a test cannot be run in the claimed environment.

**Never report a map as implemented, playable, tested, runtime-ready or released based only on written files, generated source or static inspection.**

---

# 9. Completion matrix

| Map | Pillar | Controller mode | Core system to prove | Status |
|---|---|---|---|---|
| The Hollow Forest | Monster | Embodied hunter | Trace inference, decoys, committed pursuit and facility repair | Design handoff |
| Rookery Fairgrounds | Monster | Embodied hunter | Cue verification, bounded misdirection and attraction route state | Design handoff |
| Ashglass Foundry | Monster | Embodied hunter | Heavy attack lanes, hard cover and industrial control interactions | Design handoff |
| The Forgotten Valley | Disaster | Controller-only | Forecast, bounded flood, grid and structural state | Design handoff |
| Cinderline Ridge | Disaster | Controller-only | Fuel graph, wind, firebreak, suppression and smoke routing | Design handoff |

**Current truth:** this document is a design and Codex handoff. It does not mean any new map geometry, runtime service, gameplay code, Roblox asset, Studio test or playable build has been produced.


## 10. Known game-repository target and verified source mismatches

The connected GitHub account exposes a separate Roblox game-code repository: **`enginejank-arch/Afterlife`**. A relevant existing branch is **`feature/ruined-season-five-map-runtime-foundation`**. These are repository-discovery facts, not authorization to overwrite, merge or deploy. Codex must inspect the live branch tip and confirm the owner intends that branch before writing.

Static inspection of that branch's current files found these concrete integration constraints:

- `src/server/Services/MapLoader.lua` (blob `2fa0f32808f7f6edabbd164262f2673f24a3a6ff`) requires a `SurvivorSpawns` folder, a physical `ThreatSpawn` BasePart, `ObjectiveDefinitions`, `ResourceSpawns` and `ShelterZones`. It removes those server-only folders from the replicated clone but returns their references to the server. This physical ThreatSpawn contract is incompatible with Tempest/Wildfire unless the loader/context is explicitly revised to support controller-only mode.
- `src/server/Services/ObjectiveService.lua` (blob `6cf58331294e03b98fd484dea1b0fa542c2a438e`) hardcodes only `ForgottenValley` and `HollowForest` in `InitializeObjectives`. It accepts progress amounts through `UpdateProgress`, relying on a trusted adapter to validate world interactions before the call. The code still stores a match-level `FinalEscapeComplete` boolean; do not use it as an individual escape ledger.
- The repository README states that actual map assets are absent and the full MatchPlace gameplay runtime is not integrated. The map work must not be represented as playable merely because modules or templates are authored.
- The map catalog, objective interaction adapter, resource/inventory/crafting/shelter services, controller abilities, environment hazard owner, client HUD and complete MatchPlace composition must be checked against current branch-tip source before implementation. Names in this prompt are responsibilities, not proof that matching modules/APIs exist.

**Codex must reconcile these source facts with the latest API contracts and the live branch tip.** If source has advanced since this inspection, prefer current source and record the difference. Do not blindly copy these older blob-level observations into implementation assumptions.


# 11. Full per-map design authorities — required reading before implementation

Codex MUST read and implement against all five detailed blueprints, not infer map content from this master summary:
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/01 - The Hollow Forest Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/02 - The Forgotten Valley Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/03 - Rookery Fairgrounds Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/04 - Ashglass Foundry Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/05 - Cinderline Ridge Complete Gameplay Blueprint]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]]

Treat existing MapIds, ObjectiveIds, AbilityIds and route IDs as authoritative. The interaction registry reserves additional stable InteractionIds. The buildable placement-zone registry requires an explicit versioned manifest/compiler extension. Do not silently omit these registries or assume they are already consumed by runtime.

# 12. Corrected source-branch reconnaissance — 27 December 2026

The designated code-repository candidate is **enginejank-arch/Afterlife**, branch **feature/ruined-season-five-map-runtime-foundation**. This is a found branch, not proof that a local Codex/Studio workspace is connected or that this branch is the user's selected writable branch. Codex must verify the current tip before modifying anything.

Reconciled current source facts from that branch:
- `src/server/Services/MapCatalog.lua` blob `e8bc1f7ed9662081b2dd28152bc6fd4a5871f899` registers all five V1 MapIds and role/controller mode. Each entry still has `RuntimeReady = false`.
- `src/server/Services/MapLoader.lua` blob `2fa0f32808f7f6edabbd164262f2673f24a3a6ff` calls `MapCatalog.IsKnown(mapId)`; do **not** report that this branch's MapCatalog/MapLoader whitelist is still limited to the original two IDs. However, MapLoader requires a physical `ThreatSpawn` BasePart plus map folders, which is not compatible with controller-only Tempest/Wildfire until the context/template contract is explicitly changed. Map templates/assets are not confirmed present.
- `src/server/Services/ObjectiveService.lua` blob `6cf58331294e03b98fd484dea1b0fa542c2a438e` still hardcodes only `ForgottenValley` and `HollowForest` in `InitializeObjectives`. It expects objective folders/attributes, accepts caller-provided progress amounts after an upstream trusted adapter, and stores a match-wide `FinalEscapeComplete` flag rather than a per-user escape ledger.
- `src/match/MatchPlaceBootstrap.server.lua` blob `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15` constructs backend, arrival/profile and monetization services, but does not construct the full match gameplay graph (MapLoader, ObjectiveService, RoleService, MatchService, MatchRuntimeService and related owners).
- README at the inspected branch states actual map assets are absent and the full MatchPlace runtime is not integrated.

These are branch-snapshot observations. If the live branch tip differs, Codex must inspect current source and amend this source-reconciliation note. Avoid carrying forward stale main-branch claims.

# 13. Platform implementation references

Before authoring runtime interactions, read current Roblox Creator Hub guidance:
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming) — streamed Workspace instances can load/unload on clients; server logic must not depend on a client retaining a distant instance.
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary) — validate client-triggered state changes and proximity/permission claims on the server.
- [Proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts) — prompts are input/presentation affordances, not a security boundary.
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote) — use remotes only as intent transport; the server owns authoritative state.

The current API contracts and source code remain the implementation authority. These references do not authorize a new API shape without reconciliation.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] — detailed per-map environment kits, landmarks, interactive props, state variants, audio, VFX, HUD assets, performance and provenance requirements.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]] — full optional objectives, environmental storytelling, risk/reward steps and non-blocking InteractionIds for all five maps.

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]] — per-map design status, remaining manifest/runtime blockers and ordered Codex gates.


# 14. Roblox platform research requirements — mandatory before implementation

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].

Codex MUST add these checks to the source-to-requirement traceability matrix:
1. Streaming-safe interaction markers and prompt lifecycle; no client dependency on a streamed-out target.
2. Stable InteractionId/MapVersion requests; no arbitrary client Instances, paths or coordinates.
3. ProximityPrompt exploit handling, server-side range/LOS/role/phase/state validation, server-measured interaction work time and rate limits.
4. Network ownership and collision-authority policy for every gameplay-relevant movable assembly.
5. Reliable event/snapshot semantics for critical state; UnreliableRemoteEvent restricted to disposable presentation.
6. Reduced motion, preferred text/transparency and independent audio categories.
7. MicroProfiler, streaming minimum-radius traversal, low-end memory/performance and stream-out/revisit evidence.

Before implementation, re-open current Roblox Creator Hub pages linked in the research delta. Documentation can change; record source access date and relevant property/API versions. Do not change Workspace streaming settings, server-authority model or asset streaming mode without profiling the existing game place.


# 14. Latest spawn, topology and encounter-fairness research — mandatory

Before generating or validating a map, read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]] and apply these requirements:

- exactly 11 unique Survivor spawn markers per map for the 1–11 Survivor roster;
- do not use a fixed lexical assignment that gives the lone Survivor marker `01` every match; author a server-seeded/reproducible unique spawn plan;
- test every spawn position in 1v1 against the map's valid Threat start/ControllerAnchor, first task and opening-protection policy;
- test all eleven positions simultaneously for full-roster spacing, exit circulation and camera/character collision;
- record a versioned migration from legacy named A/B spawn candidates to numbered slots; don't silently change stable IDs;
- distinguish objective DAG, abstract region route graph and physical traversal graph;
- use Navigation Mesh visualization/pathfinding diagnostics as preflight, then physically traverse every required route with actual character rigs and inputs;
- measure spawn-to-first-action, objective travel time, route choice, exposure, chokepoint control, reprieve windows, hazard route integrity and escape approach;
- do not set numeric route/traversal/exposure thresholds until greybox baseline and owner-approved playtest evidence exist.

## 15. Current implementation branch reconciliation — mandatory before code changes

The map implementation is now split across multiple draft PR lineages. Codex must inspect current head SHA and base relationship before editing or merging:
- Greybox/manifest: PR #16 → #21 → #33 → #34.
- Loader/readiness: PR #17 → #24; compiler-integration path also has PR #35 on a separate party-continuity stack.
- Participant/combat/threat: PR #35 → #36 → #37 → #40.
- MatchPlace composition contract: PR #50 is documentation-only; #51 addresses admission departures. Neither proves a complete composition root.

PR #24 and PR #35 have mode-aware ControllerAnchor/ThreatSpawn logic and eleven-spawn validation in their own source branches. They are draft and not automatically integrated with the manifest/greybox branch. Compare diffs; choose one canonical chain. Do not merge duplicate MapLoader/MapCatalog/MatchPlace bootstrap variants blindly.

The PR #34/#35 compiler compiles typed Luau `MapManifestCatalog` data; it is not a raw YAML parser. Ensure Obsidian YAML and code-side projection have a versioned source-generation/parity test so they cannot silently diverge.

The Disaster Controller Strategic Command Deck is currently a proposal. Implement bounded map camera, region board, ability console, controller-private payload and safe teardown before claiming Tempest/Wildfire player experience complete.


# 16. Pathfinding, physical traversal and real-device validation — mandatory

Before declaring any map greybox complete, Codex MUST:
1. use Studio Navigation Mesh and Pathfinding Modifier visualizations with a Survivor-sized agent profile;
2. keep abstract route graph, navigation mesh reachability and human physical traversal as separate evidence layers;
3. remember PathfindingService defaults to shortest path; PathfindingModifier costs are diagnostic/future-AI inputs, not human route-balance authority;
4. validate dynamic blockage and path recovery (Path.Blocked) where AI movement exists, and separately verify player movement through each route state;
5. test region stream-out/revisit because streaming can change client-side path availability;
6. use physical low-end mobile hardware for final performance sign-off, including frame time, memory, load, input/latency and sustained-session thermal effects.

Reference: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


## Disaster Controller Command Deck — required implementation authority

Before implementing Tempest or Wildfire, read [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]]. It reconciles the PR #21 proposal with the PR #40 DisasterControllerService source branch and specifies the required client snapshot/recovery gap. The Command Deck must be a controller-only context, never a physical Monster spawn.


# 16. Catalog, spawn and projection parity — hard Codex gate

Before building map templates or enabling production compilation, Codex MUST read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]] and the current source-stack audit.

The current draft source contains a material parity mismatch:
- YAML maps have 11 numbered Survivor spawns per map and MAT/SUPPLY/TOOL/KIT identifiers.
- The typed Luau MapManifestCatalog still uses two legacy A/B spawn candidate IDs per map and ITEM_ resource identifiers.
- The compiler validates a non-empty unique candidate array, not an exact count of eleven.
- MapLoader checks eleven template spawn parts but does not assert their ID set equals the compiled manifest candidate set.
- The code-side SharedCatalog does not define every map-specific item/recipe in the five map YAMLs.
- The vault catalog uses separate ItemId, KitItemId, BuildableId and RecipeId types; code KIT_ prefixes cannot be assumed to represent the same type.

Required implementation:
1. establish one canonical source and a versioned YAML-to-Luau generator or full field-level parity checker;
2. migrate A/B candidates to numbered IDs 01 through 11 with an explicit versioned alias table;
3. enforce exactly eleven unique candidate IDs with correct map prefixes in compiler;
4. enforce exact equality between candidate IDs and actual template spawn marker IDs in MapLoader;
5. build a complete typed crosswalk for shared/map-specific inventory, tools, consumables, collectibles, placement kits, BuildableIds and recipes;
6. reject any missing, ambiguous or type-conflicting identifier before production compile;
7. version all changes and keep RuntimeReady=false until owner-approved.

See also [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]].

# 18. Greybox generator audit — mandatory correction before first Studio review

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]]. The current prototype generator has confirmed extraction placement errors in Forgotten Valley and Ashglass Foundry, a Rookery shelter marker fallback in the wrong region, and opening-protection markers explicitly marked `GameplayProtectionImplemented=false`. It builds a flat 470×360 ground plane, 78×68 region tiles and straight 18-stud route strips; this is not production topology. Before the first meaningful map review, change extraction placement to an explicit `extractionRegionId` that matches the final objective region; use explicit `shelterRegionIds` instead of string matching; do not represent protection markers as functioning protection; and keep objective prompts disabled until the trusted interaction runtime exists. The script writes prototypes to Workspace, not production ServerStorage templates.


## 19. Greybox validator coverage — do not treat structural PASS as map validation

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]]. The current validator checks abstract route connectivity, marker/folder counts, objective DAG and one extraction BasePart. It does **not** assert that extraction is placed in the final objective's declared region, that spawn names equal the eleven manifest IDs, that ResourceSpawns/ShelterZones exist and are correctly assigned, or that objective prompts are enabled/handled (the generator intentionally disables them). It also does not check physical corridor traversal, spawn clearance, hazard/protection overlaps or full route invariants. Extend the validator as specified in the research audit; keep explicit human Studio geometry/traversal blockers.


## 21. Objective-point region parity — hard pre-compile gate

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]].

The game-repository YAML currently has objective-point defects:
- all six Rookery points repeat RF_FIND_MAINTENANCE_ACCESS / RF_MAINTENANCE_TUNNEL;
- all six Ashglass points repeat AF_LOCATE_CONTROL_STATION / AF_CONTROL_LOFT;
- all six Cinderline points repeat CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK.

Do not build those point projections. Correct each `pointId → ObjectiveId → RegionId` assignment against the approved blueprint and interaction registry. The extraction marker must also match the FinalEscape objective's declared region.

Hollow Forest and Forgotten Valley point mappings are largely aligned, but HF_PREPARE_EXTRACTION region needs explicit decision because the blueprint describes Radio Room/cable/antenna work while the code YAML places the point in Facility Exterior.

Use the audit's recommended schema: InteractionPointId is a physical authored marker; InteractionId is an individual server action; ObjectiveId owns progress; RegionId identifies the point; StageId/sequence defines multi-step actions. Do not equate a station marker to one one-shot interaction when the objective needs diagnose/install/repair/verify stages. All client progress values remain untrusted.


## 23. Full content projection parity — resources, shelter zones and objective points

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]] and [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]].

Do not stop at MapId and AbilityId parity. PR #21 YAML and PR #35 Luau projection also disagree on resource-node granularity, some map-specific ItemIds, shelter-zone counts/regions and allowed BuildableIds. The generator's hard-coded objectiveRegions table is a fourth representation: for Rookery/Ashglass/Cinderline it contains correct point-region targets while the YAML objectivePoints arrays are malformed. Require full semantic parity for every resource, shelter/placement zone, point, interaction, route, hazard and extraction field. Aggregated resource caches are acceptable only when generated catalog semantics exactly preserve item access and fallback paths. Do not resolve a mismatch by silent deletion or allowlist expansion.


## 24. Physical interaction-point and stage registry — required implementation authority

Read [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]] and the [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]].

Keep physical InteractionPointId separate from InteractionId, ObjectiveId, RegionId, TargetMarkerId and StageId. One station may host multiple sequential server interactions; the server chooses the only valid next stage from committed state. Do not use one giant prompt to advance multiple stages or permit client progress/stage selection.

The point/stage registry is the proposed authoring crosswalk for the current YAML defects. Codex must resolve all approval-required point regions before compiling.


## 25. Compiled objective graph vs runtime template — critical parity gate

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]].

The compiler validates `RequiredPlayers == 1` on its typed Luau projection, but the inspected MapLoader retains the compiled Manifest and the raw ObjectiveDefinitions folder independently. The inspected ObjectiveService then calls GetTemplate(mapId) and reads RequiredPlayers/RequiredProgress/Dependencies from that template folder; it does not consume the compiled Manifest.Objectives or compare the two sources.

Before implementing objective interactions or enabling any map:
- make the loaded per-MatchId compiled manifest the one runtime objective source, or implement exact MapLoader template-vs-manifest objective parity and fail closed;
- have ObjectiveService initialize from the version-pinned loaded MapData/compiled graph, not a fresh unpinned template lookup;
- reject missing/extra objective definitions and mismatched RequiredPlayers, RequiredProgress, Dependencies, ObjectiveType, FinalEscape and names;
- set RequiredPlayers=1 in canonical authored YAML for the fixed V1 rule;
- do not promote Luau RequiredProgress=1 placeholders into live tuning;
- add per-objective progress rule/stage definitions and prove one Survivor can complete each graph.

A passing MapManifestCompiler test alone does not prove the graph used in a match is the graph it validated.


## 26. Multi-stage objective progress — hard source/runtime gate

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]].

Many map tasks require ordered actions. The current ObjectiveService only accumulates ProgressAmount toward RequiredProgress; it has no StageId or expected-stage owner. The old prompt adapter connects ProximityPrompts directly and advances progress without a stage sequence. A RequiredProgress counter cannot enforce action order.

Codex must implement a single server-owned stage-state owner (new ObjectiveStageService or a versioned ObjectiveService extension). The owner derives the only allowed next StageId, commits it once, then updates objective completion when all required stages/predicates pass. Future-stage TargetStableIds must be rejected even if the client submits them. No client StageId or progress delta is accepted.

The current game source contains both ObjectiveInteractionAdapter and TrustedInteractionAdapter. MatchService is wired to the legacy prompt adapter; TrustedInteractionAdapter is not wired, requires a compiled manifest.Interactions field that the current compiler does not emit, and depends on AllowRequest/GetMatchContext policy callbacks not found in the inspected composition. Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]] before selecting the canonical adapter.


# 27. Canonical interaction pipeline — adapter conflict and target-stage contract

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

The transaction-port branch has both ObjectiveInteractionAdapter and TrustedInteractionAdapter, but MatchService is wired to the legacy prompt adapter. The compiler branch has no Interactions output; TrustedInteractionAdapter needs manifest.Interactions and injected AllowRequest/GetMatchContext policy. ReadinessGate checks module presence only.

Codex must choose one canonical mutation gateway. Preferred candidate is TrustedInteractionAdapter after versioned compiler/policy integration. Extend the point/stage registry with unique TargetStableId per InteractionId (TGT_<InteractionId>); permit multiple stage targets at one station only with server-owned expected-stage validation. Prevent dual-write from legacy prompts.


## 28. Threat ability phase/effect routing and counterplay parity — mandatory

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]].

The 21 AbilityIds match across the vault and PR #40, but the source architecture has overlapping generic ThreatService and specialized MonsterControllerService/DisasterControllerService paths. Select one canonical mutation owner before implementing effects. Reconcile ability phase allowlists with MatchService's Active/Escalation/FinalObjective phases; do not inherit a global Active-only default if later pressure is intended. Validate effect-route ownership (Combat, ThreatIntel, Movement, MapHazard, Shelter) through public services and one EffectId/cleanup policy. Ensure every counterplay route references an actual registered interaction/target and cannot permanently block mandatory paths.
