# AFTERLIFE — Product Validation Swarm Workboard

**Date:** 2026-12-26  
**Status:** Research and design workboard; no autonomous agents, implementation or live experiments were launched by this note.

## Mission
Turn the existing 2,000 ranked visual/audio idea entries and 12 proposed feature packages into validated, fair, accessible and performant player experiences. Use parallel specialist review, but reconcile findings into one source of truth. More output is not automatically more evidence.

## Specialist lanes

| Lane | Responsibility | Required output | Stop condition |
|---|---|---|---|
| 1. Product integrity | Check candidate scope against approved AFTERLIFE design and owner decisions | Conflict register and scope boundaries | Any unresolved source-of-truth conflict |
| 2. Visual systems | Review V-01–V-08 for hierarchy, silhouette, composition and readability | Per-product critique and test images/briefs | Any gameplay visibility regression |
| 3. Audio systems | Review A-01–A-04 for semantics, mix priority, mono/mobile and fatigue | Cue dictionary and listening protocol | Critical cue masking or rights uncertainty |
| 4. UX/onboarding | Review first-session comprehension and interaction flow | Task scripts, first-action measures | More friction or input inequality |
| 5. Accessibility | Review grayscale, color vision, hearing, motion comfort, captions/text equivalents and touch | Accessibility checklist and failure log | Critical information available only through one sensory channel |
| 6. Performance | Review low-end device memory, frame time, streaming, emitters, particles and asset reuse | Device matrix and budget | Performance budget breach |
| 7. Analytics | Validate event definitions, identity, denominators and cohort maturity | Event schema and dashboard requirements | Client event treated as authoritative outcome |
| 8. Experiment design | Pre-register controlled tests and segment strategy | Experiment cards and analysis template | Confounded or underpowered causal claim |
| 9. Retention intelligence | Separate platform facts, public proxies and actual AFTERLIFE cohort data | Evidence ledger and retention report | Proxy mislabeled as private retention |
| 10. QA/fairness | Test role parity, cue truthfulness, result/reward correctness and edge cases | Test matrix and regression report | Fairness, exploit or reward integrity regression |
| 11. Creator/community | Review shareability and social affordances without pressure mechanics | Clip-readability and voluntary co-play review | Forced social action or misleading promotion |
| 12. Release governance | Track approval, rollback, asset rights and versioning | Gate checklist and decision record | Missing owner approval |

## Work order

### Wave 0 — Source alignment
- Read the current dashboard, unified knowledge map, approved gameplay contracts and architecture notes.
- Identify any conflict between product specs and current implementation truth.
- Keep existing P0 correctness work ahead of decorative features.
- Deliver a conflict list; do not silently resolve policy or architecture decisions.

### Wave 1 — Critical information system
Review V-02, V-03, V-04 and A-01 together. Their combined purpose is role recognition, threat comprehension, objective clarity and fair counterplay. Produce one shared cue/state contract and one combined test plan.

### Wave 2 — Map identity
Review V-01 and A-02 using one map slice. Validate navigation and sonic identity without raising memory, frame time or cue masking.

### Wave 3 — Feedback and match loop
Review V-06, A-04, V-08 and V-07. Confirm all feedback reflects authoritative gameplay/result/reward states. Test queue friction, post-match comprehension and voluntary rematch.

### Wave 4 — Atmosphere and movement
Review V-05 and A-03 only after critical information and low-end performance pass. Confirm atmosphere never becomes a visibility or stealth exploit.

## Evidence ledger rules
For every claim, record:
- claim and exact product/decision affected;
- evidence class: official platform fact, public benchmark, primary research, AFTERLIFE telemetry, controlled playtest, editorial judgment or hypothesis;
- source/date/sample/population;
- method and limitations;
- confidence and what would falsify it;
- owner decision required.

Do not count duplicate articles, copied benchmark summaries or generated concept variants as independent evidence. A thousand variants from one template are not a thousand independent research observations.

## Prioritization rubric
Use a 0–5 rating per dimension, with written rationale:
- player comprehension/fairness benefit 30%;
- accessibility and cross-device robustness 20%;
- fit with approved core loop 20%;
- implementation/maintenance efficiency 15%;
- evidence strength 10%;
- voluntary shareability/social value 5%.

Hard gates override scores: source conflict, fairness regression, privacy issue, missing asset rights, performance breach or lack of owner approval means do not advance.

## Current recommended prototype bundle
**First candidate bundle:** V-02 + V-03 + V-04 + A-01 as a coordinated readability system. Start with static/recorded scenario tests and a single bounded in-game slice. No broad map art pass, expensive ambience or progression changes until the bundle passes.

## Status vocabulary
- Research candidate: present in idea bank.
- Product candidate: promoted to portfolio.
- Specification ready: detailed brief and acceptance tests exist.
- Prototype approved: owner has explicitly approved bounded implementation.
- Prototype built: implementation exists in a named build.
- Validated: controlled evidence meets predeclared criteria.
- Production approved: owner approves release scope and gates.

Current state after this note: 12 candidates are specification-ready; 0 newly approved for implementation; 0 newly built; 0 newly validated; 0 live experiments. Existing vault status and implementation truth remain authoritative.
