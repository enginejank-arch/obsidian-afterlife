# Ruined Season — interface and data-contract registry

This is a navigation/ownership index, not a duplicate API specification. The matching API Contract document and current source implementation own the exact signatures and schemas. Update this index when an interface is added or superseded.

| Contract / boundary | Current source or consumer | Required invariant | Owner |
|---|---|---|---|
| LobbyPolicy / LobbyService | `src/server/Services/LobbyPolicy.lua`, `LobbyService.lua` | 1–24 social lobby; authoritative revisioned lobby snapshot | WS-03 |
| MultiplayerConfig | `MultiplayerConfig.lua`; consumers in LobbyPolicy, MatchmakingPolicy, MatchBackend, MatchmakingQueueRepository, MatchService and RoleService | One source of truth for lobby 1–24, match 2–12, one Threat, preferred 12 and 30-second fill; PR #90/#102 field-name conflict tracked in issue #113; contract PR #114; source alignment candidates PR #115/#116 | WS-03; WS-01 integrates |
| Party/group contract | PartyService and queue admission | Group identity and atomic admission are distinct from role eligibility | WS-03; WS-01 integrates |
| Map identity/catalog | MapCatalog, MapVoteService, MapLoader and five manifests | Stable MapId; exact selection preserved; no fallback substitution | WS-02 owns content; integration owner owns shared catalog/loader |
| Queue repository/allocator | MatchmakingQueueRepository, allocator, worker, dispatch outbox | Durable queue age/revision, atomic whole-group reservation, fencing and restart recovery | WS-03 |
| MatchBackend | `src/server/Services/MatchBackend.lua` | Sole public transfer facade; no second transfer writer | WS-03 / WS-01 integration |
| MatchRecordRepository | `src/server/Services/MatchRecordRepository.lua` | Sole durable transfer-record writer; preserve legacy compatibility | WS-06 persistence owner |
| MatchArrivalService | `src/server/Services/MatchArrivalService.lua` | Sole MatchPlace admission gate; exact reserved-server/roster validation | WS-01 |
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

PR #90 uses `LobbyMinimumPlayers`/`LobbyMaximumPlayers`/`MatchMinimumPlayers`/`MatchMaximumPlayers`/`ThreatCount`; PR #102 uses `LobbyMinimumMembers`/`LobbyMaximumMembers`/`MinimumPlayers`/`MaximumPlayers`/`PreferredPlayers`/`MatchmakingFillSeconds`. The values are aligned, but the schemas are not. See issue #113 and PRs #114–#116. The field names are an engineering integration choice, not a new owner-approved gameplay decision.

## Contract change procedure

1. Identify the canonical API Contract and every producer/consumer.
2. Assign one owner for the contract and implementation.
3. Record compatibility/versioning and migration behavior.
4. Update producer, consumers, tests and this index in a coordinated stack.
5. Reject silent field renames, default changes or identity substitution.
6. Capture test evidence and handoff before marking the contract integrated.
