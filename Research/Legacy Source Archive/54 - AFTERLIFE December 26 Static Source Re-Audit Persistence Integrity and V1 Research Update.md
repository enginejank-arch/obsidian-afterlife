# 54 - AFTERLIFE December 26 Static Source Re-Audit, Persistence Integrity and V1 Research Update

**Review date:** 2026-12-26  
**Repositories:** `enginejank-arch/Afterlife` and `enginejank-arch/obsidian-afterlife`  
**Branches:** `main`  
**Mode:** GitHub-backed static source inspection, architecture and external research.  
**Execution boundary:** No tests, implementation, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Executive checkpoint

The source repository contains a committed server-side foundation, but it is not a functional V1. The MatchPlace composition root currently constructs only the transfer backend, profile service, arrival service, profile-session coordinator and monetization service. It starts profile listeners and monetization before starting arrival admission. It does not construct the gameplay dependency graph.

The latest source-level review also confirms that the profile lease remains JobId-scoped rather than acquisition-token-scoped. The prior Research/52 recommendation remains a P0 integrity requirement. The exact source is reviewed again here because it is a high-consequence persistence boundary.

No Lua source was changed in this research pass. This document is a source-derived design update, not evidence of a reproduced runtime failure.

## 2. Repository checkpoint

- Vault: `enginejank-arch/obsidian-afterlife`, private, default branch `main`.
- Game source: `enginejank-arch/Afterlife`, private, default branch `main`.
- Both repositories were found through the connected GitHub account.
- Both repositories returned zero open PRs and zero open issues in the current repository-scoped searches.
- Latest commit search results show the vault head at `a87759af97a0ab6592699fb93d85d727e3e7662a` and game source head at `abb4c5bb1eace41db351982e9718880fbad0b980`.
- The source tree contains server-side Lua/Luau and Rojo mappings; no client/shared implementation or map content has been established by this review.
- The current source README still describes PlaceIds as zero sentinels, an empty monetization catalog, missing map assets, and incomplete MatchPlace runtime integration.

The README and code are not proof of Studio execution or production readiness. A committed module is not an integrated or operational feature.

## 3. Exact static source findings

### 3.1 Profile lease is not acquisition-fenced

Inspected file: `src/server/Services/PlayerDataService.lua`.

The durable `SessionLock` contains `JobId` and `ExpiresAt`; normalization does not preserve an acquisition token. `LoadProfile` writes the current JobId and an expiry computed before the yielding `UpdateAsync`. A successful acquisition is accepted by checking that the returned lock has the same JobId.

`_updateOwnedSession` captures `now` before entering `UpdateAsync`, then checks JobId and that captured expiry inside the transform. It does not compare a unique token for the exact local acquisition. `ReleaseProfile` clears any lock whose JobId matches this server. `RenewSession` also identifies ownership by JobId alone and does not first verify the exact local Player instance and acquisition token.

The local `_sessionGenerations` counter stops a prior heartbeat loop, but it is not persisted as a durable lease fence and is not compared inside every DataStore transform. A post-write Player identity check cannot undo a mutation that has already committed.

**Design risk:** a delayed operation or release associated with an old Player instance may collide with a later same-server acquisition for the same UserId because both acquisitions share the same JobId. This is an inferred race, not a reproduced incident.

**Required design:** each successful acquisition receives a fresh opaque LeaseToken/generation. Persist it with JobId and ExpiresAt. Every profile mutation, renewal and release must compare the exact Player identity, local token/generation, durable JobId, durable token and current expiry inside the non-yielding UpdateAsync transform. Read current time inside the transform rather than relying on a timestamp captured before a yielding request. Release must be token-aware and idempotent.

### 3.2 Per-user DataStore ordering remains incomplete

The source has retry loops and per-operation UpdateAsync transforms, but no single per-user queue serializes acquisition, renewal, reward/purchase mutation, retries, cache publication and release as one ordered stream.

**Design risk:** an older retry can complete after a newer request and overwrite a newer logical state. The official Creator Hub specifically warns that per-key retry order matters and that failed calls can have unknown outcomes.

**Required design:** one bounded queue per profile key. It must serialize the entire operation lifecycle, including transient retries and publication of the returned profile into the local cache. Use stable operation IDs, bounded exponential backoff with jitter, explicit Pending/Conflict/SessionLost/QueueFull/Unavailable statuses, and no re-entrant same-key queue waits. Do not retry invalid requests or definitive conflicts.

### 3.3 Profile departure and match resolution still conflict

Inspected files:
- `src/server/Services/PlayerProfileSessionService.lua`
- `src/match/MatchPlaceBootstrap.server.lua`

PlayerProfileSessionService subscribes to PlayerRemoving and calls ReleaseProfile. MatchRuntimeService/MatchService separately own match departure resolution in the proposed runtime lifecycle. RewardService's existing source path can resolve the full assignment table, while PlayerDataService's reward method requires the player to remain in the local loaded-session map and Players service.

The durable outbox design in Research/51 remains the preferred proposal: record immutable participant grant obligations independently of a live profile session, then apply each grant only through the next valid profile owner using the lease fence and a profile-side GrantId/payload-fingerprint tombstone. Do not let the MatchPlace server write a departed player's profile by UserId alone.

### 3.4 MatchPlace composition root is incomplete

Inspected file: `src/match/MatchPlaceBootstrap.server.lua`.

It constructs:
- MatchBackend;
- PlayerDataService;
- MatchArrivalService;
- PlayerProfileSessionService;
- MonetizationService.

It starts PlayerProfileSessionService before MatchArrivalService, so the PlayerAdmitted listener is connected before the arrival producer starts. It starts monetization and then starts arrival admission.

It does not construct/start:
- MatchRuntimeService;
- MatchService;
- RoleService;
- RoleHistoryStore;
- MapLoader;
- ObjectiveService;
- RewardService;
- immutable MatchResultsService;
- ReturnToHubCoordinator;
- RewardOutboxRepository/Dispatcher.

The composition gap is not fixed by the presence of individual modules or contracts. MatchService still needs its complete dependency graph, including an approved RewardPolicy and DisconnectPolicy. The service construction and listener-start order must be designed as one dependency graph, with MatchArrivalService started last after all consumers are connected.

### 3.5 Monetization is not operational

The current source README and bootstrap indicate the catalog is intentionally empty until real Creator Hub product identifiers and approved grants exist. Place IDs remain zero sentinels. No product IDs, prices, entitlements or grants should be invented.

ProcessReceipt must remain the single server-side developer-product receipt authority. A receipt is not resolved until the durable grant is confirmed; unresolved outcomes must remain retryable. PurchaseId idempotency is separate from match GrantId idempotency.

### 3.6 Content and client gaps remain release blockers

The current project state still lacks established authored map templates, client UI/HUD/input/camera/audio/animation source, trusted objective/world-interaction adapters and the Inventory/Resource/Crafting/Shelter/Threat runtime systems. MapLoader's declared hierarchy and ObjectiveService's graph contract need concrete, versioned map manifests and actual map content before the MatchService graph can become a coherent V1.

## 4. Updated platform evidence

### DataStore correctness
Roblox Creator Hub's current DataStore documentation states that UpdateAsync transform callbacks cannot yield. Its best-practices guidance explicitly recommends per-key retry ordering, bounded exponential backoff with jitter, and UpdateAsync where concurrent writes are possible. It also warns that a failed request can have an unknown outcome because the backend may have committed the write.

Sources:
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

### Receipt authority and trust boundary
MarketplaceService.ProcessReceipt is the developer-product receipt callback and should be set once in one server-side script to handle all products. Roblox's security guidance says purchase validation and grants must happen on the server and warns against trusting client prompt-finished events as proof of purchase.

Sources:
- https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- https://create.roblox.com/docs/scripting/security/client-server-boundary

### Current platform and genre signals
Roblox's December 15, 2026 Replay reports that horror was the seventh-most-searched query on Roblox in 2026, up 24% year over year; 99 Nights in the Forest was among the top five games by total playtime; and the average player tried about 18 new games and played about 26 total games per month. Roblox also reported more than 3 billion hours per month spent playing with friends. These are platform-level aggregates and survey findings, not a forecast for AFTERLIFE or a substitute for title-level cohort data.

Source: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

Roblox's September 2026 Innovation Awards recognized DOORS for Best Use of Audio and 99 Nights in the Forest for Best Survival Game. This is useful qualitative recognition of craft categories, not evidence that copying their mechanics or aesthetics will succeed.

Source: https://about.roblox.com/newsroom/2026/09/2026-roblox-innovation-awards

Roblox's Q3 2026 investor materials describe discovery as using billions of daily signals about what users see, play, how long they stay, who they play with and what they return to. Treat platform discovery as multi-signal and long-term, not a single CTR or CCU hack.

Source: https://s27.q4cdn.com/984876518/files/doc_downloads/2026/11/RBLX-Q3-2026-8-K.pdf

## 5. AFTERLIFE design implications

1. **Persistence integrity precedes progression expansion.** Do not add more currency, inventory, crafting or paid entitlements on top of an unfenced profile lease and unordered mutation path.
2. **Make every persistent mutation replay-safe.** Resource collection, crafting, shelter placement, match rewards and purchases need stable operation IDs, immutable payload fingerprints, atomic commit semantics and explicit uncertain outcomes.
3. **Keep result truth separate from reward delivery.** MatchService owns terminal gameplay truth; MatchResultsService should finalize an immutable result; RewardService calculates grants from that result; a durable outbox preserves obligations; PlayerDataService applies them only under the current lease.
4. **Treat MatchPlace as a dependency-ordered state machine.** Construct every dependency before starting producers; connect all event consumers before MatchArrivalService starts; expose readiness only after profiles, map, objectives, roles and trusted adapters are ready.
5. **Design social cooperation as a first-class loop.** Roblox platform-level co-play signals and qualitative competitor community posts support investigating visible team contribution, voice-independent communication, shared-resource transparency and party-friendly onboarding. These remain design hypotheses, not approved mechanics.
6. **Build horror from readable audio/visual information.** DOORS' award recognition for audio supports investing in spatial cues, threat telegraphs, accessibility controls and consistent sound grammar—not loudness or jump scares alone.
7. **Monetize expression, not competitive power.** Prioritize cosmetic identity, threat/survivor presentation, emotes, profile expression and transparent bundles. Do not finalize products until the V1 loop, catalog IDs, entitlement rules, price research and refund/support operations are approved.

## 6. New future-ideas register

These are proposals only and must not silently become approved requirements:

- Lease timeline with a hashed token identifier, profile revision, operation ID and acquire/renew/mutate/release status.
- Per-user queue telemetry: depth, oldest age, operation class, retry state and unknown-outcome count.
- A support-safe persistence incident code that exposes no profile data or secret token.
- Durable outbox archive with a verifiable replay cutoff before tombstone compaction.
- MatchPlace readiness dashboard with explicit Constructing/AwaitingRoster/AwaitingProfiles/InitializingWorld/Ready/Active/Resolving/Persisting/Returning/Recovering/Closed states.
- Pre-start roster-loss policy matrix covering departure before roster complete, after roster complete, during profile loading and during map initialization.
- Solo-queue and party-queue experience design reviewed separately without splitting the core game into incompatible balance systems.
- Voice-independent contextual ping wheel, objective board, contribution recap and clear teammate-need signals.
- Team stash ledger showing deposits, withdrawals, reservations, committed costs and remaining availability.
- Cosmetic identity preview for survivor and threat roles with cross-device readable silhouettes.
- Horror sound accessibility presets for intensity, directional clarity, subtitles/captions, reduced sudden peaks and independent ambience/music levels.
- Creator education package explaining the two threats, match roles, objective loop and fair counterplay with spoiler-safe short-form clips.

## 7. Prioritized continuation queue

### P0 — Integrity and lifecycle
1. Finalize the acquisition-token lease contract and exact API tuples.
2. Define the per-user serialized persistence queue and unknown-outcome semantics.
3. Finalize the durable reward outbox, profile tombstone fingerprint and replay horizon.
4. Define one shutdown coordinator with bounded drain and token-safe release.
5. Reconcile PlayerProfileSessionService departure with MatchRuntime/MatchService resolution.
6. Select one durable MatchRecordRepository persistence owner and align MatchBackend.
7. Complete MatchPlace composition/startup ordering and define pre-start roster-loss policy.
8. Define immutable result, reward and return-to-hub ownership.

### P1 — Gameplay foundation
1. Complete InventoryService atomic transaction API.
2. Reconcile ResourceService/CraftingService/ShelterService transaction ownership.
3. Define trusted world-interaction adapter and objective dependency-failure behavior.
4. Author Forgotten Valley and Hollow Forest manifests, objective graphs, spawn/resource/shelter sets and win conditions.
5. Define ThreatService ability/counterplay catalogs and survivor support/rescue actions.

### P1 — Experience and commercial readiness
1. Author client architecture, lobby/match HUD, input, camera, audio, animation and accessibility source specifications.
2. Approve product policy, Creator Dashboard identifiers, price research, entitlement rules and refund/support workflow.
3. Define analytics, privacy/retention, kill switches, incident codes and rollback policy.

### P2 — Research completion
1. Continue Top 50 title-level catalog/update/creator evidence gap-fill; retain explicit missing data.
2. Sample more horror and co-op communities across platforms; keep anecdotes distinct from representative research.
3. Maintain dated official platform research and separate platform aggregate data from AFTERLIFE forecasts.

## 8. Truth and execution status

- This review is static source inspection and external research only.
- No Lua source implementation was changed.
- No tests, playtests, Studio/runtime execution, publishing or deployment occurred.
- No human playtesting is authorized until a fully functional, operational and monetized V1 exists.
- The project is not currently a complete, operational or monetized V1.
- All new mechanics and architecture proposals in this document remain design proposals pending owner approval.
