# Pure Obsidian Vault Intelligence Memory — Platform, Product and Systems Research Update

**Research date:** 2026-12-26  
**Scope:** Roblox platform documentation, 2026 discovery signals, security, persistence, monetization, mobile/world performance and Ruined Season design implications.  
**Status:** Research synthesis — proposals only; no production claims.

---

## 1. Executive findings

1. Roblox's 2026 Replay reports more than 130 million daily active users and 90 billion hours engaged. It says the average player tries about 18 new experiences and plays around 26 each month. This is platform-level evidence of high discovery churn, not a retention estimate for Ruined Season.
2. Roblox identifies horror as a strong discovery interest in 2026: "horror" was the seventh-most-searched query and rose 24% year over year. The same report describes horror titles and search-to-play conversion examples. This supports category demand, not a guarantee that a new horror game will succeed.
3. Roblox reports 476 million avatar appearance updates per day. Identity and expression are therefore a relevant product surface, but the number is platform-wide and does not prove willingness to pay for Ruined Season cosmetics.
4. Roblox's current guidance strongly supports server-side authority, strict remote validation, session-aware player data, atomic purchase handling and durable-vs-ephemeral storage separation.
5. Roblox's current reserved-server guidance uses HttpService:GenerateGUID(false), TeleportOptions.ReservedServerId and TeleportService:TeleportAsync(). This matches the updated MatchBackend 1.1 contract.
6. Roblox's instance streaming documentation identifies faster join times, lower memory use and improved performance as benefits. Ruined Season's two atmospheric maps should use a streaming-aware content and manifest design, not assume every client can hold the entire world at once.
7. Analytics guidance distinguishes retention cohorts, engagement, acquisition and monetization. Ruined Season must define its own events before launch; public competitor CCU, visits, likes and views must never be labeled D1/D7/D30 retention.

## 2. Official platform evidence

### 2.1 Discovery and category demand

**Roblox 2026 Replay**, published December 15, 2026:
- More than 130M daily active users and 90B hours engaged.
- Average player tries about 18 new experiences and plays around 26 experiences per month.
- Horror was the seventh-most-searched query of 2026, up 24% year over year.
- 476M avatar appearance updates per day.
- Roblox identifies a range of successful genres; action, shooter and RPG playtime grew quickly.
- New experiences can break out rapidly, but the cited breakout is not a forecast for Ruined Season.

Ruined Season implications:
- Make the premise legible immediately: one real player controls the danger; everyone else must cooperate to survive.
- Show the two-map distinction in discovery media and onboarding: disaster controller vs. directly controlled Warden.
- Treat the first session as a fast promise-delivery problem: explain roles, threat, objective and social loop before asking players to learn deep crafting or progression.
- Make friend-group formation and re-entry a first-class design concern because players explore many experiences.
- Build recognizable visual/character identity; cosmetic expression is relevant, but keep paid items non-competitive.

### 2.2 Security and client/server boundary

Roblox Creator Hub states that client-triggered requests can be manipulated, including RemoteEvents, RemoteFunctions and ProximityPrompt interactions. Server-side validation must check permission/context, types, structure, distance, timing, rate and ownership. The server is the source of truth for simulation state, progression and critical decisions.

Ruined Season implications:
- Every new ShelterService and CraftingService API accepts player intent, never authoritative costs, positions, item counts or result claims.
- Server-owned definitions govern recipes, buildables, resources, damage and rewards.
- Any request affecting inventory or another player needs contextual permission validation and bounded payloads.
- Threat ability and environmental effects remain server-authoritative; client-side presentation can predict visuals only.
- Idempotency keys and revision checks are required for retries and concurrency, not merely anti-cheat decoration.

### 2.3 Persistent player data

Roblox's player-data guidance describes in-memory session profiles, initial reads, periodic/final writes, session locking, retry handling and atomic purchase handling. It explicitly cautions that its reference code has not been proven over a long period in a popular game and should not be used unchanged without extensive testing.

Ruined Season implications:
- PlayerDataService is the sole persistent profile owner.
- Profile session locking and stale-session fencing are mandatory design requirements.
- Avoid per-action DataStore writes; critical purchases/rewards require explicit durable commits.
- Do not save a default profile after a failed load in a way that can overwrite a real profile.
- Use a single profile transaction for related fields where possible; DataStore does not provide a transaction across multiple keys.
- UpdateAsync callbacks must be deterministic and free of side effects because retry/replay behavior must be expected.
- Separate permanent player profiles from match-local inventory, structures and objective state.

### 2.4 Durable vs ephemeral storage

Roblox describes DataStoreService as persistent across sessions and places in an experience. MemoryStoreService is high-throughput, low-latency and ephemeral, with TTL/expiration; it is suitable for matchmaking queues, temporary coordination and frequently changing state.

Ruined Season implications:
- DataStoreService: player profiles, purchase/reward ledgers and durable match/transfer records.
- MemoryStoreService: matchmaking queues, short-lived reservations, transient cross-server coordination and cache.
- MessagingService: best-effort notification only, never proof that a transfer or reward is complete.
- Expiration of a MemoryStore key must never erase the only evidence needed to recover a match, purchase or partial transfer.
- Durable record retention must be explicitly approved; do not invent TTLs for unresolved transfer or purchase records.

### 2.5 Reserved-server transfers

Roblox recommends generating a GUID with HttpService:GenerateGUID(false), setting TeleportOptions.ReservedServerId and calling TeleportService:TeleportAsync(). The first teleport using a new ReservedServerId creates the reserved server; reusing it routes later players to that server. TeleportAsync is server-side. Roblox documents that teleport requests can fail and should be handled with protected calls and appropriate retry/recovery.

Ruined Season implications:
- Keep MatchBackend 1.1's ReservedServerId approach.
- Keep all routing and authorization records server-side.
- Treat TeleportData as correlation metadata, never as proof of authorization.
- Reuse the same durable TransferId and request identity for reconciliation.
- Keep Partial as a first-class transfer outcome; do not equate API return with all-player arrival.
- Destination admission remains tied to server identity and durable roster records.

### 2.6 Monetization and receipts

Roblox's Developer Products guidance requires ProcessReceipt for receipt processing and warns not to treat PromptProductPurchaseFinished as successful purchase confirmation. Receipt data includes PurchaseId, PlayerId and ProductId; the developer is responsible for maintaining user-specific purchase history. Passes are one-time privileges and have evolving ownership/trial semantics; Roblox's current pass guidance warns against permanently saving benefits that should end with a free trial.

Ruined Season implications:
- Keep exactly one ReceiptHandler owner.
- Store PurchaseId and grant state with the profile mutation in one logical idempotent transaction.
- Acknowledge a receipt only after durable grant confirmation.
- Keep purchased currency distinct from earned currency.
- Do not make a game-pass trial permanently write a cosmetic, currency grant or entitlement into the profile.
- V1 catalog remains a human product decision; no Robux prices or product IDs are inferred here.
- Cosmetic-first monetization remains the proposed direction; no paid competitive advantage.

### 2.7 Analytics and economy measurement

Roblox Analytics describes retention cohorts as D1/D7/D30 returns by first-play cohort. Economy events can measure sources, sinks and average wallet balance; these events are server-only and available in published games, not Studio.

Ruined Season implications:
- Design event taxonomy now, implement instrumentation only when implementation is authorized.
- Track session start, first role comprehension, first objective, first resource collection, first craft, first shelter interaction, match completion, friend co-play and return.
- Track currency sources/sinks and wallet balances with server-owned events.
- Keep acquisition source, retention cohort, engagement, conversion and revenue metrics distinct.
- Do not claim a retention KPI exists before real published cohort data is available.

### 2.8 Streaming and mobile performance

Roblox instance streaming can improve join time, memory efficiency, frame rate and replication load by dynamically loading/unloading Workspace content. Streaming applies to Workspace descendants; it does not apply to ReplicatedStorage or ReplicatedFirst.

Ruined Season implications:
- MapLoader manifests should classify critical gameplay markers, required geometry, distant set dressing, audio emitters and optional detail.
- Never put huge world geometry into ReplicatedStorage under the assumption it will stream.
- Critical objective and interaction logic must tolerate client-side instances streaming out and back in; server-owned identifiers, not client-held Instance references, should identify gameplay entities.
- Plan mobile visual tiers for fog, particles, lighting, post effects and shelter detail.
- Keep objective readability and threat telegraphs intact at low visual quality.

## 3. Design implications for Ruined Season

### 3.1 First-session promise

A new player should understand within the first moments:
- The match has one player-controlled threat.
- The other players cooperate as survivors.
- The selected map changes the threat fantasy and survival problem.
- The team must gather, prepare, complete objectives and escape.
- The threat has readable, counterable abilities.

Avoid front-loading the full inventory/crafting/shelter rulebook. Introduce systems contextually through preparation and early match decisions.

### 3.2 Two-map identity

The shared foundation is an architectural strength only if each map has a distinct play grammar:
- Forgotten Valley: large-scale environmental pressure, disaster phases, infrastructure restoration, shelter engineering and evacuation.
- Hollow Forest: direct pursuit, sensory information, stealth/noise trade-offs, traps, route planning and escape.

Shared services should expose generic contracts; map manifests provide the distinct content and balance. Avoid a generic map template with only a different skybox.

### 3.3 Social continuity

Private party continuity and safe return-to-hub are retention features, not just teleport plumbing. The unresolved partial-return policy directly affects whether friend groups stay together after a match. This is an owner decision and remains open.

### 3.4 Cosmetic economy

Prioritize identity that reinforces the horror world: survivor outfit layers, masks, backpacks, lobby emotes, shelter decorations, victory/escape poses, profile frames and threat presentation variants. Cosmetics must preserve silhouette, readability and equal gameplay function. Avoid paid power, paid escape advantages, stronger shelters or exclusive survival resources.

### 3.5 Content operations

The existing research vault's Top 50 audit should prioritize:
- Official update histories with dates.
- Store catalog and exact current prices.
- Creator sample URLs and publication dates.
- Public activity series with metric definitions.
- Creator concentration and repeat sampling.
- Evidence confidence and unavailable fields.

Public activity metrics remain proxies, not retention. Do not infer competitor private conversion or cohort performance.

## 4. Architecture work authored from this research

New proposed contracts:
- ShelterService — match-local structure placement, damage, repair and protection.
- CraftingService — versioned recipes and idempotent atomic inventory transactions.
- PlayerDataService — single profile owner, session locks, profile revisions, migration and durable mutations.
- MatchResults and ReturnToHub — immutable results, reward ordering, per-player partial return and recovery.

These are proposed designs, not implementation or production approval.

## 5. New future ideas register

- First-session role reveal with a short, skippable visual demonstration for both threat archetypes.
- Two-map onboarding cards with one clear threat counterplay example per map.
- Streaming-aware map manifest fields for critical geometry, objective markers and optional set dressing.
- A first-match social objective that encourages teamwork without requiring voice chat.
- Post-match “team story” recap generated from sanitized match events.
- Cosmetic identity sets tied to each map's visual language without stat bonuses.
- A low-effects accessibility profile that preserves gameplay-critical telegraphs.
- Creator clip moments built from opt-in, spectator-safe summaries rather than hidden live information.
- Profile and receipt recovery support view with strict access controls.
- Economy source/sink simulation before currency amounts, pricing or reward curves are approved.

## 6. Official source register

1. Roblox, The 2026 Roblox Replay (published 2026-12-15): https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
2. Roblox Creator Hub, Securing the client-server boundary: https://create.roblox.com/docs/scripting/security/client-server-boundary
3. Roblox Creator Hub, Security and cheat mitigation tactics: https://create.roblox.com/docs/scripting/security/security-tactics
4. Roblox Creator Hub, Implement player data and purchasing systems: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
5. Roblox Creator Hub, Data stores: https://create.roblox.com/docs/cloud-services/data-stores
6. Roblox Creator Hub, Memory stores: https://create.roblox.com/docs/cloud-services/memory-stores
7. Roblox Creator Hub, Data store error codes and limits: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
8. Roblox Creator Hub, Teleport between places: https://create.roblox.com/docs/projects/teleport
9. Roblox Creator Hub, Teleport to private servers: https://create.roblox.com/docs/projects/teleport-private-servers
10. Roblox Creator Hub, Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
11. Roblox Creator Hub, Passes: https://create.roblox.com/docs/production/monetization/passes
12. Roblox Creator Hub, Analytics: https://create.roblox.com/docs/production/analytics
13. Roblox Creator Hub, Retention: https://create.roblox.com/docs/production/analytics/retention
14. Roblox Creator Hub, Economy events: https://create.roblox.com/docs/production/analytics/economy-events
15. Roblox Creator Hub, Instance streaming: https://create.roblox.com/docs/workspace/streaming

## 7. Research limitations

- Platform-level trends do not predict Ruined Season performance.
- No private competitor retention, conversion, ARPPU or revenue data was accessed.
- No product price or monetization catalog was approved.
- No Roblox experience telemetry exists in this repository.
- No code was tested, run or deployed.
- This research is a dated design input and must be refreshed before final product, pricing or launch decisions.

Ruined Season — Research should sharpen the experience, not replace evidence with assumptions.


---

## 8. Competitor and adjacent-experience spot audit — 2026-12-26

**Evidence rule:** Public Roblox listing activity is a timestamped snapshot, not unique players, revenue or retention. Badge completion counts and public activity are proxies only. Do not interpret a listing's current active-player count as a stable ranking.

### 8.1 99 Nights in the Forest — co-op survival and camp identity

Public listing snapshot observed on 2026-12-26:
- The public listing describes the promise in one sentence: build a camp with friends while something watches.
- Listing showed 31.1B+ visits, about 10.7M favorites and approximately 245K active players in one captured result; other same-day captures differed, demonstrating snapshot volatility.
- Server size shown: 25. Public badges include survive 10/20/30 days.
- Roblox Creator Spotlight describes a small team, a fast development cycle, a recognizable creature mascot and a recurring 45-minute Update Party sandbox before weekly updates. Its Halloween update was split into three parts and added items, classes, cosmetics/potions and event currency.

Ruined Season implications:
- A memorable threat silhouette and instantly understandable survival promise help discovery.
- Camp/shelter can become the social anchor, not merely a defensive mechanic.
- Recurring events can combine atmosphere, new items and temporary goals; do not rely only on numeric reward inflation.
- An update-party concept is a future community/creator idea, not a V1 requirement.
- Ruined Season must differentiate through the player-controlled opposing threat and two-map identity, not copy the camp/night formula.

### 8.2 DOORS — episodic horror, learnable failure and co-op return hooks

Public listing snapshot observed on 2026-12-26:
- Public listing showed 8.1B+ visits and a 2026-11-27 updated date; active-player counts varied across captures.
- The listing explicitly recommends learning from deaths, advertises a group-based free revive and a UGC-linked reward offer.
- Public badges include Buddy System (run with a friend) and Welcome Back (join again the next day). These are visible product hooks and badge proxies, not measured retention cohorts.
- A secondary 2026 update log reports the October Access Granted update added/expanded The Stairwell, a pre-run shop in subfloors, items, entity improvements, modifiers and shop rotation. Treat the community wiki as a secondary source and verify future dates against official announcements.

Ruined Season implications:
- Death/failure should teach a recognizable threat rule and preserve a clear path to try again.
- Social co-play should have visible milestones and rewards without requiring voice chat.
- A pre-match preparation/shop surface can make the Waiting Room useful, but avoid slowing match formation.
- Content can be modularized into sub-areas/variants and new item sets; map manifests should support versioned modules.
- Paid revives or UGC-linked rewards should not be copied automatically; Ruined Season's fair competitive boundary remains cosmetic-first.

### 8.3 Forsaken — closest 1-vs-all role-loop benchmark

Public listing snapshot observed on 2026-12-26:
- The public description explicitly frames Survivors as protecting teammates, completing objectives and surviving until a timer reaches zero; Killers aim to eliminate the survivors.
- Listing showed a 9-player server, 6.0B+ visits, approximately 76K active players in one captured result and an update date of 2026-12-25. These are volatile public listing fields.
- It is explicitly labeled beta in the listing description.

Ruined Season implications:
- This is a direct benchmark for asymmetric role clarity, match pacing, survivor teamwork, killer counterplay and player-facing outcome communication.
- Ruined Season's differentiator must be made obvious: one threat player changes form by map (environmental disaster vs. physical Warden), with resource/shelter construction and map-specific escape systems.
- The match design should avoid making survivors passive timer-holders; objectives must create meaningful choices and map movement.
- Compare server size and match duration only after gathering a dated sample across multiple days; one public listing snapshot is not enough to infer the optimal configuration.

### 8.4 Dandy's World — launch-event and creator packaging signal

Official BlushCrunch Studio YouTube search results showed:
- Official 1.0 Devlog announcing a November 20, 2026 release event, published November 19, with approximately 2.68M views and 149K likes in the captured result.
- Official 1.0 cinematic trailer published November 11, with approximately 3.77M views and 150K likes in the captured result.

Ruined Season implications:
- A major version release can be packaged as a sequence: devlog, cinematic promise, release event and post-launch content proof.
- Ruined Season should maintain a creator-ready reveal calendar once a real launch date exists; do not announce a date before the project is ready.
- Distinctive characters, threat silhouettes and a recognizable visual vocabulary matter for trailer comprehension.

### 8.5 Cross-title lessons and risks

1. **Immediate promise:** The listing and first-session message should communicate the unique fantasy in seconds.
2. **Social anchor:** The Waiting Room and shelters can strengthen group identity; private party continuity remains a P0 owner decision.
3. **Learnable failure:** Threat tells and objective feedback should make losses understandable and encourage a fair rematch.
4. **Modular content:** Versioned sub-areas, map events and catalog rotations support repeatable updates, but every addition adds operational and localization cost.
5. **Creator packaging:** Show authentic emergent moments, not just cinematic footage; creator-ready clips must never expose hidden player information.
6. **Fair monetization:** Competitor purchase mechanics are observations, not a reason to adopt paid revives or gameplay advantages. Ruined Season keeps cosmetic-first monetization as the proposed direction.

## 9. Competitor source register

- 99 Nights in the Forest Roblox listing: https://www.roblox.com/games/79546208627805/99-Nights-in-the-Forest
- Roblox Creator Spotlight — The Story Behind 99 Nights in the Forest: https://devforum.roblox.com/t/creator-spotlight-the-story-behind-99-nights-in-the-forest/4036940
- DOORS Roblox listing: https://www.roblox.com/games/6516141723/DOORS
- DOORS 2026 update log (secondary community source): https://doorswiki.com/wiki/update-logs/2026/
- Forsaken Roblox listing: https://www.roblox.com/games/18687417158/Forsaken
- Dandy's World official 1.0 Devlog: https://www.youtube.com/watch?v=61zPppIwcQo
- Dandy's World official 1.0 cinematic trailer: https://www.youtube.com/watch?v=MDhGjithpig

**Audit limitation:** This is a spot audit, not the full 50-title catalog/shop/update/creator sample. Current in-game shop contents and exact prices were not captured. Repeat snapshots and exact source records remain required before pricing or cadence decisions.


## 10. Product proposal layer

The curated [[Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] promotes eight visual-forward and four audio-forward candidates into a reviewable proposal layer. These are not approved live products; ProductIds/PassIds, prices, grant payloads and release dates remain unassigned. The proposal preserves the EconomyService contract's cosmetic-only boundary, with no paid combat power, required-objective access or paid random rewards.

The catalog's analytics plan separates product funnel metrics from D1/D7/D30 retention and explicitly warns against interpreting purchaser/non-purchaser differences as causal retention lift.


---

## Ruined Season V1 scope supersession — 2026-12-27

This research was prepared against the initial two-map positioning. Owner decision OD-063 now approves five V1 map/threat combinations across two distinct survival pillars. OD-064 requires every map to support one Survivor plus one human-controlled controller as the minimum match start.

Update current product-facing interpretation:
- Discovery/onboarding must explain both pillars, not merely two map tiles.
- Monster survival contains the Warden, Bellman and Breaker; disaster survival contains the Tempest and Wildfire.
- A 1v1 start is a required supported configuration, not proof that the current 8–12-player lobby code has been migrated.
- OD-060 approves scale-up beyond the 1+1 floor; the exact maximum roster, Survivor/controller ratio, additional human-controller policy and scaling curve remain TBD.
- The current five-map authority is [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]; the historic two-map descriptions remain initial design references only.
