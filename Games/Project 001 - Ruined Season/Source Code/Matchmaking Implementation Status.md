# OD-065/066 Matchmaking Implementation Status

**Branch:** `codex/rs-od065-queue-shop-integration-v3` (stacked on the Junction shop-area integration branch)  
**Status:** Partial source implementation; not operational  
**Authority:** Canonical Obsidian decisions OD-060 and OD-065–OD-068  
**V1 scope:** Five dedicated map/threat pairings only. Post-V1 expansion candidates are excluded from MapCatalog and queue admission.

## Implemented in this tranche

- `MultiplayerConfig`: 1–24 social-lobby members, 2–12 match participants, exactly one Threat Controller, target/preferred 12 and 30-second fill.
- `MapCatalog`: stable five-map V1 IDs and paired pillars/controllers; all entries explicitly remain `RuntimeReady=false`.
- `LobbyPolicy`: separate social-lobby capacity and match roster limits; five-map identity validation.
- `MapVoteService`, `MapLoader`, `RoleService`, `MatchService`, `ObjectiveService`: use the shared five-map catalog rather than the former two-map allowlists.
- `LobbyService`: queue/unqueued local snapshots; source PlaceId/JobId capture; revision-fenced local whole-group lock/release, idempotent lock replay, no-op unlock acknowledgement and disconnect invalidation. The current adapter snapshots the entire lobby as one indivisible group; party subgroups within a shared social lobby are not yet modeled.
- `MatchmakingPolicy`: deterministic best-fit whole-group packing, immediate full 12 launch decision, underfilled launch after the 30-second window when at least two players are available, and intact deferral of groups larger than 12.
- `MatchmakingQueueRepository`: one durable global queue ledger, idempotent group enqueue, duplicate-user prevention, worker lease fencing and reservation re-fencing after takeover, two-phase source-group lock acknowledgements, exact roster freeze, abort/unlock outboxes for every selected group (including unacknowledged/in-flight locks), per-group dispatch outboxes and bounded terminal-record compaction.
- `MatchmakingQueueRepositoryV2Test` and `test.project.json`: Studio-run contract test harness.

## Shop compatibility\n\nThis branch is stacked on the latest Junction shop-area integration branch and preserves ShopService, CosmeticCatalog, CatalogPublicationValidator, MonetizationService, PurchaseFingerprint, PlayerDataService, ShopController and JunctionShopAreaService. The WaitingRoomBootstrap keeps the existing shop startup order and adds source PlaceId/JobId injection. Commerce remains disabled and there are no approved live IDs or grants.\n\n## Explicitly not implemented yet

1. QueueLobby/UnqueueLobby are not yet exposed through WaitingRoomServer actions or client UI.
2. Repository is not yet constructed in WaitingRoomBootstrap.
3. MessagingService wake-up subscription, source-server lock RPC, durable polling worker and restart recovery are not yet implemented.
4. Existing compatible Forming matches are not yet represented or filled before new match creation.
5. Composite `M_<MatchId>` record repository and MatchBackend V2 facade are not yet implemented.
6. Dispatch outbox is persisted but not consumed by a source-server transfer adapter.
7. Exact per-player transfer attempt IDs, LaunchUnknown handling, arrival verification and composite completion are not integrated.
8. MatchPlace runtime composition remains separate work tracked by issue #96.
9. No Luau parser/type checker, Studio test, multi-server test, restart/fault-injection test or live runtime verification has been run.

## Safety gates

- Never split a queued group.
- Groups of 13–24 remain intact and deferred.
- Never treat a 24-member social lobby as one match roster.
- Never launch without at least one Survivor and exactly one human Threat Controller; role assignment is performed after complete MatchPlace admission.
- Never treat a MapCatalog entry or lobby destination as runtime readiness.
- Never dispatch a source group's players from a different JobId.
- Never mark the issue complete based on source presence or static checks alone.

## Next source milestones

A. Implement MessagingService lock/dispatch adapter and durable polling worker.  
B. Implement composite match record writer and MatchBackend V2 transfer facade, preserving legacy `L_<LobbyId>` records.  
C. Add existing-Forming match allocation and complete restart/partial-arrival reconciliation.  
D. Wire queue actions and status into WaitingRoomServer/client lobby UI.  
E. Execute Luau checks, Studio contract tests, multi-server races, worker restart, missed/duplicate message, partial arrival and legacy transfer compatibility tests.


## Source branch and integration boundary

Derived implementation PR: https://github.com/enginejank-arch/Afterlife/pull/10 (draft, stacked on the shop-area integration branch). The separate shop integration PR remains its own workstream. The canonical vault source is synchronized separately.

A 1–24 social lobby must not be silently treated as a single 2–12 match roster. Current local queue methods snapshot a lobby as an indivisible group and defer groups larger than 12. Before public matchmaking, implement explicit party/subgroup membership and queue authorization so intact 2/3-player parties can be selected independently without splitting a party or auto-queueing every social-lobby member.
