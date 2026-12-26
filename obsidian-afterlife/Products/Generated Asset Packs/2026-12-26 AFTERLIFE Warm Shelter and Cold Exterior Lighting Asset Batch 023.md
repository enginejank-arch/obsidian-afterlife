# AFTERLIFE — Warm Shelter and Cold Exterior Lighting Asset Batch 023

**Date:** 26 December 2026  
**Batch:** 023  
**Status:** Vault-only written visual asset specifications; proposed, pending owner and art-direction approval.  
**Selection basis:** V03 warm-safe / cold-danger lighting grammar, V02 three-value gameplay composition, V12 shelter visual decompression, V22 cosmetic material language and V24 accessibility contrast variants in [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]].  
**Execution boundary:** Written asset specifications only. No images, textures, light instances, meshes, scripts, source changes, runtime lighting, imports, tests, publishing or deployment.

## 1. Purpose

Define a coherent lighting-art asset family for the established AFTERLIFE maps. The intended contrast is a restrained warm interior/shelter palette against cooler exposed exterior environments, with readable transitions at thresholds and clear separation between actors, playable space and background.

This is a visual direction and asset handoff document, not a lighting implementation or a claim that shelter protection, safety, threat proximity or objective state can be inferred from illumination. Existing authoritative game state remains the only source of gameplay truth.

## 2. Core lighting grammar

### Three-value composition

Every reviewed scene should preserve three broad visual layers:

1. **Actors and critical cues:** strongest reliable silhouette/value separation.
2. **Playable space and routes:** readable ground planes, thresholds, openings and objective approaches.
3. **Background and atmosphere:** lower-priority scenic value group, never competing with actors or routes.

### Warm/cold contrast

- Warm amber is a material and atmosphere language for approved shelter/interior spaces, not a guarantee of safety.
- Cool slate/blue-grey is an exterior/environment palette, not a danger indicator.
- Neutral transition zones prevent abrupt value jumps at doorways and windows.
- No critical gameplay state may be communicated by hue, brightness, shadow, flicker or light color alone.
- A warm pool of light must not imply a safe zone, healing, invulnerability, protection or shelter eligibility.
- A dark area must not imply concealment, stealth advantage or a hidden threat.

### General restrictions

- No strobing, rapid flicker, full-screen whiteout or forced camera exposure changes.
- Avoid hard shadow patterns that imitate characters, Warden silhouettes, objective markers or route arrows.
- Do not use lighting to reveal hidden entities or conceal visible ones.
- No new lighting triggers, state machines, day/night cycles or weather behavior are defined.
- Exact brightness, color temperature, range, falloff, shadow settings, device budgets and numeric lighting values remain TBD.

## 3. Asset register

| Proposed ID | Asset family | Scope | Priority |
|---|---|---|---|
| LGT-023-A | Shelter warm-pool lighting reference set | Shared shelter interiors | P0 |
| LGT-023-B | Cool exposed-exterior lighting reference set | Both maps | P0 |
| LGT-023-C | Threshold and doorway transition set | Both maps | P0 |
| LGT-023-D | Practical fixture model/dressing family | Both maps | P1 |
| LGT-023-E | Window spill and interior silhouette treatment | Both maps | P1 |
| LGT-023-F | Landmark focal-light restraint set | Existing landmarks only | P1 |
| LGT-023-G | Grayscale, low-brightness and reduced-effects review plates | Shared | P0 |

These are descriptive proposal IDs, not registered production IDs or Roblox asset IDs.

## 4. LGT-023-A — Shelter warm-pool lighting reference set

**Purpose:** Establish a visually calmer, warmer interior composition in already-approved shelter spaces.

**Reference variants**
- Compact warm work area with a clear central activity surface.
- Warm wall/ceiling bounce with darker peripheral corners that remain readable.
- Broad, low-intensity fixture pool over approved shelter furnishings.
- Neutral transition view showing the warm interior meeting cool exterior spill.

**Art direction**
- Use broad, soft value masses rather than tiny bright emitters.
- Keep faces, hands, character silhouettes and interaction surfaces readable.
- Warmth should come from the overall material/light relationship, not a single saturated orange source.
- Preserve visible exits and route openings; avoid dark doorway silhouettes.

**Rules**
- Illumination does not grant safety, healing, protection, objective progress or interaction availability.
- Do not make a shelter visually resemble an invulnerable safe room.
- Do not hide a player, Warden or interactable in dark peripheral regions.
- No dynamic flicker or powered/unpowered behavior is included.

**Acceptance**
- Shelter remains legible at low brightness and in grayscale.
- Actors and exit openings remain distinct.
- Warm palette does not overpower HUD or critical cues.

## 5. LGT-023-B — Cool exposed-exterior lighting reference set

**Purpose:** Establish a coherent exterior value language across storm-exposed Forgotten Valley and the Hollow Forest.

**Reference variants**
- Forgotten Valley overcast/cool exterior baseline.
- Hollow Forest cool canopy-filtered baseline.
- Exposed street/clearing composition with open sky value.
- Tree-lined or built-edge composition with clear midground route plane.

**Art direction**
- Use cool neutral/slate value grouping without making all surfaces uniformly blue.
- Keep route ground planes distinct from background foliage, rock and architecture.
- Preserve the Warden and survivor silhouettes against both open sky and dense background masses.
- Keep distant scenery subdued and broad.

**Rules**
- Exterior darkness must not be used to create concealment advantages.
- Avoid high-contrast foliage shadows that mimic moving actors.
- Do not reduce baseline visibility below the approved gameplay readability target.
- No dynamic weather or time-of-day system is defined.

**Acceptance**
- Actor silhouettes remain separable from the map at representative camera angles.
- Routes and map boundaries remain clear.
- Grayscale and reduced-graphics variants retain the same essential information.

## 6. LGT-023-C — Threshold and doorway transition set

**Purpose:** Avoid abrupt visual jumps between warm interior spaces and cool exterior environments.

**Reference variants**
- Interior-to-exterior doorway with a neutral transition band.
- Exterior-to-interior view with interior fixtures visible but not blown out.
- Open doorway with readable frame, floor threshold and adjacent route.
- Window/covered opening with controlled spill and no misleading silhouette.

**Art direction**
- Keep doorframe, threshold and floor-plane values distinct.
- Use soft, broad transition rather than a sharp bright halo.
- Ensure the interior is not crushed into darkness when viewed from outside.
- Ensure the exterior remains readable when viewed from the warm interior.

**Rules**
- A bright doorway is not an exit marker or extraction cue.
- A dark doorway is not a concealment zone.
- Do not add volumetric beams or glare that obscure occupants.
- Door state and collision remain owned by approved map/gameplay systems.

**Acceptance**
- Players can read the opening and its floor plane in both viewing directions.
- No false route, objective or safe-zone cue is created.
- Transition is consistent across display brightness settings.

## 7. LGT-023-D — Practical fixture model and dressing family

**Purpose:** Provide restrained visible fixtures that support the lighting grammar without adding new systems.

**Proposed fixture families**
- Compact shielded wall lamp housing.
- Simple ceiling-mounted utility fixture.
- Protected exterior bulkhead housing.
- Small work-light housing for approved utility interiors.
- Non-emissive fixture shell for unpowered/neutral dressing where already appropriate.

**Construction direction**
- Broad, simple housing silhouette with minimal protrusions.
- Reuse approved metal, polymer and weathered paint materials.
- Keep fixture geometry independently replaceable from building shells.
- Avoid exposed thin cables or fragile geometry that reads as clutter at mobile scale.

**Rules**
- This family defines visible fixture models only; it does not specify bulbs, light instances, switches, power states, alarms or interaction.
- No flashing emergency beacon, rotating lamp, strobe or high-intensity searchlight.
- Fixture placement must not imitate an objective marker, exit sign or player outline.

**Acceptance**
- Fixture is recognizable without relying on emitted light.
- Model remains visually quiet at gameplay distance.
- No unapproved interaction, power or warning behavior is implied.

## 8. LGT-023-E — Window spill and interior silhouette treatment

**Purpose:** Establish consistent visual treatment for existing windows and visible interior depth.

**Reference variants**
- Low-intensity warm spill from an approved inhabited-looking interior.
- Neutral/dim window with opaque or restrained glazing.
- Window with broad interior silhouette masses and no detailed contents.
- Boarded or weathered window treatment consistent with existing shell assets.

**Rules**
- Window brightness cannot reveal hidden players, NPCs, objectives or resources.
- Interior silhouettes must be generic static dressing, not actors or readable equipment.
- Reflections must not create false silhouettes or mask actual occupants.
- No window light implies a powered facility, active objective or safe area unless an approved state independently communicates it.

**Acceptance**
- Window treatment does not compete with actors or critical cues.
- No false player/creature silhouette appears in reflections.
- Interior depth remains decorative and non-interactive.

## 9. LGT-023-F — Landmark focal-light restraint set

**Purpose:** Keep existing landmarks identifiable without turning decorative light into a false navigation or objective signal.

**Eligible existing contexts**
- Forgotten Valley emergency infrastructure and evacuation landmark silhouettes.
- Existing ranger-station frontage.
- Hollow Forest research-outpost exterior and approved facility interior.

**Reference variants**
- Neutral landmark massing with no emissive accent.
- Restrained practical fixture accent integrated into existing architecture.
- Low-contrast skyline separation treatment.
- Weathered/non-emissive fallback.

**Rules**
- Do not add a beacon, spotlight, flashing signal, glowing window cluster or directional beam that suggests objective availability or escape readiness.
- Do not create a new landmark or imply a new map route.
- Landmark emphasis must remain subordinate to actors and route readability.
- Any state-dependent light requires separate approval and authoritative state mapping.

**Acceptance**
- Landmark remains recognizable by silhouette and structure when all lights are disabled.
- Focal treatment does not resemble an objective marker.
- Grayscale and low-brightness review preserves the hierarchy.

## 10. LGT-023-G — Accessibility and fallback review plates

**Purpose:** Ensure the lighting grammar remains fair and readable across supported settings.

**Required review conditions**
- Full authored lighting reference.
- Grayscale conversion.
- Low-brightness display simulation.
- Reduced-effects presentation.
- Simplified/mobile graphics presentation.
- Warm/cool hue removal to test non-color meaning.
- Actor/route/objective silhouette comparison on both maps.

**Rules**
- These are review references only, not UI overlays or post-processing scripts.
- Reduced-effects settings cannot remove an essential gameplay warning.
- Lighting cannot become the only carrier of critical state.
- No extra outline or reveal effect may expose hidden information beyond the approved baseline.

**Acceptance**
- Warden, survivors, objectives, exits and routes remain readable in every review condition.
- Warm/cold contrast is atmospheric only.
- Visual hierarchy remains intact without color or dynamic effects.

## 11. Cross-map composition matrix

| Context | Dominant palette intent | Primary read | Must remain visible |
|---|---|---|---|
| Forgotten Valley exterior | Cool slate, storm-muted earth | Street/terrain route and landmark silhouette | Actors, flood-related critical indicators, exits |
| Hollow Forest exterior | Cool canopy-filtered values | Playable midground separated from forest depth | Actors, route openings, threat tells |
| Approved shelter interior | Restrained warm amber and neutral materials | Shelter structure and usable interior layout | Exits, actors, approved interactions |
| Research/ranger interior | Neutral practical light with restrained warm accents | Room structure and equipment grouping | Doorways, actors, approved objectives |
| Threshold | Balanced neutral transition | Opening and floor plane | Both sides of route and occupants |

## 12. Handoff and production gates

Before any implementation:
1. Confirm the approved map/shelter locations and existing lighting ownership.
2. Review the approved Art Direction Bible and current lighting conventions.
3. Define numeric brightness, color, range, shadow and performance budgets through owner/technical-art review.
4. Validate character, Warden, route, objective and exit readability at representative camera angles.
5. Check grayscale, low brightness, mobile/low graphics and reduced-effects conditions.
6. Confirm that all state-dependent presentation follows an authoritative source and does not invent gameplay meaning.
7. Record provenance and owner approval.

No numeric values, map coordinates, light counts, asset IDs or gameplay effects are invented here.

## 13. Lifecycle status

| Stage | Status |
|---|---|
| Candidate selection from vault curation | Complete |
| Written asset specification | Complete |
| Reference images / textures generated | Not created |
| Fixture meshes created | Not created |
| Light instances or runtime systems authored | Not created |
| Roblox import / asset IDs | None |
| Source integration | None |
| Accessibility/mobile validation | Not performed |
| Owner/art-direction approval | Pending |

## Related vault sources

- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Shelter and Objective Prop Model Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Cross-Modal Critical Cue Asset Kit Batch 018]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Weather Phase Visual Transition Asset Batch 022]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Civic and Commercial Frontage Model Batch 021]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Architecture/Design Reconciliation and Owner Decisions]]
