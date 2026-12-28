# P0-J — Profile, Reward, Objective, Map and Lobby Source Drift Audit

**Date:** 26 December 2026  
**Source:** enginejank-arch/Afterlife · main  
**Vault:** enginejank-arch/obsidian-afterlife · main  
**Status:** Static source review and design reconciliation only  
**Execution boundary:** Source repository remains read-only. No tests, runtime execution, Studio, playtesting, publishing or deployment.

## 1. Scope and evidence

Read the current source implementations of PlayerDataService, PlayerProfileSessionService, RewardService, ObjectiveService, MapLoader, MapVoteService, WaitingRoomServer, MatchRuntimeService and MatchPlaceBootstrap. Source service paths are under src/server/Services/, except MatchPlaceBootstrap under src/match/.

The source tree also contains client UI/audio prototypes under prototypes/. These are not a tracked src/client or src/shared production client architecture and do not satisfy the V1 client gate.

This audit is static. It establishes code shape and integration risks, not runtime behavior.

## 2. P0-B — Profile lease and ordered persistence findings

### 2.1 Lease identity is only JobId

PlayerDataService persists SessionLock = { JobId, ExpiresAt }. It does not persist a unique session token or monotonic lease generation. The local _sessionGenerations counter only cancels that service instance's heartbeat task; it is not a distributed fencing token.

Consequences:
- Two service instances in the same Roblox job can both treat a lock owned by that JobId as theirs.
- A stale service instance can renew or release a newer same-JobId session because renew/release compare JobId, not a unique lease identity.
- A delayed release can clear a replacement session's lock when both share JobId.
- The current design cannot prove that a profile mutation was issued by the current lease generation.

**Design correction:** every successful claim must mint a unique opaque LeaseToken and monotonically increasing LeaseGeneration under UpdateAsync. Every renew, mutation and release must compare both values inside the same atomic transform. A mismatch returns SessionLost/StaleLease and must not mutate the record. The token must never be client-visible.

### 2.2 Concurrent writes lack a per-user ordering contract

Each mutation uses UpdateAsync, which protects the persisted transform from simple overwrite races, but the service has no per-user FIFO queue or single mutation executor. After each UpdateAsync returns, multiple in-flight operations can normalize and assign their returned profile into _profiles[userId] in completion order. An older returned snapshot can therefore overwrite a newer in-memory snapshot if network completions reorder.

The service also exposes mutable transaction methods directly, with no common queued read/modify/publish boundary. A local in-memory cache revision cannot be assumed to track the latest durable revision under concurrent operations.

**Design correction:** one per-UserId serialized command queue must own load/lease, renew, mutation, cache publication and release. Each command carries expected profile revision and lease generation; durable UpdateAsync remains the cross-server compare-and-swap boundary. Publish only the newest committed revision. Do not treat a DataStore callback invocation as a once-only side effect.

### 2.3 Retry and lifecycle gaps

- _update retries a fixed three times with a fixed backoff pattern; the value is source behavior, not an approved operational policy.
- LoadProfile has a separate eight-attempt loop. The two retry layers are not one bounded end-to-end deadline.
- PlayerProfileSessionService retries profile loading three times with waits, then kicks on retryable failure; no durable deferred-load obligation is recorded.
- PlayerRemoving clears _loading[userId] and immediately calls ReleaseProfile. It does not await or fence an in-flight LoadProfile task before release/claim completion.
- Destroy calls ReleaseProfile for loaded players but ignores each result, clears local state and destroys ProfileLoaded immediately. It has no freeze-new-work, queue-drain, deadline, unresolved-obligation report or matching-token release.
- PlayerDataService:Destroy independently releases loaded players and ignores release failures before clearing local maps.
- ReleaseProfile clears local cache/ownership even if durable release fails. The remote lock may remain until expiry; this must be represented as unresolved rather than silently complete.
- RenewSession updates the local cache from a returned record without checking that the calling player is still the currently mapped player and without a unique lease token.

**Design correction:** one shutdown coordinator freezes admissions and mutations, drains the per-user queues, attempts token-fenced release, and records unresolved leases for expiry/recovery. ProfileSessionService must not independently compete with PlayerDataService for release ownership. A late load completion must be fenced by a per-player lifecycle generation and release only the exact lease it acquired.

### 2.4 Idempotency payload integrity

- GrantRewardTransaction treats an existing transaction ID with Type=Reward as successful without comparing a canonical grant fingerprint.
- SpendCurrency shares the RewardTransactions namespace and checks Type/Amount only for duplicate spends.
- GrantPurchase uses a separate Receipts table and checks ProductId for duplicate PurchaseId, but does not bind the receipt to a canonical grant-definition fingerprint.
- Transaction/receipt tables have no demonstrated bounded retention or compaction/migration strategy.

**Design correction:** separate namespaces for reward grants, economy spends and platform receipts. Persist operation kind, stable identity, schema/version and canonical semantic-payload fingerprint. Same key + same fingerprint returns AlreadyApplied; same key + different fingerprint returns Conflict. Retention/compaction remains owner-pending and must preserve replay safety.

## 3. P0-E — RewardService is not a durable result/reward pipeline

Current source:
- Requires injected RewardPolicy, but no corresponding source module is tracked.
- Accepts a mutable matchSnapshot containing Assignments and a caller-supplied outcome string; it does not accept or validate a finalized immutable result envelope.
- Uses matchId .. ":" .. userId as transaction ID, omitting reward-definition version/category and result fingerprint.
- Calculates and grants inline, sequentially, to every assignment.
- Delegates to PlayerDataService:GrantRewardTransaction, which requires an active locally loaded profile session.
- If one participant is disconnected or their profile is not loaded, grant fails and the service returns RewardPending; it stores no durable per-player retry/outbox record.
- It does not persist a reward plan, per-player delivery state, attempt history, result fingerprint or terminal grant outcome.
- It does not distinguish immutable result finalization from grant delivery completion.

**Canonical V1 design:** use the already selected single MatchResultsRepository aggregate keyed by MatchId, containing immutable Result, versioned RewardPlan, per-player GrantDeliveryLedger and independent ReturnLedger. RewardService consumes only the finalized result and writes/reconciles per-player grants. The grant identity must include MatchId, UserId, RewardDefinitionVersion and reward category; fingerprint the immutable result and grant payload. Delivery is independently retryable after a player reconnects and must not mutate the result. Do not add a separate outbox repository to V1 unless the canonical aggregate is explicitly revised.

## 4. P0-C / P1-B — Objective authority and escape semantics

Static source findings:
- UpdateProgress is public to any server-side caller and trusts its numeric amount and interaction ID. Its file comment delegates world validation to a trusted adapter, but no proof/capability parameter binds a call to a validated server-side interaction.
- A unique interaction ID is deduplicated per player/objective in memory, but the server does not verify target identity, distance, line of sight, tool/item requirements, map revision, interaction nonce or payload fingerprint.
- CompleteObjective can complete an objective from its accumulated progress/contributors without evidence of a specific final interaction. It is a server API, not itself a remote exploit, but its caller boundary must remain restricted to trusted orchestration.
- RequiredPlayers is satisfied by distinct lifetime contributors. It does not require simultaneous participation, current roster presence or a contribution window.
- FailObjective marks only the named objective Failed. Dependents remain Locked; there is no deterministic descendant failure propagation or terminal reason graph.
- FinalEscapeComplete is a single match-level boolean set when a final-escape objective completes. It does not represent each survivor's escape state, extraction eligibility, successful departure or return completion.
- The objective state is in-memory and keyed by MatchId; no durable result event or immutable terminal evidence is emitted.
- Objective definitions are read from template folders, but no MapVersion/content hash is pinned to the objective graph.

**Design correction:** only a trusted server interaction adapter may call a narrow objective command with server-issued InteractionProof bound to MatchId, MapVersion, objective/target IDs, UserId, authoritative server timestamp, request nonce and validated semantic payload. ObjectiveService validates the proof envelope and idempotency identity; clients never supply progress amounts. Required-player semantics must be explicitly specified per objective (lifetime contributors, simultaneous participants or quorum window), not inferred from the current counter. Failure propagation must be deterministic. Individual escape must be a per-user state ledger; team extraction readiness, individual escape success, winner determination, reward eligibility and return completion remain distinct.

## 5. P1-A — MapLoader content provenance and runtime readiness

- MapLoader validates required folder/part presence and clones a named ServerStorage model.
- It does not consume the YAML manifests in Design/Maps, validate a manifest schema, verify a content hash, select an explicit map version, or bind the selected map revision to the durable match record.
- It verifies only that ObjectiveDefinitions, ResourceSpawns and ShelterZones are folders; it does not validate their child schemas, uniqueness, bounds, ownership or cross-reference integrity.
- It returns references to the original template's server-only marker folders while cloning the visible map and deleting those folders from the clone. This split may be intentional server-only metadata, but the map context needs an explicit immutable version/provenance record so source-template mutation cannot silently alter a running match's definitions.
- No runtime map template binaries or authored map assets are present in the reviewed source tree.

**Design correction:** define a versioned manifest registry with canonical content hash, explicit asset bundle/version, required services, marker schema and dependency validation. Persist MapId + MapVersion + manifest hash in the prepared match record before transfer. MatchPlace must load only the exact pinned version and fail closed on mismatch. Template/metadata lifetime must be immutable for the active match.

## 6. P0 Lobby — Map vote generation and no-vote behavior

- MapVoteService stores one in-memory state per LobbyId with StartedAt/EndsAt/Votes/Finalized; it has no VoteId or generation.
- WaitingRoomServer schedules a delayed FinalizeVote closure using only LobbyId. If a vote is cancelled/replaced, an old delayed closure can target the newer vote state for the same lobby.
- FinalizeVote with zero eligible votes marks the vote Finalized with SelectedMapId=nil and returns NoVotes. It does not select a deterministic default or restore a prior map. The lobby can remain without a selected MapId and later StartLobby may not have a valid map selection.
- Votes are tied to the current lobby snapshot at finalization, but there is no captured eligible-roster revision or explicit handling of roster changes during the vote.
- Vote state is process-local; a server restart loses it. This may be acceptable for an ephemeral vote only if cancellation/recovery behavior is explicit.
- The vote API contract already proposes VoteId/VoteRevision, but those fields are not present in source.

**Design correction:** every StartVote creates a unique VoteId and monotonic VoteRevision; delayed finalization carries both and no-ops unless they match the current active generation. Finalize is idempotent against that identity. Define a documented no-votes result and lobby MapId invariant; do not invent a default map or tie policy without owner approval. Capture the eligible roster revision and define whether membership changes invalidate, update or preserve eligibility.

## 7. P0-D — MatchRuntimeService lifecycle follow-up

The prior P0-I audit established that MatchPlaceBootstrap does not construct/start MatchRuntimeService. Static inspection of the module itself adds:
- Runtime subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving only when its Start method is called; consumer-before-arrival ordering is mandatory.
- If a player leaves before _started, PlayerRemoving is ignored. _allProfilesLoaded can then remain false forever because the durable roster still contains that user.
- If initialization or start returns a non-retryable reason, _rejectRoster kicks remaining connected roster members. No durable match abort, result, return ledger or recovery ownership is called.
- Retryable errors use a fixed five-second delay and have no generation token or shutdown cancellation check inside the delayed callback beyond the initial _tryStart guard.
- Destroy disconnects signals but does not cancel an in-flight initialization/start task. The task can complete after Destroy and still set state, log, retry or kick.
- The constructor accepts only Players, MatchArrivalService, ProfileSessionService and MatchService. It has no explicit lifecycle coordinator, MapVersion validation, abort/return owner or readiness acknowledgement dependency.

**Design correction:** use a per-MatchId lifecycle generation and explicit states (AwaitingRoster, AwaitingProfiles, Staging, Initializing, ReadyToActivate, Active, Aborting, Returning, Terminal). Every async continuation must revalidate generation and current durable roster/profile lease state before side effects. Pre-start roster loss must enter an explicit durable recovery/abort policy; it must not wait indefinitely or silently kick. Startup failure must create a durable abort/return obligation.

## 8. Consolidated source evidence

| Source module | Static status | Key gap |
|---|---|---|
| PlayerDataService | Present, incomplete | JobId-only lease, no fencing token/FIFO queue, payload fingerprint gaps, unsafe release/shutdown |
| PlayerProfileSessionService | Present, incomplete | Independent release lifecycle, retry-then-kick, in-flight load/removal race |
| RewardService | Present, incomplete | Mutable snapshot input, missing RewardPolicy, no durable delivery ledger |
| ObjectiveService | Present, incomplete | No trusted interaction proof, lifetime contributor count, no failure cascade, team-only escape boolean |
| MapLoader | Present, incomplete | No manifest/version/hash binding or deep content validation |
| MapVoteService | Present, incomplete | No VoteId generation; no-votes leaves MapId unset |
| WaitingRoomServer | Present, incomplete | Delayed finalization targets LobbyId only |
| MatchRuntimeService | Present, not composed | Pre-start departure indefinite wait; kick-only fatal path; async shutdown race |
| MatchPlaceBootstrap | Present, incomplete | No MatchRuntimeService or gameplay graph construction/start |

## 9. Ordered next design work

1. Reconcile P0-B profile lease fencing, per-user command queue, session lifecycle generation and shutdown coordinator into one canonical PlayerDataService/ProfileSession contract.
2. Reconcile P0-E MatchResultsRepository, immutable result, versioned RewardPlan, grant delivery and return ledger with the actual RewardService and PlayerDataService APIs.
3. Complete ObjectiveService trusted-proof envelope, dependency-failure propagation and per-user escape ledger contract.
4. Bind MapLoader to versioned manifest/hash and prepared MatchRecord provenance.
5. Reconcile VoteId/VoteRevision, delayed finalization and no-vote lobby invariant across MapVoteService, WaitingRoomServer and LobbyService.
6. Extend MatchPlace lifecycle design to include pre-start departure, async generation fencing, durable abort and return.
7. Re-evaluate the G0–G9 release gate register after each reconciliation. Keep unknown owner policies open.

## 10. Evidence and authority discipline

A committed module is not a complete system. A contract is not an implementation. A source comment describing a trusted adapter does not prove the adapter exists or is wired. Prototype UI under prototypes/ does not satisfy the production client/shared gate. No owner-pending values, retry budgets, retention periods, default maps, partial-roster policies or reward amounts are inferred here.

**No source files were changed. No tests were run. No Roblox runtime or Studio was opened.**


## Wave 22 — exact canonical-source verification and current platform delta (26 December 2026)

**Source authority:** current Obsidian vault main. This re-audit directly read the listed current source modules. SHA values identify the exact file versions inspected.

| Source file | Inspected blob | Verified finding |
|---|---|---|
| MatchPlaceBootstrap.server.lua | 940c33e579655c1f602a98cd12929d4b19565867 | Starts profile sessions, monetization and MatchArrivalService. Does not require/construct/start MatchRuntimeService or gameplay composition. |
| MatchRuntimeService.lua | dd8a1c8cdf4312284e18d777a975d5afee447f35 | Exists but is not wired. It subscribes to RosterCompleted/ProfileLoaded/PlayerRemoving only after Start; it ignores departure until started, so a pre-start roster loss can stall the all-profile barrier. |
| PlayerDataService.lua | dfcac69df3d765d624b9a0d96ccda846fe5b915a | Persistent lock is JobId + ExpiresAt only. Local _sessionGenerations fences a heartbeat task only, not durable profile acquisition. No per-user FIFO exists. |
| RewardService.lua | d472f88f557b58d79ad6f863903b107574960c65 | Constructor requires RewardPolicy; no policy module is composed. Grant path is profile-session-bound and no durable grant ledger exists. |
| MatchService.lua | 294a0ab1fcab44f2bc8966bda5167477b90d3715 | ResolveMatch waits for AwardMatchRewards before committing Outcome/Results; reward retries remain transient in-memory MatchService state. |
| MatchBackend.lua | 76788d32d525e57dc4b440de0b41021de952f658 | Directly owns DataStore AFTERLIFE_MatchTransfers_v1, key prefix L_. Proposed MatchRecordRepository is not in source. |
| MapVoteService.lua | 9aaa33c24dfeabdad090dcf8f0dccce2945bb1f3 | Vote state is LobbyId-keyed; no VoteId/generation is carried into delayed finalization. |
| ObjectiveService.lua | 82d2e6594124277d888cd7130ea29b4910585563 | Validates roster/role/state/replay IDs but accepts caller-supplied progress amount and lacks a trusted world-interaction adapter; final escape is match-level boolean. |

### Confirmed source-to-contract status

- P0-I/P0-D: MatchRuntimeService exists as a module, but the bootstrap does not compose it. Readiness/event ordering is **not implemented**.
- P0-K: local heartbeat generation exists, but it is not a persistent fencing token. LeaseToken + Generation and ordered per-user command processing are **not implemented**.
- P0-E: immutable Result/RewardPlan + grant/return ledger are **not implemented**. Standalone outbox is not the current P0-E V1 proposal.
- P0-A: MatchBackend remains the actual sole transfer writer in source; repository extraction is **proposed/pending**, not committed.
- P0-C: Inventory/Resource/Crafting/Shelter/trusted interaction modules are **absent**.
- P1 Threat/Combat/SurvivorState/Escape: required modules are **absent**; ObjectiveService alone does not prove player-level combat/escape.

### Official platform API changes checked

- MarketplaceService:BindReceiptHandler() is present in the current Creator Hub API alongside ProcessReceipt. Current Developer Products instructions still direct receipt handling through ProcessReceipt. BindReceiptHandler can handle filtered DeveloperProduct IDs or a catch-all, takes precedence for matching product IDs, and lets unmatched products fall through to ProcessReceipt. Current source still uses one ProcessReceipt callback. Keep that path until OD-050 and API contracts are resolved; do not double-register or split grant ownership.
- Roblox recommends ordered per-key retries, bounded exponential backoff with jitter, handling unknown write outcomes, and UpdateAsync for concurrent read-modify-write; its callback cannot yield.
- Current chat/content-maturity rules are documented in [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]], section 14.

**Decision status:** no owner choice is changed. OD-001–OD-059 remain as recorded in the owner decision register; recommended defaults remain Pending. No source implementation or testing was performed.


## Full lifecycle branch stack follow-on — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

New source review compared the broad PR #14 MatchPlace graph, the separate matchmaking-v4 branch and the results/return/shutdown PR stacks. The principal added findings are: pre-start loss is only partially fixed on matchmaking-v4; RoleHistoryStore can commit ThreatCount before Active and some initialization-failure paths never FinalizeMatch; PR #14 still couples Results to a whole-roster reward grant batch; its phase signal mixes reward recovery; and the disconnect idempotency marker can suppress retry after policy failure. These are static branch findings, not runtime race/test results.

The five-map code stack remains separate from the newer lobby-client, result/return and centralized shutdown stacks. Do not present a module existing on one branch as a complete integrated release system.
