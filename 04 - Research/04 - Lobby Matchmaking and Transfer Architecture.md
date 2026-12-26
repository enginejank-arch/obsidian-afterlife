# Lobby, Matchmaking, and Transfer Architecture

Status: Proposed architecture aligned to existing API contracts.

## Ownership map

| Component | Owns | Must not own |
|---|---|---|
| LobbyPolicy | Pure validation of settings/lobby records/start eligibility | Roblox services, yielding calls, mutation |
| LobbyService | Lobby records, members, host, readiness, invitations, revisions, start token, lifecycle | Reserved-server credentials, client remotes |
| MatchBackend | Reservation, match IDs, launch idempotency, transfer records, arrival association | Lobby membership, client authorization |
| MatchCoordinator | Start orchestration, in-flight guards, recovery/reconciliation | Client remotes, private lobby tables |
| WaitingRoomServer | Remotes, validation, rate limits, safe snapshots, notifications | Shared service construction or private state mutation |
| Bootstrap | Singletons, dependency wiring, startup/shutdown order | Gameplay rules |

## Lifecycle
The existing contract uses Open, Locked, Transferring, and Closed. Open permits normal membership/settings/readiness mutations. Locked freezes the roster for an authorized start. Transferring preserves a committed handoff. Closed is terminal.

## Distributed-systems distinction
Keep separate facts for:
1. Lobby authorized a start.
2. Backend prepared a reserved match server.
3. Coordinator accepted the prepared match.
4. Teleport launch was attempted.
5. Some or all players arrived.
6. Destination validated roster.
7. Match became active.
8. Source lobby was safely finalized.

Do not collapse these into one Started boolean.

## Idempotency and uncertain outcomes
Use (LobbyId, StartToken) as the stable identity for a start attempt, as specified in existing contracts. Repeated requests must recover the same prepared/launch record rather than create an unrelated match.

- Definitive rejection may be surfaced as rejection.
- Uncertain backend response remains pending.
- Confirmed launch is not proof of full roster arrival.
- A player disconnect is not proof the whole transfer failed.
- Timeout is not proof no launch occurred.
- Destination arrival must be validated against the authoritative match record.
- Never reopen a lobby while a transfer may still be active.
- Never expose StartToken or reserved-server access credentials to clients.

## Cross-server storage
MemoryStore suits temporary queue/coordination state. Durable match records or player progression may require DataStore-backed records. Choose only the persistence required by recovery semantics. Do not store long-lived access codes or secrets in public snapshots.

## Destination arrival
Validate MatchId, selected map, reserved-server association, player UserId membership, transfer association/state, duplicate arrival, match capacity, and exactly-one-threat roster after role assignment. Teleport data is context, not authorization by itself.

## Open decisions
- Public lobby browsing versus cross-server matchmaking queue.
- Party support in V1.
- Map voting in lobby versus fixed lobby settings.
- Partial transfer policy.
- Rejoin policy after source server departure.
- Match server shutdown and stranded-player recovery.