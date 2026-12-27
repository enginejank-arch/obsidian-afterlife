# 55 - AFTERLIFE MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Reconciliation

**Review date:** 2026-12-26  
**Repositories:** `enginejank-arch/Afterlife` and `enginejank-arch/obsidian-afterlife`  
**Branch:** `main`  
**Method:** Static source and contract inspection plus current Roblox Creator Hub research.  
**Boundary:** Design/documentation only. No Lua source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Scope and order

This continuation advances the next dependency-ordered work after the profile lease and persistence review:
1. InventoryService atomic transaction contract reconciliation.
2. MatchBackend / MatchRecordRepository durable ownership.
3. Transfer launch uncertainty and recovery.
4. Downstream map, objective, client and monetization work remains queued behind these integrity foundations.

The InventoryService main contract and atomic transaction addendum were updated in the vault during this pass. The current source still has no InventoryService module; this is contract work, not implementation.

## 2. InventoryService contract now reconciled

The base InventoryService contract described AddItem, RemoveItem and TransferItem, while its separate atomic addendum proposed ApplyInventoryTransaction. The base contract did not make the atomic operation the required boundary for multi-item flows.

The base contract now includes the proposed transaction API:
`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`
and
`GetTransactionStatus(player, operationId)`.

The normalized rules require:
- server-generated, namespaced stable operation identity;
- canonical payload fingerprint and original result;
- same operation/same payload returns original outcome; same operation/different payload conflicts;
- candidate-state validation before any mutation;
- all-or-nothing inputs and outputs;
- one inventory revision increment per committed operation;
- retry lookup before stale-revision rejection;
- bounded operation ledger retention tied to dependent-service closure, not a blind fixed count;
- two-player transfer as one InventoryService-owned critical section, or disabled;
- no AddItem/RemoveItem sequencing for crafting, resource collection, repair or transfers;
- item-use effect/consumption handoff with stable operation identity and compensation/reconciliation for uncertain cross-domain outcomes.

The exact return tuple remains proposed and must be reconciled with ResourceService, CraftingService, ShelterService and their public contracts before any future implementation.

## 3. MatchBackend source/contract mismatch

Inspected source: `src/server/Services/MatchBackend.lua`.

The source constructor requires DataStoreService directly and opens `AFTERLIFE_MatchTransfers_v1`. MatchBackend itself constructs lobby-key names (`L_<LobbyId>`), performs GetAsync and UpdateAsync, and owns the durable record transitions.

The vault MatchBackend API contract instead declares MatchRecordRepository as a constructor dependency. The MatchRecordRepository contract assigns all durable record keys, schemas, transitions and recovery enumeration to that repository.

The mismatch is real in the current committed source. The vault already records a recommendation: preserve MatchBackend as the public orchestration facade and make MatchRecordRepository its private persistence dependency and sole durable writer.

**Recommended boundary (still pending owner approval):**
- MatchBackend: validate lobby/start requests, orchestrate preparation and teleport, reconcile transfer state, and expose stable orchestration APIs.
- MatchRecordRepository: own DataStore names/scopes, key construction, schemas, UpdateAsync transitions, per-key ordered request execution, durable recovery enumeration, archival and retention.
- MatchArrivalService: call repository admission/arrival APIs through a narrow injected interface; never mutate DataStore records directly.
- No second writer, no parallel schema, no dual-write migration.

### Migration sequence proposal

1. Author and reconcile repository API against the exact current MatchBackend record schema and every source/destination lookup.
2. Preserve current DataStore name and legacy key/record read compatibility during the first extraction; do not silently change key format or record meaning.
3. Define a single-writer cutover and deployment compatibility window before any runtime implementation. Old and new server versions must not concurrently write incompatible schemas.
4. Add any reverse MatchId index or attempt index only with a recoverable staged-commit protocol and restart enumeration. DataStore does not provide transactions across keys.
5. Archive terminal lobby records before allowing a new attempt to replace them. Never overwrite unresolved or partially arrived transfer records.
6. Only after migration and rollback rules are documented may the source dependency be changed.

This is a design recommendation, not an implementation authorization.

## 4. Launch uncertainty review

The current source persists `LaunchRequested` before calling TeleportAsync. It deliberately returns Pending when a record is already in LaunchRequested, because a previous process may have claimed launch and crashed before or after the external teleport call. This conservative behavior avoids blindly duplicating a whole-roster launch.

The code can also write Pending after a TeleportAsync exception and writes Launched only after the API call returns successfully. A successful TeleportAsync invocation is not proof every roster member arrived; arrival remains a separate authoritative record.

Important distributed-systems constraint: there is no atomic transaction spanning a DataStore record write and the external TeleportAsync side effect. Therefore the system cannot honestly promise exactly-once teleport invocation through DataStore alone.

**Required state vocabulary:**
- Prepared
- LaunchClaimed
- LaunchInvocationUncertain
- LaunchInitiated
- PerPlayerTeleportFailed / PerPlayerTeleportPending
- PerPlayerArrived
- TransferCompleted
- TransferRejected only on definitive policy-backed rejection

**Required recovery rules:**
- Never convert an uncertain launch into NotLaunched merely because a lease or timer expired.
- A successful TeleportAsync call only records initiation; it does not complete roster transfer.
- TeleportInitFailed and destination arrival records update per-player state idempotently.
- Retries preserve MatchId, TransferId and ReservedServerId.
- Full-roster relaunch is prohibited while any prior invocation may have been accepted.
- If no authoritative evidence can resolve an uncertain invocation, retain Pending and route it to the approved recovery/operator path rather than inventing certainty.
- Missing-player preflight may safely release a launch claim only when the code path proves TeleportAsync was never invoked and the durable compare-and-transition succeeds.

The current implementation has some conservative behavior but does not yet expose a complete operator recovery or durable record archive model.

## 5. DataStore ordering and operational constraints

Roblox's current player-data guide explicitly warns that a delayed retry of an older write can overwrite a newer logical update, and demonstrates a per-key queue where retries remain inside the queue before the next request proceeds. Best-practices guidance also recommends exponential backoff with jitter, avoiding synchronized autosaves, using UpdateAsync for concurrent read-modify-write and accounting for unknown outcomes.

DataStore UpdateAsync callbacks can be invoked multiple times and cannot yield. Transform functions must be deterministic and side-effect free; they should not publish events, mutate external state or depend on one-shot local side effects.

Sources:
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits

**Repository design implication:** per-key ordering must cover the complete request including retry and result publication. A local queue must also have bounded admission and shutdown semantics; Roblox's own throttling queues have finite limits, so the application must not build an unbounded backlog.

## 6. V1 dependency graph update

P0:
1. Profile lease acquisition fencing and per-user ordered persistence.
2. Durable reward outbox, payload fingerprint, replay horizon and tombstone archival.
3. MatchBackend/MatchRecordRepository single-writer extraction design and launch recovery.
4. MatchPlace result/reward/return ownership and departure reconciliation.
5. Complete MatchPlace composition/readiness/shutdown.

P1:
1. InventoryService exact API tuple and all consumers aligned.
2. ResourceService node claim/release/reconciliation.
3. CraftingService recipe transaction envelope.
4. ShelterService placement reservation and compensation.
5. Trusted world interaction adapter and ObjectiveService event dedupe.
6. Two versioned map manifests with graph, spawn, resource, shelter, audio and streaming content.
7. ThreatService ability and counterplay catalogs.
8. Client HUD/input/camera/audio/animation/accessibility design.

P2:
1. Monetization catalog and Creator Dashboard product governance.
2. Analytics event taxonomy, privacy/retention, operational support and kill switches.
3. Competitor evidence gap-fill and community research expansion.

## 7. Later ideas register

- Repository operation journal with safe correlation IDs and per-key queue depth/oldest-age metrics.
- Durable terminal-transfer archive plus explicit unresolved-transfer quarantine.
- Launch uncertainty incident workflow with a support-safe state summary.
- Inventory operation ledger viewer showing payload fingerprint, status and dependent-service closure without exposing item exploit details.
- Team stash reservation ledger to prevent silent resource hoarding.
- Inventory quick-transfer UX with explicit confirmation and cancellation semantics.
- Resource node generation identifiers so respawned nodes cannot reuse old collection operations.
- Crafting preview that shows exact inputs, outputs, weight delta and station requirement before commit.
- Shelter ghost placement preview with collision, objective, extraction and build-zone exclusion feedback.
- Map manifest authoring schema with required marker IDs and cross-reference validation metadata.
- Creator update notes tied to player-facing changes, not internal architecture details.

## 8. Status truth

- Vault InventoryService main contract and atomic transaction addendum updated.
- MatchBackend and MatchRecordRepository ownership recommendation reaffirmed and expanded here.
- New source research and vault architecture handoff are design documents only.
- No Lua source implementation changed.
- No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.
- AFTERLIFE remains incomplete, non-operational and not monetized.
