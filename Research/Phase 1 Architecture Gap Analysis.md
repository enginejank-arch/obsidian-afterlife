# AFTERLIFE — Phase 1 Architecture Gap Analysis

Date: 2026-12-26
Research source: GitHub project vault and implementation repository only.
Status: Active research; findings are not automatic design approvals.

## Canonical project baseline

The dashboard, MultiplayerConfig contract, LobbyPolicy contract, LobbyService contract, and asymmetric multiplayer specification converge on:

- Roblox experience.
- Asymmetric multiplayer survival horror.
- 8 minimum / 10 preferred / 12 maximum players.
- Exactly one player-controlled threat.
- 7–11 survivors.
- Two initial maps: The Forgotten Valley and The Hollow Forest.
- Server-authoritative lobby, match, role, objective, reward, and persistence decisions.

A legacy Game Design Document still says 5–9 players (4–8 survivors plus one threat). The more specific dashboard and multiplayer architecture/configuration documents consistently state 8–12. Implementation currently follows 8–12. The legacy 5–9 text should be corrected in a later design-document cleanup so it cannot silently re-enter code.

## Architecture gaps discovered

### 1. Lobby workflow is larger than LobbyService

The approved architecture includes public matchmaking queue/placement, public map voting before match start, private parties and group continuity, private initial map voting, private next-map voting after a completed match, and keeping a private group together across return-to-hub.

The current LobbyService contract only covers lobby membership, settings, readiness, invites, start locking, and transfer state. Do not overload LobbyService with every matchmaking feature.

Recommended service boundaries for later approval:
- MatchmakingService: public queue, lobby fill, eligibility, and placement.
- PartyService: persistent party membership and private group continuity.
- MapVoteService: server-authoritative vote windows, eligibility, tie resolution, and immutable result.
- LobbyService: remains the sole owner of lobby records and membership.

### 2. Match lifecycle contracts use different state vocabularies

The foundation architecture describes:
Lobby → Forming → Voting → Locking → AssigningRoles → LoadingMap → Preparing → Active → Resolving → Results → Returning → Lobby

The MatchService contract describes:
Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning

These should not be flattened into one oversized state machine. Proposed separation:
- Waiting Room orchestration owns Forming, Voting, Locking, AssigningRoles, and transfer initiation.
- Match-place arrival/bootstrap owns arrival validation and map loading.
- MatchService owns the in-match phases Preparation, Active, Escalation, FinalObjective, Results, and Returning.
- Cross-place transfer records own the handoff and recovery state.

This preserves a clean boundary between lobby orchestration and the match runtime.

### 3. Threat fallback conflict

The initial GDD says an AI threat should be available when no human threat is available. The asymmetric specification describes AI fallback as optional future work pending a final decision. V1 must not promise AI fallback until scope is approved. Human-controlled threat remains the primary documented experience.

### 4. Map-specific rules remain incomplete

- Blackout appears in the GDD as a shared dangerous event, but its exact timing, duration, counterplay, map variation, and V1 inclusion are unresolved.
- Hollow Forest has broad escape and Warden hunting goals, but capture, incapacitation, rescue, and elimination rules are not finalized.
- Forgotten Valley's disaster control limits, flood simulation, objective graph, and evacuation failure states need explicit specifications.
- Warden movement, traversal permissions, attack telegraphs, energy economy, and trap placement need implementation-ready contracts.

### 5. Persistence and economy are not optional production details

The project requires persistent personal housing, progression, role history, cosmetics, and rewards. The transfer backend additionally requires durable records that survive a server process restart.

Before V1 can be called operational:
- Player profile schema and migrations must be versioned.
- Currency grants and purchase grants must be idempotent.
- Developer product receipts must be processed safely and reconciled.
- Gamepass ownership must be checked server-side.
- Reward calculation and reward delivery must be separate from match outcome evaluation.
- DataStore failure behavior must not create duplicate purchases or silently discard earned rewards.
- Cross-server transfer records must distinguish prepared, launched, arrived, completed, rejected, and uncertain states.

### 6. Two-place deployment is a hard architectural dependency

The architecture defines LobbyPlace and MatchPlace. Production MatchBackend cannot be completed until the actual published MatchPlace PlaceId is supplied. Never fabricate a PlaceId or treat a local placeholder as operational.

MatchPlace must validate MatchId, expected reserved server, UserId, roster membership, and transfer association before admitting a player to the match.

## Implementation alignment as of this research pass

Game repository: https://github.com/enginejank-arch/Afterlife

- LobbyPolicy.lua: central lobby limits and structural validation.
- LobbyService.lua: initial in-memory lobby lifecycle and transfer state API.
- MultiplayerConfig.lua: central values, provisional readiness and invitation settings, and an invalid PlaceId startup gate.
- default.project.json: initial Rojo server mapping.

Important: LobbyService's completion idempotency is process-local. It is not a substitute for MatchBackend's required durable transfer ledger. The LobbyService is not yet connected to a bootstrap, RemoteEvent adapter, reserved server backend, or match runtime.

## Owner workflow constraints

- No testing workflows are to be created or run.
- Human playtesting is deferred until a complete, functional, operational, monetized V1 exists.
- Code commits and document review must never be described as proof of runtime correctness.
- Continue updating implementation code and recording deferred ideas in this vault.
- GitHub is the exclusive research and project-development source for this workstream.

## Next research and implementation queue

1. Finish MultiplayerConfig integration and server bootstrap dependency contract.
2. Implement MatchBackend with durable, idempotent preparation and transfer records.
3. Implement MatchCoordinator using a guard claimed before every yielding operation and exact (lobbyId, startToken) identity.
4. Implement WaitingRoomServer with strict payload schemas, server-derived identity, fixed client-safe error mapping, rate limits, and secret-safe snapshots.
5. Implement MatchPlace arrival validation and MapLoader contract.
6. Implement RoleService fair threat rotation and persistence strategy.
7. Implement MatchService runtime lifecycle.
8. Implement MapVoteService, MatchmakingService, and PartyService as separate systems.
9. Specify receipt processing, economy ledger, progression migrations, and cosmetic monetization.


## GitHub-only platform research — Roblox Creator Docs

Reviewed official Roblox documentation in the GitHub repository Roblox/creator-docs (documentation commit c8bbcdb645a1c1530019f35c33c5dcc8d6668d81).

### Reserved match server API correction

The current MatchBackend contract describes legacy ReserveServerAsync / ReservedServerAccessCode fields. Official creator documentation says the legacy access-code flow remains for backward compatibility and is not recommended for new work. The documented modern pattern uses a generated ReservedServerId with TeleportOptions.ReservedServerId and TeleportService:TeleportAsync.

Consequences for AFTERLIFE:
- Update the prepared-match schema: distinguish ReservedServerId from legacy AccessCode; do not require an AccessCode for the modern path.
- Store the stable ReservedServerId against the exact match/start idempotency key.
- Use TeleportOptions.ReservedServerId for routing.
- Treat TeleportAsync request completion as distinct from player arrival and transfer completion.
- Handle TeleportInitFailed and partial group arrival.
- MatchPlace should compare the reserved-server identity and authoritative backend record; do not treat client-readable TeleportData as authorization.
- Keep actual MatchPlace PlaceId unset until supplied from the published experience.

Official source: https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/projects/teleport-private-servers.md

### Persistence and cross-server consistency

Official data-store guidance recommends UpdateAsync for values that depend on current state or may be written by multiple servers. Player data should generally be buffered in memory rather than writing on every gameplay action; periodic and critical checkpoints are needed. Retries must preserve per-key ordering and use bounded exponential backoff with jitter. Session locking is important when multiple servers could otherwise mutate one player's profile concurrently.

Consequences for AFTERLIFE:
- Build profile persistence around a small, versioned player record and explicit schema migrations.
- Use atomic UpdateAsync transitions for durable transfer ledger records and currency/purchase grants.
- Add session-lock ownership and lease/recovery semantics before persistent progression goes live.
- Serialize writes per key; do not allow delayed retries to overwrite newer state.
- Keep temporary matchmaking data in MemoryStore only when its expiry semantics are acceptable; it is not the durable source of truth for completed purchases or transfer history.

Official sources:
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/data-stores/best-practices.md
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/data-stores/player-data-purchasing.md

### Developer product receipt integrity

Official Creator Docs and Roblox's current best-practice guidance state that MarketplaceService.ProcessReceipt should be assigned once in one server Script for all developer products. Granting must be idempotent by PurchaseId, and the purchase record and reward grant should be committed atomically with UpdateAsync. Return PurchaseGranted only after the grant is durably saved; otherwise return NotProcessedYet. PromptProductPurchaseFinished is not proof of a successful purchase and must not be used as the grant authority.

Consequences for AFTERLIFE:
- Create one central receipt processor, not one callback per product or UI.
- Persist handled PurchaseIds alongside the entitlement/currency grant atomically.
- Replayed receipts must not double-grant.
- Do not acknowledge a receipt if the durable grant did not commit.
- Define a receipt recovery path when the player is no longer in the server.
- Monetization cannot be called operational until receipt processing and persistent grants are implemented.

Official sources:
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/production/monetization/developer-products.md
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/data-stores/player-data-purchasing.md

### New work items from platform research

1. Revise MatchBackend prepared-match schema around ReservedServerId and TeleportOptions, not legacy access codes.
2. Specify TeleportInitFailed handling and partial-arrival recovery.
3. Design durable transfer ledger using atomic per-key UpdateAsync transitions.
4. Design player profile session locking, ordered write queues, migrations, and safe recovery.
5. Implement one ProcessReceipt owner with PurchaseId-idempotent atomic grants.
6. Keep V1 monetization cosmetic-first and never make survival power or threat strength purchasable.


### Secure teleport source validation

Official Roblox Player:GetJoinData documentation states that server-sent teleport data is associated with the player and includes SourcePlaceId and SourceGameId when a server initiates the teleport. It also warns that teleport data is transmitted by the client and sensitive values should not be placed there.

Implementation consequence:
- MatchArrivalService now checks SourcePlaceId against the configured LobbyPlaceId and SourceGameId against the current experience GameId.
- TeleportData contains only non-secret MatchId and LobbyId.
- The backend still validates MatchId, roster membership, and actual game.PrivateServerId against the durable ReservedServerId record.
- StartToken and ReservedServerId are never sent to clients.

Official source:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/reference/engine/classes/Player.yaml

### Role history concurrency design

The RoleHistoryStore now uses per-user DataStore version compare-and-commit plus a separate per-match selection record. This avoids relying on an in-memory match server history and prevents two concurrent matches from committing the same candidate from a stale per-user version. A match selection is idempotent by MatchId across process restarts.

The selected lobby tenure is carried in the transfer record as JoinedAt and JoinOrder. MatchArrivalService copies only backend-verified tenure to server-side Player attributes. RoleService uses that timestamp as the final fairness tie-break.

This is intentionally a DataStore-backed persistent record. MemoryStore is reserved for temporary, expiring coordination and queue state; official Roblox documentation explicitly warns not to use MemoryStore for persistent player records.

Official sources:
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/memory-stores/hash-map.md
- https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/memory-stores/best-practices.md

### Remote boundary review

Official client-server security guidance requires context/permission validation, type/structure validation, value validation, and rate limiting. It specifically calls out NaN and infinity as valid number types that must be rejected.

Implementation alignment:
- WaitingRoomServer uses action-specific allowed-field schemas.
- Caller identity is derived from the RemoteFunction Player parameter.
- TargetUserId is resolved server-side to a connected Player.
- LobbyId lengths, capacities, readiness values, revisions, vote durations, and map IDs are validated by the adapter or owning service.
- Per-action token buckets are configured centrally.
- Safe response reasons are allowlisted; internal exception text is not returned.

Official source:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/scripting/security/client-server-boundary.md

## Additional committed modules since previous log entry

- RoleHistoryStore.lua: persistent role history with per-user compare-and-commit and per-match idempotency.
- MapLoader.lua: server-side map template validation and cloning.
- MatchService.lua: authoritative phase machine, server timers, outcome evaluation, and disconnect-policy injection.
- MatchBackend now persists lobby JoinOrder and Unix JoinedAt, and returns verified tenure metadata at arrival.
- MatchArrivalService now validates SourcePlaceId and SourceGameId in addition to reserved-server identity.
- MultiplayerConfig now requires distinct LobbyPlaceId and MatchPlaceId; both default to invalid zero sentinels.


### Persistent profiles and purchase fulfillment

The current code now has a versioned DataStore profile with session leases, atomic currency/experience mutations, cosmetics, reward transaction IDs, and PurchaseId receipt records. PlayerProfileSessionService loads profiles in the Waiting Room and only after verified admission in MatchPlace. WaitingRoomServer refuses actions until the profile is loaded.

MonetizationService is the sole ProcessReceipt owner in each place bootstrap. It delegates to PlayerDataService. The catalog is intentionally empty because real Creator Hub ProductIds and GamePassIds have not been created or supplied. No monetized product is operational yet.

Important implementation boundaries:
- RewardTransactions and Receipts are durable idempotency ledgers in the profile record; ledger growth/compaction requires a deliberate design that preserves idempotency.
- Future profile schema changes require explicit migration modules; future schemas are rejected rather than overwritten.
- Session lease retry/grace behavior still needs operational tuning.
- Product receipt grants are atomic with PurchaseId recording in the same profile UpdateAsync.

### Objective and match runtime boundaries

ObjectiveService now validates a server-owned acyclic dependency graph, tracks objective state/progress/contributors, deduplicates server-generated interaction IDs, and enforces Survivor versus Threat role access. It intentionally does not validate distance, line of sight, tool ownership, or client input; trusted world-interaction adapters must do that before calling UpdateProgress.

MapLoader and MatchService provide initial server-side map loading and phase/timer orchestration. MatchRuntimeService waits for durable full-roster arrival and profile readiness. The MatchPlace bootstrap does not yet construct the full match dependency graph because map assets, RewardPolicy, and threat disconnect policy are unresolved.

### Bounded transfer recovery

MatchBackend now persists per-player failure and retry leases, retries only failed non-arrived players into the same ReservedServerId, and caps both per-player retries and full-roster launch attempts. MatchCoordinator runs bounded live-server watchers for uncertain starts/transfers and closes the lobby only after durable Completed.

Process-restart recovery remains an open production gate: watcher state is in memory and there is no startup enumeration/index for all pending records. Operator reconciliation UI and alerts are also missing.


### Developer product receipt concurrency research

The current official Roblox Creator Docs revision describes ProcessReceipt as the legacy developer-product callback and BindReceiptHandler as a newer alternative. ProcessReceipt remains supported and must be configured once per server-side Script for all developer products.

Important documented guarantees and risks:
- A receipt may be delivered again if it remains unresolved.
- There is no time-based retry; it is retried on another purchase or when the user rejoins.
- The same receipt callback can run on two different servers at the same time.
- A PurchaseGranted result may still fail to be recorded by Roblox, leaving the receipt unresolved.
- The player must be on a server for the callback to fire.
- PurchaseId must be persisted with the grant before acknowledging the receipt.

Implementation alignment:
- MonetizationService is the single ProcessReceipt owner per server bootstrap.
- PlayerDataService stores PurchaseId and the grant in the same atomic profile UpdateAsync.
- Concurrent duplicate callbacks are deduplicated by PurchaseId.
- The callback returns NotProcessedYet for unavailable players, unknown products, and persistence failures.
- A future migration to BindReceiptHandler can be considered if the product catalog grows or Robux transfer receipts are added; it is not required for the current developer-product-only design.

Official source:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/reference/engine/classes/MarketplaceService.yaml

Session-locking purchase guidance:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33c5dcc8d6668d81/content/en-us/cloud-services/data-stores/player-data-purchasing.md
