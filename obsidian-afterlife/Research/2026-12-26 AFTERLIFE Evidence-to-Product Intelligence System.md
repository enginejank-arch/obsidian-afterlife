# AFTERLIFE — Evidence-to-Product Intelligence System
**Date:** 2026-12-26  
**Status:** Research and operating-system specification; owner approval required for prototypes, implementation, monetization and experiments.  
**Purpose:** Connect visual/audio research, product candidates, player comprehension, retention hypotheses and eventual measured outcomes without confusing evidence with assumptions.

## 1. Executive decision

The vault already contains large visual/audio idea banks, heuristic audits, 12 product candidates, retention definitions and experiment plans. The next bottleneck is not idea volume. It is traceability and decision quality.

This document establishes one repeatable pipeline:

**Source evidence → design principle → candidate concept → product specification → validation plan → approved prototype → measured result → portfolio decision.**

No stage is implied by the previous stage. A candidate is not a product release; a hypothesis is not a result; public popularity is not private retention.

## 2. Research findings that change the operating model

### 2.1 Roblox analytics should anchor the retention model
**Verified, official platform guidance:**
- Roblox defines D1, D7 and D30 as return behavior for new-user cohorts. The cohort axis is based on each user's first-play date; recent D7/D30 cohorts are incomplete until the window matures.
- Roblox supports daily and weekly cohort views and downstream cohort measures including cumulative 7-day playtime, payer conversion and revenue per user.
- Roblox recommends optimizing retention, engagement and monetization before scaling acquisition. It highlights D1 and average session time early, then D7/D30 for longer-term progression and endgame health.
- Roblox's first-session retention chart helps locate minute-level drop-offs. A decline in players still present after five minutes should trigger onboarding, friction, performance and stability investigation, not an automatic content expansion.
- Roblox experiments report D1, D7, playtime, ARPU, ARPPU and payer conversion. The experiment documentation describes metric refresh cadence and early-harm monitoring.

**Implication:** the canonical retention dashboard must separate first-session funnel, mature acquisition cohorts, ongoing engagement, match quality, social return, technical reliability and monetization. Do not collapse them into one engagement score.

### 2.2 Product value is a chain of testable mechanisms
A visual treatment can improve recognition, which may reduce confusion, which may improve first meaningful action or match completion. It does not directly prove D1 retention lift.

An audio cue can improve threat-direction comprehension, which may improve fairness perception and decision quality. It does not automatically prove longer sessions or repeat visits.

Every product brief must state:
1. The player problem.
2. The intended player behavior or comprehension change.
3. The mechanism connecting the design to that change.
4. The primary measure closest to that mechanism.
5. The longer-term retention hypothesis, explicitly marked as a hypothesis.
6. Guardrails for fairness, accessibility, performance and player trust.

### 2.3 Quality and accessibility are product requirements
Visual and audio concepts must be evaluated on actual target device classes, not only ideal desktop/headphone conditions. Critical information must remain understandable without color alone and without audio alone. Effects must not obscure routes, threats, objectives, UI or counterplay.

### 2.4 Evidence and benchmark boundaries
Roblox-native cohort definitions must remain separate from third-party mobile-game benchmarks. Public visits, CCU, favorites, social views and creator impressions are discovery/popularity proxies, not D1/D7/D30. Competitor private retention and AFTERLIFE private retention remain unknown unless valid data is supplied by authorized sources.

## 3. Evidence-to-product traceability contract

Each candidate receives a stable ID and a record with these required fields:

| Field | Required content |
|---|---|
| candidate_id | Stable ID, e.g. V-02 or A-01 |
| source_ids | Exact source documents/URLs and access date |
| evidence_class | Verified / Observed / Inferred / Hypothesis / Unknown-private |
| player_problem | Specific observable friction or unmet need |
| design_mechanism | How the proposed treatment should change player understanding/behavior |
| product_scope | Included and excluded components |
| target_context | Map, role, match phase, device and player segment |
| primary_metric | Nearest valid measure of the intended effect |
| guardrails | Fairness, accessibility, performance, reliability, trust |
| dependency | Systems, assets, decisions or contracts needed |
| cost_band | S / M / L, with rationale; not a fabricated time estimate |
| confidence | High / Medium / Low with explanation |
| owner_gate | Research / Candidate / Specified / Prototype-approved / Validated / Production-approved |
| result_record | Build/version, sample, method, date, result, uncertainty and follow-up |

No candidate may advance without a source trail, falsifiable hypothesis, acceptance checks and an explicit gate owner.

## 4. Candidate scoring model

Use a two-stage screen. Scores are prioritization aids, not probabilities or proof.

### Stage A — player-value screen (0–5 each)
- Comprehension and clarity.
- Fairness and counterplay.
- Atmosphere and identity fit.
- Mobile/device robustness.
- Accessibility and redundancy.
- Production feasibility.
- Reuse across maps/modes.
- Testability and measurement quality.

### Stage B — risk and evidence adjustment
Record separately:
- Evidence confidence: strong / moderate / weak.
- Implementation cost: S / M / L / unknown.
- Performance risk: low / medium / high.
- Fairness risk: low / medium / high.
- Accessibility risk: low / medium / high.
- Dependency risk: low / medium / high.

Do not hide severe risk inside an average score. A candidate with a fairness or accessibility blocker cannot become P0 by scoring highly elsewhere. Keep existing historical heuristic rankings intact; this model is an additive decision layer.

## 5. Product translation priorities

| Candidate | Intended mechanism | Closest primary measure | Longer-term hypothesis | Critical guardrails |
|---|---|---|---|---|
| V-01 Map identity/landmarks | Improve orientation and route memory | Route error, landmark recall, objective arrival | Better first-session confidence | Visibility, frame time, memory |
| V-02 Threat silhouette/role | Improve fast role/state recognition | Recognition accuracy and response time | Fewer confusing encounters | No hidden advantage or camouflage |
| V-03 Telegraph grammar | Make danger and counterplay legible | Telegraph comprehension, valid counterplay | Better fairness and match satisfaction | No false tells, no obscured actors |
| V-04 Objective HUD | Make next useful action obvious | First meaningful action time, invalid interaction rate | Better first-session conversion | Mobile safe areas, obstruction, color redundancy |
| V-05 Match phase language | Communicate escalation | Phase comprehension | More coherent match arc | Visibility and performance |
| V-06 Impact feedback | Clarify action/result | Outcome comprehension, false-hit reports | More satisfying mastery | Comfort, screen effects, frame time |
| V-07 Lobby clarity | Reduce queue and readiness friction | Ready-to-match conversion, cancellation | More completed first matches | Queue fairness, solo parity |
| V-08 Result/reward presentation | Explain outcome and next step | Result comprehension, rematch intent | Voluntary repeat play | Only confirmed grants shown |
| A-01 Threat cue grammar | Communicate direction/timing/counterplay | Cue recognition, direction accuracy | Fairer encounters | Visual equivalent, mono/mobile clarity |
| A-02 Map sonic identity | Reinforce place identity and mood | Blind map identification | Stronger map memory | Masking, fatigue, mix hierarchy |
| A-03 Movement/material palette | Make surface/movement readable | Surface recognition, cue confusion | Better spatial awareness | No unfair information leak |
| A-04 Objective/result feedback | Confirm state transitions | Correct state interpretation | More satisfying loop closure | Audio never sole information source |

The first coherent validation bundle is V-02 + V-03 + A-01 because role identity, threat warning and counterplay must agree. V-04 is a separate high-priority first-session test. V-01 and A-02 form a map-identity bundle only when their effects can be measured without confounding.

## 6. Retention intelligence model

### 6.1 Canonical metric layers

**Acquisition and promise match**
- Eligible impressions, play-through rate, acquisition source and creative version.
- Treat impression-to-start conversion as acquisition, not retention.

**First-session quality**
- First-play retention at 1, 3, 5 and 10 minutes.
- First meaningful action time.
- Tutorial/role comprehension.
- First objective interaction success.
- First match admission, start and completion.

**Match quality**
- Match completion and abandonment by reason.
- Queue wait, assignment, teleport/arrival failures and reconnect.
- Objective progression, role rotation, result comprehension and rematch.
- Report by map, role, party size, device class and game version.

**Return and habit**
- D1, D7, D28 and D30 by first-play cohort.
- D2–7 and D8–28 active-day frequency.
- DAU/MAU stickiness, clearly distinguished from new-user retention.
- Intentional co-play, friend joins and voluntary rematches.

**Long-term value and trust**
- Progression milestones and content freshness.
- Optional purchase conversion and refund/complaint rates only after monetization approval.
- Crash, disconnect, performance and accessibility signals as guardrails.

### 6.2 Cohort rules
- Cohort membership is anchored to first eligible play date.
- D1/D7/D28/D30 use explicit elapsed-day definitions and must match the dashboard's published definition.
- Mark immature cohorts as pending, never zero.
- Include numerator, denominator, exclusions, sample size and missing-event rate.
- Segment carefully; avoid reading small segments as stable truths.
- Annotate major game updates, acquisition campaigns, holidays, platform measurement changes and outages.
- Never pool different benchmark populations into one target.

### 6.3 Minimum event governance
Use the existing Retention Data Dictionary and product experiment plan as the canonical event contract. Before implementation, reconcile exact event names and payloads with architecture and privacy decisions. Every event needs schema version, timestamp, anonymous identifier, session/match context where needed, game version and only the dimensions necessary for analysis. Do not collect chat content or unnecessary personal data. Server-authoritative events establish match outcomes and reward grants; client events may establish that a UI or cue was presented, not that a server-side outcome occurred.

## 7. Experiment operating procedure

1. Register a single primary hypothesis and one primary metric before exposure.
2. Define eligibility, control/treatment, exposure unit and analysis window.
3. Randomize by party/server cluster where individual assignment would cause teammates to receive contradictory competitive information.
4. Keep assignment stable for the session and log exposure accurately.
5. Stratify/report device, map, role, party size, acquisition source and new/returning status where sample permits.
6. Choose sample size and minimum detectable effect using baseline variance and an appropriate power calculation; do not invent a universal sample target.
7. Set guardrail stop conditions before launch.
8. Use mature D1/D7/D30 cohorts; report immature outcomes as pending.
9. Record positive, neutral and negative results, confidence intervals, exclusions and missing data.
10. Promote only after the result is reproducible enough for the decision and the owner approves the next gate.

### Recommended test order
- **E-01 First-session clarity:** V-04 objective HUD and role onboarding; primary measures first meaningful action and first-session funnel; guardrails mobile obstruction, errors and performance.
- **E-02 Threat comprehension:** V-02 + V-03 + A-01 as one coherent cue grammar; primary measure comprehension/counterplay; guardrails fairness and accessibility.
- **E-03 Map identity:** V-01 + A-02 on one map slice; primary measures landmark recall, route errors and blind map identification; guardrails visibility and performance.
- **E-04 Match loop closure:** V-08 + A-04; primary measures result comprehension and voluntary rematch; guardrails accurate rewards and no manipulative presentation.
- **E-05 Reliability cohorts:** queue/arrival/completion/disconnect instrumentation; primary measures match-start and completion funnel; guardrails no privacy overcollection and no false server outcomes.

Retention lift is a downstream outcome. Do not claim a retention effect from a short usability test or a single-session comprehension result.

## 8. Swarm work packages and outputs

| ID | Research lens | Deliverable | Completion evidence |
|---|---|---|---|
| SW-01 | Visual cognition | Visual principle-to-candidate traceability | Each promoted concept linked to source, player problem and measure |
| SW-02 | Audio cognition | Cue grammar and mix-priority map | Each cue has meaning, priority, visual fallback and test |
| SW-03 | Mobile/performance | Device-class acceptance matrix | Explicit phone/tablet/desktop/gamepad checks and budget owner |
| SW-04 | Accessibility | Cross-modal and comfort checklist | No color-only/audio-only critical information |
| SW-05 | Retention analytics | Cohort metric dictionary and dashboard spec | Mature cohort rules, denominators and event definitions |
| SW-06 | Multiplayer fairness | Competitive information parity audit | No cosmetic or cue treatment grants hidden advantage |
| SW-07 | Product strategy | Candidate-to-spec promotion register | Scope, exclusions, dependency, cost band and owner gate |
| SW-08 | Experiment science | Preregistered experiment templates | Hypothesis, metric, guardrails, assignment and analysis plan |
| SW-09 | Evidence QA | Source and claim ledger | Date, population, geography, denominator and evidence label |
| SW-10 | Portfolio governance | Decision log and sunset/hold rules | Owner decision, rationale and next review date |

“Swarm” means these parallel analytical workstreams and cross-checks. It does not imply independent agents, human researchers or automated external execution were deployed.

## 9. Decision dashboard template

| Candidate | Evidence | Player value | Risk | Gate | Next action |
|---|---|---|---|---|---|
| V-02 + V-03 + A-01 | Official design guidance + hypothesis | High potential | Fairness/accessibility | Candidate/specification | Prepare unified test brief |
| V-04 | Official onboarding/UI guidance + hypothesis | High potential | Mobile/obstruction | Candidate/specification | Define first-session usability protocol |
| V-01 + A-02 | Design inference + hypothesis | Medium-high | Performance/masking | Candidate | Scope one-map identity slice |
| V-08 + A-04 | Existing product brief | Medium-high | Reward truth/trust | Candidate | Validate result comprehension requirements |

These are research priorities, not approvals or empirical winners.

## 10. Evidence register — current primary references

All links below were consulted on 2026-12-26. The publication/update date is distinct from the date accessed.

1. Roblox Creator Hub, Retention: https://create.roblox.com/docs/production/analytics/retention — official D1/D7/D30 cohort definitions, daily/weekly cohorts and progression guidance. **Verified platform definition.**
2. Roblox Creator Hub, Get started with analytics: https://create.roblox.com/docs/production/analytics/get-started — metric interpretation, retention layers and cohort use. **Verified platform guidance.**
3. Roblox Creator Hub, Analytics: https://create.roblox.com/docs/production/analytics — retention, engagement, monetization, acquisition and benchmark eligibility. **Verified platform guidance.**
4. Roblox Creator Hub, Engagement: https://create.roblox.com/docs/production/analytics/engagement — average session time, first-session retention, onboarding friction and performance. **Verified platform guidance.**
5. Roblox Creator Hub, Experiments: https://create.roblox.com/docs/production/experiments — experiment metrics and monitoring. **Verified platform guidance.**
6. Roblox Developer Forum, daily/weekly retention cohorts announcement (2025-07-15): https://devforum.roblox.com/t/analytics-track-new-user-retention-by-daily-and-weekly-cohort/3817030 — cohort dashboard changes and DAU/MAU stickiness context. **Official platform announcement.**

## 11. Known gaps and next evidence requests

- AFTERLIFE live Creator Hub analytics export and eligible cohort definitions: **Unknown/private**.
- Current target-device performance budgets and measured frame/memory baselines: **Unknown**.
- Target-player comprehension and audio accessibility results: **Unknown; requires approved testing**.
- Exact candidate costs and asset production estimates: **Unknown; requires owner/production estimates**.
- Competitor private retention, conversion and LTV: **Unknown/private**.
- Causal effect of any candidate on D1/D7/D30: **Unknown until controlled exposure and mature cohorts**.

## 12. Governance and handoff

This system is additive. Preserve the original idea banks, ranking audits, product specifications and historical research. Link rather than duplicate canonical definitions. Research may recommend a change but may not silently change approved design, architecture, source code, asset rights, product pricing, live catalog or release scope.

**Current project boundary:** design-only. No Studio execution, implementation, test, playtest, deployment or live experiment is performed or claimed by this document.

## Navigation
- [[00 - Deep Research Navigation]]
- [[2026-12-26 Maximum Research Swarm Synthesis]]
- [[2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]]
- [[Retention Data Dictionary and Instrumentation Blueprint]]
- [[AFTERLIFE Visual Audio Validation and Retention Experiment Plan]]
- [[../Products/AFTERLIFE Visual and Audio Product Portfolio]]
- [[../AFTERLIFE - Unified Knowledge Map]]
