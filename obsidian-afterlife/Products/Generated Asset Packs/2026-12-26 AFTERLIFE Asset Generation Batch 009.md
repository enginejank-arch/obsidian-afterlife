# AFTERLIFE — Generated Asset Specification Batch 009
**Date:** 2026-12-26  
**Status:** Design-only specifications. No finished asset, implementation, import, test, approval, or release is claimed.  
**Selection basis:** Additive continuation of the vault's curated visual/audio priorities and Batches 003–008. Focus: recognizable map storytelling, dependable interaction feedback, and consistent critical-cue presentation.

## Batch intent
This batch adds reusable asset families and production briefs. It does not introduce gameplay mechanics, objective semantics, new hazards, or timing rules. Any functional mapping must come from approved design and authoritative runtime state.

## Asset register

| ID | Asset | Discipline | Priority | Deliverable |
|---|---|---|---|---|
| ENV-STORY-001 | Environmental storytelling vignette library | Environment | P1 | Modular nonfunctional story clusters |
| ENV-SHEL-001 | Shelter identity and interior landmark family | Environment | P1 | Shelter recognition kit |
| ENV-ROUTE-001 | Route junction visual framing family | Environment | P0 | Junction readability modules |
| ENV-DIST-001 | Disaster aftermath material response set | Environment | P1 | Consistent aftermath surface treatments |
| UI-INT-002 | Interaction focus and confirmation state family | UI | P0 | Focus/confirm/cancel presentation states |
| UI-TXT-001 | Gameplay typography and localization layout kit | UI | P0 | Type hierarchy and text-fit rules |
| UI-MAP-001 | Map identity and loading presentation family | UI | P1 | Map title and preview presentation |
| VFX-TRANS-001 | Scene transition continuity accents | VFX | P2 | Non-obstructive transition treatments |
| ANIM-EMO-001 | Lobby emote silhouette and staging briefs | Animation | P2 | Emote pose and staging guidelines |
| AUD-DIS-001 | Disaster phase audio motif family | Audio | P0 | Phase-linked motif specification |

## ENV-STORY-001 — Environmental Storytelling Vignette Library
**Purpose:** Build recognizable, restrained story moments from reusable environmental components.

**Vignette families:** Abandoned maintenance task; interrupted research setup; weather-protection improvisation; evacuation trace; and repaired-but-worn infrastructure.

**Rules:** Vignettes are atmospheric, not clues, quests, pickups, or objective instructions unless separately approved. Avoid legible personal records, sensitive real-world identifiers, or text that implies unapproved lore. Do not place clusters where they obstruct navigation or resemble interactable stations.

**Acceptance checks:** Readable at intended viewing distance; no false interactables; map-specific material consistency; low unique-prop count; mobile detail falloff.

## ENV-SHEL-001 — Shelter Identity and Interior Landmark Family
**Purpose:** Make shelter interiors recognizable through a small number of stable visual landmarks.

**Components:** Distinctive ceiling support rhythm; wall panel family; bench and storage silhouettes; restrained local practicals; threshold framing; and one approved focal landmark slot.

**Rules:** Do not imply shelter functionality, safety rules, inventory, healing, or objective state through decorative props. Preserve clear circulation and interaction zones. Keep lighting comfortable and avoid high-contrast flicker.

**Acceptance checks:** Shelter recognized from multiple entry angles; uncluttered circulation; no false functional signals; grayscale and low-graphics readability.

## ENV-ROUTE-001 — Route Junction Visual Framing Family
**Purpose:** Improve route comprehension at forks, crossings, and transitions using architecture and composition.

**Components:** Framing arches; paired vertical landmarks; ground-plane material transitions; sightline openings; and consistent distant landmark placement.

**Rules:** The kit frames routes but does not declare a route safe, correct, open, or objective-relevant. Every apparent passage must match actual collision and map connectivity. Do not rely on color, signage text, or lighting alone to guide players.

**Acceptance checks:** Junction options visually separable; no false path; landmark visibility at mobile scale; no collision or camera obstruction.

## ENV-DIST-001 — Disaster Aftermath Material Response Set
**Purpose:** Give aftermath surfaces a coherent material language across map locations.

**Treatments:** Waterline residue; fine silt deposition; dampness gradients; weathered paint loss; leaf and debris accumulation; and restrained impact wear.

**Rules:** These are static art treatments unless a separately approved effect defines behavior. Surface marks must not communicate exact hazard depth, timing, direction, or safe-zone boundaries. Avoid noisy decals and texture repetition.

**Acceptance checks:** Consistent material response; no false hazard information; controlled decal density; mobile texture budget; readable underlying geometry.

## UI-INT-002 — Interaction Focus and Confirmation State Family
**Purpose:** Standardize presentation for already-approved interaction affordances.

**States:** Available; focused; confirming; confirmed; cancelled; unavailable; and interrupted. These are presentation labels only and must be mapped to real approved interaction states.

**Rules:** Never display confirmation before authoritative success. Focus, progress, and completion must not be conflated. Provide shape, label, and value cues in addition to color. Touch controls require generous safe target spacing and must not overlap essential movement controls.

**Acceptance checks:** State transitions match runtime truth; no false success; keyboard/controller/touch parity; grayscale readability; text scaling and localization fit.

## UI-TXT-001 — Gameplay Typography and Localization Layout Kit
**Purpose:** Keep labels, alerts, captions, and HUD text legible and consistent across devices and languages.

**Deliverable:** Type scale tokens; weight hierarchy; line-length guidance; truncation and wrapping rules; minimum readable sizes; localization expansion allowances; and safe-area behavior.

**Rules:** Do not encode meaning through typeface styling alone. Avoid all-caps paragraphs and overly condensed text for critical instructions. Text must remain readable at supported mobile sizes and user-selected scaling. Localized strings must not be clipped or silently truncated when they contain critical information.

**Acceptance checks:** Small-screen legibility; localization expansion; dynamic text scaling; contrast; wrapping/truncation behavior documented.

## UI-MAP-001 — Map Identity and Loading Presentation Family
**Purpose:** Give each approved map a consistent identity card and loading presentation.

**Components:** Map title lockup; landscape preview frame; short approved descriptor slot; map identity emblem slot; and loading-safe layout.

**Rules:** Use only approved map names, descriptions, and visual assets. Do not include unapproved hints, strategy advice, hazard timing, or map-specific gameplay claims. Loading presentation must not block required loading/error feedback.

**Acceptance checks:** Map identity accurate; title readable on mobile; preview crop preserves landmark; localization fit; loading and failure states remain clear.

## VFX-TRANS-001 — Scene Transition Continuity Accents
**Purpose:** Make existing scene transitions feel cohesive without obscuring system feedback.

**Treatments:** Restrained edge fade; short ambient particle carryover where appropriate; subtle lighting continuity; and clean transition-out/in states.

**Rules:** Do not invent transition duration or imply match state. Avoid flashing, camera shake, full-screen visual noise, and effects that delay access to required UI. Reduced-effects mode must retain equivalent state information without decorative motion.

**Acceptance checks:** No obstruction of loading/error UI; no misleading state cue; reduced-motion parity; transition remains comfortable on mobile.

## ANIM-EMO-001 — Lobby Emote Silhouette and Staging Briefs
**Purpose:** Keep lobby emotes expressive and readable without undermining role identity.

**Briefs:** Compact greeting; seated/rest pose; celebratory gesture; quiet idle variation; and paired group-safe staging guidance.

**Rules:** Cosmetic only. Emotes cannot change hitboxes, conceal actors, imitate gameplay telegraphs, obscure role recognition, or provide competitive advantage. Avoid requiring synchronized timing between players. Keep poses legible at small avatar scale.

**Acceptance checks:** Clear silhouette; no role/telegraph confusion; no collision or hitbox change; mobile readability; safe staging around other players.

## AUD-DIS-001 — Disaster Phase Audio Motif Family
**Purpose:** Give already-defined disaster phases a cohesive sonic identity that supports atmosphere without replacing critical cues.

**Deliverable:** A motif brief for approved phase states, including tonal palette, texture family, transition behavior, loudness envelope, and relationship to ambience and critical gameplay cues.

**Rules:** Phase mapping and timing must come from approved game design. Do not create new warnings or imply exact time-to-impact. Motifs remain subordinate to critical Warden, hazard, and objective cues. Provide caption/visual equivalents for any phase information classified as critical. Mix must remain mono-safe and comfortable on phone speakers.

**Acceptance checks:** Motifs distinguish only approved states; no masking of critical cues; controlled loudness and low-frequency energy; mono fold-down; captions/visual equivalents where required.

## Shared production gates
1. Confirm functional meanings and event mappings against approved design before implementation.
2. Use authoritative runtime state for every interaction, alert, and phase-linked presentation.
3. Preserve critical information with color removed, audio muted, effects reduced, and stereo collapsed to mono.
4. Keep environmental story objects and cosmetic animations nonfunctional unless explicitly approved.
5. Maintain visual/collision agreement, route clarity, and actor/objective readability at mobile scale.
6. Use original or rights-cleared materials, fonts, sounds, and motion references.
7. Do not imply unsupported lore, direction, distance, timing, hazard, objective, or route safety.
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
- [[Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[AFTERLIFE - Project Dashboard]]
