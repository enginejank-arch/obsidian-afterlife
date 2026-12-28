# Ruined Season — Extra Threat & Map Expansion Register

**Document ID:** RS-EXP-001  
**Project:** Project 001 — Ruined Season  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** Owner-directed expansion register; candidate concepts are proposals, not approved content  
**Authority:** Canonical Obsidian vault. Subordinate to the owner decision register, V1 Map Portfolio, OD-067 lobby/match architecture, shop architecture and Ruined Season Art Direction Bible.

## 1. Purpose and scope firewall

This is the single intake and design-control surface for threats and dedicated maps beyond V1. It records candidate identities, gameplay grammar, map fiction, objectives, counterplay, production dependencies, validation gates and decision state.

**It does not expand V1.**

### V1 remains exactly five pairings

| V1 MapId | Map | Threat | Pillar |
|---|---|---|---|
| HollowForest | Hollow Forest | Warden | Monster |
| RookeryFairgrounds | Rookery Fairgrounds | Bellman | Monster |
| AshglassFoundry | Ashglass Foundry | Breaker | Monster |
| ForgottenValley | Forgotten Valley | Tempest | Disaster |
| CinderlineRidge | Cinderline Ridge | Wildfire | Disaster |

The approved V1 composition remains three Monster experiences and two Disaster experiences. No candidate below is a sixth V1 map, replacement, hidden launch dependency or reason to delay V1 acceptance.

### Scope rules

1. V1 MapIds and threat identities remain stable. Expansion IDs below are register-only references, not runtime MapIds, ThreatIds, product IDs or asset IDs.
2. No candidate appears in V1 voting, matchmaking, lobby destination navigation, map manifests or the live shop catalog.
3. A candidate is not promoted because a concept, GDD entry, contract, prototype or source scaffold exists.
4. Every new threat receives one dedicated map. Do not pair an expansion threat with an existing V1 map merely to reduce production cost.
5. Shared systems may be designed for reuse, but expansion-specific content remains separately versioned and feature-gated.
6. Approval of an expansion concept does not authorize implementation, Studio execution, human playtesting, publishing, deployment, monetization or release.
7. Do not invent prices, product IDs, currency, balance values, map dimensions, asset rights or production dates.

## 2. Approved multiplayer and product constraints inherited by expansion

All expansion content inherits the approved standard match and social-lobby contracts.

- Social Waiting Room: minimum 1, maximum 24 members.
- Standard match: minimum 2, maximum 12 participants.
- Every standard match has exactly one human-controlled Monster or Disaster Threat Controller and 1–11 Survivors.
- A 24-member social lobby is not a 24-player match roster and must never be transferred wholesale.
- Queued groups remain indivisible. Groups that do not fit remain intact and deferred; never silently split them.
- Approved premade parties of 2 or 3 queue as Survivor groups and must fit completely.
- Post-match continuation is opt-in per player, preserves intact parties, and creates a fresh MatchId and fresh role assignment.
- Matchmaking targets a full 12-player roster over an approximately 30-second fill window. Start immediately if 12 valid participants are secured earlier. At expiry, start the available valid roster if it contains exactly one Threat Controller and at least one Survivor; the minimum valid match is 1v1. The fill window must not delay a full roster.

### Shop boundary

The V1 shop is the Outfitter & Exchange inside The Junction. Its proposed product families cover Survivor cosmetics, the five V1 Threat identities, lobby/social expression and profile presentation. Commerce remains deterministic and cosmetic-only.

Expansion threats may receive cosmetic planning entries only after the threat/map content is separately approved and each product is separately approved. No paid ability, cooldown, damage, detection, objective, shelter, resource, map-access, matchmaking or counterplay advantage is permitted. No expansion map or threat may be paywalled.

## 3. Candidate portfolio

All four entries below are **concept proposals only**. Names, mechanics and map premises are working identities. None has owner approval, final lore, stable production IDs, approved assets, a complete map specification, a compiled manifest or runtime implementation.

| Register ID | Working threat | Dedicated map | Pillar | Distinct gameplay grammar | State |
|---|---|---|---|---|---|
| EXP-MON-01 | The Marionettist | Gallowglass Hotel | Monster | Physical decoys, tether anchors and prop manipulation | Candidate |
| EXP-MON-02 | The Burrower | Morrow Deep Mine | Monster | Subsurface route network and telegraphed emergence | Candidate |
| EXP-DIS-01 | The Whiteout | Blackglass Alpine Resort | Disaster | Snowpack, avalanche corridors, wind and cold exposure | Candidate |
| EXP-DIS-02 | The Faultline | Red Fault Quarry | Disaster | Seismic stress, slope failure and infrastructure instability | Candidate |

These register IDs are stable references for discussion only. Do not copy them into runtime catalogs.

---

## 4. EXP-MON-01 — The Marionettist / Gallowglass Hotel

**Pillar:** Monster survival  
**Working fantasy:** An embodied hunter that manipulates staged figures, suspended props and tethered objects to create route pressure.  
**State:** Concept proposal; not owner-approved.

### Unique threat grammar

The Marionettist must not become another sound-misdirection Bellman or Warden-style tracking hunter. Its signature is visible physical manipulation of the environment.

Candidate abilities:

- **Stringline Set:** place a limited tether between an authored anchor and a movable prop. The tether creates a visible, inspectable danger lane and cannot appear without a readable setup.
- **Puppet Shift:** move one registered decoy or prop between predefined positions. Movement has a visible tell and cannot impersonate a real Survivor, objective prompt, system message or player UI.
- **Curtain Pull:** commit to a short, bounded attack or route obstruction along a marked line. It has a wind-up, a clear response lane and a recovery window.

No ability may create an unavoidable hit, permanently block an objective or extraction, or falsify authoritative UI.

### Dedicated map

Gallowglass Hotel is a derelict multi-storey hotel and event venue with a grand atrium, guest wings, service corridors, kitchen/loading spaces and a rooftop evacuation approach.

Candidate regions:
- Front entrance/reception: protected opening, orientation and basic supplies.
- Grand atrium: central landmark with multiple sightlines and cover islands.
- Guest wings: looping room corridors with inspectable prop placements.
- Service corridors/laundry: alternate traversal and repair resources.
- Ballroom/stage: high-risk anchor-control space, never the sole mandatory route.
- Rooftop/service lift: extraction approach with a second viable route.

### Candidate required objective graph

1. **GH_RESTORE_EMERGENCY_POWER** — restore a safe power circuit; deterministic salvage fallback.
2. **GH_IDENTIFY_CONTROL_ANCHORS** — inspect and disable the required anchor network; each anchor is individually accessible.
3. **GH_RELEASE_SERVICE_LIFT** — restore the lift or its explicitly approved fallback route.
4. **GH_ACTIVATE_EXTRACTION** — server-authorized extraction activation.
5. **GH_EXTRACTION_READY** — make the marker usable; individual Survivor escape remains separate.

Every required step must be sequentially completable by one Survivor. No simultaneous switches, second-person holds, voice dependency, rare-drop gate or paid item gate.

### Survivor counterplay

- Tether lines, anchor motion and prop movement have consistent visual/audio tells with caption/visual equivalents.
- Survivors can inspect a suspicious prop from a safe angle and distinguish it from a real player or objective.
- A limited, earnable interaction can disable or temporarily neutralize a tether anchor.
- At least two routes remain viable around critical anchor clusters.
- The Marionettist's committed attack exposes a recovery window.
- Decoys never change objective state, create false completion feedback or imitate player identity/UI.

### Production dependencies and risks

- New Monster controller definition and server-owned ability catalog entries.
- Registered prop/anchor state machine with server authority, interaction validation and cleanup.
- Map-specific decoy placement validation and streaming-safe anchor references.
- Telegraph, caption, animation and sound cue packages under the Art Direction Bible.
- Objective graph, resource fallback and extraction manifest.
- Anti-camping and anti-stall tests for anchor placement.
- Readability test to ensure deception is inspectable rather than arbitrary.

**Primary risk:** deception feels unfair if props are not distinguishable. The visual grammar must be learnable and consistent.

---

## 5. EXP-MON-02 — The Burrower / Morrow Deep Mine

**Pillar:** Monster survival  
**Working fantasy:** An embodied hunter that traverses a bounded underground tunnel network and threatens the Survivor through ground vibration and marked breach points.  
**State:** Concept proposal; not owner-approved.

### Unique threat grammar

The Burrower must not duplicate the Warden's broad trail-reading or the Breaker's direct structure-breaking. Its identity is route topology and subterranean emergence.

Candidate abilities:

- **Tremor Sense:** detect recent movement in a broad tunnel/ground sector, never exact persistent position or through-wall tracking.
- **Deep Passage:** move through a server-authored tunnel graph; the threat cannot freely tunnel through arbitrary map geometry.
- **Breach Warning:** mark an authored emergence point with dust, gravel movement, cracks and a directional cue before the threat can emerge.

No emergence may occur without a response window. The Burrower cannot emerge inside protected spawn, objective interaction or extraction volumes.

### Dedicated map

Morrow Deep Mine is a disused deep mine with a surface processing yard, shaft complex, service tunnels, ventilation galleries, pump rooms and a hoist extraction route.

Candidate regions:
- Surface yard/intake: safe orientation and initial supplies.
- Main shaft: major landmark and vertical traversal.
- Ventilation galleries: route-control and airflow objectives.
- Pump chamber: required utility interaction.
- Ore haul tunnels: risky alternate routes with marked breach points.
- Maintenance refuge: limited shelter and recovery.
- Hoist house/surface lift: extraction approach.

The map needs more than one route between critical regions. Tunnel graph edges and emergence points are authored, finite and versioned.

### Candidate required objective graph

1. **MD_RESTORE_VENTILATION** — restore airflow and reveal safe tunnel states.
2. **MD_RESTORE_HOIST_POWER** — power the haul/hoist system using deterministic component sources.
3. **MD_CLEAR_HOIST_ROUTE** — clear or secure the final lift approach.
4. **MD_ACTIVATE_SURFACE_LIFT** — server-authorized extraction activation.
5. **MD_EXTRACTION_READY** — make the lift marker usable; individual escape remains separate.

The one Survivor must complete each step sequentially. Optional ore/research recovery never gates extraction.

### Survivor counterplay

- Tremor cues communicate a broad direction/sector, not exact location.
- Every emergence point has a clear warning and a route response.
- Survivors can close or temporarily disable selected tunnel gates through earned map interactions.
- Ventilation controls reveal tunnel state and can force a predictable route trade-off.
- Surface and tunnel routes provide alternate paths; no single tunnel gate can lock all required objectives.
- The Burrower is exposed to a readable recovery window after a failed breach or committed attack.

### Production dependencies and risks

- Authored tunnel graph and controller traversal state machine.
- Server-authoritative tunnel occupancy, emergence reservations and collision-safe exits.
- Dust/crack/rumble cue system with accessible equivalents.
- Anti-camping rules for shaft exits and objective rooms.
- Vertical streaming, pathfinding, network replication and collision validation.
- Map-specific resource and shelter definitions.
- Objective and extraction manifest with solo fallback acquisition paths.

**Primary risk:** underground movement creates unavoidable surprise attacks or route lockouts. Emergence must be constrained to authored, forecastable points and tested in 1v1.

---

## 6. EXP-DIS-01 — The Whiteout / Blackglass Alpine Resort

**Pillar:** Disaster survival  
**Working fantasy:** A player-controlled alpine hazard system built around wind shear, snowpack instability, avalanche corridors and cold exposure.  
**State:** Concept proposal; not owner-approved.

### Unique disaster grammar

The Whiteout is an environmental controller, not a melee creature. It must be distinct from Tempest's storm/flood/power pressure and Wildfire's fuel/wind/fire pressure.

Candidate hazard controls:

- **Wind Shift:** redirect a bounded wind corridor that affects exposed traversal and snow drift. Forecast flags and wind indicators communicate the change.
- **Snow Load:** increase stress on one registered slope or roof zone. Snow deformation and crack cues precede failure.
- **Avalanche Release:** trigger one prepared avalanche lane after a clear forecast and response interval. It cannot erase every route or strike the protected opening area.

Cold exposure may create pressure only if shelters, warmth and recovery are deterministic and readable. Avoid an unavoidable global timer.

### Dedicated map

Blackglass Alpine Resort is a remote mountain resort with a base village, ski infrastructure, avalanche-control station, lift network, service tunnels and high-ridge evacuation route.

Candidate regions:
- Base village: protected opening and first supplies.
- Resort operations building: communications and power.
- Avalanche-control station: hazard information and route mitigation.
- Lower slopes: variable exposure and multiple traversable corridors.
- Service tunnels: alternate protected route.
- High ridge/lift terminal: extraction staging.
- Heated shelter zones: limited, clearly marked recovery.

### Candidate required objective graph

1. **BA_RESTORE_WEATHER_BEACON** — restore the forecast/beacon network.
2. **BA_STABILIZE_SHELTER_HEAT** — restore one safe warmth/shelter path.
3. **BA_CLEAR_RIDGE_EVAC_ROUTE** — clear or validate the evacuation corridor.
4. **BA_RELEASE_EVAC_LIFT** — activate the lift or an approved deterministic fallback.
5. **BA_EXTRACTION_READY** — enable the marker; individual escape remains separate.

Branches may be completed in either order where dependencies permit, but never require simultaneous players or timed concurrent tasks.

### Survivor counterplay

- Wind direction, slope flags, snow cracks and avalanche warnings are readable without headphones.
- Forecasts provide a meaningful response interval.
- Shelters and service tunnels are safe enough to make route choice meaningful, not invulnerable.
- A Survivor can choose a longer protected route instead of crossing a high-risk slope.
- Avalanche lanes are bounded and cannot cover all critical paths.
- Heat and shelter supplies have deterministic fallback sources.

### Production dependencies and risks

- Disaster Controller command interface and server-authoritative hazard scheduling.
- MapHazardService support for snow drift, slope stress, wind and bounded avalanche effects.
- Snow accumulation and roof/slope state replication with performance budgets.
- Forecast UI, world indicators, captions and reduced-effects behavior.
- Shelter/heat ownership and deterministic recovery rules.
- Terrain and traversal validation across mobile, gamepad and keyboard/mouse.
- Objective graph, evacuation marker and versioned hazard catalog.

**Primary risk:** global visibility loss or unavoidable avalanche pressure. Whiteout effects must never remove essential navigation or hazard information.

---

## 7. EXP-DIS-02 — The Faultline / Red Fault Quarry

**Pillar:** Disaster survival  
**Working fantasy:** A player-controlled seismic and geotechnical hazard system built around ground stress, slope failure, aftershocks and industrial infrastructure instability.  
**State:** Concept proposal; not owner-approved.

### Unique disaster grammar

The Faultline must not become a Breaker reskin. Breaker is an embodied Monster applying committed physical pressure; Faultline is a distributed environmental system with forecastable ground and infrastructure states.

Candidate hazard controls:

- **Stress Front:** increase seismic stress in one bounded region. Gauges, vibration and visible cracks communicate the risk.
- **Aftershock:** trigger a smaller follow-up event only after the first event changes a registered hazard state and a new warning is presented.
- **Slope Failure:** release one authored slope or quarry face after visible deformation. It cannot permanently delete all routes or objective access.

Gas or dust hazards may be added only if they have clear detection, ventilation and recovery mechanics. Do not stack multiple invisible damage-over-time systems.

### Dedicated map

Red Fault Quarry is an industrial quarry settlement with terraced excavation faces, a processing plant, maintenance tunnels, a water-control station, a workers' village and a service tram evacuation route.

Candidate regions:
- Workers' village: protected opening and first supplies.
- Processing plant: power and communications.
- Quarry terraces: bounded slope-risk zones.
- Support galleries: route stabilization and inspection.
- Gas/ventilation station: optional or required only if its counterplay is fully authored.
- Tram control house: extraction prerequisite.
- Stable ridge approach: alternate route and final staging.

The route graph must preserve a protected corridor and at least one alternate route around every critical hazard zone.

### Candidate required objective graph

1. **RFQ_RESTORE_CONTROL_POWER** — restore the seismic monitoring/control network.
2. **RFQ_STABILIZE_SUPPORTS** — brace or release the required support structures.
3. **RFQ_CLEAR_TRAM_ROUTE** — clear and validate the service tram corridor.
4. **RFQ_ACTIVATE_EVAC_TRAM** — server-authorized activation.
5. **RFQ_EXTRACTION_READY** — make the marker usable; individual escape remains separate.

A required gas/ventilation objective is not included until the gas hazard has a complete and fair detection/counterplay model.

### Survivor counterplay

- Stress gauges, ground cracks, dust and structural creaks forecast events.
- The Survivor can inspect a registered hazard zone and choose a safer route.
- Bracing or relief interactions reduce one bounded hazard state; they do not grant permanent immunity.
- The Controller cannot trigger an untelegraphed collapse under a Survivor or permanently remove all required routes.
- Aftershocks require a fresh warning and cannot chain without a response interval.
- Every required repair has an alternate deterministic resource path.

### Production dependencies and risks

- Seismic hazard state machine and MapHazardService integration.
- Versioned stress-zone, slope and support definitions.
- Server-authoritative terrain/prop state; no arbitrary client-driven geometry mutation.
- Collision, physics, replication and performance tests for moving debris.
- Structural damage ownership and ShelterService interaction rules.
- Forecast cues, accessibility equivalents and map-specific safe-route validation.
- Objective graph and extraction fallback.

**Primary risk:** physics instability and destructive hazards that invalidate navigation. Keep geometry changes bounded to authored states and validate route reachability after every transition.

---

## 8. Shared architecture and production dependencies

Expansion content should extend the existing architecture rather than create a second, incompatible framework.

### Content identity and versioning

Every approved expansion map package must define:

- Stable MapId, MapVersion and ContentRevision.
- Stable ThreatArchetypeId and controller mode.
- ObjectiveGraphVersion and stable ObjectiveIds.
- Item, KitItem, Buildable, Recipe and Resource catalog versions.
- AbilityId or HazardId definitions with versioned parameters.
- Spawn/anchor/region/route/extraction marker definitions.
- Localization and accessibility cue keys.
- Asset references with source, provenance, rights and approval state.
- Explicit compatibility with the 1–12 participant match roster.
- RuntimeReady and release state derived from evidence, never inferred from a catalog row.

A match pins the exact map, objective, threat and catalog versions at admission. No live content hot-swap may change a running match's semantics.

### Shared service dependencies

- One authoritative MapCatalog and deterministic MapManifestCompiler.
- Immutable MatchContext carrying MapId, MapVersion, ThreatId, ObjectiveGraphVersion and catalog versions.
- MapLoader validation for templates, spawn candidates, controller anchors, objective definitions, resources, shelters and extraction markers.
- ObjectiveService dependency/failure semantics and a trusted world-interaction adapter.
- ThreatService/CombatService for embodied Monster threats.
- MapHazardService for Disaster Controller effects.
- RoleService and MatchPlace composition that distinguish embodied Monster control from environment-command control.
- SurvivorStateService/EscapeCoordinator for individual escape and outcome state.
- Server-owned ability/hazard scheduling, telegraph and effect cleanup.
- Versioned content lint, deterministic compile output and per-map validation suites.

The current MapLoader expects a physical ThreatSpawn BasePart. That is not a complete Disaster Controller architecture. Expansion Disaster maps must use an explicit controller anchor/command context; do not fabricate a physical monster body or treat an arbitrary invisible part as a finished design.

### 1v1 and larger-roster acceptance

Every expansion map must pass the one-Survivor/one-human-Controller minimum before larger-population balancing is considered. One Survivor must complete all required objectives sequentially, acquire required resources through deterministic fallback paths and reach valid extraction.

The same map must then be evaluated for valid 2–12 match rosters, exactly one Controller, up to 11 Survivors, atomic party admission and approved post-match continuation. No expansion map may require a second Controller or alter the approved match cap.

### Lobby and matchmaking integration

- The V1 Junction remains a five-destination lobby for V1.
- Expansion destinations are not added to V1 navigation or map voting.
- A post-V1 destination card is enabled only when the map is owner-approved, authored, runtime-ready, verified and released.
- Social lobby capacity remains 1–24; match capacity remains 2–12.
- Whole groups and approved parties remain intact. A 13–24-member group cannot be silently split into match rosters.
- Matchmaking uses the approved 12-player target and approximately 30-second fill behavior; a valid 1v1 must not wait indefinitely.
- Map voting, queue selection, reservation, arrival, RoleService, MapLoader and ObjectiveService consume the same authoritative map catalog/version.

### Shop and monetization integration

- The V1 Outfitter & Exchange remains a lobby service, not a sixth gameplay map.
- The V1 proposed catalog remains limited to its V1 planning scope; expansion candidates do not automatically become products.
- New threat cosmetics require separate item approval, final asset/provenance, CosmeticId, compatibility, grant definition and product approval.
- Cosmetics cannot change hitbox, silhouette readability, attack telegraphs, sound footprint, movement, detection, cooldowns, objective speed or counterplay.
- No map access, role access, required item or competitive advantage may be sold.
- Product IDs, prices and live grants must never be fabricated.

## 9. Candidate production gate

| State | Required evidence |
|---|---|
| Intake | Register entry, unique pillar and scope classification |
| Concept accepted | Owner approval of threat fantasy and dedicated map pairing |
| Gameplay specification | Ability/hazard grammar, warnings, counterplay, recovery and hard limits |
| Map specification | Regions, routes, spawns, shelters, resources, objective DAG and extraction |
| Solo feasibility | Complete 1v1 walkthrough with deterministic fallback for every required objective |
| Content authored | Versioned manifest, catalog crosswalk, asset and localization inventory |
| Greybox validated | Route reachability, sightlines, traversal, crowd/streaming and hazard-state validation |
| Runtime integrated | Compiler, MapLoader, controller context, objectives, effects and cleanup wired |
| Verified | Automated/property tests, fault cases, device/network tests and authorized Studio evidence |
| Release approved | Owner approval, content rights, support/rollback, shop decisions if applicable and release-gate evidence |

A state cannot be skipped. A written map specification is not an authored map; a manifest is not a compiled map; a source module is not runtime verification.

## 10. Cross-project dependencies and current blockers

- The five-map V1 catalog and runtime integration are not complete in canonical main source. The reviewed MapLoader and MatchService still accept only ForgottenValley and HollowForest.
- The current source configuration does not yet separate 1–24 social-lobby capacity from 2–12 match capacity. OD-065/066 source work is in open draft PRs and is not merged.
- Durable cross-server queue allocation, atomic group reservations and dispatch recovery remain open under issue #95.
- MatchPlace role/map/objective runtime composition remains open under issue #96.
- Party-aware matchmaking and post-match continuation have approved design requirements, but their complete durable runtime services and verification remain incomplete.
- The canonical monetization catalog remains empty. Shop design and architecture exist, but active products, real IDs, approved grants and production purchase verification do not.
- The canonical source does not establish a complete production lobby/shop client and physical Outfitter environment.
- No Studio/runtime verification, human playtest, publishing or deployment is implied by this register.

See [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]], [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]], [[Architecture/Ruined Season Shop and Monetization Architecture]] and [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]].

## 11. OD-069 matchmaking authority boundary

OD-069 was approved with modification by the Project Owner on 27 December 2026. Its unified population-first matchmaking behavior is part of the approved baseline, subject to party integrity, the existing match capacity/fill rules and OD-067's controlled backfill conditions. The proposed solo role-ticket/player role-choice behavior was rejected: players cannot choose, request, ticket, prefer, opt into or opt out of Survivor or Threat Controller. RoleService alone assigns exactly one human Threat Controller; all other participants are Survivors.

This decision does not change the five V1 map/threat pairings or approve any expansion candidate. OD-065 through OD-068 remain controlling wherever their specific requirements apply.

## 12. Register maintenance protocol

For every new candidate:

1. Assign a new EXP register ID; never reuse an existing V1 MapId, ThreatId, ObjectiveId or product identifier.
2. Record one dedicated map and one distinct threat grammar.
3. State how the concept differs from every existing V1 threat and map.
4. Define readable warnings, Survivor counterplay, recovery windows and hard limits.
5. Define a solo-completable required objective graph and deterministic resource fallbacks.
6. List shared service, asset, accessibility, localization, streaming, networking and QA dependencies.
7. Record owner decision state and evidence links.
8. Update the V1/expansion boundary only through an explicit owner decision; never silently migrate a candidate into V1.

## 13. Owner direction record

**RS-EXP-001 — Separate Extra Threat & Map Expansion register**  
**Status:** Owner-directed and established, 27 December 2026.

The Project Owner directed that the five existing V1 pairings remain unchanged and that additional threats/maps be tracked separately with dedicated maps, distinct mechanics, objectives, counterplay and production dependencies. The Owner also directed reconciliation with current lobby, shop and matchmaking requirements and synchronization of the canonical decision register.

This directive establishes the register and its scope firewall. It does not approve any of the four candidate concepts above or authorize implementation/release.

## 14. Change history

| Date | Change |
|---|---|
| 2026-12-27 | Created separate post-V1 expansion register; preserved five approved V1 pairings; added four non-approved concept candidates; reconciled lobby, shop, matchmaking, party and continuation constraints; documented shared production gates and current blockers. |
