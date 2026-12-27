# OD-065/066/067 Matchmaking and Party Implementation Status

**Canonical vault branch:** `codex/rs-od065-canonical-source-sync-v3`  
**Derived source PR:** [Afterlife #10](https://github.com/enginejank-arch/Afterlife/pull/10) (draft; source mirror is not the canonical authority)  
**Vault synchronization PR:** [Obsidian #102](https://github.com/enginejank-arch/obsidian-afterlife/pull/102) (draft)  
**Status:** Partial implementation; not operational end-to-end  
**Authority:** OD-060 and OD-065–OD-068  
**V1 scope:** Exactly five dedicated threat/map pairings. Expansion candidates remain outside MapCatalog and queue admission.

## Implemented

### Social lobby and party boundary
- `MultiplayerConfig`: 1–24 social-lobby members; 2–12 standard match participants; target/preferred 12; 30-second fill window; exactly one human Threat Controller.
- `LobbyPolicy`: validates social membership against 1–24 separately from match roster limits; social lobby `CanStart` now returns `PartyQueueRequired`.
- `LobbyService`: remains the 1–24 social staging-area authority. Whole-lobby queue snapshots, locks and queue fields were removed.
- `PartyService`: separate party authority; parties contain 2–3 members and are indivisible Survivor-only groups. Unaffiliated solo players are independent queue groups eligible for either Survivor or Controller. Party IDs/generations/revisions are distinct from LobbyId/LobbyRevision.
- `WaitingRoomServer`: exposes create/invite/join/leave/get-party actions; party changes and invitations are sent through the existing RuinedSeason lobby notification remote. The legacy whole-lobby StartLobby action is blocked with `PartyQueueRequired`.
- Party queue snapshots, group locks, generation fencing, unlock/requeue decisions and departure invalidation are implemented in PartyService. Queue actions are not exposed to clients until the durable global worker is integrated.

### Map and runtime safety
- `MapCatalog`: exactly five V1 map IDs and paired pillars/controllers. Every entry remains `RuntimeReady=false`.
- `MapVoteService`: votes across the five known V1 destinations.
- `LobbyService` and `LobbyPolicy`: accept only known V1 map IDs.
- `PartyService.QueueGroup`: rejects maps that are not runtime-ready.
- `MapLoader`, `ObjectiveService`, `MatchService` and `MatchBackend`: fail closed when the selected map is not runtime-ready.
- Map catalog identity does not imply authored templates, objective manifests or playable runtime content.

### Queue, role and reservation foundation
- `MatchmakingPolicy`: deterministic best-fit whole-party packing; parties remain Survivor-only; solo groups are the only Controller-eligible candidates. No roster launches without at least one Controller-eligible solo group, at least two participants, and the 12-player/30-second rules.
- `MatchmakingQueueRepository`: durable Q_GLOBAL ledger, independent GroupId/LobbyId, GroupKind, GroupGeneration, GroupRevision, RoleEligibility, worker lease fencing, two-phase source group lock acknowledgements, exact roster freeze, abort/unlock outboxes for every selected group, per-group dispatch outbox and terminal compaction.
- Repository reservation creation has an injectable runtime-readiness guard; production defaults to MapCatalog readiness. Contract tests inject a ready-map fixture only to exercise queue transactions.
- `MatchBackend`: preserves group metadata and rejects unknown/unready maps.
- `MatchService` and `RoleService`: validate party group sizes and generation consistency, and restrict Threat Controller selection to solo-eligible roster members.
- `MatchRecordRepository` and `MatchBackend` canonical composition are preserved in WaitingRoomBootstrap and MatchPlaceBootstrap.
- Studio contract-test sources and `test.project.json` are present.

### Shop compatibility
- Preserves the latest Outfitter & Exchange implementation: ShopService, ShopController, CosmeticCatalog, CatalogPublicationValidator, PurchaseFingerprint, JunctionShopAreaService, MonetizationService, MonetizationCatalog and PlayerDataService.
- WaitingRoomBootstrap composes the shop and party services while preserving MatchRecordRepository → MatchBackend → MatchCoordinator.
- Commerce remains disabled; no live product/pass IDs or purchase grants are approved.

## Not implemented / release blockers

1. Durable matchmaking worker composition in WaitingRoomBootstrap.
2. MessagingService wake-up/polling, global queue reconciliation and worker restart recovery.
3. QueueService orchestration from PartyService group snapshots into MatchmakingQueueRepository.
4. Compatible Forming-match fill and active Survivor-only backfill gates.
5. Composite `M_<MatchId>` repository and MatchBackend V2 facade; legacy `L_<LobbyId>` path must not be reused as a whole-lobby match roster.
6. Per-source-group dispatch consumer, exact per-player transfer attempt IDs, LaunchUnknown handling and arrival reconciliation.
7. Client party UI and party status presentation; the server API is implemented.
8. Client queue UI/status, intentionally withheld until the worker is complete.
9. Complete MatchPlace gameplay composition, including map/objective/threat runtime initialization.
10. All five map templates, spawn/resource/shelter geometry, objective manifests, threat logic, disaster controllers and runtime validation.
11. Commerce remains disabled pending approved catalog IDs/grants and purchase/receipt testing.
12. No Luau parser/type-check, Roblox Studio execution, multi-server test, restart/fault-injection test, purchase sandbox or human playtest has been executed.

## Non-negotiable safety gates

- Never treat a social lobby as a match roster.
- Never split a 2–3-player premade party.
- Never assign a premade party member as the Threat Controller.
- Never launch without at least one solo Controller-eligible participant and at least one Survivor.
- Never launch an unready map.
- Never treat source scaffolding or a GitHub commit as runtime verification.
- Keep all expansion candidates post-V1 and outside MapCatalog, map voting, lobby destinations and shop SKUs until separately approved.

## Next milestones

A. Add the durable MatchmakingQueueService/worker that consumes PartyService groups, enforces controller eligibility, and reserves exact 2–12 rosters.  
B. Implement composite M_<MatchId> records and MatchBackend V2 source-group dispatch, preserving legacy L_<LobbyId> records.  
C. Add compatible Forming-match allocation and complete restart/partial-arrival reconciliation.  
D. Complete MatchPlace composition and authored map runtime readiness evidence.  
E. Add client party/queue presentation after server contracts are stable.  
F. Execute Luau checks, Studio contract tests, multi-server races, worker restart, missed/duplicate message, partial arrival, party departure and legacy transfer compatibility tests.
