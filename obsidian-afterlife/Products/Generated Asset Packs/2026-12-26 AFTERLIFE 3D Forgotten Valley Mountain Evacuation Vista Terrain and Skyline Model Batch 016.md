# AFTERLIFE — 3D Forgotten Valley Mountain Evacuation Vista Terrain and Skyline Model Batch 016

**Date:** 26 December 2026  
**Status:** Vault-only model design specifications; proposed, not production-approved  
**Scope:** Modular distant terrain, ridgeline composition and nonfunctional skyline dressing for the established Forgotten Valley Mountain Evacuation Vista.  
**Execution boundary:** Written specifications only. No meshes, textures, Roblox instances, scripts, tests, imports or runtime changes created.

## 1. Selection rationale

The existing asset queue establishes the Mountain Evacuation Vista as a long-range identity landmark and final-escape visual destination. Earlier batches cover nearby emergency infrastructure, route repair, a midground lookout and generic map-edge silhouettes. This batch fills the remaining scenic layer: reusable terrain and skyline forms that give the existing vista depth and a recognizable destination silhouette.

This is scenic model dressing only. It does not define the escape mechanism, add a vehicle or aircraft, create a new route, set map dimensions, or establish when evacuation becomes available.

## 2. Shared composition rules

- Preserve the established cinematic survival-horror palette: storm charcoal, cold slate, muted earth, restrained moonlit edges and limited warm amber.
- Build readable depth layers: near ridge framing, middle-distance terrain, far ridgeline and destination silhouette.
- Primary forms must read at small-screen scale before geological detail is added.
- Avoid repetitive mountain peaks. Give each major ridge group a distinct broad contour.
- Scenic meshes remain separate from playable terrain, collision, navigation and map boundaries.
- No background cliff, ridge or ravine may imply a traversable shortcut or reachable area.
- Do not use emissive windows, beacons or bright accents to imply objective completion or escape eligibility.
- Any future destination-state presentation must follow approved authoritative match/objective state.
- Exact dimensions, coordinates, terrain heights, streaming regions, LOD distances and geometry budgets remain unassigned.

## 3. FV-016-A — Ridgeline and mountain silhouette family

### A01 — Primary evacuation ridge
**Role:** Dominant far-background silhouette anchoring the vista.
- One broad ridge mass with a distinctive asymmetrical crown and controlled shoulder descent.
- Preserve a simple outer contour suitable for a low-cost distant proxy.
- Use broad tonal geology, not dense rock noise.
- Do not imply a climbable path, summit route or playable plateau.

### A02 — Secondary overlapping ridge
**Role:** Create depth behind or beside the primary ridge.
- Lower and wider silhouette with a different peak rhythm from A01.
- Use overlap and value separation rather than bright outlines.
- Keep subordinate to the destination landmark.

### A03 — Broken rock shoulder
**Role:** Mid-distance transition between the playable map edge and distant mountain masses.
- Broad fractured rock planes and one or two large strata breaks.
- Separate scenic silhouette from any approved playable cliff collision.
- No loose-rock physics, falling debris or collapse behavior.

### A04 — Distant saddle and valley cut
**Role:** Establish negative space in the mountain composition.
- One wide saddle silhouette and softened valley cut behind it.
- Atmospheric composition only, not a route marker or confirmed escape path.
- Avoid tunnel-like or gate-shaped openings.

### A05 — Cliff-face value planes
**Role:** Add controlled large-scale variation to the far ridge.
- A small reusable set of broad face planes, ledges and shadow masses.
- Keep high-contrast cracks and ledges sparse.
- No detail may resemble ladders, stairs, doors or traversable shelves.

## 4. FV-016-B — Scenic terrain transition modules

### B01 — Distant slope apron
- Broad sloped terrain mass blending the skyline into the existing valley horizon.
- Large value groups and sparse erosion channels.
- Must not change the authored playable map boundary.

### B02 — Rock outcrop cluster
- One dominant rock mass with a small number of supporting forms.
- Provide a few contour variants rather than many tiny stones.
- Scenic placement only unless separately approved as playable terrain.

### B03 — Erosion scar and sediment fan
- Broad erosion channel, sediment fan and softened edge transitions.
- Static and distant; no landslide, unstable-ground, water-flow or movement behavior.

### B04 — Sparse ridge vegetation silhouette
- Small groups of simplified scrub and wind-shaped tree silhouettes.
- Use the established organic material family and low-detail silhouette rules.
- Do not repeat the Hollow Forest understory set at high density.

### B05 — Atmospheric rock spire
- Single distinctive secondary landmark with clean negative-space separation from the ridge.
- Natural and non-architectural; not a climbable tower, objective marker or route beacon.

## 5. FV-016-C — Distant evacuation destination silhouette family

### C01 — Neutral staging structure silhouette
- Compact low-profile structure with a strong roofline and simple support massing.
- Keep doors, windows and equipment abstract at distance.
- No vehicle bay, runway, helipad, dock, launch platform or other extraction mechanism is established.

### C02 — Destination platform massing proxy
- Simple raised or ground-level massing option, pending map-layout selection.
- No functional stairs, ramps, rails or interaction plinth are defined.
- Must not imply the destination is reachable or active before approved state permits it.

### C03 — Static beacon housing shell
- Small enclosed housing with a broad lens silhouette.
- Static, non-emissive by default.
- Any later active/inactive light state must follow approved authoritative state and preserve a low-effects equivalent.
- No signal range, extraction trigger or eligibility is implied.

### C04 — Destination perimeter silhouette
- Sparse fence or retaining-wall fragments with a distinct but low-contrast contour.
- Do not create a complete enclosing barrier or suggest a locked gate.
- Keep secondary to the structure's roofline.

### C05 — Distant access-road trace
- Broad, low-contrast road ribbon or cut through distant terrain.
- Background composition only; do not connect it to the playable road network or imply a new traversable route.

## 6. FV-016-D — Weather and skyline transition dressing

### D01 — Storm-cloud silhouette layers
- A small set of broad cloud-bank silhouettes with varied height and overlap.
- Avoid thin, high-frequency cloud detail.
- Background dressing only; cloud geometry does not define hazard state.

### D02 — Distant rain veil
- Restrained, low-density vertical value layer behind actors and route geometry.
- No full-screen overlay, camera blur or heavy particle curtain.
- Reduced-effects presentation retains depth through static value separation.

### D03 — Moonbreak / horizon opening
- Broad soft-edged sky opening with a non-emissive value treatment.
- Must not function as a directional arrow or safe-route cue.
- Keep actor silhouettes readable against the full sky range.

### D04 — Storm residue on scenic rock
- Broad water-darkened planes, restrained sediment streaks and sparse pale mineral deposits.
- Avoid tiny high-contrast marks that shimmer at distance.
- No active flood boundary or hazard state is implied.

## 7. Material and distance treatment

| Family | Material language | Distance treatment | Essential read |
|---|---|---|---|
| Ridgelines | Stone and scenic rock | Broad silhouette/value planes | Distinct ridge contour |
| Terrain transitions | Stone, earth, organic accents | Reduced surface detail | Separate from playable boundary |
| Destination silhouette | Concrete, metal, glass accents | Roofline and massing first | No implied extraction mechanism |
| Weather/skyline | Atmospheric value layers | Static low-density forms | Actors and routes remain readable |

## 8. Assembly conventions

- Proposed family IDs: FV016_A01 through FV016_D04.
- Keep primary ridge, secondary ridge, terrain transition and destination proxy independently replaceable.
- Use a small number of large scenic forms rather than dense scatter.
- Provide a simplified distant proxy preserving the primary ridge and destination silhouette.
- Mark scenic assemblies as background/scenic in any future catalog handoff.
- Do not assign gameplay marker IDs, objective IDs, interaction attachments or collision volumes.

## 9. Acceptance review

- [ ] Primary ridge is recognizable from the intended vista approach.
- [ ] Secondary terrain adds depth without creating a false route or playable shelf.
- [ ] Destination silhouette is readable without implying a specific extraction mechanism.
- [ ] Scenic road trace does not appear connected to the playable route network unless explicitly approved.
- [ ] No beacon or bright opening is mistaken for an objective or eligibility signal.
- [ ] Player and Warden silhouettes remain distinct against ridge and sky values.
- [ ] Grayscale, low-brightness and mobile/low-graphics presentation preserve the composition.
- [ ] Distant LOD preserves ridge contour and destination massing.
- [ ] Scenic geometry remains separate from playable terrain and collision.
- [ ] No unapproved hazard, weather, traversal or objective behavior is implied.

## 10. Deferred decisions

- Exact vista location, camera/approach views and map coordinates.
- Final ridge profile, destination architecture and terrain scale.
- Destination structure identity and fictional naming.
- Extraction mechanism and transport choice.
- Playable terrain boundaries, collision, navigation and visibility rules.
- Dynamic weather, clouds, rain, lighting and audio behavior.
- Geometry, texture, streaming, LOD and device budgets.

## 11. Status

- [x] Primary and secondary ridgeline families specified.
- [x] Scenic terrain transition modules specified.
- [x] Neutral distant destination silhouette specified without choosing extraction fiction.
- [x] Weather/skyline dressing specified as nonfunctional background art.
- [ ] Owner approval and vista composition review.
- [ ] Map-boundary, camera and streaming contracts approved.
- [ ] Technical-art scale, geometry and LOD budgets approved.
- [ ] Production asset creation explicitly authorized.
- [ ] Mobile/accessibility/performance validation completed.

**This batch contains written model design specifications, not generated mesh or production asset files.**
