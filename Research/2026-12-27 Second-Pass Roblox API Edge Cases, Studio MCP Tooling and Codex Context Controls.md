# AFTERLIFE / Ruined Season — Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls

**Date:** 27 December 2026  
**Document ID:** RS-ROBLOX-EDGE-CASE-002  
**Status:** Research and source-contract update. No Roblox source, Studio DataModel, live configuration or Creator Hub listing was changed by this research pass.  
**Scope:** Current Creator Hub API semantics, Codex context workflow, receipts, persistence, messaging, trade eligibility, interaction security, shutdown, UI safe areas, chat compliance, streaming and Studio MCP.

## 1. Why this second pass was necessary

The existing project documentation already covers the broad service architecture and many of the correct high-level safeguards. This pass targets implementation details that Codex can easily infer incorrectly, including current API alternatives, runtime callback ordering, quota/drop behavior, interaction-event trust, tool-result bounds, and prompt-context management.

This is an additive correction pass. It is not a replacement for:
- [[Research/Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]
- [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]]
- [[Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard]]
- [[Production/Codex Reliability and Whole-Game Implementation/GitHub Source and Open PR Reconciliation Snapshot 2026-12-27]]
- [[Architecture/Ruined Season Shop and Monetization Architecture]]
- [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]

The rule is to add precision where new primary references clarify an edge case, not to duplicate the whole architecture.

## 2. Developer Product receipts — current API and failure semantics

### 2.1 Two supported receipt surfaces exist

Current Creator Hub documents both:
- **MarketplaceService.ProcessReceipt**: the legacy single developer-product callback, returning Enum.ProductPurchaseDecision.
- **MarketplaceService:BindReceiptHandler(Enum.ReceiptType.DeveloperProduct, handler, filter?)**: the newer receipt-handler registration API, returning Enum.ReceiptDecision.

For BindReceiptHandler, a filtered handler claims receipts for specified product IDs before a catch-all handler; unclaimed developer-product receipts can fall through to ProcessReceipt. This permits staged migration, but also creates a double-owner/configuration mistake if Codex registers overlapping handlers or leaves an incomplete fallback.

**AFTERLIFE requirement:** choose and document one authoritative developer-product grant path for the active catalog after verifying deployed Studio engine/API support. A central receipt router must own every active ProductId. If mixed migration is deliberately used, document the precedence table per ProductId and prove no ProductId can grant in two handlers. Do not mechanically add BindReceiptHandler beside the existing ProcessReceipt service.

The two callback APIs use different return enums. Do not return ProductPurchaseDecision from a bound handler or ReceiptDecision from ProcessReceipt.

### 2.2 ProcessReceipt is not a periodic retry queue

Current MarketplaceService documentation states:
- NotProcessedYet does not have a simple time-based callback retry on the same server.
- The callback can be invoked again on that server when the user initiates another Developer Product purchase, or when the user rejoins a server in the experience.
- The callback has no built-in timeout for a yielding callback.
- Multiple pending purchases are delivered in non-deterministic order.
- The same receipt callback can run on two servers at the same time if the player joins another server before the first callback returns.
- Even after returning PurchaseGranted, Roblox may fail to record the acknowledgement, leaving the receipt unresolved and eligible for delivery again.
- The user must be in a server for the handler to run, though the user need not remain connected for the backend to record the result.

Implications:
1. Distinct PurchaseIds must be processed correctly in any order.
2. One PurchaseId must grant exactly one copy despite concurrent callbacks, cross-server delivery, response loss or backend acknowledgement uncertainty.
3. Use a profile lease with a unique acquisition token/generation and test that a stale server cannot mutate after losing the lease.
4. The durable PurchaseId tombstone and one-unit inventory credit should be part of the same fenced atomic player-profile transaction where feasible.
5. If a separate purchase-history key is unavoidable, specify an explicit idempotent intent/apply/confirm protocol; do not imply cross-key atomicity.
6. Serialize all profile mutations per user. Correct message ordering is not enough.
7. After a bounded attempt fails, preserve an unresolved receipt and recovery-visible status. Do not acknowledge a grant that may not exist.
8. Do not rely on a timed loop to cause Roblox to redeliver an unresolved receipt. A local worker may retry a known transient persistence operation, but receipt redelivery itself follows Roblox's documented opportunities.

### 2.3 Receipt information and catalog validation

The receipt includes PurchaseId, PlayerId, ProductId, PlaceIdWherePurchased, CurrencySpent, CurrencyType and purchase channel fields. The purchase place may differ from the place currently handling the callback.

Codex must not assume a receipt is delivered in the place where the purchase was displayed. Every place that registers the receipt owner must use the same experience-wide server catalog and shared durable profile system, or a deliberate centralized routing architecture. Validate ProductId and grant-version mappings from server-owned configuration; do not derive a grant from a client request or client purchase-finished event.

### 2.4 Required tests beyond the current blueprint

- Same PurchaseId submitted simultaneously to two different server processes.
- Two distinct PurchaseIds for one player delivered in reverse order.
- First server returns an uncertain/failed persistence response after its UpdateAsync may have committed; second server retries.
- Roblox acknowledgement is not recorded after PurchaseGranted and the receipt is delivered again.
- Product purchase occurs in Waiting Room, receipt is handled after a place transition, and the correct shared inventory gets one copy.
- ProcessReceipt and BindReceiptHandler migration test proves complete product coverage, correct enum and precedence, and no duplicate grant.
- Missing player/profile, wrong catalog version, unknown ProductId and DataStore throttling all preserve the receipt for safe retry/recovery.

## 3. DataStore capacity, queue drops and retry ordering

Current Creator Hub limits and best practices clarify several non-obvious points:

- A single key's serialized value is limited to 4,194,304 bytes.
- DataStore name, key name and scope have length limits.
- Each throttling queue has a limit of 30 waiting requests; when full, further requests can fail and be dropped.
- Per-key throughput is evaluated across all servers, not separately per server.
- UpdateAsync consumes both read and write budgets.
- GetRequestBudgetForRequestType provides current request-budget visibility, but it does not guarantee the next request will succeed.
- A failed request may have an unknown outcome: the backend may have committed even when the caller did not receive a successful response.
- Roblox recommends per-key retry ordering, bounded exponential backoff with jitter for transient failures, and not retrying invalid/non-recoverable operations.
- Open Cloud and game-server DataStore traffic share experience budgets.

AFTERLIFE consequences:
1. A queueing DataStore wrapper must be bounded and observable. Do not let unbounded task queues silently accumulate requests.
2. A per-user FIFO writer must retain operation identity across retries and block newer writes from overtaking older unresolved writes for that key.
3. After queue saturation or unknown outcome, retry the same operation ID and fingerprint; re-read/resolve durable state before applying another mutation.
4. Track serialization size and write throughput for profiles, receipts, reward ledgers and transfer references. Do not wait until the 4 MiB boundary is reached.
5. Do not store large immutable catalogs or per-copy arrays inside every player profile.
6. Use request-budget telemetry to pace noncritical writes and avoid a burst of autosaves/receipts/trades from exhausting a shared budget.
7. Separate durable profile state from high-frequency ephemeral state; do not solve every transient update with a DataStore call.
8. Keep exact migration and rollback manifests. A schema migration must be idempotent and version-fenced, not a one-time rewrite that can partially run.

## 4. MemoryStore and MessagingService — coordination is not authority

### MemoryStore

Roblox describes MemoryStore as fast shared in-memory data for frequent and ephemeral data that does not need to be durable. Items expire under TTL; the default expiration for some queue/sorted-map methods is 45 days, and Roblox recommends the shortest appropriate TTL plus explicit deletion. Memory, request and structure quotas can be exhausted.

Use it for matchmaking queues and temporary presence/coordination, but never as the only record of paid copy ownership, PurchaseId acknowledgement, transfer commit/abort decision, match result/death-loss obligation or unresolved recovery work.

The 45-day default is not a recommendation to keep Afterlife trade invites or locks for 45 days. Use short TTLs appropriate to the operation, and delete completed/expired entries.

### MessagingService

Roblox documents MessagingService as cross-server communication that typically arrives within roughly 1–2 seconds but uses best-effort delivery; messages are not guaranteed. Current limits include small payload size and per-server/topic/universe quotas.

Use MessagingService only as a notification/wakeup optimization, such as “a transfer journal changed; inspect its durable state.” Do not use it as the only delivery mechanism for trades, party changes, match launch, results or inventory. Every important receiver must be able to reconcile from durable state without the message. Duplicate, delayed, reordered or lost notifications must not change the transaction outcome.

## 5. PolicyService and managed-price trade safeguards

### 5.1 Policy eligibility

PolicyService policy information includes IsPaidItemTradingAllowed, which indicates whether a player is allowed to trade virtual items purchased with Robux or in-experience currency. The paid-copy trade system must check both participants using current Roblox policy results and fail closed when the check errors or the field is absent/false.

Do not treat a cached boolean from a past session as a permanent entitlement. Re-check at the transaction boundary and keep the server as final authority. Confirm in the live Studio engine where the policy check should execute and verify the result for both Players.

### 5.2 Managed Pricing and price-level API

For Developer Products, Managed Pricing requires dynamically scripted prices and use of MarketplaceService:GetUsersPriceLevelsAsync() to regulate transfers. The runtime price shown in the UI should be retrieved with GetProductInfoAsync() or GetDeveloperProductsAsync(), not copied from the proposed default price in the Vault.

Roblox price levels:
- are integers between 1 and 1000;
- represent the approximate percentage of full global price that a user is expected to pay;
- 1000 means full global price; 500 means half of the full global price;
- may change, so Roblox recommends not caching beyond the session and fetching at join and during an item transfer.

AFTERLIFE transfer rule adopted from Roblox's examples:
- Gift: sender price level must be greater than or equal to recipient price level.
- Item-for-item trade: both price levels must be equal.
- Missing, stale, failed or partial price-level results block the transfer. Do not substitute country, IP, VPN, displayed price or client-reported region.

Call GetUsersPriceLevelsAsync with the exact sender and recipient UserIds. Re-fetch at the final transfer boundary because price levels can change. Do not treat an earlier offer-stage check as sufficient.

## 6. ProximityPrompt, ClickDetector and physics event trust

Roblox's current security documentation explicitly calls out ProximityPrompt and ClickDetector as exploitable client-trigger surfaces:
- A client can fire prompt events even when a prompt is disabled on the server.
- Enabled, MaxActivationDistance, RequiresLineOfSight and HoldDuration can be manipulated on the client.
- Only ProximityPrompt.Triggered receives a server-side distance check; related hold-began/hold-ended events do not receive the same server distance validation.
- ClickDetector events have no server-side distance check.
- Network owners of unanchored assemblies can manipulate position, velocity and touch events; a client can cause or suppress Touched.

AFTERLIFE consequences:
1. A prompt is an input convenience, not authorization. TrustedInteractionAdapter must revalidate current server position, range, line of sight, alive/role/phase state, target identity, cooldown, required item and operation ID.
2. Do not trust PromptButtonHoldBegan, PromptButtonHoldEnded, client duration or ClickDetector.MouseClick as proof of a valid hold/interaction.
3. For held interactions, implement a server-owned interaction session with validated begin, server-recorded start time, periodic/current eligibility checks and server-owned completion. A client only reports intent/cancel.
4. Do not accept Touched as proof of damage, pickup, objective progress or shelter collision outcome without independent authoritative validation.
5. Critical physics mechanisms must define ownership and server reconciliation. Use server network ownership only for objects that need server authority; do not indiscriminately set every part to server ownership and create avoidable physics/performance costs.
6. Movement validation must be designed around the actual mechanic and latency; Roblox states there is no universal movement-validation solution.

## 7. Streaming model and client world-reference safety

Streaming is not merely a performance switch. Client scripts can observe a partial Workspace:
- Default models may stream part-by-part.
- ModelStreamingMode.Atomic streams a model's initial descendants in/out together.
- Persistent and PersistentPerPlayer models remain streamed for the relevant players and should be used sparingly.
- Persistent models can increase client memory and undermine streaming if applied broadly.
- PersistentLoaded indicates completion of initial persistent-model loading; it does not mean all world content is streamed.

AFTERLIFE rules:
- Never mark an entire large map persistent to make client scripts simpler.
- Use stable MapId/MapVersion/ObjectiveId/InteractionId in contracts rather than relying only on a client-held Instance reference.
- Reacquire streamed instances on demand, tolerate nil/stream-out, and reconnect listeners on stream-in.
- Use Atomic selectively for discrete objects that must appear as coherent units, after measuring memory and behavior.
- Gameplay truth and interaction validation remain server-side regardless of client streaming state.

## 8. ScreenGui safe areas, player-to-player text and UI compliance

### 8.1 ScreenGui safe areas

Roblox recommends ScreenInsets = CoreUISafeInsets for important/interactive UI because it avoids device cutouts and Roblox core controls. DeviceSafeInsets avoids hardware cutouts but not Roblox top-bar controls. None can place UI behind notches/cutouts and should be reserved for non-interactive background artwork.

IgnoreGuiInset is not a universal safe-area fix: when set true while using CoreUISafeInsets, it changes ScreenInsets behavior to DeviceSafeInsets. Codex must configure each ScreenGui deliberately, not toggle IgnoreGuiInset globally.

AFTERLIFE rules:
- Interactive HUD, prompts, buttons, shop, trade controls, toasts and status indicators use CoreUISafeInsets unless a specific validated layout requires otherwise.
- Full-bleed background/ambient artwork may use an unsafe/full-screen area because obscuring it is harmless.
- Test safe-area overlap on small phones, tablets, ultrawide, console safe zones and varied top-bar configurations.
- Document intentional overlays and z-order; use one owner for DisplayOrder/ZIndex policy.

### 8.2 Custom player-to-player text is chat

Roblox defines chat as any feature that lets players hold a back-and-forth conversation in under 60 seconds. Custom chat windows, direct/team messages, radios, phones and messaging UIs must use TextChatService, which applies privacy settings, age-based limits, filtering and abuse reporting.

Player-editable text that other users see but is not chat must be filtered and server-rate-limited to at least one submission per player per 60 seconds; filtering alone is not enough. Preset phrases and one-way developer-authored notices have different treatment.

AFTERLIFE rules:
- Trade invites, Accept/Decline/Later, fixed-status toasts, item names and pre-authored descriptions are not a player messaging system.
- Do not add rapid free-text trade notes, gift messages, private DMs, custom radio chat or party chat over ordinary RemoteEvents. Use TextChatService for genuine conversation.
- If a feature permits player-editable public text, filter it and apply a server-side one-minute per-player cooldown, moderation handling and retention rules.
- Do not treat player names/display names as permission to bypass filtering or privacy behavior.

## 9. Shutdown ordering — platform capability versus project architecture

Roblox permits multiple DataModel:BindToClose registrations, but invokes them in parallel. The server waits up to 30 seconds for all bound functions to stop; after 30 seconds it shuts down even if work remains.

The project's single ShutdownCoordinator remains the correct architecture decision because Afterlife requires a shared deadline and ordered drain of admissions, trades, journals, profile mutations, reward delivery, returns and leases. It is not correct to claim Roblox only allows one BindToClose callback. The project rule is instead: register one coordinator so cleanup order and one total time budget are deterministic.

Test shutdown while a DataStore operation is unresolved; during TransferIntent, Prepared, CommitDecided and per-profile apply; during reward/return; while profile release is pending; during moderation shutdown where teleport is unavailable; and when the drain deadline is nearly exhausted.

An irreversible CommitDecided transfer must recover forward; a pre-decision transfer may abort/release reservations. Never clear pending queues or report clean shutdown when writes remain unresolved.

## 10. Studio MCP tool semantics Codex must respect

Roblox Studio's built-in MCP is more capable than a simple script editor. Current documentation lists script read/search/grep/edit; DataModel hierarchy/property inspection; Luau execution in Edit, Client or Server context; playtests, console output and screenshots/video; player input simulation; explore/playtest subagents; asset search/insert/generation; place save/open/close; and Studio instance enumeration.

Critical limits and implications:
1. script_search returns at most 10 scripts; script_grep returns at most 50 matches. A capped result is not proof that all callers/instances have been found. Narrow the query, inspect the tree, and perform additional searches.
2. Every Studio tool call requires the exact studio_id. Obtain it through list_roblox_studios; re-list after closing/reopening because the ID can change.
3. Studio may have multiple windows open with similar names. Confirm PlaceId and game/universe context, not name alone.
4. multi_edit can create a new Script/ModuleScript when the path does not exist. Use exact instance path and correct datamodel_type; never assume a missing script path is merely a rename.
5. execute_luau must specify Edit, Client or Server context. Running a check in Edit mode is not equivalent to running it on a server or client.
6. save_place saves a new place version/file but does not publish it. Publishing is separate.
7. close_place can prompt about unsaved changes and wait up to 60 seconds; closing may issue a new studio_id. Never close an uncheckpointed user session.
8. generate_animation currently documents R15 animation generation and a maximum duration of 10 seconds; generate_avatar documents an R15 rig. Do not treat those tools as an arbitrary-rig/long-form animation pipeline.
9. Asset generation or insertion does not imply asset ownership/permission, quality acceptance, correct rig binding, streaming correctness or release approval.
10. Explore/playtest subagents are useful for bounded investigation and verification. Shared-file writes still need single-writer ownership and an integration owner.

Required evidence per tool phase: tool name and parameters, exact Studio ID/place, intended DataModel path, response/error, changed instance paths, console output, test scenario and screenshot/video when it adds evidence.

## 11. Codex prompt and context corrections

OpenAI's 11 September 2026 Codex guidance recommends concise, task-specific skill descriptions; progressive disclosure and a minimal root router to focused documents; reviewed AGENTS.md instructions rather than a stack of full project docs before every edit; and reading the documentation needed for the task.

AFTERLIFE implication: the previous whole-game start prompt's 30-document mandatory full-read list is too broad as a standing instruction. It is useful as a discovery index, not as a universal per-task context payload.

Corrected loading model:
- Always load: short root instructions, project promise/non-goals, authority hierarchy, active branch/PR truth packet, current task packet and universal safety invariants.
- Initial whole-game audit: inspect the full repository tree, relevant PR inventory and Studio place identity, then build a source truth packet. Read the domain docs needed to resolve actual conflicts; do not dump every long item brief into context.
- Persistence task: load profile/lease, DataStore, receipt/reward and shutdown contracts.
- Map task: load canonical map identity, selected map specification, manifest/compiler, objective graph, selected Threat and readiness tests.
- Combat/Threat task: load combat/survivor ownership, ability catalog, counterplay/phase contracts and selected map specifics.
- UI task: load client authority, screen/state contract, UI design system, accessibility and remote envelope.
- Monetization/trade task: load SKU bible/crosswalk, copy policy, trade state machine, receipt contract, price-level policy and inventory transaction contract.
- Art/animation/audio task: load the exact item/role/map brief, asset registry, rig/marker rules, accessibility and runtime event contracts.
- Verification task: load affected tests, scenario matrix, evidence checklist and release gate.

Do not omit an invariant the active task touches. Progressive disclosure means load relevant content just in time, not ignore it.

## 12. Whole-game failure coverage updates

Add to the existing test matrix:
- DataStore queue saturation with 30 pending requests and a subsequent dropped request; preserve operation identity.
- Per-key write throttling despite low per-server activity.
- UpdateAsync budget exhaustion; defer safely rather than spin.
- Multiple ProcessReceipt callbacks across servers and in non-deterministic order.
- No timed ProcessReceipt retry after NotProcessedYet; recovery on next valid receipt opportunity.
- Missing MessagingService notification; consumer still reconciles from durable state.
- MemoryStore entry expires while durable transfer/queue obligation exists.
- ProximityPrompt disabled/hold/Triggered events forged, distance manipulated, target swapped or object destroyed.
- Client-owned physics object teleported/flung/NaN velocity and Touched event spoofed/suppressed.
- Client streams out and back in for map objects while UI and interaction controllers remain coherent.
- Chat/radio/text input review rejects custom rapid player-to-player text outside TextChatService.
- Shutdown tested as one orchestrated drain within 30 seconds.
- MCP script_search hits 10 and script_grep hits 50; Codex detects incomplete search.
- Studio place closes/reopens and studio_id changes; Codex re-enumerates before further calls.
- save_place is reported as saved but not published.

## 13. Source references

### OpenAI
- [Rethinking skills and prompts for GPT-6 Astra — 11 September 2026](https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra)

### Roblox Creator Hub
- [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [DataStore limits and error codes](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [MemoryStore](https://create.roblox.com/docs/cloud-services/memory-stores)
- [MessagingService](https://create.roblox.com/docs/reference/engine/classes/MessagingService)
- [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService)
- [Regional Pricing](https://create.roblox.com/docs/production/monetization/regional-pricing)
- [Client-server boundary security](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Network ownership security](https://create.roblox.com/docs/scripting/security/network-ownership)
- [ScreenInsets](https://create.roblox.com/docs/reference/engine/enums/ScreenInsets)
- [ScreenGui](https://create.roblox.com/docs/reference/engine/classes/ScreenGui)
- [Text chat guidelines](https://create.roblox.com/docs/chat/guidelines)
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [DataModel / BindToClose](https://create.roblox.com/docs/reference/engine/classes/DataModel)
- [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp)

## 14. Cross-reference map

- [[Research/Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]
- [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]]
- [[Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard]]
- [[Production/Codex Reliability and Whole-Game Implementation/Codex Start Prompt — AFTERLIFE Whole-Game Source Reconciliation and Implementation]]
- [[Production/Codex Reliability and Whole-Game Implementation/GitHub Source and Open PR Reconciliation Snapshot 2026-12-27]]
- [[Architecture/Ruined Season Shop and Monetization Architecture]]
- [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]
- [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]
- [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]
- [[Production/Ruined Season Shop Catalog Expansion/114-SKU Item Implementation Bible and Codex Manifest]]

**Research status:** primary API and developer documentation reviewed on 27 December 2026. Project controls remain design/implementation requirements until verified against the connected Studio engine, current game branch and runtime tests.

## 15. Additional source precision — policy queries, cache staleness and replication ordering

### PolicyService query scope

The PolicyService API reference documents GetPolicyInfoForPlayerAsync(player) and identifies the exception that a client cannot call it for a non-local Player. A client-side check can query only the local player; the trade coordinator must perform the eligibility query on the server for both participants. Wrap calls in pcall, validate the returned table/field, and fail closed when the result is absent or unavailable. Never accept a client-reported policy boolean.

### DataStore read cache and immediate verification

Roblox documents a default four-second local cache for GetAsync. A normal read immediately after a write can return a stale cached value. For a critical immediate verification read, Roblox documents DataStoreGetOptions.UseCache = false. This does not make separate keys atomic and should not be used to poll aggressively; prefer the committed result returned from the durable mutation and operation ledger. When an ambiguous write must be investigated, ensure the verification read is not accidentally satisfied by stale local cache.

Test: commit or simulate a transaction; read immediately through default GetAsync and cache-bypassed GetAsync; ensure production logic does not treat a cached stale read as proof that the grant/transfer failed or should be replayed.

### Script location and RunContext

Roblox scripts can execute on the server or client according to script type, Explorer location and Script.RunContext. The same source moved to a different DataModel parent can change where it runs or which objects it can access. Codex must inspect Script/LocalScript/ModuleScript type, exact parent path and RunContext before editing, creating or relocating scripts. Verify runtime execution in the intended Edit/Server/Client context; do not infer behavior from file suffix alone.

### Property/attribute replication versus RemoteEvents

Roblox does not guarantee that instance/property/attribute changes replicate to a client in the same order as RemoteEvents. A remote can arrive before an associated property/attribute change is visible. Do not send a RemoteEvent and assume a preceding server attribute write has already replicated.

AFTERLIFE rules:
- Put authoritative state revisions and the safe payload in the same versioned snapshot/notification envelope where practical.
- Client controllers reject stale revisions and reconcile state rather than depending on incidental cross-channel ordering.
- Use WaitForChild and streaming-aware resolution for replicated instances, but do not assume that WaitForChild proves the object's gameplay state is current.
- If attributes are used as client-facing presentation state, treat them as eventually replicated hints; the server snapshot/revision remains the consistency contract.

### Additional test cases

- Client requests PolicyService information for the recipient and is rejected as unable to query a non-local player; server retrieves both parties' policy flags and fails closed if either is unavailable.
- Immediate DataStore GetAsync returns cached prior state after a successful/uncertain write; recovery logic uses a non-cached verification read only where required and never double-applies the operation.
- RemoteEvent notification arrives before the associated replicated attribute/property; client remains correct through revisioned snapshot data.
- A Script with the same code is moved between ServerScriptService, Workspace and a client container with different RunContext; Codex proves the actual runtime side and dependencies before accepting it.

Primary sources: [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService), [DataStore versioning/listing/caching](https://create.roblox.com/docs/cloud-services/data-stores/versioning-listing-and-caching), [Roblox attributes and replication order](https://create.roblox.com/docs/scripting/attributes), and [Script types and locations](https://create.roblox.com/docs/scripting/locations).

## 16. Smoothness, asset loading, profiler evidence and 2027 chat changes

### 16.1 Smoothness is frame-time consistency, not a single FPS number

Roblox MicroProfiler guidance explicitly warns that a high average FPS can hide severe frame-time spikes. For reference:
- 60 FPS budget is approximately 16.67 ms per frame.
- 30 FPS budget is approximately 33.33 ms per frame.
- 120 FPS budget is approximately 8.33 ms per frame.

A game where most frames are fast but one frame periodically stalls for hundreds of milliseconds feels visibly worse than a game with consistent frame times. MicroProfiler's timeline distinguishes script/physics/animation worker work from main render and GPU/visual complexity. Script Profiler can record Client or Server script CPU time. AFTERLIFE acceptance must therefore record frame-time distributions/spikes and server heartbeat, not just average FPS from one screenshot.

Ruined Season profiling scenarios must include:
- 8–12 player target concurrency, full lobby, role reveal, match transitions and all active map effects;
- 5-map streaming boundaries, threat telegraphs, fire/flood/lighting states, objective updates, ragdolls/physics and multiple character animations;
- phone-class CPU/GPU and low memory, not only desktop;
- UI opening/closing, scrolling item grids and high text-scale states;
- high-latency multiplayer and player departure/rejoin.

Use MicroProfiler for frame spikes and Script Profiler in both Client and Server contexts to locate expensive Luau calls. Add debug.profilebegin/profileend labels around known expensive subsystems where the timeline needs project-specific attribution. Do not optimize by disabling essential counterplay information or reducing warning readability.

### 16.2 Asset preload strategy

Roblox streams Workspace objects, meshes, textures and sounds during runtime. ContentProvider:PreloadAsync can preload selected assets, but Creator Hub explicitly recommends preloading only essential assets rather than the entire Workspace. Useful candidates are the loading-screen assets, common UI, and assets required in the starting area. Preloading the entire five-map project can increase loading time/memory and defeat streaming.

AFTERLIFE preload tiers:
- Tier 0 — boot-critical: logo/loading UI, minimal UI fonts/icons and loading-screen audio.
- Tier 1 — first-play critical: lobby environment, selected role-reveal assets, default survivor/threat rigs and initial map region.
- Tier 2 — nearby gameplay: only when the server has selected the map/role or the client approaches a relevant region.
- Tier 3 — distant/rare cosmetics and later encounter assets: streamed or loaded on demand.

The loading screen must have a maximum wait/fallback and never trap a player forever because an optional asset fails. Use ContentProvider callback/status logging; distinguish failed asset IDs from still-loading assets. Do not preload all candidates or all unused maps on every join.

### 16.3 Join API budget and asynchronous readiness

Roblox's Creator Analytics performance guidance identifies the first 60 seconds after join as a critical asset-loading window. Ideally asset delivery is the most-called API; a different service such as inventory, friends or users dominating this window may indicate expensive noncritical calls delaying startup.

AFTERLIFE should:
- keep the minimum actions blocking join to secure identity/profile readiness and lobby admission;
- defer noncritical friend discovery, full shop catalog details, social panels and optional analytics enrichment until after the lobby is responsive;
- batch required price-level lookups where API design permits and avoid repeated duplicate PolicyService calls;
- load the active map/role asset set only after selection, not all five full maps;
- show explicit Loading/Ready/Unavailable states rather than waiting for all optional content.

Do not weaken the purchase or trade policy gate to make loading faster. Separate required policy/profile readiness from optional presentation data.

### 16.4 Responsive UI layout traps

Roblox AutomaticSize expands GuiObjects to fit descendants, and UISizeConstraint can override a layout's sizing behavior. A UI may look correct at one text scale but overflow, clip or oscillate when text scale/localization changes. Codex must inspect interactions among AutomaticSize, UIListLayout/UIGridLayout, AutomaticCanvasSize, UISizeConstraint, AnchorPoint and scrolling.

Required UI stress tests:
- longest item names and descriptions;
- 200% user text scale where supported by current device preferences;
- empty, one-item and 100+ item inventory/shop views;
- dynamic player display names;
- trade offers with maximum allowed line count and quantity widths;
- phone portrait, landscape, tablet, desktop ultrawide and console focus navigation.

Use bounds and intentional wrapping. No unbounded AutomaticSize parent chain or layout feedback loop. Check real safe areas with CoreUISafeInsets.

### 16.5 May 2027 platform-integrated chat and Quick Words readiness

As of 27 December 2026, Roblox's current Chat System Guidelines state that starting in May 2027 platform-integrated chat will be required for all games; they also state that preset phrases players use, especially phrases appearing in chat, must go through Quick Words by May 2027.

This is a future-dated platform dependency, not an already-effective requirement on 27 December 2026. It is nevertheless relevant because AFTERLIFE is being prepared for a later release.

AFTERLIFE decisions:
- World-space ping markers, objective icons and non-text tactical indicators remain separate from chat.
- Do not build custom preset chat or radio phrase lists that would need rework. If the design later includes preset phrases, use the Roblox Quick Words system and current guidelines.
- If player-to-player communication is added, integrate platform-integrated chat/TextChatService and observe privacy, direct-chat permissions, age rules and moderation.
- The player-facing passive trade invite is a one-way system status/action surface, not a conversation feature; do not add free-text response fields.
- Re-check the May 2027 implementation guide at launch because platform settings/API may change before release.

### 16.6 Server Authority model watchlist

Roblox currently labels its Server Authority model as beta. It could be relevant to future high-integrity character physics, prediction, rollback and animation synchronization, but it is a substantial netcode architecture choice. Do not retrofit it into AFTERLIFE as an incidental optimization or mix it with the existing client/server authority model without a separately scoped technical spike.

Any future evaluation must:
- check current beta/availability and place eligibility;
- measure the actual latency/physics problem first;
- identify which character/physics/animation state would become predicted;
- define rollback-safe state mutation and event markers;
- test mobile performance, teleports, respawns, server authority fallback and existing combat/Threat interactions;
- compare against the existing server-authoritative domain services and network-ownership validation.

The safe current baseline remains: server-owned gameplay decisions, validated client input, carefully bounded client prediction for presentation/responsiveness, and no client-reported hit/objective/transaction outcomes.

Primary sources: [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler), [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler), [ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider), [Creator Analytics performance](https://create.roblox.com/docs/production/analytics/performance), [AutomaticSize](https://create.roblox.com/docs/reference/engine/enums/AutomaticSize), [Chat system guidelines](https://create.roblox.com/docs/chat/guidelines), [Quick Words](https://create.roblox.com/docs/chat/quick-words), [Platform-integrated chat](https://create.roblox.com/docs/chat/platform-integrated-chat), and [Server authority model](https://create.roblox.com/docs/projects/server-authority).

## 17. Third-pass cross-place travel, animation replication and matchmaking queue semantics

### 17.1 TeleportInitFailed is per-player and includes retry-ready options

The current TeleportService API signature is:

`TeleportInitFailed(player, teleportResult, errorMessage, placeId, teleportOptions)`

Roblox documents that:
- The event fires when a teleport fails to start or fails at the last moment and leaves the player in the source server.
- For a group teleport, the event fires once for each player who failed.
- The fifth parameter is a new TeleportOptions object populated with the parameters required to retry to the exact same destination. It is not necessarily the same object passed to the original TeleportAsync call.
- If a public group destination was selected, the retry options may include ServerInstanceId so retries go to that already-selected server.
- Roblox's example distinguishes synchronous pcall failure from a later TeleportInitFailed event.

AFTERLIFE requirements:
1. Keep synchronous TeleportAsync pcall failures and asynchronous TeleportInitFailed failures as separate observations tied to the same StartAttemptId/PerPlayerAttemptId.
2. Inspect the event's fifth TeleportOptions parameter. Retrieve only non-secret correlation data from GetTeleportData and preserve the event's retry destination/options; do not rebuild options in a way that silently routes the player to a new public server or new reserved match.
3. Use the event Player plus durable TransferId/StartAttemptId/PerPlayerAttemptId correlation. Process each player's failure independently; a group event does not mean every participant failed.
4. A failed player may only be retried under the approved policy, with the same MatchId/TransferId/ReservedServerId and a new per-player attempt identity. Do not re-teleport already-arrived players or the entire original roster.
5. Event receipt is a transfer signal, not proof that no late arrival can occur. Reconcile arrival and failure monotonically; preserve Pending/Unknown when evidence is incomplete.
6. TeleportAsync accepts at most 50 players per call. AFTERLIFE's V1 roster is below this platform maximum, but validate the bound in any reusable helper.

### 17.2 Reserved destination identifiers must not be conflated

Distinguish these values:
- `ReservedServerId`: developer-created reserved destination identifier, appropriate for the match server route.
- `PrivateServerId`: identifier visible in the destination DataModel; in production it matches the ReservedServerId for a reserved server.
- `JobId`: unique running server instance identifier; it changes if the server restarts.
- `ReservedServerAccessCode`: legacy access-code routing field, deprecated for new routing.
- `VipServerId`: player-purchased VIP server routing, not the Afterlife reserved match field.

Only one private-server routing field may be set in TeleportOptions at a time. Do not place a reserved access code or ReservedServerId in client-visible UI or untrusted TeleportData. Keep the exact durable match routing identity server-owned.

### 17.3 TeleportData is a visible, unencrypted hint

TeleportOptions:SetTeleportData carries non-secure values and is visible to the client. Instances, connections, functions and engine object references are not valid transport values and may be removed. Pass only compact primitive/value/table data.

For Afterlife, the payload may carry non-secret identifiers needed to correlate arrival (for example MatchId, LobbyId, StartAttemptId and a per-player attempt ID), but:
- It is not an admission credential.
- It must not include inventory, currency, private profile data, session lease tokens, durable transfer secrets, or an authorization decision.
- Destination admission always validates the player against the durable MatchRecord/TransferRecord and exact roster, map/version and attempt state.
- Treat missing, duplicated, stale or malformed payload fields as a reconciliation case, not as permission to admit.

### 17.4 Studio teleport test behavior differs from production

Roblox documents the following testing differences:
- Teleport tests in Studio support TeleportAsync, not deprecated Teleport/TeleportPartyAsync/TeleportToPlaceAsync methods.
- In Test mode, JobId and PrivateServerId are always empty, even for private servers.
- In Team Test, every server is considered private; PrivateServerId is not empty even when a teleport targets a public server.
- ReservedServerId and destination PrivateServerId can differ in Team Test. Reuse the original ReservedServerId to route additional players to the same reserved match.
- VIP teleports fail in Team Test because Team Test servers have no owner.
- Studio testing only supports teleporting between places within the same experience (GameId).

Do not use JobId/PrivateServerId emptiness as the sole reserved-server test in Studio. Explicitly label test-mode deviations and include a published, non-production integration test before production verification. Do not mistake a Team Test private server for the production destination routing semantics.

### 17.5 MemoryStoreQueue is an at-least-once, time-bounded work hint

Roblox MemoryStoreQueue details relevant to matchmaking:
- ReadAsync marks items invisible for the queue's invisibility timeout (30 seconds by default); it does not delete them.
- The reader must call RemoveAsync with the returned read identifier after processing.
- If processing or RemoveAsync fails, the item becomes visible again after invisibility timeout; processing can occur more than once.
- Items expire and disappear if their expiration time elapses.
- ReadAsync attempts reads every two seconds while waiting for items; empty polling still consumes request units.
- Queue operations are asynchronous and can fail. A queue item can therefore be delivered repeatedly or expire before processing.

Afterlife matchmaking rules:
1. Queue item is a discovery/work hint, never the authoritative queue membership or match roster.
2. Every item carries stable QueueEntryId, UserId/PartyId, QueueGeneration, eligibility/config version and a compact expiry hint. It does not carry authority to launch or assign a role.
3. The lobby/queue service remains the source of current membership and queue generation. Before cohort lock, verify the exact active generation and current party membership from authoritative state.
4. Use idempotent processing keyed by QueueEntryId + QueueGeneration. Duplicate queue deliveries must not add a player twice, create two cohorts or start two transfers.
5. The service must have a recovery path if a queue item expires or is redelivered; do not drop authoritative queue membership just because the MemoryStore hint disappeared.
6. RemoveAsync is performed only after the durable/authoritative queue transition is complete. If it fails, duplicate delivery is expected and must be harmless.
7. Avoid tight polling; use long wait/controlled polling, bounded backoff and queue/request observability. MemoryStore quota exhaustion must not silently erase queue membership.

### 17.6 Animation replication and track reuse

Current Roblox Animator/Animation documentation establishes:
- Animator must be created on the server and replicated to clients for animation replication.
- If Animator is under a Humanoid or AnimationController in a player's Character, animations started on that player's client can replicate to server and other clients.
- For a non-player character/model, animation tracks must be loaded and started on the server to replicate.
- LoadAnimation always creates a new AnimationTrack; it is not a lookup method. GetTrackByAnimationId returns an already-loaded matching track.
- The Animator must be in Workspace before LoadAnimation can retrieve the AnimationClipProvider.
- The animation event documentation shows GetMarkerReachedSignal use in a LocalScript. AFTERLIFE already correctly limits markers to presentation effects.

AFTERLIFE consequences:
1. Character animation architecture must explicitly distinguish player-owned character tracks from server-controlled NPC/Threat/environment rigs.
2. Warden/Bellman/Breaker and any other server-controlled non-player animated model use a server-created Animator and server-started tracks for replication. A locally-created Animator is not a shared replication solution.
3. Avoid repeated LoadAnimation calls on every state update. Maintain a clip/track cache or use GetTrackByAnimationId for a loaded track; clean up references on rig lifecycle changes.
4. Start loading only after the Animator/model is in Workspace. Asset permission/ownership and rig compatibility must be confirmed separately.
5. Animation markers may trigger only presentation-only footsteps, sound, particles and hand-contact visuals. Server action phase, hitbox timing, damage, stun, objective progress, escape and resource results derive from the authoritative state machine and server time, never from animation marker, marker parameter, client track TimePosition or clip completion.
6. A missing/skipped/duplicated marker, asset load failure, Animator evaluation throttle, character stream-out, respawn or LOD transition must not change gameplay state. Provide stable pose/state fallback.

### 17.7 Streaming model configuration is a Studio place setting

Creator Hub documents Workspace streaming properties as non-scriptable Studio properties. In particular, StreamingEnabled, ModelStreamingBehavior, StreamingIntegrityMode, StreamingMinRadius and StreamingTargetRadius are not runtime configuration switches for Luau.

- Inspect the actual place's Workspace properties in Studio before generating configuration code.
- Roblox recommends ModelStreamingBehavior = Improved for models with BasePart descendants.
- Roblox recommends StreamingIntegrityMode = PauseOutsideLoadedArea to help avoid simulation in regions not yet streamed; Player.GameplayPaused can drive a custom user-facing pause notice.
- StreamingMinRadius defaults to 64 and Roblox recommends keeping that default to preserve low-end scale; only change after profiling justifies it.
- ModelStreamingMode.Atomic guarantees initial descendants stream together. Descendants added after initial replication do not inherit atomic arrival; dynamic objective/effect additions must handle their own replication/stream lifecycle.
- Persistent/PersistentPerPlayer models are exceptional and should be used sparingly.
- A streamed-out instance may be parented to nil, not destroyed; reconnect client listeners on stream-in and clear stale references.

AFTERLIFE implication: map authoring and runtime contracts must define region/streaming boundaries, atomic model groups, dynamic late-added descendants, high-speed movement/teleports, and a readable client pause/fallback. Never assume a client retains every map Instance.

### 17.8 New regression tests

- One player in a 12-person group teleport fails after the initial call returns; event fires for that one player only; others arrive. Only the failed player can be retried.
- Synchronous TeleportAsync pcall error and asynchronous TeleportInitFailed both map to one attempt record without duplicate retry.
- TeleportInitFailed passes a retry-ready TeleportOptions object different from the original. MatchBackend retains exact route and correlation.
- Retry does not accidentally route to a public server, a new reserved instance or a replacement match.
- Studio Test and Team Test verify the documented JobId/PrivateServerId/ReservedServerId deviations; production routing checks are not inferred from Studio-only fields.
- TeleportData with an Instance/reference/secret or forged MatchId never grants admission.
- MemoryStoreQueue item read but not removed is delivered again after invisibility timeout; idempotency prevents duplicate cohort membership.
- MemoryStoreQueue item expires before a worker runs; authoritative queue membership remains discoverable/recoverable.
- Two workers race to process the same QueueEntryId/QueueGeneration; only one durable queue transition/cohort claim occurs.
- NPC Animator created locally fails to replicate; server-created Animator/server-started track replicates to clients.
- Repeated state snapshots do not call LoadAnimation repeatedly or create duplicate tracks.
- Animation marker skipped, duplicated or delayed does not apply damage, change hitbox or complete an objective.
- Atomic model receives new descendants after initial replication; client handles late arrival.
- Player moves outside loaded area and GameplayPaused changes; custom UI responds without changing server match result/phase.

## 18. Third-pass primary source references

- [TeleportService API / TeleportInitFailed](https://create.roblox.com/docs/reference/engine/classes/TeleportService)
- [Teleport between places](https://create.roblox.com/docs/projects/teleport)
- [Teleport to private servers](https://create.roblox.com/docs/projects/teleport-private-servers)
- [TeleportOptions API](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions)
- [MemoryStoreQueue API](https://create.roblox.com/docs/reference/engine/classes/MemoryStoreQueue)
- [MemoryStore queue guide](https://create.roblox.com/docs/cloud-services/memory-stores/queue)
- [Animator API](https://create.roblox.com/docs/reference/engine/classes/Animator)
- [Animation API](https://create.roblox.com/docs/reference/engine/classes/Animation)
- [Animation events](https://create.roblox.com/docs/animation/events)
- [Instance streaming](https://create.roblox.com/docs/workspace/streaming)
- [Streaming techniques](https://create.roblox.com/docs/workspace/streaming/techniques)
- [StreamingIntegrityMode](https://create.roblox.com/docs/reference/engine/enums/StreamingIntegrityMode)
- [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)

**Status:** This is a source-backed design and test clarification. Current live Studio place settings, source changes and runtime behavior still require independent verification.
