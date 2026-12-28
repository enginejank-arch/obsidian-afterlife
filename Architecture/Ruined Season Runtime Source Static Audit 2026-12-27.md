# Ruined Season Runtime Source Static Audit

**Review date:** 27 December 2026  
**Scope:** All 21 tracked runtime Lua/Luau modules under Project 001 Source Code/src.  
**Method:** GitHub source fetch, static text inspection, dependency/import scan and targeted line-level checks.  
**Status:** Bounded static source review; not syntax validation, execution, test, Studio or production verification.  
**Authority:** OD-001 through OD-064; current owner status 0 Pending / 64 Approved / 0 Rejected.

## 1. Runtime source inventory reviewed

All 21 runtime modules were fetched in this pass:

### Match-place and bootstrap
- `src/match/MatchPlaceBootstrap.server.lua`
- `src/server/WaitingRoomBootstrap.server.lua`

### Lobby, admission, voting and transfer
- `src/server/Services/LobbyPolicy.lua`
- `src/server/Services/LobbyService.lua`
- `src/server/Services/MapVoteService.lua`
- `src/server/Services/MatchArrivalService.lua`
- `src/server/Services/MatchBackend.lua`
- `src/server/Services/MatchCoordinator.lua`
- `src/server/Services/MultiplayerConfig.lua`
- `src/server/Services/WaitingRoomServer.lua`

### Match, map, objectives and roles
- `src/server/Services/MapLoader.lua`
- `src/server/Services/MatchRuntimeService.lua`
- `src/server/Services/MatchService.lua`
- `src/server/Services/ObjectiveService.lua`
- `src/server/Services/RoleHistoryStore.lua`
- `src/server/Services/RoleService.lua`

### Persistence, rewards and monetization
- `src/server/Services/PlayerDataService.lua`
- `src/server/Services/PlayerProfileSessionService.lua`
- `src/server/Services/RewardService.lua`
- `src/server/Services/MonetizationCatalog.lua`
- `src/server/Services/MonetizationService.lua`

The tracked source tree also contains 36 prototype Lua/Luau modules. The prototype catalog and source authority identify them as `prototype_not_runtime_integrated`; they are not counted as production runtime systems.

## 2. Confirmed P0 blockers

### P0-A — OD-064 1v1 admission (original baseline; source floor subsequently updated)

- `LobbyPolicy.lua:7` sets `MIN_PLAYERS = 8`; `CanStart` rejects a count below this threshold at line 157.
- `MultiplayerConfig.lua:6–8` sets `MinimumPlayers = 8`, `PreferredPlayers = 10`, `MaximumPlayers = 12`; line 106 hard-validates those exact values.
- `LobbyService.lua:442` delegates StartLobby readiness to `LobbyPolicy.CanStart`.
- `MatchService.lua:127–128` validates the incoming roster against the same 8–12 config.

**Effect:** the approved minimum of exactly one Survivor plus one human controller cannot pass the current lobby and match admission rules. The 8–12 values are legacy source behavior, not approved V1 population policy. OD-060 remains pending for larger population sizes and role ratios.

### P0-B — only two map IDs are accepted in runtime

- `LobbyPolicy.lua:84–85` and `LobbyService.lua:424–425` accept only ForgottenValley and HollowForest.
- `MapVoteService.lua:9–10` defines only those two maps; its counts and tie resolution enumerate only those IDs.
- `MatchService.lua:9–10` validates only those two IDs.
- `MapLoader.lua:9–10` allows only those two IDs.
- `ObjectiveService.lua:119` validates only those two IDs.
- `RoleService.lua:10–11` maps only ForgottenValley to DisasterController and HollowForest to Warden.

**Effect:** the three additional OD-063 maps (Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker, Cinderline Ridge/Wildfire) cannot be selected, admitted, loaded, assigned a threat role or initialized for objectives. The map manifests are design-only and do not alter this runtime fact.

### P0-C — MatchPlace bootstrap does not compose the gameplay runtime

`MatchPlaceBootstrap.server.lua` constructs and starts MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not construct/start the existing MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService, nor a complete dependency graph connecting them.

**Effect:** transfer arrival/profile admission exists as a partial foundation, but it is not a complete playable match composition. A successful arrival is not proof that roles, maps, objectives, threat control, match outcomes and rewards are running.

### P0-D — profile lease fencing remains incomplete

`PlayerDataService.lua` uses the persisted `AFTERLIFE_PlayerProfiles_v1` store and a session lock containing JobId and expiry. The reviewed implementation does not establish the proposed LeaseToken/LeaseGeneration fencing protocol or a single ordered per-user mutation queue. `PlayerProfileSessionService` coordinates lifecycle admission and release but does not add the missing fencing token semantics.

**Effect:** cross-server stale-writer and ambiguous mutation/recovery risks remain. The legacy DataStore identifier is intentionally preserved; do not rename without a staged migration.

### P0-E — match-record ownership and durable outcome pipeline are incomplete

- `MatchBackend.lua` directly owns DataStore operations; the proposed MatchRecordRepository separate-writer boundary is not implemented.
- `RewardService.lua` orchestrates idempotent per-player grants through PlayerDataService and an injected RewardPolicy, but no complete immutable MatchResult → RewardPlan → per-player GrantDeliveryLedger → ReturnLedger pipeline is composed in MatchPlace.
- The MatchPlace bootstrap does not start the full match/reward/outcome graph.

**Effect:** durable match ownership, ambiguous-write recovery, individual escape outcomes, reward delivery after disconnect and safe return are not release-verified.

## 3. P1 readiness gaps and positive findings

### Monetization foundation exists, catalog is empty

- `MonetizationService.lua` implements a single ProcessReceipt owner and server-side gamepass checks.
- `MonetizationCatalog.lua` deliberately contains empty DeveloperProducts and GamePasses tables until real Creator Hub product IDs exist.

**Interpretation:** receipt code exists, but monetization is not operationally configured. No real product IDs, prices, grants, catalog review, refund/support or production receipt evidence is present.

### Role-history persistence has a useful atomic foundation

`RoleHistoryStore.lua` uses DataStore GetAsync/UpdateAsync and a compare-and-commit pattern for role selection. It retains `AFTERLIFE_RoleHistory_v1` as a legacy DataStore identifier. This is a useful implemented subsystem, not evidence that all profile persistence and match lifecycle concerns are solved.

### Waiting-room boundary has server-side controls

`WaitingRoomServer.lua` creates/validates RemoteFunction and RemoteEvent endpoints and delegates to server services. Full client UI/shared runtime, device behavior and negative-case testing remain unverified.

### Client/shared runtime and production assets remain absent

The 36 Lua/Luau prototypes are explicitly not runtime integrated. The tracked tree contains 38 SVG concept sources and 13 animation pack notes, not finished rigged/imported animation, production character models, binary audio or fully authored runtime maps.

## 4. Required implementation sequence (proposal; no implementation authorized here)

1. Reconcile OD-064's 1+1 minimum into LobbyPolicy, MultiplayerConfig validation, LobbyService admission and MatchService roster checks. Keep OD-060 larger population parameters pending.
2. Add all five OD-063 MapIds atomically across LobbyService, LobbyPolicy, MapVoteService, MatchService, MapLoader, ObjectiveService and RoleService; add the separate disaster-controller anchor/command contract rather than assuming an embodied ThreatSpawn.
3. Complete MatchPlace composition and dependency lifecycle: construct, inject, start and shut down MatchRuntimeService, MatchService, role/map/objective/threat/outcome/reward services in a deterministic order.
4. Complete profile lease fencing, ordered per-user mutations, durable match-record ownership, ambiguous-write recovery, immutable results, per-player reward delivery and return ledgers.
5. Only then execute automated and Studio validation under separate authorization, with exact code commit, manifest revision, build, configuration, scenario and evidence.
6. Keep G9 human playtest closed until G1–G8 are complete, separately verified and explicitly opened by the owner.

## 5. Evidence boundaries

- All 21 runtime source modules were fetched and statically inspected at bounded level.
- No Luau parser, formatter, type checker, unit test, integration test, Roblox Studio session, live server, multiplayer test, monetization receipt, player test or deployment was run.
- The 36 prototype modules were not individually reviewed in this pass.
- The 38 SVG concept sources were checked for pack-note path references, not visual quality, licensing, rigging or runtime use.
- No source code, manifests, product IDs, owner decisions or runtime behavior were changed.
- This audit is evidence for the Implementation Traceability Matrix and V1 Release Gate, not a claim of runtime readiness.


## Owner decision provenance update

The final owner register commit fe043ed289061c72db05f0d3275eed66f3290dfb explicitly records OD-001 through OD-064 as Approved. OD-060/061/062 approvals are documented in the canonical register and supported by the approved art-direction and material-standard migration records. Earlier 62/2 status statements are superseded historical snapshots. This does not change any source-level blocker or release gate.


## Final owner approval provenance

The final owner register commit fe043ed289061c72db05f0d3275eed66f3290dfb explicitly records OD-001 through OD-064 as Approved. OD-060/061/062 approvals are detailed in the register and corroborated by the OD-060–OD-062 migration report, approved Art Direction Bible and split material standards. Earlier 62/2 status statements are superseded historical snapshots. This does not change any source-level blocker or release gate.


## Post-baseline source implementation update — OD-064 lobby floor — 27 December 2026

The canonical vault source changed after the static baseline above. The approved lobby admission floor is now represented in source:
- `MultiplayerConfig.lua`: `MinimumPlayers = 2`; validation enforces the approved floor while checking provisional preferred/maximum values relationally.
- `LobbyPolicy.lua`: `MIN_PLAYERS = 2`, `MIN_CAPACITY = 2`; limits now derive from MultiplayerConfig instead of duplicating constants.
- Consumers confirmed by static inspection: LobbyService calls LobbyPolicy.CanStart; MatchBackend, MatchService and RoleService compare roster size against Config.MinimumPlayers/MaximumPlayers.

Related API contracts and the implementation traceability matrix were updated. The original eight-player finding remains historical evidence of the pre-change state. This update does not close five-map support, full MatchPlace composition, profile fencing, durable results/rewards/returns or runtime readiness.

**Verification boundary:** no Luau parser/type checker, automated tests, Studio session, live server, DataStore/TeleportService exercise or human playtest was run. This is a static source/documentation update only.


## P0-A Phase A repository extraction update — 27 December 2026

The canonical source now includes `MatchRecordRepository.lua`; both place bootstraps construct/inject it. MatchBackend no longer obtains the transfer DataStore, constructs `L_<LobbyId>`, or invokes GetAsync/UpdateAsync directly. The repository owns those operations and serializes same-LobbyId reads/writes in each process. The legacy store/key/schema and public MatchBackend facade are preserved.

This does not close P0-A. MatchBackend still supplies transform callbacks; named repository transition methods, ordered retry, RecordRevision, exact TeleportOptions attempt correlation, monotonic per-player transfer state, LaunchUnknown recovery, partial-arrival handling and restart reconciliation remain incomplete. No parser, tests, Studio or live DataStore/TeleportService validation was run.


## Cross-branch admission and lifecycle revalidation — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

**Evidence correction / branch attribution:** this follow-on fetched enginejank-arch/Afterlife default branch main at source baseline e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708 and found LobbyPolicy MIN_PLAYERS=8, MultiplayerConfig MinimumPlayers=8/PreferredPlayers=10/MaximumPlayers=12, and LobbyService/MapVoteService restricted to ForgottenValley/HollowForest. The approved two-player floor and social 1–24 capacity are present on the separate draft branch codex/rs-matchmaking-matchplace-implementation-v4, not proven merged into main by this audit. PR #14's five-map MatchPlace branch independently has MinimumPlayers=2 while retaining LobbyPolicy's 8-player floor and two-map lobby allowlists. These are separate branch snapshots; do not label the floor change as default-main implementation until a merge is verified.

PR #14 now provides a substantial MatchPlace construction graph but remains draft, diverged from main and separate from results/return/shutdown stacks. All five map catalog entries are still DesignOnly/RuntimeReady=false. The new lifecycle report is the current branch-aware follow-on; older findings remain historical evidence.
