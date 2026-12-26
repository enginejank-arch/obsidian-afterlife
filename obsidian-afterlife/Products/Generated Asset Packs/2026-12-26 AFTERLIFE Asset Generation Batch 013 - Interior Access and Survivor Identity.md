# AFTERLIFE — Generated Asset Batch 013: Interior, Access and Survivor Identity Kit

**Date:** 2026-12-26  
**Status:** Original written asset specifications; awaiting owner review. No binary meshes, textures, images, Roblox instances, imports, tests, or release are claimed.  
**Destination:** Obsidian vault → Products/Generated Asset Packs  
**Selection basis:** The explicit unfilled model backlog in `Art/AFTERLIFE Wave B Supporting Model Design Sheets`: modular interiors, shared doors/gates/hatches, and compact survivor-prop identity.  
**Scope:** Asset design only. No new gameplay mechanics, access rules, inventory effects, objectives, routes, or character abilities are introduced.

## Why these three families

1. **Interior dressing** completes the visual language of already-established locations and is reusable across rooms.
2. **Door, gate and hatch components** provide consistent, legible open/closed silhouettes while leaving access authority to existing systems.
3. **Survivor identity props** add environmental storytelling without granting competitive information or power.

These are selected backlog candidates, not owner-approved production scope.

## Asset register

| ID | Family | Priority | Deliverable |
|---|---|---:|---|
| MOD-010 | Shared interior dressing kit | P1 | Modular interior prop family and placement rules |
| MOD-011 | Shared door, gate and hatch visual kit | P0 | Reusable access-panel models and state presentation |
| MOD-012 | Survivor story-prop identity kit | P1 | Compact nonfunctional personal-history prop family |

---

## MOD-010 — Shared Interior Dressing Kit

**Purpose:** Give the established ranger station and research outpost coherent, reusable interiors while keeping playable space and interaction targets readable.

### Subfamilies

- **Ranger station:** map-board shell, storage cubbies, wall hooks, folded field equipment, weathered desk objects and non-readable paper clusters.
- **Research outpost:** instrument housings, cable trays, sample-storage shells, workbench clutter, abstract display panels and sealed cabinet forms.
- **Shared utility:** ceiling fixtures, wall conduit, vents, floor transition strips, trim, corner guards and modular shelving.

### Construction language

- Use a small modular grid with repeatable wall, floor and ceiling attachment conventions.
- Favor large, recognizable forms over dense micro-detail.
- Keep text, labels, serial numbers and screen contents abstract unless a separately approved source supplies them.
- Use consistent scale families so props do not appear hand-sized in one room and oversized in another.
- Create intact, worn and abandoned material variants without implying an interactive or repairable state.

### Placement and readability rules

- Keep doors, windows, routes, objective spaces and interaction targets unobstructed.
- Do not place bright screens, lamps or high-contrast props behind important character silhouettes.
- Shelves and furniture must not imply cover or collision behavior beyond the approved map geometry.
- Loose objects remain visually attached to their support surfaces; no simulated physics is implied.
- Interior dressing is non-interactive by default and must not resemble pickups or resource nodes.

### Acceptance checks

- [ ] Ranger station and research outpost remain distinguishable at a glance.
- [ ] Shared pieces use consistent scale, attachment and material conventions.
- [ ] No prop obscures an authored route, interactable or character silhouette.
- [ ] Low-detail variants preserve the main shape and location identity.
- [ ] No decoration implies an unapproved interaction, reward or gameplay effect.

---

## MOD-011 — Shared Door, Gate and Hatch Visual Kit

**Purpose:** Establish a common visual vocabulary for access panels across existing environments without defining who may open them or when.

### Model families

1. **Interior hinged door:** plain slab, visible frame, hinge-side hardware and restrained handle plate.
2. **Industrial double door:** paired panels, central seam, reinforced frame and large readable panel divisions.
3. **Sliding service gate:** clear lateral panel silhouette, upper track housing and protected lower guide.
4. **Perimeter gate:** modular fence-compatible frame with broad bars or mesh that remains legible at distance.
5. **Floor hatch:** flush frame, single or paired lid, hinge edge and recessed grip.
6. **Utility access panel:** compact wall-mounted service cover with a distinct frame and fastener pattern.

### Presentation states

- **Closed:** complete panel silhouette visibly fills the authored opening.
- **Open:** panel is visibly clear of the passage or lies in its authored open position.
- **Blocked / unavailable:** use only if the authoritative interaction design defines this state; communicate it with a clear icon or label, not color alone.
- **Damaged:** optional cosmetic wear only; do not imply reduced integrity, breachability or a new route.
- **Unknown / loading:** retain a neutral presentation rather than guessing an open or closed state.

### Geometry and implementation boundaries

- The model does not decide access, lock status, collision, obstruction, interaction eligibility or animation timing.
- Panel position and visible state must be driven by the approved authoritative door/access state.
- Visual opening must agree with actual collision and navigation. Never show a clear passage while collision remains closed, or show a blocked passage while collision is open.
- No decorative lock, keypad, warning light or handle may imply an unimplemented action.
- Avoid narrow protrusions that create camera snags or mobile silhouette noise.
- Keep all state meanings independent of color; shape, position and optional text/icon carry the information.

### Acceptance checks

- [ ] Closed and open states are distinguishable from both approach directions.
- [ ] Visual passage and collision/navigation state agree.
- [ ] All variants fit approved opening dimensions without changing route width.
- [ ] No model invents a lock, key, timer, breach, or access requirement.
- [ ] State remains readable at mobile scale and in grayscale.
- [ ] Cosmetic damage does not alter apparent access or gameplay function.

---

## MOD-012 — Survivor Story-Prop Identity Kit

**Purpose:** Add small, grounded environmental details that suggest lived-in spaces and individual histories without exposing player identity, granting information, or creating collectible systems.

### Prop families

- **Personal carry:** folded fabric pouch, worn canteen shell, compact utility roll and blank tag.
- **Rest and recovery traces:** rolled blanket, bedroll, patched coat folded on a crate and empty cup.
- **Work and repair traces:** hand-tool wrap, repaired strap, stitched fabric patch and empty parts tin.
- **Memory traces:** unmarked photograph back, folded note with no readable personal text, small keepsake container and paired objects.
- **Abandoned travel traces:** weathered bag shell, detached buckle, empty carrier frame and scuffed footwear pair.

### Visual direction

- Muted, material-led palette: worn canvas, aged leather-like material, oxidized metal, faded fabric and scuffed polymer.
- Each prop should have one strong identifying silhouette and no more than a few high-value details.
- Use asymmetry, repair marks and material wear to avoid a factory-new appearance.
- Create small, medium and distant-detail variants; the distant version should retain silhouette, not tiny stitching.
- Avoid real-world logos, legible private messages, identifiable personal documents or copied recognizable designs.

### Placement rules

- Place props in authored environmental clusters, not as scattered pseudo-pickups.
- Keep them outside objective, spawn, extraction, interaction and critical route-clearance envelopes.
- Do not place a prop where it resembles a dropped item that players should collect.
- Props remain non-interactive and do not encode survivor stats, role, health, inventory or hidden narrative facts.
- Avoid repeated identical arrangements; use a small number of curated combinations.

### Acceptance checks

- [ ] Props read as environmental storytelling, not loot or objectives.
- [ ] No real personal data, logos or copyrighted character references appear.
- [ ] Silhouettes remain legible at intended camera distance.
- [ ] Placement preserves route and interaction readability.
- [ ] Reuse and variation avoid excessive unique geometry or draw calls.

---

## Shared production and review gates

1. Confirm current map dimensions, camera scale, material palette and route-clearance conventions before modeling.
2. Reconcile any access-panel state with the existing authoritative interaction/access contracts before creating state variants.
3. Keep all three families nonfunctional unless a separate owner-approved gameplay asset definition is created.
4. Preserve grayscale, reduced-detail and mobile readability.
5. Use original or rights-cleared source material only.
6. Record polygon, texture, material and draw-call budgets during actual production, not by assumption in this brief.
7. Keep idea, specification, prototype, owner-approved, integrated, verified and released statuses distinct.
8. Do not claim a model, texture, animation, import or runtime behavior exists until its artifact and evidence are saved.

## Status ledger

- New model-family specifications: 3
- Binary geometry or texture assets created: 0
- Roblox instances or imports: 0
- Runtime tests or playtests: 0
- Owner approvals recorded: 0
- Release claims: 0

## Related vault sources

- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Shelter and Objective Prop Model Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 012]]
- [[AFTERLIFE - Creative Production & Code Index]]
