# AFTERLIFE — Research-to-Product Hypothesis Matrix and Deferred Design Priorities

Date: 2026-12-26  
Research basis: GitHub repository research documents 08–12 and the current V1 scope/gate documents.  
Mode: Design synthesis only; no external links opened in this pass.  
Status: Proposed hypotheses; none approved for implementation.

## Evidence boundary

The game repository contains an expanding research library:

- Research/08: source inventory, metric caveats, and citation hygiene.
- Research/09: future prototype, playtest, retention, acquisition, and launch measurement framework.
- Research/10: 2018–2026 Roblox/TikTok timeline and platform-scale figures.
- Research/11: retention definitions, illustrative benchmark explanation, operating model, and discovery-measurement break.
- Research/12: 100 trend, product, monetization, and distribution hypotheses.

This pass inspected those documents through GitHub but did not open their external sources. Their linked figures and policy claims remain source-listed rather than independently retrieved or cross-checked here. The numerical examples in these documents must not be treated as validated Afterlife targets.

## Product context used for design mapping

Current documented V1 concept:

- 8–12 player asymmetric matches.
- One player-controlled threat and multiple survivors.
- Forgotten Valley with the Disaster Controller and Hollow Forest with the Warden.
- Waiting Room, public/private lobby, map vote, reserved-server transfer, role assignment, objectives, escape, match results, and return flow.
- Mobile and PC support.
- Cosmetic-first monetization; no paid combat power or match advantage.

The current source/integration matrix records important V1 systems and assets as missing or unintegrated. This document does not imply those systems are complete.

## Priority matrix

| Priority | Product hypothesis | AFTERLIFE application | Evidence needed later | Gate / constraint |
|---|---|---|---|---|
| P0 | The core fantasy must be legible immediately | Communicate asymmetric roles, the threat objective, survivor objective, and win condition before a player enters a match | Authorized human comprehension and first-session observation | Design only now; no test |
| P0 | First-session friction can undermine retention | Make lobby entry, role explanation, spawn orientation, first objective, and escape path understandable | Authorized onboarding funnel and confusion observations | Depends on integrated maps/UI |
| P0 | Match completion must create a clear next action | Results, role recap, rematch/return, and party continuity should have explicit states | Later completion and return cohorts | Do not add new queue behavior without scope approval |
| P1 | Mobile-first interaction is essential to reach broad Roblox audiences | Prioritize readable touch targets, camera/control clarity, low-clutter HUD, and mobile-safe interaction distances | Current platform cohort data plus authorized device-specific observation | Mobile and PC both remain required |
| P1 | Asymmetric play can create naturally shareable moments | Highlight threat reveal, coordinated rescue, objective completion, escape, and close outcomes | Consent-based creator/player feedback and content performance | Capture/share is future design only; protect privacy |
| P1 | Social continuity may improve repeat play | Preserve private-group continuity, party identity, and post-match regrouping where already in approved scope | Party vs solo retention cohorts | Must not weaken transfer, roster, or lobby consistency |
| P1 | Progression needs meaningful long-term goals | Separate match resources, persistent progression, home inventory, platform entitlements, and settlement ledgers | Cohort progression and economy telemetry | No cross-ledger conversion without explicit rules |
| P1 | Cosmetic identity is the safest initial monetization direction | Home themes, character/threat appearances, emotes, banners, and profile presentation | Purchase conversion, purchaser retention, support/refund signals | No real catalog until approved SKUs/IDs and fulfillment gates |
| P2 | Creator distribution should amplify a proven experience | Use accurate gameplay clips, repeatable challenge prompts, creator-hosted events, and update demonstrations | Acquisition-source retention and cohort quality | Deferred until retention and operations are ready |
| P2 | Sustainable live operations beat unsustainable promises | Prefer a realistic content cadence, map variants, curated modifiers, and clear changelogs | Team capacity and post-release cohort behavior | Do not promise a fixed cadence before capacity exists |
| P2 | Accessibility and low-bandwidth support widen usability | Scalable text, contrast, audio alternatives, input presets, and reduced-effect settings | Authorized accessibility/device review | Design requirements before implementation |

## AFTERLIFE-specific design hypotheses

### 1. Two distinct threat fantasies, one consistent rules language

The Warden and Disaster Controller should feel different in presentation and map interaction, but players should learn a common match grammar: role assignment, threat pressure, survivor preparation, objectives, escape, and result. This reduces the cost of learning the second map without flattening the identity of either threat.

**Deferred design work:** create a role comparison sheet with each role's fantasy, first action, pressure loop, counterplay, win condition, and accessibility risks. No abilities or balance values are approved by this document.

### 2. Make survivor teamwork visible without turning it into a grind

Survivor cooperation should be understandable through shared objective state, rescue/assist recognition, and clear escape progress. Avoid hidden contribution formulas or reward rules that encourage players to abandon team objectives for individual farming.

**Deferred design work:** define a transparent contribution vocabulary and map each signal to a possible result-screen explanation. Reward amounts remain blocked on approved RewardPolicy.

### 3. Treat the match result as a social and learning artifact

A result should communicate outcome, role, completed objectives, team contribution, and the next available action. A privacy-safe recap may later help players explain memorable rounds to friends or creators.

**Deferred design work:** specify the result data contract, privacy fields, consent requirements, and retention period before designing share/export behavior.

### 4. Protect trust in the economy

Keep match resources temporary unless an explicit conversion rule exists. Persistent currency, home inventory, platform entitlements, and match settlement need distinct ownership and auditable transaction identities. Purchases must never bypass match objectives or create competitive power.

**Deferred design work:** maintain SKU-level policy classification, grant schema version, receipt fingerprint, refund/support handling, and entitlement expiry semantics.

### 5. Treat acquisition as a downstream gate

Do not scale TikTok or creator promotion based on views alone. A clip that attracts the wrong audience can increase visits while harming first-play bounce and retention. Every future campaign should be evaluated by the quality of the cohort it brings, not raw reach.

**Deferred design work:** define a campaign attribution plan and content accuracy checklist. Execution is deferred until V1 operational and retention gates are met.

## Research quality and open questions

1. Which of the linked 2026 Roblox metrics are annual averages, quarter averages, Replay windows, or sampled monthly behaviors? Keep each source definition separate.
2. Confirm the exact D7 cohort-day definition from current Creator Hub documentation before using it in a KPI dashboard.
3. Reconcile the October 2026 discovery instrumentation break before comparing historical play-through trends.
4. Validate the cited 2025 platform/device mix against the exact annual-report table and its population.
5. Re-check monetization policy, regional pricing, subscription, and Creator Rewards eligibility before any SKU or revenue forecast.
6. Separate official platform data, third-party analysis, project hypotheses, and future targets in every research table.

## Deferred decision record

- No new gameplay mechanic is approved.
- No map, objective, role ability, reward amount, or monetization SKU is approved.
- No testing, Studio, simulation, playtesting, publishing, or deployment is authorized.
- Research/09 remains a future playtest/measurement framework only.
- Human playtesting remains gated behind the user's requirement for a fully functional, operational, monetized V1 and explicit authorization.

## Status

Design synthesis only. All hypotheses are Proposed / Unapproved / Unverified. No game source changed. V1 remains incomplete, operationally unverified, and not monetized.
