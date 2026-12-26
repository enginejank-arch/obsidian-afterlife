# AFTERLIFE — 3D Shelter and Objective Prop Model Generation Batch 006

**Date:** 2026-12-26  
**Status:** Design-only 3D model-family specifications. No meshes, textures, scripts, Roblox instances, imports, tests, or publication were created.  
**Selection basis:** Existing ShelterService and CraftingService API contracts; Map Manifest and Objective Graph Design; approved Art Direction Bible; previous model batches 003–005.  
**Execution boundary:** Documentation only. Current owner directive prohibits implementation, testing, playtesting, Studio execution and deployment.

## Batch selection

This batch advances two explicit content gaps identified by the vault:
1. Reusable, map-aware shelter buildable model families.
2. Objective prop families that visually support the existing proposed objective graphs without inventing new objectives or final extraction fiction.

Shelter balance, buildable IDs, recipes, map regions, protection coefficients and numeric limits remain unapproved. Objective markers and exact asset identifiers remain subject to manifest authoring and ObjectiveService reconciliation.

## Model register

| ID | Model family | Map | Priority | Deliverable |
|---|---|---|---:|---|
| SH3D-001 | Shared modular shelter base kit | Both | P0 | Common structural modules and state-readability rules |
| SH3D-FV-001 | Forgotten Valley flood-defense shelter variant | Forgotten Valley | P0 | Flood-resistant visual shell and repairable component family |
| SH3D-HF-001 | Hollow Forest field shelter variant | Hollow Forest | P0 | Timber/field-kit visual shell with noise/light trade-off presentation |
| OBJ3D-FV-001 | Emergency power and communications prop family | Forgotten Valley | P0 | Nonfunctional objective landmark shells |
| OBJ3D-FV-002 | Evacuation route repair and staging prop family | Forgotten Valley | P0 | Route-clearance and supply-staging visual set |
| OBJ3D-HF-001 | Research facility access and systems prop family | Hollow Forest | P1 | Generic facility objective shells; extraction mechanism intentionally unspecified |

---

## SH3D-001 — Shared Modular Shelter Base Kit

**Source authority:** ShelterService API Contract, sections 2–10.  
**Purpose:** Establish a reusable visual and modular construction language for match-local shelters while preserving the rule that shelter buys time, not certainty.

### Core modules

- Foundation pads and adjustable support feet.
- Short and long wall panels with consistent attachment edges.
- Corner posts, cross-braces and roof-support beams.
- Partial wall and window-frame modules for visibility trade-offs.
- Roof panels and rain-shedding caps.
- Entry frame and removable threshold panel.
- Repair patch plates, brace replacements and material-specific reinforcement pieces.
- Small utility attachment points reserved for future approved map/config definitions.

### Visual construction states

- **Constructing:** visibly incomplete assembly, with a restrained assembly cue. The state must come from authoritative structure state, not local animation guesses.
- **Active:** complete structural silhouette with intact material surfaces.
- **Damaged:** localized missing/warped panel or exposed brace; keep the overall silhouette recognizable.
- **Disabled:** clearly compromised structural read, with a distinct shape/detail treatment that does not depend on color.
- **Destroyed:** terminal broken-down visual state. A destroyed instance cannot visually imply it is repairable or protective.
- **Removing:** controlled teardown presentation; no gameplay collision assumptions are encoded in the visual.

These are presentation mappings only. ShelterService owns state, health, revision and protection snapshots.

### Construction and modularity rules

- Attachment points use a consistent module grid, but exact dimensions remain unassigned pending approved map scale and placement bounds.
- Use a limited set of panel widths and corner solutions to reduce unique geometry.
- Avoid tiny protrusions, loose cables and decorative collision traps.
- Damage variants must preserve collision neutrality unless an approved structure-state rule explicitly changes collision.
- Cosmetic variants must preserve identical gameplay values, footprint and protection.
- No module may imply invulnerability, a safe-zone boundary or hazard immunity.

### LOD and mobile requirements

- LOD 0: panel seams, structural braces, repair details and restrained material wear.
- LOD 1: merge small braces and simplify panel detail while preserving state silhouette.
- LOD 2: compact wall/roof/foundation volumes; preserve active versus disabled/destroyed readability.
- Keep state recognition through shape and major value blocks at small screen size.
- Particle effects are not required to communicate structure state.

### Acceptance checklist

- [ ] Every module attaches without visible gaps under the approved grid.
- [ ] Construction states remain distinguishable without color.
- [ ] Damage detail does not alter apparent footprint or protection.
- [ ] No cosmetic module changes collision, cover, visibility advantage or durability.
- [ ] LOD transitions preserve structure state and shelter identity.
- [ ] Geometry and material budgets are recorded before production.

---

## SH3D-FV-001 — Forgotten Valley Flood-Defense Shelter Variant

**Source authority:** ShelterService future ideas register and Forgotten Valley map zones.  
**Purpose:** Give Valley shelters a flood-weathered identity and communicate structural trade-offs without implying immunity to flood hazards.

### Model direction

- Raised support feet and visible foundation clearance.
- Weathered concrete/metal base components.
- Replaceable lower wall panels with silt/waterline treatment.
- Braced upper wall sections and compact sloped roof.
- Optional nonfunctional barrier-panel silhouette, only where the approved buildable definition allows it.
- Repair plates and reinforcement braces that visually match the shared kit.

### Material language

- Damp concrete, oxidized steel, faded emergency paint and weathered timber.
- Floodline marks are historical decoration, never a live water-level indicator.
- Warm amber work-light details remain low-intensity and cannot imitate objectives, exits or hazard warnings.

### Gameplay neutrality

- Do not encode flood resistance or protection values in the model. Those values belong to server-authored buildable definitions and map configuration.
- Do not create an elevated safe platform unless the approved footprint and protection policy explicitly define it.
- Barrier-like parts must not appear to block a hazard if the structure does not actually do so.

### Acceptance checklist

- [ ] Reads as a temporary flood-weather shelter, not a permanent safe bunker.
- [ ] Decorative flood marks cannot be mistaken for active hazard boundaries.
- [ ] Barrier geometry matches actual approved buildable function.
- [ ] Actor, route and objective visibility remain intact.

---

## SH3D-HF-001 — Hollow Forest Field Shelter Variant

**Source authority:** ShelterService future ideas register and Hollow Forest map zones.  
**Purpose:** Give forest shelters a distinct field-built identity, with visible trade-offs between concealment, noise, light and protection.

### Model direction

- Timber frame and compact weatherproof roof.
- Fabric or thin-panel wall modules with controlled open/closed variants.
- Ground anchors, braces and compact storage attachment points.
- Optional screened side panel and low-profile entrance.
- Restrained field-research material cues to connect visually to the outpost without copying its landmark silhouette.

### Material language

- Darkened timber, muted canvas, worn metal fasteners and damp moss in localized areas.
- Avoid dense foliage attached to the shelter that could conceal players or distort actor silhouettes.
- No glowing windows or bright lamps that imply safe status or reveal an unapproved tactical advantage.

### Gameplay neutrality

- Concealment, sound transmission and light visibility are gameplay properties, not assumptions derived from visual appearance.
- The model cannot provide hidden-player concealment beyond the approved shelter definition.
- Map-specific protection tags and trade-offs remain manifest-owned and unapproved.

### Acceptance checklist

- [ ] Distinct from the Hollow Forest research outpost at distance.
- [ ] Open/closed visual variants do not misrepresent actual protection.
- [ ] No foliage or accessory conceals actor silhouettes unfairly.
- [ ] Noise/light trade-offs are not implied as implemented mechanics until defined by the manifest.

---

## OBJ3D-FV-001 — Emergency Power and Communications Prop Family

**Source authority:** Proposed Forgotten Valley objective graph: Restore Emergency Power and Restore Emergency Communications.  
**Purpose:** Provide recognizable objective-site model shells for the two linked civic/utility objectives.

### Prop families

**Emergency power site**
- Generator housing shell with service-panel silhouette.
- Cable conduit runs and junction-box family.
- Static control cabinet and breaker-panel face.
- Weathered warning placards and utility markings.
- Grounded equipment pads and nonfunctional vent geometry.

**Communications site**
- Compact emergency radio/communications cabinet.
- Antenna mast modules and cable junctions.
- Weathered receiver/transmitter housing.
- Signal-room wall panel and static status-display shell.

### Visual separation

- Power equipment uses heavier industrial forms and broad mechanical panel shapes.
- Communications equipment uses antenna geometry and compact cabinet silhouettes.
- Neither family uses animated lights, UI-like progress bars or color coding to claim an objective is active or complete.

### Interaction boundary

- These are model shells only. They do not define interaction markers, objective progress, item requirements, power simulation, radio transmission or service behavior.
- ObjectiveService and the versioned map manifest must define stable IDs, server-owned markers, prerequisites and completion predicates.
- Do not add a specific interaction handle or button until the approved interaction schema is known.

### Acceptance checklist

- [ ] Power and communications sites are visually distinct at mid-distance.
- [ ] Decorative screens and lamps do not imply authoritative objective state.
- [ ] Cables and equipment do not obstruct traversal or collision.
- [ ] No exact coordinate, marker ID or item requirement is invented.

---

## OBJ3D-FV-002 — Evacuation Route Repair and Staging Prop Family

**Source authority:** Proposed Forgotten Valley objective graph: Secure Evacuation Route and Prepare Evacuation.  
**Purpose:** Support route-repair storytelling and supply-staging readability without pre-deciding the final evacuation mechanism.

### Prop families

- Collapsed fence and repairable-looking fence section variants.
- Fallen beam and removable-debris visual clusters.
- Damaged route barrier and replacement segment shells.
- Supply crate family with neutral, non-reward-like markings.
- Medical/supply staging table and weatherproof storage containers.
- Evacuation wayfinding sign shells with reserved localization-safe text areas.

### Placement rules

- Debris clusters must sit outside the required traversal clearance until the approved collision and objective interaction design says otherwise.
- A visual gap must not imply a traversable opening when collision blocks it.
- Staging props must not resemble collectible loot or paid reward containers.
- Route markers are decorative until linked to a server-owned manifest marker.

### Acceptance checklist

- [ ] Repair state is visually distinguishable without color.
- [ ] Decorative debris does not block or falsely open a route.
- [ ] Supply props cannot be confused with loot or rewards.
- [ ] Wayfinding text remains localization-safe and does not invent final map naming.

---

## OBJ3D-HF-001 — Research Facility Access and Systems Prop Family

**Source authority:** Proposed Hollow Forest objective graph: Discover Facility Access, Restore Facility Systems and Prepare the Escape Route.  
**Purpose:** Establish a consistent facility objective-prop language while preserving the unresolved extraction fiction.

### Prop families

- Restricted-access door and adjacent control cabinet shells.
- Facility power distribution cabinet and cable-tray modules.
- Generic equipment rack and server cabinet shells.
- Sealed supply/equipment cases for escape-route preparation.
- Research console shell with blank or non-authoritative display surface.
- Wall-mounted facility signage with localization-safe blank panels.

### Explicit exclusions

- No vehicle, lift, gate, radio tower, portal, helicopter, train or other final extraction mechanism is selected.
- No exact access key, code, item recipe, objective quantity or required interaction is invented.
- No screens or lights may claim that a facility system is online/offline unless driven by a future approved authoritative state.

### Acceptance checklist

- [ ] Access, power and equipment props share a coherent facility design language.
- [ ] No model visually finalizes the unresolved extraction fiction.
- [ ] Display surfaces remain neutral until linked to authoritative state.
- [ ] Props remain readable in the forest/facility lighting range without masking actors.

---

## Shared production and governance gates

1. **Service ownership:** ShelterService owns match-local structure state, damage, repair and protection. InventoryService owns item quantities. CraftingService owns recipes and transaction orchestration. ObjectiveService owns objective progress and completion.
2. **Manifest authority:** Buildable IDs, recipes, map shelter regions, placement bounds, limits, protection tags, objective markers and asset identifiers must be authored in versioned manifests/catalogs before implementation.
3. **Transaction integrity:** Shelter placement and repair must follow the documented stable request/operation ID, atomic inventory transaction and compensation/reconciliation rules. Model specifications do not define or bypass these transactions.
4. **Fairness:** No shelter grants invulnerability or silently overrides map hazards. Cosmetic variants preserve identical gameplay values. Objective props do not reveal hidden threat/player information.
5. **Readability:** Check grayscale, low brightness, mobile camera framing, reduced-effects settings and actor/objective contrast.
6. **Performance:** Record actual geometry, material, texture, collision and streaming budgets before production. Numeric budgets remain unassigned until approved technical constraints exist.
7. **Originality:** Use original geometry and rights-cleared materials only.
8. **Status discipline:** A specification is not a built asset, approved catalog entry, implemented objective, tested result or live feature.

## Status ledger

| Model family | Specification | Mesh | Imported | Tested | Owner approval |
|---|---:|---:|---:|---:|---:|
| SH3D-001 Shared shelter kit | Yes | No | No | No | Pending |
| SH3D-FV-001 Valley shelter | Yes | No | No | No | Pending |
| SH3D-HF-001 Forest shelter | Yes | No | No | No | Pending |
| OBJ3D-FV-001 Power/communications | Yes | No | No | No | Pending |
| OBJ3D-FV-002 Route/staging | Yes | No | No | No | Pending |
| OBJ3D-HF-001 Facility systems | Yes | No | No | No | Pending |

## Related vault sources

- [[API Contracts/ShelterService - API Contract]]
- [[API Contracts/CraftingService - API Contract]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Character Model Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environment Landmark Model Generation Batch 005]]
- [[03 - Architecture/Untitled 1]]
- [[AFTERLIFE - Project Dashboard]]
