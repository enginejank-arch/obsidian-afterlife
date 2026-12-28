# Agent 06 — Five-Map Threat Presentation Prototype Specification

**Date:** 2026-12-28  
**Status:** Static visual studies / prototype-only; not owner-approved final concepts  
**Source authority:** Five canonical Threat Art Bibles and OD-061 Art Direction Bible  
**Implementation:** studio/BuildFiveThreatPresentationPrototype.lua

## 1. Purpose and source reconciliation

The five Threat Art Bibles were reviewed before authoring these visual studies. They establish three embodied Monster hunters and two environmental Disaster Controllers. This prototype translates only their silhouette and environmental identity requirements into static, non-interactive greybox presentation. It does not author mechanics, ability timing, hitboxes, hazard boundaries, controller UI or final anatomy.

The studies are intentionally simple and disposable. All geometry is anchored, non-collidable, non-touchable, non-queryable, and tagged PrototypeOnly. No Humanoid, scripts, prompts, sounds, particles, dynamic lights or runtime dependencies are created.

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
