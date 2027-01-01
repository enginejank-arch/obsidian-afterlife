# Ruined Season — V1 audio production cross-reference (2026-12-31 PST)
Status: research and prototype audit only; no runtime changes, no Dotty/Codex, no paid generation.
## Evidence
- Five canonical design manifests: [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and Manifests/{HollowForest,ForgottenValley,RookeryFairgrounds,AshglassFoundry,CinderlineRidge}.manifest.yaml (vault snapshot 2eb50cc241a2e002dbe25568784ae5a70294a350). Design-only flags are historical, not current Studio verification.
- [Source audio prototypes](https://github.com/enginejank-arch/Afterlife/tree/0016b9f2b93fc057196e621238bb911416a5853a/prototypes/audio): mix, accessibility, proximity, soundscape, controller. Prototype README explicitly excludes runtime integration.
- [[Audio/Ruined Season Audio Controller Prototype Review]]: polyphony, cleanup, ducking and caption linkage unresolved in reviewed prototype.
- [Roblox audio assets](https://create.roblox.com/docs/audio/assets), [audio objects](https://create.roblox.com/docs/audio/objects), [sound groups](https://create.roblox.com/docs/sound/groups): permissions, moderation, spatial vs nonspatial routing, mix.
## Pack 01 audit
110 procedural WAV prototypes: 25 map, 5 Junction, 34 character, 14 Threat, 32 interaction. All 110 read successfully as mono PCM16 44.1 kHz; non-silent, peak amplitude 0.45–0.78 FS. Not auditioned or approved by this audit; no Roblox IDs or runtime proof. ZIP is in chat, not vault. Preserve earlier owner approvals; exclude water dripping, sand footsteps, city sidewalk.
## Canonical ability coverage gaps
Each ability requires distinct warning, activation, outcome/recovery or end cue as appropriate; no exact hidden tracking, no fake trusted UI, no embodied movement for disaster controllers.
- HF Warden: HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP.
- FV Tempest: FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK.
- RF Bellman: RF_TOLLING_BELL, RF_MIRROR_LURE, RF_RIDE_REVERSAL, RF_SHOWTIME.
- AF Breaker: AF_GROUNDING_BLOW, AF_RIPPER_CHARGE, AF_FORGE_LOCK, AF_TEMPERED_HIDE.
- CR Wildfire: CR_WIND_SHIFT, CR_SPOT_FIRE, CR_SMOKE_SURGE, CR_FALLING_TIMBER.
## Map objective sound gaps
HF access/facility repair/extraction preparation/activation; FV power/comms/route clearance/evac staging; RF maintenance access/fair power/perimeter gate/rescue signal; AF control station/furnace stabilization/shipping clearance/gate; CR water pump/firebreak/ridge clearance/evac signal. Each has shared state cues plus distinct physical Foley; extraction readiness must not masquerade as committed escape. All five manifests include two optional objectives each; add local feedback without gating extraction.
## Next checkpoint
Build ability-phase cue matrix keyed to 21 exact IDs, then map-specific physical objective Foley, region beds and resource/shelter actions. Compare actual runtime event catalog and prior approval list before claiming coverage. Verify loop seams, phone/mono clarity, polyphony, warning priority, server-authorized recipients, visual equivalents, moderation and permissions for original universe. Roblox import quota 100/30 days unverified or 2000 verified per official docs; account status unknown. No claim of full project audit or finished sound library.
