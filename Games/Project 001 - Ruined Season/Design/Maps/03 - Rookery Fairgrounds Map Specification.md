# Map Specification — Rookery Fairgrounds

**MapId:** RookeryFairgrounds  
**Project:** Ruined Season · V1  
**Pillar:** Monster survival  
**Controller:** The Bellman (human-controlled hunter)  
**Status:** New V1 map design proposal; scope roster accepted, details untested

## 1. Player promise

The Survivor is trapped inside a shuttered carnival where the Bellman turns sound, sightlines and familiar attractions into a psychological hunt. The Survivor must restore a rescue signal and open a perimeter exit while distinguishing real danger from deliberate misdirection.

Unlike the Warden's wilderness tracking, the Bellman controls a set of placed sound sources and misleading cues. The core verb is **verify, reposition, then commit**.

## 2. Region plan

| RegionId | Purpose | Design function |
|---|---|---|
| RF_MAIN_GATE | Arrival, orientation and first clue | Readable map overview; opening safety |
| RF_MIDWAY | Central route spine | Multiple stalls, sightline breaks and loop choices |
| RF_MIRROR_PAVILION | Misdirection space | Reflections and false cues with consistent rules |
| RF_CAROUSEL_GRANDSTAND | Landmark and exposure | Open arena with cover islands; not a kill box |
| RF_SERVICE_YARD | Utility branch | Power and gate controls |
| RF_MAINTENANCE_TUNNEL | Risky alternate route | Narrow but counter-readable traversal |
| RF_FIRST_AID_PAVILION | Resource/recovery | Medical supplies and optional rescue context |
| RF_PERIMETER_GATE | Required exit staging | Final route and extraction marker |

A Survivor can route from Main Gate to Service Yard via either Midway or a clearly signed maintenance bypass. The Mirror Pavilion must never be the sole route to a mandatory interaction. The Perimeter Gate approach must remain available if an optional attraction is disabled.

## 3. Spawn plan

- Survivor candidates are placed in separated, readable outer-gate pockets; one is selected server-side.
- Bellman starts behind the service-yard/midway boundary with no immediate spawn-to-spawn attack lane.
- Mirror and sound misdirection cannot affect the Survivor during the protected opening orientation.
- All exit paths from spawn lead to a visible landmark and the first clue.
- Suggested markers: RF_SURVIVOR_SPAWN_GATE_A, RF_SURVIVOR_SPAWN_GATE_B, RF_BELLMAN_START_SERVICE, RF_EXTRACTION_MARKER_01.

## 4. Required objective graph

| ObjectiveId | Objective | Dependencies | Solo requirement | Design notes |
|---|---|---|---|---|
| RF_FIND_MAINTENANCE_ACCESS | Find a maintenance access point | None | One Survivor | Discovery, not a key/paid item gate |
| RF_RESTORE_FAIR_POWER | Restore essential fairground power | RF_FIND_MAINTENANCE_ACCESS | One Survivor | One repair interaction with alternate salvage source |
| RF_RELEASE_PERIMETER_GATE | Release the perimeter gate mechanism | RF_RESTORE_FAIR_POWER | One Survivor | Gate becomes physically traversable |
| RF_ACTIVATE_RESCUE_SIGNAL | Activate the rescue signal | RF_RELEASE_PERIMETER_GATE | One Survivor | Signal gives readable extraction activation |
| RF_EXTRACTION_READY | Extraction readiness | RF_ACTIVATE_RESCUE_SIGNAL | Individual escape handled separately | Enables RF_EXTRACTION_MARKER_01 |

Optional nodes:
- RF_RECOVER_INCIDENT_LEDGER — story/contribution collectible.
- RF_RESTORE_PUBLIC_LIGHTS — optional navigation/readability improvement.

The graph is intentionally linear for solo clarity. Route choice and optional risk/reward occur spatially, not by requiring two simultaneous branches. RequiredPlayers=1 in the manifest.

## 5. The Bellman: proposed threat kit

| AbilityId | Function | Warning | Survivor counterplay | Hard limit |
|---|---|---|---|---|
| RF_TOLLING_BELL | Activates a placed bell network to create a temporary broad pressure sector | Bell strike and visible direction/sector pulse | Move outside the marked sector, use cover or silence optional noise sources | Does not reveal exact position; sector expires |
| RF_MIRROR_LURE | Creates one bounded false cue in the Mirror Pavilion or a registered lure point | Subtle but consistent visual/audio signature distinguishing lure from a real Survivor | Verify the cue through a second sensory channel; route around if unsure | No false objective-completion prompt, false system message or fake Survivor UI |
| RF_RIDE_REVERSAL | Temporarily changes one attraction/route segment, forcing a detour | Mechanical clank, light sequence and affected-route marker | Use alternate Midway/maintenance route | One route segment only; cannot close all mandatory paths |
| RF_SHOWTIME | Committed short-range attack rush from a readable lane | Spotlight/stance wind-up and marked approach lane | Sidestep, break line of sight or use cover | Attack ends in recovery; no instant multi-hit lock |

The Bellman does not get the Warden's exact-style scent tracking or permanent location reveal. The game must teach the player which cue is real without making every cue a guessing game.

## 6. Resources and temporary structures

Candidate region allocation:
- Midway: scrap, cloth and basic supplies.
- First Aid Pavilion: medical/cloth supplies.
- Service Yard: metal and electrical parts.
- Maintenance Tunnel: risk/reward repair parts with alternate above-ground sources.
- Grandstand/attraction perimeter: optional materials and incident ledger.
- Perimeter Gate: no shelter placement or resource interaction that blocks escape.

Candidate buildables: BUILDABLE_PORTABLE_WORKLIGHT and BUILDABLE_NOISE_MASKING_SCREEN. They are utility aids, not counterplay keys. Their KitItemIds and RecipeIds require new catalog definitions and may not reuse Warden's item semantics without an approved shared definition.

## 7. Extraction

RF_EXTRACTION_READY activates the perimeter extraction marker. Individual escape is committed per Survivor at RF_EXTRACTION_MARKER_01; a completed rescue signal is not proof of an escape. Exact rescue vehicle/transport presentation remains a separate art/narrative decision.

## 8. Solo 1v1 tests

- One Survivor can complete the whole graph without needing another player to distract the Bellman or hold a second switch.
- Bellman can create pressure through the bell network and committed attack without requiring multiple survivors to generate enough sound.
- Every false cue has a stable signature and can be verified; no cue impersonates trusted objective UI.
- Ride Reversal never blocks the only required route.
- Showtime has a visible approach and a punishable recovery.
- The Survivor can complete objectives with voice chat disabled and captions enabled.

## 9. Validation and unresolved values

Greybox tests must measure region readability, route ambiguity, cue discrimination, lure false-positive rate, Bellman reposition time, attack telegraph comprehension, and extraction path survival. Exact map dimensions, attractions, spawn coordinates, route travel times, item quantities, ability range/duration/cooldown, animation timing, sound levels, assets and MapVersion remain TBD.

**Status:** design-only. No map models, assets, manifest compiler, runtime ID registration or tests are present.

 
## 10. Expanded encounter grammar — deception with a trustworthy truth layer

**Status:** Creative design proposal; not an approval of final narrative or audio direction.

### Truth hierarchy
1. **Authoritative:** objective progress, phase, player state, damage, extraction readiness and server results. These never lie.
2. **Reliable world state:** map landmarks, real interactable geometry, active route blockers and hazard boundaries.
3. **Potentially deceptive:** Bellman-authored diegetic sound, reflections, silhouettes and optional points of interest.
4. **Player interpretation:** route guesses, threat predictions and unverified signals.

The Bellman can manipulate the third layer but cannot spoof the first layer or fabricate a server-authorized objective interaction. A deception needs a learnable family signature and at least one way to verify a high-stakes interpretation.

### Proposed deception grammar
- **Lure:** plausible sound source with a discoverable inconsistency (direction, repetition or environmental response).
- **Reflection:** misleading visual information that does not impersonate a real objective marker or player-status indicator.
- **Route reversal:** a changed route cue with a clear physical tell and alternate path.
- **Showtime commitment:** a strong attack approach that can be read, avoided and punished during recovery.

Avoid making every cue false. Reliable landmarks and honest objective feedback are what make deception interesting.

### Proposed encounter beats
1. **Calibration:** a benign sound teaches the player to compare signal and source.
2. **First lure:** the player can investigate or ignore a deceptive lead without losing mandatory progress.
3. **Split attention:** the Bellman uses an ability while the Survivor is exposed during an optional or required interaction.
4. **Verification:** a consistent environmental clue lets the Survivor reject a false signal.
5. **Gate pressure:** the controller contests the final route without disguising the actual extraction state.

### Additional greybox observations
Record lure false-positive and false-negative interpretations, time to verify, navigation error, trust in the authoritative HUD, caption-only comprehension and whether deceptive sound remains fair with audio muted.
