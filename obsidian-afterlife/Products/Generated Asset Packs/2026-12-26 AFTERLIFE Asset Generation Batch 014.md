---
title: "AFTERLIFE Asset Generation Batch 014"
date: 2026-12-26
type: asset-specification-batch
project: AFTERLIFE
status: design-only
batch: 014
---

# AFTERLIFE Asset Generation Batch 014

Ten additive asset briefs selected from the existing visual/audio curation. This batch develops cooperative confirmation, escape presentation, facility state identity, optional worldbuilding, and cosmetic presentation while keeping gameplay information universal and readable.

## Scope and constraints

- This is vault documentation only. No production media, source assets, imports, implementation, tests, or deployment are created by this batch.
- These briefs do not authorize gameplay changes, monetization, or implementation.
- Critical information must have a non-audio and non-color-only representation.
- Cosmetic content cannot change hitboxes, actor concealment, role recognition, objective information, telegraph readability, or competitive advantage.
- Any state-driven asset must follow an authoritative game state. Never let an effect or sound imply a state that has not occurred.
- Existing candidate scores are editorial priorities, not measured retention or popularity results.

## Related research and prior specifications

- [[2026-12-26 AFTERLIFE Visual and Audio Top-Candidate Curation]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 003]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 007]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 009]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 011]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 012]]
- [[2026-12-26 AFTERLIFE Asset Generation Batch 013]]

---

## 1. AUD-RES-001 — Rescue and Revive Completion Signature

**Category:** Audio / cooperative event  
**Priority:** P1  
**Target maps:** All

### Intent
Create a concise, recognizable confirmation for a successfully completed rescue or revive event, if that event exists in the approved game rules.

### Deliverable specification
- Author a short event signature with a clear onset and a restrained resolving tail.
- Provide a small set of loudness-matched variations that preserve identical meaning.
- Reserve spectral and temporal space for Warden attack cues, objective events, and voice communication.
- Define an optional quieter presentation for accessibility settings without changing event meaning.
- Pair the sound with a visual state confirmation and caption metadata where the event is gameplay-critical.

### Acceptance checks
- The cue cannot be confused with objective completion or escape activation.
- The sound remains identifiable in mono and at comfortable playback volume.
- Repetition does not become fatiguing during rapid cooperative play.
- Muted-audio play still communicates the event.

### Dependencies / risks
Requires confirmation of the actual rescue/revive event names and state transitions. Do not create a cue for an unimplemented mechanic.

---

## 2. AUD-ESC-001 — Escape Activation and Completion Sequence

**Category:** Audio / objective event  
**Priority:** P1  
**Target maps:** All applicable escape maps

### Intent
Specify a three-part sound family that distinguishes escape activation, ongoing progress, and successful completion.

### Deliverable specification
- Give activation, progress, and completion distinct rhythmic and tonal identities within one coherent family.
- Keep progress feedback sparse and non-repetitive.
- Make completion unmistakable without relying on a loud peak or long musical flourish.
- Define interruption behavior so a cancelled or paused sequence does not play the success signature.
- Pair each critical state with the corresponding visual state and caption label.

### Acceptance checks
- No cue announces successful escape before the authoritative completion state.
- Activation and completion are distinguishable at low volume.
- Progress feedback does not mask threat or hazard cues.
- The state sequence remains understandable when audio is disabled.

### Dependencies / risks
Requires the approved escape state machine and event timing. Timing must be driven by game state, not a speculative fixed-duration animation.

---

## 3. AUD-POWER-001 — Research Facility Power-State Sound Identity

**Category:** Audio / environmental state  
**Priority:** P2  
**Target maps:** Hollow Forest research facility, where applicable

### Intent
Build a subtle sound identity for facility power states that reinforces atmosphere without masquerading as a warning or objective cue.

### Deliverable specification
- Define distinct ambient beds for powered, degraded, and unpowered facility states only where those states exist in the approved map design.
- Use restrained electrical hum, relay texture, and room tone rather than sharp alarm-like sounds.
- Keep loops seamless and provide sparse variation pools.
- Define a silent fallback for reduced-audio settings.
- Keep all critical gameplay cues on their own higher-priority path.

### Acceptance checks
- No ambience layer resembles a Warden telegraph, hazard warning, or objective transition cue.
- Transitions contain no clicks, sudden loudness jumps, or misleading event accents.
- Mono playback preserves the facility identity.
- State changes follow authoritative world state.

### Dependencies / risks
Requires confirmation of facility power-state logic and actual room zones. This brief does not define a new objective or mechanic.

---

## 4. AUD-VAR-001 — Controlled Environmental Audio Variation Pool

**Category:** Audio / ambience variation  
**Priority:** P2  
**Target maps:** All

### Intent
Specify a reusable variation policy for non-critical ambience and foley so repeated playback feels natural without altering gameplay meaning.

### Deliverable specification
- Define variation groups by source family, such as wind, foliage, distant structure creak, water detail, and non-interactive room tone.
- Match perceived loudness and event duration within each group.
- Specify anti-repeat and cooldown requirements for implementation review.
- Exclude critical warning, objective, role, and interaction cues from uncontrolled randomization.
- Define deterministic fallback behavior for constrained devices or low-memory configurations.

### Acceptance checks
- Variants are perceptually equivalent in gameplay meaning.
- No variation creates a false warning or masks a critical cue.
- Repetition is reduced without producing obvious volume swings.
- The soundscape remains coherent when variation is disabled.

### Dependencies / risks
Requires an approved audio event inventory and runtime budget. This is an authoring policy, not a randomization system implementation.

---

## 5. VFX-POW-001 — Research Facility Power-State Visual Accents

**Category:** VFX / environment state  
**Priority:** P2  
**Target maps:** Hollow Forest research facility, where applicable

### Intent
Define small environmental accents that visually reinforce an already-authoritative facility power state.

### Deliverable specification
- Specify restrained fixture glow, indicator behavior, and optional low-intensity electrical detail for powered, degraded, and unpowered states where those states exist.
- Ensure each state has a distinct shape or fixture configuration, not color alone.
- Keep effects localized to fixtures and away from actor silhouettes, objectives, and interaction prompts.
- Provide static or simplified equivalents for reduced-effects mode.
- Prohibit sparks or flashes that could be mistaken for hit effects or Warden attack telegraphs.

### Acceptance checks
- State identity remains clear in grayscale.
- Reduced-effects mode preserves the same state information.
- No accent resembles an objective-ready or hazard-warning indicator.
- Visual changes follow the authoritative facility state.

### Dependencies / risks
Requires confirmation of facility state logic, fixture placement, and map lighting rules.

---

## 6. ENV-COS-001 — Cosmetic Material Finish Swatch Library

**Category:** Environment / cosmetic materials  
**Priority:** P2  
**Target surfaces:** Approved non-critical props and optional cosmetics

### Intent
Define a restrained family of original AFTERLIFE material finishes that supports world cohesion and optional cosmetic variety without changing gameplay readability.

### Deliverable specification
- Create finish directions for weathered cloth, damp timber, oxidized metal, worn polymer, and mineral-stained concrete.
- Specify roughness and surface-detail intent in qualitative terms until the renderer and device budgets are confirmed.
- Keep material contrast subordinate to role silhouettes and objective-state graphics.
- Exclude critical interactables, hazards, and character-identifying surfaces from cosmetic-only substitutions unless separately reviewed.
- Provide a low-cost material fallback for mobile.

### Acceptance checks
- Finish variants do not alter perceived hitbox, actor size, role recognition, or interaction affordance.
- Readability survives grayscale and low-brightness review.
- Repeated use does not create excessive visual noise.
- No copyrighted brand marks or recognizable third-party design imitation are introduced.

### Dependencies / risks
Requires the approved material pipeline and device performance targets before numeric shader values are specified.

---

## 7. ANIM-GROUP-001 — Lobby Group Portrait and Emote Staging Briefs

**Category:** Animation / social presentation  
**Priority:** P2  
**Target surfaces:** Lobby and optional results presentation

### Intent
Extend the existing emote staging direction with clear, stable group compositions suitable for social screenshots and lobby presentation.

### Deliverable specification
- Define a small composition library for two, three, and larger supported group sizes.
- Keep each character's role silhouette and face/body read unobstructed.
- Specify neutral fallback poses for missing, loading, or incompatible emote assets.
- Keep camera framing and character placement deterministic and non-gameplay-affecting.
- Avoid forced contact, clipping, or pose combinations that imply unsupported character relationships or story facts.

### Acceptance checks
- Every character remains individually identifiable at thumbnail scale.
- No pose changes match movement, attack, or interaction hitboxes.
- Missing assets produce a clean neutral composition.
- The staging does not alter gameplay camera behavior.

### Dependencies / risks
Requires the supported lobby party-size range, character rig standards, and approved emote catalog.

---

## 8. UI-ONBOARD-001 — First-Session Visual Instruction Card Family

**Category:** UI / onboarding presentation  
**Priority:** P1  
**Target surfaces:** First-session flow and optional help surfaces

### Intent
Create a compact visual language for explaining approved controls and existing game states without introducing new mechanics or lengthy tutorial panels.

### Deliverable specification
- Define a reusable card layout with one action, one clear illustration, and one concise instruction per card.
- Provide keyboard, controller, and touch glyph slots where each input method is supported.
- Use consistent actor/object silhouettes and state icons drawn from approved asset families.
- Include localization-safe text areas and a no-text icon-plus-caption fallback for supported contexts.
- Make cards dismissible or replayable according to the eventual onboarding flow.

### Acceptance checks
- Each card communicates one action or concept only.
- Illustrations match actual in-game controls and affordances.
- Instructions remain readable on narrow mobile screens.
- No card describes an unapproved mechanic or promises a control behavior not implemented.

### Dependencies / risks
Requires the approved control map, onboarding sequence, and localization policy. This brief does not decide tutorial order or gameplay rules.

---

## 9. AUD-LORE-001 — Optional Captioned Environmental Lore Fragment Set

**Category:** Audio / optional worldbuilding  
**Priority:** P3  
**Target maps:** Approved environmental story locations only

### Intent
Specify optional, short environmental audio fragments that deepen atmosphere without competing with objectives or requiring players to stop moving.

### Deliverable specification
- Define short non-essential fragments for approved research or disaster-story locations.
- Keep every fragment optional, non-blocking, and replayable only where the eventual interaction design permits.
- Provide accurate captions and text equivalents for all spoken or semantically meaningful content.
- Avoid placing fragments over critical warning, objective, or role cues.
- Keep language original and avoid imitating existing franchises, performers, or copyrighted recordings.

### Acceptance checks
- No fragment contains required gameplay instructions.
- Captions preserve the complete informational content.
- Fragments can be ignored without loss of objective progress or competitive information.
- Playback does not overlap or mask critical event cues.

### Dependencies / risks
Requires owner-approved lore, exact story canon, and rights review. No narrative facts are invented by this brief.

---

## 10. UI-RESULT-003 — Cooperative Contribution Presentation Slots

**Category:** UI / results information presentation  
**Priority:** P2  
**Target surfaces:** Match results, if supported by approved result data

### Intent
Define neutral presentation slots for displaying verified cooperative contribution data without inventing rankings, awards, or performance judgments.

### Deliverable specification
- Reserve flexible slots for only those contribution fields present in the approved results data model.
- Keep team outcome and role context visually prior to optional contribution details.
- Use neutral labels and consistent units; do not infer skill, intent, or player quality from raw counts.
- Define empty, unavailable, and loading states that do not imply failure or poor performance.
- Provide compact layouts, localization expansion, and non-color distinctions.

### Acceptance checks
- Every displayed value maps to a real, defined data field.
- Missing data is not replaced with guessed values or fabricated awards.
- Contribution details cannot obscure the match outcome or next action.
- The screen remains understandable with color disabled and at mobile scale.

### Dependencies / risks
Requires owner-approved result fields and privacy review. This specification does not propose new scoring or matchmaking metrics.

---

## Batch 014 production register

| ID | Asset family | Priority | Status |
|---|---|---:|---|
| AUD-RES-001 | Rescue/revive completion signature | P1 | Specified |
| AUD-ESC-001 | Escape activation and completion sequence | P1 | Specified |
| AUD-POWER-001 | Facility power-state sound identity | P2 | Specified |
| AUD-VAR-001 | Controlled environmental audio variation pool | P2 | Specified |
| VFX-POW-001 | Facility power-state visual accents | P2 | Specified |
| ENV-COS-001 | Cosmetic material finish swatch library | P2 | Specified |
| ANIM-GROUP-001 | Lobby group portrait staging | P2 | Specified |
| UI-ONBOARD-001 | First-session visual instruction cards | P1 | Specified |
| AUD-LORE-001 | Optional captioned lore fragments | P3 | Specified |
| UI-RESULT-003 | Cooperative contribution presentation slots | P2 | Specified |

## Delivery truth

- Written specifications in this file: **10**
- Finished production assets: **0**
- Imported assets: **0**
- Tested or validated assets: **0**
- Approved for implementation by this document: **0**
- Monetized or published assets: **0**

**Next gate:** owner review of proposed asset families and dependencies. Any state-driven audio or visual cue requires confirmation of the corresponding authoritative game state before production. Lore, result metrics, and monetization require explicit approval.
