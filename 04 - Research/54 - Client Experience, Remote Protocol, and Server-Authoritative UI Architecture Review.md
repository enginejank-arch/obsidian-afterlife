# Client Experience, Remote Protocol, and Server-Authoritative UI Architecture Review

Date: 2026-12-26
Wave: 37
Status: GitHub-only static source/design review
Game source: enginejank-arch/Afterlife main
Reviewed:
- README blob e78af69e82a8ab760246ffa5a4b4bc7d7cc80345
- default.project.json blob a16712a860af11e6c1ce07522fde215b3c22935b
- match.project.json blob 7cd88310c7c29165c2269447cad3e75013c8bb50
- WaitingRoomServer blob reviewed from main
Related: [[Art Direction Bible]], [[Game Design Document]], [[Multiplayer Foundation Architecture]], [[Map Content and Trusted Interaction Design]]

## Executive summary

The game repository currently maps server source into ServerScriptService. The MatchPlace Rojo mapping also contains only ServerScriptService. There is no tracked client controller/UI layer or shared client/server type package in the current source layout. WaitingRoomServer dynamically creates LobbyRequest and LobbyNotification remotes under ReplicatedStorage and enforces server-side action schemas, profile readiness, rate limits, and sanitized response reasons.

This is a sound server-authority starting point, but it is not a player-facing product. V1 still needs client experience architecture, shared protocol contracts, lobby and match UI, presentation state, accessibility, feedback, and return flow.

## 1. Source-backed current boundary

- default.project.json maps src/server into ServerScriptService.
- match.project.json maps src/server/Services and MatchPlaceBootstrap into ServerScriptService.
- WaitingRoomServer creates AfterlifeRemotes/LobbyRequest (RemoteFunction) and LobbyNotification (RemoteEvent).
- LobbyRequest supports create/join/private join/leave/settings/ready/invite/map vote/public lobby/snapshot/start/cancel actions.
- The server checks exact allowed request keys, profile readiness, player identity, action rate limits, lobby membership/host rules, and sanitized client reason codes.
- Lobby notifications contain Type and Snapshot and are sent to lobby members.
- No client-side consumer, UI controller, shared remote schema module, match HUD, inventory UI, objective UI, results UI, or shop UI is present in the reviewed source layout.

## 2. Findings

### CLIENT-001 — No client project mapping or tracked UI/controller source

Evidence: Both Rojo mappings map server-side source only. README source inventory lists server services and bootstraps; there is no src/client or StarterGui/StarterPlayer controller layer.

Impact: Players have no authored in-game UI to browse lobbies, ready up, vote, see roles, track objectives, manage resources, understand match phases, view results, or navigate return flow. Server endpoints do not constitute a usable experience.

Design: Create a dedicated client source tree and mapping only after the UI architecture and shared protocol contracts are approved. Keep client controllers presentation-only and server state authoritative.

### CLIENT-002 — Remote protocol is defined inside the server adapter only

Evidence: WaitingRoomServer contains the allowed action schema and response reason list locally. No shared protocol version/type definitions or client-facing API contract exists in the code tree.

Impact: Client and server payload expectations can drift. The client cannot safely build typed request/response handling from a shared contract, and future remote changes lack explicit compatibility policy.

Design: Publish a versioned shared protocol package with request discriminants, allowed fields, response envelope, sanitized reason codes, snapshot schema versions, and compatibility rules. Server validation remains authoritative; sharing types does not make client payloads trusted.

### CLIENT-003 — Client snapshot ordering and request correlation are not specified

Evidence: LobbyNotification sends Type + Snapshot; there is no tracked client reducer/controller to enforce monotonic revision ordering. LobbyRequest response envelopes contain Success/Snapshot/Reason but no documented request correlation or idempotent request key.

Impact: A future client could render stale notifications after newer responses, show an outdated lobby state, or fail to associate overlapping requests with their pending UI state.

Design: Include SnapshotRevision and RequestId/OperationId in protocol envelopes. Client reducers discard older revisions, reconcile responses with notifications, and never predict host/role/transfer authority. Server validates idempotency keys for non-repeatable commands.

### CLIENT-004 — Match gameplay has no client/server intent protocol

Evidence: No match HUD, objective interaction adapter, inventory/resource remotes, participant-state projection, or match snapshot replication contract is present in the current client source layout.

Impact: MatchService and ObjectiveService source modules cannot yet provide a coherent player experience. Adding remotes independently risks leaking internal state or making clients authoritative.

Design: Define domain-specific intent endpoints and sanitized snapshots for match phase, participant status, objective state, inventory, resource nodes, crafting, shelter, and map-specific Threat state. Each intent is validated by its owning server service and phase policy.

### CLIENT-005 — Full player journey is not represented as a client state flow

Required user journey:
1. Join experience and see profile readiness.
2. Browse public lobbies or create/join a private/public lobby.
3. Review roster, settings, invitations, and readiness.
4. Vote for a map and see final selection.
5. Receive transfer/loading state and recover gracefully from pending admission.
6. Receive role reveal and match briefing.
7. Play with phase/objective/resource/inventory feedback.
8. Receive terminal outcome, reward/settlement status, and progression.
9. Return to lobby and continue group play.

Design: Model explicit client screens/states and transitions. Loading, transfer pending, profile unavailable, match admission pending, reconnecting, settlement pending, and return pending must be visible and recoverable, not hidden behind indefinite spinners.

## 3. Proposed client architecture

### Client controllers

- BootstrapController: waits for protocol/remotes and initializes presentation.
- ProfileController: displays server profile readiness and safe profile projection.
- LobbyController: public browser, lobby creation/join, settings, roster, invites, ready state.
- MapVoteController: vote choices, timer, result, no-vote state.
- MatchController: match phase, role reveal, match lifecycle, return state.
- ObjectiveController: objective graph and progress snapshots.
- ParticipantController: downed/escaped/eliminated/disconnected/rejoining presentation.
- InventoryController: inventory/resources/crafting presentation and intent requests.
- ShelterController: shelter construction/repair state and prompts.
- ThreatController: map-specific threat UI and cooldown/ability feedback.
- ResultsController: outcome, reward pending/granted state, progression projection.
- MonetizationController: catalog, purchase prompts, entitlement presentation.
- AccessibilityController: input mode, readable UI scale, reduced effects, captions, color-safe indicators.

These are proposed module boundaries, not existing source files.

## 4. Remote protocol rules

1. Every request has ProtocolVersion, RequestId, Action, and a strict payload.
2. Server derives UserId, role, lobby, match, phase, and entitlement from server-owned state.
3. Client cannot submit authoritative amounts, roles, outcomes, objective completion, inventory contents, or match phase.
4. Non-repeatable actions include an idempotency key and expected revision where appropriate.
5. Responses include RequestId, Success, sanitized Reason, and authoritative Snapshot/Revision when relevant.
6. Notifications include ProtocolVersion, EventId, SnapshotRevision, and a sanitized projection.
7. Client discards notifications older than its latest accepted revision.
8. Rate limits and validation remain server-side.
9. No sensitive profile keys, lease tokens, raw receipt IDs, reserved-server secrets, or internal recovery data are replicated.
10. Platform-integrated chat is used; do not build custom player-to-player text chat. Use fixed callouts/pings for gameplay coordination.

## 5. UX state and feedback standards

- Every async action has pending, success, retryable error, and terminal error states.
- TransferPending is distinct from StartPending and Completed.
- ProfileLoading blocks economic/lobby actions with a clear explanation.
- Match admission pending does not show the player as active.
- Results may show rewards as pending only when durable settlement status exists.
- Disconnect/rejoin status is derived from ParticipantStateService, not inferred from local network state.
- Objective and resource feedback is confirmed by server snapshots.
- UI never assumes a purchase or entitlement succeeded until the server/platform confirms it.

## 6. Visual and accessibility architecture

Use the approved premium cinematic stylized survival-horror visual identity. Preserve readability over atmosphere:
- Strong text contrast against dark environments.
- Consistent typography hierarchy and spacing.
- Distinct status shapes/icons in addition to color.
- Adjustable UI scale and safe-area layout.
- Reduced camera shake/flash and motion intensity.
- Captions for critical non-chat audio cues.
- Clear controller, touch, and keyboard navigation.
- Large touch targets and hold/cancel affordances for mobile.
- Threat/survivor information asymmetry is intentional, but neither side should rely on unreadable or inaccessible UI.

## 7. Cross-service presentation data

| UI surface | Authoritative owner | Client receives |
|---|---|---|
| Lobby browser/room | LobbyService | public/member-safe lobby snapshots |
| Map vote | MapVoteService | vote options, timer, outcome |
| Profile summary | PlayerDataService | safe profile projection |
| Match phase | MatchService | phase/revision/deadline projection |
| Role reveal | RoleService | own role and approved public roster data |
| Objectives | ObjectiveService | objective snapshots/revisions |
| Participant status | ParticipantStateService (proposed) | safe participant projection |
| Inventory/resources | Inventory/Resource services (proposed) | owner-specific inventory and public node state |
| Shelter | ShelterService (proposed) | nearby/authorized shelter state |
| Monetization | Monetization/Entitlement services | validated catalog and owned entitlements |

## 8. Deferred owner decisions

- HUD information asymmetry for Survivor and Threat.
- Whether map vote timer and lobby roster remain visible during transfer.
- Exact role reveal timing and briefing content.
- Objective marker/compass assistance and accessibility options.
- Touch/controller/keyboard interaction layouts.
- Results/settlement presentation while rewards are pending.
- Spectator and rejoin presentation.
- Shop placement and catalog merchandising.
- Audio caption scope and reduced-effect defaults.

No screen layout, paid SKU, or competitive information rule is approved by this document.

## 9. Explicit non-actions

No client code, UI, remotes, or project mappings were added to the game repository. No tests, Studio, runtime execution, publishing, deployment, or playtesting occurred. This is architecture/design only.
