# Ruined Season — Legacy Audio Prototype Audit and Migration Checklist

**Status:** Static source review only; not production-ready and not runtime-tested.  
**Source repository:** enginejank-arch/obsidian-afterlife, main branch.  
**Files reviewed:**
- Games/Project 001 - Ruined Season/Source Code/prototypes/audio/ThreatAudioDirector.lua
- Games/Project 001 - Ruined Season/Source Code/prototypes/audio/ObjectiveAudioDirector.lua

> These are documentation-vault prototypes, not verified active modules in enginejank-arch/Afterlife. Do not assume they are deployed, wired into runtime, or canonical.

## Executive finding

Both prototypes demonstrate useful event vocabulary and basic throttling, but they are legacy Sound-based sketches with placeholder asset IDs and incomplete lifecycle/state contracts. They must not be copied into production unchanged. The complete production target is the centralized AudioDirector and typed AudioKey registry in the Audio Design Bible.

## ThreatAudioDirector.lua — findings

1. All IDs are rbxassetid://0 placeholders. There are no real assets, rights, permissions or moderation evidence.
2. Uses legacy Sound objects under SoundService. This is non-spatial/global presentation, not a complete Threat world-source implementation.
3. No verified event binding is included. Callers could supply stale, client-invented or out-of-order states unless an adapter validates authoritative state revision, role and MatchId.
4. Distance-based intensity accepts a caller-provided distance. This must not become a client-side gameplay detection mechanic or reveal hidden Threat/survivor state. The client may only render information it is already authorized to receive.
5. _stopLoop uses delayed stop after a fade. A later restart can race the delayed callback and stop a newly resumed loop. Add a per-sound generation token/cancellation handle and cancel or supersede prior tweens.
6. SetMasterVolume multiplies current loop volume by the new master value. Repeated slider updates compound attenuation and cannot restore the original mix. Store authored base gain per cue and derive effective gain from current settings.
7. The same sound may receive overlapping Tweens. Centralize gain ownership and cancel superseded tweens.
8. No explicit load/readiness, permission, failed-asset or memory-pressure behavior exists.
9. Destroy/Stop handles current children but does not establish a broader lifecycle contract for respawn, role/map changes, match revision, character removal or streaming unload.
10. Threat states are generic (Calm/Detected/Searching/Pursuit/Hidden/Escaped) and are not proven to match any approved Ruined Season Threat ability contract. Do not map these states onto Warden, Bellman or Breaker without source reconciliation.
11. Cue playback and loops lack a typed registry, priority arbitration, bounded concurrency policy and diagnostics.
12. Sound playback can be restarted with Stop/Play; rapid retriggers may cut important cues. Define one-shot retrigger policy per key.

## ObjectiveAudioDirector.lua — findings

1. All cue IDs are placeholders.
2. Uses legacy Sound, RollOff properties and SoundService parent fallback. It is not a modern modular AudioPlayer/Emitter/Listener/Wire implementation.
3. Generic parent validation accepts Model, then resolves to PrimaryPart/first BasePart. This may attach to an arbitrary part and produce misleading sound location. Production sources need explicit authored emitter Attachment/part references.
4. Ended removes one-shots only on natural completion. Early Stop, destroy, asset failure and parent removal need explicit cleanup; connection handles must also be released.
5. ActiveSounds is a FIFO list. When full, the oldest sound is killed regardless of priority or whether it is a critical objective cue. Replace with priority-aware concurrency groups and protected critical slots.
6. Objective progress milestone state is global to the director, not keyed by ObjectiveId. Progress on one objective can suppress or incorrectly trigger another objective's milestone.
7. Objective completion is inferred from client-provided progress >= 1. Production completion must be emitted only after authoritative server acceptance and durable state transition.
8. Cooldowns are keyed only by cue name. This can suppress independent doors, generators or objectives. Key cooldowns by cue + stable source/objective identity, with a global cap as a separate policy.
9. MasterVolume update recomputes gain from static cue volume, but does not account for per-play options.volume and can change active sounds inconsistently. Store the resolved base gain on each active voice and derive final gain from bus/settings state.
10. No map/phase/role revision, cancellation token, state gate, load status, permission handling, diagnostics or fallback policy exists.
11. MaxConcurrent does not model separate ambience/critical/UI buses or protect critical events.
12. No cleanup is registered for world-object ancestry removal or StreamingEnabled source unload.

## Shared migration requirements

- Do not merge these modules directly into active runtime. First inspect the actual game repository, branch, Rojo mapping, call sites and source ownership.
- Replace raw IDs with the AudioKey registry. Keep missing assets pending; never use ID 0 as a production fallback.
- Decide local versus replicated event ownership explicitly. Never play both a server-replicated AudioPlayer and a client reaction for the same event unless intentionally layered.
- Use current AudioPlayer.Asset (not deprecated AssetId), readiness handling and explicit lifecycle cleanup.
- Build one listener/output graph. Validate emitter parent types and every Wire pin/connection.
- Define attenuation ownership so emitter/listener curves do not accidentally multiply to silence.
- Every loop has an owner, state revision, cancellation token and cleanup path.
- Every transient has priority, concurrency group/cap, per-source cooldown and cleanup for natural end, stop, cancel, failed load and source removal.
- Progress, purchase, trade, reward, extraction and objective-complete cues require authoritative acceptance; never trust a client progress value or button press.
- Store base gain; compute effective gain from Master and category bus values. Slider updates must be idempotent, not multiplicative.
- Separate generic shared UI and player foley from map/Threat world audio.
- Keep telemetry and diagnostics privacy-safe; never log hidden target positions or player-specific sensitive state.
- Add automated tests for stale events, revision changes, multiple objectives, multiple source instances, retriggers, volume slider scrubbing, max concurrency and cleanup races.

## Prioritized implementation order

P0 — Stage 0 source reconnaissance: determine whether either prototype is referenced by active source, and inventory every audio call site.  
P1 — Freeze contracts: event schema, AudioKey registry, bus policy, source identity, authority and lifecycle.  
P2 — Build minimal modern-audio proof: one UI cue, one world emitter, one loop, one stop/cancel, one load failure.  
P3 — Migrate objective cues using stable ObjectiveId/source IDs and authoritative server events.  
P4 — Migrate Threat signatures using each real Threat's approved state/ability contract.  
P5 — Integrate map ambience, player foley, adaptive music, accessibility and UI.  
P6 — Execute Studio and published-private experience acceptance.

## Acceptance gates

- [ ] Active usage of prototypes identified; no duplicate parallel director remains.
- [ ] No placeholder IDs in accepted registry.
- [ ] Current API classes/properties validated in Studio.
- [ ] No compounded gain or tween/stop race.
- [ ] Per-objective milestones and per-source cooldowns verified.
- [ ] Critical cues protected from voice eviction.
- [ ] Stale state revisions rejected.
- [ ] Early stop, cancellation, asset failure, source removal and respawn cleanup pass.
- [ ] Two-client spatial behavior and client authorization pass.
- [ ] Studio audio viewport, logs and listening evidence captured.
- [ ] Owner accepts final mix and asset provenance.

## Source links

- [ThreatAudioDirector.lua](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/Games/Project%20001%20-%20Ruined%20Season/Source%20Code/prototypes/audio/ThreatAudioDirector.lua)
- [ObjectiveAudioDirector.lua](https://github.com/enginejank-arch/obsidian-afterlife/blob/main/Games/Project%20001%20-%20Ruined%20Season/Source%20Code/prototypes/audio/ObjectiveAudioDirector.lua)
- [Roblox AudioPlayer API](https://create.roblox.com/docs/reference/engine/classes/AudioPlayer)
- [Roblox AudioEmitter API](https://create.roblox.com/docs/reference/engine/classes/AudioEmitter)
- [Roblox AudioListener API](https://create.roblox.com/docs/reference/engine/classes/AudioListener)

**Important:** Static review does not establish that these prototypes are present in the live Roblox place or active Afterlife game repository.
