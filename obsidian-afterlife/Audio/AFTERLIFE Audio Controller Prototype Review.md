# AFTERLIFE Audio Controller Prototype — Static Review

**Date:** 2026-12-26  
**Status:** Static review of a preserved source-repository prototype. It remains excluded from runtime/Rojo, not integrated and not tested.  
**Canonical code path:** [prototype source](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/audio/AFTERLIFEAudioController.lua) · [prototype catalog](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/catalog.json)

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
The preserved Luau prototype now lives at [prototypes/audio/AFTERLIFEAudioController.lua](https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/audio/AFTERLIFEAudioController.lua). It is in the source repository's prototype library, not runtime source; it is not referenced by Rojo, not integrated, not tested and not runtime-verified.
