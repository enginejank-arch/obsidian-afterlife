# Ruined Season — 3D Ashglass Foundry Environment Model Batch 028

**Date:** 28 December 2026  
**Status:** Written model specification for owner/map review; not production-approved.  
**Source authority:** Ashglass Foundry V1 map specification, approved eight-region route graph, Ruined Season Art Direction Bible, shared material/damage-state standards.  
**Execution boundary:** Written specification only. No meshes, textures, Roblox instances, scripts, imports, tests or published assets created.

## 1. Purpose

Define the missing map-specific industrial environment model families for Ashglass Foundry. The kit supports Receiving Yard, Furnace Hall, Casting Floor, Pump/Cooling Plant, Maintenance Tunnel, Control Loft, Shipping Bay and Break-Room Shelter. It preserves the existing objective sequence and route graph without adding new systems or regions.

## 2. Shared authoring constraints

- Preserve the approved route graph and the existing Breaker counterplay spaces. No conveyor, pipe, machine, rail or debris placement may silently close a required route.
- Separate visual machinery from collision, navigation, objective markers, hazard volumes, resource nodes and shelter-zone markers.
- Furnace glow, molten-metal color, steam, sparks and pressure effects are visual dressing only unless bound to approved hazard definitions.
- No machinery animation, moving press, rotating blade, crushing action, destructible cover or lethal industrial hazard is implied by a static model.
- Control panels remain blank or use approved fictional markings; no invented readable instructions or functional UI.
- Keep Survivor and Breaker silhouettes, telegraphs, objective approaches and safe-route choices legible on mobile and in grayscale.
- Dimensions, clearance, pivots, collision, LOD, texture resolution, part budgets, streaming bounds and device budgets remain TBD pending Studio review.

## 3. Proposed asset register

| Proposed family ID | Model family | Target region | Role |
|---|---|---|---|
| AF028-RECEIVING | Receiving dock, pallet and loading-door kit | Receiving Yard | Industrial arrival silhouette |
| AF028-FURNACE | Furnace shell, stack and duct kit | Furnace Hall | Main foundry landmark |
| AF028-CASTING | Static casting-line machine and mold-bed kit | Casting Floor | Production-floor identity |
| AF028-PUMP | Cooling pumps, tanks, valves and pipe-run kit | Pump/Cooling Plant | Existing utility objective context |
| AF028-TUNNEL | Maintenance tunnel doors, cable trays and service hardware | Maintenance Tunnel | Route framing |
| AF028-LOFT | Control loft, stair/ramp shell and blank console kit | Control Loft | Existing control-station objective context |
| AF028-SHIPPING | Shipping-bay gate, rails, crates and dock hardware | Shipping Bay | Existing route-clearance/gate objective context |
| AF028-BREAKROOM | Break-room shell, fixed furniture and safety-board kit | Break-Room Shelter | Existing shelter landmark |
| AF028-SAFETY | Static safety signage, guardrail and floor-marking kit | Shared | Industrial readability |

All IDs are proposed asset-family labels, not Roblox asset IDs or registered runtime IDs.

## 4. Material and damage direction

- Soot-darkened steel, heat-worn metal, stained concrete, glass, ceramic insulation, aged paint and restrained warning markings.
- Reuse shared material palette and damage-state mapping; do not create new gameplay color semantics.
- Heat discoloration and ash are visual only; do not imply temperature damage, gas, smoke damage or electrical hazards without approved services.
- Avoid high-frequency emissive noise that obscures Breaker telegraphs or objective markers.

## 5. Gameplay and technical boundaries

- Models do not implement furnace stabilization, shipping-gate release, route clearing, safety-light restoration, resource gathering, shelter placement or Breaker abilities.
- Objective interaction markers and resource/shelter placeholders remain in their authoritative folders and must not be embedded in decorative models.
- No model may create a one-way drop, collision trap, uncounterable choke, or inaccessible upper platform.
- Collision must be authored and reviewed independently from decorative mesh surfaces.
- Every proposed asset requires stable source files, provenance/license record, approved import, collision review, LOD/streaming review and map-version binding before production use.

## 6. Approval and production checklist

- [ ] Map owner confirms each proposed family belongs in the approved Ashglass blockout.
- [ ] Technical art approves dimensions, pivots, part/triangle budgets, collision and LOD.
- [ ] Breaker counterplay and Survivor route options are preserved.
- [ ] All objective interaction approaches remain accessible and readable.
- [ ] Models are generated, reviewed, source-controlled, licensed and imported into Studio.
- [ ] Studio traversal, collision and performance evidence is attached.

**Launch status:** This brief does not satisfy production asset delivery. Ashglass Foundry remains fail-closed and RuntimeReady=false.
