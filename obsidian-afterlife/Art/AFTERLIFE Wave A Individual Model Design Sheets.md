# AFTERLIFE — Wave A Individual Model Design Sheets

**Date:** 2026-12-26  
**Status:** Vault-only design expansion; proposed visual specifications, pending owner review.  
**Parent:** [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]  
**Scope:** Concrete per-model briefs for the first six high-priority model families. These are authored design descriptions, not generated mesh files or approved production assets.

## Design-sheet conventions

- **Read distance:** Near = direct interaction; mid = route/combat readability; far = landmark recognition. Exact stud distances remain TBD.
- **Geometry layers:** silhouette shell, secondary forms, restrained surface detail, collision proxy and presentation attachments.
- **State integrity:** Any visual state representing availability, danger, progress or completion must be driven by the authoritative game state. Static dressing must never impersonate a live state.
- **Mobile rule:** Primary identifying form must survive reduced detail, small screen size, low brightness and grayscale.
- **Dimensions:** Deliberately unspecified until the map scale, player rig and collision standards are owner-approved.

# MOD-001 — Forgotten Valley landmark sheets

## VAL_Landmark_WaterTower

**Role:** Far/mid-range skyline anchor.  
**Primary read:** Tall narrow support with a broad elevated tank.  
**Secondary read:** External ladder and one simple support ring; no tiny pipes as identity cues.  
**Geometry plan:** Tank shell, support frame, access ladder, base footing, optional broken panel variant. Ladder is visual unless separately authored as traversable geometry.  
**Material plan:** Weathered painted metal, rust concentrated at joints, water staining beneath seams.  
**Variants:** Intact silhouette; storm-damaged silhouette with a small nonstructural panel loss. No variant changes cover or collision without map review.  
**Placement rule:** Position as a visible skyline callout, not over a required route or spawn.  
**Do not:** Add flashing lights that resemble a signal objective; make ladder look climbable unless it is functional.

## VAL_Landmark_FloodGate

**Role:** Mid/far landmark and environmental context.  
**Primary read:** Strong horizontal gate span between two vertical abutments.  
**Secondary read:** Large mechanical wheel or counterweight, visually subordinate.  
**Geometry plan:** Left abutment, right abutment, gate span, top beam, mechanism housing and optional debris dressing.  
**Material plan:** Stained concrete, dark wet steel, restrained corrosion.  
**Variants:** Closed, damaged and raised silhouettes are narrative candidates only; actual flood/hazard state uses separate explicit cues.  
**Placement rule:** The model must not create a false traversable bridge or conceal a route opening.  
**Do not:** Use waterline decoration as the only flood-warning indicator.

## VAL_Landmark_RangerStation

**Role:** Mid-range navigation landmark and environmental-story location.  
**Primary read:** Compact pitched roof, porch and central doorway.  
**Secondary read:** One large signboard or radio mast.  
**Geometry plan:** Main shell, roof, porch supports, doorway frame, signboard and optional interior dressing set.  
**Material plan:** Faded timber, worn paint, dirty windows, storm damage around edges.  
**Variants:** Exterior shell and optional abandoned/interior dressing.  
**Placement rule:** Preserve doorway sightlines and clear approach/exit space.  
**Do not:** Let decorative notices resemble interactable UI or objective markers.

## VAL_Landmark_BrokenBridge

**Role:** Route boundary and recognizable landmark.  
**Primary read:** A clearly missing central span.  
**Secondary read:** Exposed beams and broken guardrail ends.  
**Geometry plan:** Two separated bridge approaches, broken beam ends, sparse hanging debris. Collision proxy must make non-traversable portions unambiguous.  
**Material plan:** Wet concrete, splintered timber and oxidized reinforcement.  
**Variants:** Dressing variants only; gap and collision remain fixed unless map design explicitly versions them.  
**Do not:** Place debris that visually suggests a safe crossing when none exists.

## VAL_Landmark_SignalMast

**Role:** Skyline marker; visually distinct from the functional signal beacon buildable.  
**Primary read:** Thin vertical mast with a triangular support base.  
**Secondary read:** Static antenna array.  
**Geometry plan:** Mast, support struts, antenna cluster and non-emissive service box.  
**Material plan:** Dull galvanized metal and weathered ceramic insulators.  
**Do not:** Use pulsing/emissive activation effects; reserve those for the objective beacon.

## VAL_RouteFrame_RoadCut and VAL_RouteFrame_LeveeOpening

**Role:** Mid-range route framing.  
**Primary read:** RoadCut uses asymmetric earth/rock shoulders; LeveeOpening uses two strong banks framing a clear gap.  
**Geometry plan:** Decorative frame meshes kept separate from the authoritative walkable ground and collision.  
**Acceptance:** Opening reads as open from both approach directions; no false dead-end, hidden collision or camera snag.

# MOD-002 — Hollow Forest landmark sheets

## HFR_Landmark_ResearchOutpost

**Role:** Main map identity anchor.  
**Primary read:** Rectilinear low building with a clearly readable roofline and attached antenna.  
**Secondary read:** Exterior utility conduit and a large observation window.  
**Geometry plan:** Main shell, roof, entrance frame, antenna, utility annex and optional dressing sockets.  
**Material plan:** Damp painted metal, stained concrete, dark glass and restrained warning markings.  
**Variants:** Powered/unpowered appearance must be state-driven; unpowered must not imply an objective is complete.  
**Do not:** Scatter live-looking screens, glowing panels or prompt-shaped decals over decorative surfaces.

## HFR_Landmark_RelayAntenna

**Role:** Distant vertical callout.  
**Primary read:** Narrow mast with two unequal crossbars.  
**Geometry plan:** Mast, braces and antenna bars; no animated scanning beam.  
**Placement:** Distinct from outpost silhouette and from any objective beacon.  
**Do not:** Add active pulses unless it becomes an explicitly state-bound objective prop.

## HFR_Landmark_StoneRing

**Role:** Low/mid-range natural landmark.  
**Primary read:** Irregular ring of large upright and fallen stones.  
**Geometry plan:** Small reusable stone set with a deliberate opening; ground dressing remains separate.  
**Material plan:** Wet stone, moss accents with limited surface noise.  
**Acceptance:** Opening is legible and does not imply an unapproved passage or safe zone.

## HFR_Canopy_Cluster_Sparse and HFR_Canopy_Cluster_Dense

**Role:** Layered forest composition.  
**Primary read:** Sparse = separated trunks and broken canopy; Dense = overlapping crowns with visible gaps.  
**Geometry plan:** Reusable trunk/crown groups, separate low-cost distant silhouette version.  
**Placement:** Never obscure the playable midground, threat silhouette or critical route marker.  
**Do not:** Use dense dressing as a substitute for collision boundaries.

## HFR_RouteFrame_FallenTree and HFR_RouteFrame_RootArch

**Role:** Natural route framing.  
**Primary read:** FallenTree is a strong horizontal diagonal; RootArch is a curved frame with a clearly open center.  
**Geometry plan:** Decorative geometry and collision are separate.  
**Acceptance:** The route remains visible from both directions; no misleading crawl/jump affordance.

# MOD-003 — Warden model sheets

## CHR_Warden_BaseSilhouette

**Role:** Canonical threat identity.  
**Primary read:** Distinct shoulder/head outline and one controlled negative-space feature.  
**Geometry plan:** Primary body masses first; secondary armor/clothing shapes second; surface wear last.  
**Material plan:** Low-gloss dark organic/industrial materials with value separation at head, shoulders and limbs.  
**Rig rule:** Visual mesh follows the canonical rig; gameplay hitboxes remain independent.  
**Acceptance:** Recognizable at mid distance and against both forest and storm backgrounds.

## CHR_Warden_HeadVariant and CHR_Warden_BackProfile

**Role:** Identity refinements, not separate gameplay archetypes.  
**Design:** Head variant may alter silhouette only within an approved envelope; back profile reinforces recognition from behind.  
**Rule:** Never conceal head/limb motion needed to read an attack tell.

## CHR_Warden_AbilityTelegraph_Visual

**Role:** Presentation element bound to an authoritative ability phase.  
**Design:** A brief, consistent pose/shape accent with clear start and end; no extra radius ring or directional information beyond the actual ability.  
**Rule:** Sound, visual cue and server timing must describe the same state. This asset cannot create or extend the hitbox.

## CHR_Warden_RecoveryPose

**Role:** Communicate recovery state.  
**Design:** Readable body posture and return-to-neutral silhouette.  
**Rule:** Animation duration and vulnerability remain owned by gameplay state, not the model.

# MOD-004 — Shelter model sheets

## BLD_ReinforcedShelter

**Role:** Shared buildable shelter.  
**Primary read:** Boxy reinforced frame, visible supports and a clearly bounded doorway.  
**Geometry plan:** Floor/frame, wall panels, roof, entrance, reinforcement braces, repair attachment and station sockets.  
**Material plan:** Weathered timber, salvaged metal braces and fabric/insulation accents.  
**States:** Blueprint/placement preview, built, damaged and repair presentation; each is a state-specific visual, not a gameplay rule.  
**Rule:** Placement validity, shelter protection and structural health remain server-owned.

## BLD_ConcealedShelter

**Role:** Hollow Forest map-specific shelter.  
**Primary read:** Low profile, irregular outer contour, identifiable entrance.  
**Geometry plan:** Frame, camouflage shell, entrance flap, support structure and station sockets.  
**Rule:** Camouflage may blend with environment but must not make survivors or the entrance unfairly invisible. Do not alter collision or player visibility advantages.

## BLD_ShelterDoor

**Role:** Shared modular entrance component.  
**Design:** Large single-panel form with clear open/closed silhouette.  
**Rule:** Door collision and access permissions are independent of mesh state; no decorative lock implies a gameplay lock unless server state confirms it.

## BLD_ShelterRepairPanel

**Role:** Repair interaction presentation.  
**Design:** Large panel face, one handle, distinct repair icon anchor.  
**Rule:** No tiny gauges as the only progress cue. Interaction availability/progress comes from shared interaction UI.

## BLD_ShelterStorageStation and BLD_ShelterCraftStation

**Role:** Distinct shelter stations.  
**Storage read:** Crate/cubby silhouette, no work surface.  
**Craft read:** Bench/worktop silhouette with a few large tool forms.  
**Rule:** Station identity is shape-led and paired with text/icon; decorative props cannot imply inventory contents.

## BLD_ShelterEmergencyLight

**Role:** Shelter presentation and local illumination.  
**Design:** Protected lamp housing with broad, soft emission and a visible physical fixture.  
**Rule:** Light must not obscure threat visibility or replace hazard/objective indicators; brightness and shadow cost remain budgeted.

# MOD-005 — Resource and pickup model sheets

## RES_Node_WoodPile

Stacked timber with varied lengths, one clearly visible cut end and restrained debris. Avoid a perfect rectangular crate silhouette.

## RES_Node_ScrapHeap

Irregular low mound of mixed salvage plates and bent fragments. Use a distinctive angular outline; no sharp collision protrusions.

## RES_Node_MetalStack

Ordered stack of sheet/beam metal with parallel edges. Must remain visually distinct from the irregular scrap heap.

## RES_Node_ClothBundle

Folded/rolled fabric bundles tied together; large soft silhouette and visible cloth folds, not tiny texture-only detail.

## RES_Node_FoodCrate

Closed or open crate with a large food-container cue. Avoid medical-cross iconography and avoid displaying specific consumable quantities.

## RES_Node_MedicalCase

Compact hard-shell case with a clear medical emblem and strong handle silhouette. The emblem is a recognition cue, not a claim about contents or healing amount.

## RES_Node_ElectricalParts

Organized coil/cable and component cluster on a stable tray. Avoid bright electrical arcs or flashing effects that could be mistaken for a hazard.

## RES_Node_FuelCell

Compact protected canister with a distinct top cap and side grip. No active glow, leak or animated warning unless a real server-owned state requires it.

## RES_Pickup_RepairKit

Portable hard case with crossed-tool silhouette. Keep it distinct from the medical case.

## RES_Pickup_FieldMedkit

Soft-sided or compact hard medical pouch with clear medical emblem; distinct from the larger medical resource node.

## RES_Pickup_BackupBattery

Rectangular battery module with two large terminal features and a clear energy icon. No pulsing light required for basic identification.

**Shared resource state rule:** Available/depleted/unavailable presentation must match node state. Avoid floating rotation/bobbing if it harms motion comfort or causes misleading visual priority. All quantities and yields remain outside the model specification.

# MOD-006 — Objective and buildable model sheets

## OBJ_VAL_FloodBarrierSegment

**Read:** Heavy modular barrier segment with interlocking end profile.  
**Components:** Main barrier body, end connector, ground-contact foot and state badge anchor.  
**States:** Inventory kit, placement preview, placed and damaged.  
**Rule:** Water resistance, health and placement validity are server-owned. Do not imply a completed continuous barrier from a single segment.

## OBJ_VAL_SignalBeacon

**Read:** Purpose-built vertical beacon with unmistakable lens/head and stable base.  
**Components:** Base, mast, signal head, interaction attachment and state indicator.  
**States:** Inactive, active and damaged; only actual objective state may drive activation.  
**Rule:** Keep distinct from static skyline mast and relay antenna.

## OBJ_VAL_EmergencyLight

**Read:** Portable protected work light with handle and broad diffuser.  
**Components:** Housing, handle, diffuser, mount and interaction anchor.  
**Rule:** Lighting output and battery state are not inferred from mesh appearance alone.

## OBJ_VAL_FloodGateControl

**Read:** Fixed industrial control box with large wheel/lever and one obvious panel.  
**Components:** Enclosure, control handle, panel face, indicator anchors.  
**Rule:** The model does not decide gate state; indicators bind to objective state.

## OBJ_HFR_FacilityPowerPack

**Read:** Portable industrial power module, visibly heavier than a pickup battery.  
**Components:** Main housing, handles, protected connector and status window.  
**Rule:** Avoid active sparks; powered state must be explicit and state-bound.

## OBJ_HFR_ResearchSampleCase

**Read:** Sealed specimen transport case with clear research labeling.  
**Components:** Case shell, latch geometry, label plate and optional transparent sample window.  
**Rule:** Decorative cases must not mimic the live objective case; use the shared interaction affordance only on the active instance.

## OBJ_HFR_NoiseDecoy

**Read:** Compact deployable device with speaker/grille face and stable base.  
**Components:** Housing, speaker face, carry handle, deployment foot.  
**Rule:** Model does not emit sound by itself. Audio timing, radius and validity remain owned by server-authoritative ability/item logic.

## OBJ_HFR_NoiseDampener

**Read:** Folded/portable acoustic treatment panel with a broad padded surface.  
**Components:** Panel, folding support, carry strap and placement footprint marker.  
**Rule:** No invisible gameplay radius or placement authority is embedded in the asset.

## OBJ_InteractionConsole, OBJ_PowerSocket, OBJ_RepairPanel and OBJ_ProgressIndicator

**Console:** Broad upright control surface with screen/label area.  
**PowerSocket:** Recessed connector shape, distinct from a generic wall panel.  
**RepairPanel:** Tool-access panel with a large fastener/handle cue.  
**ProgressIndicator:** Neutral attachment point for server-owned progress UI; no self-animating progress.

## Shared objective state appearance

| State | Geometry/presentation | Non-color signal |
|---|---|---|
| Locked | Cover/guard closed | Lock silhouette and label |
| Active | Control/interaction surface exposed | Active icon and clear prompt |
| Interrupted | Stable interrupted pose | Pause/interruption glyph |
| Completed | Secure closed/finished configuration | Completion glyph and text |

The table defines a presentation vocabulary only. Each objective's legal transitions and exact states remain defined by ObjectiveService and the map graph.

# Asset review checklist

- [ ] Model ID is unique and matches the parent catalog.
- [ ] Primary silhouette is distinct at phone scale and in grayscale.
- [ ] Collision is separate from decorative geometry.
- [ ] No false interaction, route, hazard, resource or objective cues.
- [ ] No competitive advantage from cosmetics, lights, transparency or silhouette changes.
- [ ] Reduced-motion and high-contrast equivalents are specified where needed.
- [ ] Map scope and gameplay role are recorded.
- [ ] Dimensions, LOD and performance values remain TBD until approved.
- [ ] Owner approval status is explicit before production use.

## Next sequence

After these individual briefs, the next useful vault-only artifact is a shared material, surface and damage-state library with map-specific palettes and reusable variant rules. Do not produce runtime assets or infer unresolved numeric budgets.
