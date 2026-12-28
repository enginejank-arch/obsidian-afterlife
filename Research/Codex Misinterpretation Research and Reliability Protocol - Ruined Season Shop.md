# Codex Misinterpretation Research and Reliability Protocol — Ruined Season Shop

**Document ID:** RS-CODEX-RELIABILITY-002  
**Date:** 2026-12-27  
**Status:** Research-informed implementation control specification  
**Scope:** Codex in the Afterlife GitHub repository and connected Roblox Studio MCP session.

## 1. Research basis

Sources:
- OpenAI Codex best practices: https://learn.chatgpt.com/guides/best-practices
- OpenAI Codex prompting guide: https://developers.openai.com/cookbook/examples/codex/codex_prompting_guide
- OpenAI Harness engineering: https://openai.com/index/harness-engineering/
- OpenAI Iterating development workflows with Codex: https://developers.openai.com/cookbook/examples/codex/iterating-development-workflows-with-codex
- OpenAI Run long-horizon tasks with Codex: https://developers.openai.com/blog/run-long-horizon-tasks-with-codex
- OpenAI Rethinking skills and prompts for GPT-6 Astra (2026-09-11): https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra
- Roblox Studio MCP: https://create.roblox.com/docs/studio/mcp
- Roblox Data Stores: https://create.roblox.com/docs/cloud-services/data-stores
- Roblox player data and purchasing: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- Roblox client-server boundary security: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Roblox MarketplaceService reference: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Roblox Studio MCP, DataStore/MemoryStore, remotes, UI constraints, safe areas and performance: [[Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]

Research conclusion: Codex reliability depends on relevant context, bounded tasks, explicit observable outcomes, repository-level instructions, staged plans, real tool feedback and independent verification. One enormous prompt or giant AGENTS.md is not a substitute for a navigable source of truth. A valid patch can implement the wrong behavior when user-visible semantics are ambiguous. MCP is an execution interface, not evidence that the correct place, scripts, assets or live state were inspected.

## 2. Failure modes specific to Ruined Season

### F01 — Context overload and missed constraints
**Cause:** Many long vault docs, one giant prompt and broad build-everything task.
**Symptom:** Variant changes a tell; banner becomes animated; emote runs during match; UI uses another visual system.
**Control:** One short root map plus focused family references; task packets scoped to one phase; hard invariants at top. Avoid duplicating the entire bible into every prompt.
**Proof:** Diff review against per-item invariants and source links.

### F02 — Wrong repository or Studio place
**Cause:** Agent assumes vault branch, game repo and running place are identical.
**Symptom:** Wrong place, branch, DataModel path or stale source copy edited.
**Control:** Read-only preflight records repo, branch, commit, place/universe IDs, active Studio instance ID, DataModel and source-sync mapping.
**Proof:** Before/after evidence records exact target and changed paths.

### F03 — Cosmetic family collapse
**Cause:** All Threat cosmetics treated as one class.
**Symptom:** Tempest/Wildfire receive humanoid avatars; environmental cosmetics fork hazard logic; character cosmetics alter hitboxes or tells.
**Control:** Typed families: SurvivorOutfit, ThreatCharacterPresentation (Warden/Bellman/Breaker), ThreatEnvironmentPresentation (Tempest/Wildfire), LobbyEmote, StaticProfileBanner.
**Proof:** Catalog validator rejects family/Threat mismatch; environmental state-parity tests.

### F04 — Name, placeholder key, ProductId and asset ID conflation
**Cause:** Display name, source row key, CandidateId, DeveloperProductId and asset ID treated as interchangeable.
**Symptom:** Wrong receipt grant; missing key 10/104 shifts rows; key 69 anomaly normalized; key 1 alias becomes display name.
**Control:** Separate immutable fields and authoritative mapping. Preserve all 114 exact IDs. Never infer missing keys. Resolve key 69 and key 1 from Creator Hub/source evidence.
**Proof:** Exhaustive 114-row validator; unique ProductId/CosmeticId; one-to-one verified product mapping; anomaly fixtures.

### F05 — Boolean ownership remains
**Cause:** UI patched but OwnedCosmetics[CosmeticId] = true remains.
**Symptom:** Repeat purchase blocked, copies cannot decrement, trade duplicates, death-loss impossible.
**Control:** Copy-aware quantities and CopyIds with Available, Equipped, MatchReserved, Escrowed, Consumed, RecoveryPending states. Remove AlreadyOwned branches.
**Proof:** Two distinct PurchaseIds yield two copies; replay adds none; one death consumes only one reserved copy.

### F06 — Receipt acknowledgment before durable grant
**Cause:** Prompt-finished callback used as grant authority or receipt marker and inventory credit split unsafely.
**Symptom:** Paid purchase without item or duplicate grants after retries.
**Control:** One authoritative receipt-processing architecture. Inspect current engine support and source before choosing legacy ProcessReceipt or BindReceiptHandler; understand filtered-handler precedence and fallback. Idempotent PurchaseId; durable grant protocol; acknowledge only after durable outcome.
**Proof:** Replay, concurrency, leave, throttle, crash, ambiguous write, profile-not-loaded and cross-server retry tests.

### F07 — Non-atomic cross-profile transfer
**Cause:** Remove from sender then add to recipient using independent writes.
**Symptom:** Item duplication or loss after partial failure.
**Control:** Durable TransferId coordinator, exact escrow, commit decision, idempotent delivery, forward recovery and audit. PlayerDataService remains sole profile writer.
**Proof:** Fault injection after every persistence boundary; no loss/duplication.

### F08 — Countdown mistaken for completion
**Cause:** Client timer reaches zero and UI declares success.
**Symptom:** UI says complete when final validation or persistence failed.
**Control:** Server-owned five-second deadline; final validation at zero; durable coordinator result required before Completed.
**Proof:** Cancel, edit, disconnect, policy/friendship failure, lease conflict and DataStore failure during countdown/commit.

### F09 — Recipient forced into Exchange
**Cause:** Invite opens modal or steals focus.
**Symptom:** Recipient cannot ignore invite or continue play.
**Control:** Passive toast; Later/dismiss preserves pending invite; optional Exchange inbox; explicit Accept opens session. Never force navigation or interrupt active match.
**Proof:** UI test verifies focus, menu, camera and movement before/after invite.

### F10 — Incorrect death-loss trigger
**Cause:** Any character removal, disconnect, round end or environmental event consumes item.
**Symptom:** Copy lost despite survival, escape or disconnect.
**Control:** Only authoritative result with exact MatchId, UserId, CopyId and DeathEventId consumes one reserved copy. Survival returns it. Unknown result remains RecoveryPending; stored copies unaffected.
**Proof:** Death, survival, escape, disconnect, shutdown, tie/abort, duplicate and delayed-result scenarios.

### F11 — Visual similarity confused with gameplay parity
**Cause:** Variant looks close in one screenshot but changes visibility, contrast, cues or perceived reach.
**Symptom:** Cosmetic conceals Threat, resembles hazard, obscures routes or changes threat readability.
**Control:** Base/variant comparisons under actual map lighting, grayscale, gameplay distances, mobile and reduced effects; compare state/tell timelines.
**Proof:** Per-item image evidence and measured visual checks. Environmental variants share identical gameplay state and geometry.

### F12 — Placeholder mistaken for production asset
**Cause:** Arbitrary asset ID, mockup, blank decal, default animation or temporary mesh marked complete.
**Symptom:** Shop loads blank/wrong/unlicensed asset or asset missing in published place.
**Control:** Separate concept art, source project, export, uploaded ID, thumbnail, preview and acceptance. Never guess IDs.
**Proof:** Studio load test in isolated published-like test place and provenance manifest.

### F13 — Happy-path-only UI
**Cause:** Only grid and buy button implemented.
**Symptom:** Missing loading, failure, pending, disabled, stale price, low balance, policy denial, receipt recovery, trade cancellation, gamepad focus and mobile states.
**Control:** State-driven UI contract; explicit state inventory before code.
**Proof:** State coverage matrix, interaction tests and screenshots across devices/input modes.

### F14 — Unsupported platform assumptions
**Cause:** Guessed asset dimensions, rig type, controller, APIs, MCP tool semantics or budgets.
**Symptom:** Wrong exports, missing methods, runtime errors.
**Control:** Inspect actual Studio MCP tool schemas, Creator Hub docs, source and DataModel. Record versions and measured values.
**Proof:** API smoke tests, Luau checks, Studio logs and vertical slice.

### F15 — Unsafe parallelization
**Cause:** Multiple agents edit shared catalog, UI, inventory or remote contracts.
**Symptom:** Schema mismatch, duplicated remotes, lost edits, multiple state owners.
**Control:** Parallelize only isolated assets/research with frozen interfaces. One integration owner controls shared schemas, receipt handler, transfer coordinator and merge.
**Proof:** Contract tests, clean diff and single service registration.

### F16 — Completion claims without evidence
**Cause:** Agent counts config rows or mockups as finished production.
**Symptom:** No real assets, verified IDs, playtests or device evidence.
**Control:** Per-item lifecycle: Concept → DesignApproved → SourceCreated → Exported → Uploaded → StudioVerified → QAValidated → OwnerAccepted → SaleApproved.
**Proof:** Artifact hashes and evidence links per SKU. Never skip states.

### F17 — Documentation drift
**Cause:** Repeated facts across docs change independently.
**Symptom:** Conflicting prices, launch counts, ProductId maps or approval states.
**Control:** SKU crosswalk owns source key/ProductId/proposed price; item bible owns SKU identity/grant/acceptance; family briefs own art; copy policy owns economy; UI system owns interaction; game repo owns implementation truth.
**Proof:** Link/freshness audit and consistency report.

### F18 — Tests mirror implementation instead of user outcome
**Cause:** Assertions validate chosen code shape rather than intended player experience.
**Symptom:** Unit tests pass but player loses item, invite interrupts, or trade lies about completion.
**Control:** Independent scenario fixtures with before/after inventory and visible UI expectations.
**Proof:** Two-client tests and fault injection.

## 3. Codex operating discipline

### Before editing
1. Use Plan mode. Produce phased plan, file list, contracts, unknowns and risks.
2. Read root/nested AGENTS.md. Inspect source repo, branch, place/universe, Studio MCP instance, DataModel, source sync and tests.
3. Treat vault docs as design authority, not proof of current code or assets.
4. Produce read-only reconciliation. No writes until target and conflicts are reported.
5. Freeze scope and acceptance criteria for one phase.

### During implementation
- Use short loops: inspect → propose diff → edit → test → inspect runtime → update evidence → proceed.
- One task per agent, one owner for shared interfaces. Subagents return findings/proposed diffs; do not independently mutate shared files.
- No one-shot generation of 114 assets. Build representative proof per family first.
- Unknowns become blockers with owner decisions; never turn assumptions into facts.
- Inspect MCP tool results. A successful tool call is not proof of correct runtime behavior.
- Test DataStores only in a separate test universe/place and test namespace, never production data.
- Keep CommerceEnabled false and catalog inactive through implementation and QA.

### After each phase
- Run narrow tests, then integration tests.
- Inspect git diff, Studio output, server/client logs and screenshots.
- Independent verifier checks evidence against the spec, not only code.
- Record commit, paths, tests, pass/fail, blockers and next authorized phase.
- Do not claim more than evidence supports.

## 4. Phased build order

0. Read-only preflight and conflict report.
1. Typed catalog and family contract; validate all 114 rows and anomaly keys.
2. Representative asset proof: Survivor outfit, character Threat, environmental Threat, emote, banner.
3. Repeatable copy economy: migration, receipts, quantities, CopyId lifecycle, recovery.
4. Death-loss: match reservation, authoritative result, consume/return/recovery.
5. Gift/trade: friendship/policy, passive invites, revision agreement, server countdown, escrow, recovery.
6. Shop/Inventory/Exchange UI: all states, input modes and devices.
7. Remaining owner-selected item batches; nine proposed concepts stay disabled until selected.
8. Independent verification and release gates.

## 5. Mandatory behavioral tests

| Scenario | Expected invariant |
|---|---|
| Buy same product twice with distinct PurchaseIds | Exactly two new copies |
| Replay same PurchaseId many times | Still one grant |
| Concurrent receipt callbacks | No lost or duplicate copies |
| Survivor survives/escapes | Exact reserved copy returned |
| Survivor dies | Exact reserved copy consumed; stored duplicates untouched |
| Threat controller dies | Only selected reserved Threat presentation consumed |
| Threat disconnects/result unknown | No immediate consumption; RecoveryPending |
| Emote/banner owner dies | Copies unchanged |
| Trade one copy A→B | A -1, B +1, total supply unchanged |
| Crash after one side escrowed | Recovery resolves without loss/duplication |
| Edit offer after one confirmation | Both confirmations reset |
| One player confirms | No countdown |
| Both confirm same revision | Server starts five-second countdown |
| Cancel at 4.9 seconds | No transfer |
| Countdown zero but persistence fails | Completing/RecoveryPending, never Completed |
| Invite received | No forced menu/focus/camera interruption |
| Later/dismiss | Invite remains pending until expiry/decision |
| Policy response missing/failed | Transfer denied, inventories unchanged |
| Product maps to wrong family/grant | Validator fails; SKU disabled |
| Missing key 10/104 | No shifting or fabricated ID |
| Key 69 source is ## | Preserve as unresolved anomaly |
| Key 1 source alias is name | Alias is not display-name authority |

## 6. Stop conditions

Stop and report, do not guess, when:
- Studio MCP points at wrong/ambiguous place.
- Creator Hub ID is not expected Developer Product or maps to another grant.
- Candidate source conflicts with art direction.
- Rig/controller, map-state contract, profile UI geometry or export pipeline is unknown.
- Schema migration cannot be proven safe/rollbackable.
- Policy, friendship, price-level or profile lease check cannot complete.
- Ambiguous persistence could cause loss/duplication.
- Proposed concept lacks owner selection.
- Required QA evidence is unavailable.

## 7. Source-of-truth map

- SKU crosswalk: source key, ProductId, proposed price.
- Item bible: stable identity, family, grant class, per-SKU acceptance.
- Item-by-item detail addendum: candidate visual/animation composition.
- Family briefs: authoritative art constraints.
- Copy policy: receipt, copies, death-loss, gift/trade and recovery.
- UI system: screens, components, accessibility and focus.
- Actual game repo and verified Studio place: implementation truth.
- Creator Hub: ProductId identity, type and live price.
- Evidence and owner approval: production/sale acceptance.

## 8. Completion reporting

Report separate counts for catalog rows validated /114, Creator Hub IDs verified /114, selected concepts /105, extension concepts approved /9, source assets, exports, uploaded IDs, Studio visual QA, gameplay parity, receipt/copy/death/trade tests, production accepted and sale approved. Never compress these into one done percentage.


## 9. Additional researched failure modes and controls

The detailed platform findings and implementation checklists are maintained in [[Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]. The following failure modes are added to the project risk model.

### F19 — Studio MCP edits the wrong place or exceeds intended authority
**Cause:** Agent trusts a display name, stale studio_id, or assumes the open place is the intended test place. Studio MCP can access other places the connected user can open.
**Symptom:** A valid edit lands in the wrong place, a production DataModel is modified during exploration, or a stale Studio identifier targets a different session.
**Control:** Record studio_id, universe/place identity, source repo/branch/commit, source-sync mapping, and environment before writes. Reacquire studio_id after closing/reopening. Use isolated test places and separate approval for publishing/production mutation.
**Proof:** Pre/post target identity in the phase evidence packet and exact changed DataModel paths.

### F20 — Receipt API is oversimplified or double-registered
**Cause:** Agent assumes ProcessReceipt is the only available API or adds BindReceiptHandler without understanding filtering and fallback.
**Symptom:** ProductIds are handled by overlapping callbacks, a filtered handler unexpectedly takes precedence, or receipts fall through to an incomplete legacy handler.
**Control:** Choose one authoritative receipt architecture after inspecting current engine support and source. Document ProductId coverage, filtered/catch-all precedence, fallback behavior, idempotency and one grant owner per ProductId.
**Proof:** Exhaustive catalog-to-handler coverage test; duplicate registration test; replay/concurrency/failure tests.

### F21 — MemoryStore is treated as durable inventory or escrow
**Cause:** Temporary coordination storage is used as the only record of ownership, receipt history, transfer commit, or death-loss recovery.
**Symptom:** Expiration or service interruption erases the only evidence needed to recover a paid item.
**Control:** DataStore-backed durable profile/transaction records own inventory and recovery obligations. MemoryStore may accelerate temporary coordination only.
**Proof:** Expire or remove temporary keys while a transfer is pending; durable recovery must still complete without loss or duplication.

### F22 — Remote delivery order is mistaken for serialized transaction execution
**Cause:** Agent assumes reliable ordered RemoteEvents serialize handler completion.
**Symptom:** Two yielding handlers overlap and mutate the same offer/profile out of order; stale client requests overwrite newer state.
**Control:** Server-side state machine, request IDs, offer revision, idempotent transitions, validation and rate limits. Do not use UnreliableRemoteEvents for ownership or critical state.
**Proof:** Delayed/yielding handler race tests, duplicate requests, out-of-order revisions and disconnect tests.

### F23 — Responsive UI is reduced to UIScale or desktop-only screenshots
**Cause:** Agent scales a fixed layout without safe-area, constraint, preferred text size, focus or input-mode handling.
**Symptom:** Mobile controls are obscured, text becomes unreadable, cards distort, or gamepad users lose focus.
**Control:** CoreUISafeInsets for important interactive UI; layout plus UISizeConstraint/UIAspectRatioConstraint/UITextSizeConstraint; honor PreferredTextSize; explicit keyboard/gamepad focus; device/orientation matrix.
**Proof:** Screenshot and interaction evidence across touch, keyboard/mouse, gamepad, safe-area variants and text-size settings.

### F24 — Smoothness is judged by average FPS or unprofiled visual impression
**Cause:** Agent optimizes by intuition or a single desktop screenshot.
**Symptom:** Frame spikes, replicated server-side visual tweens, oversized remote payloads, memory leaks or mobile-only stalls remain undetected.
**Control:** Profile frame-time consistency with MicroProfiler; capture network data for replication issues; use client-side visual interpolation when server authority is unnecessary; measure actual target devices and sustained lifecycle.
**Proof:** Before/after profiler captures, device matrix, repeated session open/close and round-transition tests, and recorded budgets grounded in measured baselines.

### F25 — Teleport data or client-side travel is treated as authority
**Cause:** Client chooses destination or destination server trusts unvalidated teleport payload.
**Symptom:** Invalid place transition, spoofed arrival, or incorrect match assignment.
**Control:** Server calls TeleportAsync, validates configured destination IDs, and destination server checks arrival against durable backend state. Keep zero PlaceId sentinels blocked until verified IDs exist.
**Proof:** Valid/invalid arrival, failed teleport, reconnect and cross-place recovery scenarios.

## 10. Updated Codex verification requirements

- Treat Studio MCP as privileged access. Verify exact target and environment before mutation.
- Use DataStore for durable ownership, receipt, escrow and recovery state; MemoryStore only for expiring coordination.
- Inspect current receipt API support; do not assume ProcessReceipt-only or register overlapping grant owners.
- Test RemoteEvent handler overlap under yields; use revisions and idempotency rather than message ordering as transaction control.
- Verify CoreUISafeInsets, constraints, PreferredTextSize, and keyboard/gamepad focus.
- Profile consistent frame time and network replication on representative devices; do not invent universal budgets.
- Use server-side TeleportAsync and destination-side validation.


### F26 — Instruction bloat and stale model-specific scaffolding
**Cause:** Old prompts accumulate every project rule, every linked document and repeated instructions into every task; skill descriptions overlap or contradict; a model is forced to read the full project corpus for a small change.
**Symptom:** Context is consumed before implementation, relevant requirements are diluted, the agent selects irrelevant workflows, or a routine edit becomes unnecessarily tentative/slow.
**Control:** Use progressive disclosure. Keep root instructions short and durable; make them a router to focused system docs. Read only the documents needed for the active phase. Require all relevant item/family docs when producing that item, not for unrelated work. Review old instructions after model/tooling changes and remove duplicates or stale rules. Preserve hard invariants and explicit safety boundaries.
**Proof:** Task plan names the specific references used and why; no unrelated docs are bulk-loaded; the final diff is checked against the relevant invariants. For long-horizon work, define completion and continuation boundaries so the agent does not stop after the first partial implementation.

## 11. Updated Codex context strategy

- **Always loaded:** short repository instructions, project goal/non-goals, source-of-truth map, safety invariants, and current phase pointer.
- **Phase loaded:** the specific architecture, schema, UI, map, asset-family, or release documents needed for the active work.
- **Item loaded:** only the canonical candidate record, matching family brief, matching production pack, and relevant acceptance criteria for that item/batch.
- **Verification loaded:** relevant tests, scenario matrix, evidence checklist, and current phase diff.
- Do not require all 105 candidate briefs for a DataStore bug fix, or all persistence documents for a banner illustration task.
- Do not shorten or omit hard requirements merely to save context; link to the authoritative source and load it when the task touches that domain.
- Audit AGENTS.md and prompt files periodically for duplicated, contradictory, stale or model-specific instructions.

## 12. Second-pass Roblox engine and tool edge cases

The authoritative detail and source references are maintained in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]]. Add the following failure classes to the Codex risk model:

### F27 — Receipt callback assumed to retry on a timer
**Cause:** Codex treats NotProcessedYet as a periodic queue or assumes purchase callbacks arrive in order.  
**Symptom:** A receipt remains unresolved longer than expected, later receipt updates overtake earlier ones, or concurrent servers both grant a copy.  
**Control:** One receipt architecture; PurchaseId tombstone and grant in a fenced atomic profile mutation; per-user FIFO; model documented redelivery opportunities; idempotent same-ID recovery.  
**Proof:** Reverse-order, cross-server concurrent callback, acknowledgement-loss and no-timed-redelivery tests.

### F28 — DataStore throttling/unknown outcome treated as a normal retry
**Cause:** Agent ignores queue saturation, per-key throttling, UpdateAsync read+write budget use or unknown write outcomes.  
**Symptom:** A timed-out grant or trade is applied twice, dropped requests disappear, or a tight retry loop makes throttling worse.  
**Control:** Bounded queues, per-key ordering, request-budget telemetry, exponential backoff with jitter, operation fingerprints and explicit Pending/Unavailable states.  
**Proof:** Queue saturation, key throttling and ambiguous commit failure tests.

### F29 — MessagingService/MemoryStore elevated to durable truth
**Cause:** Cross-server event or TTL key is treated as the permanent state of a trade, party or inventory.  
**Symptom:** Notification loss or expiration loses a recovery decision.  
**Control:** DataStore journal/profile is authority; MemoryStore/MessagingService only accelerate discovery/wakeup. Reconcile from durable state.  
**Proof:** Drop messages and expire temp keys while recovery remains pending.

### F30 — ProximityPrompt/Touched/physics event trusted as proof
**Cause:** Client-controlled prompt properties, hold events, ClickDetector or network-owned parts are trusted as authorization.  
**Symptom:** Remote pickups, instant holds, forged hits, false objective progress or physics flings.  
**Control:** Server-validate range, LOS, state, phase, server start time, target, cooldown and resulting physics. Prompt is input only.  
**Proof:** Forged hold events, distance manipulation, client-owned Touched spoof and invalid target tests.

### F31 — Custom trade/radio text becomes an unapproved chat system
**Cause:** A convenience text field or remote-backed message allows players to converse outside TextChatService.  
**Symptom:** Custom DMs/radio/trade notes bypass age limits, privacy, filtering or abuse reporting.  
**Control:** Keep trade UI to fixed status/actions/preset phrases or use TextChatService for genuine player-to-player chat. Filter and server-rate-limit public editable text at the platform-required cadence.  
**Proof:** UI/remote inventory audit for every player-entered string shown to another player.

### F32 — BindToClose platform behavior misunderstood
**Cause:** Agent believes callbacks execute in registration order or believes Roblox allows only one callback.  
**Symptom:** Profile release races with trade/reward drain, or multiple callbacks each assume the full shutdown window.  
**Control:** One project-owned ShutdownCoordinator; shared deadline; ordered drain; bounded waits; unresolved operations retained. Platform callbacks otherwise execute in parallel and the server deadline is 30 seconds.  
**Proof:** Shutdown injection in every transaction phase.

### F33 — Studio MCP bounded search treated as exhaustive
**Cause:** Agent assumes script_search and script_grep return all matches.  
**Symptom:** An uninspected second ProcessReceipt owner, remote listener or duplicate bootstrap remains.  
**Control:** Respect documented 10-script and 50-match caps; repeat narrower searches and inspect the DataModel/source tree. Re-list Studio IDs after place transitions.  
**Proof:** Search evidence records query, result count, caps reached and follow-up searches.

### F34 — PolicyService check runs on client for a non-local player
**Cause:** A client-side PolicyService check is used to validate both participants in a trade.  
**Symptom:** The call fails for the recipient or the client supplies a forged eligibility result.  
**Control:** The server calls GetPolicyInfoForPlayerAsync for both live Player instances, validates both result tables/IsPaidItemTradingAllowed fields, and fails closed on any error. The client may only query its local player and is never the authority.  
**Proof:** Policy query for both players from server context; client attempt to query the other player is rejected; missing/error results block transfer.

### F35 — Cached DataStore read mistaken for durable transaction truth
**Cause:** Codex immediately calls default GetAsync after a write and assumes the cached value is the latest backend state.  
**Symptom:** Recovery treats a committed purchase/trade as absent or replays an already-applied mutation.  
**Control:** Use the mutation's committed result and durable operation ledger first. For a necessary immediate verification read, understand Roblox's default four-second GetAsync cache and use DataStoreGetOptions.UseCache=false where appropriate; do not poll aggressively or assume this creates cross-key atomicity.  
**Proof:** Stale cached read after write, cache-bypassed verification, and ambiguous write recovery tests.

### F36 — Attribute/property replication assumed to precede a RemoteEvent
**Cause:** UI logic expects a server attribute or instance property to be updated whenever a corresponding RemoteEvent arrives.  
**Symptom:** The client sees a notification but renders an older role/phase/inventory state.  
**Control:** Include stable domain revision and safe snapshot in the notification/response; reject stale revisions and reconcile gaps by fetching a fresh snapshot. Attributes are presentation hints, not an ordering contract across replication channels.  
**Proof:** Deliberately reorder property/attribute visibility and remote notifications; client converges to the newest server revision.

### F37 — Script path mistaken for execution context
**Cause:** Agent edits or relocates a Script without checking its class, DataModel location and RunContext.  
**Symptom:** Code silently runs on the wrong side or cannot access the expected services/remotes.  
**Control:** Inspect Script/LocalScript/ModuleScript class, exact parent and RunContext before every creation/relocation. Verify with Studio's correct Edit/Server/Client context.  
**Proof:** DataModel inspection and runtime execution confirm the intended server/client context.


## 12. Five-map manifest and template conformance failure modes

See [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]] before changing map manifests, greybox generation, MapLoader, objective adapters, extraction, or Threat ability definitions.

### F27 — Multiple hard-coded map specifications drift apart
**Cause:** Map content exists independently in YAML, MapManifestCatalog.lua, the Studio generator's embedded map table and the validator's embedded expected table.
**Symptom:** The generator and validator agree with each other but disagree with the canonical YAML. A self-consistent validator falsely appears to prove manifest conformance.
**Confirmed example:** RF_RESTORE_PUBLIC_LIGHTS has a prerequisite in current PR #21 YAML but not in the generator/validator. AF_RESTORE_SAFETY_LIGHTS differs across authorities: the vault-canonical manifest has AF_LOCATE_CONTROL_STATION, while current PR #21 YAML/generator/validator all use an empty dependency.
**Control:** One canonical typed manifest source; deterministic compiler; generator and validator consume the same compiled revision/hash. Add a direct YAML-to-output conformance check.
**Proof:** Change an intentional source dependency and demonstrate that compiler, generated projection and validator all update or fail.

### F28 — Generated ObjectivePoints lack required adapter attributes
**Cause:** Greybox markers are treated as sufficiently authored because they carry ObjectiveId and ObjectiveRegionId.
**Symptom:** ObjectiveInteractionAdapter rejects the marker because ProgressAmount or InteractionCooldownSeconds is absent.
**Control:** Validate the exact runtime marker schema. Keep numeric values TBD until approved; do not invent values to make compilation pass.
**Proof:** Marker fixture passes the adapter's initialization schema check with approved progress/cooldown definitions.

### F29 — Extraction marker identifier is copied from an outdated schema
**Cause:** Builder uses ExtractionId while EscapeCoordinator reads ExtractionMarkerId and InteractionCooldownSeconds.
**Symptom:** EscapeCoordinator rejects the map's extraction markers at initialization.
**Control:** One versioned extraction marker type and a compiler assertion against the exact runtime reader contract.
**Proof:** A generated fixture initializes EscapeCoordinator; malformed/duplicate markers fail with stable reasons.

### F30 — MapManifestCatalog emits an unsupported ObjectiveType
**Cause:** Its node helper defaults to RequiredObjective while ObjectiveService accepts Primary, Secondary, Preparation, FinalEscape or Threat.
**Symptom:** Any ordinary objective created from this projection fails InvalidObjectiveDefinition.
**Control:** Shared enum/schema and compile-time enum validation. Do not wire the projection to runtime until each node emits a valid type and progress schema.
**Proof:** Every compiled objective definition is accepted by ObjectiveService's schema validator; unknown enum values are rejected before Studio load.

### F31 — AbilityId is mistaken for EffectDefinitionId
**Cause:** Map-prefixed ability identities are assumed to match archetype-level effect catalog keys. Warden intel aliases are also different (HF_SCENT_TRACE/HF_ECHO_HOWL versus WARDEN_SCENT_TRACE/WARDEN_ECHO_HOWL).
**Symptom:** Controller services treat intel abilities as effect-backed or reject abilities because their EffectDefinitionId is missing/not in the map effect catalog.
**Control:** Explicit versioned AbilityId → effect definition / intel-action mapping. Every ability must declare phase, region, timing, cooldown, budget/cost, target policy and cleanup.
**Proof:** For every map, enumerate every AbilityId and resolve exactly one valid action type. The compiler fails on unmapped or duplicate bindings.

### F32 — Item requirements are documented but not enforced
**Cause:** ObjectiveInteractionAdapter advances progress from marker attributes without checking/consuming the YAML itemRequirements or applying fallbackPaths.
**Symptom:** A repair objective can progress from its prompt without the required inventory items, or partial item consumption can occur if logic is added as separate check/consume/progress operations.
**Control:** Server-owned atomic objective operation joining inventory consumption and objective progress, with stable OperationId/replay protection and deterministic fallback validation.
**Proof:** No-item, partial-inventory, duplicate request, concurrent request, fallback-source and disconnect/recovery cases.

### F33 — Template folder name depends on branch and stale handoff text
**Cause:** Greybox-authoring MapLoader defaults to RuinedSeasonMaps; runtime-registration MapLoader defaults to AfterlifeMaps; YAML/authoring docs/generator warning do not agree.
**Symptom:** A valid-looking authored model exists but MapLoader reports MapTemplatesMissing.
**Control:** One canonical template-folder constant/versioned build config across branch integration, manifests, authoring contract and tests.
**Proof:** A test uses the canonical default and loads the correct non-prototype fixture; alternate folder names fail clearly.

### F34 — Branch-local integration is mistaken for combined runtime
**Cause:** Codex sees full MatchPlace composition on one feature branch and greybox tools/client/shop changes on another, then assumes both are present on the checked-out branch.
**Symptom:** Startup or source references missing services, or map content is authored against a runtime composition that is absent from the integration branch.
**Control:** Record exact branch/head per file group; reconcile branches into one integration line and inspect actual MatchPlaceBootstrap before implementation. Do not rely on branch names, PR descriptions or earlier snapshots.
**Proof:** Branch compare plus a complete dependency/startup graph from the selected integration head; Luau/Studio startup evidence required.

## 13. Map-task context loading

When a task touches maps, load:
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Development Intelligence/Deep Research - Five-Map Source Branch Reconciliation and Runtime Readiness]]
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- The one map's YAML manifest/specification, corresponding controller bible, MapLoader contract, and relevant source adapter.
Do not load all shop cosmetics or unrelated asset packs for a map-only code task.

### F38 — Smoothness measured by average FPS instead of frame-time spikes
**Cause:** Agent uses a single FPS number or desktop screenshot as proof of performance.  
**Symptom:** Periodic stutters from scripts, physics, animation, rendering or loading remain invisible in the report.  
**Control:** Record MicroProfiler frame-time distribution/spikes and Script Profiler data in Client and Server contexts on representative devices and full-concurrency scenarios.  
**Proof:** Repeatable profiler capture during map effects, match transition, UI scroll and high-player load; compare against explicit frame-time budget.

### F39 — PreloadAsync called on the entire game
**Cause:** Agent preloads Workspace or all five maps to remove visible pop-in.  
**Symptom:** Long join, high memory use, blocked loading screen and worsened low-end device experience.  
**Control:** Tiered preload only for boot-critical, starting-area and selected role/map assets; stream or load optional/distant assets as required. Add maximum loading timeout and asset-failure fallback.  
**Proof:** Join-time API/asset telemetry and memory/frame-time comparison on low-end devices.

### F40 — Custom preset chat ignores May 2027 platform requirements
**Cause:** Agent creates a custom radio/quick-phrase system instead of Roblox Quick Words/platform-integrated chat.  
**Symptom:** Communication surface needs rework or becomes non-compliant after platform requirements change.  
**Control:** World-space pings remain non-chat. For preset phrases, re-check Quick Words rules; for conversation, use TextChatService/platform-integrated chat. Recheck current May 2027 requirements before release.  
**Proof:** Communication-surface inventory and current policy review before publication.

### F41 — AutomaticSize/layout constraints produce fragile responsive UI
**Cause:** Agent uses deep AutomaticSize nesting, ignores UISizeConstraint interaction with layout, or tests one viewport only.  
**Symptom:** Text clipping, layout growth loops, scrolling mismatch, or unusable trade/shop panels at larger text scale.  
**Control:** Bound size, design long/short content states, use correct AutomaticCanvasSize, UISizeConstraint and layout ownership, test actual viewport/safe areas and large text.  
**Proof:** Device matrix with long names, maximum offers, empty lists and large text.

### F42 — Join sequence blocked by noncritical service calls
**Cause:** Agent eagerly loads friends, full inventory/shop, price/policy, analytics and all map assets before showing a responsive lobby.  
**Symptom:** Delayed first interaction and more non-asset API calls than asset delivery in first-minute analytics.  
**Control:** Gate only on required profile/security/admission; defer noncritical details and load only selected map/role assets. Do not weaken mandatory policy gates.  
**Proof:** First-60-second API call distribution, join-ready latency and asset load timing.


## 14. Additional compiler/build and branch-integration failure modes

See [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]].

### F35 — MapVersion is mistaken for a complete content version pin
**Cause:** Codex sees MapCatalog's nine-field version bundle but only checks the template MapVersion attribute.
**Symptom:** A template with the expected MapVersion but stale objective/item/resource/recipe/shelter/ability/accessibility catalogs is accepted as the same map revision.
**Control:** Require MapLoader to compare every field from MapCatalog.GetVersionBundle against its template/server-side release identity before clone/admission; retain the complete accepted bundle in map context and match snapshot.
**Proof:** Mutate each template bundle field separately while MapVersion remains equal; all mismatches must fail before a loaded map context exists.

### F36 — Prototype TBDs are either blocking all greybox work or silently promoted
**Cause:** One permissive/strict switch is used for every build, or Codex replaces unresolved numbers with guessed placeholders.
**Symptom:** Either greybox authoring cannot proceed, or provisional progress/cooldown/yield/layout data is mistaken for production tuning.
**Control:** One compiler with separate Prototype and Production modes. Prototype emits Workspace-only PrototypeOnly=true, RuntimeReady=false assets and preserves unresolved fields; Production rejects all required TBDs and unapproved data. Neither compiler mode can set RuntimeReady=true.
**Proof:** Prototype succeeds with documented unresolved fields and remains unloadable; Production rejects the same inputs with stable structured diagnostics.

### F37 — A frozen generated catalog is assumed deeply immutable
**Cause:** Codex calls table.freeze only on the root table and assumes child tables/arrays are locked.
**Symptom:** A consumer mutates nested objective/resource/ability definitions and changes shared runtime configuration.
**Control:** Generate recursive deepFreeze or return defensive deep copies; add nested mutation tests for all generated tables.
**Proof:** Mutation of the outer catalog and every nested map/objective/ability/array fails or changes only an isolated deep copy.

### F38 — Branch PR mergeability is mistaken for integrated source compatibility
**Cause:** Codex assumes all changes exist in one branch because separate PRs say mergeable.
**Symptom:** Duplicate/conflicting MapLoader, generator, validator and MapTemplateAuthoringContract edits are lost or the gameplay bootstrap from another branch is missing.
**Control:** Inspect PR base/head, changed filenames and exact overlap; record the integrated base and resolve overlapping files deliberately. PR #14 and PR #16 are open draft PRs on different bases and overlap in six map files.
**Proof:** One selected integration branch has the full composed runtime graph and one set of generated authoring contracts; compare it to the intended base and verify each overlapping file.

### F39 — No CI/build gate is mistaken for passing validation
**Cause:** Codex sees test.project.json or a successful GitHub commit and assumes the compiler/schema/test checks ran.
**Symptom:** YAML changes or generated code drift reach a branch without parser/schema checks, deterministic rebuilds, Luau/Rojo builds or Studio evidence.
**Control:** Verify workflow files and actual run status for the exact commit. Current inspected source has no .github/workflows directory and no manifest compiler/test suite. Reconcile the README testing-policy statement with the existing test.project.json/test sources before adding CI.
**Proof:** A workflow run attached to the exact commit records all configured non-deployment build gates; Studio TestService remains separately evidenced by actual Studio output.

### F40 — Provisional greybox coordinates become final map tuning
**Cause:** Coordinates and blockout geometry stay embedded in the generator while the YAML leaves them TBD.
**Symptom:** Codex treats the generator's hardcoded region positions, paths or landmark categories as approved gameplay geometry/travel balance.
**Control:** Move provisional spatial layout into per-map GreyboxLayoutProfiles, versioned against the source manifest digest and marked PrototypeOnly. Keep final approved dimensions/coordinates in the proper production authoring authority.
**Proof:** Generated prototypes record GreyboxRevision and input manifest digest; no profile can be accepted as production MapVersion or RuntimeReady evidence.

### F41 — Full manifest digest is written into replicated attributes
**Cause:** Codex stores a full 64-character SHA-256 directly on a replicated Instance attribute.
**Symptom:** In Roblox's documented server-authority attribute replication model, string attribute values over 50 characters do not replicate as expected.
**Control:** Keep full digests in server-only generated data/lock records. Use only an approved short revision token for any model attribute, and verify whether the experience uses that server-authority attribute model before applying its limit as a universal rule.
**Proof:** Full hash is validated server-side; replicated attributes remain within documented model constraints and are not used as sole integrity evidence.

### F42 — Server-only gameplay definitions are replicated to solve client UI needs
**Cause:** Codex places the compiled manifest in ReplicatedStorage so all client scripts can easily read it.
**Symptom:** Private item requirements, fallbacks, controller tuning or internal map metadata become client-visible and may be treated as authority.
**Control:** Keep full compiled manifest server-only. Expose a deliberately minimal, versioned public snapshot through the established server-to-client protocol; clients never decide objectives, resources, role abilities, extraction or match outcomes.
**Proof:** Client-facing snapshots contain only approved display state; server services remain authoritative for all mutation/validation.


### F43 — Environmental controller is loaded as an embodied Threat
**Cause:** Codex sees the five-map catalog but uses a MapLoader from the greybox-authoring branch that requires ThreatSpawn and unconditionally places a Threat rig. The same branch uses `EnvironmentalSystem`, while the runtime-registration branch expects `EnvironmentController`.
**Symptom:** Forgotten Valley/Tempest or Cinderline Ridge/Wildfire is treated as a physical monster, rejected for missing ThreatSpawn or starts with an invalid controller anchor/mode.
**Control:** Canonical code enum `EnvironmentController` + `EmbodiedHunter`, explicit YAML enum normalization, mode-conditional template schema, and only place a physical Threat for EmbodiedHunter. Reconcile MapCatalog, MapLoader, DisasterControllerService and authoring contract together.
**Proof:** Positive/negative template fixtures for all five maps; assert two environmental maps require ControllerAnchor and have no ThreatSpawn; assert three monster maps require ThreatSpawn and have no ControllerAnchor; assert no physical Threat placement occurs for environmental mode.


### F44 — Branch-relative compatibility status is treated as canonical map data
**Cause:** Codex treats `currentMapLoaderRecognizesMapId`, `expectedTemplateFolder` or `manifestCompilerImplemented` as immutable design fields inside each map YAML.
**Symptom:** Stale "current" values, per-map template-folder drift or a compatibility report that describes the wrong branch.
**Control:** Move compatibility status to a report stamped with exact source repo/branch/commit and inspection time. Keep template folder as one project-level configuration. Compute unresolved field paths from typed values, not free-form `unresolvedRequiredValues` prose.
**Proof:** A branch-only code change updates the compatibility report but does not alter the canonical gameplay manifest digest.

### F45 — Readiness-only test is mistaken for positive loader validation
**Cause:** Codex sees MapLoaderRuntimeReadinessTest passing while all MapCatalog entries are RuntimeReady=false and MapLoader rejects before inspecting the template.
**Symptom:** Incorrect controller spawn rules, marker schemas or template bundle mismatches remain undetected.
**Control:** Keep fail-closed test and add injected/fake catalog positive fixtures for EmbodiedHunter and EnvironmentController, full version-bundle mismatch tests and marker/controller adapter tests.
**Proof:** Tests reach the template-validation and placement branches with valid approved fixtures, plus reject each corrupted field separately.

### F43 — Group teleport callback treated as one aggregate failure
**Cause:** Agent assumes one TeleportInitFailed event represents the full group or ignores the retry-ready fifth TeleportOptions parameter.  
**Symptom:** Successful arrivals are retried, one failed player is lost, or retries silently route to a different server.  
**Control:** Handle one event per failed Player; distinguish synchronous pcall failure from asynchronous event failure; correlate exact per-player attempt and inspect the provided retry options. Retry only the failed player under approved policy, preserving match/transfer/reserved-server identity.  
**Proof:** Partial group arrival test with one player failing, event-supplied retry options, and no duplicate/replacement match.

### F44 — Studio reserved-server identity mistaken for production behavior
**Cause:** Codex uses JobId or PrivateServerId presence as its sole environment check in Studio Test/Team Test.  
**Symptom:** A Studio-only private-server value is mistaken for a real production reservation or the wrong ID is reused for additional players.  
**Control:** Distinguish ReservedServerId, destination PrivateServerId, JobId, ReservedServerAccessCode and VipServerId. Explicitly account for Test/Team Test differences; production routing needs a separate verification environment.  
**Proof:** Test and Team Test behavior table plus non-production published integration evidence.

### F45 — MemoryStoreQueue assumed to process exactly once
**Cause:** Agent treats ReadAsync as destructive dequeue or assumes RemoveAsync always succeeds.  
**Symptom:** Duplicate queue processing creates two cohort memberships or an expired item silently loses a player.  
**Control:** MemoryStoreQueue items are invisible during a bounded visibility timeout, must be explicitly removed, can reappear after failure, and can expire. Process idempotently by QueueEntryId + QueueGeneration and reconcile against authoritative queue membership.  
**Proof:** Duplicate worker, failed removal, invisibility timeout and item-expiry scenarios.

### F46 — NPC animations do not replicate or create duplicate tracks
**Cause:** Animator is created locally, NPC tracks are played only on a client, or LoadAnimation is called for every state update.  
**Symptom:** Other clients see a frozen Threat, track counts grow, or old rig connections affect respawns.  
**Control:** Server-create and replicate Animator; load/start non-player rig tracks on server; cache/reuse tracks; load after Workspace parenting; clean up by rig generation. Markers remain presentation-only.  
**Proof:** Two-client NPC replication, repeated state update, marker omission/duplication and rig lifecycle tests.


### F46 — Similar ability names are treated as implemented effects
**Cause:** Codex assumes every manifest AbilityId maps to a similarly named effect key, even where only an archetype effect exists or an ability concept has no matching implementation.
**Symptom:** A controller definition is created with the wrong EffectDefinitionId, or a service rejects initialization because the effect key is not in the map's catalog.
**Control:** Approved versioned AbilityCatalog with explicit AbilityId -> action kind / EffectDefinitionId mapping, timing, phase, region, cost/budget, counterplay and cleanup. No string-prefix guessing. Fail compilation for unresolved/ambiguous abilities.
**Proof:** All 21 map ability IDs have a unique approved action record and resolve to a real implementation or explicitly typed intel action.

### F47 — EnvironmentController role is considered complete because the panel appears
**Cause:** Codex treats ControllerAnchor validation and a fixed HUD panel as sufficient controller experience.
**Symptom:** Threat player has no defined spawn/staging, camera, world awareness, character visibility or result transition; ControllerAnchor is required/stored but not operationally consumed.
**Control:** Owner-approved remote strategy console, map-overview operator or in-world command-station policy. Implement matching spawn/staging, camera, UI, streaming, role, rejoin and cleanup contracts.
**Proof:** Tempest/Wildfire controller player has a deliberate, accessible and testable experience; no physical monster Threat is created.

### F48 — Server-disabled ProximityPrompt is trusted to suppress the callback
**Cause:** Codex assumes ProximityPrompt.Enabled=false blocks exploit-triggered server events.
**Symptom:** Callback can be triggered despite server-disabled prompt state; any missing independent domain gate may permit progress.
**Control:** In the server Triggered callback, verify server prompt.Enabled, exact marker/map ownership, player role/state/phase, server distance/LOS and rate limit before domain mutation. If prompt is intentionally always enabled, document and prove the independent domain gate.
**Proof:** Trigger a disabled prompt event from a client; it must never advance objectives or consume items.

### F49 — Fixed interaction marker is allowed to become client-owned/movable
**Cause:** Codex checks player-to-marker range but does not ensure the target marker cannot be moved by client network ownership.
**Symptom:** An unanchored prompt parent can be moved next to the player and satisfy range checks.
**Control:** Anchor fixed objective/extraction markers in production templates or apply explicit server network ownership and independent movement validation. Validate this in compiler/template validator.
**Proof:** Client cannot move a critical interaction marker to the character; distance checks reject all unauthorized movement.


F48/F49 apply to both ObjectiveInteractionAdapter objective markers and EscapeCoordinator extraction markers. Codex must not fix only ObjectiveInteractionAdapter. Both Triggered callbacks must check the server-side prompt.Enabled property, exact active-map marker identity and server-owned target integrity. Both ObjectivePoint and ExtractionPoint BaseParts must be anchored or have an explicit server-authority movement policy validated by the template validator.


### F50 — Effect asset dependencies are discovered only after first ability use
**Cause:** Codex treats a non-empty HazardZones folder/RegionVolume as proof that the effect has all required objects.
**Symptom:** Controller/ability initialization appears to work, but MapHazardService rejects the first application because the effect handler cannot find HazardWarnings, FloodSurface, WindEffects, RootSnareTraps or another required descendant.
**Control:** Versioned EffectAssetContract keyed by EffectDefinitionId; exact required descendant/class/count/attribute/provenance/anchoring/cleanup validation before RuntimeReady. Greybox output may carry labeled nonfunctional placeholders only.
**Proof:** Missing and empty assets fail template validation; all effect warnings/active/clear cycles pass on approved fixtures.

### F51 — Fire spread reuses player route topology
**Cause:** Codex assumes ConnectedRegions for wildfire can be copied from the normal traversal route links.
**Symptom:** Fire jumps across walls or fails to spread through fuel corridors because player traversal and fire propagation are not the same network.
**Control:** Dedicated versioned WildfireRegionSet with FuelLoad, SpreadDelaySeconds, ConnectedRegions, firebreak and fuel-consumed policy. Validate every neighbor ID independently from Routes.
**Proof:** Deterministic spread graph tests include firebreaks, consumed fuel, no-fuel regions, invalid neighbors, expiry and match cleanup.

### F47 — AssetPrivacy treated as universal asset permission
**Cause:** Agent assumes enabling Asset Privacy controls audio, animation, models, packages and MeshParts, or that older assets become restricted retroactively.  
**Symptom:** Assets work in the uploader's Studio but fail for the published experience, or assets are unintentionally Open Use.  
**Control:** Audit each exact asset type and permission workflow. Asset Privacy creation defaults apply only to newly created Images, Decals and Meshes; other asset types have separate access controls. Track dependency closure and exact target UniverseId.  
**Proof:** Restricted dependency test in an isolated universe, output error and successful authorized runtime load; asset-type and universe audit.

### F48 — Production asset grant performed during experimentation
**Cause:** Agent grants a Restricted asset to the live production game simply to test runtime loading.  
**Symptom:** An effectively irreversible game-level access grant is made without release authorization.  
**Control:** Validate first in an isolated development universe. Game-level Restricted asset grants are permanent; require owner approval before production UniverseId permission.  
**Proof:** Permission change log includes target universe, asset, owner approval and runtime evidence.

### F49 — Mesh visual geometry mistaken for collision truth
**Cause:** Agent chooses PreciseConvexDecomposition or uses the visible mesh as the only collision shape without testing.  
**Symptom:** Invisible snag points, blocked routes, false cover, missed collisions or severe physics cost.  
**Control:** Render and collision geometry are separate; inspect collision visualization, use validated helper proxies for complex critical geometry, select CollisionFidelity from gameplay and performance evidence. Precise is not exact and has highest cost.  
**Proof:** Traversal with actual player rig, collision captures and target-device physics profile for all route-critical meshes.

### F50 — Script writes MeshPart.MeshId directly
**Cause:** Codex assumes MeshId is an ordinary writable property.  
**Symptom:** Runtime code fails security/property access or an asset build pipeline cannot create the intended mesh.  
**Control:** MeshPart.MeshId is not script-writable; use imported Studio assets or the documented AssetService mesh creation/ApplyMesh workflow with error handling.  
**Proof:** Static scan rejects MeshId assignments; actual import/create/load path is verified.

### F51 — Creator Store asset brings unreviewed embedded scripts or restricted children
**Cause:** Agent inserts a composite model based only on its thumbnail and leaves included scripts/dependencies active.  
**Symptom:** Unintended code executes, missing child assets fail, or a redistributed composite violates asset restrictions.  
**Control:** Inspect every included script and dependency; disable unreviewed scripts; record creator, rights, and child asset permission closure.  
**Proof:** Asset Explorer audit, script review and successful target-universe dependency load.


### F52 — VFX handler is mistaken for a complete gameplay hazard
**Cause:** Codex assumes enabling emitters, playing sounds, toggling lights or moving a flood surface fully implements a named hazard.
**Symptom:** Pressure front has no wind behavior, smoke wall has no visibility consequence, structural shock has no collapse/damage, or wildfire has no heat/burn consequence despite the ability being marked implemented.
**Control:** Per-ability GameplayConsequenceContract with server-authoritative effects, warning/counterplay, safety constraints, duration, cleanup and accessible cues. VFX are one presentation layer, not a substitute for gameplay state.
**Proof:** Server-observed gameplay consequence and counterplay pass independently of visual/sound cues; cleanup restores all domain/physics state.

### F53 — FirebreakActive is set by progress or assumed to be implemented
**Cause:** Codex notices WildfireSpreadService checks FirebreakActive and assumes CR_ESTABLISH_FIREBREAK or a client marker writes it.
**Symptom:** The objective completes but wildfire still spreads; or an untrusted client can mark a region fireproof.
**Control:** Server-owned Firebreak/Buildable transaction service atomically validates placement and resource consumption, then owns the region state used by both spread and SpotIgnition checks. Objective progress is downstream of a committed firebreak action when the design requires one.
**Proof:** Valid placement stops spread and rejects ignition; no-kit/invalid-region/duplicate/concurrent/failure/cleanup cases preserve both inventory and region state.


### F54 — Firebreak clearance objective is conflated with deployable barrier
**Cause:** Codex sees CR_ESTABLISH_FIREBREAK, BUILDABLE_FIREBREAK_BARRIER and FirebreakActive and treats them as one operation.
**Symptom:** Completing an objective silently places a barrier, consumes a proposed BarrierKit instead of the YAML's Wood + RepairKit, or marks an entire region fireproof without an authored clearance area.
**Control:** Model FirebreakClearance and FirebreakBarrier separately. The required objective is a cleared-ground/water/tool operation with the YAML costs; the barrier is a separate proposed Buildable/Kit/Recipe unless explicitly merged by owner decision. One authoritative FirebreakRegionState defines which connected spread edges/regions are blocked.
**Proof:** Required clearance works without barrier-kit substitution; optional barrier placement has its own atomic kit/footprint/cleanup behavior; wildfire ignition and spread query the same committed region state.

### F55 — Water suppression item is valid in the catalog but unobtainable in the map
**Cause:** Codex resolves ITEM_WATER_CANISTER or ITEM_FIRE_SUPPRESSION_KIT in SharedCatalog and assumes that makes it available to players.
**Symptom:** SpotFire counterplay says “use water/suppression,” but no Cinderline resource output/refill path grants the required item.
**Control:** Validate complete acquisition closure: resource node output, deterministic fallback, refill interaction and capacity/cost policy. Current Cinderline nodes do not list the proposed water/suppression items.
**Proof:** One Survivor can obtain/replenish suppression through the documented map path even when one supply node is unavailable, and the action changes authoritative hazard state without duplication/loss.

### F52 — Animation Editor Save mistaken for published asset
**Cause:** Agent treats local Animation Editor Save/KeyframeSequence as a cloud animation asset and inserts a guessed/named ID into scripts.  
**Symptom:** Runtime AnimationId is absent/invalid or the group-owned game cannot load an animation published under the wrong creator.  
**Control:** Distinguish local Save from Export/Publish. Only the cloud-published animation asset ID enters the registry. For group-owned experience, choose the group in Creator. Verify rig/permission and runtime load.  
**Proof:** ServerStorage/AnimSaves is inspected; cloud asset ID and Creator owner are verified; two-client playback loads in the correct experience.

### F53 — Generic mesh ceiling mistaken for avatar-item budget or project target
**Cause:** Codex applies the generic 20,000-triangle mesh ceiling to avatar body/accessory items or designs every Mesh to approach the maximum.  
**Symptom:** An avatar asset exceeds its own separate class-specific budget or low-end device performance is poor despite being below the generic ceiling.  
**Control:** Classify GameOnlyMeshPart, InExperienceAccessory, AvatarMarketplaceBody or AvatarMarketplaceAccessory first. Apply the exact matching current Creator Hub spec. Treat 20,000 as an individual general-mesh ceiling, not a recommended target; project budget remains measurement-led.  
**Proof:** Asset class recorded, applicable spec captured, triangle count and device profile reviewed.

### F54 — FBX animation export contains multiple clips that are silently lost
**Cause:** Agent assumes one mesh/FBX export carries all animation tracks.  
**Symptom:** Only one animation clip imports or publishes, while the registry lists several.  
**Control:** One animation track per FBX mesh/model export; export separate clips separately and maintain one registry/permission record per asset.  
**Proof:** Export manifest maps every intended clip to its own imported and published asset ID.

### F55 — Restricted archived asset remains in live dependency graph
**Cause:** Agent archives an asset to retire it without checking models/packages/places that still reference it.  
**Symptom:** An in-use image, mesh, animation or audio dependency stops loading in the experience.  
**Control:** Asset archive is not a simple lifecycle status. Search source, packages, map templates and Creator Dashboard references; migrate all dependencies first, validate no production reference remains, then archive only with approval.  
**Proof:** Dependency graph, reference scan, replacement runtime tests and archive approval.

### F56 — Package update drift or broken AutoUpdate
**Cause:** Agent changes a package copy or updates a package without inspecting child diffs and PackageLink/AutoUpdate state.  
**Symptom:** Five maps silently acquire collision, pivots, attachments, textures or scripts that differ; modified copies stop receiving AutoUpdate.  
**Control:** Record package owner/version/PackageLink/AutoUpdate/local modification. Review child diff and dependency permissions; update one development map, run collision/streaming/LOD regression, then promote intentionally. Package ownership transfer is not supported; create under the intended owner/group.  
**Proof:** Before/after package version, PackageLink/AutoUpdate state, child diff and affected map acceptance evidence.

### F57 — Rig export violates Roblox skinned-mesh constraints
**Cause:** Agent imports mesh with non-frozen transforms, too many bone influences, Root weights or wrong root origin.  
**Symptom:** Distortion, animation deformation errors, upload rejection or inconsistent runtime rig behavior.  
**Control:** Freeze bone/joint transforms (scale 1, rotation 0), root at origin, max four influences per vertex and no Root-joint weights. Validate the exact asset class and rig with representative animations.  
**Proof:** Export validation report and in-Studio deformation tests across approved clips.


### F56 — ObjectivePoint passes existence validation but is bound to the wrong objective/region
**Cause:** Validator checks only that ObjectiveId and RegionId exist somewhere in the map, rather than proving the point matches its unique interaction/objective/region tuple.
**Symptom:** A firebreak, ridge-route, evacuation, rescue or beacon prompt advances the water-pump objective at the water-tank region. The IDs all exist, so simple referential checks pass.
**Confirmed draft example:** PR #21 Cinderline manifest declares six different ObjectivePoint IDs but assigns all six to CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK. Its generator has the intended objective-to-region table, while its validator checks existence rather than exact tuple equality.
**Control:** Generate one canonical point contract from the interaction records. Require exactly one point for each interaction, exact ObjectiveId/RegionId/WorldInstanceId association, correct role/phase/item rule, and no orphan or duplicate references. Validator expected values must come from the compiled manifest.
**Proof:** Mutate any point to a different valid objective or valid region; semantic validation must fail even though every referenced ID still exists.

### F57 — Draft controller proposal is represented as implemented UI
**Cause:** Codex reads the Disaster Controller Strategic Command Deck proposal and reports ControllerAnchor camera, HUD and bounded navigation as complete.
**Symptom:** Tempest/Wildfire player still has no implemented camera, UI payload, input handling, reset/rejoin or cleanup despite a design proposal.
**Control:** Label the PR #21 command deck as proposed only. Track owner approval, code implementation and Studio verification as separate gates.
**Proof:** Exact client source, server payload and Studio device tests exist for the approved design before the controller experience is marked implemented.


**F56 scope update:** the confirmed PR #21 defect is not Cinderline-only. Full comparison finds 15 of 30 points wrong: five each in RookeryFairgrounds, AshglassFoundry and CinderlineRidge. HollowForest and ForgottenValley are correct. Codex must audit all five point tables and add exact tuple validation; do not fix only the first reported map.


### F58 — Optional objective dependency is dropped by duplicated generator/validator tables
**Cause:** Codex treats the generator's embedded objective table as the canonical graph and copies that table into validator expectations.
**Symptom:** Rookery Public Lights can become available without its YAML-declared RF_RESTORE_FAIR_POWER prerequisite. Ashglass is a different cross-authority issue: current PR #21 YAML/generator/validator all use no prerequisite, while the vault-canonical manifest still requires AF_LOCATE_CONTROL_STATION. The validator agrees with the generator and reports no mismatch.
**Control:** Generate the code projection and validation expectations from the same canonical normalized manifest, then independently compare generated dependency tuples to the source manifest. Optional objectives preserve their dependencies; they simply do not gate extraction.
**Proof:** For Rookery, removing the YAML prerequisite from generated projection must fail conformance. For Ashglass, compilation must report the source-authority discrepancy until the canonical design decision is resolved; after approval, all three artifacts must agree.

### F59 — Approved solo objective threshold is left as TBD
**Cause:** Codex treats RequiredPlayers as a balance number and leaves it unresolved alongside RequiredProgress.
**Symptom:** Required objective completion may demand more than one contributor or remain uninitializable in a 1v1 match.
**Control:** Encode RequiredPlayers=1 for every required V1 objective. Keep RequiredProgress/cooldowns/costs as TBD until separately approved.
**Proof:** A one-Survivor sequential objective-graph test confirms every required objective accepts one contributor and does not wait for a second Survivor.

### F67 — AssetService partial nested upload blindly retried
**Cause:** Agent treats CreatePlatformContentAsync as atomic/idempotent and automatically repeats a failed model publish.  
**Symptom:** Child mesh/image assets remain from the first attempt and are uploaded again, creating orphaned or duplicated dependencies.  
**Control:** Track caller-generated PublishOperationId and immutable source hash; capture exact error fields; reconcile creator inventory/root/dependency references before any retry. RateLimited can occur after some child assets publish while the root is not uploaded.  
**Proof:** Fault injection/controlled rate-limit run shows partial child assets reconciled and no duplicate retry; retry policy is manually authorized.

### F68 — UploadFailed treated as definitive failure
**Cause:** Agent ignores Structured Error Retryable semantics or retries after an uncertain status timeout.  
**Symptom:** Backend may have accepted the upload, but the repeated call creates another root asset.  
**Control:** UploadFailed.Retryable=false means the backend may have accepted; inspect Creator Inventory/asset state first. Even Retryable=true requires nested-child reconciliation. Capture Code, Message, Reason, RetryAfter and Retryable.  
**Proof:** Unknown outcome and nested upload failure scenarios produce no blind retry and a complete asset operation ledger.

### F69 — Root Content URI mistaken for completed Studio integration
**Cause:** Agent assumes CreatePlatformContentAsync rewrites the original DataModel instance and returns every nested asset ID.  
**Symptom:** Uploaded model points at published child assets while the source place still references local EditableMesh/EditableImage content; child dependencies are omitted from the ledger.  
**Control:** API works on a copy and returns only root Content. Preserve the version-pinned root URI; inspect uploaded root and enumerate nested dependency closure; update original references as a separate reviewed edit.  
**Proof:** Reopened published root, verified child IDs/versions, and Studio DataModel references explicitly show the approved pinned Content.

### F70 — Derived-data warning ignored on an otherwise successful upload
**Cause:** Agent treats a returned root Content as complete and ignores skipped hidden-surface, texture-pack, WrapDeformer or other derived data warnings.  
**Symptom:** Model appears uploaded but a required surface/rig/derived representation is missing or degraded.  
**Control:** Capture the full Studio Output and review each skipped derived-data warning. Essential missing derived data blocks acceptance even if root Content exists.  
**Proof:** Expected derived-data list reconciles with uploaded asset and runtime appearance; no unresolved essential warning.

### F71 — Generated R15 animation assumed compatible with every rig
**Cause:** Agent uses generate_animation output on R6, Advanced R15, custom rig, skinned character or environmental Threat.  
**Symptom:** Wrong limbs, stretching, unsupported animation playback or humanoid motion assigned to Tempest/Wildfire.  
**Control:** Current generator produces standard R15 humanoid animations (up to 10 seconds) or converts R6 to R15; no direct Advanced R15/custom/non-humanoid support. Confirm exact rig and use other authoring for unsupported targets.  
**Proof:** Rig identity captured; actual supported rig preview and two-client runtime playback pass; environment Threats use environment presentation only.

### F72 — Studio Assistant edit-time changes mistaken for runtime logic
**Cause:** Agent prompts "make this light switch off during blackout" without stating edit-time asset change versus runtime event behavior.  
**Symptom:** Studio changes current light property once, but no server-owned blackout system controls it during a match.  
**Control:** Classify each request as authored Studio-time content or runtime system behavior. For runtime behavior, implement a server-authoritative state/event contract and client presentation; for edit-time content, avoid adding unnecessary scripts.  
**Proof:** Edit-mode result and Play-mode behavior tested separately; required state owner and server/client path are named.

### F73 — Version-pinned Content URI mistaken for a version branch
**Cause:** Agent passes a version-pinned Content URI as UpdateTarget and assumes the URI's version selects a historical base or creates a branch.  
**Symptom:** The API uses only the asset ID (ignores the version query) and writes a new version into the asset's existing version line.  
**Control:** Treat UpdateTarget as an asset-ID target, not a version-fork or rollback mechanism. Verify target ownership/edit permission, supported asset type/context and current asset history before update. Preserve previous Content/version URI in the release ledger.  
**Proof:** UpdateTarget test with a versioned URI confirms target asset ID and newly returned version are recorded; no mistaken fork is claimed.

### F74 — AudioTextToSpeech misused as the authored sound library importer
**Cause:** Agent sees AssetType.Audio in CreatePlatformContentAsync and assumes arbitrary WAV/OGG/MP3 cues can be uploaded through this method.  
**Symptom:** Unsupported object/type/context, low TTS quota or invalid asset provenance replaces the actual sound import workflow.  
**Control:** Current CreatePlatformContentAsync Audio input is Studio-only AudioTextToSpeech, not a raw audio file importer; Open Cloud Luau task context is unsupported. Use the documented audio import route for authored recordings and keep any TTS use separately owner-approved.  
**Proof:** Audio source path/import route, actual AudioId, rights/moderation/permission and playback are verified independently.

### F75 — Generated R15 avatar treated as the approved AFTERLIFE character rig
**Cause:** Agent generates an R15 avatar from a prompt and assumes it can replace the established block-proportioned survivor or embodied Threat rig.  
**Symptom:** Rig proportions, body parts, scale, accessories, movement, hitbox, animation or role silhouette no longer match contracts.  
**Control:** generate_avatar outputs a rigged/animatable R15 candidate, not an approved project rig. Inspect exact rig hierarchy, scale, proportions, attachments, skinning, animation and collision on the approved gameplay character. Preserve block-proportioned art direction and server authority.  
**Proof:** Owner-approved rig comparison, asset/rig compatibility matrix and Studio replication/appearance evidence before integration.


### F60 — A design dependency is silently removed during manifest-branch migration
**Cause:** Codex treats a newer PR manifest as automatically superseding the vault-canonical specification without recording an approved design change.
**Symptom:** Ashglass Safety Lights loses its AF_LOCATE_CONTROL_STATION prerequisite because PR #21 changed the optional dependency to empty, while the vault canonical manifest still retains the edge. A local generator/validator pair passes because both copy the newer value.
**Control:** Compare every design revision against the vault-canonical dossier/manifests and record the owner-approved migration/change decision. Optional dependencies are still gameplay semantics. Do not infer that a PR branch's change is approved because its generator and validator agree.
**Proof:** A cross-authority change log identifies the prior and new dependency, approved rationale and migrated source hashes before the compiler accepts the new graph.


### F69 — Luau projection compiler is described as a YAML manifest compiler
**Cause:** Codex sees a module named MapManifestCompiler and assumes the five design YAML files are parsed, schema-validated and hashed.
**Symptom:** YAML point/interaction corrections never reach MapManifestCatalog; the Luau catalog diverges while the compiler reports its own table is valid.
**Control:** Record actual compiler input and provenance. PR #35/40 MapManifestCompiler reads MapManifestCatalog.Get(mapId), not YAML. Build a host-side YAML pipeline and make Luau projection generated from its normalized IR.
**Proof:** Change a YAML-only ObjectiveId/RegionId and demonstrate the generated Luau/output digest changes; a direct edit to a generated file fails drift checks.

### F70 — TrustedInteractionAdapter is considered integrated because the module exists
**Cause:** Codex sees TrustedInteractionAdapter.lua and a readiness gate entry and assumes gameplay interactions use it.
**Symptom:** MatchService still initializes legacy ObjectiveInteractionAdapter; the compiler supplies no manifest.Interactions; item requirements/fallbacks are not enforced through one atomic operation.
**Control:** Require compiled Interactions, exact PointId/InteractionId/ObjectiveId/RegionId binding, actual dependency injection into MatchService and an atomic objective/item transaction.
**Proof:** MatchService composition graph shows the adapter instance initialized for the match; malformed/missing interactions fail before admission; required items are consumed exactly once with idempotent rollback tests.

### F71 — ThreatService module presence is mistaken for an active Threat runtime
**Cause:** MatchPlaceReadinessGate checks that ThreatService/ThreatAbilityCatalog modules exist and Codex treats that as service composition.
**Symptom:** MatchService still uses MonsterControllerService/DisasterControllerService, MatchPlaceBootstrap never constructs ThreatService, and no concrete AbilityRuntime exists.
**Control:** Verify constructor dependencies, event/request wiring, per-match initialize, Start, Destroy and shutdown ownership. Implement the six-method AbilityRuntime adapter and route approved effects to actual domain owners.
**Proof:** A live 1v1 match sends an ability request through ThreatService, receives a real server telegraph/effect result, and cleans up through match shutdown; unit tests with fake runtime do not satisfy this gate.

### F72 — Generic EFFECT_AbilityId is treated as a real effect handler
**Cause:** Codex assumes ThreatAbilityCatalog's generated `EFFECT_<AbilityId>` identifier resolves to a registered Monster/Disaster/Combat effect.
**Symptom:** The catalog appears to contain 21 entries but effect runtime cannot find a concrete handler or target asset.
**Control:** Explicit one-to-one approved EffectDefinitionId mapping to a real effect owner/catalog, plus EffectAssetContract and GameplayConsequenceContract. Do not infer by prefix or similar wording.
**Proof:** Every enabled ability resolves through the concrete AbilityRuntime to one versioned server effect handler and its authored target assets.

### F73 — Wildfire region data is assumed to come from the generic hazard catalog
**Cause:** Codex sees three Cinderline FuelRegion/Firebreak records in MapManifestCatalog and assumes this supplies WildfireSpreadService.
**Symptom:** Service initialization rejects world HazardZones instances because FuelLoad, SpreadDelaySeconds or ConnectedRegions are missing; FirebreakActive catalog field is never applied to an actual region state.
**Control:** Separate versioned WildfireRegionSet and compile/apply it to the exact map template instances. Use one authoritative FirebreakRegionState writer; ordinary player routes are not fire spread adjacency.
**Proof:** Every Cinderline hazard region passes spread schema; every neighbor resolves; firebreak clearance changes the same server-owned region state consumed by spread and ignition.


### F74 — Extraction marker placement inferred from last region in an array
**Cause:** Codex uses `map.regions[#map.regions]` or another array-order convention instead of the explicit extraction RegionId.
**Symptom:** Forgotten Valley's extraction marker is placed in FV_UNDERGROUND_SHELTER instead of FV_MOUNTAIN_EVAC_ROUTE. Ashglass PR #21 manifest/builder use AF_BREAK_ROOM_SHELTER while the canonical dossier specifies AF_SHIPPING_BAY.
**Control:** Compile explicit ExtractionRegionId from the canonical map authority. The generator uses only that field; validator checks marker ID/region/world instance/readiness objective tuple. Ordered arrays are not semantic data.
**Proof:** Mutating ExtractionRegionId to another valid region or reordering the Regions array does not change generated placement; invalid manifest region fails compilation.


### F75 — Readiness gate checks ModuleScript presence but is treated as composition proof
**Cause:** Codex sees MatchPlaceReadinessGate enumerate required module names and assumes those services are constructed, initialized and started.
**Symptom:** MatchPlaceBootstrap passes module presence checks but still only constructs backend/profile/monetization/arrival/shutdown services; MatchService/MatchRuntimeService/MapLoader/ObjectiveService/ThreatService/AbilityRuntime are not part of the active composition.
**Control:** Verify actual constructor calls, dependency injection, per-match Initialize, Start/request-event bindings and reverse cleanup from the selected bootstrap. Gate module presence is a precondition, not a wiring test.
**Proof:** An integration test traces actual service instances from bootstrap to one live match and confirms initialization, request flow and shutdown; source-only FindFirstChild checks are insufficient.

### F76 — TrustedInteractionAdapter membership/distance checks are mistaken for immovable target authority
**Cause:** Codex assumes that requiring a target instance beneath the active map model and checking server-observed range prevents target manipulation.
**Symptom:** A client-owned unanchored target part may be moved near a player, affecting range/LOS-based interaction validation.
**Control:** Require fixed ObjectivePoint/ExtractionPoint/TrustedInteraction targets to be anchored, or use an explicit server network-ownership and movement-validation policy. The newer TrustedInteractionAdapter has stronger request, role/phase, active-map, distance, LOS, rate-limit and idempotency checks; preserve these while adding target physics integrity and the missing manifest point crosswalk.
**Proof:** Client cannot move an unanchored interaction target into range; server rejects the request or production template validation blocks the target before match admission.

### F77 — ProximityPrompt security findings are incorrectly applied to a non-prompt request adapter
**Cause:** Codex treats TrustedInteractionAdapter as a ProximityPrompt.Triggered callback and adds a prompt.Enabled check to a path that has no prompt instance.
**Symptom:** Wrong security patch or false claim that the legacy ProximityPrompt callbacks have been secured by the new request adapter.
**Control:** Keep the paths distinct. TrustedInteractionAdapter validates its request envelope/TargetStableId and active map instance. ObjectiveInteractionAdapter and EscapeCoordinator are the older ProximityPrompt paths; their callbacks need server-side prompt.Enabled validation plus independent match/role/phase/distance/LOS checks.
**Proof:** Tests separately exercise request-envelope attacks and prompt-trigger attacks; neither test suite is used as a substitute for the other.


### F78 — Server ability orchestration is mistaken for a complete controller UI
**Cause:** Codex sees ThreatService request/status/snapshot methods and assumes the Threat HUD receives live transitions.
**Symptom:** No Threat-specific client controller or RemoteEvent publisher exists in the inspected PR #40 branch; telegraph/effect/recovery state has no connected live client delivery path. A panel mock can exist without authoritative transition updates.
**Control:** Define one server-to-client snapshot/transition contract with match/MapVersion/request identity, event/revision ordering, stale-event rejection and recovery polling. Implement and compose the RemoteEvent bridge and Threat client controller; keep domain success server-authoritative.
**Proof:** Real 1v1 ability request drives telegraph and committed result to client in correct revision order; reconnect/poll recovery restores current state; no client can claim effect success from local animation.


### F79 — Related PR branches are treated as one integrated source tree
**Cause:** Codex sees PR #46, #50, #53 and #54 discuss MatchPlace/interaction/readiness and assumes their changes all coexist.
**Symptom:** Runtime code references modules absent from the selected branch, tests validate a separate base, or PR #54 marker attributes are used with PR #35 compiler data without a migration.
**Control:** Record exact PR number, base/head SHA and changed files for each subsystem. PR #46 extends PR #40; PR #50 is documentation only on PR #46; PR #53 uses a separate base; PR #54 is based on main. Build one intentional integration branch and prove each dependency is present.
**Proof:** One merged/integration commit contains the complete composition graph, schema, adapter and test mappings; source SHA comparison proves no required module came only from another branch.

### F80 — Required-item interaction is considered implemented because InventoryService exists
**Cause:** Codex sees PR #54 InventoryService atomic transactions and assumes the objective prompt adapter consumes required items.
**Symptom:** ObjectiveInteractionAdapter explicitly rejects markers containing AfterlifeRequiredItemId with RequiredItemAdapterNotIntegrated; InventoryService is not injected, and objective progress remains a separate call.
**Control:** Preserve PR #54's fail-closed rejection and anchored/prompt/rate-limit checks, then add an owner-approved transaction coordinator that atomically commits item consumption and ObjectiveService progress under one OperationId/revision/failure policy. Do not add a separate HasItem check followed by unrelated consume/progress calls.
**Proof:** Required-item interaction succeeds only after a single coordinated transaction; duplicate, concurrent, insufficient-item, objective-failure and disconnect cases leave inventory and objective state consistent.


**F80 precision update:** PR #54's InventoryService transaction is internally atomic for inventory only; ObjectiveService progress is independently owned. Merely calling the inventory transaction and ObjectiveService.UpdateProgress in sequence does not create a cross-domain atomic commit. Require one coordinator with shared OperationId and prepare/commit ownership or a documented durable saga/reconciliation mechanism, including interruption and compensation. PR #54 does not add an integration test for that cross-domain transaction.


### F81 — Transaction service port is mistaken for a composed gameplay adapter
**Cause:** Codex sees PR #25 Inventory/Resource/Crafting/Shelter/TrustedInteraction modules and assumes live match interactions use them.
**Symptom:** MatchService/MatchPlaceBootstrap still use legacy ObjectiveInteractionAdapter; compiled manifest has no Interactions; item requirements/fallbacks remain unenforced.
**Control:** Verify exact MatchService constructor dependencies, adapter initialization, target registry, inventory/resource/crafting/shelter domain owners and bootstrap startup. The PR #24–27 stack does not change MatchPlaceBootstrap. Required-item objective progress needs a separate coordinated transaction.
**Proof:** One match invokes the compiled trusted interaction, resource/craft/shelter and item transaction path through actual service instances; all operations clean up with match destruction.

### F82 — MatchRuntimeService admission fixes are mistaken for a running MatchPlace
**Cause:** Codex sees PR #46/#51 MatchRuntimeService and retry scheduler and assumes players are admitted through them.
**Symptom:** PlayerRemoving race and retry behavior are implemented in source, but MatchPlaceBootstrap does not construct or start MatchRuntimeService.
**Control:** Treat service logic, composition and Studio execution as separate gates. PR #51's tests do not close the bootstrap dependency graph.
**Proof:** One integrated bootstrap starts all consumers before MatchArrivalService admission; departure during InitializeMatch is reconciled before StartMatch in a live test.

### F83 — Threat disconnect retry fix is assumed tested because source is corrected
**Cause:** Codex sees PR #52's idempotency marker reordered after policy validation.
**Symptom:** Transient policy errors, invalid outcomes or duplicate PlayerRemoving calls remain untested; the fix can regress without a targeted test.
**Control:** Add tests for policy throw, nil/invalid outcome, transient retry success, duplicate event, phase resolution and cleanup. PR #52 changes MatchService only and adds no test file.
**Proof:** Exact branch test run demonstrates retry is possible after failure and disconnect resolution commits once.

### F84 — Identity parity test is mistaken for manifest parity
**Cause:** Codex sees PR #33 MapManifestCatalogIdentityTest and reports all five manifests aligned.
**Symptom:** Only MapId/Pillar/SurvivalPillar/ThreatArchetypeId/ControllerMode match; objective/interaction/extraction/catalog fields remain stale or absent.
**Control:** Label identity parity narrowly. Add full field-level YAML/compiled IR/template/point/asset crosswalk tests.
**Proof:** A valid-but-wrong ObjectiveId, RegionId, ExtractionRegionId or ability mapping fails the full manifest conformance check.
