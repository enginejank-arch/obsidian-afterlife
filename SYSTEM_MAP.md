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
