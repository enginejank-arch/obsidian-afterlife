# AFTERLIFE — Generated Asset Specification Batch 005
**Date:** 2026-12-26  
**Status:** Design-only specifications; no production, import, test, or release is claimed.  
**Selection basis:** Continuation of the vault's curated visual/audio priorities and Batches 003–004. This batch focuses on reusable map props, environmental state communication, accessibility variants, and high-value animation/audio polish.

## Batch intent
Add a practical layer of recognizable, reusable assets that make the two environments feel authored while protecting navigation and gameplay information. Every prop is decorative unless explicitly registered as an interactable in an approved design. These briefs do not authorize implementation.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-FV-003 | Floodgate maintenance prop family | Environment props | P1 | Modular industrial prop kit |
| ENV-FV-004 | Evacuation trace story cluster | Environmental storytelling | P1 | Non-interactive narrative set |
| ENV-HF-003 | Research evidence display kit | Environment props | P1 | Modular lab/outpost display kit |
| ENV-HF-004 | Forest floor transition palette | Environment | P1 | Surface and ground-cover family |
| UI-ACC-001 | High-contrast gameplay presentation variants | UI / accessibility | P0 | Contrast and outline ruleset |
| UI-MOB-001 | Mobile focal-safe HUD frame | UI | P0 | Safe-area and hierarchy specification |
| ANIM-ENV-001 | Environmental motion micro-animation set | Animation | P2 | Low-cost ambient motion briefs |
| ANIM-INT-001 | Interaction pose readability set | Animation | P1 | Start / progress / finish pose briefs |
| VFX-ENV-001 | Surface response micro-effects | VFX | P2 | Rain, dust, leaf, and water response set |
| AUD-SH-001 | Shelter acoustic decompression transition | Audio | P1 | Exterior-to-interior mix transition |

## ENV-FV-003 — Floodgate Maintenance Prop Family
**Purpose:** Give Forgotten Valley's infrastructure a coherent, reusable visual vocabulary.

**Components:** Handwheel assemblies, cable conduits, valve housings, maintenance ladders, grated platforms, tool lockers, hose reels, and nonfunctional warning placards.

**Visual language:** Oxidized metal, damp concrete, faded industrial paint, restrained hazard striping, and accumulated silt. Vary wear through shared material parameters rather than many unique textures.

**Rules:** Props are decorative by default. Do not imply a control can be operated unless a matching approved interaction exists. Keep ladder/platform geometry consistent with actual collision. Avoid bright color blocks that resemble objectives or hazard boundaries.

**Acceptance checks:** Modular reuse across the map; readable silhouette at distance; no false interactables; mobile geometry and material budget recorded.

## ENV-FV-004 — Evacuation Trace Story Cluster
**Purpose:** Tell a compact environmental story of hurried evacuation without cluttering traversal or competing with objectives.

**Components:** Weathered notice board, bundled personal belongings, abandoned rain gear, partially covered route map, and a small set of water-damaged paper/photograph props.

**Composition:** Use clusters of two to four objects with one clear focal item. Place only in safe visual pockets, never at critical junctions or beside objective prompts. Keep all text decorative and non-instructional unless localization and gameplay review are completed.

**Rules:** No readable personal data, real-world emergency-service insignia, or imitation of objective UI. Do not suggest an alternate route or live hazard boundary.

**Acceptance checks:** Narrative read is optional; no collision/path obstruction; no misleading text or interactable silhouette.

## ENV-HF-003 — Research Evidence Display Kit
**Purpose:** Establish the outpost's research identity through consistent, non-interactive display props.

**Components:** Specimen trays, pinned field sketches, sample jars with abstract contents, blank/abstract data sheets, weather instruments, and sealed storage cases.

**Visual language:** Weathered timber, dark metal, muted paper, and restrained cool instrument light. Use a consistent label shape language without legible fake instructions.

**Rules:** Evidence props remain decorative unless separately approved. Do not imitate objective markers, collectible highlights, or readable clues that imply unimplemented mechanics. No gore or graphic specimen imagery is required.

**Acceptance checks:** Recognizable as research equipment at mid-distance; no false gameplay affordance; low texture count; props do not obscure actor silhouettes.

## ENV-HF-004 — Forest Floor Transition Palette
**Purpose:** Improve environmental continuity and subtle route comprehension through ground material transitions.

**Families:** Damp leaf litter, exposed roots, dark soil, mossy stone, shallow puddles, and compacted trail earth.

**Rules:** Ground variation may reinforce an already valid route but must not be the only route signal. Avoid high-contrast strips that resemble hazards or objective paths. Keep roughness/value variation controlled so player feet and dropped gameplay objects remain visible.

**Acceptance checks:** Stable readability at low graphics; no visual noise under moving actors; shared tiling/material strategy; no false hazard language.

## UI-ACC-001 — High-Contrast Gameplay Presentation Variants
**Purpose:** Specify equivalent information presentation for players who need stronger contrast or reduced visual effects.

**Variants:** Standard; high-contrast outlines; reduced motion; reduced particles; simplified background treatment. Each variant preserves the same objective, actor, threat, and hazard information.

**Rules:** Never make a setting alter detection range, visibility advantage, timing, or gameplay state. Avoid relying on color alone. Keep text and icon scale readable and allow system-level text scaling where supported.

**Acceptance checks:** State parity across variants; grayscale review; no critical cue removed; no setting grants competitive advantage.

## UI-MOB-001 — Mobile Focal-Safe HUD Frame
**Purpose:** Keep critical information within safe and reachable screen regions across phone aspect ratios.

**Layout zones:** Primary status zone; objective state zone; contextual interaction zone; optional secondary information zone. Reserve edges for device insets and touch controls. Keep the central playfield visually quiet.

**Rules:** Avoid fixed assumptions about one screen ratio. Do not place essential information beneath thumb controls, notches, rounded corners, or system overlays. Use progressive disclosure for secondary information rather than shrinking critical text.

**Acceptance checks:** Narrow and tall viewport review; one-handed reach review where applicable; no overlap with core playfield focal area; scalable text and localization expansion.

## ANIM-ENV-001 — Environmental Motion Micro-Animation Set
**Purpose:** Add restrained life to static environments without distracting from actors or creating performance spikes.

**Briefs:** Slow hanging cable sway; subtle loose sign movement; occasional tarp flutter; sparse canopy branch movement; gentle water ripple in non-hazard puddles.

**Rules:** Motion is decorative, low amplitude, and non-synchronized across every instance to avoid visual repetition. No motion should imply a live hazard, active objective, or usable control. Provide static variants for reduced-motion settings. Avoid per-frame expensive simulation.

**Acceptance checks:** No actor/route occlusion; low CPU/GPU cost; static option retains visual clarity; motion does not resemble gameplay telegraphs.

## ANIM-INT-001 — Interaction Pose Readability Set
**Purpose:** Define consistent actor pose beats for approved interactions so start, continuation, interruption, and completion are visually legible.

**Pose beats:** Approach/ready; interaction start; stable loop pose; interruption/release; completion/return. Exact poses must fit the eventual approved interaction and rig.

**Rules:** These briefs do not define interaction duration or gameplay rules. Animation must not falsely signal progress or completion. Keep hands and contact points visible. Avoid root displacement unless explicitly required and approved. Provide a clear neutral recovery.

**Acceptance checks:** Pose states distinguishable at distance; no misleading completion pose; no collision/hitbox change; mobile readability; rig compatibility documented before build.

## VFX-ENV-001 — Surface Response Micro-Effects
**Purpose:** Add small environmental responses that reinforce material identity without obscuring gameplay.

**Effect families:** Sparse rain impact on puddles; tiny dust response on dry interior surfaces; occasional leaf disturbance near a passing actor; restrained water ripple from footsteps in shallow non-hazard water.

**Rules:** Effects are cosmetic and must not imply a hazard or reveal hidden actors. Bound emitter count and particle lifetime. No full-screen effects, high-frequency flicker, or continuous dense particle carpets. Reduced-effects mode preserves all gameplay information.

**Acceptance checks:** Overdraw budget; no actor/footstep concealment; reduced-effects parity; event frequency capped and performance profiled before any implementation approval.

## AUD-SH-001 — Shelter Acoustic Decompression Transition
**Purpose:** Make the transition from exposed weather to shelter feel spatially coherent while preserving critical cues.

**Mix brief:** Gradually reduce exterior rain/wind layers, apply gentle room filtering to remaining exterior sound, and introduce a restrained interior room tone. Transition should follow actual shelter/exposure state, not proximity to decorative lighting.

**Rules:** Never mute or hide required threat, objective, or hazard cues. Mono-safe; phone-speaker friendly; no abrupt loudness jump; no artificial silence that could be mistaken for audio failure. Critical cues retain their established priority and visual/caption counterparts.

**Acceptance checks:** Smooth level transition; mono fold-down; low-volume critical-cue check; no pumping; equivalent gameplay information when ambience is disabled.

## Shared production gates
1. Confirm all briefs against the approved Art Direction Bible, asset requirements, and current owner decisions before implementation.
2. Props remain non-interactive unless explicitly approved and registered as gameplay interactions.
3. Preserve route, actor, threat, objective, and hazard readability at mobile scale and low graphics settings.
4. Accessibility variants must preserve equivalent gameplay information and must not create competitive advantage.
5. Decorative animation and VFX must have reduced-motion/reduced-effects behavior and documented budgets.
6. Audio transitions follow authoritative game state and never suppress critical gameplay cues.
7. Use original or rights-cleared materials; avoid real personal data and misleading real-world insignia.
8. No asset is considered built, tested, imported, approved, monetized, or live without evidence and the required owner gate.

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
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
