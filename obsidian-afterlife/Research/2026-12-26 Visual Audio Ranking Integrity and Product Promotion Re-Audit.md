# AFTERLIFE — Visual/Audio Ranking Integrity and Product Promotion Re-Audit

**Date:** 26 December 2026  
**Status:** Vault-only quality audit and proposed prioritization correction. Not implementation, playtest evidence, owner approval or monetization authorization.  
**Authority:** Existing canonical prompt banks, generated concept banks, full 1,000-entry heuristic audits, Visual/Audio Product Portfolio, 12 detailed product specifications, Wave 2 product briefs, retention evidence atlas, owner-decision register and project dashboard.

## Executive decision

The vault has enough raw design volume. The next quality gain comes from correcting how candidates are interpreted and promoted, not generating another thousand loosely differentiated entries.

The full-bank audits are useful triage indexes, but their P0 ordering is not a defensible “best ideas” ranking. A spot-check of the actual top-ranked entries exposes generic prompt combinations and repeated templates. The product portfolio and detailed specifications remain the safer promotion layer because they translate ideas into AFTERLIFE-specific player problems, scope, acceptance criteria, risks and telemetry.

**Decision:** retain every original bank and audit; do not delete or rewrite their scores. Treat their numeric ranks as discovery hints only. Use the constraints-first promotion gates in this document for future selection. The existing 8 visual + 4 audio product packages remain the promoted feature portfolio; the 11 Wave 2 written briefs remain a separate proposal set.

## 1. Integrity check of the 1,000-entry audits

### Visual audit

The visual audit reports 15 P0 entries. Its first-ranked examples include:
- Source #0038: “icon for a memorable social moment”.
- Source #0139–0140: generic social-hub variants for mobile-speaker clarity / long-session comfort.
- Source #0155–0156: generic reward-room variants.
- Several top entries reuse “memorable social moment” as the framing across spawn plaza, combat lane, safe room, boss arena, social hub, puzzle chamber, tower, route, reward room and extraction zone.

These are not necessarily bad ingredients. The problem is that the score alone does not establish a concrete AFTERLIFE art direction, distinct asset brief, testable player problem or superiority over other candidates. Some labels are semantically mismatched (for example, “mobile-speaker clarity” attached to a visual design audit), indicating templated metadata rather than a bespoke visual critique.

### Audio audit

The audio audit reports 47 P0 entries. Its highest-ranked items include defeat, hover, press, menu open/close, tab switch, equip, inspect, purchase, quest accept, settings toggle, movement sounds and social emotes. The same “memorable social moment” phrase is reused across many unrelated sound targets.

Again, these can inspire useful sounds. But the high score does not prove that a hover cue, purchase cue or footstep is more valuable to AFTERLIFE than a distinctive Warden wind-up, a readable attack/recovery grammar, an objective-state cue or a fatigue-safe disaster transition. The score overstates confidence when repeated generic treatments receive the same high tier.

### What this means

- The audit counts are valid as inventory counts, not evidence of preference.
- P0 is a heuristic filter, not a production approval or measured winner label.
- A 100-point score must never override a hard failure in fairness, readability, accessibility, platform performance, rights or owner authority.
- The existing generated 1,000 visual and 1,000 audio concepts are structured ideation libraries, not independently validated top-1,000 lists.
- Do not silently re-score or erase the historical audit. Add this interpretation as a quality-control layer.

## 2. Corrected constraints-first selection method

Apply gates in this order. A candidate that fails a hard gate cannot be rescued by a high weighted score.

| Gate | Required question | Failure disposition |
|---|---|---|
| G0 — Authority | Is it consistent with approved AFTERLIFE documents and owner decisions? | Hold; resolve source conflict |
| G1 — Player problem | Does it solve a specific, observable player problem or create an explicitly optional expression benefit? | Reject or rewrite |
| G2 — Fairness | Does it preserve role identity, hitbox, threat tells, objective information, counterplay and equal gameplay access? | Reject |
| G3 — Comprehension | Can a new player understand the state/action at normal play distance and pace? | Revise |
| G4 — Accessibility | Is critical meaning still available without color, audio, high motion or precise spatial audio? | Revise or reject |
| G5 — Device/performance | Does it work on phone speakers/screens, mono, low graphics and supported device tiers within a stated budget? | Simplify or reject |
| G6 — Production | Are scope, dependencies, asset rights, maintenance and rollback defined? | Keep as research only |
| G7 — Evidence | Is the claim supported by a playtest, controlled test or mature cohort rather than a trend analogy? | Label hypothesis; do not call it validated |

Only candidates passing G0–G6 may be considered specification-ready. G7 determines whether a candidate is validated, not merely well specified.

### Suggested secondary score after gates

For passing candidates, score each dimension 0–5 and record evidence separately:
- Player-problem severity / value: 25%
- AFTERLIFE identity and design fit: 20%
- Clarity and fairness improvement: 20%
- Accessibility and device robustness: 15%
- Build/maintenance efficiency: 10%
- Reuse and content leverage: 5%
- Optional creator/social expression: 5%

Do not score shareability above clarity, fairness or player value. Keep evidence grade separate from priority score:
- **E0:** idea only
- **E1:** design rationale / source-supported principle
- **E2:** expert review or paper prototype
- **E3:** moderated usability / playtest evidence
- **E4:** controlled experiment with pre-registered outcome
- **E5:** replicated production evidence across mature cohorts

No current AFTERLIFE visual/audio candidate should be labeled E3–E5 unless a real test record exists and is authorized.

## 3. Product promotion decision

### A. Core experience feature portfolio

The existing [[../Products/AFTERLIFE Visual and Audio Product Portfolio]] remains the authoritative destination for 8 visual and 4 audio feature packages. The [[../Products/AFTERLIFE Visual and Audio Product Specifications]] already provide scope, dependencies, acceptance criteria, telemetry and risks.

The correct product interpretation is:
- **V-01 Map Identity and Landmark Kit:** navigation and map comprehension.
- **V-02 Threat Silhouette and Role-Readability Kit:** role/state recognition without cosmetic information leakage.
- **V-03 Threat Telegraph Visual Grammar:** fair anticipation and counterplay.
- **V-04 Survivor Objective and Interaction HUD:** first-action comprehension and objective clarity.
- **V-05 Match Phase and World-State Transitions:** phase comprehension without hiding play.
- **V-06 Impact and Damage Feedback Language:** clear cause/effect feedback.
- **V-07 Lobby and Match-Start Social Space:** queue clarity and voluntary social interaction.
- **V-08 Result and Reward Presentation:** understandable outcomes and a clean rematch decision.
- **A-01 Threat Warning and Counterplay Sound Grammar:** recognizable, fair, fatigue-controlled sound states with visual fallback.
- **A-02 Forgotten Valley / Hollow Forest Sonic Identity:** non-critical map identity and atmosphere.
- **A-03 Movement and Material Sound Palette:** consistent feedback without stealth unfairness.
- **A-04 Objective, UI and Match-Result Feedback Pack:** clear action/result feedback with visual equivalents.

**Proposed sequencing:** resolve authoritative gameplay contracts first; then review V-02 + V-03 + A-01 together as a single fairness system; then V-01 + A-02; then V-04 + A-04; then V-06 + A-03; defer V-05, V-07 and V-08 until phase, queue and result contracts are stable. This follows the existing specification dependency order.

### B. Optional cosmetic / presentation proposals

The separate [[../Products/2026-12-26 AFTERLIFE Productization Wave 2 Visual Audio Concept Briefs]] contains 7 visual and 4 audio presentation proposals:
- Field Archivist outfit capsule
- Profile map postcard frames
- Group-photo emote set
- Valley shelter and Hollow Forest hub décor
- Warden Echoform material family
- Warden lobby poses
- Valley and Hollow Forest lobby soundscapes
- Result themes
- Social emote sounds

These are not the same thing as the core V/A feature portfolio. Keep them in the cosmetic proposal lane. They remain unapproved, unpriced, without product IDs or grants. No paid item may alter combat readability, threat tells, role recognition, movement, hitbox, objective access, tactical information or survival odds. Gameplay-critical cues and accessibility equivalents remain universal.

### Promotion rule

A research concept becomes a product candidate only when its card names:
1. the player problem or optional expression fantasy;
2. the exact target and in/out-of-scope boundaries;
3. a traceable source concept or design principle;
4. acceptance tests and failure conditions;
5. device/accessibility/performance checks;
6. rights and dependencies;
7. telemetry and rollback;
8. the required owner approval state.

## 4. Retention data: verified vs not measured

The [[2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]] and [[2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]] remain the retention source of truth.

### Data that can be retained in the vault now

- Official Roblox metric definitions and cohort rules.
- Public platform-level figures and their publication dates/scope.
- Publicly described discovery signals and measurement windows.
- Third-party benchmarks with their population and methodology caveats.
- The event schema, cohort table template, segmentation dimensions, funnel diagnostics and experiment registry.
- Hypotheses connecting visual/audio work to leading indicators and eventual retention outcomes.

### Data that must remain blank until supplied

No verified AFTERLIFE first-party cohort export is present in the reviewed source files. Therefore these fields remain **Not measured / not supplied**, not zero:
- eligible new-player cohort size;
- D1, D7, D28 and D30 returning players and rates;
- play-through and first-play bounce by acquisition source;
- first meaningful action latency and tutorial completion;
- match completion, abandonment and rematch by map/role/device;
- intentional co-play return;
- disconnect/crash rate by device/version;
- monetization conversion or payer retention.

Do not fabricate a cohort, fill missing values with platform-wide Roblox averages, or call an empty template a dataset.

### First-party cohort intake contract

Every imported cohort row must include:
- cohort start/end and timezone;
- first-play eligibility rule and deduplication key;
- acquisition source / discovery surface;
- platform, device tier, OS and experience version;
- FTUE version, map, role, party-size band and new/returning status;
- eligible cohort size;
- D1/D7/D28/D30 returned users and rates, with maturity status;
- exclusions, missingness, data-quality checks and source export reference.

Every event stream should include event name, UTC timestamp, pseudonymous player key, session key, match key where applicable, experience version, platform/device, acquisition attribution, map, role, party size, event properties and schema version. Minimize collection; do not store direct identifiers or sensitive personal data in the analytics vault.

### Retention interpretation

- D1/D7/D30 are cohort outcomes, not daily active users, visits, CCU, playtime or likes.
- Treat play-through, first-play bounce, first meaningful action, objective comprehension, match completion and rematch as funnel diagnostics / leading indicators, not proof of retention lift.
- Separate acquisition cohorts and device/role/map segments. Aggregate results can conceal mobile or role-specific harm.
- For a visual/audio change, log both intended benefit and guardrails: comprehension, fairness, discomfort, accessibility, frame time, memory, audio fatigue, abandonment and support issues.
- A product does not earn a retention claim until an authorized, adequately powered, pre-registered experiment or credible mature cohort analysis supports it.

## 5. Maximum-swarm reconciliation

This is a cross-functional desk review of the vault, not a claim that external agents, independent human researchers, Studio sessions or player tests were run.

| Specialist lens | Main finding | Required decision |
|---|---|---|
| Visual cognition | Hierarchy, silhouette and state grammar matter more than decorative density | Keep V-02/V-03/V-04 clarity gates first |
| Environment art | Distinct map identity must coexist with route legibility | Pair V-01 with A-02; validate landmarks |
| Horror direction | Anticipation and contrast beat constant spectacle | Protect silence, readable wind-up and restrained effects |
| Audio systems | Critical cues need priority, mono robustness and visual fallback | A-01 is a fairness dependency, not a cosmetic upsell |
| Accessibility | Color/audio/motion alternatives are non-negotiable | Hard-gate every candidate |
| Mobile engineering | Small-screen clarity and frame-time budgets constrain art/audio | Low-end device acceptance before scaling |
| Product design | Core features and optional cosmetics are different product classes | Maintain separate portfolios and approvals |
| Monetization integrity | Paid expression must not sell advantage or information | Keep cosmetic proposals unapproved pending owner decision |
| Retention analytics | Private cohort data is absent | Keep game-specific metrics not measured |
| Experiment design | Observational preference and causal retention are different | Pre-register one primary metric and guardrails |
| Governance | Current dashboard remains design-only | No Studio, code, test, playtest or deployment work |

### Reconciled work order

1. Preserve source-of-truth and owner decisions; no implementation.
2. Use the constraints-first gate to quality-review the 12 existing specifications.
3. Resolve the underlying gameplay contracts listed in their dependency section before any prototype.
4. Keep cosmetics in a separate owner-approval queue.
5. Prepare the first-party retention export only when eligible live data exists.
6. When explicitly authorized, validate one bounded system at a time and record results, negative findings and rollback.

## 6. Explicit non-actions and limitations

- No new duplicate 1,000-item bank was created.
- No original idea bank, generated concept bank or 1,000-entry audit was deleted or rewritten.
- No live player retention values were invented.
- No product IDs, prices, asset IDs, entitlements or purchase grants were created.
- No external swarm agents or human panel were represented as deployed.
- No web research, Studio execution, implementation, test, playtest, publishing or deployment was performed.
- This re-audit does not override the project dashboard, approved Art Direction Bible, source contracts or owner-decision register.

## 7. Navigation

- [[../Products/AFTERLIFE Visual and Audio Product Portfolio]]
- [[../Products/AFTERLIFE Visual and Audio Product Specifications]]
- [[../Products/2026-12-26 AFTERLIFE Productization Wave 2 Visual Audio Concept Briefs]]
- [[AFTERLIFE Visual Audio Product Experiment Plan]]
- [[AFTERLIFE Product Validation Swarm Workboard]]
- [[2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint]]
- [[2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]]
- [[2026-12-26 Visual Audio Retention Deep Research Swarm Update]]
