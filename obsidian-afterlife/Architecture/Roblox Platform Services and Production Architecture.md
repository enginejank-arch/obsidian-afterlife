# AFTERLIFE — Roblox Platform Services and Production Architecture

**Version:** 1.0  
**Status:** Proposed architecture — requires project-owner approval  
**Research date:** 2026-12-26  
**Scope:** Roblox platform service boundaries for multiplayer, persistence, monetization and operations  
**Execution boundary:** Design and documentation only. No implementation, testing, Studio execution or deployment.

---

## 1. Purpose

This document translates current Roblox Creator Hub platform behavior into explicit AFTERLIFE architecture constraints. It supplements, but does not silently override, the approved Multiplayer Foundation Architecture and API contracts.

The central rule is to assign each kind of state to the correct authority and lifetime:

- Server memory: immediate state owned by one running server.
- MemoryStoreService: temporary, cross-server coordination.
- DataStoreService: durable cross-server and cross-session records.
- MessagingService: best-effort cross-server notification.
- TeleportService: server-authoritative player routing between places and servers.
- MarketplaceService: purchase prompts and receipt processing, with durable grant accounting owned by the game's economy layer.

## 2. Service responsibility matrix

| Platform service | AFTERLIFE responsibility | Must not be treated as |
|---|---|---|
| DataStoreService | Player profiles, permanent inventory, entitlements, durable match/receipt ledger | High-frequency runtime state or a transaction spanning every service |
| MemoryStoreService | Matchmaking queues, temporary leases, short-lived reservations, ephemeral coordination | Permanent proof of match completion or purchase grants |
| MessagingService | Best-effort invalidation and wake-up notifications | Guaranteed event bus or source of truth |
| TeleportService | Server-side group routing using TeleportAsync and TeleportOptions | Proof that all players arrived |
| MarketplaceService | Purchase prompts and ProcessReceipt integration | Durable inventory by itself |
| Server memory | Active match state, current health, timers, transient objectives | Cross-server persistence |

Roblox documentation distinguishes persistent DataStores from temporary MemoryStores. MemoryStore entries expire and are designed for rapidly changing ephemeral data. MessagingService delivery is best-effort and is not guaranteed.

## 3. Matchmaking and transfer architecture

### 3.1 Authority

- LobbyService remains the sole owner of lobby membership and lobby state.
- MatchCoordinator remains the orchestrator of start and transfer operations.
- MatchBackend owns durable match preparation, transfer and arrival records.
- MatchPlace owns admission to its active match runtime.
- Creator Dashboard place access must be configured securely for restricted match subplaces; server-side rejection alone may occur after content begins replicating.
- WaitingRoomServer remains the client request adapter.

### 3.2 Transfer protocol

1. LobbyService authorizes and locks a valid roster.
2. MatchCoordinator creates or resumes the exact start attempt.
3. MatchBackend creates one durable MatchId/TransferId record keyed to the lobby and start attempt.
4. MatchBackend generates a ReservedServerId server-side with HttpService:GenerateGUID(false).
5. The destination routing uses TeleportOptions.ReservedServerId and TeleportService:TeleportAsync().
6. The source server records the launch attempt and per-player outcomes.
7. Destination MatchPlace validates each arrival against its own server identity and the durable roster/transfer record.
8. Each accepted arrival is recorded idempotently.
9. MatchBackend reports Completed only after the approved roster-completion condition is met.
10. MatchCoordinator calls LobbyService completion through its trusted API.

Do not use deprecated ReserveServerAsync/ReservedServerAccessCode patterns for new design work. Roblox's current reserved-server guidance uses a server-generated ReservedServerId with TeleportAsync.

### 3.3 TeleportData trust boundary

TeleportData may carry non-secret correlation fields only. On the destination server, read join metadata through Player:GetJoinData(), validate SourceGameId and SourcePlaceId against the approved source allowlist, and use MatchId/TransferId only as lookup hints. Roblox documents that GetJoinData validates that data was sent by a Roblox server, is associated with the joining player, and identifies the source place, but also warns that teleport data can still be abused. It is not proof of a player's role, inventory, currency, roster membership or authorization.

The destination must use the joining Player.UserId, its own server-side reserved-server identity and the durable transfer record to decide admission. Never authorize a player solely because a MatchId appears in TeleportData. Never use client-side GetLocalPlayerTeleportData as the admission authority.

### 3.4 Partial arrival and failure policy

TeleportAsync initiation is not equivalent to complete arrival. TeleportInitFailed reports player-specific failures. The architecture therefore requires per-player state rather than one boolean "teleport succeeded" field.

Required conceptual states:

- NotAttempted
- LaunchClaimed
- Initiated
- InitFailed
- Arrived
- RejectedAtDestination
- DisconnectedBeforeArrival
- Unknown

Unknown outcomes remain unresolved until authoritative reconciliation. A timeout or exception is not proof that a transfer never started.

**Open product decision:** define how long the destination waits for the roster, whether the match may begin with a reduced roster, what happens to players who fail to arrive, and when the source lobby is safely released. No timeout or reduced-roster threshold is approved in this document.

## 4. Persistence architecture

### 4.1 DataStoreService

Use durable records for:

- Player profile and progression.
- Cosmetic ownership and permanent entitlements.
- Purchase receipt ledger and grant history.
- Match preparation and transfer recovery records.
- Threat-role history, if confirmed as persistent by the game design.
- Durable match results and reward grants.

DataStore access is asynchronous and subject to platform budgets and failures. Runtime gameplay should use validated in-memory profile state rather than making a DataStore request for every frequent action.

### 4.2 MemoryStoreService

Use for:

- Public matchmaking queues.
- Temporary queue claims and leases.
- Short-lived match coordination.
- Temporary cross-server indexes.
- Recoverable caches of durable state.

Every item must have an intentional TTL and cleanup behavior. MemoryStore is not a substitute for permanent player progression, receipt history or completed match records. Design for quotas, throttling, sharding where needed, bounded retries and exponential backoff.

### 4.3 Concurrency and record ownership

Each durable record must have one logical owner and a documented mutation API. Cross-server updates must use concurrency-safe update semantics. Define schema versions, migration rules, duplicate-operation handling, record-size budgets, recovery behavior and retention before implementation.

Do not allow LobbyService, MatchCoordinator, MatchBackend, MatchPlace or the economy system to write one another's private records directly.

## 5. Monetization and economy architecture

### 5.1 Product philosophy

AFTERLIFE's core asymmetrical competition must remain fair. Paid items should emphasize expression, identity, collection and optional social convenience rather than direct competitive power.

Proposed categories, not approved catalog items:

- Survivor cosmetic sets and outfit variants.
- Threat/monster cosmetic variants that preserve silhouette readability.
- Emotes, lobby poses and profile presentation.
- Shelter decoration and personal hub customization.
- Optional private-server or social-group conveniences, subject to platform rules.
- Non-competitive collection and seasonal cosmetic bundles.

Do not sell paid advantages that materially weaken survivors or strengthen the player-controlled threat in a competitive match. Avoid paid access to required objectives, essential resources, or victory conditions.

### 5.2 Economy ownership

The EconomyService should own product definitions, grant rules and entitlement queries. PlayerDataService should own durable player profile persistence. A single server-side ReceiptHandler should own MarketplaceService.ProcessReceipt.

No client may directly grant currency, inventory items, entitlements or product ownership.

### 5.3 Developer Product receipt flow

Roblox's player-data/purchasing guidance describes the receipt handler as a singleton and requires the purchase to be reflected in player data and saved before returning PurchaseGranted.

Required conceptual flow:

1. Receive ProcessReceipt.
2. Validate PlayerId, ProductId and PurchaseId.
3. Load or recover the authoritative player profile.
4. Check whether PurchaseId is already recorded.
5. If already granted, return the appropriate completed result without granting twice.
6. Otherwise apply the grant to the authoritative profile and record PurchaseId in the same durable profile transaction/update.
7. Confirm the durable save.
8. Only then acknowledge PurchaseGranted.
9. If the grant cannot be durably saved, do not acknowledge success; allow Roblox to retry according to its receipt behavior.

The purchase ID is the idempotency key. A one-time consumable must still have a durable receipt history so retries cannot duplicate currency or items.

Prompt completion on the client is not proof that the server granted the purchase. All grant authority remains server-side.

### 5.4 Product catalog governance

Each product definition should include:

- Stable internal ProductKey.
- Roblox ProductId or PassId.
- Display name and localization keys.
- Category and cosmetic/economy classification.
- Price display source and current price policy.
- Grant payload and quantity.
- Repeatability.
- Eligibility and regional/platform restrictions where applicable.
- Refund/reversal handling policy.
- Catalog version and effective date.
- Owner and approval status.

Never hardcode a price as permanently authoritative when platform pricing may change or be personalized. Retrieve/display current platform price through supported APIs and keep the purchase grant keyed to the stable product identity.

### 5.5 Monetization decisions requiring approval

- Which cosmetic categories ship in V1.
- Whether private servers are part of V1 and how they are priced.
- Whether any consumable currency exists.
- Whether paid random-item mechanics are excluded entirely (recommended default: exclude).
- Refund/reversal and negative-balance policy.
- Regional pricing and localization policy.
- Seasonal catalog duration and permanent ownership rules.

## 6. Analytics and operational observability

Define event contracts before implementation. Events must be server-authoritative when they describe gameplay outcomes or purchases.

### 6.1 Core operational events

- LobbyCreated / LobbyClosed
- LobbyMembershipChanged
- MatchStartAuthorized
- MatchPrepared
- TransferLaunchClaimed
- PlayerTeleportInitFailed
- PlayerArrived
- PlayerRejectedAtDestination
- MatchRosterFinalized
- MatchStarted
- MatchEnded
- RewardGrantCommitted
- ReceiptGrantCommitted
- ProfileLoadFailed / ProfileSaveFailed

Each event should carry a correlation ID, schema version, server/place identifiers where appropriate, timestamp and safe categorical reason. Never include StartToken, reserved-server routing secrets, access credentials, raw receipt payloads or unnecessary personal data.

### 6.2 Metrics

Operational metrics should include:

- Lobby creation/join/leave rates.
- Queue wait duration.
- Start authorization rejection reasons.
- Match preparation latency and failure rate.
- Teleport initiation failures per player.
- Partial-arrival frequency.
- Arrival completion latency.
- Match startup cancellation/recovery counts.
- DataStore request failures, throttling and budget pressure.
- MemoryStore quota/throttling indicators.
- Receipt processing retries and grant latency.
- Profile load/save failures.
- Match completion and reward grant consistency.

Do not conflate operational metrics with player retention. D1/D7/D30 retention and payer conversion are cohort/business metrics and must be calculated from appropriate event cohorts, not inferred from public CCU or visits.

### 6.3 Alert and recovery design

For every critical failure class define:
- Severity.
- Detection signal.
- Correlation key.
- Safe automated response, if any.
- Operator action.
- Data needed for investigation.
- Escalation path.
- Privacy and retention limits.

A kill switch may disable new matchmaking, a map, a product, or a reward grant path without deleting in-flight durable records. Any kill switch must have a documented owner and recovery procedure.

## 7. Security and privacy boundaries

- Server owns gameplay state, roles, match admission, rewards and purchase grants.
- Client requests are untrusted input.
- TeleportData is untrusted input.
- MessagingService payloads are notifications, not authorization.
- Secrets and credentials never appear in client-visible data or logs.
- Player data collection must be purpose-limited and documented.
- Retention intervals require explicit policy; do not retain logs or event histories indefinitely by default.
- Operator tools must be access-controlled and auditable.

## 8. Design decisions and unresolved items

| Decision | Current proposal | Status |
|---|---|---|
| New reserved-server routing | TeleportAsync + server-generated ReservedServerId | Proposed platform-aligned design |
| Durable match ledger | DataStoreService | Proposed |
| Temporary matchmaking | MemoryStoreService | Proposed |
| Cross-server notifications | MessagingService as best-effort only | Proposed |
| Arrival authority | MatchPlace server + durable roster/transfer record | Proposed |
| Paid competitive power | Exclude | Recommended design principle |
| Developer Product grant | Singleton receipt handler + durable PurchaseId dedupe | Proposed |
| Partial roster start | Requires owner decision | Open |
| Transfer reconciliation retention | Requires owner decision | Open |
| Receipt/profile retention | Requires policy decision | Open |
| V1 monetization catalog/prices | Requires product approval | Open |

## 9. Future ideas register

These are proposals, not approved V1 requirements:

- A unified MatchIncident record linking lobby, match, transfer, per-player arrival and recovery actions.
- A versioned EconomyCatalog with effective dates and reversible catalog disablement.
- Cosmetic loadout presets that never change gameplay stats.
- A purchase history UI showing grant status and support reference without exposing internal receipt IDs.
- A creator-friendly post-match summary with opt-in share cards that avoid revealing hidden roles during active play.
- An operator dashboard that groups transfer incidents by MatchId and shows only sanitized player identifiers.
- A data dictionary that maps every analytics event to its owner, schema, privacy class and retention rule.
- A profile migration ledger with rollback-safe version transitions.
- Economy sinks that reward play without creating daily attendance pressure.
- A live-ops configuration layer for map rotation and seasonal cosmetic availability, with explicit versioning and rollback.

## 10. Official platform references

1. Roblox Creator Hub — Teleport between places: https://create.roblox.com/docs/projects/teleport
2. Roblox Creator Hub — Teleport to private servers: https://create.roblox.com/docs/projects/teleport-private-servers
3. Roblox Creator Hub — TeleportService API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
4. Roblox Creator Hub — Data stores: https://create.roblox.com/docs/cloud-services/data-stores
5. Roblox Creator Hub — Memory stores: https://create.roblox.com/docs/cloud-services/memory-stores
6. Roblox Creator Hub — Choose between cloud services: https://create.roblox.com/docs/cloud-services/data-stores-vs-memory-stores
7. Roblox Creator Hub — Cross-server messaging: https://create.roblox.com/docs/cloud-services/cross-server-messaging
8. Roblox Creator Hub — Implement player data and purchasing systems: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
9. Roblox Creator Hub — Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
10. Roblox Creator Hub — Player:GetJoinData: https://create.roblox.com/docs/reference/engine/classes/Player
11. Roblox Creator Hub — Access control and confidentiality: https://create.roblox.com/docs/scripting/security/access-control

---

**Document status:** Proposed architecture only. It does not claim that any AFTERLIFE service, purchase flow, analytics pipeline or operational dashboard exists. No implementation or testing was performed.
