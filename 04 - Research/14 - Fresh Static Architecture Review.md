# AFTERLIFE — Fresh Static Architecture Review

Review date: 2026-12-26
Implementation source: `enginejank-arch/Afterlife`, branch `main`.
Design vault: `enginejank-arch/obsidian-afterlife`, branch `research/phase-1-foundation`.
Evidence boundary: GitHub repository files and official platform-owned GitHub documentation only.
Work mode: Static reading and design documentation. No testing, implementation, runtime execution, Studio use, publishing, or deployment.

## Executive state

The source repository is no longer an empty scaffold. It contains a meaningful multiplayer foundation: lobby policy/service, map vote, transfer backend/coordinator, waiting-room remotes, profile persistence/session ownership, role history/selection, match/objective/map/reward services, monetization receipt handling, and place bootstraps.

It is not a complete V1. The most important current gap remains the MatchPlace integration: its bootstrap starts transfer admission, profile sessions, and receipt handling, but does not construct or start the match gameplay dependency graph. Map templates/objective definitions are absent. RewardPolicy and DisconnectPolicy have design contracts but no approved concrete policy modules. The monetization catalog remains empty.

The latest review also identified several lifecycle and persistence edge cases that should be corrected before wiring more gameplay.

## Review scope and exact source baseline

Reviewed source files:
- `src/match/MatchPlaceBootstrap.server.lua`
- `src/server/Services/MatchService.lua`
- `src/server/Services/MatchRuntimeService.lua`
- `src/server/Services/PlayerDataService.lua`
- `src/server/Services/PlayerProfileSessionService.lua`
- `src/server/Services/ObjectiveService.lua`
- `src/server/Services/MonetizationService.lua`
- `src/server/Services/MatchBackend.lua`
- `src/server/Services/MapLoader.lua`
- `src/server/Services/RewardService.lua`
- `src/server/Services/RoleService.lua`
- `src/server/Services/RoleHistoryStore.lua`

This is static source inspection only. No claim of runtime correctness is made.

## Fresh findings requiring source follow-up

### STATIC-001 — Profile lease time is captured before UpdateAsync

File: `src/server/Services/PlayerDataService.lua`
Function: `_updateOwnedSession`

The function captures `now` before entering the `UpdateAsync` operation, then compares `SessionLock.ExpiresAt` against that captured timestamp inside the transform callback. The transform can be invoked after yielding or retried by DataStore; a lease that expires after the timestamp capture can therefore still pass the expiry comparison if no other server has replaced the lock.

Design correction required:
- Evaluate the current clock inside each transform invocation, not from a timestamp captured before UpdateAsync.
- Keep JobId ownership validation inside the transform.
- Define and document what happens if the lease expires during a write.
- Preserve post-write local Player/session mapping verification.
- Ensure a failed/ambiguous persistence result is never reported as a successful mutation.

This is a source-review finding, not a verified exploit or observed runtime failure.

### STATIC-002 — Threat disconnect failure is marked handled before policy succeeds

File: `src/server/Services/MatchService.lua`
Function: `HandlePlayerRemoving`

The method sets `DisconnectedUserIds[userId] = true` before invoking the injected Threat disconnect policy. If the policy throws or returns an invalid outcome, the method returns `ThreatDisconnectPolicyFailed`, but a later call exits early because the user is already marked disconnected. There is no in-service retry path for that policy decision.

Design correction required:
- Separate `DisconnectObserved`, `PolicyPending`, and `PolicyCommitted` states.
- Only mark policy handling complete after a valid deterministic outcome is durably/authoritatively accepted.
- Add bounded retry/terminal escalation behavior and observable reason codes.
- Ensure repeated PlayerRemoving notifications cannot duplicate outcome or reward settlement.

### STATIC-003 — Match runtime startup worker can outlive Destroy

File: `src/server/Services/MatchRuntimeService.lua`
Functions: `_tryStart`, `Destroy`

`_tryStart` launches an asynchronous task that may yield while initializing or starting MatchService. `Destroy` disconnects event connections and marks the service destroyed, but the already-running worker does not re-check destruction before/after each yielding service call. A delayed retry callback is guarded when it re-enters `_tryStart`, but an in-flight worker can still proceed after teardown begins.

Design correction required:
- Introduce a lifecycle generation/cancellation token.
- Recheck the token and destroyed state after every yielding dependency call.
- Define ownership/rollback if initialization completed but start is cancelled.
- Prevent a late worker from publishing MatchStarted after teardown.

### STATIC-004 — Match cleanup suppresses retries after best-effort failures

File: `src/server/Services/MatchService.lua`
Function: `_cleanupMatch`

The method sets `_cleaned = true` before invoking cleanup operations. Objective clear, role assignment clear, role-history finalization, and map destruction are wrapped in `pcall`, and their return values are ignored. If durable role-history finalization fails, the method still considers cleanup complete and has no retry/diagnostic path.

Design correction required:
- Track each cleanup stage independently.
- Distinguish idempotent local cleanup from durable finalization.
- Retry or persist pending durable cleanup.
- Do not mark full cleanup complete until required durable stages are acknowledged.
- Log bounded, structured cleanup failure data without secrets.

### STATIC-005 — Receipt processing is safe-by-deferral but operational recovery is under-described

File: `src/server/Services/MonetizationService.lua`

The current receipt handler validates identifiers, waits for a loaded profile, grants through PlayerDataService, and returns `NotProcessedYet` for unknown products, missing players, profile delays, or grant failures. This is fail-closed and avoids acknowledging an ungranted receipt.

Open design requirements:
- Define an operator-visible way to diagnose unknown product IDs and prolonged receipt deferrals.
- Ensure catalog changes are versioned and IDs are verified against the published experience before activation.
- Document that a missing product mapping intentionally defers rather than grants a fallback.
- Keep ProcessReceipt as the single server receipt owner in each running place.
- Confirm every purchasable product has a durable idempotent grant and explicit recovery procedure before enabling it.

### STATIC-006 — Objective state is not an interaction adapter

File: `src/server/Services/ObjectiveService.lua`

UpdateProgress validates player membership, role, objective state, amount shape, interaction ID uniqueness, and ledger bounds. It does not prove physical interaction validity, distance, line of sight, tool ownership, resource consumption, hold duration, cancellation, or server-generated identity. The existing ObjectiveInteractionAdapter design contract correctly identifies this boundary.

Additional requirement:
- Keep `UpdateProgress`, `CompleteObjective`, and `FailObjective` server-internal. Do not expose these methods directly through client remotes.
- Completion/failure calls need explicit authorized server caller ownership and phase constraints.
- An objective definition must have map-authored validation metadata and explicit terminal/outcome semantics.

## Existing architecture status

### Present in source, not equivalent to production-ready
- Lobby and waiting-room service foundation.
- Durable transfer preparation and reserved-server transfer reconciliation.
- Arrival admission against the durable backend record.
- Player profile session locking and receipt ledger.
- Fair role selection/history service.
- Match phase, map loader, objective graph, reward orchestration, and runtime coordinator modules.

### Not integrated or not authored
- MatchPlace gameplay dependency construction and lifecycle.
- RewardPolicy implementation and approved formula.
- DisconnectPolicy implementation and approved behavior.
- Map templates for Forgotten Valley and Hollow Forest.
- ObjectiveDefinitions for both maps.
- Trusted objective world-interaction adapters.
- Warden and Disaster Controller gameplay.
- Survivor character/movement/health/capture/rescue systems.
- Inventory, resources, crafting, temporary shelters, and construction.
- Persistent homes and their permissions/data model.
- Return-to-lobby/party continuity flow.
- UI, mobile/controller input, accessibility, sound, and art integration.
- Operational dashboards, incident response, and moderation tools.
- Actual PlaceIds, monetization product/pass IDs, and populated catalog.

## Roblox platform research — new material

### Discovery requirements
Official Roblox Creator Docs currently state:
- Recommended for You uses retrieval then personalized ranking.
- Social sharing and external sources can help a game enter retrieval consideration, but ranking signals are measured from users organically acquired through Recommended for You.
- Play-through and first-play bounce are top-priority signals; play days and playtime are also key.
- Intentional co-play, qualified sessions, spend days, and Robux spent are additional signals.
- Exact weights/formulas are not published.
- A custom thumbnail is required for Home recommendation impressions.
- Accurate, unique metadata and original creative are expected; misleading metadata, giveaway-led metadata, and non-unique content can limit exposure.

AFTERLIFE implications:
- Prioritize a comprehensible first match and role explanation before scaling external traffic.
- Design friend invites and private-group continuity as product features, not only marketing.
- Track acquisition source separately; do not mix TikTok/social users into organic Home recommendation cohorts.
- Prepare original, accurate thumbnail/icon assets that reflect real gameplay.
- Monitor D1/D7/D30 retention, session time, payer conversion, ARPPU, acquisition source, and share-link visits after V1 exists.

### Text chat roadmap
Official Roblox Creator Docs now define chat broadly: any player-to-player back-and-forth communication within 60 seconds must use TextChatService. This includes team chat, radio/phone messaging, direct messages, and custom chat surfaces. Editable public text that is not chat must be filtered and rate-limited to at least one minute per player.

The platform-integrated chat documentation states that platform-integrated chat will be required for all games starting May 2027. With it enabled:
- Roblox renders messages through native chat windows.
- Message text is unavailable to game code.
- Custom chat UIs must use native TextChannelWindow.
- Chat-triggered commands use TextChatCommand.
- Preset phrases/chat wheels are moving to Quick Words by May 2027.

AFTERLIFE implication: do not build gameplay systems that parse chat text, and do not implement team radio or private text messaging outside TextChatService. Use fixed nonverbal pings, objective markers, contextual prompts, and server-authored game state for asymmetric communication. Design new UI with platform-integrated chat compatibility.

### Monetization and subscriptions
Official Roblox Developer Products documentation requires receipt validation and acknowledgment only after the purchased grant is delivered. The current source's `NotProcessedYet` behavior is aligned with a fail-closed approach.

Roblox subscriptions are recurring monthly benefits, may be priced in Robux or local currency, require clear benefit descriptions, must deliver the same benefits across platforms, and cannot add extra post-purchase tasks to unlock promised benefits. Subscription tiers are not mutually exclusive in the documented model.

AFTERLIFE implication: subscriptions are optional and should not be added to V1 merely to claim monetization. If used, benefits should be cosmetic/social/convenience-only and clearly distinct. Avoid pay-to-win and never gate essential survival tools or role power behind payment.

Official sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/discovery.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/analytics/index.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/guidelines.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/chat/platform-integrated-chat.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/developer-products.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/subscriptions.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/server-side-detection.md

## TikTok research — official GitHub repositories only

Reviewed:
- https://github.com/tiktok/tiktok-opensdk-ios
- https://github.com/tiktok/tiktok-opensdk-android
- https://github.com/tiktok/tiktok-business-ios-sdk
- https://github.com/tiktok/tiktok-business-android-sdk

Findings:
- OpenSDK iOS and Android provide native app login/share capabilities for apps built for those operating systems.
- TikTok App Events SDK repositories describe mobile app event reporting for Android/iOS and campaign measurement/optimization.
- These SDKs are not Roblox Luau libraries and do not belong in Roblox game source.
- TikTok SDK use is governed by TikTok's developer/business terms; App Events SDK documentation explicitly warns against sending sensitive data.
- This GitHub-only review did not establish an official TikTok-owned GitHub specification for Content Posting API automation. Do not use third-party uploader/bot repos as authority or build an automation workflow from unofficial code.
- Manual, human-reviewed TikTok publishing remains the V1-safe approach. Use creator-approved footage, truthful feature claims, privacy-safe editing, and distinct share links.
- Track Roblox share-link visits and Roblox first-match/return outcomes separately from TikTok views, watch time, and engagement.

## V1 decision queue — no implementation until resolved

1. Approve AI threat fallback in V1 or explicitly defer it.
2. Promote Blackout to V1 or defer it.
3. Lock match duration and phase schedule for both maps.
4. Define downed/captured/rescue/elimination/spectator rules.
5. Define Threat disconnect grace and final outcome.
6. Define personal-home allocation, persistence, permissions, and visit rules.
7. Define resource stack/capacity/recipe/economy values.
8. Define cosmetic catalog, pass/product categories, and any subscription proposal.
9. Define role/reward progression, caps, invalid-match handling, and disconnect eligibility.
10. Reconcile MatchService phases with the canonical match architecture.

## Work constraints

- No testing of any kind.
- No implementation of new gameplay systems or runtime integration in this review.
- Only source/design review and authored documentation updates.
- Human playtesting remains deferred until complete V1 is fully functional, operational, and monetized.
- Every future source change must have its design/API contract and future ideas recorded in the vault.


### STATIC-007 — Transfer launch claim can remain permanently ambiguous after process restart

Files: `src/server/Services/MatchBackend.lua`, `src/server/Services/MatchCoordinator.lua`

The backend writes `LaunchRequested` before calling TeleportAsync. Its reconciliation path treats that state as Pending rather than safely retryable. This is correct for avoiding duplicate full-roster launches when the prior process may already have called TeleportAsync, but a process crash after writing LaunchRequested and before calling TeleportAsync leaves no evidence that distinguishes "not yet called" from "call outcome unknown." The in-memory coordinator watcher is bounded and is lost on process restart.

Design correction required:
- Add an explicit durable launch-claim lease with owner JobId, claim generation, claimed-at, and expiry.
- Separate "claim acquired", "teleport call entered", "teleport call returned", and "arrival observed" evidence.
- Define conservative recovery for expired claims without duplicating already-arrived players.
- Keep per-player arrival/failure records authoritative.
- Add an operator-visible stuck-transfer state and reconciliation procedure.
- Never blindly relaunch the entire roster after partial arrival.

### STATIC-008 — Reward retry exhaustion leaves the match unresolved

File: `src/server/Services/MatchService.lua`
Functions: `ResolveMatch`, `_scheduleRewardRetry`

When reward delivery fails, ResolveMatch stores `_pendingOutcome`, stops the phase timer, and schedules bounded retries. Once `RewardRecovery.MaxAttempts` is reached, the scheduler emits `RewardRecoveryExhausted` and returns without committing a terminal match phase or providing a durable operator recovery state. The match can remain stuck with a pending outcome and no active timer.

Design correction required:
- Persist an immutable pending settlement record keyed by MatchId.
- Separate gameplay outcome finalization from reward delivery status.
- Transition the match into an explicit settlement-pending/closed-to-gameplay state after the outcome is fixed.
- Continue durable reward reconciliation outside the active match lifecycle.
- Expose bounded diagnostics and an operator recovery path.
- Do not duplicate reward grants; retain PlayerDataService transaction idempotency.

