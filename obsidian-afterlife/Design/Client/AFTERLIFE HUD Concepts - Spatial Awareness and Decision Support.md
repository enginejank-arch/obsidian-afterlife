# AFTERLIFE HUD Concepts — Spatial Awareness and Decision Support

**Date:** 26 December 2026  
**Status:** Design proposals only. No implementation, art production, runtime behavior or testing is authorized by this document.  
**Series:** HUD-31–HUD-38  
**Relationship:** Extends the existing HUD design system and concept packs. These are distinct information problems, not palette or layout variants.

## Design thesis

The HUD should help players make a better next decision without competing with the world for attention. Prefer world-anchored cues, concise language, redundant non-color signals and progressive disclosure. Never imply information the server has not authoritatively supplied.

## HUD-31 — Spatial Sound Direction Confidence

**Player question:** Where did the relevant sound come from, and how certain is that direction?

- Show a short-lived directional arc at the screen edge only when the sound is gameplay-relevant.
- Encode confidence with arc width and a text/symbol tier, not color alone.
- Distinguish approximate direction from a confirmed tracked location; never turn audio perception into wall-penetrating enemy tracking.
- Fade by relevance and age. Avoid a persistent compass full of stale sound pings.
- Accessibility: optional directional caption, left/right cue and adjustable intensity.
- Acceptance: players can distinguish approximate from confirmed information; occluded threats are not revealed beyond approved game rules.

## HUD-32 — Line-of-Sight and Occlusion Hint

**Player question:** Is the target visible, partially obscured or fully blocked?

- Use a compact interaction-state label near the reticle: CLEAR, PARTIAL or BLOCKED.
- Only display when the player is actively aiming at or interacting with a relevant target.
- Do not expose hidden target positions or reveal entities through geometry.
- Provide a reason only when actionable, such as “move closer” or “clear obstruction.”
- Acceptance: state matches authoritative interaction validation and never promises an action that the server will reject.

## HUD-33 — Route Memory Breadcrumb

**Player question:** How do I retrace a route I personally traveled?

- Offer an optional, low-contrast breadcrumb trail for recently traversed safe navigation segments.
- Use sparse landmarks and direction changes rather than a continuous glowing line.
- Do not reveal unexplored map space, teammate locations or hidden objective routes.
- Provide a quick clear/pause control and respect accessibility contrast settings.
- Acceptance: breadcrumbs remain useful without obscuring hazards, objectives or world landmarks.

## HUD-34 — Personal Noise Footprint

**Player question:** How exposed might my recent movement have made me?

- Present a qualitative personal footprint state based only on approved authoritative gameplay signals.
- Separate “noise emitted” from “enemy detected you”; these are not equivalent.
- Use a brief timeline of recent loud actions with plain-language labels.
- Never show exact enemy hearing radius, hidden AI state or exploit-enabling thresholds.
- Acceptance: wording communicates uncertainty honestly and does not imply detection without evidence.

## HUD-35 — Objective Risk Trade-off Card

**Player question:** What is the cost of attempting this objective now?

- Summarize known, player-visible trade-offs: distance, required interaction steps, carried resource commitment and currently visible hazard state.
- Separate confirmed facts from estimates and unknowns.
- Keep the card collapsed until the player focuses the objective or requests details.
- Avoid numeric danger scores unless a validated, approved model exists.
- Acceptance: no fabricated probability, hidden-state leak or recommendation presented as certainty.

## HUD-36 — Team Visibility Agreement

**Player question:** What teammate information am I allowed to see and share?

- Give each party marker an explicit visibility state: shared, stale, unavailable or intentionally hidden.
- Label last-known information with age; never render stale data as live.
- Make privacy and gameplay rules govern sharing, not client preference alone.
- Support non-color distinctions and screen-reader descriptions.
- Acceptance: disconnects, occlusion and permission changes cannot leave misleading live markers.

## HUD-37 — Focus and Attention Budget Controller

**Player question:** What deserves my attention right now?

- Rank alerts by immediate actionability, severity and expiry.
- Allow only one high-attention animated alert at a time; queue lower-priority notices.
- Group repetitive updates and provide a quiet mode that preserves critical safety/gameplay alerts.
- Respect reduced motion, text scale, safe areas and device performance.
- Acceptance: critical alerts remain distinguishable in grayscale, reduced-motion mode and small-screen layouts.

## HUD-38 — Action Outcome Receipt

**Player question:** Did my action happen, fail, or remain pending?

- Show a compact receipt with action name, outcome and a useful next step.
- Distinguish accepted, rejected, pending and unknown outcomes.
- For retryable failures, explain whether retry is safe; never encourage duplicate spending or repeated irreversible actions.
- Correlate the visible receipt with the authoritative transaction/action identifier where applicable, without exposing internal identifiers to players.
- Acceptance: UI never displays success before server confirmation and handles delayed, duplicate and out-of-order responses safely.

## Shared state and presentation rules

1. **Truth labels:** confirmed, approximate, stale, unavailable and unknown must have consistent semantics.
2. **No client authority:** client prediction may animate responsiveness, but durable success, rewards, damage, objective ownership and player visibility require authoritative confirmation.
3. **Information minimization:** show only information the current player is entitled to receive.
4. **Attention hierarchy:** world threats and immediate actions outrank decorative motion, social updates and long-form detail.
5. **Cross-device parity:** keyboard/mouse, touch and controller receive equivalent information and reachable controls, adapted to input method.
6. **Accessibility:** color is never the sole carrier of meaning; support text scaling, captions, reduced motion, contrast and nonvisual cues.
7. **Graceful degradation:** if data is missing or stale, show unavailable/unknown rather than inventing a value.

## Prototype and review order

| Priority | Concepts | Reason |
|---|---|---|
| P0 | HUD-32, HUD-37, HUD-38 | Prevent misleading interaction feedback and alert overload. |
| P1 | HUD-31, HUD-36 | Directional clarity and honest team-information freshness. |
| P2 | HUD-33, HUD-34, HUD-35 | Helpful navigation and decision support, conditional on approved mechanics. |

## Open decisions

- Which sound events are approved as gameplay-relevant and captionable?
- Which party visibility states are defined by the approved privacy and match rules?
- Which objective trade-off fields are explicitly player-visible?
- Which actions require idempotent retry guidance?
- What are the approved thresholds for stale data and alert expiry?

Do not invent answers. Resolve each against the authoritative game design and server contracts before prototyping.

## Explicit non-goals

- No new gameplay mechanics, enemy sensing powers, map reveal, tracking advantage or monetization.
- No implementation, scripts, assets, mockups, animations, sound files or tests.
- No claims of measured usability, retention lift or player preference.

## Definition of done for this design pack

- Eight distinct player questions and HUD responses documented.
- Uncertainty, privacy, authority and failure states specified.
- Cross-device and accessibility considerations included.
- Dependencies and unresolved decisions made explicit.
- Navigation index updated.
