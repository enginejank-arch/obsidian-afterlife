# Roblox TeleportOptions ReservedServerId and TeleportAsync API Verification

**Checked:** 2026-12-27  
**Purpose:** Preserve current Roblox API facts used by Ruined Season's LobbyPlace → MatchPlace reserved-server transfer.  
**Authority:** Roblox Creator Hub API documentation. This note records platform API behavior; it does not create or change game-design decisions.

## Verified API facts

1. Current Roblox Creator Hub documents TeleportOptions.ReservedServerId as a supported property for TeleportService:TeleportAsync().
2. Generate a developer-controlled reserved-server identifier on the server with HttpService:GenerateGUID(false), set it as TeleportOptions.ReservedServerId, and pass that TeleportOptions instance to TeleportAsync(placeId, players, options).
3. The first teleport using a new ReservedServerId creates the reserved server. Reusing the same ID routes later teleports to that same reserved server. Ruined Season therefore persists one ReservedServerId in M_<MatchId> and reuses it for each source-group dispatch.
4. TeleportAsync is server-only and accepts a player array. The documented per-call limit is 50 players; Ruined Season's approved match cap is 12.
5. TeleportService.TeleportInitFailed fires once per player when a group teleport fails and supplies TeleportOptions for the retry destination. The transfer backend may inspect GetTeleportData() on the event's options to correlate the failed player with MatchId, GroupId and PlayerTransferAttemptId.
6. ReserveServerAsync(), ReservedServerAccessCode, ShouldReserveServer and TeleportToPrivateServer are deprecated for new work. Do not introduce access-code-based reservation or legacy teleport calls into the V2 transfer path.
7. Studio teleport tests have limitations: Test mode may have empty JobId/PrivateServerId; Team Test can differ from production for PrivateServerId/ReservedServerId. Studio tests are useful but do not replace a staging/live multi-server verification pass.

## Ruined Season implementation constraints

- MatchBackend generates ReservedServerId server-side exactly once for a composite MatchId and persists it in M_<MatchId>.
- Every source-group dispatch uses the same persisted ReservedServerId and the same MatchPlaceId.
- A source server teleports only Players in its own exact PartyService group lock.
- TeleportData contains MatchId, AllocationId, GroupId and per-player transfer attempt IDs. It is a lookup/correlation hint, not admission authority.
- MatchArrivalService validates the durable M_<MatchId> record, exact user/group attempt and actual reserved-server identity before accepting arrival.
- A timeout or uncertain TeleportAsync result is LaunchUnknown; never blindly call TeleportAsync again without reconciling the durable group claim.
- Use game.PrivateServerId / actual server identity only according to the documented Studio-vs-production caveats; do not assume Test-mode identifiers match production behavior.

## Official sources

- TeleportOptions API: https://create.roblox.com/docs/reference/engine/classes/TeleportOptions
- Teleport between places: https://create.roblox.com/docs/projects/teleport
- TeleportService API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
- Teleport to private servers: https://create.roblox.com/docs/projects/teleport-private-servers
- TeleportAsyncResult API: https://create.roblox.com/docs/reference/engine/classes/TeleportAsyncResult

## Evidence boundary

The API properties and documented behavior above were checked against Creator Hub on the date shown. This is not evidence that Ruined Season's teleport flow has executed successfully. Reserved-server creation, TeleportAsync, TeleportInitFailed, arrival verification, retries, disconnects and multi-server concurrency still require Roblox Studio/staging verification.
