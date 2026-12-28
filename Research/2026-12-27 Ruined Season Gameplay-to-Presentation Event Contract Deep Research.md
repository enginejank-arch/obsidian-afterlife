# Ruined Season — Gameplay-to-Presentation Event Contract Deep Research

**Document ID:** RS-UI-RESEARCH-006  
**Research date:** 2026-12-27  
**Status:** Official Creator Hub documentation review + static source audit + cross-contract reconciliation. No source implementation or Studio execution claimed.

## Executive findings

This pass audited the event boundary that connects authoritative gameplay to HUD, animation, audio, captions and VFX. It exposes a gap between existing domain transaction contracts and current source event signals.

1. The reviewed game source has internal BindableEvents for objective and phase changes, but their emitted arguments do not form a versioned, revisioned event contract.
2. ObjectiveService emits ObjectiveChanged with change type, MatchId and a safe objective copy. That copy has no EventId or DomainRevision; the owning match has no MapVersion binding in this source implementation.
3. MatchService emits PhaseChanged with a phase string and snapshot, but the snapshot has no PhaseRevision. The same signal also emits RewardRecoveryExhausted, which is not a phase transition.
4. No production MatchNotification remote or MatchPlace client subscriber is present in reviewed main. Match Client and Remote Protocol remains design-only.
5. Roblox RemoteEvents are reliable and ordered only within one connection and one direction while the recipient remains connected. A yielding event handler can overlap with the next handler, and Workspace properties/instances can replicate before or after a remote notification.
6. BindableEvent is same-side only, asynchronous, and invokes connected callbacks in separate threads whose ordering is not guaranteed. It is not a durable event log.
7. UnreliableRemoteEvent is unordered/unreliable, has no ordering relation to reliable remotes, and can drop payloads above 1,000 bytes. It must not carry gameplay or critical warning truth.
8. MessagingService is best effort and not guaranteed (typically 1–2 seconds, 1 kB message limit). Cross-server notification can be a wake-up hint only; authoritative invitation/match/transaction state must be independently queryable and recoverable.
9. Ruined Season needs three distinct layers: immutable server-only DomainEvent, safe per-recipient MatchNotification projection and revisioned MatchSnapshot.
10. EventId, OperationId, EffectId and CueId must remain separate. The strongest design is a single server event dispatcher and a single non-yielding client intake/reducer, with domain revisions and snapshot recovery. Presentation cues are transient and never state authority.

## 1. Reviewed source baseline

Repository: enginejank-arch/Afterlife  
Branch: main  
Reviewed source commit: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708

Files:
- src/server/Services/ObjectiveService.lua — blob 6cf58331294e03b98fd484dea1b0fa542c2a438e
- src/server/Services/MatchService.lua — blob 81c9bb8f67cd159eed530d6d357f818d2c0f76f6
- src/server/Services/WaitingRoomServer.lua — blob 1d7f082c91527968638430ca6315ddcc763b6c0d
- Design/Client/MatchRemoteProtocol.md — design draft, not implementation.

### ObjectiveService findings
- Constructor creates ObjectiveChanged = Instance.new("BindableEvent").
- UpdateProgress mutates objective progress/contributor state, then fires Completed or ProgressUpdated.
- _unlockDependents fires Unlocked.
- FailObjective fires Failed; CompleteObjective fires Completed.
- Current event args are change type, MatchId and safeCopy(objective).
- The safe objective copy includes ObjectiveId, MapId, State, progress/requirements, contributors, dependencies and timestamps, but no EventId, DomainRevision, ObjectiveGraphVersion or MapVersion.
- Legacy UpdateProgress still accepts caller-provided progress amount and interaction ID. The vault contract separately proposes TrustedInteractionAdapter plus immutable server-authored ApplyTrustedProgress/IngestDomainEvent; that remains design-only pending source changes.

### MatchService findings
- Constructor creates PhaseChanged = Instance.new("BindableEvent") and subscribes to ObjectiveService.ObjectiveChanged.
- ObjectiveChanged subscription only reevaluates match outcome on Completed.
- _setPhase updates Phase and fires PhaseChanged(nextPhase, snapshot).
- Current snapshot includes MatchId, MapId, Phase, PhaseStartedAt, PhaseDeadline, Outcome, RosterUserIds, ThreatUserId, ActiveSurvivorCount and role assignments, but no PhaseRevision or MapVersion.
- _scheduleRewardRetry also fires PhaseChanged("RewardRecoveryExhausted", snapshot), mixing recovery notification into the phase signal.
- MatchService keeps its own mutable ActiveSurvivorCount and consumes ObjectiveService's team-level SurvivorEscapeComplete, previously identified as an ownership gap relative to individual SurvivorStateService state.
- These are static source observations, not runtime race findings. No automated test, Studio playtest or production instrumentation was run.

### WaitingRoomServer / remote boundary
- _notifyMembers sends each lobby member LobbyNotification with Type and Snapshot.
- This is legacy lobby transport, not the new match protocol.
- Preserve the existing lobby compatibility boundary; do not silently replace LobbyRequest/LobbyNotification while adding match events.
- Design/Client/MatchRemoteProtocol.md proposes MatchIntent, MatchSnapshot, MatchNotification, MatchStatusRequest and MatchStatusResponse, but explicitly says no MatchPlace remotes or client controllers exist.

## 2. Official Roblox transport evidence

Checked 27 December 2026.

### RemoteEvent
Roblox's current delivery guarantee is precise:
- messages are reliable and ordered for a single connection in a single direction;
- retransmission applies while the recipient remains connected;
- ordering applies across RemoteEvent instances in that direction;
- messages undelivered when the recipient disconnects are lost;
- missing-handler queues have bounded count/memory and overflow can discard invocations;
- handler starts are ordered, but if a handler yields, the next handler can start before the earlier handler finishes;
- RemoteFunction invocation order is not guaranteed relative to RemoteEvent messages.

Engineering consequence: use one reliable MatchNotification event path, a non-yielding intake callback and one FIFO client reducer. Do not call WaitForChild, preload, Translator acquisition, task.wait or any yielding function inside the ordered reducer. Let later presentation tasks operate only after the state/revision acceptance decision.

### UnreliableRemoteEvent
- It provides neither delivery nor ordering guarantees.
- It has no ordering relation to RemoteEvents or RemoteFunctions.
- It can drop a message if payload exceeds 1,000 bytes, the network is congested/lost, throttling is exceeded or no handler is connected.
- It does not wait for earlier messages; later packets can arrive first.

Engineering consequence: reserve it for replaceable, short-lived, noncritical continuous presentation. Never use it for objectives, effects, inventory, escape, results, trade, phase or critical warnings.

### Replication order
Roblox documents that Workspace property/instance replication order relative to RemoteEvent callbacks is not guaranteed. A property change can reach the client before or after the related RemoteEvent. This does not establish cross-type ordering or guarantee a referenced streamed instance exists.

Engineering consequence: do not send a “part is active” message and immediately assume the part's attributes/properties are ready. Carry TargetStableId and MapVersion; resolve streamed instances with listeners/timeouts. Keep HUD/caption meaning even when the world object is not currently streamed.

### BindableEvent
BindableEvent is asynchronous one-way communication between scripts on the same side of the client/server boundary. It does not cross the network. Connected functions run in separate threads; multiple listeners execute in unpredictable order.

Engineering consequence: existing ObjectiveChanged/PhaseChanged signals are internal notifications, not event persistence or ordered fan-out. If sequencing matters, use one aggregator callback or typed module call and a single dispatcher queue.

### MessagingService
MessagingService communicates between servers in the same experience, typically in 1–2 seconds, but delivery is best effort and not guaranteed. Current documentation lists a 1 kB message-size limit and rate constraints that may change.

Engineering consequence: never use it as inventory/trade/match/result transaction authority. For cross-server friend-trade invitations, persist the pending InviteId first; MessagingService only wakes the recipient's current server to query that state. Reconnect and opening Pending Invites recover the same invite without relying on the message.

### Shared server time
Workspace:GetServerTimeNow() returns a monotonic estimate of server Unix time, with approximately synchronized values across clients. It is useful for aligning local presentation timelines. It is not a secure clock for timed rewards.

Engineering consequence: use server-authored timestamps for local telegraph/cue/countdown animation alignment; keep deadlines and authorization on the server. Do not accept client clock readings as proof an effect window expired or a trade countdown completed.

## 3. Reconciled identity model

| Identity | Owner | Purpose |
|---|---|---|
| RequestId | Client correlation | Retry the same transport request |
| OperationId | Server mutation owner | Identify one logical transaction |
| EffectId | Server effect owner | Identify one gameplay effect |
| EventId | Server event producer | Identify one immutable occurrence of a committed domain fact |
| CueId | Presentation registry | Select a semantic visual/audio/caption/animation definition |
| DomainRevision | Domain aggregate | Reject stale state |
| PhaseRevision | MatchService | Reject stale match phase |
| MapVersion | Match/map authority | Bind events to the pinned map |
| AssetId | Roblox asset registry | Resolve concrete uploaded asset |

One operation may create multiple events. Each has its own EventId and a CausationOperationId. One domain event may produce different safe CueIds for Threat, Survivors, the affected player or another permitted audience. The domain event itself is never serialized to clients.

## 4. Proposed three-layer event pipeline

1. **Domain owner commit:** owning service validates, mutates state and increments its own DomainRevision. It creates one immutable EventId plus canonical payload fingerprint and records the event/outbox entry before yielding.
2. **Domain consumer delivery:** for required cross-domain consumers, an idempotent dispatcher forwards the immutable event. Succeeded/AlreadyApplied closes that consumer delivery. Pending/Unavailable retains it. Retry uses the same EventId/payload; changed payload conflicts.
3. **Client-safe projection:** a server presentation publisher filters eligible players, redacts fields per recipient and maps EventType to CueId. It sends only the safe projection through MatchNotification. MatchSnapshot remains the source of persistent UI state.

Do not combine these responsibilities into a generic client-writable event bus. Clients submit intents; server services produce facts.

## 5. Example event lifecycle mapping

| Event | Source | Event emitted only after | Presentation policy |
|---|---|---|---|
| MatchPhaseChanged | MatchService | Valid phase commit | All match participants receive safe phase update |
| RoleAssignmentCommitted | RoleService | Role assignment snapshot committed | Each participant receives own role; roster exposure is separately policy-filtered |
| ThreatAbilityTelegraphed | ThreatService | Authorization/cost reservation and telegraph lifecycle start | Survivors receive counterplay warning; Threat receives own ability state |
| ThreatEffectApplied | CombatService / MapHazardService / ShelterService | Owning effect mutation committed | Role/target-specific safe projection |
| ResourceCollected | ResourceService | Inventory Succeeded/AlreadyApplied and node depletion committed | Collector gets precise receipt; team state only per policy |
| CraftCommitted | CraftingService | Atomic inventory mutation committed | Actor receives committed result; local animation is not success |
| ObjectiveStateChanged | ObjectiveService | Objective progress/state revision commits | Safe objective snapshot and optional cue |
| ExtractionReady | ObjectiveService | Final objective enters readiness | Not synonymous with any individual escape |
| ParticipantEscaped | SurvivorStateService | Participant transition to Escaped commits | Individual state and approved team projection |
| MatchOutcomeCommitted | Result owner after MatchService decision | Immutable ResultId/ResultFingerprint becomes durable | Per-participant result projection |
| RewardPlanDurable / RewardGrantApplied | Results/reward owner | Respective ledger/profile state committed | Owner-only reward status |
| TradeInvitePending | Future FriendTradeService | Pending InviteId/revision committed | Targeted notification; recipient need not open menu |
| TradeStateChanged | Future TradeService | Trade aggregate revision commits | Only the two trade participants receive state |

The existing cross-modal critical cue kit already requires one semantic identity across visual, HUD, caption, audio, reduced-effects fallback and revision. This contract supplies the missing event/identity/transport/recovery layer; it does not invent new cue IDs or mechanics.

## 6. AI-assisted implementation failure modes addressed

- Conflating request, operation, event and asset IDs: explicit identity table and schema validation.
- Emitting success on button click or animation marker: producer commit-point matrix and source-owner allowlist.
- Using an internal BindableEvent as if durable/networked: source audit and delivery-layer separation.
- Broadcasting full service snapshots: server-side per-recipient projection and privacy tests.
- Assuming RemoteEvent delivery means UI processing completed: non-yielding intake and single FIFO reducer.
- Assuming Workspace properties/instances replicate before the remote: stable IDs, MapVersion and delayed local binding.
- Replaying one-shot cues on reconnect: snapshot/state recovery separated from transient cue history.
- Using UnreliableRemoteEvent for critical effects: explicit allowed/disallowed transport matrix.
- Using MessagingService as invitation or transaction database: authoritative invite store plus best-effort wake-up.
- Using local clock to decide match/trade outcome: server owns deadline; server-time estimate is presentation-only.
- Allowing hidden information into generic snapshots: audience projection before serialization.
- Allowing two services to own one transition: producer matrix references exact service ownership and EffectId/OperationId contracts.

## 7. New Codex acceptance gates

**R28 — Identity separation:** RequestId, OperationId, EffectId, EventId, CueId, AssetId, DomainRevision, PhaseRevision and MapVersion are distinct, typed and schema-validated.

**R29 — Commit-only domain events:** event producer is the owning service; event exists only after commit; immutable EventId/fingerprint survives retries; required consumers use idempotent outbox delivery.

**R30 — Revision and map/phase fencing:** all state-bearing event projections bind MatchId, MapVersion, PhaseRevision and aggregate DomainRevision; stale/mismatch is rejected.

**R31 — Audience projection and privacy:** server selects recipient and sanitizes fields before sending; no hidden role/position, private inventory/trade or internal state is disclosed.

**R32 — Ordered dispatch and non-yielding client intake:** one per-match server dispatcher orders related notifications; one non-yielding client callback feeds one FIFO reducer; no dependency on property replication order.

**R33 — Snapshot recovery and transient cue expiry:** reconnect restores persistent safe snapshots/status, not stale one-shot cues; duplicate/stale/expired cues are ignored.

**R34 — Cross-modal registry and evidence:** every critical event has one EventId mapped through CueId to HUD/caption/audio/animation/VFX/accessibility variants and a traceable test record.

## 8. Test expansion

Add these to existing TestService/StudioTestService/device QA:
- producer commit/reject/duplicate/uncertain outcome tests;
- event fingerprint replay and changed-payload conflict;
- required consumer unavailable/retry/AlreadyApplied;
- ObjectiveChanged and PhaseChanged schema/revision gap tests;
- mixed phase/recovery notification type test;
- RemoteEvent callback yields, competing event producers and FIFO reducer correctness;
- property/attribute replication before/after associated remote;
- no handler/queue pressure/client disconnect/rejoin snapshot recovery;
- UnreliableRemoteEvent loss/reorder/oversize and proof no critical state relies on it;
- player-specific audience matrix (Threat, Survivor A, Survivor B, eliminated/spectator if approved);
- friend invitation recipient gets toast/pending state without opening trade menu; missed wake-up recovers from authoritative invite list;
- cross-modal parity for muted, mono, reduced-effects, low-brightness, mobile and gamepad;
- server clock alignment under network simulation and deadline tampering attempts.

## 9. Official Roblox Creator Hub references

Checked 27 December 2026:
- [Remote events and callbacks — delivery guarantees, ordered remotes, handler yielding, UnreliableRemoteEvent limits](https://create.roblox.com/docs/scripting/events/remote)
- [Properties and attributes — replication order relative to RemoteEvent callbacks](https://create.roblox.com/docs/scripting/attributes)
- [Securing the client-server boundary — schema, context, type/value validation and NaN/infinity](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Bindable events and callbacks — same-side scope and asynchronous listeners](https://create.roblox.com/docs/scripting/events/bindable)
- [MessagingService — cross-server best-effort messaging](https://create.roblox.com/docs/reference/engine/classes/MessagingService)
- [Cross-server messaging](https://create.roblox.com/docs/cloud-services/cross-server-messaging)
- [Workspace:GetServerTimeNow](https://create.roblox.com/docs/reference/engine/classes/Workspace)
- [Data stores — cross-place persistent data and temporary MemoryStore distinction](https://create.roblox.com/docs/cloud-services/data-stores)

## 10. Execution status

- [x] Official networking, event, replication, security, messaging and clock docs reviewed.
- [x] Current ObjectiveService, MatchService and WaitingRoomServer source statically inspected.
- [x] Existing API and cross-modal cue contracts reconciled.
- [x] R28–R34 defined for Codex.
- [ ] API owner approval and payload schema freeze.
- [ ] Event registries, publisher/dispatcher and consumer outboxes implemented.
- [ ] MatchNotification remote/client subscriber implemented.
- [ ] Service contracts and source signatures aligned.
- [ ] Studio/multi-client tests executed.
- [ ] Runtime/production evidence collected and owner acceptance recorded.

This is research and proposed contract work only. No game source code, remote instances, tests or Studio runtime were changed or executed.


## Companion API contract

The machine-oriented implementation contract is [[../API Contracts/Match Event and Presentation Delivery - API Contract]]. It defines the proposed DomainEvent, MatchNotification and MatchSnapshot schemas, identity separation, commit/outbox behavior, producer/audience matrix, transport rules and acceptance tests. This research report records platform evidence and current source gaps; the API contract is the proposed interface Codex must implement only after approval.
