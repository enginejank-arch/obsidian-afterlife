Ruined Season — WaitingRoomBootstrap API Contract

Module: WaitingRoomBootstrap.server.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: MultiplayerConfig.lua, LobbyPolicy.lua, LobbyService.lua, MapVoteService.lua, PlayerDataService.lua, PlayerProfileSessionService.lua, MonetizationService.lua, MatchRecordRepository.lua, MatchBackend.lua, MatchCoordinator.lua, WaitingRoomServer.lua

---

1. Purpose

"WaitingRoomBootstrap.server.lua" is the server startup entry point for the Waiting Room multiplayer foundation.

It constructs, validates, connects, starts, and shuts down the server-side lobby system.

Its responsibilities are:

- Constructing shared dependencies.
- Creating exactly one LobbyService instance.
- Creating exactly one MatchBackend instance.
- Creating exactly one MatchCoordinator instance.
- Creating exactly one WaitingRoomServer instance.
- Injecting dependencies.
- Starting the adapter.
- Managing initialization failures.
- Managing server shutdown.
- Destroying shared services in the correct order.

The bootstrap must not contain lobby business logic, matchmaking algorithms, or transfer backend implementation.

---

2. Required Module Layout

Expected Roblox Studio layout:

"ServerScriptService"

- "WaitingRoomBootstrap.server.lua"
- "LobbyPolicy.lua"
- "LobbyService.lua"
- "MatchCoordinator.lua"
- "MatchBackend.lua"
- "WaitingRoomServer.lua"

The exact folder structure may change if the project later adopts dedicated folders or ModuleScripts.

Module paths must be finalized before implementation.

---

3. Ownership

The bootstrap owns the lifecycle of the shared server-side instances it constructs.

It is responsible for:

- Constructing services once.
- Passing the same instances to all consumers.
- Starting dependent systems in the correct order.
- Preventing duplicate initialization.
- Cleaning up after failed startup.
- Performing explicit shutdown.

It must not:

- Duplicate LobbyService.
- Duplicate MatchCoordinator.
- Create separate service instances inside WaitingRoomServer.
- Use "_G" as a dependency container.
- Directly modify private service state.
- Launch reserved servers itself.

---

4. Initialization Order

The intended construction sequence is:

1. Load and validate required ModuleScripts and MultiplayerConfig.
2. Load LobbyPolicy and validate the shared configuration.
3. Construct one LobbyService.
4. Construct one MapVoteService using the shared LobbyService.
5. Construct one PlayerDataService.
6. Construct and start one PlayerProfileSessionService using that PlayerDataService.
7. Construct and start one MonetizationService using the shared profile/economy dependencies.
8. Construct one MatchRecordRepository using DataStoreService and the preserved transfer store/key/schema.
9. Construct one MatchBackend with that repository injected.
10. Construct one MatchCoordinator using the shared LobbyService and backend.
11. Construct one WaitingRoomServer using the same LobbyService, MatchCoordinator, MapVoteService and ProfileSessionService.
12. Initialize the WaitingRoomServer.
13. Register shutdown handling.

No client-facing remote operation may be accepted before initialization succeeds.

The exact dependency constructors must match their finalized contracts.

---

5. Shared Dependencies

The bootstrap must provide consistent dependencies.

Expected shared dependencies include:

- "Players"
- "ReplicatedStorage"
- "HttpService"
- A validated server clock.
- Configuration.
- Logging facilities where required.

If a clock is supplied, it must be validated and shared consistently.

A service must not silently substitute a different clock when a shared clock is required.

Configuration values must be validated before the system starts.

---

6. Service Construction

LobbyPolicy

Load the policy module once.

It must be the authoritative source for:

- Minimum players: 2 (one Survivor + one human-controlled Threat Controller; owner-approved floor).
- Preferred players: 10 (provisional, not owner-approved).
- Maximum players: 12 (provisional technical ceiling; final maximum TBD).
- Allowed lobby capacity: 2–12 under the current provisional ceiling.
- Allowed privacy values: Public and Private.

LobbyService

Construct exactly one instance.

The same instance must be passed to:

- MatchCoordinator.
- WaitingRoomServer.

The bootstrap owns its lifecycle.

MatchBackend

Construct exactly one backend instance.

It must provide the documented preparation, reconciliation, and transfer operations.

Important: A placeholder backend is not production-ready.

If MatchBackend is not operational, the bootstrap must not claim that matchmaking or transfers are operational.

MatchCoordinator

Construct exactly one instance using:

- The shared LobbyService.
- The shared MatchBackend.
- Validated shared configuration and clock.

WaitingRoomServer

Construct exactly one instance using:

- The shared LobbyService.
- The shared MatchCoordinator.
- Roblox service dependencies.
- Validated configuration.

---

7. Initialization Failure Handling

If any construction or startup operation fails:

1. Stop initialization.
2. Do not expose partially initialized remotes.
3. Prevent new lobby requests.
4. Destroy successfully constructed instances in reverse dependency order.
5. Preserve any durable backend transfer records.
6. Log the internal failure safely.
7. Do not expose sensitive backend details to clients.

Cleanup must be safe even when only some instances were successfully constructed.

The bootstrap must not report successful initialization if any required component failed.

---

8. Shutdown

The bootstrap must explicitly manage shutdown.

Expected order:

1. Stop accepting new client requests through WaitingRoomServer.
2. Disconnect adapter-owned listeners and notifications.
3. Stop new coordinator operations.
4. Preserve pending transfer and reconciliation state.
5. Destroy MatchCoordinator.
6. Destroy LobbyService.
7. Release remaining bootstrap-owned resources.

The backend must preserve durable records needed to reconcile outstanding transfers after shutdown or server restart.

Shutdown must not falsely complete pending transfers.

---

9. Duplicate Initialization Protection

The bootstrap must prevent multiple active copies from creating duplicate systems.

Requirements:

- Detect duplicate initialization.
- Avoid duplicate remote connections.
- Avoid duplicate notification listeners.
- Avoid duplicate service instances.
- Fail clearly when initialization is already active.

Do not rely on "_G" for instance sharing or lifecycle management.

---

10. Configuration

Configuration must be centralized and validated.

Expected configuration areas:

- Lobby capacity limits.
- Start player minimum.
- Preferred player count.
- Maximum player count.
- Rate limits.
- Invitation expiration.
- Cleanup retry limits.
- Reconciliation retry policy.
- Logging settings.
- Match destination PlaceId.

The actual Roblox PlaceIds must be supplied from the published experience configuration.

Never invent production PlaceIds.

Reserved-server credentials must not be stored in public configuration or exposed to clients.

---

11. Security Requirements

The bootstrap must ensure:

- Server-only module execution.
- Server-authoritative service construction.
- No client access to secret tokens.
- No public exposure of reserved server credentials.
- No trust in client-provided roster or lobby state.
- No use of "_G" for sensitive service references.
- No duplicate backend launch ownership.

All client requests must pass through WaitingRoomServer.

---

12. Testing Requirements

Test at minimum:

- Required module loading.
- Missing module failure.
- Dependency validation.
- Single LobbyService construction.
- Single MatchBackend construction.
- Single MatchCoordinator construction.
- Single WaitingRoomServer construction.
- Shared instance identity.
- Initialization ordering.
- Duplicate initialization rejection.
- Partial startup failure cleanup.
- Remote registration only after successful initialization.
- Shutdown ordering.
- Pending transfer preservation.
- Backend reconciliation after restart.
- No duplicate remote listeners.
- No secret exposure.
- No false operational status when backend is a placeholder.

---

13. Implementation Status

- [x] API contract documented.
- [ ] Module paths finalized.
- [ ] Constructors finalized.
- [ ] Configuration schema finalized.
- [ ] Bootstrap script authored.
- [ ] Shared instance identity tested.
- [ ] Startup failure cleanup tested.
- [ ] Shutdown lifecycle tested.
- [ ] Duplicate initialization tested.
- [ ] Backend operational readiness verified.
- [ ] Approved for use.

Important: This contract documents the intended bootstrap architecture. It does not claim that the bootstrap or its dependencies have been implemented, compiled, or tested in Roblox Studio.

---

Ruined Season — Multiplayer Foundation

---

## MapVoteService and profile-session bootstrap dependency reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current WaitingRoomBootstrap constructs MapVoteService and PlayerProfileSessionService in addition to LobbyService, PlayerDataService, MonetizationService, MatchBackend, MatchCoordinator and WaitingRoomServer. It passes Config.ReadinessPolicy to LobbyService, starts PlayerProfileSessionService before MonetizationService and starts WaitingRoomServer last. The API contract's expected dependency list must include MapVoteService and the profile/economy ownership boundary.

MapVoteService is an in-memory lobby-domain service and is bootstrap-owned; WaitingRoomServer does not destroy it. Map voting is currently one initial lobby vote only. Public queue and private between-match voting are not implemented by this source path.


## Dependency header reconciliation — proposed revision 1.2

The dependency header now reflects the later source reconciliation: the WaitingRoomBootstrap composition includes MultiplayerConfig, MapVoteService, PlayerDataService, PlayerProfileSessionService and MonetizationService in addition to the lobby, transfer and adapter services. This aligns the header with the current described constructor graph; it does not claim that the full V1 match gameplay graph is composed or operational.


## Phase A MatchRecordRepository construction update — 27 December 2026

The canonical WaitingRoomBootstrap now constructs one MatchRecordRepository before MatchBackend, injects it as MatchBackend's private durable persistence dependency, and registers both in reverse-order cleanup (MatchBackend before repository). The repository preserves `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and the existing record shape. MatchBackend remains the public transfer facade. This source extraction is partial: MatchBackend still supplies transform callbacks; full repository transition/retry/revision/recovery semantics remain open. No tests or live runtime verification were run.
