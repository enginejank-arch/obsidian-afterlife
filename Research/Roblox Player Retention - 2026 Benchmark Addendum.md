# Roblox Player Retention — 2026 Public Benchmark and Measurement Addendum
**Research date:** 2026-12-26  
**Purpose:** add real benchmark data to the existing retention playbook and clearly separate public competitor proxies from private cohort metrics.

## 1. What the platform says to measure
Roblox Creator Hub defines retention using first-play cohorts:
- D1: returned the day after first play.
- D7: returned seven days after first play.
- D30: returned 30 days after first play.
Daily and weekly cohort charts allow comparison across up to 10 days and 10 weeks. Roblox also exposes cumulative 7-day playtime/user, 7-day player conversion, 7-day revenue/user and 30-day revenue/user.
Source: https://create.roblox.com/docs/production/analytics/retention

Roblox Analytics also includes retention, engagement, acquisition, demographics, feedback, monetization and sales. For eligible games (100+ DAU in current documentation), similar-game benchmark scorecards provide context. Benchmarks are not a discovery algorithm score to game; they are a diagnostic comparison.
Sources:
- https://create.roblox.com/docs/production/analytics/analytics-dashboard
- https://create.roblox.com/docs/production/analytics

## 2. 2026 third-party benchmark: GameAnalytics
GameAnalytics' 2026 Roblox report analyzes 500+ Roblox titles with at least 1M monthly active users over Aug 2025–Jul 2026. This is a large-game sample, not all Roblox experiences and not a new-game benchmark.

| Game-level retention percentile | D1 | D7 | D30 |
|---|---:|---:|---:|
| P25 | 8.4% | 1.0% | 0.3% |
| P50 (median) | 10.3% | 1.6% | 0.5% |
| P75 | 12.9% | not stated in report text | not stated |
| P90 | 15.9% | not stated in report text | not stated |
| P99 | 22.2% | 9.1% | 4.7% |

**Important:** percentile values are independently calculated across games; do not assume P99 D1/D7/D30 all belong to one title. The median is not a target for every genre, device or acquisition source. GameAnalytics explicitly cautions that its sample covers integrated large games and is not a census of Roblox.

Other reported signals:
- Median Roblox player opens Roblox about 3 times/day across tracked games.
- 44% of players use both mobile and PC; 40.76% PC-only; 11.55% mobile-only.
- Median player daily time and spending are spread across multiple experiences.
- Top 1% of paying players spend disproportionately more; monetization is highly skewed.
Source: https://www.gameanalytics.com/reports/2026-roblox-report (updated Sep 1, 2026)

### Context from GameAnalytics 2025
GameAnalytics' 2025 report described a highly polarized distribution: casual players may leave quickly while core users have much longer sessions and more frequent returns. Its report notes that longer session time alone is not sufficient; cohort retention, repeat sessions and monetization should be evaluated separately.
Source: https://www.gameanalytics.com/reports/2025-roblox-report

## 3. What the benchmark implies (inference)
- A first-session experience should deliver the fantasy and first meaningful action quickly; the first two minutes are a critical diagnostic window, not a universal hard limit.
- D7 requires progression and reasons to revisit, not merely a daily reward.
- D30 needs depth, social continuity, collection/mastery or sustainable live operations.
- A game can have long average sessions and still weak D1/D7/D30; session length is not retention.
- High spend concentration means monetization averages can be distorted by a small payer tail. Protect fairness and segment payer cohorts.
- Roblox players sample many experiences, so repeat choice is a competitive achievement.

## 4. Public activity proxies — use carefully
| Public metric | Valid interpretation | Invalid interpretation |
|---|---|---|
| Concurrent users (CCU) | Current activity at capture time | D1/D7/D30 retention |
| Average CCU by week | Direction and stability of active demand | Unique returning users |
| Peak CCU | Event/viral reach | Sustainable audience |
| Visits | Accumulated join volume | Unique users or cohort return |
| Favorites / ratings | Directional interest/sentiment | Satisfaction or loyalty proof |
| Average playtime from trackers | Session-depth estimate | Return probability |
| Update frequency | Live-ops supply | Update effectiveness |
| Creator views | External attention | Player acquisition or retention |
| Search interest | Discovery intent | Play conversion |

## 5. Recommended competitor panel
For each of the Top 50 titles, store:
- 8–12 weeks of same-provider weekly average CCU, with capture timestamps.
- Daily CCU at matched UTC times where available.
- Visits, favorites, ratings and average playtime as separate columns.
- Dated updates, events, creator posts and shop price changes on the same timeline.
- Creator samples split by YouTube long-form, Shorts, TikTok and livestream.
- Proxy interpretation with confidence, likely confounders and a "not a retention rate" warning.

Calculate:
- Weekly CCU index = weekly mean CCU / baseline median weekly mean.
- Update-window change = (7-day post mean / 7-day pre mean) - 1; annotate seasonality and creator campaigns.
- Spike decay = excess CCU above baseline over time; do not call it retention.
- Creator velocity = video views / days since publish; compare similar formats and video ages.
- Sample concentration = top-three sampled creator views / all sampled creator views; this is only sample concentration.

## 6. Private metrics remain private
Only the experience owner or authorized analytics user can verify title-specific D1/D7/D30, playtime cohorts, funnel completion, payer conversion, ARPPU, revenue per user, LTV, refunds and acquisition-source retention. Public CCU/visits/videos cannot reconstruct these metrics accurately. If unavailable, record "private / not observed" rather than estimate.

## 7. Retention data capture template
| Title | Cohort start | Acquisition source | Device | Party size | D1 | D7 | D30 | 7D playtime/user | 7D revenue/user | Notes |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---|
|  | YYYY-MM-DD |  |  |  |  |  |  |  |  |  |

## 8. Sources
- Roblox Creator Hub Retention: https://create.roblox.com/docs/production/analytics/retention
- Roblox Creator Hub Analytics dashboard: https://create.roblox.com/docs/production/analytics/analytics-dashboard
- Roblox Analytics: https://create.roblox.com/docs/production/analytics
- GameAnalytics 2026 Roblox Benchmark: https://www.gameanalytics.com/reports/2026-roblox-report
- GameAnalytics 2025 Roblox Benchmark: https://www.gameanalytics.com/reports/2025-roblox-report
