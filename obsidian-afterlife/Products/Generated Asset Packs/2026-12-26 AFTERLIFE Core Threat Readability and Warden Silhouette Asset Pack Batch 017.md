# AFTERLIFE — Core Threat Readability and Warden Silhouette Asset Pack

**Date:** 26 December 2026  
**Batch:** 017  
**Status:** Vault-only visual/model design specifications; proposed, pending owner approval.  
**Selection basis:** AFTERLIFE Visual and Audio Top-Candidate Curation (V02 three-value gameplay composition, V04 Warden silhouette language, V05 disaster phase visual grammar, V17 localized impact punctuation, V24 accessibility contrast variants); P2 Visual, Animation, Model, Audio and VFX Production Reconciliation.  
**Execution boundary:** Written specifications only. No meshes, textures, rigs, animations, VFX files, Roblox instances, source implementation, imports, tests, Studio execution, publishing or deployment.

## 1. Why this batch comes first

Threat readability is the highest-priority cross-modal visual system. Survivors must identify the Warden, understand the beginning and end of a threat action, and retain a fair opportunity to react. The Warden must remain visually distinct from environmental dressing. These assets therefore precede optional cosmetics, decorative polish and monetizable presentation.

This pack refines existing approved direction and candidate abilities. It does not invent new abilities, hitboxes, attack ranges, damage, cooldowns, movement, concealment rules, hazard timing or victory conditions. All action phases and gameplay state remain owned by the authoritative gameplay systems.

## 2. Shared production contract

- **Authority:** visual presentation follows server-confirmed role, ability identity and phase. An animation, mesh, particle or light never commits gameplay.
- **Fairness:** no variant changes apparent reach, hitbox, movement speed, concealment, detection, attack timing or counterplay.
- **Readability:** preserve the Warden's outline against foreground, midground and background in grayscale, low brightness and reduced graphics.
- **Cross-modal parity:** every critical threat cue has a visual and text/caption equivalent; audio is supplementary, never the sole warning.
- **Accessibility:** no critical state depends on hue, stereo, high brightness, screen shake or rapid flashing.
- **Performance:** use bounded geometry, restrained materials, low-cost fallback forms and authored LOD classes. Numeric budgets remain TBD until device targets are approved.
- **Lifecycle:** wind-up, active, recovery, interrupted and unavailable states must match the authoritative ability contract. Rejected or stale requests show no active presentation.
- **Identity:** cosmetic outfit or material variation cannot alter the approved Warden silhouette grammar or confuse Survivor identity.

## 3. Asset register

| ID | Asset family | Priority | Status |
|---|---|---:|---|
| VIS-THR-017-A | Warden three-value silhouette and contour kit | P0 | Specified |
| ANIM-THR-017-B | Threat action phase pose-readability atlas | P0 | Specified |
| VIS-THR-017-C | Telegraph shape and impact punctuation library | P0 | Specified |
| VIS-ENV-017-D | Gameplay composition and contrast review plates | P0 | Specified |
| VIS-ACC-017-E | Low-graphics and reduced-effects parity set | P0 | Specified |
| VIS-THR-017-F | Warden cosmetic silhouette compatibility sheet | P1 | Specified |

Identifiers are descriptive proposal IDs for this batch, not registered production IDs or Roblox asset IDs. Promotion into canonical registries requires a duplicate-ID check and owner approval.

---

## 4. VIS-THR-017-A — Warden Three-Value Silhouette and Contour Kit

**Purpose:** Make the Warden immediately distinguishable from trees, deadwood, rocks, structures and survivor forms without relying on color.

### Design deliverables
1. **Primary contour sheet:** front, side, rear and three-quarter silhouette views using the approved Warden design only.
2. **Negative-space landmarks:** document the existing head/upper-body contour, shoulder/arm separation, torso taper and leg spacing that make the approved form recognizable.
3. **Value separation studies:** light, mid and dark value arrangements against forest canopy, open sky, wet ground, facility walls and interior darkness.
4. **Distance tiers:** near, mid and far silhouette reductions. Preserve the primary contour before secondary detail.
5. **Pose-safe contour checks:** idle, locomotion, wind-up, active, recovery and interrupted poses, using only already specified animation states.
6. **Material restraint sheet:** approved surface families and roughness/value variation that do not create emissive or reflective visibility advantages.

### Acceptance criteria
- The Warden is identifiable in grayscale thumbnails and at phone-scale viewing size.
- Arms and legs do not merge into one unreadable mass during critical poses.
- Environmental branches, antennae and debris do not create false Warden-like contours in common sightlines.
- Cosmetic surface variants preserve the same primary outline and apparent body proportions.
- The Warden remains distinguishable at reduced brightness without an always-on glow.

### Dependencies
Approved Warden character model sheet, final rig proportions, camera references, map lighting direction and the existing animation specification matrix.

### Explicit exclusions
No new anatomy, appendages, weapons, abilities, hitbox changes, emissive tracking effect or new character identity is introduced.

---

## 5. ANIM-THR-017-B — Threat Action Phase Pose-Readability Atlas

**Purpose:** Make the temporal structure of an existing threat action understandable before its gameplay consequence occurs.

### Required pose plates
For each already-approved Warden action, create a neutral study of:
- **Idle / available:** stable baseline pose.
- **Wind-up:** unmistakable anticipation pose with readable limb separation and direction.
- **Commit / active:** action pose aligned to the approved ability phase.
- **Recovery:** clear end-of-action pose that does not resemble a second attack.
- **Interrupted / cancelled:** visibly distinct reaction that cannot be mistaken for a successful hit.
- **Unavailable:** neutral fallback pose where the ability is not valid.

The atlas is a pose-design reference, not a new animation asset or a frame-by-frame timing prescription.

### Readability rules
- The wind-up must be distinguishable from idle and locomotion at expected gameplay camera distance.
- The active pose must not hide the Warden's body behind a full-screen effect.
- Recovery must not imply that the attack remains active.
- Interrupted/cancelled presentation must never imply damage or objective progress.
- No animation-authored displacement, hitbox, damage, teleport, root-motion authority or state transition is added.
- The same authoritative phase is rendered consistently by all clients; local playback cannot invent a phase.

### Acceptance criteria
- Blind silhouette review can classify each pose as wind-up, active, recovery or interrupted.
- Wind-up remains visible under map lighting and reduced graphics.
- The pose atlas agrees with existing ThreatService ability IDs and animation registry entries.
- Missing animation fallback remains readable and does not change gameplay.

### Dependencies
ThreatService ability catalog, CombatService phase ownership, approved Warden rig and the existing animation registry. Exact timing and animation IDs remain unchanged/TBD unless separately approved.

---

## 6. VIS-THR-017-C — Telegraph Shape and Impact Punctuation Library

**Purpose:** Standardize restrained visual grammar for threat telegraphs and their confirmed outcomes.

### Presentation families
- **Directional anticipation:** a compact shape language aligned to the already-authorized attack direction or region.
- **Area anticipation:** a bounded outline that matches the server-defined affected region exactly, where an existing ability uses an area.
- **Commit punctuation:** one brief, localized accent at the confirmed active transition.
- **Recovery settle:** a clear visual reduction/removal that communicates the end of the active phase.
- **Rejected / cancelled:** no active-impact accent; use only a neutral cancellation treatment if the existing UI/state contract calls for it.

### Constraints
- Never draw a larger or smaller affected region than the authoritative gameplay boundary.
- Do not add persistent tracking marks, exact target markers or through-wall indicators.
- No screen-wide flash, strobe, forced camera shake, heavy blur or high-frequency pulse.
- Particles remain bounded and cannot obscure survivor/Warden silhouettes, exits, objective prompts or counterplay routes.
- A visual impact accent appears only after the matching authoritative phase/event; it cannot report a hit by itself.
- Shape and label carry meaning independently of color.

### Acceptance criteria
- Telegraph onset, active phase and recovery are visually distinct.
- Reduced-effects mode retains equivalent onset/active/recovery information.
- No effect implies a hit when the server rejects or cancels the action.
- The outline matches the approved hit/area definition under every camera and graphics setting.

### Dependencies
Existing threat ability contracts, event IDs, HUD/caption cue mapping and the approved effect adapter. Do not create new ability semantics.

---

## 7. VIS-ENV-017-D — Gameplay Composition and Contrast Review Plates

**Purpose:** Turn the approved three-value composition principle into repeatable map-art review evidence.

### Review plate set
Create matched screenshots or static mock plates for representative views in:
- Forgotten Valley: open floodplain, industrial infrastructure, shelter threshold, storm/dusk and darkened power state.
- Hollow Forest: open path, dense canopy, research-facility exterior, interior threshold and moonlit clearing.

Each plate labels three visual layers:
1. **Actors and critical cues:** Survivor, Warden, active telegraph, interaction prompt.
2. **Playable space:** traversable route, objective station, shelter entrance and relevant boundary.
3. **Background:** distant skyline, foliage wall, roofline and non-playable dressing.

### Review questions
- Can a player separate actor from background at a glance?
- Does the route remain obvious without relying on a bright color?
- Is the Warden outline preserved against the most common local background?
- Does the telegraph remain visible without covering the target or route?
- Are objective and shelter affordances distinct from decorative props?
- Does the same hierarchy survive grayscale, low brightness and mobile safe-area crops?

### Acceptance criteria
- Every reviewed scene has a clear actor / playable-space / background hierarchy.
- Critical silhouettes and prompts survive grayscale and small-screen review.
- Background detail never outranks an active threat cue.
- Plates record camera, graphics assumptions and unresolved map dependencies rather than pretending to prove runtime behavior.

### Dependencies
Approved map blockouts, camera/FOV references, final HUD safe-area rules and current map lighting specifications.

---

## 8. VIS-ACC-017-E — Low-Graphics and Reduced-Effects Parity Set

**Purpose:** Ensure players using lower graphics quality or reduced effects receive the same essential threat information.

### Required paired states
For every critical threat presentation in this batch, record:
- Full presentation.
- Low-graphics presentation.
- Reduced-effects presentation.
- Low-brightness / grayscale review.
- Audio-muted review.

### Parity rules
- Preserve silhouette, direction, phase and affected-region information.
- Simplify particles and material complexity before removing a critical outline or marker.
- Replace expensive distortion with a stable shape/value cue, not with silence or absence.
- Captions/text labels must use the same semantic event and phase as the visual.
- No setting may increase or reduce the gameplay warning window or alter ability behavior.

### Acceptance criteria
- All modes communicate the same critical event and state.
- No critical information is color-, audio- or effect-dependent.
- The low-cost variant avoids high particle counts and expensive full-screen effects.
- The parity review is documented separately from performance verification.

### Dependencies
Accessibility settings specification, HUD/caption event contract, target device tiers and the approved critical-cue inventory.

---

## 9. VIS-THR-017-F — Warden Cosmetic Silhouette Compatibility Sheet

**Purpose:** Prevent future non-gameplay Warden presentation variants from weakening recognition or creating competitive differences.

### Review dimensions
- Primary head and shoulder contour.
- Arm/hand separation during attack poses.
- Leg/torso proportions and apparent reach.
- Contrast against both map palettes.
- Reflective/emissive surface coverage.
- Readability of wind-up and recovery poses.
- Compatibility with low graphics and reduced effects.

### Rules
- Cosmetic changes cannot change apparent reach, hitbox, concealment, movement or detection.
- No cosmetic may obscure a critical body landmark or attack pose.
- No paid variant may receive clearer or less clear telegraphs.
- No extra particle trail, glow or audio cue may create a gameplay advantage.
- Any variant failing the silhouette gate is rejected or redesigned before owner review.

### Acceptance criteria
- All variants pass the same silhouette and phase-readability plates as the base design.
- Survivor/Warden role recognition remains unchanged.
- Cosmetic status is explicit; no variant is described as approved or monetizable by this document.

### Dependencies
Final Warden base model, cosmetic catalog governance and owner approval of any cosmetic scope.

---

## 10. Cross-asset review checklist

- [ ] Existing gameplay ability/state IDs are referenced, not recreated.
- [ ] Wind-up, active, recovery and interrupted states match the authoritative contract.
- [ ] No model, animation or effect owns damage, movement, hitbox or objective state.
- [ ] Warden and Survivor remain distinct in grayscale and at mobile scale.
- [ ] Telegraph geometry matches the authoritative region exactly.
- [ ] Reduced-effects and low-graphics modes preserve equivalent gameplay information.
- [ ] Critical cues have visual/text equivalents and remain understandable with audio muted.
- [ ] No full-screen flash, strobe, forced camera shake or persistent opaque effect.
- [ ] Cosmetic variants do not alter role recognition or competitive readability.
- [ ] Asset IDs, dimensions, budgets and owner decisions remain TBD until approved.
- [ ] All deliverable states are labeled honestly as written specification, prototype, integrated, verified or released.

## 11. Delivery truth and promotion gate

| Measure | Current result |
|---|---:|
| Written asset specifications | 6 |
| Meshes / textures / rigs created | 0 |
| Animation files created | 0 |
| VFX files created | 0 |
| Roblox assets imported | 0 |
| Runtime or Studio tests performed | 0 |
| Owner-approved production items | 0 |

**Next gate:** review this pack against the approved Warden model/animation registries and ThreatService contracts; resolve any duplicate IDs; then obtain explicit owner authorization before any binary production, import or implementation.

## Related vault sources
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard]]
- [[Research/AFTERLIFE Wave 1 Animation Specification Matrix]]
- [[API Contracts/ThreatService - API Contract]]
- [[Architecture/2026-12-26 P1 Map Threat Combat Survivor and Escape Design Reconciliation]]
