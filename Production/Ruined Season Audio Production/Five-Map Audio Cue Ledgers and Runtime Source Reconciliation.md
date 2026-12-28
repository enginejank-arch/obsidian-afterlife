# Ruined Season — Five-Map Audio Cue Ledgers and Runtime Source Reconciliation

**Version:** 1.0  
**Date:** 27 December 2026  
**Status:** Detailed design and static-source reconciliation; runtime integration pending  
**Authority:** [[Ruined Season Complete Audio Design Bible and Event Catalog]], [[Audio Gameplay Event Contracts and Authority Matrix]], five map specifications and five Threat bibles.

> This document separates authored design intent, static source implementation and runtime acceptance. No sound IDs, final timings, assets, Studio tests, listening approval or map runtime readiness are claimed.

## 1. Executive findings

This pass reconciles the five V1 map cue designs against their map manifests, map specifications, Threat art bibles and the actual Roblox source repository.

Five non-negotiable findings:

1. The current default branch of `enginejank-arch/Afterlife` still has a two-map `MapLoader.lua` allowlist: `ForgottenValley` and `HollowForest`. It does not contain the feature-branch `MapCatalog.lua`, `MonsterControllerService.lua` or `MapHazardService.lua` at the inspected paths.
2. The five-map registration/controller work exists on `implementation/five-map-runtime-registration`. The vault's [[../Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Registration Implementation Log]] states that it is partial source work, static retrieval only, not Studio-verified, and not a playable V1.
3. The feature branch's `MapCatalog.lua` lists all five map IDs, but all version fields remain `TBD`, `RuntimeReady = false` and `ManifestStatus = "DesignOnly"`. Its `MapLoader:LoadMap()` calls `MapCatalog.IsRuntimeReady()` and returns `MapNotRuntimeReady` when false. The five map YAML manifests also declare `manifestStatus: design-only` and `runtimeReady: false`.
4. The five-map design manifests and source effect catalogs do not yet share one explicit AbilityId-to-EffectDefinitionId crosswalk. Several names differ or have no implemented effect match. Codex must not guess aliases.
5. The feature branch exposes useful internal server events for objectives and hazards, but they are BindableEvents rather than client remotes. Their copied payloads lack a stable revision/EventId; hazard clear events omit the clear reason. A secure audio presentation adapter is still required.

## 2. Source provenance and branch truth

### 2.1 Current game default branch

Inspected repository: [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife).

- `main:src/server/Services/MapLoader.lua`, inspected blob SHA `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`, defines only `ForgottenValley` and `HollowForest` in its `MAP_IDS` table.
- The inspected default-branch paths `src/server/Services/MapCatalog.lua`, `MonsterControllerService.lua` and `MapHazardService.lua` returned 404; they are not present at those paths on the inspected `main` snapshot.

This is a source-tree finding, not a claim about any unpublished Studio place or external branch.

### 2.2 Five-map implementation branch

Inspected feature branch: [implementation/five-map-runtime-registration](https://github.com/enginejank-arch/Afterlife/tree/implementation/five-map-runtime-registration).

| Source module | Inspected blob SHA | Responsibility |
|---|---|---|
| MapCatalog.lua | `c6e4e65f193c9848f9bd725fe93b1527cb3c88e1` | Five-map identity and version readiness |
| MapLoader.lua | `7cdc7b7283240f4085407ad1cf3dbd182c26e414` | Version-gated map template load |
| MonsterControllerService.lua | `16fef4ed9585e18406e6370251655aa31b3069c8` | Warden/Bellman/Breaker ability requests |
| MonsterEffectCatalog.lua | `43c748c77e0a5e01c320021f7df5ff8b408d3b11` | Reversible monster-side world effects |
| DisasterControllerService.lua | `754c03503c33932f95683046c1b28ad78031ba8f` | Tempest/Wildfire ability requests |
| DisasterEffectCatalog.lua | `344bfab4a3d853686e21b02466099fae9c1d7910` | Reversible disaster-side effects |
| MapHazardService.lua | `992197defaf70d48dad4373d958970769a6b004c` | Server hazard lifecycle and internal events |
| ObjectiveService.lua | `57073a284a4096d1ab1ef8a12649620e03801ebb` | Objective state and internal events |
| ObjectiveInteractionAdapter.lua | `f0f1616e4bcdbf9642706bf63173d886c9df991e` | Server validation of objective prompts |

Do not describe these feature-branch modules as merged, live, published or Studio-tested.

### 2.3 Runtime readiness gate

The five-map `MapCatalog` intentionally returns `RuntimeReady = false` for all five maps and leaves MapVersion, ContentRevision, ObjectiveGraphVersion, ItemCatalogVersion, ResourceNodeSetVersion, RecipeCatalogVersion, ShelterRegionSetVersion, ThreatAbilityCatalogVersion and AccessibilityProfileVersion as `TBD`.

The feature-branch `MapLoader` rejects a map before cloning unless `MapCatalog.IsRuntimeReady(mapId)` is true. Therefore, five IDs in the registry are not evidence that five maps load. The five YAML manifests are also explicitly design-only. The implementation log additionally reports that five complete authored server map templates are absent.

## 3. Server event lifecycle that audio must consume

### 3.1 Hazard lifecycle

The feature-branch `MapHazardService` creates an internal `BindableEvent` named `HazardChanged`. It fires:
- `("Applied", matchId, snapshot)` after the server successfully applies a Warning or Active effect.
- `("Cleared", matchId, snapshot)` after the server successfully restores/clears an effect.

The copied snapshot includes EffectId, MatchId, MapId, MapVersion, EffectDefinitionId, HazardType, RegionId, State, CreatedAt, ExpiresAt and PayloadFingerprint. It does not include StateRevision, EventId, AbilityId, clear ReasonCode, SourceUserId or TargetUserIds.

For controller abilities with a warning window, the controller creates a warning effect at `EffectId .. ":warning"`, then clears it with reason `WarningElapsed`, then applies Active using the original EffectId. The internal Cleared event currently does not carry that clear reason. An audio adapter must not misinterpret the normal WarningElapsed transition as an ability cancellation.

**Required source contract before production audio wiring:**
- Add a server-owned monotonically increasing RegionRevision (or equivalent ordered revision) to each accepted region state transition.
- Include a stable EventId and TransitionReason/ClearReason in the event snapshot.
- Include OriginEffectId and a bounded CauseType when an effect is propagated by another effect.
- Keep source identity and target UserIds private to the domain owner; do not copy them into generally broadcast audio messages.
- Preserve MapId, MapVersion, RegionId, EffectDefinitionId, State and EffectId for deduplication and safe routing.

An audio adapter may bridge the internal BindableEvent to approved client presentation, but must emit a sanitized payload and choose recipients from the owning gameplay policy. A BindableEvent itself does not replicate to clients.

### 3.2 Objective lifecycle

The feature-branch `ObjectiveService` exposes internal `ObjectiveChanged` events including:
- `ProgressUpdated`
- `Completed`
- `Unlocked`
- `Failed`
- `ExtractionReady`
- `EscapeUpdated`

These signals are suitable authoritative inputs for a future audio bridge. They are not client remotes. The copied objective payload includes ObjectiveId, MapId, State, CurrentProgress, RequiredProgress, RequiredPlayers, ContributorUserIds and other description/dependency fields, but no stable EventId, ObjectiveRevision or MapVersion.

**Required source contract before production audio wiring:**
- Add an ObjectiveRevision or stable event identity on every meaningful transition.
- Bind events to MatchId, MapId/MapVersion and the pinned ObjectiveGraphVersion.
- Strip ContributorUserIds and description/internal fields from any general client audio message.
- Do not play progress/complete sounds from the ProximityPrompt callback, request result, progress bar animation or client prediction.
- Generate sparse progress milestones per ObjectiveId and objective revision; completion is a separate one-shot.
- Individual escape confirmation belongs to the individual escape result, not the team extraction-readiness transition.

### 3.3 Controller result events are not world events

MonsterControllerService and DisasterControllerService send request results to the invoking Threat Controller. Their `Accepted` response occurs before warning/active effect resolution. It is not a world-success event and must not be broadcast as one.

For applied/cleared world effects, use the server-owned MapHazardService lifecycle after the state mutation succeeds. For Intel-only Warden abilities, the current code returns coarse hints privately to the Threat Controller and does not create a MapHazardService event. The sound and reveal policy must respect that distinction.

## 4. Ability ID and effect-definition crosswalk

The YAML manifests currently use map-scoped AbilityIds. The source effect catalogs use archetype/effect-scoped EffectDefinitionIds. The YAML threatAbilities entries do not yet declare a complete `EffectDefinitionId` crosswalk. The source controller expects both attributes in the authored `ThreatAbilityDefinitions` template.

| Map | Design AbilityIds in manifest | Effect catalog IDs found in source | Reconciliation |
|---|---|---|---|
| Hollow Forest | HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP | WARDEN_ROOT_SNARE, WARDEN_POUNCE, WARDEN_SHADOW_STEP; Scent Trace/Echo Howl are Intel-only special IDs WARDEN_SCENT_TRACE/WARDEN_ECHO_HOWL | Prefix and special-ID mismatch. Explicit alias table and EffectDefinitionId required. |
| Rookery Fairgrounds | RF_TOLLING_BELL, RF_MIRROR_LURE, RF_RIDE_REVERSAL, RF_SHOWTIME | BELLMAN_FALSE_CALL, BELLMAN_RESONANCE_PULSE | No verified one-to-one mapping. Ride Reversal and Showtime have no corresponding effect definition in the inspected catalog. |
| Ashglass Foundry | AF_GROUNDING_BLOW, AF_RIPPER_CHARGE, AF_FORGE_LOCK, AF_TEMPERED_HIDE | BREAKER_BREACH_CHARGE, BREAKER_SHATTER_GRIP | No verified one-to-one mapping. The current catalog changes breakable/reinforced obstacle collision; it does not implement the four map-spec abilities as named. |
| Forgotten Valley | FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK | TEMPEST_PRESSURE_FRONT, TEMPEST_FLASH_FLOOD, TEMPEST_GRID_BLACKOUT, TEMPEST_STRUCTURAL_SHOCK | Semantics align, identifiers differ. Declare and validate explicit mapping; do not rely on name inference. |
| Cinderline Ridge | CR_WIND_SHIFT, CR_SPOT_FIRE, CR_SMOKE_SURGE, CR_FALLING_TIMBER | WILDFIRE_WIND_SHIFT, WILDFIRE_SPOT_IGNITION, WILDFIRE_SMOKE_WALL, WILDFIRE_EMBERFALL | Wind shift is semantically aligned; other names are not proven synonyms. Falling Timber has no matching effect definition in the inspected catalog. |

The mapping must be a versioned, validated manifest field or a single code-owned registry referenced by the manifest. Do not silently rename approved map AbilityIds or guess semantic equivalence.

## 5. Five-map cue ledgers

All AudioKeys below are proposed symbolic registry names, not uploaded assets or final IDs. Every cue has a text/caption or visual counterpart when it communicates critical information. No numeric cue timing is assigned here because warning windows and active durations remain map-authored TBD values.

### 5.1 The Hollow Forest — Warden

**MapId:** HollowForest  
**Regions:** HF_FOREST_EDGE, HF_DEEP_WOODLAND, HF_FACILITY_EXTERIOR, HF_FACILITY_INTERIOR, HF_UNDERGROUND_FACILITY, HF_SHELTER_CLEARINGS, HF_EXTRACTION_CORRIDOR.

**Required objective completion keys:**
- `RS.HF.Objective.DiscoverAccess.Completed` — HF_DISCOVER_ACCESS
- `RS.HF.Objective.RestoreFacility.Completed` — HF_RESTORE_FACILITY
- `RS.HF.Objective.PrepareExtraction.Completed` — HF_PREPARE_EXTRACTION
- `RS.HF.Objective.ActivateExtraction.Completed` — HF_ACTIVATE_EXTRACTION
- `RS.HF.Extraction.Readiness` — HF_FINAL_ESCAPE becomes available; not an individual escape cue

**Threat cue plan:**

| Ability | Proposed event keys | Audience and authority | Current gap |
|---|---|---|---|
| Scent Trace | Controller feedback; optional survivor sector-warning key only after approved disclosure | Controller-only feedback for private hints; any Survivor cue must be deliberately authorized and coarse | Current source handles WARDEN_SCENT_TRACE as Intel-only and returns hints privately; no hazard event. |
| Pounce | `RS.HF.Warden.Pounce.Warning/Active/Recovery` | Warning/active from MapHazardService after accepted state; client playback only for authorized participants | Source applies a movement slow to server-selected survivors in a registered region. It does not implement a physical dash/attack damage result. Do not invent impact audio. |
| Root Snare | `RS.HF.Warden.RootSnare.Warning/Armed/Triggered/Expired` | Warning/armed state from hazard lifecycle; trigger feedback only after an explicit server outcome for the affected Survivor | The catalog connects trap-part Touched events and slows a Survivor directly, but does not emit a dedicated trap-trigger outcome event. |
| Echo Howl | Controller feedback; `RS.HF.Warden.EchoHowl.SurvivorDirectionalTell` only when the actual ability contract exposes it | Controller hints remain private; a Survivor tell must be bounded, directional and paired with visual/caption support | Manifest requires a directional audio/visual telegraph; current source classifies Echo Howl as Intel-only and returns hints to the controller. Design and source behavior are not reconciled. |
| Shadow Step | `RS.HF.Warden.ShadowStep.Entry/Exit` | Private controller response plus only the approved, non-location-revealing Survivor tell | Current effect changes character-part transparency; the general hazard snapshot intentionally omits source identity. |

**Region ambience:** establish separate low-density beds for forest edge, deep woodland, facility exterior/interior, underground facility, shelter clearings and extraction corridor. Transitions use authored region membership and cancellation-safe crossfades. Do not infer region identity from object names or play one loop per leaf part.

**Fairness:** Warden audio must not disclose exact Survivor positions to the Warden beyond the approved sensory ability, and must not imply omniscience. Scent Trace/Echo Howl remain coarse and temporary. Do not make stereo headphones mandatory.

### 5.2 Rookery Fairgrounds — Bellman

**MapId:** RookeryFairgrounds  
**Regions:** RF_MAIN_GATE, RF_MIDWAY, RF_MIRROR_PAVILION, RF_CAROUSEL_GRANDSTAND, RF_SERVICE_YARD, RF_MAINTENANCE_TUNNEL, RF_FIRST_AID_PAVILION, RF_PERIMETER_GATE.

**Required objective completion keys:**
- `RS.RF.Objective.FindMaintenanceAccess.Completed` — RF_FIND_MAINTENANCE_ACCESS
- `RS.RF.Objective.RestoreFairPower.Completed` — RF_RESTORE_FAIR_POWER
- `RS.RF.Objective.ReleasePerimeterGate.Completed` — RF_RELEASE_PERIMETER_GATE
- `RS.RF.Objective.ActivateRescueSignal.Completed` — RF_ACTIVATE_RESCUE_SIGNAL
- `RS.RF.Extraction.Readiness` — RF_EXTRACTION_READY

**Threat cue plan:**

| Ability | Proposed event keys | Design contract | Current gap |
|---|---|---|---|
| Tolling Bell | `RS.RF.Bellman.Toll.Warning/Pulse/End` | A distinct toll, visible source activation and bounded sector signal; never exact persistent tracking | Source catalog has BELLMAN_FALSE_CALL and BELLMAN_RESONANCE_PULSE but no proven map AbilityId binding. |
| Mirror Lure | `RS.RF.Bellman.MirrorLure.Playback/Expiry` | A learnable real-vs-lure distinction through at least two channels; never fake trusted objective or system UI | No explicit MirrorLure effect definition/binding was found. |
| Ride Reversal | `RS.RF.Bellman.RideReversal.Warning/Active/Restore` | Mechanical clank, indicator sequence and one affected route marker; preserve alternate route | No corresponding effect definition was found in MonsterEffectCatalog. |
| Showtime | `RS.RF.Bellman.Showtime.Windup/Lane/Recovery` | Visible stance/spotlight/lane, committed motion and readable miss recovery | No corresponding effect definition was found in MonsterEffectCatalog. |

**Legacy audio warning:** MonsterEffectCatalog currently calls legacy `Sound:Play()` for FalseCallSound and descendant Sound instances under ResonanceNodes. This bypasses the proposed central AudioPlayer registry/mixer and has no documented asset-permission, audience, caption, cooldown or accessibility adapter. Codex must inventory and migrate or wrap these exact call sites; do not duplicate the playback with a second AudioDirector cue.

**Fairness:** false cues may create uncertainty but cannot imitate objective completion, trusted notifications or a real Survivor identity in a way that cannot be verified. Never use random pitch as the sole authenticity signal. Captions and visual equivalents must preserve the approved information without labelling an untrusted lure as an authoritative objective event.

### 5.3 Ashglass Foundry — Breaker

**MapId:** AshglassFoundry  
**Regions:** AF_RECEIVING_YARD, AF_FURNACE_HALL, AF_CASTING_FLOOR, AF_PUMP_COOLING_PLANT, AF_MAINTENANCE_TUNNEL, AF_CONTROL_LOFT, AF_SHIPPING_BAY, AF_BREAK_ROOM_SHELTER.

**Required objective completion keys:**
- `RS.AF.Objective.LocateControlStation.Completed` — AF_LOCATE_CONTROL_STATION
- `RS.AF.Objective.StabilizeFurnace.Completed` — AF_STABILIZE_FURNACE
- `RS.AF.Objective.ClearShippingRoute.Completed` — AF_CLEAR_SHIPPING_ROUTE
- `RS.AF.Objective.ReleaseShippingGate.Completed` — AF_RELEASE_SHIPPING_GATE
- `RS.AF.Extraction.Readiness` — AF_EXTRACTION_READY

**Threat cue plan:**

| Ability | Proposed event keys | Design contract | Current gap |
|---|---|---|---|
| Grounding Blow | `RS.AF.Breaker.GroundingBlow.Windup/Impact/Recovery` | Foot plant, raised-arm load, bounded danger-area cue, impact only on confirmed effect | Current MonsterEffectCatalog does not contain Grounding Blow. |
| Ripper Charge | `RS.AF.Breaker.RipperCharge.Load/Lane/Commit/Recovery` | Shoulder set, audible rev and marked lane; committed movement and recoverable miss | Current MonsterEffectCatalog does not contain Ripper Charge. |
| Forge Lock | `RS.AF.Breaker.ForgeLock.Warning/Locked/Released` | Mechanical sequence and one route segment; alternate path remains viable | Current MonsterEffectCatalog has generic barrier-breaking effects, not a mapped Forge Lock state. |
| Tempered Hide | `RS.AF.Breaker.TemperedHide.Start/End` | Visible defense-state cue; no false claim of invulnerability | No matching effect definition was found. |

**Current source behavior:** MonsterEffectCatalog includes BREAKER_BREACH_CHARGE and BREAKER_SHATTER_GRIP that alter collision/touch/transparency on authored BreakableObstacles and ReinforcedBarriers. These can be physical world effects, but they are not automatically equivalent to Grounding Blow, Ripper Charge, Forge Lock or Tempered Hide.

**Ambient machinery:** steam, hot-floor and machinery cues are environment-owned and must not be confused with Breaker ability telegraphs. A sound indicating a lethal Breaker attack must correspond to a real server state and retain an equivalent danger boundary.

### 5.4 The Forgotten Valley — Tempest

**MapId:** ForgottenValley  
**Regions:** FV_RESIDENTIAL_DISTRICT, FV_CIVIC_EMERGENCY_DISTRICT, FV_UTILITY_DISTRICT, FV_FLOOD_CORRIDOR, FV_MOUNTAIN_EVAC_ROUTE, FV_HIGH_GROUND_SHELTER_ZONES, FV_UNDERGROUND_SHELTER.

**Required objective completion keys:**
- `RS.FV.Objective.RestorePower.Completed` — FV_RESTORE_POWER
- `RS.FV.Objective.RestoreComms.Completed` — FV_RESTORE_COMMS
- `RS.FV.Objective.ClearEvacRoute.Completed` — FV_CLEAR_EVAC_ROUTE
- `RS.FV.Objective.StageEvacuation.Completed` — FV_STAGE_EVACUATION
- `RS.FV.Extraction.Readiness` — FV_FINAL_EVAC

**Threat cue plan:**

| Ability | Proposed event keys | Required state meaning | Current source effect |
|---|---|---|---|
| Pressure Front | `RS.FV.Tempest.PressureFront.Forecast/Warning/Active/Recovery` | Wind direction and bounded affected region; never global unstoppable pressure | TEMPEST_PRESSURE_FRONT enables emitters in WindEffects. |
| Flash Flood | `RS.FV.Tempest.Flood.Warning/Rising/Peak/Draining/Recovered` | Warning before passability changes; active cue follows actual authoritative flood surface/collision state | TEMPEST_FLASH_FLOOD moves FloodSurface and changes collision/touch/query; warning only enables HazardWarnings emitters. |
| Grid Blackout | `RS.FV.Tempest.Blackout.Warning/Active/Restored` | Transformer warning precedes power change; essential HUD/navigation must stay legible | TEMPEST_GRID_BLACKOUT toggles PowerLights; no audio asset is wired by the effect catalog. |
| Structural Shock | `RS.FV.Tempest.StructuralStress.Warning/Active/Recovered` | Creak/dust/marked zone; do not imply collapse if geometry does not collapse | TEMPEST_STRUCTURAL_SHOCK enables StructuralWarnings emitters; no structural damage behavior is present in this effect catalog. |

**Audio behavior:** weather beds belong to region/phase state, not each emitter. Forecast, warning, active and recovery are distinct states. Flood audio must track the actual flood surface movement and must not claim a route is flooded before collision/passability changes. Blackout must not mute UI warnings. Structural audio should communicate stress/avoidance, not an unimplemented collapse.

### 5.5 Cinderline Ridge — Wildfire

**MapId:** CinderlineRidge  
**Regions:** CR_RANGER_STATION, CR_WATER_TANK_CREEK, CR_NORTH_FIREBREAK, CR_QUARRY, CR_RIDGE_ROAD, CR_LOOKOUT, CR_CAMPGROUND_SHELTER, CR_EVAC_STAGING.

**Required objective completion keys:**
- `RS.CR.Objective.RestoreWaterPump.Completed` — CR_RESTORE_WATER_PUMP
- `RS.CR.Objective.EstablishFirebreak.Completed` — CR_ESTABLISH_FIREBREAK
- `RS.CR.Objective.ClearRidgeRoute.Completed` — CR_CLEAR_RIDGE_ROUTE
- `RS.CR.Objective.SignalEvacuation.Completed` — CR_SIGNAL_EVACUATION
- `RS.CR.Extraction.Readiness` — CR_EXTRACTION_READY

**Threat cue plan:**

| Ability | Proposed event keys | Required state meaning | Current gap |
|---|---|---|---|
| Wind Shift | `RS.CR.Wildfire.WindShift.Forecast/Active/Settled` | Communicate new direction before effect materially changes fire/smoke route | WILDFIRE_WIND_SHIFT enables WindEffects; manifest ID is CR_WIND_SHIFT. |
| Spot Fire | `RS.CR.Wildfire.SpotFire.Warning/Ignition/Spread/Contained` | Warning patch, active ignition, chain spread and suppression/containment are distinct | Source uses WILDFIRE_SPOT_IGNITION; manifest uses CR_SPOT_FIRE. |
| Smoke Surge | `RS.CR.Wildfire.Smoke.Warning/Front/Active/Clear` | Directional, bounded smoke; preserve route/objective navigation | Source uses WILDFIRE_SMOKE_WALL; manifest uses CR_SMOKE_SURGE. |
| Falling Timber | `RS.CR.Wildfire.FallingTimber.Crack/Fall/Impact/Settled` | Projected fall direction and confirmed fall outcome | No WILDFIRE_FALLING_TIMBER effect exists in the inspected DisasterEffectCatalog. WILDFIRE_EMBERFALL is not a proven substitute. |

**Spread-specific finding:** WildfireSpreadService listens to MapHazardService Applied events for active WILDFIRE SpotIgnition and schedules deterministic neighbor spread using ConnectedRegions, FuelLoad, SpreadDelaySeconds and FirebreakActive. The generated neighbor ignition uses the same WILDFIRE_SPOT_IGNITION definition as a controller-originated spot fire. The event envelope currently lacks an explicit CauseType, OriginEffectId and SpreadGeneration. An audio bridge therefore cannot reliably distinguish an intentional controller ignition from propagation by inspecting the safe event fields alone.

**Required source contract:** add server-authored CauseType (for example ControllerIgnition or SpreadPropagation), OriginEffectId and a bounded SpreadGeneration, then use separate sound priorities/concurrency groups. Do not play a full attack stinger for every neighboring propagation event. A firebreak visual attribute by itself is not the success cue; play the objective/buildable success cue only after its authoritative domain commit.

## 6. Shared objective, extraction and ambience contract

- Objective event keys are per stable ObjectiveId. Progress milestone tracking is per objective, never one global milestone counter.
- An objective's Completed cue plays once after ObjectiveService reports Completed. Unlocked is a separate, quieter HUD/world affordance. Failed is not a completion cue.
- Extraction readiness means the marker became usable; it is not an individual player escape. Individual escape and team terminal result have separate authoritative owners.
- Region ambience transitions use a server-pinned MapId/MapVersion and authored RegionId. The client can crossfade locally but cannot create or move hazard truth.
- Streaming out a region source, respawn, match end, map unload, new RegionRevision or effect clear must cancel the old region loop and disconnect listeners.
- Optional objective cues must never suggest optional content is required for escape.
- Audio and captions must not reveal a hidden Survivor location or private contribution data to unauthorized recipients.
- Critical event captions should describe semantic gameplay states (for example, “Flood warning — low corridor”) without leaking protected target details.

## 7. Cross-map implementation and QA gates

Before writing the production AudioDirector adapters:

1. Reconcile current game `main` with `implementation/five-map-runtime-registration`; identify the exact commit and approved merge path. Do not start against the two-map main baseline and assume feature modules exist.
2. Complete all MapCatalog version bundles and approve all five YAML manifests. Keep MapLoader fail-closed until runtime readiness is truthful.
3. Author all five templates with required stable RegionIds, HazardZones, ObjectiveDefinitions, ObjectivePoints, ExtractionPoints and ThreatAbilityDefinitions.
4. Publish a versioned AbilityId-to-EffectDefinitionId crosswalk and validate every row at initialization. Unknown/missing mappings fail readiness.
5. Add monotonic hazard and objective event revisions, EventIds and transition reason/cause fields before client audio delivery.
6. Add a sanitized, recipient-aware audio bridge. Do not broadcast raw BindableEvent snapshots or contributor/target/source identities.
7. Replace direct legacy Sound playback in MonsterEffectCatalog with the central registry, or isolate it behind a documented temporary adapter with explicit ownership and cleanup.
8. Add explicit server event for Root Snare contact and any other direct effect callback that changes player state without emitting a domain outcome.
9. Add Wildfire propagation cause metadata and sound concurrency policy.
10. Run one map at a time through two-client Studio validation and actual listening tests. No asset IDs, final mix, warning seconds or attenuation numbers are invented by this contract.

### Acceptance tests

- Main branch map loader and the feature branch's loader are reported separately in the build evidence.
- MapCatalog returns NotRuntimeReady until every version and template dependency is valid; a registry-only map is not shown as playable.
- All authored AbilityIds resolve to exactly one valid EffectDefinitionId and one map region set; no duplicate aliases or unknown effects.
- Warning → Active → Cleared transitions produce one correct cue sequence; WarningElapsed is not played as a cancellation.
- Duplicate Applied/Cleared messages are deduplicated by EventId/Revision.
- Stale MapVersion/RegionRevision/ObjectiveRevision messages cannot restart ambience or replay critical cues.
- Objective progress, completion, unlock, failure, extraction readiness and individual escape each use their own authoritative outcomes.
- Warden Intel results remain private; Echo Howl's approved directional tell has a tested disclosure policy.
- Bellman lures are verifiable and cannot imitate trusted system/objective feedback.
- Breaker wind-up, danger area, impact and recovery stay visually/audio-aligned.
- Tempest flood audio matches actual collision/passability; blackout keeps warning UI; structural cue never implies absent geometry changes.
- Wildfire controller ignition and spread propagation use distinct priorities; firebreak containment stops obsolete loops; one complete escape route remains navigable.
- All maps pass muted, captioned, mono, low-volume, low-effects, mobile and gamepad comprehension tests.
- Match destroy/region stream-out/respawn/early clear releases emitters, wires, players, connections and loops.

## 8. Research references

### Internal source and design
- [Game default MapLoader on main](https://github.com/enginejank-arch/Afterlife/blob/main/src/server/Services/MapLoader.lua)
- [Five-map feature branch MapCatalog](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/MapCatalog.lua)
- [Feature branch MonsterControllerService](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/MonsterControllerService.lua)
- [Feature branch MonsterEffectCatalog](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/MonsterEffectCatalog.lua)
- [Feature branch DisasterControllerService](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/DisasterControllerService.lua)
- [Feature branch DisasterEffectCatalog](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/DisasterEffectCatalog.lua)
- [Feature branch MapHazardService](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/MapHazardService.lua)
- [Feature branch ObjectiveService](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/ObjectiveService.lua)
- [[../Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[../Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Registration Implementation Log]]
- [[Audio Gameplay Event Contracts and Authority Matrix]]

### Roblox Creator Hub
- [Audio overview](https://create.roblox.com/docs/audio)
- [Audio objects and 3D wiring](https://create.roblox.com/docs/audio/objects)
- [AudioPlayer API](https://create.roblox.com/docs/reference/engine/classes/AudioPlayer)
- [AudioEmitter API](https://create.roblox.com/docs/reference/engine/classes/AudioEmitter)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [RemoteEvent API](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent)

Creator Hub confirms that AudioPlayer is the modular playback source, AudioEmitter/AudioListener establish the 3D path through Wires, and server-to-client playback methods replicate. It also states that IsReady is not replicated and may change under memory pressure; Ended does not fire for looping playback or early Stop. The audio bridge must therefore handle per-client readiness locally and own its cleanup independently of Ended.

**Final boundary:** The five ledgers are authoring and implementation requirements. They do not establish that any map is loaded, any cue is recorded/imported, any asset permission is configured, any audio adapter exists, or any match passes Studio QA.


## 12. Newer Threat orchestration and manifest stack reconciliation — follow-up audit

A newer draft implementation stack was inspected after the previous legacy effect catalog comparison. See:
- [[Threat Runtime Audio Integration and Ability Profile Audit]]
- [[PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]

PR #40 (branch `codex/rs-threat-service`) provides a new 21-entry ThreatAbilityCatalog and a server-authoritative ThreatService. This is a different implementation path from the older PR #14 MonsterControllerService/DisasterControllerService + MonsterEffectCatalog/DisasterEffectCatalog path summarized earlier. PR #40 remains open/draft/unmerged and depends on PR #37 CombatService, itself on PR #36 SurvivorStateService and PR #35 manifest-compiler integration. Its branch is 27 commits ahead of PR #37 base, 0 behind; it is divergent from PR #21 manifest authoring branch.

Important replacement/qualification:
- The PR #40 catalog matches the 21 map AbilityIds directly. The old source-level EFFECT_* names in PR #14 are not a valid mapping for the new catalog and must not be mixed into it.
- PR #40's EffectDefinitionId is currently a generated placeholder (EFFECT_ + AbilityId), not evidence of a concrete runtime effect.
- Every one of the 21 AudioProfileIds is TBD. All ability definitions are DesignOnly/NumericTuningApproved=false.
- ThreatService requires an injected AbilityRuntime with six methods; that concrete runtime is not part of PR #40's changes. It does not itself publish a client audio event stream.
- The state EffectCommitted is set before the CommitEffect call resolves. It means commit started / outcome may be uncertain, not that the effect succeeded. Only a confirmed CommitEffect outcome or explicit owning-domain event can trigger a committed impact/success cue.
- ThreatService snapshots do not yet provide a per-request transition EventId/RequestRevision, and the service has no event publisher. Add this before client audio integration.
- The catalog hardcodes ActivationPhaseAllowlist to Active only; this must be reconciled against the approved phase policy.
- EffectRoute=Shelter on FV_STRUCTURAL_SHOCK and CR_FALLING_TIMBER needs an explicit owner decision; do not assume ShelterService owns environmental structural/falling-timber effects.
- PR #21 and PR #40 branches are divergent. Reconcile manifest schema/catalog/source ownership before wiring audio.

The PR #21 manifest branch also contains ObjectivePoint records with incorrect repeated ObjectiveIds and regionIds in Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge. See the defect audit before any objective audio mapping or Studio adapter work. Wrong point mappings can award progress to the wrong objective and select the wrong sound/caption. Compiler validation must fail closed on a mismatch.
