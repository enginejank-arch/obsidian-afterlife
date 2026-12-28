# RUINED SEASON — Codex Design and Asset-Build Prompts: 30 Survivor Outfits

**Document ID:** RS-SHOP-SURV-CODEX-001  
**Date:** 2026-12-27  
**Status:** Codex execution prompts — design/implementation handoff only  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Authority:** `Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md`  
**Selection state:** All 30 candidates remain REVISE; none are approved for sale.

## 1. How to use this pack

Run the **Master Codex Prompt** first in the actual RUINED SEASON development repository. Then run one numbered outfit prompt at a time, or in small batches after the shared asset pipeline has passed validation.

Codex must inspect the repository before changing anything. It must discover the actual engine, project structure, avatar rig, asset conventions, build scripts, export path and test framework. It must not invent file paths, rig names, numeric dimensions, asset IDs, Product IDs, prices or production APIs.

If the repository does not contain a 3D authoring pipeline, Codex should create a clearly isolated, reproducible Blender-Python source workflow only if Blender is available in the environment. Otherwise it must produce the scripts and exact run instructions without claiming that a model was rendered or exported. Do not substitute flat UI mockups or descriptive markdown for 3D assets.

## 2. Master Codex Prompt — run first

You are the senior technical artist and Roblox character-pipeline engineer for **RUINED SEASON**, a premium stylized asymmetric survival-horror experience.

Your task is to build a safe, repeatable pipeline for the 30 Survivor outfit candidates listed in this prompt pack. Treat the linked production modeling pack and project art bible as design authority. First inspect the repository and report:
1. Engine/toolchain and version evidence.
2. Actual Survivor rig(s), body proportions, attachment conventions and shipped animation assets.
3. Existing character clothing, mesh, texture, material, import/export and folder conventions.
4. Available build/test/render tools and their exact commands.
5. Constraints or missing inputs that prevent a valid asset build.

Do not overwrite existing project systems. Propose a minimal implementation plan, then implement only within an isolated, clearly named outfit asset workspace. Preserve existing project architecture and conventions.

### Visual direction

- Premium stylized Roblox; block-proportioned avatars; authored, clean geometry; tactile but restrained materials.
- Strong silhouette and value separation at normal gameplay camera distance and mobile scale.
- Palette: charcoal, storm grey, muted teal, weathered green, ash grey, cool stone, restrained amber and muted red.
- Practical, believable survivor clothing. No photorealistic human anatomy, noisy grunge, excessive micro-detail, glossy tactical armor or overbuilt accessories.
- All wear, stains, patches and reflective-looking details are cosmetic only.

### Technical requirements

- Use the actual production rig and animation set when present. Never guess R6/R15 or project-specific dimensions.
- Prefer stable geometry and baked detail; no runtime cloth simulation unless the existing project explicitly supports and approves it.
- Keep overlays shallow and attached. Avoid floating geometry, dangling props, swinging straps, collision changes or camera-catching protrusions.
- Preserve face visibility, team readability and limb articulation.
- Outfit geometry must not alter hitboxes, collision, movement, stealth, visibility, detection, sound, stamina, damage, objective speed, interaction range or counterplay.
- No scripts that grant gameplay effects. No monetization code, shop entries, Product IDs, prices, unlocks or inventory grants.
- Use original generic markings. No real agency seals, protected medical emblems, copied logos or unlicensed third-party designs.
- Make source assets editable and reproducible. Keep generation scripts, source scenes, textures, exports, manifests and preview evidence separated.
- Do not claim a build, render, import or test passed unless the command was actually run and its output inspected.

### Required pipeline deliverables

Create:
- A shared, reusable outfit base/template matched to the discovered production rig.
- A consistent per-outfit source folder and manifest.
- Deterministic build/export scripts with documented prerequisites and commands.
- Material/texture source files and exported runtime assets.
- Front, back, left, right and three-quarter previews for each built outfit.
- Animation QA captures or a precise uncompleted QA checklist where runtime capture is unavailable.
- A validation report listing completed, blocked and unverified gates.

Use the naming pattern `RS-SURV-###_<CanonicalName>`. Do not silently rename IDs. If source rig, animation clips, exporter or engine integration is unavailable, stop at the last verifiable stage and document the blocker.

### Acceptance gates

A candidate is not complete until:
1. Source scene/model and runtime export are present.
2. Actual rig fit is verified.
3. Idle, walk, run, crouch, jump, interaction and hit/reaction deformation are checked where those animations exist.
4. Five V1 maps are checked: The Hollow Forest, Rookery Fairgrounds, Ashglass Foundry, The Forgotten Valley and Cinderline Ridge.
5. Mobile scale, grayscale/value separation, reduced-effects and low-graphics readability are checked.
6. Cosmetic-only behavior is verified.
7. Provenance, creator, version and rights are recorded.
8. Owner review remains explicitly separate from technical completion.

Do not mark any outfit KEEP or sale-approved. The current owner decision for all 30 is REVISE.

## 3. Individual Codex design prompts

Each prompt below is intended to be appended to the Master Prompt context. Build only the specified canonical candidate. Use the actual rig and shared pipeline discovered by the Master Prompt.

### RS-SURV-001 — Reclaimed Field Uniform
Create a practical reclaimed field uniform: boxy weathered-olive overshirt over a charcoal base shirt, straight utility trousers, two flat chest pockets and restrained elbow repair panels. Use shallow layered torso geometry and authored large folds; keep pockets and patches flush. Use washed canvas and matte cotton with stone/charcoal value separation. No backpack, dangling tools, tactical armor or camouflage. Produce a distinctive front/back silhouette without excessive bulk.

### RS-SURV-002 — Evacuation Crew Jacket
Create a short storm-grey response jacket with a restrained shoulder yoke, simple collar, dark work trousers, narrow dull reflective-looking piping and one generic sleeve ID tab. Piping must be non-emissive and must not improve visibility. Model the yoke and collar as shallow, clean panels; use woven matte fabric and oxidized fastener details. No real emergency-service insignia, agency logos, rescue equipment or protective-stat implication.

### RS-SURV-003 — Weatherproof Salvage Kit
Create a compact muted-teal/slate weather shell over a visible faded mid-layer, with a low-profile attached hood, reinforced cuffs and two repair patches. The hood must preserve head clearance and face readability through the actual animation set. Use matte crinkled shell and repaired canvas, with restrained folds. No loose straps, oversized pack, flotation gear, face covering or movement benefit.

### RS-SURV-004 — Junction Night Shift
Create a dark utility overshirt with an open collar, narrow chest panel, small generic shift patch, button row and straight trousers. Establish clear charcoal-versus-muted-teal value separation so the torso does not collapse into a black silhouette. Keep the chest panel and patch flat; use washed twill and dull fasteners. No readable personal data, real employer branding, tools or tactical styling.

### RS-SURV-005 — Surveyor's Layer
Create a mid-thigh blocky field coat with a contrasting cool-stone inner collar, simplified split hem, flat map-pocket flap motifs and straight field trousers. Coat panels should read as one coherent garment, not floating plates. Verify hem clearance during locomotion and crouch. Use weathered khaki canvas, forest-green details and restrained lining contrast. No separate map prop, dangling accessories or oversized pockets.

### RS-SURV-006 — Foundry Shift Gear
Create a heavy work shirt with an integrated apron-like lower-front panel, reinforced cuffs and knee patches, and soot-dark trousers. The apron panel is fabric, not armor or a protective plate. Use dark iron-grey canvas, ash staining and a restrained rust-brown accent; heat discoloration must not glow. Keep the lower panel clear of leg animation. No flames, sparks, furnace parts, tools or damage-resistance cues.

### RS-SURV-007 — Fairground Groundskeeper
Create a faded fairground maintenance shirt with a practical rolled-cuff treatment, stitched chest pocket, small original staff patch and dark work trousers. The design should feel like a former groundskeeper, not a performer. Use aged canvas, washed burgundy thread, faded cream and charcoal. Avoid all clown, jester, ringmaster, mascot and costume cues. No copied fairground logos or novelty accessories.

### RS-SURV-008 — Forest Ranger Remnant
Create a muted weathered-green field jacket with a simple storm flap, flat chest pockets, shoulder seam and small abstract generic ranger patch, paired with brown-grey trousers. Use damp-weather canvas and worn cotton. Keep the design grounded and utilitarian. No leaf clusters, ghillie mesh, antlers, camouflage pattern, real park-service insignia or stealth advantage.

### RS-SURV-009 — Valley Relay Technician
Create a two-tone utility jacket with faded slate and muted-teal panels, a small stitched relay-grid motif on the chest and a compact clean beltline. Use shallow panel geometry and printed fabric graphics. No antenna, radio, signal glow, functional device, interactive UI or communication advantage. Keep the motif legible at mobile scale without fine-line noise.

### RS-SURV-010 — Ridge Firewatch Coat
Create a short charcoal firewatch coat with a raised fabric collar, two clean front panels, soot-worn hem mask, small abstract firewatch patch and a restrained burnt-orange seam tab. Use ash-grey wear and matte canvas. The orange accent must remain non-emissive. No flames, smoke, heat shield, fire agency insignia or fire resistance.

### RS-SURV-011 — Floodline Wader Set
Create a practical fitted bib-overall visual integrated with straight trousers, flush shoulder straps, short waterproof jacket and subtle lower-leg waterline stains. Use matte rubberized fabric in river-grey, muted teal and stained stone. Keep straps flush and deformation-safe. No oversized boots, flippers, flotation devices, water traversal benefit or buoyancy implication.

### RS-SURV-012 — Salvage Depot Coveralls
Create a one-piece faded-navy work coverall with a clear waist seam, simple collar and front closure, reinforced knee overlays and two empty flat tool-loop details. Keep tool loops flush and empty. Use dusty-grey panels and worn brass-colored snaps. No held tools, functional storage, swinging attachments or utility advantage.

### RS-SURV-013 — Dispatch Officer's Coat
Create a practical structured charcoal coat with a short back hem, controlled front opening, flat document-pocket panel, paper-beige lining and small blank ID tab. It should read as administrative workwear, not an authority uniform. Keep the hem animation-safe. No trailing tails, official seals, readable personal information, badge of authority or swinging lanyard.

### RS-SURV-014 — Cold Front Insulation
Create a compact insulated storm-grey jacket with broad fabric collar, shallow quilt channels, simple cuff/hem bands and straight winter trousers. Use matte padded fabric and desaturated blue-grey/off-white wear. Keep padding shallow so the avatar silhouette and hitbox remain unchanged. No large hood unless separately supported by the actual rig, no snow camouflage and no cold-resistance effect.

### RS-SURV-015 — Last Watch Outfit
Create a restrained dark overshirt and work-pants set with a single asymmetric repaired shoulder panel and a contrasting undershirt edge. Use soft charcoal cotton, faded black denim and weathered olive repair fabric. Preserve readable value separation in low light; avoid all-black collapse. No tactical armor, bulky accessories, stealth cues or dramatic silhouette additions.

### RS-SURV-016 — Rainline Courier
Create a short dark-slate waterproof jacket with a diagonal courier seam motif, compact collar, muted-teal seam tape and a small flat hip-pouch shape integrated into the garment. The pouch must not swing or imply storage. Use matte shell fabric and worn grey details. No courier bag, loose strap, speed cue, extra storage or mobility advantage.

### RS-SURV-017 — County Search Team
Create a weathered-olive field shirt with a low-profile utility vest overlay, reinforced trousers and one restrained muted-orange shoulder identifier. Keep the vest shallow with broad arm clearance and clean shoulder deformation. Use stone-grey and canvas materials. No copied rescue insignia, high-visibility/emissive trim, rescue tools or protective-stat implication.

### RS-SURV-018 — Abandoned Camp Outfit
Create an open-front faded flannel overshirt over a dusty-cream tee, with one or two flat trouser repair patches. Use a broad, low-contrast rust/forest-grey check that remains stable at mobile scale and does not shimmer or moiré. The look should feel abandoned and lived-in, not costume-like. No dangling camping props, backpacks or exaggerated plaid.

### RS-SURV-019 — Night-Route Hoodie
Create a compact charcoal hoodie beneath a sleeveless washed-graphite utility shell, with a clean attached hood, visible shirt hem and narrow non-emissive grey piping. Preserve face visibility and head clearance. Keep the shell shallow and sleeves clearly articulated. No face-obscuring hood, glow, reflective visibility advantage or tactical armor.

### RS-SURV-020 — Utility Lineworker
Create a short faded-navy insulated work jacket with a simple waist seam, integrated glove-cuff details, muted safety-yellow stitch marks and straight work trousers. Keep cuff geometry integrated with the sleeves. No climbing harness, tool belt, electrical effects, cable props, gloves that interfere with hand animation or electrical resistance.

### RS-SURV-021 — Emergency Shelter Volunteer
Create a relaxed washed-denim-blue overshirt with rolled-cuff treatment, simple chest pocket, small generic fabric volunteer tab and warm-grey trousers. The tab must be original and non-medical. Use faded cream cotton details. No protected medical/rescue symbols, official agency insignia, supplies, equipment or authority cues.

### RS-SURV-022 — Quarry Hauler
Create a dusty short work jacket with a broad collar, reinforced lower-front fabric panel, chalk-dust wear mask and heavy straight trousers. Use quarry grey, muted brown and matte canvas. Keep the panel flexible-looking and shallow; it is not stone armor. No mining helmet, oversized apron, tools, stone plates or durability implication.

### RS-SURV-023 — Backcountry Medic
Create a compact weathered-olive field jacket with two shallow flat pouch motifs, clean trousers and a tiny original brick-red stitch tab. Use a cross-free graphic language and generic non-clinical markings. No protected medical emblem, visible medical tools, functional pouches, healing bonus, storage or support ability.

### RS-SURV-024 — Signal Hill Operator
Create a storm-grey weatherproof vest over a clearly visible muted-teal long-sleeve base, with a subtle printed topographic contour motif and plain collar. Keep the vest low-profile and the contour graphic broad enough for mobile readability. No antenna, radio, signal effect, active UI, communication advantage or dangling equipment.

### RS-SURV-025 — Boardwalk Custodian
Create a salt-worn blue-grey maintenance shirt over a faded-cream undershirt, practical trousers and one small original aged staff patch. Add subtle salt-wear masks along lower edges. It should read as ordinary maintenance workwear, not a fairground performer costume. No novelty motifs, access credentials, copied insignia or props.

### RS-SURV-026 — Ashfall Drifter
Create a layered ash-grey coat with compact raised collar, dark underlayer, repaired hem panels and an integrated scarf-like neck insert built into the garment. No loose scarf tails. Use dry matte ash grey, charcoal and weathered stone with strong value separation. No face covering, particle effects, smoke, glow or survival-stat implication.

### RS-SURV-027 — River Survey Crew
Create fitted bib-overall styling integrated into the torso/trouser waist, flush chest straps, short-sleeve base, rolled-cuff details and a small generic river-mark patch. Use muted river blue, wet stone grey and faded khaki. No flotation gear, wading advantage, dangling measuring equipment or functional tools.

### RS-SURV-028 — Timber Crew Flannel
Create a heavy muted-forest checked overshirt with open collar, worn-indigo straight trousers and restrained bark-brown repair details. Keep the plaid broad and low-contrast to avoid mobile moiré. Add integrated glove-cuff styling only; no loose gloves. No axe, lumber props, caricature lumberjack styling or exaggerated high-contrast pattern.

### RS-SURV-029 — Winter Road Warden
Create a compact storm-grey insulated parka with shallow quilting, cold-stone panels, desaturated-blue details and frost-worn trouser texture. An optional low-profile knit cap may be modeled only as a separate accessory after actual head-attachment compatibility is confirmed. No snow camouflage, warmth stat, visibility penalty or oversized head silhouette.

### RS-SURV-030 — Junction Archive Clerk
Create a dusty-charcoal cardigan under a short low-profile utility vest, with paper-beige knit/lining detail, muted-teal thread and flat document-pocket shapes. Print any ID graphic directly onto fabric; do not add a swinging lanyard. No readable personal data, oversized papers, office props or interaction-speed benefit.

## 4. Per-candidate output contract

For each candidate Codex actually builds, provide:
- `Source/`: editable native scene/model and generation source.
- `Textures/`: editable texture sources and material definitions.
- `Exports/`: runtime-ready export using the discovered project convention.
- `Previews/`: front, back, left, right and three-quarter images.
- `QA/`: rig/animation/map/readability test evidence and issue log.
- `Manifest.md`: canonical ID/name, source version, creator, toolchain, rig, attachments, materials, export paths, provenance/license and status.

Do not create empty placeholder files and call them deliverables. If a stage cannot run, mark it BLOCKED and explain the missing dependency.

## 5. Completion report format

Codex must finish with a concise table containing each canonical ID, build status, source path, export path, preview status, rig status, QA status and blockers. Separate **implemented**, **generated but unverified**, **blocked**, and **not started**. Report exact commands executed and relevant test output. Do not claim all 30 are done unless all 30 have real, inspectable source assets and evidence.

## 6. Governance and non-goals

This prompt pack authorizes design and technical asset work only within the selected production branch/workspace. It does not approve any outfit for sale, change owner decisions, create SKUs, set prices, create Roblox Product IDs, enable commerce, or populate the live MonetizationCatalog. All 30 remain REVISE until the owner explicitly reviews the resulting assets and separately closes the required approval gates.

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

## Studio AI model and animation generation — constrained candidate workflow

Codex may use Roblox Studio Assistant / Studio MCP generation tools for controlled candidate authoring only after the exact target Studio session and development place are verified.

For model/outfit work:
- Use one text prompt or one reference image per generate_mesh request; do not assume both inputs can be combined.
- A selected Part can serve as a temporary size/location bounding box. The generated mesh's actual pivot, scale, attachment locations, collision proxy and silhouette still require validation.
- The 10,000 triangle default is a generation default only, not the AFTERLIFE polycount target.
- Generated segmentation supports up to eight parts. Keep segments semantically useful; they must not change hitbox, collision, reach, role recognition or gameplay geometry.
- Procedural models have a quota of 50 per rolling 24-hour window; track generation operation, generator parameters and GeneratedFolder output separately from the final approved asset.
- One proof asset must pass rig/collision/LOD/permissions/Studio load before batch production.

For animation work:
- Current Studio generate_animation is standard R15 humanoid only, up to 10 seconds, and remains a Beta feature. Confirm Animation Generation is enabled.
- It cannot directly generate Advanced R15/custom/non-humanoid motion. R6 conversion creates R15 output and leaves the original R6 source intact.
- Review actual clips for knee/elbow artifacts, skinned-mesh stretching, body proportions, loop seams, interruption and emote pose safety.
- Save to Roblox after review; record actual cloud asset ID, group Creator, moderation, permission and version. A local generated preview is not a published animation.
- Do not treat generated animation or any marker as gameplay authority.

Asset publishing rules: AssetService:CreatePlatformContentAsync can create nested assets but is non-atomic and does not update source DataModel references. Follow the asset-ledger §9 protocol to reconcile partial child uploads before retrying; no blind re-publish.
