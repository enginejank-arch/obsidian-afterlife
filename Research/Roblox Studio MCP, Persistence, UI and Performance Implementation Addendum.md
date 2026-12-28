# Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum

**Document ID:** RS-ROBLOX-IMPLEMENTATION-ADDENDUM-001  
**Research date:** 2026-12-27  
**Status:** Research-backed implementation requirements; requires validation against the live Afterlife source and target Studio place.  
**Scope:** Codex implementation through Roblox Studio MCP, persistent player data, developer-product receipts, multiplayer remotes, cross-place travel, responsive UI, and runtime performance.

## 1. Executive findings

This addendum converts current OpenAI and Roblox documentation into project-specific controls. It does not replace the shop item bible, copy/trade policy, UI design system, map briefs, or actual source code.

The highest-impact findings are:

1. Studio MCP is a broad application-control surface, not merely a script editor. It can inspect and mutate the DataModel, run Luau, generate or insert assets, simulate input, playtest, capture output, and operate across places. The agent must prove its target before any write.
2. Roblox documents both `ProcessReceipt` and the newer `MarketplaceService:BindReceiptHandler()` flow. The architecture must have one authoritative receipt-processing design and must account for handler precedence, replay, concurrent callbacks, and ambiguous acknowledgement.
3. Persistent player data and temporary coordination data are different storage classes. DataStore records own durable player inventory and purchase history; MemoryStore is temporary and must never be the only record of an item, receipt, escrow decision, or recovery obligation.
4. A client/server remote being reliable and ordered does not make the business operation atomic. A yielding handler can overlap with later handlers. Use server-side validation, operation IDs, state revisions, idempotency, and explicit state transitions.
5. Responsive UI is a combination of safe areas, layout, constraints, text sizing, input/focus behavior, and device testing. A single `UIScale` value is not a complete responsive design.
6. Smoothness must be measured using frame-time consistency and network evidence. Server-side tweening of visual-only effects can create unnecessary per-frame replication; client-side presentation is preferable when the server does not need to own the visual interpolation.

## 2. Studio MCP operating contract

### 2.1 Capabilities confirmed in current Creator Hub documentation

The built-in Studio MCP server documents tools for:

- Reading, searching, grepping, and editing scripts.
- Exploring the DataModel and inspecting instance properties/attributes.
- Running Luau in Edit, Client, or Server contexts.
- Generating animations, meshes, materials, procedural models, and avatars.
- Searching and inserting Creator Store or Creator Inventory assets.
- Starting/stopping playtests, reading console output, capturing screenshots, and recording motion during playtests.
- Simulating character navigation, keyboard input, and mouse input.
- Listing, opening, saving, and closing places.
- Listing connected Studio instances; every tool call identifies its target using a `studio_id`.

### 2.2 Mandatory target verification

Before the first mutation in a session, Codex must record:

- Studio instance name and current `studio_id`.
- Exact experience/universe and place identity; do not rely on display names alone.
- Whether the place is published, local, or a Team Create session.
- Active source repository, branch, commit, and source-sync/Rojo mapping.
- Current DataModel paths and the scripts/assets that actually exist.
- Whether the target is the intended isolated development/test place.

If the place is closed/reopened or the Studio instance changes, reacquire the current `studio_id`. Never reuse a stale identifier.

### 2.3 MCP trust boundary

Roblox documents that an MCP client can read and modify content in any place the connected Studio user can open, not only the currently open place. Treat Studio MCP as privileged access:

- Connect only a trusted Codex client.
- Use a least-privilege Roblox account and isolated test universe where practical.
- Do not open a production place for exploratory edits.
- Require a read-only preflight and explicit target confirmation before writes.
- Keep publish, production data mutation, monetization enablement, and irreversible actions behind separate approval gates.
- Save and inspect the diff; saving a place is not publishing it.

### 2.4 Evidence requirements

For each implementation phase, preserve:
- Exact place and Studio instance identity.
- Changed DataModel paths and repository paths.
- Luau execution results and relevant server/client output.
- Before/after screenshots for UI and assets.
- Video only when motion timing, animation stutter, flicker, or transition behavior cannot be established from stills.
- Test scenario, expected result, observed result, and pass/fail.

A successful MCP tool response proves only that the tool operation returned; it does not prove correct gameplay behavior.

## 3. DataStore and MemoryStore requirements

### 3.1 Durable player data

Roblox's current DataStore guidance recommends:

- A small, fixed set of stores, with stable keys and prefixes.
- Keeping values that must update atomically together in the same player record when practical.
- Staying within the documented 4 MB per-key object limit.
- Buffering player data in memory during a session rather than issuing a DataStore request for every small change.
- Periodic and critical checkpoint saves, including purchase processing.
- `UpdateAsync()` when the write depends on the current value or multiple servers may update the same key.
- Ordered retries per key, exponential backoff with jitter for transient errors, and care around unknown write outcomes.
- Session coordination/locking to prevent multiple servers from concurrently mutating one player's profile.

### 3.2 Temporary coordination

MemoryStore is for temporary, rapidly changing data with expiration. It is not a durable source of truth for:
- Cosmetic ownership or CopyIds.
- PurchaseId receipt history.
- Trade escrow or commit decisions.
- Match result/death-loss obligations.
- Recovery tasks that must survive expiration or server shutdown.

MemoryStore may accelerate discovery, matchmaking, presence, or temporary coordination, but any operation whose loss could duplicate or destroy a paid item needs a durable record and a recovery path.

### 3.3 Ruined Season inventory implications

The persistent player profile remains the authoritative owner of copy records. A copy must have a stable CopyId and a validated state. A trade must not be represented only by a temporary queue item or client-side offer.

For multi-profile trade, a single player's DataStore key cannot atomically commit both profiles. Preserve the durable TransferId coordinator/escrow protocol already specified in the copy policy. Use idempotent per-profile delivery and forward recovery. Never assume two independent profile writes form one transaction.

### 3.4 Required failure tests

- Two servers attempt to mutate one profile.
- UpdateAsync callback is retried or sees a changed value.
- A write returns an error after the backend may have committed.
- Throttling, transient outage, server shutdown, and player disconnect.
- Profile lease expires or is lost during a trade.
- Recovery resumes after one side was escrowed but the other side was not delivered.
- MemoryStore key expires while a durable transfer is still unresolved.

## 4. Developer-product receipt processing: updated API decision

### 4.1 Supported processing surfaces

Current MarketplaceService documentation describes:
- `ProcessReceipt`: the legacy single callback for developer-product receipts.
- `BindReceiptHandler()`: a newer alternative that registers handlers by receipt type and can optionally filter by ProductIds.
- Filtered bound handlers take precedence over the catch-all bound handler; if no bound handler claims a developer-product receipt, it falls through to `ProcessReceipt`.

Therefore the project requirement is **one authoritative receipt-processing architecture**, not a hard-coded assumption that every future implementation must use only the legacy callback. Codex must inspect the current API, Studio engine support, and repository implementation before choosing. Do not register overlapping handlers that can grant the same ProductId twice.

### 4.2 Receipt invariants

- Treat `PurchaseId` as the idempotency key for one purchase event.
- Validate the player, ProductId, and catalog grant mapping on the server.
- Record the receipt as handled and grant its benefit durably before acknowledging it as processed.
- Where the profile schema permits, place the grant and handled PurchaseId in the same durable player-profile update so they share one atomic profile write.
- If receipt history is stored separately, document the cross-key failure protocol; do not claim atomicity.
- Expect the same receipt to be processed more than once, including concurrent execution on different servers.
- Do not depend on receipt callbacks arriving in purchase order.
- Do not grant from `PromptProductPurchaseFinished`; it reports prompt closure, not authoritative successful receipt processing.
- If the player profile is not loaded, persistence is unavailable, or the grant cannot be proven durable, leave the receipt unresolved for retry rather than acknowledging it.
- Keep the receipt handler centralized and ensure it covers every active Developer Product.

### 4.3 Ruined Season repeatable-copy test

For each ProductId mapping:
1. First distinct PurchaseId creates one new CopyId.
2. A second distinct PurchaseId creates a second CopyId, even when the CosmeticId is already owned.
3. Replaying either PurchaseId creates no additional copy.
4. Concurrent callbacks for the same PurchaseId create one copy total.
5. Wrong/unknown ProductId or invalid family mapping grants nothing and is reported as a catalog blocker.
6. A receipt remains unresolved if durable grant completion cannot be confirmed.

The ProductId identifies a repeatable purchase offer; it is not an inventory CopyId and must never be used as the unique instance identity.

## 5. Remote protocol and multiplayer correctness

### 5.1 Delivery semantics are not transaction semantics

Roblox RemoteEvents are reliable and ordered per connection/direction while the recipient remains connected. However:
- A disconnect can prevent pending messages from reaching application handlers.
- Ordering governs handler start, not handler completion.
- If a handler yields, a later event handler can start before the earlier handler resumes.
- UnreliableRemoteEvents trade ordering/reliability for performance and are intended for continuously changing or noncritical data.

Consequences:
- Do not assume two RemoteEvent handlers execute as one serialized transaction.
- Do not put a multi-step purchase, inventory mutation, trade, or match-result transaction behind a client event without a server-owned state machine.
- Use request IDs, TransferIds, offer revisions, and idempotent state transitions.
- Keep critical operations on reliable server-validated paths.
- Use UnreliableRemoteEvents only for presentation/telemetry-like updates where loss and reordering are acceptable; never for ownership, receipts, death results, readiness, or trade commits.

### 5.2 Server validation

Every client-supplied value must be validated for:
- Type, size, range, and allowed enum/string values.
- Current player/session context and permissions.
- Ownership and exact CopyId state.
- Target player's eligibility and relationship/policy conditions.
- Rate limits and request replay.
- Expected instance class, parent, and location when an Instance is supplied.

Never let a client choose an arbitrary DataModel path, module to require, instance to delete, asset to load, or server state to mutate. Never treat client UI state as authority.

### 5.3 Trade state machine implications

The already-defined trade protocol remains mandatory:
- Every offer mutation increments an authoritative revision and invalidates both confirmations.
- Both players must confirm the same revision before countdown.
- Countdown start/deadline are server-owned.
- The client timer is display only.
- At deadline, server revalidates players, policy, friendship, exact copies, escrow state, profile leases, and transfer state.
- The server reports Completed only after durable transfer commit and recipient delivery are verified.
- Remote message order must not be used as a substitute for offer revision or transaction state.

## 6. Teleport and multi-place workflow

Use server-side `TeleportService:TeleportAsync()` for new teleport flows; the client-side `Teleport()` path is deprecated. The server chooses the target PlaceId and player set. Validate that destination place IDs are real, belong to the expected experience, and match the deployment configuration.

For Studio tests:
- Use the documented Studio playtest teleport workflow when supported.
- Test failure and arrival paths, not only successful teleport.
- Do not treat teleport data as proof of authority; destination server must validate arrival metadata against durable backend state.
- Keep the current Afterlife zero PlaceId sentinels as release blockers until owner-supplied published IDs are verified. Never invent IDs.

## 7. Responsive UI and accessibility requirements

### 7.1 Safe areas

For interactive or important UI, use `ScreenGui.ScreenInsets = CoreUISafeInsets` unless a documented layout requirement justifies another setting. `ScreenInsets = None` is suitable only for noninteractive background content because it can be obscured by cutouts or core UI.

Test top bar, camera notches, rounded corners, bottom controls, and device orientation.

### 7.2 Layout and constraints

- Use scale-based sizing for proportional relationships, offset sizing for deliberate fixed dimensions, and layout objects for repeated content.
- Use `UISizeConstraint` to prevent panels/cards from becoming unusably small or excessively large.
- Use `UIAspectRatioConstraint` for preview tiles, icons, and images that must not distort.
- Use `UITextSizeConstraint` deliberately; Roblox recommends not setting minimum text sizes below 9 pixels.
- `UIScale` is a multiplier and useful for controlled scaling/tweening, but does not replace layout constraints, breakpoints, or device QA.
- Avoid clipping essential labels, price disclosures, status text, and trade confirmation controls.

### 7.3 Player text preferences and focus

Roblox exposes `GuiService.PreferredTextSize` with Medium, Large, Larger, and Largest values. UI must respond to player text-size preferences rather than assuming one font size. Where a hard text constraint is used, verify it does not silently defeat the player's preference.

Keyboard/gamepad navigation must have an explicit selected object/focus path. Opening a passive trade toast must not steal focus, open Exchange, move the camera, or block gameplay. A recipient's explicit Accept action may open the trade session; Later/dismiss must leave the invite available in the optional inbox.

### 7.4 UI state coverage

Every production screen must include:
- Initial/loading, empty, populated, and refresh states.
- Disabled controls with reason.
- Purchase prompt open, pending receipt, durable success, unresolved/recovery, and failure.
- Inventory quantity/copy-state distinctions.
- Trade invitation passive toast, inbox, expired, accepted, declined, and unavailable.
- Offer editing, revision mismatch, one-sided confirmation, both-confirmed countdown, cancellation, final validation, completing, completed, and recovery pending.
- Controller focus, touch targets, keyboard navigation, text scaling, safe areas, and reduced-motion behavior.
- Error messages that preserve the user's current context and do not claim success prematurely.

## 8. Performance and smoothness acceptance

### 8.1 Measure frame pacing, not a single FPS screenshot

Roblox's performance guidance targets a 60 FPS client baseline (about 16.67 ms/frame) but emphasizes consistent frame times. A high average can conceal long spikes. Use MicroProfiler to identify script, physics, rendering, and GPU bottlenecks. Profile on actual clients, including lower-end mobile hardware; Studio's performance numbers can be skewed by Studio itself.

### 8.2 Network and replication

- Capture MicroProfiler network data when investigating latency, loading, or replication spikes.
- Avoid sending large payloads or per-frame state through remotes.
- Replicate state changes rather than repeatedly broadcasting unchanged values.
- Prefer local client tweens for visual-only effects when server simulation does not need to own the interpolated property.
- Keep authoritative gameplay outcomes server-owned.
- Chunk large map/model replication and avoid cloning large instance trees in one frame.
- Keep ReplicatedStorage/ReplicatedFirst lean; defer assets and UI panels not needed at initial join.
- Test map streaming behavior if enabled; client scripts must not assume distant Workspace instances are already present.

### 8.3 Lifecycle and cleanup

- Disconnect event connections and destroy temporary instances when sessions/panels/effects end.
- Test repeated open/close cycles for UI leaks and duplicate input handlers.
- Test repeated match start/end and server shutdown for lingering connections, loops, and stale references.
- Inspect LuaHeap, InstanceCount, and script memory over a sustained session.
- Remove unused animation metadata from cloned rigs when it is not required.

### 8.4 Ruined Season performance scenarios

Profile:
- Lobby idle with maximum preferred player count.
- Shop opening, filtering, scrolling, item preview, and close.
- Two-client trade invitation and offer updates.
- Five-second countdown and trade completion UI.
- Match start and teleport/arrival.
- All five maps under normal and peak threat effects.
- Warden/Bellman/Breaker animation and environmental Tempest/Wildfire effects.
- Repeated round transitions and map cleanup.
- Low-end mobile, keyboard/mouse, and gamepad.

Do not invent universal part-count, triangle, draw-call, or memory budgets. Measure the actual target devices and define project budgets from baseline evidence.

## 9. Codex execution checklist

Before implementation:
- [ ] Read the source-of-truth map and relevant family/system docs.
- [ ] Inspect exact Studio instance, place, repository, branch, and source-sync state.
- [ ] Verify available MCP tools and their current schemas.
- [ ] Confirm isolated test universe/place and DataStore namespace.
- [ ] Confirm current receipt API architecture and ensure one grant owner.
- [ ] Freeze remote contracts and server-owned state machines.
- [ ] Record UI device matrix and performance baselines.

After each phase:
- [ ] Run relevant Luau/static checks.
- [ ] Run server/client playtests and two-client scenarios where applicable.
- [ ] Inject persistence, disconnect, replay, and retry failures.
- [ ] Inspect output logs, screenshots, and profiler evidence.
- [ ] Review source and DataModel diffs independently.
- [ ] Update the decision log and known blockers.
- [ ] Keep commerce disabled until all release gates and owner approval.

## 10. Research sources

- Roblox Studio MCP: https://create.roblox.com/docs/studio/mcp
- Roblox DataStore best practices: https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- Roblox MemoryStore best practices: https://create.roblox.com/docs/cloud-services/memory-stores/best-practices
- Roblox RemoteEvents and callbacks: https://create.roblox.com/docs/scripting/events/remote
- Roblox client-server boundary security: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Roblox MarketplaceService reference (ProcessReceipt and BindReceiptHandler): https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Roblox player data and purchasing: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- Roblox TeleportService: https://create.roblox.com/docs/projects/teleport
- Roblox UI size modifiers and constraints: https://create.roblox.com/docs/ui/size-modifiers
- Roblox ScreenInsets: https://create.roblox.com/docs/reference/engine/enums/ScreenInsets
- Roblox GuiService preferred text size: https://create.roblox.com/docs/reference/engine/classes/GuiService
- Roblox MicroProfiler: https://create.roblox.com/docs/performance-optimization/microprofiler
- Roblox performance optimization: https://create.roblox.com/docs/performance-optimization
- Roblox improve performance: https://create.roblox.com/docs/performance-optimization/improve
- OpenAI Codex prompting guide: https://developers.openai.com/cookbook/examples/codex/codex_prompting_guide
- OpenAI Codex long-horizon tasks: https://developers.openai.com/blog/run-long-horizon-tasks-with-codex
- OpenAI Codex workflow iteration: https://developers.openai.com/cookbook/examples/codex/iterating-development-workflows-with-codex
- OpenAI Rethinking skills and prompts for GPT-6 Astra (2026-09-11): https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra

## 11. Cross-references

- [[Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]]
- [[Codex Start Prompt - Ruined Season 114 Shop Items]]
- [[114-SKU Item Implementation Bible and Codex Manifest]]
- [[Ruined Season UI Design System and Screen Concepts]]
- [[Ruined Season Shop and Monetization Architecture]]
- [[Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]
- [[Friend Trade and Gift UX State Machine]]
- [AFTERLIFE Project Audit Current State and Decision Backlog](https://github.com/enginejank-arch/Afterlife/blob/e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708/Research/34%20-%20AFTERLIFE%20Project%20Audit%20Current%20State%20and%20Decision%20Backlog.md)
- [AFTERLIFE V1 Completion Architecture, Monetization and Release Gates](https://github.com/enginejank-arch/Afterlife/blob/e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708/Research/48%20-%20AFTERLIFE%20V1%20Completion%20Architecture%20Monetization%20and%20Release%20Gates.md)


## 12. Codex context-loading strategy

Current OpenAI guidance emphasizes short, task-specific skill descriptions, progressive disclosure, and keeping AGENTS.md current. Avoid forcing a complete project-document read before every edit.

For Ruined Season:
- Keep root instructions concise and durable.
- Use the Codex start prompt as a router, not as a command to load every brief at once.
- For shop reconciliation, load the SKU crosswalk, item bible, and relevant catalog rules.
- For UI work, load the UI system and the platform UI constraints.
- For a candidate asset, load only that candidate and its matching family production brief.
- For persistence/trading, load the copy policy, trade state machine, and persistence/remote protocol sections.
- For map work, load the selected map, its Threat/environment contract, objective schema, and map acceptance tests.
- Preserve cross-cutting safety invariants wherever applicable; progressive disclosure is not permission to ignore relevant requirements.

Source: https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra

## Second-pass edge-case precision — 27 December 2026

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] for verified details added after this addendum's first pass. Highest-impact refinements:

- ProcessReceipt has no simple timed redelivery; callbacks can be non-deterministically ordered and the same receipt may execute on two servers concurrently. BindReceiptHandler is a newer alternative with filtered/catch-all precedence and a different return enum. Select one deliberate receipt architecture and prove per-ProductId ownership.
- DataStore queues can drop requests at 30 queued items; the per-key value cap is 4 MiB; UpdateAsync consumes read and write budgets; unknown outcomes require idempotent same-operation retries.
- MessagingService is best-effort and MemoryStore expires; neither may be the durable owner of inventory, transfer decisions or recovery obligations.
- ProximityPrompt/ClickDetector and client-owned physics events are exploitable; server-validate all interaction state, distance, time, LOS and target context.
- Custom rapid player-to-player messaging falls under TextChatService rules. Trade toasts and preset one-way notices stay non-chat; do not add free-text trade chat through ordinary remotes.
- Roblox permits multiple BindToClose callbacks but runs them in parallel with a 30-second deadline. AFTERLIFE retains one ShutdownCoordinator for deterministic ordering, not because the platform permits only one callback.
- Studio MCP searches are bounded; save_place does not publish; studio_id can change when a place is closed/reopened. Re-enumerate and verify target identity.

## Third-pass smoothness and communication notes — 27 December 2026

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §16 for new acceptance criteria: frame-time profiling (not average FPS), selective ContentProvider preloading, first-60-second API load sequencing, AutomaticSize/constraint stress tests, and May 2027 Quick Words/platform-integrated chat readiness. The current MicroProfiler and Script Profiler evidence requirements should be applied in both Client and Server contexts.

## Current Studio MCP connection, permission and release behavior — 27 December 2026

The current official Studio MCP documentation now explicitly lists Codex CLI as a Quick Connect client and provides operations for session listing, place open/close, DataModel inspection, script read/edit/search, Luau execution, playtesting, screenshots/video, asset generation/import, save and other actions. Every call targets an exact Studio session identifier. The server can operate on any place the connected user can open, so the client is privileged.

Apply the operational contract in [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and platform detail in [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

Important clarifications:
- Read-only discovery and exact target verification must precede mutation.
- Reacquire studio_id after a place/session change.
- save_place saves a version; it never publishes.
- Open Cloud MCP scopes are separate from ordinary Studio operations and from Enable Studio Access to API Services.
- DataStore/MemoryStore execute_luau access can touch real game stores; use a separate development UniverseId for writes.
- Approve only necessary scopes and only specific upload folders. Codex cannot enable its own permissions.
- Use a representative asset proof before a batch; record real returned IDs and dependencies.
- Rojo Syncback is a one-time import and may delete/rewrite. Use a scoped disposable branch and dry-run.

This addendum does not establish that Roblox Studio MCP is connected in any current session.

## AssetService partial publishing and AI generation update — 27 December 2026

Load [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 before any Studio MCP asset generation or publishing.

Critical updates:
- AssetService:CreatePlatformContentAsync is a creator-tool API requiring AssetCreateUpdate and the relevant MCP asset:write scope, not an ordinary live-game upload loop.
- Model publishing can upload nested EditableMesh/EditableImage content before root. Child assets remain if root upload fails; retry can create duplicates. Log operation ID/source hash, collect structured error fields and Output warnings, reconcile child/root inventory before retry.
- It returns only root version-pinned Content and doesn't rewrite the original DataModel. Update local references in a separate reviewed edit.
- Some derived data may be skipped with warnings while root publish succeeds. Essential missing content blocks acceptance.
- The current generated R15 animation tool is standard R15 humanoid-only up to ten seconds. Advanced R15/custom/non-humanoid targets need a different workflow; Tempest/Wildfire remain environmental.
- Studio AI generation is edit-time candidate authoring, not runtime state behavior. Use the asset ledger to preserve prompt, generator, source hash, output and exact asset permission.
- AudioTextToSpeech is a Studio-only AssetService input, not a generic audio file importer for the cue library.

Use the updated [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §§9–10 and [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] §§9–10.
