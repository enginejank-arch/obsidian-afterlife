# MatchPlaceBootstrap — Composition and Shutdown Contract

Version: 1.0
Status: Proposed architecture contract — implementation not authorized
Module: `src/match/MatchPlaceBootstrap.server.lua`
Owner: MatchPlace composition root
Related: [[MatchService - API Contract..]], [[MatchService Lifecycle, Settlement, and Runtime Ownership Review]], [[MatchPlace Bootstrap Composition and Shutdown Contract Design]]

---

## 1. Purpose

The MatchPlace bootstrap is the sole composition root for one reserved match server. It constructs the transfer, profile, match-domain, reward, monetization, and runtime services; starts listeners in dependency-safe order; and owns aggregate shutdown.

It must not own business rules belonging to MatchService, RoleService, ObjectiveService, RewardService, PlayerDataService, or MatchBackend.

## 2. Required dependency inputs

### Platform services
- Players
- ServerScriptService
- ServerStorage
- Workspace
- HttpService
- TeleportService
- DataStoreService
- MarketplaceService

### Configuration
- Validated MultiplayerConfig
- Published distinct LobbyPlaceId and MatchPlaceId
- Reserved private server identity
- Expected universe/game identity

### Server-owned policies
- Approved RewardPolicy implementing `CalculateMatchReward(userId, role, outcome, immutableMatchSnapshot)`
- Approved DisconnectPolicy implementing the phase-aware disconnect contract

Policy modules are mandatory inputs, not placeholders to be guessed.

## 3. Construction contract

Construct dependencies before consumers:
- MatchBackend before MatchArrivalService.
- PlayerDataService before PlayerProfileSessionService, MonetizationService, and RewardService.
- MatchArrivalService before PlayerProfileSessionService and MatchRuntimeService.
- RoleHistoryStore before RoleService.
- RoleService and MapLoader before ObjectiveService.
- ObjectiveService, RoleService, MapLoader, and RewardService before MatchService.
- MatchArrivalService, PlayerProfileSessionService, and MatchService before MatchRuntimeService.

If any mandatory dependency is absent or invalid, fail startup closed.

## 4. Startup contract

Start listeners in this order:
1. PlayerProfileSessionService.
2. MonetizationService.
3. MatchRuntimeService.
4. MatchArrivalService last.

MatchArrivalService can emit RosterCompleted and PlayerAdmitted while handling players already in the server. All subscribers must be connected before its Start call.

## 5. Shutdown contract

- Stop new admission and match startup before destroying dependencies.
- Invalidate MatchRuntimeService and MatchService operation generations.
- Hand pending durable settlement to its recovery owner.
- Apply one bootstrap-owned deadline.
- Destroy consumers before their dependencies.
- Record per-service cleanup results and unresolved durable work.
- Destroy MatchArrivalService only after its profile/runtime listeners are disconnected.
- Destroy PlayerDataService only after profile-session and reward consumers have stopped.
- Never convert a local Destroy success into a claim that durable transfer or reward recovery succeeded.

## 6. Error reporting

Every owned service must report a structured result:
- ServiceName
- CleanupAttempted
- CleanupSucceeded
- RetryableFailure
- UnresolvedWorkCount
- SanitizedFailureCode

The bootstrap must not silently discard pcall failures or report complete shutdown while cleanup outcomes are unknown.

## 7. Current blockers

- Published PlaceIds are still zero sentinels.
- RewardPolicy is absent/unapproved.
- DisconnectPolicy is absent/unapproved.
- Production map assets are absent.
- Objective adapters and phase authorization are absent.
- MatchService/MatchRuntimeService need lifecycle generation fencing.
- Durable settlement recovery and cleanup accounting remain design blockers.

## 8. Status semantics

Designed does not mean source-authored. Source-authored does not mean integrated. Integrated does not mean platform-configured, operationally observed, or verified. No tests or runtime verification were performed under the current directive.
