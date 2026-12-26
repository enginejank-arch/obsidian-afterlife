# Audio Code Index

**Scope:** Vault-only Luau prototypes and structured sound design data. No recordings are stored in this folder unless a file explicitly identifies a real licensed asset.

## Current code
- [[Code/Audio/AFTERLIFEAudioController.lua]] — broad cue playback, ambience, threat bands and critical-cue ducking; static review blockers are recorded in [[Audio/AFTERLIFE Audio Controller Prototype Review]].
- [[Code/Audio/AFTERLIFE_SoundDesignCatalog.lua]] — typed cue/layer design catalog; placeholder SoundIds only.
- [[Code/Audio/AcousticZoneDirector.lua]] — acoustic-zone behavior prototype.
- [[Code/Audio/AudioOcclusionDirector.lua]] — occlusion behavior prototype.
- [[Code/Audio/EnvironmentalSoundscape.lua]] — environmental soundscape prototype.
- [[Code/Audio/ObjectiveAudioDirector.lua]] — objective-state audio prototype.
- [[Code/Audio/SurvivorBodyAudio.lua]] — survivor movement/body audio prototype.
- [[Code/Audio/ThreatAudioDirector.lua]] — threat-state audio prototype.
- [[Code/Audio/WardenSignatureAudio.lua]] — Warden signature-state audio prototype.
- [[Code/Audio/AudioCueScheduler.luau]] — cue scheduling prototype.
- [[Code/Audio/AudioMixPolicy.luau]] — mix-priority and bus policy data.
- [[Code/Audio/AudioAccessibilityMap.luau]] — semantic cue-to-accessibility equivalent mapping.
- [[Code/Audio/AcousticMaterialProfiles.luau]] — reusable acoustic material profiles.
- [[Code/Audio/AudioEventBudget.luau]] — event density/rate-budget definitions.
- [[Code/Audio/SoundscapeManifest.luau]] — soundscape manifest data.
- [[Code/Audio/AuthoredSilenceDirector.luau]] — ambience-only, state-authored silence envelopes for threat shifts, power failure and extraction transitions; never attenuates critical/gameplay cues.

## Promotion blockers
- Resolve the static review findings in [[Audio/AFTERLIFE Audio Controller Prototype Review]].
- Use only owned, commissioned, or properly licensed recordings; placeholders are not assets.
- Threat audio must not expose exact hidden-player positions.
- Critical cues require equivalent visual/text communication and reduced-audio support.
- Reconcile current Roblox audio object guidance and lifecycle/cleanup behavior.
- No prototype is integrated or runtime-verified by virtue of being in this folder.
