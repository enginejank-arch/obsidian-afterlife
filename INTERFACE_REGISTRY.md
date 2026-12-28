# Ruined Season — interface and data-contract registry

This is a navigation/ownership index, not a duplicate API specification. The matching API Contract document and current source implementation own the exact signatures and schemas. Update this index when an interface is added or superseded.

| Contract / boundary | Current source or consumer | Required invariant | Owner |
|---|---|---|---|
| LobbyPolicy / LobbyService | `src/server/Services/LobbyPolicy.lua`, `LobbyService.lua` | 1–24 social lobby; authoritative revisioned lobby snapshot | WS-03 |
| MultiplayerConfig | `MultiplayerConfig.lua`; consumers in LobbyPolicy, MatchmakingPolicy, MatchBackend, MatchmakingQueueRepository, MatchService and RoleService | One source of truth for lobby 1–24, match 2–12, one Threat, preferred 12 and 30-second fill; PR #90/#102 field-name conflict tracked in issue #113; contract PR #114; source alignment candidates PR #115/#116 | WS-03; WS-01 integrates |
| Party/group contract | PartyService and queue admission | Group identity and atomic admission are distinct from role eligibility | WS-03; WS-01 integrates |
| Map identity/catalog | MapCatalog, MapVoteService, MapLoader and five manifests | Stable MapId; exact selection preserved; no fallback substitution | WS-02 owns content; integration owner owns shared catalog/loader |
| Queue repository/allocator | MatchmakingQueueRepository (PR #102/#115/#119/#123), MatchmakingAllocator (PR #93), MatchmakingPolicy (PR #102/#109/#115), missing MatchmakingQueueService worker | Durable queue age/revision, atomic whole-group reservation, existing-Forming fill, fencing and restart recovery | WS-03 |
| MatchmakingQueueService | V2 contract in PR #118; FormingMatch create/append/reservation in PR #119 and removal/cancellation/readiness in PR #123; worker orchestration remains missing | Sole orchestration owner for Q_GLOBAL, local PartyService locks, allocator, dispatch outbox, MessagingService wake-up/polling and recovery | WS-03 |
| CompositeMatchTransfer V2 | `CompositeMatchTransfer.lua` and composite MatchBackend/MatchCoordinator/MatchArrivalService methods on PR #93 | Group-scoped `M_<MatchId>` aggregate in PR #121; preserves V1 `L_<LobbyId>`, supports multiple parties per lobby, validates exact lock revisions and player attempts; does not mutate whole-lobby state | WS-03 transfer owner; WS-01 admission integration |
| MatchmakingAllocator / MatchmakingPolicy | Allocator source in PR #123; PR #102 per-map roster policy | Explicit outer allocation vs per-match roster policy boundary; worker must invoke per MapId; whole groups only; fill existing Forming matches first | WS-03
| MatchBackend | `src/server/Services/MatchBackend.lua`; group-scoped composite methods in PR #121 | Sole public transfer facade; validates exact group lock and teleports only local members | WS-03 / WS-01 integration |
| MatchRecordRepository | `src/server/Services/MatchRecordRepository.lua`; V2 `ReadMatch/UpdateMatch` on PR #121 | Sole durable transfer-record writer; additive M_<MatchId> V2 and unchanged L_<LobbyId> V1 | WS-06 persistence owner; WS-03 transfer integration |
| MatchArrivalService | `src/server/Services/MatchArrivalService.lua`; V1 and V2 composite arrival in PR #121 | Sole MatchPlace admission gate; exact reserved-server, MatchId, GroupId, user and attempt validation | WS-01 |
| PlayerDataService / ProfileSession | PlayerDataService, PlayerProfileSessionService | Lease fencing, one ordered per-user mutation stream, stale-writer rejection | WS-06 |
| MatchContext | MatchService, MapLoader, objectives, roles, gameplay | Immutable MatchId, exact MapId and pinned content/catalog versions | WS-01 |
| Role assignment | RoleService, RoleHistoryStore | Exactly one human Threat Controller; 1–11 Survivors; role chosen independently of party ID | WS-01 / WS-03 |
| Objective interactions | ObjectiveService + trusted world interaction adapter | Server verifies object, distance, role, roster, prerequisites, rate and progress | WS-05 / WS-02 |
| Gameplay transactions | Inventory/Resource/Crafting/Shelter services | Atomic candidate-state commit, revision and idempotency; no client grants | WS-05 |
| Threat/controller actions | Monster/Disaster controller services and remotes | Server-authoritative eligibility, cooldown, range, telegraph and counterplay | WS-01 / WS-02 |
| Results aggregate | MatchResultsRepository | One durable MatchId aggregate for result, reward plan, grant ledger and return ledger | WS-06 |
| Purchase/entitlement | Store-owned ShopService/MonetizationService + profile | Platform receipt validation, idempotent durable grant and ownership refresh | Store agent; WS-06 profile integration |
| Return transport | ReturnTransferBackend / ReturnArrivalService | Per-player durable return state; no silent party merge | WS-06 |

## Active schema conflict

PR #90 and #102 originally used different field names. PR #115 aligns #102 consumers to LobbyMinimumPlayers/LobbyMaximumPlayers/MatchMinimumPlayers/MatchMaximumPlayers; PR #116 adds PreferredPlayers=12 and MatchmakingFillSeconds=30 to #90; PR #114 records the contract. Issue #113 remains open until the two stacks are integrated and all consumers/tests pass. Field names are an engineering integration choice, not a new owner-approved gameplay decision.

## Contract change procedure

1. Identify the canonical API Contract and every producer/consumer.
2. Assign one owner for the contract and implementation.
3. Record compatibility/versioning and migration behavior.
4. Update producer, consumers, tests and this index in a coordinated stack.
5. Reject silent field renames, default changes or identity substitution.
6. Capture test evidence and handoff before marking the contract integrated.
