# AFTERLIFE — Wave 1 Generated Asset Pack 03: Map Kits and Character Performance

**Date:** 26 December 2026  
**Status:** Vault-only written asset briefs; proposed, not production-approved  
**Destination:** `Products/Generated Asset Packs` / Research asset archive  
**Source basis:** Approved Art Direction Bible v1.0; Map Manifest and Objective Graph Design; ThreatService catalog proposal; Map Resource, Item, Recipe and Shelter Catalog Handoff; prior Wave 1 packs 01–02.  
**Execution boundary:** Documentation only. No images, meshes, textures, rigs, animations, audio files, asset IDs, scripts, tests, Studio/runtime work, publishing or deployment were created.

## Selection logic

This batch prioritizes assets that clarify the two map identities, support required objective routes, make threat counterplay readable and provide reusable visual storytelling. Every asset is a candidate brief. Exact coordinates, dimensions, asset hierarchy, quantities, material budgets and final fiction remain subject to the map manifests and owner approval. The Hollow Forest extraction mechanism is intentionally abstract.

## Shared production rules

- Premium cinematic stylized survival horror; midnight blue, charcoal, storm grey, muted teal, weathered green and ash grey, with restrained ember orange, warm amber, muted red and pale moonlight.
- Gameplay-critical geometry, silhouettes, interaction markers and telegraphs outrank decorative detail.
- Every major prop needs a readable low-detail/mobile silhouette and a low-effects fallback.
- Use modular pieces and shared materials where they preserve identity; avoid unique meshes for trivial variations.
- Environmental storytelling may suggest history but must not hide routes, objective markers, player silhouettes or threat tells.
- No prop may create an unapproved gameplay affordance, cover advantage, objective shortcut, resource source or collision obstruction.
- Do not assign final dimensions, coordinates, yields, interaction ranges or numeric tuning in an art brief.

---

## MAP KIT — THE FORGOTTEN VALLEY

### FV-ENV-01 — Emergency Power Yard
**Purpose:** Visual anchor for candidate objective `FV_RESTORE_POWER`.

**Asset family**
- Weathered utility shed with a distinct roofline and readable door silhouette.
- Exterior transformer enclosure and cable runs.
- Manual service panel with a large, shape-coded state face.
- Portable work light and a small cluster of repairable-looking components.
- Grounding posts, cable guards and storm-damaged fencing.

**Visual treatment:** Cold wet metal, dark concrete, oxidized fasteners and restrained amber status lighting. Electrical state must be communicated by icon/shape and text as well as color.

**State variants:** Dormant, visibly damaged, interaction-ready, restored, blackout-affected. These are presentation states only; authoritative objective state controls which variant appears.

**Do not imply:** A player can repair arbitrary power objects, that the shed itself is the only valid power route, or that a light being on proves the objective committed.

### FV-ENV-02 — Emergency Communications Station
**Purpose:** Landmark and objective presentation for candidate `FV_RESTORE_COMMS`.

**Asset family**
- Compact civic/emergency building exterior with antenna silhouette.
- Interior console desk, map board, handset/radio cluster and cable entry.
- Roof antenna with a distinctive broken-versus-restored silhouette.
- Exterior service hatch and weatherproof junction box.

**Visual treatment:** Muted teal and storm grey; one restrained warm signal accent after confirmed restoration. Keep the antenna legible against the skyline at phone scale.

**State variants:** Silent, damaged, powered-but-not-connected (only if supported by the final state model), restored/active.

**Dependency note:** Do not visually show a completed communications state before the authoritative `FV_RESTORE_COMMS` state is complete. Power dependency remains governed by the map graph.

### FV-ENV-03 — Flood Corridor and Waterline Story Kit
**Purpose:** Map identity, route comprehension and candidate `FV_FLASH_FLOOD` counterplay.

**Asset family**
- Flood-height residue bands on walls and utility structures.
- Debris caught on railings and fence corners.
- Drain grates, culvert mouths and visible flow channels.
- High-ground route markers integrated into architecture.
- Reusable sandbag/flood-barrier modules, visually distinct from ordinary resource piles.

**Visual treatment:** Layered water staining, silt, wet concrete and weathered paint. Use a consistent waterline material gradient that reads in grayscale.

**State variants:** Dry aftermath, rising-water warning, active bounded hazard, receded water. The waterline must not obscure the actual hazard boundary or falsely imply a safe route.

**Fairness gate:** Hazard boundary, warning interval and safe counterplay route must match server-owned hazard data; the art cannot invent or move gameplay boundaries.

### FV-ENV-04 — Evacuation Route Repair Set
**Purpose:** Support candidate `FV_CLEAR_EVAC_ROUTE` and `FV_STAGE_EVACUATION`.

**Asset family**
- Collapsed-but-readable road barrier modules.
- Bent guardrail segments and repairable bridge-edge dressing.
- Debris piles with clear walkable/collision boundaries.
- Emergency supply staging pallets and sealed equipment cases.
- Roadside evacuation signage with strong icon + text hierarchy.

**Visual treatment:** Weather-beaten civic infrastructure, muted red emergency paint and reflective pale details. Keep the route's navigable width visually obvious.

**State variants:** Blocked, work-in-progress, cleared, staged. Only the authoritative objective state may switch completion presentation.

**Do not imply:** A decorative barrier is interactable, a staged crate is a confirmed inventory grant, or an alternate route is approved unless the manifest defines it.

### FV-ENV-05 — Mountain Evacuation Vista
**Purpose:** Long-range identity landmark and final-escape visual destination for `FV_FINAL_EVAC`.

**Asset family**
- Distinctive mountain cut / ridgeline silhouette.
- Distant evacuation staging structure with a readable roof and beacon profile.
- Layered road approach, retaining walls and storm-damaged roadside props.
- Final interaction plinth/marker kept visually separate from decorative beacon dressing.

**Visual treatment:** Pale moonlight or storm break behind a charcoal ridge; restrained amber at the confirmed active evacuation destination.

**State variants:** Distant/inactive, prepared, active sequence, individual escape confirmation. Do not depict an unapproved vehicle, aircraft or exact extraction mechanism.

**Fairness gate:** The vista must aid orientation but cannot reveal hidden survivor positions or communicate unearned escape eligibility.

---

## MAP KIT — THE HOLLOW FOREST

### HF-ENV-01 — Forest Edge Threshold
**Purpose:** Establish map identity and a legible transition from orientation space to higher-risk woodland.

**Asset family**
- Distinctive split-trunk / leaning-tree silhouette pair.
- Forest-edge trail sign with icon-led direction family.
- Low rock shelves and root clusters that frame rather than block the path.
- Distant canopy layers with a controlled central break.
- Small evidence cluster: abandoned trail marker, weathered field ribbon, empty supply wrap.

**Visual treatment:** Deep forest green, charcoal bark, cool mist and small pale-moonlight openings. Use three depth layers; avoid continuous opaque foliage walls.

**Readability gate:** Keep the primary path edge and player silhouette separable at mobile resolution and low graphics.

### HF-ENV-02 — Research Facility Exterior Identity
**Purpose:** Anchor candidate `HF_DISCOVER_ACCESS` and `HF_RESTORE_FACILITY`.

**Asset family**
- Original low-rise research building with a distinctive roofline and offset service wing.
- Exterior generator/service bay, cable conduit and weathered access signage.
- Roof vent cluster and one recognizable long-range facility silhouette.
- Window families: intact, boarded, cracked and darkened.
- Facility perimeter fence modules with clearly visible openings where routes exist.

**Visual treatment:** Weathered concrete, oxidized metal, muted teal institutional paint and restrained pale interior light. Avoid generic sci-fi neon.

**State variants:** Dormant, access discovered, damaged, system restored. A light turning on must not imply objective completion unless the server state says so.

### HF-ENV-03 — Underground Facility Descent Kit
**Purpose:** Make the high-risk underground objective zone understandable without deciding the facility's story.

**Asset family**
- Stairwell / ramp entrance modules with clear top and bottom sightlines.
- Repeating but non-identical structural ribs.
- Utility conduit bundles, maintenance panels and water seepage.
- Door frames and threshold markings that distinguish route, locked boundary and ordinary wall.
- Emergency wall lights with low-effects equivalents.

**Visual treatment:** Ash-grey concrete, damp seams, deep charcoal recesses and controlled amber utility light. Use local pools of light rather than dense fog.

**Safety gate:** Do not use darkness, fog or decorative cables to hide an active threat telegraph, required interaction marker or exit.

### HF-ENV-04 — Extraction Preparation Equipment Family
**Purpose:** Support candidate `HF_PREPARE_EXTRACTION` and `HF_ACTIVATE_EXTRACTION` without locking in extraction fiction.

**Asset family**
- Modular sealed equipment cases with distinct shape-coded categories.
- Portable power/control unit with blank or abstract interface.
- Cable spool, clamp set and protective transit frame.
- A neutral interaction plinth that can be reskinned once extraction fiction is approved.

**Visual treatment:** Field-used equipment, canvas straps, dark metal and restrained status lights. Avoid vehicle silhouettes, gate machinery, lifts, aircraft or signal towers as implied canon.

**State variants:** Unclaimed dressing, delivered/staged, activation-ready, active sequence. Each must be driven by authoritative objective state.

### HF-ENV-05 — Research Evidence Cluster
**Purpose:** Optional environmental storytelling aligned to candidate `HF_RECOVER_RESEARCH`.

**Asset family**
- Weather-damaged field notebook and map sleeve.
- Sample case with abstract, non-gory specimen labeling.
- Survey photo board with original fictional imagery.
- Handwritten route notes and a partially collapsed storage shelf.
- Small evidence bag / tag family for optional pickup presentation.

**Visual treatment:** Pale paper, faded institutional teal, rust and forest moisture. Use short visual story beats rather than readable paragraphs at distance.

**Boundary:** Lore props must not expose real personal data, use copied fictional IP, or imply an unapproved narrative reveal. Optional evidence must never gate the required escape chain.

### HF-ENV-06 — Warden Territory Trace Set
**Purpose:** Support Warden presence and survivor inference without granting exact tracking information.

**Asset family**
- Bent saplings, disturbed leaf litter and shallow bark scoring.
- A few displaced stones and snapped trail markers.
- Localized nest/territory dressing kept outside protected spawn, objective and extraction volumes.
- Reusable trace decals with several low-contrast variants.

**Visual treatment:** Restrained, ambiguous and original; no gore. Traces should be discoverable in context but not function as a permanent player-location arrow.

**Fairness gate:** Trace placement must correspond to approved gameplay evidence and never fabricate a current Warden or survivor position.

---

## CHARACTER PERFORMANCE AND PRESENTATION

### CHAR-01 — Warden Echoform: Readability Pose Set
**Purpose:** Turn the approved Warden silhouette into a consistent pose language for threat recognition.

**Pose groups**
- Idle / listening: compact, still silhouette; head and upper torso carry attention.
- Traversal: forward-leaning gait with readable arm separation.
- Sensory wind-up: distinct inhale / head alignment for `HF_SCENT_TRACE`; no exact survivor marker is shown.
- Pounce anticipation: low committed stance with a clean launch direction for `HF_POUNCE`.
- Root placement: deliberate crouch and ground-facing hand action for `HF_ROOT_SNARE`.
- Echo howl: expanded chest/neck profile and clear recovery return for `HF_ECHO_HOWL`.
- Shadow Step: recognizable pre-cue and post-reposition recovery; concealment must end before an attack can deal damage.
- Recovery / interrupted: visibly non-attacking posture with stable silhouette.

**Animation constraints:** Preserve approved movement, attack timing, hitbox, recovery and counterplay contracts. This brief defines pose readability only; no frame counts or timings are invented.

**Cosmetic parity:** Materials, fracture patterns and surface wear may vary. Body proportions, hitbox silhouette, telegraph poses and movement readability may not.

### CHAR-02 — Survivor Visual Role-Neutral Outfit Modules
**Purpose:** Build a coherent survivor identity system without inventing an unapproved named roster.

**Modules**
- Outerwear: weather shell, work jacket, field coat.
- Mid-layer: hoodie, knit layer, utility vest.
- Lower body: practical trousers with restrained knee/hem variation.
- Footwear: weather boots and practical shoes.
- Carry accessories: small neutral satchel, folded map sleeve, compact utility pouch.

**Identity rules:** Outfit combinations should create memorable original silhouettes while remaining role-neutral. No camouflage advantage, false Warden cues, resource-like costume props or extra hitbox coverage. Keep heads, hands and body proportions consistent with the approved rig.

**Future named-character dependency:** Names, biographies, personalities and canonical outfit assignments are intentionally deferred until an approved survivor roster exists.

### CHAR-03 — Survivor Condition Pose Readability
**Purpose:** Make condition and action states legible without color-only coding.

**Pose families**
- Healthy / ready.
- Exhausted / recovering breath.
- Injured / guarded movement.
- Carrying / weight-shifted gait.
- Assisting / stable two-person interaction pose.
- Disabled / downed and recovery states only if the approved state model supports them.

**Constraints:** Do not let condition poses imply an unapproved movement penalty, health threshold or invulnerability state. Keep assist poses readable from both camera sides and avoid body overlap that hides the interaction.

---

## SHARED ENVIRONMENT STORY AND POLISH

### ENV-SHARED-01 — Shelter Return Contrast
- Reusable warm-light family: lantern, shaded work lamp, low wall fixture and tabletop pool.
- Personalization dressing: map scraps, repair tools, folded blanket, labeled storage tins and small mementos.
- Clear entrance/exit framing and uncluttered interaction surfaces.
- Shelter remains temporary refuge, not an invulnerable endpoint; dressing cannot imply protection values.

### ENV-SHARED-02 — Damage and Weather Material Decal Atlas
- Damp wood grain, oxidized metal edge, flood residue, forest moisture, ash/dust deposit, cracked concrete and faded paint.
- Each decal family has restrained density and a clean low-detail fallback.
- Avoid high-frequency noise that competes with objective prompts and mobile readability.
- No decal should look like a gameplay marker unless it is one.

### ENV-SHARED-03 — Landmark Silhouette and Value Sheet
For every primary landmark, prepare:
1. Full-detail beauty view.
2. Mid-distance gameplay view.
3. Low-detail silhouette view.
4. Grayscale/value-only view.
5. Low-graphics/mobile view.

The same landmark must remain identifiable across all five. Distinguish map identity by silhouette rhythm and composition, not hue alone.

---

## Production dependency and acceptance register

| Brief family | Depends on | Acceptance evidence required later |
|---|---|---|
| Forgotten Valley objective props | Approved FV manifest, marker IDs, objective states, hazard adapter | Route visibility, objective-state correctness, mobile silhouette and no false affordance |
| Hollow Forest facility/extraction props | Approved HF manifest and extraction fiction | Route legibility, no implied unapproved mechanism, objective-state correctness |
| Warden pose set | Approved rig, ability catalog, combat timing/hitbox source | Pose-to-telegraph alignment, grayscale role recognition, counterplay visibility |
| Survivor outfit/condition modules | Approved survivor rig and state model | Silhouette differentiation, no hitbox/camouflage advantage, state comprehension |
| Shelter/material kits | Shelter placement and buildable rules, map art budgets | No blocked prompts/paths, low-effects readability and performance budget |

## Deferred decisions — do not guess

- Final survivor roster, character names, personalities and canonical outfits.
- Final Warden anatomy, rig proportions and approved movement set.
- Exact map coordinates, dimensions, asset paths and object counts.
- Final Hollow Forest extraction fiction and mechanism.
- Objective marker IDs, interaction radii, timings, resource quantities and numeric tuning.
- Which optional objective props are actually shipped in V1.
- Final texture resolution, mesh budgets, LOD distances and device matrix.

## Status

- [x] Map-specific objective-aligned prop families proposed.
- [x] Warden pose/readability family proposed.
- [x] Survivor outfit modules and condition poses proposed without inventing roster canon.
- [x] Shared shelter, weather and landmark polish families proposed.
- [ ] Owner approval of map fiction and manifests.
- [ ] Rig, marker, asset hierarchy and budget contracts approved.
- [ ] Production asset creation authorized.
- [ ] Mobile/performance/accessibility validation performed.

**This is a written asset brief pack, not a set of generated production assets.**
