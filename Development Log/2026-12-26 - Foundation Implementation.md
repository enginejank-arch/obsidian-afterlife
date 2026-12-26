# AFTERLIFE Development Log — 2026-12-26

## Scope

Initial source implementation for the Roblox multiplayer foundation. Work was performed against the GitHub implementation repository only.

- Game repository: https://github.com/enginejank-arch/Afterlife
- Vault branch: `research/phase-1-foundation`

## Source changes committed

| File | Commit | Purpose |
|---|---|---|
| `src/server/Services/LobbyPolicy.lua` | `c3b6bcc` | Central player/capacity/privacy/state rules and structural validation |
| `src/server/Services/LobbyService.lua` | `05da013` | Authoritative lobby lifecycle and membership operations |
| `src/server/Services/LobbyService.lua` hardening | `51ce5c0` | PlayerRemoving cleanup when Player is detached; idempotent completion lookup |
| `default.project.json` | `92648c8` | Initial Rojo server project mapping |
| `README.md` | `990de7b` | Repository status, ownership boundaries, and unresolved gates |

## Implemented behavior

- Lobby creation, public join, private invite join, leave, and PlayerRemoving cleanup.
- Host succession by earliest JoinOrder, then UserId.
- Settings and readiness mutation with revision increments.
- Private invitation expiration.
- Server-side start authorization and roster lock.
- Secret start token remains absent from public snapshots.
- Revision-protected start cancellation.
- Authenticated Locked → Transferring transition.
- Transfer completion requires explicit backend confirmation and is idempotent within the service lifetime.
- Empty Open lobbies close; empty Transferring lobbies remain Transferring with no host.

## Important implementation boundaries

This is an initial in-memory lobby service, not a complete multiplayer backend. It does not provide durable transfer reconciliation across server restarts, reserve servers, teleport players, construct match servers, assign roles, persist player progression, or award rewards. Those responsibilities remain outside LobbyService.

The service constructor accepts a readiness policy dependency. Start authorization is blocked unless `ReadinessPolicy = "AllReady"` is explicitly supplied. This prevents the unresolved readiness policy from being silently assumed; it is not recorded as final design approval.

The current transfer-completion idempotency record is process-local. Durable idempotency must be implemented in MatchBackend before multi-server production use.

## Workflow directive

No testing workflow was run or added. The code is committed but has not been verified in Roblox Studio. Do not label it production-ready. Human playtesting is deferred until the complete V1 is functional, operational, and monetized.

## Next implementation sequence

1. Centralized MultiplayerConfig with validated numeric limits and explicit readiness setting.
2. Durable MatchBackend contract implementation and persistent transfer reconciliation.
3. MatchCoordinator with per-(LobbyId, StartToken) guards claimed before yielding operations.
4. WaitingRoomServer remote adapter, fixed client-safe error allowlist, rate limiting, and sanitized notifications.
5. Bootstrap with one shared instance per service, dependency ordering, duplicate-init protection, and controlled shutdown.
6. RoleService fair threat rotation.
7. MatchService lifecycle and map-specific gameplay service boundaries.

## Follow-up review notes

- Review whether `PlayerRemoving` can invalidate a Locked attempt safely under all coordinator timing paths; backend must never launch from a stale token.
- The in-memory `_completedTransfers` table needs a retention strategy only after durable backend reconciliation is in place.
- Ensure all Roblox service references and module paths are aligned with the actual Rojo project tree when the remaining bootstrap modules are created.
- Revisit the snapshot schema before exposing it through remotes; keep all secret transfer fields excluded.


## Follow-up implementation commits

| File | Commit | Change |
|---|---|---|
| `LobbyService.lua` | `6c4ff53` | Fixed delivery through the intentionally unparented private BindableEvent; deferred notifications now stop after destruction |
| `MultiplayerConfig.lua` | `0ac2d60` | Added centralized player limits, provisional readiness/invitation settings, and a hard invalid PlaceId startup gate |
| `README.md` | `709dbbd` | Documented centralized configuration and the current production gate |

## Additional source-backed findings

Official Roblox Creator Docs are maintained in the GitHub repository Roblox/creator-docs. The current reserved-server guide recommends ReservedServerId with TeleportOptions and TeleportAsync for new work; legacy ReserveServerAsync/access-code flows are backward compatibility. The MatchBackend API contract must be updated before its implementation.

The official player data/purchasing guide emphasizes atomic, idempotent receipt grants, per-key write ordering, session locking, and durable persistence. One central ProcessReceipt owner must record PurchaseId with the grant before acknowledging the purchase. These are V1 operational requirements, not post-launch polish.

See Research/Phase 1 Architecture Gap Analysis.md for the source links and implementation consequences.
