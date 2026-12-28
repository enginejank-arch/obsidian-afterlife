# Agent 06 — Five-Map Threat Presentation Prototype Specification

**Date:** 2026-12-28  
**Status:** Static visual studies / prototype-only; not owner-approved final concepts  
**Source authority:** Five canonical Threat Art Bibles and OD-061 Art Direction Bible  
**Implementation:** studio/BuildFiveThreatPresentationPrototype.lua

## 1. Purpose and source reconciliation

The five Threat Art Bibles were reviewed before authoring these visual studies. They establish three embodied Monster hunters and two environmental Disaster Controllers. This prototype translates only their silhouette and environmental identity requirements into static, non-interactive greybox presentation. It does not author mechanics, ability timing, hitboxes, hazard boundaries, controller UI or final anatomy.

The studies are intentionally simple and disposable: 42 static Parts across five map-specific assemblies (8 Warden, 10 Bellman, 10 Breaker, 7 Tempest and 7 Wildfire). All geometry is anchored, non-collidable, non-touchable, non-queryable and tagged PrototypeOnly. No Humanoid, scripts, prompts, sounds, particles, dynamic lights or runtime dependencies are created.

## 2. Embodied hunter studies

### Warden — Hollow Forest

Source requirements: tall/narrow upper silhouette, compact center of mass, long deliberate reach, clear head/neck and shoulder-to-arm separation, hands readable; no generic antlered-spirit shorthand, foliage-like appendages, permanent glow or camouflage.

Prototype choices: narrow torso, compact head, asymmetric shoulders, long forearms and grounded legs. No antlers, branch crown, luminous eyes or exact face concept is fixed.

### Bellman — Rookery Fairgrounds

Source requirements: narrow upright silhouette, distinctive upper-body/prop profile, visible hands, one signature shape, separation from ride poles, canvas and mirror structures; avoid clown/ringmaster shorthand, ruffles and busy patterns.

Prototype choices: upright coat mass, restrained collar, visible limbs and a single side-mounted tolling-prop proxy. This does not approve a final bell design, costume, face or lure model.

### Breaker — Ashglass Foundry

Source requirements: broad, top-heavy mass, stable lower-body base, visible head, clear attack-leading hands/forearms, braced/loaded/recovery poses; not a walking furnace or machine hazard.

Prototype choices: broad torso/shoulders, visible head, heavy arms and planted legs. A small warm chest accent is a value-study element only, not an emissive furnace core or vulnerability cue.

## 3. Environmental controller studies

### Tempest — Forgotten Valley

Source requirements: no creature body or humanoid avatar. Identity comes from pressure front, wind direction, rising water, electrical interruption and structural stress.

Prototype choices: layered cloud masses, directional wind bands and restrained rain curtains. No tornado, face, lightning creature, damage volume, safe-zone indicator or live flood boundary.

### Wildfire — Cinderline Ridge

Source requirements: no fire creature or humanoid avatar. Identity comes from fuel, wind shifts, ember transport, localized ignition, smoke movement and firebreaks.

Prototype choices: low directional front, sparse flame masses, layered smoke and a wind vector band. These are static abstract study shapes, not active fireline boundaries, safe areas or gameplay hazard geometry.

## 4. Fairness and production constraints

- A silhouette study never defines a hitbox, reach, movement speed, attack timing, vulnerability, detection or counterplay.
- Tempest/Wildfire remain environmental Controllers; no avatar is created.
- No effect may be interpreted as an active hazard without authoritative runtime state.
- Any final ability tell must match Agent 05's approved gameplay state and Agent 07's semantic cue catalog.
- All five identities must remain readable in grayscale, low brightness, mobile framing and reduced-effects settings.
- Final anatomy, costume, materials, palette values, scale, rig and animation remain owner/concept-review gates.

## 5. Acceptance and verification

- [ ] Five expected map IDs present exactly once.
- [ ] Each configured presentation region exists in GreyboxRegions.
- [ ] Every BasePart is PrototypeOnly and has collision/touch/query disabled.
- [ ] No Humanoid, scripts, prompts, sounds or runtime dependencies.
- [ ] Warden, Bellman and Breaker read as three distinct physical silhouettes.
- [ ] Tempest and Wildfire read as environmental systems, not creatures.
- [ ] Studies do not obscure routes, gameplay markers, objectives or telegraphs.
- [ ] Owner concept review and provenance recorded before production conversion.
- [ ] Studio execution and device review completed before any verification claim.

**Current verification:** source authored and statically reviewed; no Roblox Studio execution or visual playtest performed.

## Greybox anchor reconciliation — 28 December 2026

Agent 06 checked the exact region IDs against Agent 03's current studio/BuildFiveMapGreyboxes.lua. All configured region IDs exist in the generator. The generator creates each RegionVolume at the authored region center plus 22 studs vertically, with a volume size of 82 × 48 × 72 studs; both Agent 06 builders subtract the same 22-stud offset to recover the authored region center. This is a source-level hierarchy/placement check only, not Studio visual verification.

| Map | Landmark prototype region IDs |
|---|---|
| Hollow Forest | HF_FOREST_EDGE; HF_FACILITY_EXTERIOR; HF_UNDERGROUND_FACILITY |
| Rookery Fairgrounds | RF_MAIN_GATE; RF_MIRROR_PAVILION; RF_CAROUSEL_GRANDSTAND |
| Ashglass Foundry | AF_FURNACE_HALL; AF_CASTING_FLOOR; AF_PUMP_COOLING_PLANT |
| Forgotten Valley | FV_CIVIC_EMERGENCY_DISTRICT; FV_FLOOD_CORRIDOR; FV_UTILITY_DISTRICT; FV_MOUNTAIN_EVAC_ROUTE |
| Cinderline Ridge | CR_RANGER_STATION; CR_WATER_TANK_CREEK; CR_LOOKOUT; CR_NORTH_FIREBREAK |

The Threat presentation anchors are HF_DEEP_WOODLAND, RF_MIDWAY, AF_FURNACE_HALL, FV_FLOOD_CORRIDOR and CR_RIDGE_ROAD, respectively. All five are present in the same generator source.

## Threat Art Bible reconciliation

The prototype silhouettes are constrained by the five canonical Threat Art Bibles:

- **Warden:** tall/narrow upper silhouette, compact center, long deliberate reach, clear head/neck and shoulder/arm separation. Trace-read is an attention pose, not a wallhack. Pounce requires visible load, facing/launch direction and recovery; traps require a discoverable ground tell. Avoid foliage camouflage, permanent glowing eyes and antler/branch shorthand.
- **Bellman:** narrow upright silhouette with a distinct signature tolling prop. Keep head, attack arm and direction readable against ride frames, canvas and mirror panels. Lures must be fair and learnable; never fake objective UI or make decorative bells resemble active sources. Showtime has a visible committed stance/lane and recovery.
- **Breaker:** broad top-heavy mass, planted lower body, visible head/forearms and clear braced/loaded/recovery poses. Grounding Blow and Ripper Charge need gameplay-owned bounded lane/impact cues; Forge Lock needs a visible registered mechanism; Tempered Hide is a defensive/reduced-mobility state, not a glowing armor or hidden-invulnerability effect.
- **Tempest:** environmental storm system only. Its phase grammar is forecast → warning → active → recovery, using cloud/front, wind, water, electrical and structural cues. Water appearance must match actual passability; blackout must preserve navigation; no creature body or permanent tornado.
- **Wildfire:** environmental fire system only. Its grammar is perimeter, wind, fuel, localized ignition, smoke and firebreak. Char is material history, not active danger; smoke must preserve route/objective readability; at least one viable evacuation route remains open. No fire creature.

The current Studio studies are static silhouette/field blockouts. They do not implement the complete ability phase sequences, hazard boundaries, warning windows, collision or counterplay described in the bibles.

### Warden ability scope discrepancy

Agent 07's draft AudioAbilityCueMap includes HF_SHADOW_STEP (Entry/Exit), but the current Warden Art Bible ability grammar does not list ShadowStep. The static Warden silhouette study does not implement concealment/reappearance effects. Treat ShadowStep as an unconfirmed extension until Agent 05 and the owner confirm ability scope, audience and visibility semantics.
