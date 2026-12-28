# Ruined Season — Complete Audio Design Bible and Event Catalog

**Version:** 1.0 | **Status:** Detailed production specification; assets, Studio implementation and mix acceptance pending  
**Scope:** All five V1 maps, all five Threats, lobby, menus, shop, inventory, trade/gift, HUD, match flow, player foley, music, accessibility and technical audio.

> This document is an implementation contract, not evidence that audio assets or runtime systems exist. Never invent asset IDs, rights, final timings, mix levels, animation markers or approvals.

## 1. Audio north star

Audio has four jobs: establish place, communicate Threat identity/presence, confirm authoritative player/game-state feedback, and shape tension through contrast. Horror should come from credible environmental detail and controlled anomalies. Silence is a designed state; do not fill every second with drones, stingers or music.

Monster survival (Warden, Bellman, Breaker) uses an embodied source: locomotion, material contact, physical tells, attack commitment and recovery. Disaster survival (Tempest, Wildfire) uses a distributed environmental system: forecast, pressure direction, propagation, impact, shelter and recovery. Do not make disasters sound like giant monsters.

Critical information must have visual/text equivalents. Audio must never be the only indication of lethal attacks, hazard boundaries, objective completion, safe routes, escape readiness or required interactions.

## 2. Hard production rules

- No jumpscare blasts, clipping, extreme transient peaks, harsh continuous high-frequency tones, mandatory stereo-only cues or repetitive high-rate stingers.
- Music and ambience yield to critical gameplay cues. Do not solve masking by making everything louder.
- Audio is client presentation. Server state remains authoritative. Success cues require accepted/durable state, not a request being sent.
- Cosmetic variants cannot change gameplay audibility, detection, warning timing, range or counterplay.
- No mandatory voice chat, player speech recording or synthetic player voice.
- Use original audio or assets with verified permissions and documented provenance. Do not imitate copyrighted music, recognizable game/film scores, character voices or protected sound identities.
- Never commit fake Roblox audio IDs. Missing assets remain symbolic keys with a silent/neutral fallback.
- Preserve the five approved maps and five Threat identities.

## 3. Audio architecture

Build a centralized, data-driven AudioDirector. Avoid raw asset IDs, scattered direct playback calls, duplicated UI click handlers and unrelated volume tweens in gameplay scripts.

Logical buses:
1. Master
2. CriticalGameplay
3. ThreatSignature
4. PlayerFoley
5. WorldMechanisms
6. WorldAmbience
7. Music
8. UI

Each event declares: AudioKey, bus, priority, spatial mode, concurrency group, max voices, cooldown/debounce, loop/one-shot, state gate, lifetime owner, fallback, and diagnostic key.

Prefer Roblox's modular audio objects for new robust systems: AudioPlayer, AudioEmitter, AudioListener, Wire and Audio* effects. Roblox documentation describes legacy Sound, SoundGroup and SoundEffect as discouraged in favor of the newer audio-object system. If the existing project requires legacy objects, isolate them behind an adapter and record the compatibility reason. Do not mix both paradigms ad hoc.

### 3.1 Routing patterns
- 2D/UI: player-local, non-spatial, routed to UI or Music.
- 3D point source: AudioPlayer through optional effects to an AudioEmitter attached to the real source part/Attachment. Author distance/angle attenuation and test it.
- Listener/output: inspect Studio's existing listener/output graph first. Do not create duplicate listeners or doubled playback.
- Area ambience: bounded, low-level beds with zone ownership and cancellation-safe crossfades. Use volumetric/area treatment only if supported and verified; otherwise use spatial emitters.
- Music: non-positional local bed, one state owner, no stacked full tracks.
- Threat/disaster signatures: separate from ambience and ordinary foley; world-space only where source/direction is meaningful.
- Interiors: region-authored reverb/EQ only; never infer acoustic zones from arbitrary material names.

### 3.2 AudioDirector responsibilities
Validate event keys and state gates; resolve only verified registry assets; apply player settings; enforce priority/concurrency/cooldowns; pool only when wire and lifecycle safety is proven; clean all one-shots and connections; cancel stale transitions on map/phase revision changes; fail silent without blocking match start. Expose counters for active players/emitters, rejected events, missing assets, load failures and peak concurrency.

### 3.3 Asset registry
Every record must include AudioKey, AssetId (null until verified), display name, domain, bus, spatial mode, loop flag, measured duration, priority, concurrency group/cap, cooldown, variants, trigger contract, fallback key, source/creator, license/provenance evidence, experience permission, import version, moderation status, approval status, loudness review, accessibility equivalent and QA status.

Lifecycle: PLANNED → SOURCED → RIGHTS_VERIFIED → IMPORTED → MODERATION_CLEARED → INTEGRATED → MIX_REVIEWED → ACCEPTED. No skipping gates. Asset discoverability is not proof of permission or suitability.

## 4. Shared player foley and gameplay sounds

### Survivor locomotion
Build surface families for dry/wet dirt, leaf litter, timber, concrete, metal grating, ash/grit, shallow water, deeper wading and indoor hard surfaces. Support only movement states that exist in the approved character controller: walk, run/sprint, crouch/quiet movement, landing/drop, jump/vault, stumble/impact. Do not invent movement states.

Gear foley: restrained cloth, straps, tools and carried-object movement. Do not play every layer on every frame. Surface selection must use explicit physical/material classification with a safe fallback, not substring guesses. Bound voice count, vary samples without destroying cue identity, and distinguish local versus remote player audibility.

### Threat body foley
Threat steps and physical movement must match actual rig, weight, surface and movement state. Attack sounds are not tied to render frames. Each Threat has a stable base signature; cosmetic skins preserve the gameplay tell envelope.

### Shared interaction library
Pickup, inventory add, inspect, reach/grip, lever/latch, tool start/loop/stop, place, repair, blocked/rejected, objective progress, objective completion, shelter build/damage/repair, extraction activation, individual escape and match outcome. Completion sounds play only after server confirmation. Progress loops are low priority and stop on interruption. Do not make a non-interactable prop sound interactable.

## 5. Lobby, menus, shop, exchange, HUD and match flow

### Lobby zones
- Arrival / Waiting Room: calm room tone, filtered exterior wind/rain, ventilation, building settling and restrained electrical hum.
- Outfitter / Shop: tactile fabric, hanger/locker, drawer, paper/tag and restrained confirmation sounds. Browsing remains quiet.
- Exchange: neutral interface sound language, no arcade/gacha flourish.
- Queue / Matchmaking: found match, ready, cancel, transfer pending and arrival confirmed; never claim transfer success before arrival confirmation.

### UI sound event map
Main menu open/close/navigation/confirm/back; settings slider (throttled) and explicit test playback; Shop category/item focus/preview/purchase prompt/grant pending/grant confirmed/failure; Inventory focus/equip request/equip accepted/rejected/quantity change; Exchange invite/accept/decline/later/offer edit/confirm/other-ready/both-ready/countdown/cancel/completing/complete/recovery; HUD objective/context/role/team/phase/critical warning; Results outcome/reward saving/reward applied/recovery.

The trade invitation toast must not force the recipient to open a menu. Later/dismiss hides only the toast. Do not play completed until durable transfer completion is confirmed. No trade UI sound should interrupt an active match. One UI router prevents duplicate nested button sounds.

### Priority hierarchy
1. Immediate attack/hazard telegraph and genuinely critical warning.
2. Objective state and valid interaction.
3. Role/team/phase state.
4. Optional information.
5. Music and ambience.

Music/ambience duck smoothly beneath critical cues without audible pumping. Test worst-case overlapping cues.

## 6. The Hollow Forest — Warden

**Identity:** damp woodland depth around abandoned research-industrial structures. Organic, wet, close, intermittently interrupted by dead infrastructure.

Regions:
- Forest edge/spawn: broad canopy wind, leaf movement, sparse distant birds/insects.
- Dense canopy/root corridors: close leaf friction, branch creak, wet ground, reduced distant detail.
- Research perimeter: fence rattle, loose warning placard, cable tension, distant antenna/transformer hum, relay click.
- Outpost/interior: low ventilation residue, pipe ticks, glass/metal settling, short enclosed reflections.
- Stream/low ground only where present in approved map graph: water movement and wading variants.
- Objective pockets: distinct local mechanisms; no false interaction sounds.

Warden signature:
- Idle: restrained breath and weight shift; no constant growl.
- Locomotion: deliberate physical foot contact and organic body/gear friction.
- Tracking/search: directional sensory tell only when server state says a real tracking action is active. Never leak survivor positions or imply omniscience.
- Trace/trap contact: local physical response only for implemented mechanics.
- Attack: anticipation → active impact/near-miss → recovery, synchronized to real ability/animation events.
- Recovery: breath and reposition, no looping sting.
- Cosmetic skins preserve base signature and cue envelope.

Cue keys: RS-AUD-WAR-001 canopy bed; 002 wet foliage spot; 003 fence/antenna; 004 outpost room tone; 005 idle; 006 footsteps; 007 tracking activation; 008 trace/trap contact; 009 attack anticipation; 010 impact; 011 recovery; 012 survivor foliage; 013 objective mechanisms; 014 extraction.

## 7. Rookery Fairgrounds — Bellman

**Identity:** abandoned midway, attraction structures and faded public-entertainment infrastructure. Avoid clown/jester shorthand and recognizable/copyrighted fairground melodies.

Regions: entry/parking wind and loose signage; midway canvas/bunting/ticket shutters and mixed board/concrete steps; ride cable/chain tension and bearing creak; pavilion/tent canvas resonance; service/storage latches, crates, power disconnect and cooling motors; attraction-specific low-rate spot sources. Never add fake interactive cues.

Bellman signature:
- Idle: measured stillness, tiny cloth/prop movements; no laughter loop.
- Locomotion: deliberate footsteps and controlled prop contact.
- Signature toll: one recognizable tolling prop, clear spatial source, controlled variants and cooldown. Not a global sonar ping; exact gameplay meaning must match approved ability contract.
- Misdirection: spatially grounded cue consistent with the implemented decoy/attention mechanic. Never falsely reveal a real player or objective unless that deception is explicitly part of fair counterplay.
- Attack: anticipation, impact and recovery tied to actual state.
- Cosmetic variants retain the base toll/telegraph grammar.

Cue keys: RS-AUD-BEL-001 midway wind; 002 canvas; 003 ride cable/chain; 004 bearings; 005 ticket/service spot; 006 idle; 007 locomotion; 008 signature toll; 009 misdirection; 010 anticipation; 011 impact; 012 recovery; 013 attraction mechanism; 014 objective/extraction.

## 8. Ashglass Foundry — Breaker

**Identity:** heavy industrial space shaped by heat, machinery, ash and hard surfaces. Weight and mechanical inertia, not sci-fi robot or walking-furnace tropes.

Regions: exterior yard wind/metal resonance/grit; furnace hall restrained machinery room tone and vent movement; conveyors/rollers only where actual machinery runs; glass/ash granular steps; control-room relay/electrical hum; loading/maintenance doors, hoists and chains only when activated.

Breaker signature:
- Idle: weight settling, restrained breath, plate/gear friction.
- Locomotion: heavy contact distinct from machinery cycles.
- Ability load: physical/mechanical loading aligned with real anticipation window.
- Attack: heavy but not deafening. Distinguish hit, world collision and miss; a miss must not sound like a successful player hit.
- Recovery: weight shift and short breath.
- No servo beeps, furnace roar or arbitrary clang on every animation frame.

Cue keys: RS-AUD-BRK-001 yard bed; 002 furnace hall; 003 conveyor; 004 ash/glass steps; 005 control-room bed; 006 idle; 007 footsteps; 008 attack load; 009 impact; 010 collision/miss; 011 recovery; 012 door/hoist; 013 objective; 014 extraction.

## 9. The Forgotten Valley — Tempest

**Identity:** flood-exposed settlement and municipal infrastructure in a broad valley. Tempest is a coherent environmental system, not a monster voice.

Regions: exposed ridge wind; settlement rain/roofs/gutters/drains/awnings; bridge and river current/structure resonance; municipal depot generator/relay/backup power; filtered shelter interior; low-ground water and wading textures tied to actual water state.

Tempest event grammar:
- Forecast buildup: wind and distant thunder evolve only during the real warning phase; preserve the gameplay-defined lead time.
- Wind shift: directional field/cue tracks authoritative pressure direction and has visual equivalent.
- Rain intensification: gradual bounded change; never masks footsteps/objectives.
- Flood/current: changes only with replicated hazard level and location; no generic global tsunami roar.
- Grid interruption: power-down/relay events only on confirmed grid state changes.
- Structural stress: local to affected structures; no fake collapse cues.
- Impact/recovery: bounded low-frequency content, recovery recedes in layers.
- Never leak hidden controller cooldowns or unrelated map state.

Cue keys: RS-AUD-TMP-001 valley wind; 002 settlement rain; 003 roof/gutter; 004 bridge/river; 005 depot interior; 006 shelter interior; 007 forecast; 008 pressure shift; 009 wind impact; 010 rain escalation; 011 flood/current; 012 grid failure; 013 structural stress; 014 hazard recede; 015 evacuation/extraction.

## 10. Cinderline Ridge — Wildfire

**Identity:** fire-affected ridge, dry vegetation, ash, firebreaks and evacuation landmarks. Hazard audio communicates wind, ignition, spread, perimeter and safe corridor—not a monster.

Regions: exposed ridge wind; dry brush/woodland movement; firebreak/creek/quarry corridor only where present; ranger/utility interior relays and doors; burn-scar ash/grit; shelter/evacuation calm with exterior hazard filtered.

Wildfire event grammar:
- Wind shift: directional bed and discrete cue tied to actual controller state.
- Ignition warning: distinct, non-startling, spatially bounded, with lead time from gameplay contract.
- Ignition: localized onset; never imply the whole map ignites.
- Spread/front: layered, zone-bound crackle and wind; no global fire loop when one bounded region is active.
- Smoke: sound supports but never substitutes for visibility/state.
- Firebreak: reduced fire texture may support reading but cannot prove safety alone.
- Perimeter movement: only on authoritative boundary change.
- Recede/extinguish: local crackle fades; residual cooling/ash and wind remain.
- Always preserve visual warning and route information.

Cue keys: RS-AUD-WLF-001 ridge wind; 002 dry brush; 003 ranger/utility interior; 004 burn-scar ash; 005 firebreak corridor; 006 wind shift; 007 ignition warning; 008 localized ignition; 009 active front; 010 perimeter movement; 011 smoke/wind transition; 012 reduced hazard/firebreak; 013 recede/extinguish; 014 evacuation/extraction.

## 11. Music and adaptive score

Use original score/stems. No existing commercial tracks or imitation of identifiable scores.

State palette: lobby sparse/neutral; match loading restrained transition; opening exploration minimal; search/objective work subtle; Threat escalation/disaster warning add only a small number of layers; immediate encounter/active hazard reduce musical density and duck beneath gameplay; recovery/shelter removes tension gradually; extraction builds only when extraction is genuinely active; results uses restrained outcome transition; lobby return releases tension.

One music state owner per client. Crossfades must be cancellation-safe and keyed to authoritative phase/state revision. Never stack full tracks. Music never carries sole gameplay information. Muting music cannot reduce critical cue audibility.

## 12. Settings, captions and accessibility

Independent controls: Master, Music, Ambience, Gameplay Effects and UI. Default values are tuned after listening review, not invented here. Mute cannot remove visual warnings.

Provide concise captions for critical non-verbal events, with source/category/direction only when the player is legitimately allowed to perceive it. Provide visual equivalents, mono-compatible mix, optional reduced dynamic range/comfort mix if validated, reduced transient intensity where practical, and explicit user-triggered test sounds. Reuse the existing player-settings persistence contract; inspect before creating another store.

## 13. Codex implementation protocol

### Reconnaissance before edits
Inspect game repo/branch, Rojo mappings, DataModel, SoundService, audio objects and legacy objects, current IDs/permissions, call sites, map models/region tags, Threat rigs, actual animation and ability signals, objectives, match revisions, UI and settings. Read current official API docs for every class/property. Produce a gap report first.

### Dependency order
A. AudioKey registry, AudioDirector interface and settings integration.  
B. Bus/priority/concurrency, loading and fallback.  
C. Generic UI and common player foley.  
D. Representative proof builds: Hollow Forest/Warden and Forgotten Valley/Tempest.  
E. Verify routing, state gates, performance and accessibility.  
F. Remaining maps: Fairgrounds/Bellman, Foundry/Breaker, Ridge/Wildfire.  
G. Adaptive music and transitions.  
H. Full cross-map/device/multiplayer QA.  
I. Rights/provenance, mix acceptance and owner signoff.

### Common AI implementation failures to actively prevent
Agents often invent asset IDs; assume API properties; duplicate listeners and audio graphs; wire wrong pins; leave unbounded loops; omit cleanup; tie playback to render frames; use stale region tags; play success before server confirmation; mask gameplay tells; ignore mono/mobile; and report completion after compilation only.

Controls:
- Verify actual class/property support in current Creator Hub and Studio.
- Validate every Wire source, target and pin; inspect connection state.
- Typed keys and one event owner; no ad hoc direct playback.
- Every loop has owner, state gate, cancellation token and cleanup.
- Every transient has concurrency cap, cooldown and lifetime cleanup.
- Cleanup on respawn, map/phase/role change, disconnect and streaming unload.
- Validate MatchId/MapVersion/revision before playing replicated state cues.
- Handle IsReady/load failures, permission/moderation, network delay and silent fallback.
- Never PreloadAsync the entire Workspace/map/catalog. Preload only essential UI/starting/next-phase cues. Inspect each callback status; PreloadAsync completion is not proof all assets succeeded.
- No per-frame Instance creation or waits in render loops.
- Measure loudness and performance; never fabricate measured values.

## 14. Performance and failure behavior

Audio must not delay spawn, match start, objectives or extraction. Load ambience lazily. On failure, log key/status, avoid retry storms, use approved fallback or silence and preserve gameplay. Stop emitters on streaming unload. Bound concurrent beds/one-shots. Reuse objects only when wires and lifecycles are safe. Test low-end mobile, headphones, speakers, phone mono and low-volume playback.

## 15. Studio MCP acceptance matrix

Compile is not acceptance. Listening review is mandatory.

| Test | Evidence required |
|---|---|
| Asset registry | All keys resolve or are explicitly pending; no fake IDs |
| Rights/moderation | Experience permission and moderation status verified |
| Audio graph | No duplicate listener/output; intended wire pins connected |
| Lobby/UI | Arrival, shop, inventory, exchange, settings, queue and transitions |
| Five maps | Region ambience/spot sources and cleanup |
| Five Threats | Idle, movement, tells, attacks, recovery aligned to real states |
| State cleanup | No stale loops after map/phase/respawn/disconnect |
| Cue priority | Critical cues remain legible in worst-case overlap |
| Server authority | No false purchase/trade/reward/objective success cues |
| Accessibility | Mute, mono, captions/equivalents, reduced effects and independent sliders |
| Concurrency | No audio spam, orphaned emitters or runaway loops |
| Performance | Device-tier captures, counters and no match-start stall |
| Multiplayer | Intended spatial cues on both clients; no accidental global leak |
| Visual pairing | Critical sounds have correct visual equivalent and captions |

Capture lobby baseline; 3–5 representative regions per map; all Threat states; objective interactions; warning/impact/recovery; extraction; UI states; mono/reduced-effects/muted modes; mobile; logs and diagnostics.

## 16. Required deliverables

Codex must produce reconnaissance/gap report, AudioKey registry, per-map region/emitter manifest, Threat state-to-event map using real signals, UI event map, music state map, settings/caption integration, rights ledger, Studio evidence, missing asset acquisition/recording list, known issues and rollback instructions.

### Asset sourcing
For each key choose original recording/commission, user-supplied file, licensed Creator Store asset, or deliberate silence. No generic filler. Record provenance, license, permission and experience access. Import and moderation must follow current Roblox rules.

## 17. Open values — do not guess

Exact asset IDs/durations/rights, music stems/BPM/key, Threat ability names and animation markers, region geometry, attenuation curves, reverb/compressor settings, bus gains, concurrency counts, memory/CPU budgets, caption localization and default slider values require inspection and measurement. A cue without an approved gameplay trigger contract blocks acceptance; do not invent one.

## 18. Official references

- Audio overview: https://create.roblox.com/docs/audio
- Audio objects: https://create.roblox.com/docs/audio/objects
- AudioPlayer: https://create.roblox.com/docs/reference/engine/classes/AudioPlayer
- AudioEmitter: https://create.roblox.com/docs/reference/engine/classes/AudioEmitter
- AudioListener: https://create.roblox.com/docs/reference/engine/classes/AudioListener
- Wire: https://create.roblox.com/docs/reference/engine/classes/Wire
- Audio effects: https://create.roblox.com/docs/audio/effects
- Audio assets and permissions: https://create.roblox.com/docs/audio/assets
- ContentProvider / PreloadAsync: https://create.roblox.com/docs/reference/engine/classes/ContentProvider
- Accessibility: https://create.roblox.com/docs/production/publishing/accessibility
- Roblox sound design case study: https://create.roblox.com/docs/resources/beyond-the-dark/sound-design
- Roblox dark soundscape case study: https://create.roblox.com/docs/resources/the-mystery-of-duvall-drive/design-dark-soundscapes

**Status:** specification only. No audio assets imported, IDs assigned, Studio edits made, sound system playtested or accepted.


## 19. Research update — Roblox audio API verification and implementation traps (27 December 2026)

This section records platform-specific details checked against current Creator Hub API documentation. Codex must re-check the live API at implementation time; documentation and engine behavior can change.

### 19.1 AudioPlayer lifecycle and property correctness

- Use the current AudioPlayer.Asset content property in new code. AudioPlayer.AssetId is marked deprecated in the current API reference; do not copy old tutorials that still assign AssetId without checking.
- AutoLoad=true loads after Asset is assigned; AutoLoad=false defers loading until first play attempt. IsReady is read-only and not replicated. It can become false again under extreme memory pressure. Treat readiness as a local client observation, not a replicated server guarantee.
- Play() and Stop() replicate server-to-client. For a local-only UI/ambience player, construct and own it locally. For synchronized world events, decide deliberately whether the server should replicate a shared player or clients should react to an authoritative replicated event; do not accidentally do both.
- Ended fires only when playback completes naturally. It does not fire for looping players or when playback is stopped early. Every managed loop and cancellable one-shot therefore needs explicit stop/cleanup paths and must not rely solely on Ended.
- LoopRegion is constrained by PlaybackRegion; validate ranges against measured TimeLength. PlaybackSpeed changes pitch and playback duration. Do not use random pitch variation on gameplay tells if it changes perceived urgency, identity or timing.
- AudioPlayer.Volume is a multiplier with a documented 0–10 range; never assume Sound.Volume semantics or reuse legacy values blindly.
- AudioPlayer can feed multiple AudioEmitters through separate Wires. Reuse a source only where simultaneous playback/time-position coupling is intended. If two emitters need independent playback positions, use separate players.

### 19.2 Listener, emitter and spatialization traps

- A 3D emitter is audible only when parented to a supported spatial parent (Attachment, Camera or PVInstance); a generic Folder/Model container is not a valid positional anchor by itself. Attach the emitter to the actual source attachment/part.
- Listener setup is a project-level decision. SoundService.ListenerLocation can automatically create listener/output plumbing for Camera or Character. Inspect this before creating a manual listener/output; duplicate graphs can cause silent routing or doubled sound.
- A custom AudioListener uses an AudioDeviceOutput and Wire. Validate SourceInstance, TargetInstance and pin names, then inspect GetConnectedWires() and WiringChanged; do not infer success from Instances existing in Explorer.
- Emitter and listener distance/angle attenuation curves multiply together. A curve on both ends can unintentionally attenuate twice. Author one clear ownership policy and measure audibility from representative positions.
- AudioListener.AudioInteractionGroup filters which emitters it can hear. Use this for deliberate routing/isolation only after a design review; do not use it as an improvised substitute for gameplay permissions.
- AudioListener:GetAudibilityFor(emitter) reports a 0–1 calculated audibility estimate after attenuation. It may support non-authoritative client presentation such as a proximity indicator, but must never determine hit registration, detection, stealth, damage, Threat AI, fairness or server gameplay state.
- Acoustic simulation (occlusion, diffraction, reverberation) only applies when SoundService.AcousticSimulationEnabled, AudioEmitter.AcousticSimulationEnabled and AudioListener.AcousticSimulationEnabled are all enabled. Verify platform/performance and actual geometry before relying on it. If unavailable or too expensive, use authored region effects; do not claim physical occlusion.
- Roblox Studio audio viewport visualizations can reveal active/inactive sources, positions, hearing ranges and output levels. Include a visual-audit pass in map QA.

### 19.3 Asset import, rights and permission

Current Creator Hub guidance states custom imports must be audio the uploader has legal rights to and comply with platform rules. Supported import formats are MP3, OGG, WAV and FLAC; current stated limits are under 20 MB, under 7 minutes, sample rate at or below 48 kHz, and mono/stereo 2.0/3.0/5.1 channel configurations. The current documented monthly free import quota differs by ID verification status (2,000 verified; 100 unverified). These are platform limits, not a reason to fill the catalog indiscriminately.

- Track the source file hash, creator, rights evidence, import date, Roblox asset ID, moderation state and experience permission for each imported asset.
- Asset privacy/permission must be verified for the actual published experience. A visible asset ID or successful Studio preview is not proof that every player/server context can load it.
- Creator Store discovery is not a blanket license for external redistribution or source-file extraction. Use assets according to the platform's actual permission terms.
- Test loading in a published private test experience owned by the correct creator/group, not only in the uploader's Studio session.
- Do not batch-import unreviewed sounds. Curate the library, avoid duplicate near-identical files and keep a deliberate silence/fallback option.

### 19.4 Loading and preload policy refinement

- AudioPlayer.IsReady is the local ready/buffered signal, but can later revert under memory pressure. The director must tolerate unload/reload and failed play attempts after initial success.
- Preload only a small, phase-critical set (initial UI confirmations, spawn/first region, current Threat telegraph set) and warm the next region opportunistically. Do not preload every map and cosmetic variant.
- Inspect per-asset fetch status from ContentProvider:PreloadAsync() callbacks. Completion of the function is not proof every asset loaded successfully.
- Avoid retry storms: bounded retry with backoff, a single in-flight load per asset key, failure counters and fallback/silence.
- Loading and failure paths must never hold match transitions, spawn, objective progress or extraction.

### 19.5 Audio system test additions

Add these cases to the Studio matrix:
1. AudioPlayer.Asset is used; deprecated AssetId is absent from new code unless a documented compatibility adapter requires it.
2. IsReady false → true → false memory-pressure simulation or controlled mock; playback gracefully recovers or falls silent.
3. Natural Ended, manual Stop, cancellation and looping each clean up correctly.
4. A single AudioPlayer wired to multiple emitters is tested for shared playhead behavior; independent emitters use independent players where needed.
5. ListenerLocation automatic plumbing and manual listener plumbing are never duplicated.
6. Emitter parent validity and wire pin/connection state are asserted.
7. Attenuation is checked at front/back, near/far and across interior walls; avoid double attenuation.
8. AudioInteractionGroup isolation is verified where used.
9. Acoustic simulation is tested with all three required flags enabled and with simulation disabled fallback.
10. Studio audio viewport screenshots are captured for all five maps.
11. Correct creator/group experience permissions are validated in a published private test.
12. Asset import quotas/format limits are checked before production batch imports.

### 19.6 Corrected source references

- Audio overview: https://create.roblox.com/docs/audio
- Audio objects and 3D wiring: https://create.roblox.com/docs/audio/objects
- AudioPlayer lifecycle/properties: https://create.roblox.com/docs/reference/engine/classes/AudioPlayer
- AudioEmitter parent and attenuation: https://create.roblox.com/docs/reference/engine/classes/AudioEmitter
- AudioListener groups, attenuation and acoustic simulation: https://create.roblox.com/docs/reference/engine/classes/AudioListener
- Audio asset import/permissions/quotas: https://create.roblox.com/docs/audio/assets
- ContentProvider and preload status: https://create.roblox.com/docs/reference/engine/classes/ContentProvider

**Research status:** API/documentation review only. No Studio runtime measurements, asset permission tests, audio recordings or performance profiles have been performed.


## 20. Existing vault prototype cross-reference

The vault contains two legacy audio prototypes: ThreatAudioDirector.lua and ObjectiveAudioDirector.lua. Their static findings and required migration gates are recorded in [[Production/Ruined Season Audio Production/Legacy Audio Prototype Audit and Migration Checklist]]. They are documentation-vault prototypes and have not been verified as active runtime modules in the game repository.

Codex must inspect whether either file is referenced by active source before creating or migrating an AudioDirector. Do not copy either prototype unchanged: both use legacy Sound, placeholder IDs and incomplete authority/lifecycle contracts. The Objective prototype also has global progress milestone state and FIFO voice eviction; the Threat prototype has a delayed loop-stop race and multiplicative volume-slider behavior. Resolve these classes of defects in tests before production acceptance.


## 21. Gameplay event authority cross-reference

The audio system must consume [[Audio Gameplay Event Contracts and Authority Matrix]]. This is the binding authority for how match, objectives, Threats, disasters, trade, gifts, purchases, item loss, escape and results trigger audio. Audio must not infer success from local UI callbacks or raw client intents.

The Match Client and Remote Protocol uses RequestId, server-generated OperationId, Status and revisioned snapshots. Only committed Succeeded outcomes (or deduplicated AlreadyApplied reconciliation) may trigger success cues. The map manifest defines MapVersion, ObjectiveGraphVersion, AudioProfileId and stable RegionIds. Objective milestones are keyed by ObjectiveId. The 1v1 match baseline requires every required objective to be solo-completable.

Trade countdown audio is server-owned: both parties ready, exact offer revision locked, server countdown active; any invalidation cancels countdown and loop. Purchase success audio waits for server receipt processing and durable grant. Match-item loss on death must not be conflated with permanent account entitlement revocation.


## Five-map source reconciliation cross-reference

See [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] before implementing map-specific audio. It records the verified distinction between the game's two-map default-branch MapLoader and the separate five-map implementation branch, the MapCatalog RuntimeReady/version blockers, exact objective/hazard internal event contracts, and unresolved AbilityId-to-EffectDefinitionId mappings. Do not infer runtime readiness from registry entries or a feature-branch static source review.

### Asset privacy correction and permanent experience permission — 27 December 2026

Roblox Asset Privacy is not an audio permission toggle. Its default-setting behavior applies only to newly created Images, Decals and Meshes. Audio assets have their own privacy/permission workflow; private audio must be explicitly permitted for the target experience before runtime playback. The same applies to animation/model/mesh-part/package assets through their respective permission workflows.

For each AudioKey, record:
- Audio asset ID, exact owner/creator, source file hash/path, rights/license evidence and upload/moderation status;
- privacy/access mode and explicit permitted UniverseId(s);
- all playback places/experience contexts, AudioPlayer/Emitter wiring and runtime load evidence;
- permission failure/output diagnostic and silent/caption/visual fallback.

If Waiting Room and MatchPlace are places in one universe, verify the exact experience-level permission for that universe. Do not assume separate universes share grants. A collaborator's ability to insert or hear private audio in Studio is not proof that the published game has audio permission.

Important: a game-level Restricted-asset grant is permanent and cannot be revoked. Use an isolated development universe first. Production UniverseId permission is a separate owner-approved release action, not a routine Studio MCP step. Never change an asset to Open Use just to avoid configuring the target game's permission.

Creator Hub import conditions are necessary but not sufficient: legal rights, file format/size/duration/sample/channel constraints, successful transcode, moderation and exact experience permission must all pass. A private upload that has not been granted to the experience can still fail at runtime even though its ID exists.

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19.

## Reusable asset ledger

Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] as the row-level record for each actual Roblox asset and every dependent asset. It separates design IDs from RobloxAssetIds, source files from uploads, moderation from game permission, and development verification from production release. It is a template only; no real assets or permissions are asserted by it.

## Asset lifecycle and archive safety extension

For every audio cue, record local source file, hash/revision, rights, actual Audio asset ID, owner/group, moderation, permission for each target UniverseId, and runtime load evidence. A local import/Studio preview is not published experience availability. Private audio must be explicitly permitted for the correct experience. Game-level Restricted grants are permanent; validate in a development universe and require separate owner approval for production grants.

Do not archive or remove an audio asset while any AudioKey, package, map manifest, source module or active place references it. Before retiring a cue, migrate each runtime mapping to a verified replacement or silence fallback, verify client load/playback in every required place, and close the dependency graph.

## Studio AI audio generation is not the production SFX import route

AssetService:CreatePlatformContentAsync's Audio support currently accepts AudioTextToSpeech in Studio only. It is not a general raw-audio file upload method for the authored Ruined Season cue library. The documented route is unavailable in Open Cloud Luau tasks, has a lower upload limit and currently does not apply the Name option.

AFTERLIFE audio remains governed by the Audio Design Bible:
- Original recording, commissioned sound, user-provided file or licensed Creator Store asset with verified rights/provenance.
- Explicit audio file import path, actual AssetId, owner/group, moderation and target UniverseId permission.
- Exact cue mapping, event authority, priority/concurrency/spatial behavior, captions/visual equivalent, accessibility and playback fallback.
- Studio TTS may only be used for a separately owner-approved text-to-speech use case; do not use it to replace authored creature Foley, environmental effects, warnings, music or designed sound textures.

The current Audio Assets and Assets API quota conflict remains separate from the Studio-only AudioTextToSpeech constraint. Follow [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §§6 and 12 before planning any audio batch.
