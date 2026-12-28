# Codex Start Prompt — Ruined Season Audio Implementation via Studio MCP

Read completely before editing:
- Production/Ruined Season Audio Production/Ruined Season Complete Audio Design Bible and Event Catalog.md
- Art/Ruined Season Art Direction Bible.md
- Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio.md
- all five Threat art/design bibles and actual map specifications
- current game README, architecture, client/server state contracts and UI design system

## Scope and invariants
Exactly five maps: The Hollow Forest/Warden; Rookery Fairgrounds/Bellman; Ashglass Foundry/Breaker; The Forgotten Valley/Tempest; Cinderline Ridge/Wildfire. Warden/Bellman/Breaker are embodied monster Threats. Tempest/Wildfire are environmental systems, not monster voices or skins. Critical audio has visual/text equivalents. Never invent IDs, rights, abilities, markers, region IDs, timings or budgets. No copyrighted music or recognizable imitation. A manifest or compile is not implementation acceptance.

## Stage 0 — reconnaissance, no edits
1. Confirm the connected Studio MCP server, selected Studio instance and exact open place. Preserve the exact instance identifier for all subsequent calls.
2. Inspect the game repo/branch, Rojo/project mappings, DataModel, SoundService, audio objects, legacy objects, audio assets, current call sites and permissions.
3. Inspect actual map models/region tags, Threat rigs, animation tracks, ability state signals, objectives, match phase snapshots, UI events and player settings persistence.
4. Read current Creator Hub documentation for every class/property to be used. Prefer modular audio objects for new robust systems; legacy objects are discouraged for new workflows.
5. Produce an inventory/gap report: asset and permission status, load failures, duplicate paths, missing event contracts, map/region gaps and dependencies.
6. Stop if target Studio, repository, branch, place mapping or ownership is ambiguous. Do not edit a guessed place.

## Stage 1 — architecture proof
Create centralized AudioDirector, typed AudioKey registry, logical buses, priority/concurrency policy, cooldowns, spatial modes, lifecycle ownership and fallback. Reuse existing player settings. Prove 2D UI, 3D source, area ambience, one-shot cleanup, loop cancellation and load failure. Verify every Wire source/target/pin and check for duplicate listeners/output. No audio load may block match start.

## Stage 2 — representative map proofs
First implement and test The Hollow Forest/Warden and The Forgotten Valley/Tempest. Use actual region IDs and actual server/animation events. Warden audio must not leak survivor locations or imply omniscience. Tempest audio tracks only real warning, pressure, flood, grid and structural states. Do not proceed to bulk map work until both proofs pass.

Then implement Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker and Cinderline Ridge/Wildfire from their complete cue ledgers.

## Stage 3 — common game audio
Implement surface-aware Survivor foley, approved Threat locomotion, objectives, resources, shelters, extraction, lobby, shop, inventory, trade/gift, queue, match transitions, HUD and results. Success cues require authoritative acceptance/durable completion, never just a submitted request.

## Stage 4 — music and accessibility
Adaptive music follows revisioned authoritative phase/state. One music owner; cancellation-safe crossfades. Add independent volume controls, critical-event captions/visual equivalents, mono compatibility, reduced-effects/comfort behavior and explicit test playback. Mute cannot remove visual warnings.

## Stage 5 — Studio acceptance
Run the full acceptance matrix in the Audio Bible: asset/permission/moderation audit; wire/listener audit; five maps/five Threats; state cleanup; worst-case cue masking; purchase/trade/reward truth; mobile/mono/low-volume/muted/reduced-effects; two-client spatial tests; low-end performance; load failure; screenshots/video and logs. Compile success alone is not acceptance. Listening review is mandatory.

## Agent work discipline
Use small reviewable commits and explicit file ownership. Parallelize independent asset research or region manifests only after interfaces stabilize. Never allow multiple agents to edit AudioDirector, registry, mixer graph or settings contract concurrently. Inspect diffs, run checks, test in Studio, inspect logs and update evidence after each change. Missing assets remain symbolic pending keys, never fake IDs. Preserve rollback. Report separately: specified, coded, Studio-tested, asset-verified and owner-accepted. Do not claim background execution or completion without evidence.

**First action:** Stage 0 reconnaissance and a gap report. Do not begin broad implementation until actual event contracts and proof architecture are verified.


## Current API verification addendum — mandatory checks before coding

The current Creator Hub API reference marks AudioPlayer.AssetId deprecated; prefer AudioPlayer.Asset. AudioPlayer.IsReady is read-only and not replicated, and may become false under memory pressure. Ended does not fire for looping playback or early Stop. Never make cleanup depend on Ended alone.

Spatial setup requires a valid emitter parent (Attachment, Camera or PVInstance), a valid listener/output path and connected Wire pins. SoundService.ListenerLocation may create listener/output automatically for Camera or Character; inspect before manual setup. Emitter and listener attenuation multiply. Acoustic simulation requires all three of SoundService, AudioEmitter and AudioListener acoustic-simulation flags enabled.

AudioListener:GetAudibilityFor() is presentation telemetry only; never use it as server authority for detection, stealth, damage, AI, hit registration or fairness.

Before asset imports, verify legal rights, moderation, creator/group experience permissions and actual published-test loading. Current Creator Hub import guidance lists MP3/OGG/WAV/FLAC, under 20 MB, under 7 minutes, sample rate ≤48 kHz and a monthly quota dependent on ID verification. Re-check current limits at execution time.

Add to Stage 0/1: inspect ListenerLocation, existing listener/output graph, current Asset vs deprecated AssetId use, actual Wire pins, emitter parent types, attenuation on both sides, AudioInteractionGroup, acoustic-simulation flags and local IsReady behavior. Add Studio audio viewport captures and published private-experience permission tests to Stage 5.

Do not treat a successful preload call or a prior IsReady=true as permanent availability. Inspect each ContentProvider fetch status, bound retries, tolerate later unload and fail silent without blocking match flow. Test natural Ended, early Stop, cancellation and Looping separately.


## Prototype source audit — mandatory before new AudioDirector work

Read [[Production/Ruined Season Audio Production/Legacy Audio Prototype Audit and Migration Checklist]] and inspect both vault prototypes:
- Games/Project 001 - Ruined Season/Source Code/prototypes/audio/ThreatAudioDirector.lua
- Games/Project 001 - Ruined Season/Source Code/prototypes/audio/ObjectiveAudioDirector.lua

Determine whether they are referenced by active game source. They are legacy Sound-based prototypes with placeholder IDs and known design defects. Do not copy them unchanged or create a second competing director. Specifically test/fix: Threat loop-stop delayed callback race; volume slider multiplicative gain; objective progress milestone keyed globally instead of per ObjectiveId; FIFO eviction of critical cues; client-supplied progress used for completion; per-cue rather than per-source cooldown; early-stop cleanup and source-removal cleanup. Replace generic threat states with actual approved per-Threat contracts only after source reconciliation.


## Gameplay event contract — mandatory dependency

Read [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]] before writing event adapters. Bind audio only to authoritative domain outcomes and safe revisioned notifications. Never use raw client intent, UI click, animation marker, local countdown or client purchase prompt completion as proof of success.

Respect RequestId/OperationId deduplication, MatchId/MapVersion/PhaseRevision/DomainRevision, stable ObjectiveId/RegionId/SourceStableId and recipient audience policy. The matrix defines sound behavior for objective commits, Threat telegraphs/impacts, environmental hazard transitions, trade invite/ready/countdown/cancel/commit, gifting, receipt/grant, death item loss, escape and results. If the owning domain service or event is missing, mark the adapter blocked; do not invent a replacement event in UI code.

The matrix requires a data-model distinction between permanent account entitlements and temporary match item instances before any death-loss cue is authored. Confirm approved semantics; never imply a permanent account item was revoked when only a match instance was lost.


## Five-map source reconciliation cross-reference

See [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] before implementing map-specific audio. It records the verified distinction between the game's two-map default-branch MapLoader and the separate five-map implementation branch, the MapCatalog RuntimeReady/version blockers, exact objective/hazard internal event contracts, and unresolved AbilityId-to-EffectDefinitionId mappings. Do not infer runtime readiness from registry entries or a feature-branch static source review.


## Newer source stack and manifest integrity — mandatory preflight

Read these two documents before wiring ability or objective audio:
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]

Use the newer 21-ability ThreatAbilityCatalog/ThreatService contract only after explicitly reconciling its branch stack with the map manifests and MatchPlace manifest compiler. Do not copy IDs or effect mappings from the older PR #14 controller/effect catalog into PR #40. The current Threat AudioProfileIds and EffectDefinitionId are placeholders; AbilityRuntime is injected but not implemented in that PR. No production sound should be wired until every AudioProfileId is approved and the actual effect owner emits confirmed state transitions.

Treat ThreatService EffectCommitted as commit-start / uncertain, not success. Emit impact/completion audio only after confirmed CommitEffect Succeeded/AlreadyApplied or an explicit event from the owning domain service. Add per-request RequestRevision and EventId; use a sanitized recipient-aware server event bridge.

Block audio/interaction work on any manifest ObjectivePoint whose ObjectiveId or region differs from its matching InteractionDefinition and canonical objective region. PR21 has repeated wrong point mappings in Rookery, Ashglass and Cinderline; see the defect register and require a failing compiler test until repaired.

Never connect audio by point name, UI label, string substring or guessed effect owner. Resolve a canonical compiled map manifest, exact ObjectiveId, exact AbilityId, approved owner, EventId/Revision and approved AudioKey before playback.

### Asset permissions and rights preflight — mandatory before Studio import

Before importing or wiring any non-placeholder audio asset:
- Record the exact file source, rights/license evidence, actual AudioId, owner, moderation state and target UniverseId.
- Confirm private audio asset permission for the target experience; Asset Privacy's Images/Decals/Meshes opt-in does not configure audio permissions.
- Validate Roblox audio upload/transcode constraints and inspect Studio Output for permission errors.
- Verify both Waiting Room and MatchPlace playback when they are part of the same experience; if any place belongs to another UniverseId, verify its separate access grant.
- First test in an isolated development universe. Production game permission is permanent for Restricted assets and must be explicitly owner-approved.
- Never replace rbxassetid://0 placeholders with invented IDs or mark a cue playable because a Sound instance exists.

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19 and [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]].

## Studio MCP and audio import route clarification — 27 December 2026

Before any Studio mutation, follow [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and read [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

- Verify the exact Studio instance, target PlaceId/UniverseId, repository branch/commit and MCP permissions with read-only inspection before writes.
- save_place is a saved place version, not a publish. Studio MCP scopes are per game/person, and upload requires an approved export folder.
- Choose the audio upload route explicitly. Roblox's Audio Assets page says 2,000/100 free imports per 30 days for ID-verified/unverified creators, while the Open Cloud Assets API guide's Audio row says 100/10 per month. The official docs currently conflict for Open Cloud audio imports; do not treat either number as universal. Check the exact route/account or prove a small test upload before estimating batch size.
- Open Cloud Assets API content upload is one asset per call and has a 20 MB general limit; audio is not updateable via that content endpoint. The documented API is beta. Use the Asset Manager/Creator Dashboard path where needed and record the actual route.
- The actual AudioId, owner, rights, moderation, target UniverseId permission and client playback must pass before a cue can be marked usable.

No asset batch or production upload is authorized by this prompt update.

## AudioTextToSpeech restriction — not a generic sound-library uploader

The new AssetService Studio audio creation path only supports AudioTextToSpeech in Studio. It is not the normal importer for authored WAV/OGG/MP3/FLAC sound assets, is unsupported in Open Cloud Luau tasks and has a lower limit. Do not convert the Ruined Season sound library to TTS or assume the API can upload original recordings.

Continue to use a verified supported Studio/Creator Dashboard audio import path or licensed Creator Store audio. Record source file, actual AudioId, owner, rights, moderation, target experience permission and playback evidence. Generated TTS requires a separate owner-approved use case and must not replace designed creature/Threat Foley, hazard warnings, map ambience or music.

See [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12.
