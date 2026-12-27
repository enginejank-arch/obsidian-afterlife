# Material Surface and Damage-State Standards

**Scope:** Portfolio-wide reusable visual-production standards for surface families, weathering vocabulary, damage-state presentation and non-color state semantics.  
**Authority:** Shared Systems standards. Individual games adopt or adapt these rules through their own art-direction authority.  
**Status:** Reusable standards separated from the former mixed-scope AFTERLIFE/Ruined Season library.

> This document defines a reusable visual vocabulary only. It does not prescribe a game's palette, create textures/material instances, imply runtime destruction, or set numeric PBR/performance values.

## 1. Reusable principles

1. **Silhouette before surface.** Surface detail must never carry the only important recognition or gameplay signal.
2. **Value hierarchy before hue.** Major forms should remain separable in grayscale and at intended viewing scale.
3. **Reuse with authored variation.** Prefer a small family of reusable materials with controlled variants over unique noisy treatment on every part.
4. **Surface is not state.** Weathering, stains, cracks, rust, moss, ash or glow do not imply health, availability, functionality or objective state unless an authoritative system explicitly binds them.
5. **Accessibility parity.** Critical states need shape, icon, text or equivalent non-color communication.
6. **Performance restraint.** Prefer broad forms and reusable texture treatments over dense micro-detail, excessive transparency, high-frequency decals or costly dynamic effects.

## 2. Reusable material-family vocabulary

These are generic families, not a mandated palette. A project may add, remove or rename families through its own art authority.

| Family | General use | Controlled variant vocabulary |
|---|---|---|
| Timber / wood | Structures, furniture, crates, natural or built forms | Dry-worn, damp, stained, splintered edge, painted, patched |
| Metal | Frames, machinery, hardware, equipment | Faded paint, edge wear, oxidation, brushed, dented, wet |
| Concrete / masonry | Foundations, walls, infrastructure | Damp, sediment-stained, chipped, patched, moss seam |
| Stone | Natural terrain, retaining forms, landscape | Wet face, dry face, moss seam, chipped, sediment |
| Fabric / canvas | Clothing, soft goods, covers, shelters | Faded, damp, muddy hem, frayed seam, patched |
| Glass | Windows, instrument covers, lenses | Clear/dim, dusty, rain-streaked, cracked-intact, opaque/broken dressing |
| Polymer | Equipment casings, containers, utility housings | Scuffed, faded, stained, cracked casing, replacement panel |
| Organic / foliage | Bark, roots, plants and natural surfaces | Damp bark, moss patches, exposed break, leaf litter |
| Paper / labels | Notices, field records, packaging and dressing | Water-warped, torn, faded print, pinned, stained |

Projects should define their own approved families and variants; this table is a vocabulary, not an instruction to use every family.

## 3. Surface treatment vocabulary

| Treatment ID | Meaning | Typical compatible families | Guardrail |
|---|---|---|---|
| SURF-01 Broad wear | Large softened edge or handling wear | Timber, metal, polymer | Keep readable at distance |
| SURF-02 Stain | Broad tide, runoff or contact mark | Timber, concrete, paper | Narrative cue only |
| SURF-03 Oxidation | Restrained corrosion around joints/edges | Metal | Avoid uniform color coverage |
| SURF-04 Growth seam | Localized growth in cracks or sheltered joins | Stone, concrete, organic | Preserve route/silhouette edges |
| SURF-05 Impact dent | Broad deformation cue | Metal, polymer | Does not alter collision by itself |
| SURF-06 Surface crack | Controlled crack shape | Concrete, glass, polymer | Does not imply functional failure |
| SURF-07 Fabric fray | Localized seam/edge wear | Fabric | Preserve primary shape |
| SURF-08 Patch repair | Replacement plate, board or fabric patch | Timber, metal, fabric | Do not imply an active repair interaction |
| SURF-09 Mud / sediment | Broad low-frequency deposit | Stone, concrete, timber | Avoid walkable-ground clutter |
| SURF-10 Dust / deposit | Restrained broad accumulation | Universal dressing | Avoid particles and noisy micro-detail |

## 4. Damage-state presentation vocabulary

Damage states are presentation variants only. Health, interaction eligibility, objective progress and destruction rules belong to the owning authoritative gameplay system.

### DMG-00 — Baseline
Approved default treatment for the object. Baseline may be weathered; it does not mean new or pristine.

### DMG-01 — Worn
Broad edge wear, faded coating or softened treatment. No missing structural components and no implied loss of function.

### DMG-02 — Damaged
Visible dents, cracks, displaced panels or broken noncritical details. Preserve primary silhouette unless a separately approved variant defines otherwise.

### DMG-03 — Critical visual damage
Stronger deformation or missing nonessential pieces. Use only where a system explicitly supports this state; preserve identity and interaction location.

### DMG-04 — Repaired / patched
Visible replacement plate, timber patch, fabric patch or re-secured component. Show only when the authoritative object state confirms repair.

### DMG-05 — Disabled / inactive
Reduce or remove active presentation while preserving core silhouette. Distinguish from completed and decorative states through explicit icon/text where relevant.

### DMG-06 — Destroyed / nonfunctional dressing
Optional non-interactive wreckage for authored environmental storytelling. It is not a promise of runtime destruction; requires map clearance and collision review.

## 5. Non-color state semantics

- Palette is not state.
- Availability uses the shared interaction language plus icon/label, not material color alone.
- Progress uses the owning system's state vocabulary, not accumulating decals or unbounded emissive effects.
- Damage uses shape/surface change and explicit status icon/text where gameplay-relevant.
- Hazards use a defined warning grammar distinct from ordinary weathering and decorative accents.
- Completion uses a consistent symbol/label and state-bound presentation where appropriate.
- Reduced motion replaces continuous pulses with static emphasis or low-motion transitions.
- High contrast preserves the same information without revealing hidden targets or changing interaction range.

## 6. Reuse and review

1. Each project defines one approved base treatment and a small named variant set for each family it actually uses.
2. Assign variants by authored context, not random per-part noise.
3. Avoid competing high-contrast surfaces unless one is a deliberate functional affordance.
4. Keep labels, decals and warning stripes sparse.
5. Do not use texture detail as the only identifier for a gameplay-critical object.
6. Keep transparency exceptional and limited to a justified use.
7. Avoid runtime material cycling, flicker or animated surface effects unless separately approved.
8. Repaired/damaged variants preserve attachment points and interaction locations unless the gameplay contract explicitly says otherwise.

## 7. Required project adoption metadata

When a game adopts this standard, record:
- owning game and art-direction authority;
- selected material families and project-specific names;
- palette/mapping and intended map or asset uses;
- visual-only versus gameplay-state bindings;
- accessibility equivalents;
- performance fallbacks;
- provenance/license and source asset;
- review and approval status.

**No game-specific palette is defined here.** See each game's own material mapping document.
