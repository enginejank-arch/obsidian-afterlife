# AFTERLIFE Environmental Animation Cue Library: Shelter, Storm, and Map Atmosphere

**Date:** 2026-12-26  
**Status:** Design-only animation briefs for future review  
**Scope:** Environment and atmosphere animation presentation  
**Source boundary:** Builds on the existing design-only asset briefs for VFX-SH-001 (Shelter Threshold Transition), VFX-WX-001 (Forgotten Valley Disaster Phase Atmosphere), ENV-FV-002 (Flood-Height Storytelling Set), and ENV-HF-002 (Canopy Depth Kit). This document does not approve new gameplay systems or implementation.

---

## 1. Creative direction

AFTERLIFE's environments should feel responsive without becoming noisy. Environmental animation is a supporting actor: it establishes place, weather, and mood, while characters, threats, objectives, routes, and explicit hazard indicators retain visual priority.

The strongest direction is **state-led atmosphere with restrained local motion**:
- the world changes in broad, readable layers;
- small details move slowly and sparsely;
- important gameplay information remains stable and visible;
- decorative motion never masquerades as a live hazard or interaction.

All timing, intensity, and transition thresholds remain **TBD** until matched to approved game-state contracts and performance budgets.

## 2. Cue family overview

| Cue ID | Brief | Intended use | Priority |
|---|---|---|---|
| ENV-ANIM-SH-01 | Storm-to-shelter threshold | Shelter/exposure transition presentation | P0 |
| ENV-ANIM-WX-01 | Approaching disaster atmosphere | Authoritative approaching phase | P0 |
| ENV-ANIM-WX-02 | Active disaster atmosphere | Authoritative active phase | P0 |
| ENV-ANIM-WX-03 | Receding disaster atmosphere | Authoritative receding phase | P0 |
| ENV-ANIM-FV-01 | Flood-history detail motion | Forgotten Valley environmental storytelling | P1 |
| ENV-ANIM-HF-01 | Hollow Forest canopy drift | Ambient forest depth | P1 |
| ENV-ANIM-HF-02 | Research outpost idle details | Static landmark atmosphere | P2 |

Priority is a proposed authoring order, not approval or implementation status.

## 3. Detailed animation briefs

### ENV-ANIM-SH-01: Storm-to-shelter threshold

**Story beat:** The player crosses from exposed storm space into shelter. The environment's presentation gradually changes, but the game must never imply that lighting or particles alone define safety.

**Visual layers**
1. Exterior rain and mist remain outside the threshold.
2. Local rain density eases down as the validated shelter/exposure presentation changes.
3. Interior light feels calmer through a restrained local contrast shift.
4. Wet-surface sheen transitions subtly near the threshold.
5. The threshold itself remains visually stable and unobstructed.

**Animation shape**
- Begin with the currently valid environment state.
- Blend toward the next validated presentation state without a sudden full-screen exposure jump.
- Keep the doorway, exit route, character silhouette, and explicit hazard indicators readable throughout.
- If the state reverses, blend toward the latest valid state rather than completing an obsolete transition.

**Do not**
- use a warm light pool as a substitute for an authoritative safe-state indicator;
- hide an approaching threat with rain, fog, or bloom;
- create a hard visual boundary that is not present in gameplay;
- use flashing, camera shake, or full-screen blur.

**Accessibility variant:** With optional effects disabled, retain the same essential shelter/exposure information through approved UI or other explicit state presentation. Do not invent a new indicator in this brief.

### ENV-ANIM-WX-01: Approaching disaster atmosphere

**Story beat:** The wider environment begins to feel unsettled before the active phase.

**Visual layers**
- distant cloud or sky movement;
- restrained debris or foliage response, where already supported by the map art;
- subtle changes to existing warning fixtures, if those fixtures are part of the approved design;
- quiet motion in distant environmental silhouettes.

**Readability rule:** The approaching phase must not be confused with the active hazard boundary. The actual hazard indicator remains separate, explicit, and accessible.

**Transition:** Enter only from the authoritative approaching phase. On a newer phase snapshot, transition to the newly represented state. Never infer the phase from elapsed animation time.

### ENV-ANIM-WX-02: Active disaster atmosphere

**Story beat:** The environment reaches its most intense presentation while the playable space remains readable.

**Visual layers**
- stronger movement in distant sky and background silhouettes;
- restrained local environmental response outside critical sightlines;
- optional low-cost particles only where they do not obscure actors or important geometry;
- stable, explicit hazard communication supplied by the approved gameplay presentation.

**Composition rules**
- keep player and Warden silhouettes readable;
- do not place moving debris across attack telegraphs or objective prompts;
- do not use screen shake as the primary signal;
- do not imply collision, damage, or displacement through decorative motion;
- preserve the same essential information with optional effects disabled.

**Failure fallback:** If the effect budget is exceeded or effects are disabled, reduce decorative layers first. Never reduce or delay the authoritative hazard indicator.

### ENV-ANIM-WX-03: Receding disaster atmosphere

**Story beat:** The atmosphere gradually releases tension after the authoritative phase changes.

**Visual layers**
- distant environmental movement eases;
- optional particles thin out;
- background silhouettes settle;
- lighting returns toward the approved baseline.

**Transition rule:** Receding presentation is not a declaration that the area is safe. The actual gameplay state and hazard indicators remain authoritative.

**Do not:** add celebratory cues, objective-completion cues, extraction cues, or a guaranteed-safe visual treatment unless those are separately approved and state-driven.

### ENV-ANIM-FV-01: Flood-history detail motion

**Location/context:** Forgotten Valley flood-height storytelling set.

**Creative treatment**
- keep waterline decals, silt bands, warning placards, and caught debris primarily static;
- where approved, allow only very subtle ambient response in loose, non-interactive dressing;
- preserve the historical waterline as environmental storytelling, never as a live hazard boundary;
- keep all motion outside traversal clearance and interaction zones.

**Best idea:** Let the contrast between static flood marks and sparse present-day movement tell the story. A largely still set can be more legible and more haunting than a field of constantly moving props.

**Unknowns:** Which props are physically simulated, anchored, or purely decorative remains TBD.

### ENV-ANIM-HF-01: Hollow Forest canopy drift

**Location/context:** Hollow Forest canopy depth kit.

**Creative treatment**
- use sparse, low-amplitude canopy or branch movement;
- avoid synchronized oscillation across every tree;
- keep the playable midground and likely threat approach lanes visually calm;
- use low-cost distant motion rather than dense high-frequency leaf particles;
- provide a reduced-density or static variant.

**Loop guidance:** Avoid obvious synchronized reset points. Variation should be authored only where it remains inexpensive and does not create distracting motion noise.

**Fairness rule:** Canopy motion must not conceal a character, change perceived route clearance, or create a false movement cue.

### ENV-ANIM-HF-02: Research outpost idle details

**Location/context:** Hollow Forest research outpost silhouette kit.

**Creative treatment**
- prioritize a strong static landmark silhouette;
- optional close-range details may include restrained fixture movement or subtle hanging-item response, only where those elements exist in the approved asset brief;
- keep lights and moving props from resembling objectives, exits, or interactables;
- use a static distant proxy to preserve performance and silhouette clarity.

**Best idea:** The outpost should feel abandoned through selective stillness. Do not animate every antenna, sign, cable, and fixture.

## 4. Shared state and interruption contract

Environmental presentation must follow validated state supplied by the relevant authoritative system.

Required behavior:
1. Read the latest valid state and revision through the approved presentation architecture.
2. Start or update the matching environmental presentation.
3. If a newer valid state arrives, replace the obsolete presentation.
4. Stop transient motion that belongs only to the obsolete state.
5. Never complete a phase transition solely because an animation timeline ended.
6. If state is missing or invalid, use the approved neutral/fallback presentation rather than guessing.

No animation marker, particle event, sound event, light tween, or prop movement may decide:
- damage or collision;
- hazard activation or safe status;
- player displacement;
- objective progress or completion;
- extraction, rescue, or reward.

## 5. Visual priority stack

When layers compete, preserve this order:

1. Explicit gameplay hazard information and threat telegraphs.
2. Player, Warden, teammate, and objective readability.
3. Traversal routes, exits, and interaction targets.
4. Map landmarks and broad phase atmosphere.
5. Decorative particles, prop movement, and ambient detail.

Lower layers must yield to higher layers. If a visual effect makes a higher-priority layer harder to read, reduce, relocate, or remove the effect.

## 6. Accessibility and device variants

Every cue brief must be reviewed in:
- normal presentation;
- reduced-effects presentation;
- reduced-motion presentation;
- grayscale;
- low brightness;
- audio-off conditions;
- small-screen/mobile camera distance;
- low graphics quality.

Rules:
- no flashing as the sole phase signal;
- no color-only distinction;
- no essential gameplay meaning carried by decorative particles or sound;
- no mandatory camera shake;
- no full-screen blur or high-density fog that hides actors;
- no high-frequency particle loops;
- preserve equivalent hazard and state information when decorative effects are disabled.

## 7. Authoring and review matrix

| Review | Pass condition | Reject when |
|---|---|---|
| State binding | Presentation follows the latest valid state | Timeline or local guess determines phase |
| Threat visibility | Characters and telegraphs remain readable | Effects mask a threat or its tell |
| Hazard clarity | Explicit indicator remains distinct | Atmosphere is mistaken for hazard boundary |
| Route clarity | Traversal and exits remain visible | Motion or fog obscures route geometry |
| Interruption | Obsolete presentation stops cleanly | Old transition finishes after state replacement |
| Accessibility | Essential information survives reduced effects | Color, flash, sound, or particles carry the only meaning |
| Performance | Low-cost variants preserve core readability | Decorative detail causes avoidable cost |
| Landmark integrity | Map silhouettes remain recognizable | Motion or lighting creates false affordances |

## 8. Suggested authoring order

1. **Shelter threshold:** Highest immediate value because it touches a meaningful environmental transition and already has a state-driven brief.
2. **Disaster phase trio:** Author the three phase treatments as one coherent family, ensuring the phase differences are readable without obscuring gameplay.
3. **Hollow Forest canopy:** Add sparse depth motion only after route and actor visibility are confirmed.
4. **Flood-history details:** Keep mostly static; add only a small number of justified ambient accents.
5. **Outpost idle details:** Finish last, with distant static silhouettes taking priority over close-range ornament.

## 9. Required evidence for a future production handoff

For each cue, capture:
- neutral baseline;
- beginning, middle, and end of the presentation;
- state replacement or interruption;
- normal and reduced-effects variants;
- grayscale and low-brightness review;
- mobile/gameplay-distance view;
- low-quality/performance variant;
- any remaining visibility or state-contract risks.

A written brief or mockup is not evidence of runtime validation. Mark implementation, import, testing, and approval only when those actions have actually occurred and the appropriate owner evidence exists.

## 10. Explicit non-goals

This library does not create or authorize:
- new disaster mechanics, hazard boundaries, or safe zones;
- new map interactions or moving obstacles;
- environmental collision, physics, or player displacement;
- gameplay camera changes;
- new audio cues or gameplay-critical sound;
- scripts, Roblox instances, animation assets, asset IDs, or uploads;
- Studio execution, runtime tests, or deployment.

## 11. Open decisions

- Exact authoritative state names and revision fields for shelter/exposure and disaster phases: **TBD**.
- Which existing map props may receive ambient motion: **TBD**.
- Per-map effect and particle budgets: **TBD**.
- Approved low-quality and reduced-motion presentation behavior: **TBD**.
- Any map-specific visibility restrictions beyond the existing art briefs: **TBD**.

**Deliverable type:** Written environmental animation cue library.  
**Implementation status:** Not implemented, imported, runtime-tested, or approved for implementation by this document.
