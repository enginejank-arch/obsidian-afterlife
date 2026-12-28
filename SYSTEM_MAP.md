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
- Adds the pure `MatchmakingAllocator` and original composite-transfer V2 foundations; preserve as provenance, not as a wholesale merge target.
- The original PR #93 coordinator/backend is lobby-state scoped and incompatible with PartyService groups. Draft PR #121 replaces that boundary with a group-scoped adapter: exact PartyService lock revisions, per-group dispatch, no lobby-wide state mutation, multiple groups from one LobbyId, and V1 L_/V2 M_ compatibility.
- The old LobbyService QueueLobby/UnqueueLobby model remains unsuitable for independent 2–3-member PartyService groups.

### PR #102 — parties, durable queue primitives and five-map/shop source sync
- Adds PartyService solo/party group snapshots, queue/lock/release APIs, MatchmakingQueueRepository Q_GLOBAL durable ledger, worker lease/fencing, two-phase reservation and per-group dispatch-outbox primitives, plus MatchmakingPolicy.
- Adds MapCatalog/five-map identity, role mapping, map voting/loader and store source integration.
- Does not yet compose/start MatchmakingQueueService, allocator or MessagingService worker in WaitingRoomBootstrap.
- Draft PR #119 adds the durable Q_GLOBAL FormingMatch index, atomic whole-group append, revision fencing and reservation transition. PR #123 adds cancellation, cohort-age recomputation, all-lock readiness and the allocator module. The queue worker still must invoke the allocator and policy per MapId.
- Its MatchBackend, MatchRecordRepository, MatchCoordinator and MatchArrivalService remain on the V1 single-lobby transfer path; CompositeMatchTransfer V2 is not integrated.

### Shared-file conflict

PR #93 and #102 both edit LobbyPolicy, LobbyService, MatchBackend, MultiplayerConfig, the server-services index and the implementation traceability matrix. Their implementations are not interchangeable. Do not merge either branch wholesale or overwrite the other.

### Recommended integration boundary (proposal, not an approved new gameplay rule)

1. PartyService produces trusted solo/2–3-member group snapshots with exact revisions and MapId.
2. MatchmakingQueueRepository persists Q_GLOBAL queue, reservation, outbox and fencing state.
3. PR #119/#123 implement durable FormingMatch create/append/remove/reservation/readiness primitives; the queue worker must use them to commit allocator ExistingMatchAssignments.
4. PR #123 adds MatchmakingAllocator; the worker must invoke it separately for each MapId, filling compatible existing Forming matches first and packing whole groups.
5. MatchmakingPolicy validates one exact MapId roster, 2–12 total, preferred 12, approximately 30-second fill and valid underfilled expiry.
6. MatchmakingQueueService still must own polling/wakeup, source-server group-lock requests/acknowledgements, atomic commit/abort, per-group dispatch outbox, LaunchUnknown and restart recovery.
7. PR #121 adapts MatchBackend + MatchRecordRepository to the sole V2 composite transfer writer, with M_<MatchId> additive to V1 L_<LobbyId>; it validates a PartyService group lock, not a lobby-wide Transferring state.
8. Each source server dispatches only its own locked group; it must not transition or complete the whole social lobby. MatchArrivalService validates exact durable composite membership.
9. MatchPlaceBootstrap still must start the gameplay runtime only after the full committed roster, profiles and exact map/controller/objective readiness are ready.

Draft PR #118 records the v2 contracts; PR #119/#123 implement FormingMatch repository primitives and PR #121 implements group-scoped composite transfer. These remain unmerged and unexecuted in Studio. MessagingService is wake-up only; durable queue/outbox and transfer records remain authoritative.
