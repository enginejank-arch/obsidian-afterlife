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
