# Wave 53 — Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint

Date: 2026-12-26
Status: Design blueprint — not implementation, not visual validation
Scope: Afterlife lobby and match client journey, server/client protocol boundary, HUD and screen coverage
Source baseline: `enginejank-arch/Afterlife` main; README SHA `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345`; WaitingRoomServer SHA `1d7f082c91527968638430ca6315ddcc763b6c0d`
Vault baseline: Wave 52, dashboard commit `35c3b67a12fc01475687baa2a39d2399ca5d41ee`
Related: [[V1 Traceability, Coverage, and Evidence Matrix Review]], [[V1 Requirement-to-Source Traceability Matrix]], [[AFTERLIFE Client Protocol and Presentation Contract]], [[AFTERLIFE Security and Remote Authorization Contract]], [[AFTERLIFE ParticipantStateService and DisconnectPolicy Contract]], [[AFTERLIFE MatchPlace Composition and Lifecycle Ownership Contract]]

## 1. Executive finding

The current tracked source establishes a server-side lobby adapter, not a complete client journey. `WaitingRoomServer` creates a `RemoteFunction` named `LobbyRequest` and a `RemoteEvent` named `LobbyNotification` under `ReplicatedStorage.AfterlifeRemotes`. Its request action allowlist contains 14 actions. The request response projection is `Success`, `Snapshot`, and sanitized `Reason`; lobby notifications contain `Type` and `Snapshot`.

The reviewed README describes server-only Rojo mappings and no tracked client UI/controller layer. Searches for `StarterPlayer`, `LocalScript`, `ScreenGui`, and replicated remote client consumers returned no client implementation matches. This is a bounded repository search, not proof about untracked Studio assets or unpublished place contents.

The prior v1.0 client contract proposes `ProtocolVersion`, `RequestId`, `OperationId/IdempotencyKey`, `ExpectedRevision`, and versioned notification envelopes. Those fields are not present in the inspected `WaitingRoomServer` response or notification construction. They are target design requirements, not current wire facts. This blueprint preserves that distinction.

## 2. Evidence and confidence rules

Use these status labels in this document and downstream artifacts:

- **Source-observed:** directly present in the reviewed source revision.
- **Contracted:** described by an existing vault contract, not necessarily implemented.
- **Proposed:** new design introduced here.
- **Owner input required:** depends on unresolved owner policy or product decisions.
- **Platform/content dependency:** requires Roblox place configuration or authored assets.
- **Not evidenced:** not found in the reviewed tracked repository; do not infer absence from live Studio state.

Evidence reviewed:
- README and source layout/runtime integration boundary.
- Full `WaitingRoomServer.lua` source.
- Wave 52 requirement/source matrix and dashboard.
- Existing client protocol and security/remote authorization contracts.
- Repository code search for client UI/controller and replicated remote consumers.

No external benchmark, playtest, runtime, or visual claim is used in this blueprint.

## 3. Product journey: end-to-end state map

The client should be a presentation and intent layer over server-owned state. A screen transition is not proof that a server transition committed. Every asynchronous stage must show a pending state, an authoritative result, a recoverable failure where safe, and a terminal failure when retry is not safe.

| Stage | Primary surface | Client responsibility | Server authority / source | Entry evidence | Exit condition | Current status |
|---|---|---|---|---|---|---|
| J00 Boot | Loading / connection shell | Build UI shell, resolve remote availability, avoid false-ready display | Bootstrap and profile session | Player exists; remotes replicated | Profile state known or recoverable error | Proposed |
| J01 Profile gate | Profile loading / unavailable | Explain wait, retry policy, or safe exit | ProfileSessionService / PlayerDataService | Profile loaded predicate | Profile ready | Server predicate source-observed; screen absent |
| J02 Lobby discovery | Public lobby browser | Request list, render sanitized cards, refresh without duplicate requests | LobbyService via GetPublicLobbies | Profile ready | Selected lobby or create flow | Request action source-observed; view absent |
| J03 Lobby creation | Create/configuration sheet | Collect only approved settings, show validation errors | LobbyService CreateLobby | Profile ready | Authoritative lobby snapshot | Action source-observed; settings policy partly unresolved |
| J04 Lobby room | Roster, host, privacy, ready | Render roster and revision-aware changes; expose permitted actions | LobbyService | Snapshot from create/join/notification | Join/leave/configure/ready/start | Server actions source-observed; view absent |
| J05 Invitation | Invite/accept context | Present invite and target state without granting access locally | LobbyService invite authority | Valid invitation path | Authorized join or rejection | GrantPrivateInvite source-observed; incoming invite UI/event not evidenced |
| J06 Map vote | Candidate grid and vote status | Render options, submit one intent, show finalization state | MapVoteService | Lobby membership; host starts vote | Final selected map or explicit no-vote/error | Start/Cast/Get source-observed; candidates/content unresolved |
| J07 Start lock | Starting overlay | Disable conflicting controls; display pending, allow only valid cancel | LobbyService + MatchCoordinator | Host StartLobby accepted | Transfer pending/completed/rejected | StartLobby/CancelStart source-observed |
| J08 Transfer | Travel/loading | Communicate transition without promising arrival | MatchBackend / MatchCoordinator | Server transfer accepted | Destination admission or recoverable return | Backend path partial; client absent |
| J09 Match admission | Joining match | Wait for server roster/profile readiness; do not expose unverified role | MatchArrivalService / MatchRuntimeService | Destination join | Full admitted roster and match initialization | Server components source-present; full runtime composition incomplete |
| J10 Role reveal | Threat / survivor briefing | Show assigned role only after authoritative assignment | RoleService / MatchService | Match initialized | Briefing complete / match begins | Server module source-present; runtime composition and UI absent |
| J11 Match HUD | Shared match frame | Present phase/time/objectives/team state | MatchService / ObjectiveService | Match started | Outcome or disconnect | Service modules source-present; no complete integrated client feed |
| J12 Survivor loop | Objective, resources, inventory, shelter | Present available actions and authoritative feedback | Objective/inventory/resource/shelter owners | Role and phase authorize | Objective/resource/shelter state changes | Multiple systems design-only or absent |
| J13 Threat loop | Warden / Disaster Controller controls | Present role-specific controls, cooldown/status, target feedback | Threat controller / server ability owner | Threat role and phase | Ability accepted/rejected and authoritative result | Ability systems not complete |
| J14 Escape / outcome | Escape interaction and terminal result | Present per-player confirmed escape and match result | EscapeSession / OutcomePolicy | Trusted world interaction | Terminal outcome | Current global completion signal insufficient for per-player attribution |
| J15 Results | Summary and contribution | Display only server-issued result facts | Match settlement authority | Terminal match facts | Settlement complete/pending | Settlement manifest and full pipeline absent |
| J16 Rewards/progression | XP, currency, level, achievements | Show granted vs pending separately; never predict grant | RewardService / ProgressionService / PlayerDataService | Immutable settlement intent | Effects reconciled | RewardPolicy and complete progression pipeline absent |
| J17 Monetization | Shop / entitlement / receipt state | Present approved catalog, platform purchase prompt, owned state | MonetizationService + PlayerDataService + platform | Configured catalog | Receipt/entitlement reconciled | Catalog intentionally empty; no sellable V1 evidenced |
| J18 Return | Return-to-lobby / next-session shell | Show safe next action, preserve unresolved settlement status | Match lifecycle and lobby admission | Match terminal/leave disposition | New lobby or exit | Return orchestration not evidenced |
| J19 Reconnect | Rejoin/recovery shell | Distinguish reconnecting, re-admitted, expired, and unavailable | Participant/transfer/profile recovery owners | Connection restored | Authoritative current state | Policy and full recovery flow unresolved |

## 4. Lobby remote catalog — source-observed

### 4.1 Transport objects

| Object | Class | Location | Direction | Source behavior |
|---|---|---|---|---|
| `AfterlifeRemotes` | Folder | ReplicatedStorage | Replicated container | Created if absent; wrong class causes startup conflict |
| `LobbyRequest` | RemoteFunction | AfterlifeRemotes | Client → server invoke / server → client return | Single strict action dispatcher |
| `LobbyNotification` | RemoteEvent | AfterlifeRemotes | Server → client | Fires `{Type = changeType, Snapshot = snapshot}` to current snapshot members |

No client consumer was found in the tracked repository search. Do not describe the remotes as a complete client protocol implementation.

### 4.2 Request actions

| Action | Accepted fields beyond Action | Server service | Client-visible result / constraints |
|---|---|---|---|
| CreateLobby | Settings | LobbyService | Success/Snapshot/Reason |
| JoinLobby | LobbyId | LobbyService | LobbyId string, max length 48 |
| JoinPrivateLobby | LobbyId | LobbyService | LobbyId string, max length 48; invite authorization remains server-owned |
| LeaveLobby | none | LobbyService | Success/Snapshot/Reason |
| UpdateLobbySettings | Settings | LobbyService | Strict nested validation delegated to service |
| SetReady | Ready | LobbyService | Strict ready-state validation delegated to service |
| GrantPrivateInvite | TargetUserId | LobbyService + Players lookup | Positive integer UserId; target must be online |
| StartMapVote | VoteDurationSeconds | MapVoteService + LobbyService | Caller must be host; delayed finalization is scheduled |
| CastMapVote | MapId | MapVoteService | Caller must be in a lobby |
| GetMapVote | none | MapVoteService | Caller must be in a lobby |
| GetPublicLobbies | none | LobbyService | Public snapshots |
| GetLobbySnapshot | LobbyId | LobbyService | Private lobby visible only to own members; closed public lobby not visible to outsiders |
| StartLobby | none | LobbyService + MatchCoordinator | May return TransferPending or StartPending as successful pending states |
| CancelStart | ExpectedRevision | LobbyService | Positive integer revision required |

The adapter rejects unknown actions and extra top-level keys. It checks that the Player instance is connected, profile is loaded, and action rate budget is available before dispatch. It maps unknown/internal reasons to `InternalError`. Rate-limit values are configuration inputs and remain provisional.

### 4.3 Existing response and notification shape

Observed response:
- `Success: boolean`
- `Snapshot: any | nil`
- `Reason: sanitized string | nil`

Observed notification:
- `Type: changeType`
- `Snapshot: snapshot`

The adapter does not currently add protocol version, request correlation ID, event ID, operation ID, explicit revision field, or typed discriminated payload envelope. Do not claim these exist until source is deliberately revised under authorization.

## 5. Target client architecture

Proposed client packages (names are design labels, not committed files):

| Controller | Owns client presentation state | Reads from | Sends intent for | Must not own |
|---|---|---|---|---|
| BootstrapController | Boot readiness and screen routing | Remote availability, profile gate | None initially | Profile authority |
| ProfileController | Loading/error presentation | Profile-ready projection | Safe retry where supported | Profile contents/lease |
| LobbyBrowserController | Search/list/selection state | Public lobby snapshots | Join/create | Membership |
| LobbyController | Current lobby projection, pending action | Lobby snapshots/events | Leave/settings/ready/invite/start | Host/member/ready truth |
| MapVoteController | Vote UI, selected local intent, timer display | Vote snapshot | Start/cast vote | Winner/timer authority |
| TransferController | Loading/pending/error state | Transfer/admission projection | Explicit safe retry only | Teleport/roster truth |
| MatchController | Phase, role briefing, shared HUD projection | Match state projection | Match-safe intents | Phase/role truth |
| ObjectiveController | Objective presentation and local interaction affordance | Objective snapshots/events | Interaction intent | Objective completion |
| ParticipantController | Connection/rejoin state | Participant state projection | Rejoin/leave intent | Elimination/rejoin policy |
| InventoryController | Inventory presentation | Inventory projection | Equip/use/drop/craft intents | Item ownership/stock |
| ShelterController | Shelter presentation | Shelter projection | Build/repair/enter intents | Shelter integrity |
| ThreatController | Role-specific action presentation | Threat ability projection | Ability intent | Cooldown, cost, target effect |
| ResultsController | Results/reward pending state | Terminal outcome and settlement projections | Claim only if future policy requires | Grant amount/settlement |
| MonetizationController | Catalog/owned/purchase-pending presentation | Catalog and entitlement projection | Platform purchase intent | Receipt fulfillment |
| AccessibilityController | UI preferences and input mode | Local device/settings | Local presentation preferences | Server gameplay authority |

Each controller should expose a view-model contract independent of screen widgets. Screen widgets subscribe to immutable view models and dispatch typed user intents. Cross-controller writes to each other's state are prohibited; shared state is read through explicit projections.

## 6. State reconciliation and ordering

Proposed target rules:
1. Treat every server snapshot as a complete authoritative projection only if its contract says it is complete; otherwise identify patch semantics explicitly.
2. Maintain a local monotonically increasing revision per aggregate (lobby, vote, match, objective, participant, inventory, settlement).
3. Reject an incoming snapshot older than the latest accepted revision.
4. Deduplicate events using server-issued EventId when the protocol supports it.
5. Never infer success from a button press, animation, local countdown, or optimistic local mutation.
6. Pending UI is keyed to a request/operation identity; stale responses cannot close a newer pending operation.
7. On reconnect, rebuild from authoritative snapshot queries; do not assume missed RemoteEvent delivery can be replayed.
8. If the existing wire format lacks revision or event identity, use only the guarantees actually supplied by the owner service; do not fabricate ordering guarantees client-side.
9. Every yielding server operation must recheck lifecycle generation and operation ownership before publishing a result, consistent with the security and durable-record contracts.
10. A terminal state is monotonic only where the owning domain contract explicitly defines it.

## 7. Error presentation model

| Class | Example existing reason / future category | UX behavior | Retry safety |
|---|---|---|---|
| Input correction | InvalidRequest, InvalidSettings, InvalidLobbyId | Inline field-level explanation | After correction |
| Access/authorization | NotHost, InvitationRequired, NotInLobby | Explain unavailable action; refresh state | Usually not by repeating unchanged request |
| Capacity/state conflict | LobbyFull, LobbyNotOpen, StaleRevision | Refresh authoritative snapshot | Retry only with current state |
| Profile gate | ProfileLoading | Loading state with bounded wait messaging | Only if owner contract permits |
| Rate limit | RateLimited | Brief neutral cooldown; avoid punitive wording | After server budget permits |
| Workflow pending | StartPending, TransferPending | Persistent pending state; prevent duplicate start | Poll/reconcile, not blind repeat |
| Domain terminal | VoteClosed, StartRejected, NoVotes | Explain outcome and next valid action | New operation only |
| Internal/unavailable | InternalError, ServiceUnavailable | Generic error and safe exit/recovery path | Bounded, owner-defined |

Never show stack traces, DataStore keys, lease tokens, reserved-server identifiers, receipt IDs, raw backend payloads, or moderation/security internals.

## 8. HUD information architecture

### Shared match frame
- Top-level phase and remaining-time projection; source of truth must be MatchService.
- Team/participant status only at approved privacy granularity.
- Objective tracker with explicit locked / available / in-progress / completed / failed states.
- Contextual interaction prompt that communicates range/eligibility without claiming server acceptance.
- Connection/recovery indicator separate from gameplay status.
- Settings/accessibility entry always reachable without covering critical interaction.

### Survivor presentation
- Objective chain and team contribution language must follow approved objective/reward policy.
- Inventory/resources/shelter panels remain separate concepts; do not conflate match-scoped consumables with persistent currency or home inventory.
- Health/damage/rescue/escape surfaces depend on missing authoritative systems and owner-approved rules.
- Escape feedback must distinguish interaction started, server-confirmed escape, and terminal match result.

### Threat presentation
- Role briefing, current map context, ability availability, cooldown, cost, target feedback, and effect confirmation.
- Do not display an ability as usable solely from a local cooldown estimate.
- Warden and Disaster Controller are distinct map-role experiences; no invented ability names, values, controls, or lore are approved by this blueprint.

### Results and economy
- Separate match outcome, individual participant outcome, settlement status, XP/progression, currency, achievement, entitlement, and purchase receipt.
- Show `Pending` separately from `Granted`; never optimistically credit.
- No shop surface should imply products exist while MonetizationCatalog is empty.

## 9. Mobile, accessibility, input, and performance requirements

### Mobile and safe areas
- Design around device safe-area insets; no critical action or status is pinned under notches, rounded corners, or system overlays.
- Primary actions use thumb-reachable placement and generous hit targets; secondary actions move to contextual panels.
- Avoid hover-only information and precision-only controls.
- Portrait/landscape behavior must be specified per screen; do not assume all players rotate devices.
- Reflow rather than shrink dense roster, objective, and results content below readable size.

### Accessibility
- Every color-coded state also has text, shape, icon, or pattern meaning.
- Respect text scaling without clipping essential actions.
- Provide reduced motion and reduced flash options; avoid flashing as the sole warning.
- Caption gameplay-critical audio cues with concise visual indicators.
- Support keyboard, gamepad, and touch focus/selection models; define focus order and visible focus.
- Keep critical audio/visual cues distinct without relying on stereo position alone.
- Avoid time pressure conveyed only by color or sound.

### Performance and resilience
- Avoid full-screen rebuilds on every roster or objective event; update scoped view models.
- Bound list size, event frequency, UI object count, animation concurrency, and image/asset loading.
- Prefer event-driven updates plus explicit resync; do not poll high-frequency state without an approved budget.
- Provide low-end device mode: reduced particles/motion, simplified noncritical decoration, conservative transparency and shadows.
- Disconnect/reconnect and delayed replication must not leave a permanently interactive stale control.
- Performance budgets and device cohorts require owner approval and later measurement; this document invents no frame-time or memory thresholds.

## 10. Audio/visual information pairing

- Critical gameplay audio cues need an optional visual caption/icon and an identifiable source category.
- Visual danger cues should have a corresponding audio option where useful, with independent volume controls.
- Lobby and match state transitions should use consistent, non-startling motion and short sound motifs.
- Avoid overlapping redundant UI sounds on rapid event bursts; coalesce repeated noncritical notifications.
- Audio design, asset IDs, loudness, and final motion language remain separate authored design work and are not approved here.

## 11. Localization and content governance

- All user-facing strings must use stable localization keys, not concatenated English fragments.
- Keep reason codes machine-stable and map them to localized, player-safe copy.
- Support text expansion, pluralization, number formatting, and culturally neutral iconography.
- Do not embed player names or user-generated text into trusted system messages without escaping and moderation policy.
- Preserve original server reason code for telemetry while displaying localized friendly copy.
- Language coverage, fallback locale, and moderation wording require owner decisions; no locale set is assumed.

## 12. Telemetry and privacy requirements

Proposed event families:
- journey transition (stage, result class, client build/protocol version);
- request outcome (action, sanitized reason, latency bucket, retry classification);
- snapshot reconciliation (aggregate type, stale/duplicate/resync classification);
- transfer/admission state (coarse state, no reserved server secrets);
- HUD availability/performance (screen family, coarse device tier, sampled duration);
- accessibility setting adoption (setting category, no sensitive inference);
- settlement display state (pending/granted/failed category, no raw receipt or profile data).

Do not collect raw chat, private messages, precise location, arbitrary input text, raw remote payloads, raw receipt IDs, DataStore keys, lease tokens, or unnecessary per-player behavioral histories. Define retention, access, consent, aggregation, and deletion rules before telemetry is activated. Event names here are proposed and not implemented.

## 13. Owner decision and dependency map

This blueprint does not resolve any of the 32 existing owner decisions. Most directly affected:
- OWNER-001/006: lobby capacity, readiness, start and vote behavior.
- OWNER-007–012: admission, participant lifecycle, transfer, disconnect/rejoin.
- OWNER-013–019: map content, objective, escape, outcome and Threat rules.
- OWNER-020–023: profile, reward settlement, progression and role history.
- OWNER-024–026: product catalog, benefits, purchase and entitlement policy.
- OWNER-027–032: shutdown, recovery, privacy/retention, production configuration and release acceptance.

New design dependencies to track:
- Client protocol versioning and correlation fields must be approved before a new shared client/server package is authored.
- Snapshot completeness/revision semantics must be defined per aggregate before client reconciliation can be relied upon.
- Match HUD content depends on MatchPlace runtime composition and authoritative projections.
- Survivor/Threat controls depend on trusted interaction adapters and map-specific gameplay systems.
- Results/economy surfaces depend on RewardPolicy and durable settlement.
- Shop depends on actual platform product IDs, catalog entries, benefit policy and support workflow.
- Reconnect UI depends on a settled ParticipantState/DisconnectPolicy and durable recovery behavior.

## 14. Proposed implementation sequencing (design order only)

1. Freeze the source-observed lobby protocol inventory and explicitly version the future protocol.
2. Define shared primitive schemas and public reason taxonomy; do not silently alter current wire shape.
3. Define aggregate snapshot ownership, completeness, revision and resync semantics.
4. Specify lobby browser/room/vote client journey and its failure states.
5. Specify transfer/admission/reconnect client journey against durable server facts.
6. Specify match HUD projections after MatchPlace composition and gameplay owners are resolved.
7. Specify survivor and Threat role-specific surfaces after their systems/policies exist.
8. Specify terminal result, settlement and monetization surfaces after durable economy contracts are closed.
9. Complete mobile/accessibility/localization and performance budgets.
10. Only after owner authorization and V1 implementation readiness should any visual validation or playtesting be considered. Current directive remains no testing.

## 15. Deferred ideas backlog

- Screen-by-screen low-fidelity wireframe sheets for lobby browser, room, vote, loading, role reveal, shared HUD, Survivor HUD, Threat HUD, results and shop.
- Interaction-state storyboard for every request: idle → validating → pending → accepted/rejected → reconciled.
- Localization key registry and copy review ledger.
- UI sound cue dictionary with caption pairings and mix priority.
- Device safe-area matrix and input-mode capability table.
- UI object/event budget by screen and map phase.
- Snapshot resync protocol and reconnect bootstrap sequence diagram.
- Protocol compatibility policy for old client/new server and new client/old server.
- Client crash/rejoin and app-backgrounding recovery storyboard.
- Consent-aware creator/spectator capture overlay, deferred until product/privacy gates.
- Data-driven screen registry and remote-to-screen traceability generator.
- Per-map HUD overlays and map-specific environmental readability sheets.

## 16. Explicit non-actions and completion boundary

This wave adds design and traceability only. No game source, client source, Rojo mapping, remote schema, UI asset, Studio place, product catalog, or platform configuration was changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decisions, prices, rewards, abilities, timings, performance thresholds, retention periods, or locale commitments were invented.

V1 remains incomplete, operationally unverified, and not monetized. Human playtesting remains deferred until a fully functional, operational, monetized V1 exists and the owner separately authorizes it.
