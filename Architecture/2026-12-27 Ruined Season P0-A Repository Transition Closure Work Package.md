# Ruined Season — P0-A Repository Transition Closure Work Package

**Date:** 27 December 2026  
**Status:** Engineering work package; proposed method names are not yet a source implementation.  
**Authority:** OD-001–OD-007; canonical source under `Games/Project 001 - Ruined Season/Source Code/`.  
**Scope:** Complete Phase A repository ownership and transfer safety without changing the legacy store, key, or existing record compatibility.

## 1. Verified baseline

Canonical source files inspected on the vault repository's current `main`:

- `src/server/Services/MatchRecordRepository.lua` — blob `b0e31ae63689be4153d21b2590fe7ec3c18bcc17`.
- `src/server/Services/MatchBackend.lua` — blob `77edf7676d0816b89c7a011c10a97992fd1df95b`.
- `src/server/WaitingRoomBootstrap.server.lua` — blob `c229f167313a8556ecb4482a40c172ba11ed7459`.
- `src/match/MatchPlaceBootstrap.server.lua` — blob `d7a9e23bf05f909bc7b8fcbe562efed22607f0fc`.

The repository owns `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>`, `GetAsync`, `UpdateAsync`, and a same-process per-LobbyId FIFO. Both place bootstraps construct it and inject it into MatchBackend. MatchBackend remains the only public facade.

**Current limitation:** MatchBackend still supplies all UpdateAsync transform callbacks through the repository's generic `Update(lobbyId, transform)` method. The current adapter has no revision, operation identity, ordered retry, or unknown-write reconciliation API.

## 2. Non-negotiable Phase A invariants

1. Preserve the existing DataStore name, key format, legacy record fields, and current public MatchBackend caller signatures unless separately versioned.
2. Keep MatchRecordRepository as the only durable writer; MatchBackend is the only public facade.
3. Do not add a second store, dual-write, attempt-index key, MatchId-keyed record, or destructive migration.
4. Preserve unknown fields and legacy records. A missing additive field must be interpreted compatibly; never require a new field to read an old record.
5. Every UpdateAsync transform must be deterministic, side-effect-free, and non-yielding. It must tolerate Roblox retrying the transform callback.
6. ArrivalVerified is monotonic. A failure event may never erase or downgrade a verified arrival.
7. A transport result or persistence error that does not prove failure remains Pending/LaunchUnknown. Never infer NotLaunched from timeout, exception, or aggregate status alone.
8. Retry only the exact current per-player transfer attempt after definitive eligible failure evidence. Preserve MatchId, TransferId, and ReservedServerId; create a new PlayerTransferAttemptId for the retry.
9. No automatic full-group replay after an ambiguous launch.
10. Keep unresolved records durable; no retention or retry budget is invented here.

## 3. Current mutation-site inventory

The current MatchBackend has durable transformation callbacks in these paths:

| Path | Current mutation | Required repository-owned operation outcome |
|---|---|---|
| PrepareMatch | Create or recover the prepared legacy record | Same start identity returns canonical existing record; conflicting identity returns Conflict/Pending |
| LaunchTransfer | Claim launch from Prepared/NotLaunched | Atomically claim one exact launch attempt; duplicate claim cannot invoke transport again |
| Missing-player preflight | Revert a claim before TeleportAsync | Revert only when source can prove transport was never invoked |
| TeleportAsync exception | Current code writes Pending | Preserve uncertainty; record LaunchUnknown, never infer safe relaunch |
| TeleportAsync accepted | Current code writes Launched | Commit accepted invocation only for the exact launch attempt |
| TeleportInitFailed | Mark one player failed | Apply only to exact LaunchAttemptId + PlayerTransferAttemptId; stale event is diagnostic-only |
| RecordArrival | Mark player arrival and possibly completion | Idempotent immutable arrival fact; never cleared by later failure |
| RetryFailedPlayers claim | Lease failed player's retry | Claim only exact current failed attempt, with fencing/expiry and no arrival |
| Retry transport result | Current code writes Pending/Launched | Preserve uncertainty or commit exact retry invocation; no broad state downgrade |

The exact current implementation also uses process-local `_activeByUserId` correlation and does not bind failure events to the TeleportOptions argument. These are unresolved source gaps, not reproduced runtime failures.

## 4. Repository API design work required before implementation

Replace the generic transform callback boundary with named operations. Names below are design placeholders, not approved final public signatures:

- `Read(lobbyId)`
- `PrepareOrGet(lobbyId, startIdentity, preparedSeed)`
- `ClaimLaunch(lobbyId, startIdentity, expectedRevision, launchAttempt)`
- `RecordPreTransportAbort(lobbyId, launchAttemptId, reason)`
- `RecordLaunchUnknown(lobbyId, launchAttemptId, evidence)`
- `RecordLaunchAccepted(lobbyId, launchAttemptId, evidence)`
- `RecordPlayerInitFailure(lobbyId, exactAttemptIdentity, failureEvidence)`
- `RecordArrival(lobbyId, exactArrivalEnvelope)`
- `ClaimPlayerRetry(lobbyId, exactFailedAttempt, retryIdentity, lease)`
- `RecordRetryUnknown(lobbyId, retryIdentity, evidence)`
- `RecordRetryAccepted(lobbyId, retryIdentity, evidence)`
- `ReadForArrival(lobbyId, matchIdentity, destinationIdentity)`

The design review must specify, for every operation: exact argument tuple, return tuple, idempotency key, expected revision behavior, allowed source states, destination states, duplicate semantics, conflict semantics, retry behavior, and whether a failed call is definitive or uncertain.

The operation API must preserve MatchBackend as the only caller-facing facade. MatchArrivalService must not receive repository access.

## 5. Record compatibility and revision

Before adding `RecordRevision`, define the legacy interpretation (for example, absent revision treated as the initial revision) and verify that all mutation paths preserve unknown fields. A successful semantic mutation increments revision exactly once; an idempotent duplicate does not create a new semantic revision. A stale expected revision returns a conflict/re-read outcome, not a blind overwrite.

Do not add an unbounded operation-history map to the legacy record. If durable deduplication cannot be represented safely within the compatibility envelope, document the limitation and keep the affected result Pending until a separately approved migration exists.

## 6. Teleport event correlation

The source must capture and persist the exact attempt identity before transport initiation, attach non-secret correlation data to the TeleportOptions, and match the TeleportInitFailed callback's TeleportOptions argument to that exact attempt.

- A stale or unmatched event cannot mutate current durable state.
- A failure for one player cannot fail another player's attempt.
- ArrivalVerified wins over any later failure callback.
- A thrown TeleportAsync call is ambiguous unless the platform contract provides definitive evidence that no transport occurred.
- Full-group launch cannot be retried from LaunchUnknown.
- One-player retry reuses the same reserved destination and immutable match identity while creating a new player-attempt identity.

The exact platform event signature and available TeleportOptions correlation mechanism must be checked against current Roblox Creator Hub documentation before coding.

## 7. Required verification package

No CI workflow or test directory was found in the canonical vault tree at the inspected baseline. The following must be added or run in the actual Roblox/Luau toolchain before calling this work complete:

- Luau syntax/type check for changed source.
- Repository unit tests with a fake DataStore that deliberately replays UpdateAsync transforms.
- Same-LobbyId FIFO ordering tests, including waiter cancellation/destruction.
- Duplicate preparation and stale-revision conflict tests.
- Launch claim idempotency and crash-point tests.
- LaunchUnknown no-relaunch tests.
- Per-player exact-attempt failure correlation tests.
- Arrival/failure race tests proving arrival monotonicity.
- Retry lease fencing and duplicate retry tests.
- Legacy-record compatibility tests with unknown fields.
- Both bootstrap dependency-injection tests.
- Roblox Studio integration with real place configuration.
- Controlled live DataStore/TeleportService tests before any production enablement.

Static inspection is not a substitute for these tests. No runtime, Studio, DataStore, TeleportService, or playtest verification is claimed by this work package.

## 8. Exit criteria

P0-A Phase A is not closed until:

- MatchBackend contains no record transform callbacks.
- MatchRecordRepository exposes named, validated transition methods.
- All mutation paths use expected revision and stable operation identity within the legacy compatibility boundary.
- Exact attempt-scoped failure and monotonic arrival behavior are implemented.
- LaunchUnknown is durable and cannot trigger blind full-group replay.
- The public MatchBackend tuples remain conformant with MatchCoordinator and MatchArrivalService.
- Legacy records remain readable and unknown fields survive updates.
- Automated tests, Luau checks, and both bootstrap integration checks pass.
- Remaining cross-server/process-restart recovery limitations are either closed or explicitly carried as a release blocker with a concrete migration plan.

## 9. Sequencing

1. Approve the named repository operation contract and legacy revision semantics.
2. Implement repository transitions and remove callback ownership from MatchBackend.
3. Implement exact TeleportOptions attempt correlation and monotonic per-player facts.
4. Reconcile MatchBackend public tuples with MatchCoordinator and MatchArrivalService.
5. Add and execute the verification package.
6. Update the P0 status report with commit-level evidence and unresolved limitations.

**Disposition:** This work package makes the next implementation tranche concrete. It does not claim that P0-A is implemented or complete.
