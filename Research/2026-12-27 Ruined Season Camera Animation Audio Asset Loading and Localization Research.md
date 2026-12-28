# Ruined Season — Camera, Animation, Audio, Asset Loading and Localization Integration Research

**Document ID:** RS-UI-RESEARCH-005  
**Research date:** 2026-12-27  
**Status:** Official Creator Hub research and static prototype audit; no source promotion, Studio execution, asset creation or runtime verification claimed.

## Executive findings

This pass examines the presentation stack that makes the UI/HUD feel responsive and coherent: camera, animation, spatial audio, loading and localization. The main conclusion is that these systems must consume the same authoritative semantic events while remaining strictly presentation-only.

1. The game repository has no production CameraController or AnimationStateController. The AudioController exists only as a vault-side prototype copied into the game repo's prototypes folder; it is not part of a Rojo runtime mapping.
2. Roblox's modern Audio API is the preferred direction for new work. The Audio objects documentation explicitly discourages Sound, SoundGroup and SoundEffect in favor of the modular Audio API. The legacy classes remain documented; they are discouraged, not removed.
3. The current AudioController prototype uses legacy Sound/SoundGroup and contains static concurrency, lifecycle, bus and threat-information risks. It must be revised before promotion, not copied directly into production.
4. Animator creation and animation start location determine replication. An Animator must be created on the server and replicate. Player-character animations started on that character's client can replicate; non-player rigs require server-loaded and server-started tracks to replicate.
5. Animation markers may synchronize local sound/VFX/footstep presentation, but they must never authorize damage, hit windows, item consumption, objective completion or other game-state mutation.
6. Camera is per-client through Workspace.CurrentCamera. Custom camera modes need explicit ownership, respawn/replacement recovery, focus updates and a guaranteed restoration path.
7. ContentProvider:PreloadAsync yields. Preload only critical assets in stages; do not preload the whole Workspace or treat RequestQueueSize as a reliable loading-completion signal.
8. LocalizationService:GetTranslatorForPlayerAsync yields and can error. Load it asynchronously with a fallback; text layout must support PreferredTextSize and long translations without TextScaled defeating the user preference.
9. Critical events need one semantic CueId shared by animation, audio, caption, HUD text and visual direction. If audio is muted or spatial localization is unclear, the same essential information remains available visually and textually.
10. Threat proximity sound must respect the same hidden-information rules as HUD markers. Do not compute exact hidden-player distances on the client and turn them into a sound side channel.

## 1. Source and prototype audit

Game repository: enginejank-arch/Afterlife  
Inspected main branch commit: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708

### Current source status
- GitHub code search found no production CameraController source.
- GitHub code search found no production AnimationStateController source.
- GitHub code search found no production LocalizationService integration or PreloadAsync integration.
- The game repository contains prototypes/audio/AFTERLIFEAudioController.lua.
- prototypes/catalog.json records that file as prototype_not_runtime_integrated, sourced from the Obsidian vault.
- The game's README and Research/100 report state that the audio controller is not mapped into a Rojo runtime project and has no audio assets, tests or runtime verification.
- Existing source branches may contain a production lobby client, but that does not mean the match camera/audio/animation stack has been integrated.

### AudioController prototype — positive aspects
- Asset IDs remain rbxassetid://0 placeholders; no fabricated or unlicensed asset is claimed.
- The cue inventory covers threat distance, wind-up/release, detection, objectives, resources, hazards, ambience and match outcomes.
- Cooldowns and broad threat bands are attempted.
- The code comments already state that critical audio needs a visual/text equivalent.
- It explicitly labels itself as a prototype and requires architecture review before copying into runtime source.

### AudioController prototype — static blockers
1. **Legacy audio architecture:** It builds Sound and SoundGroup objects. Roblox's current Audio objects guide says these are discouraged in favor of the modular Audio API. Do not call them removed/deleted; they remain documented legacy APIs. New production audio should use a deliberately reviewed AudioPlayer/AudioEmitter/AudioListener/Wire graph or record a compatibility exception.
2. **Master bus defect:** CONFIG.MasterVolume is not applied as a true top-level mix bus. The created Master SoundGroup is not assigned to the cue Sounds. SetMasterVolume manually scales SFX/Ambience/Threat and excludes Critical; the UI and documented bus contract are therefore inconsistent.
3. **Critical duck race:** Each critical cue schedules an independent delayed restore. Overlapping cues can allow an earlier callback to unduck while a later critical event is active. Use a ref-counted lease or generation-token owner with deterministic release and cleanup.
4. **One-shot overlap:** One Sound instance exists per cue key. Rewinding TimePosition and replaying the same instance restarts/cuts the prior playback; MaxOneShotsPerKey does not create polyphony. Use a bounded voice pool or modern audio-player instance pool for overlapping cues, with caps and reclamation.
5. **Ended callback accumulation:** A new Ended:Once callback is registered per playback. Replace ad hoc counters with explicit playback handles/voice lifecycle; cancellation, interruption and destruction must release the voice exactly once.
6. **Destroy leak:** Destroy removes the AFTERLIFE_Audio folder but leaves the AFTERLIFE SoundGroups under SoundService. StopAll does not cancel delayed duck callbacks or active tweens. Controller destruction must cancel all tasks/tweens/connections and destroy only instances it owns.
7. **Threat-distance side channel:** SetThreatDistance accepts an exact distance and max distance. A client must not compute this from a hidden Threat character or hidden survivor position. Only use a server-authorized coarse band or local emitter/visibility information already available to that player under the game's fairness policy.
8. **Unvalidated options:** Validate finite bounded volume, speed, cooldown, duck duration and distance values. Reject NaN, infinity, negative values and excessive durations. Do not accept arbitrary client-supplied asset IDs or event severity.
9. **Missing audio settings:** Independent category volume/mute, captions, mono-safe mode, low-effects mode and settings persistence are not implemented. Critical warning cues must remain distinguishable but cannot bypass the player's explicit volume/mute preferences in a way that makes information audio-only.
10. **No semantic event integration:** Current source has no production client bootstrap for AudioController. Cues must be driven by server-confirmed semantic state and event IDs, not client guesses, animation markers or raw distance polling.

## 2. Modern Roblox Audio API direction

Roblox's Audio objects model audio as modular graph components:
- AudioPlayer produces a sound stream.
- AudioEmitter emits that stream in 3D from a positioned instance.
- AudioListener captures sound from its position (often the local Camera or character).
- AudioDeviceOutput routes the listener/player stream to speakers or headphones.
- Wire connects source and target pins.
- Audio effects can be wired between source and destination to modify the stream.

### Ruined Season graph recommendations
- Use a shared AudioGraphFactory/AudioScene owner that creates and destroys only the graph nodes it owns.
- Define separate 2D UI/cinematic cues and 3D world emitters. Do not attach every UI cue to a world emitter.
- Use a stable AudioBusId / CueId catalog; no arbitrary client asset IDs.
- Reuse bounded graph nodes/voice pools; avoid creating unbounded AudioPlayers on every repeated event.
- Use AudioEmitter distance attenuation curves authored and tested per cue family; do not infer a precise Threat range from loudness.
- Decide listener placement deliberately: Camera vs character root changes what spatial experience is heard. Test head rotation, camera mode/spectator and third-person distances.
- Add equalizer/reverb/compressor effects only where they are meaningful and measured. Do not build a complex effects chain that makes important cues indistinct on mobile speakers.
- Track graph readiness and missing asset status. Missing or failed audio must degrade to visual/text cues without stalling client bootstrap.
- Keep volume mixing category state centralized and persisted via approved local/player settings policy.

### Audio synchronization
AudioPlayer.Play(atTime) and Stop(atTime) can schedule against the audio mixer's clock for sample-accurate timing. Use this only where precise audio alignment is genuinely needed; ordinary one-shot cues can be triggered from a server-confirmed event. Do not use local wall-clock guesses as proof that a server action occurred.

## 3. Camera controller ownership and lifecycle

Roblox gives each client its own Camera accessible through Workspace.CurrentCamera. The default camera scripts use CameraType and CameraSubject. Scriptable disables default camera movement/update; Camera.Focus should be updated each frame when using Scriptable mode.

Requirements:
- One CameraController owns all custom camera transitions and camera effects; individual screens/abilities do not write CurrentCamera independently.
- Treat CurrentCamera as replaceable. Reacquire it when CurrentCamera changes, on character respawn and when a camera target changes.
- Never set CameraSubject to nil. Restore a valid local Humanoid subject or the approved default camera mode.
- Store the prior camera policy before entering a cutscene/spectator/recovery mode and guarantee restoration on normal exit, cancellation, death, respawn, UI close, error and controller destruction.
- Use Scriptable only for authored shot sequences or deliberate spectator/cinematic modes. Prefer default Roblox camera behavior for ordinary survivor/threat movement unless the experience has a clear tested reason to replace it.
- If BindToRenderStep is used, bind once with a unique name and a deliberate priority relative to Input/Camera/Character; always unbind. Render callbacks block rendering, so the callback must stay bounded and avoid waits, remote calls, DataStore work or heavy allocation.
- Scriptable camera code updates CFrame and Focus consistently. Avoid large abrupt FOV changes, forced snaps, unbounded oscillation or persistent camera shake.
- Reduced-motion and reduced-camera-shake preferences must apply to camera impulses, FOV pulses, recoil, cinematic transitions and spectator movement. Preserve critical direction/state using stable HUD/text indicators.
- Spectator camera targets must come from server-approved visible participant state. A local camera selector cannot reveal hidden survivors or Threat positions.
- Never make camera motion necessary to read an objective prompt, identify a hazard, time an interaction or understand match outcome.

### Camera state contract
Recommended presentation-only states:
- DefaultFollow
- RoleReveal
- ScriptedTransition
- SpectatorApprovedTarget
- DownedOrEliminatedView (only if the authoritative game mechanic permits it)
- Recovery
- RestoringDefault

Each state must declare: allowed authoritative trigger, camera owner, target source, input lock policy, reduced-motion variant, abort conditions, teardown and fallback.

## 4. Animation replication and event authority

Roblox's Animator documentation:
- Animator is responsible for animation playback/replication.
- Animator must be created on the server and replicated to clients for replication to work.
- Player character animations started on that player's client can replicate when Animator is under the character's Humanoid/AnimationController.
- Non-player rigs require animations to be loaded and started on the server to replicate.
- Animator:LoadAnimation always creates a new track. GetTrackByAnimationId retrieves an existing track and avoids repeated track creation.

Requirements:
- Establish one AnimationCatalog with stable AnimationId keys, rig compatibility, role/map, priority, loop policy, blend-in/out, interruption policy, marker schema and asset approval status.
- Validate R6/R15/custom rig compatibility in Studio before mapping any animation ID to production.
- Cache AnimationTrack by Animator + AnimationId; reuse or stop/replace deliberately. Do not LoadAnimation every heartbeat, state snapshot or marker callback.
- Bind marker signals once per track lifecycle and disconnect when track/rig/controller is replaced.
- Marker names and parameters are versioned asset contracts; reject unknown markers safely.
- Markers may play footsteps, local particles, camera feedback or audio at a chosen frame. They do not commit damage, hit detection, item spend, objective progress, hazard damage, escape or rewards.
- Server gameplay service emits authoritative effect/operation state with stable IDs and revisions. Client animation interpolates toward the confirmed state and can be cancelled/corrected when a server result rejects or interrupts it.
- Any ability with an active hit/effect window requires a server-owned time window and target validation, independent of animation marker timing.
- When animation asset fails or is not loaded, fallback to a readable basic pose/state; gameplay continues from server state.
- Test interruption by phase transition, death, respawn, stun/downed state, spectating, model replacement and network delay.

## 5. Shared semantic presentation event model

A gameplay event must have one stable semantic identity across its channels. Example event packet (conceptual contract, not a source schema):
- CueId: stable semantic definition, e.g. Threat.Windup.Heavy or Objective.Interrupted.
- EventId: unique authoritative occurrence, deduplicated on client.
- MatchId/MapVersion/PhaseRevision and domain revision.
- Server timestamp or schedule time where justified.
- Audience/visibility class.
- Safe parameters only; no hidden target position or private state.
- Expiry/priority and cancellation/replacement rules.

The same CueId definition maps to:
1. HUD icon/label/state text.
2. Caption/subtitle string and optional visual direction.
3. Audio cue or intentional silence.
4. Animation/VFX presentation where relevant.
5. Accessibility fallback and low-effects variant.

Rules:
- The server owns event occurrence and audience eligibility; clients render.
- EventId deduplicates replay and reconnect.
- A later authoritative state snapshot supersedes stale cues.
- Captions should not claim a precise direction/distance if the audio source is occluded, ambiguous or privacy-limited.
- For mono/mobile speaker playback, cues must remain distinguishable by rhythm/timbre without relying only on stereo panning.
- Audio-mute mode remains fully playable. Captions/visual equivalents are not hidden behind a purchase or menu state.
- Do not provide extra tactical information to one input/audio configuration. Spatial cues may convey information only where the game rules intentionally permit that information to be audible and counterable.

## 6. Staged content loading and failure behavior

ContentProvider:PreloadAsync yields until requested asset content has loaded or failed and can call a callback with final AssetFetchStatus. Roblox explicitly advises against preloading the entire Workspace or overusing the request queue.

Ruined Season loading stages:
1. **Boot-critical:** minimal loading shell, default fonts/icons, core input affordances and recovery/connection UI.
2. **Lobby-critical:** Junction shell, current map thumbnails/labels, core navigation and accessibility controls.
3. **Spawn-critical:** only the active map's immediately needed critical presentation assets, player role/first objective cues, and basic movement/interaction animation.
4. **On-demand:** opened shop previews, profile/banner collections, emote previews, optional cinematics and nonessential ambience.
5. **Background/streamed:** later map zones, far-field VFX and optional variants when actually relevant.

Requirements:
- Preload explicit allowlisted critical assets, not whole folders/Workspace.
- PreloadAsync must run in a background loading task with progress/error handling; never block all UI/input indefinitely.
- Use callback results to track per-asset success/failure; RequestQueueSize is not an authoritative ready signal because it can fluctuate.
- A slow/failed optional preview gets a placeholder and retry option; it does not block Shop, Inventory or match entry.
- A missing critical asset falls back to a known generic icon/pose/cue and emits a safe diagnostic.
- Cancel or ignore stale preview results when the player changes screen/item; avoid inserting late assets into a closed panel.
- Test slow network, failed asset, permission/private asset, low-memory unload and first-time cache miss.

## 7. Localization and text layout

Roblox LocalizationService:GetTranslatorForPlayerAsync yields until the player's locale table is loaded and may error. Translator can provide translated text and formatted keyed strings.

Requirements:
- Localization bootstrap is non-blocking. Start translator acquisition asynchronously, catch errors, and retain the source-language fallback.
- Cache the translator per local player/session; do not call the yielding acquisition for every UI label or render.
- Use stable localization keys and FormatByKey for strings with inserted values. Do not concatenate fragments whose word order changes by language.
- Keep dynamic values typed and formatted deliberately (numbers, time, player names, quantity/plural); test plural, grammatical order and placeholder omissions.
- Localize all player-facing content: HUD, shop, invitations, trade confirmation, countdown, recovery, policy-safe error reason, accessibility settings, captions, map names and objective descriptions.
- Use AutomaticSize and TextWrapped so text can fit the player's preferred text size. Roblox notes that TextScaled prevents PreferredTextSize from scaling a text object, while UITextSizeConstraint can cap the user's selected size. Avoid using these as the default solution.
- Build layout for expansion, not just English width. Test Largest PreferredTextSize, long translations, right-to-left scripts where supported, numeric formatting, narrow phone portrait, console safe area and text entry.
- Never truncate a critical action, policy warning, price, loss/return state or recovery status into ambiguity. If a long label cannot fit, reflow or expose a full accessible label.
- Localization failure must not change server logic, product price, item identity or transaction result.

## 8. Updated Codex acceptance gates

Add these after R1–R21:

**R22 — Camera lifecycle and accessibility**
- One camera owner; recovers from CurrentCamera replacement, respawn, target changes and cancellation.
- Scriptable states restore valid camera mode/subject and update Focus.
- Reduced motion/shake and spectator privacy paths pass.

**R23 — Animation authority and lifecycle**
- Server-created Animator replication is verified for player and non-player rigs.
- Track caching prevents repeated LoadAnimation calls.
- Markers trigger presentation only; gameplay effect windows remain server-authoritative.
- Interrupt/respawn/asset-failure tests pass.

**R24 — Audio graph and cross-modal parity**
- New audio uses modular Audio API or has an approved legacy compatibility exception.
- Master/category buses, duck leases, voice pooling and cleanup are deterministic.
- Every critical cue has caption/visual equivalent; mono/mute/low-effects tests pass.
- Threat proximity cues pass the information-disclosure policy.

**R25 — Staged asset loading**
- Only critical assets are preloaded; optional assets are lazy/on-demand.
- Failed/missing assets have fallbacks; loading cannot deadlock input or UI.
- Queue size is not used as authoritative readiness.

**R26 — Localization and preferred text**
- Translator acquisition is async/failure-safe with source language fallback.
- Localization keys/format args support reorder/plurals.
- UI passes Largest PreferredTextSize, long-string, phone portrait and supported RTL tests.

**R27 — Cross-modal acceptance evidence**
- A cue trace proves one server EventId/CueId maps to correct HUD, caption, audio, animation and accessibility fallback.
- Tests cover event duplicate, stale revision, cancellation, late asset load and reconnect replay.
- No single modality provides essential information unavailable to players using another supported configuration.

## 9. Official Roblox Creator Hub references

Checked 2026-12-27:
- [Audio objects — modular Audio API and legacy object guidance](https://create.roblox.com/docs/audio/objects)
- [Audio API overview](https://create.roblox.com/docs/audio)
- [Audio effects](https://create.roblox.com/docs/audio/effects)
- [AudioPlayer](https://create.roblox.com/docs/reference/engine/classes/AudioPlayer)
- [AudioEmitter](https://create.roblox.com/docs/reference/engine/classes/AudioEmitter)
- [AudioListener](https://create.roblox.com/docs/reference/engine/classes/AudioListener)
- [Camera](https://create.roblox.com/docs/reference/engine/classes/Camera)
- [Customize the camera](https://create.roblox.com/docs/workspace/camera)
- [RunService / BindToRenderStep](https://create.roblox.com/docs/reference/engine/classes/RunService)
- [Animation](https://create.roblox.com/docs/reference/engine/classes/Animation)
- [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)
- [Use animations](https://create.roblox.com/docs/animation/using)
- [ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider)
- [Improve performance / preload guidance](https://create.roblox.com/docs/performance-optimization/improve)
- [LocalizationService](https://create.roblox.com/docs/reference/engine/classes/LocalizationService)
- [Translator](https://create.roblox.com/docs/reference/engine/classes/Translator)
- [Accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility)
- [PreferredTextSize](https://create.roblox.com/docs/reference/engine/enums/PreferredTextSize)
- [GuiService / ReducedMotionEnabled](https://create.roblox.com/docs/reference/engine/classes/GuiService)

## 10. Status

- [x] Current Audio API and legacy object guidance reviewed.
- [x] AudioController prototype fetched and statically audited.
- [x] Camera, Animator, marker and animation replication contracts reviewed.
- [x] ContentProvider loading and failure behavior reviewed.
- [x] Localization and PreferredTextSize behavior reviewed.
- [x] R22–R27 added as Codex acceptance gates.
- [ ] AudioController redesigned and approved.
- [ ] CameraController and AnimationStateController implemented.
- [ ] Audio/animation assets authored, owned/licensed and catalogued.
- [ ] Caption/visual/audio cue registry approved.
- [ ] Loading and localization source modules implemented.
- [ ] Studio execution and multi-device/rig QA evidence captured.
- [ ] Owner acceptance.

This is a research, design and static audit update only. The game source repository was not changed. No audio/animation/camera assets, source integration, Studio tests or runtime verification are claimed.
