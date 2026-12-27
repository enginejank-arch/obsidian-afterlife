# Ruined Season Audio Controller Prototype — Static Review

**Date:** 2026-12-26  
**Status:** Static review of a preserved source-repository prototype. It remains excluded from runtime/Rojo, not integrated and not tested.  
**Canonical code path:** `Games/Project 001 - Ruined Season/Source Code/prototypes/audio/RuinedSeasonAudioController.lua` in the Obsidian vault. **Historical import reference:** [former AFTERLIFEAudioController prototype](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/audio/AFTERLIFEAudioController.lua) and [historical prototype catalog](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/catalog.json).

## Findings
- All audio IDs are rbxassetid://0 placeholders; no recordings/assets exist.
- Current product specification notes Roblox's newer audio-object guidance discourages relying on legacy SoundGroup patterns. The prototype creates Master/SFX/Ambience/Threat/Critical SoundGroups; reconcile before integration.
- Master group is not a true master bus: sounds are assigned directly to SFX/Ambience/Threat/Critical; none are assigned to Master. SetMasterVolume scales only SFX/Ambience/Threat, not Critical. MasterVolume config is unused and there is no UI group.
- Each critical cue schedules an independent task.delay to restore ambience/threat. Overlapping critical cues can let an earlier callback restore the mix while a later cue remains active. Use reference-counted or generation-based duck leases.
- SetThreatDistance accepts exact distance/maxDistance. Its caller must not derive exact hidden threat/survivor positions on the client. Prefer a server-authorized coarse proximity band or already-legitimate visible/audible information.
- Near/Mid/Far thresholds and hysteresis are hard-coded prototype values, not approved balance/privacy policy.
- SetMasterVolume and SetThreatDistance validate types incompletely; finite/range validation is needed. PlayCue assumes options is a table and accepts unchecked playback speed/duck duration.
- A single Sound instance per cue is replayed from TimePosition 0; MaxOneShotsPerKey does not provide true polyphony. Simplify or redesign _oneShotCounts and Ended callbacks.
- Destroy removes AFTERLIFE_Audio but leaves SoundGroups under SoundService. CONFIG.FadeSeconds is unused; StopAll does not cancel active tweens/duck callbacks.
- Captions, visual equivalents, reduced-audio mode and settings persistence are external. They must share semantic cue IDs with the UI; audio cannot be the sole warning.
- No ClientBootstrap, src/client tree or snapshot integration exists in game source. Audio events must be driven by server-confirmed snapshots, not local guesses or animation markers.

## Required before promotion
1. Reconcile current Roblox Audio API object graph and decide whether SoundGroup is retained for compatibility.
2. Define bus ownership, independent volume/mute controls and critical cue behavior.
3. Make threat proximity privacy-safe and server-authorized.
4. Define cue event IDs and captions/visual equivalents.
5. Make overlapping critical ducking deterministic.
6. Define lifecycle cleanup/cancellation and asset-missing behavior.
7. Keep asset IDs unset until original/licensed assets are approved.
8. Promote only after owner approval and client architecture integration review.

## Truth status
The former AFTERLIFEAudioController remains historical import provenance in the external source repository. The current canonical vault prototype is `Games/Project 001 - Ruined Season/Source Code/prototypes/audio/RuinedSeasonAudioController.lua`; it remains outside runtime/Rojo, not integrated, not tested and not runtime-verified.


## Current vault prototype re-review — 27 December 2026

**Reviewed artifact:** `Games/Project 001 - Ruined Season/Source Code/prototypes/audio/RuinedSeasonAudioController.lua` (vault source blob `2b3b49526f1814b6e8c6fe11615179aae4842e65`). This is a separate, current vault-side prototype from the historical external AFTERLIFEAudioController reviewed above.

Additional static findings in the current vault prototype:

- Every configured cue still uses `rbxassetid://0`; no recording or imported sound asset is present.
- SoundGroups are created as sibling groups under SoundService. The Master group is not assigned to the managed sounds; `SetMasterVolume` scales SFX, Ambience and Threat, but leaves Critical at full volume. The master setting therefore does not behave as a true master control.
- Critical-cue ducking uses one Boolean plus independent `task.delay` callbacks. Overlapping critical cues can let an earlier callback restore Ambience/Threat while a later critical cue is still active.
- `SetThreatDistance(distanceStuds, maxDistanceStuds)` consumes exact numeric distance inputs. The caller must not derive or expose hidden player positions; use a server-authorized coarse band or other legitimately available information. Inputs also need finite/range validation.
- `PlayCue` accepts caller options for cooldown, playback speed and duck duration without a complete finite/range validation boundary. The single Sound instance per cue is restarted rather than providing true polyphony; the one-shot counter does not create independent simultaneous voices.
- `Destroy` removes the controller folder but leaves the SoundGroups under SoundService. Active tweens and delayed duck callbacks are not centrally cancelled.
- Captions, visual equivalents, reduced-audio mode, player settings persistence and server-confirmed event integration remain external. The prototype has no production client bootstrap or runtime integration.

### Required before promotion

1. Define a real master-volume policy that includes Critical and all future buses, with independent user settings and safe defaults.
2. Replace Boolean/timer ducking with overlapping-safe lease/reference-count or generation semantics; cancel pending work during StopAll/Destroy.
3. Accept only server-authorized coarse threat bands; do not pass exact hidden-player distances to a client audio controller.
4. Validate all numeric inputs and option tables for finite values and explicit ranges.
5. Decide whether one voice per cue is intentional; otherwise implement bounded per-cue voice pools with deterministic cleanup.
6. Destroy only controller-owned SoundGroups and ensure no shared group is removed accidentally.
7. Connect semantic cue IDs to captions, visual equivalents, reduced-audio behavior and server-confirmed state.
8. Keep all sound IDs unset until original/commissioned/licensed recordings are supplied and approved.

**Disposition:** static review only. These findings do not authorize implementation or production use. The original external prototype review remains preserved as historical evidence; the findings above apply specifically to the current vault prototype.
