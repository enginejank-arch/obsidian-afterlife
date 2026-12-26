# AFTERLIFE Development Log — 2026-12-26

## Scope

Initial source implementation for the Roblox multiplayer foundation. Work was performed against the GitHub implementation repository only.

- Game repository: https://github.com/enginejank-arch/Afterlife
- Vault branch: `research/phase-1-foundation`

## Source changes committed

| File | Commit | Purpose |
|---|---|---|
| `src/server/Services/LobbyPolicy.lua` | `c3b6bcc` | Central player/capacity/privacy/state rules and structural validation |
| `src/server/Services/LobbyService.lua` | `05da013` | Authoritative lobby lifecycle and membership operations |
| `src/server/Services/LobbyService.lua` hardening | `51ce5c0` | PlayerRemoving cleanup when Player is detached; idempotent completion lookup |
| `default.project.json` | `92648c8` | Initial Rojo server project mapping |
| `README.md` | `990de7b` | Repository status, ownership boundaries, and unresolved gates |

## Implemented behavior

- Lobby creation, public join, private invite join, leave, and PlayerRemoving cleanup.
- Host succession by earliest JoinOrder, then UserId.
- Settings and readiness mutation with revision increments.
- Private invitation expiration.
- Server-side start authorization and roster lock.
- Secret start token remains absent from public snapshots.
- Revision-protected start cancellation.
- Authenticated Locked → Transferring transition.
- Transfer completion requires explicit backend confirmation and is idempotent within the service lifetime.
- Empty Open lobbies close; empty Transferring lobbies remain Transferring with no host.

## Important implementation boundaries

This is an initial in-memory lobby service, not a complete multiplayer backend. It does not provide durable transfer reconciliation across server restarts, reserve servers, teleport players, construct match servers, assign roles, persist player progression, or award rewards. Those responsibilities remain outside LobbyService.

The service constructor accepts a readiness policy dependency. Start authorization is blocked unless `ReadinessPolicy = "AllReady"` is explicitly supplied. This prevents the unresolved readiness policy from being silently assumed; it is not recorded as final design approval.

The current transfer-completion idempotency record is process-local. Durable idempotency must be implemented in MatchBackend before multi-server production use.

## Workflow directive

No testing workflow was run or added. The code is committed but has not been verified in Roblox Studio. Do not label it production-ready. Human playtesting is deferred until the complete V1 is functional, operational, and monetized.

## Next implementation sequence

1. Centralized MultiplayerConfig with validated numeric limits and explicit readiness setting.
2. Durable MatchBackend contract implementation and persistent transfer reconciliation.
3. MatchCoordinator with per-(LobbyId, StartToken) guards claimed before yielding operations.
4. WaitingRoomServer remote adapter, fixed client-safe error allowlist, rate limiting, and sanitized notifications.
5. Bootstrap with one shared instance per service, dependency ordering, duplicate-init protection, and controlled shutdown.
6. RoleService fair threat rotation.
7. MatchService lifecycle and map-specific gameplay service boundaries.

## Follow-up review notes

- Review whether `PlayerRemoving` can invalidate a Locked attempt safely under all coordinator timing paths; backend must never launch from a stale token.
- The in-memory `_completedTransfers` table needs a retention strategy only after durable backend reconciliation is in place.
- Ensure all Roblox service references and module paths are aligned with the actual Rojo project tree when the remaining bootstrap modules are created.
- Revisit the snapshot schema before exposing it through remotes; keep all secret transfer fields excluded.


## Follow-up implementation commits

| File | Commit | Change |
|---|---|---|
| `LobbyService.lua` | `6c4ff53` | Fixed delivery through the intentionally unparented private BindableEvent; deferred notifications now stop after destruction |
| `MultiplayerConfig.lua` | `0ac2d60` | Added centralized player limits, provisional readiness/invitation settings, and a hard invalid PlaceId startup gate |
| `README.md` | `709dbbd` | Documented centralized configuration and the current production gate |

## Additional source-backed findings

Official Roblox Creator Docs are maintained in the GitHub repository Roblox/creator-docs. The current reserved-server guide recommends ReservedServerId with TeleportOptions and TeleportAsync for new work; legacy ReserveServerAsync/access-code flows are backward compatibility. The MatchBackend API contract must be updated before its implementation.

The official player data/purchasing guide emphasizes atomic, idempotent receipt grants, per-key write ordering, session locking, and durable persistence. One central ProcessReceipt owner must record PurchaseId with the grant before acknowledging the purchase. These are V1 operational requirements, not post-launch polish.

See Research/Phase 1 Architecture Gap Analysis.md for the source links and implementation consequences.


## Expanded foundation implementation — later 2026-12-26 commits

The GitHub game repository now also contains:

| Component | Commit | Current boundary |
|---|---|---|
| MultiplayerConfig rate limits | `3461494` and `d89710d` | Centralized provisional token-bucket values |
| Lobby map selection APIs | `b850245`, `11d86cf` | MapId in safe snapshots; server-only set/clear |
| Lobby start-token validation | `0ecc60a` | Coordinator validates exact locked attempt |
| MapVoteService | `c03b0d7`, `2e2ede4` | Server-owned vote window, membership checks, random tie resolution, no-vote closure |
| MatchBackend | `9dba134`, `4790ee8`, `3044273` | DataStore transfer record, ReservedServerId, TeleportAsync, per-player arrival/failure records, duplicate launch claim protection |
| MatchCoordinator | `ed1750a`, `4dd2d8b`, `627c5dd` | Start authorization, local in-flight guard, authoritative snapshot transfer, completion reconciliation |
| MatchArrivalService | `f4d70c4`, `d3b1a6a`, `b72c441`, `3f44c60` | MatchPlace admission, exact PlaceId/reserved-server checks, bounded persistence retries, pending admission hold |
| WaitingRoomServer | `0d01628`, `fd86940` | Strict action schemas, per-player rate limits, safe snapshots, public/private lobby access checks |
| RoleService | `a66411d` | Fair priority algorithm with required atomic HistoryStore interface |
| WaitingRoomBootstrap | `9147806`, `14135b1` | One shared service graph, fail-closed config gate, reverse-order shutdown |
| MatchPlaceBootstrap | `b6549a6` | Separate reserved MatchPlace admission bootstrap |
| Rojo MatchPlace mapping | `bdd78ec` | Separate MatchPlace project mapping |
| Repository README | `2047602` | Updated source map and remaining V1 scope |

## Additional code-review corrections

- Lobby notifications now fire from the intentionally unparented private BindableEvent.
- PlayerRemoving no longer requires a departing Player to remain parented to Players.
- Transfer completion checks its durable idempotency record before looking up the in-memory lobby.
- MatchBackend claims the durable LaunchRequested state before calling TeleportAsync and refuses to relaunch an already claimed attempt.
- MatchCoordinator uses the authoritative snapshot returned by LobbyService rather than trusting an adapter-supplied copy.
- MatchPlace admission holds players in Pending during temporary DataStore failures instead of immediately treating the transfer as invalid.
- A new map vote clears stale previous selection; no-vote windows close without choosing a map.

## New incomplete production boundaries

- MatchBackend's initial implementation can record per-player arrival and failure, but partial-arrival missing-player retry is not complete.
- RoleService requires an atomic cross-server RoleHistoryStore; that store is not implemented and RoleService is not yet wired into MatchPlace bootstrap.
- MatchService, MapLoader, actual map systems, objective/inventory/resource/shelter services, player profile persistence, rewards, and monetization remain unimplemented.
- The actual MatchPlace PlaceId remains zero as an invalid sentinel. Both bootstraps fail closed until the published PlaceId is supplied.
- Provisional settings include AllReady, invitation TTL, vote duration constraints, and rate limits. They are implementation defaults, not final design approvals.

## Vault updates

Added:
- Research/Phase 1 Architecture Gap Analysis.md
- Backlog/Future Ideas.md
- API Contracts/MapVoteService - API Contract.md
- API Contracts/MatchBackend - API Contract v1.1.md
- API Contracts/MatchArrivalService - API Contract.md
- API Contracts/RoleHistoryStore - API Contract.md
- API Contracts/WaitingRoomServer - Remote Schema v1.md
- Release Gates/V1 Operational and Monetization Gate.md

The legacy MatchBackend v1.0 contract is explicitly marked superseded by v1.1, which uses ReservedServerId rather than requiring legacy access codes.

## Workflow status

No tests were run or created. All code remains unverified in Roblox Studio and must not be described as production-ready. Human playtesting remains gated behind a fully functional, operational, monetized V1.


## Match runtime and fairness expansion — later 2026-12-26 commits

| Component | Commit | Current boundary |
|---|---|---|
| RoleHistoryStore | `fefac27`, `44da69d`, `0cf85b6` | Per-user persistent history, compare-and-commit versioning, idempotent per-match selection, explicit terminal cleanup |
| RoleService hardening | `9f5be55`, `c8b9afc`, `e47b94b`, `3847b7b` | Uses per-user versions, resumes same MatchId selection, uses verified lobby tenure, separates assignment cleanup from history finalization |
| Lobby join tenure | `545ba79`, `753b692` | Safe snapshots include JoinOrder and Unix JoinedAt |
| MatchBackend roster metadata | `41cf0cd`, `73ba94e` | Durable roster includes JoinOrder/JoinedAt; arrival returns verified tenure |
| MatchPlace source validation | `f2e8a37`, `d02ff11`, `171a19e` | Requires distinct LobbyPlaceId/MatchPlaceId and checks SourcePlaceId/SourceGameId |
| MapLoader | `60eef94` | Validates server-owned map template structure and clones into Workspace |
| MatchService | `0429ab8`, `d0e0471`, `01bfc01` | Authoritative phase machine, generation-protected timers, outcome provider/reward interface, explicit threat-disconnect policy, terminal cleanup |
| Config phase timings | `4bbdc4a` | Central provisional match durations |
| Lobby lifecycle hardening | `d46ce0c`, `21c1859`, `f034822` | Empty Closed lobby validity, hostless Transferring state, no host succession during transfer, clears player-to-lobby index on transfer completion |
| Remote error mapping | `1eafed4` | Adds safe VoteNotFound response |
| README | `5084055` | Corrected current implementation boundaries and PlaceId gates |

## Updated architecture decisions

- Both LobbyPlaceId and MatchPlaceId are explicit invalid-zero configuration sentinels; they must be distinct and supplied from the published experience.
- Player:GetJoinData SourcePlaceId and SourceGameId are validated against the configured LobbyPlace and current experience before MatchBackend admission.
- TeleportData contains only MatchId and LobbyId; backend record, actual PrivateServerId, roster, and source place are authoritative.
- RoleHistoryStore uses persistent DataStore records rather than MemoryStore for long-term role history. A per-user version conflict causes role selection to refresh; a per-match record prevents a second threat assignment after process restart.
- Lobby member JoinedAt uses Unix wall-clock time, not os.clock, so the value remains meaningful after cross-place transfer.
- Empty Closed lobbies are valid retained records. A Transferring lobby does not promote a new host when its original host leaves.
- MatchService requires an explicit DisconnectPolicy dependency; no AI replacement or default threat-disconnect outcome is invented.
- MapLoader's current asset schema is provisional. Actual map models are not present in the repository.

## Current remaining integration blockers

- MatchPlaceBootstrap still initializes arrival validation only; it does not yet wait for full roster completion and then construct MatchService.
- RoleHistoryStore and RoleService are implemented but not yet instantiated in MatchPlace bootstrap.
- MapLoader and MatchService are implemented but need ObjectiveService and RewardService.
- No map assets have been authored in the experience.
- MatchBackend partial-arrival missing-player retry and an operational reconciliation worker remain incomplete.
- LobbyPlaceId and MatchPlaceId remain zero; both bootstraps fail closed until real published IDs are provided.
- Player profile persistence, economy, rewards, purchase receipt processing, and monetization products remain unimplemented.

No tests were run or added. Source commits are not proof of Roblox runtime operation.


## Persistence, objectives, rewards, and monetization — later 2026-12-26 commits

| Component | Commit | Current boundary |
|---|---|---|
| ObjectiveService | `6cf95da`, `f66a4c3` | Server-owned objective graph, dependencies, idempotent interaction IDs, contributor counts, role-gated progress, escape state |
| PlayerDataService | `f9bce70`, `9d04fb0`, `e05381d`, `0e0ae8d`, `2b60da9`, `7df1b51`, `18d454e`, `ca89dfc` | Versioned profiles, session lease, profile mutations, currency spending, cosmetic ownership/equip, idempotent reward and receipt ledgers, transient heartbeat tolerance |
| PlayerProfileSessionService | `84a6a11`, `47ed454` | Lobby join profile loading; MatchPlace loading only after verified arrival; release on PlayerRemoving |
| MonetizationService | `b4004e4`, `29a6842` | One ProcessReceipt owner, idempotent PlayerDataService grant, server gamepass checks, empty catalog until real IDs |
| RewardService | `b4db724`, `68264c6` | Per-user idempotent reward orchestration with injected RewardPolicy; no reward values invented |
| MatchRuntimeService | `0e761e9` | Waits for full roster arrival and all profiles before MatchService initialization |
| MatchArrivalService completion event | `45c6cea` | Publishes full roster completion after durable arrival record is complete |
| MatchPlace bootstrap profile/monetization | `ef28a47` | Wires PlayerDataService, profile session service, and receipt processor |
| WaitingRoom bootstrap profile/monetization | `6e51586` | Wires profile sessions and receipt processor into lobby server |
| WaitingRoomServer profile gate | `f6d4694` | Lobby actions require loaded profile session |
| MatchService objective integration | `726cd63` | Match outcome evaluation reacts to completed objectives |

## New production boundaries

- ObjectiveService progress is server-only and requires trusted world-interaction validation before UpdateProgress. The current module does not implement distance/line-of-sight/tool checks or actual objective interactions.
- MapLoader requires server-owned map templates under ServerStorage.AfterlifeMaps. No actual map assets are committed.
- MatchService requires ObjectiveService, RewardService, and an explicit threat disconnect policy. The policy is not approved, so the MatchPlace runtime graph is not yet constructed.
- RewardService requires a RewardPolicy. Reward amounts and contribution formulas are not invented.
- MonetizationService is wired into both place bootstraps, but MonetizationCatalog is empty. No product/pass IDs or monetized grant definitions exist yet.
- PlayerDataService persists profiles and transaction ledgers, but explicit migration modules, retention limits, backup/recovery tooling, and progression curve remain open.
- MatchRuntimeService is committed but not yet wired into MatchPlaceBootstrap because reward policy, disconnect policy, and map assets are unresolved.
- The initial transfer system still lacks safe missing-player retry for partial arrival.
- Both published PlaceIds remain zero sentinels, so both bootstraps fail closed.

## Current product status

The codebase now has a substantially broader foundation, but it is not a functional V1. No testing was run or created. There are no human playtests before the V1 operational and monetization gate is met.


## Bounded transfer recovery expansion — later 2026-12-26 commits

| Component | Commit | Current boundary |
|---|---|---|
| Transfer recovery config | `59891f6`, `b86abc3` | Start/transfer watcher windows, per-player retry leases, bounded player retries, bounded full launch attempts |
| MatchBackend partial retry | `c7754e6`, `70845e3` | Retries only confirmed failed non-arrived players into the same ReservedServerId; per-player lease and retry count |
| MatchBackend pre-launch recovery | `89fd118` | If a roster member is missing before TeleportAsync has been called, safely reset to NotLaunched |
| MatchBackend full-launch cap | `8ddd02c` | Bounded full-roster launches; explicit RetryLimitReached state |
| MatchCoordinator watchers | `4a37a71`, `104f54e4`, `b3bc6a5`, `a49d856` | Bounded start and transfer reconciliation; partial retry coordination; exceptions remain Pending; exhaustion is logged |
| MatchBackend contract | `0cf3a8e` | Documents bounded partial arrival and process-restart limitation |
| MatchCoordinator contract | `a4b964c`, `28f0178` | Obsolete proposal marked superseded; current v1.1 contract created |

## Transfer recovery rules now implemented

- A full-roster launch is claimed durably and capped.
- If a member is missing before any teleport call, the record returns to NotLaunched; the coordinator may retry when the roster is present.
- A partial arrival never causes an unguarded full-roster relaunch.
- Confirmed failed players are retried individually into the same ReservedServerId with per-player retry leases.
- Arrivals clear failure/retry records.
- The coordinator watches for durable Completed and then closes the source lobby.
- Start and transfer watchers have bounded attempt windows and log unresolved outcomes.
- Process-restart enumeration/recovery and operator reconciliation tooling remain incomplete.


## Design conflict research — later 2026-12-26

Reviewed the original GDD v1.0, asymmetric mechanics spec v1.0, architecture v1.1, and current implementation.

A new research artifact, `Research/Design Contradictions and V1 Decisions Required.md`, records material conflicts without silently choosing a design:
- Older GDD player count 5–9 conflicts with newer 8–12 architecture; current code follows 8–12.
- GDD requests AI threat fallback; newer architecture and current RoleService do not define it.
- Canonical architecture match state machine differs from the current MatchService phase machine.
- Private group between-match map voting and persistent group identity are not implemented.
- Map-specific win conditions are not finalized in MatchService.
- Day/night is required by GDD; Blackout is proposed in GDD and described in the asymmetric spec.
- Persistent personal homes are required by GDD but not implemented.
- Reward formulas, AI disconnect/rejoin policy, and monetization catalog remain unresolved.

The V1 Operational and Monetization Gate now explicitly includes personal homes and private group continuity, with AI fallback pending owner confirmation.

RoleService API Contract v1.1 supersedes the old proposed contract and matches the actual implementation: map-specific ThreatRole, persistent per-user compare-and-commit, per-MatchId idempotency, verified JoinedAt fairness tie-break, and explicit FinalizeMatch.


## Final transfer and reward hardening in this implementation wave

- MatchBackend now promotes LaunchRequested/Pending to Launched when a verified arrival or TeleportInitFailed event proves the teleport attempt occurred.
- Partial retries persist Launched after TeleportAsync succeeds and retain a longer retry lease to avoid duplicate in-flight teleports.
- MatchCoordinator retries LobbyService completion while the durable backend remains Completed instead of abandoning a transient completion failure.
- MatchService locks one pending outcome, retries idempotent reward persistence within a bounded configured window, rejects conflicting outcomes, and performs cleanup on every Closed transition.
- Reward retry exhaustion remains an operator recovery gate; it does not fabricate a successful reward or outcome.


## Purchase receipt concurrency hardening — later 2026-12-26

- MonetizationService now waits for PlayerProfileSessionService to confirm the current server owns the player's profile lease before acknowledging a developer product.
- Profile wait is bounded at 150 seconds to cover the current cross-place lease handoff/retry window.
- Unknown ProductIds are rejected before waiting on profile load.
- Both place bootstraps pass the profile session service into MonetizationService.
- PurchaseId and grant remain in the same atomic DataStore UpdateAsync; duplicate receipt callbacks across servers remain idempotent.
- Official Roblox docs now describe BindReceiptHandler as a newer alternative to ProcessReceipt. The current implementation intentionally uses the supported single ProcessReceipt callback for developer products; BindReceiptHandler can be evaluated if product-specific routing or Robux-transfer receipts are added.


## Additional source review and growth research — 2026-12-26

### Player data mutation ownership
- `PlayerDataService.lua` now routes reward grants, purchase grants, currency spends, and cosmetic equipment changes through `_updateOwnedSession`.
- The helper requires the current local Player/profile mapping and verifies the active JobId and non-expired lease inside UpdateAsync.
- Mutations fail with ProfileNotLoaded or SessionLost if the current server does not own the profile.
- API contract v1 was updated.

### Objective idempotency bounds
- `ObjectiveService.lua` now namespaces interaction IDs by UserId.
- Interaction ledger capped at 256 IDs per player and 1,024 total per objective.
- A full ledger rejects further progress instead of evicting old IDs and allowing replay.
- API contract v1 was updated.

### Static integration findings
- MatchPlace bootstrap does not yet instantiate RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService.
- RewardPolicy is absent.
- DisconnectPolicy remains unresolved.
- Both map assets and ObjectiveDefinitions are absent.
- Objective interaction adapters are absent.
- Monetization catalog remains empty and no real IDs are configured.
- MatchPlace/LobbyPlace IDs remain zero startup sentinels.
- See `04 - Research/12 - Current Static Review Findings.md`.

### Roblox discovery research
- Official Roblox Creator Docs describe Recommended for You as retrieval followed by personalized ranking.
- External/social acquisition can help consideration in retrieval, but ranking uses behavior from organically Recommended-for-You-acquired users. Do not promise TikTok traffic directly improves ranking.
- Key signals include play-through rate, first-play bounce, play days, playtime, intentional co-play, qualified sessions, spend days, and Robux spent. Exact weights/formula are not published.
- Product priority: make the first match understandable and rewarding, support friend/co-play continuity, and build reasons to return before scaling acquisition.

### TikTok research
- Official TikTok OpenSDK for iOS is a native iOS login/share SDK.
- Official TikTok Business App Events SDK is for Android/iOS mobile-app event reporting and campaign optimization.
- Neither is a Roblox Lua SDK; no TikTok SDK should be embedded in the Roblox game.
- V1 growth recommendation: manually publish accurate vertical gameplay clips, separate TikTok attribution from Roblox organic discovery, use creator-consented footage, and track actual Roblox first matches/returns rather than views alone.
- Automated posting is deferred until official API requirements, app review, scopes, and creator authorization are verified.


## Additional design artifacts — 2026-12-26

- Added RewardPolicy design contract; no reward amounts or formulas invented.
- Added DisconnectPolicy design contract; rejoin grace, AI takeover, invalidation, and immediate victory documented as alternatives, with owner approval still required.
- Added ObjectiveInteractionAdapter design contract; all client interaction remains intent-only and server-validated.
- Added MatchPlace Bootstrap Integration Design with event ordering, dependency graph, shutdown order, and failure handling.
- Added Roblox discovery and TikTok growth strategy with official GitHub sources and explicit SDK non-applicability to Roblox Lua.
- Updated research index, V1 implementation sequence, static review findings, and project dashboard.


## Moderation and communication research — 2026-12-26

- Added official Roblox TextChatService and TextService filtering requirements.
- Added voice-chat eligibility and accessibility requirements; voice must remain optional.
- Added moderation design principles: server-side validation, prevent harm first, proportional/reversible action, and multi-signal detection.
- Added UGC constraints for persistent homes, player-authored signs, and guestbook ideas.
- Added 13 - Moderation and Player Communication and updated the research index.


### Exact latest game-source commits

- PlayerDataService owned-session mutation guard: `8ac7d870c7939c5ab0200354b3dabf90bf7e06f5`
- ObjectiveService bounded per-player interaction ledger: `b7be1e51bc2944f877ee4a96656b2ddd3999cb73`
- Game README source-boundary update: `5f756b938e37bebaab95fc9e590323c38f7ff552`

### Exact new research/design artifacts

- Roblox Discovery and TikTok Growth Strategy: `116a2f56400f0473e7660169b482a3671f8bbb12`
- Current Static Review Findings: `f52a4842af99ca232e1a4053573b5e0c6292bfbd`
- RewardPolicy design contract: `f2124cde32fc11f454c667469256cd3eed36c381`
- DisconnectPolicy design contract: `ed34e841da17c56814e4a86254aa0d6e0a10eab7`
- ObjectiveInteractionAdapter design contract: `6765d047963a2a2685457dd46a4c446ed505bd3b`
- MatchPlace bootstrap integration design: `7b1f9363bee662b0d3fd89d8b1faff54265afd9f`
- Moderation and Player Communication research: `3bb6c6d0265286b7571a66780a526c13202044b3`

## Fresh static review and platform research — 2026-12-26

No implementation or tests were performed in this pass. Source files were read from the GitHub main branch; only vault documentation was updated.

### New static findings
- PlayerDataService _updateOwnedSession: expiry comparison uses a timestamp captured before UpdateAsync; future source correction should evaluate current time inside each transform callback.
- MatchService HandlePlayerRemoving: Threat disconnect is marked handled before policy success; policy failure suppresses retry.
- MatchRuntimeService _tryStart/Destroy: an in-flight startup task can continue after service destruction.
- MatchService _cleanupMatch: durable role-history cleanup failure is swallowed after _cleaned is set.
- MonetizationService receipt path is fail-closed, but catalog verification and deferred-receipt operations need explicit operator workflows.
- ObjectiveService is only the objective state layer; world proof and all completion/failure calls must remain behind trusted server adapters.

### Roblox research additions
- Custom thumbnails are required for Home recommendation impressions.
- Roblox Discovery separates retrieval from ranking; off-platform traffic is not itself an organic ranking signal.
- Analytics recommends retention/engagement/monetization before scaling acquisition and supports share-link attribution.
- Chat guidelines classify rapid player-to-player messaging broadly; platform-integrated chat becomes required starting May 2027.
- Do not build gameplay that reads chat text; tactical coordination should use nonverbal pings and fixed phrases.
- Developer Products receipt grants must be acknowledged only after successful durable delivery.
- Subscriptions require clear recurring benefits and consistent platform delivery; they remain optional, not a V1 requirement by default.

### TikTok research additions
- Reviewed official iOS/Android OpenSDK repositories and official Business App Events SDK repositories.
- These are native mobile app SDKs, not Roblox Luau integrations.
- App Events documentation warns not to send sensitive data.
- No official TikTok-owned GitHub Content Posting API spec was established in this pass; avoid unofficial posting bots.
- V1 recommendation remains manual, human-reviewed posting and consent-aware footage.

### Vault updates
- Added 14 - Fresh Static Architecture Review.md.
- Expanded Roblox Discovery/TikTok strategy.
- Updated moderation and player communication research for May 2027 platform-integrated chat.
- Updated research index, project dashboard, and Future Ideas vault.
### Further lifecycle review
- MatchBackend LaunchRequested is ambiguous after a process crash: it cannot distinguish crash-before-TeleportAsync from uncertain call outcome. Existing in-memory bounded watcher does not survive process restart.
- MatchService reward retry exhaustion fires RewardRecoveryExhausted but leaves pending outcome unresolved and stops phase progression; settlement needs a durable post-match recovery state.
- Added STATIC-007 and STATIC-008 to the fresh static review; added dashboard blockers and deferred ideas.

### Recovery design contracts added
- Added Transfer Recovery State Machine design contract for durable launch claims, ambiguous teleport outcomes, partial arrivals, and safe process-restart recovery.
- Added Reward Settlement Recovery design contract for immutable match outcomes, durable per-player settlement, retry queues, and operator review.
- Indexed both contracts and updated the dashboard. No source code was changed in this review pass.


## Lobby and matchmaking review — 2026-12-26

GitHub-only static review of LobbyService, LobbyPolicy, WaitingRoomServer, MapVoteService, MatchCoordinator, MatchBackend, and MatchArrivalService.

New findings documented in `04 - Research/15 - Lobby and Matchmaking Static Review.md`:
- Closed lobby records remain in the in-memory `_lobbies` table with no pruning/retention policy.
- MapVoteService retains `_votes[lobbyId]` after lobby closure; no closure subscription or per-lobby disposal exists.
- API contracts still say implementation pending even though source modules exist; source-authored/static-reviewed/integrated/operational states must be distinguished.
- MatchCoordinator Destroy clears state but does not cancel already-running workers inside yielding calls.
- RetryLimitReached stops automatic transfer watchers without an operator recovery queue.

The review also records unresolved owner decisions for last-member departure, closed-lobby retention, and shutdown notification handling. Current source behavior is not treated as owner approval.

Vault index, dashboard, and Future Ideas were updated. No source implementation or tests were performed.

- Reconciled the existing canonical `API Contracts/MapVoteService - API Contract.md` against exact current source. Confirmed CancelVote exists; the missing piece is lifecycle invocation on lobby closure, not a missing disposal method. Removed a duplicate contract created during review.


## Configuration and product-decision review — 2026-12-26

Reviewed MultiplayerConfig, LobbyPolicy, LobbyService, MapVoteService, and MatchArrivalService source against the product decision register.

New findings in `04 - Research/16 - Configuration and Product Decision Static Review.md`:
- AllReady is labeled provisional in config but enforced by Config.Validate and LobbyPolicy.CanStart.
- Match timings total 1,180 seconds but remain provisional while product timing decisions are open.
- Invite TTL and per-action rate limits are provisional active settings with no production telemetry baseline.
- Reward/transfer retry budgets lack complete terminal operator disposition.
- No-vote map selection finalizes without a map, leaving StartLobby blocked until a selection is made.
- PlaceId zero sentinels intentionally prevent normal startup until platform configuration.

Added CON-011 through CON-015 to the product decision register and deferred configuration provenance/UX ideas to Future Ideas. No source code changes or tests.


## Role assignment and history review — 2026-12-26

Reviewed RoleService and RoleHistoryStore source. Positive architecture: fair priority ordering, random tie-break, per-user version compare, match-scoped Pending/Committed reservation, and LastThreatMatchId idempotency.

New review items in `04 - Research/17 - Role Assignment and History Static Review.md`:
- Selection spans two DataStore keys and needs explicit crash-point recovery ownership.
- FinalizeMatch removes the per-match selection key; a later duplicate AssignRoles with the same MatchId could potentially select a different player after process restart unless a higher-level invariant prevents it.
- Pending role claims are reconciled only when AssignRoles is called again.
- Durable role-history finalization remains vulnerable to the already-documented best-effort cleanup completion issue.

Added deferred fairness/recovery ideas to Future Ideas. No source code changed and no testing occurred.

## Match runtime, reward integrity, and monetization static review — 2026-12-26

Reviewed current GitHub main source across MatchPlaceBootstrap, MatchRuntimeService, MatchService, RewardService, PlayerDataService, ObjectiveService, MonetizationService, MonetizationCatalog, MatchBackend, and MatchCoordinator.

Added `04 - Research/18 - Match Runtime Reward and Monetization Static Review.md` with findings:
- MatchPlaceBootstrap does not wire the match gameplay dependency graph.
- MatchRuntimeService startup worker can continue after Destroy.
- RewardService transaction identity is not bound to immutable outcome/policy/grant payload.
- Partial per-player settlement lacks durable status/operator visibility.
- MonetizationCatalog is empty; receipt infrastructure does not mean monetization is active.
- Gamepass lookup exists without active entitlement application/catalog.
- ObjectiveService lacks authored map definitions and trusted interaction adapters.
- Reconfirmed stale lease-time capture in `_updateOwnedSession` and process-restart transfer recovery gaps.

Updated the dashboard, research index, and Future Ideas vault. No game source code was changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing were performed. V1 remains incomplete and is not claimed operational or monetized.

## Admission, profile lifecycle, and objective graph static review — 2026-12-26

Reviewed MatchArrivalService, PlayerProfileSessionService, ObjectiveService, MapLoader, MatchService, MatchPlaceBootstrap, and their existing vault contracts against current GitHub main source.

Added `04 - Research/19 - Admission Profile and Objective Graph Static Review.md`:
- ARRIVAL-002: admission workers can resume after Destroy and attempt to publish to destroyed events.
- SESSION-002: a prior profile-load worker can clear a newer reconnect worker's UserId loading flag.
- OBJ-002: RequiredPlayers is not validated against admitted roster size.
- OBJ-003: failed prerequisites leave dependent objectives Locked without explicit recovery semantics.
- OBJ-004: zero or multiple final-escape objectives are accepted despite survivor escape outcome depending on a completed final-escape objective.

Updated MatchArrivalService, PlayerProfileSessionService, ObjectiveService, MapLoader, and MatchPlace bootstrap design contracts, plus the dashboard, index, and future ideas backlog. No game source code changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete and unverified.


## Match outcome and cleanup integrity static review — 2026-12-26

Reviewed MatchService disconnect handling, outcome retry behavior, cleanup, RoleService/RoleHistoryStore persistence, canonical API contracts, and V1 release gates.

Added `04 - Research/20 - Match Outcome and Cleanup Integrity Static Review.md`:
- MATCH-001: disconnect is marked processed before policy/outcome success; later retry can be suppressed.
- MATCH-002: cleanup is marked complete before subsystem cleanup results are checked; durable role-history finalization can be hidden.
- CONTRACT-001: legacy unversioned MatchService and RoleService contracts remain beside newer v1.1 contracts with conflicting implementation status and requirements.

Updated canonical MatchService and RoleHistoryStore contract addenda, dashboard, research index, and Future Ideas. No game source code changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete and unverified.


## Profile lease and transaction idempotency static review — 2026-12-26

Reviewed PlayerDataService, PlayerProfileSessionService, MonetizationService, MonetizationCatalog, WaitingRoomBootstrap, MatchBackend, and current PlayerData/Monetization contracts.

Added `04 - Research/21 - Profile Lease and Transaction Idempotency Static Review.md` with:
- DATA-002: JobId-only lease ownership cannot fence an already-yielding heartbeat across ReleaseProfile/reconnect generations.
- DATA-003: reward transaction replay validates transaction Type but not the immutable grant payload.
- MON-003: purchase receipt replay validates ProductId but not the immutable grant definition/catalog version.
- DATA-004: profile dynamic maps lack deep schema/size/cardinality validation and durable idempotency ledgers have no bounded growth policy.

Updated PlayerDataService and MonetizationService contract addenda, dashboard, research index, and Future Ideas. No game source code changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete, unverified, and not monetized.


## Source-to-runtime and content dependency mapping — 2026-12-26

Reconciled the 24-file game source tree, `default.project.json`, `match.project.json`, README, both bootstraps, MultiplayerConfig, MapLoader, ObjectiveService, MatchService, RewardService, and current service contracts.

Added `04 - Research/22 - Source to Runtime Integration and Content Dependency Matrix.md`:
- RUNTIME-003: MatchPlace bootstrap does not instantiate the role, map, objective, reward, match lifecycle, or match runtime services.
- CONTENT-001: MapLoader's required map template hierarchy is not present as tracked content/manifests.
- GAMEPLAY-001: shared survivor systems, both threat kits, and client UI are absent from the tracked source tree.

Updated dashboard, research index, and Future Ideas. This is a source-to-runtime design inventory; no source files were changed and no tests, Studio, runtime execution, playtesting, deployment, or publishing occurred.


## Transfer recovery and lobby commitment static review — 2026-12-26

Reviewed MatchBackend, MatchCoordinator, MatchArrivalService, LobbyService, MapVoteService, WaitingRoomServer, LobbyPolicy, and MultiplayerConfig.

Added `04 - Research/23 - Transfer Recovery and Lobby Commitment Static Review.md`:
- TRANSFER-002: player retry leases lack unique cross-process owner fencing while TeleportAsync can yield.
- TRANSFER-003: LaunchRequested is ambiguous after a crash and lacks a durable safe-recovery/operator disposition.
- TRANSFER-004: TeleportInitFailed is mapped through process-local UserId state without an event-correlated attempt identity.
- LOBBY-006: voluntary leave/disconnect during Transferring changes in-memory membership while durable transfer roster stays frozen.

Updated MatchBackend, LobbyService, MatchCoordinator contract addenda, dashboard, research index, and Future Ideas. No game source code changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete and unverified.


## Match initialization and shutdown fencing static review — 2026-12-26

Reviewed MatchService, MatchRuntimeService, PlayerProfileSessionService, PlayerDataService, WaitingRoomServer, and both place bootstraps.

Added `04 - Research/24 - Match Initialization and Shutdown Fencing Static Review.md`:
- MATCH-003: MatchService initialization can resume after Destroy and publish state; MatchRuntimeService can continue to StartMatch after Destroy.
- SHUTDOWN-001: BindToClose cleanup discards service Destroy errors while profile lease releases may yield/fail without surfaced results or a shared deadline.
- Reconfirmed SESSION-002 as existing, adding exact Player-bound worker token design requirements without duplicating its finding ID.

Updated MatchService, MatchRuntimeService, PlayerProfileSessionService, Bootstrap contracts, dashboard, research index, and Future Ideas. No game source code changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete and unverified.


## Retry lease clock and recovery ownership static review — 2026-12-26

Reviewed MatchBackend retry flow, MatchCoordinator bounded reconciliation watchers, and MatchArrivalService delayed admission retry.

Added `04 - Research/25 - Retry Lease Clock Semantics and Recovery Ownership Static Review.md`:
- TRANSFER-005: RetryFailedPlayers captures `now` before UpdateAsync and reuses it inside the transform; transform retries can commit shortened/expired leases, compounding missing cross-process claim fencing.
- Extended design requirements for per-user claim token/generation, post-yield conditional updates, arrival-dominant reconciliation, and claimed-player disconnect handling.

Updated research index, dashboard, and Future Ideas. No game source files changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Profile worker and role selection fencing static review — 2026-12-26

Reviewed PlayerDataService, PlayerProfileSessionService, RoleHistoryStore, and RoleService on the game repository main branch.

Added `04 - Research/26 - Profile Worker and Role Selection Fencing Static Review.md`:
- SESSION-003: profile worker ownership needs a per-generation token bound to the exact Player instance.
- DATA-005: renew/release are fenced by JobId only; stale same-server operations can affect a successor session.
- ROLE-005: Retryable match-selection claims can be reclaimed without a claim token, allowing stale workers to finalize or reset successor state.
- ROLE-006: the two-key role-history saga has no independent durable reconciler for abandoned Pending phases.

Updated research index, dashboard, and Future Ideas. No game source files changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 9 — Objective capacity and reward replay static review

Reviewed ObjectiveService, RewardService, PlayerDataService, MapLoader, MatchRuntimeService, LobbyService, and MapVoteService on game branch `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`.

Created `04 - Research/27 - Objective Graph Capacity and Reward Policy Replay Static Review.md`.

New finding OBJ-005: objective definition count, total dependency edges, per-node fan-in, and dependency depth have no explicit budgets. Individual dependency strings are bounded, but total graph complexity is not. Design a per-map budget and reject invalid authored graphs before publishing match state.

New finding REWARD-003: RewardService recalculates grants on every settlement invocation, while RewardTransactions records only type and timestamp. If settlement is partial and RewardPolicy changes before retry, remaining users can receive a different policy revision from already-settled users. Freeze an immutable per-match reward manifest and persist/compare grant fingerprints.

Reconfirmed without duplicating prior findings: MapVoteService cleanup remains disconnected from lobby closure; no-vote finalization leaves no map selection; MatchRuntimeService startup worker cancellation remains unresolved; closed lobby retention remains an owner decision.

Vault updates are design/research documentation only. No game source changed. No tests, Studio, runtime simulation, playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 10 — Map capacity and settlement diagnostics static review

Reviewed RewardService, PlayerDataService, MatchService, ObjectiveService, MapLoader, and MatchBackend source on game branch `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`.

Created `04 - Research/28 - Map Template Capacity and Settlement Diagnostics Static Review.md`.

New finding MAP-002: MapLoader accepts one survivor spawn marker although the current roster allows up to eleven survivors; resource/shelter folders are checked for existence only, not usable contents. Designed versioned per-map content manifests, roster-capable spawn validation, and marker schemas.

New finding MATCH-004: survivor disconnect currently decrements active survivor count immediately while threat disconnect uses an injected policy. This is observed source behavior, not an approved policy; owner decision required on immediate elimination versus bounded rejoin grace.

Deepened existing reward findings: reward grants are recalculated per invocation, transaction identity stores no grant fingerprint, and RewardService returns generic pending status while retaining only one last failure reason. Designed immutable reward manifest plus durable per-user settlement visibility; these are refinements to REWARD-001/002/003, not extra root-cause IDs.

Vault updates are design/research documentation only. Game source unchanged. No tests, Studio, runtime simulation, playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 11 — Transfer arrival precedence and recovery exhaustion static review

Reviewed MatchBackend, MatchCoordinator, MatchArrivalService, LobbyService, and MatchService on game branch `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`.

Created `04 - Research/29 - Transfer Arrival Precedence and Recovery Exhaustion Static Review.md`.

New finding TRANSFER-006: the asynchronous teleport-failure callback sets FailedUserIds when StartToken matches but does not check whether RecordArrival has already committed Arrivals[userId]. A late callback can therefore leave contradictory Arrived and Failed evidence. Retry candidate selection currently excludes arrived users, but durable state should still be monotonic and internally consistent.

Deepened existing findings: retry leases lack unique ownership token/generation and use a timestamp captured before UpdateAsync; coordinator reconciliation watchers are bounded and process-local, with exhaustion only logged; admission workers can resume from a yielding retry and publish after teardown without a second generation/player-instance check. These are refinements to TRANSFER-001/002/005, LOBBY-005, and ARRIVAL-002, not duplicate new findings.

Vault updates are design/research documentation only. No game source changed. No tests, Studio, runtime simulation, playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 12 — Repository research library and verification gate alignment

Reviewed the current game repository branch history and the contents of `Research/08 - Research Sources and Evidence.md` and `Research/09 - Testing Framework and KPI Benchmarks.md` through GitHub.

The game branch tip advanced to `f502567193b3e3d0cc9b56a9847e3ddc0237cb17`; inspected intervening commits add/modify research documents only. The current tip is not the prior `5f756b9` baseline, so reports now distinguish repository HEAD from the reviewed gameplay source blobs. No gameplay source changes were made by this review.

Created `04 - Research/30 - Repository Research Library and Verification Gate Alignment.md`.

Research governance: a source URL inventory is not completed research; claims need retrieval/read/cross-check/application status and metric/population/date caveats. Research/09 is a deferred testing/playtest framework, not permission to test now. Defined separate statuses for Designed, Source-authored, Static-reviewed, Integrated, Platform-configured, Operationally observed, Playtest-authorized, Verified, and Unverified.

This pass inspected the GitHub research documents but did not open their external URLs. No tests, Studio, runtime simulation, human playtesting, publishing, or deployment occurred. Game source unchanged by this pass. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 13 — Receipt grant schema and profile ledger integrity static review

Reviewed current game source on `main` at `f502567193b3e3d0cc9b56a9847e3ddc0237cb17`: MonetizationService, MonetizationCatalog, PlayerDataService, PlayerProfileSessionService, RoleHistoryStore, WaitingRoomBootstrap, and MatchPlaceBootstrap. Reviewed the corresponding vault API contracts and V1 operational/monetization gate.

Created `04 - Research/31 - Receipt Grant Schema and Profile Ledger Integrity Static Review.md`.

New findings:
- DATA-006: profile normalization checks only that dynamic ledgers are tables and shallow-clones them. Reward/receipt paths later index entry fields without validating each entry's type/schema; malformed persisted values can throw inside UpdateAsync and repeatedly block profile mutations.
- MON-004: product grant validation accepts unknown fields, while GrantPurchase applies Currency/Experience/CosmeticId but not Stats. A future Stats grant can be accepted by catalog validation but silently omitted during fulfillment. Current catalog is empty, so this is a pre-configuration design blocker, not an active SKU incident.
- MON-005: ProcessReceipt's pcall exception path places the thrown error in the second return value, but the logger records the third value; unexpected grant exceptions lose their diagnostic detail.

Deepened existing findings, not duplicate IDs:
- MON-003: receipt replay checks PurchaseId/ProductId but not canonical grant fingerprint/catalog revision.
- DATA-002/DATA-005: RenewSession lacks exact local profile-owner fencing before durable renewal and the persisted lease remains JobId-only.
- SESSION-003: `_loading[userId]` remains a shared boolean vulnerable to an old worker clearing a successor worker's marker after reconnect.
- ROLE-006: no independent durable enumerator/reconciler for abandoned Pending role-history records.

Updated MonetizationService and PlayerDataService API contracts, research index, dashboard, future ideas backlog, and development log. Documentation/design only; game source unchanged. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 14 — Research-to-product hypothesis synthesis

Reviewed the game's Research/08, Research/10, Research/11, and Research/12 documents at the current GitHub `main` branch and rechecked key gameplay-source blob identities. Game branch advanced to `9c4a5828bc02afed9b2c4b414404f5a6ea566dad`; the inspected intervening commit modifies only `Research/08 - Research Sources and Evidence.md`. Key reviewed source blobs remain unchanged in this check: MonetizationService `0b28a7635a68b47e08b1a06be74638eefd1d7eec`, MonetizationCatalog `38c9c189dd198b6190bc68a8b7802328eb05a166`, PlayerDataService `39db028aaa85765a59c258b491f8d1ef3152cce1`, and PlayerProfileSessionService `23253db096c548faabc447a7f26d6404f0d908e6`.

Created `04 - Research/32 - Research-to-Product Hypothesis Matrix and Deferred Design Priorities.md`.

Mapped the repository's platform/trend/retention/monetization research into Afterlife-specific design hypotheses: shared learning grammar across two distinct threats, first-session clarity, transparent teamwork contribution, privacy-safe match recap, mobile-first accessibility, economy ledger separation, and acquisition quality gates. No mechanic, ability, reward, SKU, or feature is approved. External URLs in the research library were not opened or independently cross-checked in this pass; numeric claims remain source-listed/unverified.

Vault updates are design documentation only. No game source changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 15 — Current repository inventory and 2026 platform-signal reconciliation

Refreshed the game repository tree through GitHub. Current `main` is `9733b942f10268550db2de0096c1ddced47c277f`; the latest inspected commit modifies only Research/08 source references. Recursive tree: 38 tracked files — README, two Rojo mappings, two bootstraps, 19 server service modules, and Research/00–13 (14 research documents).

Reviewed Research/13 - 2026 Platform Signals and Competitive Opportunity Map.md. It translates 28-day retention, play-through/bounce, play days, intentional co-play, qualified sessions, Moments, creator tooling, adult audience, and TikTok discovery into product hypotheses and a competitor watchlist. Its links were not opened in this pass; treat its facts as source-listed and not independently cross-checked. All suggested experiments remain deferred under the no-testing directive.

Updated Research/22's stale source count/baseline and Research/30's research-source register. This refresh does not change the source-to-runtime gap: no client UI, map assets/manifests, or missing core gameplay services appeared in the current tree. 38 files is not V1 completeness.

No game source changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 16 — V1 release gate traceability and evidence ledger

Created `04 - Research/33 - V1 Release Gate Traceability and Evidence Ledger.md` after reconciling the current V1 gate, source-to-runtime matrix, API contracts, and current game repository inventory.

The ledger separates Waiting Room source composition from the admission-only MatchPlace bootstrap, and distinguishes source-authored modules from integrated gameplay, platform configuration, operational observation, and verified completion. It records the remaining blockers across map content, objectives, survivor/threat systems, UI/accessibility, reward/disconnect policy, transfer/profile recovery, monetization SKUs/entitlements, operations, and real PlaceIds.

No overall completion percentage is asserted because the gates are dependent. Research/09 remains deferred and the human-playtest gate stays closed until fully functional, operational, monetized V1 and explicit authorization.

No game source changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 17 — Cross-platform creator enablement and content safety design

Reviewed game repository Research/00, Research/08, Research/09, Research/13, Research/14, Research/15, and README at `main` commit `c90ddd4e9efc713c04119c12132262f6cb5faf3f`. Current repository tree contains 40 tracked files. The latest game commit only updates Research/13 with Roblox Replay December 2026 signals; no gameplay source changes were present in that commit. Research/14 adds YouTube 2018–2026 creator/format/monetization history; Research/15 contains 100 Roblox × YouTube × TikTok hypotheses.

Created `04 - Research/34 - Cross-Platform Creator Enablement and Content Safety Design.md`.

Mapped platform roles to Afterlife's real product dependencies: role reveal, survivor teamwork, threat mastery, map identity, match story, and community identity. Documented native YouTube Shorts/long-form/live roles, TikTok search/reaction formats, truthful Roblox product promises, creator-kit prerequisites, private-server and spectator boundaries, opt-in capture, moderation, copyright/rights, sponsorship disclosure, and qualified-retained-player attribution. No campaign, creator partnership, spectator/replay feature, capture workflow, private-server challenge kit, or affiliate program is approved.

External links in Research/14 and Research/15 were not opened individually in this pass; the claims remain repository-source-listed with their stated caveats, not independently cross-checked. Research/09 remains deferred and does not authorize testing.

No game source changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 18 — 2027 experiment readiness and measurement contract design

Game repository advanced to `main` at `ca949969718a2d8956d2b64d8e67f91367edcc75`. Recursive tree now contains 41 files: README, two Rojo mappings, two server bootstraps, 19 service modules, and Research/00–16 (17 research documents). Latest commit only indexes Research/16 in Research/00; no gameplay source changed.

Reviewed Research/16, a December 2026 cross-platform data brief with 12 proposed 2027 experiments, retention operating dashboard, monetization order, and cross-platform content funnel. Its platform figures and forecasts are retained with their stated caveats. The generic YouTube CEO source URL is flagged for exact-source resolution before public reuse. External URLs were not opened individually in this GitHub-only pass.

Created `04 - Research/35 - 2027 Experiment Readiness and Measurement Contract Design Only.md`. The document defines server-authoritative qualified-session metrics, retention windows, co-play, creator attribution, purchase conversion, safety denominators, experiment prerequisites, and guardrails. It maps all 12 proposals to missing Afterlife dependencies and marks every one Blocked / Not authorized. It explicitly distinguishes lobby arrival from gameplay activation and platform views from retained players.

Updated Research/22 and Research/33 to the 41-file inventory, and updated the index, dashboard, future ideas, and development log. Research/09 and Research/16 remain planning material only. No tests, Studio, runtime simulations, human playtesting, telemetry rollout, publishing, or deployment occurred. No game source implementation was made. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 19 — 2027 trend intelligence and serial story content architecture

Game repository advanced to `main` at `26d25ae9ab95df2afa58d5583ca7926c89ec6d0a`. Current recursive tree: 42 files — README, two Rojo mappings, two server bootstraps, 19 server service modules, and Research/00–17 (18 research documents). The latest inspected commit updates only Research/14 with December 2026 YouTube creator-discovery findings. No gameplay source changed.

Reviewed Research/17 - 2027 Trend Intelligence Update and Cross-Platform Retention Playbook. It adds a concise cross-platform timeline, Roblox 28-day discovery interpretation, YouTube creator-format findings, TikTok Next 2027 forecast themes, separate platform retention measures, a retention diagnosis matrix, 15 proposed future tests, and monetization sequencing. Research/16 has 12 different proposed experiments; the two lists are distinct proposals, not tests performed. All remain unauthorized.

Created `04 - Research/36 - Serial Story Content Architecture and Retained Audience Design.md`. It defines a truthful one-match/multi-episode content system, parallel role identity series, native YouTube/TikTok adaptations, content version metadata, canon separation, player consent, privacy/rights/moderation rules, and content-to-qualified-retained-player measurement. It explicitly blocks spectator/replay/capture/creator-event promises until product and operations dependencies exist.

Updated repository inventory references in Research/22 and Research/33 to 42 files; updated the research index, dashboard, backlog, and development log. External links in Research/17 and Research/14 were not opened individually in this GitHub-only pass; source claims retain their repository caveats. No tests, Studio, runtime simulations, human playtesting, telemetry rollout, publishing, or deployment occurred. No game source implementation was made. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 20 — Comparable data appendix and evidence quality register

Game repository advanced to `main` at `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`. Current recursive tree contains 43 files: README, two Rojo mappings, two bootstraps, 19 server service modules, and Research/00–18 (19 research documents). The latest inspected commit modifies only Research/11 with data-quality and cross-platform comparability notes; no gameplay source changed.

Reviewed Research/18 - Comparable Data Appendix: Roblox annual DAU/hours table, Replay-specific metrics, third-party Activate/Tubular gaming video views, YouTube official gaming milestones, TikTok MAU/ad-reach caveats, Roblox cohort definitions, and native YouTube/TikTok retention metrics. Its central methodological warning is correct: there is no apples-to-apples cross-platform D1/D7/D30 benchmark. Roblox annual filings, Replay, Creator Hub, YouTube views/watch time, TikTok ad reach/MAU, and third-party estimates must retain their own definitions and populations.

Created `04 - Research/37 - Cross-Platform Evidence Quality and Forecast Confidence Register.md`. It classifies evidence, maps quantitative claims to appropriate use, records unresolved source-audit items, defines forecast confidence discipline, and prevents platform-scale data from becoming an unsupported Afterlife forecast. No linked external pages were opened individually in this GitHub-only pass.

Updated Research/22 and Research/33 inventory references to 43 files, plus the index, dashboard, future ideas, and development log. No tests, A/B tests, Studio, runtime simulations, telemetry rollout, human playtesting, publishing, or deployment occurred. No game source implementation was made. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 21 — MatchPlace composition and post-yield ownership fencing

Re-read the current MatchPlace bootstrap and core match/profile modules at game main `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b`. Created Research/38 with MATCH-005 (ResolveMatch can resume after Destroy and write through cleared `_match`) and DATA-007 (same-JobId reconnect can allow a delayed stale profile mutation to commit before local post-write ownership validation). The document also specifies a design-only MatchPlace dependency graph and correct startup/shutdown ownership sequence.

Reconfirmed that MatchPlaceBootstrap only composes backend, profile data/session, arrival admission, and monetization. RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, and MatchRuntimeService are not constructed there. RewardPolicy and DisconnectPolicy remain unapproved dependencies. The full match lifecycle is therefore not integrated.

Updated MatchService and PlayerDataService API contracts with the new findings, linked Research/38 in the research index, and updated the project dashboard and future ideas. No gameplay source code changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 22 — Competitor intelligence, concept triage, and retention manual

Game repository main advanced to `347d436050b5834de504fba2a28e08b5e93b1f77`. Recursive tree contains 46 tracked files: README, two Rojo mappings, two server bootstraps, 19 service modules, and 22 research documents (Research/00–21). The latest commit changes only Research/00 to index Research/19–21; no gameplay source changed in that commit.

Reviewed:
- Research/19: curated top-50 Roblox experience competitive sample, with core loops, monetization categories, social mechanics, cadence notes, creator coverage, observable retention hooks, confidence labels, and explicit public-data limits.
- Research/20: 100 future game concepts and 100 monetization tactics. Its broad template is useful for ideation but not a ranked roadmap; the generic first-test recipe does not constitute a concept-specific experiment plan. Its suggested top-ten prototypes remain unauthorized.
- Research/21: Roblox D1/D7/D30, YouTube channel/video, and TikTok post/account metric separation; event and cohort instrumentation suggestions remain proposals, not implemented telemetry.

Created `04 - Research/39 - Competitive Landscape and Product Differentiation Design.md`. It compares Afterlife against co-op survival, asymmetric deduction, co-op horror, hazard survival, social sandbox, collection/progression, and competitive mastery clusters. It recommends keeping asymmetric threat agency, survivor interdependence, map-specific identity, fair role continuity, and readable match stories as the product's differentiators. It triages adjacent ideas and filters out high-operations monetization/features from V1 scope.

Updated Research/22 and Research/33 to the 46-file inventory, linked Research/39 in the index, and updated dashboard/backlog/development log. Competitor shop/cadence claims and external sources were not independently live-audited in this GitHub-only pass. No tests, prototypes, Studio, runtime simulations, telemetry rollout, human playtesting, publishing, or deployment occurred. No game source implementation was made. V1 remains incomplete, operationally unverified, and not monetized.


## Latest source-head reconciliation — 2026-12-26

A subsequent game-repository commit advanced main to `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. Its only changed file is `Research/20 - Top 100 Future Viral Roblox Game Concepts and Monetization Experiments.md`; it consolidates the monetization tactic list at exactly 100 numbered entries and moves three guardrails into an always-on note. The recursive tree remains 46 files: 22 research docs, 19 server services, two bootstraps, two Rojo mappings, and README. No gameplay source changed. This is a research-only update; no prototype, test, monetization experiment, or implementation was run or authorized.


## Wave 23 — Map manifest, objective graph, spawn, and interaction contract — 2026-12-26

Reviewed MapLoader and ObjectiveService source at game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. MapLoader blob: `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`; ObjectiveService blob: `6cf58331294e03b98fd484dea1b0fa542c2a438e`.

Created:
- `04 - Research/40 - Map Manifest Objective Graph Spawn Allocation and Trusted Interaction Contract.md`.
- `API Contracts/MapLoader - API Contract v1.md`.

Findings:
- MAP-003: no versioned manifest/fingerprint/schema compatibility boundary.
- MAP-002 refined: current one-spawn minimum cannot substantiate eleven-survivor capacity; resource/shelter folder presence is not content validation.
- OBJ-005 refined: objective graph has no node/edge/fan-in/depth limits or reachability guarantee.
- OBJ-002 refined: RequiredPlayers feasibility is not checked against the admitted eligible roster.
- OBJ-003 refined: failure propagation and alternate/recovery branches are unspecified.
- OBJ-004 refined: final-escape cardinality is unconstrained by map.
- INTERACTION-001: no trusted map interaction adapters are tracked; ObjectiveService explicitly relies on caller-side validation.

Research/40 defines versioned manifest fields, spawn capacity/allocation, draft graph guardrails, roster binding, failure semantics, resource/shelter contracts, trusted interaction requirements, and future evidence gates. Proposed graph ceilings are not approved or measured. No game source, map assets, code, or validator changed or was created. No tests, Studio, runtime simulations, telemetry rollout, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 24 — Role-history saga ownership and recovery design — 2026-12-26

Reviewed current RoleHistoryStore and RoleService source on game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b` (RoleHistoryStore blob `7115464b6ed993e3a9017a5c3a8e4db6b6771857`; RoleService blob `4066f18cebda284f7454a3d0e035ac3d2450052f`).

Created Research/41 and API Contracts/RoleHistoryStore - API Contract v1.

Refined findings:
- ROLE-005: Retryable claim replacement is not uniquely fenced; a stale worker may finalize a successor claim if the same UserId is selected again. Require ClaimToken + ClaimGeneration in every transition.
- ROLE-006: Pending claims are caller-driven; no independent discovery/reconciliation owner exists.
- ROLE-002: RemoveAsync deletes the only durable terminal MatchId selection reservation; preserve a terminal marker/uniqueness proof.
- ROLE-008: malformed user history is silently normalized to defaults; require strict schema validation and quarantine/repair.
- ROLE-009: GetSnapshot retry continuations do not recheck service destruction after yielding.

The design specifies crash-point recovery, durable record schema, token-fenced CAS transitions, retention, corruption repair, and shutdown behavior. No game source changed. No DataStore operations, tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, not fully integrated, operationally unverified, and not monetized.


## Wave 25 — Transfer retry ownership and monotonic arrival design — 2026-12-26

Reviewed MatchBackend (`d4d8e581b1ebe3cde596a06b159c9cc747c73732`), MatchCoordinator (`f920868092cd3fde3b323773463f258792b4d814`), and MatchArrivalService (`d1b75d94b0f9542351466e307cba886d647515c4`) on game main `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`.

Created Research/42 and API Contracts/MatchBackend Transfer Recovery - API Contract v1.

New finding TRANSFER-007: TeleportAsync error handling can set overall State to Pending based only on matching StartToken, without checking whether the record has already reached Completed. Refined TRANSFER-002/003/006 and ARRIVAL-002: retry claims require unique token/generation; per-attempt dispatch outcomes must be separated from transfer state; Arrived/Completed evidence is monotonic; ambiguous TeleportAsync outcomes require reconciliation; recovery discovery must survive process restart; and delayed admission workers need post-yield generation checks.

No source code changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 26 — Shared Survivor systems and map-specific Threat architecture — 2026-12-26

Reviewed the current game README and DisconnectPolicy design contract. The README confirms the initial server foundation does not include inventory, resources, crafting, shelters, day/night, map-specific Threat abilities, or progression, and that MatchPlace gameplay composition remains incomplete.

Created Research/43 and API Contracts/Shared Gameplay Domain - API Contract v1. The design defines match-scoped ownership boundaries for PlayerCondition, Inventory, ResourceNodes, Crafting, Shelter, Environment, ThreatController, and trusted Objective adapters. It specifies idempotent resource/crafting/construction transactions, server-authoritative client intent boundaries, map-specific Threat capability separation, and strict separation between temporary match state, persistent profiles, and reward settlement.

No source code, assets, UI, catalogs, or abilities were implemented. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. All balance and policy decisions remain unresolved. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 53 — Roblox Creator engineering, animation, UI/HUD, and mechanics research — 2026-12-26

Reconciled game main at `fae4bcc9d73f7430225e8618cb3d889e950fb9b0` and vault through Wave 52. The game tree contains 59 tracked files, including Research/33 and Research/34. The game field guide already covers broad Creator Hub engineering and presentation; the vault had progressed through Research/70, so this wave extends rather than restarts existing work.

Integrated the already-authored Research/71–72 client blueprint and traceability matrix, added a descriptive-path Luau engineering reference and Research/73–75, and created two API contracts. Research/71 maps the player journey to remote families, authorization, snapshots, failure states, HUD, privacy, mobile, and accessibility. Research/72 maps client surfaces to remote/action authority and release gates. The descriptive-path Luau reference expands runtime, remote semantics, physics ownership, streaming, Rojo boundaries, and performance. Research/73 covers rig/Animator production, priority/blending, markers, IK, movement, camera, audio, and asset permissions. Research/74 covers responsive layout, mobile safe/thumb zones, semantic input, HUD hierarchy, revisions, accessibility, and localization. Research/75 connects Survivor/Threat loops, mechanic design cards, telegraphs, counterplay, map readability, onboarding, and game feel.

Updated index, dashboard, matrix, evidence ledger, future ideas, and client protocol contract. Official Creator Docs blob SHAs are recorded in the new references.

No game source code, client mapping, UI, HUD, remotes, input bindings, animations, camera, audio, maps, or gameplay modules were implemented. No tests, Studio, visual validation, runtime simulation, publishing, deployment, monetization setup, or human playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Cross-repository Roblox Creator research reconciliation — 2026-12-26

Rechecked the latest game main commit `fae4bcc9d73f7430225e8618cb3d889e950fb9b0` and its 73-file tree. The game repository already contains project-specific production bibles: Research/35 (client/UI/HUD), Research/36 (animation/audio/VFX), Research/37 (gameplay mechanics/system contracts), Research/38 (code audit/risk register), plus a descriptive-path Roblox Production Engineering Deep Reference and Core Server Source Audit Pass 1. Research/23 and Research/24 contain 1,030 visual and 1,020 audio idea prompts. These are not approved assets or validated design outcomes.

Created vault Research/76 to catalog and map these sources to Research/71–75 and existing vault architecture. Updated index, dashboard, source-to-runtime matrix, evidence ledger, future ideas, and development log. No game source code changed; no client mapping, UI, HUD, animations, audio, VFX, or gameplay systems were implemented. No tests, Studio, visual validation, runtime simulation, publishing, deployment, monetization setup, or playtesting occurred.


## Wave 54 — Lobby snapshot, map vote, and client projection contract review — 2026-12-26

Reviewed LobbyService, MapVoteService, LobbyPolicy, MultiplayerConfig, and WaitingRoomServer. Created Research/73 and API Contracts/AFTERLIFE Lobby Snapshot and Map Vote Projection Contract. Captured lobby snapshot/member shapes and map-vote snapshot/finalization shapes. Findings PROJ-001–PROJ-010 cover lobby revision not changing on CastVote, missing vote count/lifecycle notifications, delayed finalization without push event, GetMapVote as current aggregate query, mixed os.clock/os.time/server-monotonic timestamp domains, NoVotes terminal behavior, response shape drift, and provisional rate defaults.

No game source, remote, schema, client UI, Rojo mapping, configuration, or platform setting changed. No tests, Studio, runtime simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decision was approved. V1 remains incomplete, operationally unverified, and not monetized.


## Wave 55 — Trend, visual/audio, retention, and competitive evidence reconciliation — 2026-12-26

Reviewed vault Wave 55 additions Research/74–79 and reconciled them with game main Research/39–47. The vault now has separate 1,000-entry visual and audio prompt banks, a cross-platform trend timeline, retention metrics/playbook, 2026 signal update, and AFTERLIFE-specific prioritization. The game repository's Research/23–24 report 1,030 visual and 1,020 audio prompts; these are separate inventories and require deduplication before merging. Game Research/46 adds cohort measurement and ethical retention; Research/47 completes a rank-50 Half Ragdoll profile. Research/44 has two distinct filenames sharing the numeric prefix.

Latest game main checkpoint recorded: `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6` (81 tracked files; 57 Research docs; 19 server services; no client/shared source). No gameplay source, UI, animations, audio, VFX, monetization configuration, or assets were implemented. No tests, Studio, runtime simulations, publishing, deployment, or playtesting occurred.
