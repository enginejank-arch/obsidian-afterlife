# Ruined Season — CompositeMatchTransfer API Contract

**Version:** 2.0  
**Status:** Schema and pure transition source authored; MatchBackend/runtime integration pending  
**Decision authority:** OD-065  
**Persistence owner:** MatchRecordRepository, privately accessed only through MatchBackend

---

## 1. Purpose

Represent one match composed from multiple independent queued party/lobby groups. Every group retains its source identity and full member set while all source servers transfer their own connected players into one reserved MatchPlace.

This V2 record is separate from, and does not reinterpret, the legacy single-lobby V1 transfer record.

## 2. Storage and compatibility

- Store: existing `AFTERLIFE_MatchTransfers_v1`.
- Legacy key: `L_<LobbyId>`; existing record schema and caller behavior remain unchanged.
- Composite key: `M_<MatchId>`; schema discriminator `Version=2`, `Schema=CompositeMatchTransfer`.
- Both key namespaces are accessed through the same `MatchRecordRepository` instance and the same DataStore.
- MatchBackend remains the only public persistence facade.
- No MatchCoordinator, MatchArrivalService, queue service or source-server dispatcher may receive the repository instance.
- No dual writer, second DataStore, legacy-key reinterpretation or implicit migration is permitted.
- The MatchId record is authoritative for the aggregate match roster and all source-group transfer facts.

## 3. Composite record

Required top-level fields:

| Field | Meaning |
|---|---|
| Version | Exactly 2 |
| Schema | `CompositeMatchTransfer` |
| MatchId | Server-generated immutable match identity |
| AllocationId | Idempotent queue allocation identity |
| PlaceId | Configured MatchPlace |
| ReservedServerId | Server-generated reserved destination |
| MapId | Authoritative map selection |
| MaximumPlayers | Validated configured ceiling at allocation time |
| RosterUserIds | Sorted, unique complete roster |
| Roster | UserId-to-GroupId mapping plus source JoinOrder and JoinedAt |
| Groups | Complete source group records |
| Players | Per-player transfer state keyed by string UserId |
| State | Prepared / Dispatching / Partial / LaunchUnknown / Completed / RecoveryRequired / Cancelled |
| RecordRevision | Monotonic revision |
| CreatedAt / UpdatedAt | Unix timestamps |

Each group stores GroupId, LobbyId, LobbyRevision, StartToken, SourceJobId, SourcePlaceId, complete UserIds, exact ready Members (UserId, JoinOrder, JoinedAt), group state, LaunchAttemptId and UpdatedAt.

Each player stores UserId, GroupId, state, PlayerTransferAttemptId, RetryAttempts and ArrivalAt.

## 4. State invariants

- Every UserId belongs to exactly one GroupId.
- Every GroupId belongs to exactly one MatchId.
- The roster is the exact union of the group membership arrays.
- The roster contains at least the configured minimum and no more than the configured maximum.
- A group transfer is claimed at most once for a given LaunchAttemptId.
- A changed attempt identity cannot overwrite a previously verified arrival.
- ArrivalVerified is monotonic.
- A failure callback applies only to the exact current PlayerTransferAttemptId and cannot override ArrivalVerified.
- LaunchUnknown is not proof of failure and never permits blind group relaunch.
- Completed is reached only after every exact roster member has an authoritative arrival.
- TeleportData is correlation data only. MatchId, GroupId and attempt identifiers must be checked against the durable record, actual source, player identity and reserved-server identity.

## 5. Pure source API

`CompositeMatchTransfer.lua` currently provides:

- `Create(input) -> success, record, reason`
- `Validate(record, expectedMatchId?, expectedPrivateServerId?) -> valid, reason`
- `ClaimGroup(record, groupId, sourceJobId, launchAttemptId, transferAttemptIds, now)`
- `MarkGroupLaunched(record, groupId, launchAttemptId, transferAttemptIds, now)`
- `MarkLaunchUnknown(record, groupId, launchAttemptId, now)`
- `RecordArrival(record, matchId, groupId, userId, privateServerId, transferAttemptId, now)`
- `RecordDefinitiveFailure(record, groupId, userId, transferAttemptId, now)`
- `ToAdmissionSnapshot(record, privateServerId)`

These are pure transformation helpers. They do not persist, reserve, teleport, authorize a client or provide cross-server coordination.

## 6. Repository private API addition

`MatchRecordRepository` preserves existing `Read(lobbyId)` and `Update(lobbyId, transform)` behavior and adds:

- `ReadMatch(matchId)` — reads `M_<MatchId>`.
- `UpdateMatch(matchId, transform)` — updates `M_<MatchId>`.

All four methods use one repository, one DataStore and per-physical-key local FIFO serialization. Roblox DataStore UpdateAsync is the cross-server atomic boundary. Transform callbacks must remain deterministic, side-effect-free and non-yielding.

## 7. Distributed source-server protocol still required

A single lobby server cannot teleport Player instances owned by another server. A queue/dispatch protocol must therefore:

1. Persist a complete allocation and immutable source-group snapshot.
2. Atomically claim each source group against its exact LobbyId, LobbyRevision, StartToken and SourceJobId.
3. Notify each source server using a bounded, authenticated-by-record dispatch message.
4. Require that source server to revalidate local membership and connectivity.
5. Persist the group's launch claim and exact per-player transfer attempt IDs before calling TeleportAsync.
6. Teleport only that source server's own group to the same ReservedServerId.
7. Treat uncertain dispatch/teleport results as LaunchUnknown; never blindly resend the entire group.
8. Accept destination arrivals only after exact durable record validation.
9. Start gameplay only after the full roster has arrived and profile/map/controller readiness gates pass.

MessagingService is a wake-up/dispatch channel, not durable truth. DataStore state is authoritative. Missed messages require a durable outbox/polling reconciliation path.

## 8. Migration boundary

The existing L_ record remains the complete V1 compatibility path. The V2 M_ record is additive in the same store and repository. A migration must not copy an unresolved V1 record into V2 or allow both V1 and V2 writers to own the same allocation. The queue allocation protocol must select exactly one transfer path and retain a stable idempotency identity.

No V2 source server may launch a group until the complete M_ record is durably prepared and the source-group membership has been atomically reserved.

## 9. Failure handling

- Queue allocation conflict: recompute from fresh snapshots; do not partially reserve a group.
- Source revision mismatch: release/recompute the uncommitted allocation; preserve original queue age.
- Source server unavailable: retain the durable group claim as pending/recovery-required; do not silently drop the group.
- TeleportAsync uncertain: LaunchUnknown; reconcile exact arrival/failure facts.
- One definitive player failure: preserve all verified arrivals and retry only that player's exact eligible attempt under the approved policy.
- Partial roster: do not start gameplay or claim transfer completion.
- DataStore error/unknown write: Pending; verify before replaying any operation.
- Process restart: reconstruct from M_ records and durable dispatch/outbox state, never from local caches alone.

## 10. Verification requirements

- Schema validator tests for malformed/duplicate groups, users, attempts and server identities.
- Property tests proving roster equals disjoint union of groups.
- Idempotency and monotonic-arrival transition tests.
- Cross-server concurrent UpdateAsync claim tests.
- Missed/duplicated MessagingService dispatch tests.
- LaunchUnknown and partial-arrival recovery tests.
- Legacy L_ compatibility tests and no-dual-writer checks.
- Luau parse/type checks.
- Roblox Studio and live multi-server validation under separate authorization.

## 11. Implementation status

- [x] Additive M_ repository key namespace authored in the existing sole repository.
- [x] Pure V2 schema/validation/transition module authored.
- [x] API contract and ownership boundary documented.
- [x] MatchBackend V2 prepare/claim/launch-state/arrival/failure/read facade methods authored.
- [ ] Durable global queue/allocation repository and outbox.
- [ ] Cross-server source-server dispatch and reservation protocol.
- [x] Per-source-group TeleportAsync dispatch method authored; not yet called by queue orchestration.
- [x] Composite MatchArrivalService admission path authored; not runtime-tested.
- [ ] MatchPlace gameplay runtime composition and role assignment.
- [ ] Automated tests, parser/type validation and live platform verification.

**Truth label:** V2 repository, pure schema, MatchBackend composite facade, source-group dispatch method and arrival branch are source-present. Queue allocation/dispatch orchestration, MatchPlace runtime composition and verification remain incomplete; no end-to-end composite matchmaking is operational or verified.


## OD-065 integration update — 27 December 2026

Source now requires complete ready Members on every group (UserId, JoinOrder, JoinedAt), stores them in the V2 composite record and validates the exact roster/group mapping. `ClaimGroup` now persists per-player attempt IDs before launch; repeated same-attempt claims with changed payload are rejected. `RecordArrival` cannot overwrite a definitive failure; repeated exact failure events are idempotent; arrival remains monotonic. MatchBackend and MatchArrivalService use the pure helpers through the private facade.
