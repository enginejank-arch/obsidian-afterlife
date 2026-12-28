# Ruined Season — Five-Map Objective Interaction Point and Stage Registry

**Purpose:** Separate physical world targets from logical objective progress and individual interaction actions  
**Status:** Proposed authoring registry; new InteractionPointIds and stage sequences require versioned manifest/compiler migration  
**Authority:** Five complete gameplay blueprints, interaction registry, optional activity registry, objective point/region parity audit, map YAML and code-side catalog crosswalk  
**Design rule:** One physical station can host several server-authorized InteractionIds. Never collapse a multi-stage station into one client-selected progress action.

## 1. Required identifier model

| Identifier | Meaning | Example |
|---|---|---|
| `MapId` | Owning map | `AshglassFoundry` |
| `ObjectiveId` | Logical task/progress owner | `AF_STABILIZE_FURNACE` |
| `InteractionPointId` | Stable physical world anchor/station | `AF_POINT_FURNACE_CONTROL` |
| `InteractionId` | One discrete server action/request | `AF_INT_FURNACE_DIAGNOSE` |
| `StageId` | A defined step within a multi-stage station/objective | `DIAGNOSE`, `ISOLATE`, `INSTALL`, `TEST` |
| `RegionId` | Physical map region containing the point | `AF_FURNACE_HALL` |
| `TargetMarkerId` | Server-owned target marker or target group | `AF_FURNACE_PANEL_MARKER` |
| `OperationId` | Server-generated transaction identity | Generated server-side; never chosen as an authority claim by client |

### 1.1 Ownership and security

- InteractionPointId identifies a physical station, not a progress mutation.
- InteractionId identifies one discrete action within a point.
- ObjectiveId owns progress and prerequisites.
- StageId defines the allowed sequence; the client cannot choose an arbitrary next stage.
- TargetMarkerId resolves to a server-owned marker/target group in the pinned MapId/MapVersion.
- RequestId is a client request correlation/idempotency token only. Server verifies semantic payload and generates the authoritative OperationId.
- The server derives Player/UserId, role, phase, map version, range, LOS, required tool, consumed input and progress.
- ProximityPrompt is an input surface only. It does not prove authorization, range or completion.
- A point can have multiple separate target markers if the station requires different physical controls or a route extends across more than one region.
- The client never submits progress delta, ObjectiveId, StageId, item quantity, target Instance, world coordinate or success.

## 2. Proposed per-map point and stage mapping

The mappings below use the map blueprints and current vault interaction IDs. Any location marked **approval required** is not to be silently fixed by Codex. The malformed legacy game YAML point rows are listed for migration, not treated as authority.

### 2.1 The Hollow Forest — Warden

| InteractionPointId | Legacy YAML pointId | ObjectiveId | RegionId | InteractionIds / StageIds |
|---|---|---|---|---|
| `HF_POINT_RANGER_BOARD` | `INT_HF_FACILITY_ACCESS` (legacy alias only) | `HF_DISCOVER_ACCESS` | `HF_FOREST_EDGE` | `HF_INT_RANGER_BOARD` / `READ_TRAIL_BOARD` |
| `HF_POINT_SURVEY_MARKER` | none | `HF_DISCOVER_ACCESS` | `HF_DEEP_WOODLAND` | `HF_INT_SURVEY_MARKER` / `CONFIRM_SURVEY_ROUTE` |
| `HF_POINT_SERVICE_HATCH` | none | `HF_DISCOVER_ACCESS` | `HF_FACILITY_EXTERIOR` | `HF_INT_SERVICE_HATCH` / `REVEAL_ACCESS` |
| `HF_POINT_GENERATOR_PANEL` | `INT_HF_FACILITY_SYSTEM` (legacy alias only) | `HF_RESTORE_FACILITY` | `HF_FACILITY_INTERIOR` | `HF_INT_POWER_DIAGNOSE`, `HF_INT_POWER_COMPONENT`, `HF_INT_POWER_ELECTRICAL`, `HF_INT_POWER_RESET` |
| `HF_POINT_RELAY_RADIO` | `INT_HF_EXTRACTION_PREP` (legacy alias only) | `HF_PREPARE_EXTRACTION` | `HF_FACILITY_INTERIOR` | `HF_INT_RELAY_CABLE`, `HF_INT_RELAY_CALIBRATE` |
| `HF_POINT_RELAY_ANTENNA` | none | `HF_PREPARE_EXTRACTION` | `HF_FACILITY_EXTERIOR` | `HF_INT_RELAY_ANTENNA` |
| `HF_POINT_RESCUE_BEACON` | `INT_HF_EXTRACTION_ACTIVATE` (legacy alias only) | `HF_ACTIVATE_EXTRACTION` | `HF_EXTRACTION_CORRIDOR` | `HF_INT_RESCUE_SIGNAL` |
| `HF_POINT_RESEARCH_ARCHIVE` | `INT_HF_RESEARCH_CACHE` (legacy alias only) | `HF_RECOVER_RESEARCH` | `HF_UNDERGROUND_FACILITY` | `HF_INT_RESEARCH_ARCHIVE` |
| `HF_POINT_SAFE_ROUTE_RELAY` | `INT_HF_SAFE_ROUTE` (legacy alias only) | `HF_ESTABLISH_SAFE_ROUTE` | `HF_SHELTER_CLEARINGS` | `HF_INT_SAFE_ROUTE_RELAY` |
| `HF_POINT_EXTRACTION` | `HF_EXTRACTION_MARKER_01` | `HF_FINAL_ESCAPE` | `HF_EXTRACTION_CORRIDOR` | `HF_INT_EXTRACTION` |

**Region decision:** the malformed/legacy game YAML currently places `HF_PREPARE_EXTRACTION` at Facility Exterior. The blueprint's radio-room work is in Facility Interior while the antenna is exterior. This registry splits the physical targets so both placements can be correct while one ObjectiveId owns their staged progress. Confirm whether the current ObjectiveService/manifest schema supports two points under one objective before compile.

### 2.2 The Forgotten Valley — Tempest

| InteractionPointId | Legacy YAML pointId | ObjectiveId | RegionId | InteractionIds / StageIds |
|---|---|---|---|---|
| `FV_POINT_TOWN_BOARD` | orientation only | orientation / no required progress | `FV_RESIDENTIAL_DISTRICT` | `FV_INT_TOWN_BOARD` / `READ_FORECAST` |
| `FV_POINT_GENERATOR` | `INT_FV_POWER_PANEL` | `FV_RESTORE_POWER` | `FV_UTILITY_DISTRICT` | `FV_INT_GENERATOR_DIAGNOSE`, `FV_INT_GENERATOR_ELECTRICAL`, `FV_INT_GENERATOR_FUEL`, `FV_INT_GENERATOR_START` |
| `FV_POINT_DISPATCH_RADIO` | `INT_FV_COMMS_CONSOLE` | `FV_RESTORE_COMMS` | `FV_CIVIC_EMERGENCY_DISTRICT` | `FV_INT_RADIO_DIAGNOSE`, `FV_INT_RADIO_RELAY`, `FV_INT_RADIO_BACKUP`, `FV_INT_RADIO_TEST` |
| `FV_POINT_EVAC_OBSTRUCTION` | `INT_FV_ROUTE_DEBRIS` | `FV_CLEAR_EVAC_ROUTE` | `FV_MOUNTAIN_EVAC_ROUTE` | `FV_INT_ROUTE_INSPECT`, `FV_INT_ROUTE_CLEAR` |
| `FV_POINT_EVAC_SUPPLIES` | `INT_FV_EVAC_STAGING` | `FV_STAGE_EVACUATION` | `FV_CIVIC_EMERGENCY_DISTRICT` | `FV_INT_STAGE_SUPPLIES` |
| `FV_POINT_EVAC_BEACON` | `INT_FV_EVAC_STAGING` (shared legacy alias) | `FV_STAGE_EVACUATION` | `FV_MOUNTAIN_EVAC_ROUTE` | `FV_INT_STAGE_BEACON` |
| `FV_POINT_DRAINAGE_GATE` | none | Utility / local mitigation | `FV_FLOOD_CORRIDOR` | `FV_INT_DRAINAGE_GATE` |
| `FV_POINT_FLOOD_BARRIER` | none | Utility / local mitigation | `FV_FLOOD_CORRIDOR` | `FV_INT_FLOOD_BARRIER` |
| `FV_POINT_SHELTER_STATUS` | `INT_FV_RESCUE` | `FV_RESCUE_SURVIVORS` | `FV_CIVIC_EMERGENCY_DISTRICT` | `FV_INT_SHELTER_STATUS_BOARD`, `FV_INT_RESCUE_COORDINATION_SIGNAL` |
| `FV_POINT_HIGH_GROUND_BEACON` | `INT_FV_BEACON` (legacy alias only) | `FV_RESTORE_BEACONS` | `FV_HIGH_GROUND_SHELTER_ZONES` | `FV_INT_BEACON_DIAGNOSE`, `FV_INT_BEACON_REPAIR` |
| `FV_POINT_EXTRACTION` | `FV_EXTRACTION_MARKER_01` | `FV_FINAL_EVAC` | `FV_MOUNTAIN_EVAC_ROUTE` | `FV_INT_EXTRACTION` |

The current code YAML places `FV_INT_BEACON` in the Civic Emergency District. The vault's optional beacon concept describes a high-ground warning-beacon network. Confirm whether the physical panel is at Civic Emergency or the first beacon is on High Ground; the registry uses the High Ground zone as the proposed primary target. Do not require the optional network for the main objective.

### 2.3 Rookery Fairgrounds — Bellman

| InteractionPointId | Legacy YAML pointId | ObjectiveId | RegionId | InteractionIds / StageIds |
|---|---|---|---|---|
| `RF_POINT_STAFF_BOARD` | `INT_RF_MAINTENANCE_ACCESS` (legacy alias only) | `RF_FIND_MAINTENANCE_ACCESS` | `RF_MAIN_GATE` | `RF_INT_STAFF_BOARD` / `READ_SERVICE_ROUTE` |
| `RF_POINT_SERVICE_HATCH` | `INT_RF_MAINTENANCE_ACCESS` (legacy alias only) | `RF_FIND_MAINTENANCE_ACCESS` | `RF_MAINTENANCE_TUNNEL` | `RF_INT_SERVICE_HATCH` / `REVEAL_TUNNEL_ACCESS` |
| `RF_POINT_GENERATOR` | `INT_RF_POWER_CONTROL` | `RF_RESTORE_FAIR_POWER` | `RF_SERVICE_YARD` | `RF_INT_GENERATOR_DIAGNOSE`, `RF_INT_GENERATOR_COMPONENT`, `RF_INT_GENERATOR_REPAIR`, `RF_INT_GENERATOR_START` |
| `RF_POINT_GATE_RELEASE` | `INT_RF_PERIMETER_RELEASE` | `RF_RELEASE_PERIMETER_GATE` | `RF_PERIMETER_GATE` | `RF_INT_GATE_INSPECT`, `RF_INT_GATE_WINCH`, `RF_INT_GATE_MANUAL_RELEASE` |
| `RF_POINT_RESCUE_SIGNAL` | `INT_RF_RESCUE_SIGNAL` | `RF_ACTIVATE_RESCUE_SIGNAL` | `RF_PERIMETER_GATE` | `RF_INT_SIGNAL_CIRCUIT`, `RF_INT_SIGNAL_TEST` |
| `RF_POINT_INCIDENT_LEDGER` | `INT_RF_INCIDENT_LEDGER` | `RF_RECOVER_INCIDENT_LEDGER` | `RF_FIRST_AID_PAVILION` **approval required** | `RF_INT_INCIDENT_LEDGER` |
| `RF_POINT_PUBLIC_LIGHTS` | `INT_RF_PUBLIC_LIGHTS` | `RF_RESTORE_PUBLIC_LIGHTS` | `RF_MIDWAY` | `RF_INT_PUBLIC_LIGHT_PANEL` |
| `RF_POINT_SOUND_BOARD` | none | Utility / cue manipulation | `RF_MIDWAY` or `RF_FIRST_AID_PAVILION` **approval required** | `RF_INT_SOUND_BOARD` |
| `RF_POINT_EXTRACTION` | `RF_EXTRACTION_MARKER_01` | `RF_EXTRACTION_READY` | `RF_PERIMETER_GATE` | `RF_INT_EXTRACTION` |

The code YAML currently assigns all six legacy points to `RF_FIND_MAINTENANCE_ACCESS` / `RF_MAINTENANCE_TUNNEL`. That mapping is incorrect. The game YAML also places the Incident Ledger resource in Mirror Pavilion, while the vault lore brief places the ledger in the staff/first-aid side. The proposal above follows the vault optional-lore brief; owner approval is required before migration.

### 2.4 Ashglass Foundry — Breaker

| InteractionPointId | Legacy YAML pointId | ObjectiveId | RegionId | InteractionIds / StageIds |
|---|---|---|---|---|
| `AF_POINT_SHIFT_BOARD` | `INT_AF_CONTROL_STATION` (legacy alias only) | `AF_LOCATE_CONTROL_STATION` | `AF_RECEIVING_YARD` | `AF_INT_SHIFT_BOARD` / `READ_CONTROL_SCHEMATIC` |
| `AF_POINT_CONTROL_PANEL` | `INT_AF_CONTROL_STATION` (legacy alias only) | `AF_LOCATE_CONTROL_STATION` | `AF_CONTROL_LOFT` | `AF_INT_CONTROL_STATION` / `IDENTIFY_PANEL` |
| `AF_POINT_FURNACE_CONTROL` | `INT_AF_FURNACE_STABILIZE` | `AF_STABILIZE_FURNACE` | `AF_FURNACE_HALL` | `AF_INT_FURNACE_DIAGNOSE`, `AF_INT_FURNACE_ISOLATE`, `AF_INT_FURNACE_COMPONENT`, `AF_INT_FURNACE_COOLING`, `AF_INT_FURNACE_CONFIRM` |
| `AF_POINT_SHIPPING_CLEARANCE` | `INT_AF_CLEAR_SHIPPING` | `AF_CLEAR_SHIPPING_ROUTE` | `AF_SHIPPING_BAY` | `AF_INT_ROUTE_INSPECT`, `AF_INT_HOIST_RELEASE`, `AF_INT_ROUTE_CLEAR` |
| `AF_POINT_SHIPPING_GATE` | `INT_AF_SHIPPING_GATE` | `AF_RELEASE_SHIPPING_GATE` | `AF_SHIPPING_BAY` | `AF_INT_GATE_POWER`, `AF_INT_GATE_LATCH`, `AF_INT_GATE_OPEN` |
| `AF_POINT_SAFETY_LIGHTS` | `INT_AF_SAFETY_LIGHTS` | `AF_RESTORE_SAFETY_LIGHTS` | `AF_CONTROL_LOFT` or `AF_RECEIVING_YARD` **approval required** | `AF_INT_SAFETY_LIGHT_PANEL` |
| `AF_POINT_SHIFT_RECORDS` | `INT_AF_SHIFT_RECORDS` | `AF_RECOVER_SHIFT_RECORDS` | `AF_BREAK_ROOM_SHELTER` or `AF_RECEIVING_YARD` **approval required** | `AF_INT_SHIFT_RECORDS` |
| `AF_POINT_STEAM_RESET` | none | Utility / steam state reset | Eligible registered vent region | `AF_INT_STEAM_RESET` |
| `AF_POINT_EXTRACTION` | `AF_EXTRACTION_MARKER_01` | `AF_EXTRACTION_READY` | `AF_SHIPPING_BAY` | `AF_INT_EXTRACTION` |

The code YAML currently assigns every listed objective point to `AF_LOCATE_CONTROL_STATION` / `AF_CONTROL_LOFT`. That mapping is incorrect for furnace, route, gate and optional points. Exact safety-light and shift-record point locations are content choices requiring owner review.

### 2.5 Cinderline Ridge — Wildfire

| InteractionPointId | Legacy YAML pointId | ObjectiveId | RegionId | InteractionIds / StageIds |
|---|---|---|---|---|
| `CR_POINT_RANGER_BOARD` | orientation / legacy map board | Orientation | `CR_RANGER_STATION` | `CR_INT_RANGER_BOARD` / `READ_FIRE_WEATHER` |
| `CR_POINT_WATER_PUMP` | `INT_CR_WATER_PUMP` | `CR_RESTORE_WATER_PUMP` | `CR_WATER_TANK_CREEK` | `CR_INT_PUMP_DIAGNOSE`, `CR_INT_PUMP_ELECTRICAL`, `CR_INT_PUMP_REPAIR`, `CR_INT_PUMP_PRIME` |
| `CR_POINT_FIREBREAK_SEGMENT_A` | `INT_CR_FIREBREAK` (legacy alias only) | `CR_ESTABLISH_FIREBREAK` | `CR_NORTH_FIREBREAK` | `CR_INT_FIREBREAK_A` / `CLEAR_SEGMENT_A` |
| `CR_POINT_FIREBREAK_SEGMENT_B` | same legacy point alias | `CR_ESTABLISH_FIREBREAK` | `CR_NORTH_FIREBREAK` | `CR_INT_FIREBREAK_B` / `CLEAR_SEGMENT_B` |
| `CR_POINT_FIREBREAK_CONFIRM` | same legacy point alias | `CR_ESTABLISH_FIREBREAK` | `CR_NORTH_FIREBREAK` | `CR_INT_FIREBREAK_CONFIRM` / `WET_AND_VERIFY_LINE` |
| `CR_POINT_RIDGE_OBSTRUCTION` | `INT_CR_RIDGE_ROUTE` | `CR_CLEAR_RIDGE_ROUTE` | `CR_RIDGE_ROAD` | `CR_INT_ROUTE_INSPECT`, `CR_INT_ROUTE_CLEAR` |
| `CR_POINT_EVAC_SIGNAL` | `INT_CR_EVAC_SIGNAL` | `CR_SIGNAL_EVACUATION` | `CR_EVAC_STAGING` | `CR_INT_EVAC_RADIO` |
| `CR_POINT_CAMPER_SHELTER` | `INT_CR_RESCUE_CAMPERS` | `CR_RESCUE_CAMPERS` | `CR_CAMPGROUND_SHELTER` | `CR_INT_CAMPER_SHELTER_BOARD`, `CR_INT_CAMPER_RESCUE_SIGNAL` |
| `CR_POINT_LOOKOUT_BEACON` | `INT_CR_LOOKOUT_BEACON` | `CR_ACTIVATE_LOOKOUT_BEACON` | `CR_LOOKOUT` | `CR_INT_LOOKOUT_BEACON_REPAIR` |
| `CR_POINT_WATER_REFILL` | none | Utility / suppression resource | `CR_WATER_TANK_CREEK` or registered refill cache | `CR_INT_WATER_REFILL` |
| `CR_POINT_SPOT_SUPPRESSION` | none | Utility / fire mitigation | Eligible warned/active fuel region | `CR_INT_SPOT_SUPPRESS` |
| `CR_POINT_EXTRACTION` | `CR_EXTRACTION_MARKER_01` | `CR_EXTRACTION_READY` | `CR_EVAC_STAGING` | `CR_INT_EXTRACTION` |

The game YAML currently maps every point to `CR_RESTORE_WATER_PUMP` / `CR_WATER_TANK_CREEK`. That is incorrect except for the pump. The firebreak is one ObjectiveId with three stages, not a one-time prompt and not a freeform placeable barrier.

## 3. Compiler and client contract required

Add these typed fields to the versioned manifest/compiler schema:

- `InteractionPointId`: unique physical station/point identity.
- `RegionId`: point's approved region.
- `TargetMarkerId`: server marker or target group.
- `ObjectiveId`: owning logical task.
- `InteractionIds`: ordered action IDs allowed at this point.
- `StageId` and `StageOrder`: sequence identity and order.
- `RequiredToolItemIds` versus `ConsumedInputItemIds`.
- `ProgressRuleId`/server-owned progress commit policy.
- `AllowedRole`, `AllowedPhase`, `RangeProfileId`, `LineOfSightPolicy`.
- `CancelPolicy`, `RetryPolicy`, `RequestIdempotencyPolicy`.
- `ClientPromptProfileId` and accessible verb/caption text.

Compiler validation must:
1. require every referenced ObjectiveId/RegionId/TargetMarkerId/InteractionId to exist;
2. require every required ObjectiveId to have a complete set of required InteractionPoints and ordered stages;
3. ensure every point's ObjectiveId matches every referenced InteractionId's owning ObjectiveId, unless a separately defined utility action is explicitly allowed;
4. reject duplicate InteractionPointIds, duplicate point/target conflicts and cross-map target IDs;
5. compare source YAML, Luau projection and generated prototype target/region attributes exactly;
6. ensure each stage is reachable sequentially by one Survivor;
7. reject client-defined stage selection or progress delta;
8. fail closed on TBD and unresolved point-region choices.

## 4. Immediate correction priorities

**P0 — fix malformed YAML rows**
- Rookery: fix the 5 clearly misassigned point rows and resolve whether maintenance access is one or two physical points.
- Ashglass: fix 5 misassigned point rows; resolve control-station clue vs panel, safety-light location, shift-record location.
- Cinderline: fix 5 misassigned point rows and split firebreak into 3 stage points under one ObjectiveId.
- Confirm Hollow Forest's relay/radio/antenna point-region design.

**P1 — align optional location and shelter data**
- Rookery Incident Ledger point/resource location: Staff/First Aid vs Mirror Pavilion.
- Reconcile shelter zone and allowed BuildableIds for all five maps with the vault placement registry.
- Reconcile Luau Resource/Shelter projections with YAML and vault content.

**P2 — parity + runtime validation**
- Build a generated/parity-tested projection rather than hand-maintained YAML/Luau copies.
- Strengthen semantic validator to check point ObjectiveId/RegionId/InteractionId and stage graph.
- Do not enable prompts until TrustedInteractionAdapter and marker resolver are integrated.



## 5. TargetStableId binding and server stage authorization

The current draft TrustedInteractionAdapter requires unique `TargetStableId` keys. The point/stage registry therefore adopts the following proposal.

### 5.1 Stable target key convention

Use a deterministic, globally unique target key per discrete InteractionId:

`TargetStableId = "TGT_" + InteractionId`

Examples:
- `HF_INT_POWER_DIAGNOSE` → `TGT_HF_INT_POWER_DIAGNOSE`
- `HF_INT_POWER_COMPONENT` → `TGT_HF_INT_POWER_COMPONENT`
- `AF_INT_FURNACE_CONFIRM` → `TGT_AF_INT_FURNACE_CONFIRM`
- `CR_INT_FIREBREAK_B` → `TGT_CR_INT_FIREBREAK_B`

This convention preserves a physical point as the stable station identity while giving each discrete action its own registry target key. If an InteractionId is renamed in a versioned migration, its TargetStableId migration must be recorded with it.

### 5.2 Point-to-target cardinality

- One InteractionPointId can reference multiple InteractionIds and TargetStableIds.
- Every InteractionId has exactly one TargetStableId in one MapVersion.
- Every TargetStableId resolves to one approved target instance/marker group inside the active map.
- Multiple TargetStableIds may resolve to the same physical station Model if several stages occur at one panel.
- Prefer distinct child BasePart/Attachment markers when different controls occupy different physical locations or need different LOS/range checks.
- The adapter's registry rejects duplicate TargetStableId, not duplicate Instance. Reuse of a station Instance across stages is acceptable only if stage policy prevents out-of-order requests and target presentation is unambiguous.
- TargetStableId is a server registry lookup key, not an authorization token. Knowing or guessing a valid key must not authorize the action.

### 5.3 Compiled manifest entry shape

The versioned compiler projection should contain a point registry and an action registry rather than one overloaded objectivePoint:
- `InteractionPoints[InteractionPointId]` → MapId, RegionId, TargetMarkerId, allowed target profile and presentation profile.
- `Interactions[InteractionId]` → TargetStableId, InteractionPointId, ObjectiveId, StageId/StageOrder, IntentType, allowed roles/phases, target/range/LOS profile, required tools, consumed input, server progress/commit rule, cancel/retry/idempotency policy.
- Every `Interactions[InteractionId].TargetStableId` must be unique within the compiled map version.
- Every `TargetStableId` must resolve to one physical target Instance/marker group under pinned mapContext.Model.
- The client never supplies InteractionPointId, ObjectiveId or StageId. It submits TargetStableId and RequestId; server derives the rest.

### 5.4 Server-owned stage state

For sequential multi-stage objectives, the server stores:
- ObjectiveId;
- current StageId and StageOrder;
- committed StageIds/OperationIds;
- expected next stage;
- any required tool/consumed input reservation;
- MatchId, MapId, MapVersion and ObjectiveGraphVersion.

Default progression scope is match/objective-level unless an objective explicitly requires a personal state. All Survivors may contribute sequentially; simultaneous interaction is not required. On successful commit, the server atomically records the stage and enables the next stage. A later-stage request made early is rejected with a stable reason code such as `StageNotAvailable`.

The injected `AllowRequest` callback in TrustedInteractionAdapter is a candidate location for this validation, but no implementation of the callback was found in the inspected branch. Codex must implement and test it or move stage enforcement into a dedicated ObjectiveInteractionPolicy/ObjectiveStageService that is called before any mutation.

### 5.5 Dynamic prompt presentation

- Client UI displays the currently available stage based on an authoritative sanitized stage snapshot.
- Other stage prompts may be hidden/disabled as presentation, but their hidden state is not a security control.
- If a client submits a future TargetStableId, server rejects it even if the prompt is locally enabled or manually triggered.
- After a committed stage, current stage/point snapshot updates reliably; client can recover after stream-out/revisit or reconnect.
- If two stages use the same physical station, the client prompt text/verb updates from server state and never claims an uncommitted stage succeeded.

### 5.6 Operation and rate policy

- RequestId is a client retry/correlation token only; operation ID is generated by server.
- Same RequestId and same semantic payload replays original result; changed payload conflicts.
- AllowRequest/GetMatchContext must be explicit, tested dependencies. It must enforce roster/role/participant state, MatchId, MapId, MapVersion, phase, expected stage, per-action cooldown and request ingress/rate bounds.
- The 512-operation adapter ledger is a match-level capacity cap; derive worst-case request count for 1v11 and add safe record-retention/pruning behavior before setting production policy.



## Objective progress and sequential stage runtime contract

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]].

The ObjectiveService currently stores scalar RequiredProgress/CurrentProgress and adds caller-supplied positive amounts. It has no ExpectedStageId/StageOrder. The current prompt-bound ObjectiveInteractionAdapter can therefore advance a multi-stage objective out of order if stage prompts are all active. Use a single server-owned ObjectiveStageService or a versioned ObjectiveService extension to own ordered stages and atomically complete an ObjectiveId only after required stages/predicate commit.

Every interaction row must have a unique TargetStableId using the TGT_ + InteractionId convention. Multiple targets may resolve to one physical point/station, but only the server may determine the expected stage and permit its action. Client-supplied TargetStableId is intent, not permission.


## 7. Adapter integration and TargetStableId contract

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

TargetStableId convention: `TGT_<InteractionId>`. Every discrete action/stage has its own unique TargetStableId, while several TargetStableIds may point to one physical InteractionPointId/station or station model. Each target definition carries ObjectiveId, StageId/StageOrder, RegionId and server-resolved target marker identity.

The client never submits StageId or ObjectiveId. Server policy checks the expected stage before each request; stage selection via a known TargetStableId is not authorization. The current TrustedInteractionAdapter needs a manifest.Interactions registry plus AllowRequest/GetMatchContext callbacks; the compiler and composition do not yet supply these.
