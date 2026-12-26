# AFTERLIFE — Wave B Supporting Model Design Sheets

**Date:** 2026-12-26  
**Status:** Vault-only design expansion; proposed visual specifications, pending owner review.  
**Parent:** [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]  
**Related:** [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]  
**Scope:** Individual briefs for MOD-007 environmental story clusters, MOD-008 route-framing/traversal dressing, and MOD-009 interaction-affordance presentation.

> These are model and presentation briefs only. No binary geometry, textures, Roblox instances, scripts, runtime behavior, or production approval is created by this document.

## Shared design constraints

- Primary forms must read at mobile scale, at reduced graphics quality, and in grayscale.
- Dressing geometry must not become an accidental route blocker, hiding place, pickup, objective, hazard marker, or threat tell.
- Keep decorative geometry, collision proxies, interaction attachments and state presentation conceptually separate.
- Use repeated modular components and restrained material variety. Exact dimensions, part counts, texture resolutions, LOD thresholds and device budgets remain TBD.
- Never encode gameplay authority in a model. Objective state, interaction validity, resource availability, route access and hazard state remain owned by their authoritative systems.
- Any state-dependent appearance must be driven by the corresponding authoritative state; static variants are not substitutes for state validation.

# MOD-007 — Environmental story cluster library

**Purpose:** Make each map feel inhabited and narratively coherent through compact, reusable evidence of prior activity. Clusters are dressing-only unless a separate objective/resource record explicitly promotes an individual prop to gameplay use.

## STORY_VAL_EvacuationBagCluster

**Map scope:** Forgotten Valley  
**Primary read:** A small group of abandoned travel bags with one distinctive upright handle silhouette.  
**Components:** Two or three bag forms, one folded blanket, optional paper tag.  
**Material language:** Weathered canvas, faded straps, damp fabric and restrained dirt.  
**Placement:** Near sheltered edges or evacuation-route context, never in the center of a required path.  
**Avoid:** Medical markings, bright loot-like glows, floating labels or a placement that resembles a collectible spawn.

## STORY_VAL_WaterDamagedNoticeCluster

**Map scope:** Forgotten Valley  
**Primary read:** One large notice board or wall notice with visibly damaged paper edges.  
**Components:** Board/backing, a small number of large paper sheets, optional torn corner.  
**Material language:** Water-stained paper, faded ink, weathered wood or corroded fasteners.  
**Placement:** On broad walls and sheltered surfaces where the text is not required to understand gameplay.  
**Avoid:** Tiny readable copy as the only narrative delivery; prompt-shaped icons; text that looks like a live objective instruction.

## STORY_VAL_OverturnedFurnitureCluster

**Map scope:** Forgotten Valley  
**Primary read:** One unmistakably overturned large furniture silhouette.  
**Components:** Main furniture form, detached nonblocking drawer/cushion and sparse debris.  
**Material language:** Wet timber, worn upholstery and mud staining.  
**Placement:** In alcoves or interior corners outside navigation-critical clearance.  
**Avoid:** Creating crawl gaps, cover advantages or collision snags not represented in map navigation design.

## STORY_VAL_StormDebrisCluster

**Map scope:** Forgotten Valley  
**Primary read:** A low, wind-swept arrangement with one larger broken beam or panel.  
**Components:** Main beam/panel, a few small fragments and optional leaves.  
**Material language:** Splintered timber, dull metal, wet grit.  
**Placement:** Against walls, fences or landscape edges.  
**Avoid:** Scatter across walkable lanes or use bright/high-contrast fragments that resemble pickups.

## STORY_HFR_BrokenFieldEquipmentCluster

**Map scope:** Hollow Forest  
**Primary read:** A recognizable piece of abandoned field equipment with a clearly broken outer profile.  
**Components:** Main housing, disconnected cable, one detached cover panel.  
**Material language:** Damp painted metal, scuffed polymer and restrained corrosion.  
**Placement:** Beside outpost walls or field-work areas, not on the active objective interaction surface.  
**Avoid:** Emissive screens, live status lights, electrical arcs or prompt-like control surfaces.

## STORY_HFR_ResearchCrateCluster

**Map scope:** Hollow Forest  
**Primary read:** A small stack of sealed, clearly non-interactive transport crates.  
**Components:** Two crate sizes, broad label plates and optional packing material.  
**Material language:** Stained polymer, dark timber, dull metal corners.  
**Placement:** Against storage-area walls with the active objective case kept visually distinct.  
**Avoid:** Reusing the exact silhouette, label treatment or interaction framing of OBJ_HFR_ResearchSampleCase.

## STORY_HFR_EvidenceBoardCluster

**Map scope:** Hollow Forest  
**Primary read:** One broad board with a few large pinned shapes and a clear outer frame.  
**Components:** Board, large paper/photo placeholders, clips and a small shelf.  
**Material language:** Matte board, damp paper and oxidized fasteners.  
**Placement:** Interior dressing zones with enough camera clearance.  
**Avoid:** Essential gameplay instructions hidden in small text; live map markers or glowing target indicators.

## STORY_HFR_AbandonedCampCluster

**Map scope:** Hollow Forest  
**Primary read:** A compact abandoned field-camp grouping, not a usable shelter.  
**Components:** Folded tarp, empty container, extinguished camp fixture and one bedroll.  
**Material language:** Wet canvas, darkened metal and muddy ground dressing.  
**Placement:** Off the primary route, with no implied safe-zone boundary.  
**Avoid:** Shelter-like entrance geometry, active warm light, interactable-looking stations or any promise of protection.

## STORY_Universal_DressingScatter

**Map scope:** Shared  
**Primary read:** Small low-profile scatter groups that visually connect larger clusters.  
**Components:** A limited family of leaves, paper scraps, small fragments and non-distinct rubble.  
**Material language:** Must inherit the map palette and surface treatment.  
**Placement:** Perimeter-only by default; route clearance is preserved.  
**Avoid:** Random scatter in interaction zones, repeated noisy patterns, high-frequency clutter and any object that reads as a resource node.

## MOD-007 placement and review rules

1. Assign each cluster a stable dressing ID and map scope.
2. Mark every cluster as non-interactive by default.
3. Keep a clear exclusion envelope around objectives, pickups, spawn points, exits and critical route edges; exact dimensions await map-scale approval.
4. Use a small number of large forms rather than many tiny debris pieces.
5. Review from player camera height and from likely approach directions.
6. Confirm clusters do not obscure the Warden, survivor silhouettes, route openings or objective indicators.
7. Any prop later promoted to gameplay use receives a separate gameplay asset ID and server-owned state contract.

# MOD-008 — Route-framing and traversal dressing kit

**Purpose:** Guide attention toward authored route choices without creating false paths or changing traversability. Every item in this family is decorative framing unless separately represented in map collision and navigation design.

## ROUTE_Universal_BrokenWallEnd

**Primary read:** Two broken wall edges that frame an opening without forming a doorway.  
**Components:** Left/right wall fragments, exposed material edge and restrained rubble at the base.  
**Material language:** Match local wall construction; expose a contrasting inner layer at the break.  
**Placement:** At the edges of an already-authored opening.  
**Avoid:** Adding invisible collision across the opening or implying that a blocked opening is traversable.

## ROUTE_Universal_LightShaftFrame

**Primary read:** A naturally brighter opening framed by darker surrounding geometry.  
**Components:** Frame geometry only; lighting is a separate, optional presentation layer.  
**Placement:** Where map lighting already supports the intended focal point.  
**Avoid:** Using light alone to communicate safety, objective status or the only valid route. Avoid high-intensity bloom and motion-heavy flicker.

## ROUTE_Universal_GroundMaterialTransition

**Primary read:** A broad, low-contrast boundary between two ground materials.  
**Components:** Edge blend, broad surface patches and optional shallow dressing.  
**Placement:** Along existing route edges or environmental transitions.  
**Avoid:** Tiny noisy patterns, false ledges, slippery-looking surfaces that imply unimplemented physics, or color-only navigation cues.

## ROUTE_HFR_FallenTreeFrame

**Primary read:** A strong horizontal/diagonal fallen trunk that frames an existing route.  
**Components:** Trunk, large broken end, sparse branch forms.  
**Placement:** Outside the route clearance, with the opening visible from both directions.  
**Avoid:** Creating a crawl/jump affordance or an unapproved vault point.

## ROUTE_HFR_RootArchFrame

**Primary read:** A curved root silhouette with an unmistakably open center.  
**Components:** Main root arch, one or two secondary root forms and ground contact points.  
**Placement:** Around an existing route opening only.  
**Avoid:** Root strands crossing the playable opening, camera snag geometry or a false doorway.

## ROUTE_VAL_LeveeShoulderFrame

**Primary read:** Two sloped earth shoulders framing an existing levee gap or path.  
**Components:** Earth/stone shoulder shells, sparse grass clumps and sediment bands.  
**Placement:** Preserve the authored width and sightline of the route.  
**Avoid:** Suggesting that a flood-height band is itself a live hazard indicator.

## ROUTE_VAL_RoadCutFrame

**Primary read:** Asymmetric cut banks that create a clear visual corridor.  
**Components:** Left/right bank meshes, rock strata and sparse vegetation.  
**Placement:** Around an existing road-cut corridor.  
**Avoid:** Narrowing the actual route, hiding approaching threats or adding loose-rock collision hazards.

## MOD-008 route-framing review rules

- The opening must read as open from both approach directions.
- The visual frame must not contradict collision, navigation or map-boundary data.
- No route frame may hide a threat silhouette or critical objective cue at expected camera angles.
- Use shape and value to distinguish an opening from a blocked wall; do not rely on hue alone.
- Decorative lighting and foliage remain optional layers and must degrade gracefully at low graphics settings.
- Traversability, vaulting, jumping, climbing and collision are explicitly outside this model family.

# MOD-009 — Interaction-affordance presentation kit

**Purpose:** Provide consistent attachment points and presentation shapes for the existing interaction system. These models do not create interactables and must never independently signal that an action is valid.

## UI3D_InteractionAnchor

**Role:** Neutral attachment point for a world-space prompt or icon.  
**Form:** No visible geometry in normal play; optional editor-only marker is not part of the shipped presentation.  
**Rule:** Anchor position is authored per approved interactable. The server validates target identity and action eligibility.

## UI3D_AvailabilityFrame

**Role:** Shared outline/frame presentation around a valid target.  
**Form:** Simple, restrained contour that follows the target's approved bounds.  
**States:** Available and unavailable may use distinct icon/line treatment, but must retain shape and text/icon equivalents.  
**Rule:** Visibility and state are driven by authoritative interaction eligibility; the frame itself grants no access.

## UI3D_ProgressAttachment

**Role:** Neutral anchor for a progress indicator.  
**Form:** Attachment location only; progress graphics are supplied by the shared UI presentation layer.  
**Rule:** No self-animating ring, timer or percentage is embedded in the model. Progress values come from the authoritative action state.

## UI3D_StateBadgeHolder

**Role:** Consistent location for locked, active, interrupted and completed state icons.  
**Form:** Optional small plate or attachment mount with enough negative space for the common icon system.  
**Rule:** State badge must match the objective's legal state. Do not place static completion badges on reusable inactive props.

## UI3D_HighContrastOutlineProxy

**Role:** Alternate outline presentation for high-contrast accessibility settings.  
**Form:** Geometry/outline proxy sized to approved interactable bounds.  
**Rule:** Must not expand apparent collision, reveal hidden entities, or disclose information unavailable under the standard interaction rules.

## UI3D_ReducedMotionPulseProxy

**Role:** Optional reduced-motion equivalent to a standard availability cue.  
**Form:** Static emphasis or low-motion state transition; no continuous pulsing required.  
**Rule:** The reduced-motion presentation must convey the same availability information without rapid scale, opacity or brightness cycling.

## UI3D_InteractionIconMount

**Role:** Standard mount for a context-appropriate icon.  
**Form:** Neutral plate/anchor with consistent orientation and safe-space allowance.  
**Rule:** Icon choice, text, input glyph and action label are supplied by the shared UI system and must adapt to input device and localization.

## Affordance state mapping

| Authoritative condition | Presentation intent | Required non-color cue |
|---|---|---|
| Not a valid target | No actionable prompt | No action label or active frame |
| Valid and available | Show context action | Action icon plus readable label |
| Temporarily unavailable | Explain unavailable state where appropriate | Disabled/blocked symbol and text |
| In progress | Show current action progress | Progress shape plus text/value where needed |
| Interrupted | Preserve clear interruption state | Pause/interruption symbol and label |
| Completed | Show completion only where relevant | Completion symbol and text |

This table is a presentation mapping, not a definition of server eligibility or objective transitions. The authoritative interaction and objective contracts determine which conditions exist and when.

## MOD-009 accessibility and misuse checks

- Every color-coded state also has a shape, icon or text equivalent.
- Prompt placement must not cover the target's identifying silhouette or nearby threats.
- Icons and labels must remain readable at mobile scale and under localization expansion.
- Reduced-motion mode must not lose information or timing clarity.
- High-contrast presentation must not expose hidden targets or enlarge effective interaction range.
- Input glyphs must reflect the active input method; no model hardcodes keyboard-only instructions.
- No affordance is displayed solely because a decorative model contains an anchor.

# Cross-family authoring handoff

Before any future production asset work, the owner/design review should confirm:

1. Map-scale and player-camera conventions.
2. Route clearance and collision/navigation ownership.
3. Shared interaction state vocabulary and icon set.
4. Accessibility contrast, outline and reduced-motion standards.
5. Approved material palette and reuse strategy.
6. Device-specific geometry, texture and lighting budgets.
7. Which dressing clusters are approved for V1 versus later content.

## Future model ideas — queued, not yet specified

- A modular interior-dressing kit for the ranger station and research outpost.
- A shared door, gate and hatch component family with clear open/closed silhouettes.
- A map-edge and distant-background silhouette kit to reduce visual repetition.
- A non-gameplay weathering/decal atlas for flood staining, moss, rust and impact wear.
- A compact survivor-prop identity kit for non-competitive character storytelling.

These are backlog candidates only. No scope, production priority or gameplay role is approved by listing them here.
