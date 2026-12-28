# Ruined Season — system and dependency map

## Runtime flow

```text
Owner decisions / project canon
  ├─ Lobby + Party + Map selection
  │    └─ Durable matchmaking queue
  │         └─ Atomic group reservation + dispatch outbox
  │              └─ MatchBackend / MatchRecordRepository
  │                   └─ MatchArrivalService (sole admission gate)
  │                        └─ MatchPlace composition root
  │                             ├─ Profiles + role assignment
  │                             ├─ Map catalog / manifest / MapLoader
  │                             ├─ Objectives + trusted interactions
  │                             ├─ Threat / combat / survivor state
  │                             └─ Inventory / resources / crafting / shelter
  │                                  └─ Results + reward plan + return ledger
  │                                       └─ Return transfer / lobby continuity
  ├─ Shop catalog + purchase service (store-owned)
  │    └─ Profile entitlement / ownership / equip
  └─ UI clients consume authoritative server snapshots and remotes

CI structural checks → Luau parse/type → service tests → Studio → multi-server
→ full player journey → release acceptance
```

## Foundational services and boundaries

- **Policy/contracts:** Owner decision register, map portfolio, API contracts and versioned data shapes.
- **Lobby/group:** LobbyPolicy, LobbyService, PartyService (work in active branch stack), map voting and queue status.
- **Queue/dispatch:** MatchmakingQueueRepository, allocator, atomic group reservations and durable dispatch outbox; MessagingService is wake-up only, not authority.
- **Transfer/admission:** MatchBackend is the public transfer facade; MatchRecordRepository is the durable writer; MatchArrivalService gates admission.
- **Profiles:** PlayerDataService and PlayerProfileSessionService; lease fencing and per-user ordered mutations are critical.
- **Match runtime:** MatchRuntimeService, MatchService, RoleService/RoleHistoryStore, MapLoader, ObjectiveService and future threat/combat/survivor services.
- **Transactions:** Inventory, Resource, Crafting, Shelter and trusted interaction adapters.
- **Results:** MatchResultsRepository aggregate, result/reward ledgers, return transfer and arrival.
- **Commerce:** store-owned catalog, MonetizationService, receipt/entitlement grant and profile ownership.
- **Client:** lobby navigation, snapshots, shop bridge, role-specific HUD and controller presentation.

## Critical ordering constraints

1. Validate configuration and reserve-server identity before constructing runtime.
2. Construct durable repositories and transfer facade before admission.
3. Construct profiles and role/map/objective/gameplay dependencies before opening admission.
4. Subscribe MatchRuntimeService to roster completion before MatchArrivalService starts; do not miss an early event.
5. Admit only exact committed roster members and require their profiles to be ready.
6. Assign roles once against the final roster; party ID is not a Threat eligibility filter.
7. Pin exact MapId and version bundle in the authoritative match context.
8. Finalize result + reward plan + return ledger durably before return begins.
9. Reverse dependency order on teardown; preserve unresolved durable obligations.

## Studio-only / external verification

Production geometry, authored models/rigs, animation/audio/VFX, physics, streaming, camera/controller UX, real teleport/reserved servers, DataStore/MessagingService failure behavior, Marketplace receipts and cross-server concurrency cannot be certified by repository text or static scripts. See [RELEASE_ACCEPTANCE.md](RELEASE_ACCEPTANCE.md).


## Current implementation-stack reconciliation

The canonical source has two substantial, overlapping draft stacks. Treat them as complementary source material, not merge-ready alternatives.

### PR #93 — allocator and composite transfer V2
- Adds pure `MatchmakingAllocator` for existing Forming-match fill, best-fit placement and deterministic first-fit-decreasing packing of whole groups.
- Adds `CompositeMatchTransfer` V2 with additive `M_<MatchId>` records while preserving legacy `L_<LobbyId>` V1 records.
- Adds composite methods to MatchBackend, MatchCoordinator and MatchArrivalService, plus MatchRecordRepository `ReadMatch/UpdateMatch`.
- **Not directly compatible with PartyService groups:** current `BeginCompositeTransfer` calls LobbyService `ValidateStartToken`/`MarkTransferring`; `LaunchCompositeGroup` requires a lobby snapshot in `Transferring`; `_completeLobby` completes the entire lobby. PartyService locks one group while leaving the social lobby Open. A group-scoped V2 adapter is required.
- Its current LobbyService QueueLobby/UnqueueLobby model treats a whole social lobby as one queued group. This is not sufficient for OD-067's independent 2–3-member PartyService groups.

### PR #102 — parties, durable queue primitives and five-map/shop source sync
- Adds PartyService solo/party group snapshots, queue/lock/release APIs, MatchmakingQueueRepository Q_GLOBAL durable ledger, worker lease/fencing, two-phase reservation and per-group dispatch-outbox primitives, plus MatchmakingPolicy.
- Adds MapCatalog/five-map identity, role mapping, map voting/loader and store source integration.
- Does not yet compose/start MatchmakingQueueService, allocator or MessagingService worker in WaitingRoomBootstrap.
- Q_GLOBAL has no durable FormingMatch index or atomic append-to-existing-match transaction. `BeginReservation` reserves selected queued groups but does not commit an ExistingMatchAssignment from the allocator.
- Its MatchBackend, MatchRecordRepository, MatchCoordinator and MatchArrivalService remain on the V1 single-lobby transfer path; CompositeMatchTransfer V2 is not integrated.

### Shared-file conflict

PR #93 and #102 both edit LobbyPolicy, LobbyService, MatchBackend, MultiplayerConfig, the server-services index and the implementation traceability matrix. Their implementations are not interchangeable. Do not merge either branch wholesale or overwrite the other.

### Recommended integration boundary (proposal, not an approved new gameplay rule)

1. PartyService produces trusted solo/2–3-member group snapshots with exact revisions and MapId.
2. MatchmakingQueueRepository persists Q_GLOBAL queue, reservation, outbox and fencing state.
3. Add a durable FormingMatch index and atomic append-to-existing-match transaction; the current queue repository does not yet support the allocator's ExistingMatchAssignments.
4. MatchmakingAllocator performs cross-match allocation, filling compatible existing Forming matches first and packing whole groups.
5. MatchmakingPolicy validates one exact MapId roster, 2–12 total, preferred 12, approximately 30-second fill and valid underfilled expiry.
6. MatchmakingQueueService owns polling/wakeup, source-server group-lock acknowledgements, atomic commit/abort, dispatch claims, retries and restart reconciliation.
7. Adapt MatchBackend + MatchRecordRepository to provide the sole V2 composite transfer writer, with M_<MatchId> additive to V1 L_<LobbyId>; validate a PartyService group lock, not a lobby-wide Transferring state.
8. Each source server dispatches only its own locked group; it must not transition or complete the whole social lobby. MatchArrivalService validates exact durable composite membership.
9. MatchPlaceBootstrap starts the gameplay runtime only after the full committed roster, profiles and exact map/controller/objective readiness are ready.

The allocator/policy split and group-scoped transfer boundary are now recorded in draft contract PR #118 (child of #115). The contracts are not implementation evidence.  MessagingService is wake-up only; durable queue/outbox and transfer records remain authoritative.
