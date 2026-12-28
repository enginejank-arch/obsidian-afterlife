# RUINED SEASON — Codex Design and Asset-Build Prompts: 25 Threat Cosmetics

**Document ID:** RS-SHOP-THRT-CODEX-001  
**Date:** 2026-12-27  
**Status:** Production prompt pack; execution pending  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Companion:** [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Revision Design Brief - 25 Concepts]]  
**Authority:** Ruined Season Art Direction Bible v1.0 (OD-061), five Threat Art Bibles and project Material Palette/Mapping  
**Selection:** RS-THRT-001–025 are owner-selected KEEP for detailed design. KEEP is not final asset or sale approval.

## 1. How to use this pack

Run the master prompt first in Codex with the actual Ruined Season repository/workspace open. Codex must inspect the repository and discover the real engine, Roblox Studio workflow, rig assets, naming conventions, export pipeline, validation scripts and existing source-of-truth contracts before modifying anything. Do not assume a Blender, Rojo, Wally, Remodel, Aftman, StyLua, Selene or custom pipeline exists until verified.

Then run only the relevant candidate prompt(s). Work in small, reviewable batches. Keep source files, generated previews, validation logs and manifests in the repository's established locations. Do not commit generated binaries or large artifacts unless repository policy permits them. Never overwrite source assets without an explicit backup/versioning path.

## 2. Master Codex implementation prompt

You are implementing visual-only cosmetic production for RUINED SEASON, a stylized asymmetric survival horror Roblox experience. Inspect the full repository, branch, project instructions, current asset pipeline, Roblox avatar/Threat rigs, map packages, art authorities, runtime contracts, test scripts and existing asset conventions before writing or generating anything.

### Canonical project facts
- The five V1 map/Threat pairings are fixed: Warden — The Hollow Forest; Bellman — Rookery Fairgrounds; Breaker — Ashglass Foundry; Tempest — The Forgotten Valley; Wildfire — Cinderline Ridge.
- Warden, Bellman and Breaker are embodied, human-controlled hunter characters.
- Tempest and Wildfire are player-controlled environmental Threat systems. Do not create humanoid character models, monsters, avatars or melee creatures for them.
- The owner selected KEEP for RS-THRT-001 through RS-THRT-025. This retains concepts for detailed design; it does not approve final assets, production acceptance, sale, prices, Product IDs, grants or acquisition routes.
- The governing art direction is Ruined Season Art Direction Bible v1.0 (OD-061). Use the individual Threat Art Bibles and Material Palette/Mapping as project-specific authorities.

### Mandatory repository reconnaissance
1. Identify the repository root, active branch, contribution instructions, project architecture and asset directories.
2. Find existing Threat rigs, Survivor rigs, map lighting scenes, animation assets, material libraries, VFX systems, state controllers and validation tooling.
3. Identify the actual target rig types, scale conventions, pivots, attachments, collision proxies, animation controller and camera distance.
4. Inspect runtime contracts for authoritative Threat states, hazard regions, warning/active/recovery phases, wind vectors, water depth/current, grid interruption, fuel eligibility, fireline boundaries and objective/route markers.
5. Identify supported target devices and current performance budgets from evidence. If absent, report the gap and propose a profiling plan; do not invent budgets.
6. Read the companion revision brief and relevant art bibles. Record source file paths and revisions in the work manifest.
7. Produce a concise reconnaissance report before asset changes. If critical pipeline or source-of-truth information is missing, stop the affected build and list the blocker rather than fabricating a workflow.

### Global implementation rules
- Visual-only: do not modify gameplay scripts, state machines, hitboxes, collision, movement, detection, visibility, stealth, attack timing, cooldowns, damage, warning windows, hazard geometry, routes, objectives or counterplay.
- Character cosmetics must use the existing canonical Threat rig and preserve its silhouette, apparent reach, animation envelope and attachment constraints.
- Environmental presentations must bind to the exact existing authoritative state and region data. Do not duplicate or infer gameplay state from local visual timers.
- No new light, particle, transparency, post-processing or audio effect may conceal a critical cue or change its meaning.
- Preserve grayscale, mobile, low-graphics and reduced-effects readability. Critical cues need non-color alternatives.
- Avoid high-cost real-time reflections, broad transparency, excessive particles, per-part dynamic lights, excessive bones or unnecessary geometry.
- No fake UI, objective markers, Survivor silhouettes, lure sources, active hazards or safe zones.
- Use original/licensed content only. Record provenance and license.
- Do not invent asset IDs, numeric performance budgets, product IDs, prices or grant definitions.
- Do not enable commerce or populate MonetizationCatalog.

### Required workflow per candidate
A. Create a candidate branch or isolated worktree using repository conventions.  
B. Record baseline source files and checksums/commit.  
C. Produce a visual blockout and comparison against the base Threat or environment.  
D. Build using the verified asset pipeline; keep editable source.  
E. Validate scale, silhouette, material response, rig/attachment or state binding.  
F. Run all available automated checks and Roblox Studio validation.  
G. Capture evidence: orthographic views, in-map views, grayscale, animation/state comparisons, mobile/reduced-effects.  
H. Generate a manifest with candidate ID, source paths, generated outputs, tool/version, provenance, rig/state dependencies, validation commands/results, known limitations and lifecycle status.  
I. Request owner visual approval. Do not label a candidate accepted or shippable without recorded approval.

### Deliverables
- Editable source asset(s), not only flattened renders.
- Preview images and/or short validation clips where supported by the pipeline.
- Candidate manifest and evidence index.
- QA report with pass/fail/blocked per gate.
- Explicit statement of files changed and files not changed.
- No claim that a model/VFX has been created unless the artifact exists and is verified in the repository/workspace.

## 3. Shared acceptance matrix

| Gate | Character cosmetics | Environmental presentations |
|---|---|---|
| Identity | Recognizable as correct Threat in grayscale | Recognizable as correct map/Threat signature |
| Gameplay parity | No silhouette/reach/rig/hitbox/animation changes | Same authoritative bounds, timing, direction and state |
| Readability | Hands, head, attack axis and recovery remain clear | Hazard edge, route, objective and landmark remain clear |
| Accessibility | Low-graphics and reduced-effects tell parity | Low-graphics and reduced-effects hazard parity |
| Performance | Measured rig/mesh/material cost on target devices | Measured particles/lights/transparency/post effects |
| Provenance | Source, license, tool/version and asset lineage | Source, license, tool/version and state-binding lineage |
| Release | Owner concept/asset acceptance separately recorded | Owner concept/asset acceptance separately recorded |

## 4. Candidate-specific Codex prompts

### Warden — embodied character cosmetics

#### RS-THRT-001 — Rainworn Pursuer
Build a visual-only Warden material variant using damp charcoal, bark-brown seams and restrained wet-stone highlights. Reuse existing geometry and canonical rig. Preserve the head/neck profile, long deliberate reach, hand visibility and base pounce/trace-read silhouettes. Avoid gloss camouflage, eye beacons, droplets, trails or aura. Deliver front/side/rear/three-quarter previews, grayscale comparison, actual rig preview in Hollow Forest and facility lighting, animation deformation check, mobile/low-graphics fallback and manifest. Do not touch gameplay code.

#### RS-THRT-002 — Bark and Iron
Create a Warden finish using controlled bark-brown surfaces and sparse dull oxidized-iron accents applied to existing geometry only. No branches, roots, antlers, spikes, armor growth or additional silhouette mass. Validate against trunks, roots and research structures in The Hollow Forest. Compare neutral/listen/trace/pounce/recovery poses and grayscale distance reads. Keep hands and attack-leading limbs clear. Deliver editable materials/source, previews, QA evidence and manifest.

#### RS-THRT-003 — Research Perimeter Remnant
Create a restrained abandoned-research material variant for Warden: faded facility-grey panels, tiny generic worn fabric tabs and non-readable markings. Keep the Warden from reading as a uniformed Survivor/security worker. No logos, text, ID badges, functional equipment or trap-like accessories. Use only existing attachment points and geometry envelope. Validate body recognition against facility props and Survivor silhouettes; deliver rig and low-graphics evidence plus provenance manifest.

#### RS-THRT-004 — Winter Trace
Create a frost-dulled Warden finish using charcoal, desaturated bark and restrained pale-grey edge wear. Preserve dark-value separation against pale mist/snow-like lighting. Do not add snow particles, tracks, whiteout camouflage or freezing-state effects. Validate in all Hollow Forest lighting variants and grayscale at near/mid/far distance; test pounce, trace-read and recovery silhouettes. Record measured material cost and mobile fallback.

#### RS-THRT-005 — Hollow Watcher
Create a minimal dark Warden presentation with moss-grey surface accents and one small non-emissive facial focal detail on the existing face plane. No permanent glow, aura, spectral transparency, antlers or tracking implication. Preserve base facial silhouette and facing readability. Validate at ordinary gameplay camera distance, in low graphics and against forest/facility backgrounds. Deliver face close-up, grayscale and rigged pose evidence.

### Bellman — embodied character cosmetics

#### RS-THRT-006 — Tarnished Midway Host
Create a faded formal-coat material treatment for Bellman: charcoal tailoring, aged canvas, muted midway remnants and restrained antique-brass fasteners. Keep trim attached and close to existing geometry. Do not add ruffles, oversized collars, clown striping or ringmaster/jester shorthand. Preserve one signature tolling prop and clear head/hand silhouette. Validate against tent poles, carousel spokes and fairground dressing.

#### RS-THRT-007 — Glasshouse Formal
Create a matte dark tailored Bellman variant with controlled glass-grey accents and dull metal trim. Do not use mirror-like body surfaces, real-time reflections, false Survivor reflections or camouflage. Ensure real Bellman body remains distinguishable in the mirror pavilion and all reflection/lure states. Validate mobile and low-graphics fallback and real-versus-lure readability. No changes to lure behavior or audio.

#### RS-THRT-008 — Last Performance
Create a subdued costume-history finish: worn formal fabric, muted burgundy remnants and aged cream repair stitching. No face paint, jester motifs, broad red/white stripes, ribbons or trailing fabric. Preserve measured stillness, prop profile and rush commitment pose. Validate animation deformation and separation from bunting, curtains and attraction decoration. Deliver grayscale silhouette and in-map previews.

#### RS-THRT-009 — Brass Tollkeeper
Apply a dull antique-brass/dark-metal material finish to the existing single tolling prop and restrained charcoal costume surfaces. Do not add bells, duplicate props, glow, altered audio or larger prop geometry. Preserve exact prop count, shape envelope, attachment, activation pose and active/inactive semantics. Validate source readability against decorative fairground bells and prove no false lure cue is introduced.

#### RS-THRT-010 — Weathered Ticketmaster
Create a Bellman costume material variant with weathered charcoal, paper-beige lining and a small generic ticket-stub stitch motif. No readable text, loose ticket props, credentials, fake UI or lure-like accessories. Preserve hands, tolling prop and body silhouette. Test against ticket booths, signage and paper dressing. Provide front/side/rear, grayscale and low-effects previews.

### Breaker — embodied character cosmetics

#### RS-THRT-011 — Ash-Caked Foundryman
Create a matte soot-charcoal/ash-grey material pass on existing Breaker geometry, with broad restrained deposits on shoulders, forearms and lower torso. Do not add smoke, particles, glow or damage-state messaging. Preserve broad upper silhouette, visible head/hands and braced/load/recovery poses. Validate against machinery, furnace interiors and smoke backgrounds; measure mobile material cost.

#### RS-THRT-012 — Oxide Platework
Apply dull iron, brown-red oxidation and concrete-grey material treatment to existing Breaker plates only. Do not add armor, spikes, thickness, chains, pipes or protrusions. Preserve joints, collision proxies, apparent reach and attack axis. Validate turn, Grounding Blow, Ripper Charge and recovery poses with grayscale comparison. Provide editable material source and manifest.

#### RS-THRT-013 — Furnace Shift Relic
Create a dark-iron and heat-aged ceramic-like surface variant with tiny bounded amber accents only where they cannot resemble ability state. No flames, sparks, furnace core, glowing weapon or full-body emissive wash. Preserve base defensive-state communication and attack tells. Validate under foundry lighting and reduced-effects settings; verify no color-only state implication.

#### RS-THRT-014 — Concrete and Rebar
Create shallow concrete-grey panel and restrained reinforcement texture details on existing Breaker surfaces. Do not attach literal rebar, debris, chunks or spikes. No silhouette, collision or apparent mass changes. Test geometry envelope, animation deformation and grayscale readability against foundry concrete and machinery. Deliver texture/material source and comparison sheet.

#### RS-THRT-015 — Tempered Iron
Create a controlled dark-iron finish with subtle heat discoloration, restrained steel highlights and soot-dark fabric separation. No geometry changes, glow or reflective camouflage. Preserve all defensive, attack-loaded and recovery cues. Validate across Ashglass Foundry lighting and target device tiers. Provide base/variant state comparisons and manifest.

### Tempest — environmental presentations only

#### RS-THRT-016 — Slatewater Front
Create a Tempest environment presentation variant with storm-slate cloud layers, muted teal water and cool wet-stone highlights. Bind all effects to existing authoritative forecast/warning/active/recovery states and hazard region. Do not alter water depth, current, collision, passability or hazard bounds. Validate waterline, flow, route and objective readability with state-parity screenshots and low-effects fallback.

#### RS-THRT-017 — Grid-Failure Night
Create a localized utility-interruption night presentation using storm-grey silhouettes, restrained emergency practicals and bounded light loss only in the authoritative affected region. Do not globally black out the map or strobe. Keep objectives, routes, shelter markers and interaction prompts readable. Use existing grid state; do not infer power state from client timers. Deliver region-boundary and mobile parity evidence.

#### RS-THRT-018 — Valley Cloud Shelf
Create a layered cloud-shelf presentation with directional rain aligned exactly to the existing Tempest wind vector. Preserve ridgelines, landmarks, objective/route visibility and hazard region. No tornado, face/creature silhouette or map-erasing cloud cover. Validate directional consistency across cloud, rain, foliage and other environmental layers; compare every forecast and active phase.

#### RS-THRT-019 — Silt and Surge
Create a river-grey/muted-teal water and sediment presentation with restrained suspended silt. Bind to authoritative waterline, depth, current, collision and passability. No opaque flood sheet or visual-only route closure. Verify shoreline/depth cues, objective visibility, hazard boundaries and low-graphics parity. Capture matching state snapshots proving visual state follows server-authoritative data.

#### RS-THRT-020 — Cold Rain Warning
Create a cold-front visual treatment with pale storm-grey rain curtains, cool cloud layers and restrained surface sheen. Preserve warning window, affected-region boundary, safe routes and recovery state exactly. Do not imply freezing mechanics or replace rain with snow. Verify particles do not obscure Survivors, objectives, extraction or hazard edges on mobile/reduced-effects settings.

### Wildfire — environmental presentations only

#### RS-THRT-021 — Cinderwind Front
Create a Wildfire fire-weather front with dry amber wind accents, coherent grass movement and sparse bounded ember drift. All visual motion must agree with the authoritative wind vector. Preserve ignition warning patches, fireline perimeter, fuel eligibility and firebreaks. No ambient ember storm that resembles ignition. Deliver directional consistency and hazard-edge proof.

#### RS-THRT-022 — Charline Aftermath
Create post-burn material treatment for surfaces whose burned state is already authoritative: charcoal timber, ash-grey soil and muted oxidized metal. Do not derive safety, fuel eligibility or damage from material appearance. Preserve collision and route semantics. Validate active-fire versus aftermath versus safe-route differentiation, with grayscale and low-effects comparisons.

#### RS-THRT-023 — Emberfall Evening
Create a dusk presentation with restrained amber practical lighting and bounded low-density ember fall. Keep ordinary warm lights visually distinct from ignition warnings. Preserve warning timing, affected region and flame onset. No strobing, excessive bloom, false ember indicators or surprise ignition. Test color-vision and reduced-effects equivalents.

#### RS-THRT-024 — Smoke Shelf
Create a layered directional smoke front with visible density bands and persistent landmarks. Bind direction and boundaries to authoritative wind/fire state. Preserve objective prompts, extraction markers, route visibility and fire perimeter. No opaque map-wide smoke or screen overlay. Capture route/landmark visibility evidence at all relevant phases and device tiers.

#### RS-THRT-025 — Dry Ridge Season
Create a dry-season palette using sun-dulled grass, ochre soil, weathered timber and restrained ash values. Do not alter server-authoritative fuel eligibility, ignition or spread. Keep firebreaks and evacuation routes visually distinct. Validate that ordinary dry surfaces do not falsely imply flammability and that hazard cues remain independent of palette.

## 5. Required per-candidate handoff manifest

For each ID, create a machine-readable manifest using the repository's established format (JSON/YAML/TOML only after confirming conventions) with:
- candidate_id and canonical_name;
- Threat and canonical map;
- owner_decision: KEEP;
- approval_stage: concept-retained / detailed-design-pending / asset-not-accepted / sale-not-approved;
- source_art_bible path and revision;
- source files and generated files;
- rig/attachment or environmental state dependencies;
- provenance/license and tool/version;
- validation commands and actual results;
- preview/evidence paths;
- known issues, limitations and next approval gate.

Do not fabricate missing values. Use explicit TBD/unknown only where the schema permits; otherwise document the missing field.

## 6. Batch execution plan

1. Reconnaissance and source-of-truth report.
2. Build one representative character proof (Warden) and one representative environmental proof (Tempest) before scaling to all 25.
3. Review toolchain, asset quality, device performance and parity evidence.
4. Complete remaining character variants (Bellman, Breaker), then remaining Tempest/Wildfire presentations.
5. Run consolidated five-map readability and cosmetic-only audit.
6. Prepare owner review package; do not advance sale/commerce without separate approval.

**Completion definition:** A prompt pack is not an asset. A concept brief is not an asset. Mark a candidate implemented only when editable source, required outputs, validation evidence and manifest exist and are verified. Mark accepted only after owner approval.

## Roblox asset rights, permission and runtime-acceptance gate — mandatory

Use [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19, [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and the exact asset-family registry before producing/importing any candidate.

For each candidate and all dependent assets, preserve:
- internal CandidateId / stable design key separately from RobloxAssetId;
- source file/path/hash/revision and editable source;
- exact Roblox AssetType, owner/group, creator, legal rights/provenance and moderation state;
- privacy/access mode and exact target UniverseId permission;
- dependent mesh/texture/SurfaceAppearance/decal/animation/audio/model/package IDs;
- import/version, runtime load, client/server execution context, Output result, fallback and device QA evidence.

Asset Privacy only changes default access for newly created Images, Decals and Meshes. Audio, animations, models, MeshParts, packages and video have separate permission workflows. A collaborator's ability to insert an asset is not enough; the actual game must have access. Restricted game-level permission is permanent and cannot be revoked. Validate in a development universe; never grant the production UniverseId during exploratory work.

Inspect every Creator Store model's embedded scripts and dependencies. Disable unreviewed scripts. Verify third-party rights and reject unauthorized Restricted dependencies. For meshes, keep render geometry separate from collision proxies, inspect CollisionFidelity in Studio, test with the actual rig, and profile before choosing PreciseConvexDecomposition. MeshPart.MeshId is not writable from scripts; use an imported Studio asset or documented AssetService path with error/fallback handling.

A file, generated preview, import, asset ID, moderated asset, permission grant, runtime integration and production acceptance are different states. Do not claim one from another. Missing/denied assets must fall back cleanly and never be presented as uploaded or ready.

## Fifth-pass mesh, animation and package class rules

Before building a Threat cosmetic, identify its representation type:
- Warden, Bellman and Breaker are embodied character presentation assets. Confirm the actual approved rig/asset class before applying avatar, accessory or game-only MeshPart rules.
- Tempest and Wildfire are environmental presentation packages, not humanoid characters. Their effects/models have separate geometry, streaming, collision and presentation contracts; do not create humanoid rigs or apply avatar-body budgets to environmental effects.
- The generic 20,000-triangle ceiling applies to an individual general Mesh; avatar body/accessory types have their own separate specs. It is not a target budget.
- Rigged meshes follow frozen transforms, root origin and four-influence constraints. FBX mesh/model exports carry one animation track; separate clips and IDs are required.
- Animation Editor local Save is not a cloud asset. Publish each clip and select the correct group Creator for a group-owned experience.
- Packages require exact owner/version/PackageLink/AutoUpdate and child permission records. Never archive a mesh/texture/animation still referenced by a map or package.
- Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] and [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19–21.

## AI generation and Threat-specific rig boundary

Use Studio AI generation only for controlled candidate prototyping; identify the exact target representation first.
- Warden, Bellman and Breaker are embodied hunters. Generated R15 animation is usable only if the approved production rig is standard R15 and the result passes proportions, deformation, animation and replication review. Otherwise use an appropriate manual/custom-rig authoring workflow.
- Tempest and Wildfire are environmental Threats, not humanoid actors. Do not use generate_avatar or generate_animation to make them humanoid. Use procedural models, mesh/material generation, wind/rain/fire/water/lighting/structural environmental assets and authoritative hazard-phase presentation.
- Mesh generation can use prompt or reference image in Assistant; selected Part bounds output; 10,000 triangles is a generation default only; up to eight generated segments. No generation result changes gameplay collision, damage, hitbox, ability warning or visibility.
- Publishing any generated model with nested content follows AssetService operation logging and partial-upload reconciliation in [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9.
- One proof per embodied/environmental class precedes batch production. No generated preview is an accepted or sale-approved cosmetic.

See [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12.

## Generated avatar and environmental presentation boundary

The current Studio MCP generate_avatar tool produces a rigged, animatable R15 body/head/clothing candidate. It may be considered only for Warden, Bellman or Breaker after the intended project rig is verified. It cannot automatically replace the approved block-proportioned embodied Threat silhouette, rig, attachments, animation or hitbox contract. Tempest and Wildfire are environmental systems and must not be represented by generated humanoid avatars.

Studio generate_material returns a base material and MaterialVariant name, not necessarily a cloud asset ID. Studio generate_procedural_model creates editable primitives/attributes. Preserve the generator parameters and source separately; verify materials, collision/LOD, silhouette and map readability before publishing.
