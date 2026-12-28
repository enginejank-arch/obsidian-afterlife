# RUIN SEASON — Threat Presentation Registry and Art Bible

**Status:** Production direction approved; asset packages incomplete. This record separates authored direction, Studio-generated candidates, reviewed assets and runtime integration evidence.

## Shared direction

Threats belong to grounded survival horror. Silhouette, anticipation, active impact and recovery must read against map dressing at close, middle and far distance, on mobile framing and in grayscale. VFX, smoke, lighting and audio must preserve targets, navigation and counterplay readability. No franchise-specific designs or externally sourced protected assets are allowed.

Embodied hunters need an original rigged base, distinct silhouette, idle, locomotion, turns, anticipation, active attack, recovery, hit and applicable stun/interrupt, traversal/interaction and victory/defeat. Ability VFX, audio mapping and readable hit/recovery envelopes are required. Candidate provenance and usage rights stay attached to each asset. A generated model, published clip or polished art bible is not production evidence until reviewed and integrated.

## Threat identities and current package state

| Threat | Map / mode | Silhouette direction | Current authored assets | Remaining gate |
|---|---|---|---|---|
| Warden | Hollow Forest / embodied hunter | Narrow field pursuer with low hood, visible hands, weather-dark cloth and restrained moss/bark values | AvatarGen R15+ candidate `Warden Field Pursuer R02`; seven original hood/mantle/cloak parts. Team Create v15, `ServerStorage.RuinSeasonArtCandidates`; no numeric asset ID. Two generated anticipation clips were published and rejected after face/hand occlusion and excessive duration. | Replace generic body with authored threat model; review silhouettes at multiple distance/contrast/device scales; author full animation and audio/VFX set; wire approved rig/IDs to runtime. |
| Bellman | Rookery Fairgrounds / embodied hunter | Lean attendant, prominent downward-flared bell crown, dark enamel and worn brass, visible hands | AvatarGen R15+ candidate R01 with five primitive crown parts (Team Create v12), plus original single-piece generated bell mesh on R02 (Team Create v13, published asset ID `119374205620752`). Close and field Edit captures show a clear bell flare; generated band/rim colors need review. | Verify grayscale/mobile, attachment motion, collision and contrast against ride hardware/human scale; author body proportions, full clips and cues; integrate only after review. |
| Breaker | Ashglass Foundry / embodied hunter | Heavy industrial body, broad planted stance, visible committed weight transfer and recovery | No production model or animation package recorded. | Author rig and heavy locomotion/attack set; frame active impact and recovery separately; map foundry material audio and hazard VFX. |
| Tempest | Forgotten Valley / human environmental controller | Human control surface; no physical monster substitute | No complete controller presentation package recorded. | Forecast, activation, impact, escalation, recovery, safe-route and counterplay cues with flood/storm visualization and matching audio/captions. |
| Wildfire | Cinderline Ridge / human environmental controller | Human control surface; fire/smoke communicate danger without hiding routes, targets or threat | No complete controller presentation package recorded. | Forecast, activation, impact, escalation, recovery, safe-route and counterplay cues; preserve navigation visibility and provide audio/caption equivalents. |

## Provenance and lifecycle

The two Studio AvatarGen jobs and their exact prompts, paths, revisions and review limitations are recorded in source `Art/Threats/Warden/animations.json` and `Art/Threats/Bellman/animations.json`. Initial silhouette dressing used original primitive shapes. Bellman's R02 crown is an original Studio mesh-generation candidate; the published asset ID and exact MeshId/TextureId are in the source registry. It is not approved or runtime-integrated. The original dressing authoring pass is source `studio/BuildThreatSilhouetteCandidates.lua`. Both characters remain candidate-only (`RuntimeReady=false`, `ProductionReady=false`). The generated Warden clips have published Roblox IDs but were rejected and must remain out of runtime selection.

Promotion requires an approved stable asset identity, a reviewed rig, full required clips, readable gameplay framing, audio/VFX mapping, runtime integration and documented test evidence. Maintain rejected and generated provenance instead of silently replacing history.

See [[Games/Project 001 - Ruined Season/Production/Animation/README - Animation Production Index]] for clip lifecycle and [[Games/Project 001 - Ruined Season/Design/Agent4 Client Experience Crosswalk]] for current client QA evidence.
