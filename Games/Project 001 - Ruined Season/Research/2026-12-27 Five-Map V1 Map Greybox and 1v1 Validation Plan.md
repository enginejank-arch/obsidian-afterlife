# Five-Map V1 Greybox and 1v1 Validation Plan

**Project:** Ruined Season · Project 001  
**Date:** 2026-12-27  
**Status:** Proposed validation plan; not executed  
**Requirement authority:** OD-063 and OD-064  
**Purpose:** Validate that all five maps express the two pillars distinctly and that each full match is viable with one Survivor and one human-controlled controller.

## 1. Validation principles

1. Validate the minimum 1v1 configuration first. A map that only works when Survivors split tasks is not V1-compliant.
2. Test Survivor and controller perspectives separately, then together.
3. Use greybox geometry before final models, VFX or expensive environment dressing.
4. Keep required objective clarity deterministic. Randomization may change resource placement within a safe envelope, but cannot remove all valid paths.
5. Separate usability, encounter fairness, balance, performance, accessibility and technical defects in observations.
6. Do not turn an untested target into an achieved result. Record build, manifest revision, map revision, configuration and test conditions.

## 2. Required scenario matrix

| Scenario | Setup | Pass condition |
|---|---|---|
| Minimum admission | One Survivor + one correct human controller | Match enters Preparation/Active without waiting for a second Survivor or controller |
| Solo critical path | One Survivor completes each required objective sequentially | Every required node can be completed without simultaneous actors |
| Resource depletion | Remove/deny one mandatory-looking cache | Deterministic alternate route exists; graph does not soft-lock |
| Optional omission | Ignore all optional objectives | Extraction readiness remains reachable |
| Ability counterplay | Controller uses each ability under valid conditions | Warning is perceivable and a feasible Survivor response exists |
| Route preservation | Apply every allowed hazard/route ability to candidate paths | At least one complete route to each required interaction and extraction remains |
| Spawn safety | Select each spawn candidate and exercise opening pressure | No immediate unavoidable hit, trap or controller attack |
| Disconnect safety | Disconnect Survivor or controller at each lifecycle phase | Match resolves under the approved disconnect policy; no indefinite hanging state |
| Individual escape | Complete readiness then escape | One user's Escaped state does not rewrite another user's state |
| Accessibility | Mute audio, reduce effects, use captions and alternate input | Critical warning meaning and objective instructions remain available |
| Streaming/mobile | Traverse all route regions on target device tiers | Required state and interaction remain valid when nearby geometry streams in/out |

## 3. Map-specific questions

### Hollow Forest / Warden
- Can a solo Survivor understand the first access clue without searching every part of the forest?
- Does Scent Trace provide useful but non-exact information?
- Can the Survivor identify and avoid/disarm Root Snare?
- Does Pounce reward a correct commitment and create a punishable recovery?
- Does Shadow Step preserve a readable exit cue?

### Forgotten Valley / Tempest
- Can a solo Survivor restore utility and clear the evacuation route sequentially?
- Do waterline and wind cues give actionable direction/timing?
- Can a flood remove one route without removing every route?
- Does blackout preserve objective and hazard readability?
- Are shelter/barrier choices useful but non-mandatory?

### Rookery Fairgrounds / Bellman
- Can a player distinguish a lure from trusted objective/UI feedback?
- Does misdirection create uncertainty without becoming arbitrary?
- Does Ride Reversal leave a route and communicate the changed state?
- Can one Survivor complete the maintenance/power/gate/signal path while being hunted?

### Ashglass Foundry / Breaker
- Are attack lanes, wind-ups and recovery windows legible on mobile and desktop?
- Does cover work consistently without making objective areas safe forever?
- Can one player complete both branches sequentially?
- Do ambient machinery hazards remain separate from and readable alongside Breaker abilities?

### Cinderline Ridge / Wildfire
- Can the player infer changing wind direction?
- Do spot-fire cues show where and when ignition is likely?
- Does smoke retain navigation and objective cues?
- Can firebreak and route branches be completed sequentially?
- Does at least one route and one water/suppression path remain viable?

## 4. Measurement plan

Capture, but do not pre-approve numeric thresholds for:
- time from spawn to first understood action;
- time between objective nodes and total critical-path time;
- route options at each required node;
- number of deterministic acquisition paths for each required item;
- ability telegraph comprehension and response latency;
- successful counterplay rate;
- route/shelter availability under worst legal ability sequence;
- extraction readiness and individual escape completion;
- idle time with no viable Survivor action;
- controller time with no meaningful strategic choice;
- performance frame time, memory, streaming stalls and interaction failures;
- comprehension with audio muted and reduced-effects mode.

Set target bands only after first greybox baselines and explicit owner review.

## 5. Event instrumentation proposal

For authorized production telemetry, consider low-cardinality server events:
- MatchStarted / MatchEnded: MapId, MapVersion, pillar, controller archetype, participant-count bucket.
- ObjectiveStarted / Completed / Failed: ObjectiveId, outcome reason, phase.
- AbilityTelegraphed / AbilityResolved / AbilityCountered: AbilityId, result category.
- HazardActivated / Mitigated / Expired: AbilityId, region ID.
- ResourceCollected / CraftCommitted / ShelterPlaced / ShelterRepaired.
- ExtractionReady / SurvivorEscaped / SurvivorEliminated / MatchForfeit.

Use server-authored values. Do not include raw chat, unnecessary personal data or unvalidated client payload. Roblox custom event data is server-originated; D1/D7/D30 cohorts are based on first-play date and D7/D30 require cohort maturation. Use analytics to investigate patterns, not to claim immediate causal proof.

## 6. Test execution gate

This document authorizes no tests. Before a test is run, separately authorize the scope and environment. Test execution should record:
- exact code commit and manifest/map version;
- server configuration and platform/device;
- participants and roles;
- seed/spawn selection where applicable;
- scenario and expected result;
- raw observations and defects;
- severity/frequency and reproduction steps;
- decision: pass, revise, retest or block.

## 7. Status checklist

- [x] Five map specifications contain a solo completion path and counterplay rules.
- [x] Design-only manifests mark RequiredPlayers=1 on all required objectives.
- [x] Test scenarios defined for all five maps.
- [ ] Greybox geometry authored.
- [ ] Numerical pass criteria established after baseline measurement.
- [ ] Human playtest authorization obtained.
- [ ] Studio/runtime tests performed and evidence recorded.
- [ ] Five maps independently pass the minimum match floor.


---

## Manifest-to-runtime schema gates — 27 December 2026

See [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]] before accepting a generated greybox or authoring a production template.

Add these checks to the future authorized validation run:

- [ ] One canonical template folder name is used by MapLoader, the map manifests, authoring contract, generator instructions and test fixtures.
- [ ] Generated and production ObjectiveDefinitions use only ObjectiveService's accepted ObjectiveType values and include approved positive RequiredProgress, RequiredPlayers and exact dependency strings.
- [ ] Every ObjectivePoint has ObjectiveId, ObjectiveRegionId, approved ProgressAmount, approved InteractionCooldownSeconds and a server-authored ProximityPrompt.
- [ ] Each ExtractionPoint uses ExtractionMarkerId and InteractionCooldownSeconds exactly as EscapeCoordinator reads them; final extraction never uses a generic objective point.
- [ ] Objective itemRequirements and deterministic fallbackPaths are enforced by a server-owned inventory/objective transaction; prompt activation alone cannot advance a required node without required items.
- [ ] Every map AbilityId resolves to an explicit EffectDefinitionId or an explicit intel/controller action type, allowed phase/region set, cooldown, warning, active duration, recovery/expiry and effect cleanup.
- [ ] Warden map-prefixed intel IDs are mapped to the controller service's canonical intel action IDs; no ability silently falls through as an effect-backed action.
- [ ] Generator output and validator expectations are generated from the canonical manifest; no second hard-coded objective dependency table is used as proof of YAML conformance.
- [ ] Map version and every catalog/profile version are pinned; unresolved TBDs remain a hard RuntimeReady blocker.
- [ ] Source branch under test contains the actual full MatchPlace composition and starts the gameplay services before arrival admission.

These are schema/conformance acceptance criteria, not authorization to run a test. The current generated greyboxes remain Workspace-only prototypes with disabled prompts, PrototypeOnly=true and RuntimeReady=false. Metadata validation must be followed by physical Studio traversal, 1v1 match flow, interaction/item/ability testing, streaming/device checks and recorded evidence.


## Compiler and version integrity test gates

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

Before Studio traversal, future source/build validation must demonstrate:
- [ ] Strict YAML parser rejects duplicate keys and malformed/unsupported values.
- [ ] JSON Schema and semantic checks cover all five manifests and SharedCatalog.
- [ ] Prototype compilation preserves TBDs without producing production-loadable definitions.
- [ ] Production compilation rejects every unresolved required TBD and never self-grants RuntimeReady.
- [ ] Generated Luau, Studio input and validator expectations come from one typed IR and reproduce byte-for-byte across clean runs.
- [ ] MapLoader rejects a template when any of the nine catalog/template version fields differs, even when MapVersion matches.
- [ ] Nested generated Luau records/arrays are deeply immutable.
- [ ] GreyboxLayoutProfiles are tagged provisional and carry the source manifest digest.

These compiler checks do not replace physical Studio traversal, 1v1 gameplay testing, streaming/device profiling or owner-approved runtime release evidence.

## Platform integration regression gate — teleport, streaming and Threat animation

These scenarios extend the existing map-specific 1v1 test plan. They do not make any greybox runtime-ready or authorize playtesting; the execution gate in §6 and project release approvals still apply.

### A. Streaming and map-boundary scenarios

Run for each of Hollow Forest, Forgotten Valley, Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge:

- Inspect the MatchPlace Workspace streaming properties in Studio and record actual values. Do not infer them from Luau config or assume they match the recommended defaults.
- Traverse every required Survivor route and Threat approach at normal and maximum approved movement/ability speed. Confirm required objective markers, interaction props, shelter entry, high ground, escape/extraction corridors and route signage are streamed before use.
- Test repeated stream-out/stream-in for relevant map regions. Client UI and interaction presentation rebind by stable IDs; no stale references, missing objective affordances or duplicate local listeners.
- Confirm ModelStreamingMode.Atomic is used only for appropriate coherent groups. Add-descendant tests must prove that runtime-added hazard/objective visuals are handled despite the initial-only atomic guarantee.
- Test the selected StreamingIntegrityMode. If PauseOutsideLoadedArea is used, Player.GameplayPaused must show an understandable custom pause/loading presentation; it must not mutate server match phase, force escape success, freeze server hazard state or alter a result.
- Profile one Survivor and multiple visible characters, all critical environmental loops and the fullest supported roster on a low-end device. No universal radius or mesh budget is assumed without measurement.

Map-specific focus:
- Hollow Forest: wooded routes, facility interior/exterior transition, extraction corridor and Warden sight/noise presentation.
- Forgotten Valley: flood corridor, utility/civic route, high-ground and evacuation paths while water/lighting/structural presentation changes.
- Rookery Fairgrounds: rides/structures and fairground paths with props/interaction cues streaming in coherently.
- Ashglass Foundry: vertical industrial routes, heavy props, shelter/repair access and safe traversal around active machinery.
- Cinderline Ridge: wind/smoke/ignition perimeter, firebreaks and evacuation paths under directional environmental effects.

### B. Match transfer and partial-arrival scenarios

- Trigger TeleportAsync pcall failure before initiation; confirm the launch claim remains distinguishable from an initiated transfer and no full-roster relaunch is inferred.
- Allow TeleportAsync to initiate and then cause one player to receive TeleportInitFailed. Confirm the event fires and is processed per Player, using its fifth retry-ready TeleportOptions argument and exact PlayerTransferAttemptId.
- Confirm other players' ArrivalVerified facts remain monotonic and are never sent again because one player failed.
- Retry only the exact definitively failed player, preserving MatchId, TransferId and ReservedServerId while issuing a new PlayerTransferAttemptId.
- Forge or omit TeleportData identifiers. Destination admission must use the durable MatchRecord and exact roster/map/version, not the payload as authorization.
- Test studio Test and Team Test identity differences: JobId/PrivateServerId may be empty in Test; Team Test treats all servers as private; ReservedServerId may differ from PrivateServerId. Do not use these values as production proof.
- Confirm no deprecated teleport API is required for Studio testing. TeleportAsync is the supported Studio test route; test same-experience/GameId constraints.
- A published, isolated non-production integration run is required to validate real reserved-server behavior before any production claim.

### C. Threat animation replication and gameplay isolation

- For Warden, Bellman and Breaker, server-created Animator and server-started NPC tracks replicate to at least two clients observing the same model.
- For player Survivor character tracks, verify the approved owning-client playback path and ensure server state still determines any gameplay effect.
- Repeated or stale state revisions do not call LoadAnimation repeatedly or accumulate duplicate tracks; use track reuse by asset ID and rig generation.
- Missing/duplicate/delayed markers, clip completion, marker parameters and track TimePosition never apply damage/stun, alter hitboxes, progress objectives or resolve escape.
- Interrupt the track, respawn/replace the rig and stream the model out/in. Old track or marker connections must not mutate the new rig generation.
- A missing animation asset or unreplicated Animator resolves to a safe readable fallback and is recorded as an animation defect, not a gameplay-state failure.

### D. Required evidence packet additions

For each run, record:
- Roblox place ID, Studio Test/Team Test or published isolated environment, game/universe identity and server/client context.
- Workspace streaming property values and model streaming modes.
- MapId, MapVersion, manifest digest, streaming region and route/traversal scenario.
- StartAttemptId, MatchId, TransferId, PlayerTransferAttemptId and TeleportResult (redact secrets).
- Animator location/creation authority, rig generation, asset ID approval, animation track count and state revision.
- Client/server console output, frame-time/streaming observations, screenshots/video for the boundary/teleport/animation state and explicit pass/fail/not-run status.

Full source semantics: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17.


## Ability coverage, controller staging and interaction security gates

See [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]].

- [ ] Every manifest AbilityId has an explicit approved AbilityCatalog action/effect mapping; no effect is inferred from similar names.
- [ ] Runtime controller fixtures include every ability's effect/action type, allowed phase/regions, warning, active, cooldown, recovery and cleanup.
- [ ] Rookery Ride Reversal/Showtime, Breaker ability-to-effect coverage and Wildfire Falling Timber have approved implementations rather than placeholder aliases.
- [ ] Environmental-controller presentation is owner-approved and usable: staging, camera/overview, UI, character visibility, input accessibility, rejoin and results.
- [ ] ControllerAnchor has a documented operational purpose or is removed from the required template contract by a versioned design change.
- [ ] Objective/extraction prompt server callback rejects a prompt whose server Enabled property is false.
- [ ] Objective/extraction marker parts are anchored or explicitly server-owned with movement validation.
- [ ] Prompt spam, disabled prompt firing, client-modified prompt range/LOS/hold duration, occluded marker, moved marker, wrong role/phase, dead Survivor and repeated interaction cases are tested.

A controller catalog panel appearing is not evidence of a complete controller experience. A prompt appearing on the client is not evidence of server-side permission.


## Effect asset hierarchy and wildfire propagation gates

- [ ] Every effect-backed AbilityId resolves to an approved EffectDefinitionId and EffectAssetContract.
- [ ] All warning folders/emitters and effect-specific target descendants exist with the correct classes and required attributes before a match starts.
- [ ] Ability warning, activation, expiry and cleanup restore all changed parts, lights, emitters, sounds and collision states.
- [ ] Inject missing/empty target folders and verify MapLoader/template validation blocks the map before admission.
- [ ] Cinderline Ridge has a separate WildfireRegionSet with FuelLoad, SpreadDelaySeconds and ConnectedRegions for every region.
- [ ] Validate fire propagation graph independently from player Routes, including firebreak interruption, fuel consumption, expired source effect and disconnected/invalid neighbors.

## Asset permission, collision and LOD regression gate — 27 December 2026

Add these cases to the five-map Studio validation packet; they are release tests, not evidence that the current greyboxes are ready.

### Permission and provenance
- For every model, texture, decal, animation and audio dependency, verify exact asset type/owner, moderation, source/license, privacy/access setting and target UniverseId permission.
- Test one Restricted dependency without game-level permission in an isolated development universe; capture the expected runtime failure and Output message, grant only the development universe, then verify it loads.
- Test group-owned and individually-owned asset dependencies against the intended experience owner. A collaborator's insert permission must not be mistaken for the game grant.
- Verify all maps/places inside the target experience use the expected same UniverseId. If any place is a separate universe, require an explicit permission record.
- Ensure Creator Store models have no unreviewed scripts and no forbidden Restricted third-party dependencies.
- Test private audio after moderation and explicit experience grant; test a denied/ungranted audio asset and verify silent/caption fallback. Import success alone is not pass.
- Confirm a production experience permission grant is not made during a local/Studio exploratory test; the permission is permanent and needs separate approval.

### Geometry, collision and render
- Turn on CollisionFidelity visualization and compare actual MeshPart collision with intended render geometry for Warden rig, shelters, doorways, route frames, resource nodes, objective props, cover and extraction routes.
- Validate traversal with the actual player rig; no invisible step, snag, low lintel, oversized hull, fake cover, blocked doorway or false safe/unsafe path.
- For large complex structures, compare custom invisible collision proxies against PreciseConvexDecomposition; profile physics cost on the target device class before choosing.
- Validate non-interactive dressing has no unintended CanCollide/CanTouch/CanQuery behaviors and cannot block the camera or interaction path.
- Capture RenderFidelity Automatic transitions around the documented 250-stud and 500-stud distance bands for all Threat silhouettes, hazard boundaries, landmarks and objective markers.
- Missing mesh or texture dependency must render a safe fallback; it must not stall map readiness or erase critical interaction clarity.

### Audio/animation
- Verify the exact Animation and Audio asset permissions for the target experience; a local editor preview is not sufficient.
- Test the same clip/AudioKey from the actual runtime owners and clients, with permission failure and asset-removal fallbacks.
- Check source-file/asset-ID/owner/permission/version crosswalk. No rbxassetid://0 or fabricated ID may pass.


## Hazard gameplay consequence and firebreak acceptance

- [ ] Every disaster/threat action has a server-observed gameplay consequence beyond its presentation cue where the design requires it.
- [ ] PressureFront's wind mechanics, FlashFlood traversal effects, GridBlackout device rules and StructuralShock consequences are explicitly validated.
- [ ] Wildfire WindShift changes approved spread behavior, SpotIgnition has a complete bounded effect, SmokeWall has its approved navigation/visibility effect, and Falling Timber has a real matching implementation or an approved replacement.
- [ ] Cinderline firebreak placement commits an authoritative region firebreak state and resource/kit transaction; objective progress alone cannot activate it.
- [ ] FirebreakActive blocks both new SpotIgnition and wildfire neighbor propagation in the intended affected area.
- [ ] Firebreak removal/expiry, fuel consumption, effect expiry and match cleanup restore exact state without a permanently safe or permanently blocked route.


## Cinderline fireline domain separation

- [ ] Required CR_ESTABLISH_FIREBREAK clearing action is separate from optional BUILDABLE_FIREBREAK_BARRIER placement.
- [ ] Clearance consumes exactly its approved manifest costs (currently Wood + RepairKit in design-only YAML), not the proposed BarrierKit unless separately approved.
- [ ] Both wildfire ignition and spread query the same authoritative FirebreakRegionState produced by a committed server-side clearance operation.
- [ ] Proposed ITEM_WATER_CANISTER / ITEM_FIRE_SUPPRESSION_KIT have a deterministic Cinderline supply/refill or fallback route before they are used as required counterplay.
- [ ] Water suppression applies a server-owned mitigation operation; possession of an item or objective progress alone is not proof of suppression.
- [ ] One Survivor can restore the pump, obtain supplies, clear a firebreak, clear the ridge route, signal evacuation and escape sequentially.

### E. Mesh export, animation publishing and package regression

For each production mesh/rig/animation/package family:
- [ ] Asset class recorded: general game mesh, in-experience accessory, AvatarMarketplaceBody or AvatarMarketplaceAccessory.
- [ ] Each general Mesh is within 20,000 triangles; avatar asset is checked against its own current asset-class specification. This ceiling is not treated as an AFTERLIFE performance target.
- [ ] Geometry is watertight, no exposed holes/backfaces, non-zero thickness/volume; N-gon review recorded.
- [ ] Rigged mesh export freezes bone/joint transforms (scale 1, rotation 0), root at 0/0/0, no more than four weights per vertex, and no Root-joint weights.
- [ ] Mesh, textures, SurfaceAppearance/PBR maps, decals, rig dependencies and animations have separate asset IDs/permission records.
- [ ] FBX export manifest maps each intended clip to a separate export (one animation track per FBX mesh/model export).
- [ ] Animation Editor local Save is not counted as published; cloud Publish yields the exact asset ID, Creator is the intended individual/group owner and runtime permission/load passes.
- [ ] Package owner/version/PackageLink/AutoUpdate and all restricted dependencies are recorded.
- [ ] Any package update has a reviewed child diff and regression passes for collision, route traversal, attachments, streaming, LOD and client state.
- [ ] Asset archive is blocked while any map, package, source or runtime reference remains. Replacements are loaded/verified before archive.
- [ ] Missing or denied asset fallback is tested and never blocks map/match readiness.


## ObjectivePoint exact binding validation

See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

- [ ] For every map, each non-final interaction has exactly one ObjectivePoint.
- [ ] Each point's PointId/InteractionId, ObjectiveId, RegionId and world instance reference match the same canonical manifest interaction record.
- [ ] A point mapped to another valid objective or another valid region fails validation; existence alone is not a pass.
- [ ] Optional objective points map to their own optional ObjectiveIds and never advance a required objective.
- [ ] Extraction points remain separate from ObjectivePoints and map to the final readiness objective only through the explicit escape contract.


PR #21 static audit baseline: 15 of 30 ObjectivePoints are misbound across RookeryFairgrounds, AshglassFoundry and CinderlineRidge; HollowForest and ForgottenValley match their interaction and generator tables. The current validator's existence-only checks allow the defect. All five maps must pass exact tuple validation before Studio authoring is treated as semantically conformant.


## RequiredPlayers and optional dependency conformance

- [ ] Every required objective in all five manifests compiles with `RequiredPlayers=1`.
- [ ] RequiredProgress remains separately unresolved until approved; never use that to leave RequiredPlayers unknown.
- [ ] RF_RESTORE_PUBLIC_LIGHTS remains dependent on RF_RESTORE_FAIR_POWER in YAML, generated Luau, validator expectations and runtime.
- [ ] AF_RESTORE_SAFETY_LIGHTS remains dependent on AF_LOCATE_CONTROL_STATION in YAML, generated Luau, validator expectations and runtime.
- [ ] Optional prerequisites remain enforced even though optional objectives do not gate extraction.

## Studio delivery and asset-ingestion regression gate — 27 December 2026

Before the first batch of map models, UI, animations, audio, cosmetics or VFX is imported:
- [ ] Studio MCP connection is proven with live read-only call; record Studio instance ID, PlaceId, UniverseId, owner/group and Edit/Team Create context.
- [ ] Current Git branch/commit and exact Rojo mapping for the target place are recorded.
- [ ] Domain source-of-truth decision is explicit; Git and Studio are not competing writers for the same DataModel content.
- [ ] MCP scope set and approved upload folder are recorded. No broad Full access is left enabled by default.
- [ ] One representative asset of the exact type is imported through the selected route; preview/warnings, returned IDs, owner, moderation, dependency permissions, client/server load and fallback are verified.
- [ ] Studio save/Version History note is recorded separately from playtest and publish.
- [ ] Any Rojo Syncback is a scoped one-time import on a disposable clean branch, with dry-run, reviewed diff, rebuild and round-trip validation.
- [ ] Asset API restrictions are checked by type. No unsupported content update or new mesh upload is assumed.
- [ ] Audio import quota is confirmed for the exact selected route because current official Audio Assets and Assets API docs publish conflicting quota values.
- [ ] No production upload/permission/publish is used as an exploratory test.

Operational reference: [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

## Studio AI generation and AssetService publish regression gate

Add to map/model/animation QA before any generated item can enter runtime integration.

### Model generation
- [ ] Capture prompt, tool/version, selected bounding Part and dimensions, requested triangle setting, segmentation plan, preview decision and generated output revision.
- [ ] Generated model is reviewed in the correct map region and at intended player camera distances.
- [ ] If the 10,000 default triangle setting is used, record it as generation metadata only; final mesh triangle count, mesh import, collision, LOD and device budget are separately checked.
- [ ] Generated segmentation (up to eight parts) does not change critical collision, route access, hitbox, shelter placement or objective interaction.
- [ ] Procedural generator source/attributes and GeneratedFolder output are separately versioned; generated output is not mistaken for an immutable final asset.
- [ ] Rejected previews and unused generation outputs are not inserted into the map or production package.
- [ ] Procedural model generation quota is measured over the rolling 24-hour window, not reset at midnight.

### AssetService publication
- [ ] Publish operation ID and source hash are recorded.
- [ ] AssetCreateUpdate capability and Studio MCP asset:write permission are verified.
- [ ] Root Content URI and every nested dependency are recorded separately.
- [ ] Studio Output is checked for skipped derived-data warnings and structured errors.
- [ ] Failed nested upload with prior child assets remaining is reconciled before any retry.
- [ ] UploadFailed Retryable=false and uncertain status outcomes do not trigger automatic retry.
- [ ] Source DataModel references are separately updated to approved pinned Content URIs after publish.
- [ ] Root model and dependencies load in the development universe, and all permissions are complete.

### Animation generation
- [ ] Target rig is confirmed standard R15 before use; Advanced R15/custom/non-humanoid targets are blocked from direct generation.
- [ ] The clip is <=10 seconds and previewed/refined; knee/elbow deformation, foot slide, loop/stop and interruption are reviewed.
- [ ] Save to Roblox yields a real asset ID; local preview is not registered.
- [ ] Warden/Bellman/Breaker and Survivor replication tests pass on actual rig.
- [ ] Tempest/Wildfire remain environment presentation and are not mapped to generated R15 animations.

Detailed tool and error behavior: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12.

### Generated avatar and material runtime checks
- [ ] Generated avatar candidate matches the actual approved standard R15 rig and block-proportioned art direction; body/head/clothing are reviewed separately.
- [ ] Avatar generation does not silently change gameplay hitboxes, collision, reach, speed, role recognition or camera framing.
- [ ] Generated avatar is not considered a Marketplace body/accessory, published asset or final rig without separate records and verification.
- [ ] No generated humanoid avatar or R15 animation is assigned to Tempest/Wildfire.
- [ ] Generated MaterialVariant records base material and variant name/instance, properties and source; no fabricated Roblox AssetId is entered.
- [ ] Material readability is checked on the actual approved map surface library, at low graphics/mobile and in relevant lighting/weather states.
- [ ] Procedural model generator source/parameters remain available and output is reproducible; generated result alone is not accepted as source.
