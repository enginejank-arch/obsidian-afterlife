# Ruined Season — Wave 1 Generated Asset Pack 02: Visual Identity and Environment Kit

**Created:** 26 December 2026  
**Status:** Vault-authored visual production briefs; proposals, not owner-approved additions or implemented assets.  
**Authority:** historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established); visual top-candidate curation; existing map, objective, threat and client contracts.  
**Scope:** Distinct map identity, Warden silhouette, survivor visual language, navigation landmarks and shelter decompression.

> [!important] Boundary
> This is a written asset-design pack only. No image files, meshes, textures, rigs, Roblox asset IDs, scripts or live products are created. No implementation, Studio/runtime execution, testing, playtesting, publishing or deployment is authorized.

## 1. Selection and hard gates

This pack promotes curation directions V01–V04, V08, V10, V12 and V22. The curation ranks are discovery hints, not measured popularity or validated retention lift.

Every asset must pass these gates:
- Preserve the approved premium cinematic stylized survival-horror identity.
- Maintain gameplay silhouette and route readability in grayscale and at phone scale.
- Keep danger and safety meaning available without color alone.
- Do not hide actors, objectives, exits, attack telegraphs or interaction affordances.
- Avoid excessive geometry, high-cost transparency and always-on particles.
- Use original Ruined Season shapes and material combinations; do not imitate protected characters, maps, logos or artwork.
- Treat decorative detail as secondary to navigation, comprehension and performance.

## 2. VIS-01 — Two-map skyline identity pair

**Purpose:** Make the two modes recognizable from one distant composition without relying on title text.

### The Forgotten Valley — silhouette recipe

- **Primary mass:** broad valley basin framed by layered ridgelines and a broken settlement edge.
- **Secondary shapes:** damaged utility structures, interrupted road lines, sparse industrial verticals and distant evacuation infrastructure.
- **Horizon rhythm:** long low mountain line interrupted by a few unmistakable man-made verticals.
- **Atmosphere:** cool storm-grey and muted teal distance layers; pale moonlight or overcast separation.
- **Story clue:** waterline stains, debris deposits and interrupted infrastructure communicate a community changed by disaster.
- **Negative space:** keep one clean horizon corridor so approaching weather and large environmental events remain visible.

### The Hollow Forest — silhouette recipe

- **Primary mass:** tall, uneven canopy with a recognizable dark central break.
- **Secondary shapes:** research outpost roofline, antenna/equipment silhouette and irregular tree clusters.
- **Horizon rhythm:** broken vertical canopy peaks rather than a continuous mountain profile.
- **Atmosphere:** weathered green, charcoal and cool moonlight; layered foreground branches frame but never occlude the playable route.
- **Story clue:** subtle signs of research activity and abandoned infrastructure, not generic fantasy ruins.
- **Negative space:** preserve clear sight corridors through the canopy and around key encounter spaces.

### Acceptance criteria

- Each skyline remains distinguishable when rendered as a single dark silhouette.
- Critical structures do not merge into the horizon at mobile viewing size.
- Skyline assets do not encode hidden route, objective or threat information.
- The same map identity survives low graphics and fog reduction.

## 3. VIS-02 — Warden Echoform silhouette and material family

**Purpose:** Establish a memorable, original threat identity while protecting fair combat reads.

### Core shape language

- **Outline:** tall, narrow upper silhouette with a distinct shoulder/neck break and long, clearly separated arm shapes.
- **Negative space:** one consistent, recognizable gap between arm/torso or shoulder/head mass; never fill it with cosmetic add-ons.
- **Head/face:** original non-human suggestion through silhouette and restrained surface treatment; avoid recognizable borrowed monster tropes.
- **Movement read:** forward intent, turning direction and attack-side loading must remain visible from the survivor's normal camera distance.
- **Material family:** weathered charcoal, damp organic-looking surface, restrained ash and muted teal edge response. Avoid high-gloss or neon emissive coverage.

### Variants — appearance only

1. **Base Echoform:** restrained matte charcoal with subtle irregular surface breakup.
2. **Ash-veiled:** fine low-contrast ash surface texture; no silhouette expansion.
3. **Rain-darkened:** darker damp material response; no extra specular glare.
4. **Pale fracture:** limited pale surface seams, placed away from attack-leading limbs and critical tells.

All variants are provisional cosmetic treatments. They may not alter size, apparent reach, limb timing, attack anticipation, hitbox, movement speed, visibility, sound cue or role recognition.

### Production handoff

- Front, side, back and three-quarter silhouette descriptions.
- Neutral, turn, locomotion, wind-up and recovery silhouette comparisons.
- Material swatch descriptions for base/low graphics.
- Explicit exclusion map for all gameplay-critical tell surfaces.
- No final rig, skeleton or texture resolution assumed.

## 4. VIS-03 — Survivor identity capsule

**Purpose:** Give survivor characters personality through silhouette and clothing construction without changing team recognition or combat readability.

### Shared identity rules

- Keep head, torso, arms and leg separation clear at normal third-person distance.
- Use practical post-disaster clothing layers, not dense accessory stacks.
- Maintain readable hands and face orientation during objective interactions.
- Accessories remain close to the body and cannot extend into the threat silhouette.
- Use restrained palette variation inside the approved world colors; avoid team-color ambiguity.
- Clothing damage, dirt and wetness are decorative only; never imply hidden health or stamina values.

### Three original visual archetypes

**A. Field Archivist**
- Short weatherproof outer layer, compact field satchel, folded map sleeve and practical boots.
- Silhouette signature: squared shoulder line and compact carried profile.
- Story detail: labeled but fictional field tags, pencil marks and weathered document pouch.
- Exclude dangling straps that intersect hands or conceal interaction tools.

**B. Utility Volunteer**
- Layered work jacket, compact utility belt, gloves and practical rain shell.
- Silhouette signature: sturdy waist/shoulder balance with visible forearm shape.
- Story detail: repaired seams, clipped work light and simple tool loops.
- No bright reflective striping that could be mistaken for an objective or teammate marker.

**C. Research Contractor**
- Plain technical field coat, compact protective collar and small equipment pouch.
- Silhouette signature: clean vertical coat line and distinct collar profile.
- Story detail: worn facility badge shape with fictional/non-readable markings.
- No screens or blinking lights that resemble objective status indicators.

### Acceptance criteria

- All three read as survivors and remain distinct in grayscale.
- No archetype is more visible, quieter, faster-looking or easier to identify through gameplay-critical cues.
- Cosmetic details do not obstruct animations or interaction poses.
- Each design can be simplified for low-end devices without losing the base silhouette.

## 5. VIS-04 — Landmark family and callout language

**Purpose:** Create memorable, nameable map anchors that help players orient and coordinate.

### Forgotten Valley landmark candidates

| Landmark | Shape signature | Environmental story |
|---|---|---|
| Split-span bridge | Broken horizontal span with one high support | Infrastructure interrupted by disaster |
| Floodline depot | Long low industrial roof and visible waterline strata | Supplies and transport affected by flooding |
| Ridge relay | Thin mast against a broad ridge | Communications and evacuation infrastructure |
| Old water tower | Distinct elevated tank silhouette | Familiar settlement anchor |
| Shelter beacon | Warm compact light volume near shelter architecture | Safety/decompression landmark; not a gameplay locator unless explicitly defined |

### Hollow Forest landmark candidates

| Landmark | Shape signature | Environmental story |
|---|---|---|
| Survey mast | Narrow vertical instrument frame | Research activity in the forest |
| Split canopy | Distinct gap in the tree line | Natural orientation anchor |
| Outpost roof | Low angular roof silhouette | Abandoned research presence |
| Stone culvert | Dark horizontal opening with a clear outer frame | Old infrastructure reclaimed by forest |
| Signal frame | Sparse geometric antenna structure | A trace of communication infrastructure |

### Naming and fairness rules

- Names are short, distinct and easy to say aloud.
- Do not assign the same landmark word to two different places.
- Landmarks aid orientation; they do not reveal hidden player positions, objectives, threat positions or safe zones.
- Keep the shape readable in fog, rain and low graphics.
- Do not place a decorative landmark where it creates a false route or resembles an interactable.

### Required map handoff

For each approved landmark: top-down placement reference, approach view, reverse view, grayscale thumbnail, mobile crop, collision/path clearance note and final owner-approved name. Exact placements remain unresolved until the authoritative map graph is approved.

## 6. VIS-05 — Shelter visual decompression kit

**Purpose:** Make safe interior spaces emotionally distinct from dangerous exteriors while keeping exits and interactions obvious.

### Visual recipe

- Warm amber practical light against cool exterior moonlight/storm tones.
- A small number of personal objects: folded blankets, repaired furniture, maps, storage crates and simple communal details.
- Clear central circulation path; no prop clusters across exits, interaction stations or player spawn space.
- Calm wall and floor values with one restrained focal region.
- Weather evidence at windows/doors to maintain continuity with the outside world.
- Reusable prop families with shared scale and material grammar.

### Prop mini-set

1. **Map table:** folded map sheets and a simple lamp; decorative markings must not mimic live objective data.
2. **Repair bench:** weathered wood, organized tools and a small task light; no false interaction prompt.
3. **Personal shelf:** a few varied belongings to suggest survivors have stayed here.
4. **Weathered notice board:** fictional notes and pinned scraps; no readable instructions that conflict with actual HUD.
5. **Warm lantern cluster:** fixed low-cost practical lights; no flicker/strobe behavior.

### Acceptance criteria

- Exit and every valid interaction point remain the strongest functional focal points.
- Warm light does not hide players or UI.
- Prop set remains coherent with low lighting quality and reduced effects.
- No prop implies an unapproved inventory, crafting, shelter upgrade or objective mechanic.

## 7. VIS-06 — Shared material and weather surface sheet

**Purpose:** Make the maps feel authored through a controlled reusable surface vocabulary.

| Material family | Visual treatment | Use | Avoid |
|---|---|---|---|
| Damp wood | Soft roughness, muted brown/grey, edge wear | Shelters, abandoned structures | Mirror-like wet shine |
| Oxidized metal | Desaturated blue-green corrosion and restrained highlights | Utility structures, research equipment | Bright emissive rust |
| Weathered cloth | Low-contrast weave and softened folds | Survivor clothing, shelter props | Excessive thin transparent layers |
| Ash/dust | Matte deposits and subtle accumulation | Disaster traces, forest structures | Dense particles that obscure play |
| Flood strata | Horizontal waterline staining and debris marks | Valley walls, depot, bridge supports | Decorative marks mistaken for hazard level |
| Forest bark | Layered muted browns and weathered green | Canopy, trunks, outpost surroundings | Repeated identical tiling at focal landmarks |
| Concrete/stone | Cool grey, chipped edges and controlled stains | Facilities, culverts, infrastructure | High-frequency noise across large surfaces |

### Technical art notes

- Prefer reusable materials and trim-sheet thinking over unique high-resolution textures for every prop.
- Reserve transparency and particle effects for bounded focal moments.
- Define a low-cost material fallback for every hero surface.
- Do not claim performance budgets until the target device tiers and actual implementation are specified.

## 8. VIS-07 — Three-value gameplay composition guide

Every environment art composition should separate:
1. **Foreground/playable actors:** highest silhouette clarity and stable value separation.
2. **Playable environment:** readable path, cover, objective and interaction forms.
3. **Background/atmosphere:** softer contrast and lower detail density.

### Scene review prompts

- Can a player distinguish another player from the background in grayscale?
- Can the route be understood without following bright lights alone?
- Does a prop silhouette accidentally resemble a player, Warden or objective?
- Does weather reduce information that the HUD or visual cue system does not replace?
- Does the scene remain legible on a small screen at normal camera distance?

## 9. Asset inventory and production sequence

| ID | Brief | Priority | Dependencies |
|---|---|---|---|
| VIS-01 | Two-map skyline identity pair | P0 | Approved map boundaries and skyline placement |
| VIS-02 | Warden Echoform silhouette/material family | P0 | Final threat rig and attack tell contract |
| VIS-03 | Survivor identity capsule | P1 | Survivor roster and approved role/character identity |
| VIS-04 | Landmark family and callout language | P0 | Authoritative map graph and owner-approved names |
| VIS-05 | Shelter visual decompression kit | P1 | Shelter locations and interaction layout |
| VIS-06 | Shared material/weather surface sheet | P1 | Device tier and environment art constraints |
| VIS-07 | Three-value gameplay composition guide | P0 | Scene composition and gameplay readability review |

P0/P1 are proposed work order labels only; they do not override owner approval or technical dependencies.

## 10. Validation checklist — future gate, not performed

- Grayscale silhouette and landmark recognition.
- Phone-size and safe-camera-margin review.
- Low graphics / reduced effects review.
- Color-vision and high-contrast review.
- Route and interaction affordance review.
- Multiplayer actor visibility review.
- Geometry/material/particle cost review on supported device tiers.
- Rights/originality review.
- Owner approval and asset provenance record.

## 11. Related vault records

- [[03 - Architecture/Untitled 1]] — pointer to the historical AFTERLIFE Art Direction Bible v1.0 (reference only; current Ruined Season approval is not established).
- [[2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]] — V01–V25 candidate selection and fairness gates.
- [[Ruined Season Wave 1 Generated Asset Pack 01]] — animation, disaster, objective and escape briefs.
- [[Ruined Season Threat Ability Catalog and Counterplay Handoff]].
- [[Ruined Season Objective Interaction Adapter and Map Graph Design Handoff]].
- [[Development Intelligence/Portfolio Dashboard]].

## 12. Status

**Written visual briefs created:** VIS-01–VIS-07.  
**Actual image/mesh/texture/rig assets created:** none.  
**Code changed:** no.  
**Testing / Studio / runtime / playtesting / publishing / deployment:** not performed.  
**Project status:** Ruined Season remains incomplete, not operational and not monetized.


---

## V1 five-map art coverage addendum — 2026-12-27

VIS-01's two-map skyline pair remains a useful initial reference for the existing Forgotten Valley and Hollow Forest concept material. It does not cover the owner-approved five-map V1 scope (OD-063). The three added environments require separate concept passes:
- **Rookery Fairgrounds:** readable carnival silhouette, midway loop, high-contrast attraction landmarks, mirror/lure visual grammar and safe objective signage.
- **Ashglass Foundry:** furnace stack silhouette, foundry hall/yard hierarchy, hard-cover islands, warm industrial light versus cool shadow, attack-lane readability.
- **Cinderline Ridge:** ridgeline silhouette, ranger station, quarry/creek bypass, water/firebreak landmarks, visible wind and smoke direction.

These are candidate art direction notes, not approved production assets. OD-061 still governs final art-direction authority. Preserve the original two-map compositions and their provenance.
