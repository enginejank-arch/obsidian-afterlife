# Ruined Season — Five-Map Interaction and World-State Registry

**Purpose:** Stable content-authoring registry for Codex  
**Status:** Proposed design identifiers; must be added to versioned manifests/compiler before use  
**Rule:** Existing MapIds, ObjectiveIds, AbilityIds and route IDs are preserved. These InteractionIds are new design reservations, not proof of runtime objects.

## 1. Interaction contract

Every interaction has:
- stable InteractionId;
- owning MapId and ObjectiveId (or explicit Optional/Utility classification);
- server-owned target marker/object identity;
- role/participant eligibility;
- required phase and objective dependency;
- range and line-of-sight policy;
- input item/tool semantics;
- state transition and commit point;
- cancellation/retry/idempotency policy;
- client presentation label, caption and input bindings.

Client request contains intent plus opaque nonce only. Server resolves target and derives progress. A ProximityPrompt is a UX surface, not a trust boundary. If target streams out on the client, the server interaction still resolves by stable ID.

## 2. The Hollow Forest — `HollowForest`

| InteractionId | Objective / class | Target and action | State/commit |
|---|---|---|---|
| `HF_INT_RANGER_BOARD` | `HF_DISCOVER_ACCESS` | Read ranger trail board | ClueSeen |
| `HF_INT_SURVEY_MARKER` | `HF_DISCOVER_ACCESS` | Inspect survey trail marker | RouteClueConfirmed |
| `HF_INT_SERVICE_HATCH` | `HF_DISCOVER_ACCESS` | Reveal exterior service hatch | AccessDiscovered |
| `HF_INT_POWER_DIAGNOSE` | `HF_RESTORE_FACILITY` | Diagnose auxiliary generator fault | FaultKnown |
| `HF_INT_POWER_COMPONENT` | `HF_RESTORE_FACILITY` | Install facility component | ComponentInstalled |
| `HF_INT_POWER_ELECTRICAL` | `HF_RESTORE_FACILITY` | Connect electrical component | CircuitConnected |
| `HF_INT_POWER_RESET` | `HF_RESTORE_FACILITY` | Reset and verify generator | FacilityPowered |
| `HF_INT_RELAY_CABLE` | `HF_PREPARE_EXTRACTION` | Route field-relay cable | CableConnected |
| `HF_INT_RELAY_ANTENNA` | `HF_PREPARE_EXTRACTION` | Raise and secure antenna | AntennaRaised |
| `HF_INT_RELAY_CALIBRATE` | `HF_PREPARE_EXTRACTION` | Calibrate powered relay | RelayReady |
| `HF_INT_RESCUE_SIGNAL` | `HF_ACTIVATE_EXTRACTION` | Send rescue transmission | SignalActive |
| `HF_INT_SNARE_DISARM` | Utility | Disarm a discovered Root Snare | TrapDisarmed |
| `HF_INT_TRACE_DECOY` | Utility | Deploy a decoy at an approved placement point | DecoyActive → Expired |
| `HF_INT_SHELTER_PLACE` | Utility | Place an approved shelter kit | StructurePlaced |
| `HF_INT_EXTRACTION` | `HF_FINAL_ESCAPE` | Individually commit escape at marker | User EscapeState = Escaped |

## 3. Rookery Fairgrounds — `RookeryFairgrounds`

| InteractionId | Objective / class | Target and action | State/commit |
|---|---|---|---|
| `RF_INT_STAFF_BOARD` | `RF_FIND_MAINTENANCE_ACCESS` | Read staff route board | StaffRouteKnown |
| `RF_INT_SERVICE_HATCH` | `RF_FIND_MAINTENANCE_ACCESS` | Open/reveal service access | AccessDiscovered |
| `RF_INT_GENERATOR_DIAGNOSE` | `RF_RESTORE_FAIR_POWER` | Inspect generator fault | FaultKnown |
| `RF_INT_GENERATOR_COMPONENT` | `RF_RESTORE_FAIR_POWER` | Install electrical component | ComponentInstalled |
| `RF_INT_GENERATOR_REPAIR` | `RF_RESTORE_FAIR_POWER` | Complete repair-kit bypass | RepairComplete |
| `RF_INT_GENERATOR_START` | `RF_RESTORE_FAIR_POWER` | Start/verify generator | FairPowerOn |
| `RF_INT_GATE_INSPECT` | `RF_RELEASE_PERIMETER_GATE` | Inspect counterweight lock | LockKnown |
| `RF_INT_GATE_WINCH` | `RF_RELEASE_PERIMETER_GATE` | Operate registered release winch | GateReleasing |
| `RF_INT_GATE_MANUAL_RELEASE` | `RF_RELEASE_PERIMETER_GATE` | Emergency manual release fallback | GateOpen |
| `RF_INT_SIGNAL_CIRCUIT` | `RF_ACTIVATE_RESCUE_SIGNAL` | Connect signal circuit | CircuitReady |
| `RF_INT_SIGNAL_TEST` | `RF_ACTIVATE_RESCUE_SIGNAL` | Activate/verify rescue beacon | SignalActive |
| `RF_INT_PUBLIC_LIGHTS` | Optional | Restore selected public lights | LightsOn |
| `RF_INT_INCIDENT_LEDGER` | Optional | Recover incident ledger | CollectibleRecorded |
| `RF_INT_SOUND_BOARD` | Utility | Silence/redirect one registered sound source | SourceStateChanged |
| `RF_INT_EXTRACTION` | `RF_EXTRACTION_READY` | Individually commit escape at marker | User EscapeState = Escaped |

## 4. Ashglass Foundry — `AshglassFoundry`

| InteractionId | Objective / class | Target and action | State/commit |
|---|---|---|---|
| `AF_INT_SHIFT_BOARD` | `AF_LOCATE_CONTROL_STATION` | Read shift board/control schematic | ControlClueKnown |
| `AF_INT_CONTROL_STATION` | `AF_LOCATE_CONTROL_STATION` | Identify control alcove | ControlLocated |
| `AF_INT_FURNACE_DIAGNOSE` | `AF_STABILIZE_FURNACE` | Inspect gauge and fault | FaultKnown |
| `AF_INT_FURNACE_ISOLATE` | `AF_STABILIZE_FURNACE` | Isolate feed | FeedIsolated |
| `AF_INT_FURNACE_COMPONENT` | `AF_STABILIZE_FURNACE` | Install electrical component | ComponentInstalled |
| `AF_INT_FURNACE_COOLING` | `AF_STABILIZE_FURNACE` | Route cooling manifold | CoolingRestored |
| `AF_INT_FURNACE_CONFIRM` | `AF_STABILIZE_FURNACE` | Verify stable gauge | FurnaceStable |
| `AF_INT_ROUTE_INSPECT` | `AF_CLEAR_SHIPPING_ROUTE` | Inspect freight obstruction | JamKnown |
| `AF_INT_HOIST_RELEASE` | `AF_CLEAR_SHIPPING_ROUTE` | Release chain-hoist lock | HoistReady |
| `AF_INT_ROUTE_CLEAR` | `AF_CLEAR_SHIPPING_ROUTE` | Move obstruction to safe bay | ShippingRouteOpen |
| `AF_INT_GATE_POWER` | `AF_RELEASE_SHIPPING_GATE` | Verify gate power | GatePowered |
| `AF_INT_GATE_LATCH` | `AF_RELEASE_SHIPPING_GATE` | Disengage safety latch | GateUnlocked |
| `AF_INT_GATE_OPEN` | `AF_RELEASE_SHIPPING_GATE` | Operate gate and verify limit | GateOpen |
| `AF_INT_STEAM_RESET` | Utility | Reset an expired registered steam vent | VentRecovered |
| `AF_INT_EXTRACTION` | `AF_EXTRACTION_READY` | Individually commit escape | User EscapeState = Escaped |

## 5. The Forgotten Valley — `ForgottenValley`

| InteractionId | Objective / class | Target and action | State/commit |
|---|---|---|---|
| `FV_INT_TOWN_BOARD` | Orientation | Read town emergency board | MapKnown |
| `FV_INT_GENERATOR_DIAGNOSE` | `FV_RESTORE_POWER` | Inspect generator fault | FaultKnown |
| `FV_INT_GENERATOR_ELECTRICAL` | `FV_RESTORE_POWER` | Install electrical component | CircuitRepaired |
| `FV_INT_GENERATOR_FUEL` | `FV_RESTORE_POWER` | Install fuel cell | FuelReady |
| `FV_INT_GENERATOR_START` | `FV_RESTORE_POWER` | Start/verify generator | GridPowered |
| `FV_INT_RADIO_DIAGNOSE` | `FV_RESTORE_COMMS` | Inspect dispatch radio | RadioFaultKnown |
| `FV_INT_RADIO_RELAY` | `FV_RESTORE_COMMS` | Install relay/electrical component | RelayInstalled |
| `FV_INT_RADIO_BACKUP` | `FV_RESTORE_COMMS` | Connect backup repair/battery path | BackupConnected |
| `FV_INT_RADIO_TEST` | `FV_RESTORE_COMMS` | Test communications | CommsRestored |
| `FV_INT_ROUTE_INSPECT` | `FV_CLEAR_EVAC_ROUTE` | Inspect marked obstruction | ObstructionKnown |
| `FV_INT_ROUTE_CLEAR` | `FV_CLEAR_EVAC_ROUTE` | Perform registered clearance | EvacRouteOpen |
| `FV_INT_DRAINAGE_GATE` | Utility | Operate local drainage gate | LocalFloodMitigation |
| `FV_INT_FLOOD_BARRIER` | Utility | Place approved local barrier | BarrierActive |
| `FV_INT_STAGE_SUPPLIES` | `FV_STAGE_EVACUATION` | Deliver food/medical supplies | SuppliesStaged |
| `FV_INT_STAGE_BEACON` | `FV_STAGE_EVACUATION` | Activate staging beacon/dispatch | EvacuationReady |
| `FV_INT_RESCUE_OPTIONAL` | Optional | Mark optional rescue contribution | RescueRecorded |
| `FV_INT_EXTRACTION` | `FV_FINAL_EVAC` | Individually commit escape | User EscapeState = Escaped |

## 6. Cinderline Ridge — `CinderlineRidge`

| InteractionId | Objective / class | Target and action | State/commit |
|---|---|---|---|
| `CR_INT_RANGER_BOARD` | Orientation | Read fire-weather board | PerimeterKnown |
| `CR_INT_PUMP_DIAGNOSE` | `CR_RESTORE_WATER_PUMP` | Inspect pump fault | FaultKnown |
| `CR_INT_PUMP_ELECTRICAL` | `CR_RESTORE_WATER_PUMP` | Install electrical component | CircuitRepaired |
| `CR_INT_PUMP_REPAIR` | `CR_RESTORE_WATER_PUMP` | Repair intake/control with tool | IntakeRepaired |
| `CR_INT_PUMP_PRIME` | `CR_RESTORE_WATER_PUMP` | Prime and test water flow | PumpRestored |
| `CR_INT_FIREBREAK_A` | `CR_ESTABLISH_FIREBREAK` | Clear first fixed firebreak segment | SegmentAComplete |
| `CR_INT_FIREBREAK_B` | `CR_ESTABLISH_FIREBREAK` | Clear second fixed firebreak segment | SegmentBComplete |
| `CR_INT_FIREBREAK_CONFIRM` | `CR_ESTABLISH_FIREBREAK` | Wet/verify connected line | FirebreakEstablished |
| `CR_INT_ROUTE_INSPECT` | `CR_CLEAR_RIDGE_ROUTE` | Inspect marked obstruction | ObstructionKnown |
| `CR_INT_ROUTE_CLEAR` | `CR_CLEAR_RIDGE_ROUTE` | Perform registered route clearance | RidgeRouteOpen |
| `CR_INT_WATER_REFILL` | Utility | Refill approved water/suppression supply | WaterReserveUpdated |
| `CR_INT_SPOT_SUPPRESS` | Utility | Suppress one eligible warned/active spot fire | RegionSuppressed |
| `CR_INT_EVAC_RADIO` | `CR_SIGNAL_EVACUATION` | Check firebreak and route state; transmit evacuation signal | EvacuationSignaled |
| `CR_INT_LOOKOUT_BEACON` | Optional | Activate lookout navigation beacon | BeaconActive |
| `CR_INT_EXTRACTION` | `CR_EXTRACTION_READY` | Individually commit escape | User EscapeState = Escaped |

## 7. Ability and environmental state identifiers

### Monster ability IDs
- Hollow Forest: `HF_SCENT_TRACE`, `HF_POUNCE`, `HF_ROOT_SNARE`, `HF_ECHO_HOWL`, `HF_SHADOW_STEP`.
- Rookery Fairgrounds: `RF_TOLLING_BELL`, `RF_MIRROR_LURE`, `RF_RIDE_REVERSAL`, `RF_SHOWTIME`.
- Ashglass Foundry: `AF_GROUNDING_BLOW`, `AF_RIPPER_CHARGE`, `AF_FORGE_LOCK`, `AF_TEMPERED_HIDE`.

### Disaster ability IDs
- Forgotten Valley: `FV_PRESSURE_FRONT`, `FV_FLASH_FLOOD`, `FV_GRID_BLACKOUT`, `FV_STRUCTURAL_SHOCK`.
- Cinderline Ridge: `CR_WIND_SHIFT`, `CR_SPOT_FIRE`, `CR_SMOKE_SURGE`, `CR_FALLING_TIMBER`.

### State registries
- Forgotten Valley storm: `Calm`, `Forecast`, `Warning`, `Active`, `Receding`, `Recovered`.
- Forgotten Valley flood: `Normal`, `RisingWarning`, `ActiveFlow`, `Receding`, `Passable`.
- Forgotten Valley grid: `Powered`, `FlickerWarning`, `Interrupted`, `Backup`, `Restored`.
- Forgotten Valley structure: `Stable`, `StressWarning`, `HazardZone`, `Restricted`, `Cleared`.
- Cinderline fuel region: `Unburned`, `Forecast`, `IgnitionWarned`, `Burning`, `Smoldering`, `Suppressed`, `BurnedOut`.
- Cinderline wind/smoke states are server-authored region states and must match world and HUD direction.

## 8. Codex validation

- No duplicate InteractionIds across all five maps.
- Every ObjectiveId in this registry exists in the matching manifest; every required manifest objective has all necessary interactions.
- Every interaction references an existing marker/target and owning map version.
- No client request may supply progress, target Instance, item quantity, world coordinate or completion flag.
- No retry duplicates consumed input or committed objective progress.
- Each objective interaction has keyboard/mouse, touch and gamepad presentation.
- Every ability and hazard state has telegraph, active resolution, response, recovery/expiry and cleanup.

**Schema note:** the current design manifests do not yet enumerate this full registry. Codex must extend the manifest/compiler contract by versioned migration and validate the registry at compile time; do not append unrecognized attributes to a runtime template and assume they are consumed.


## 9. Buildable placement-zone registry

These zones are map-authored, server-validated placement areas. They are distinct from general shelter regions. The current manifest schema does not yet express all of these zones; add them through an explicit versioned manifest/compiler migration. Do not assume that a BuildableId allowed on a map can be placed anywhere.

| Map | PlacementZoneId | Region | Allowed BuildableIds | Placement purpose / exclusions |
|---|---|---|---|---|
| Hollow Forest | `HF_ZONE_SHELTER_CLEARING_A` | `HF_SHELTER_CLEARINGS` | `BUILDABLE_CONCEALED_SHELTER`, `BUILDABLE_NOISE_DAMPENING_SCREEN` | Concealment/shelter pad away from required paths |
| Hollow Forest | `HF_ZONE_TRAIL_UTILITY` | `HF_DEEP_WOODLAND` | `BUILDABLE_DECOY_EMITTER`, `BUILDABLE_ROUTE_MARKER` | Bounded tactical utility; not inside trap/protected/objective volumes |
| Forgotten Valley | `FV_ZONE_HIGH_GROUND_A` | `FV_HIGH_GROUND_SHELTER_ZONES` | `BUILDABLE_REINFORCED_SHELTER`, `BUILDABLE_EMERGENCY_LIGHT` | Above flood envelope; not on the mountain evacuation route |
| Forgotten Valley | `FV_ZONE_FLOOD_CONTROL` | `FV_FLOOD_CORRIDOR` | `BUILDABLE_FLOOD_BARRIER` | Registered channel edge only; cannot block both channels |
| Forgotten Valley | `FV_ZONE_RIDGE_BEACON` | `FV_MOUNTAIN_EVAC_ROUTE` | `BUILDABLE_SIGNAL_BEACON` | Optional navigation aid outside the extraction approach |
| Rookery Fairgrounds | `RF_ZONE_FIRST_AID_UTILITY` | `RF_FIRST_AID_PAVILION` | `BUILDABLE_PORTABLE_WORKLIGHT`, `BUILDABLE_NOISE_MASKING_SCREEN` | Local lighting and one bounded sound treatment; no gate/route obstruction |
| Ashglass Foundry | `AF_ZONE_BREAK_ROOM_COVER` | `AF_BREAK_ROOM_SHELTER` | `BUILDABLE_HEAT_SHIELD_BARRIER`, `BUILDABLE_REINFORCED_COVER` | Utility/cover pad outside objective and traffic lanes |
| Cinderline Ridge | `CR_ZONE_CAMPGROUND_SHELTER` | `CR_CAMPGROUND_SHELTER` | `BUILDABLE_EMERGENCY_SHELTER` | Recovery pad outside firebreak and route graph |
| Cinderline Ridge | `CR_ZONE_WATER_CACHE` | `CR_WATER_TANK_CREEK` | `BUILDABLE_WATER_CACHE` | Water reserve point outside pump intake and protected volumes |
| Cinderline Ridge | `CR_ZONE_FIREBREAK_UTILITY` | `CR_NORTH_FIREBREAK` | `BUILDABLE_FIREBREAK_BARRIER` | Local mitigation only; cannot replace required connected firebreak |
| Cinderline Ridge | `CR_ZONE_LOOKOUT_BEACON` | `CR_LOOKOUT` | `BUILDABLE_ROUTE_BEACON` | Optional direction aid; never sole source of extraction information |

All zones must include an authored footprint, slope/grounding limits, collision rule, structure cap, team/owner policy, lifetime/damage policy and route/objective/extraction exclusion check. Use server-side overlap/footprint validation. The visual placement preview is advisory only.



## 10. Optional activities and lore interactions

The following InteractionIds extend the optional ObjectiveIds. They are non-blocking and documented in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]].

| InteractionId | Map / Optional ObjectiveId | Action |
|---|---|---|
| `HF_INT_RESEARCH_ARCHIVE` | Hollow Forest / `HF_RECOVER_RESEARCH` | Recover one fixed underground archive record |
| `HF_INT_SAFE_ROUTE_RELAY` | Hollow Forest / `HF_ESTABLISH_SAFE_ROUTE` | Restore one optional trail relay |
| `FV_INT_SHELTER_STATUS_BOARD` | Forgotten Valley / `FV_RESCUE_SURVIVORS` | Check a fixed civic shelter status |
| `FV_INT_RESCUE_COORDINATION_SIGNAL` | Forgotten Valley / `FV_RESCUE_SURVIVORS` | Broadcast optional shelter coordination |
| `FV_INT_BEACON_DIAGNOSE` | Forgotten Valley / `FV_RESTORE_BEACONS` | Inspect an optional high-ground beacon |
| `FV_INT_BEACON_REPAIR` | Forgotten Valley / `FV_RESTORE_BEACONS` | Restore beacon state |
| `RF_INT_PUBLIC_LIGHT_PANEL` | Rookery Fairgrounds / `RF_RESTORE_PUBLIC_LIGHTS` | Restore one public-light branch |
| `AF_INT_SAFETY_LIGHT_PANEL` | Ashglass Foundry / `AF_RESTORE_SAFETY_LIGHTS` | Restore selected safety lamps |
| `AF_INT_SHIFT_RECORDS` | Ashglass Foundry / `AF_RECOVER_SHIFT_RECORDS` | Recover one shift record |
| `CR_INT_CAMPER_SHELTER_BOARD` | Cinderline Ridge / `CR_RESCUE_CAMPERS` | Check the campground shelter status |
| `CR_INT_CAMPER_RESCUE_SIGNAL` | Cinderline Ridge / `CR_RESCUE_CAMPERS` | Transmit optional rescue-ready signal |
| `CR_INT_LOOKOUT_BEACON_REPAIR` | Cinderline Ridge / `CR_ACTIVATE_LOOKOUT_BEACON` | Repair and activate the lookout beacon |

These identifiers must be unique and included in the same versioned interaction registry as required objective interactions. Every optional objective remains `gatesExtraction=false`.


## 11. Streaming-aware interaction and secure target resolution

The registry reserves stable InteractionIds; actual client prompt instances are disposable. The manifest/compiler migration must add:
- `interactionId`;
- owning `mapId` and pinned `mapVersion`;
- server marker key/target identity;
- permitted role, participant state and match phase;
- objective dependency/state;
- server range and optional server LOS policy;
- required tool and consumed-input semantics;
- server duration/commit rule;
- request nonce/operation idempotency;
- client prompt verb, caption and input presentation.

The client submits InteractionId + request correlation nonce + bounded intent. Server resolves the target from its own marker registry. Do not require clients to pass a BasePart, Model, path string, world coordinate or progress amount.

A prompt only exists locally when its target model is streamed to the client. On stream-out, remove the prompt/interaction affordance locally without changing authoritative state. On stream-in, query/request the current safe interaction snapshot by stable ID/revision. Do not keep the entire map persistent to preserve prompts.

Use ProximityPrompt.Triggered only as an input signal, never as final authorization. Server independently validates current character, participant state, role, phase, objective dependency, registered target, distance, LOS where required, cooldown, request idempotency and rate. Do not treat hold-began/hold-ended events or client HoldDuration as proof of work time.


## 10. Latest source and topology gate updates

See [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]] and [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

New hard requirements:
- all eleven spawns/map have individual 1v1 and simultaneous 1v11 evidence;
- 1v1 spawn assignment cannot always select the lowest lexical marker;
- spawn plan is server-generated, reproducible and uses unique positions without replacement;
- route metadata, Studio navmesh and actual character traversal are three separate validations;
- pathfinding shortest-route and modifiers are diagnostic only; don't use them as proof of human fairness;
- test dynamic route-state collision and path recovery;
- real-device mobile test is required for final frame-time, memory, latency, input and thermal sign-off.

Current code PR stacks remain draft and split; the source reconciliation audit is the current crosswalk for their status.


## 12. Point/interaction identity and source-mapping migration

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]].

The current game YAML uses `pointId` and `interactionId` nearly interchangeably; the detailed vault interaction registry often defines multiple actions at one physical station. Extend the manifest/compiler schema through versioned migration to separate:
- InteractionPointId and TargetMarkerId (world-space authored point/target);
- InteractionId (one server request/action);
- ObjectiveId (progress owner);
- RegionId;
- StageId/ordered stage sequence;
- required tool vs consumed inputs;
- server progress/commit/cancel/idempotency rules.

Add field-level validator tests for all `pointId → ObjectiveId → RegionId` mappings. The current YAML is wrong for all Rookery/Ashglass/Cinderline point entries and must not be projected into runtime as-is. Use the audit's corrected intended targets and record unresolved sublocation decisions before generation.


## 13. Objective point and stage registry — new contract dependency

[[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]] is the proposed physical marker/stage crosswalk. It distinguishes InteractionPointId, InteractionId, ObjectiveId, RegionId, TargetMarkerId and ordered StageId. A station may host several discrete actions. This is required before any YAML objectivePoints or prompt tree is projected into runtime.

Current YAML point mapping defects are recorded in [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]]. The code YAML rows for Rookery/Ashglass/Cinderline cannot be consumed as-is.


## Sequential objective stage and TrustedInteraction contract

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Trusted Interaction Adapter Integration and Stage Enforcement Research Delta]] and [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]].

The legacy ObjectiveInteractionAdapter is the path wired into MatchService; TrustedInteractionAdapter is present but not wired and its manifest/policy requirements are not currently satisfied. The schema must add compiled Interactions/TargetStableId/StageId, and the composition root must use one canonical mutation path only.

The current ObjectiveService RequiredProgress/CurrentProgress counter has no ordered stage state. Add server expected-stage/prerequisite state; reject Stage N until the previous stage is committed. RequiredProgress=1 in Luau is a non-production placeholder and cannot be treated as proof that multi-stage task steps exist.


## 12. Canonical adapter and TargetStableId requirements

The current source has two adapters; use one canonical mutation path. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

For every stage:
- unique TargetStableId = TGT_ + InteractionId;
- TargetStableId resolves to a server-owned point/target;
- several stage targets may share one physical station;
- server ExpectedStageId policy controls which target may commit;
- only one adapter can mutate ObjectiveService;
- adapter policy/context injection and remote gateway must be constructed by MatchPlace composition, not inferred from module presence.
