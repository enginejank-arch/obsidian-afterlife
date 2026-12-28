# Ruined Season — 3D Rookery Fairgrounds Environment Model Batch 027

**Date:** 28 December 2026  
**Status:** Written model specification for owner/map review; not production-approved.  
**Source authority:** Rookery Fairgrounds V1 map specification, approved eight-region route graph, Ruined Season Art Direction Bible, shared material/damage-state standards.  
**Execution boundary:** Written specification only. No meshes, textures, Roblox instances, scripts, imports, tests or published assets created.

## 1. Purpose

Define the missing map-specific environment model families for Rookery Fairgrounds. The kit supports the existing Main Gate, Midway, Mirror Pavilion, Carousel/Grandstand, Service Yard, Maintenance Tunnel, First Aid Pavilion and Perimeter Gate regions. It must not add regions, routes, objectives, loot, interactables, or new gameplay mechanics.

## 2. Shared authoring constraints

- Preserve the approved region and route graph; the gate loop, midway connections, service-yard access, first-aid access and maintenance tunnel remain the traversal authority.
- Separate visual meshes from collision, navigation, objective markers, hazard volumes and shelter-zone markers.
- Do not imply that static attractions rotate, move, trigger, trap players or provide cover unless separately approved.
- Mirror panels use restrained static reflections/material response; no mirror may reveal hidden players or create a competitive visibility advantage.
- Blank signage only; no invented real-world branding, readable instructions, prices, addresses or emergency claims.
- Keep the Bellman silhouette, Survivor silhouettes, objective approaches, escape routes and threat telegraphs readable at mobile camera distance and in grayscale.
- Decorative stalls, crates, fixtures and displays are not resource nodes or loot.
- Dimensions, pivots, collision, LOD, texture resolution, part budgets, streaming bounds and device budgets remain TBD pending Studio review.

## 3. Proposed asset register

| Proposed family ID | Model family | Target region | Role |
|---|---|---|---|
| RF027-GATE | Main gatehouse and perimeter gate kit | Main Gate / Perimeter Gate | Primary entry and exit silhouettes |
| RF027-MIDWAY | Modular stalls, canopy and queue-rail kit | Midway | Fairground identity and route framing |
| RF027-MIRROR | Mirror pavilion shell and panel kit | Mirror Pavilion | Distinct landmark silhouette |
| RF027-CAROUSEL | Static carousel platform and support kit | Carousel / Grandstand | Landmark dressing; no rotation |
| RF027-STANDS | Grandstand seating and rail kit | Carousel / Grandstand | Tiered silhouette and spectator-space identity |
| RF027-SERVICE | Utility cabinets, generator shell and cable-tray kit | Service Yard | Existing power objective presentation |
| RF027-TUNNEL | Maintenance tunnel door, pipe and service-hardware kit | Maintenance Tunnel | Existing maintenance-access objective presentation |
| RF027-FIRSTAID | First-aid pavilion shell and interior dressing | First Aid Pavilion | Existing medical landmark |
| RF027-PERIMETER | Fence, post, gate-leaf and boundary-transition kit | Perimeter Gate | Perimeter readability without blocking traversal |

All IDs are proposed asset-family labels, not Roblox asset IDs or registered runtime IDs.

## 4. Material and damage direction

- Painted steel, weathered timber, faded canvas, aged concrete, glass and restrained oxidized hardware.
- Use shared material palette and damage-state mapping; no new material family or color semantics.
- Damage states are visual only and do not imply destructibility, access, cover or hazard behavior.
- Keep attraction colors muted; critical interaction affordances remain separate and server-authored.

## 5. Gameplay and technical boundaries

- Static models do not own the six canonical objective interactions, extraction marker, resource-node markers, shelter zones, hazard zones or Bellman ability definitions.
- Leave all marker locations and objective approaches clear for the authored folders and server-side services.
- Do not add ride motion, moving gates, breakable props, crowd AI, loudspeaker gameplay, collectible prizes or resource caches.
- Collision and traversal must be reviewed separately from visible geometry.
- Every proposed asset requires a stable source file, provenance/license record, approved import, collision review, LOD/streaming review and map-version binding before production use.

## 6. Approval and production checklist

- [ ] Map owner confirms each proposed family belongs in the approved Rookery blockout.
- [ ] Technical art approves dimensions, pivots, part/triangle budgets, collision and LOD.
- [ ] All text/signage is approved fictional content or remains blank.
- [ ] No asset blocks objective approaches, extraction, spawn protection, or threat counterplay.
- [ ] Models are generated, reviewed, source-controlled, licensed and imported into Studio.
- [ ] Studio traversal and performance evidence is attached.

**Launch status:** This brief does not satisfy production asset delivery. Rookery Fairgrounds remains fail-closed and RuntimeReady=false.
