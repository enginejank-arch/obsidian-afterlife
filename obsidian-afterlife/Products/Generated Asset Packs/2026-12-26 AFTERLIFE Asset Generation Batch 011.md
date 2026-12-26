# AFTERLIFE — Generated Asset Specification Batch 011
**Date:** 2026-12-26  
**Status:** Design-only specifications. No finished asset, implementation, import, test, approval, or release is claimed.  
**Selection basis:** Additive continuation of the curated visual/audio priorities and Batches 003–010. Focus: character identity without gameplay advantage, readable map transitions, controlled environmental motion, and polished match presentation.

## Batch intent
This batch develops additional reusable art, animation, UI, and audio briefs. It does not define new gameplay systems. Any state-dependent presentation must be driven by approved design and authoritative runtime state.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| CHAR-SV-002 | Survivor cosmetic silhouette-safe detail family | Character art | P1 | Cosmetic detail and readability rules |
| CHAR-WD-002 | Warden surface/material identity family | Character art | P1 | Role-consistent material direction |
| ENV-LIT-001 | Practical light fixture prop family | Environment | P1 | Reusable fixture models specification |
| ENV-TRN-001 | Map biome transition dressing kit | Environment | P1 | Transition-zone prop and material guide |
| ENV-MOTION-001 | Environmental motion restraint library | Environment / Animation | P1 | Wind, water, foliage motion briefs |
| UI-MATCH-001 | Match opening and closing presentation kit | UI | P1 | Intro/outro layout specification |
| UI-THUMB-001 | Map thumbnail and preview capture guide | UI / Art direction | P1 | Consistent preview framing rules |
| VFX-CAM-001 | Camera-safe gameplay effect composition guide | VFX | P0 | Screen-space obstruction limits |
| ANIM-TRANS-001 | Character animation transition blend library | Animation | P1 | Reusable transition briefs |
| AUD-SH-002 | Shelter entry and exit acoustic transition family | Audio | P1 | Shelter boundary sound transition brief |

## CHAR-SV-002 — Survivor Cosmetic Silhouette-Safe Detail Family
**Purpose:** Expand survivor visual variety while preserving role recognition, animation readability, and competitive fairness.

**Components:** Small clothing-panel variations; restrained fabric stitching; non-protruding surface patches; neutral material accents; and optional cosmetic color/material variants.

**Rules:** Cosmetics cannot change hitboxes, apparent body scale, actor visibility, role recognition, movement readability, or perceived action timing. Avoid high-contrast shapes that resemble interaction prompts, objective markers, hazards, or Warden telegraphs. Do not introduce equipment that implies unapproved abilities or inventory.

**Acceptance checks:** Survivor silhouette remains consistent; no concealment at common camera distances; grayscale role readability; mobile performance; cosmetic variants remain gameplay-neutral.

## CHAR-WD-002 — Warden Surface/Material Identity Family
**Purpose:** Strengthen Warden visual identity through a coherent material and surface-detail language.

**Components:** Approved base material variants; restrained wear patterns; low-frequency surface motifs; and detail placement zones that preserve the established outline.

**Rules:** Preserve the approved Warden silhouette and all gameplay-critical readable features. Material contrast must not conceal animation phases or imitate telegraph accents. Cosmetic variants cannot alter hitboxes, apparent reach, movement readability, or role recognition.

**Acceptance checks:** Warden remains recognizable at distance; anticipation/recovery poses remain legible; grayscale separation from environment; no false telegraph; low unique-material count.

## ENV-LIT-001 — Practical Light Fixture Prop Family
**Purpose:** Create a reusable family of believable light fixtures for established map environments.

**Components:** Industrial wall fixture; sheltered ceiling fixture; utility floodlight housing; protected outdoor lamp; and nonfunctional damaged fixture shell.

**Rules:** Fixture state and illumination must not imply objective status, access, hazard timing, or safety unless explicitly mapped by approved design. Avoid flicker as a default treatment. Do not let bright sources obscure actors or create unreadable exposure shifts. Reduced graphics must retain essential scene readability.

**Acceptance checks:** Shared material reuse; no false gameplay signal; stable exposure; mobile light/shadow budget; clear fixture silhouette without excessive bloom.

## ENV-TRN-001 — Map Biome Transition Dressing Kit
**Purpose:** Make transitions between established map areas feel intentional and geographically coherent.

**Components:** Ground material blend zones; vegetation density transitions; architectural edge pieces; drainage and runoff details; and distant framing elements.

**Rules:** Transition dressing must not imply a route is safe, open, or objective-relevant. Apparent passages must match collision and map connectivity. Avoid abrupt visual barriers that suggest inaccessible space where a route exists.

**Acceptance checks:** Smooth material and density progression; no false route; consistent collision/readability; low unique-asset count; mobile detail falloff.

## ENV-MOTION-001 — Environmental Motion Restraint Library
**Purpose:** Standardize subtle environmental motion so maps feel alive without competing with player information.

**Briefs:** Low-amplitude foliage sway; distant hanging-object movement; restrained surface ripple; loose paper or fabric motion in sheltered areas; and subtle suspended-dust drift.

**Rules:** Motion must not imitate actor movement, Warden silhouettes, telegraphs, objective state, or route direction. Avoid rapid oscillation, high-contrast motion, excessive particle counts, and camera-facing distractions. Reduced-effects settings must be respected; critical information cannot depend on decorative motion.

**Acceptance checks:** No gameplay-signal confusion; controlled motion amplitude and frequency; reduced-effects parity; mobile performance; no excessive visual noise.

## UI-MATCH-001 — Match Opening and Closing Presentation Kit
**Purpose:** Give match entry and match conclusion a coherent visual framework without inventing match states or outcomes.

**Components:** Match title frame; map/role identity slots; result heading slot; participant summary layout slot; and neutral transition/fallback layout.

**Rules:** Populate only with approved authoritative match data. Do not imply a result before it is confirmed. Avoid unapproved rankings, statistics, rewards, or progression claims. Preserve legibility and safe areas on mobile; decorative transitions must not delay required controls.

**Acceptance checks:** Data accuracy; no premature result; responsive layout; localization fit; clear distinction between confirmed result and transition/loading state.

## UI-THUMB-001 — Map Thumbnail and Preview Capture Guide
**Purpose:** Make map selection imagery consistent, recognizable, and truthful to the playable environment.

**Guidance:** Define camera height and angle ranges, landmark priority, horizon placement, crop-safe zones, time-of-day consistency, and a no-player/with-player policy where approved.

**Rules:** Do not composite inaccessible geometry or exaggerate routes, visibility, landmarks, or map scale. Thumbnail must represent the real approved map and must not reveal unapproved strategic information. Keep focal landmark recognizable at small sizes.

**Acceptance checks:** Accurate map representation; recognizable focal silhouette; mobile crop safety; consistent visual grade; no misleading composition.

## VFX-CAM-001 — Camera-Safe Gameplay Effect Composition Guide
**Purpose:** Prevent gameplay effects from obscuring the camera's essential information.

**Guidance:** Define screen-space occupancy limits, center-screen exclusion guidance, actor silhouette clearance, duration restraint, and layering order for approved local effects.

**Rules:** Do not add camera shake, forced camera movement, full-screen flashes, or persistent overlays as default decoration. Never cover critical actors, route choices, objective interactions, or required HUD information. Effects must remain readable with reduced-effects settings.

**Acceptance checks:** Actor and objective visibility; no central play-space obstruction; reduced-effects parity; mobile screen review; performance budget.

## ANIM-TRANS-001 — Character Animation Transition Blend Library
**Purpose:** Improve continuity between existing animation states without altering their gameplay timing.

**Briefs:** Idle-to-locomotion; locomotion-to-idle; locomotion direction transition; interaction-to-neutral; and approved action recovery-to-locomotion.

**Rules:** State ownership and transition timing come from the approved animation/gameplay system. Do not invent movement acceleration, lockout, attack timing, or root motion. Preserve collision alignment and distinct Warden/survivor motion identities.

**Acceptance checks:** No visible snapping or stuck pose; no apparent gameplay timing change; root/collision alignment; rig compatibility; mobile rendering review.

## AUD-SH-002 — Shelter Entry and Exit Acoustic Transition Family
**Purpose:** Give shelter boundary crossings a subtle acoustic sense of environmental change.

**Components:** Exterior-to-interior ambience crossfade; interior room-tone establishment; interior-to-exterior release; and optional material-specific short boundary details.

**Rules:** This is ambience only. Do not imply shelter safety, protection, access, or gameplay-state change through sound. Crossfades must not mask critical cues or footsteps. Provide smooth transitions without abrupt loudness jumps and ensure mono compatibility.

**Acceptance checks:** No masking of critical cues; comfortable loudness; smooth crossfade; mono fold-down; no unsupported safety or state implication.

## Shared production gates
1. Verify all character silhouettes, match data, and state mappings against approved design before implementation.
2. Use authoritative runtime data for match presentation and state-dependent effects.
3. Preserve critical information with color removed, audio muted, effects reduced, and stereo collapsed to mono.
4. Keep cosmetics and environmental motion gameplay-neutral.
5. Maintain visual/collision agreement, actor readability, and camera clearance at mobile scale.
6. Use original or rights-cleared materials, fonts, sounds, and animation references.
7. Do not imply unsupported abilities, safety, access, timing, direction, distance, or match outcomes.
8. Do not mark assets built, tested, imported, approved, monetized, or live without evidence and required owner approval.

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
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 007]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 008]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 009]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE Asset Generation Batch 010]]
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
