# Pure Obsidian Vault Intelligence Memory — Research Source Verification Delta, Wave 11

**Review date:** 26 December 2026  
**Status:** Source spot-check completed for seven high-impact references; broader claim audit remains open  
**Scope:** Platform scale, retention definitions, discovery, measurement discontinuity and third-party benchmarks

## 1. Verified source claims

| Source | Verified claim | Scope and caveat |
|---|---|---|
| [Roblox 2026 Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next), published 15 Dec 2026 | More than 130M DAU and 90B platform hours **as of 30 Sep 2026**; 476M avatar updates per day in 2026, up 45% YoY. Search activity analyzed Jan 1–Oct 31, 2026; top-search analysis used a 1% random sample. | Do not label 90B hours as a full-calendar-year total. Different figures in the article have different time windows. Platform-wide data, not Ruined Season telemetry. |
| [Roblox Q3 2026 Shareholder Letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf), 29 Oct 2026 | Q3 average DAUs: 138M; Q3 hours engaged: 34B. The letter also describes Q3 refinement of Recommended For You personalization, including age-cohort data. | Quarterly average/quarter total. The 138M average is not directly comparable to Replay's 130M+ point-in-time figure as of Sep 30. |
| [Roblox Optimizing Discovery](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox), 15 Jun 2026 | Recommended For You expanded from a 7-day view to a 28-day view; the article describes D1, D2–7 and D8–28 retention signals. | Platform discovery description, not a guarantee of distribution or rank for any specific experience. Its 132M DAU footnote uses Q1 2026 data, not Q3. |
| [Roblox Creator Hub — Retention](https://create.roblox.com/docs/production/analytics/retention) | Retention cohorts use a new user's first-play date; D1 is return the next day, D7 after one week, and D30 after one month. Recent D7/D30 cohorts may not yet have matured. | Metric-definition source only. It provides no private Ruined Season cohort result. |
| [GameAnalytics 2026 Roblox Benchmark Report](https://www.gameanalytics.com/reports/2026-roblox-report), updated 1 Sep 2026 | Game-level benchmark sample: 500+ Roblox titles reaching 1M+ MAU between Aug 1, 2025 and Jul 31, 2026; 4.76B sessions. Median game retention: D1 10.3%, D7 1.6%, D30 0.5%. | Selected large, established games, not a census or a new-game target. Device-usage coverage is a separate pool of 17,000+ integrated Roblox games, not the 1M+ MAU sample. |
| [GameAnalytics 2026 Mobile & PC Benchmarks](https://www.gameanalytics.com/reports/2026-mobile-pc-gaming-benchmarks), updated 24 Aug 2026 | 2025 data: 16,000+ mobile games across nine regions (1,000+ MAU threshold) and 3,582 PC games (100+ MAU, four or more months live). Mobile median retention is about D1 22%, D7 just under 4%, D30 0.7–0.8%; PC median D1 is about 7% and D30 about 0.2%. | Cross-platform context, not Roblox-native. Do not compare directly with Roblox's selected 1M+ MAU game sample. |
| [Roblox Improved Discovery Measurement in Creator Analytics](https://devforum.roblox.com/t/improved-discovery-measurement-in-creator-analytics/4930122), 12 Oct 2026 | Home/Search/Charts impressions, clicks and plays moved to a more reliable delivery pipeline. Counts may rise and PTR may dip slightly; historical data remains unchanged; Roblox says RFY ranking logic was not changed by this measurement update. | Measurement discontinuity, not a gameplay-performance change. Before/after comparisons must annotate the 12 Oct boundary. |

## 2. Reconciled interpretation

- **130M vs 138M DAU is not a contradiction:** Replay states 130M+ DAU as of 30 Sep 2026; the Q3 shareholder letter reports 138M average DAUs for the quarter. These are different measures.
- **90B platform hours is not a full-year total:** the Replay footnote dates it as of 30 Sep 2026. Do not compare it as though it covers all of calendar 2026.
- **Replay search metrics have a separate window:** Jan 1–Oct 31, 2026; the top-search analysis used a 1% random sample. Do not assume every Replay statistic shares this window.
- **GameAnalytics denominators are not interchangeable:** 500+ 1M+ MAU titles support the game-level benchmarks; device-usage shares use a separate 17,000+ integrated-game pool.
- **Mobile/PC benchmarks are a different population:** their thresholds, platforms and 2025 period differ from the Roblox-specific report.
- **No source provides Ruined Season's own D1/D7/D30, conversion, spend or retention.** These benchmarks are contextual references, not product acceptance criteria or targets.

## 3. Vault changes

1. Corrected the Roblox Replay row in [[Research/Pure Obsidian Vault Intelligence Memory Research Corpus Document Disposition Ledger]] to state the Sep 30 cutoff and separate search-analysis window.
2. Added this source-verification delta to [[Research/00 - Research Authority and Evidence Map]] and [[Research/00 - Research Library Index]].
3. Recorded SA-036 as a corrected date-window precision issue in the semantic audit.
4. Kept the 94/94 Research document-level disposition count unchanged; this wave validates selected claims, not every claim in all 94 documents.

## 4. Remaining Research work

- Continue claim-level source verification across the 94-document corpus.
- For each high-impact metric, record the exact publication date, data window, cohort/denominator, unit of analysis, sample selection and caveat.
- Check source freshness and whether later official documentation supersedes earlier claims.
- Keep third-party benchmarks separate from Roblox first-party platform data.
- Preserve historical snapshots and prior interpretations; append corrections rather than deleting the evidence trail.

## 5. Execution boundary

No Ruined Season telemetry was accessed. No experiments were approved or run. No retention, monetization, product, implementation or owner decisions were changed. This is a documentation and source-verification pass only.
