# RUINED SEASON — Implementation Blueprint: Copy Economy, Trading and UI

**Document ID:** RS-IMPL-BLUEPRINT-001  
**Status:** Engineering contract for Codex implementation; no Roblox source code has been changed by this document.  
**Authority:** Owner-approved repeatable Developer Product copies, death-loss rules, passive trade invitations, and mutual five-second countdown.  
**Primary game repository:** `enginejank-arch/Afterlife`  
**Primary vault branch:** `production/ruined-season-shop-catalog-expansion`

## 0. Implementation rule

This is a build contract, not permission to bypass source reconnaissance. Before editing, Codex MUST inspect the current game repository default branch, all active shop branches and PRs, the latest source commits, Rojo mappings, Studio DataModel, and every service named below. The source audit snapshot inspected while authoring this blueprint was game commit `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`; it is a snapshot, not a claim that this remains the newest shop branch.

The inspected baseline has:
- `src/server/Services/MonetizationService.lua`: one ProcessReceipt owner; catalog grant processing delegates to `PlayerDataService:GrantPurchase`.
- `src/server/Services/MonetizationCatalog.lua`: intentionally empty DeveloperProducts and GamePasses.
- `src/server/Services/PlayerDataService.lua`: schema v1, `OwnedCosmetics[CosmeticId] = true`, `EquippedCosmetics`, receipt/reward ledgers and JobId-based profile session lock.
- `src/server/WaitingRoomBootstrap.server.lua` and `src/match/MatchPlaceBootstrap.server.lua`: separate bootstraps; monetization starts in both.
- No production InventoryService, ShopService, TradeService, client UI architecture or trade remotes were found in the inspected source baseline.
- README states MatchPlace gameplay runtime is not fully composed and the project is not production-ready.

Do not assume a service exists because a vault design mentions it. Reconcile actual files and current branch before planning edits.

## 1. Target source tree

Codex may adapt names to current conventions, but it must preserve one owner per responsibility and record any deviation.

```text
src/
  shared/
    Contracts/
      CosmeticTypes.lua
      EconomyRemoteContracts.lua
      TradeRemoteContracts.lua
      UIStateTypes.lua
    Catalog/
      CosmeticCatalog.lua              # client-safe presentation metadata only
  server/
    Services/
      MonetizationCatalog.lua           # server-only ProductId -> immutable grant
      MonetizationService.lua           # sole ProcessReceipt owner
      PlayerDataService.lua             # profile lease + durable profile mutations
      InventoryService.lua              # copy counts, equip, reserve, consume, release
      ShopService.lua                   # server catalog snapshot and purchase intent validation
      TradePolicyService.lua             # friendship + PolicyService + price-level checks
      TradeService.lua                  # invites, sessions, offers, confirmations, countdown
      TransferJournalService.lua        # durable cross-profile transfer coordinator/recovery
      MatchCosmeticReservationService.lua# match lock and death result consumption/return
    Controllers/
      ShopRemoteController.lua
      InventoryRemoteController.lua
      TradeRemoteController.lua
    WaitingRoomBootstrap.server.lua
  client/
    Controllers/
      ShopController.client.lua
      InventoryController.client.lua
      ExchangeController.client.lua
      NotificationController.client.lua
      HUDController.client.lua
    UI/
      DesignTokens.lua
      Components/
      Screens/
        ShopScreen.lua
        InventoryScreen.lua
        ExchangeScreen.lua
        TradeSessionScreen.lua
        SettingsScreen.lua
      HUD/
        LobbyHUD.lua
        MatchHUD.lua
```

If current Rojo mapping does not include `src/shared` or `src/client`, update project mappings deliberately and verify the resulting Studio instances. Do not place client-trusted catalog grants or secrets in ReplicatedStorage.

## 2. Domain model and invariants

### 2.1 Cosmetic definition

Each catalog definition is immutable/versioned and has:
- `CosmeticId` (stable internal string; primary identity)
- `CandidateId` (for example RS-SURV-001)
- `Category` (SurvivorOutfit | ThreatPresentation | Emote | ProfileBanner)
- `DisplayName`, `Description`, `ThumbnailAssetId` (verified asset only)
- `RoleCompatibility` / `EquipSlot`
- `PersistenceClass` (DeathConsumable | Persistent)
- `CatalogStatus` (Draft | QA | Approved | Active | Retired)
- `GrantDefinitionVersion`
- `ProductId` (server-only association, never the primary key)
- `ProposedDefaultPrice` (editorial metadata only; never used as runtime displayed price)
- `CreatorHubVerified` and evidence reference.

The server catalog maps ProductId to a frozen grant envelope. Client presentation metadata is a separate safe projection and must not contain secret grant logic.

### 2.2 Profile schema target

Target schema version: `3` (Codex must reconcile actual schema/version before migration).

```lua
{
  SchemaVersion = 3,
  Revision = 0,
  Inventory = {
    AvailableCounts = { [CosmeticId] = integer },
    Equipped = {
      SurvivorOutfit = CosmeticId?,
      ThreatPresentation = CosmeticId?,
      EmoteSlots = { [slot] = CosmeticId },
      ProfileBanner = CosmeticId?,
    },
    ActiveReservations = {
      [ReservationId] = {
        CosmeticId = string,
        MatchId = string,
        Role = string,
        State = "Reserved",
        CreatedAt = number,
        DefinitionVersion = integer,
      }
    },
    TransferLocks = { [TransferId] = { [CosmeticId] = integer } },
  },
  Receipts = { [PurchaseId] = { ProductId, GrantFingerprint, AppliedAt } },
  TransferInbox = { [TransferId] = { State, PayloadFingerprint, ... } },
  TransferOutbox = { [TransferId] = { State, PayloadFingerprint, ... } },
  SessionLock = { JobId, LeaseToken, ExpiresAt },
}
```

This is a logical schema. Keep persisted state compact. Do not create one persistent row per un-equipped copy. Available units are fungible integer stacks. A unique ReservationId is created only when a copy becomes equipped/match-reserved or individually locked for transfer. Bound all maps and ledgers with explicit retention/partitioning policies.

**Invariants**
1. Every AvailableCounts value is a finite non-negative integer.
2. A copy is in exactly one state: Available, Equipped, MatchReserved, TransferLocked, Consumed. It cannot be counted in two states.
3. Only server code changes inventory. Client sends CosmeticId + quantity intent, never a trusted count, CopyId, ProductId grant, owner ID or balance.
4. A ProductId is not a CosmeticId.
5. A new Roblox PurchaseId grants exactly one unit; replay of the same PurchaseId grants zero additional units.
6. A consumed copy is not recreated by a duplicate death/result callback.
7. A transfer never creates or destroys net copies; it changes ownership only after durable commit/recovery rules.
8. No profile mutation is accepted without the active acquisition-specific profile lease token/fence.
9. A failed/uncertain persistence operation is not reported to clients as success.

## 3. Purchase and receipt contract

### 3.1 Purchase path

1. Client receives an active shop snapshot from ShopService.
2. Client requests purchase of a listed CosmeticId; server verifies catalog status Active and ProductId association.
3. Server sends the current ProductId to `MarketplaceService:PromptProductPurchase` through the client-side purchase prompt path only after server validation.
4. Client purchase completion events are UX signals only; they do not grant inventory.
5. Roblox invokes the one chosen server-owned receipt-processing architecture. The current source uses MarketplaceService.ProcessReceipt; current Creator Hub also documents MarketplaceService:BindReceiptHandler(Enum.ReceiptType.DeveloperProduct). Codex must verify current engine support and choose deliberately. The two APIs return different enums; filtered bound handlers take precedence over catch-all handlers and unclaimed receipts can fall through to ProcessReceipt. Do not register overlapping grant owners.
6. MonetizationService validates receipt fields, maps ProductId to a versioned grant, waits for the correct loaded profile/lease, then calls the durable purchase-grant transaction. ProcessReceipt callbacks can arrive out of order, may run concurrently on two servers for the same PurchaseId, and NotProcessedYet has no simple timed redelivery guarantee.
7. PlayerDataService applies exactly +1 AvailableCounts[CosmeticId] and writes the PurchaseId tombstone/fingerprint in the same atomic profile-key UpdateAsync transaction where feasible.
8. Return PurchaseGranted only after durable grant + tombstone are committed. Otherwise return NotProcessedYet and let Roblox retry.

### 3.2 Required PlayerDataService API

Codex must adapt to existing signatures but implement these semantic operations:

- `GrantDeveloperProductCopy(userId, purchaseId, productId, grantEnvelope) -> (status, result, reason)`
- `GetInventorySnapshot(userId) -> (snapshot, reason)`
- `ApplyInventoryMutation(userId, mutationId, fingerprint, operation) -> (status, result, reason)`
- `AcquireInventoryReservation(userId, reservationId, cosmeticId, quantity, context) -> ...`
- `ReleaseInventoryReservation(userId, reservationId, disposition) -> ...`

Status vocabulary: `Applied`, `AlreadyApplied`, `Pending`, `Conflict`, `Rejected`, `Unavailable`. Never collapse Pending/Unavailable into success.

A repeated ProductId with a new PurchaseId is a new purchase and grants one more copy. Do not implement an AlreadyOwned check or purchase cap. The owner direction is unlimited repeat purchases; platform purchase prompt/platform restrictions still apply.

### 3.3 Migration

- Read existing schema-v1 `OwnedCosmetics[CosmeticId] == true` as one legacy Available unit per true entry, unless a separately reviewed provenance-preserving migration contract says otherwise.
- Do not fabricate PurchaseIds, receipt provenance or historical paid quantities.
- Preserve EquippedCosmetics where the referenced cosmetic is valid. For death-consumable cosmetics, the currently equipped legacy unit must be materialized/reserved safely before allowing match admission; if the profile is ambiguous, fail closed and show recovery state.
- Migration is deterministic, idempotent, staged and rehearsed against copied profiles. Never bulk rewrite live profiles during an unreviewed rollout.
- Fix lease fencing before economy writes: JobId alone is insufficient. Require unique LeaseToken/Generation per acquisition and check it inside every UpdateAsync transform. Preserve ordered per-user writes and shutdown drain.

## 4. Death-loss lifecycle

### 4.1 Match reservation

At the authoritative loadout lock, MatchCosmeticReservationService reserves exactly one selected Survivor outfit or Threat presentation unit for the MatchId. A player cannot change the selected death-consumable cosmetic after reservation. A missing/invalid cosmetic means use the free default; it does not block match admission.

- Survivor outfit reservation belongs to the player assigned Survivor.
- Character Threat presentation reservation belongs to the assigned player controlling Warden, Bellman or Breaker.
- Tempest/Wildfire are environmental presentation packages, not humanoid skins. Do not invent a controller death event. Reserve only if the current role/match model explicitly associates an owner; otherwise keep these as a distinct match presentation selection and do not consume them until an approved authoritative outcome rule exists.
- Emotes and profile banners are Persistent and are never consumed by death.

### 4.2 Terminal outcome rules

Only a durable, immutable authoritative MatchResult may decide the reservation outcome:
- Survivor player result = Dead/Eliminated -> consume the exact reserved outfit unit.
- Survivor player result = Escaped/Survived/Rescued/AliveAtTerminal -> return one unit to Available.
- Warden/Bellman/Breaker controller result = Dead/Eliminated -> consume exact reserved Threat presentation unit.
- Threat controller survives, match ends, all Survivors escape, or round terminates without explicit controller elimination -> return unit.
- Disconnect, teleport failure, server shutdown, missing result, timeout without adjudicated outcome = Unknown; retain reservation in recovery-pending state. Never treat disconnect as death.
- Duplicate terminal events are idempotent by MatchId + UserId + ReservationId + immutable ResultId/DeathEventId.

Do not consume every duplicate copy. Only the one copy actually reserved for that match is lost.

## 5. Gift and trade transaction protocol

### 5.1 V1 scope

- Both players are online Roblox friends in the same Waiting Room server.
- Both are in a safe lobby state; neither is queued/teleporting/in match, profile-unloaded, trading already, or shutting down.
- Both must pass `PolicyService:GetPolicyInfoForPlayerAsync` and `IsPaidItemTradingAllowed == true`; failure, nil or exception fails closed.
- If Managed Pricing is enabled, perform Roblox-required paid-item price-level checks using current API and current price-level data. Do not compare hard-coded default prices.
- Only Available stack quantities can transfer.
- Gift = one-way transfer. Trade = two-way exchange. No currency, Robux, auction, marketplace listing, off-platform consideration or randomization.
- Revalidate friendship, policy, price-level, session state, inventory availability and offer fingerprint immediately before commit.

### 5.2 Trade state machine

`InvitePending -> Negotiating -> BothReady -> Countdown -> Completing -> Completed`

Terminal/recovery states:
`Declined, Expired, Cancelled, Rejected, RecoveryPending, Conflict`.

Invitation:
- Sender requests invite. Server creates InviteId and sends recipient a non-modal toast.
- Recipient toast controls: Accept, Decline, Later. Later only hides toast; invite remains in Pending list.
- Recipient is never forced into Exchange or forced to open a menu.
- Opening Exchange later shows pending invites and lets recipient accept/decline.
- Accepting invite opens the session but does not transfer anything.
- Use server expiry, one active invite/session limits, rate limits and bounded inbox size.

Offer:
- Client sends only CosmeticId + positive bounded quantity for its own outgoing side.
- Server canonicalizes/sorts offer, validates ownership/availability/category/status and reserves quantities.
- Any accepted edit increments OfferRevision, computes OfferFingerprint, clears both confirmations, cancels countdown and broadcasts the complete sanitized snapshot.
- Ready confirmation stores `UserId + OfferRevision + OfferFingerprint`, never a free-standing Boolean.
- Countdown starts only when both users have confirmed the exact same current revision/fingerprint.
- Server records a deadline = server clock + 5 seconds. Clients render remaining time from that deadline. Client clocks do not decide completion.
- Cancel, disconnect, offer change, profile lease loss, eligibility failure or server shutdown aborts countdown and releases reservations safely.
- At zero, server revalidates all eligibility and exact reserved quantities, then starts durable transfer protocol. Countdown completion is not trade completion.

### 5.3 Cross-profile atomicity and recovery

Roblox DataStore does not provide a transaction spanning two users' profile keys. Never pretend two UpdateAsync calls are atomic. Use a durable TransferJournal record keyed by immutable TransferId and an idempotent saga:

1. Create journal Intent with sender, recipient, exact canonical offer, quantity, revision, fingerprint, policy/price-level check timestamps and state.
2. Acquire both profile locks in deterministic UserId order. Revalidate active profile lease tokens and quantities.
3. Persist sender and recipient per-profile transfer locks/outbox intents with TransferId; do not decrement AvailableCounts yet.
4. Move journal to Prepared only after both profile intents are durable.
5. Journal decision transitions once to CommitDecided (irreversible) or AbortDecided. This is the single authoritative decision point.
6. For CommitDecided, apply each participant's debit/credit idempotently using TransferId + payload fingerprint, then mark each side applied.
7. Mark journal Completed only after both sides acknowledge durable application.
8. For AbortDecided, clear both transfer locks and return all quantities to Available.
9. On server startup/profile load, reconcile unresolved journals before enabling inventory/trade actions. If decision is unknown, freeze affected quantities and show RecoveryPending; never duplicate or destroy them.
10. Retain journal/tombstones for a defined audit/recovery period; define archival/sharding before DataStore limits.

If a robust shared journal store, lock ordering, and reconciliation cannot be proven from tests, disable trade/gift while retaining purchase and inventory features. Do not ship an unsafe two-profile mutation.

### 5.4 Same-server shutdown

Before shutdown, stop accepting new invitations and offers, cancel active countdowns, persist/release non-committed reservations, and leave CommitDecided journals for deterministic recovery. Never abort an irreversible committed transfer. Teleport to another server is not allowed during active negotiation.

## 6. Remote contracts

Create remotes once in a server-owned bootstrap folder, validate exact schemas/rates on server, and never accept client-supplied UserId as actor identity. Derive actor from `OnServerEvent(player,...)`.

| Remote | Direction | Payload | Response/event |
|---|---|---|---|
| `Shop:GetSnapshot` | C→S | requestId | active item metadata, current price data when supported, catalogVersion |
| `Shop:PurchaseIntent` | C→S | CosmeticId | accepted/rejected + ProductId for prompt |
| `Inventory:GetSnapshot` | C→S | requestId | available counts, equipped slots, reserved/pending states |
| `Inventory:Equip` | C→S | CosmeticId, slot | authoritative result + new snapshot |
| `Trade:SendInvite` | C→S | targetUserId, mode | InviteId/status |
| `Trade:RespondInvite` | C→S | InviteId, Accept/Decline/Later | current state |
| `Trade:EditOffer` | C→S | SessionId, side-owned item deltas, clientRequestId | OfferRevision + canonical snapshot |
| `Trade:ConfirmOffer` | C→S | SessionId, OfferRevision, OfferFingerprint | confirmation state |
| `Trade:Cancel` | C→S | SessionId, reason enum | terminal/current state |
| `Trade:Snapshot` | S→C | sanitized session snapshot | current offers/readiness/deadline |
| `Trade:InviteToast` | S→C | sanitized invite metadata | non-modal notification |
| `Trade:PendingInvites` | S→C | sanitized pending list | on request/join |
| `Trade:StateChanged` | S→C | sanitized state snapshot | state updates |
| `Trade:Result` | S→C | TransferId, result enum | Completed/Rejected/RecoveryPending |

All C→S requests require:
- strict type/length/range validation; reject NaN/infinity, sparse/oversized tables, unknown keys and oversized strings;
- per-player token-bucket rate limits;
- request idempotency where mutation can be retried;
- server-derived player identity;
- profile loaded + lease current;
- server-side permission/state checks;
- structured reason codes that do not leak internal persistence details.

Never use RemoteFunction calls that can hang the UI for transaction completion. Use request IDs and asynchronous result events/snapshots.

## 7. UI architecture and interaction contract

### 7.1 Shared design system

- One token module for palette, typography, spacing, radii, borders, elevation, motion and safe-area offsets.
- Reusable Button, IconButton, Tab, ItemCard, QuantityStepper, Modal, Toast, StatusPill, EmptyState, Skeleton, Tooltip and ConfirmDialog.
- Layout uses constraints/scale with bounded offsets; no absolute-position-only layout.
- Use UIScale/UIListLayout/UIGridLayout/AutomaticSize carefully; avoid layout feedback loops.
- Safe-area inset, text scaling, controller focus, keyboard navigation and touch hit targets are first-class.
- Avoid nested modal stacks, forced focus steals, excessive blur, full-screen opaque panels, color-only status, and noisy animation.
- All screen transitions are cancellable and restore prior focus/input context.
- UI renders authoritative snapshots; local optimistic states are Pending only and must never say Purchased/Equipped/Trade complete before server acknowledgement.

### 7.2 Screens and states

Shop:
- category tabs, item grid/list, selected item detail, 3D/2D preview, current Roblox price, purchase CTA, purchase pending/cancelled/error states.
- Show default recommendation price only in internal tooling; runtime display uses Roblox current price APIs/Marketplace UI.
- No item shown purchasable unless CatalogStatus Active and CreatorHubVerified true.
- Use category sorting and search; preserve selection when tabs change where possible.

Inventory:
- category filter, stack quantity, equipped marker, match-reserved marker, transfer-locked marker, death-loss disclosure for Survivor outfits/character Threat cosmetics.
- Persistent emotes/banner explicitly labeled persist through death.
- Equip button disabled while item is not Available or player state disallows change.
- No duplicate card per copy; show stack count.

Exchange:
- optional entry point and pending invite badge; Pending list accessible later.
- incoming invite toast is non-modal and does not open Exchange, move focus or cover critical HUD.
- toast buttons: Accept / Decline / Later.
- Trade session has clear You Give / You Receive columns, quantity controls, exact offer revision, both-ready state, countdown deadline, cancel.
- Any offer change visibly clears confirmations and countdown.
- Gift mode is visually one-way and cannot masquerade as item-for-item trade.
- During Countdown lock edits and show 5-second countdown. Server cancellation immediately supersedes client animation.
- RecoveryPending clearly says items are being reconciled; never claim success prematurely.

HUD:
- Lobby navigation includes Shop, Inventory, Exchange, Settings without obstructing party/queue/map context.
- Match HUD does not expose shop/trade actions; purchase prompts and Exchange are disabled during active match.
- Toast priority: security/match-critical > trade invitation > ordinary shop confirmation. Bound queue length and expiry.
- Use one notification center, no duplicate toast per repeated event, and safe-area-aware placement.

### 7.3 Accessibility and performance

Test phone portrait/landscape, tablet, desktop, console/gamepad, keyboard/mouse, text scaling, reduced motion, low graphics, high latency and narrow viewport. Minimum touch target and safe-area rules must be measured from actual Studio screenshots. No essential action can be hover-only.

## 8. Service APIs and ownership

- MonetizationService: only ProcessReceipt owner. No other script assigns MarketplaceService.ProcessReceipt.
- PlayerDataService: owns profile schema, leases, serialized persistence, durable idempotency.
- InventoryService: owns available/equipped/reserved state transitions; all inventory mutations route through PlayerDataService.
- ShopService: read-only catalog snapshot + validated purchase intent; never grants.
- TradePolicyService: platform policy/friendship/price-level eligibility; fail closed.
- TradeService: in-memory invite/session state machine and validation; never directly edits DataStore tables.
- TransferJournalService: durable cross-profile transfer decisions and recovery.
- MatchCosmeticReservationService: match reservation and result-based consume/return.
- Controllers: translate validated remotes into service calls; no domain rules in bootstrap.
- Client controllers: rendering/input only; never authoritative inventory, price or transaction state.

## 9. Observability and error taxonomy

Structured server logs include event name, requestId, UserIds, SessionId/TransferId/MatchId, state transition, OfferRevision, fingerprint prefix, result code and duration. Never log full sensitive policy payloads or expose DataStore internals to clients.

Metrics:
- purchase prompts, receipt attempts, receipt pending, duplicate receipt replay, grant latency, unknown ProductId;
- inventory mutation Applied/Pending/Conflict/Rejected;
- invite sent/accepted/declined/expired, offer edits, mutual confirmation, countdown cancel, transfer commit/recovery;
- death-loss consume/return/unknown outcome;
- UI open, screen errors, remote rate-limit rejects, client/server snapshot mismatch.

User-facing reason codes are stable and actionable: ProfileLoading, ItemUnavailable, NotEnoughCopies, NotFriends, TradingRestricted, Busy, OfferChanged, CountdownCancelled, TransferPending, ServiceUnavailable. Do not reveal another player's hidden inventory or policy data.

## 10. Mandatory automated and Studio tests

Codex must author executable tests in the repo's existing test framework (or first add the smallest supported framework if none exists), and report commands/output. Static reasoning alone is not a pass.

### Receipt tests
- Same PurchaseId delivered 2, 5 and 20 times -> exactly one unit.
- Same ProductId with distinct PurchaseIds -> one unit per distinct receipt, unlimited repeat.
- Unknown ProductId, bad payload, profile unavailable, datastore error -> NotProcessedYet, no phantom grant.
- Crash between profile write and receipt response -> retry produces no duplicate.
- Receipt and inventory grant tombstone survive server restart.
- Concurrent receipt callbacks for one user serialize correctly.

### Inventory and death tests
- Available 3, reserve 1 -> available 2, reserved 1.
- Death consumes reserved 1 only; remaining available 2.
- Survive/escape returns reserved 1; total 3.
- Duplicate death event consumes once.
- Disconnect/missing result remains RecoveryPending, never death.
- Emote/banner unaffected by death.
- Match reservation cannot be equipped/traded simultaneously.

### Trade tests
- Recipient never opens menu; toast Later leaves invite pending.
- Recipient opens Exchange later and accepts.
- Decline/expiry/duplicate accept is idempotent.
- Non-friend, cross-server, active match, profile not loaded, policy false/nil/error -> reject.
- Either player changes offer after ready -> both confirmations cleared, countdown cancelled.
- One ready only -> no countdown.
- Both confirm same revision/fingerprint -> server deadline exactly +5 seconds.
- Client clock manipulation cannot accelerate completion.
- Cancel at 4.9 seconds -> no transfer.
- Disconnect during countdown -> abort/release.
- Inventory changes after ready -> final preflight rejects safely.
- Two concurrent trades cannot reserve same copy.
- Duplicate client request IDs cannot duplicate edits or transfer.
- Gift transfers only sender's items and recipient gets exact quantity.
- Two-way trade debits/credits exact quantities with no duplication/loss.
- Inject failure after every saga step; recovery yields either full commit or full abort, never partial visible ownership.
- CommitDecided is never rolled back; AbortDecided never credits recipient.
- Price-level policy is rechecked immediately before commit when required.

### UI tests
- Toast is non-modal; no focus/camera/movement interruption.
- Accept from toast and Accept from pending list lead to same server session.
- Later only hides toast.
- UI reflects authoritative counts and offer revision.
- Countdown cancels immediately on server event.
- RecoveryPending never displays success.
- Every action works by touch, gamepad and keyboard.
- No overlap with safe areas or essential HUD on supported aspect ratios.
- Long names, large text, empty inventory, no pending invite, server failure and reconnect all have designed states.

### Release gates
1. Static analysis/type checks pass.
2. Unit tests pass.
3. Two-player Studio server/client tests pass.
4. Multi-server/profile lease and restart recovery tests pass.
5. Failure injection and concurrent mutation tests pass.
6. UI screenshot review across target devices passes.
7. Independent reviewer checks code, DataStore transaction paths, remote validation and evidence.
8. Creator Hub product IDs/types/names and price behavior verified.
9. Owner approves production catalog and commerce activation separately.

Until all gates pass: keep `CommerceEnabled = false`, active catalog empty, trading/gifting disabled, and no live profile migration. Do not change Creator Hub prices or publish.

## 11. Codex workstream order

**Workstream A — Source and contract reconciliation (blocking):** current branch/PR/source scan, Studio DataModel/Rojo mapping, exact source API inventory, unresolved conflicts report.

**Workstream B — Persistence foundation (blocking):** lease fencing, profile schema migration, serialized writes, inventory mutation transaction and receipt tombstones.

**Workstream C — Purchase + inventory:** typed catalog, receipt copy grant, inventory snapshots/equip, dynamic price display integration.

**Workstream D — Match lifecycle:** reservation, immutable result consumption/return, recovery for uncertain outcome.

**Workstream E — Transfer journal:** durable intent/prepare/decision/apply/recovery, fault injection. This must pass before enabling any trade UI action.

**Workstream F — Trade service:** policy eligibility, invites, pending inbox, offer revision, mutual confirmation, five-second server deadline, final validation.

**Workstream G — UI/HUD:** design tokens/components, shop, inventory, passive notifications, exchange, trade session, lobby navigation, match HUD gating.

**Workstream H — Verification and release packet:** test evidence, screenshots, logs, known limitations, rollout/rollback plan, owner approval checklist.

Parallelize only isolated tasks with explicit file ownership. Do not let multiple agents edit PlayerDataService, shared contracts, remotes or bootstrap concurrently. Every workstream ends with a commit, changed-file list, tests, evidence and unresolved issues. A commit is not proof of Studio execution.

## 12. Definition of done

Done means the system is implemented in the actual game repo, integrated into the correct Studio places, schema migration rehearsed, all tests above pass with recorded evidence, UI is reviewed at target sizes, recovery paths are demonstrated, and the independent verifier signs off. A written spec, generated code, successful commit, or Codex claim alone is not completion.

## Platform-specific persistence and replication clarifications — 27 December 2026

- DataStore GetAsync has a default four-second local cache. Use the committed UpdateAsync result and durable operation ledger as the primary transaction evidence; where an immediate verification read is truly required after an uncertain write, understand and bypass the default cache with DataStoreGetOptions.UseCache=false. Do not poll or infer failure from a stale cached read.
- DataStore queue saturation, per-key throughput and unknown write outcomes must produce explicit Pending/Unavailable states with the same operation ID/fingerprint. UpdateAsync consumes read and write budgets; do not spin on retries.
- Property/attribute replication is not ordered relative to RemoteEvents. Every UI-affecting event should carry the authoritative domain revision and safe snapshot (or trigger a refresh); clients must reject stale revisions rather than depend on attribute arrival order.
- Studio script placement must include class, exact DataModel parent and RunContext. Verify whether each Script actually runs on server or client after Rojo/MCP placement; file suffix alone is not proof.
- See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] for detailed engine semantics.
