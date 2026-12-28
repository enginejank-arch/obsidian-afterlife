# Ruined Season — Five-Map Optional Activities, Lore and Risk-Reward Registry

**Purpose:** Complete the non-blocking gameplay and environmental storytelling layer for all five V1 maps.  
**Status:** Design handoff; no optional objective may gate extraction or become a mandatory item path.  
**Rule:** Existing optional ObjectiveIds are retained. New InteractionIds are reserved in the companion interaction registry.

## 1. Optional-content policy

Optional activities should give players a reason to explore a region, learn the map's story and make a risk/reward decision. They must not:
- become hidden mandatory prerequisites;
- contain a unique required item;
- require a second Survivor, voice chat or simultaneous action;
- use random rewards/paid rewards as a required motivation;
- permanently disable a main route;
- reveal hidden controller information outside the approved archetype rules;
- create complex NPC pathfinding as a hidden V1 dependency.

Optional completion can contribute to match score/contribution and persistent lore/codex discovery only where the approved progression/reward contract permits. Do not invent reward amounts, XP or unlock grants.

## 2. The Hollow Forest

### `HF_RECOVER_RESEARCH` — Research archive recovery

**Fantasy:** The facility's underground archive contains a record of the failed research response and the last known survey route.

**Steps**
1. Discover the underground archive entrance from the facility records hall or exterior service plan.
2. Enter through the optional underground access route.
3. Interact with the server-registered archive terminal and recover one fixed research record.
4. Exit using the same stair/service passage; it reconnects to the facility or an exterior route.

**Risk/reward**
- High-risk optional detour exposes the Survivor to Warden trace pressure.
- Record contributes an optional archive/codex discovery and match contribution.
- Optional salvage may spawn in the archive, but every mandatory item has an above-ground source and fallback.
- Warden receives only evidence legitimately produced by entry/noise; archive entry does not reveal the Survivor automatically.

**Failure/recovery**
- If access is unsafe, the player can abandon the archive and finish the main objective.
- If the terminal is interrupted, the record is not duplicated; re-interaction resumes or returns to the last committed stage.
- Underground flood/lighting state never removes the only return route.

### `HF_ESTABLISH_SAFE_ROUTE` — Trail relay route marking

**Fantasy:** Restore a small set of low-power route markers so the Survivor can identify one safer approach through the forest.

**Steps**
1. Inspect the trail relay post near a shelter clearing.
2. Install or reconnect the relay using an existing repair tool interaction.
3. Activate the low-intensity trail markers.

**Benefit**
- Improves Survivor map orientation and landmark visibility along one route.
- Does not hide the Survivor, remove Warden traces or disable traps.
- Optional route marker structure can supplement the authored signposts but cannot replace them.

## 3. Forgotten Valley

### `FV_RESCUE_SURVIVORS` — Civic shelter check and rescue coordination

**Fantasy:** The town's residents have taken refuge in marked civic shelters. The Survivor can confirm shelter status and broadcast a rescue-ready message.

**Steps**
1. Reach the civic shelter check board at the Civic Emergency District.
2. Check up to the authored shelter status panels (fixed interaction points, not roaming NPC escort tasks).
3. Activate the rescue coordination signal once the shelter status is recorded.

**Risk/reward**
- Contribution and environmental story only; optional rescue does not change required objective progress.
- Does not require NPC pathfinding or moving a crowd through a hazard field in V1.
- A shelter panel can be skipped; partial optional completion remains valid.
- No medical or food item used by the required evacuation staging can be consumed by this optional task.

### `FV_RESTORE_BEACONS` — High-ground warning beacons

**Fantasy:** A small warning-beacon network makes the mountain route easier to read during storm pressure.

**Steps**
1. Inspect the beacon panel after power is restored.
2. Repair one or more registered beacon modules using deterministic optional salvage.
3. Verify the beacon chain from the high-ground board.

**Benefit**
- Adds a clear direction/region warning and visual landmark glow.
- Does not predict exact future Tempest actions or reveal controller selections.
- If the beacon network is not restored, standard map board/HUD navigation remains fully sufficient.

## 4. Rookery Fairgrounds

### `RF_RECOVER_INCIDENT_LEDGER` — Incident ledger recovery

**Fantasy:** Recover the fairground operator's incident ledger from the staff office. It offers context for why the grounds were shuttered and how the service routes work.

**Steps**
1. Find the staff-office clue near the ticket court.
2. Reach the ledger cabinet in the staff/first-aid side of the midway.
3. Recover the fixed ledger record.

**Benefit**
- Optional lore/codex discovery and match contribution.
- It is not a generator key and does not unlock the perimeter gate.
- The cabinet remains a real world object; Bellman cannot replace the ledger with a fake player/objective cue.

### `RF_RESTORE_PUBLIC_LIGHTS` — Midway public-light circuit

**Fantasy:** Restore selected light strings and marquee lamps to improve route recognition.

**Steps**
1. Inspect the public-light panel after fair power has been restored.
2. Reconnect one registered lighting branch.
3. Verify the chosen light string is on.

**Benefit**
- Improves visibility of selected Midway landmarks and makes one route easier to learn.
- Does not disable Mirror Lure, reveal the Bellman or illuminate every region.
- The core objective/HUD remains readable without it.

## 5. Ashglass Foundry

### `AF_RESTORE_SAFETY_LIGHTS` — Safety-light circuit

**Fantasy:** Restore a limited set of industrial warning lamps so the Survivor can read catwalk edges, service routes and machinery boundaries.

**Steps**
1. Inspect the safety-light panel in the Control Loft or receiving-side electrical cabinet.
2. Reconnect the optional circuit.
3. Confirm the marked lamps enter Active state.

**Benefit**
- Adds local route and machinery readability.
- Does not disable Breaker abilities or change objective requirements.
- Main path must remain navigable without the optional lights; use persistent painted markings and silhouettes.

### `AF_RECOVER_SHIFT_RECORDS` — Shift record recovery

**Fantasy:** Recover a fixed set of shift sheets from the scale office or break room to reveal the foundry's previous operating routine.

**Steps**
1. Inspect the shift board.
2. Retrieve one optional record from a registered desk/locker.
3. Add it to the match archive/codex record.

**Benefit**
- Optional lore/contribution only.
- The item is not a required repair part.
- If the record prop is missing or inaccessible, the objective is skipped rather than soft-locking the match.

## 6. Cinderline Ridge

### `CR_RESCUE_CAMPERS` — Campground shelter confirmation

**Fantasy:** Confirm that the campground's marked shelter is ready and broadcast a pickup request for the occupants.

**Steps**
1. Inspect the campground shelter status board.
2. Restore its optional radio/light or check the fixed shelter marker.
3. Transmit a rescue-ready message.

**Benefit**
- Match contribution and optional story.
- Use static shelter status markers/limited interaction props; do not make mandatory AI camper escort/pathfinding.
- A wildfire event cannot use this optional task to consume the only suppression resource.

### `CR_ACTIVATE_LOOKOUT_BEACON` — Lookout perimeter beacon

**Fantasy:** Restore the lookout beacon so the ridge's wind and perimeter can be read from a distance.

**Steps**
1. Reach the lookout tower by the safe ramp/stair route.
2. Inspect and repair the registered beacon panel.
3. Activate the light and verify signal.

**Benefit**
- Adds one landmark and a local perimeter/route indicator.
- Does not expose future controller actions, make the lookout the only navigation tool or gate evacuation.
- The tower remains accessible without a special Survivor ability.

## 7. Optional task interaction IDs

Reserve these IDs in the manifest/compiler extension and link each to its existing optional ObjectiveId:

| InteractionId | Map | ObjectiveId |
|---|---|---|
| `HF_INT_RESEARCH_ARCHIVE` | Hollow Forest | `HF_RECOVER_RESEARCH` |
| `HF_INT_SAFE_ROUTE_RELAY` | Hollow Forest | `HF_ESTABLISH_SAFE_ROUTE` |
| `FV_INT_SHELTER_STATUS_BOARD` | Forgotten Valley | `FV_RESCUE_SURVIVORS` |
| `FV_INT_RESCUE_COORDINATION_SIGNAL` | Forgotten Valley | `FV_RESCUE_SURVIVORS` |
| `FV_INT_BEACON_DIAGNOSE` | Forgotten Valley | `FV_RESTORE_BEACONS` |
| `FV_INT_BEACON_REPAIR` | Forgotten Valley | `FV_RESTORE_BEACONS` |
| `RF_INT_INCIDENT_LEDGER` | Rookery Fairgrounds | `RF_RECOVER_INCIDENT_LEDGER` |
| `RF_INT_PUBLIC_LIGHT_PANEL` | Rookery Fairgrounds | `RF_RESTORE_PUBLIC_LIGHTS` |
| `AF_INT_SAFETY_LIGHT_PANEL` | Ashglass Foundry | `AF_RESTORE_SAFETY_LIGHTS` |
| `AF_INT_SHIFT_RECORDS` | Ashglass Foundry | `AF_RECOVER_SHIFT_RECORDS` |
| `CR_INT_CAMPER_SHELTER_BOARD` | Cinderline Ridge | `CR_RESCUE_CAMPERS` |
| `CR_INT_CAMPER_RESCUE_SIGNAL` | Cinderline Ridge | `CR_RESCUE_CAMPERS` |
| `CR_INT_LOOKOUT_BEACON_REPAIR` | Cinderline Ridge | `CR_ACTIVATE_LOOKOUT_BEACON` |

## 8. Codex acceptance

- Every optional ObjectiveId is marked `gatesExtraction=false`.
- Optional task inputs do not overlap required-item reservations.
- Optional tasks work for one Survivor and can be abandoned safely.
- Optional completion is idempotent and uses the same trusted interaction adapter.
- Optional tasks do not force new NPC navigation, custom combat rules or paid items.
- Every optional reward/output is governed by an approved reward/progression contract; absent approval, record contribution/lore state only.
- All optional task markers and state variants are included in the asset inventory.
