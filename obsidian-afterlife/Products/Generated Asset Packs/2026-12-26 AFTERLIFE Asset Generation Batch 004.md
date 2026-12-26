# AFTERLIFE — Generated Asset Specification Batch 004
**Date:** 2026-12-26  
**Status:** Design-only specifications. These are briefs, not built or validated assets.  
**Selection basis:** Additive continuation of the vault's Visual and Audio Top-Candidate Curation and Batch 003. Priority favors universal gameplay clarity, map identity, mobile readability, reuse, and fair presentation.

## Batch intent
Batch 003 established landmark, environment, atmosphere, interaction-affordance, and ambience foundations. This batch advances the next high-value layer: objective-state communication, actor silhouette discipline, route framing, result presentation, and localized interaction feedback. All concepts remain subject to the existing owner approval and design-only execution boundary.

## Asset register

| ID | Asset | Discipline | Priority | Specification |
|---|---|---|---|---|
| UI-OBJ-002 | Objective state shape atlas | UI / iconography | P0 | Five-state icon family and transition rules |
| CHAR-WD-001 | Warden silhouette readability kit | Character / visual language | P0 | Outline, negative-space, and pose rules |
| CHAR-SV-001 | Survivor silhouette identity kit | Character / visual language | P0 | Role-neutral clothing silhouette families |
| ENV-RT-001 | Route-framing architecture set | Environment | P0 | Reusable route readability modules |
| VFX-IM-001 | Localized impact punctuation set | VFX | P0 | Brief impact and recovery effect family |
| UI-RS-001 | Match result tableau layout | UI / presentation | P1 | Escape, defeat, and victory composition |
| UI-PC-001 | Map postcard and profile frame family | UI / cosmetic presentation | P1 | Original map-themed frame system |
| ANIM-LO-001 | Lobby emote staging animation briefs | Animation | P1 | Safe, readable, non-advantage pose set |
| AUD-OBJ-002 | Objective transition cue family | Audio | P0 | Start, progress, interruption, completion |
| AUD-SUR-001 | Surface-aware footstep palette | Audio | P1 | Material families and bounded variation |

## UI-OBJ-002 — Objective State Shape Atlas
**Purpose:** Make objective state understandable quickly and consistently across world prompts, HUD, and result summaries.

**State family:**
- Locked: closed, contained silhouette; no pulsing that resembles availability.
- Available: open, stable silhouette with one restrained availability accent.
- In progress: partially filled or segmented shape with a clear progress direction.
- Interrupted: broken/paused outline with a distinct pause/interruption mark.
- Completed: closed, resolved silhouette with a restrained confirmation mark.

**Composition rules:** Shape carries the primary meaning; color is supplementary. Each icon must survive grayscale, small mobile scale, localization-adjacent text, and common color-vision differences. Do not reuse these shapes for decorative props or unrelated menus.

**Motion rules:** Motion may reinforce a state change but may not be the sole signal. Avoid continuous pulsing, rapid flashing, or distracting idle loops. State transitions must follow authoritative objective state.

**Acceptance checks:** All five states distinguishable at 24 px and 32 px; readable without color; consistent in world prompt and HUD; no animation required to understand the current state.

## CHAR-WD-001 — Warden Silhouette Readability Kit
**Purpose:** Establish a distinctive threat outline without changing perceived reach, hitbox, or telegraph fairness.

**Design brief:** Define a consistent head/shoulder profile, torso mass, arm negative space, and movement posture. Use a restrained, original shape language that reads against both forest and storm backgrounds. The base silhouette must work before surface detail is added.

**Pose set:** Neutral idle; locomotion; wind-up; release; recovery; stagger/interrupt if applicable to the approved design. These are pose briefs only, not ability definitions.

**Rules:** Keep the wind-up pose visually distinct from neutral and recovery. Cosmetic variants may alter materials and small non-silhouette details only; they must not obscure limbs, change apparent range, or weaken team/threat recognition.

**Acceptance checks:** Recognizable in grayscale and thumbnail scale; readable in low brightness; no cosmetic variant changes perceived gameplay state or attack timing.

## CHAR-SV-001 — Survivor Silhouette Identity Kit
**Purpose:** Give survivors visual personality while preserving clear actor readability and team recognition.

**Design brief:** Create a small family of original clothing silhouettes using jacket length, hood/collar shape, pack profile, and restrained accessory placement. Keep the body outline and locomotion readable in both map environments.

**Rules:** No silhouette may resemble an objective, Warden tell, or interactable. Accessories remain close to the body and cannot extend apparent hitbox or conceal animation. Avoid excessive dangling parts and high-frequency material noise. Role/team readability remains universal.

**Acceptance checks:** Readable at distance and in motion; mobile-safe detail; no cosmetic advantage in concealment, recognition, or collision.

## ENV-RT-001 — Route-Framing Architecture Set
**Purpose:** Support intuitive navigation through environmental composition without turning every route into an artificial corridor.

**Components:** Broken-wall openings, angled beams, root arches, low fence gaps, light-window frames, floor-material transitions, and distant landmark sightline windows.

**Placement rules:** Frame routes through shape, value contrast, and environmental continuity. Do not use bright light alone as a route instruction. Maintain multiple viable navigation cues and preserve exploration. Never frame a decorative doorway as traversable when it is blocked.

**Variants:** Forgotten Valley concrete/metal set; Hollow Forest root/timber set; shared neutral prototype shapes.

**Acceptance checks:** Openings match actual collision and traversal; no route cue hides a threat; cues remain legible at low graphics and without color dependence.

## VFX-IM-001 — Localized Impact Punctuation Set
**Purpose:** Provide restrained visual confirmation for approved impact/interruption events without obscuring actors or telegraphs.

**Effect family:** Small contact flash, brief directional fragment, compact dust/water response by surface, and fast visual recovery. Exact event mapping must be defined by the approved gameplay design before implementation.

**Rules:** Effects remain local to the event, short-lived, low-overdraw, and non-screen-filling. No full-screen shake or blur by default. Never invent a hit, imply a successful hit when none occurred, conceal the Warden or survivor, or cover objective prompts. Reduced-effects mode preserves equivalent event information through other channels.

**Acceptance checks:** No sustained obscuration; readable with effects reduced; mobile particle budget documented; event timing follows authoritative game state.

## UI-RS-001 — Match Result Tableau Layout
**Purpose:** Present the match outcome and participant contribution in a legible, calm end-state composition.

**Layouts:** Escape outcome; survivor defeat; Warden victory. Each layout shares a stable hierarchy: outcome first, participant identities second, contribution details third, next-step navigation last.

**Rules:** Outcome must be explicit in text and iconography, not color alone. Avoid ranking language or reward promises not defined by the game. Keep player names and contribution data within safe areas. Do not use celebratory effects that obscure the result or pressure spending.

**Acceptance checks:** Outcome understood with audio muted; readable on narrow phones; localization expansion supported; no unapproved stats or rewards implied.

## UI-PC-001 — Map Postcard and Profile Frame Family
**Purpose:** Provide an original, optional presentation layer for profile and map identity.

**Directions:** Forgotten Valley floodline/industrial geometry; Hollow Forest canopy/research geometry; neutral survivor travel-journal frame. Use original illustrations, restrained material texture, and clear portrait-safe windows.

**Rules:** Cosmetic only. No map knowledge, objective state, threat information, or gameplay bonus is embedded in the frame. Keep avatar/portrait focal area unobstructed. No licensed or imitative artwork.

**Acceptance checks:** Small-size legibility; portrait crop safe; localization-independent decorative treatment; optional display does not hide essential UI.

## ANIM-LO-001 — Lobby Emote Staging Animation Briefs
**Purpose:** Define safe, expressive lobby/result poses that do not create gameplay advantages.

**Pose briefs:** Calm wave; gear check; shoulder stretch; map glance; seated rest; group-photo hold. Each animation should have a clear readable start, held pose, and return to neutral.

**Rules:** Lobby/result use only unless separately approved. No root displacement, camera manipulation, collision changes, hitbox changes, or gameplay-state implication. Keep loops short and low-motion; provide a static/low-motion presentation alternative.

**Acceptance checks:** Stable root position; no clipping with standard avatar bounds; clear return to neutral; no effect on match movement or camera.

## AUD-OBJ-002 — Objective Transition Cue Family
**Purpose:** Add a consistent, original sound language to objective state transitions while preserving the visual state atlas as the primary accessible channel.

**Cue briefs:** Available (soft, short confirmation); progress (optional low-density tick/texture, never continuous by default); interrupted (brief muted break); completed (two-part resolved cadence). Locked state remains quiet unless the approved design requires a cue.

**Rules:** Exact playback follows authoritative state transitions. No cue should imply progress or completion that did not occur. Loudness-match variants; avoid sharp transients; mono-safe; duck ambience briefly without masking voice, footsteps, or threat cues. Every critical meaning must also have a visual/text counterpart.

**Acceptance checks:** Distinct at comfortable volume; mono fold-down; no repeated-loop fatigue; no false-positive state cues; caption/event metadata available if classified as critical.

## AUD-SUR-001 — Surface-Aware Footstep Palette
**Purpose:** Give the environment tactile identity while keeping footsteps honest, bounded, and non-fatiguing.

**Material families:** Wet concrete, gravel, timber, leaf litter, mud, shallow water, and interior flooring. Each family uses a small loudness-matched variation pool.

**Rules:** Surface assignment follows actual contact material. Avoid false directional cues and exaggerated distance claims. Bound simultaneous emitters, apply consistent occlusion/attenuation, and preserve critical gameplay audio priority. Footstep audio must not be the sole carrier of essential threat information.

**Acceptance checks:** Mono-safe; no clipping; no immediate identical-sample repetition where practical; consistent loudness across materials; performance budget documented.

## Shared production gates
1. Reconcile each brief with the approved Art Direction Bible and current owner decisions before implementation.
2. Treat ranking as editorial prioritization, not evidence of retention lift or player preference.
3. Preserve readable actors, routes, objectives, hazards, and telegraphs across low brightness, grayscale, small screens, and reduced-effects settings.
4. Cosmetics and lobby presentation cannot alter hitboxes, conceal actors, change role recognition, reveal gameplay information, or affect competitive outcomes.
5. Audio and visual event cues must describe the same authoritative state; critical information requires non-audio support.
6. Document geometry, texture, overdraw, animation, emitter, and mix budgets before production.
7. Use original or rights-cleared source material only.
8. Do not mark anything built, tested, imported, approved, monetized, or live without evidence and the required owner gate.

## Status ledger
- New asset specifications authored in this batch: 10
- Finished production assets: 0
- Imported to Roblox: 0
- Tested/validated: 0
- Approved for implementation by this document: 0
- Monetized or published: 0

## Related vault sources
- [[Research/2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
