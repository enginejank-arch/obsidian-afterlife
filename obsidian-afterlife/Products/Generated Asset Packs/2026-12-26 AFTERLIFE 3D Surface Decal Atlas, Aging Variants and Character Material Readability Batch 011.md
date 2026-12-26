# AFTERLIFE — 3D Surface Decal Atlas, Aging Variants and Character Material Readability
**Batch:** 011  
**Date:** 2026-12-26  
**Status:** Vault-only model and surface design specifications; proposed, pending owner approval.  
**Parent references:** [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]], [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]], [[Art/AFTERLIFE Wave A Individual Model Design Sheets]], [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]  
**Scope:** Reusable static decal families, surface-aging variants, and character-versus-environment readability review assets for Forgotten Valley and Hollow Forest.

> This batch defines model, material and texture-art direction only. It does not create texture files, meshes, material instances, Roblox assets, scripts, runtime behavior or production approval. Exact texture dimensions, PBR values, color codes, shader settings, LODs, geometry budgets and device budgets remain TBD.

## 1. Design rules carried forward

- Silhouette and broad value grouping take priority over surface detail.
- The shared material families remain MAT-WOOD, MAT-METAL, MAT-CONCRETE, MAT-STONE, MAT-FABRIC, MAT-GLASS, MAT-POLYMER, MAT-ORGANIC and MAT-PAPER.
- Existing surface treatment vocabulary SURF-01 through SURF-10 and damage-state vocabulary DMG-00 through DMG-06 remain authoritative visual references.
- A decal, stain, crack, rust patch or aging variant is not gameplay state. It cannot imply hazard level, objective progress, resource availability, damage, repairability or interaction eligibility.
- Static presentation must not conceal players, the Warden, objective silhouettes, prompts, route openings or map boundaries.
- Critical information must retain shape, icon or text equivalents. Review in grayscale, at mobile scale, at reduced graphics quality and under low-brightness conditions.
- Reuse authored families and controlled variation. Avoid random per-instance noise, dense transparency and high-frequency surface clutter.

# 2. Shared static decal atlas

The following are proposed atlas families and named decal concepts. Names are descriptive proposal labels, not registered production asset IDs.

## 2.1 Flood and waterline storytelling — Forgotten Valley

| Proposed decal | Surface role | Visual construction | Placement / restrictions |
|---|---|---|---|
| DEC_VAL_Waterline_BroadBand | MAT-WOOD, MAT-CONCRETE, MAT-METAL | Broad uneven sediment/water boundary with softened edges | Static historical residue only; never a live flood-depth or hazard indicator |
| DEC_VAL_Sediment_Runoff | MAT-CONCRETE, MAT-STONE | Downward runoff fan and low-frequency mineral deposit | Keep away from route edges where it could resemble a boundary marker |
| DEC_VAL_RainShadow | MAT-WOOD, MAT-METAL | Subtle protected-versus-exposed surface contrast | Do not create false active/inactive coding |
| DEC_VAL_TideResidue_Patch | MAT-CONCRETE, MAT-WOOD | Irregular pale residue patch with sparse edge breakup | Dressing-only; no numerical water level or timing implication |
| DEC_VAL_MudSplash_Broad | MAT-WOOD, MAT-METAL, MAT-POLYMER | Few broad low-contrast splash forms | Avoid noisy repetition and pickup-like silhouettes |

## 2.2 Facility identity and labeling — Hollow Forest

| Proposed decal | Surface role | Visual construction | Placement / restrictions |
|---|---|---|---|
| DEC_HFR_FacilityLabel_Plate | MAT-METAL, MAT-POLYMER | Restrained label plate with large abstract hierarchy | No invented objective IDs, access codes or live instructions |
| DEC_HFR_EquipmentStencil_Faded | MAT-METAL, MAT-CONCRETE | Faded broad stencil blocks and simple nonfunctional marks | Decorative identity only; do not mimic active interaction icons |
| DEC_HFR_ResearchBand | MAT-POLYMER, MAT-PAPER | Muted specimen/equipment classification band | No invented research mechanics, item rarity or collection status |
| DEC_HFR_WarningPaint_Worn | MAT-METAL, MAT-CONCRETE | Broad worn stripe remnants | Must not resemble the approved hazard-warning grammar |
| DEC_HFR_AdhesiveGhost | MAT-METAL, MAT-GLASS, MAT-POLYMER | Soft rectangular residue from a removed label | No readable personal data or false prompt-shaped symbols |

## 2.3 Repair and maintenance marks — shared

| Proposed decal | Surface role | Visual construction | Placement / restrictions |
|---|---|---|---|
| DEC_SHARED_PatchEdge | MAT-WOOD, MAT-FABRIC | Edge of a replacement patch or stitched repair | A static repair story, not proof of current repair state |
| DEC_SHARED_ReplacementPlateWear | MAT-METAL | Broad edge wear around a replacement plate | Only pair with DMG-04 when the authoritative object state confirms repaired |
| DEC_SHARED_FastenerScuff | MAT-METAL, MAT-POLYMER | Small restrained handling wear around fasteners | Do not create dense micro-detail |
| DEC_SHARED_CableRub | MAT-METAL, MAT-CONCRETE | Broad contact abrasion near cable routes | Must not imply energized or damaged electrical state |
| DEC_SHARED_ToolContact | MAT-WOOD, MAT-METAL | Sparse broad tool-contact marks | No implied crafting recipe, interaction target or repair requirement |

## 2.4 Environmental aging and residue

| Proposed decal | Surface role | Visual construction | Placement / restrictions |
|---|---|---|---|
| DEC_SHARED_OxidationBloom | MAT-METAL | Restrained joint-centered oxidation | Avoid uniform orange coverage or hazard-like glow |
| DEC_SHARED_MossSeam | MAT-STONE, MAT-CONCRETE, MAT-ORGANIC | Localized seam growth | Preserve silhouette edges and route readability |
| DEC_SHARED_DampEdge | MAT-WOOD, MAT-FABRIC, MAT-PAPER | Broad moisture darkening | Not a wetness mechanic or slippery-surface promise |
| DEC_SHARED_DustPollen | All suitable opaque families | Sparse broad accumulation | No floating particles required |
| DEC_SHARED_ImpactScuff | MAT-METAL, MAT-POLYMER, MAT-WOOD | One or two large contact scuffs | Does not imply collision, damage amount or combat history |
| DEC_SHARED_ConcreteHairline | MAT-CONCRETE | Controlled large crack branches | Avoid patterns that resemble map boundaries or hazard zones |
| DEC_SHARED_GlassResidue | MAT-GLASS | Rain streak, dust or adhesive ghost | Keep visibility through glass readable |
| DEC_SHARED_PaperWaterWarp | MAT-PAPER | Warped paper edge and broad stain | Fine text is flavor only; no essential instructions |

## 2.5 Atlas organization and authoring notes

- Group by material family and intended use, not by arbitrary map coordinate.
- Keep each decal's visual footprint broad enough to read at target camera distance; exact dimensions remain TBD.
- Provide restrained variants for rotation, scale and edge breakup without procedural randomization requirements.
- Prefer opaque or minimally transparent treatments. Any transparency must be justified and reviewed for overdraw.
- Avoid stacked decal layers where a single authored treatment can communicate the same surface story.
- Include neutral, low-contrast versions for areas near objectives, player paths and character silhouettes.
- Do not encode words, symbols or color combinations that resemble objective markers, interaction prompts, hazard warnings or collectible indicators.
- Decal orientation, projection method, tiling behavior and atlas packing are implementation decisions pending approval.

# 3. Static surface-aging progression sheets

These are authored presentation variants for environment storytelling and model review. They are not runtime damage systems. A model may use only the variants appropriate to its role; not every material needs every stage.

## 3.1 MAT-WOOD — weathered timber
- **AGE_WOOD_00 Baseline:** Broad grain, softened edges, restrained natural variation.
- **AGE_WOOD_01 Exposed:** Rain-darkened lower edge, faded finish and broad handling wear.
- **AGE_WOOD_02 Aged:** Localized splintering, shallow checking and water stain; primary silhouette intact.
- **AGE_WOOD_03 Patched:** Replacement board or broad repair patch, visibly distinct from pristine timber.
- Map emphasis: Forgotten Valley ranger station, shelter frames, crates and route dressing.
- Avoid: fine splinters as collision cues or unique noisy grain on every plank.

## 3.2 MAT-METAL — painted and bare industrial metal
- **AGE_METAL_00 Baseline:** Clear painted-shell versus exposed-edge value grouping.
- **AGE_METAL_01 Exposed:** Faded coating and restrained edge wear.
- **AGE_METAL_02 Aged:** Joint-centered oxidation, broad dent or localized corrosion.
- **AGE_METAL_03 Patched:** Replacement plate or re-coated section with readable fastener rhythm.
- Map emphasis: flood infrastructure in Forgotten Valley; equipment and facility hardware in Hollow Forest.
- Avoid: mirror reflections, dense micro-scratches, emissive status accents or rust that resembles hazard coding.

## 3.3 MAT-CONCRETE — stained concrete and masonry
- **AGE_CONCRETE_00 Baseline:** Matte mineral surface and broad mottling.
- **AGE_CONCRETE_01 Exposed:** Damp lower face, sediment stain and softened corners.
- **AGE_CONCRETE_02 Aged:** One or more controlled large cracks and chipped edge.
- **AGE_CONCRETE_03 Patched:** Broad repair fill with a clear material boundary.
- Map emphasis: floodgate, retaining structures, facility shells and foundations.
- Avoid: crack webs that resemble route boundaries or live hazard zones.

## 3.4 MAT-STONE — wet natural stone
- **AGE_STONE_00 Baseline:** Broad irregular planes and restrained cool value shifts.
- **AGE_STONE_01 Exposed:** Wet face with localized darker value grouping.
- **AGE_STONE_02 Aged:** Moss seam, sediment deposit and a chipped corner.
- **AGE_STONE_03 Stabilized:** Sparse authored fill/patch where a static environmental repair story is needed.
- Map emphasis: Hollow Forest landscape, stone ring and route shoulders.
- Avoid: glittering highlights, uniform green coverage or high-frequency noise.

## 3.5 MAT-FABRIC — canvas, cloth and insulation
- **AGE_FABRIC_00 Baseline:** Matte broad folds and stable silhouette.
- **AGE_FABRIC_01 Exposed:** Faded panels and damp hem.
- **AGE_FABRIC_02 Aged:** Localized fray, muddy hem and worn seam.
- **AGE_FABRIC_03 Patched:** Visible replacement cloth panel or stitched patch.
- Map emphasis: evacuation bags, shelter lining, field cases and abandoned camp dressing.
- Avoid: transparent thin layers, camouflage that hides characters or stitch detail as the only identifier.

## 3.6 MAT-GLASS — window and instrument glass
- **AGE_GLASS_00 Baseline:** Low-reflection readable pane.
- **AGE_GLASS_01 Exposed:** Dust or rain streaks with visibility preserved.
- **AGE_GLASS_02 Aged:** Controlled crack pattern that remains intact unless a separate model variant is approved.
- **AGE_GLASS_03 Obscured dressing:** Opaque/broken environmental variant only where map design explicitly permits it.
- Map emphasis: ranger station and research outpost windows.
- Avoid: reflections that hide occupants/threats, excess transparency layers or collision-producing shards.

## 3.7 MAT-POLYMER — salvaged polymer and equipment casing
- **AGE_POLYMER_00 Baseline:** Matte/satin molded shell and broad panel breaks.
- **AGE_POLYMER_01 Exposed:** Scuffs and faded surface finish.
- **AGE_POLYMER_02 Aged:** Localized crack or broad casing deformation.
- **AGE_POLYMER_03 Patched:** Replacement panel with stable attachment geometry.
- Map emphasis: medical cases, batteries, field devices and research housings.
- Avoid: tiny labels as sole family cues or saturated color coding without shape/icon support.

## 3.8 MAT-ORGANIC — bark, roots and foliage
- **AGE_ORGANIC_00 Baseline:** Strong trunk/root masses and simplified bark planes.
- **AGE_ORGANIC_01 Exposed:** Damp bark and restrained broad value shift.
- **AGE_ORGANIC_02 Aged:** Localized moss, exposed pale break and leaf-litter base.
- **AGE_ORGANIC_03 Weathered break:** Static broken/aged surface for authored dressing, not a new traversal affordance.
- Map emphasis: Hollow Forest trunks, canopy clusters, fallen trees and root arches.
- Avoid: dense alpha layers, tiny leaf geometry, excessive motion or foliage masking threats and route openings.

## 3.9 MAT-PAPER — notices, labels and field records
- **AGE_PAPER_00 Baseline:** Broad paper shape and legible layout hierarchy.
- **AGE_PAPER_01 Exposed:** Faded print and softened edge.
- **AGE_PAPER_02 Aged:** Water warp, tear and broad stain.
- **AGE_PAPER_03 Layered residue:** Torn remnant or adhesive ghost after removal.
- Map emphasis: notices, evidence boards, crate labels and field records.
- Avoid: readable personal data, tiny essential copy or text that impersonates a live UI prompt.

## 3.10 Variant-selection matrix

| Material | Baseline | Exposed / worn | Aged / damaged | Patched / special |
|---|---|---|---|---|
| MAT-WOOD | AGE_WOOD_00 | AGE_WOOD_01 | AGE_WOOD_02 | AGE_WOOD_03 |
| MAT-METAL | AGE_METAL_00 | AGE_METAL_01 | AGE_METAL_02 | AGE_METAL_03 |
| MAT-CONCRETE | AGE_CONCRETE_00 | AGE_CONCRETE_01 | AGE_CONCRETE_02 | AGE_CONCRETE_03 |
| MAT-STONE | AGE_STONE_00 | AGE_STONE_01 | AGE_STONE_02 | AGE_STONE_03 |
| MAT-FABRIC | AGE_FABRIC_00 | AGE_FABRIC_01 | AGE_FABRIC_02 | AGE_FABRIC_03 |
| MAT-GLASS | AGE_GLASS_00 | AGE_GLASS_01 | AGE_GLASS_02 | AGE_GLASS_03 |
| MAT-POLYMER | AGE_POLYMER_00 | AGE_POLYMER_01 | AGE_POLYMER_02 | AGE_POLYMER_03 |
| MAT-ORGANIC | AGE_ORGANIC_00 | AGE_ORGANIC_01 | AGE_ORGANIC_02 | AGE_ORGANIC_03 |
| MAT-PAPER | AGE_PAPER_00 | AGE_PAPER_01 | AGE_PAPER_02 | AGE_PAPER_03 |

**State binding rule:** DMG-00 through DMG-06 remain separate from these aging labels. A static story variant may be selected during map authoring. A gameplay-relevant repaired, disabled or destroyed appearance may only be shown when the corresponding authoritative state and approved asset variant support it. Never infer state from surface age.

# 4. Character material and silhouette readability review

## 4.1 Review subjects

- **Warden:** Use the approved Warden model and existing anatomy/silhouette design. This sheet does not change proportions, rig, hitboxes, ability tells, traversal profile or competitive visibility.
- **Survivors:** Use the role-neutral survivor identity family and approved outfit modules. Do not invent named survivor roster members or gameplay roles.
- **Environment backdrops:** Compare against the major map material families and representative map lighting contexts, not only a single neutral studio background.

## 4.2 Backdrop comparison matrix

| Backdrop family | Warden review | Survivor review | Main risk to inspect |
|---|---|---|---|
| MAT-WOOD / Forgotten Valley timber | Separate body mass from plank seams and dark interiors | Preserve head/torso/limb separation against warm timber | Brown-on-brown value merge |
| MAT-METAL / industrial surfaces | Preserve outer contour against rails, machinery and panels | Prevent outfit panels from merging with metal edges | Hard specular highlights breaking silhouette |
| MAT-CONCRETE / flood infrastructure | Check limb and head outline against broad pale/dark stains | Preserve body outline in low-detail concrete spaces | Crack/stain patterns competing with contour |
| MAT-STONE / Hollow Forest rock | Separate major body masses from irregular rock planes | Keep survivor outline distinct from cool stone values | Wet highlights and moss seams |
| MAT-FABRIC / tents and soft goods | Prevent body contour from merging with hanging canvas | Ensure clothing layers remain separable from shelter cloth | Fabric-on-fabric camouflage |
| MAT-GLASS / windows | Check contour against both transparent and opaque panes | Confirm occupants remain legible near observation windows | Reflections and background visibility |
| MAT-POLYMER / equipment | Preserve Warden outline near cases and housings | Avoid outfit accents reading as equipment labels | Small bright patches becoming false focal points |
| MAT-ORGANIC / forest | Check contour against trunks, roots and foliage at multiple depths | Preserve limb separation in dense forest backdrops | Foliage occlusion and low-value separation |
| MAT-PAPER / notices and evidence boards | Check contour against high-contrast rectangular wall dressing | Ensure outfit does not fragment against paper clusters | High-contrast text blocks behind character |

## 4.3 Lighting and presentation passes

Each subject/backdrop pairing should be reviewed under:
1. Neutral diffuse reference lighting.
2. Forgotten Valley cool storm/exterior lighting.
3. Forgotten Valley warmer shelter-interior contrast.
4. Hollow Forest cool ambient forest lighting.
5. Restrained practical-light pools near the research facility.
6. Low-brightness and reduced-graphics presentation.
7. Grayscale/value-only review.

These are review contexts, not new lighting presets or gameplay visibility rules.

## 4.4 Character readability acceptance criteria

- Primary silhouette remains recognizable without surface detail.
- Head, torso and major limb masses remain separable at mobile scale.
- Warden ability tells and recovery states remain those of the approved animation/gameplay design; material changes cannot create, remove or alter a tell.
- Survivor outfit variation remains cosmetic and cannot grant concealment, visibility, hitbox or detection advantages.
- No camouflage treatment may intentionally merge a character into a map material family.
- No outline, rim light, emissive edge or contrast boost may reveal hidden entities or change competitive visibility without separate approval.
- Important silhouette separation survives grayscale, low brightness and reduced graphics quality.
- Camera framing and animation pose must be held constant when comparing materials so that the review measures surface/readability differences rather than pose changes.

## 4.5 Proposed review-sheet naming

- REVIEW_CHAR_Warden_MaterialReadability
- REVIEW_CHAR_Survivor_NeutralOutfitReadability
- REVIEW_CHAR_Survivor_OutfitModuleReadability
- REVIEW_CHAR_ValleyStormBackdrop
- REVIEW_CHAR_ValleyShelterBackdrop
- REVIEW_CHAR_ForestAmbientBackdrop
- REVIEW_CHAR_ResearchInteriorBackdrop

These are review-document labels only, not runtime model IDs.

# 5. Atlas and model handoff structure

Suggested vault-side organization for a future approved implementation handoff:

- **Decal family record:** proposed name, material compatibility, map context, visual footprint description, opacity/transparency note, tiling/projection TBD, allowed variants, forbidden gameplay interpretations.
- **Aging variant record:** base material family, progression label, static/runtime status, silhouette impact, allowed model families, state-binding restriction.
- **Character readability record:** approved character reference, backdrop material, lighting context, grayscale result, mobile-scale result, occlusion notes, accessibility notes and owner review status.
- **Review image slots:** reserved for later owner-approved visual production; no image files are created in this batch.

# 6. Cross-batch safeguards

- Decals remain dressing and cannot become route markers, objective markers, hazard indicators, pickups or hidden-target reveals.
- Aging labels describe surface appearance, not gameplay damage or object functionality.
- Repaired variants must not appear on live gameplay objects unless authoritative state confirms repair.
- Character materials cannot change visibility, hitboxes, concealment, threat readability or competitive fairness.
- Do not add new Warden anatomy, survivor identities, objective IDs, recipes, map coordinates, interaction radii or extraction fiction.
- Keep collision and navigation separate from surface art.
- Do not define exact texture resolutions, atlas dimensions, PBR numbers, LOD thresholds or performance budgets before owner approval.

# 7. Review checklist

- [ ] Each decal belongs to an existing shared material family.
- [ ] Flood/waterline marks read as historical environmental residue, not live hazard state.
- [ ] Facility labels do not invent objective IDs, access codes or active prompts.
- [ ] Repair marks do not imply a repair interaction or confirmed repaired state.
- [ ] Aging progression remains static unless an approved authoritative state explicitly selects a variant.
- [ ] All major character/backdrop pairings are reviewed in grayscale and at mobile scale.
- [ ] Warden and survivor silhouettes remain distinct without cosmetic competitive advantage.
- [ ] No surface detail obscures threats, objectives, routes, prompts or player contours.
- [ ] Accessibility and reduced-graphics presentation preserve equivalent information.
- [ ] All numeric implementation budgets remain TBD.
- [ ] Owner approval status is explicit before production use.

## 8. Status and next gate

**Batch 011 is a design-only proposal.** It adds no binary textures, meshes, material instances, Roblox imports, Studio objects, scripts, tests or runtime behavior.

Next gate: owner review of the decal families, aging variant vocabulary and character readability criteria. Only after explicit approval should any selected design be converted into implementation-ready records or production assets.
