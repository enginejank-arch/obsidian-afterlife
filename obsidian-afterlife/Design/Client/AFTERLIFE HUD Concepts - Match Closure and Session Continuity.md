# AFTERLIFE HUD Concepts — Match Closure and Session Continuity

**Date:** 26 December 2026  
**Status:** Design proposals only. No implementation, art production, runtime behavior or testing is authorized by this document.  
**Series:** HUD-55–HUD-62  
**Relationship:** Extends the existing results, reward, reconnect and party concepts with clearer end-of-match transitions. These proposals clarify approved outcomes and choices; they do not add progression, reward, matchmaking or social mechanics.

## Design thesis

The final moments of a match should resolve cleanly. Players need to understand what concluded, what has been saved, what remains pending and what happens if they continue or leave. The interface should never disguise a failed save as a reward, turn a social choice into an accidental commitment or make a player guess where a button will send them.

## HUD-55 — Reward Delivery Status

**Player question:** Was my earned reward recorded, and is anything still pending?

- Present each approved reward category with a clear state: earned, saving, applied, pending, unavailable or failed.
- Separate match outcome from reward delivery; a completed match does not imply a completed persistence operation.
- When a retry or later reconciliation is supported, explain the safe next step without encouraging duplicate claims.
- Do not invent reward amounts, currencies, bonuses or guarantees.
- **Acceptance:** player-facing reward state agrees with the authoritative result and persistence receipt; unresolved delivery remains visibly unresolved.

## HUD-56 — Progression Change Explanation

**Player question:** What changed in my progression because of this match?

- Summarize only approved progression fields that actually changed.
- Show before/after values or a concise delta when both values are authoritative and safe to display.
- Distinguish confirmed updates from pending writes and unavailable profile data.
- Avoid comparative rank, performance grading or implied unlocks unless those systems are approved.
- **Acceptance:** every displayed change reconciles with the persisted player record; missing data is not replaced with a guessed value.

## HUD-57 — Match Outcome Rule Receipt

**Player question:** Why was this match outcome assigned?

- Give a concise explanation based on the approved outcome policy and the final authoritative match result.
- Distinguish the result itself from reward eligibility, disconnect handling and any separate progression effects.
- Where a policy version or special resolution rule affects the result, present a player-readable explanation rather than internal implementation details.
- Do not expose private teammate data or speculate about intent, blame or disputed events.
- **Acceptance:** explanation matches the final result tuple and approved policy; ambiguous or incomplete outcomes are labeled unresolved.

## HUD-58 — Leave Destination Preview

**Player question:** Where will I go if I leave this screen or match?

- Label each available exit/continue action with its actual destination, such as return to lobby or return to the current hub, only where those destinations are defined.
- Explain any known consequence for party membership or pending operations before the player commits.
- Distinguish “leave match,” “leave party” and “close interface” when those are separate actions.
- Do not promise a destination while teleport or routing status is unknown.
- **Acceptance:** the destination label matches the server-authorized routing result; uncertain routing is shown as pending or unavailable.

## HUD-59 — Party Continuation Consent

**Player question:** Who is choosing to stay together after this match?

- Show explicit, individual consent states for any approved party-continuation flow.
- Make accept, decline, pending and unavailable states distinct.
- Never infer consent from silence, remaining on the screen or a previous match choice.
- Respect party privacy and avoid publicly shaming players who decline.
- **Acceptance:** no player is enrolled in a continued party/session without the required explicit action and authoritative confirmation.

## HUD-60 — Rematch Readiness Summary

**Player question:** Is another match actually ready to begin?

- If rematch or ready-up is an approved flow, show each required participant's current readiness state and the exact action still needed.
- Distinguish player readiness from server admission, matchmaking availability and match creation.
- Expire stale readiness when the party, queue or match context changes.
- Do not imply a rematch is guaranteed merely because all visible players are ready.
- **Acceptance:** the summary mirrors the authoritative readiness/admission state and never starts or commits a match through passive presence.

## HUD-61 — Post-Match Report Receipt

**Player question:** Was my report or feedback submission received?

- For supported report/feedback actions, show submitted, received, pending or failed states.
- Explain what information was submitted in player-readable terms, without exposing private moderation workflows or another player's report history.
- Provide a safe retry path only when duplicate submissions are handled or clearly identified.
- Never promise a moderation outcome, response time or sanction.
- **Acceptance:** receipt state reflects the actual service response; submission is never presented as proof of investigation or enforcement.

## HUD-62 — Session Continuity Snapshot

**Player question:** What important context should I know before continuing?

- On return to a lobby or hub, provide a short, optional summary of confirmed session facts that remain relevant: match completed, reward status, party state and any pending transition.
- Prioritize unresolved items and the next available action; omit details that no longer affect the player.
- Keep this distinct from a full match debrief or event timeline.
- Clear or refresh the snapshot when its underlying state changes; never present stale match state as current.
- **Acceptance:** snapshot entries are traceable to current authoritative state and disappear when resolved or no longer relevant.

## Shared interaction and data rules

1. **Outcome versus delivery:** match completion, reward eligibility, reward persistence and progression updates are separate states.
2. **No false success:** do not show a reward, report, party change, teleport or rematch as complete before its authoritative confirmation.
3. **Explicit consent:** social continuation and other player commitments require the defined affirmative action.
4. **Honest routing:** show destinations only when the routing contract can support them; otherwise show pending or unavailable.
5. **Idempotent recovery:** retries for rewards, reports and transitions must follow the underlying service contract and avoid duplicate effects.
6. **Privacy:** reveal only the current player's permitted result and party information; do not expose private moderation or teammate account details.
7. **Accessibility:** use text and shape as well as color; preserve focus order, screen-reader descriptions, scaling and reduced-motion behavior.
8. **Cross-device parity:** every decision remains reachable and understandable on touch, controller and keyboard/mouse.

## Review priority

| Priority | Concepts | Rationale |
|---|---|---|
| P0 | HUD-55, HUD-58, HUD-59 | Protect reward truth, safe exit expectations and explicit social consent. |
| P1 | HUD-56, HUD-57, HUD-60 | Explain progression/outcome and separate readiness from actual admission. |
| P2 | HUD-61, HUD-62 | Improve report confidence and continuity when the required services and states exist. |

## Dependencies and open decisions

- Which reward and progression fields are approved for player-facing display?
- What persistence receipts and retry semantics are available to the client?
- Which outcome-policy reasons are safe and meaningful to explain?
- What destinations and party consequences are defined by the routing contract?
- Does the approved product include explicit party continuation or rematch flows?
- Which report/feedback service states can be returned to the player?
- Which session facts remain relevant after returning to the hub?

Resolve each dependency against approved game design and authoritative server/service contracts. If a referenced flow or field does not exist, omit the concept rather than creating the underlying mechanic.

## Explicit non-goals

- No new rewards, currencies, progression tracks, matchmaking, rematch, party, moderation or reporting mechanics.
- No automatic party enrollment, rematch start, report escalation or reward retry outside approved contracts.
- No implementation, scripts, assets, mockups, animations, sound files or tests.
- No claims of measured usability, retention lift or player preference.

## Definition of done

- Eight distinct post-match player questions and interface responses documented.
- Match result, reward delivery, persistence and progression states kept separate.
- Consent, privacy, routing and failure behavior specified.
- Cross-device and accessibility considerations included.
- Conditional dependencies and unresolved decisions made explicit.
- Navigation index updated.
