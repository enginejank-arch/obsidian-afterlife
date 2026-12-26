# Top 50 Competitive Intelligence Database — Schema and Operating Rules
**Version:** 1.0  
**Capture baseline:** 2026-12-26  
**Purpose:** make the existing Top 50 Roblox comparative list auditable at title and observation level. This is a research database, not an implementation spec.

## Database design
Use one stable title record plus append-only observations. Never overwrite an old price, update date, creator metric or activity count; add a new observation with a capture timestamp.

### Entity model
| Entity | Primary key | Required fields | Rule |
|---|---|---|---|
| Title | title_id | canonical_title, creator_studio, Roblox_url, cohort_basis, genre, audit_status | One canonical record per experience; aliases stored separately. |
| ShopItem | shop_item_id | title_id, item_name, item_type, price, currency, capture_time_utc, source_url, source_class, region, purchase_repeatability, effect | One row per offer and capture. Separate game passes, developer products, subscriptions, private servers, event shop and off-platform UGC. |
| UpdateEvent | update_id | title_id, date_utc, title, category, summary, source_url, source_class, official_status | Classify content, balance, bugfix, event, shop rotation, teaser or metadata-only. |
| CreatorSample | creator_sample_id | title_id, platform, creator, video_title, url, publish_date, views_at_capture, likes_at_capture, comments_at_capture, format, capture_time_utc | A real identifiable post/video; never use a channel's lifetime total as video reach. |
| ActivitySnapshot | snapshot_id | title_id, capture_time_utc, provider, metric, value, window, source_url, source_class | Preserve provider and exact time; do not merge asynchronous samples into a synchronized ranking. |
| ProxyInterpretation | proxy_id | title_id, observation_window, proxy, interpretation, confidence, confounders | Inference only; never label as D1/D7/D30. |
| EvidenceLink | evidence_id | entity_id, field, source_url, source_class, retrieved_at_utc, confidence, notes | Every volatile claim points to a dated source. |

### Standard controlled vocabularies
- **Source class:** Primary developer; Roblox platform; Creator first-party; Third-party tracker; Community wiki; News/industry research.
- **Confidence:** A = primary/direct and date-matched; B = reliable independent observation; C = secondary/indirect; D = inference or conflicting/undated.
- **Shop type:** pass; developer product; subscription; private server; event currency/item; avatar/UGC; bundle; unknown.
- **Update category:** major content; minor content; balance; bugfix/performance; seasonal event; shop rotation; teaser; metadata-only.
- **Creator format:** long-form gameplay; tutorial/guide; update reaction; challenge; roleplay/story; livestream; Short; TikTok; compilation.
- **Audit status:** not started; partial; price verified; update history verified; creator panel sampled; activity series started; audited (public evidence complete); blocked/private.

## Capture protocol
1. Capture exact local/UTC timestamp, Roblox region/account context where relevant, URL and source class.
2. Shop: capture every currently visible offer, item price, currency, permanent/repeatable status and gameplay effect. Mark regional pricing and personalized offers. A third-party price list is a lead, not a verified in-game price.
3. Updates: capture the latest 10–12 player-facing official release notes or Roblox event cards. Metadata edits, title countdown changes and build uploads do not count as content updates unless a player-facing change is described.
4. Creators: sample YouTube long-form, Shorts and TikTok separately. At minimum collect three real dated posts per title as a starter panel; mature panel target is 20 relevant posts/platform/window. Record video-level metrics at capture time.
5. Activity: collect same-provider CCU at fixed times (e.g., daily 12:00 UTC and 20:00 UTC), plus weekly average CCU if available. Preserve visits, favorites, ratings, votes and average playtime as separate lifetime/session proxies.
6. Interpret: compare update windows with pre/post activity baselines and decay curves. Do not infer causation from temporal coincidence.
7. Audit private metrics: D1/D7/D30, payer conversion, ARPPU, LTV and cohort churn remain private unless a developer discloses them or provides analytics.

## Retention proxy framework
| Public signal | What it can indicate | What it cannot prove | Recommended analysis |
|---|---|---|---|
| Matched-time CCU series | Active demand, volatility, event spikes | Unique users or cohort retention | 7/28-day mean, median, coefficient of variation, post-event decay |
| Weekly average CCU | Sustained activity direction | D7/D30 retention | Week-over-week change across at least 8 weeks |
| Visits | Cumulative join volume | Unique players, session frequency | Change over time only if snapshots are available |
| Favorites / like ratio | Public intent and sentiment | Repeat behavior | Normalize by visits cautiously; platform exposure bias |
| Average playtime | Session depth proxy | Return probability or cohort retention | Track provider/time; compare genre peers only |
| Creator sample views | External attention/discovery | In-game conversion | Views per day, creator concentration, topic and format |
| Update timing | Live-ops rhythm | Update effectiveness | Compare matched pre/post windows and similar weekdays |
| Event participation badges | Completion/participation at scale | Unique event retention | Badge award counts over time, with availability caveat |

### Suggested calculated indicators
- **CCU index:** current matched-time CCU / baseline median CCU.
- **Update lift:** (7-day post-update mean CCU / 7-day pre-update mean CCU) - 1; annotate holidays, platform-wide events and creator spikes.
- **Decay half-life:** days until post-update excess CCU falls halfway back toward baseline; only compute with sufficiently frequent observations.
- **Creator velocity:** video views / elapsed days since publication; compare only similar formats and ages.
- **Creator concentration:** top 3 sampled creator views / total sampled views; explicitly label as sample concentration, not total market share.
- **Update interval:** median days between verified player-facing updates, with sample count and date range.

## Current cohort policy
The canonical Top 50 remains a curated cross-era sample, not an official rank 1–50 list. The first intensive queue is the Roblox 2026 Replay annual playtime top ten. Queue 2/3 continue to follow the canonical comparative register, with additions only when selection rationale is documented.

## Source and quality safeguards
- Roblox official experience page, events, developer announcements and in-experience shop are preferred for current product facts.
- Official creator channels are preferred for developer-produced videos; independent creators are valid samples when the exact video and publication date are identifiable.
- Third-party trackers can support activity time series, catalog-change history and discovery, but label them as third-party and preserve the provider.
- If sources conflict, store both observations and flag conflict; do not silently choose a convenient number.
- A missing price, creator sample or changelog is an explicit unknown, not an invitation to estimate.
- No automated scraping, testing, implementation or deployment is authorized by this research file.

## Completion definition
A title is **audited (public evidence complete)** only when it has: a dated current catalog capture or explicit inaccessible/unknown record; 10+ dated player-facing update entries where available; at least three identifiable creator samples across available formats; an eight-week activity series or documented provider limitation; and a proxy interpretation with confidence/confounders. Private cohort retention is not required and must remain marked private.
