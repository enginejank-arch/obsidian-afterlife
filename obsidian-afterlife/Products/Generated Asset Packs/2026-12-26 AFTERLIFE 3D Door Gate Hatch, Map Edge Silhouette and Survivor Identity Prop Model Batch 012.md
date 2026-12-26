# AFTERLIFE — Door, Gate, Hatch, Map-Edge Silhouette and Survivor Identity Prop Models
**Batch:** 012  
**Date:** 2026-12-26  
**Status:** Vault-only 3D model design specifications; proposed, pending owner approval.  
**Parent references:** [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]], [[Art/AFTERLIFE Wave A Individual Model Design Sheets]], [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]], [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Interior Modular Prop and Hardware Model Generation Batch 010]], [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Surface Decal Atlas, Aging Variants and Character Material Readability Batch 011]]  
**Scope:** Reusable door/gate/hatch assemblies, distant map-edge silhouette dressing, and non-competitive survivor identity props.

> Design specifications only. No mesh files, textures, Roblox instances, scripts, runtime behavior, Studio validation, imports or production assets are created. Exact dimensions, pivots, collision extents, LOD thresholds, texture resolutions, part counts and device budgets remain TBD.

## 1. Shared rules

- Preserve the established material families, surface-aging vocabulary, damage-state semantics and attachment/pivot conventions from the referenced vault documents.
- Model geometry, collision proxies, interaction anchors, state badges and decorative details as conceptually separate layers.
- A model does not open, close, block, unlock, damage, repair or grant access by itself. Authoritative systems own eligibility, state transitions, collision and navigation.
- Static closed/open/ajar/damaged silhouettes are authored presentation variants only. Runtime selection requires a validated authoritative state.
- Keep player, Warden, objective and route readability intact at mobile scale, grayscale, low brightness and reduced graphics quality.
- No unapproved traversal affordances, hidden routes, vault points, cover advantages, stealth advantages or altered visibility.
- Proposed identifiers in this document are descriptive design names, not registered production IDs.

# 2. Shared modular door, gate and hatch family

**Purpose:** Establish a consistent construction language for openings across shelters, the ranger station, flood infrastructure and the Hollow Forest research facility. The family should share hardware and attachment conventions without making every opening look identical.

## 2.1 Universal assembly grammar

Each approved assembly may be described using these conceptual layers:

1. **Opening frame:** Fixed jambs, lintel, sill or surrounding structural ring.
2. **Moving leaf/panel:** Door, gate leaf, hatch cover or shutter.
3. **Hardware:** Reuse the Batch 010 hinge, handle, latch, bracket and fastener vocabulary.
4. **State presentation:** Neutral attachment locations for approved icons/labels where relevant.
5. **Collision proxy:** Separately authored and validated against map navigation; not inferred from visible panel thickness.
6. **Decorative treatment:** Material aging and decals from the shared surface library, never used as gameplay state.

Pivot origin and hinge-side orientation must be consistent within each assembly type. Exact coordinate axes, local transform conventions and dimensions require owner approval and are intentionally not invented here.

## 2.2 Universal door assembly

### DOOR_SHARED_SingleLeaf_Frame
- **Read:** Simple rectangular opening with one clearly bounded leaf and visible hinge side.
- **Components:** Frame, single leaf, hinge mounts, handle/operating plate, optional threshold.
- **Material:** MAT-WOOD, MAT-METAL or MAT-POLYMER according to host building.
- **Presentation variants:** Closed, open, ajar, weathered and non-interactive damaged dressing.
- **Rules:** Open/closed geometry must not imply server permission. No automatic swinging animation or interaction behavior is included.

### DOOR_SHARED_DoubleLeaf_Frame
- **Read:** Wider paired leaves with a clear central seam.
- **Components:** Shared frame, left/right leaves, central meeting edge, paired hardware.
- **Material:** MAT-WOOD or MAT-METAL.
- **Variants:** Both closed, one leaf open, both open, static damaged dressing.
- **Rules:** Paired leaves must not create a false route width; collision and route clearance remain separately authored.

### DOOR_SHARED_SlidingPanel
- **Read:** Broad panel with a clear side pocket/track silhouette.
- **Components:** Panel, upper track shell, side stop and recessed grip.
- **Material:** MAT-METAL, MAT-POLYMER or reinforced MAT-WOOD.
- **Variants:** Closed, fully retracted and partially retracted static poses.
- **Rules:** Track geometry is decorative unless separately approved. Do not imply powered operation or a working mechanism.

### DOOR_SHARED_InteriorLightDoor
- **Read:** Compact interior door with broad inset panel and simple frame.
- **Components:** Frame, leaf, handle and optional narrow opaque/frosted inset.
- **Material:** MAT-WOOD, MAT-METAL and restrained MAT-GLASS where appropriate.
- **Variants:** Closed, open, ajar, aged.
- **Rules:** Glass must not create visibility exploits or conceal occupants through misleading reflections.

## 2.3 Map-specific gate assemblies

### GATE_VAL_FloodInfrastructure
- **Map scope:** Forgotten Valley.
- **Read:** Heavy horizontal or vertical industrial barrier integrated into a concrete/steel opening.
- **Components:** Structural side guides, broad gate leaf, upper beam, mechanism housing and large nonfunctional handwheel/actuator dressing.
- **Material:** MAT-METAL and MAT-CONCRETE with waterline residue and restrained oxidation.
- **Variants:** Closed, raised/open, damaged static dressing.
- **Rules:** The model does not control water, flood level, route access or objective completion. Waterline decals remain historical storytelling only. No moving mechanism is implied unless separately approved.

### GATE_VAL_LeveeServiceGate
- **Map scope:** Forgotten Valley.
- **Read:** Utility gate with a clear rectangular metal frame and broad mesh or slatted infill.
- **Components:** Frame, leaf, hinge/track hardware, latch plate and optional adjacent post.
- **Material:** MAT-METAL with faded paint and localized corrosion.
- **Variants:** Closed, open, bent/damaged dressing.
- **Rules:** Do not suggest a traversable opening where map collision says otherwise. Avoid warning-strip patterns that impersonate hazard UI.

### GATE_HFR_PerimeterAccess
- **Map scope:** Hollow Forest.
- **Read:** Research-facility perimeter gate, rectilinear and industrial but partially weathered by forest exposure.
- **Components:** Twin posts, gate leaf, upper crossbar, latch housing and restrained identity plate.
- **Material:** MAT-METAL, MAT-CONCRETE and localized MAT-ORGANIC moss seams.
- **Variants:** Closed, open, damaged static dressing.
- **Rules:** Label plate is decorative; no invented access codes, keycard mechanics or objective IDs.

### GATE_HFR_InteriorContainment
- **Map scope:** Hollow Forest research interior.
- **Read:** Heavy single panel in a reinforced rectangular frame.
- **Components:** Reinforced frame, panel, inspection window or opaque inset, large latch housing.
- **Material:** MAT-METAL, MAT-POLYMER and limited MAT-GLASS.
- **Variants:** Closed, open, sealed-looking static dressing.
- **Rules:** "Sealed" is a visual description only. Do not invent containment mechanics, danger status or access permissions.

## 2.4 Hatch and service-panel assemblies

### HATCH_SHARED_FloorService
- **Read:** Broad rectangular or square floor-access cover with a clear perimeter seam.
- **Components:** Frame ring, cover, recessed grip and optional fastener pattern.
- **Material:** MAT-METAL or MAT-CONCRETE.
- **Variants:** Closed, removed cover as static dressing, damaged cover.
- **Rules:** Never create an unapproved drop, crawlspace, ladder or vertical route.

### HATCH_SHARED_WallUtility
- **Read:** Compact wall-mounted access panel, clearly smaller than a doorway.
- **Components:** Recessed frame, panel leaf, fasteners and handle.
- **Material:** MAT-METAL or MAT-POLYMER.
- **Variants:** Closed, open, missing-panel dressing.
- **Rules:** Not automatically an interactable or repair point; use only when the host gameplay record defines one.

### HATCH_HFR_FacilityService
- **Map scope:** Hollow Forest.
- **Read:** Research-industrial service hatch with a broad central panel and restrained facility label plate.
- **Components:** Frame, panel, latch housing, optional small opaque inspection inset.
- **Material:** MAT-METAL, MAT-POLYMER and MAT-CONCRETE.
- **Variants:** Closed, open, damaged static dressing.
- **Rules:** No invented maintenance route, hidden room, objective or access requirement.

### HATCH_VAL_FloodControlAccess
- **Map scope:** Forgotten Valley.
- **Read:** Heavy weather-exposed access cover integrated into flood infrastructure.
- **Components:** Reinforced rim, cover, large grip and water-stained surrounding surface.
- **Material:** MAT-METAL and MAT-CONCRETE.
- **Variants:** Closed, open, damaged static dressing.
- **Rules:** No flood-control authority, hazard reduction or objective progress is embedded in the model.

## 2.5 State and readability matrix

| Visual condition | Geometry presentation | Required non-color cue | Authority |
|---|---|---|---|
| Closed | Leaf/panel occupies opening | Clear closed silhouette | Authored or validated state |
| Open | Leaf/panel visibly clears opening | Opening visibly unobstructed | Validated state and map collision |
| Ajar | Partial opening with readable gap | Distinct partial silhouette | Validated state only |
| Locked/secured | Closed leaf plus optional neutral badge mount | Lock icon and label supplied by UI | Authoritative access state |
| Damaged | Static deformation or missing noncritical detail | Damage icon/text if gameplay-relevant | Approved state-bound variant |
| Destroyed dressing | Nonfunctional static wreckage | No implied usable passage | Map-authored dressing only |

A model's geometry must not grant access. The server and map systems own collision, target identity, interaction eligibility, and legal transitions.

# 3. Map-edge and distant-background silhouette kit

**Purpose:** Reduce visual repetition and give each map a coherent horizon and perimeter identity without adding playable geometry, hidden routes or occlusion exploits.

## 3.1 Shared distant-layer rules

- Treat distant silhouettes as non-playable background dressing unless a map record explicitly promotes an item to playable geometry.
- Separate foreground, playable midground and distant background into clear authoring groups.
- Distant forms should use broad silhouette masses and restrained material detail; texture detail must not compete with gameplay.
- Do not create false doorways, route openings, bridges, climbable ladders or navigable gaps.
- Preserve the Warden and survivor outlines against the horizon and major midground materials.
- Distant silhouettes must not hide map boundaries, objective landmarks, exits or threat approach lanes.
- Collision and navigation are absent by default from this family and must not be inferred from the visual shell.

## 3.2 Forgotten Valley skyline set

### BG_VAL_RidgeLine_A
- **Read:** Low, broken ridge profile with one dominant shoulder and a few secondary peaks.
- **Layer:** Far background.
- **Material language:** MAT-STONE value masses with sparse MAT-ORGANIC vegetation.
- **Variation:** Broad skyline contour variants, not noisy per-instance peaks.
- **Avoid:** A ridge notch that resembles a playable pass unless the map layout confirms it.

### BG_VAL_DistantWaterTower
- **Read:** Simplified tank-on-stem silhouette, distinct from the playable landmark.
- **Layer:** Far background only.
- **Material language:** Muted MAT-METAL and MAT-CONCRETE value blocks.
- **Avoid:** Bright signal lights or false objective cues.

### BG_VAL_IndustrialRoofline
- **Read:** Broken roofline of low municipal/utility buildings.
- **Layer:** Far background perimeter.
- **Material language:** Broad MAT-METAL and MAT-CONCRETE forms.
- **Avoid:** Repeating the exact ranger-station or floodgate silhouette.

### BG_VAL_TreeBreak
- **Read:** Sparse irregular tree masses interrupting the ridge.
- **Layer:** Far background.
- **Material language:** Simplified MAT-ORGANIC shapes.
- **Avoid:** Dense transparent foliage or motion-heavy canopy.

### BG_VAL_FloodplainDebrisMass
- **Read:** Distant low structural remnants and broad debris masses.
- **Layer:** Far background environmental story.
- **Material language:** Low-contrast MAT-WOOD, MAT-METAL and MAT-CONCRETE blocks.
- **Avoid:** Loot-like shapes, identifiable objective props or route clues.

## 3.3 Hollow Forest depth set

### BG_HFR_CanopyWall_Sparse
- **Read:** Separated tall trunk silhouettes with open canopy gaps.
- **Layer:** Far background.
- **Material language:** MAT-ORGANIC with restrained value grouping.
- **Avoid:** Gaps that imply hidden traversable paths.

### BG_HFR_CanopyWall_Dense
- **Read:** Continuous layered canopy mass with controlled top-edge variation.
- **Layer:** Far background perimeter.
- **Material language:** MAT-ORGANIC; broad planes, low detail.
- **Avoid:** Alpha-heavy leaf cards, noisy edges and concealment of character silhouettes.

### BG_HFR_RockSpine
- **Read:** Long broken rock shoulder behind forest canopy.
- **Layer:** Far background.
- **Material language:** MAT-STONE with sparse moss value shifts.
- **Avoid:** Repeated peaks that look like climbable route markers.

### BG_HFR_RemoteFacilityMass
- **Read:** Small rectilinear roofline/antenna mass that reinforces facility identity at distance.
- **Layer:** Far background landmark echo.
- **Material language:** Muted MAT-METAL and MAT-CONCRETE.
- **Avoid:** Active light signals or confusion with the actual objective building.

### BG_HFR_DeadwoodCluster
- **Read:** A few large broken trunk forms against the canopy.
- **Layer:** Far background dressing.
- **Material language:** MAT-ORGANIC, muted MAT-WOOD.
- **Avoid:** Branch silhouettes that resemble Warden limbs or survivor outlines at expected camera scale.

## 3.4 Distance and contrast review

Review each silhouette family from representative player camera angles and at far/mid/near composition scale. Exact distance thresholds remain TBD pending map scale and device approval.

- Far silhouettes should read as map identity, not actionable objects.
- Midground landmarks remain visually distinct from background echoes.
- Foreground player and threat silhouettes retain the highest relevant contrast.
- Low graphics settings may simplify detail but must not remove essential map-boundary readability.
- Grayscale review must preserve the hierarchy between playable midground, distant silhouette and character.
- Do not add animated wind or moving skyline pieces as a default requirement.

# 4. Survivor identity prop kit

**Purpose:** Give survivors small, non-competitive visual storytelling details that support character identity and environmental continuity without inventing a roster, roles, skills or gameplay loadouts.

## 4.1 Design boundaries

- Props are cosmetic identity dressing only unless a separate approved gameplay asset record says otherwise.
- No prop may change hitbox, movement, speed, visibility, concealment, detection, interaction reach, inventory capacity or audio detection.
- Do not attach a prop where it obscures hand/arm pose, silhouette readability, animation contact or threat telegraphs.
- Avoid highly reflective, emissive or high-contrast elements that create unfair visibility differences.
- Use modular attachment zones consistent with the character rig only after that rig is approved. Exact sockets, scale and attachment transforms remain TBD.
- The kit does not define survivor names, biographies, factions, occupations or a final roster.

## 4.2 Shared small-prop families

### CHR_PROP_FieldNotebook
- **Read:** Compact rectangular notebook with a soft cover and visible page block.
- **Materials:** MAT-PAPER, MAT-FABRIC or MAT-POLYMER.
- **Variants:** Closed, worn corners, elastic/strap detail.
- **Placement concept:** Belt/pack-side attachment or hand-held presentation only if an approved animation supports it.
- **Avoid:** Readable personal information, essential gameplay clues or a live UI-like icon.

### CHR_PROP_UtilityPouch
- **Read:** Small soft rectangular pouch with a broad flap.
- **Materials:** MAT-FABRIC with restrained MAT-METAL hardware.
- **Variants:** Flat, softly filled, weathered.
- **Placement concept:** Approved belt/pack attachment zone.
- **Avoid:** Suggesting inventory capacity, armor or protection.

### CHR_PROP_KeyTagBundle
- **Read:** Small tag shapes on a short ring, visually quiet.
- **Materials:** MAT-METAL, MAT-POLYMER and MAT-PAPER.
- **Variants:** One/two tags, worn label plate.
- **Placement concept:** Pack loop or pouch attachment.
- **Avoid:** Showing usable access credentials, codes or a key that implies a new lock mechanic.

### CHR_PROP_FoldedMapCase
- **Read:** Flat folded case or sleeve with a broad closure flap.
- **Materials:** MAT-FABRIC and MAT-POLYMER.
- **Variants:** Closed, weathered, patched.
- **Placement concept:** Pack-side attachment.
- **Avoid:** A visible accurate map, route reveal or objective information.

### CHR_PROP_CompactFlashlightShell
- **Read:** Small cylindrical/rectangular flashlight shell with simple lens cap.
- **Materials:** MAT-POLYMER and MAT-METAL.
- **Variants:** Cased, scuffed, lens covered.
- **Placement concept:** Pack loop or belt attachment.
- **Avoid:** Actual light emission, battery mechanic or visibility advantage. Lighting remains separate and approved.

### CHR_PROP_WaterBottle
- **Read:** Compact bottle with broad cap and simple body profile.
- **Materials:** MAT-POLYMER or MAT-METAL.
- **Variants:** Smooth, dented, sleeve-wrapped.
- **Placement concept:** Pack-side loop.
- **Avoid:** Hydration, stamina or consumable mechanics.

### CHR_PROP_ClothToken
- **Read:** Small tied cloth strip or sewn fabric token.
- **Materials:** MAT-FABRIC.
- **Variants:** Folded, tied, patched.
- **Placement concept:** Small pack/belt accent.
- **Avoid:** Team/faction color coding or a high-contrast signal visible at unfair distances.

### CHR_PROP_PersonalKeepsakeCase
- **Read:** Small closed case with a restrained silhouette and no readable contents.
- **Materials:** MAT-POLYMER, MAT-WOOD or MAT-METAL.
- **Variants:** Closed, worn, repaired-looking static variant.
- **Placement concept:** Pack-side dressing.
- **Avoid:** New collectible, quest item, lore unlock or inventory behavior without separate approval.

## 4.3 Pack and strap modules

### CHR_PROP_PackStrap_Utility
- Broad strap segment, buckle and simple attachment loop.
- Must conform to the approved body rig and not change apparent body width or hitbox.

### CHR_PROP_PackPanel_Field
- Simple outer pack panel with one large pocket silhouette.
- Surface treatment may vary by approved outfit module; no functional capacity claim.

### CHR_PROP_PackRoll_Compact
- Small rolled fabric form secured with two broad straps.
- Keep silhouette restrained so it does not imply armor or create character-size variation.

### CHR_PROP_PackPatch_Neutral
- Plain geometric fabric patch with no faction, team, rank or gameplay-state meaning.
- Avoid icons that could be mistaken for objective or interaction symbols.

## 4.4 Material and palette rules

- Use MAT-FABRIC, MAT-POLYMER, MAT-METAL and MAT-PAPER with broad, restrained wear.
- Small props must remain secondary to the survivor's body silhouette.
- Keep accent contrast controlled and comparable across all survivor cosmetic variants.
- Do not use camouflage patterns designed to blend into MAT-ORGANIC, MAT-STONE or MAT-WOOD backgrounds.
- Avoid emissive trims, reflective glass and tiny readable text.
- Every prop must remain readable as dressing at mobile scale without becoming a false pickup or objective.

# 5. Suggested design record structure

For each future selected model, record:
- Proposed descriptive name and family.
- Map scope or shared scope.
- Primary silhouette and secondary cue.
- Material family and aging variant.
- Component/attachment breakdown.
- Static presentation variants.
- Collision/navigation status and explicit owner.
- Interaction/state authority, if any; otherwise mark non-interactive dressing.
- Mobile/grayscale/accessibility review notes.
- Unresolved numeric requirements.
- Approval status.

# 6. Validation checklist

- [ ] Door/gate/hatch open and closed silhouettes are unmistakable without color.
- [ ] Hardware reuse follows Batch 010 attachment vocabulary.
- [ ] No visible model state grants access or changes collision by itself.
- [ ] Static open variants do not contradict map navigation or server state.
- [ ] Map-edge silhouettes are clearly distant dressing and do not create false routes.
- [ ] Distant silhouettes do not obscure Warden/survivor forms, objectives or map boundaries.
- [ ] Survivor props are cosmetic, restrained and non-competitive.
- [ ] No prop implies unapproved skills, inventory, access, health, stamina or detection mechanics.
- [ ] All proposed attachment transforms and numeric budgets remain TBD pending rig/map approval.
- [ ] No production IDs or implementation status are implied.

## 7. Status and next gate

**Batch 012 is a design-only proposal.** It adds no meshes, textures, Roblox instances, scripts, imports, Studio objects, tests or runtime behavior.

Next gate: owner review of the shared opening assemblies, map-edge silhouette families and survivor identity prop kit. Any selected item must be reconciled with approved map collision/navigation, character rig attachments and authoritative gameplay contracts before implementation.
