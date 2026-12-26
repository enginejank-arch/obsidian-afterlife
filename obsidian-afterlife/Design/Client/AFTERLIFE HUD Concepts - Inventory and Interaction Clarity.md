# AFTERLIFE HUD Concepts — Inventory and Interaction Clarity

**Date:** 26 December 2026  
**Status:** Design proposals only. No implementation, art production, runtime behavior or testing is authorized by this document.  
**Series:** HUD-47–HUD-54  
**Relationship:** Continues the HUD concept series with a focused pass on item decisions and interaction commitments. These concepts clarify existing approved rules; they do not add inventory mechanics.

## Design thesis

Inventory decisions become frustrating when the interface hides consequences until after commitment. Show the relevant comparison, cost, destination and failure reason before the player acts. Keep the world visible, avoid modal interruptions for routine actions, and never promise an outcome that authoritative game state has not confirmed.

## HUD-47 — Pickup Replacement Preview

**Player question:** What will I give up if I take this item?

- When a pickup would replace, displace or prevent carrying an existing item under approved inventory rules, show a compact before/after comparison.
- Identify the exact affected slot or item and any known resource or objective consequence.
- Distinguish a guaranteed replacement from a conditional or server-validated outcome.
- Do not invent item value scores or recommend a choice as objectively best.
- **Acceptance:** the preview matches the actual transaction rules and disappears if the pickup or inventory state changes.

## HUD-48 — Inventory Capacity Explanation

**Player question:** Why can I not carry this, and what would make room?

- Explain the specific approved constraint: capacity, slot type, stack limit, state restriction or other defined rule.
- Where supported, identify the smallest relevant change that could make the action possible, without automatically performing it.
- Distinguish full, incompatible, locked, unavailable and unknown states.
- Avoid displaying hidden capacity rules or future unlocks the player is not entitled to know.
- **Acceptance:** every explanation corresponds to a real validation reason; unknown reasons remain explicitly unknown.

## HUD-49 — Item Compatibility Inspector

**Player question:** What can this item be used with?

- On demand, show approved compatibility relationships for the selected item and currently known equipment or interaction targets.
- Separate compatible, incompatible and not-yet-verified combinations.
- Explain requirements in plain language where the rules are known.
- Do not imply crafting, upgrades, synergies or item effects that are not part of approved design.
- **Acceptance:** compatibility is derived from the authoritative item-rule catalog and does not reveal undiscovered recipes or hidden systems.

## HUD-50 — Quick-Action Commitment Preview

**Player question:** What exactly will this quick action consume or change?

- Before an irreversible or resource-consuming quick action, show the item/action name and the known commitment.
- Keep routine, reversible actions fast; reserve confirmation for meaningful cost or risk as defined by the game.
- Clearly distinguish preview, submitted, accepted and completed states.
- Prevent repeated input from creating duplicate transactions where the action contract supports idempotency.
- **Acceptance:** the preview never reports a completed effect before authoritative confirmation and does not add unnecessary confirmation friction.

## HUD-51 — Stack Operation Preview

**Player question:** How will splitting, combining or moving this stack change my inventory?

- If stack operations exist in the approved inventory model, show source, destination and resulting quantities before commit.
- Validate limits and destination compatibility before presenting a commit-ready action.
- Preserve the original state when an operation is rejected or interrupted.
- If stack operations are not part of the approved game, omit this HUD concept rather than adding the mechanic.
- **Acceptance:** displayed quantities reconcile with the authoritative transaction result, including rejection and retry cases.

## HUD-52 — Interaction Blocker Explanation

**Player question:** Why did this interaction stop or fail?

- Give a short, actionable reason for a failed or interrupted interaction when the authoritative system supplies one.
- Separate player-correctable blockers from server, network or world-state uncertainty.
- Offer a next step only when it is safe and supported, such as repositioning or waiting for a state change.
- Do not expose internal validation codes, anti-cheat signals or hidden world state.
- **Acceptance:** messages are specific enough to help, but never guess at a cause when the result is unknown.

## HUD-53 — Item Source and Ownership Context

**Player question:** Where did this item come from, and what rules apply to it?

- Where provenance matters under approved game rules, show concise context such as personally carried, team-shared, objective-issued or temporary.
- Explain any actual transfer, return or use restriction before the player commits an action.
- Keep provenance private where disclosure would expose another player's protected information.
- Do not create ownership, theft, trading or persistence mechanics through interface language alone.
- **Acceptance:** labels match the authoritative ownership/permission model and remain accurate after transfers or reconnects.

## HUD-54 — Contextual Control Hint

**Player question:** What input can I use here, and what will it do?

- Show the relevant control for the current focused object and active input method.
- Describe the result in a verb-first phrase, such as “Hold to inspect” only if that exact action exists.
- Update when focus, input method, accessibility remapping or action availability changes.
- Avoid displaying every possible control at once; prioritize the next useful action and allow optional detail.
- **Acceptance:** hints match the active input bindings and action state, including remapped controls and touch/gamepad layouts.

## Shared interaction and data rules

1. **Preview is not confirmation:** clearly distinguish a proposed transaction from a server-accepted or completed one.
2. **One source of truth:** item definitions, stack limits, compatibility, capacity, ownership and action eligibility must come from approved authoritative contracts.
3. **Explain, do not invent:** if a failure reason or item property is unavailable, say so or omit it.
4. **Protect commitment:** irreversible or costly actions need proportionate clarity, not blanket confirmation dialogs.
5. **Handle stale state:** invalidate previews when the item, inventory, target, permissions or match state changes.
6. **Accessible controls:** pair icons with text, support text scaling and remapped inputs, and never rely on color alone.
7. **Cross-device parity:** preserve the same information and outcomes across touch, controller and keyboard/mouse, adapting the control presentation.
8. **Privacy and fairness:** never expose another player's protected inventory, ownership history or hidden item information.

## Review priority

| Priority | Concepts | Rationale |
|---|---|---|
| P0 | HUD-47, HUD-50, HUD-52 | Prevent surprising replacements, costly duplicate actions and opaque failures. |
| P1 | HUD-48, HUD-54 | Make capacity and available controls understandable across devices. |
| P2 | HUD-49, HUD-51, HUD-53 | Add item context only where the approved inventory model supports it. |

## Dependencies and open decisions

- Which inventory slots, capacities, stack operations and replacement rules are actually approved?
- Which quick actions are irreversible, resource-consuming or idempotent?
- Which transaction outcomes and failure reasons are available to the client?
- Does the item model define compatibility, provenance or ownership restrictions?
- Which controls and remapping semantics are defined for each supported input method?
- What information may be shown about team-shared or temporarily issued items?

Resolve these against approved game design and server/client contracts. Do not fill gaps with assumptions. Concepts HUD-49, HUD-51 and HUD-53 are conditional and must be omitted if their underlying mechanics do not exist.

## Explicit non-goals

- No new inventory, crafting, trading, ownership, item-effect, stack or quick-action mechanics.
- No new item scores, rarity tiers, hidden recipes or monetization prompts.
- No implementation, scripts, assets, mockups, animations, sound files or tests.
- No claims of measured usability, retention lift or player preference.

## Definition of done

- Eight distinct player questions and interface responses documented.
- Preview, validation, commitment and outcome states distinguished.
- Authoritative data, privacy and stale-state requirements specified.
- Cross-device and accessibility considerations included.
- Conditional concepts and unresolved dependencies made explicit.
- Navigation index updated.
