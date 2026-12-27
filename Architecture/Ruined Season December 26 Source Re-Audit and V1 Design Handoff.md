# Ruined Season — December 26 Source Re-Audit and V1 Design Handoff

**Date:** 2026-12-26  
**Lifecycle:** Historical checkpoint; its recorded heads are not current. Use [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] and [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] for current baselines and architecture authority.  
**Repositories:** `enginejank-arch/obsidian-afterlife` and `enginejank-arch/Afterlife`  
**Mode:** GitHub-backed Obsidian vault and static source review.  
**Boundary:** No tests, implementation, Studio/runtime execution, publishing, deployment or human playtesting.

## Repository connection and current checkpoint

Both private repositories were found through the connected GitHub account and reviewed on `main`. Current commit search results identify vault head `a87759af97a0ab6592699fb93d85d727e3e7662a` and source head `abb4c5bb1eace41db351982e9718880fbad0b980`. Repository-scoped searches returned no open PRs or issues.

Historical checkpoint context: this review was GitHub-backed rather than direct access to the local Obsidian process. At that earlier point, GitHub commits were the repository evidence inspected for this audit. This paragraph predates the owner's vault-authority clarification and is superseded by the current owner-authority correction below.

## Current source truth

The canonical Ruined Season source snapshot inside the Obsidian vault contains a meaningful server-side foundation, but it is not an operational V1. The MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not compose the complete gameplay runtime: MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService, RewardService, immutable result handling and return orchestration are not started there.

The monetization catalog remains intentionally empty; production PlaceIds remain zero sentinels. Actual map assets, client UI/input/camera/audio/animation, trusted objective adapters and multiple gameplay/economy services remain missing or design-only.

## New P0 persistence finding reaffirmed

Static inspection of `PlayerDataService.lua` confirms that SessionLock stores JobId + ExpiresAt, not a unique per-acquisition token. Owned-session writes and renewal compare JobId; release clears a lock when JobId matches. A local generation counter fences heartbeat tasks but is not a durable token compared in each DataStore transform.

This creates an inferred same-server stale-session collision risk. It has not been reproduced. The required design remains:
- unique opaque LeaseToken for every acquisition;
- compare exact local Player identity, local token, durable JobId/token and current expiry inside each UpdateAsync transform;
- token-aware renewal and release;
- per-user serialized queue spanning every mutation, retry and in-memory cache publication;
- explicit Pending/Conflict/SessionLost/QueueFull/Unavailable outcomes;
- replay-horizon proof before pruning profile-side idempotency tombstones;
- one bounded shutdown coordinator with safe lease release.

## Lifecycle and reward architecture

PlayerProfileSessionService releases a profile on PlayerRemoving, while match resolution can still owe that player a reward. The existing profile reward mutation requires a live loaded session. Research/51's durable participant reward outbox remains the preferred design proposal: persist an immutable grant obligation independently, then apply it through a later valid profile owner under the lease fence and an idempotency fingerprint.

MatchPlace must construct all dependencies and connect consumers before MatchArrivalService starts. The current profile-session listener-before-arrival order is sound for PlayerAdmitted, but the full runtime/reward/result/return graph is not present in the bootstrap. Pre-start roster departure also needs an explicit owner-approved policy.

## Fresh official research

- Roblox Creator Hub documents per-key DataStore request ordering, exponential backoff with jitter, unknown write outcomes, and non-yielding UpdateAsync transforms: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- The player-data purchasing guide describes session locking and ordered DataStore wrappers: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- ProcessReceipt is the developer-product receipt authority: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Roblox's December 2026 Replay reports horror as the seventh-most-searched Roblox query, up 24% YoY, and 99 Nights in the Forest among the top five games by playtime. These are platform aggregates, not Ruined Season forecasts: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Roblox's 2026 Innovation Awards recognized DOORS for audio and 99 Nights in the Forest for survival: https://about.roblox.com/newsroom/2026/09/2026-roblox-innovation-awards

## Ideas captured for later

- Persistence queue health and lease timeline diagnostics using hashed token identifiers.
- Durable reward archive with replay cutoff proof before tombstone compaction.
- MatchPlace readiness and roster-loss state machine.
- Voice-independent callouts, objective board and contribution recap.
- Shared stash audit/reservation and shelter placement clearance previews.
- Threat audio/visual accessibility controls and readable counterplay grammar.
- Cosmetic-first monetization and role identity expression.
- Creator onboarding clips that teach the core loop without revealing hidden information.

## Priority handoff

**P0:** lease fencing; per-user ordered persistence; outbox/tombstone retention; shutdown drain; departure/reward lifecycle; single match-record persistence owner; MatchPlace composition; immutable results and return recovery.

**P1:** atomic InventoryService; Resource/Crafting/Shelter transaction alignment; trusted objective adapter; both map manifests/objective graphs; ThreatService abilities and counterplay; client UI/input/audio/animation/accessibility designs; approved monetization and operations.

**P2:** complete title-level Top 50 catalog/update/creator evidence gap-fill; expand cross-platform community sampling; maintain dated platform research.

## Status

This is design/research only. No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. Ruined Season is not yet a complete, operational or monetized V1. All new ideas remain proposals, not approved requirements.


## Owner authority correction — current, 26 December 2026

This is a historical checkpoint. Its statement that GitHub was the reviewed source of truth described the repository inspection performed at that earlier point; it is not the current authority rule.

The owner has clarified that the **Obsidian vault is the single source of truth**, including canonical executable code. The current Project 001 source of truth is [[Games/Project 001 - Ruined Season/Source Code/README]] and [[Games/Project 001 - Ruined Season/Source Code/VAULT SOURCE AUTHORITY]]. The `enginejank-arch/Afterlife` repository is the historical import source only. The `enginejank-arch/obsidian-afterlife` repository is the designated vault synchronization/version-control channel, not a competing authority.

Use [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] for the owner-approved authority transition and current source provenance. Keep this handoff's code review findings as dated historical evidence; re-check the current vault source before implementation claims.
