# Lobby Lifecycle Retention and Shutdown Notification Design

Date: 2026-12-26
Status: Design-only review; owner decisions unresolved
Scope: LobbyService lifecycle, terminal-record retention, notification delivery, and shutdown semantics
Source repository: `enginejank-arch/Afterlife`
Source branch: `main`
Reviewed source blob: `7a26d1dbfe7de81c324168119a7e824b07d2c2d9`
Related contract: [[LobbyService - API Contract]]

---

## 1. Executive summary

The current LobbyService source closes an empty Open lobby, preserves an empty Transferring lobby until trusted transfer completion, stores Closed lobby records in the in-memory `_lobbies` table, and publishes notifications through `task.defer`. Destroy marks the service destroyed, clears invitations, and immediately destroys the owned BindableEvent.

Three lifecycle decisions must remain explicit rather than being inferred from current behavior:

1. Whether empty Open lobbies should close immediately, remain reusable, or follow a future grace period.
2. Whether Closed lobby snapshots should be retained only for the service lifetime, retained for a bounded interval, or persisted for audit/recovery.
3. Whether shutdown drains queued notifications, uses a bounded drain with an explicit undelivered count, or deliberately drops ephemeral notifications after a documented cutoff.

The present code's behavior is evidence of current implementation, not owner approval of long-term product policy.

## 2. Source-backed observations

### LOBBY-LIFECYCLE-001 — Empty Open lobby behavior

`LeaveLobby` and `PlayerRemoving` both close an empty Open lobby. The record remains in `_lobbies`; the service does not delete it at the moment of closure. The host becomes nil and the revision advances.

Design implication: "close" and "delete" are separate lifecycle operations. The contract should preserve that distinction.

### LOBBY-LIFECYCLE-002 — Empty Transferring lobby behavior

When the last member leaves after the state becomes Transferring, the lobby remains Transferring with no host. This is consistent with the frozen transfer roster and trusted backend completion boundary. LobbyService must not reopen or rewrite the durable backend roster merely because local membership reaches zero.

### LOBBY-RETENTION-001 — Closed records have process-lifetime retention

Closed lobbies remain in the in-memory `_lobbies` table. There is no TTL, compaction, durable archive, or explicit deletion API in the reviewed module. They disappear when the service/process is destroyed.

Risks:
- Long-lived servers can accumulate terminal lobby records.
- A process restart loses all in-memory lobby history.
- A retention policy must not be confused with transfer durability; durable transfer records belong to MatchBackend.

### LOBBY-NOTIFY-001 — Deferred event delivery can race destruction

`_publish` captures a safe snapshot and schedules a deferred callback. The callback checks `_destroyed`, then fires `LobbyChanged` and invokes the optional callback. `Destroy` sets `_destroyed = true` and destroys `LobbyChanged` immediately.

Consequences:
- Deferred callbacks that have not started are suppressed by the destroyed check.
- The current behavior does not provide a drain guarantee.
- A callback that has passed the destroyed check can race with event destruction.
- There is no queue depth, delivery count, dropped count, shutdown deadline, or operator-visible outcome.
- Notification delivery is not durable and must never be treated as the authoritative record of a lobby mutation.

### LOBBY-NOTIFY-002 — Notification channels have different failure surfaces

The BindableEvent and optional callback are delivered from the same deferred closure. An error firing the event can prevent the optional callback from being reached unless each channel is isolated. The optional callback is itself wrapped by `safeCall`, which schedules another deferred task and suppresses callback errors.

Design implication: event subscribers and callback consumers need explicit isolation and separate delivery accounting if delivery guarantees are ever required.

## 3. Decision register — owner approval required

| Decision | Current behavior | Design choices | Recommendation for review | Status |
|---|---|---|---|---|
| Last member leaves | Empty Open lobby closes; empty Transferring lobby remains Transferring | Immediate close; grace period; retain reusable empty Open lobby | Preserve immediate close for V1 unless product design explicitly wants lobby persistence. Never reopen a Transferring lobby based on local membership. | Unapproved |
| Closed record retention | In-memory until process shutdown | Process lifetime; bounded TTL; durable audit archive | Keep authoritative transfer durability separate. If history is needed, define a bounded, privacy-reviewed audit projection rather than retaining full Player references. | Unapproved |
| Shutdown notifications | Deferred delivery can be suppressed by Destroy | Best-effort drop; bounded drain; full drain | Prefer bounded drain only if consumers prove they require terminal notifications; expose attempted/delivered/dropped counts and never delay transfer durability. | Unapproved |
| Callback isolation | BindableEvent and callback share deferred closure | One failure can block later channel | Isolate channels and treat notification failure as non-authoritative. | Design recommendation |
| Retention clock | No cleanup clock/policy | Monotonic TTL; wall-clock TTL; external archival | Use a monotonic in-process age for ephemeral memory cleanup; use durable timestamps only in an explicitly separate archive. | Unapproved |

These are proposals, not approved requirements. Do not implement policy changes until the owner resolves the corresponding decision.

## 4. Required invariants

1. A Closed lobby is terminal; no membership or settings mutation can reopen it.
2. An empty Transferring lobby remains Transferring until trusted completion or durable reconciliation resolves the transfer.
3. Local lobby cleanup never marks a backend transfer Completed.
4. Terminal lobby retention never substitutes for MatchBackend transfer recovery.
5. Notification loss cannot roll back, duplicate, or falsely commit an authoritative lobby mutation.
6. A shutdown result must distinguish notifications attempted, delivered, dropped, and still pending.
7. A callback must not mutate a lobby snapshot or authoritative lobby state.
8. Shutdown must stop new work before destroying notification resources.
9. Any drain deadline must fit within the bootstrap's global shutdown budget; it must not independently consume the full platform shutdown window.
10. No player references, invitation tokens, StartTokens, or private transfer credentials belong in an audit projection.

## 5. Proposed notification lifecycle contract

Design the following states without assuming implementation:

- Accepting: mutation publications may enqueue immutable snapshots.
- Draining: no new authoritative mutations are accepted; already accepted notifications may be delivered until the agreed deadline.
- Stopped: no more delivery is attempted; remaining items are counted as dropped/undelivered.
- Destroyed: owned event resources are destroyed only after the selected drain policy reaches its terminal condition.

Every queued item should carry a monotonically increasing sequence number, change type, lobby ID, immutable safe snapshot, enqueue time, and delivery outcome. Do not store Player instances or secrets in the queue.

Track per-channel outcomes independently:
- BindableEvent attempted / fired.
- Optional callback attempted / completed / failed.
- Pending at shutdown start.
- Dropped at deadline.
- Maximum observed queue depth.

Do not expose these internal metrics to clients. They belong in structured server logs or operator diagnostics.

## 6. Proposed retention model

Keep three concepts separate:

### Live lobby state
Open, Locked, and Transferring records required for active coordination.

### Terminal in-memory projection
Closed snapshot metadata retained for a bounded, explicitly approved period. It must not retain Player objects or secret tokens. If no retention is approved, process-lifetime retention remains the documented current behavior rather than an invented TTL.

### Durable transfer record
MatchBackend-owned record used for transfer reconciliation and idempotency. It must survive the lobby service's memory lifecycle according to its own contract. Lobby retention cleanup must never delete or rewrite it.

A future archive, if approved, should contain only the minimum fields needed for support and product analytics, with explicit access controls and retention/deletion rules.

## 7. Cross-service shutdown ownership

The bootstrap owns the overall deadline and shutdown ordering. LobbyService owns its local queue and event resources. MatchCoordinator and MatchBackend own transfer reconciliation. WaitingRoomServer owns remote listeners and client notification adapters.

Proposed order:
1. Stop accepting new client requests.
2. Stop new lobby starts and coordinator work.
3. Freeze new notification enqueue operations.
4. Resolve or preserve durable transfer state independently of lobby notifications.
5. Apply the owner-approved notification drain policy.
6. Record delivery accounting and unresolved work.
7. Destroy adapter listeners and service-owned event resources in dependency-safe order.
8. Report shutdown as complete only with truthful per-service outcomes.

This is a design sequence, not an authorization to change bootstrap behavior.

## 8. Follow-up design work

- Reconcile LobbyService contract sections 7, 14, and 16 with the current source.
- Define whether a terminal snapshot is useful to any live consumer after closure.
- Inspect WaitingRoomServer subscriptions to determine whether consumers require every intermediate event or only current snapshots.
- Inspect bootstrap shutdown order and its global deadline before selecting any local drain timeout.
- Align notification semantics with MatchCoordinator post-yield ownership fencing (MATCH-005) and transfer monotonicity (TRANSFER-007).
- Define an operator-facing diagnostic schema without exposing player identifiers unnecessarily.
- Keep test plans documented only as future release-gate requirements; do not execute tests under the current directive.

## 9. Explicit non-actions

No game source was changed. No implementation, testing, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. The reviewed code is source-authored but not operationally verified. The three owner decisions remain unresolved.


## 10. Cross-service static review expansion

Additional source reviewed on game main:

- WaitingRoomServer blob: `1d7f082c91527968638430ca6315ddcc763b6c0d`
- WaitingRoomBootstrap blob: `4c62d1f01f605fed2f431e532476ab82460f7cc8`
- MatchCoordinator blob: `f920868092cd3fde3b323773463f258792b4d814`

### LOBBY-NOTIFY-003 — Adapter delivery is deferred and intentionally lossy at shutdown

WaitingRoomServer subscribes to LobbyChanged and defers another task before calling `_notifyMembers`. `_notifyMembers` exits when `_destroyed` is true. Destroy sets that flag and disconnects the subscription, but it does not wait for already deferred fan-out tasks. Thus a lobby mutation can commit while its client-facing notification is subsequently skipped during shutdown. This is acceptable only if snapshots/polling or reconnect refresh are authoritative and the delivery is explicitly best-effort.

### LOBBY-NOTIFY-004 — Recipient fan-out lacks per-recipient failure isolation

`_notifyMembers` loops over snapshot members and calls RemoteEvent:FireClient directly. A failure for one recipient can interrupt the loop and prevent later recipients from receiving the same notification. Design separate per-recipient attempt accounting and failure isolation. Do not allow client notification failure to affect the authoritative lobby mutation.

### SHUTDOWN-002 — Bootstrap cleanup suppresses per-service failure details

WaitingRoomBootstrap cleanup iterates owned services in reverse order and wraps each Destroy call in pcall, but discards the pcall result and error. It then clears ownership and destroys the runtime lock. The bootstrap therefore has no truthful service-by-service cleanup report and cannot distinguish successful release from unresolved cleanup.

### SHUTDOWN-003 — No shared shutdown deadline or explicit stop-new-work phase

The bootstrap calls cleanup directly from BindToClose. There is no shared deadline, no explicit aggregate cleanup budget, and no surfaced outcome for yielding profile/session release work. A local LobbyService notification drain must not consume the full platform shutdown window or race durable transfer/profile cleanup.

### TRANSFER-OWNERSHIP-001 — Coordinator destruction is local-state cleanup, not transfer resolution

MatchCoordinator:Destroy marks the coordinator destroyed and clears prepared snapshots and watcher tracking tables. It deliberately does not mark backend transfer records complete. This preserves backend authority, but means pending operations need durable discovery and recovery outside the destroyed in-memory coordinator. Do not interpret Destroy success as transfer recovery success.

### ADAPTER-LIFECYCLE-001 — Adapter shutdown owns its listeners, not shared services

WaitingRoomServer:Destroy disconnects its own event/player connections, clears rate buckets and remote references, and intentionally does not destroy LobbyService, MatchCoordinator, or MapVoteService. The bootstrap is the shared-service owner. Any shutdown design must preserve this separation and order adapter shutdown before shared-service destruction.

## 11. Updated decision and risk implications

The original three owner decisions remain unresolved. The expanded review adds two design decisions that should be resolved at the system level rather than independently inside LobbyService:

- Whether lobby notifications are best-effort hints with authoritative snapshot refresh, or whether any consumer requires bounded delivery before shutdown.
- What the bootstrap's global shutdown deadline and per-service outcome contract must be, including how unresolved profile leases and pending transfers are surfaced.

Recommended default architecture for owner review:
- Treat client notifications as lossy hints; authoritative state is obtained through safe snapshot APIs.
- Isolate every recipient/channel delivery attempt.
- Keep backend transfer records authoritative and recoverable independently of lobby service memory.
- Use one bootstrap-owned shutdown budget, with per-service cleanup results and unresolved-work reporting.
- Do not promise full drain unless the consumer contract proves it is required and the deadline can be honored.

These are architecture recommendations only; no policy or code change is authorized by this review.
