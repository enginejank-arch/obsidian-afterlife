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
