# Ruined Season — Client Protocol, Rendering, Streaming and Observability Research

**Document ID:** RS-UI-RESEARCH-004  
**Research date:** 2026-12-27  
**Status:** Official platform research and static GitHub branch audit; no Roblox Studio execution or live-session verification claimed.

## Executive findings

This pass cross-checked Roblox networking, replication, streaming, security and production observability documentation against the actual Afterlife source branches. It found useful implementation progress and concrete reliability gaps.

1. Main and the production lobby-client draft are different source states. Main's default.project.json maps server source only; draft PR #13 adds a production src/client tree and Rojo mapping on a stacked feature branch.
2. The lobby client branch has a useful revision-fenced snapshot store and 11 authored self-tests, but those tests are registered, not executed.
3. LobbyRemoteGateway invokes the existing RemoteFunction synchronously. Roblox documents that RemoteFunction calls yield until the recipient responds. UI must isolate this from render/input work and represent timeout/unknown response without issuing a new semantic operation.
4. The production LobbyScreen rebuilds its content subtree on each render. This conflicts with stable-hierarchy guidance; patch stateful controls and rows instead of recreating the screen for every status/snapshot emission.
5. Public lobby list and map catalog snapshots need their own server-authored revision/version semantics; lobby identity revision cannot order independent collection refreshes.
6. Instance replication order is not guaranteed, and Workspace streaming can remove instances from a client's DataModel. Stable IDs and stream-aware reacquisition are mandatory for map/objective/interaction UI.
7. Anything replicated to clients can be extracted. Hidden Threat logic, unreleased assets, private transfer data and confidential map definitions must remain server-only or appropriately protected.
8. Studio tests must include network simulation. Roblox says typical latency is often 100–300 ms and Studio defaults to no latency; documentation recommends 50–150 ms in each direction.
9. Roblox Observability provides real-session client logs and device/performance/place-version context. This is separate from TestService and Studio multi-client tests.

## 1. Source branch audit — distinguish main from draft implementation

Repositories:
- Game source: enginejank-arch/Afterlife
- Vault: enginejank-arch/obsidian-afterlife

### Main branch
Fetched default.project.json on main: it maps src/server to ServerScriptService and does not map a production client tree.

### Production lobby-client draft
Open draft PR #13: https://github.com/enginejank-arch/Afterlife/pull/13  
Title: feat(lobby): implement production client composition and shop bridge.

Its head branch is codex/rs-production-lobby-client-runtime, based on codex/rs-production-lobby-client-architecture (PR #12). Comparing those stacked branches reports 70 commits ahead and 0 behind. Comparing the runtime branch directly with main reports a diverged history (211 ahead, 6 behind); do not merge it as a standalone unstacked branch.

PR #13 adds:
- src/client/AfterlifeClient.client.lua composition root.
- Lobby remote gateway, snapshot store, controller, navigation controller and screen router.
- LobbyScreen and shop bridge.
- Client Rojo mapping in default.project.json.
- Server GetMyLobby, safe map catalog and readiness-gated map vote/start support.
- test.project.json plus 11 snapshot-store tests, map readiness tests and shop bridge tests.

The PR description explicitly says tests are authored/registered but not executed; no Luau analyzer, Studio runtime, device/input, shop panel, multi-client or 24-member crowd verification is claimed. Queue actions/status and party-aware cross-server queue dispatch remain outside that tranche.

**Codex instruction:** inspect the exact intended PR stack and current Studio DataModel before source changes. Do not use main to claim the client is absent from every branch, and do not use the draft PR to claim client code is merged or Studio-verified.

## 2. Static source review — positive patterns and gaps

Reviewed branch codex/rs-production-lobby-client-runtime:
- src/client/Lobby/LobbySnapshotStore.lua
- src/client/Lobby/LobbyRemoteGateway.lua
- src/client/Lobby/LobbyController.lua
- src/client/Lobby/Screens/LobbyScreen.lua
- tests/LobbySnapshotStoreTest.server.lua
- test.project.json
- default.project.json

### Positive patterns to preserve
- Snapshot payloads are copied into an allowlisted safe schema.
- Lobby identity and monotonically increasing revision are validated.
- Older/equal revisions cannot overwrite the current lobby snapshot.
- Notifications cannot establish a new active lobby identity.
- A newer notification received during reconnect restore can supersede an older restore response.
- Duplicate member UserIds and malformed member fields are rejected.
- Lobby state is restored using authenticated GetMyLobby, not local assumptions.
- Map readiness is server-reported and server revalidates match start.
- Shop bridge invokes the existing ShopController's local BindableEvent instead of creating a duplicate shop panel.

### Gaps / follow-up requirements

**A. Yielding request path**

LobbyRemoteGateway:Request() calls RemoteFunction:InvokeServer() inside pcall. Roblox documents that the caller yields until the server responds. The controller currently invokes actions through asynchronous UI helpers in several places, but the gateway has no explicit request deadline, cancellation contract or stable request-correlation identity.

Required:
- Never call a yielding remote from a render callback or input callback that must remain responsive.
- Use a request task/async controller and bounded pending-state UI.
- Add stable RequestId and payload fingerprint to a future versioned async request/response protocol.
- A local timeout means OutcomeUnknown, not proof the server did not process the request.
- Retry/status query must reuse the same RequestId and semantic payload; changed payload with same ID is a conflict.
- Preserve compatibility with existing LobbyRequest RemoteFunction until a separately reviewed migration is approved. Do not silently rename or replace existing remotes.

**B. Full content subtree rebuild**

LobbyScreen.lua defines clearContent() and calls it from render(). Controller/store status and snapshot emissions can therefore recreate the entire content subtree, including controls and focusable rows.

Required:
- Keep persistent screen shell, navigation, buttons, text inputs and scroll containers mounted.
- Patch text, visibility, enabled state and row data only when relevant view-model fields change.
- Use stable row IDs and update/reuse row instances; virtualize large lists.
- Avoid losing gamepad focus, scroll position, text-entry state or active tweens on routine server updates.
- Route changes may replace a screen body; ordinary state revisions must not rebuild the whole screen.

**C. Collection snapshot versioning**

Current store has a per-lobby Revision, but public lobby lists are accepted by SetPublicLobbies() after schema validation and sorting only. The list has no global collection revision/issued-at ordering guard. Map catalog is also stored as a list without an explicit catalog version.

Required:
- Add server-authored CollectionRevision and CatalogVersion (or equivalent monotonically ordered tokens).
- Reject stale collection responses, including a slower earlier request that arrives after a later refresh.
- Include request correlation and server timestamp for diagnostics; timestamps alone are not the ordering authority.
- Keep independent revision domains for current lobby, public lobby collection, map catalog, map vote and any future queue status.

**D. Subscription lifecycle and UI coalescing**

Snapshot store listeners are deferred and controller emits derived view models. Keep subscriptions idempotent and explicitly disconnected on teardown. Coalesce redundant view-model emissions where safe, but never coalesce away a transaction/status transition or revision boundary.

**E. Test coverage is narrower than end-to-end coverage**

The 11 LobbySnapshotStore cases cover important local validation/revision/identity races. They do not prove the server/client wire contract, RemoteFunction timeout behavior, live replication order, device focus, full lobby rendering, multi-client invite delivery, queue behavior or real Studio execution.

Required: add transport contract tests, delayed/reordered response tests, full lobby action tests, UI lifecycle/focus tests and two-client Studio scenarios. Record execution evidence separately from authored test files.

## 3. Roblox remote semantics and request lifecycle

Official documentation distinguishes:
- RemoteEvent: asynchronous one-way message, does not yield for a response.
- RemoteFunction: two-way request/response, caller yields until recipient responds.
- UnreliableRemoteEvent: reduced latency/bandwidth for continuous or noncritical data; sacrifices ordering/reliability.

Ruined Season rules:
- Keep durable intent, transaction, purchase, trade, inventory, objective and result actions on reliable request paths.
- Use unreliable remotes only for explicitly lossy cosmetic/presentation streams, never authoritative actions.
- A RemoteEvent does not create a transaction protocol by itself; pair it with RequestId, response correlation, server OperationId, revision and recovery semantics.
- A RemoteFunction may be retained for simple bounded legacy reads/actions, but long-running work should not hold the UI coroutine or create an unbounded waiting state.
- Do not use InvokeClient as an authority query; client response is untrusted and can be unavailable.
- All remote payloads remain untrusted and require server validation of type, bounds, values, permission, phase, target and rate.

## 4. Replication order, streaming and stable world identity

Roblox states that instance and property replication order is not guaranteed. WaitForChild() is important for client code that depends on replicated descendants. With StreamingEnabled, Workspace parts can stream in and out; streamed-out instances are parented to nil and may return later.

Ruined Season requirements:
- Client bootstrap waits for required replicated folders/remotes/modules with bounded diagnostics; it must not assume arbitrary child replication order.
- Do not store a Workspace Instance reference as the durable identity of an objective, hazard, shelter, map landmark or interactable.
- Every authored gameplay object exposes a stable server-owned ID in its map manifest/registry.
- Client UI resolves a stable ID to a currently streamed presentation instance; if it streams out, preserve semantic UI state but remove/disable the local world marker until the instance streams back.
- Reacquire streamed instances and rebind listeners safely; do not treat stream-out as destruction or gameplay completion.
- Server-side interaction validation resolves the stable ID to the canonical server instance and verifies current map/phase/permission/range/LOS.
- Map HUD and objective boards must not assume all map parts exist at join.
- Use model streaming controls only for deliberate cases; test actual join/stream-in/stream-out paths on each of the five maps.

## 5. Replication confidentiality and place access

Roblox states that content replicated to clients can be extracted, including replicated scripts and ModuleScripts even if hidden or never executed. Restricted subplaces can also be joined directly unless platform-level secure teleport access is configured.

Required:
- Server-only ability logic, hidden survivor positions, unreleased map scripts, secret objective dependencies, private trade data and profile/lease tokens never enter ReplicatedStorage, StarterPlayer, StarterGui or another client replication container.
- Do not rely on Disabled, hidden UI, naming, local access checks or a client-side feature flag to protect confidential content.
- Only replicate sanitized view models and the minimum assets needed by that client.
- Keep dev/test places in private separate universes when they contain confidential unreleased assets or logic.
- For restricted subplaces, evaluate Creator Hub Secure within universe only access; server-side kick checks alone do not prevent content from replicating after a client joins.
- Streaming reduces the amount of Workspace content sent at once but is not a confidentiality boundary for all replicated content.

## 6. Network simulation and production observability

### Studio network simulation
Roblox's client-server runtime guide notes typical player latency often falls around 100–300 ms and Studio defaults to no simulated latency. It recommends testing with 50–150 ms in both inbound and outbound directions.

Add to the Studio matrix:
- 0 ms baseline for deterministic local diagnosis.
- 50 ms inbound + 50 ms outbound.
- 100 ms inbound + 100 ms outbound.
- 150 ms inbound + 150 ms outbound.
- Jitter/packet loss where Studio/network tooling supports it.
- Reorder/delay injected at the application test-double layer for response and snapshot races.

Verify invitation delivery, ready-state updates, map vote finalization, lobby transfer, shop refresh, purchase pending, trade countdown, cancellation, reconnect, result/reward delivery and return status.

### Production Observability
Roblox Creator Hub Observability provides real player session records, place version, device/platform, FPS, memory, session duration, client warning/error logs and related server logs. It can filter by custom events/funnels and correlate issues to a particular release/device. New session data may be delayed by up to five minutes.

Ruined Season should define privacy-safe custom event names and diagnostic correlation fields:
- PlaceVersion, BuildId, ProtocolVersion, ScreenId, Domain, DomainRevision, RequestId, OperationId/TransferId where safe, Status/ReasonCode, DeviceClass, PreferredInput.
- Never emit profile contents, full inventory, private invite target, hidden Threat location, secrets, tokens or raw personal data.
- Sample high-volume presentation telemetry; always record critical transaction/recovery outcomes.
- Add client and server logs with stable reason codes; do not log raw untrusted payloads.
- Track UI errors, stale snapshot rejection, remote latency, pending age, disconnect phase, DataStore recovery duration, trade completion/abort, receipt recovery and client FPS/memory.
- Treat Observability as production diagnosis, not a substitute for automated tests or explicit player support.

## 7. New AI-assisted failure modes

| Failure mode | Typical symptom | Required mitigation |
|---|---|---|
| Main/feature branch confusion | Codex overwrites or ignores newer stacked implementation | Identify exact PR base/head and Studio source before edits |
| Yielding remote on UI thread | Frozen button/modal or stuck busy state | Async request owner, bounded pending UI, stable request identity |
| Timeout treated as rejection | Duplicate lobby/trade/purchase action on retry | OutcomeUnknown and same-ID reconciliation |
| Full UI subtree rebuild | Focus loss, scroll jumps, dropped text entry and excess instance churn | Persistent hierarchy and keyed incremental updates |
| Stale collection response | Old lobby list/map catalog overwrites a newer refresh | Independent collection revisions and request correlation |
| Streaming treated as deletion | Missing objective marker or nil references after traversal | Stable IDs, stream-aware resolution and rebind |
| Replicated content treated as secret | Hidden logic/assets extracted by clients | Server-only storage and minimal sanitized replication |
| Test evidence overclaim | Registered tests presented as executed or production-ready | Evidence labels for authored, executed, Studio, device and live |
| Studio zero-latency bias | Race conditions appear only in real sessions | 50–150 ms per direction and application-level delay/reorder tests |
| Logs expose private state | Debugging leaks inventory or hidden gameplay facts | Safe reason codes and privacy-reviewed telemetry |

## 8. Additional Codex gates

Add these after R1–R16:

**R17 — Remote request lifecycle**
- No yielding network request blocks render/input callbacks.
- Pending operations retain stable RequestId and payload fingerprint.
- Timeout/transport loss is OutcomeUnknown, not rejection or rollback.
- Existing LobbyRequest compatibility is preserved until approved protocol migration.

**R18 — Incremental UI rendering**
- Routine snapshots/status updates do not destroy/recreate the full screen subtree.
- Stable row identity, scroll position, focus and text entry survive updates.
- UI tree churn and memory are profiled on low-end mobile.

**R19 — Collection revision and streaming**
- Public lobby list, map catalog, vote, queue and each domain have independent server-authored revision/version.
- Stale collection responses are rejected.
- All five map objective/hazard/interaction displays survive stream-out/in through stable IDs and safe reacquisition.

**R20 — Replication confidentiality**
- Client replication audit finds no server-only logic, hidden player state, private transaction data or secrets.
- Restricted place access is reviewed in Creator Hub; streaming is not treated as security.

**R21 — Latency and production observability**
- Studio tests include 50–150 ms inbound/outbound network simulation.
- Production diagnostics correlate build/protocol/screen/domain/reason code without private payload leakage.
- TestService, Studio multi-client, physical-device and live Observability evidence are recorded as separate categories.

## 9. Official Roblox Creator Hub sources

Checked 2026-12-27:
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Client-server runtime and network simulation](https://create.roblox.com/docs/projects/client-server)
- [Properties and attributes / replication order](https://create.roblox.com/docs/scripting/attributes)
- [Instance reference / WaitForChild](https://create.roblox.com/docs/reference/engine/classes/Instance)
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [Access control and confidentiality](https://create.roblox.com/docs/scripting/security/access-control)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Security and cheat mitigation tactics](https://create.roblox.com/docs/scripting/security/security-tactics)
- [Production Observability](https://create.roblox.com/docs/production/analytics/observability)
- [Performance optimization](https://create.roblox.com/docs/performance-optimization)

## 10. Status

- [x] Official remote, replication, streaming, security and Observability documentation reviewed.
- [x] Main vs draft client branch distinction verified with GitHub compare.
- [x] PR #13 stack and implementation/test boundaries recorded.
- [x] Snapshot store positive patterns and UI/transport gaps statically reviewed.
- [x] R17–R21 added as Codex acceptance gates.
- [ ] PR #13 stack merged/reconciled into the intended release branch.
- [ ] Remote lifecycle migration approved and implemented.
- [ ] Incremental UI rendering implemented and profiled.
- [ ] Collection revision/version fields implemented.
- [ ] All five maps pass streaming and confidentiality audits.
- [ ] Network-simulated Studio tests executed.
- [ ] Production Observability events and dashboards validated.
- [ ] Owner production acceptance.

No source files were changed in the game repository. This is a vault research and handoff update; it does not claim Studio execution, runtime correctness or release approval.


## Camera, animation, audio and localization follow-on — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

The R17–R21 protocol/rendering/streaming gates are extended by R22–R27 for camera lifecycle, animation replication/authority, modern audio graph and accessibility parity, staged asset loading, asynchronous localization and cross-modal cue traces. Production presentation must follow the same event/revision and privacy rules as the UI state.
