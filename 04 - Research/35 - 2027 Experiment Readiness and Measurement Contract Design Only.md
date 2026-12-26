# AFTERLIFE — 2027 Experiment Readiness and Measurement Contract (Design Only)

Date: 2026-12-26  
Game source baseline: `enginejank-arch/Afterlife` `main` at `ca949969718a2d8956d2b64d8e67f91367edcc75`  
Research reviewed: `Research/16 - December 2026 Cross-Platform Data Brief and 2027 Tests.md`, plus Research/09, 11, 13, 14 and 15.  
Status: Measurement/design specification only. No experiment, testing, telemetry implementation, or source modification.

## Executive summary

Research/16 proposes 12 experiments and a retention/economy dashboard. The title and content describe future experiments; they are not permission to run them. This document translates the ideas into a readiness contract and separates:

1. Product prerequisites.
2. Metric definitions and event ownership.
3. Experiment eligibility and safety guardrails.
4. Deferred decisions and evidence required before any future authorization.

The current V1 gate is not achieved. All experiment rows below are **Blocked / Not authorized**.

## 1. Product readiness precedes measurement

The first requirement is not an analytics dashboard. It is a stable, integrated, truthful product whose events have consistent meanings.

Current static repository state:
- 19 server service modules and two server bootstraps exist.
- Waiting Room composition exists in source.
- MatchPlace bootstrap remains admission/profile/receipt oriented; full gameplay composition is not established.
- MapLoader, ObjectiveService, MatchService, RewardService and MatchRuntimeService exist as source modules but are not all composed into a complete playable MatchPlace.
- Map templates and authored objective/resource/shelter assets are not tracked in the game repository.
- Survivor inventory/resources/crafting/construction/shelter systems, threat kits, client UI and accessibility implementations remain incomplete or unverified.
- RewardPolicy and DisconnectPolicy remain owner decisions.
- Real PlaceIds and product IDs are not configured; monetization catalog remains empty.

Therefore, no retention, onboarding, co-play, monetization, creator, or challenge experiment can be interpreted as a V1 result today.

## 2. Metric dictionary — future design contract

| Metric | Proposed definition | Required event/data | Common false positive |
|---|---|---|---|
| Qualified first session | A unique session reaches the first defined core-loop action after successful admission | Session ID, admission result, role, first meaningful action timestamp | Counting lobby entry or teleport arrival as gameplay |
| Core-loop activation | Player completes the first role-appropriate meaningful action | Role, objective/action ID, server-authoritative completion | Client-side button press without server acceptance |
| First-session completion | Session reaches a defined valid terminal state | Match ID, outcome, termination reason | Counting disconnect/teleport failure as completion |
| D1 retention | Player returns on the platform-defined next-day cohort window | Stable privacy-approved cohort key and session timestamps | Mixing rolling 24-hour return with calendar-day D1 |
| D2–7 / D8–28 | Distinct cohort windows per current Roblox definition | Cohort assignment, qualifying play day | Combining windows into one retention number |
| Play days | Distinct days with a qualifying experience session | Privacy-safe user cohort and event date | Treating repeated short reconnects as separate days |
| Successful friend join | Invited/party-linked player reaches the intended session | Party correlation, invite source, successful admission | Counting invite sent/clicked as a join |
| Intentional co-play | Players with a verified social relationship share a qualifying session | Party/friend relationship under platform policy, common session | Counting all players in one server as friends |
| Qualified creator visit | Visit linked to a campaign/creator attribution source that reaches the core loop | Campaign token, source, session, core-loop event | Raw view, click, or lobby arrival |
| Purchase conversion | Eligible unique users completing a successful purchase | SKU/catalog revision, receipt identity, fulfillment result | Prompt opened or purchase attempted |
| Payer retention | Purchasing cohort returns in later windows | Cohort, purchase timestamp, later qualifying sessions | Revenue rising while non-payer experience degrades |
| Safety/quality rate | Rate of disconnects, errors, reports, refunds, and support contacts per defined exposure | Sanitized incident category and exposure denominator | Raw count without population or denominator |

### Event ownership and authority

- Match and objective outcomes must be server-authoritative.
- Purchase fulfillment must be server-authoritative and tied to immutable catalog/grant identity.
- Client interaction is not proof of objective completion.
- A teleport callback is not proof of admission or match start.
- Platform analytics and internal game events may have different definitions; preserve them as separate fields.
- Do not collect chat, voice, raw account identifiers, or sensitive player data for campaign attribution unless a separate lawful, policy-compliant need and approved privacy design exists.

## 3. The 12 proposed experiments — readiness mapping

| # | Research 16 proposal | AFTERLIFE dependency | Status | Guardrail / precondition |
|---:|---|---|---|---|
| 1 | First 60-second playable payoff | MatchPlace composition, role UI, spawn/map content, core objective | Blocked | Must measure real gameplay, not lobby or loading time |
| 2 | Two-player join flow | Party/transfer lifecycle, roster integrity, admission | Blocked | Preserve roster and transfer idempotency; do not increase match-start failures |
| 3 | Daily rotating objective | Objective manifests, persistent schedule, authored content | Blocked | Avoid daily chore pressure; timezone and missed-day fairness |
| 4 | Weekly modifier | Versioned ruleset, map compatibility, reward policy | Blocked | Modifier must not corrupt objective or reward identity |
| 5 | Player challenge seed | Deterministic content/rules contract, abuse controls | Blocked | Seed validation, resource limits, reward isolation |
| 6 | Spectator-to-round transition | Spectator architecture, queue policy, hidden-information security | Blocked | Spectator must not leak threat/survivor state |
| 7 | Earned cosmetic display | Progression rules, inventory, catalog and UI | Blocked | Earnable/purchasable fairness and no false scarcity |
| 8 | TikTok searchable tutorial series | Shipped core loop, truthful capture, attribution policy | Blocked | Content must match live build; no misleading mechanics |
| 9 | YouTube creator playtest series | Complete V1, explicit playtest authorization, moderation | Blocked | User's human-playtest gate takes precedence; no creator playtest now |
| 10 | Short-form story arc | Canon/lore approval, stable content, consent and rights | Blocked | Clearly distinguish canon from creator theory |
| 11 | Cosmetic bundle clarity test | Approved SKU catalog, receipt integrity, refund/support operations | Blocked | No monetization tests before complete monetized V1 readiness and approval |
| 12 | Private-server group feature | Platform configuration, permissions, isolation, moderation | Blocked | Do not fragment matchmaking or expose reserved-server secrets |

## 4. Experiment protocol — future, gated, not active

When and only when the owner explicitly authorizes a future experiment after V1 readiness:

1. Record the product version, source commit, place version, configuration, map, and policy revisions.
2. State one falsifiable hypothesis and one primary metric.
3. Define the eligible population and exclusion rules before collecting data.
4. Define randomization and assignment persistence; do not allow players to switch groups to chase rewards.
5. Pre-register guardrails: disconnects, crashes, reports, refunds, latency, match completion, payer/non-payer retention.
6. Determine sample size and observation window from baseline variance; do not invent a fixed sample threshold.
7. Define stop conditions for safety, fairness, data quality, or severe negative outcomes.
8. Keep experiment assignment, exposure, and outcome events auditable.
9. Report effect size and uncertainty, not just a winner label.
10. Archive raw access under a privacy/retention policy and retain only the minimum necessary data.

No step in this protocol is being executed now.

## 5. Retention diagnosis tree

- **Low qualified first-session activation:** inspect promise mismatch, admission, controls, role clarity, spawn orientation, and first meaningful action.
- **Healthy activation, weak D1:** inspect whether the first session delivers the advertised fantasy and whether technical failures block completion.
- **Healthy D1, weak D2–7:** inspect objective variety, role balance, social continuity, and meaningful progression; avoid adding chores.
- **Healthy D7, weak D8–28:** inspect mastery, map variety, durable social rituals, content cadence, and endgame.
- **High content views, low qualified visits:** inspect creative-to-product mismatch, audience fit, and CTA.
- **High visits, low core-loop activation:** inspect onboarding, admission, performance, and first-session promise.
- **High conversion, weak payer/non-payer retention:** inspect coercion, fairness, product quality, refund experience, and whether purchases damage the core loop.

## 6. Monetization measurement order

1. Complete and operate the core loop.
2. Establish non-payer retention and fairness.
3. Approve a cosmetic catalog and earnable alternatives.
4. Implement strict versioned grant schemas and receipt fingerprints.
5. Establish purchase support, refund, reconciliation, and incident processes.
6. Only then consider controlled price/bundle analysis with payer and non-payer guardrails.

The current empty catalog and receipt/profile findings (MON-003/004/005, DATA-006) mean even a future cosmetic bundle experiment is not ready.

## 7. Source quality and comparability register

Research/16 is a useful dated snapshot, but several platform metrics are not interchangeable:
- Roblox Replay DAU/hour figures are not SEC annual-average DAU/hour figures.
- Roblox monthly experience sampling is not per-experience retention.
- YouTube daily Shorts views are not unique people or attributed game visits.
- Surveyed niche-community and AI-use percentages apply to their stated sample.
- TikTok Next 2027 themes are forecasts, not ranking factors or guaranteed consumer behavior.
- TikTok commerce purchase estimates are not game conversion rates.
- The YouTube CEO citation in Research/16 points to a general blog landing page rather than an exact dated post; resolve the exact primary URL before external reuse.
- Research/16 includes 12 experiment ideas, but directional prioritization is not evidence of causal impact.

Before using any metric in a public pitch or product decision, capture exact source URL, retrieval date, publication date, geography, population, period, metric definition, and caveat. The current GitHub-only review read the repository text; it did not independently retrieve all linked platform pages.

## 8. Decision log

- Research/16 experiment list is recorded as future proposals, not authorization.
- No experiments, A/B tests, playtests, telemetry rollouts, Studio sessions, or runtime simulations occurred.
- Human playtesting remains closed until fully functional, operational, monetized V1 and explicit owner authorization.
- No game source changed.
- No release, publishing, or deployment occurred.

V1 remains incomplete, operationally unverified, and not monetized.
