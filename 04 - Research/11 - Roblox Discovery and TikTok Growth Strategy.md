# AFTERLIFE — Roblox Discovery and TikTok Growth Strategy

Research date: 2026-12-26
Evidence policy: GitHub only; prioritize official platform-owned GitHub sources.
Status: Research/design recommendations, not owner-approved marketing commitments.
No testing, paid campaign, creator outreach, or account posting was performed.

## Executive decision

Treat Roblox discovery and TikTok as two connected but distinct funnels:

1. Roblox is the product and the authoritative source for play, retention, co-play, and monetization.
2. TikTok is an off-platform awareness and creative-distribution channel that can send interested viewers to the Roblox experience.
3. TikTok-originated users should be attributed separately from organic Roblox Home recommendation users.
4. Never claim TikTok traffic automatically improves Roblox Recommended for You ranking. Roblox documentation says external/social traffic can help retrieval consideration, while the ranking stage measures behavior from users organically acquired through Recommended for You.

Do not integrate TikTok's mobile SDK into Roblox Lua. The official TikTok Business App Events SDK repository describes mobile-app event reporting for Android/iOS app campaigns; TikTok OpenSDK is an iOS native login/share framework. Neither is a Roblox server/client SDK.

## Roblox discovery: current documented model

Official source: Roblox/creator-docs, `content/en-us/discovery.md`.

Roblox describes Recommended for You as a two-stage process:
- Retrieval selects candidate experiences using broad signals including engagement, retention, and monetization. Signals from ads, curation, search, charts, friends, teleport, notifications, and social sharing may accelerate consideration.
- Ranking personalizes the selected candidates using behavior from users who organically joined from Recommended for You.

The documented key signals include:
- Play-through rate.
- First-play bounce rate (negative signal, with short-session windows).
- Play days per user, segmented across Day 1, Days 2–7, and Days 8–28.
- Playtime per user, with a stated daily cap in the documentation.
- Intentional co-play days.
- Qualified play sessions.
- Spend days per user.
- Robux spent per user.

Roblox does not publish exact weights, thresholds, or a formula. Do not optimize toward invented algorithm percentages or guaranteed ranking tactics.

### Product implications for AFTERLIFE

- The first session must explain the fantasy quickly: one player controls the danger; the rest cooperate to survive.
- The first match should minimize confusion before the asymmetric loop becomes exciting.
- Players should reach meaningful agency quickly: join friends, understand their role, find a useful task, and see progress.
- Match completion should lead naturally into social rematch/private-group continuity, not a dead-end results screen.
- Return reasons should come from new map events, role rotation, cosmetics, home progression, and social play—not manipulative timers.
- Build original thumbnails, icons, names, and clips that accurately represent real gameplay. Avoid misleading keywords, giveaways as the main hook, and repetitive near-duplicate creatives.
- Improve the product before scaling acquisition. The official analytics guide recommends prioritizing retention, session time, and monetization before driving more acquisition.

### Required analytics taxonomy

Instrument server-authored events with stable names and bounded dimensions. Suggested event families:

**Acquisition and onboarding**
- ExperienceSessionStarted
- TutorialStepCompleted
- FirstLobbyJoined
- FirstMatchStarted
- FirstRoleAssigned
- FirstObjectiveContributed
- FirstMatchCompleted
- FirstFriendJoined
- FirstPrivateGroupCreated

**Match and social loop**
- MatchStarted
- MatchCompleted
- MatchAbandoned
- RoleAssigned
- MapSelected
- ObjectiveCompleted
- EscapeCompleted
- ThreatVictory
- SurvivorVictory
- PrivateGroupRematchStarted
- PartyMemberReturned

**Economy**
- CurrencyEarned
- CurrencySpent
- CosmeticUnlocked
- CosmeticEquipped
- PurchasePrompted
- PurchaseGranted
- PurchaseDeferred
- GamePassEntitlementResolved
- HomeDecorationPlaced

**Reliability**
- LobbyStartFailed
- TransferPending
- TransferPartialArrival
- ProfileLoadFailed
- ProfileLeaseLost
- RewardSettlementPending
- ReceiptGrantPending
- MatchInitializationRejected

Do not place raw user-generated text, access codes, purchase tokens, or sensitive personal data in analytics dimensions. Analytics events are measurement; PlayerDataService and receipt ledgers remain the financial source of truth.

### Cohort segmentation

Keep acquisition sources distinct:
- Roblox Home Recommended for You.
- Roblox search.
- Roblox friends/invites.
- Roblox sponsored placements.
- TikTok organic.
- TikTok paid.
- Other external social links.

Use Roblox Creator Analytics for official Roblox cohorts and TikTok's own campaign/creator analytics for TikTok performance. Do not merge them into one denominator or infer causal lift from a single view/visit spike.

## TikTok channel design

### What the official GitHub SDK repositories actually cover

**TikTok OpenSDK for iOS** (`tiktok/tiktok-opensdk-ios`) describes native iOS Login Kit and Share Kit. It requires an approved Developer Portal app, configured products, client key, and native iOS integration. This is not a Roblox integration and is not needed for a normal TikTok content strategy.

**TikTok Business App Events SDK** (`tiktok/tiktok-business-ios-sdk`) describes transmitting mobile app events such as installs and purchases from Android/iOS apps to TikTok Events Manager. It is intended for app promotion and app event optimization. It is not a Roblox Lua SDK, and should not be embedded in the Roblox game.

**TikTok Content Posting API:** the official SDK repositories link to TikTok developer documentation, but this research pass did not establish an official TikTok-owned GitHub OpenAPI specification for automated posting. Do not build a posting integration from third-party mirrors or unofficial SDKs. Manual creator publishing is the lower-risk V1 approach. Revisit automation only against current official TikTok developer portal requirements, app review, scopes, creator authorization, privacy, and content controls.

### Recommended content pillars

1. **Asymmetric reveal:** show the contrast between the Disaster Controller, Warden, and survivor team.
2. **Close-call survival:** a short, comprehensible near-escape or rescue moment.
3. **Threat POV:** a player-controlled Warden or disaster changing the match.
4. **Teamwork payoff:** several survivors coordinate a repair, defense, or escape.
5. **Map atmosphere:** storm/flood visual identity for Forgotten Valley; forest/research-facility dread for Hollow Forest.
6. **Development transparency:** short clips of actual authored progress, clearly labeled as work-in-progress when not representative of finished gameplay.
7. **Community prompts:** ask viewers which map, role, or cosmetic they want to see next without promising rewards for engagement.

### Creative format

Use native vertical video framing (9:16) and ensure the central action, captions, and UI are readable on a phone. A useful first creative template:

- Opening: one clear visual or question that communicates the threat in the first second.
- Middle: show one complete micro-story (setup → danger → decision).
- Ending: reveal outcome or unresolved cliffhanger, then a truthful call to action to find the experience on Roblox.
- Captions: short, high-contrast, readable without sound.
- Audio: use original or properly licensed sounds; do not assume a trending sound is cleared for commercial use.
- Branding: use consistent AFTERLIFE typography, palette, and map/role naming.
- Accuracy: never show features, maps, monsters, abilities, rewards, or graphics that do not exist in the available build.

Suggested clip lengths are creative hypotheses, not platform ranking facts. Build a library of short, medium, and longer edits rather than treating one duration as guaranteed to perform.

### Content series concepts

- "One player controls the storm."
- "Would your squad survive the Hollow Forest?"
- "Warden vs. seven survivors."
- "The last evacuation route."
- "A shelter is only safe until the disaster changes."
- "Which role would you choose?"
- "The map changes every match" — only after that system exists.
- "From concept art to in-game map" — only with genuine progress footage.

### Publishing workflow

1. Capture only from approved builds and approved assets.
2. Remove private server IDs, player identifiers, private chat, moderation data, and unpublished secrets from footage.
3. Obtain consent for identifiable player voices, usernames, and featured creator content.
4. Review audio, music, effects, thumbnails, and captions for commercial usage rights.
5. Keep a content ledger: asset source, build/version, capture date, creator consent, audio rights, caption, destination URL, and publishing status.
6. Publish manually for V1; keep credentials and account access outside Roblox source and the Obsidian vault.
7. Track views, watch time, completion, profile visits, link clicks, Roblox visits, first matches, and returning users as separate funnel stages.
8. Repurpose strong concepts into new edits without uploading repetitive near-identical content.

### TikTok-to-Roblox attribution

- Use a distinct Roblox share link/campaign parameter where platform-supported and available.
- Record TikTok organic vs paid separately.
- Compare landing visits to actual first match starts, not only video views.
- Track first-session bounce and later return behavior in Roblox Creator Analytics.
- Treat TikTok views and likes as creative diagnostics, not proof of game-market fit.
- Do not reward players with Robux or in-game value for watching, liking, following, or commenting unless a current platform-policy review explicitly permits the exact mechanic. The default design is no engagement-for-reward scheme.

## V1 growth sequence

**Before public launch**
- Finish the actual game and accurately representative creative assets.
- Define analytics taxonomy and event ownership.
- Prepare official Roblox icon, thumbnails, description, genre, and age/content disclosures.
- Create a bank of real gameplay clips and map/role explainers.
- Prepare a consistent support/community contact path.

**Launch window**
- Publish a small set of distinct clips that explain the core hook.
- Use creator/community outreach only with clear disclosure and no false claims.
- Separate organic TikTok posts from paid promotions.
- Avoid scaling spend until the first-session and return loop are coherent.

**After launch**
- Review acquisition source, first-session bounce, D1/D7/D30 retention, session time, co-play, payer conversion, and revenue.
- Prioritize product changes based on where cohorts drop.
- Release focused updates with original creative assets.
- Maintain a realistic content cadence the team can sustain; consistency and truthful representation beat a large volume of low-quality posts.

## Deferred ideas

- Creator code / affiliate program with transparent attribution and fraud controls.
- Community challenge clips based on actual match events.
- Official TikTok Creator Marketplace outreach if eligible and budgeted.
- Automated Content Posting API workflow only after official API scope/review and account-consent requirements are verified.
- UGC creator collaboration for map ambience, cosmetics, and promotional assets.
- Cross-platform creator dashboard outside Roblox, never embedded in the Roblox client.

## Explicit non-goals

- No TikTok SDK inside Roblox Lua.
- No scraping TikTok, unofficial endpoints, bot engagement, fake views, follow-for-follow, or automated comments.
- No promises that TikTok views guarantee Roblox discovery.
- No misleading gameplay footage or fake user testimonials.
- No uploading identifiable player footage without appropriate consent.
- No storing TikTok OAuth credentials in Roblox DataStores, ReplicatedStorage, or public GitHub.

## Primary GitHub sources

- Roblox official Creator Docs — Discovery: https://github.com/Roblox/creator-docs/blob/main/content/en-us/discovery.md
- Roblox official Creator Docs — Analytics: https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/index.md
- Roblox official Creator Docs — Monetization: https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/index.md
- TikTok official OpenSDK for iOS: https://github.com/tiktok/tiktok-opensdk-ios
- TikTok official Business App Events SDK: https://github.com/tiktok/tiktok-business-ios-sdk

## Research limitations

This document is based on GitHub-accessible official repositories and their checked-in documentation. It does not claim access to the user's TikTok account, Creator Analytics, Ads Manager, or Roblox Creator Dashboard. TikTok posting eligibility, current API scopes, creator marketplace access, music licensing, age policies, and advertising rules must be rechecked against the official portal before any actual campaign or integration.


## Fresh GitHub-only research update — 2026-12-26

### Roblox Home recommendation creative gate

The current official Creator Docs Discovery page explicitly says a custom thumbnail is required for Home recommendation impressions. It also warns against misleading metadata, irrelevant keywords, giveaway-led metadata, and non-unique/repetitive creative.

Add these release dependencies:
- Original game icon and custom thumbnail that accurately depict the shipped experience.
- Distinct thumbnails for the two map fantasies without implying unavailable gameplay.
- Metadata and screenshots reviewed against actual V1 features.
- Creative asset/version log so each major update has traceable art and message changes.
- Separate reporting for Home recommendation cohorts and external share-link cohorts.

The recommendation documentation emphasizes play-through, first-play bounce, play days, playtime, intentional co-play, qualified sessions, spend days, and Robux spent. It does not publish signal weights. Do not set numerical ranking targets without actual Creator Analytics baselines.

### Roblox Analytics acquisition measurement

The official analytics documentation identifies share-link visits as an acquisition metric and recommends improving retention, engagement, and monetization before scaling acquisition. It also highlights D1/D7/D30 retention, average session time, payer conversion, ARPPU, and revenue.

AFTERLIFE measurement design:
- One official Roblox share link per channel/campaign/creator cohort where available.
- Record link visits separately from actual Roblox joins and first matches.
- Measure first-match completion and return behavior by cohort when platform analytics permit.
- Do not infer conversion from TikTok views alone.
- Do not use Roblox analytics benchmarks as recommendation algorithm signals; Roblox says benchmarks are comparison tools, not direct ranking inputs.

### TikTok official SDK scope clarification

Verified official TikTok GitHub repositories:
- `tiktok/tiktok-opensdk-ios`: native iOS Login Kit and Share Kit.
- `tiktok/tiktok-opensdk-android`: native Android login and share capabilities.
- `tiktok/tiktok-business-ios-sdk` and `tiktok/tiktok-business-android-sdk`: App Events SDK for mobile app event reporting and app-campaign measurement/optimization.

These are native mobile-app SDKs, not Roblox Luau integrations. App Events SDK documentation also explicitly says not to share sensitive data. Do not send Roblox player identifiers, chat, private match details, or personal data to TikTok.

This GitHub-only research did not locate an official TikTok-owned GitHub Content Posting API specification. Keep V1 posting manual and human-reviewed. Do not adopt third-party upload bots or unofficial API wrappers.

### New content production rules

- Only publish footage from a real, approved build; label genuine work-in-progress honestly.
- Obtain consent for identifiable player footage and creator collaborations.
- Never show private chat, account identifiers, private server codes, moderation reports, or unreleased secrets.
- Use a short hook, readable role/map context, one clear gameplay event, and a truthful close.
- Avoid fake giveaways, Robux promises, misleading countdowns, or exaggerated feature claims.
- Reuse source footage across TikTok and Roblox social channels only where platform rights and creator permissions allow.

Official GitHub sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/discovery.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/index.md
- https://github.com/tiktok/tiktok-opensdk-ios
- https://github.com/tiktok/tiktok-opensdk-android
- https://github.com/tiktok/tiktok-business-ios-sdk
- https://github.com/tiktok/tiktok-business-android-sdk
