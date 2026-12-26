# AFTERLIFE — 3D Forgotten Valley Civic and Commercial Frontage Model Batch 021

**Date:** 26 December 2026  
**Batch:** 021  
**Status:** Vault-only written model specifications; proposed and pending owner/map approval.  
**Selection basis:** Extends the established Forgotten Valley settlement identity after the residential-shell, emergency-infrastructure, interior-dressing and floodwater batches. This is a candidate kit for any already-approved civic/commercial street frontage, not authorization to add a new district or change the map.  
**Execution boundary:** Written specifications only. No meshes, textures, binary assets, Roblox instances, scripts, source changes, tests, imports, publishing or deployment.

## 1. Purpose

Provide a reusable visual vocabulary for the non-residential street-facing edges of Forgotten Valley, if those spaces exist in the approved blockout. Residential shells establish domestic scale; emergency infrastructure establishes municipal response; this kit adds the smaller civic/commercial frontage cues that make a settlement feel like a functioning place before abandonment.

The kit is deliberately modular and low-detail. It must not imply new interiors, shops, loot, services, objectives, safe zones or player interactions. All signage remains blank or abstract until approved source text is supplied.

## 2. Shared authoring rules

- Treat the approved map blockout and route graph as the authority for whether any frontage location exists.
- Use broad, recognizable silhouettes that remain legible at mobile camera distance and in grayscale.
- Separate façade dressing from building shell, collision, navigation and any future interactable.
- No door, shutter, service window, awning, stair, display or canopy implies traversal or interaction.
- Blank sign panels must not contain invented business names, directions, prices, addresses, readable emergency instructions or real-world branding.
- No window display or container implies collectible loot or a resource node.
- Keep route edges, objective approaches, exits, actor silhouettes and threat sightlines clear.
- Reuse the shared material/surface/damage-state library. Dimensions, pivots, part counts, texture resolution, LOD distances and device budgets remain TBD.
- All identifiers below are proposed descriptive IDs, not registered production IDs or Roblox asset IDs.

## 3. Asset register

| Proposed ID | Model family | Role | Priority |
|---|---|---|---|
| VAL-FR-021-A | Modular civic/commercial façade bay | Midground street-wall variation | B1 |
| VAL-FR-021-B | Fixed awning and canopy kit | Façade silhouette breakup | B1 |
| VAL-FR-021-C | Blank signboard and mounting kit | Non-readable location dressing | B1 |
| VAL-FR-021-D | Closed service shutter and frontage opening kit | Façade state variety, static only | B1 |
| VAL-FR-021-E | Window display shell and deep sill kit | Domestic/commercial scale cue | B2 |
| VAL-FR-021-F | Street-facing fixture cluster | Low-profile environmental dressing | B2 |
| VAL-FR-021-G | Weathered frontage trim and threshold kit | Reusable façade finishing | B2 |

## 4. VAL-FR-021-A — Modular civic/commercial façade bay

**Primary read:** A compact street-facing wall bay with a broad opening or window grouping and a distinct upper/lower mass division.

**Components**
- Plain wall shell and corner-return modules.
- Broad fixed window frame.
- Optional recessed service opening with an opaque or dark insert.
- Upper fascia band and simple roof/eave transition.
- Foundation skirt and separate downpipe dressing.

**Material direction:** Faded painted timber, damp masonry, dull metal frames, worn plaster and restrained flood staining.

**Variants**
- Narrow bay and wide bay.
- Intact-abandoned and weather-damaged surface treatment.
- Windowed and blank-panel versions.

**Rules:** The opening is façade geometry only. Do not make it a doorway, vault, crawl gap or line-of-sight advantage. No interior is implied or specified by the shell.

**Acceptance:** Reads as a distinct street-frontage module without competing with the ranger station, floodgate landmark or residential shells.

## 5. VAL-FR-021-B — Fixed awning and canopy kit

**Primary read:** A shallow horizontal projection that breaks up a flat street wall.

**Components**
- Simple rigid canopy frame.
- Broad fabric or sheet-metal cover.
- Wall brackets and end caps.
- One or two restrained sag/damage variants, represented as static geometry.

**Material direction:** Weathered canvas, faded painted metal, dull fasteners and broad water-darkened areas.

**Rules:** No cloth simulation, wind animation, climbable supports or overhead collision promise. Keep the projection outside camera clearance and route clearance. Avoid bright stripes or high-contrast patterns that compete with critical cues.

**Acceptance:** Awning silhouette remains readable at mid distance and does not resemble a shelter entrance, objective canopy or route marker.

## 6. VAL-FR-021-C — Blank signboard and mounting kit

**Primary read:** A framed, visibly empty sign plane attached to a wall or post.

**Components**
- Small and broad sign panels.
- Simple brackets and posts.
- Optional blank inset plate.
- Weathered, chipped and partially detached static variants.

**Rules:** All surfaces remain blank, abstract or use owner-supplied approved content. Do not invent words, symbols, arrows, numbers, business identities, maps or directions. Do not use iconography reserved for objectives, hazards, exits, resources or interaction prompts.

**Acceptance:** Reads as a former sign without communicating false navigation or objective information. Blankness must remain intentional, not look like a missing UI element.

## 7. VAL-FR-021-D — Closed service shutter and frontage opening kit

**Primary read:** A broad, closed metal shutter or fixed barred opening that signals a sealed frontage.

**Components**
- Closed shutter slab with broad horizontal divisions.
- Fixed frame and side guides.
- Optional static latch/handle silhouette.
- Opaque backing for window/service openings.
- Surface-only damage variants.

**Rules:** The shutter does not open, animate, break, hide a passage or create an interaction. No partial-open variant is included because it could imply a traversable opening. Keep collision ownership separate from the visible model.

**Acceptance:** Closed state is unmistakable from both approach directions; the model does not promise access or searchable contents.

## 8. VAL-FR-021-E — Window display shell and deep sill kit

**Primary read:** A recessed window with a strong frame and a small number of broad, non-specific interior silhouettes.

**Components**
- Deep outer frame and sill.
- Opaque or low-reflection glazing.
- Optional abstract display plinths.
- One or two large, unidentifiable static shape masses.
- Boarded and dusted-glass variants.

**Rules:** No recognizable products, weapons, medical supplies, food pickups, readable labels, figures, reflections of hidden actors or valuable-looking glows. Display contents are set dressing and must not imply loot, inventory or an enterable interior.

**Acceptance:** Reads as a former display window while remaining visually quiet and non-interactive.

## 9. VAL-FR-021-F — Street-facing fixture cluster

**Primary read:** A small group of fixed fixtures attached to a frontage, not a gameplay station.

**Components**
- Static wall lamp housing.
- Closed utility cover.
- Simple wall-mounted box with no readable labels.
- Fixed pipe/downpipe segment.
- Optional small bracket or empty mount.

**Rules:** No active alarm, electrical state, flashing light, usable switch, power socket, mailbox interaction or objective function. Any powered/unpowered presentation must come from an already-approved authoritative state; this batch supplies static models only.

**Acceptance:** Fixture cluster reads as ordinary building infrastructure and does not resemble a resource pickup, interaction console or emergency objective prop.

## 10. VAL-FR-021-G — Weathered frontage trim and threshold kit

**Primary read:** Broad finishing elements that help modular bays meet corners and ground planes.

**Components**
- Corner trim and fascia strips.
- Broad sill and lintel modules.
- Foundation transition pieces.
- Fixed threshold plate with no implied step-up access.
- Separate water-stain and peeling-paint surface variants.

**Rules:** Avoid thin protrusions, snagging geometry and high-frequency trim. Threshold geometry does not define a route or change floor height. Decals and overlays must not encode a live flood state.

**Acceptance:** Modules join cleanly with approved shell families and remain subordinate to primary architecture.

## 11. Assembly guidance

- Treat each façade bay as a reusable shell/dressing assembly, not a complete building.
- Keep optional awnings, signboards, shutters, display shells and fixture clusters independently removable.
- Use the existing model hierarchy convention: visible geometry, separately approved collision proxy, optional presentation layer and stable design metadata.
- No scripts, remotes, prompt attachments, objective IDs, inventory grants, resource state, server state or arbitrary asset paths are embedded.
- Do not author unseen room interiors or assume that a façade can be entered.
- Do not place repeated bays in a way that creates a monotonous continuous wall or hides a route opening.

## 12. Readability and performance acceptance

- [ ] Every family has a distinct broad silhouette without relying on small text.
- [ ] Façade dressing does not compete with characters, Warden, objective cues or route openings.
- [ ] Closed shutters and opaque windows do not imply access.
- [ ] Signage contains no invented readable content or false navigation.
- [ ] Displays and fixtures cannot be mistaken for pickups, resources or interactables.
- [ ] Grayscale, low-brightness, mobile and low-graphics presentation remain legible.
- [ ] Decorative geometry has no unapproved collision, concealment or traversal effect.
- [ ] Material use matches the shared surface library.
- [ ] Dimensions, LOD, texture and performance budgets remain TBD pending approval.
- [ ] Provenance and owner review are recorded before binary authoring.

## 13. Dependencies and exclusions

**Dependencies**
- Approved Forgotten Valley blockout and street-wall locations.
- Existing residential-shell and emergency-infrastructure model families.
- Shared material/surface/damage-state library.
- Player camera/FOV and route-clearance references.
- Approved streaming, LOD and device-performance tiers.

**Exclusions**
- New commercial district, new map area or building placement.
- Enterable interiors, shop mechanics, NPCs, vendors or service systems.
- Loot, resource nodes, pickups, crafting, objectives or interactables.
- New route access, climbable awnings, breakable shutters or traversal.
- Readable branding, signage, maps, prices, addresses or lore.
- Dynamic lighting, weather simulation, cloth simulation or powered-state behavior.

## 14. Lifecycle status

| Stage | Status |
|---|---|
| Idea / selection | Proposed extension of existing settlement identity |
| Written specification | Complete for this batch |
| Binary mesh/texture creation | Not created |
| Roblox import / asset IDs | None |
| Source integration | None |
| Tests / Studio verification | Not performed |
| Map placement approval | Pending |
| Owner approval | Pending |

## Related vault sources

- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Flooded Residential Shells and Domestic Salvage Model Batch 019]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Emergency Infrastructure and Evacuation Route Model Batch 013]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Floodwater Surface and Shoreline Transition Model Batch 020]]
- [[Architecture/Map Manifest and Objective Graph Design]]
