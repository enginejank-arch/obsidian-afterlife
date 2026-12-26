# AFTERLIFE — Generated Asset Specification Batch 007
**Date:** 2026-12-26  
**Status:** Design-only asset specifications; no finished asset, implementation, import, test, or release is claimed.  
**Selection basis:** Additive continuation of the vault's curated visual/audio priorities and Batches 003–006. Focus: clear player feedback, strong map identity, cohesive visual materials, and audio accessibility.

## Batch intent
This batch develops presentation systems that connect environmental art, player feedback, and match readability. It deliberately avoids inventing new gameplay mechanics. All event mappings and functional semantics must come from approved game design before any implementation.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-MAT-001 | AFTERLIFE shared material palette | Environment art | P0 | Cross-map material specification |
| ENV-PR-001 | Reusable traversal-edge prop kit | Environment props | P1 | Edge-safe modular prop family |
| ENV-FV-006 | Forgotten Valley landmark detail pass | Environment | P1 | Floodgate/bridge/water-tower detail set |
| ENV-HF-006 | Hollow Forest outpost detail pass | Environment | P1 | Research station detail set |
| UI-CAP-001 | Critical event caption presentation | UI / accessibility | P0 | Caption hierarchy and timing rules |
| UI-STATE-001 | Shared world/HUD state consistency kit | UI | P0 | Cross-surface state contract |
| VFX-TR-001 | Telegraph visibility support accents | VFX | P0 | Non-obscuring telegraph support |
| ANIM-RES-001 | Animation recovery and neutral-pose set | Animation | P1 | Clear return-to-neutral briefs |
| AUD-CAP-001 | Audio event caption metadata schema | Audio / accessibility | P0 | Event-to-caption mapping specification |
| AUD-AMB-001 | Map ambience variation and silence pool | Audio | P2 | Controlled ambience variation brief |

## ENV-MAT-001 — AFTERLIFE Shared Material Palette
**Purpose:** Make the world feel cohesive across maps while keeping important actors and gameplay objects visually distinct.

**Material families:** Damp concrete; oxidized metal; weathered timber; wet stone; dark soil; leaf litter; faded painted surfaces; aged paper; restrained glass; and cloth.

**Parameter guidance:** Define a small shared set of value, roughness, and surface-detail ranges. Map identity comes from material combinations and context, not an explosion of unique shaders. Keep background materials lower in contrast and detail than actors and critical interactables.

**Rules:** No material may make an actor, objective, hazard, or route cue disappear. Avoid high-frequency noise and excessive reflectivity. Maintain grayscale separation and mobile-friendly material count.

**Acceptance checks:** Cross-map cohesion; grayscale actor separation; low-graphics readability; documented shared material budget.

## ENV-PR-001 — Reusable Traversal-Edge Prop Kit
**Purpose:** Give route boundaries a consistent visual language without confusing decoration with collision.

**Components:** Low retaining walls, broken curb segments, root clusters, drainage lips, small posts, edge stones, and nonfunctional barrier fragments.

**Rules:** Visible geometry must agree with actual traversal/collision. Never create a decorative opening that appears passable when blocked, or a solid-looking surface that can be traversed unexpectedly. Keep props outside camera and movement clearance.

**Acceptance checks:** Visual/collision agreement; no false paths; no snagging silhouettes; low instance and material counts.

## ENV-FV-006 — Forgotten Valley Landmark Detail Pass
**Purpose:** Add recognizable close- and mid-range details to established Valley landmarks without changing their navigation silhouette.

**Components:** Floodgate gauge housing (decorative unless approved); bridge expansion joints; water-tower banding; weathered service panels; silt accumulation; and restrained industrial numbering.

**Rules:** Numbers and markings are atmospheric, not functional instructions. No decorative gauge may communicate live water level or hazard timing. Keep high-contrast detail away from objective and hazard UI color language.

**Acceptance checks:** Landmark silhouette unchanged; no false state indicator; detail density reduces with distance; shared material reuse.

## ENV-HF-006 — Hollow Forest Outpost Detail Pass
**Purpose:** Make the research outpost feel used and coherent at close range.

**Components:** Weathered cable brackets, sealed instrument cases, abstract specimen labels, timber joinery, rain channels, and antenna support hardware.

**Rules:** Equipment remains non-interactive unless registered by approved design. No blinking lights, readable data, or highlighted cases that imply a collectible or objective. Keep detail away from actor silhouette edges.

**Acceptance checks:** Clear research identity; no false interactables; low unique-texture count; readable at reduced graphics quality.

## UI-CAP-001 — Critical Event Caption Presentation
**Purpose:** Give essential sound-event information an equivalent visual/text channel.

**Caption classes:** Threat telegraph; critical hazard warning; objective state transition; and other events explicitly classified as gameplay-critical by approved design.

**Presentation:** Short, consistent captions with a stable screen region, speaker/event label only where useful, and optional non-color shape cue. Captions should describe the event, not claim exact distance or direction unless the game system truly provides calibrated data.

**Rules:** Captions are synchronized to the authoritative event and must not appear for ambience or decorative sounds by default. Avoid excessive simultaneous caption stacking; define priority and interruption rules. Respect text scaling, localization, safe areas, and user settings.

**Acceptance checks:** Meaning retained with audio muted; timing matches event; no unsupported directional claims; readable on small screens; localization expansion tested before implementation.

## UI-STATE-001 — Shared World/HUD State Consistency Kit
**Purpose:** Prevent world prompts, HUD indicators, and captions from disagreeing about the same event.

**Contract fields:** Stable event/state identifier; authoritative state; display label key; icon key; optional caption key; start/update/end conditions; and accessibility fallback.

**Rules:** UI surfaces consume the same approved state source. Decorative VFX/audio cannot independently infer or invent state. Define behavior for delayed, interrupted, unavailable, and completed states. Never show success before authoritative confirmation.

**Acceptance checks:** One source of truth per state; no contradictory prompt/icon/caption; interruption and latency cases specified; no client-only false completion.

## VFX-TR-001 — Telegraph Visibility Support Accents
**Purpose:** Reinforce already-approved gameplay telegraphs without changing their timing or meaning.

**Treatment:** Restrained local outline/value separation, small directional accent only when direction is explicitly defined by the source event, and a clean recovery state.

**Rules:** This is support for an existing telegraph, not a new warning mechanic. Must not imply a larger hit area, different direction, or different timing. Avoid flashes, full-screen overlays, camera shake, and effects that obscure the actor. Reduced-effects mode keeps the same telegraph information through stable shape/value/UI cues.

**Acceptance checks:** No timing or hitbox implication change; visible at low brightness; no flashing; reduced-effects parity; no actor occlusion.

## ANIM-RES-001 — Animation Recovery and Neutral-Pose Set
**Purpose:** Ensure important animations return cleanly to neutral and do not leave actors visually stuck in a prior state.

**Briefs:** Post-interaction hand release; post-impact recovery; interrupted-action recovery; locomotion-to-idle settle; and emote-to-neutral return.

**Rules:** Recovery follows the authoritative animation/game state. Do not invent stun duration, movement lock, or gameplay timing. Keep root position and collision consistent with approved movement. Avoid abrupt pose snapping where a short blend is appropriate.

**Acceptance checks:** No stuck poses; state transitions visually clear; no apparent timing mismatch; rig compatibility and blend budget documented.

## AUD-CAP-001 — Audio Event Caption Metadata Schema
**Purpose:** Make critical sound events consistently captionable and auditable.

**Proposed metadata fields:** Event key; caption localization key; criticality class; event start/end; optional source category; optional calibrated direction/distance fields; and fallback visual indicator key.

**Rules:** Direction and distance fields remain absent unless the underlying system provides reliable calibrated values. Do not infer exact player location from sound. Caption text must be concise and describe only the event's supported meaning. Metadata does not create a new gameplay cue.

**Acceptance checks:** Every critical cue has an approved caption/visual counterpart; no unsupported spatial claims; localization keys traceable; event timing test plan defined before implementation.

## AUD-AMB-001 — Map Ambience Variation and Silence Pool
**Purpose:** Prevent ambience repetition while preserving deliberate quiet and critical cue priority.

**Variation approach:** Small loudness-matched pools for wind, canopy movement, distant structure creaks, rain texture, and interior room tone. Use long cooldowns and avoid immediate repetition. Silence windows are intentional design states, not random audio dropouts.

**Rules:** Ambience remains noncritical. Dynamic reduction may lower ambience density but cannot remove required warning cues. Avoid constant low-frequency energy, sudden peaks, or overlapping loops that mask footsteps and Warden telegraphs. Mono-safe and comfortable on phone speakers.

**Acceptance checks:** No short-loop fatigue; controlled peak/loudness; mono fold-down; critical cue intelligibility; predictable silence behavior.

## Shared production gates
1. Reconcile each specification with approved design and owner decisions before implementation.
2. Preserve one authoritative source for gameplay state; presentation layers may not invent state.
3. Critical event information must remain understandable with audio muted, color removed, and effects reduced.
4. Keep all props and equipment decorative unless explicitly approved as interactions.
5. Maintain visual/collision agreement and actor/objective/route readability at mobile scale.
6. Use original or rights-cleared materials and sounds; maintain documented performance budgets.
7. Do not imply unsupported direction, distance, timing, hazard, or objective information.
8. No asset is marked built, tested, imported, approved, monetized, or live without evidence and required owner approval.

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
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 005]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 006]]
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
