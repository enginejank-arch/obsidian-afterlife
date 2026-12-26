# AFTERLIFE — 3D Ranger Station and Research Outpost Interior Dressing Model Batch 020

**Date:** 26 December 2026  
**Batch:** 020  
**Status:** Vault-only model specifications; proposed, owner approval pending.  
**Selection basis:** Explicitly queued future model idea in [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]; complements MOD-001/MOD-002 landmarks, MOD-007 story clusters and existing interior modular hardware without duplicating functional objective props.  
**Execution boundary:** Written model specifications only. No meshes, textures, binary assets, Roblox instances, scripts, source changes, tests, imports, publishing or deployment.

## 1. Purpose

Create a reusable interior-dressing kit for the Forgotten Valley ranger station and Hollow Forest research outpost. The kit supplies recognizable room-scale structure and environmental storytelling while keeping all gameplay interactions, objective state, loot, route access and shelter behavior outside decorative models.

The two locations share a restrained construction grammar but retain distinct identities:
- **Ranger station:** civic, field-service, timber-and-metal, weather-exposed.
- **Research outpost:** institutional, modular, technical, damp concrete and painted metal.

## 2. Shared authoring rules

- Preserve actor, threat, route and objective readability. Interior dressing must not create hiding advantages or obscure exits.
- Separate visible geometry from collision, navigation and any future interactable.
- Use broad silhouettes and large value groups; tiny labels and screen detail are never primary identifiers.
- Screens are blank, dark or abstract. No invented readable data, coordinates, personal information, frequencies or lore.
- Static props do not contain loot, resources, prompts, objective state or functional controls.
- Reuse the shared material and damage-state library. Exact dimensions, pivots, part counts, texture resolutions, LOD distances and device budgets remain TBD.
- No furniture or equipment may be assumed climbable, movable, searchable, usable as cover or traversable without separate map/gameplay approval.

## 3. Asset register

| Proposed ID | Model family | Location | Role | Priority |
|---|---|---|---|---|
| INT-020-A | Ranger service counter | Ranger station | Interior architecture/dressing | B1 |
| INT-020-B | Field operations desk | Ranger station | Story dressing | B1 |
| INT-020-C | Wall map and notice board | Ranger station | Non-readable wall dressing | B1 |
| INT-020-D | Utility locker and equipment rack | Both, material variants | Static storage silhouette | B1 |
| INT-020-E | Research workbench | Research outpost | Static technical dressing | B1 |
| INT-020-F | Specimen shelving and sealed containers | Research outpost | Static research dressing | B1 |
| INT-020-G | Observation window and interior frame | Research outpost | Architectural module | B1 |
| INT-020-H | Ceiling utility and light fixture kit | Both, style variants | Interior composition | B2 |
| INT-020-I | Floor clutter and cable-management cluster | Both, style variants | Static story dressing | B2 |

## 4. INT-020-A — Ranger service counter

**Primary read:** Broad waist-height counter with a distinct public-facing front and a recessed staff-side work surface.

**Components**
- Counter front and side return.
- Thick top surface with restrained worn edge.
- Lower kick plate.
- Optional fixed service bell silhouette.
- Optional blank sign plate.

**Material direction:** Faded painted timber, worn laminate, dull metal edging and restrained water staining.

**Rules:** No usable register, transaction mechanic, prompt anchor or hidden inventory. The counter is not a vault or objective station.

**Acceptance:** Reads as a public service counter at mid distance; does not resemble a crafting bench or objective console.

## 5. INT-020-B — Field operations desk

**Primary read:** Compact utilitarian desk with a broad work surface and one strong drawer block.

**Components**
- Desk top and leg/frame assembly.
- Fixed drawer block with nonfunctional handles.
- Static desk lamp option.
- Abstract paper/map stack as a separate dressing cluster.
- Optional chair silhouette, authored separately.

**Rules:** Paper surfaces carry no readable instructions or private data. Drawers are closed static geometry and do not imply searchable loot. Lamp state is static unless a separate approved lighting state controls it.

**Acceptance:** Distinct from the research workbench through simpler construction and less technical surface language.

## 6. INT-020-C — Wall map and notice board

**Primary read:** Large rectangular board with a clear frame and broad pinned-sheet shapes.

**Components**
- Board backing and frame.
- Large blank map sheet.
- Two or three abstract notice sheets.
- Large pin/clip forms.
- Optional covered/aged board variant.

**Rules:** All content remains blank, abstract or explicitly approved. Do not invent map routes, objective labels, evacuation instructions, dates, names or real-world emergency guidance. This is not a navigation UI or objective marker.

**Acceptance:** Reads as a notice/map board without legible microtext; remains visually subordinate to active HUD and objective markers.

## 7. INT-020-D — Utility locker and equipment rack

**Primary read:** Tall enclosed locker contrasted with an open-frame rack.

**Components**
- Single and paired locker shells.
- Fixed closed doors and broad handles.
- Open-frame equipment rack.
- A small set of oversized, nonfunctional field-equipment silhouettes.
- Wall/floor mounting variants.

**Rules:** Locker doors do not open; rack contents are not pickups or resource nodes. Do not use medical crosses, battery terminals, fuel-cell caps or other silhouettes reserved for MOD-005 resource/pickup models.

**Acceptance:** Enclosed locker and open rack remain distinct in grayscale and at mobile scale.

## 8. INT-020-E — Research workbench

**Primary read:** Technical bench with a broad worktop, sturdy frame and a large central work zone.

**Components**
- Worktop and frame.
- Fixed utility shelf.
- Abstract instrument housing with dark/blank face.
- Cable routing as static dressing.
- Optional protective mat.

**Rules:** No functioning controls, animated displays, electrical arcs, sample-processing mechanic or crafting affordance. Keep separate from the approved shelter craft station and objective interaction console.

**Acceptance:** Clearly reads as technical research furniture, not a live objective or player crafting station.

## 9. INT-020-F — Specimen shelving and sealed containers

**Primary read:** Repeated shelving bays with a small number of large, sealed container silhouettes.

**Components**
- Shelf upright and crossbar modules.
- Broad shelf decks.
- Sealed container family in two or three size classes.
- Blank label plates.
- Optional empty-shelf variant.

**Rules:** Containers are decorative, closed and non-collectible. No biological claims, readable specimen IDs, hazard symbols that imply active danger, or detailed contents. Avoid bright glows and transparent fluid effects.

**Acceptance:** Shelf rhythm reads at mid distance; containers cannot be mistaken for the active research sample objective case.

## 10. INT-020-G — Observation window and interior frame

**Primary read:** Wide rectangular observation window with a deep frame and restrained mullion pattern.

**Components**
- Structural frame.
- Opaque, dirty or low-reflection glazing.
- Interior sill.
- Optional fixed shutter/cover variant.
- Wall-integration trim.

**Rules:** Glazing must not reveal hidden player/threat positions or create an unintended sightline advantage. No camera portal, breakable-window behavior or traversable opening is implied. Window state is static dressing.

**Acceptance:** Window reads clearly without mirror-like reflections, high-contrast glare or misleading transparency.

## 11. INT-020-H — Ceiling utility and light fixture kit

**Primary read:** Simple, repeated ceiling fixtures and broad utility runs that establish interior scale.

**Components**
- Protected ceiling lamp housing.
- Surface-mounted conduit run and elbow.
- Junction cover.
- Ceiling support bracket.
- Static emergency fixture silhouette.

**Rules:** Default presentation is static. No flicker, flashing warning, moving fan, electrical arc or active alarm behavior. Any powered/unpowered appearance must be bound to an approved authoritative state and cannot be inferred from decorative geometry.

**Acceptance:** Fixtures remain low-cost and do not compete with characters, threats or objective cues; provide a low-effects fallback.

## 12. INT-020-I — Floor clutter and cable-management cluster

**Primary read:** Low, grouped clusters placed against walls and outside authored movement lanes.

**Components**
- Folded tarp bundle.
- Empty broad crate shell.
- Coiled cable bundle.
- Large paper/cardboard stack.
- Small contained debris group.

**Rules:** Static, non-interactive dressing only. No loose fragments, sharp protrusions, trip hazards, pickup-like resource silhouettes or collision clutter. Cable runs must not visually promise a powered connection or block an exit.

**Acceptance:** Clusters read as background storytelling and remain outside route, spawn, interaction and camera-clearance zones.

## 13. Location-specific assembly guidance

### Ranger station
Favor timber, painted metal, worn laminate and field-service forms. Use the service counter, operations desk, notice board and utility locker as the dominant room anchors. Keep the doorway and approach/exit sightlines clear.

### Research outpost
Favor painted metal, stained concrete, dark glass and restrained technical forms. Use the research workbench, specimen shelving and observation window as the dominant room anchors. Avoid dense screen walls, bright indicator clusters or reflective surfaces that reduce actor readability.

## 14. Shared logical hierarchy

Each eventual model follows the established logical convention:
- **Geometry:** visible shell and grouped material components.
- **Collision:** omitted for pure dressing or supplied as a simple proxy only after separate approval.
- **Attachments:** none by default; no prompt, objective or effect attachment is introduced.
- **Presentation:** static material/decal variants only.
- **Metadata:** proposed stable design ID and schema version at an approved data boundary.

No scripts, remotes, interaction permissions, inventory grants, objective IDs, server state or arbitrary asset paths are embedded in these models.

## 15. Dependencies and exclusions

**Dependencies**
- Approved ranger-station and research-outpost blockouts.
- Player rig, camera/FOV and interior clearance references.
- Shared material/surface/damage-state library.
- Existing objective graph and interaction-affordance standards.
- Map streaming, LOD and device performance tiers.

**Exclusions**
- Enterable-room or route redesign.
- Functional drawers, doors, lockers, switches, computers or machinery.
- Loot, resource nodes, pickups, crafting stations or inventory items.
- New objectives, puzzles, hazards, safe zones or shelter behavior.
- Readable personal data, real instructions, real frequencies or unapproved lore.
- New gameplay lighting, visibility or stealth advantages.

## 16. Acceptance review

- [ ] Nine model families use unique proposed IDs.
- [ ] Ranger and research interiors retain distinct visual identities.
- [ ] Decorative furniture is not confused with objective, crafting, resource or pickup models.
- [ ] No prop implies search, loot, traversal, cover or interaction.
- [ ] Screens, maps and labels contain no unapproved readable content.
- [ ] Windows and lighting do not create visibility or threat-readability advantages.
- [ ] Collision remains separate from decorative geometry.
- [ ] Mobile, grayscale and low-effects readability are preserved.
- [ ] Material usage matches the shared library.
- [ ] Provenance review is recorded before any binary asset creation.
- [ ] Dimensions, LOD and performance budgets remain TBD pending approval.
- [ ] Owner approval remains pending.

## 17. Lifecycle status

| Stage | Status |
|---|---|
| Idea / selection | Queued model-family idea promoted for written specification |
| Written specification | Complete for this batch |
| Binary mesh/texture creation | Not created |
| Roblox import / asset IDs | None |
| Source integration | None |
| Tests / Studio verification | Not performed |
| Owner approval | Pending |

## Related vault sources

- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Interior Modular Prop and Hardware Model Generation Batch 010]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Forgotten Valley Flooded Residential Shells and Domestic Salvage Model Batch 019]]
- [[Architecture/Map Manifest and Objective Graph Design]]
