> **Superseded:** This v1.0 contract uses legacy access-code terminology. Use [MatchBackend API Contract v1.1](MatchBackend%20-%20API%20Contract%20v1.1.md), which adopts ReservedServerId and TeleportAsync per official Roblox Creator Docs.

AFTERLIFE — MatchBackend API Contract

Module: MatchBackend.lua
System: Multiplayer Foundation
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: Roblox TeleportService, MatchCoordinator.lua

---

1. Purpose

"MatchBackend" connects the Waiting Room multiplayer system to Roblox reserved match servers.

It is responsible for:

- Preparing reserved match servers.
- Generating match identifiers.
- Reserving server access.
- Recording match preparation.
- Launching player transfers.
- Reconciling uncertain transfers.
- Preventing duplicate launches.
- Maintaining authoritative transfer records.

It must not own lobby membership, host authorization, or client-facing communication.

---

2. Ownership Boundaries

MatchBackend owns:

- Match reservation.
- Match preparation records.
- Reserved server information.
- Transfer launch operations.
- Backend idempotency.
- Transfer reconciliation.
- Backend operational status.

MatchCoordinator owns:

- Start coordination.
- Transfer orchestration.
- Calling backend operations.
- Completion coordination.

LobbyService owns:

- Lobby records.
- Membership.
- Start authorization.
- Start tokens.
- Lobby transfer state.

WaitingRoomServer owns:

- Client requests.
- Client responses.
- RemoteEvents and RemoteFunctions.

---

3. Constructor

"MatchBackend.new(dependencies)"

Required dependencies:

- "TeleportService"
- "Players"
- "HttpService"

Optional dependencies:

- "MemoryStoreService"
- "DataStoreService"
- "Clock"
- "Config"
- Logging callback.

Requirements:

- Validate dependencies.
- Validate configuration.
- Reject invalid PlaceIds.
- Validate the clock if supplied.
- Never expose reserved server credentials.
- Do not silently substitute missing dependencies.

The backend must not create another LobbyService or MatchCoordinator.

---

4. Match Preparation

"PrepareMatch(player, snapshot, startToken)"

Prepares a reserved match server for an authorized lobby start.

Requirements:

1. Validate the lobby identifier.
2. Validate the server-side start token.
3. Validate the authoritative locked roster.
4. Validate player eligibility.
5. Validate match capacity.
6. Select the approved destination PlaceId.
7. Reserve a match server.
8. Generate or retrieve the match identifier.
9. Record the preparation result.
10. Return the prepared match.

The backend must use the authoritative server-side roster, not client-provided player lists.

Idempotency

Every preparation must use the exact key:

"(lobbyId, startToken)"

Repeated requests with the same key must recover the original preparation result rather than create another reserved match.

Different start tokens must be treated as different start attempts.

---

5. Prepared Match Schema

A successful preparation must return a validated prepared-match object.

Required fields:

Field| Type| Purpose
"MatchId"| string| Unique match identifier
"PlaceId"| integer| Destination Roblox PlaceId
"AccessCode"| string| Reserved server access credential
"PrivateServerId"| string| Reserved server identifier
"MapId"| string| Selected map identifier
"RosterUserIds"| array| Authoritative ordered player roster

All required fields must be validated.

The roster must contain unique UserIds.

The prepared match must correspond to the exact lobby and start token.

The backend must reject malformed or incomplete prepared-match records.

Security: "AccessCode" must remain server-only. It must never be included in client snapshots, RemoteEvents, public logs, or client-facing errors.

---

6. Start Reconciliation

"ReconcileStart(lobbyId, startToken)"

Determines whether an earlier preparation request was accepted.

Supported outcomes:

- "Accepted"
- "Rejected"
- "Pending"

Required return contract:

Accepted:

""Accepted", preparedMatch, nil"

Rejected:

""Rejected", nil, reason"

Pending:

""Pending", nil, reason"

Requirements:

- Accepted must include a valid prepared match.
- Rejected must be authoritative and definitive.
- Pending must preserve the original operation.
- Unknown results must be treated as Pending.
- Exceptions must be treated as Pending.
- Reconciliation must never create an unrelated second match.

---

7. Transfer Launch

"LaunchTransfer(lobbyId, startToken, preparedMatch, snapshot)"

Initiates transfer to the prepared reserved match.

Requirements:

1. Validate the lobby and start token.
2. Validate the prepared match.
3. Verify the roster.
4. Verify the destination.
5. Verify that the match has not already been launched.
6. Record the launch attempt.
7. Initiate the authorized Roblox teleport operation.
8. Preserve the transfer result for reconciliation.

The operation must use the same idempotency key:

"(lobbyId, startToken)"

Duplicate requests must not create conflicting launches.

A request being submitted successfully does not prove that every player arrived.

The backend must preserve enough information to reconcile the outcome.

---

8. Transfer Reconciliation

"ReconcileTransfer(lobbyId, startToken)"

Determines the authoritative status of an earlier transfer.

Supported outcomes:

Outcome| Meaning
"Completed"| Transfer completion is confirmed
"Launched"| Launch occurred, but completion is not confirmed
"NotLaunched"| No transfer was launched
"Pending"| Outcome remains uncertain

Required behavior:

Completed

- Return Completed.
- Never launch again.

Launched

- Return Launched.
- Continue reconciliation.
- Never launch again.

NotLaunched

- Return NotLaunched.
- Permit the coordinator to authorize a launch attempt.

Pending

- Return Pending.
- Preserve all transfer records.
- Do not launch again.

Exceptions, timeouts, malformed responses, and unknown states must be treated as Pending.

Only an authoritative NotLaunched result permits another launch attempt.

---

9. Transfer Completion

The backend must distinguish between:

- Transfer requested.
- Transfer launched.
- Players arriving.
- Transfer completed.

A successful teleport request is not automatically a completed match transfer.

Completion must be based on authoritative evidence from the match destination and the transfer coordination system.

The backend must provide sufficient information for MatchCoordinator to safely call:

"LobbyService:CompleteTransfer(lobbyId, startToken)"

Completion records must be idempotent.

Duplicate completion requests must not create duplicate side effects.

---

10. Reserved Server Security

Requirements:

- Reserved server access codes remain server-only.
- Never send access codes to lobby clients.
- Never store access codes in public DataStores or public snapshots.
- Never trust client-supplied destination information.
- Never allow clients to select arbitrary PlaceIds.
- Never expose internal backend records.
- Validate all teleport destinations.
- Validate roster membership before launch.

All reserved match servers must use server-authoritative arrival validation.

---

11. Match Arrival Validation

The backend must support the match system's need to verify incoming players.

The MatchPlace must eventually validate:

- Expected MatchId.
- Expected reserved server.
- Expected player UserId.
- Expected roster membership.
- Valid transfer association.
- Duplicate arrival attempts.

Unrecognized players must not be allowed to join an active reserved match through an invalid transfer.

The MatchPlace arrival-validation implementation will be documented separately.

---

12. Failure Handling

The backend must distinguish:

- Definitive preparation rejection.
- Temporary reservation failure.
- Teleport request failure.
- Confirmed transfer launch.
- Confirmed transfer completion.
- Uncertain transfer outcome.

A timeout must never automatically mean NotLaunched.

A thrown exception must never automatically mean NotLaunched.

Unknown backend states must remain Pending.

Internal backend errors must not be exposed directly to clients.

---

13. Persistence and Recovery

Transfer records must survive individual server process restarts.

The implementation must use an appropriate durable or recoverable backend storage strategy.

Requirements:

- Preserve preparation records.
- Preserve launch records.
- Preserve completion records.
- Support reconciliation after server restart.
- Prevent duplicate reservations.
- Prevent duplicate launches.
- Handle concurrent reconciliation requests.
- Handle expired records safely.

MemoryStoreService may support temporary coordination, but temporary records alone must not be treated as permanent completion history.

The final storage design must be reviewed before production.

---

14. Roblox Integration

The implementation must use Roblox server-side APIs.

Relevant services include:

- "TeleportService"
- "Players"
- "HttpService"
- "MemoryStoreService"
- "DataStoreService"

The implementation must account for Roblox teleport failures, player disconnections, reserved-server behavior, and asynchronous arrival.

Reserved-server and teleport behavior must be tested in a published Roblox experience.

Studio-only testing must not be treated as proof that production teleportation works.

---

15. Testing Requirements

Test at minimum:

- Constructor validation.
- Invalid PlaceId rejection.
- Invalid roster rejection.
- Duplicate UserId rejection.
- Reserved server preparation.
- Idempotent preparation.
- Duplicate preparation recovery.
- Start reconciliation Accepted.
- Start reconciliation Rejected.
- Start reconciliation Pending.
- Malformed prepared-match rejection.
- Transfer launch.
- Duplicate launch prevention.
- Transfer reconciliation Completed.
- Transfer reconciliation Launched.
- Transfer reconciliation NotLaunched.
- Transfer reconciliation Pending.
- Teleport request failure.
- Teleport timeout.
- Player disconnect during transfer.
- Completion confirmation.
- Backend recovery after restart.
- Concurrent launch attempts.
- Reserved credential protection.
- Match arrival validation.
- No false completion.

---

16. Implementation Status

- [x] API contract documented.
- [ ] Constructor implemented.
- [ ] Prepared-match schema implemented.
- [ ] Reserved server preparation implemented.
- [ ] Idempotency implemented.
- [ ] Start reconciliation implemented.
- [ ] Transfer launch implemented.
- [ ] Transfer reconciliation implemented.
- [ ] Durable transfer records implemented.
- [ ] Arrival validation integrated.
- [ ] Roblox teleport testing completed.
- [ ] Multiplayer integration testing completed.
- [ ] Approved for production.

Important: This is an API contract, not an operational backend. No reserved server, teleport, or recovery functionality is considered implemented until the actual Lua module is authored and tested.

---

AFTERLIFE — Multiplayer Foundation