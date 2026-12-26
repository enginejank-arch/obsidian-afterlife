# AFTERLIFE — 3D Hollow Forest Extraction Preparation Equipment Model Batch 017

**Date:** 26 December 2026  
**Status:** Vault-only model design specifications; proposed, not production-approved  
**Scope:** The existing Hollow Forest extraction-preparation equipment family, expanded into reusable case, portable unit, cable, clamp, transit-frame and neutral interaction-plinth model briefs.  
**Source authority:** Wave 1 Generated Asset Pack 03, HF-ENV-04; Map Manifest and Objective Graph Design; shared material, hardware, interaction and damage-state libraries.  
**Execution boundary:** Written specifications only. No meshes, textures, Roblox instances, scripts, tests, imports, runtime changes or production assets created.

## 1. Selection rationale

The existing Wave 1 map kit explicitly calls for an extraction-preparation equipment family supporting the already-defined Hollow Forest objective candidates `HF_PREPARE_EXTRACTION` and `HF_ACTIVATE_EXTRACTION`. The family is deliberately neutral because the extraction mechanism is undecided.

Earlier batches cover general resource/crafting equipment, shared hardware, interaction affordance presentation and underground facility structure. This batch concentrates on the distinctive equipment cluster used to stage and present the existing objective, without choosing what ultimately performs the extraction.

## 2. Non-negotiable boundaries

- Preserve extraction fiction as undecided. Do not add a vehicle, aircraft, lift, gate machine, signal tower, launch platform, boat, tunnel, portal or other mechanism.
- Models do not determine objective eligibility, item requirements, inventory grants, progress, activation, completion or escape.
- Any staged/ready/active presentation must be selected by the authoritative ObjectiveService/MatchService state through an approved presentation layer.
- The equipment family must not imply new recipes, resource costs, item IDs, quantities, carry limits, tool requirements or player abilities.
- The neutral interaction plinth is a presentation shell only. It is not a new interactable definition or objective ID.
- No model may disclose survivor positions, create cover, block a route, conceal threat tells or imply a safe zone.
- Reuse the shared material, hardware, pivot and damage-state conventions. Do not redefine them.
- Exact dimensions, attachment coordinates, collision, part budgets, texture resolution, LOD distances and streaming policy remain pending technical-art approval.

## 3. Family register

| Proposed family ID | Model family | Role | Functional status |
|---|---|---|---|
| HF017_CASE | Sealed equipment cases | Modular staged equipment silhouettes | Nonfunctional model shells |
| HF017_POWER | Portable power/control unit | Neutral technical equipment identity | Blank interface; no system logic |
| HF017_CABLE | Cable spool and cable dressing | Visual connection and staging detail | Decorative, no connectivity |
| HF017_CLAMP | Clamp and securing hardware | Equipment grouping and transit dressing | Decorative hardware |
| HF017_FRAME | Protective transit frame | Reusable equipment carrier silhouette | No vehicle or transport behavior |
| HF017_PLINTH | Neutral interaction plinth | Future presentation anchor for approved objective target | No interaction or objective logic |
| HF017_DRESS | Supporting staging details | Tie equipment cluster together | Non-interactive dressing |

## 4. HF017_CASE — Modular sealed equipment cases

### CASE-A — Compact hard case
- Rectangular, rounded-corner polymer shell with a broad lid seam and two large latch silhouettes.
- Recessed handle zones and restrained reinforcement ribs.
- Shape language: compact and low-profile, distinct from generic supply crates.
- Surface variants: weathered polymer, painted metal shell and patched field case.
- Optional blank category plate; no readable item name, quantity, rarity or objective instruction.

### CASE-B — Long equipment case
- Elongated hard shell with end-cap protection and broad side reinforcement.
- Two separated handle regions and simplified closure details.
- Intended to suggest protected equipment without identifying its contents.
- Keep silhouette distinct from a weapon case; no firearm-like proportions or markings.

### CASE-C — Soft transit case
- Canvas-covered rectangular form with broad strap bands and reinforced corners.
- Use restrained fabric folds and seam detail, avoiding dense high-frequency wrinkles.
- Remains visibly a soft-sided case, not a resource pickup bag or survivor backpack.

### CASE-D — Stackable equipment trunk
- Larger box-form shell with broad corner guards and simple lid geometry.
- Optional pallet-foot variant as a separate assembly.
- No stack stability, weight, carry or placement behavior is implied.

### CASE-E — Open-case presentation shell
- Static lid-open display variant with a shallow, abstract interior insert.
- No specific contents, tool, sample, battery or objective item is established.
- Must not resemble a confirmed reward container or collectible cache.

**Shared case rules**
- Use shape and surface treatment to distinguish case families, not color alone.
- Latches and handles are visual geometry unless separately approved.
- No open/closed animation, inventory content, pickup prompt or loot glow is embedded in the model.
- Keep all cases readable when placed as a small cluster at ordinary gameplay distance.

## 5. HF017_POWER — Portable power/control unit shell

### POWER-A — Portable equipment unit
- Compact rugged enclosure with broad corner protection, a single large service face and stable base.
- Blank or abstract interface area with no legible controls or invented status labels.
- Side handle and cable-entry details remain within a clean silhouette.

### POWER-B — Protected control-face variant
- Separate front panel shell with a large inactive display recess and a small number of blank control shapes.
- No button labels, numeric readouts, progress bars, countdowns or signal graphics.
- Do not use color-coded lights to imply objective state.

### POWER-C — Base and protective surround
- Optional low-profile base plate and removable protective corner frame.
- Keep the assembly visually distinct from a generator, transformer or fixed building utility cabinet.
- No fuel, electrical output, charging, power restoration or activation behavior is implied.

**State presentation boundary**
- Default model is static and visually inactive.
- Future state variants may adjust only approved exterior presentation: staged, ready or active sequence.
- State changes must be driven by authoritative objective state. A lit display or illuminated indicator must never independently signal success.
- Low-effects presentation uses stable icon/shape/text equivalents and does not rely on flicker.

## 6. HF017_CABLE — Cable spool and cable dressing

### CABLE-A — Compact cable spool
- Broad drum with reinforced side plates and a restrained wrapped-cable profile.
- Keep cable layers visually simplified rather than individual thin loops.
- Spool may be shown full, partial or empty as static variants; these variants do not represent inventory quantity.

### CABLE-B — Short coiled cable bundle
- One compact coil with broad, stable loops and a simple retaining strap.
- Avoid thin loose ends that create visual noise or snag-like geometry.
- No physics, dragging, connection or player-use behavior.

### CABLE-C — Cable run dressing
- Short pre-shaped cable segment for use between equipment props within a staged cluster.
- Ends terminate visibly at the prop surface; do not connect to building power, doors, panels or map infrastructure.
- Decorative only and removable in low-detail variants.

### CABLE-D — Cable end-cap and connector shell
- Simple oversized connector silhouettes with no pin-level detail.
- Must not resemble an approved interactable socket or suggest compatibility with unrelated utility props.

## 7. HF017_CLAMP — Securing and mounting hardware

### CLAMP-A — Broad equipment clamp
- Simplified U-shaped or strap-style clamp silhouette with large readable contact surfaces.
- No sharp thin geometry; small fasteners remain surface detail.

### CLAMP-B — Transit strap and buckle
- Wide fabric/industrial strap with one broad buckle form.
- Static tension presentation only; no physics or restraint mechanic.

### CLAMP-C — Corner bracket and mounting foot
- Reusable L-bracket, base foot and broad fastener cap.
- Align visual language with shared hardware conventions.
- No structural load rating or functional attachment behavior is implied.

### CLAMP-D — Protective cable guide
- Broad curved guide shell that organizes a cable silhouette within the equipment cluster.
- Does not establish an electrical route or connection state.

## 8. HF017_FRAME — Protective transit frame

### FRAME-A — Open equipment cradle
- Low-profile rectangular base with four broad corner supports and a simple upper brace.
- Open sides preserve visibility of staged equipment.
- No wheels, steering, handles or vehicle-like controls.

### FRAME-B — Folded protective cover frame
- Simplified rigid perimeter frame that supports a future tarp/cover dressing option.
- The cover is a separate visual assembly and may be omitted for low-detail presentation.
- No deploy/fold animation is specified.

### FRAME-C — Equipment separation rail
- One or two broad rails that visually divide equipment positions within the staging cluster.
- Does not define capacity, item slots or placement rules.

### FRAME-D — Transit skid base
- Static low-profile skid with broad contact runners and corner guards.
- No dragging, carrying, movement or placement behavior is implied.

## 9. HF017_PLINTH — Neutral interaction plinth

### PLINTH-A — Plain objective presentation base
- Simple, low-profile rectangular or polygonal base with a clean top surface.
- No embedded screen, button, lever, socket, keyhole, emblem or mechanism.
- Designed to accept a future approved visual skin only after extraction fiction is selected.

### PLINTH-B — Surface trim and edge kit
- Separate top trim, corner caps and base skirt.
- Keep the center surface open and visually quiet.
- No inset slot or silhouette that suggests a specific object must be inserted.

### PLINTH-C — Neutral presentation attachment zone
- Reserved attachment region for a future shared interaction affordance, using existing UI3D presentation conventions.
- Attachment location and target bounds are finalized only after an approved interactable is defined.
- No prompt, ProximityPrompt, script, server attribute, interaction radius or objective ID is embedded.

### PLINTH-D — State-neutral variant set
- Baseline, worn, damaged and repaired exterior finishes may reuse the shared damage-state library.
- Do not create a static completed/active/ready visual baked into the mesh.
- Objective state remains external and authoritative.

## 10. HF017_DRESS — Supporting staging details

- **DRESS-A / Folded protective blanket:** one compact folded canvas form; not a medical item or pickup.
- **DRESS-B / Weather cover:** restrained tarp shell with broad folds; no usable shelter or concealment benefit.
- **DRESS-C / Empty packing insert:** shallow foam or fabric insert; contents remain unspecified.
- **DRESS-D / Blank inventory tag:** unmarked plate or paper tag; no invented item IDs, names or quantities.
- **DRESS-E / Equipment-foot mat:** low-profile non-slip-looking surface treatment only; does not alter traction or movement.
- **DRESS-F / Small fastener pouch:** sealed visual pouch; not a resource pickup or inventory grant.

Keep dressing sparse. The primary case, portable unit and neutral plinth silhouettes must remain the dominant read.

## 11. Material, damage and readability guidance

- Primary families: MAT-POLYMER, MAT-METAL, MAT-FABRIC, MAT-CONCRETE and MAT-PAPER from the shared library.
- Use broad wet/dry value shifts, edge wear and restrained corrosion. Avoid glossy sci-fi finishes.
- Candidate visual treatments may use existing DMG-00 through DMG-06 states where appropriate; state meaning remains presentation-only.
- Keep the portable unit distinct from the fixed emergency power infrastructure already specified for Forgotten Valley.
- Keep cases distinct from resource caches, research sample cases and generic supply crates by silhouette and cluster composition.
- Do not use bright status lights as the only state cue.
- Low-end variants may remove fasteners, tiny labels, cable micro-loops and secondary dressing, but must preserve each major silhouette.

## 12. Assembly and presentation rules

- Assemble cases, portable unit, spool, clamps and frame as independently replaceable models.
- The staging cluster is a composition prefab only; it does not define objective progress or item requirements.
- Use existing attachment/pivot conventions; do not invent final numeric pivot offsets.
- Decorative cable segments must not cross playable openings, conceal actor silhouettes or imitate a live objective connection.
- Separate collision intent from visual geometry. Decorative straps, cable loops and fasteners should not create snag geometry.
- Any future interactable target must receive a separately approved catalog identity, manifest binding and authoritative service contract.

## 13. Acceptance review

- [ ] Extraction fiction remains neutral and undecided.
- [ ] No case silhouette implies a specific weapon, vehicle part or unapproved item.
- [ ] Portable unit has no invented controls, labels, readouts or functional claims.
- [ ] Cable props do not imply a live connection or power-restoration mechanic.
- [ ] Clamp and frame details remain static and nonfunctional.
- [ ] Neutral plinth does not resemble a particular machine or mechanism.
- [ ] Staged/ready/active presentation is bound only to approved authoritative objective state.
- [ ] Cases remain distinguishable from generic supply caches and research sample containers.
- [ ] Actor, threat, route and objective readability survive low graphics and grayscale.
- [ ] Mobile variants preserve primary silhouettes while reducing secondary detail.
- [ ] Collision, pivots, dimensions, budgets and LOD remain pending approval.

## 14. Deferred decisions

- Extraction mechanism and final fictional identity.
- Exact equipment contents, ItemIds, quantities, recipes, resource costs and tool requirements.
- Whether any equipment is carried, delivered, placed, assembled or merely presented.
- Objective target identity, interaction definition, progress behavior and state transitions.
- Final scale, attachment coordinates, collision, streaming, LOD and performance budgets.
- Final material values, texture resolution and production asset naming/ID assignment.

## 15. Status

- [x] Sealed equipment case family specified.
- [x] Portable power/control shell specified with blank interface.
- [x] Cable spool and decorative cable dressing specified.
- [x] Clamp and protective transit-frame families specified.
- [x] Neutral interaction plinth specified without mechanism or gameplay behavior.
- [x] Shared material, damage-state and readability boundaries recorded.
- [ ] Owner approval and extraction-fiction review.
- [ ] Objective target and authoritative state contract approved.
- [ ] Technical-art scale, collision, LOD and performance budgets approved.
- [ ] Production asset creation explicitly authorized.
- [ ] Mobile/accessibility/performance validation completed.

**This batch contains written model design specifications, not generated mesh or production asset files.**
