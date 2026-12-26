# AFTERLIFE HUD Concepts — Field Intelligence and Moment-to-Moment Clarity

**Date:** 26 December 2026  
**Status:** New design proposals for owner review; not approved implementation.  
**Extends:** [[AFTERLIFE HUD Design System and Screen Concepts]] and [[AFTERLIFE HUD Screen Concepts Expansion]].  
**Boundary:** Vault documentation only. No images, UI assets, code, Studio work, tests, playtests or deployment.

## 1. Purpose

HUD-01 through HUD-14 establish the core match, lobby, recovery and result surfaces. This pack explores the quieter, moment-to-moment information problems that remain: how to read environmental evidence, understand personal exposure, manage limited carried resources, coordinate without voice, and recognize an extraction opportunity without revealing hidden information.

These are proposals, not claims that every listed mechanic exists. Each concept is conditional on the corresponding gameplay rule and authoritative data contract being approved.

## 2. New concepts

### HUD-15 — Environmental Evidence Reader
**Priority:** P1 · **Context:** Investigation and environmental discovery

**Player promise:** understand what an inspected clue means and what it does not prove.

**Composition**
- A compact world-anchored discovery marker appears only after the player legitimately perceives or inspects the clue.
- A short label identifies the evidence category, not an unsupported conclusion.
- Optional detail card opens on deliberate interaction and contains the clue description, inspection state and any explicitly authored connection to an objective.
- Previously inspected clues move into a small journal index; no permanent trail of floating markers remains in the world.

**Behavior and fairness**
- Separate Seen, Inspecting, Recorded and Unavailable states.
- Do not infer a culprit, threat location, route or solution from ambiguous evidence.
- Clue visibility and detail follow server-approved discovery permissions.
- If the evidence record cannot be confirmed, show a neutral pending state rather than awarding journal completion.

**Acceptance questions**
- Can a player distinguish an observation from an interpretation?
- Does the UI avoid revealing information the character has not discovered?
- Can the clue be understood without relying on color or audio alone?

### HUD-16 — Noise and Exposure Feedback
**Priority:** P0 if noise/exposure is a defined stealth mechanic · **Context:** Movement, actions and concealment

**Player promise:** understand when an action creates a meaningful exposure risk without receiving an unfair threat locator.

**Composition**
- A small personal feedback cue appears only when the player's own action changes an approved noise/exposure state.
- Use a short verb or category such as Quiet, Noticeable or Loud only if those categories exist in the game rules.
- The cue settles quickly and does not become a persistent meter unless players can make meaningful decisions from a measured value.
- No direction arrow, exact radius, enemy distance or hidden listener indicator.

**Behavior and fairness**
- The client may acknowledge the local action, but the authoritative exposure result comes from the server.
- Do not imply that an enemy heard the sound unless the game explicitly confirms that information is revealable.
- Distinguish action-generated noise from environmental ambience.
- Reduced-motion and visual-only alternatives must preserve the same meaning.

**Acceptance questions**
- Does the cue teach controllable behavior without exposing hidden enemy state?
- Is the distinction between sound produced and sound detected unambiguous?

### HUD-17 — Hazard Forecast and Safe-Window Cue
**Priority:** P0 when a timed environmental hazard exists · **Context:** Map hazards and changing conditions

**Player promise:** recognize an approaching environmental change and the currently confirmed response window.

**Composition**
- A restrained phase label near the objective/phase region.
- A short plain-language description of the hazard state.
- A countdown or duration appears only when the server provides a real authoritative deadline and the value is useful.
- A safe-window cue identifies a confirmed opportunity, not a guarantee that the route is free of other threats.

**Behavior and fairness**
- States: Stable, Warning, Active, Receding, Unknown.
- Never manufacture a timer from local animation or estimate.
- On stale data, replace the value with Updating rather than continuing a misleading countdown.
- Map-specific environmental presentation remains subordinate to world readability.

**Acceptance questions**
- Can players tell warning from active danger?
- Does a stale or interrupted connection avoid showing an expired or fabricated safe window?

### HUD-18 — Carry Loadout and Quick-Use Confirmation
**Priority:** P1 · **Context:** Limited carried items and consumables

**Player promise:** know what is carried, what can be used now and whether a use request succeeded.

**Composition**
- A compact carried-item strip shows only currently equipped or quick-access items.
- Each item displays a clear count only when stack counts are part of the authoritative inventory model.
- Selection focus is distinct from activation.
- A small operation confirmation appears beside the selected slot: Pending, Used, Rejected or Unknown.
- Full inventory details remain in the dedicated inventory surface rather than expanding the match HUD.

**Behavior and fairness**
- Selection is a local presentation state; ownership, quantity, costs and consumption are server-authoritative.
- A request does not decrement the displayed count as confirmed until the authoritative result arrives.
- Retry behavior reuses the same operation identity for the same pending action.
- Empty, unavailable, cooldown and rejected states have different labels.

**Acceptance questions**
- Can a player distinguish selecting an item from successfully using it?
- Are item counts consistent after latency, rejection and reconnect?

### HUD-19 — Nonverbal Team Ping and Acknowledgement
**Priority:** P1 · **Context:** Team coordination without voice chat

**Player promise:** communicate a useful team intention with a small, readable signal.

**Composition**
- A bounded radial or directional selection of approved ping categories, if team pings are part of the product rules.
- Categories should be action-oriented and limited, for example: Look, Regroup, Help or Objective.
- World pings are short-lived, clearly attributed and visually distinct from threats, clues and objective markers.
- Acknowledgement is a compact response state, not a chat-like conversation thread.

**Behavior and safety**
- Rate-limit repeated pings and prevent screen-filling spam.
- Respect mute, block, privacy and player-safety settings.
- Do not allow free-form text or arbitrary image content through this surface.
- A ping is player intent, not authoritative proof that a location is safe or an objective is valid.
- If the feature is not approved, do not show dormant controls or imply availability.

**Acceptance questions**
- Can teammates understand the ping without voice?
- Can players mute or ignore pings without losing essential match information?
- Are pings distinguishable from genuine game-world signals?

### HUD-20 — Escape Route Commitment and Confirmation
**Priority:** P0 if individual or team escape has a defined commitment flow · **Context:** Escape objective

**Player promise:** know whether an escape route is available, being attempted, confirmed or no longer valid.

**Composition**
- A compact route state near the active objective.
- Show only routes the player has legitimately discovered or that the rules explicitly reveal.
- Use distinct states: Unknown, Discovered, Available, Attempting, Confirmed, Closed.
- If multiple routes exist, identify them with stable names/icons rather than color alone.
- Keep route detail on demand; the active match HUD shows only the current actionable route.

**Behavior and fairness**
- Route discovery and eligibility follow the authoritative map/objective state.
- A submitted escape action is Pending until server confirmation.
- Do not show an escaped result based only on a local animation, proximity or timer.
- Individual escape and team escape must not be conflated; labels reflect the actual outcome contract.

**Acceptance questions**
- Can a player distinguish reaching an exit from successfully escaping?
- Does the UI clearly communicate when a route closes or becomes invalid?

### HUD-21 — Personal Condition Change Ledger
**Priority:** P1 · **Context:** Health/status effects, only where defined

**Player promise:** understand a meaningful change to personal condition and its immediate gameplay implication.

**Composition**
- A compact status row shows only active, player-relevant conditions.
- Each condition has an icon, plain-language label and optional duration only if duration is authoritative and gameplay-relevant.
- New or removed conditions briefly receive a change cue, then return to a calm persistent state.
- Detailed descriptions are available on deliberate focus/selection.

**Behavior and accessibility**
- Never invent medical-sounding labels for abstract game effects; use the approved game vocabulary.
- Distinguish active, expiring, cleared and unknown states.
- Do not rely on screen tint, blur, vignette or camera effects as the only indicator.
- Avoid stigmatizing or shaming presentation of player condition.

**Acceptance questions**
- Can players identify the effect and its consequence at phone scale?
- Does reduced-effects mode retain the same information?

### HUD-22 — Reconnect Reconciliation Summary
**Priority:** P0 · **Context:** Return after temporary connection loss

**Player promise:** understand what state was restored and whether any action needs attention after reconnecting.

**Composition**
- A temporary reconciliation panel lists only meaningful differences since the last confirmed snapshot.
- Sections: Match State, Personal State, Pending Actions.
- Each line uses Confirmed, Still Pending, Not Applied or Needs Attention.
- A single dismiss action returns focus to the active match HUD; critical unresolved state remains visible in a compact status line.

**Behavior**
- Reconciliation compares server-confirmed state with the client's last acknowledged revision.
- Do not replay success animations for actions already confirmed before disconnect.
- Unknown outcomes remain explicitly unknown until resolved; never assume an item was consumed or a reward granted.
- The panel must not reveal private teammate information acquired while disconnected.
- If reconciliation cannot complete, preserve a safe reconnect state and provide the approved recovery path.

**Acceptance questions**
- Can a returning player tell what persisted and what did not?
- Are duplicate actions prevented when the previous outcome is unknown?
- Does the summary avoid exposing data outside the player's permission scope?

## 3. Cross-concept state vocabulary

| State | Meaning | Presentation rule |
|---|---|---|
| Available | Action/state is currently valid | Clear verb or status label |
| Pending | Request submitted; outcome not yet confirmed | Neutral motion, no success styling |
| Confirmed | Authoritative result received | Stable confirmation |
| Rejected | Authoritative result denied | Concise reason when safe |
| Stale | Displayed snapshot is older than accepted state | Mark value stale; do not present as current |
| Unknown | Outcome cannot yet be established | Preserve uncertainty; offer only approved recovery |
| Unavailable | Feature/state is not currently usable | Explain only when reason is known |

The same state must retain the same semantic meaning across all HUD concepts. Color is supplementary, never the only cue.

## 4. Cross-device and accessibility notes

- Mobile: keep frequent actions in reachable zones and avoid overlaying movement/camera controls. Prefer fewer persistent elements over shrinking type.
- Gamepad: provide deterministic focus order, visible focus and a reliable close/back route.
- Keyboard/mouse: use active remapped bindings and do not require hover to reveal essential information.
- Text scaling and localization must not hide state labels or action verbs.
- Reduced motion, high contrast, color-vision support and captions/visual equivalents must preserve the same information.
- Every transient alert must have a sensible duration and must not obscure critical world action.
- All pings, prompts and status rows need non-color distinctions.

## 5. Data authority and privacy gates

Before any concept is approved for implementation:
1. Identify the exact authoritative snapshot/event field for every displayed gameplay fact.
2. Define revision ordering and stale-snapshot behavior.
3. Define operation identity and retry semantics for every submitted action.
4. Specify which role/player permissions allow each clue, route, teammate status or hazard detail to be displayed.
5. Separate client-only focus/selection from server-owned ownership, progress, timing, exposure, escape and outcome.
6. Define privacy, mute, block and rate-limit behavior for social signals.
7. Document the unknown/recovery path; do not replace missing information with a guessed value.

## 6. Suggested design review order

| Order | Concept | Why review it now |
|---|---|---|
| 1 | HUD-16 Noise and Exposure Feedback | High fairness sensitivity; must avoid hidden-threat disclosure |
| 2 | HUD-17 Hazard Forecast | Prevents fabricated timers and unclear hazard phases |
| 3 | HUD-20 Escape Route Commitment | Clarifies route discovery versus confirmed escape |
| 4 | HUD-22 Reconnect Reconciliation | Protects trust after interrupted actions |
| 5 | HUD-18 Carry Loadout | Clarifies selection, use and authoritative inventory |
| 6 | HUD-15 Environmental Evidence Reader | Supports discovery without leaking conclusions |
| 7 | HUD-19 Team Ping | Requires moderation, privacy and fairness review |
| 8 | HUD-21 Condition Change Ledger | Requires final approved condition vocabulary |

## 7. Owner decisions required

- Which stealth/noise categories are actually present and revealable to the acting player?
- Which hazards have authoritative deadlines or safe windows?
- Are individual escape and team escape both supported, and what are their exact states?
- Which inventory items are quick-use eligible?
- Are nonverbal team pings in scope for the first release?
- Which conditions have approved player-facing names and durations?
- What reconnect reconciliation fields are safe and available to each player?

**Truth status:** eight design proposals only. No feature existence is assumed, no owner approval is implied, and no implementation, testing or runtime verification has occurred.
