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
- Roblox Studio MCP: https://create.roblox.com/docs/studio/mcp
- Roblox Data Stores: https://create.roblox.com/docs/cloud-services/data-stores
- Roblox player data and purchasing: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- Roblox client-server security: https://create.roblox.com/docs/scripting/security/client-server-security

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
**Control:** One server-owned ProcessReceipt owner; idempotent PurchaseId; durable grant protocol; acknowledge only after durable outcome.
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
