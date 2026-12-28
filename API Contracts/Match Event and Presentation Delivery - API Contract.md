# Ruined Season Match Event and Presentation Delivery — API Contract

**Version:** 0.1  
**Date:** 27 December 2026  
**Status:** Proposed architecture contract; owner approval and implementation pending  
**Scope:** Server-authored domain events, safe per-client notifications, snapshot reconciliation, cross-modal presentation and recovery.  
**Execution boundary:** Vault contract only. No source code, remotes, event registries, tests, Studio/runtime execution or playtesting were created.

## 1. Authority and purpose

This contract connects authoritative gameplay state to HUD, captions, audio, animation and VFX without allowing a presentation system to become a source of gameplay truth.

The server-side domain owner remains the sole authority:
- MatchService: match phase and outcome decision.
- RoleService: role assignment.
- ThreatService: ability eligibility, resource reservation, telegraph lifecycle and effect orchestration.
- CombatService: character health, damage, status effects and combat resolution.
- MapHazardService: environmental state and hazard lifecycle.
- ShelterService: structure state, health and repair.
- ResourceService and InventoryService: resource claim and committed inventory mutation.
- CraftingService and InventoryService: committed craft transaction.
- ObjectiveService: objective graph, progress and dependencies.
- EscapeCoordinator and SurvivorStateService: individual escape and participant state.
- MatchResultsService and MatchResultsRepository: immutable result and reward/return ledger.
- Future FriendTradeService or TradeService, if approved: invitation and trade state.

A presentation publisher routes safe projections. It never changes domain state, commits an operation, chooses a winner, applies damage, advances an objective or grants an item.

## 2. Identity types — never overload them

| Identity | Owner | Meaning | Must not be used as |
|---|---|---|---|
| RequestId | Client-generated; server validates | One transport request correlation identity, reused on retry | Mutation, effect or event identity |
| OperationId | Server/domain owner | One logical mutation or transaction | Client-selected ID or cue ID |
| EffectId | Server effect owner/orchestrator | One gameplay effect lifecycle | Animation asset ID |
| EventId | Server event producer | One immutable occurrence of a domain fact | OperationId, asset ID or localization key |
| CueId | Versioned presentation registry | Semantic definition mapping a fact to presentation variants | Unique occurrence or gameplay permission |
| DomainRevision | Aggregate owner | Monotonic revision for one domain aggregate | Global event sequence |
| PhaseRevision | MatchService | Monotonic revision for match phase transition | Timer value |
| MapVersion | Match/map authority | Immutable running map/manifest version | Client's local map asset version |
| AssetId | Asset registry/Roblox | Concrete uploaded or owned asset reference | Semantic event or CueId |

One operation may cause multiple events. Each event has its own EventId and carries its causation OperationId. A single EventId can be projected into different safe CueIds for different recipients. The server never sends the unfiltered domain event to clients.

## 3. Server-only DomainEvent envelope

The authoritative producer creates an immutable server-only event after the owning state transition commits.

Required fields:
- EventSchemaVersion
- EventId
- EventType from a strict allowlist
- SourceService
- MatchId
- MapId and MapVersion when map-scoped
- PhaseRevision when phase-scoped
- AggregateType
- AggregateId
- DomainRevision
- OccurredAtServerTime
- PayloadFingerprint
- bounded, typed Payload
- optional CausationOperationId
- optional CausationEffectId
- optional CausationEventId

Rules:
1. The owner creates and stores EventId once with the event/outbox record. Every retry reuses that EventId and exact fingerprint.
2. Emit only after the owning state mutation commits. A request, button press, telegraph preview or animation marker is not a committed domain event.
3. The source service is authoritative for its event type. Consumers validate source/type allowlists.
4. No client chooses EventId, EventType, SourceService, DomainRevision, payload fingerprint, effect outcome or progress.
5. ExpectedRevision is a mutation precondition, not part of the event fingerprint.
6. Payloads are immutable and bounded. Never include unbounded Instance trees, raw profile data, lease tokens, private offer contents, hidden coordinates or arbitrary Instance references.
7. Domain consumers process by EventId plus fingerprint. Same ID and same fingerprint returns AlreadyApplied/original result; same ID and changed fingerprint returns Conflict. Pending/Unavailable does not advance state.
8. Domain events are not client notification envelopes. A server projection stage applies recipient policy before any client send.

### Cross-domain event delivery

For events whose consumption is required to complete a gameplay transaction, such as ResourceCollected advancing an objective:
- retain a bounded producer outbox entry until every required consumer returns Succeeded or AlreadyApplied;
- preserve EventId/fingerprint on retry;
- consumers must be idempotent;
- Pending/Unavailable keeps the entry unresolved;
- do not silently drop a required event after a consumer timeout;
- compact only after delivery/recovery is resolved or the match is explicitly aborted under its recovery policy.

This outbox is distinct from the transient client presentation queue. Persistent result/reward obligations continue to use MatchResultsRepository and RewardOutbox contracts.

## 4. Client-safe MatchNotification projection

MatchNotification is an ephemeral presentation message, not a durable event store and not a substitute for MatchSnapshot.

Proposed projection:
- ProtocolVersion
- EventId
- EventType
- MatchId
- MapId and MapVersion when applicable
- PhaseRevision when applicable
- DomainType
- AggregateId only when safe for that recipient
- DomainRevision and RequiredDomainRevision
- CueId
- CueCatalogVersion
- OccurredAtServerTime
- optional ExpiresAtServerTime
- bounded SafeParameters
- optional safe TargetStableId for local streamed-world binding

Do not include the server-only audience rule, complete recipient list, private user state or unredacted DomainEvent payload. Server chooses recipients and constructs an individual sanitized projection. Use FireClient for scoped/private facts; never FireAllClients merely for convenience when an event is role-, team-, player- or trade-private.

CueId resolves locally against a versioned presentation registry to:
- localization/caption key and typed formatting arguments;
- HUD icon, label and component key;
- optional audio cue;
- optional animation profile/marker mapping;
- optional VFX profile;
- reduced-motion/reduced-effects equivalent;
- accessibility priority and expiry behavior.

A runtime notification must not carry arbitrary asset IDs or executable code.

## 5. Persistent state versus transient presentation

### MatchSnapshot
Owns the current safe state required to render the HUD and screens. It carries MatchId, MapVersion, PhaseRevision, domain type/aggregate ID/revision, schema version and a safe snapshot.

### MatchNotification
Triggers transient presentation only: a short warning, acknowledgement, sound, caption, role-reveal transition or animation response. It cannot independently establish an inventory balance, objective state, health value, escape outcome, trade acceptance, reward grant or match winner.

### Recovery rules
- On initial join/rejoin, request current safe snapshots and outstanding operation statuses.
- Do not replay expired one-shot audio, shake, impact flash, role reveal or old attack wind-up cues after reconnect.
- Restore persistent states from snapshots; do not reconstruct transient moments from a stale event backlog.
- Keep a bounded EventId deduplication cache for the current MatchId/session. Repeated ID is ignored; same EventId with conflicting fingerprint is rejected and diagnosed.
- Reject wrong MatchId/MapVersion and lower PhaseRevision/DomainRevision.
- A cue whose RequiredDomainRevision is newer than the local store waits briefly for its matching snapshot/revision or requests status; it must not display against contradictory older state.
- If the client is already beyond the cue's revision or its expiry has passed, discard the cue.
- A cue referencing a streamed target still displays its HUD/caption equivalent. Bind local VFX/audio to the stable target if/when it streams in; never make UI or state restoration depend on that Instance being present.

## 6. Roblox transport ordering and handler requirements

Official Roblox networking behavior is more nuanced than “RemoteEvents are ordered”:
- RemoteEvents are reliable and ordered for one connection in one direction while the recipient remains connected. Roblox retransmits messages in transit.
- The ordering guarantee applies across RemoteEvent instances in that direction.
- Messages not delivered when a recipient disconnects are lost.
- If no handler is connected, messages are queued only within bounded queue-count/memory limits; overflow can discard invocations.
- Handler starts are ordered, but a yielding handler can overlap with the next handler and finish later.
- RemoteFunction invocations and RemoteEvent messages have no guaranteed relative ordering.
- UnreliableRemoteEvents guarantee neither delivery nor order, have no ordering relationship with reliable remotes, and may drop payloads above 1,000 bytes.

Therefore:
1. Use reliable MatchNotification RemoteEvent for critical gameplay cues and authoritative state-linked notifications.
2. Use one non-yielding OnClientEvent intake callback. Validate envelope shape and enqueue; do not wait for Workspace objects, assets, remotes or asynchronous APIs inside it.
3. Apply notifications through one FIFO client reducer/dispatcher. State application must not yield. Start sound/animation/VFX loading only after the ordered state acceptance decision.
4. Serialize server event publication through one per-match dispatcher. Domain services enqueue immutable events; dispatcher assigns revisions/projection order and sends them deterministically. Avoid concurrent producers independently racing to publish causally related events.
5. Never split dependent ordering between RemoteFunction and RemoteEvent paths. Use the existing RemoteEvent protocol and revisions.
6. Do not assume a Workspace property, attribute, tag or streamed Instance has replicated when its RemoteEvent arrives. Use stable IDs, change listeners, bounded target resolution and safe fallbacks.
7. UnreliableRemoteEvent may carry only replaceable, short-lived, noncritical presentation data. It must never carry damage, item transfer, escape, objective, inventory, trade, match result, persistent phase or critical warning truth.
8. RemoteEvent reliability is not persistence. Reconnect always resynchronizes from domain snapshots/status APIs.

## 7. Internal server events and cross-server messages

### BindableEvent
BindableEvent communicates asynchronously between scripts on the same side of the client/server boundary. It does not replicate to clients. Connected callbacks run in separate threads, and callback order across multiple listeners is not guaranteed.

For a domain producer requiring exact sequencing:
- prefer direct typed module API invocation or one registered aggregator callback;
- do not attach many unordered listeners and assume a particular listener completes first;
- keep callbacks bounded and avoid yielding before the dispatcher accepts the event;
- make domain consumer idempotency explicit regardless of the internal signal used.

A BindableEvent is an internal signal, not a durable event log or client transport.

### MessagingService
MessagingService is cross-server, best-effort and not guaranteed; Roblox documents typical delivery around 1–2 seconds and a 1 kB message limit. It must not own match state, inventory, trades, receipts, rewards or any critical transition.

If an approved cross-server friend-trade invitation needs to notify the server hosting the recipient:
- commit the invitation in its authoritative invitation store first;
- use MessagingService only as a wake-up hint;
- the recipient server queries/reconciles the authoritative pending invitation by InviteId;
- recipient reconnect or opening Pending Invites fetches the same authoritative pending state;
- loss/delay of the message must not lose the invitation.

The recipient receives a targeted notification without needing to open the trade menu; opening the menu is only an optional way to review/accept pending invites. Acceptance remains a separate explicit, server-validated action.

## 8. Time and synchronization

Use Workspace:GetServerTimeNow() for a client presentation timeline that must align with a server-authored start/expiry time. Roblox documents it as a monotonic estimate of server Unix time shared approximately across clients.

- Server decides whether an ability, countdown, trade offer, extraction or match deadline is active.
- Client uses server time only to animate a visual countdown or align a presentation cue.
- A client-provided timestamp never authorizes an action, extends a deadline or proves that an effect has elapsed.
- Use os.clock() for local elapsed-time profiling/measurement, not as a shared client/server epoch.
- Persistent rewards and deadlines remain governed by server state/persistence policy, not client clocks.

## 9. Authoritative event catalog — initial allowlist proposal

Event names below are semantic candidates, not new mechanics or approval of currently missing systems.

| EventType | Authoritative producer | Commit point / stable cause | Recipient projection rule |
|---|---|---|---|
| MatchPhaseChanged | MatchService | Valid phase commit; PhaseRevision | All admitted match participants; safe phase/timing fields |
| RoleAssignmentCommitted | RoleService | Role assignment snapshot committed; role revision | Each participant receives own role; roster exposure separately policy-filtered |
| ThreatAbilityTelegraphed | ThreatService | Request validated, costs reserved and telegraph lifecycle started; AbilityRequestId/EffectId | Survivors receive only approved warning geometry/semantics; Threat gets own ability state |
| ThreatEffectApplied | CombatService / MapHazardService / ShelterService | Effect mutation committed; EffectId plus target aggregate revision | Each recipient receives permitted result; never raw hidden target data |
| ParticipantConditionChanged | CombatService / SurvivorStateService | Health/condition/participant transition committed; EffectId + relevant revision | Target, team and Threat receive distinct safe projections |
| ResourceCollected | ResourceService | Inventory transaction Succeeded/AlreadyApplied and node depletion committed; CollectionOperationId | Collector gets precise receipt; team gets only approved shared resource state |
| CraftCommitted | CraftingService | Inventory transaction confirmed; CraftOperationId | Crafter receives committed result; objective progress follows ObjectiveService event |
| ShelterStateChanged | ShelterService | Structure mutation committed; StructureId + StructureRevision | Audience may see public structure condition; private inventory/cost excluded |
| ObjectiveStateChanged | ObjectiveService | Objective state/progress transition committed; ObjectiveId + DomainRevision | Match-safe objective snapshot; contributor details only if policy permits |
| ExtractionReady | ObjectiveService | Final objective reaches readiness; objective revision | Eligible participants receive readiness; this does not mean anyone escaped |
| ParticipantEscaped | SurvivorStateService | Individual Escaped transition committed; EscapeOperationId + ParticipantRevision | Escaped participant and permitted match participants receive appropriate projection |
| MatchOutcomeCommitted | MatchResultsService/Repository after MatchService decision | Immutable ResultId/ResultFingerprint durable | Each participant gets only approved result projection |
| RewardPlanDurable | MatchResultsRepository | Reward plan/participant ledger durable | Owner gets own earned/plan-durable/saving/applied status |
| TradeInvitePending | Future FriendTradeService | Pending InviteId/revision committed | Targeted notification to invitee; no menu open required; no offer acceptance inferred |
| TradeStateChanged | Future TradeService | Trade aggregate revision committed | Only the two participants receive exact trade-state projection; no public broadcast |

For every new event type, require a registry row before implementation. Unknown EventType/CueId is rejected or rendered with a safe generic fallback; it never causes client code execution.

## 10. Domain-specific correctness rules

- Threat: a telegraph is not proof the effect committed. Separate Telegraphed, EffectCommitted, Applied, Rejected, Expired and RecoveryPending. Effect owner, not animation marker or client cue, determines Applied.
- Combat: EffectId is stable across effect application and participant-state reconciliation. A duplicate notification cannot cause duplicate damage or knockback.
- Resources: emit ResourceCollected only after InventoryService confirms the exact grant and ResourceService commits node depletion. ObjectiveService consumes that stable EventId/fingerprint.
- Crafting: emit CraftCommitted only after atomic inventory mutation is confirmed. A local crafting animation or Ready preview is not completion.
- Shelters: emit ShelterStateChanged only after structure state commit. VFX cannot imply destroyed/disabled before ShelterService says so.
- Objectives: objective progress/completion come only from ObjectiveService. ExtractionReady is not ParticipantEscaped.
- Escape: only SurvivorStateService commits each player's Escaped state. The final extraction objective cannot mark the entire roster escaped.
- Results/rewards: display only after result/reward ledger provides corresponding durable state. Earned, PlanDurable, Saving, Applied and Pending remain distinct.
- Trade: an invite notification means the pending invite exists, not that recipient accepted, opened the menu or agreed to an offer. Trade countdown starts only after both parties confirm the same offer revision under the existing trade state machine.

## 11. Exact consumer and projection boundaries

- ObjectiveService.IngestDomainEvent accepts only registered committed domain event types, stable EventId and canonical fingerprint. It is a domain consumer, not a generic public event sink.
- ThreatService publishes ability lifecycle facts; CombatService, MapHazardService and ShelterService publish the final domain effects they own.
- MatchService phase/outcome and participant snapshots must be reconciled against canonical owners; presentation code must not rebuild a competing active-survivor counter.
- Client projection is generated from safe snapshots and approved event fields, not by serializing service tables or server Instances.
- Recipient filtering runs before serialization and before FireClient/FireAllClients.
- Never let a client query another participant's private event history.
- No arbitrary Instance references or server paths are part of the cross-modal contract. Use TargetStableId and resolve locally if streamed.

## 12. Acceptance tests — required before implementation sign-off

### Producer/domain integrity
1. No event on request received, validation started, preview, rejected operation or cancelled pre-commit operation.
2. Exactly one canonical EventId is stored for a committed event; retries reuse it.
3. Same EventId/fingerprint returns AlreadyApplied; changed payload under same ID returns Conflict.
4. Pending/Unavailable consumer retains required outbox entry and does not advance dependent state.
5. Cross-domain cause chain preserves CausationOperationId/EventId and exact source identity.
6. Consumer error or missing listener does not silently mark delivery complete.

### Protocol/ordering/recovery
7. Remote notifications use one reliable MatchNotification path; the client intake callback never yields.
8. Artificially yield a downstream renderer and confirm the FIFO reducer still applies the next domain notification in order.
9. Fire two causally related events from competing server tasks; dispatcher sequence is deterministic.
10. Disconnect before delivery; reconnect gets current snapshots/status but does not replay expired audiovisual one-shots.
11. Test no handler, late handler and bounded remote queue pressure; snapshot sync restores state.
12. MatchId, MapVersion, PhaseRevision and DomainRevision stale/mismatch are rejected.
13. Event references a property or streamed Instance that arrives later; state/UI remains correct and local VFX binds only after safe resolution.
14. Deliberately reorder an attribute/property change and its associated remote; UI still reconciles correctly.
15. UnreliableRemoteEvent packets are dropped, reordered and oversized; no gameplay or critical UI state changes.
16. GetServerTimeNow presentation schedule is aligned under network simulation; client cannot extend or complete authoritative windows by changing its clock.

### Recipient/information security
17. Threat-only state is never present in survivor payloads; survivor-only private state is not sent to Threat unless explicitly permitted.
18. TradeInvitePending reaches only the recipient and does not require the trade menu to be open; opening/refreshing the menu recovers the same invite if the message is missed.
19. Trade offer details are not disclosed to unrelated players; invite notification does not mark accepted.
20. Every role/audience pair has an allowlisted schema projection; no raw snapshot/table serialization.

### Cross-modal parity
21. One EventId/CueId trace maps to HUD, caption, audio, animation and VFX for each approved recipient variant.
22. Captions and visual indicators remain sufficient when audio is muted, mono, low-volume or unavailable.
23. Reduced-motion/low-effects mode preserves onset, active window and recovery meaning.
24. Duplicate/stale/expired event cannot replay audio, restart animation or leave persistent stale HUD.
25. Missing asset/unknown CueId produces safe fallback without blocking state reduction.

### Studio evidence
Use TestService for deterministic service-level tests, StudioTestService for multi-client role/audience tests, Studio network simulation (50–150 ms each direction) for delay assumptions, and separate physical mobile/gamepad verification. Script compilation is not runtime or UI evidence.

## 13. Required source/contract gaps and status

Current source audit findings are documented in [[Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]]:
- ObjectiveService has an internal ObjectiveChanged BindableEvent, but emitted arguments lack EventId, DomainRevision and MapVersion.
- MatchService has PhaseChanged BindableEvent and no PhaseRevision in its snapshot.
- PhaseChanged currently also emits the non-phase string RewardRecoveryExhausted.
- No production MatchPlace MatchNotification remote/client subscriber is implemented on reviewed main.
- MatchService and ObjectiveService still contain previously documented participant outcome ownership/revision gaps.
- ThreatService, CombatService, SurvivorStateService and MapHazardService are contracts/design targets, not complete source modules in reviewed main.

## 14. Status

- [x] Identity types separated.
- [x] DomainEvent and client presentation projection separated.
- [x] Persistent snapshot versus transient cue responsibilities separated.
- [x] Roblox RemoteEvent, UnreliableRemoteEvent, BindableEvent, replication-order and MessagingService behavior incorporated.
- [x] Server-time presentation use and security boundary specified.
- [x] Initial event producer/audience matrix proposed.
- [x] R28–R34 Codex gates defined in companion research.
- [ ] Owner approval of event type allowlist, payload schemas and audience policy.
- [ ] Event/Cue registries and schema validation created.
- [ ] Server dispatcher, producer outboxes and client ordered reducer implemented.
- [ ] API contracts and source signatures reconciled.
- [ ] Studio and multi-client tests executed and evidence reviewed.
- [ ] Owner production acceptance.

No runtime implementation, tests, Studio execution, publishing or deployment is claimed.


## Outbox lifetime and persistence boundary clarification — proposed revision 0.2

The word outbox here describes an owning service's bounded delivery/reconciliation record; it does not automatically mandate a DataStore write for every match event.

- Match-scoped events needed only by in-process match consumers may use a bounded server-memory outbox/ledger for the lifetime of that match, with stable EventId/fingerprint and idempotent retry.
- Persist an event/outbox obligation only when its owning domain contract requires recovery across server shutdown, place transfer or profile/session change. Reuse the appropriate existing repository/ledger (for example match result/reward, profile receipt or future authoritative invitation store); do not invent a parallel generic DataStore event log.
- High-frequency/transient presentation cues do not enter a durable outbox. MatchNotification is best-effort presentation after recipient projection; MatchSnapshot and operation-status APIs are the recovery path.
- If a match-server shutdown makes an unresolved in-memory cross-domain operation unrecoverable, follow the match abort/recovery policy rather than pretending the event was durably delivered.
- MessagingService never replaces a persistent invitation or transaction record.
