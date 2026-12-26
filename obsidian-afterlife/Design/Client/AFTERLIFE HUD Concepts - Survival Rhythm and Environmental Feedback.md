# AFTERLIFE HUD Concepts — Survival Rhythm and Environmental Feedback

**Date:** 26 December 2026  
**Status:** Design proposals only. No implementation, art production, runtime behavior or testing is authorized by this document.  
**Series:** HUD-39–HUD-46  
**Relationship:** Extends the existing HUD system and concept packs. These concepts focus on survival rhythm, environmental comprehension and player agency without inventing mechanics.

## Design thesis

A survival HUD should make changing conditions legible while leaving the environment in the starring role. Communicate what changed, why it matters and what the player can do next. Avoid fake precision, constant meters and alerts that train players to ignore them.

## HUD-39 — Survival Rhythm Strip

**Player question:** Is my current situation stabilizing, worsening or unchanged?

- Show a compact trend strip for approved player condition signals, not a wall of permanent gauges.
- Use direction plus plain-language labels such as improving, stable or worsening.
- Only include conditions that have authoritative definitions and meaningful player actions.
- Avoid predicting future outcomes unless a validated system explicitly supplies that prediction.
- Acceptance: players can identify meaningful change without mistaking a trend for a guarantee.

## HUD-40 — Environmental State Transition Cue

**Player question:** What changed in the environment?

- Present a brief, localized transition cue when an approved environmental state changes.
- Pair an icon or shape with a short label; never rely on color or screen tint alone.
- Distinguish observed environmental change from inferred danger.
- Let the cue expire naturally and retain details in an optional recent-events log.
- Acceptance: cues identify the changed state without obscuring the world or implying unverified consequences.

## HUD-41 — Shelter Quality Explanation

**Player question:** Why is this location considered safer or less safe?

- When the player inspects a shelter or safe location, explain only approved factors such as access, visibility or objective status.
- Use qualitative categories unless the game design defines validated numerical values.
- Identify missing information as unknown rather than silently treating it as safe.
- Keep the explanation contextual and dismissible.
- Acceptance: no hidden threat data, fabricated safety score or guarantee of protection is exposed.

## HUD-42 — Recovery Window Guide

**Player question:** What recovery actions are currently available, and what do they cost?

- List only recovery actions available to the current player in the current state.
- Show requirements, resource commitment and whether the action is interruptible, if those rules are defined.
- Separate unavailable, unaffordable, pending and temporarily blocked states.
- Do not invent cooldowns, recovery rates or medical effects.
- Acceptance: every displayed option matches the authoritative eligibility and cost rules.

## HUD-43 — Environmental Landmark Recall

**Player question:** Which nearby landmark helps me orient myself?

- Surface a small landmark name and directional hint when the player enters a relevant navigation context.
- Prefer distinctive authored landmarks over generic distance markers.
- Allow the player to hide or reduce landmark prompts.
- Do not reveal undiscovered locations or objective destinations outside approved map knowledge.
- Acceptance: landmarks aid orientation without turning exploration into a cluttered waypoint trail.

## HUD-44 — Hazard Aftermath Summary

**Player question:** What did that hazard event change for me?

- After an approved hazard interaction, summarize confirmed player-facing effects and any required next action.
- Separate direct effects from environmental changes and team consequences.
- Use concise language and avoid duplicating information already clear in the world.
- If outcome data is delayed, show pending rather than guessing.
- Acceptance: the summary agrees with authoritative event results and never invents damage, status or resource changes.

## HUD-45 — Calm-State Interface

**Player question:** Can the interface become quieter when no immediate decision is required?

- Define a low-attention presentation state that reduces nonessential prompts, ambient motion and persistent detail.
- Preserve critical warnings, accessibility captions and required interaction feedback.
- Restore relevant context when the player enters a decision-critical state.
- Respect reduced-motion and user-selected interface density settings.
- Acceptance: calm mode reduces distraction without hiding actionable or safety-critical information.

## HUD-46 — Survival Debrief Timeline

**Player question:** What were the important turning points in this run?

- Provide an optional post-run timeline of confirmed player-relevant events.
- Group repetitive events and emphasize meaningful decisions, recoveries and objective changes.
- Clearly distinguish personal actions, team events and environmental events.
- Do not assign blame, infer intent or fabricate causal explanations.
- Acceptance: every timeline entry traces to an approved event; missing records remain omitted or explicitly unavailable.

## Shared interaction and data rules

1. **Authoritative truth:** health, status, resources, eligibility, objective state and outcomes must come from approved authoritative sources.
2. **Explain changes:** prefer “what changed” and “what can I do?” over unexplained numeric meters.
3. **Honest uncertainty:** distinguish confirmed, estimated, stale, pending and unknown.
4. **No invented mechanics:** all recovery, shelter, hazard and survival semantics depend on approved game rules.
5. **Attention restraint:** reserve motion and high-contrast emphasis for actionable changes; provide calm and reduced-motion modes.
6. **Cross-device access:** preserve equivalent information and reachable actions on touch, controller and keyboard/mouse.
7. **Accessible encoding:** pair color with text, shape, position or sound/caption; support scaling and nonvisual descriptions.
8. **Privacy and fairness:** do not expose hidden threat, teammate or map information beyond approved player permissions.

## Review priority

| Priority | Concepts | Rationale |
|---|---|---|
| P0 | HUD-42, HUD-44 | Recovery eligibility and hazard outcomes must be truthful and actionable. |
| P1 | HUD-39, HUD-40, HUD-45 | Improve condition comprehension while controlling attention load. |
| P2 | HUD-41, HUD-43, HUD-46 | Add contextual explanation, orientation and post-run learning. |

## Dependencies and open decisions

- Which player-condition signals are approved for trend presentation?
- What environmental state transitions are meaningful and player-visible?
- Which shelter factors are explicitly part of the game rules?
- What recovery actions, costs, interruptions and eligibility states are authoritative?
- Which hazard effects and event records are safe to disclose?
- Which events qualify for the post-run timeline, and what retention/privacy rules apply?

Resolve these against approved design and server contracts. Do not fill gaps with assumptions.

## Explicit non-goals

- No new survival mechanics, shelter bonuses, recovery powers, hazard effects or map-reveal capabilities.
- No implementation, scripts, assets, mockups, animations, sound files or tests.
- No claims of measured usability, retention lift or player preference.

## Definition of done

- Eight distinct player questions and interface responses documented.
- Truth, uncertainty and data authority specified.
- Accessibility and cross-device behavior considered.
- Dependencies, risks and unresolved decisions made explicit.
- Navigation index updated.
