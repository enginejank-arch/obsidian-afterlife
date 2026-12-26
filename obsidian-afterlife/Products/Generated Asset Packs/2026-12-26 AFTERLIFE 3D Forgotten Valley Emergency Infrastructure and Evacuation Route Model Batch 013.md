# AFTERLIFE — 3D Forgotten Valley Emergency Infrastructure and Evacuation Route Model Batch 013

**Date:** 26 December 2026  
**Status:** Vault-only model design specifications; proposed, not production-approved  
**Scope:** Individual modular 3D model families expanding the established Forgotten Valley map kits.  
**Execution boundary:** Written specifications only. No meshes, textures, scripts, Roblox instances, imports, tests or runtime changes created.

## Selection rationale

Forgotten Valley has an established required objective chain and a clear civic-infrastructure identity. This batch turns the existing Emergency Power Yard, Emergency Communications Station, Flood Corridor and Evacuation Route Repair concepts into actionable model-family sheets. It does not duplicate the previously specified landmark buildings, shelter kits, doors/gates/hatches, resource props, story clusters or distant map-edge silhouettes.

## Shared model rules

- Use the established MAT-METAL, MAT-CONCRETE, MAT-WOOD, MAT-POLYMER, MAT-GLASS and MAT-PAPER families.
- Use existing DMG-00 through DMG-06 presentation vocabulary only where a model genuinely needs those variants.
- Distinguish model identity through silhouette and large value groups before labels, decals or small hardware.
- Keep route width, player silhouettes, objective UI, threat tells and interaction locations unobstructed.
- A damaged-looking shell does not itself mean disabled, repairable, interactable or unsafe.
- Active/restored/completed presentation is driven by authoritative objective state. Art never grants progress or implies a successful interaction.
- No final dimensions, coordinates, collision, quantities, texture resolution, LOD distances or performance budgets are invented.

---

## FV-013-A — Emergency power distribution model family

### A01 — Yard distribution cabinet
**Role:** Exterior municipal power-distribution housing within the established Emergency Power Yard.
- Tall weatherproof cabinet with a strong door seam, broad base and clear front-facing service area.
- Separate shell, plinth, door, hinge/handle hardware and restrained warning-label surfaces.
- Variants: baseline weathered, visibly damaged shell, open-door service presentation, patched exterior.
- Open-door state is presentation only; it does not expose a functional puzzle or authorize interaction.

### A02 — Transformer enclosure
**Role:** Readable industrial mass supporting the yard's electrical-infrastructure identity.
- Compact transformer housing with broad cooling ribs, insulated support forms and protected cable entry.
- Keep high-voltage cues symbolic and non-instructional; no exposed live components.
- Variants: intact, weathered, damaged exterior, disabled presentation only if mapped to an approved state.

### A03 — Switchgear cabinet pair
**Role:** Modular secondary equipment dressing around the distribution area.
- Reusable single and paired cabinet silhouettes with consistent panel language.
- Large state-face area reserved for approved icon/text treatment.
- Avoid tiny switches as functional controls; no individual switch implies a separate objective.

### A04 — Cable bridge and ground cable guard
**Role:** Protect and visually organize cable runs across authored infrastructure zones.
- Modular low-profile bridge, straight cover, corner cover and end cap.
- Distinct top surface and edge profile; avoid shapes resembling steps or approved traversal ramps.
- Cable path remains dressing unless a map/navigation specification explicitly assigns collision and traversal.

### A05 — Exterior conduit run set
**Role:** Connect cabinet, transformer and utility-shed silhouettes into one coherent installation.
- Straight, elbow, junction and wall-entry segments with shared attachment language.
- Prefer broad readable runs and a small fitting vocabulary over dense pipe clutter.
- Keep conduits clear of doors, windows, route openings and objective markers.

### A06 — Grounding post and insulated support set
**Role:** Small-scale infrastructure details reinforcing electrical context.
- Grounding post, insulated stand-off, protective bollard and mounting bracket.
- Use consistent scale relationships within the family, with exact dimensions deferred.
- No sparks, arcs or animated electricity by default.

## FV-013-B — Emergency communications station support models

### B01 — Antenna mast base and support frame
**Role:** Close/midground support for the established communications-station antenna silhouette.
- Ground base, bolted support feet, vertical mast sections and simple bracing.
- Modular construction lets the existing antenna landmark use this family without replacing its approved silhouette.
- No radio range, signal strength or gameplay visibility is represented by geometry.

### B02 — Antenna dish and panel cluster
**Role:** Distinctive roofline equipment dressing.
- One compact dish silhouette, one flat panel antenna silhouette and shared mounting brackets.
- Damaged variants may show a bent bracket or misaligned panel, but must not imply a specific communications failure unless state-bound.
- No blinking lights or moving dish animation in this model batch.

### B03 — Weatherproof junction enclosure
**Role:** Cable termination and weather protection around the station exterior.
- Wall-mounted enclosure with gasket seam, latch, conduit entry and broad label plate.
- Reuse the power-cabinet panel language at a smaller scale.
- Exterior appearance only; no exposed wiring diagrams or real operational instructions.

### B04 — Communications service console shell
**Role:** Nonfunctional exterior shell for the station's established interior console cluster.
- Desk-height housing with a clear display recess, handset/radio silhouette bays and cable routing.
- Screen content remains blank or abstract until an approved UI/state contract exists.
- No invented buttons, frequencies, channels, interaction steps or communications mechanics.

### B05 — Mast service platform dressing
**Role:** Ground-level service-area dressing around the mast base.
- Small equipment case, protective rail segment and maintenance stand as separate props.
- Do not create a climbable tower or elevated sniper/visibility position.
- Collision and access rules remain map-design decisions.

## FV-013-C — Flood corridor and drainage infrastructure

### C01 — Modular retaining wall family
**Role:** Define flood corridor edges and reinforce municipal flood-control language.
- Straight wall, corner return, end cap and visibly patched segment.
- Broad concrete planes with sediment bands and controlled surface cracking.
- Variants must not imply structural failure or a changed route boundary without map approval.

### C02 — Culvert mouth assembly
**Role:** Readable drainage landmark at corridor or roadside transitions.
- Concrete headwall, circular/arched opening option, lip and side wing forms.
- Dark interior value should preserve depth readability without hiding threats or suggesting a traversable tunnel.
- No water simulation, flow force or player passage is implied.

### C03 — Drainage channel segment kit
**Role:** Repeatable open-channel dressing connecting culvert and corridor spaces.
- Straight channel, shallow bend, junction and terminal grate.
- Keep grate openings visually shallow and non-interactive; no snagging or collision behavior is specified.
- Waterline and sediment treatments use existing surface vocabulary.

### C04 — Flood debris bank modules
**Role:** Environmental storytelling along authored high-water edges.
- Separate low, medium and clustered dressing silhouettes built from timber, branches, fabric scraps and municipal debris.
- Avoid dense piles that read as solid cover or block navigation.
- No collectible/resource affordance; these are static story dressing.

### C05 — Flood barrier support and brace set
**Role:** Visual support for existing reusable sandbag and flood-barrier modules.
- End brace, corner brace, support foot and simple timber/metal reinforcement.
- Geometry should visually connect to barrier modules without implying a new build recipe or defensive mechanic.
- Repaired appearance is displayed only when authoritative object state supports it.

### C06 — Waterline marker plate
**Role:** Non-interactive historical flood-height storytelling.
- Wall-mounted plate with broad year/level layout placeholders and a strong silhouette.
- Use fictional/approved content only; no real emergency instruction or personal data.
- Keep hierarchy legible at close range but do not rely on tiny text at gameplay distance.

## FV-013-D — Evacuation route repair and staging models

### D01 — Road plate bridge kit
**Role:** Surface dressing for authored road repairs and patched route segments.
- Straight plate, end plate and paired plate arrangement with beveled edges.
- Must sit flush with authored road surface and never visually promise an unapproved jump, bridge or shortcut.
- Collision and traversability remain separately specified.

### D02 — Guardrail repair family
**Role:** Restore a consistent roadside boundary silhouette.
- Straight replacement rail, bent legacy rail, post, end terminal and repaired splice.
- Repaired appearance uses MAT-METAL with SURF-08 patch repair where appropriate.
- Do not imply a repaired guardrail changes fall protection or collision behavior.

### D03 — Timber road-bracing set
**Role:** Structural-looking dressing at damaged road shoulders and bridge approaches.
- Paired timber brace, cross support, bearing block and end cap.
- Keep supports visually grounded and avoid intersecting the walkable route.
- No load-bearing simulation or construction interaction is implied.

### D04 — Evacuation signpost family
**Role:** Support route orientation with the established icon-led sign language.
- Single post, double post, directional panel, blank panel and weathered panel.
- Reserve panel content for approved map labels and route direction.
- Signs must not become objective markers or reveal hidden routes absent from the manifest.

### D05 — Work-light stand and portable lamp housing
**Role:** Localized route-repair presentation and staging-area dressing.
- Stable stand, protected lamp head, cable entry and optional transport handle.
- Static/off presentation is the default; any active state must be bound to an approved system state.
- Provide a low-effects static fallback; no continuous flicker or strong bloom.

### D06 — Roadside staging pallet and case arrangement
**Role:** Organized visual staging for the existing supply/equipment case family.
- Empty pallet, restrained case grouping, tie-down strap and weather cover.
- Do not create new resource categories, yields, pickup prompts or inventory grants.
- Keep staging props outside required path clearance and interaction-marker zones.

## FV-013-E — Midground evacuation lookout dressing

This family focuses on midground route context. The distant ridge, water-tower and industrial skyline silhouettes were already covered in Batch 012 and are not repeated here.

### E01 — Roadside lookout shelter shell
**Role:** Small weather-exposed orientation landmark along the authored evacuation approach.
- Open-sided shelter, simple roof silhouette, bench and map-board frame.
- Map-board content remains abstract until approved route text exists.
- Do not imply a safe-zone, spawn point or shelter-protection value.

### E02 — Retaining-wall lookout segment
**Role:** Connect road approach geometry to the vista without adding a new traversal route.
- Straight and corner wall segments, capstones and drainage outlet dressing.
- Broad concrete value groups with controlled water staining.
- Preserve sightlines and keep Warden/survivor silhouettes readable against the vista.

### E03 — Roadside emergency beacon housing
**Role:** Static civic-infrastructure prop distinct from the confirmed evacuation destination beacon.
- Compact pole or wall housing with a recognizable lens cover and service base.
- Default state is unlit/static; active presentation only if a validated state explicitly uses it.
- Never use a beacon's appearance alone to communicate player eligibility or extraction completion.

### E04 — Vista approach marker stone
**Role:** Static authored landmark at a route bend or lookout approach.
- Large simple stone/concrete marker with a broad inset symbol area.
- Symbol and text content remain map-author-approved.
- Not an interaction anchor, objective marker or navigation shortcut by default.

---

## Model-state and material application

| Family | Primary materials | Candidate surface treatments | State discipline |
|---|---|---|---|
| Power distribution | Metal, polymer, concrete | Broad wear, oxidation, water stain, patch repair | Electrical/objective state is authoritative |
| Communications supports | Metal, concrete, polymer, glass | Oxidation, damp, broad wear | No signal or restoration claim from appearance alone |
| Drainage/flood corridor | Concrete, metal, stone, wood | Sediment, water stain, moss seam, broad wear | Hazard boundary and water state are externally defined |
| Route repair | Metal, wood, concrete, fabric | Impact dent, patch repair, mud/sediment | No collision, traversal or objective completion inferred |
| Lookout dressing | Concrete, metal, wood, paper | Water stain, faded paint, dust | No safe-zone or extraction eligibility implied |

## Naming and assembly conventions

- Prefix model records with family IDs from this document: FV013_A01 through FV013_E04.
- Keep repeatable modules separate from authored assembled prefabs.
- Use shared attachment vocabulary for wall mounts, ground feet, conduit entries and panel hardware; exact pivot transforms remain TBD.
- Preserve stable model identity across DMG variants. Damage changes presentation, not gameplay state.
- Any future asset IDs, folder paths, collision groups, marker IDs or runtime tags require the approved manifest/implementation handoff.

## Acceptance review checklist

- [ ] Every model reads from silhouette before surface detail.
- [ ] Every module has a clear intended map role and no accidental traversal promise.
- [ ] Power and communications props do not imply unsupported functionality.
- [ ] Flood and drainage props do not obscure real hazard boundaries or imply simulated water behavior.
- [ ] Route repair props preserve approved path readability and clearance.
- [ ] No prop resembles an unapproved objective marker, resource pickup or interaction prompt.
- [ ] Grayscale, mobile-scale and low-effects presentation remain readable.
- [ ] Damage/weathering variants do not masquerade as gameplay state.
- [ ] Material and damage-state usage matches the shared library.
- [ ] Collision, dimensions, LOD, budgets and exact placement remain unassigned pending approval.

## Deferred decisions

- Exact map coordinates, dimensions, quantities and placement.
- Final objective marker IDs and state-to-model bindings.
- Collision, traversal, cover and navigation behavior.
- Any electrical, communications, drainage or flood simulation.
- Exact sign text, route naming and beacon semantics.
- Texture resolution, mesh budgets, LOD distances and device performance targets.
- Which optional dressing variants ship in the first release.

## Status

- [x] Emergency power distribution model family specified.
- [x] Communications support model family specified.
- [x] Flood corridor and drainage infrastructure family specified.
- [x] Evacuation route repair/staging family specified.
- [x] Midground lookout dressing specified without duplicating distant silhouettes.
- [ ] Owner approval and map-manifest binding.
- [ ] Production asset creation explicitly authorized.
- [ ] Collision, accessibility and performance validation completed.

**This batch is a set of written model design specifications, not generated mesh or production asset files.**
