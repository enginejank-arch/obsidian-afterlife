# Deep Research — Five-Map Ability Effect Coverage and Controller Experience Audit

**Date:** 2026-12-27  
**Status:** Static cross-branch source audit. No Luau, Studio, multiplayer or device tests executed. No game source changed in this pass.  
**Source branch inspected:** `enginejank-arch/Afterlife` / `implementation/five-map-runtime-registration`  
**Manifest authority:** Five map YAML manifests and SharedCatalog on the Afterlife vault research branch.  
**Related:** [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]], [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]], [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]].

## 1. Executive result

The runtime-registration branch has the correct high-level distinction between three embodied Threat maps and two environmental-controller maps. It also contains server-side controller services and per-map effect catalog modules. However, the five YAML manifests' 21 ability IDs are not yet backed by a complete explicit ID-to-action/effect crosswalk, and the greybox generator emits ability IDs without the definition fields required by the controller services.

A second gap exists for environmental-controller presentation: MapLoader deliberately does not place an EnvironmentController player's character at ControllerAnchor; DisasterControllerService validates and stores the anchor but does not otherwise use it in the inspected implementation; the only client module is a fixed HUD panel that does not consume the anchor. The map-template contract itself says a controller staging/presentation policy remains outstanding. This is an incomplete player-experience contract, not proof that a specific incorrect teleport happens.

A third issue exists at objective interaction security: ObjectiveInteractionAdapter performs useful server-side checks, but it does not check the server-side ProximityPrompt.Enabled property before processing the event. Roblox explicitly documents that an exploiter can trigger a ProximityPrompt even when Enabled=false and recommends checking server-side enabled state, player state, rate limits and anchored/network-owned target parts.

## 2. Static source evidence

### Runtime-registration branch inspected

| File | Blob SHA | Relevant contract |
|---|---|---|
| `src/server/Services/MonsterControllerService.lua` | `16fef4ed9585e18406e6370251655aa31b3069c8` | AbilityId, EffectDefinitionId, cooldown, warning, active duration, phases, regions, Warden movement constraints, and an intel-action allowlist |
| `src/server/Services/MonsterEffectCatalog.lua` | `43c748c77e0a5e01c320021f7df5ff8b408d3b11` | Seven map-specific effect definition keys |
| `src/server/Services/DisasterControllerService.lua` | `754c03503c33932f95683046c1b28ad78031ba8f` | EffectDefinitionId, cooldown, warning, active duration, allowed phases and regions; verifies environmental mode and ControllerAnchor |
| `src/server/Services/DisasterEffectCatalog.lua` | `344bfab4e5335cc1b6dda9614c07c2cabca0bcf` | Eight map-specific effect definition keys |
| `src/server/Services/MapLoader.lua` | `7cdc7b7283240f4085407ad1cf3dbd182c26e414` | Controller mode and spawn exclusivity; only compares template MapVersion |
| `src/server/Services/RoleService.lua` | `6a5b0505768188dbe49d2d51ebef0ccd86bf064c` | Assigns ThreatRole and ControllerMode to Threat player attributes |
| `src/match/client/ThreatController.client.lua` | `0f91150e936e9e499ad849df33cded2d5cdf1d6e` | Builds a fixed ability/region command panel from server catalog snapshots |
| `studio/BuildFiveMapGreyboxes.lua` | `7ac30044dbfdca6cbff5bc2b4a3032c7683ed39b` | Emits prototype AbilityId records only; numeric/effect data deliberately omitted |

These are file snapshots from the named branch, not merged-main evidence.

## 3. Ability inventory and effect-handler coverage

The five current manifests define 21 map-prefixed AbilityIds. The runtime effect catalogs expose 15 effect keys (7 monster + 8 disaster), while MonsterControllerService additionally recognizes 2 Warden intel action IDs. The identifiers are not interchangeable: the services require a concrete definition record and exact EffectDefinitionId for each effect-backed ability.

### 3.1 Map-by-map crosswalk

| Map | Manifest AbilityId | Current code evidence | Status |
|---|---|---|---|
| Hollow Forest | HF_SCENT_TRACE | MonsterControllerService recognizes WARDEN_SCENT_TRACE as intel | Alias required; no explicit mapping record |
| Hollow Forest | HF_POUNCE | WARDEN_POUNCE effect key exists | Candidate semantic match; explicit AbilityId binding missing |
| Hollow Forest | HF_ROOT_SNARE | WARDEN_ROOT_SNARE effect key exists | Candidate semantic match; explicit AbilityId binding missing |
| Hollow Forest | HF_ECHO_HOWL | MonsterControllerService recognizes WARDEN_ECHO_HOWL as intel | Alias required; no explicit mapping record |
| Hollow Forest | HF_SHADOW_STEP | WARDEN_SHADOW_STEP effect key exists | Candidate semantic match; explicit AbilityId binding missing |
| Rookery Fairgrounds | RF_TOLLING_BELL | BELLMAN_RESONANCE_PULSE effect key exists | Candidate semantic match only; approval/mapping absent |
| Rookery Fairgrounds | RF_MIRROR_LURE | BELLMAN_FALSE_CALL effect key exists | Candidate semantic match only; approval/mapping absent |
| Rookery Fairgrounds | RF_RIDE_REVERSAL | No correspondingly named effect key | Unresolved; no exact implementation key |
| Rookery Fairgrounds | RF_SHOWTIME | No correspondingly named effect key | Unresolved; no exact implementation key |
| Ashglass Foundry | AF_GROUNDING_BLOW | BREAKER_BREACH_CHARGE and BREAKER_SHATTER_GRIP exist | No approved one-to-one semantic binding |
| Ashglass Foundry | AF_RIPPER_CHARGE | BREAKER_BREACH_CHARGE and BREAKER_SHATTER_GRIP exist | No approved one-to-one semantic binding |
| Ashglass Foundry | AF_FORGE_LOCK | BREAKER_BREACH_CHARGE and BREAKER_SHATTER_GRIP exist | No approved one-to-one semantic binding |
| Ashglass Foundry | AF_TEMPERED_HIDE | BREAKER_BREACH_CHARGE and BREAKER_SHATTER_GRIP exist | No approved one-to-one semantic binding |
| Forgotten Valley | FV_PRESSURE_FRONT | TEMPEST_PRESSURE_FRONT exists | Candidate semantic match; explicit AbilityId binding missing |
| Forgotten Valley | FV_FLASH_FLOOD | TEMPEST_FLASH_FLOOD exists | Candidate semantic match; explicit AbilityId binding missing |
| Forgotten Valley | FV_GRID_BLACKOUT | TEMPEST_GRID_BLACKOUT exists | Candidate semantic match; explicit AbilityId binding missing |
| Forgotten Valley | FV_STRUCTURAL_SHOCK | TEMPEST_STRUCTURAL_SHOCK exists | Candidate semantic match; explicit AbilityId binding missing |
| Cinderline Ridge | CR_WIND_SHIFT | WILDFIRE_WIND_SHIFT exists | Candidate semantic match; explicit AbilityId binding missing |
| Cinderline Ridge | CR_SPOT_FIRE | WILDFIRE_SPOT_IGNITION exists | Candidate semantic match; explicit AbilityId binding missing |
| Cinderline Ridge | CR_SMOKE_SURGE | WILDFIRE_SMOKE_WALL exists | Candidate semantic match only; explicit binding absent |
| Cinderline Ridge | CR_FALLING_TIMBER | WILDFIRE_EMBERFALL exists, but is a different hazard concept | Do not map by similarity; falling-timber effect remains unresolved |

**Important:** The crosswalk above is not an owner-approved mapping table. Candidate matches only describe similarly intended names/concepts; Codex must not commit them as final without a deliberate ability catalog decision. In particular, a Bellman resonance effect is not automatically a bell strike, a Breaker barrier effect is not automatically a physical attack, and emberfall is not falling timber.

### 3.2 Current definition record requirements

MonsterControllerService requires:
- AbilityId;
- EffectDefinitionId except for the two exact Warden intel IDs;
- finite positive CooldownSeconds;
- finite non-negative WarningSeconds;
- finite positive ActiveSeconds;
- non-empty AllowedPhases;
- non-empty AllowedRegionIds;
- for WARDEN_POUNCE and WARDEN_ROOT_SNARE, finite positive TargetWalkSpeed.

DisasterControllerService requires:
- AbilityId;
- EffectDefinitionId resolvable in DisasterEffectCatalog for this MapId;
- finite positive cooldown;
- finite non-negative warning;
- finite positive active duration;
- non-empty allowed phase and region sets.

Both services reject missing or invalid definitions during match initialization. They do not derive an effect mapping from AbilityId prefixes.

### 3.3 Current greybox generator behavior

The inspected generator creates a Configuration for each map ability with only:
- AbilityId;
- PrototypeOnly=true;
- AuthoringStatus=NeedsApprovedEffectAndNumericTuning.

It does not create EffectDefinitionId, cooldown, warning, active duration, phases, allowed regions or Warden TargetWalkSpeed. The validator correctly blocks these incomplete definitions. This is expected for prototypes, but it means no generated greybox is a runnable controller configuration.

## 4. ControllerAnchor is currently a validated placeholder, not a completed controller experience

### What the mode-aware code does

- MapCatalog assigns EnvironmentController for Tempest and Wildfire.
- MapLoader requires ControllerAnchor and forbids ThreatSpawn for these maps.
- MapLoader stores ControllerAnchor in the server-only map context and removes it from the replicated Workspace clone.
- RoleService places ControllerMode on the assigned Threat player's attributes.
- DisasterControllerService requires a valid ControllerAnchor BasePart and stores it in its match context.
- ThreatController.client.lua sees EnvironmentController and renders a fixed-screen Disaster Control panel with ability and region selection.

### What the inspected code does not do

- MapLoader.SpawnPlayers requires one Threat player for every mode, but only teleports that player when mode is EmbodiedHunter. For EnvironmentController it deliberately skips physical placement.
- The DisasterControllerService references ControllerAnchor at initialization and stores it in context; the inspected file contains no later operational use of that anchor.
- ThreatController.client.lua does not read ControllerAnchor or establish a controller camera, staging point, spectating mode, avatar visibility policy or world-presence representation.
- The runtime-registration branch contains one match client controller module, ThreatController.client.lua; no separate environment-controller camera/staging module is in its current client folder.

The template contract explicitly says a separate controller presentation/staging policy remains to be authored. Therefore the mode-aware loader is better than the greybox-authoring loader, but the environmental-controller player experience is still incomplete.

### Required owner/design decision

Choose and document one intentional product behavior before implementing:
- **Remote strategy console:** the environmental controller remains outside the active map and operates through the command HUD; define where their avatar is, what camera they see, how spatial awareness works and whether the anchor is only a server-side world-origin/reference.
- **Map overview operator:** the player receives a dedicated camera/overview view anchored to an approved observation position; define camera bounds, map visibility, streaming and anti-wallhack policy, accessible controls and transition to/from results.
- **In-world command station:** the controller is placed at an authored operator station; define physical avatar vulnerability/interaction restrictions, camera, movement lock, visibility to Survivors and anti-camping rules.

These are options for an owner decision, not an implicit recommendation. Do not use an invisible/unattackable humanoid as a fallback for Tempest or Wildfire.

Until selected, ControllerAnchor should remain a server-side marker used only for validation, and the missing player presentation should remain a release blocker.

## 5. ProximityPrompt security cross-check

### Positive controls already present

The runtime ObjectiveInteractionAdapter:
- checks match identity and an allowed gameplay phase;
- requires Survivor role;
- requires a living Humanoid and HumanoidRootPart;
- checks server-observed distance against the prompt's server MaxActivationDistance;
- performs a server raycast for line of sight;
- enforces per-player/objective cooldown after successful progress;
- calls ObjectiveService rather than trusting a client-provided progress amount.

This is significantly stronger than trusting the prompt alone.

### Remaining gap: server Enabled state

The current callback does not check `prompt.Enabled` on the server before progressing. Roblox's current security guidance states that an exploiter can fire ProximityPrompt events even when `Enabled=false` on the server, and explicitly recommends checking the enabled state server-side. If the game uses prompt.Enabled to gate a mechanic that is not already fully represented by the objective graph and match phase, a client may bypass that presentation/state gate.

**Correction:** inside the server callback, require the same prompt instance to remain parented to the expected marker/map and require `prompt.Enabled == true` on the server before doing expensive checks or calling ObjectiveService. If the objective is intentionally always-enabled, document that; do not use Enabled as the sole security authority.

### Rate limiting and world-instance protection

Roblox also recommends explicit server rate limits and anchoring or server ownership for critical prompt parents. The current adapter only advances its cooldown after a successful objective update; invalid/failed prompt attempts can still perform the callback's validation work repeatedly. Use a separate small server-side attempt limiter before expensive raycasts, with its thresholds injected/configured rather than guessed inside the adapter.

Production template validation should require objective/extraction interaction BaseParts to be anchored (preferred for fixed map markers) or explicitly server-owned with equivalent movement validation. The final Studio template validator should check this, not only ProximityPrompt presence.

Keep the current server distance/LOS checks; do not replace them with client MaxActivationDistance/RequiresLineOfSight settings.

## 6. Required Codex changes and validation matrix

### Ability catalog
1. Create one versioned map ability catalog that explicitly declares AbilityId, action kind, EffectDefinitionId (if effect-backed), map, controller mode, phases, allowed regions, cooldown, warning, active duration, recovery/expiry, cost/budget, target policy, counterplay and accessible telegraph alternatives.
2. Add exact approved aliases for Warden intel actions. Do not rename map-facing AbilityIds to make them match implementation symbols.
3. Add missing semantic effects or remove/replace an ability concept only through an approved design decision. In particular resolve Rookery Ride Reversal/Showtime, Breaker ability coverage and Wildfire Falling Timber.
4. Compile all ability definitions from this catalog into ThreatAbilityDefinitions. Validator must check exactly one mapping per AbilityId and resolve every EffectDefinitionId against the corresponding map's code catalog.
5. Ensure generated config includes all service-required fields. Missing field must stop controller initialization before match admission.

### Environment controller presentation
- [ ] Owner approves Remote Strategy Console, Map Overview Operator, or In-World Command Station behavior.
- [ ] Define ControllerAnchor semantics in the chosen behavior.
- [ ] Define player spawn/character/camera/visibility/interaction rules.
- [ ] Define what Survivor can and cannot observe about the environmental controller.
- [ ] Define touch/gamepad/keyboard support, camera controls, map navigation and accessibility.
- [ ] Add map-load, role attribute, spawn, rejoin, results and cleanup behavior.
- [ ] Prove no physical monster rig or ThreatSpawn exists/appears for Tempest/Wildfire.

### Prompt interaction security
- [ ] Add server-side `prompt.Enabled` validation or document the interaction as always-enabled and independently gated by domain state.
- [ ] Verify prompt remains under the same server map/marker instance.
- [ ] Enforce configurable server attempt-rate limit before raycasting.
- [ ] Keep post-success action cooldown separate from attempt throttling.
- [ ] Validate marker anchoring/network ownership in template compiler/validator.
- [ ] Test disabled prompt, client-modified distance/LOS/hold duration, remote prompt trigger, moved/unanchored target, occluded target, dead player, wrong role, wrong phase, duplicate operation and high-frequency spam.

### Ability/experience acceptance
| Scenario | Expected result |
|---|---|
| Ability ID missing from compiled catalog | Compile fails; controller service never starts |
| EffectDefinitionId does not exist for current MapId | Compile and initialization fail with stable diagnostic |
| Intel action uses wrong ID alias | Compile fails; no silent effect fallback |
| Ability target region not in active map version | Compile and service initialization fail |
| Runtime ability definition lacks cooldown/warning/active/phase/region | Controller service initialization fails before admission |
| Environmental map includes ThreatSpawn | MapLoader rejects |
| Environmental map lacks ControllerAnchor | MapLoader rejects |
| EnvironmentController player start | Uses owner-approved staging/presentation policy; no physical monster teleport |
| Anchor marker is unanchored or not server-owned | Template validation blocks |
| ProximityPrompt server Disabled | Interaction rejected even if client fires Triggered |
| Prompt target moved by client network ownership | Impossible for anchored target; otherwise server ownership/position validation rejects |
| Disabled prompt, wrong role, dead player, wrong phase or occluded marker | No objective progress |
| Client changes local prompt distance/LOS/hold time | Server distance/LOS/time rules remain authoritative |

## 7. Platform/security references

- [Roblox — Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary): ProximityPrompt may be triggered when server-disabled; client can alter local prompt Enabled/distance/LOS/hold duration; server should independently check enabled state, player state and rate limits; only Triggered has a built-in server distance check; unanchored prompt parents can be moved by client network ownership.
- [Roblox — Proximity prompts](https://create.roblox.com/docs/ui/proximity-prompts): prompt supports keyboard/gamepad/touch interactions; it is a presentation and input surface, not server-authoritative gameplay state.
- [Roblox — Server authority model](https://create.roblox.com/docs/projects/server-authority): server is the source of truth; clients report input, server validates authoritative gameplay state.

## 8. Evidence boundary

Verified through current branch file reads:
- 21 map AbilityIds across the five current YAML manifests.
- 7 monster effect catalog keys, 8 disaster effect catalog keys, and 2 separately recognized Warden intel action aliases.
- Controller service attribute requirements.
- Greybox generator emits only AbilityId + prototype status fields.
- EnvironmentController spawn is intentionally skipped in MapLoader.SpawnPlayers.
- ControllerAnchor is checked/stored by MapLoader/DisasterControllerService but not consumed by any further code in those modules.
- ThreatController client panel is fixed-screen and does not reference ControllerAnchor.
- ObjectiveInteractionAdapter validates role/living character/match phase/distance/LOS but does not check server prompt.Enabled in the callback.

Not verified:
- actual Studio execution, Luau compilation, ability behavior, HUD usability, controller camera/staging, ProximityPrompt exploit behavior, physical marker anchoring in production templates, or playtest fairness.
- whether any ability mapping is already owner-approved outside the inspected manifests/source. No such approval is assumed by this report.

All five maps remain non-runtime-ready.


### Extraction prompt has the same enabled-state and marker-ownership gap

A separate read of `EscapeCoordinator.lua` confirms it connects `prompt.Triggered` and validates Survivor role, match phase, extraction readiness, alive character, server distance and line of sight, but does not check `marker.Prompt.Enabled` server-side in the callback. The template contract and validator also need to enforce anchored/server-owned ExtractionPoint BaseParts just as for ObjectivePoints.

Apply the prompt.Enabled check and marker-parent/active-map identity check to **both** ObjectiveInteractionAdapter and EscapeCoordinator. Keep extraction-specific idempotency and per-player escape state separate from objective progress. The existing EscapeCoordinator cooldown is not a substitute for server-side Enabled-state or marker-integrity validation.


## 9. Effect handler asset hierarchy — required map content

A deeper read of both effect catalogs confirms that most handlers require specific child instances under their target HazardZone. The current `BuildFiveMapGreyboxes.lua` creates each HazardZone with a RegionVolume only; it does not create the required effect target folders/nodes. The YAML manifests describe threat telegraphs/counterplay but do not yet enumerate this runtime asset hierarchy.

### 9.1 Shared warning assets

Every effect uses a staged warning phase. Both MonsterEffectCatalog.staged and DisasterEffectCatalog.stagedEffect read a descendant named `HazardWarnings` and require at least one eligible ParticleEmitter/BasePart target (MonsterEffects toggles BasePart state; DisasterEffects enables ParticleEmitter). The current helper implementations do not silently skip an empty folder; they raise a missing-node/no-target error.

Per-map HazardZones therefore need approved `HazardWarnings` contents appropriate to the relevant effect handler, not just a RegionVolume.

### 9.2 Active-effect assets

| Map / effect key | Required target under the relevant HazardZone | Runtime requirement |
|---|---|---|
| HollowForest — WARDEN_ROOT_SNARE | `RootSnareTraps` | At least one BasePart; handler connects Touched and applies its approved TargetWalkSpeed |
| HollowForest — WARDEN_POUNCE | No fixed target folder | Requires valid target UserIds and TargetWalkSpeed in the server envelope |
| HollowForest — WARDEN_SHADOW_STEP | No fixed map target folder | Requires SourceUserId resolving to the living Threat character |
| RookeryFairgrounds — BELLMAN_FALSE_CALL | `FalseCallSound` | Must be a Sound |
| RookeryFairgrounds — BELLMAN_RESONANCE_PULSE | `ResonanceNodes` | At least one ParticleEmitter or Sound descendant |
| AshglassFoundry — BREAKER_BREACH_CHARGE | `BreakableObstacles` | At least one BasePart descendant; handler snapshots/restores collision/transparency |
| AshglassFoundry — BREAKER_SHATTER_GRIP | `ReinforcedBarriers` | At least one BasePart descendant; handler snapshots/restores collision/transparency |
| ForgottenValley — TEMPEST_PRESSURE_FRONT | `WindEffects` | At least one ParticleEmitter descendant |
| ForgottenValley — TEMPEST_FLASH_FLOOD | `FloodSurface` | BasePart with positive numeric FloodRiseStuds and FloodRiseSeconds attributes |
| ForgottenValley — TEMPEST_GRID_BLACKOUT | `PowerLights` | At least one PointLight, SpotLight or SurfaceLight descendant |
| ForgottenValley — TEMPEST_STRUCTURAL_SHOCK | `StructuralWarnings` | At least one ParticleEmitter descendant |
| CinderlineRidge — WILDFIRE_WIND_SHIFT | `WindEffects` | At least one ParticleEmitter descendant |
| CinderlineRidge — WILDFIRE_SPOT_IGNITION | `FuelNodes` | At least one Fire, Smoke or ParticleEmitter descendant |
| CinderlineRidge — WILDFIRE_SMOKE_WALL | `SmokeEffects` | At least one ParticleEmitter descendant |
| CinderlineRidge — WILDFIRE_EMBERFALL | `EmberEffects` | At least one ParticleEmitter descendant |

The warning node requirement applies in addition to the listed active target. Handler implementation must be checked again when effect code changes; this table is the contract observed in the inspected source snapshot.

### 9.3 Current failure path

- MapLoader currently checks that HazardZones exists and contains children; it does not check effect-specific children.
- MapHazardService.Initialize checks the effect definition shape and region IDs; it does not preflight every handler's required descendant folders.
- MonsterControllerService/DisasterControllerService validate ability metadata and allowed regions; they do not validate effect-specific target hierarchies.
- At ability application time, the handler's `findRequired`/target collection throws if a required node is missing or empty. MapHazardService catches the failed Apply call and returns an effect-application failure.
- The greybox validator currently checks region/hazard folders and RegionVolume structure but not the effect-specific nodes.

**Consequence:** an environment can pass current structural admission/initialization checks while a selected ability fails only when the player activates it.

### 9.4 Required compiler and Studio contract

The versioned AbilityCatalog should declare an `EffectAssetContractId` for each effect-backed ability. That contract defines:
- exact HazardZone RegionId scope;
- required descendant name and class;
- minimum descendant count;
- required attributes and numeric bounds;
- whether target parts are anchored;
- whether descendants are server-only or replicated presentation;
- warning/active/clear state behavior;
- asset provenance and approval state.

The compiler must validate the mapping against a versioned effect-handler registry. The template validator must check real descendant objects and classes, not just folder names. The map generator can emit labeled placeholder geometry only in Prototype mode; it must not fabricate functional assets or numeric tuning. Production promotion requires approved assets and actual application/clear/recovery tests.

### 9.5 Cinderline Ridge has a second independent missing region schema

`WildfireSpreadService.Initialize` requires **every** child of the Cinderline Ridge HazardZones folder to include:
- FuelLoad (number, non-negative);
- SpreadDelaySeconds (number, positive);
- ConnectedRegions (non-empty list of existing region IDs).

The inspected greybox generator creates only RegionId and PrototypeOnly attributes for each HazardZone folder/volume. The five YAML manifests do not yet carry a complete per-region wildfire fuel/spread graph. The current named route graph is not a substitute: travel routes and fire-propagation adjacency are different networks.

A production WildfireRegionSet must define approved fuel values, spread delay, connected fire regions, suppression/firebreak semantics and safe-route constraints separately from ordinary traversal links. Do not reuse route edges as fire spread edges without explicit design approval.

### 9.6 Effect asset validation tests

- [ ] Missing HazardWarnings fails compilation/template validation, not first live ability use.
- [ ] Each effect has the required target object and at least one correctly typed child.
- [ ] FloodSurface has approved positive FloodRiseStuds/FloodRiseSeconds and restore behavior.
- [ ] Warden RootSnare trap markers are anchored/server-owned and each connection is cleaned on effect expiry/match destroy.
- [ ] Bellman FalseCallSound and ResonanceNodes exist and restore/stop correctly.
- [ ] Breaker target geometry restores exact pre-effect collision/transparency state.
- [ ] Tempest lights/flood/wind/structural effect objects exist and clear/restore correctly.
- [ ] Wildfire WindEffects/FuelNodes/SmokeEffects/EmberEffects all exist with appropriate child classes.
- [ ] Every Cinderline region has FuelLoad, SpreadDelaySeconds and ConnectedRegions; every neighbor resolves, and firebreak/fuel-consumed state prevents propagation.
- [ ] Warning -> Active -> Expired/Cleared cycle succeeds; injected effect failure leaves no partially changed geometry or enabled emitters.
- [ ] Every cleanup path restores snapshots and disconnects temporary Touched/event connections.

This section is based on static handler inspection only; no actual effect objects have been authored or tested in Studio.


## 10. Disaster effects: presentation state is not the full gameplay hazard contract

A direct operation-level cross-check of the inspected DisasterEffectCatalog, MapHazardService and WildfireSpreadService shows the current implementation effects:

| Threat / Ability effect | Current source mutation | Missing/unclear gameplay consequence |
|---|---|---|
| Tempest PressureFront | Enables WindEffects ParticleEmitters | No wind force, gust vector, Survivor movement/handling effect or route-pressure mutation in this handler |
| Tempest FlashFlood | Tweens FloodSurface upward and enables collision/touch/query | Physical surface can obstruct or alter traversal; no current/flow, buoyancy, drowning or Survivor condition behavior in this handler |
| Tempest GridBlackout | Disables PointLight/SpotLight/SurfaceLight descendants | Lighting change only; no power-state registry or downstream objective/device state is changed by this effect handler |
| Tempest StructuralShock | Enables StructuralWarnings ParticleEmitters | Warning visuals only; no structure damage, falling debris, shelter damage or route collapse in this handler |
| Wildfire WindShift | Enables WindEffects ParticleEmitters | Wind direction is not consumed by WildfireSpreadService; neighbor spread uses ConnectedRegions and SpreadDelaySeconds only |
| Wildfire SpotIgnition | Enables Fire/Smoke/ParticleEmitter descendants in FuelNodes; triggers spread ledger | Spreads to authored connected regions, but no Survivor burn/damage/heat exposure or direct suppression action appears in the inspected effect/spread modules |
| Wildfire SmokeWall | Enables SmokeEffects ParticleEmitters | Particle presentation only; no explicit server-owned visibility/aim/pathfinding/suffocation effect in this handler |
| Wildfire Emberfall | Enables EmberEffects ParticleEmitters | Particle presentation only; no falling ember collision/damage effect in this handler |

This does not mean these VFX are useless: telegraphs, light changes, collision surfaces and spread topology can all contribute to gameplay. It means the handler implementations do not yet satisfy every implied verb in the YAML counterplay/ability descriptions. Add an explicit **GameplayConsequenceContract** for each ability:
- exact server-owned state/physics consequence;
- target/region selection and eligibility;
- how warning transitions into active gameplay;
- survivor counterplay operation and cost;
- effect limits that preserve at least one safe route/objective/extraction;
- expiry, cancellation, rollback and match cleanup;
- visual/audio/accessibility cues, with UI never claiming an uncommitted effect.

Do not implement damage, forced movement, fire propagation direction, water flow or collapse by guesswork. These require approved game rules and measurable playtest thresholds.

## 11. Cinderline firebreak is read but has no writer in inspected runtime source

`WildfireSpreadService` skips propagation into a target region only when `FirebreakActive == true`; `DisasterControllerService` rejects SpotIgnition when the target has that flag. A direct search across the inspected runtime/map files found reads but no setter for `FirebreakActive`. The service itself sets/clears `AfterlifeFuelConsumed`, not `FirebreakActive`.

The Cinderline manifest includes `CR_ESTABLISH_FIREBREAK` and the proposed catalog includes firebreak buildable/kit concepts, but the inspected runtime service tree contains no firebreak/buildable placement owner. The current ObjectiveInteractionAdapter only advances objective progress and does not consume/commit buildable kits or mutate region firebreak state.

**Consequence:** a player could complete the firebreak objective's progress without creating a working firebreak. The Threat system's firebreak counterplay remains only a checked attribute, not a complete mechanic.

**Required implementation:** a server-owned Firebreak placement/activation transaction must:
1. validate map/match/player role/state and allowed placement region;
2. reserve/consume the exact approved kit/resources atomically;
3. verify the authored firebreak target geometry and region;
4. create an authoritative firebreak state object/record and update the target region state;
5. make both SpotIgnition validation and wildfire spread consult that same owner/record;
6. expire/repair/remove the firebreak only through explicit server transitions;
7. restore state and reconcile resources on failed placement, duplicate request or match cleanup.

The objective graph must reference the committed domain action where appropriate; progress alone is not proof that a physical gameplay system was placed. Do not set `FirebreakActive=true` directly from a client or a generic objective prompt.


## 12. Cinderline design-to-catalog crosswalk — three distinct fireline systems

A direct comparison of the Cinderline map dossier, Cinderline YAML and SharedCatalog reveals an important semantic distinction. Do not collapse the following into one generic “firebreak” implementation:

### 12.1 Required firebreak clearance objective

The map dossier says:
- `CR_ESTABLISH_FIREBREAK` is a required solo objective after `CR_RESTORE_WATER_PUMP`;
- the objective uses “cleared ground/water/approved tools”;
- the region allocation names `CR_NORTH_FIREBREAK` as the required firebreak construction/clearing area;
- the greybox generator maps the objective point for `CR_ESTABLISH_FIREBREAK` to `CR_NORTH_FIREBREAK`.

The current Cinderline YAML objective requires `ITEM_WOOD` and `ITEM_REPAIR_KIT`, with deterministic fallback path `CR_FIREBREAK_FALLBACK` sourcing those items from `CR_QUARRY`. That is an item path for the objective, but it does not define the physical clearance operation, what geometry/fuel changes, which region(s) receive the cleared-line state, or how the spread simulator consumes that committed state.

### 12.2 Proposed buildable barrier is a separate system

The dossier also names `BUILDABLE_FIREBREAK_BARRIER` as a candidate structure. SharedCatalog marks it **proposed**, using:
- `ITEM_FIREBREAK_BARRIER_KIT` (proposed);
- `RECIPE_FIREBREAK_BARRIER_KIT` (proposed);
- allowed map CinderlineRidge.

The objective does not require `ITEM_FIREBREAK_BARRIER_KIT`; it lists `ITEM_WOOD` and `ITEM_REPAIR_KIT`. Do not silently change the objective's required inventory to the proposed kit or assume completing the clearance objective places a physical barrier. The barrier may be an optional mitigation structure, an additional line-strengthening action, or an alternative placement method; this is not decided in the current YAML.

### 12.3 Water and suppression inventory is also unresolved

SharedCatalog contains proposed map-specific:
- `ITEM_WATER_CANISTER`;
- `ITEM_FIRE_SUPPRESSION_KIT`.

But the current Cinderline YAML resource outputs list only:
- Ranger Station: food, cloth and repair kit;
- Water Tank/Creek: electrical component and metal;
- Quarry: wood, scrap and metal.

Neither proposed water/suppression item currently appears in those Cinderline resource output lists. The map dossier describes the Water Tank/Creek as a deterministic water/suppression source/refill path, but the current manifest has no resource node that emits a water/suppression item or specifies an authoritative refill interaction. `CR_RESTORE_WATER_PUMP` has electrical component and repair kit requirements; completing it alone is not an explicit definition of inventory refill quantities, carry limits or a server-owned suppression action.

### 12.4 Required state separation and owner decision

The next schema revision must distinguish at least:
1. **FirebreakClearance** — an objective/domain action that clears an authored line/region and creates a bounded, server-owned low-fuel or cleared-ground state.
2. **FirebreakBarrier** — a separately placed Buildable using its own proposed kit/recipe, footprint, health, expiry/repair and blocking/masking behavior.
3. **WaterSuppression** — a replenishable supply/action that suppresses eligible active fire through its own resource and effect transaction.

Do not assume these are interchangeable. The owner must approve whether FirebreakClearance alone sets the spread-protection state, whether a barrier adds strength/coverage, and how WaterSuppression is acquired and applied.

The existing `FirebreakActive` boolean is too underspecified to safely represent all three. Replace or formally define it through one authoritative FirebreakRegionState owner, with explicit fields such as cleared-line completion, eligible spread edges/regions, barrier coverage/strength and active suppression state as approved. The exact model, numeric thresholds and expiry rules remain TBD until approved.

Both `WildfireSpreadService` and `DisasterControllerService` must query the same authoritative region state; they must not independently interpret different attributes. A required objective completes only after its committed clearance action succeeds. Barrier placement and suppression are separate operations unless the owner explicitly merges a specific one into the required objective.

### 12.5 Required acceptance evidence

- [ ] CR_ESTABLISH_FIREBREAK is a real server-authoritative clearance operation, not only ObjectiveService progress.
- [ ] Its objective item costs remain consistent with the approved ItemId list; no proposed barrier kit is silently substituted.
- [ ] The committed clearance has explicit world/region scope and updates the same state queried by ignition validation and spread.
- [ ] Optional BUILDABLE_FIREBREAK_BARRIER, if retained, has an independent atomic kit transaction and approved footprint/mitigation rules.
- [ ] Water/suppression item acquisition/refill is deterministic, including a fallback if the primary node is unavailable.
- [ ] A water/suppression interaction changes active hazard state through a server-owned action and is replay-safe.
- [ ] One Survivor can restore the pump, acquire tools/suppression, clear the firebreak, clear the ridge route and escape sequentially.
- [ ] Firebreak state is not client-settable, cannot cover all routes unfairly, and is correctly cleaned/reconciled on match end or failed operation.


## 13. PR #21 follow-on evidence — controller proposal and manifest point defect

See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

PR #21 is open/draft/unmerged, base `implementation/five-map-greybox-authoring`, head `codex/rs-three-map-manifest-authoring`. It adds a proposed Disaster Controller Strategic Command Deck: ControllerAnchor camera start, bounded pan/zoom, a server-backed objective/region/ability console and no in-world controller avatar. This is a useful candidate design default, but it is not owner approval or client runtime implementation; the PR's changed files do not add the actual controller camera/presentation code.

The same PR's Cinderline manifest incorrectly binds all six ObjectivePoints to CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK. The same file defines separate objective/interaction IDs, and the PR's own greybox builder maps those objectives to the correct regions. Its validator checks only that each point's region and objective ID exist, not that the exact pair matches the canonical interaction. This is a concrete false-negative in the validation strategy. Add exact point/interaction/objective/region cross-reference validation.


### PR #21 five-map check — affected scope

The full comparison is now recorded in [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]]: 15 of 30 ObjectivePoints are misbound across Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge. Hollow Forest and Forgotten Valley are correct in the draft. The error pattern is consistent: every point after the first is copied from the first objective/region in those three maps. The generator's own map tables contain distinct objective-to-region assignments, while the validator does not compare point IDs to interaction/objective/region tuples.
