# AFTERLIFE — Current Static Review Findings

Review date: 2026-12-26
Source: GitHub game repository `enginejank-arch/Afterlife` and vault branch `research/phase-1-foundation`.
Review mode: Read-only source inspection plus authored source/document updates.
No tests, scripts, Studio sessions, runtime simulations, or human playtests were run.

## Status vocabulary

- **Authored:** source or design text exists in GitHub.
- **Static-reviewed:** source was read without execution.
- **Integrated:** instantiated and connected by the relevant runtime bootstrap.
- **Platform-configured:** required Creator Dashboard settings have been applied.
- **Operationally observed:** live Roblox behavior has been observed.
- **Unverified:** no permitted runtime evidence exists.

A committed module is not automatically integrated, operational, or production-ready.

## Confirmed source inventory

The current game repository includes:
- LobbyPolicy, LobbyService, MapVoteService, WaitingRoomServer.
- MatchBackend, MatchCoordinator, MatchArrivalService.
- RoleHistoryStore, RoleService.
- PlayerDataService, PlayerProfileSessionService.
- MonetizationService and empty MonetizationCatalog.
- MapLoader, ObjectiveService, MatchService, MatchRuntimeService, RewardService.
- WaitingRoom and MatchPlace bootstrap scripts.
- Rojo project manifests for the two-place source layout.

## New source changes in this review wave

### PlayerDataService owned-session guard

Finding: economy mutations previously called the general DataStore UpdateAsync path without requiring the local server to own the active player profile lease.

Changed `src/server/Services/PlayerDataService.lua`:
- Added `_updateOwnedSession(userId, transform)`.
- Requires a currently loaded local profile and the same Player instance still in the server.
- Rechecks `SessionLock.JobId` and non-expired `SessionLock.ExpiresAt` inside the UpdateAsync transform.
- Rejects expired/lost leases with `SessionLost`.
- Routes GrantRewardTransaction, GrantPurchase, SpendCurrency, and EquipCosmetic through the guarded mutation path.

Reason: a server without the current profile lease must not grant rewards, grant purchases, spend currency, or change equipment against another server's profile session.

Scope note: this is a source-level correction. It has not been executed in Roblox under the no-testing directive.

### Objective interaction ledger bounds

Finding: ObjectiveService retained every processed interaction identifier in an unbounded table, and identifiers were global to an objective rather than namespaced by player.

Changed `src/server/Services/ObjectiveService.lua`:
- Interaction identifiers are now stored per UserId.
- Repeated IDs from one player are rejected without suppressing another player's same local identifier.
- Limit: 256 IDs per player per objective.
- Limit: 1,024 IDs total per objective.
- Full ledger rejects further progress with `InteractionLedgerFull`; it does not silently forget prior IDs and re-open replay.

Reason: bounded memory and correct per-player idempotency. The world adapter must still generate server-owned IDs and validate the actual interaction before calling ObjectiveService.

## Critical integration blockers

### 1. MatchPlace runtime is not wired

`src/match/MatchPlaceBootstrap.server.lua` currently constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, and MonetizationService. It starts profile sessions, receipts, and arrival admission.

It does not construct:
- RoleHistoryStore.
- RoleService.
- MapLoader.
- ObjectiveService.
- RewardService.
- MatchService.
- MatchRuntimeService.

Therefore a complete match is not started by the current MatchPlace bootstrap. The presence of MatchRuntimeService source is not equivalent to runtime integration.

### 2. Required dependencies are missing

- RewardService requires a RewardPolicy, but no RewardPolicy module exists in the current source tree.
- MatchService requires an explicit DisconnectPolicy function; no approved production policy is authored.
- MatchRuntimeService depends on all of the above and cannot be safely wired until these dependencies are specified.
- Return-to-lobby orchestration and private-group continuity are not present.

### 3. Map assets are absent

The source tree has no authored map models or ObjectiveDefinitions. MapLoader's template schema expects:
- `ServerStorage/AfterlifeMaps/ForgottenValley`
- `ServerStorage/AfterlifeMaps/HollowForest`
- SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns, and ShelterZones folders/parts.

MapLoader keeps these metadata objects in ServerStorage and strips their clones from Workspace. This is a useful security boundary, but it does not create actual maps or spawn logic.

### 4. Objective interaction adapters are absent

ObjectiveService is an internal state module, not a complete gameplay interaction system. It expects a trusted server adapter to validate:
- Current match phase and objective state.
- Distance and interaction range.
- Line of sight and obstruction.
- Tool/item requirements.
- Interaction duration and cancellation.
- Player alive/downed/captured state.
- Role eligibility and map-specific rules.
- Cooldown and server-generated interaction identity.

Do not expose UpdateProgress directly as a client RemoteEvent contract.

### 5. Monetization is not operational

- MonetizationCatalog is intentionally empty.
- No published product/pass IDs exist in the code.
- Purchase UI and entitlement application are not complete.
- No approved reward formulas or catalog benefits exist.
- ProcessReceipt source exists, but no actual monetized product is configured.

### 6. Place configuration blocks startup

MultiplayerConfig retains zero PlaceId sentinels. Both IDs must be supplied from the published Roblox experience and differ. Creator Dashboard place access control and reserved-server restrictions also remain platform configuration tasks.

### 7. Gameplay systems remain missing

- Survivor movement and character integration.
- Warden movement, attacks, sensing, traps, and ability economy.
- Disaster Controller powers, flood/weather simulation, and counterplay.
- Resource nodes, inventory, equipment, crafting, storage, and item drops.
- Temporary shelter construction, defenses, durability, and repairs.
- Persistent personal homes, permissions, placement persistence, and visits.
- Day/night and approved Blackout rules.
- Exact map-specific win conditions, rescue, capture, incapacitation, and disconnect outcomes.
- Client UI, mobile/PC/controller input, accessibility, audio, and visual integration.
- Moderation, admin/support, telemetry dashboards, alerting, and incident response.

## Recommended next work — blockers do not stop parallel design

1. Approve RewardPolicy inputs and role parity; author policy contract before code.
2. Specify disconnect/rejoin behavior and author DisconnectPolicy contract.
3. Design MatchPlace bootstrap dependency graph and shutdown order.
4. Author map asset manifests and objective definition catalogs for both maps.
5. Define objective interaction adapter contract and server-side interaction proof.
6. Specify inventory/resource/crafting transaction ownership.
7. Define home persistence model and placement constraints.
8. Define analytics event ownership and operational alerts.
9. Continue Roblox and TikTok growth research in the dedicated strategy page.
10. Keep PlaceIds and product IDs as explicit owner/platform inputs; never invent them.

## No-testing compliance

No tests were added or executed. No runtime verification is claimed. The work above is source authoring, documentation, and static review only.
