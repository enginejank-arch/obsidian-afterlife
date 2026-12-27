# Ruined Season — Market, Platform and Technical Research Delta

**Research date:** 2026-12-26  
**Status:** External-source research and project-specific interpretation; no owner approval or implementation authorization.  
**Scope:** Current Roblox platform evidence, horror/survival discovery context, engineering documentation, and implications for Project 001 — Ruined Season.  
**Authority:** [[Development Intelligence/Deep Research - Ruined Season Project Audit]], [[Research/00 - Research Authority and Evidence Map]], current Project 001 specifications and owner-decision registers.  
**Research boundary:** No private Creator Hub analytics, private competitor telemetry, Roblox Studio, live game testing, playtesting or user study data was available.

## 1. Executive findings

1. **Horror has meaningful platform visibility, but demand is not guaranteed.** Roblox's 15 December 2026 Replay reports horror as its seventh-most-searched query of 2026, up 24% year over year. This is a platform-level search signal, not an addressable market estimate or forecast for Ruined Season.
2. **Discovery competition is unusually fluid.** Roblox says the average player tries about 18 new experiences and plays about 26 total games per month across four or more genres. The first-session promise and first meaningful action therefore need to be immediate and legible.
3. **Co-play is a product-relevant behavior.** Roblox reports more than 3 billion monthly hours spent playing with friends. Ruined Season's teamwork and asymmetric roles are directionally compatible with social behavior, but party formation, solo viability, role fairness and match continuity still need to be tested.
4. **Large-game retention benchmarks are low and highly selected.** GameAnalytics reports median D1/D7/D30 of 10.3%/1.6%/0.5% across 500+ games with at least 1M MAU, observed Aug 2025–Jul 2026. This is not a new-game target or prediction for Ruined Season.
5. **Mobile and PC must both be first-class.** GameAnalytics' device-use figure comes from a separate 17,000+ game integration pool and reports 44% of players used both PC and mobile during the period. This is not the same population as its 500+ 1M-MAU performance sample.
6. **The highest technical risks remain lifecycle correctness and durable state.** Current Creator Hub guidance reinforces server-side permission/value/context checks, especially for ProximityPrompt and world interactions; non-secure teleport data; DataStore transform and budget constraints; and receipt retry/concurrency behavior.
7. **Native matchmaking is an option to evaluate, not an automatic replacement.** Roblox's native service scores eligible servers using attributes/signals, while the existing Ruined Season design uses custom host-led lobbies, invitations, readiness and map votes. A native/custom/hybrid comparison should follow explicit party, role and privacy requirements.
8. **The correct next investment is evidence and integration, not more raw concepts.** The vault already has large visual/audio idea banks and many product/asset briefs. The next bottleneck is wiring approved design to executable gameplay, creating content, testing comprehension/fairness and measuring actual cohorts.

## 2. Current market and discovery evidence

### 2.1 Roblox Replay — published 15 December 2026

Roblox's annual Replay reports:
- More than 130 million daily active users and more than 90 billion platform hours in 2026.
- Horror was the seventh-most-searched query of 2026, up 24% year over year.
- More than 3 billion hours per month were spent playing with friends.
- The average player tried about 18 new games and played around 26 total games per month, across four or more genres.
- `99 Nights in the Forest` was among the top five games by total playtime.
- `Dandy's World` entered the global top 10 by hours in October; Roblox also highlighted `Scary Shawarma Kiosk: The ANOMALY` as a horror-search conversion example.

**Project implication:** Horror, survival and co-play have visible platform relevance. Ruined Season should be built around a sharply communicated player fantasy and a complete short session arc, not a vague genre label. The two-mode contrast (The Forgotten Valley / The Hollow Forest) can help discovery only if the mode identity is clear in the icon, thumbnail, title/description, first screen and first match.

**Caution:** platform search/playtime figures do not reveal the size of Ruined Season's addressable audience, the probability of discovery, or its expected concurrent users. Replay's examples are not direct design templates or performance guarantees.

Sources:
- [Roblox — The 2026 Roblox Replay, published 15 December 2026](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)

### 2.2 Adjacent experience landscape

The current Roblox horror spotlight page identifies a broad mix of escape, co-op and paranormal horror experiences; its featured examples include `DOORS`, `Piggy` and `Dandy's World`. Roblox Replay separately identifies `99 Nights in the Forest` as a top-five title by 2026 playtime and calls out `Dandy's World` and `Scary Shawarma Kiosk: The ANOMALY` in its horror discussion.

Use these as **adjacent reference experiences**, not all as direct competitors:

| Reference | Why it is relevant | What Ruined Season should investigate | What must not be inferred |
|---|---|---|---|
| 99 Nights in the Forest | Strong survival/horror visibility and top-five playtime context in Roblox Replay | Survival tension, group coordination, environmental progression and content cadence | Its audience, scale or mechanics are not transferable targets |
| DOORS | Roblox's official horror spotlight names it as a prominent horror experience | Clear encounter grammar, pacing, anticipation, readable player choices | Ruined Season should not copy its room structure or threat formula |
| Piggy | Official horror spotlight reference with a long-running chapter/escape structure | Learnability, episodic content, clear objectives and recognizable threat identity | Popularity does not establish fit for asymmetric PvP |
| Dandy's World | Replay notes its 2026 hours breakout and launch-trailer visibility | Distinct character identity, shareable moments and creator-facing presentation | Mascot-horror audience and loop are not equivalent to survival asymmetry |
| Scary Shawarma Kiosk: The ANOMALY | Replay cites an unusually strong search-to-play example for a 2026 horror term | Concrete, memorable premise and thumbnail/title promise | Its search conversion cannot be generalized to Ruined Season |

**Positioning hypothesis for validation:** Ruined Season's distinctive proposition is not simply “another Roblox horror game.” It is an asymmetric survival experience in which the threat role is controlled by a player and survivors coordinate against it, with two distinct environmental modes. The strongest differentiation candidates are fair readable counterplay, player-controlled threat mastery, meaningful survivor teamwork, mode-specific map identity and individual escape. This remains a product hypothesis, not measured market differentiation.

Sources:
- [Roblox — Horror experiences spotlight](https://www.roblox.com/spotlight/horror)
- [Roblox — The 2026 Roblox Replay](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)

## 3. Retention, session and device benchmarks

### 3.1 GameAnalytics 2026 Roblox Benchmark Report

GameAnalytics' report was last updated 1 September 2026. Its primary game-performance sample covers 500+ Roblox titles with at least 1 million monthly active users, during 1 August 2025–31 July 2026. Reported medians:
- D1 retention: **10.3%**
- D7 retention: **1.6%**
- D30 retention: **0.5%**
- Average daily session length per game: **9.8 minutes**
- Sessions per player per day per game: **1.56**

The report includes more than 4.76 billion sessions across the selected sample. These are large, established experiences, not typical newly launched games.

Device coverage is a separate statistic: GameAnalytics says the 44% PC+mobile figure is drawn from its broader pool of 17,000+ integrated Roblox games, not just the 500+ games with 1M+ MAU. It measures whether a player used devices during the period, not the fraction of sessions on each device.

**Project implication:**
- Design the first playable loop around clarity, agency and a meaningful action, but test how quickly new players understand their role rather than selecting a universal time target.
- Measure D1/D7/D30 only with mature first-play cohorts, and separately by mode, role, device, party size and acquisition source.
- Do not optimize solely for session length. Match completion, return intent, role fairness, co-play and reliability matter.
- Treat PC and mobile as core platforms. Test controller/console compatibility where the supported platform plan requires it.

**Caution:** GameAnalytics is a third-party selected-sample benchmark. Its statistics should not be averaged with Roblox's own benchmark cohorts or used as Ruined Season goals. Roblox's Creator Hub provides similar-game benchmarks only when the experience is eligible; use its live comparable set once available.

Sources:
- [GameAnalytics — 2026 Roblox Benchmark Report, updated 1 September 2026](https://www.gameanalytics.com/reports/2026-roblox-report)
- [Roblox Creator Hub — Analytics](https://create.roblox.com/docs/production/analytics)
- [Roblox Creator Hub — Retention](https://create.roblox.com/docs/production/analytics/retention)

### 3.2 Discovery implication

Roblox's 15 June 2026 discovery update states that Recommended for You expanded its observation window from 7 to 28 days to measure longer-term retention. Roblox's analytics documentation recommends optimizing retention, engagement and monetization before driving too much acquisition, and then using acquisition analytics to understand traffic sources and recommendation conversion.

**Project implication:** create a measurement plan that separates:
- first-play cohorts and mature D1/D7/D30 or D28 measures;
- organic Recommended for You acquisition from search, friends, ads, notifications, direct and off-platform referrals where available;
- new versus returning users;
- solo versus party arrivals;
- The Forgotten Valley versus The Hollow Forest;
- survivor versus threat;
- device class and game version.

A high-level “retention” number can conceal a mode, role or device failure. Do not combine separate acquisition channels into a single discovery claim.

Sources:
- [Roblox — Optimizing Discovery: How Great Games Reach Millions of Players, published 15 June 2026](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox)
- [Roblox Creator Hub — Analytics](https://create.roblox.com/docs/production/analytics)
- [Roblox Creator Hub — Discovery](https://create.roblox.com/docs/discovery)

## 4. Current technical guidance and direct implications

### 4.1 Trust boundary and world interactions

Roblox's current client/server security guidance says server-triggered actions need server validation of permission/context, payload structure and values. ProximityPrompt and other client-triggerable interactions are also exploitable: clients can manipulate local prompt properties; only Triggered has a built-in server distance check, while hold and trigger-ended signals do not.

**Ruined Season implication:** WaitingRoomServer's strict action schema, field allowlists and rate limits are a good lobby foundation, but they do not secure future gameplay interactions. Before ObjectiveService, ResourceService, CraftingService, ShelterService, CombatService or ThreatService can accept requests, add a server-owned interaction adapter that verifies:
- the player is currently admitted and in the correct match/revision;
- role/state/permission permits the action;
- target instance is the expected class and belongs to the loaded map;
- authoritative server distance, range, line-of-sight and obstruction checks;
- tool/item/recipe/cost ownership and quantity;
- action frequency, operation ID and replay/duplicate handling;
- the action is still valid when the durable transaction is committed.

Visual prompts and disabled states are UX, never authorization.

Source:
- [Roblox Creator Hub — Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### 4.2 DataStores and MemoryStores

Roblox DataStores persist across sessions and places in one experience. MemoryStores provide temporary high-throughput, low-latency data which expires and is not durable. UpdateAsync callbacks cannot yield; UpdateAsync reads the current value before updating and counts against both read and write limits. Studio DataStore access can touch the same live data as the client application, so Roblox recommends using a separate test version rather than enabling Studio API access against production.

**Ruined Season implication:**
- Keep profiles, durable match/result/reward obligations and role history in durable stores.
- Consider MemoryStore only for ephemeral cross-server coordination after its consistency, expiry and recovery semantics are specified.
- Keep UpdateAsync transforms bounded, deterministic, non-yielding and safe to re-run.
- Budget both read and write requests; add queueing, backoff and ambiguous-result reconciliation.
- Never use the live production data namespace for Studio testing. Create a separate test experience/version and separate test keys.

Sources:
- [Roblox Creator Hub — Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
- [Roblox Creator Hub — Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)

### 4.3 Teleport and reserved-server admission

Roblox requires TeleportAsync from server scripts. TeleportData is visible to the client and unencrypted; it must not contain secret or authoritative player/economy state. Creator Hub describes an Access Control for Places mode named **Secure within universe only**, under which non-start places are entered through server-initiated teleports within the experience; Roblox notes that this setting is suitable for places exclusively using reserved servers.

**Ruined Season implication:** the current MatchBackend sends LobbyId and MatchId as lookup hints and MatchArrivalService checks source identity, reserved-server identity and the durable roster/record before admission. This matches the trust boundary in principle. Before release:
- verify the start/match Place configuration in Creator Dashboard;
- consider Secure within universe only for the reserved MatchPlace if it fits the intended join/friend/deep-link UX;
- verify Direct Access Control overrides;
- keep only non-secret transfer hints in TeleportData;
- test full, partial, failed, retried and late arrival, plus invalid source/server/payload cases.

The current project still has zero PlaceId sentinels in its imported baseline, and live place access settings were not inspected.

Sources:
- [Roblox Creator Hub — Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [Roblox Creator Hub — Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers)

### 4.4 Developer-product receipts

MarketplaceService documentation says ProcessReceipt should be assigned once in a single server-side Script for all developer products. A receipt may be processed on two servers simultaneously if a player changes servers before the first callback returns. NotProcessedYet has no time-based retry; the callback is called again when the player joins or successfully initiates another purchase. Even PurchaseGranted can remain unresolved if backend acknowledgement fails.

**Ruined Season implication:** the single MonetizationService path is an appropriate ownership boundary, but production requires durable PurchaseId idempotency across servers, lease-safe profile mutation, recovery on rejoin, duplicate callback tests and a receipt acknowledgement state that is not confused with local profile success. The current catalog is empty and no real product IDs/grants are approved.

Source:
- [Roblox Creator Hub — MarketplaceService / ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)

### 4.5 Native matchmaking

Roblox's native matchmaking filters out servers that are full, private, reserved or shutting down, then scores eligible servers using weighted attributes/signals such as skill, language and player/server characteristics.

**Ruined Season implication:** custom host-led lobbies may still be necessary for host control, party continuity, player-selected mode/map, readiness and asymmetric role composition. Before broadening the custom queue system, compare:
- custom lobby + custom assignment;
- native matchmaking for eligible public server placement plus a custom party/lobby layer;
- a hybrid that uses native signal scoring where its semantics fit while retaining authoritative reserved-server match transfer.

Do not assume native matchmaking can replace private party invitations, role assignment or match transfer records. No option is approved by this research.

Source:
- [Roblox Creator Hub — Matchmaking](https://create.roblox.com/docs/matchmaking)

## 5. Project-specific implications and test hypotheses

These are research proposals, not new owner-approved requirements.

| ID | Hypothesis | Minimum test | Primary measure | Guardrails |
|---|---|---|---|---|
| RS-EXP-001 | Players understand the asymmetric role fantasy before the first match begins | Short prototype onboarding test with new players; separate survivor and threat roles | Correct role/goal comprehension | Queue friction, confusion, fairness perception |
| RS-EXP-002 | The two modes are recognizable and meaningfully distinct | Blind mode/map recognition using thumbnails, lobby cards and first playable moments | Correct mode identification | No misleading promise, equal visual readability on mobile |
| RS-EXP-003 | Threat telegraphs communicate timing and counterplay | Warden/disaster scenario tests at multiple devices, distance and effects settings | Correct warning/action interpretation | Avoid false positives, hidden cues, unfair role advantage |
| RS-EXP-004 | Party play improves coordination and return without making solo players feel excluded | Solo/party usability tests and later cohort segmentation | Objective completion and return by party size | Queue time, role balance, solo viability |
| RS-EXP-005 | A complete match arc increases rematch intent | Prototype result/reward/return flow test | Rematch intent and successful return | Durable reward delivery, honest outcome display, disconnect recovery |
| RS-EXP-006 | Mobile-first HUD/cue simplification improves comprehension | Phone-size test, one-hand input, speakers/mono/mute and low-graphics modes | Task success and comprehension | Accessibility parity, performance, screen clutter |
| RS-EXP-007 | A hybrid matchmaking model reduces friction without breaking party semantics | Instrument equivalent lobby placement flows when a real prototype exists | Time-to-match and balanced roster rate | Party splits, role fairness, reserved-server admission integrity |

## 6. Priority recommendations

### P0 — Do before expanding content
1. Resolve the MatchPlace composition root and full startup/readiness/shutdown sequence.
2. Resolve the sole writer for MatchBackend transfer records without dual persistence authorities.
3. Add per-acquisition profile lease fencing and per-user ordered mutations.
4. Design durable match results, per-player reward obligations and per-player return ledgers.
5. Add VoteId/generation protection to map-vote finalization.
6. Implement server-trusted world interactions for objective/resource/crafting/shelter/combat/threat systems.
7. Set and verify actual PlaceIds, place access and reserved-server configuration.
8. Author at least one complete vertical-slice map with validated manifest, objective graph, spawns, resource nodes and shelter zones.

### P1 — Prove the player experience
1. Implement one complete loop from lobby through reserved match, gameplay, result, reward and return.
2. Build production client/shared runtime and the minimum HUD/screen protocol.
3. Test both mode identities, role comprehension, threat fairness and solo/party experience.
4. Establish mobile performance and input budgets, plus PC/controller support as scoped.
5. Add instrumented cohorts and reliability/fairness telemetry before public launch.

### P2 — Expand only after evidence
1. Broaden map/objective/recipe/catalog content after runtime asset pipeline is proven.
2. Promote audio/animation/UI prototypes only through explicit review and integration.
3. Expand cosmetic/product catalogue only after core value, ethical UX and owner approval.
4. Add long-term progression/live operations only when cohort evidence identifies a real need.

## 7. What this research does not decide

- Current player counts, minimum/maximum roster, role assignment ratio or match duration.
- Solo queue, role queue, skill rating or party splitting.
- Threat abilities, cooldown values, objective graphs or map selection policy.
- Downed/revive, escape, win/loss, disconnect, AI fallback or rejoin rules.
- Reward amounts, experience curve, currency values or monetization catalogue.
- Product IDs, prices, grants or implementation.
- Place IDs and published place access configuration.
- Whether to adopt Roblox native matchmaking, a custom queue or hybrid.

These remain under the Project 001 owner decision register and canonical design/contract authorities.

## 8. Evidence and limitations

This research is a desk review of public Roblox and GameAnalytics sources, existing vault design/research/architecture and the current static code audit. Sources may change. The Replay report is a platform-level annual summary; GameAnalytics is a selected sample of large established games; Creator Hub describes current platform capabilities; none supplies Ruined Season private telemetry.

No claim is made that Ruined Season is playable, integrated, tested, eligible for benchmarks, monetized, launched or production-ready. No actual player preferences, retention values or competitor private metrics were measured.

## 9. Sources

1. [Roblox — The 2026 Roblox Replay, 15 December 2026](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next)
2. [Roblox — Optimizing Discovery: How Great Games Reach Millions of Players, 15 June 2026](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox)
3. [GameAnalytics — 2026 Roblox Benchmark Report, last updated 1 September 2026](https://www.gameanalytics.com/reports/2026-roblox-report)
4. [Roblox Creator Hub — Analytics](https://create.roblox.com/docs/production/analytics)
5. [Roblox Creator Hub — Discovery](https://create.roblox.com/docs/discovery)
6. [Roblox Creator Hub — Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
7. [Roblox Creator Hub — Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
8. [Roblox Creator Hub — Memory stores](https://create.roblox.com/docs/cloud-services/memory-stores)
9. [Roblox Creator Hub — Teleport between places](https://create.roblox.com/docs/projects/teleport)
10. [Roblox Creator Hub — MarketplaceService / ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
11. [Roblox Creator Hub — Matchmaking](https://create.roblox.com/docs/matchmaking)
12. [Roblox — Horror experiences spotlight](https://www.roblox.com/spotlight/horror)
13. Existing vault research: [[Research/2026-12-26 Maximum Research Swarm Synthesis]], [[Research/2026-12-26 Player Retention Evidence Atlas and AFTERLIFE Measurement Plan]], [[Research/2026-12-26 Visual Audio Product and Retention Deep Research Expansion]], [[Research/00 - Research Authority and Evidence Map]].


## 10. Competitive landscape cross-reference

The direct 1-vs-all category and the potential positioning distinction are detailed in [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]]. Key correction: a player-controlled killer versus survivors is an established Roblox structure (e.g., Forsaken and Violence District), and Roblox has highlighted Monster in the Mansion as an upcoming asymmetrical survival-horror experience. Ruined Season should validate its two threat fantasies, particularly the environmental-disaster controller in The Forgotten Valley, rather than claim the category itself is new.

All competitor information is a dated public snapshot. Recheck live experience listings before using server sizes, update dates, launch status or visit fields in later decisions.


## 11. Roblox Replay methodology and platform-signal interpretation — refreshed 26 December 2026

Roblox published *The 2026 Roblox Replay* on **15 December 2026**. The methodology matters because the report combines distinct evidence types and observation windows.

### 11.1 What the headline numbers mean

- Roblox reports more than 130 million daily active users and more than 90 billion platform hours; the footnote dates these scale figures **as of 30 September 2026**, not as a full-year average.
- The article says the average player tries about 18 new games per month and plays about 26 total games across four or more genres. This supports a competitive first-session environment, but does not reveal how often any particular player will try or return to Ruined Season.
- Horror ranked seventh among the year's searched Roblox queries, up 24% year over year. Search analysis covers **1 January–31 October 2026**, compared with the same period in 2025. Because the volume is large, the top-search-result analyses used a **1% random sample**; Roblox says this closely approximates full-population rankings and user counts.
- Roblox reports more than 3 billion hours per month spent playing with friends. This is a platform-scale co-play signal, not proof that a new asymmetric game will achieve healthy party formation or social retention.
- The report's Ipsos survey covered 2,401 Gen Z Roblox users ages 13–28 across eight markets in November 2026; the U.S. sample was 800. The headline that 83% of surveyed U.S. Gen Z players value socializing is survey context, not a universal estimate for all Roblox users or Ruined Season's audience.
- The report's 2027 creator outlook says more than 80% of the top 100 games by hours engaged used AI tools during the seven days ending 30 September 2026, while published games using AI grew more than 50% quarter over quarter. This is reported tool usage and a platform forecast, not evidence that AI use caused success or that a specific tool should be adopted.

**Interpretation:** Roblox's public data supports the relevance of horror discovery and social play at platform level. It does not establish Ruined Season's addressable market, likely CCU, revenue, acquisition cost, retention, or probability of success. The sample window, survey population and as-of dates must travel with every reused statistic.

### 11.2 Product implications that remain hypotheses

1. **Promise accuracy is part of product quality.** The experience name, icon, thumbnail, description, gameplay video and first playable minutes should tell the same story. Do not use a horror image or title promise that the actual selected mode cannot deliver.
2. **Make the two threat fantasies legible.** A new player should understand whether they are entering The Forgotten Valley's player-controlled environmental disaster or The Hollow Forest's Warden hunt, what their role is, and what meaningful counterplay exists. This is a comprehension hypothesis, not confirmed differentiation.
3. **Treat co-play as a system, not a slogan.** Invite/join, party continuity, role selection, mixed-experience parties and a fair solo experience need to work in the actual match lifecycle before social discovery claims are made.
4. **Do not chase platform scale.** Competitor CCU, Roblox-wide hours, search rank, or the AI-tool statistic are not Ruined Season forecasts or requirements. Build and test the core loop before expanding content or production scope.

## 12. Roblox Recommended for You measurement semantics — current documentation check

Roblox's 15 June 2026 discovery update expanded the Recommended for You (RFY) evaluation from a seven-day view to a 28-day view. Current Creator Hub documentation describes a set of signals rather than one magic ranking number.

### 12.1 Keep acquisition cohorts separate

- **Play-through rate (PTR)** and **first-play bounce** are based on users who first joined organically from the Home RFY surface. Roblox explicitly excludes traffic acquired from other surfaces from these RFY signals.
- **First-play bounce** is reported in two session-length bands: under 60 seconds and 61–180 seconds. It is a negative signal; those bands are not Ruined Season's design targets or acceptable quit-time thresholds.
- **Day 1**, **Day 2–7**, and **Day 8–28** play days/playtime measure behavior of the cohort initially acquired through organic RFY. A user from that cohort may later return through Continue or another surface and still contribute to the later cohort windows.
- Other sources—search, sponsored/ads, social/external referrals, direct, friend joins and private servers—must remain distinct in the game's own acquisition analysis. They are not interchangeable with organic RFY.
- The platform describes additional signals including intentional co-play days, qualified sessions, spend days and Robux spent. No single signal determines ranking. Roblox also notes seasonality, competitor performance and changes to Home traffic can affect impression volume.

A newly published experience does **not** have to wait 28 days before early discovery signals exist: first-session PTR/bounce and early Day 1 signals begin first, with later cohort windows maturing over time. Do not label immature D7/D28 cohorts as zero, and do not compare cohorts with different observation maturity.

### 12.2 Ruined Season analytics and validation design

When the experience is operational and its analytics are implemented, use two complementary evidence layers:

**Creator Analytics layer**
- Capture Home RFY impressions, plays, PTR, first-play bounce bands, and per-user playtime/play days in the documented D1, D2–7 and D8–28 windows.
- Keep the Home RFY cohort separate from ads, search, friends, social and other sources. Do not blend them into a single discovery-performance claim.
- Use Roblox's available dashboard definitions and maturity windows; do not assume every metric supports every desired cross-breakdown.

**Project event layer**
- Instrument first meaningful action, role/mode comprehension, objective interaction, time to first useful decision, match completion, escape/elimination, disconnect/rejoin, party continuity and post-match rematch intent.
- Segment where sample size and privacy rules permit: mode, role, device/input, party size, new/returning status, experience level, map, build version and acquisition source.
- For fairness, pair outcome telemetry with latency/network conditions and player-reported fairness. Server correctness and perceived fairness are related but distinct.
- Test uncoached first sessions. Record the first wrong interpretation, first stalled decision, failed interaction and self-correction rather than coaching players through the intended route.

**Do not set numerical retention, bounce, session-length, win-rate, monetization or population targets from this desk research.** The project has no verified live retention cohort or playtest data. The correct current status remains **Not measured**.

## 13. Research source register — refreshed 26 December 2026

1. [Roblox — The 2026 Roblox Replay, published 15 December 2026](https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next) — platform scale, search, co-play, creator outlook and explicit methodology/observation dates.
2. [Roblox — Optimizing Discovery: How Great Games Reach Millions of Players, published 15 June 2026](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox) — 28-day Recommended for You update.
3. [Roblox Creator Hub — Discovery](https://create.roblox.com/docs/discovery) — current signal definitions, including PTR, bounce windows and D1/D2–7/D8–28.
4. [Roblox Creator Hub — Discovery FAQ](https://create.roblox.com/docs/discovery-faq) — explicit RFY cohort/source semantics, later returns, signal behavior, and metadata guidance.
5. [Roblox Creator Hub — Retention](https://create.roblox.com/docs/production/analytics/retention) — cohort and retention definitions.
6. [GameAnalytics — 2026 Roblox Benchmark Report, updated 1 September 2026](https://www.gameanalytics.com/reports/2026-roblox-report) — selected established-game benchmark sample; not a Ruined Season target.


## 14. Current Roblox communication, content-maturity and receipt API refresh — 26 December 2026

This is a current platform-policy reference for future implementation and release review. It does not approve a chat feature, product catalog, content rating or implementation migration.

### 14.1 Player communication surfaces

Roblox defines chat as any feature that allows players to hold a back-and-forth conversation in under 60 seconds. Player-to-player chat surfaces of that kind must use TextChatService, including chat windows/bubbles, team messages, DMs, custom chat, radios, phones and other message UIs. Do not create an alternate rapid text-chat route outside the platform service.

Roblox treats a fixed, finite gameplay-intent preset list differently from chat. A coordination wheel can remain a product candidate only when it is not a slow-motion free-text channel or a way to encode arbitrary messages. Current preset-system guidance also requires:
- presets are fixed, curated, context-relevant and complete statements of immediate gameplay intent;
- no questions, social probing, real-world contact/identity references, coded alphabets/numbers or sequencing that enables arbitrary conversation;
- the UI is visually distinct from native free-form chat and labels presets as system presets when shown in chat;
- all preset content is passed through TextService:FilterStringAsync();
- at least a 10-second rate limit per send;
- 12 or fewer displayed presets for the Universe;
- avoid terminal punctuation so preset text is not confused with ordinary chat.

Player-editable text visible to others (for example names, signs or bulletin-board text) is not chat only when it is filtered and rate-limited to at least one minute per player, with no reply/conversation feature. A separate free-form reply surface would be chat and must follow TextChatService rules.

**Ruined Season application:** the archive's preset-ping suggestion remains a candidate, not an approved system. Prefer Roblox Quick Words or a finite mode-specific tactical set. Do not design free text, radio DMs, player-written pings or a custom chat surface into V1 without a separate policy and implementation review.

Sources: [Roblox — Chat system guidelines](https://create.roblox.com/docs/chat/guidelines); [Roblox — Preset system guidelines](https://create.roblox.com/docs/chat/preset-system-guidelines); [Roblox — TextChatService](https://create.roblox.com/docs/chat).

### 14.2 Content maturity and horror disclosure

The current Creator Hub content-ratings page describes a Roblox content maturity rating plus, in supported regions, an IARC regional rating. Roblox-specific maturity bands are Minimal, Mild, Moderate, Content May Vary and Restricted. Their access implications differ; for example, Moderate is eligible for Roblox Select and standard Roblox, Content May Vary is for age-checked users 16+, and Restricted is for age-verified users 18+. These are platform access labels, not design targets or predictions for this game.

The questionnaire asks about both what exists and how often it occurs. For horror specifically, Roblox distinguishes scary elements (frightening but not disturbing) from horrifying elements (unsettling or disturbing) and asks whether they occur not often, often or very often. Violence disclosure covers humans and non-humans, including monsters, as well as intensity, frequency, realism, character reactions and whether violence is directly shown, inferred or merely referenced.

Ruined Season is a horror concept, but no rating should be pre-assigned from the genre name or this research. When actual maps, animations, sound, character reactions, effects and marketing assets exist, review the most mature/extreme content players can encounter and answer the current Creator Hub questionnaire from the shipped build. Re-submit when material content changes. Incorrect ratings can limit access and trigger moderation consequences; absence of required ratings can restrict playability.

Sources: [Roblox Creator Hub — Content ratings](https://create.roblox.com/docs/production/promotion/content-ratings); [Roblox Support — Content Maturity Ratings](https://en.help.roblox.com/hc/en-us/articles/8862768451604-Content-Maturity-Ratings).

### 14.3 Developer-product receipt registration: current API options

The current MarketplaceService API reference exposes both the legacy ProcessReceipt callback and BindReceiptHandler(). The reference describes BindReceiptHandler as an alternative for developer-product receipts (and a handler path for Robux transfers): filtered handlers can claim selected product IDs, and a catch-all can handle remaining products. A matching bound handler takes precedence; unmatched developer-product receipts fall through to ProcessReceipt.

At the same time, the current Developer Products guide still explicitly instructs creators to use ProcessReceipt, validate the user/product/receipt and acknowledge only after the benefit is granted. The current Ruined Season MonetizationService uses one ProcessReceipt callback and the catalog remains empty.

**Decision:** do not switch the current source to BindReceiptHandler merely because the API exists. Keep the present one-owner receipt path until OD-050 and the monetization/API contracts are reviewed. Never create overlapping handlers that can both believe they own the same product or grant. Whichever registration surface is chosen must route to the same durable purchase identity, single profile writer, and idempotent grant confirmation. Unknown/unavailable outcomes remain unacknowledged and retryable.

Sources: [MarketplaceService API reference](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService); [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products); [ReceiptType](https://create.roblox.com/docs/reference/engine/enums/ReceiptType).

### 14.4 Persistence retry and unknown-outcome requirements

Current Roblox DataStore best practices explicitly recommend processing retries in order for each key, exponential backoff with jitter for transient failures, and treating a failed call as potentially committed when its outcome is unknown. UpdateAsync() is recommended when mutations depend on the current value or multiple servers may update the same key. Its callback must not yield; transforms must be safe to re-evaluate.

This supports the P0-K per-UserId queue and stable operation/fingerprint design. It does not itself create the queue, lease fence, reward ledger or shutdown coordinator in Ruined Season. The current PlayerDataService retry path is fixed-attempt and has no encompassing per-user FIFO; this remains a source/design gap, not a platform guarantee.

Source: [Roblox Creator Hub — Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices).

### 14.5 Current project verification boundary

- No production chat/preset system exists in the tracked runtime.
- No content-rating questionnaire has been submitted for Ruined Season; no rating is asserted here.
- Current ProcessReceipt implementation remains source-present; no developer product IDs or grants are approved.
- No live purchase test, content-rating review, Studio test, live telemetry or player test was performed.



## 15. Official-source revalidation — 27 December 2026

The following Creator Hub and Roblox newsroom pages were rechecked on 27 December 2026. This is a source-semantics update, not an implementation, owner decision or measurement result.

### 15.1 Recommended for You metrics and cohort boundaries

The current Creator Hub Discovery page lists play-through rate and first-play bounce as the highest-priority first-session signals, followed by play days per user and playtime per user. It separately lists intentional co-play days, qualified play sessions, spend days and Robux spent per user. The page defines first-play bounce in under-60-second and 61–180-second bands, and play days in D1, D2–7 and D8–28 windows. The signals are based on users organically acquired from Home's Recommended for You surface; acquisition from ads, search, friends, curation, social media and other sources is excluded from the RFY ranking stage. Later D2–28 behavior for an RFY-acquired cohort can include returns through other surfaces.

**Implication:** preserve acquisition source at cohort entry, and do not merge RFY first-session measures with all-source retention. Measure player comprehension and friction in the game; do not optimize for bounce or session duration at the expense of actual player value.

Sources: https://create.roblox.com/docs/discovery ; https://create.roblox.com/docs/discovery-faq

### 15.2 DataStore retry ordering and unknown write outcomes

The current DataStore best-practices page explicitly says retries must be processed in order for each key: an older request retried after a newer successful write can overwrite newer state. It recommends bounded exponential backoff with jitter for transient errors, prefers UpdateAsync when writes depend on current values or concurrent writers may exist, and warns that a failed write response does not prove the backend did not complete the write. The player-data/purchasing guide demonstrates per-key queues that keep retries and later operations serialized.

**Implication:** a retry loop inside one call is not, by itself, proof of per-user ordering across concurrent mutations, retries, profile release, cache publication and shutdown. Preserve one ordered queue per profile key and reconcile unknown outcomes using stable operation identities before retry/refund decisions.

Sources: https://create.roblox.com/docs/cloud-services/data-stores/best-practices ; https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits ; https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

### 15.3 Secure teleport payload boundary

The current teleport guide confirms that TeleportAsync is server-side and that teleport data is visible to clients and unencrypted. Secure currency, inventory and authoritative admission state must therefore be recovered from server-side persistence/backend records, not trusted from teleport payloads. The secure place-access setting should be selected deliberately for a reserved-server experience.

Source: https://create.roblox.com/docs/projects/teleport

### 15.4 Monster in the Mansion launch-state conflict

Roblox's September 2026 Fall Games Preview described Monster in the Mansion as coming in early September. A November 2026 Standout Games article still described it as "coming soon this winter." The two official newsroom snapshots conflict on timing; the current search pass did not establish a verified live experience page or actual launch state.

**Disposition:** classify its launch status as Unknown/unverified until a current official experience listing or direct playable check confirms it. Do not use it as a currently launched competitor or infer live feature behavior from preview copy.

Sources: https://about.roblox.com/newsroom/2026/09/roblox-fall-games-preview ; https://about.roblox.com/newsroom/2026/11/new-standout-games-to-check-out-on-roblox-this-month

