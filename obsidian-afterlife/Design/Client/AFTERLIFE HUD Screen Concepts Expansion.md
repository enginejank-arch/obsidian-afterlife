# AFTERLIFE HUD Screen Concepts Expansion

**Date:** 26 December 2026  
**Status:** New design proposals for owner review; not approved implementation.  
**Scope:** Additional HUD compositions and interaction states that extend the existing [[AFTERLIFE HUD Design System and Screen Concepts]].  
**Boundary:** Documentation only. No images, UI assets, code, Studio work, tests, playtests or deployment created.

## 1. Design direction

The first HUD specification defines the shared in-match language and six foundational concepts. This expansion adds screen-specific compositions for the moments around and between those core HUD states. The goal is continuity: a player should understand where they are, what is happening, what is safe to do next and whether the system has accepted their action.

Keep the AFTERLIFE identity cinematic, restrained and readable. Use the environment as the primary spectacle. HUD elements should appear only when they help a decision, confirm a state or explain a transition.

## 2. New HUD concepts

### HUD-07 — Match Lobby and Ready State
**Priority:** P0 · **Context:** Pre-match / party staging

**Purpose:** Make party composition, readiness and match launch state immediately understandable.

**Composition**
- Top: experience/map identity and current staging state.
- Center: party lineup with player display names and clear Ready / Not Ready / Connecting states.
- Side panel: concise map or mode briefing, limited to information that affects preparation.
- Bottom: primary ready action and secondary leave/return action, with active input glyphs.
- Small status line: matchmaking or server transition state when applicable.

**State behavior**
- Ready action becomes Pending immediately after submission, then changes only on authoritative acknowledgement.
- A disconnected or loading player is labeled accurately, never silently counted as ready.
- If party membership changes, announce the change once and update the lineup.
- Countdown appears only when the server has actually started one; cancel or pause states must be explicit.

**Avoid**
- Fake player counts, invented matchmaking estimates, pressure countdowns that do not reflect server state, and purchase prompts in the primary action lane.

### HUD-08 — Match Entry and Loading Continuity
**Priority:** P0 · **Context:** Teleport / match initialization

**Purpose:** Preserve trust during loading and prevent players from mistaking a delayed transition for a failed match.

**Composition**
- One clear status phrase: Preparing, Joining, Loading, Reconnecting or Returning.
- A quiet progress indicator only when meaningful progress data exists. Otherwise use an indeterminate indicator.
- Map identity and one short contextual tip may appear as secondary content.
- Recovery action appears only when the system has a valid, supported recovery path.

**State behavior**
- Never invent a percentage from elapsed time.
- Preserve a correlation between the lobby request and destination match so retries do not create duplicate participation.
- If a transition fails, show a plain-language state and the next valid action.
- Do not show gameplay controls before the client is ready to accept them.

### HUD-09 — Downed, Rescue and Recovery State
**Priority:** P0 if this state exists in the approved rules · **Context:** Survivor critical state

**Purpose:** Explain the player's current condition and available choices without implying mechanics that are not approved.

**Composition**
- Dominant, calm state label with a concise description.
- If rescue is possible, show the valid rescue interaction and its progress only when the authoritative game state supports it.
- If self-recovery, spectating or another option exists, show only the currently valid option.
- Keep teammate context limited to actionable information.
- Keep the world visible enough for the player to understand nearby events.

**State behavior**
- Distinguish Downed, Being Rescued, Rescued, Eliminated and Spectating only if these are actual game states.
- Rescue progress must be server-derived; interrupted progress must resolve to the authoritative value.
- Do not display a timer unless a real, authoritative deadline exists.
- Critical state must have a non-color cue and a visual equivalent to any audio cue.

**Design guardrail:** This document does not define or authorize a downed, revive, bleed-out or respawn mechanic. It only specifies how an already-approved state could be communicated.

### HUD-10 — Spectator and Post-Elimination HUD
**Priority:** P1 · **Context:** Spectating / waiting for result

**Purpose:** Keep eliminated players oriented without leaking information that changes the match unfairly.

**Composition**
- Top: Spectating label and match phase.
- Main area: observed player identity only where spectator rules permit it.
- Bottom: previous/next target controls only if target cycling is supported.
- Side: minimal team outcome context, with no private values.
- Clear return/leave action when permitted.

**State behavior**
- Spectator permissions are enforced by the server; client UI does not decide what a spectator may see.
- Target changes show a brief identity confirmation.
- If a target becomes unavailable, return to a safe neutral spectator state.
- Do not reveal hidden positions, private inventory, secret objectives or role-only information.

### HUD-11 — Objective Detail and Multi-Step Progress
**Priority:** P1 · **Context:** Complex objective / interaction sequence

**Purpose:** Explain the next step in a multi-stage objective without turning the screen into a quest journal.

**Composition**
- Persistent compact objective title and one-line next action.
- Expandable detail panel for the full sequence, prerequisites and confirmed completed steps.
- Each step has a distinct Not Started / In Progress / Complete / Blocked state.
- The active step receives the strongest visual emphasis.
- Contextual interaction prompt remains attached to the relevant world object.

**State behavior**
- Only server-confirmed steps receive the Complete state.
- Blocked steps show a reason only when the reason is known and safe to disclose.
- Objective revisions replace stale text cleanly; old steps do not linger after a phase change.
- If objective data is unavailable, preserve the last confirmed state and mark it stale rather than presenting it as current.

### HUD-12 — Connection, Synchronization and Recovery HUD
**Priority:** P0 · **Context:** Network degradation / reconnect

**Purpose:** Make uncertainty visible and stop the HUD from presenting stale values as truth.

**Composition**
- Small persistent connection state only while degraded.
- Expanded explanation when the player needs to act: Reconnecting, Syncing match state, Waiting for server or Recovery available.
- Keep the last confirmed objective and phase visible but mark them as last confirmed.
- Disable or visually gate actions that cannot safely be submitted while disconnected.
- Provide a recovery action only when supported by the current session contract.

**State behavior**
- Distinguish temporary latency from a lost connection.
- Never animate a local prediction as confirmed server progress.
- Pending operations retain their operation identity during retry.
- On successful resynchronization, reconcile all displayed values before returning to normal HUD state.
- Do not clear a pending reward or interaction merely because the client timed out.

### HUD-13 — Settings and Accessibility Quick Panel
**Priority:** P1 · **Context:** In-match pause / settings

**Purpose:** Let players adjust comfort and readability without losing match context or accidentally triggering gameplay actions.

**Composition**
- Group controls by purpose: Readability, Motion, Audio, Controls and Interface.
- Include text/UI scale, high contrast, reduced motion, reduced effects, caption/visual cue options and audio levels where supported.
- Preview visual changes immediately when safe; persist settings through the approved settings path.
- Clear Apply / Reset / Close actions where the platform requires them.
- Show current input device and binding hints.

**State behavior**
- A changed setting is not labeled Saved until persistence confirms it.
- If settings are session-only, say so.
- Restore defaults requires deliberate confirmation.
- Panel focus is trapped appropriately while modal and returns to the invoking control when closed.

### HUD-14 — Objective and Interaction Failure Feedback
**Priority:** P0 · **Context:** Rejected action / invalid target / unavailable interaction

**Purpose:** Turn failure into understandable feedback instead of silence or misleading success effects.

**Composition**
- Small contextual message near the attempted action.
- One short reason, such as Out of range, Not available, Action interrupted or State changed.
- Optional next action only if the server or client contract knows a valid recovery step.
- No large modal for routine rejection.

**State behavior**
- Distinguish rejected, pending, interrupted and unknown outcomes.
- Rejection feedback is tied to the specific operation so late responses cannot overwrite a newer action.
- Rate-limit repeated identical messages without hiding a materially different reason.
- Never imply that a rejected action consumed a resource unless the authoritative transaction says it did.

## 3. Shared component inventory

| Component | Required states | Reuse |
|---|---|---|
| Status chip | Neutral, Pending, Confirmed, Stale, Error | Lobby, loading, connection, results |
| Action prompt | Available, Hold, Pending, Rejected, Blocked | Interaction, rescue, abilities |
| Progress ring/bar | Empty, Progress, Complete, Unknown | Objective, rescue, loading when measurable |
| Player status row | Ready, Connecting, Active, Downed/Eliminated only if defined | Lobby, team, spectator |
| Alert line | Info, Attention, Critical | Phase, hazard, connection |
| Expandable detail panel | Collapsed, Expanded, Focused, Disabled | Objectives, settings, team details |
| Input glyph | Keyboard, gamepad, touch, remapped | Every actionable prompt |

Components must share semantic state definitions. A green ring must not mean “ready” in one panel and “saving” in another without a text or icon distinction.

## 4. Transition map

- Lobby → Loading: server confirms match launch; lobby controls become inactive.
- Loading → In Match: destination session and initial authoritative snapshot are ready.
- In Match → Connection Degraded: stale-snapshot threshold or transport state triggers a connection banner.
- Connection Degraded → In Match: fresh snapshot reconciles state and clears stale markers.
- In Match → Critical Survivor State: only the approved server state triggers the dedicated HUD.
- Critical Survivor State → Active / Spectating / Results: transition follows the authoritative state machine, not local timer guesses.
- In Match → Results: immutable match outcome becomes available.
- Results → Lobby / Exit: explicit player action and supported return flow.

Invalid or unknown transitions must fail closed: preserve safe context, avoid false success, and present a recoverable state where possible.

## 5. Priority and prototype order

| Priority | Concept | Reason |
|---|---|---|
| P0 | HUD-07 Lobby and Ready | Prevents confusion before match start |
| P0 | HUD-08 Entry and Loading | Protects transition trust |
| P0 | HUD-12 Connection and Recovery | Prevents stale-state deception |
| P0 | HUD-14 Failure Feedback | Makes server-authoritative interactions understandable |
| P0* | HUD-09 Downed and Rescue | Only if the approved rules contain these states |
| P1 | HUD-11 Objective Detail | Helps with multi-step tasks |
| P1 | HUD-10 Spectator | Supports post-elimination continuity |
| P1 | HUD-13 Settings and Accessibility | Improves comfort and control |

Recommended design sequence: first map the actual client/server state transitions, then wireframe the P0 states, then validate mobile/controller/keyboard behavior, then review accessibility and failure cases. Do not design a timer, revive, spectate target or recovery button until its underlying gameplay/system contract is confirmed.

## 6. Quality gates

A concept is ready for implementation review only when:
1. Every displayed state maps to an approved authoritative state or a clearly labeled client-only presentation state.
2. Pending, confirmed, rejected, stale and unknown outcomes are visually distinct.
3. The next valid action is understandable without relying on color alone.
4. No HUD element exposes hidden information or changes gameplay fairness.
5. The layout survives phone safe areas, text scaling, localization and all supported input methods.
6. Reduced motion, high contrast and visual equivalents preserve the same information.
7. No loading percentage, countdown, reward, progress value or player status is fabricated.
8. The owner has approved the concept and its underlying gameplay rules.

## 7. Relationship to existing design

This is an additive concept pack. The canonical shared system, visual grammar, measurement plan and initial six concepts remain in [[AFTERLIFE HUD Design System and Screen Concepts]]. This document adds HUD-07 through HUD-14 and does not replace or silently revise the earlier specification.

**Truth status:** design proposals only. Not owner-approved, implemented, tested or runtime-verified.
