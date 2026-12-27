Ruined Season — MatchArrivalService API Contract

Module: MatchArrivalService.lua
System: MatchPlace admission and transfer validation
Version: 1.0
Status: Proposed contract — implementation pending
Depends on: MatchBackend.lua, Players

---

1. Purpose

"MatchArrivalService" is the server-side admission authority for players arriving at a reserved Ruined Season match server.

It is responsible for:

- Reading server-provided join metadata.
- Validating the source place and experience.
- Validating the current reserved-server identity.
- Resolving the authoritative match and transfer record.
- Verifying roster membership.
- Recording each accepted arrival idempotently.
- Rejecting unauthorized, duplicate-conflict or mismatched arrivals.
- Keeping unvalidated players out of active match gameplay.

It does not own lobby membership, matchmaking, role assignment, map loading, player progression or rewards.

---

2. Ownership Boundaries

MatchBackend owns:

- Match preparation.
- Transfer launch state.
- Durable transfer records.
- Roster-level transfer completion.
- Reconciliation across source and destination servers.

MatchRecordRepository owns:

- Durable match record reads.
- Concurrency-safe record transitions.
- Per-player arrival writes.
- Record schema and version handling.

MatchArrivalService owns:

- Destination-side join validation.
- Admission decisions.
- Arrival reporting.
- Idempotent per-player admission state.

MatchPlaceBootstrap owns:

- Construction and lifecycle of destination-side services.
- Initialization before match gameplay accepts players.
- Registration of PlayerAdded and PlayerRemoving handlers.
- Controlled startup failure behavior.

MatchService owns:

- Match lifecycle after admission.
- Phase transitions and timers.
- Match outcome evaluation.
- Results and return coordination.

RoleService owns role assignment. MapLoader and gameplay services own map/objective execution.

---

3. Constructor

"MatchArrivalService.new(dependencies)"

Required dependencies:

- "Players"
- "MatchBackend"
- "Config"
- "Clock"

Optional dependencies:

- "Logger"
- "OnArrivalAccepted"
- "OnArrivalRejected"

Requirements:

- Validate dependencies and configuration.
- Require explicit LobbyPlaceId and MatchPlaceId configuration.
- Require an allowlist of approved source PlaceIds.
- Require a server-side clock.
- Do not accept client-supplied Player identity.
- Do not construct another MatchBackend or MatchRecordRepository; MatchBackend is injected by the composition root and owns the repository dependency.
- Do not start match gameplay before admission initialization succeeds.

---

4. Server-Side Join Data

Use "Player:GetJoinData()" on the server to retrieve join metadata.

The destination must validate:

- "SourceGameId" matches the current experience GameId.
- "SourcePlaceId" is an approved source place, initially the configured LobbyPlaceId.
- "TeleportData" exists and has the expected schema.
- "TeleportData.SchemaVersion" is supported.
- "TeleportData.MatchId" is a valid identifier.
- "TeleportData.TransferId" is a valid identifier.

Roblox documents that GetJoinData provides source game/place information and teleport data for server-initiated teleports, but teleport data can still be abused by exploiters. Treat MatchId and TransferId only as lookup hints. They do not grant admission.

Never read client-side GetLocalPlayerTeleportData as the admission authority.

Never accept currency, inventory, role, entitlement, roster, or permission values from TeleportData.

---

5. Reserved Server Identity

The destination must verify server-side:

- "game.PrivateServerId" is not empty.
- "game.PrivateServerOwnerId" equals 0, indicating a reserved server rather than a player-owned VIP server.
- The durable match record's "ReservedServerId" exactly matches "game.PrivateServerId".
- The durable record's "PlaceId" matches "game.PlaceId".

Roblox documents that DataModel.PrivateServerId matches the ReservedServerId used to route to the reserved server and remains constant across server instances for that reserved server. DataModel.JobId identifies the running server instance and can change after a restart.

Record JobId as operational diagnostic metadata only. Do not substitute JobId for ReservedServerId.

---

6. Match Record Lookup

"MatchBackend:GetMatchRecord(lobbyId, matchId, reservedServerId)" followed by "MatchBackend:RecordArrival(lobbyId, matchId, player, reservedServerId)" using the validated join context.

Returns a validated durable match record or a stable failure reason.

The record must prove:

- MatchId and TransferId match.
- LobbyId and StartAttemptId are present.
- PlaceId matches the current place.
- ReservedServerId matches the current server.
- Transfer state permits arrival.
- Match state has not been cancelled or finalized in a way that rejects new arrivals.
- The UserId belongs to the authoritative roster.
- The record schema version is supported.

A missing, malformed, mismatched, expired-by-approved-policy or definitively revoked record must not authorize admission.

An unavailable repository is not proof that the player is unauthorized or that the transfer failed. Keep the player unadmitted in a safe staging state while the bounded recovery policy is applied. Do not spawn the player into active match gameplay while validation is unresolved.

---

7. Player Admission

"ValidateAndRecordArrival(player)"

Canonical sequence:

1. Validate the Player instance and current connection.
2. Read Player:GetJoinData() on the server.
3. Validate SourceGameId and SourcePlaceId.
4. Parse and validate the non-secret TeleportData correlation fields.
5. Validate current server reserved identity.
6. Retrieve the authoritative durable match record.
7. Verify exact match, transfer, destination and roster membership.
8. Atomically record arrival for this UserId.
9. Return a sanitized admission result.
10. Notify MatchPlaceBootstrap only after the durable arrival write succeeds. MatchService receives the finalized roster only after the transfer-completion policy is satisfied.

Success result:

"Accepted", admissionSnapshot, nil

Definitive rejection:

"Rejected", nil, reason

Temporary/unresolved result:

"Pending", nil, reason

Admission snapshots must contain only the minimum data MatchService needs. They must not expose StartToken, internal repository keys, credentials or unrelated player data.

---

8. Idempotency and Duplicate Arrivals

Arrival writes must be idempotent for the exact tuple:

"(MatchId, TransferId, UserId)"

Requirements:

- A repeated arrival for the same active transfer and UserId returns the existing accepted result.
- A UserId already recorded for a different active MatchId must not be silently reassigned.
- A conflicting TransferId must be rejected.
- Duplicate PlayerAdded handling must not create duplicate roster entries.
- A server restart must recover the existing arrival record.
- Arrival state must be written through concurrency-safe repository operations.

A successful arrival write must not itself grant match rewards or mark the entire roster transfer complete.

---

9. Arrival States

Per-player arrival states:

- "Unseen"
- "Validating"
- "PendingRepository"
- "Accepted"
- "Rejected"
- "Departed"

The durable record must preserve the accepted arrival and its timestamp. Transient in-process states may be reconstructed after a server restart.

The match-level transfer status is derived by MatchBackend from repository-owned per-player state and the approved roster policy. MatchArrivalService must not independently mark the entire transfer Completed.

---

10. Failure and Admission Policy

- Invalid source place: reject.
- Wrong experience: reject.
- Missing or malformed correlation data: reject.
- Wrong reserved server: reject.
- Wrong destination place: reject.
- Player not in roster: reject.
- Transfer revoked or completed beyond its arrival window: reject according to the approved state policy.
- Repository timeout or service outage: Pending; do not admit.
- Unknown repository response: Pending; do not admit.
- Duplicate valid arrival: return the prior Accepted result.
- Conflicting duplicate arrival: reject and record a sanitized security event.

No unresolved player may enter active gameplay.

The exact staging UX, retry interval, final timeout, and player return destination require a separate product/operations decision. Do not invent a timeout or silently send a player to a public server.

---

11. Secure Place Configuration

The experience's place access configuration must be reviewed before production.

Roblox warns that players may be able to directly access subplaces within an experience unless secure place access is configured. Server-side kicking alone does not prevent content from replicating before admission logic executes.

Design requirement:

- Configure Creator Dashboard Access Control for Places to Secure for match subplaces where supported by the experience's intended flow.
- Keep all match-only assets and authoritative scripts in server-only containers until needed.
- Still validate every arrival server-side; secure place configuration does not replace roster authorization.
- Maintain a documented allowlist of permitted source places.

Actual place IDs and Creator Dashboard settings must be supplied and approved by the project owner.

---

12. Events and Observability

Emit structured, privacy-safe events:

- MatchArrivalValidationStarted
- MatchArrivalAccepted
- MatchArrivalRejected
- MatchArrivalPending
- MatchArrivalDuplicate
- MatchArrivalRepositoryFailure
- MatchArrivalServerMismatch

Each event may include MatchId, TransferId, UserId, PlaceId, JobId, reason code, schema version and timestamp as operationally necessary.

Never log StartToken, private credentials, full profile data or raw client payloads.

---

13. Public API

- "MatchArrivalService.new(dependencies)"
- "ValidateAndRecordArrival(player)"
- "GetAdmissionState(player)"
- "PlayerRemoving(player)"
- "Destroy()"

All return shapes and error codes must be stable and documented before implementation.

---

14. Required Future Verification

Release requirements must eventually cover:

- Approved source place validation.
- Wrong experience rejection.
- Missing/malformed TeleportData.
- TeleportData spoofing resistance through durable lookup.
- Wrong ReservedServerId rejection.
- Wrong PlaceId rejection.
- Non-roster player rejection.
- Duplicate same-transfer arrival.
- Conflicting duplicate arrival.
- Repository outage and recovery.
- Server restart and arrival recovery.
- No active spawn before acceptance.
- Secure place access configuration.
- Player departure during admission.
- No secret or profile data in logs.

No tests or playtests were performed during this design session.

---

15. Implementation Status

- [x] Destination admission API designed.
- [x] GetJoinData source validation specified.
- [x] Reserved-server identity validation specified.
- [x] Durable roster lookup specified.
- [x] Idempotent per-player arrival specified.
- [x] Fail-closed pending admission specified.
- [x] MatchRecordRepository contract documented.
- [x] MatchPlaceBootstrap contract documented.
- [ ] Lua module authored.
- [ ] Roblox place access settings configured.
- [ ] Verification completed.
- [ ] Approved for production.

---

Ruined Season — MatchPlace Admission


---

## Consumer ordering and roster-completion event semantics — 2026-12-26

Research/86 confirms MatchArrivalService fires RosterCompleted before PlayerAdmitted for the final arriving player. RosterCompleted means durable roster arrival completion only; it does not mean profiles are loaded. ProfileSessionService must be subscribed to PlayerAdmitted and MatchRuntimeService to RosterCompleted/ProfileLoaded before MatchArrivalService starts.

Required behavior:
- emit RosterCompleted once per MatchId and provide replayable roster state for late consumers;
- duplicate admission calls are idempotent;
- pending admission remains unadmitted until durable verification;
- a roster member leaving before Active triggers explicit pre-start abort, not an indefinite wait;
- no silent reduced roster.

No implementation/testing performed.


---

## Contract reconciliation addendum — MatchBackend facade boundary (proposed 1.1)

**Status:** Proposed clarification; owner approval pending.

MatchArrivalService depends on the public MatchBackend facade, not directly on MatchRecordRepository.

- MatchArrivalService calls MatchBackend:RecordArrival/GetMatchRecord (or the explicitly versioned equivalent facade methods).
- MatchBackend delegates every durable read/write to its injected MatchRecordRepository instance.
- MatchArrivalService must not construct DataStoreService stores, build durable keys, call UpdateAsync, or import MatchRecordRepository.
- MatchRecordRepository remains the only durable record writer.
- This preserves the current committed MatchArrivalService → MatchBackend call path while removing the contract's direct repository dependency.
- Repository result states are translated by MatchBackend into the stable admission statuses Accepted, Rejected and Pending; internal keys, raw DataStore errors and secret tokens are never exposed.

This addendum supersedes the original direct repository dependency line and any interpretation that MatchArrivalService writes the repository directly. No source changes or verification are implied.


---

## Arrival envelope and readiness milestone addendum — proposed 1.2

**Status:** Proposed; owner approval pending.

A durable arrival is an immutable per-player fact scoped to MatchId + TransferId + UserId + ArrivalAttemptId. Its envelope records the actual destination reserved-server identity, destination PlaceId, approved source PlaceId, arrival timestamp and durable RecordRevision. Duplicate identical arrival returns the original Accepted result; a conflicting identity is rejected. ArrivalVerified cannot be removed by a later failure event.

Keep milestones distinct:
- RosterCompleted: every roster member has a durable Accepted arrival under the approved roster policy.
- PlayerAdmitted: this Player instance has passed destination admission.
- ProfileLoaded: this Player's matching profile lease/session is ready.
- MatchRuntimeReady: all required services and profiles are ready for the current MatchId/context revision.
- Active: MatchService commits match start.

The current source fires RosterCompleted before PlayerAdmitted for the final player. Consumers must subscribe before MatchArrivalService starts, and roster completion must be replayable/queryable so late subscribers cannot miss it. RosterCompleted does not mean profiles are loaded or gameplay is ready.

See [[../Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]].


---

## Source reconciliation addendum — 2026-12-26

Current source validates PlaceId, SourcePlaceId, SourceGameId, PrivateServerId, MatchId and roster membership through MatchBackend. TeleportData is only a lookup hint. RosterCompleted fires inside HandlePlayerAdded before PlayerAdmitted is fired by Start's wrapper; bootstrap must subscribe before Start. The public HandlePlayerAdded method lacks its own per-user concurrency guard; only Start's _admitting table protects calls through Start. Pending admission retries every ten seconds indefinitely at the outer layer, without a max-attempt escalation state. No MapVersion or transfer schema version is checked, and this service does not define safe staging for admitted players while the roster is incomplete.

Target contract must require pre-Start event subscription, one-time roster-completion semantics, admission generation/idempotency and non-interactive staging until the verified roster and profiles are ready.


## Owner approval reconciliation — OD-001, OD-005, OD-007, OD-023, OD-064 — 27 December 2026

Owner-approved boundary: MatchArrivalService uses MatchBackend facade methods and does not access MatchRecordRepository directly. Admission must preserve the exact intended roster and the 1 Survivor + 1 human-controlled Threat Controller minimum; missing roster members do not authorize reduced-roster start. Unresolved transfer records remain durable. Survivor rejoin requires fresh server-verified MatchReconnect admission and a valid profile lease; terminal outcomes cannot be reversed. Exact event tuple, schema/version and staging/readiness details remain contract work.


## OD policy crosswalk — approved arrival and admission rules — 27 December 2026

OD-001, OD-005, OD-007, OD-023 and OD-064 approve the arrival boundary: MatchArrivalService uses MatchBackend facade methods and does not access MatchRecordRepository directly. Admission preserves the exact intended roster and the 1 Survivor + 1 human-controlled Threat Controller minimum; missing roster members do not authorize reduced-roster start. Unresolved transfer records remain durable. Survivor rejoin requires fresh server-verified MatchReconnect admission and a valid profile lease; terminal outcomes cannot be reversed. Exact event tuple, schema/version and staging/readiness details remain contract work.


## OD-065 composite arrival source update — 27 December 2026

MatchArrivalService now accepts the composite TeleportData shape (`MatchId`, `GroupId`, `PlayerTransferAttemptIds`) as a correlation hint, extracts only the current player's attempt ID, and calls `MatchBackend:RecordCompositeArrival`. Once the durable composite record reports the complete roster, it obtains the sanitized admission snapshot through `MatchBackend:GetCompositeMatchRecord` and fires `RosterCompleted`. The legacy `LobbyId` arrival path remains unchanged.

TeleportData remains untrusted correlation data; MatchBackend validates the exact durable MatchId, GroupId, UserId, attempt ID and reserved-server identity. This source branch has not been run in Roblox Studio or live servers.
