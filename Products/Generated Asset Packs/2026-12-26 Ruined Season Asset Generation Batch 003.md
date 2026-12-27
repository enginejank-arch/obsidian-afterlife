# Ruined Season — Generated Asset Specification Batch 003
**Date:** 2026-12-26  
**Status:** Design-only asset specifications; not implemented, tested, imported, or published.  
**Source of truth:** Existing Ruined Season Visual and Audio Top-Candidate Curation, historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established), project dashboard, and design-only execution boundary.

## Batch selection rationale
This batch prioritizes assets that strengthen map identity and navigation while preserving gameplay readability, mobile performance, and fair counterplay. These are production briefs, not finished meshes, textures, sound recordings, or Roblox instances.

## Asset register

| ID | Asset | Map/use | Priority | Deliverable |
|---|---|---|---|---|
| ENV-FV-001 | Forgotten Valley landmark: Floodgate Control House | Forgotten Valley navigation anchor | P0 | Modular model kit brief |
| ENV-FV-002 | Flood-height environmental storytelling set | Forgotten Valley set dressing | P0 | Reusable decal/mesh family brief |
| ENV-HF-001 | Hollow Forest research outpost silhouette | Hollow Forest navigation anchor | P0 | Modular building kit brief |
| ENV-HF-002 | Hollow Forest canopy depth kit | Hollow Forest environment | P0 | Low-cost foliage composition brief |
| VFX-SH-001 | Shelter warmth / exterior storm transition | Shelter thresholds | P0 | State-driven lighting/VFX brief |
| VFX-WX-001 | Valley disaster phase atmosphere | Forgotten Valley | P0 | Three-state weather treatment brief |
| UI-INT-001 | Interaction affordance icon family | Shared | P0 | Shape-coded icon specification |
| AUD-MAP-001 | Hollow Forest acoustic identity bed | Hollow Forest ambience | P1 | Layered sound design brief |

## ENV-FV-001 — Floodgate Control House
**Purpose:** Create a recognizable skyline anchor that communicates infrastructure, flood history, and route orientation.

**Visual brief:** A compact, weather-beaten flood-control building with a raised control room, exterior maintenance stairs, heavy gate machinery, flood gauge markings, and a distinctive roof silhouette. Use damp concrete, oxidized metal, faded industrial paint, and restrained amber emergency fixtures. Keep the silhouette legible against storm skies.

**Variants:** Intact landmark; weathered close-range detail set; distant low-detail silhouette.

**Composition rules:** Landmark reads in grayscale and at phone-thumbnail scale. Do not place bright fixtures where they could be mistaken for objectives, exits, or interactables. Do not obscure routes or threat silhouettes.

**Performance notes:** Modular pieces, shared materials, limited unique textures, simplified distant geometry, no unnecessary moving machinery.

**Acceptance checks:** Readable at low brightness; recognizable from multiple approach directions; no false objective affordances; mobile-safe geometry and material count.

## ENV-FV-002 — Flood-Height Storytelling Set
**Purpose:** Add environmental history without substituting decoration for gameplay hazard information.

**Components:** Waterline wall decals, debris caught on railings, faded evacuation markings, silt bands, weathered warning placards, and a small set of non-interactive personal-object clusters.

**Rules:** Decorative waterlines never communicate a live hazard boundary. Signs must not imitate objective instructions. Clusters stay outside traversal clearance and interaction zones.

**Acceptance checks:** No blocked paths; no false interactables; legible material variation without high texture cost.

## ENV-HF-001 — Research Outpost Silhouette Kit
**Purpose:** Give Hollow Forest a memorable human-made landmark and a clear contrast against organic canopy forms.

**Visual brief:** A remote field-research station built from weathered timber, darkened metal framing, reinforced windows, antenna structures, and a compact covered entry. Distinctive roofline and antenna silhouette should remain recognizable through foliage.

**Modules:** Main wall segments, roof modules, window modules, entry canopy, antenna cluster, exterior equipment rack, and distant silhouette proxy.

**Rules:** Equipment props are decorative unless explicitly registered as gameplay interactables. Do not use glowing windows or lights as misleading route or objective signals.

**Acceptance checks:** Strong silhouette at distance; readable midground entry; no foliage occlusion of critical gameplay actors.

## ENV-HF-002 — Canopy Depth Kit
**Purpose:** Establish Hollow Forest's layered visual identity while retaining route and threat visibility.

**Components:** Foreground branch arches, midground trunk groups, distant canopy cards/meshes, ground-root clusters, and sparse moonlit gaps.

**Rules:** Maintain a clear playable midground. Avoid dense silhouettes behind likely threat approach lanes. Provide reduced-density/low-quality variants. No high-frequency particle or leaf animation loops.

**Acceptance checks:** Survivors and Warden remain readable; routes remain visible on low graphics; stable frame-time under multiplayer camera movement.

## VFX-SH-001 — Shelter Threshold Transition
**Purpose:** Visually communicate movement between exposed storm space and shelter without obscuring threats or exits.

**Treatment:** Gradual local reduction in rain density, softer interior light, subtle wet-surface transition, and restrained ambient mist outside the threshold.

**State contract:** Effects follow authoritative shelter/exposure state. Never infer safety from decorative lighting alone. Preserve explicit hazard indicators and gameplay UI.

**Accessibility/performance:** Reduced-effects option; no flashing; low particle count; no full-screen blur; avoid abrupt exposure changes.

**Acceptance checks:** Same gameplay information with effects disabled; exits remain visible; no misleading safe-state cue.

## VFX-WX-001 — Forgotten Valley Disaster Phase Atmosphere
**Purpose:** Reinforce the three broad disaster phases with a consistent visual grammar.

**Phases:** Approaching (distant cloud/debris movement and restrained warning light); Active (stronger environmental motion while keeping the playable area clear); Receding (motion and density ease back).

**Rules:** Phase changes must be driven by authoritative game state. Visual intensity must not conceal players, telegraphs, objectives, or traversal hazards. The actual hazard indicator remains separately readable and accessible.

**Acceptance checks:** Phase is distinguishable without color alone; no unfair visibility loss; reduced-effects mode retains equivalent information.

## UI-INT-001 — Shape-Coded Interaction Affordance Family
**Purpose:** Standardize interaction availability and state communication across HUD and world prompts.

**States:** Unavailable, available, in-progress, interrupted, completed.

**Visual system:** Distinct silhouettes and simple motion/state changes; color is supplementary only. Pair icons with concise localized labels where needed. Do not reuse objective-state iconography for decorative props.

**Rules:** Critical interaction information remains free and universal. Respect mobile safe areas, scalable text, contrast settings, and input modality.

**Acceptance checks:** Understandable in grayscale; distinguishable at small sizes; no color-only state; consistent between world prompt and HUD.

## AUD-MAP-001 — Hollow Forest Acoustic Identity Bed
**Purpose:** Establish a recognizable forest soundscape without masking footsteps, Warden cues, objectives, or captions.

**Layers:** Sparse wind through canopy, distant branch movement, restrained insect/animal texture, occasional low-level structure creak near the outpost, and intentional quiet windows.

**Mix rules:** Critical gameplay cues always outrank ambience. Mono-safe; comfortable on phone speakers; no constant sub-bass; no sudden startling peaks. Dynamic density may reduce ambience during high-information gameplay but must never remove a required warning.

**Accessibility:** No gameplay-critical meaning is carried by this ambience. Any later critical event cue requires a synchronized visual/caption counterpart.

**Acceptance checks:** Mono fold-down; low-volume intelligibility of critical cues; ambience ducking without pumping; no repeated short-loop fatigue.

## Shared production gates
1. Confirm each asset against the historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established) before implementation.
2. Preserve role, threat, objective, route, and hazard readability.
3. Provide mobile/lower-end variants and explicit geometry, texture, particle, and audio budgets before build.
4. Critical information must not depend on color, stereo, high volume, or hearing alone.
5. No copyrighted imitation or unlicensed source material.
6. Cosmetic treatments cannot alter hitboxes, visibility advantage, role recognition, telegraphs, or objective information.
7. Keep proposed cosmetics separate from core gameplay systems. Core cues and accessibility features remain universal.
8. Do not mark an asset built, validated, approved, or live until the corresponding owner gate and evidence exist.

## Status
- Specifications authored: 8
- Finished production assets: 0
- Imported to Roblox: 0
- Tested/validated: 0
- Approved for implementation by this document: 0
- Monetized or published: 0

## Related sources
- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]
- [[Products/Ruined Season Visual and Audio Product Specifications]]
- [[Design/Client/README - Client Experience]]
- [[Development Intelligence/Portfolio Dashboard]]
