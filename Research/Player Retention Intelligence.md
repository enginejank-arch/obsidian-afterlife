# Player Retention Intelligence — Definitions and Evidence Framework
**Snapshot:** 2026-12-26

## Measurement hierarchy
1. **True cohort retention (preferred):** D1, D7, D30, rolling retention, cohort size and acquisition source from creator analytics. Usually private; never infer from public CCU.
2. **Session behavior (private):** average session length, sessions/user/day, return frequency, tutorial completion, funnel conversion, party size and churn.
3. **Public activity proxies:** concurrent users, peak concurrent users, visits, favorites, likes, search rank, update cadence, creator coverage, community activity. These are noisy and can be affected by events, paid acquisition, bots, platform featuring and seasonality.
4. **Qualitative signals:** comments mentioning return intent, update anticipation, social obligations, collection goals, mastery and community identity. Treat as sampled opinion, not representative survey data.

## Proxy interpretation
- Sustained CCU across multiple independent snapshots is stronger than a single peak.
- CCU divided by daily active users is not an experience retention rate.
- Visits are cumulative entry events, not unique players.
- Favorites/likes are intent or sentiment proxies, not return behavior.
- Frequent updates may correlate with attention but do not prove retention.
- Creator video views measure off-platform reach, not in-game conversion.
- A viral spike followed by rapid decline suggests weak persistence only when comparable time-series data exists.

## Retention loop taxonomy
- Immediate: spawn clarity, first action in seconds, fast feedback, low-friction first reward.
- Session: round goals, escalating stakes, short-term unlocks, varied encounters, readable progress.
- Long-term: mastery, collections, meaningful progression, seasonal goals, aspirational cosmetics.
- Social: party continuity, friends joining, roles, cooperative dependency, rivalry, shared milestones.
- Live operations: dated updates, events, limited-time goals, transparent roadmaps, content cadence.
- Identity: avatar expression, titles, badges, customization, persistent player history.
- Return triggers: daily/weekly goals, unfinished goals, social invitations, event windows; avoid manipulative pressure and opaque odds.

## AFTERLIFE research hypotheses (not approved design changes)
- Social return may be strengthened by stable parties, clear lobby status and post-match group continuity.
- Horror retention may depend on tension pacing, readable objectives, fair failure feedback and meaningful variation rather than arbitrary difficulty.
- Asymmetric roles can create replay value when each role has distinct agency and counterplay.
- Persistent progression should reward mastery and identity without making new players feel permanently disadvantaged.
- Audio/visual feedback should communicate threat, objective state and reward without obscuring player information.
- Content updates should be evaluated for novelty, replayability, production cost and compatibility with the canonical API contracts.

## Per-title retention proxy capture sheet
| Field | Capture protocol |
|---|---|
| CCU | Record timestamp, platform, region if available; take repeated snapshots |
| Peak CCU | Record provider and exact time window |
| Visits | Record cumulative count and snapshot date |
| Favorites/likes | Record counts and ratio only if denominator/source is clear |
| Updates | Record official dated entries; compute intervals only with adequate sample |
| Creator coverage | At least 3 dated video samples where available; capture views/date |
| Search/discovery | Roblox Replay/search evidence or dated trend data |
| Retention label | Observed cohort / proxy only / unknown |
| Confidence | High / medium / low with reason |

## Publicly reported 2026 context
Roblox's 2026 Replay reports 130M+ DAU and 90B+ hours on platform; average players try about 18 new experiences and play about 26 experiences monthly. It also reports over 3B monthly hours spent playing with friends. These platform-level figures contextualize competition and social engagement; they do not disclose individual experience cohort retention.
Source: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
