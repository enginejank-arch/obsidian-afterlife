# Rookery Fairgrounds — Complete Gameplay and Greybox Blueprint

**MapId:** `RookeryFairgrounds` · **Controller:** Bellman · **Pillar:** Monster survival  
**Status:** Full design handoff proposal; greybox, numeric tuning and runtime verification outstanding  
**Stable objective IDs:** `RF_FIND_MAINTENANCE_ACCESS`, `RF_RESTORE_FAIR_POWER`, `RF_RELEASE_PERIMETER_GATE`, `RF_ACTIVATE_RESCUE_SIGNAL`, `RF_EXTRACTION_READY`

## 1. Experience definition

Rookery Fairgrounds is a shuttered midway with attractions that still move, ring and reflect after the public has gone. The Bellman is a physical hunter who stages a hunt by manipulating sound sources, reflections and one-at-a-time route changes. The Survivor must verify cues, restore fairground power and open the perimeter.

**Player promise:** “The fairground is trying to make me look the wrong way. I can learn its rules and verify what is real.”

**Core verbs**
- Survivor: orient, listen, inspect reflection, verify, silence, reroute sound, scavenge, repair, release gate, signal, escape.
- Bellman: place lure, toll bell, pressure a sector, reverse one attraction route segment, commit to an attack, recover.

The Bellman is not a clown, jester or teleporting magician. Deception must be bounded, learnable and separate from trusted UI.

## 2. Spatial composition

Use a recognizable midway loop with a service bypass. The fairground must read as a place, not a sequence of unrelated attraction rooms.

```mermaid
flowchart TD
  A[Main Gate] --> B[Midway Loop]
  B --> C[Carousel and Grandstand]
  B --> D[Mirror Pavilion]
  C --> E[Service Yard]
  D --> E
  A --> F[Maintenance Tunnel]
  F --> E
  E --> G[Perimeter Gate]
  B --> G
  B --> H[First Aid Pavilion]
  H --> E
```

| Region | Landmark and layout | Gameplay purpose | Required authoring |
|---|---|---|---|
| `RF_MAIN_GATE` | Ticket arch, shuttered box office, fair map board | Arrival and orientation | 2+ safe spawn candidates; first clue; protected opening |
| Main Gate — Ticket Court | Ticket booths, queue rails and staff notice board | Find maintenance access | Visible clue chain; low-risk supplies |
| `RF_MIDWAY` | Stall row, bunting, central fountain/clock and light strings | Primary route loop | At least two exits, readable stall landmarks and sound-source sockets |
| Midway — Prize Row | Closed booths, prize shelves and service hatch | Optional salvage and cue teaching | No lootbox-like reward mechanics; fixed non-random pickup props |
| `RF_MIRROR_PAVILION` | Mirror maze with distinct central axis and service door | Bellman misdirection arena | Limited, consistent mirror rules; safe exits; no confusing duplicate objective panels |
| `RF_CAROUSEL_GRANDSTAND` | Carousel platform, ticket rail and seating | Exposed encounter space | Cover islands, obvious exits and non-moving safe walk surfaces |
| `RF_SERVICE_YARD` | Generator shed, switch room, maintenance board | Required power and gate-control | Two approaches, clear system state indicators |
| `RF_MAINTENANCE_TUNNEL` | Low service passage from gate court to yard | Alternate route | Readable entrance/exit, no crawl-only mobile bottleneck or precision jump |
| `RF_FIRST_AID_PAVILION` | First aid room and staff rest shelter | Optional recovery/resources | Legal shelter/utility placement, optional supplies |
| `RF_PERIMETER_GATE` | Vehicle gate, signal post and outer road | Exit staging and extraction | Main route plus Midway bypass; protected marker and staging space |

**Fairground route identity**
- Midway route: broader, several sightline breaks, more sound sources and more exposure to Bellman staging.
- Maintenance route: narrow and more predictable, lower sound clutter, fewer concealment opportunities.
- Both must remain viable. Neither should be categorically safest.
- Mirror Pavilion is optional; required power and exit access cannot depend on solving its reflection layout.
- Do not use moving ride platforms as mandatory traversal. Attraction movement is a presentation/route-state change, not a physics precision challenge.

## 3. Objective experience

| ObjectiveId | Task | Interaction sequence | Inputs/fallback | Completion feedback |
|---|---|---|---|---|
| `RF_FIND_MAINTENANCE_ACCESS` | Find access to the service yard | Inspect staff board → follow staff-only floor marking → interact with shutter/service latch | No item gate; alternate clue is a signed maintenance tunnel hatch | Service routes appear on map and yard access opens |
| `RF_RESTORE_FAIR_POWER` | Restore essential fairground power | Inspect generator → install electrical component → use repair kit on breaker panel → start/confirm generator | `ITEM_ELECTRICAL_COMPONENT` + `ITEM_REPAIR_KIT`; main cache in service yard, fallback in first-aid staff locker | Generator enters Powered; selected work lights illuminate; gate control becomes available |
| `RF_RELEASE_PERIMETER_GATE` | Release the vehicle gate | Inspect counterweight lock → operate registered release winch → confirm gate travel and safe-open latch | No two-person winch. Use one server-authorized interaction sequence and an emergency manual release if power state is lost | Gate state Locked → Releasing → Open; route indicator updates |
| `RF_ACTIVATE_RESCUE_SIGNAL` | Activate rescue signal | Reach signal post → connect powered circuit → activate beacon/siren test → confirm outbound signal | No new mandatory item; power is the prerequisite. If signal prop fails, fixed alternate signal control is registered at gatehouse | Beacon/signal becomes active; escape marker is enabled |
| `RF_EXTRACTION_READY` | Extraction ready | Activates `RF_EXTRACTION_MARKER_01`; each Survivor separately commits escape | Personal escape remains separate from readiness | Server records each user independently |

**Interaction clarity:** every panel has Off / Damaged / Repairing / Powered / Locked / Open status as appropriate. Do not require arbitrary fuse colors, random wire paths or sound-only sequence memory. Use labels and schematic silhouettes. Lure behavior never changes the real objective state.

## 4. Fairground cue verification system

The core Survivor skill is not “guess which sound is fake.” It is verify a signal using consistent authored rules.

**Real Survivor evidence**
- Comes from the actual character position and registered surface/interaction source.
- Has coherent direction, material response and spatial continuity.
- Never fabricates a fake objective event or false completion signal.

**Bellman lure evidence**
- Generated only at registered lure sockets or ability-approved points.
- Has a stable visual motif (small repeated light pulse / mechanical rhythm) and a distinct audio signature.
- Does not produce a genuine footstep trail, actual player silhouette, trusted HUD marker or objective completion event.
- Expires and is removed from gameplay state at the end of its lifetime.

**Environmental audio**
- Decorative ride noises and wind-up mechanisms are authored separately from active lure state.
- Active lure sources have clear in-world state and a separate controller cooldown state.
- Captions identify “lure bell — midway” or “ride mechanism — pavilion” without revealing a player's location.

Survivors can verify by checking the reflection response, following the cue to its registered source, reading the light signature or choosing not to commit. Include an optional tutorial board that demonstrates one real sound and one lure safely.

## 5. Bellman ability grammar

| AbilityId | Function | Telegraph and response | Hard limits |
|---|---|---|---|
| `RF_TOLLING_BELL` | Create temporary pressure in one broad sector | Distinct bell preparation/strike; Survivor leaves sector, takes cover or uses an optional sound control | Coarse sector only; no exact location reveal |
| `RF_MIRROR_LURE` | Create a short-lived distorted reflection/decoy silhouette or false attraction cue at one registered point | Stable lure signature in reflection/audio/light behavior; Survivor verifies through a second channel, checks the actual route or chooses not to commit | Cannot impersonate a real teammate identity or authoritative player marker, objective prompt, objective completion, system warning or extraction state; lure is bounded and expires |
| `RF_RIDE_REVERSAL` | Change one eligible attraction shutter/route segment | Motor clank, light sequence and route marker show pending change | One segment; never changes collision unexpectedly beneath a player or closes every path |
| `RF_SHOWTIME` | Localized stage pressure that reveals recent activity sectors to the Bellman, not exact Survivor positions | Spotlight/announcer wind-up and marked affected region; Survivor can silence the registered stage-power interaction, take cover or move beyond the marked area | Coarse sector information only; no exact position, wall outline, private inventory or guaranteed hit; does not disable controls or suppress trusted UI |

**Bellman signature object:** one tolling instrument is the primary recognition prop. Active sound stations can echo its signature but must not visually duplicate the instrument. Keep Bellman movement physical and deliberate. The newer ThreatAbilityCatalog defines Showtime as localized stage pressure that reveals activity sectors, not exact positions, through a bounded spotlight/announcer event. Survivor responses are to silence stage power, use cover or move beyond the marked region. Do not reinterpret it as a short-range rush or omniscient reveal. Any follow-up attack must be a separately approved ability/effect state.

## 6. Optional attraction interactions

These are optional, non-blocking map activities:
- **Public Lights:** restore selected midway light strings for better navigation. Does not gate power/gate/rescue objectives.
- **Incident Ledger:** collect a fixed record from the ticket office or operator booth. Story/contribution only.
- **Sound Board:** silence or redirect one optional mechanical source, producing a small tactical effect or clue.
- **First Aid Cache:** recover optional medical supplies.
None should introduce paid keys, random rewards or unique mandatory materials.

## 7. Resources and structures

| Region | Candidate resources | Guarantees |
|---|---|---|
| Main Gate / Midway | `ITEM_SCRAP`, `ITEM_CLOTH`, `ITEM_FOOD` | Basic supplies and one clue source |
| First Aid Pavilion | `ITEM_MEDICAL_SUPPLY`, cloth | Optional healing and repair fallback |
| Service Yard | `ITEM_ELECTRICAL_COMPONENT`, `ITEM_METAL`, `ITEM_REPAIR_KIT` | Mandatory power inputs and deterministic fallback |
| Maintenance Tunnel | Utility salvage | Alternate source; not unique random drop |
| Carousel / Grandstand | Optional salvage / incident ledger | No mandatory input |

Candidate buildables: `BUILDABLE_PORTABLE_WORKLIGHT` and `BUILDABLE_NOISE_DAMPENING_SCREEN` under the existing map catalog definitions. A noise screen dampens a bounded environmental source, not the Bellman's ability globally. Buildables cannot block ride paths, objectives, gate approaches or marker volumes.

## 8. Encounter pacing

1. **Ticket Court:** Survivor learns the fairground map and maintenance clue; Bellman cannot pressure the opening.
2. **Midway choice:** Survivor commits to Midway or maintenance bypass; Bellman may stage one sound lure.
3. **Verification lesson:** Survivor learns the lure signature without a damage trap.
4. **Service Yard:** power repair; Bellman chooses route pressure, bell sector or attack threat, not all at once.
5. **Gate release:** mechanical gate animation gives clear state; ride reversal may change one approach but alternate remains.
6. **Rescue signal:** active beacon creates final pressure opportunity.
7. **Perimeter escape:** use either approach; Bellman may create one bounded Showtime stage-pressure sector or choose a separate legal attack opportunity, then enters its authored recovery state.

## 9. Visual, audio and UI requirements

- Palette: weathered carnival paint, faded canvas, charcoal, dark timber and restrained antique brass/amber. Avoid saturated clown red/white striping.
- Landmarking: ticket arch, midway clock/fountain, carousel silhouette, mirror pavilion frame, service-yard transformer and perimeter gate.
- Audio: distant ride motor, banner flap, loose ticket paper, generator hum, bell strike and lure signature. Do not saturate the mix with constant carnival music.
- HUD: current objective; map board with 8 regions; real route state; lure/cue hints; power state; personal extraction.
- Controller UI: eligible lure sockets, one-segment route-state opportunity, bell sector eligibility and attack cooldown/recovery.
- Mirror reflections may stylize the room but must not create fake player silhouettes or hide Bellman body/attack direction.
- Color-independent cue symbols and captions are mandatory.

## 10. Greybox and validation

Greybox order: Ticket Court → Midway loop → Service Yard → Perimeter Gate → Maintenance Tunnel → Carousel arena → Mirror Pavilion → First Aid Pavilion.

Measure region readability, midpoint loop and bypass travel, lure verification rate, false-positive/false-negative cue interpretation, line-of-sight breaks, attack lane clarity, gate route redundancy and objective completion time.

**Adversarial tests**
- Mirror Pavilion unavailable; Survivor still completes all required tasks.
- Every lure socket tested at every permitted state; false cue never impersonates authoritative UI.
- Ride Reversal on each eligible segment; no route graph disconnection and no mid-step collision trap.
- Disable generator after repair; state recovery follows the approved service contract and does not duplicate items.
- Remove each salvage cache; fallback remains.
- Trigger Showtime during each interaction phase; cancel/commit behavior is deterministic and no stun chain occurs.
- Extraction before signal/ready, wrong user or stale map version is rejected.

**Definition of design-complete:** full region/route graph, attraction list, objective sequence, all active/fake cue rules, controller actions, resource fallback, UI/audio language, asset inventory and acceptance cases are specified.

## 11. Codex build order

Greybox sightlines and sound sockets first; then service/gate objective state; then lure system and route-state transitions; finally mirrors, ride animation and polish. Do not use final mirror VFX to mask a missing cue-verification mechanic. Keep trusted objective UI outside the deception system.

**Related authority:** [[Games/Project 001 - Ruined Season/Design/Maps/03 - Rookery Fairgrounds Map Specification]] · [[Art/Threat Bibles/Bellman — Threat and Character Art Bible]] · [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]


## Shared asset production inventory

See [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] for the full environment modular kit, landmark, objective prop, world-state variant, audio, VFX, HUD icon, LOD/streaming and provenance checklist for this map.


## Optional activities and lore

The complete non-blocking optional task steps, risk/reward, failure behavior and InteractionIds are defined in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]. Every optional task remains outside the extraction dependency graph.


## 12. Platform research integration — sound lures, attraction physics and prompt security

- Lure activation/expiry and its registered source are server-owned state. Transient chime, pulse, reflection shimmer and particle presentation may be dropped/replayed from current state, but must never become the authoritative lure truth.
- Never send a lure target Instance/path to a client and assume it is streamed. Use stable lure/InteractionIds and current state revision.
- Ride Reversal and carousel/gate mechanisms must use anchored or explicitly server-owned state transitions. Do not let client-owned unanchored assemblies change the walkable route.
- The Perimeter Gate winch and emergency release are protected server interactions; proximity prompt state is not authorization.
- A Mirror Lure may misdirect sensory attention, not trusted UI, objective/route state, identity or server warnings.
- Test route collision before/during/after Ride Reversal, including when its visible model streams out and back in.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `RF_SURVIVOR_SPAWN_01` through `RF_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `RF_SURVIVOR_SPAWN_GATE_A` and `RF_SURVIVOR_SPAWN_GATE_B`. A versioned migration may map these to `RF_SURVIVOR_SPAWN_01` and `RF_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


## 13. Ability dossier cross-reference correction — Showtime and Mirror Lure

The newer game-repository `Design/Maps/ThreeMapExperienceDossiers.md` and Threat identity direction define:
- Showtime as a short, bounded reveal/engagement window with a conspicuous start and end, not automatically a short-range rush.
- Mirror Lure as a short-lived distorted reflection/decoy silhouette or false attraction cue, never an authoritative player identity or trusted UI event.

This blueprint now aligns to those concepts. Exact reveal scope, privacy, duration, attack follow-up, cooldown, telegraph timing and effect behavior remain owned by the approved ThreatAbilityCatalog and are not numerically specified here.


## Ability source cross-reference — exact Showtime grammar

The PR #40 ThreatAbilityCatalog source describes RF_SHOWTIME as: localized stage pressure that reveals activity sectors, not exact positions; a bounded spotlight/announcer pressure event; Survivor counterplay is to silence stage power, take cover or leave the marked area. This is the more precise current source concept and supersedes the earlier generic "reveal/engagement window" shorthand. It is still DesignOnly and has no approved timing/cooldown values.


## 14. Current greybox generator geometry — review boundary

The current prototype uses flat tiles and straight asphalt route strips, not the final midway loop, mirror pavilion axes, attraction clearances or the mechanically distinct Maintenance Tunnel bypass. The generator's shelter heuristic searches RegionId for the word "SHELTER"; Rookery's `RF_FIRST_AID_PAVILION` does not match, so its fallback shelter marker is put in `RF_MAIN_GATE`. Replace the heuristic with an explicit `shelterRegionIds = {RF_FIRST_AID_PAVILION}` mapping. Test actual mirror frames/doorways, attraction collision transitions, Gate approach and both routes with the Survivor rig. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].


## Threat ability runtime parity research

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]]. Breaker combat effects require validated cover, bounded impact/lane and miss recovery. Forge Lock must preserve one route. Tempered Hide must be a visible Combat self-state, not a map-wide damage immunity. Catalog entries remain design-only until CombatService/AbilityRuntime wiring is verified.
