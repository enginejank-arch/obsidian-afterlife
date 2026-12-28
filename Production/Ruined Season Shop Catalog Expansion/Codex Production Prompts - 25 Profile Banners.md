# RUINED SEASON — Codex Production Prompts: 25 Profile Banners

**Document ID:** RS-SHOP-BANNER-CODEX-001  
**Date:** 2026-12-27  
**Status:** Full artwork and UI-asset production handoff prompts — execution pending  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Selection:** RS-BANNER-001–025 — owner KEEP for final-shop curation  
**Companion worksheet:** [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Expansion - 25 Candidate Selection Pool]]  
**Companion design brief:** [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Visual Design and Asset Production Brief - 25 Concepts]]

## 1. Execution contract

Run the master prompt first in Codex with the actual RUINED SEASON repository open. These are complete 2D artwork and UI asset production prompts. Profile banners are intentionally static in the approved concept family: do not create runtime 3D character models or animated hazard effects for them. A 3D scene may be used only as an optional authoring/lighting aid or preview mockup, never as a substitute for the final 2D banner deliverable.

KEEP means retained for final-shop curation and detailed design. It is not final artwork approval, production acceptance or sale approval.

## 2. Master Codex prompt — build the complete banner art pipeline

You are the senior visual designer, environment concept artist, UI technical artist and asset-pipeline engineer for RUINED SEASON. Create 25 cohesive, production-ready profile banner artwork assets with editable source, reproducible exports, crop-safe variants and verified UI previews.

### Phase 0 — repository and UI reconnaissance
1. Inspect repository root, branch, instructions, worktree status and existing art/UI asset conventions.
2. Locate the actual profile card, player profile, loadout, inventory and catalog UI implementations.
3. Determine the real banner component aspect ratio, pixel density, responsive crops, avatar/name/badge overlays, safe areas, theme variants and supported device resolutions from source. Do not assume a 3:1 output is the final runtime ratio; use it as a master canvas only until actual UI geometry is confirmed.
4. Inspect texture/image formats, compression, color profiles, transparency policy, asset import conventions, source-control limits and build/export tooling.
5. Identify actual typography, approved font licensing, iconography, palette tokens and map art references.
6. Determine whether any current banner asset is animated; this expansion is static by design. Do not introduce animation without a separate approval.
7. Record measured image-memory/performance constraints and platform requirements from project evidence. If missing, report and propose tests.
8. Produce a source-linked reconnaissance report and an implementation plan before writing assets.

### Art direction
- Follow Ruined Season Art Direction Bible v1.0 (OD-061), map identities and approved material palette.
- Premium stylized Roblox environment art: authored forms, layered depth, strong broad value shapes, tactile materials, restrained atmosphere.
- Palette: charcoal, storm grey, muted teal, weathered green, ash grey, cool moonlight, restrained amber/ember and muted red.
- Maintain the visual distinction among all five canonical maps. No sixth map or additional Threat.
- Use original generic assets only. No copyrighted characters, real-world logos, unlicensed photography, protected agency insignia or copied artist styles.
- Do not use fake interface elements, readable system notices, false objective markers, warning indicators or misleading hazard states.
- Avoid excessive microtexture, tiny text, visual noise, high-frequency patterns, harsh bloom and low-contrast focal points.

### Required artwork deliverables per candidate
1. Editable layered source document in the verified authoring format.
2. High-resolution master artwork with source dimensions documented.
3. Production export(s) in the actual runtime format and verified compression/color profile.
4. Crop-safe responsive variants for each real profile UI breakpoint/aspect ratio discovered.
5. Thumbnail and small-size previews at actual UI display dimensions.
6. Light-theme and dark-theme UI composite previews.
7. Safe-area overlay and avatar/name/badge collision proof.
8. Grayscale/value hierarchy preview and contrast/accessibility report.
9. Asset manifest with stable CosmeticId, source/export paths, dimensions, color profile, format, tool/version, provenance/license, crop variants, checksum and QA status.
10. Reproducible export script or exact export instructions and rollback path.

### Layout and UI integration rules
- The center 60% must not be assumed safe automatically; derive the real safe area from the profile component. Keep essential focal content clear of avatar icon, username, title, badges and responsive UI overlays.
- Build a master composition with generous edge bleed, then derive crops from the actual UI's layout.
- Ensure legibility at mobile scale and after platform compression. Avoid essential meaning conveyed only by tiny detail or color.
- Support light and dark UI backgrounds without adding per-banner effects that change the profile component.
- Banners remain static images: no animated flames, lightning, smoke, flashing, parallax, sound or live hazard state.
- No personal data, usernames, account IDs, coordinates, legible maps, real addresses, copyrighted signage or trademarked branding.
- Avoid false claims of achievement, rank, mastery, ownership or role. These are decorative profile backdrops, not badges or titles.
- Do not add or alter the profile UI, catalog, ownership, inventory, shop, purchase, entitlement or grant systems unless the actual repository has an explicitly scoped integration task and the owner separately authorizes it.

### Production pipeline
- Create a reusable banner source template with correct document setup, layer groups, safe-area guides, crop guides and export presets.
- Use deterministic naming: RS-BANNER-###_<CanonicalName>.
- Organize sources, exports, previews, manifests and QA separately using repository conventions.
- Keep all source layers editable; do not deliver only flattened PNG/JPG.
- Validate export dimensions and formats automatically where possible.
- Produce image-diff or checksum evidence for reproducible exports.
- Never claim artwork is finished unless source and exported files exist and previews have been inspected.

### Testing and acceptance
- Actual profile UI integration at all supported breakpoints.
- Avatar/name/title/badge overlays and clipping.
- Light/dark UI contrast.
- Grayscale/value separation.
- Small-size mobile legibility.
- Compression artifacts and image-memory cost.
- Crop safety across device aspect ratios.
- Rights/provenance for every source element and font.
- No false gameplay/UI signals, text, logos or implied achievement.
- Owner visual approval remains separate from technical export QA.

## 3. Candidate-specific art prompts and build instructions

For each banner, create a complete layered artwork source, high-resolution master, runtime export, responsive crops, thumbnail, UI composites, grayscale proof, manifest and QA report.

### RS-BANNER-001 — Junction After Hours
Compose a quiet dispatch-window silhouette in the Junction at late night. Use charcoal structure, muted teal practical light and a small warm interior focal point. Keep the center crop calm and leave UI-safe negative space.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-002 — The Hollow Canopy
Layer the Hollow Forest canopy above a narrow empty trail, with wet bark, weathered green and cool stone values. No Warden silhouette, eyeshine, tracking traces or misleading path markers.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-003 — Rookery in Ruins
Show the abandoned Rookery midway facade with closed ride silhouettes and weathered bunting. Keep ride geometry static and avoid Bellman-like silhouettes or fake active attractions.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-004 — Ashglass Shift
Depict the Ashglass Foundry roofline against an ash-grey sky with restrained warm furnace windows. Avoid bright glow, sparks or shapes that resemble active attack cues.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-005 — Valley Pressure
Use a broad storm shelf over the Forgotten Valley basin, with legible high ground and settlement depth. Do not depict a specific live hazard boundary or forecast state.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-006 — Cinderline Horizon
Show the Cinderline Ridge profile at a restrained ember horizon. Keep firebreak and ridge forms legible; no active flamefront or warning-marker imitation.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-007 — Last Known Route
Create a folded survey-map texture with an abstract, non-functional route line. No legible coordinates, map labels, objective markers or usable navigation information.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-008 — County Signal
Place a weathered relay mast against an overcast sky, with clear silhouette and muted teal/charcoal palette. No signal beams, UI waves or communication-status cue.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-009 — Shelter Lights
Show a small cluster of warm shelter windows within a dark, weathered settlement. Avoid implying a current safe zone, extraction point or active objective.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-010 — The Empty Platform
Create a strong horizontal composition of an abandoned rail platform receding into distance. No readable station names, directional signs or false exit cues.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-011 — Rain on Glass
Use a rain-streaked pane with softly blurred industrial practical lights behind it. Preserve contrast and avoid excessive high-frequency droplets or strobing.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-012 — Forest Perimeter
Show a faded perimeter fence disappearing into trees. Do not include warning text, trap silhouettes, active boundaries or a readable route.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-013 — Midway Ticket Wall
Build layered torn-ticket shapes and faded fairground paper textures. All ticket faces remain blank or abstract; no readable text, currency or UI.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-014 — Brass and Velvet
Compose aged brass detail against dark fairground fabric, using tactile material contrast and restrained highlights. No extra bells or Bellman prop imitation.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-015 — Foundry Blueprints
Use abstract technical linework on soot-dark paper, with large readable shapes and no legible schematics, measurements or functional machine instructions.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-016 — Oxide Layers
Create a material-study composition of weathered iron, concrete and rust with clear broad forms. Avoid excessive microtexture and hazard-like red/orange indicators.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-017 — Floodline Marker
Show a water-stained concrete marker as environmental storytelling, not a live gauge. No numbers, level marks that imply current flood depth or warning iconography.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-018 — Cloud Shelf
Layer broad storm clouds over distant high ground in the Forgotten Valley palette. No lightning flashes, rain streaks that obscure UI or live forecast signal.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-019 — Dry Ridge Grass
Show wind-shaped dry grass and muted late-season light along Cinderline Ridge. No animated wind effect or fuel-state indicator.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-020 — Firebreak
Compose an elevated view of ridge firebreak geometry and terrain separation. Do not depict an active fireline, safe/unsafe state or tactical route guidance.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-021 — Field Notes
Arrange a weathered notebook, pencil marks and abstract diagrams. No readable handwriting, personal data, objectives or usable gameplay clue.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-022 — Search Grid
Use topographic grid lines and faded field markings as abstract graphic language. No coordinates, active search ping, map legend or objective icon.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-023 — Night Watch
Show an empty road disappearing into charcoal-blue distance, with restrained cool moonlight. Avoid character silhouettes or threat-like shapes.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-024 — The Long Walk
Place one small distant Survivor silhouette on a broad empty road, block-proportioned and generic. No identifiable character, threat, chase, gameplay state or implied player identity.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

### RS-BANNER-025 — No Safe Season
Create a unified five-map environmental collage: Hollow Forest, Rookery Fairgrounds, Ashglass Foundry, Forgotten Valley and Cinderline Ridge. Use consistent scale and palette; do not depict a sixth map or imply a new threat.

**Build instruction:** Produce a polished static profile banner with strong large-scale composition, intentional negative space, crop-safe focal placement and coherent material/lighting treatment. Use only original or licensed artwork. Do not add legible text, UI, active hazard cues or animation. Deliver editable layered source, verified export(s), real-component crop variants, small-size previews, light/dark composites, grayscale proof, provenance manifest and validation report.

## 4. Shared QA acceptance checklist

- [ ] Actual profile component and responsive crop requirements verified.
- [ ] Editable layered source present.
- [ ] Runtime export and dimensions verified.
- [ ] Crop-safe variants generated from actual UI geometry.
- [ ] Avatar/name/title/badge overlays do not obscure the focal composition.
- [ ] Light/dark UI previews checked.
- [ ] Grayscale and small-mobile readability checked.
- [ ] Compression and memory cost measured.
- [ ] No fake UI, hazard cue, achievement claim, logo or personal data.
- [ ] Static presentation preserved; no unapproved animation.
- [ ] Source rights/provenance and font licenses recorded.
- [ ] Manifest, checksums, previews and export instructions present.
- [ ] Owner visual approval recorded separately from technical validation.

## 5. Release boundary

Do not add banners to a live paid catalog. Do not set prices, Product IDs, grant definitions or acquisition routes. Keep CommerceEnabled=false and MonetizationCatalog empty. Selection KEEP is not final artwork approval, production acceptance or sale approval.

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

## Image dependency, UI export and asset permission check

A banner's source artwork and Roblox Image asset are separate records. Register the editable source path/hash, exported dimensions/crop variants, actual Roblox image asset ID, owner, moderation, privacy/access and exact target UniverseId permission. Asset Privacy affects default access only for newly created Images/Decals/Meshes; it is not retroactive. Restricted child images or texture assets need permission for the target experience. Test in an isolated development universe before any production grant, because Restricted game permission is permanent.

The banner must fail back to a neutral placeholder if the image is missing/denied. Do not embed critical instructions, gameplay cues or text-only information in the image. No source export or local preview is an uploaded/published runtime image.
