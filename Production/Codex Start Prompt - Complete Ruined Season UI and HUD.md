# Codex Start Prompt — Complete Ruined Season UI and HUD

Implement the complete player-facing UI/HUD for Ruined Season using the canonical specification:

**Read first:** Design/Client/Ruined Season Complete UI and HUD Production Specification.md

Also read and reconcile:
- Design/Client/Ruined Season UI Design System and Screen Concepts.md
- Design/Client/Ruined Season HUD Design System and Screen Concepts.md
- Design/Client/Ruined Season HUD Screen Concepts Expansion.md
- Design/Client/Ruined Season Client Experience Authority and Screen-State Map.md
- Architecture/Ruined Season Client Experience Architecture and Accessibility Handoff.md
- Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document.md
- Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design.md
- Relevant API contracts, five map specifications/manifests, match client protocol, inventory, economy, party, queue, map vote, results, reward and return contracts.
- OD-070/OD-071 copy lifecycle, trade/gift, paid-item policy and death-loss decisions.

## Absolute rules

1. Do not assume connected Studio place, MCP instance, source branch, Rojo mapping, UI tree, remotes or service availability. Discover and record them.
2. Retain exact Studio MCP instance identifier (studio_id). If multiple instances exist, inspect each and select the correct project/place. Never send edits to an unverified instance.
3. Read canonical vault docs and actual game source before edits. Vault is design authority; game repo is implementation reality. Reconcile conflicts.
4. Server owns gameplay/economy truth. Client is presentation and bounded intent only.
5. Never invent product IDs, asset IDs, map availability, player states, objective values, interaction ranges, cooldowns, timings, prices, recipes, grant outcomes or policy permissions.
6. Do not create duplicate remotes or parallel service authorities. Reuse approved contracts or propose versioned migration with caller audit.
7. Never optimistically show success for purchases, trades, gifts, equip, objective actions, escape, rewards or teleports.
8. No through-wall tracking or hidden information. No mandatory voice chat.
9. Keep CommerceEnabled=false and trade/gift fail-closed until product type/receipt/grant, copy inventory, PolicyService eligibility, durable transfer and recovery contracts are implemented and independently verified.
10. No publishing, live price changes, live commerce activation, data migration or destructive edits without explicit authorization.
11. Report Designed, Implemented, Studio-Verified and Accepted separately. Do not claim completion from mocks/source alone.
12. Do not stop after producing a plan. Once reconnaissance passes, implement unblocked work in dependency order, commit coherent increments, test and capture evidence. Document exact blockers and continue only on independent safe work.

## Phase 0 — mandatory reconnaissance

- Inspect enginejank-arch/Afterlife repository, current branch, working tree, recent commits, project mappings and source structure.
- Inspect connected Studio DataModel: place identity, StarterGui, PlayerGui templates, StarterPlayerScripts, ReplicatedStorage, remotes, existing ScreenGuis and relevant modules.
- Confirm Rojo sync and source of truth; do not edit Studio-only objects that sync will overwrite without recording source path.
- Inspect current client/server contracts and exact available snapshot fields and request/response envelopes.
- Produce screen crosswalk: screen ID → existing source path → required contract → missing dependency → implementation owner → test.
- Record blockers. Do not fabricate missing APIs.
- Protect unrelated user changes.

## Phase 1 — foundation

Implement one AppShell, ScreenRouter, snapshot/event store, validated intent gateway, input router, safe-area handling, token registry, modal/toast layer and shared component library. Verify no duplicate bootstrap, ScreenGui, listener, input binding or contract drift. Test desktop, touch and gamepad.

## Phase 2 — lobby and social

Implement Junction home, exactly five map cards/details, party panel, invites, ready/queue, map vote, match transfer/loading, role reveal and briefing. No invented availability or match-start promise.

## Phase 3 — in-match HUD

Implement shared frame, survivor HUD, Threat controller HUDs for Warden/Bellman/Breaker, environmental controller HUDs for Tempest/Wildfire, objective tracker, interaction prompt, team status, pings, inventory, crafting, shelter placement, downed/rescue, extraction/individual escape and spectator.

Tempest/Wildfire are environmental Threats, not humanoid avatars or character skins. Preserve canonical map hazard/evacuation readability.

## Phase 4 — shop and Exchange

Implement shop, item detail, previews, repeatable copy inventory, loadout, receipt/grant feedback, passive trade invite, pending invites, trade session, five-second mutual-confirm countdown, gifts and transfer history/recovery.

Trade rules:
- Recipient is not forced to open Exchange.
- Passive invite toast is dismissible; Later/dismiss leaves invite pending and discoverable in Exchange → Pending until expiry/revocation.
- Both players explicitly confirm the exact same offer revision.
- Any edit invalidates both confirmations and resets countdown.
- Countdown starts at five seconds only after both confirmations.
- Either side may cancel; disconnect, eligibility loss, stale offer, reservation conflict or invalidation cancels before commit.
- Countdown zero triggers final server revalidation and durable commit; it is not success.
- Completed only after durable transfer and both inventories reconcile.
- PolicyService paid-item-trading eligibility is checked server-side for both players. Never trust client eligibility.
- Duplicate copies supported; no blanket AlreadyOwned block.
- No optimistic inventory mutation.

Death-loss rules:
- Match start reserves equipped copy.
- Confirmed survival/escape returns reservation.
- Authoritative death consumes reserved copy.
- Disconnect is not death.
- Only affected reserved copy is consumed; other stack copies remain.
- Tempest/Wildfire loss follows confirmed controller-death contract, not character-skin assumptions.

## Phase 5 — results, profile, settings and safety

Implement immutable result UI, reward Earned/Saving/Applied/PendingRecovery, verified return/requeue, profile, emote wheel, settings/accessibility, input help, onboarding and Roblox-supported safety/report affordances.

## Phase 6 — verification

- Run static/analyzer/test commands available in repo.
- Run Studio Play Solo and Start Server with at least two clients.
- Test invite while recipient menu is closed, delayed acceptance, mutual countdown, offer edit reset, cancellation, disconnect, policy loss, duplicate click, stale revision and transfer recovery.
- Test purchase receipt replay/idempotency and repeat copies only in safe test configuration; do not enable production commerce.
- Test reservation, escape return, death consume, disconnect recovery and duplicate stack integrity.
- Test orientation, PreferredInput changes, safe areas, gamepad focus, touch targets, large text, captions, reduced motion/effects and audio-muted cues.
- Capture per-screen evidence at desktop, phone portrait/landscape and gamepad focus.
- Inspect client/server output; fix every introduced error and investigate warnings.
- Independent verifier reviews diffs, server authority, exploit surface, cleanup, contracts and evidence.
- Update vault with exact commits, file paths, tests run/not run, screenshots, known gaps and acceptance status.

## Workstream discipline

Parallelize only isolated screen groups after shared interfaces and file ownership are fixed. Shared bootstrap, tokens, routing, snapshot store, intent gateway and remotes have one integrator. Each workstream delivers source, tests, screenshots and concise handoff. Integrate and verify before proceeding.

Begin Phase 0 now. Continue through every unblocked phase. Never report an unexecuted test as passing or an unconnected Studio action as complete.


## Mandatory research companion and newly discovered constraints

Before implementation, read [[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]] and apply its R1–R10 gates. This is not optional background reading.

Specific requirements:
- Verify current Creator Hub API names and client/server execution side. Prefer InputContext/InputAction/InputBinding and PreferredInput for cross-platform actions. Do not use ContextActionService as a new default without documenting why.
- Implement gamepad focus entry/traversal/restore; safe areas and dynamic topbar insets; responsive portrait/landscape; text constraints; ReducedMotionEnabled and PreferredTextSize.
- Keep UI trees stable and update changed view-model fields only. No full-screen reconstruction per frame or snapshot; lazy-load long lists/previews; profile on baseline mobile.
- Treat every client payload as hostile and preserve exact RequestId/OperationId/revision/EventId protocol semantics.
- One ProcessReceipt owner. Never grant on PromptProductPurchaseFinished. Use durable PurchaseId idempotency with profile lease/fencing and recovery.
- Check IsPaidItemTradingAllowed server-side for each trade participant and immediately before commit; policy failure denies trade/gift.
- Trade countdown must use server deadline. At zero the server revalidates both reservations and commits via durable TransferId coordinator. UI completion requires both inventory snapshots to reconcile.
- Do not implement the trade UI as two independent profile writes. Uncertain result stays escrowed/pending and is recovered.
- Death-loss is an authoritative reservation transition; disconnect is not death. Never hide a copy before confirmed consumption.
- Capture tests for input switching, focus recovery, receipt replay/concurrency, same-offer confirmations, countdown cancellation, partial transfer recovery, death/disconnect and mobile performance.

The main game repo's default and MatchPlace Rojo mappings currently expose server source only; confirm current branch and Studio DataModel before creating the client/shared mapping. The empty MonetizationCatalog remains intentionally empty until real Creator Hub IDs and grants are approved.


## Additional mandatory research: Studio automation and persistence

Read [[Research/2026-12-27 Ruined Season Studio Automation Persistence and Adversarial QA Research]] before creating or changing source.

R11–R16 are binding:
- R11: TestService suites and StudioTestService two-client/disconnect tests with build evidence.
- R12: Device simulator + VirtualInput coverage, with separate physical-device QA.
- R13: unknown DataStore outcome reconciliation by stable mutation ID; ordered per-profile retries.
- R14: prove MemoryStore expiry cannot lose or duplicate durable inventory/trade value.
- R15: adversarial interaction tests for forged remotes/targets, out-of-range prompts, repeated touch events, network-owned physics and spam.
- R16: audit Actor/Parallel Luau use; never split profile, receipt, trade or match-state authority across Actors.

Do not call a failed DataStore response a rollback. Backend writes can have unknown outcomes. Keep the operation pending, read/reconcile authoritative state by operation ID and only then decide whether a retry or compensation is safe. Per-profile mutation order must be preserved.

Use StudioTestService for deterministic multi-client flows and disconnect injection. TestService is Studio playtest-only, not a live production monitor. Device simulation is not physical-device evidence.


## Additional mandatory research: client protocol, rendering and production observability

Read [[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]] before editing client source.

R17–R21 are binding:
- R17: yielding network requests never block render/input; stable RequestId/fingerprint; timeout is OutcomeUnknown; preserve existing LobbyRequest until approved migration.
- R18: persistent UI hierarchy; incremental updates; preserve focus, scroll and text entry; profile churn on low-end mobile.
- R19: independent collection revisions/catalog versions; reject stale responses; stable IDs and stream-aware map UI across all five maps.
- R20: audit client replication for hidden state, private transaction data, secrets and server-only code; review restricted-place access.
- R21: network simulation at 50–150 ms in each direction; privacy-safe production Observability; keep authored, executed, Studio, physical-device and live evidence distinct.

Static source audit found the draft lobby UI calls clearContent() on every render, and its gateway uses yielding InvokeServer(). Treat these as review findings and required follow-ups, not as permission to replace the legacy server protocol without approval. PR #13 is a stacked draft; inspect its exact base/head and current Studio DataModel before implementation.


## Additional mandatory research: presentation systems and localization

Read [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]] before implementing the presentation stack.

R22–R27 are binding:
- R22: one CameraController; CurrentCamera/respawn recovery; valid subject and restored mode; reduced-motion/shake and spectator privacy.
- R23: server-created Animator replication; cached tracks; markers are presentation-only; ability hit/effect windows remain server-owned.
- R24: modular Audio API or approved legacy exception; deterministic mix/duck/voice lifecycle; caption/visual parity; mono/mute/low-effects and Threat-information privacy tests.
- R25: staged essential asset preloading; on-demand optional assets; explicit per-asset failures and fallbacks; never gate readiness on RequestQueueSize.
- R26: async translator with fallback; localization keys and formatting arguments; Largest PreferredTextSize, long-string and supported RTL tests.
- R27: end-to-end semantic cue trace across HUD, caption, audio, animation and accessibility fallback, including duplicate/stale/cancel/reconnect cases.

The vault-side AFTERLIFEAudioController prototype is not production-ready. Its single-Sound one-shot model is not polyphonic; critical duck delayed restores can race; cleanup leaves SoundGroups and pending tweens/tasks; MasterVolume does not cover the Critical group; and exact distance input can leak hidden Threat information. Do not copy this prototype directly into runtime source.


## Additional mandatory research: authoritative event delivery and cross-modal projection

Read [[Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]] and [[../API Contracts/Match Event and Presentation Delivery - API Contract]] before building client or presentation systems.

R28–R34 are binding:
- R28: keep RequestId, OperationId, EffectId, EventId, CueId, AssetId, DomainRevision, PhaseRevision and MapVersion distinct and typed.
- R29: only the owning server domain emits immutable EventId/fingerprint after commit; required cross-domain consumers use retryable idempotent outbox delivery.
- R30: bind state-bearing projections to MatchId, MapVersion, PhaseRevision and aggregate DomainRevision; reject stale/mismatched state.
- R31: server selects recipients and sanitizes each projection before sending; never broadcast hidden roles/positions or private trade/inventory/profile state.
- R32: one per-match server dispatcher; one non-yielding client RemoteEvent intake callback; one FIFO reducer; no reliance on property/Instance replication order.
- R33: reconnect restores persistent snapshots and unresolved operation statuses, not expired audiovisual cues; deduplicate EventId and enforce expiry.
- R34: trace every critical EventId/CueId through HUD, caption, audio, animation, VFX and accessibility variants with test evidence.

Do not create a generic client-writable event bus. Clients submit intents; server domain services publish facts. Preserve existing LobbyRequest/LobbyNotification compatibility until a separately approved migration. No production MatchNotification subscriber exists in the reviewed main branch.


## Additional mandatory research: MatchPlace lifecycle and branch integration

Read [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]] before integrating UI/HUD with MatchPlace services.

R35–R42 are binding:
- R35: distinguish RosterCompleted, PlayerAdmitted, ProfileLoaded, map/controller readiness and Active; generation-fence pre-start departures and every async initializer; persist the approved abort/return outcome rather than Kick-only recovery.
- R36: keep social lobby 1–24 and match roster 2–12 separate, and make all five MapIds consistent across the complete lobby-to-match path.
- R37: production maps require approved non-TBD manifest/version bundles, ServerStorage templates and solo traversal/device/streaming evidence. Workspace greyboxes remain prototypes.
- R38: PhaseRevision is explicit; phase signals cannot carry reward/shutdown recovery; timers are server-authoritative.
- R39: SurvivorStateService owns participant state; ExtractionReady is separate from per-player escape; downed/revive/disconnect/reconnect and victory policy are server contracts.
- R40: role-history selection must have a defined assignment-versus-Active commit point and idempotent pre-start abort reconciliation.
- R41: persist Result + RewardPlan + GrantDeliveryLedger + ReturnLedger before asynchronous grants; per-player returns remain independent.
- R42: one ShutdownCoordinator owns bounded shutdown and disconnect policy idempotency is committed only after a valid decision.

Do not merge or cherry-pick PR #14, PR #17/#18/#19, PR #21/#33/#34/#35, PR #26/#27/#28, PR #40/#46 and PR #52 as independent feature files. First choose a current integration base, reconcile parent stacks and conflicting source signatures, then test one joined branch.


## Mandatory persistence and cross-place transfer guardrails

Before wiring any UI action to profile, reward, purchase, teleport, result or return behavior, read:
- [[Research/2026-12-27 Ruined Season Profile Lease Fencing Transfer Attempt Correlation and Cross-Repository Drift Audit]]
- [[API Contracts/PlayerDataService - API Contract]]
- [[API Contracts/PlayerProfileSessionService - API Contract]]
- [[API Contracts/MatchBackend - API Contract]]
- [[API Contracts/MatchRecordRepository - API Contract]]
- [[API Contracts/MatchArrivalService - API Contract]]

Codex must not treat JobId as a lease token; release or renew a lock by JobId alone; publish an old cache snapshot; clear a newer _loading marker from an old Player instance; retry a profile key outside its per-UserId FIFO; treat a failed DataStore response as proof of non-commit; accept duplicate reward IDs without payload fingerprints; correlate TeleportInitFailed by UserId alone; ignore its TeleportOptions argument; place secure state in TeleportData; mark aggregate transfer FailedAll/NotLaunched without a durable reconciliation barrier; or reissue a full group teleport after LaunchUnknown.

The source-of-truth rule is explicit: the Afterlife vault branch is canonical. External enginejank-arch/Afterlife main is a derived export and currently has later candidate return modules not yet imported into the vault. Do not synchronize or merge external files automatically. First reconcile exact constructors, contract tuples, repository ownership, bootstraps, tests and shutdown ownership.

Implementation acceptance must separately demonstrate:
1. static source diff and data/schema compatibility;
2. automated deterministic tests for stale lease, same-server rejoin, retry order, duplicate fingerprint and launch/arrival races;
3. fault-injection tests for ambiguous DataStore/TeleportAsync outcomes and retry exhaustion;
4. Roblox Studio Test/Team Test for lobby→reserved MatchPlace→return place;
5. live cross-place DataStore/TeleportService verification and multiplayer acceptance.

A source file, design contract or test file is not evidence that the corresponding test was executed. Keep Designed, Implemented, Parsed, Test-Executed, Studio-Verified, Live-Verified and Accepted as separate statuses.
