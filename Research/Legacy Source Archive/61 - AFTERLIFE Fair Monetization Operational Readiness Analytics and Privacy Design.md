# 61 - AFTERLIFE Fair Monetization Operational Readiness Analytics and Privacy Design

**Date:** 2026-12-26  
**Mode:** Static monetization source review, policy design and current Roblox platform research.  
**Execution boundary:** No source implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Current monetization source truth

Inspected `src/server/Services/MonetizationService.lua`, `MonetizationCatalog.lua`, `PlayerDataService.lua` and MatchPlaceBootstrap.

- MonetizationService has a single ProcessReceipt callback and rejects startup if another callback is already assigned.
- Unknown developer product IDs remain NotProcessedYet.
- A purchase waits for the profile session and only acknowledges after PlayerDataService reports the grant succeeded.
- The current MonetizationCatalog intentionally contains no developer products or gamepasses.
- Current PlayerDataService receipt tombstones store ProductId and GrantedAt only; they do not include CatalogVersion, GrantDefinitionVersion or canonical payload fingerprint.
- Current MonetizationService uses UserOwnsGamePassAsync for pass checks. Roblox's current pass documentation says this can return true during a free trial; permanent ownership should use GetPassOwnershipAsync and its Owned field.

No active paid product IDs or price points were found in the catalog; none are invented here.

## 2. Fair V1 monetization policy

V1 recommendation: monetize identity and expression, never competitive advantage.

Potential catalog categories, subject to approval:
- Survivor outfit and accessory cosmetics.
- Warden and DisasterController presentation variants that preserve silhouette/hitbox readability.
- Emotes, lobby poses and non-disruptive victory/escape presentation.
- Profile banners, frames, titles and collection display.
- Non-functional shelter decoration and hub customization.

Explicit exclusions:
- Paid damage, speed, cooldown, threat resource, extra life or revive advantage.
- Paid inventory capacity, resource yield, crafting speed, stronger shelter or exclusive required survival tools.
- Paid objective shortcuts, map-specific advantage, role selection guarantee or matchmaking priority.
- Paid random reward boxes in V1.
- Any cosmetic that obscures hitboxes, role identity or threat telegraphs.

The free baseline must contain the complete core match loop, both required map experiences, essential roles, required survival tools and meaningful progression.

No ProductId, Robux price, revenue share, bundle size, launch date or catalog quantity is approved. Creator Hub product IDs and pricing must be supplied from the actual experience after the product policy is approved.

## 3. Receipt and entitlement integrity

### Developer products

- Keep one logical receipt authority. Current source uses ProcessReceipt; Roblox now also documents BindReceiptHandler as an alternative. Do not mix competing receipt handlers for the same product.
- PurchaseId is the stable receipt identity.
- Persist PurchaseId + ProductId + ProductKey + CatalogVersion + GrantDefinitionVersion + payload fingerprint with the benefit.
- Same PurchaseId/same fingerprint returns AlreadyApplied; same PurchaseId/different fingerprint returns Conflict and support recovery.
- ProductId mapping is immutable once sales begin. Retired IDs continue to map to their original grant definition for replayed receipts.
- Return PurchaseGranted/Processed only after durable grant confirmation. Unknown or uncertain outcomes remain unresolved.
- Never use PromptProductPurchaseFinished as proof of purchase.

### Passes

- Distinguish permanent ownership from free-trial access.
- Use GetPassOwnershipAsync Owned for permanent ownership; UserOwnsGamePassAsync can include active free trial access.
- Do not persist trial access as permanent ownership.
- No pass or free-trial catalog is currently approved.

## 4. Operational analytics event dictionary

Event envelope:
- EventName, EventSchemaVersion, ServerTimestamp.
- MatchId/MapId/MapVersion where relevant.
- Phase/PhaseRevision and domain revision where relevant.
- Coarse reason/status code and safe correlation ID.
- Device/input class only when necessary and approved.
- No raw profile, chat, voice, exact player position, PurchaseId, LeaseToken, ReservedServerId or unbounded client text.

Candidate server-authoritative events:
- SessionJoined, LobbyCreated, PartyJoined, ReadyStateChanged.
- MatchStartRequested, MatchPrepared, TransferLaunchInitiated, PlayerAdmitted, ProfileReady.
- RoleAssigned, MatchReady, MatchStarted, PhaseChanged.
- ObjectiveUnlocked, ObjectiveProgressCommitted, ObjectiveCompleted, ObjectiveFailed.
- ResourceCollected, CraftCommitted, ShelterPlacementCommitted, ShelterDamaged, ShelterRepaired.
- ThreatAbilityRequested, ThreatAbilityRejected, ThreatAbilityTelegraphed, ThreatAbilityResolved.
- PlayerDowned, PlayerRevived, PlayerEscaped, PlayerDisconnected.
- MatchOutcomeResolved, ResultFinalized.
- RewardQueuedDurably, RewardApplied, RewardPending.
- ReturnPrepared, ReturnPlayerArrived, ReturnPlayerFailed, ReturnCompleted.
- ReceiptReceived, ReceiptGrantApplied, ReceiptPending, ReceiptConflict.
- ClientPerformanceSummary only through approved privacy-safe aggregation.

Client-only interaction telemetry may describe UI visibility/intent but cannot be used as proof of gameplay completion, purchase, grant or authoritative objective progress.

## 5. Analytics questions and platform metrics

Roblox Creator Analytics currently recommends focusing on:
- D1 retention and average session time first.
- D7 and D30 retention for longer-term return behavior.
- Payer conversion and ARPPU for monetization.
- Acquisition source and recommendation play-through.
- Update-level changes in retention, engagement, monetization and acquisition.

AFTERLIFE-specific funnel questions:
1. Do new players complete lobby → match admission → role reveal?
2. Do survivors understand and contribute to the first required objective?
3. Do players use voice-independent team signals?
4. Are resource → craft → shelter transactions understood and completed?
5. Do players reach a terminal match result without excessive disconnect/abort?
6. Do disconnected players recover their result/reward?
7. Do parties return together or fragment after partial transfer?
8. Do players return across D1/D7/D30 cohorts?
9. Are cosmetic views, prompts, purchases and equips understandable without pressure?

Public competitor CCU/visits/likes are not D1/D7/D30 retention or LTV. Do not infer competitor revenue or conversion from public activity proxies.

Sources:
- https://create.roblox.com/docs/production/analytics
- https://create.roblox.com/docs/production/analytics/retention
- https://create.roblox.com/docs/production/analytics/economy-events
- https://create.roblox.com/docs/discovery

## 6. Privacy, access and retention

Data minimization:
- Collect only what is required for gameplay integrity, operations, progression, support and platform analytics.
- Avoid chat/voice content, precise location histories, sensitive profile details, payment credentials and raw purchase/lease secrets in analytics.
- Use stable reason codes and opaque correlation identifiers.
- Restrict purchase support, profile diagnostics and transfer recovery to authorized operator roles.
- Never expose internal transaction IDs or hidden role data in public match summaries.

Retention matrix must be approved per data class:
- Gameplay analytics aggregates.
- Raw diagnostic events.
- Match result summaries.
- Match/transfer records.
- Receipt ledger and grant fingerprints.
- Reward outbox and profile tombstones.
- Support/refund cases.
- Security incident records.

Do not invent retention periods. Any deletion/compaction policy must preserve receipt dispute obligations, outbox replay horizon, unresolved transfer recovery and profile idempotency guarantees.

## 7. Operations and release controls

Required operational controls:
- One bounded shutdown coordinator for profile queues, receipts, reward outbox, match results and transfers.
- Readiness matrix with explicit blocker state per dependency.
- Feature kill switches for matchmaking admission, map rotation, individual map, objective content, threat ability, crafting, shelter placement, reward issuance, cosmetic catalog and new purchase prompts.
- Receipt processing remains able to reconcile previously purchased items even when new purchase prompts are disabled.
- Versioned server-side config with rollback reference and owner.
- Incident taxonomy: persistence integrity, receipt/grant, transfer, roster admission, gameplay authority, exploit/security, content blocker, performance, accessibility, privacy.
- Support runbook for lost reward, unresolved receipt, partial transfer, profile lock, stuck lobby and match abort.
- Safe operator tools must show sanitized state, never full profiles or secret routing tokens.
- Every kill switch has a defined safe fallback and recovery owner; do not disable core persistence while allowing paid purchase acknowledgement.

## 8. Future ideas

- Participant-facing reward timeline: Earned → Saving → Applied.
- Support dashboard linking MatchId → ResultId → GrantId → profile revision → return state.
- Economy source/sink dashboard and inflation alarms.
- Cosmetic catalog preview with ownership-aware bundles.
- New-player onboarding funnel with map/role-specific drop-off.
- Per-map and per-role fairness dashboards for threat telegraph response and objective contribution.
- Update change log tied to cohort analysis.
- Creator-safe match highlight export with hidden-role privacy.
- Incident severity and kill-switch playbook with recovery checklist.
- Retention cohort dashboard segmented by solo/party, role and device without unnecessary personal data.

## 9. Remaining release gates

1. Finish lease fencing and per-user ordered persistence.
2. Finish durable reward outbox, payload fingerprints and replay-horizon retention.
3. Finish MatchRecordRepository single-writer migration design.
4. Finish MatchPlace result/return/recovery and bounded shutdown.
5. Approve RewardPolicy, DisconnectPolicy and roster-loss behavior.
6. Finalize client UX/accessibility.
7. Approve privacy classes, retention periods and operator access.
8. Create actual Creator Hub products and verify ProductIds, grant versions, prices and refund/support policy.
9. Populate MonetizationCatalog only from approved Creator Hub data.
10. Define V1 release gates and operations ownership.

## 10. Status truth

This document and the EconomyService contract addendum are design/research only. No product IDs or prices were invented. No Lua source changed. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. AFTERLIFE remains incomplete, non-operational and not monetized.
