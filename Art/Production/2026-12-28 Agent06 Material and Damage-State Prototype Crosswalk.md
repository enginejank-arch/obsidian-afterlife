# Agent 06 — Material and Damage-State Prototype Crosswalk

**Date:** 2026-12-28  
**Status:** Visual development proposal. OD-062 remains the material authority; this crosswalk does not approve new RGB, PBR or damage values.

## 1. Governing rule

The canonical [[Art/Ruined Season Material Palette and Damage-State Mapping]] defines material families and damage-state semantics. Agent 06's Studio prototypes use simple Roblox Part materials and temporary RGB values for silhouette/value studies only. Those values are not production palette tokens, PBR textures, roughness/metalness targets or final lighting decisions.

## 2. Five-map material direction

| Map | Primary families | Secondary/weathering | Damage-state emphasis |
|---|---|---|---|
| Hollow Forest | Damp timber, wet soil, dark stone, aged concrete, oxidized steel | Moss, water staining, restrained lichen, corroded fasteners | Research structure: intact → damp/worn → breached/failed; forest edge: intact → weathered → fallen |
| Rookery Fairgrounds | Faded timber, stained canvas, dull brass, cloudy mirror glass, corroded steel | Dust, rain streaks, torn fabric, flaked paint, mirror silver loss | Attraction dressing: intact → weathered → broken/unsafe; no bright arcade or neon carnival wash |
| Ashglass Foundry | Refractory brick, soot-dark steel, heat-stained concrete, heavy cast metal | Ash deposits, slag, oxidation, localized heat discoloration | Furnace/casting: intact → heat-stained → cracked/failed; do not use emissive surfaces to imply damage timing |
| Forgotten Valley | Flood-stained concrete, wet stone, oxidized municipal steel, painted civic surfaces | Algae/waterline staining, sediment, rust, mineral deposits | Infrastructure: intact → water-stained → stressed → breached/failed; floodgate damage visuals never define live flood bounds |
| Cinderline Ridge | Charred timber, ash-grey rock, galvanized steel, weathered ranger timber | Soot, scorched vegetation, heat discoloration, restrained safety-orange paint | Fire exposure: intact → smoke/soot → charred → structural failure; burn gradient follows exposure and wind direction |

## 3. Threat presentation material separation

- **Warden:** low-value charcoal, damp organic surfaces and restrained cool edge separation. Avoid permanent glow and foliage camouflage.
- **Bellman:** faded burgundy/near-black coat mass, aged brass side-prop and weathered fairground materials. Avoid clown/ringmaster shorthand.
- **Breaker:** soot-dark steel, heavy cast-metal value blocks and small localized warm accents. Avoid a glowing furnace body.
- **Tempest:** storm slate, rain-grey and waterline teal. Environmental layers only; no creature skin, eyes or body material.
- **Wildfire:** ash, smoke charcoal and restrained ember/amber. Environmental front and smoke only; no flame creature.

## 4. Damage-state grammar

Use one shared semantic progression for environmental assets where the source brief supports it:

1. **Intact** — original material and structural profile.
2. **Worn** — age, exposure, dust, moisture or routine service wear.
3. **Damaged** — localized breakage, deformation, soot, waterline, cracks or missing pieces.
4. **Failed** — collapsed, breached or nonfunctional visual state.

Not every prop uses every state. A state name does not imply gameplay effect. If a state changes objective progress, collision, cover, route access, hazard bounds, damage, telegraph timing or counterplay, Agent 05/03 must define and approve that contract before art implementation.

## 5. Technical implementation guidance

- Use material families from OD-062 as the semantic source; choose Roblox Enum.Material and texture treatment only after import/performance review.
- Keep material IDs, texture IDs, color tokens and damage-state IDs separate.
- Use trim/decals sparingly; avoid high-frequency noise that destroys silhouette or mobile readability.
- Keep wetness, soot, ash, rust and burn gradients directional and localized.
- Use value separation before color separation; verify in grayscale and low brightness.
- Do not use material/emissive changes as the sole warning telegraph.
- Preserve reduced-effects fallbacks and low-end mobile budgets.
- Do not infer a collision change from a broken visual mesh; collision remains gameplay-authoritative.

## 6. Prototype-to-production gate

The current landmark and Threat prototype scripts are intentionally blocky and use placeholder colors/materials. Production promotion requires:
- owner approval of the model ID and art brief;
- approved material/damage-state mapping;
- per-asset provenance and rights evidence;
- optimized mesh/texture/material package and LOD/collision split;
- Studio visual review across all five maps and target devices;
- gameplay/readability review by Agents 03 and 05;
- audio/caption cue alignment with Agent 07;
- QA evidence under Agent 08's release authority.

No current prototype is a finished material asset or approved damage-state implementation.
