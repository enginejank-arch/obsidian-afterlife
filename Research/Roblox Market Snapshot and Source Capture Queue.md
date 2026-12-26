# Roblox Market Snapshot, Source Capture Queue and Creator Samples
**Captured:** 2026-12-26  
**Status:** initial source-backed sample; not a complete title-by-title shop/history/creator audit.

## Current chart snapshot (Roblox charts, all devices and locations)
Source: https://www.roblox.com/charts?rbxp=208484415WHY  
Crawled: 2026-12-25/26 (search result snapshot; not a guaranteed exact capture timestamp).

Top Playing Now sample included Anime Pixel Legends (~1.1M), Blox Fruits (~976K), Steal An Egg (~750K), Chop a Tree and Grow an Egg (~379K), Fisch (~319K), Brookhaven (~273K), Adopt Me! (~241K), RIVALS (~199K), Murder Mystery 2 (~199K), 99 Nights in the Forest (~167K), The Strongest Battlegrounds (~143K), Dandy's World (~127K), Bee Swarm Simulator (~112K), and Fish It! (~96K). These are transient chart observations; do not treat them as stable rankings or retention.

## Historical public activity sample
A KodeGG YouTube video published 2026-08-29 titled "Top 50 Most Played Roblox Games — AUGUST 29, 2026 (Daily Player Count)" documents a ranked chart and describes its data as Roblox chart logging every 10 minutes. It is a third-party creator sample, not Roblox official analytics. Sample URL: https://www.youtube.com/watch?v=6tFAF_FsZxM
Important: the video's displayed creator account had ~1,520 followers and the video ~30 views at the crawl snapshot. It is useful as an example of a creator-format data artifact, not as evidence of broad creator reach.

## Creator coverage — required sampling standard
For every title, capture:
- 1 official developer update/trailer or creator spotlight (when available)
- 2 independent creator videos, preferably different formats (long-form guide/review and Shorts/TikTok clip)
- channel/creator name, title, URL, publish date, visible views/likes/comments and capture date
- sponsor/affiliate disclosure if visible
- content angle: update reaction, tutorial, challenge, roleplay, lore, exploit, review, social spectacle
- audience response sample: recurring requests, complaints, update anticipation, feature requests; qualitative only

Never invent creator samples or use an undated search snippet as a dated video record. YouTube and TikTok metrics change; preserve capture date.

## Shop/catalog capture — primary source distinction
Roblox Creator Hub documentation says creators can manage Shop through Monetization > Shop; the Item Catalog contains passes and developer products, with listed/unlisted visibility. Passes are always listed; developer products can be listed or unlisted. This is creator-side configuration and is not equivalent to a complete public in-experience shop catalog.
Documentation: https://create.roblox.com/docs/production/monetization/shop

For each title, separately capture:
1. Public game-page passes/products that are visible without joining.
2. In-experience shop screenshots or item names/prices where publicly inspectable.
3. Developer product prompts and limited-time offers only if directly observed.
4. Catalog timestamp, currency, regional availability, platform and whether price changed.
5. Classify: permanent convenience, progression acceleration, consumable, cosmetic, random reward, social/status, private server, access, subscription.
6. Flag randomized paid rewards, odds disclosure and any child-safety/ethical concerns.
If a shop requires joining or an authenticated account and cannot be inspected from public sources, mark **not publicly observable**; do not infer from third-party wikis.

## Dated update history — primary-source protocol
Roblox Activity History is a shared log of key game changes and identifies what changed, who changed it and when. Access may require creator permissions. Public research should prioritize official game update logs, creator-group announcements, official social accounts, developer forum posts and dated trailers.
Documentation: https://create.roblox.com/docs/projects/activity-history

For each title record at least the latest 12 dated updates where available. Capture date, title, URL, content category, new loop/system, event duration, monetization changes and player-facing promise. Calculate median update interval only with 6+ dated entries and explicitly disclose gaps.

## Strong current trend observations
- Roblox 2026 Replay identifies Brookhaven RP as the year's top experience by total hours, with Steal An Egg, 99 Nights in the Forest, Blox Fruits and Adopt Me! in the top five.
- Replay says players try ~18 new experiences and play ~26 total per month: discoverability and rapid first-session comprehension are major competitive pressures.
- Replay reports >3B monthly hours played with friends; social co-play is a platform-level behavior worth measuring.
- Roblox's Q3 2026 investor filing says about 40% of weekly "Recommended For You" top-100 games by impressions were created in the previous three months, indicating faster discovery turnover and stronger new-title competition.
- Independent ROLearn Q3 2026 readings show that some viral titles had steep monthly concurrent-player declines while established titles were steadier. This is third-party proxy data, not cohort retention and not proof of why players left.

## Sources
- Roblox 2026 Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox live charts: https://www.roblox.com/charts
- Roblox Shop documentation: https://create.roblox.com/docs/production/monetization/shop
- Roblox Activity History documentation: https://create.roblox.com/docs/projects/activity-history
- Roblox Q3 2026 investor filing: https://s27.q4cdn.com/984876518/files/doc_downloads/2026/11/RBLX-Q3-2026-8-K.pdf
- ROLearn Q3 2026 trend report: https://rolearn.dev/trend-reports/q3-2026-market-trends/
- KodeGG dated chart sample: https://www.youtube.com/watch?v=6tFAF_FsZxM

## Priority execution queue
P0: capture live chart snapshots and 3 title records (Brookhaven, 99 Nights in the Forest, RIVALS) end-to-end to validate schema.  
P1: capture current shop/catalog and 12-month dated update history for top 10.  
P2: collect 3 creator samples per title for top 10; then expand to all 50.  
P3: repeat activity snapshots weekly for 8 weeks to build trend direction rather than single-point rankings.  
P4: expand title coverage to 50; annotate missing private data as unknown.  
P5: link evidence to AFTERLIFE design implications and record proposals separately from approved specifications.
