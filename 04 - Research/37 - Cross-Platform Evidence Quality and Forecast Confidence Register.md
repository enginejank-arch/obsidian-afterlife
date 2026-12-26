# AFTERLIFE — Cross-Platform Evidence Quality and Forecast Confidence Register

Date: 2026-12-26  
Game source baseline: `enginejank-arch/Afterlife` `main` at `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`  
Research reviewed: Research/08, Research/11, Research/14, Research/16, Research/17, Research/18.  
Status: Evidence governance and decision-design artifact; no external research retrieval or testing in this pass.

## Executive summary

Research/18 adds a useful comparable-data appendix and explicitly separates Roblox annual scale, Roblox Replay, YouTube milestones, third-party gaming video estimates, TikTok audience estimates, and native retention metrics. This document converts those caveats into a rule set for future project decisions.

The key conclusion: **there is no valid single cross-platform growth or retention metric.** Roblox game cohorts, YouTube video/channel analytics, and TikTok post/account analytics describe different populations and behaviors. Any Afterlife strategy must preserve those measurement boundaries.

## 1. Evidence class and use policy

| Evidence class | Examples in repository | Appropriate use | Not appropriate for |
|---|---|---|---|
| A — regulated company reporting | Roblox SEC annual DAU/hours | Platform-scale historical context with exact fiscal/calendar definitions | Predicting Afterlife DAU or success probability |
| A — first-party product definitions | Roblox Creator Hub retention/discovery docs | Naming cohorts and platform signals | Claiming the same definition exists on other platforms |
| B — first-party recap/report | Roblox Replay, YouTube year-end reports, TikTok Next | Dated trend context and directional product hypotheses | Universal benchmarks or causal claims |
| B-/C+ — third-party estimates | Activate/Tubular gaming video views, Stream Hatchet live hours | Broad market context with methodology caveats | Treating as audited unique users, visits, or revenue |
| C+ — compiled historical estimates | TikTok MAU timeline | Rough historical context only | Precision growth curve or ad-reach-to-MAU substitution |
| H — project hypothesis | 100 idea banks, forecast tables, experiment lists | Backlog prioritization and questions to resolve | Treating directional R/S/M ratings as evidence |
| O — observed project evidence | Source review, actual authorized operational evidence | Narrow claim supported by exact commit/record | Generalizing static source inspection to runtime behavior |

## 2. Critical metric separations

### Roblox platform scale
- Annual average DAU and annual hours are company reporting metrics with defined periods.
- Replay DAU/hours are recap-specific and not a substitute for annual averages.
- Monthly experience sampling is not retention for any one experience.
- Concurrent-player peaks are not unique users or average DAU.

### YouTube
- Views, unique viewers, watch time, returning viewers, subscriber growth, and creator revenue eligibility are different measures.
- Shorts, long-form, and live should have separate baselines.
- A creator-channel growth analysis does not prove game acquisition or player retention.

### TikTok
- Views, ad reach, monthly active users, search behavior, survey responses, and commerce estimates are not interchangeable.
- TikTok Next forecasts are platform trend hypotheses, not ranking-factor disclosure.
- A purchase-after-video commerce estimate is not a game visit or conversion benchmark.

### Roblox game retention
- D1/D7/D30 first-play cohorts are not the same as D1, D2–7, D8–28 discovery signal groups.
- Cumulative playtime/user, player conversion, revenue/user, and retention percentage are distinct.
- Recent cohorts may not have complete D7/D30 windows.
- The published similar-game D1 band is an example, not a universal target.

## 3. Research/18 quantitative claims: project interpretation

| Claim in Research/18 | Confidence/use | Afterlife implication |
|---|---|---|
| Roblox 2018–2025 average DAU and hours table | High if source definitions are verified against SEC filings | Platform context only; do not use as a forecast |
| Roblox 2026 Replay 130M+ DAU / 90B+ hours | First-party recap, different window | High-choice platform; no direct game-level conversion assumption |
| Activate/Tubular YouTube/TikTok gaming views 2021–2024 | Third-party estimate, methodology-dependent | Video gaming interest is large; prioritize native format and qualified cohort quality |
| YouTube official 2020/2021 gaming milestones | First-party historical milestones with different units | Evidence of format breadth, not a continuous trend line |
| TikTok MAU historical timeline | Mixed platform/third-party compilation | Do not use in investor forecasts without rebuilding source-by-source |
| TikTok ad reach 2.33B | Not comparable to MAU | Never relabel ad reach as active users |
| Roblox D1 example band 12.11–18.73% | First-party illustrative similar-game example | Use current relevant category benchmark only when eligible |
| No public cross-platform D1/D7/D30 equivalent | Strong methodological constraint | Keep native platform retention dashboards separate |

## 4. Source audit queue

Before using a claim in a public pitch, investor model, SKU decision, or product roadmap:
1. Open the exact primary source URL.
2. Capture publication date and retrieval date.
3. Record metric definition, denominator, geography, time window, and population.
4. Classify as measured, estimated, survey, recap, or forecast.
5. Compare against the original linked table/report, not a secondary summary.
6. Record conflicting values rather than selecting the more favorable one.
7. State what the metric does not mean.
8. Link every derivative recommendation to its source row.

Specific unresolved source-quality items:
- Reconcile Roblox FY2025 SEC annual hours against Replay/other 2025 recap figures; keep separate until the company provides a definition-level reconciliation.
- Rebuild TikTok MAU chronology from dated official announcements and separate ad reach from MAU.
- Verify Activate/Tubular coverage, taxonomy, geography, and de-duplication assumptions.
- Verify YouTube 2020/2021 gaming milestone definitions against the exact posts.
- Use exact dated Creator Hub pages for current D1/D7/D30 definitions and example benchmark bands.
- Research/16's YouTube CEO reference points to a generic landing page; resolve exact source.
- Preserve YouTube creator survey sample geography/age and TikTok Next survey/marketing methodology.

## 5. Forecast confidence policy

- **High confidence** may be assigned only to a repeated, well-defined trend with primary-source support and stable methodology.
- **Medium-high** requires multiple independent signals but still has scope or causal uncertainty.
- **Medium** means plausible and useful for prioritization, not a planning assumption.
- **Low / speculative** belongs in an idea backlog only.
- Never convert platform-wide growth into a forecast for one game without a separate addressable-audience and cohort model.
- Never assign revenue estimates to an idea solely from platform view volume or competitor popularity.

## 6. AFTERLIFE decision rules

1. Product design must be grounded in the actual asymmetric survival loop, not a generic Roblox trend.
2. Prioritize first-session clarity and stable match completion before acquisition scale.
3. Treat social co-play as a design hypothesis; ensure party/transfer correctness before promoting friend-join flows.
4. Treat cosmetic identity as a possible ethical monetization direction, not evidence that a specific SKU will sell.
5. Treat creator distribution as downstream of truthful game availability, privacy, moderation, and operations.
6. Keep content views, attributed visits, qualified sessions, retained cohorts, and purchase behavior as separate funnel stages.
7. Keep payer and non-payer retention visible together.
8. Do not use the platform's best-performing experience as a direct feasibility or revenue benchmark for Afterlife.

## 7. No-testing and release-gate status

- This document is an evidence-governance design, not a research execution plan.
- No linked external pages were opened in this GitHub-only pass.
- No test, A/B test, Studio session, runtime simulation, telemetry rollout, or human playtest occurred.
- Research/16 and Research/17 experiment proposals remain blocked and unauthorized.
- No game source file changed.
- No publishing or deployment occurred.
- Human playtesting remains closed until fully functional, operational, monetized V1 and explicit owner authorization.

V1 remains incomplete, operationally unverified, and not monetized.
