# RUINED SEASON — Survivor Outfit 3D Modeling Production Pack

**Document ID:** RS-SHOP-SURV-MODEL-001  
**Date:** 2026-12-27  
**Status:** Detailed modeling briefs for owner review — no approved assets, SKUs, prices or Product IDs  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Parent:** [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit Revision Design Brief - 30 Concepts]]  
**Selection authority:** [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit Expansion - 30 Candidate Selection Pool]]  
**Art authority:** [[Art/Ruined Season Art Direction Bible]]  
**Material authority:** [[Art/Ruined Season Material Palette and Damage-State Mapping]]

## 1. Scope and status

This production pack translates all 30 canonical Survivor outfit candidates into actionable 3D modeling briefs. It is a design/production handoff, not evidence that models have been built, imported, previewed or accepted. All 30 owner decisions remain **REVISE**. No concept is approved for sale.

Canonical IDs and names in the selection worksheet govern. The alternate prompt labels previously supplied for RS-SURV-021–030 are not adopted as renames or ID remappings.

## 2. Shared Roblox avatar and modeling standard

### 2.1 Rig-first workflow
- Model and fit against the actual production Survivor rig(s), not an assumed generic Roblox body. Confirm R6/R15 or project-specific rig support with engineering before authoring final attachment geometry.
- Establish one neutral reference pose and the shipped animation set before finalizing sleeves, coat hems, collars, hoods or optional headwear.
- Keep clothing construction modular where practical: torso layer, sleeve treatment, lower-body treatment and optional accessory. Do not split a continuous garment into visible floating pieces.
- Match the project's block-proportioned silhouette. Use authored geometry for large folds, collars and major panels; use textures/decals/normal detail for small stitching, stains, labels and seams.
- No dynamic cloth simulation is assumed. Prefer stable, deterministic geometry and baked surface detail.

### 2.2 Geometry and attachment
- Use shallow overlays for pockets, patches, yokes, vest fronts and reinforced panels. Avoid deep protrusions that catch camera framing or collide visually with arms.
- Sleeves must preserve arm articulation. Test shoulder, elbow and wrist deformation; no cuffs may detach, invert or visibly intersect the hand.
- Coat hems and apron-like panels must clear the leg envelope during idle, walk, run, crouch, jump, interaction and hit/reaction animations.
- Hoods and collars must preserve head clearance, face visibility and team recognition. Optional hats require a separate attachment/fit test and must not be assumed compatible across rigs.
- Avoid dangling straps, swinging lanyards, loose scarf tails, held props, large packs and tool harnesses unless separately approved and proven animation-safe.
- Use consistent pivots, attachment names and scale conventions from the active character pipeline; this document does not invent numeric dimensions or performance budgets.

### 2.3 Materials, texture and palette
- Use the project material palette and map identity standards. Keep roughness/material response restrained; avoid excessive metallic shine, emissive trim, transparent clutter or noisy grunge.
- Prioritize value separation before hue. Check each outfit in grayscale and at mobile gameplay scale.
- Surface wear is visual storytelling only. Rust, ash, waterline stains, frost, dirt, patches and reflective-looking trim must never communicate a gameplay state or create an advantage.
- Use original generic patches and markings. No real agency seals, protected medical emblems, copied logos, third-party costumes or unlicensed reference assets.
- Texture micro-detail must remain legible without moire or visual noise; use larger, authored shapes for mobile readability.

### 2.4 Required preview and QA
For every candidate, capture front, back, left, right and three-quarter views on the production rig. Capture neutral lobby lighting plus representative gameplay lighting from all five V1 maps: The Hollow Forest, Rookery Fairgrounds, Ashglass Foundry, The Forgotten Valley and Cinderline Ridge.

Run animation QA on idle, walk, run, crouch, jump, interaction, hit/reaction and every additional shipped Survivor state. Record clipping, intersections, attachment drift, animation deformation, texture shimmer, face/team readability and silhouette separation. Repeat at ordinary gameplay camera distance, mobile-scale presentation, reduced-effects and low-graphics settings.

### 2.5 Acceptance gates
- [ ] Owner approves the revised concept and final name.
- [ ] Actual rig compatibility and animation deformation pass.
- [ ] Five-map value/readability review passes.
- [ ] Mobile, reduced-effects and low-graphics review passes.
- [ ] Cosmetic-only verification confirms no change to hitboxes, collision, movement, stealth, visibility, detection, sound, stamina, damage, objective speed, interaction range or counterplay.
- [ ] Originality, provenance, license and usage rights are documented.
- [ ] Source model, texture files, creator, version, asset IDs and acceptance evidence are archived.
- [ ] Preview/icon/thumbnail/localization/accessibility gates pass.
- [ ] Separate owner decision closes KEEP/REVISE/REMOVE.
- [ ] Separate commercial approval occurs before any SKU, ProductId or price is considered.

## 3. Per-outfit modeling briefs

### RS-SURV-001 — Reclaimed Field Uniform
**Modeling silhouette:** Boxy overshirt, charcoal base shirt, straight utility trousers.

**Mesh and construction plan:** Separate torso overshirt shell from base layer using shallow layered geometry; elbow patch panels; two flat chest pockets; simple cuff and hem seams.

**Material and texture plan:** Washed canvas for overshirt, matte cotton base, low-roughness webbing accents; weathered olive, charcoal, stone.

**Fit and safety constraints:** Patch geometry follows elbow bend without floating; no pack or dangling tools.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-002 — Evacuation Crew Jacket
**Modeling silhouette:** Short storm-grey response jacket, restrained shoulder yoke, dark work trousers.

**Mesh and construction plan:** Jacket torso shell with shallow shoulder yoke color block; simple collar, sleeve ID tab, zipper seam and narrow piping as texture/decals.

**Material and texture plan:** Water-resistant woven fabric, dull reflective piping (non-emissive), oxidized zipper; storm grey, muted amber.

**Fit and safety constraints:** Reflective strip must not emit light or increase visibility; avoid agency logos.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-003 — Weatherproof Salvage Kit
**Modeling silhouette:** Compact hooded shell, patched mid-layer, reinforced cuffs and trousers.

**Mesh and construction plan:** Low-profile attached hood with clear head clearance; outer shell torso, visible undershirt collar, cuff overlays and two shallow repair patches.

**Material and texture plan:** Crinkled matte shell, faded knit, repaired canvas; slate, muted teal, dirty off-white.

**Fit and safety constraints:** No loose straps, bulky kit, simulated flotation or movement effects.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-004 — Junction Night Shift
**Modeling silhouette:** Dark utility overshirt, narrow chest panel, shift mark, straight trousers.

**Mesh and construction plan:** Two-layer torso with open collar, narrow chest panel, stitched shift patch, button row and restrained seam lines.

**Material and texture plan:** Washed charcoal twill, faded teal thread, dull metal fasteners.

**Fit and safety constraints:** Maintain arm/torso value separation; no black-on-black material merge.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-005 — Surveyor's Layer
**Modeling silhouette:** Mid-thigh blocky field coat, contrasting inner collar, straight field trousers.

**Mesh and construction plan:** Coat front panels and back panel with simplified split hem; inner collar; shallow map-pocket flap motifs; no separate map prop.

**Material and texture plan:** Weathered khaki canvas, cool stone lining, forest-green details.

**Fit and safety constraints:** Coat hem must clear legs during walk/run; pocket flaps remain flush.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-006 — Foundry Shift Gear
**Modeling silhouette:** Heavy work shirt, integrated apron-like lower panel, soot-dark trousers.

**Mesh and construction plan:** Work shirt torso with integrated lower-front apron panel; shallow seam bands; reinforced cuff and knee patches; no protective plates.

**Material and texture plan:** Dark iron-grey canvas, ash staining, rust-brown accent; non-glowing heat discoloration.

**Fit and safety constraints:** No flame, sparks, armor thickness, heat shield or damage-state implication.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-007 — Fairground Groundskeeper
**Modeling silhouette:** Faded maintenance shirt, rolled sleeve treatment, dark work trousers.

**Mesh and construction plan:** Short-sleeve work shirt or rolled-cuff sleeve mesh variant; small original staff patch; stitched chest pocket; subtle seam wear.

**Material and texture plan:** Aged canvas, washed burgundy thread, faded cream insignia, charcoal.

**Fit and safety constraints:** No clown/jester/ringmaster cues; patch original, generic and low contrast.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-008 — Forest Ranger Remnant
**Modeling silhouette:** Muted green field jacket, storm flap, brown-grey trousers.

**Mesh and construction plan:** Simple jacket shell with storm-flap front, shoulder seam, flat chest pockets and small abstract ranger patch.

**Material and texture plan:** Damp-weather canvas, worn cotton, matte buttons; weathered green, bark brown, charcoal.

**Fit and safety constraints:** No leaf clusters, ghillie mesh, antlers or camouflage pattern.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-009 — Valley Relay Technician
**Modeling silhouette:** Two-tone utility jacket, small relay-grid motif, compact beltline.

**Mesh and construction plan:** Jacket with muted teal side/upper panels; stitched grid motif on chest; shallow belt seam; no radio/antenna mesh.

**Material and texture plan:** Faded slate, muted teal, weathered grey hardware.

**Fit and safety constraints:** No antenna, active UI, radio prop or signal glow.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-010 — Ridge Firewatch Coat
**Modeling silhouette:** Short firewatch coat, raised fabric collar, soot-worn hem, narrow ember seam tab.

**Mesh and construction plan:** Short coat torso with raised collar, two front panels, hem wear mask and small abstract firewatch patch.

**Material and texture plan:** Charcoal canvas, ash-grey wear, burnt-orange stitching.

**Fit and safety constraints:** No flames, glowing trim, smoke, heat protection or real fire agency insignia.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-011 — Floodline Wader Set
**Modeling silhouette:** Fitted bib-overall style trousers, short waterproof jacket, waterline stains.

**Mesh and construction plan:** Bib front integrated into trouser torso/waist section; shoulder straps modeled flush to torso; short shell jacket; stain mask at lower legs.

**Material and texture plan:** Matte rubberized fabric, river-grey, muted teal, stained stone.

**Fit and safety constraints:** No oversized boots, flippers, buoyancy accessories or water movement advantage.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-012 — Salvage Depot Coveralls
**Modeling silhouette:** One-piece coverall, clear waist seam, reinforced knees, flat tool loops.

**Mesh and construction plan:** Single coverall body texture/mesh with collar, front closure, two empty flat tool-loop details and knee overlays.

**Material and texture plan:** Faded navy twill, dusty grey panels, worn brass snaps.

**Fit and safety constraints:** Loops must remain empty and flat; no held tools or functional storage.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-013 — Dispatch Officer's Coat
**Modeling silhouette:** Structured practical coat, short back hem, document pocket panel, plain ID tab.

**Mesh and construction plan:** Coat with controlled front opening, shorter back hem, flat document-pocket panel and small blank ID tab; simple trousers.

**Material and texture plan:** Weathered charcoal wool-like fabric, paper beige lining, muted teal thread.

**Fit and safety constraints:** No trailing tails, readable personal data, official seal or authority cue.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-014 — Cold Front Insulation
**Modeling silhouette:** Compact insulated jacket, broad collar, shallow quilt channels, straight winter trousers.

**Mesh and construction plan:** Padded torso with shallow quilt-channel normal/texture detail; broad collar; simple cuff and hem bands; optional low-profile hood only if approved.

**Material and texture plan:** Matte padded fabric, storm grey, dull blue-grey, off-white wear.

**Fit and safety constraints:** Keep padding shallow; no large hood, snow camouflage or cold resistance.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-015 — Last Watch Outfit
**Modeling silhouette:** Minimal dark overshirt and work pants, repaired shoulder panel, contrasting undershirt edge.

**Mesh and construction plan:** Simple overshirt with single asymmetric shoulder repair patch; contrasting undershirt collar/hem; clean trouser silhouette.

**Material and texture plan:** Soft charcoal cotton, faded black denim, weathered olive patch.

**Fit and safety constraints:** Avoid full-black value collapse; no tactical armor or extra silhouette bulk.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-016 — Rainline Courier
**Modeling silhouette:** Short waterproof jacket, diagonal courier seam, small flat hip-pouch shape.

**Mesh and construction plan:** Diagonal seam motif integrated into jacket texture; hip pouch represented as shallow attached panel, not swinging bag; compact collar.

**Material and texture plan:** Dark slate shell, muted teal seam tape, worn grey fabric.

**Fit and safety constraints:** No strap physics, swinging bag, extra storage or speed/mobility implication.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-017 — County Search Team
**Modeling silhouette:** Field shirt, light utility vest, muted-orange shoulder identifier, reinforced trousers.

**Mesh and construction plan:** Vest as shallow torso overlay with broad arm clearance; small original shoulder tab; knee reinforcement panels.

**Material and texture plan:** Weathered olive, stone grey, restrained safety orange.

**Fit and safety constraints:** No copied rescue insignia or high-visibility/emissive advantage.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-018 — Abandoned Camp Outfit
**Modeling silhouette:** Open flannel overshirt, faded tee, patched straight trousers.

**Mesh and construction plan:** Open-front shirt with broad low-contrast check texture; undershirt visible at collar; one or two flat trouser patches.

**Material and texture plan:** Soft checked cotton, faded rust, forest-grey, dusty cream.

**Fit and safety constraints:** Check scale must read on mobile without moire; no dangling camping props.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-019 — Night-Route Hoodie
**Modeling silhouette:** Compact hoodie under sleeveless utility shell, clean hood, narrow grey piping.

**Mesh and construction plan:** Hood attached to upper torso with head clearance; sleeveless shell overlay; visible shirt hem; subtle piping as texture.

**Material and texture plan:** Charcoal fleece, washed graphite, dull silver-grey piping.

**Fit and safety constraints:** Hood cannot obscure face/team read; piping non-emissive.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-020 — Utility Lineworker
**Modeling silhouette:** Short insulated work jacket, belt seam, glove-cuff details, no tool harness.

**Mesh and construction plan:** Jacket with simple waist seam and cuff overlays integrated to sleeves; subtle safety-yellow stitch marks; straight work trousers.

**Material and texture plan:** Faded navy, weathered khaki, muted safety-yellow thread.

**Fit and safety constraints:** No climbing equipment, tool props, electrical effects or resistance.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-021 — Emergency Shelter Volunteer
**Modeling silhouette:** Plain overshirt, rolled-cuff construction, small volunteer tab, straight trousers.

**Mesh and construction plan:** Relaxed overshirt with rolled cuff geometry/texture, simple chest pocket, small generic fabric tab.

**Material and texture plan:** Washed denim-blue, warm grey, faded cream cotton.

**Fit and safety constraints:** Volunteer mark generic; no medical/rescue authority or protected symbols.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-022 — Quarry Hauler
**Modeling silhouette:** Dusty short work jacket, reinforced lower front, heavy straight trousers.

**Mesh and construction plan:** Short jacket with reinforced lower-front panel and broad collar; dust mask across lower torso/legs; simple boot-top cuff.

**Material and texture plan:** Chalk-dusted canvas, quarry grey, muted brown.

**Fit and safety constraints:** No stone armor, mining helmet, oversized apron or durability implication.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-023 — Backcountry Medic
**Modeling silhouette:** Compact field jacket, two flat medical-pouch motifs, cross-free stitch tab, clean trousers.

**Mesh and construction plan:** Field jacket with two shallow pouch panels and a small original cross-free red tab; no loose equipment.

**Material and texture plan:** Weathered olive, canvas tan, restrained brick red.

**Fit and safety constraints:** No protected medical emblem, visible tools, healing bonus or extra storage.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-024 — Signal Hill Operator
**Modeling silhouette:** Weatherproof vest over long-sleeve base, topographic contour motif.

**Mesh and construction plan:** Vest as low-profile torso overlay; long sleeves remain clearly separated; contour pattern printed on fabric; plain collar.

**Material and texture plan:** Storm grey, muted teal, faded green.

**Fit and safety constraints:** No antenna, radio prop, signal effect or communication advantage.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-025 — Boardwalk Custodian
**Modeling silhouette:** Faded maintenance shirt, thin undershirt, practical trousers, aged staff patch.

**Mesh and construction plan:** Short-sleeve shirt layered over undershirt; flat original staff patch; subtle salt-wear mask on lower edges.

**Material and texture plan:** Salt-worn blue-grey, faded cream, oxidized brown.

**Fit and safety constraints:** No novelty fairground costume, access cue or copied insignia.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-026 — Ashfall Drifter
**Modeling silhouette:** Layered dust-grey coat, compact raised collar, repaired hem, integrated scarf-like neck insert.

**Mesh and construction plan:** Coat torso with compact collar insert built into neck geometry; repaired hem panels; no loose scarf mesh; dark underlayer.

**Material and texture plan:** Ash grey, charcoal, weathered stone, dry matte surfaces.

**Fit and safety constraints:** No face covering, scarf tails or particle effects.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-027 — River Survey Crew
**Modeling silhouette:** Fitted bib-overall styling, short-sleeve base, rolled cuffs, river-mark patch.

**Mesh and construction plan:** Bib panel integrated to torso/trouser waist; straps flush to chest; short sleeve base; simple rolled cuff details.

**Material and texture plan:** Muted river blue, wet stone grey, faded khaki.

**Fit and safety constraints:** No flotation gear, wading benefit or dangling measuring equipment.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-028 — Timber Crew Flannel
**Modeling silhouette:** Heavy checked overshirt, open collar, reinforced denim trousers, glove-cuff details.

**Mesh and construction plan:** Overshirt with broad low-contrast check texture, open collar and cuff panels; denim-style trouser wear masks.

**Material and texture plan:** Muted forest check, worn indigo, bark brown.

**Fit and safety constraints:** No caricature, axe, loose gloves or exaggerated high-contrast plaid.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-029 — Winter Road Warden
**Modeling silhouette:** Compact insulated parka, optional low-profile knit-cap, frost-worn trouser panels.

**Mesh and construction plan:** Parka torso with shallow quilting, restrained collar; optional cap as separate cosmetic accessory only after attachment QA; frost-wear texture.

**Material and texture plan:** Cold stone, storm grey, desaturated blue.

**Fit and safety constraints:** No snow camouflage, warmth stat or visibility penalty; cap must not alter head silhouette excessively.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.

### RS-SURV-030 — Junction Archive Clerk
**Modeling silhouette:** Soft cardigan under short utility vest, document-pocket shapes, integrated faded ID graphic.

**Mesh and construction plan:** Cardigan torso with knit texture; shallow vest overlay; flat document pocket shapes; ID graphic printed on fabric, not a swinging lanyard.

**Material and texture plan:** Dusty charcoal, paper beige, muted teal.

**Fit and safety constraints:** No readable personal data, swinging lanyard, oversized papers or interaction-speed benefit.

**Required preview evidence:** Five-angle rig turntable, neutral pose, walk/run/crouch deformation, and mobile-scale screenshots across all five V1 map contexts.

**Current decision:** REVISE — concept only; not approved for production acceptance or sale.


## 4. Asset handoff manifest

Create one asset package per canonical ID. Each package must contain:
- Editable source scene/model and exported runtime asset.
- Texture/material source files and documented material assignments.
- Canonical ID and name in file metadata and asset manifest.
- Rig/attachment compatibility declaration.
- Five-angle preview renders and animation QA captures.
- Known issues, limitations, revision history and owner decision.
- Creator, source provenance, license/usage rights and asset IDs.

Suggested folder convention (not a claim that these folders/assets exist):
`SurvivorOutfits/RS-SURV-###_<CanonicalName>/Source/`, `Textures/`, `Exports/`, `Previews/`, `QA/`, `Manifest.md`.

## 5. Explicit non-goals

This pack does not create or approve actual 3D models, meshes, textures, Roblox asset IDs, prices, Product IDs, grant definitions, acquisition routes or live catalog entries. It does not enable commerce. The live MonetizationCatalog remains empty for these candidates until the existing owner, rights, implementation and release gates are independently satisfied.

**Collection status:** 30 revised modeling briefs authored; 30 owner decisions remain REVISE; 0 approved for sale.


## Codex execution prompts

The Codex-ready design and asset-build prompts for all 30 canonical Survivor outfits are maintained in [[Production/Ruined Season Shop Catalog Expansion/Codex Design and Asset-Build Prompts - 30 Survivor Outfits]]. These prompts operationalize this modeling pack; they do not change any owner decision or commercial approval status.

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

## Roblox asset class, mesh and animation export compatibility — 27 December 2026

Before authoring a Survivor outfit, Codex must confirm whether each piece is a game-only Model/MeshPart attached to the AFTERLIFE rig, an in-experience accessory, or a Roblox Marketplace avatar body/accessory. These asset classes have different export, attachment, rigging, budget, ownership and permission requirements. Do not choose a Marketplace avatar asset pipeline unless the owner/experience architecture calls for it.

Platform checks:
- General individual Meshes must meet Roblox's generic 20,000-triangle ceiling. Avatar body/accessory asset categories have their own separate budgets; do not apply the general ceiling as their approval budget or as the desired polygon budget.
- General geometry must be watertight, have no exposed holes/backfaces and non-zero volume; avoid N-gons where possible.
- Skinned rig export uses frozen bone transforms, scale 1/1/1, rotation 0/0/0, root at 0/0/0, no more than four influences per vertex and no Root-bone influence.
- If animation is included in an FBX mesh/model export, only one animation track is supported per export. Keep every animation clip as its own independently tracked asset.
- For group-owned target experiences, publish Animation Editor assets with the group selected in the Creator field. Local Animation Editor Save data is not a published cloud animation ID.
- Record geometry, texture dependencies, rig compatibility, animation IDs and each permission/runtime proof as separate asset ledger rows.

Do not treat these platform ceilings as the project's final polycount or runtime budget. Profile the approved rig and outfit family on representative devices; keep silhouettes and interaction/attachment points stable.

References: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §21 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

## Generated avatar and MaterialVariant compatibility boundary

Roblox Studio MCP can generate rigged/animatable R15 avatars and MaterialVariants, but these outputs are candidates only.
- A generated R15 avatar cannot silently replace the established Survivor block-proportioned rig. Compare skeleton hierarchy, proportions, scale, part names, joint setup, accessory attachments, animation and collision against the approved project rig.
- Treat generated avatar body/head/clothing as separate visual/rigging outputs; do not assume it has become a Marketplace body/accessory asset or cloud-published asset merely because it appears in Studio.
- Any outfit model must preserve the actual player rig and gameplay hitbox/collision. Do not add unapproved body proportions, reach, speed or role silhouette changes.
- Generated MaterialVariant results must be recorded as MaterialVariant instance/name plus base material/properties; they are not a numeric Roblox asset ID by themselves. Test on weathered wood, damp timber, oxidized metal, stained concrete, wet stone and other approved surfaces, with low graphics/mobile contrast review.
- Preserve generator source/parameters and generated output separately. A generated folder or local material variant is not a released reusable asset.

See [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §10.
