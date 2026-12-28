# Ruined Season — AI Coding Reliability and Roblox Studio MCP Execution Protocol

**Document ID:** RS-ENG-AI-RELIABILITY-001  
**Date:** 2026-12-27  
**Status:** Research-backed Codex operating protocol; application to the live Studio place not yet executed  
**Authority:** Supports the [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]] and [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]. It does not supersede owner decisions, source contracts or release gates.

**Paste-ready Codex start directive:** [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Roblox Studio MCP Copy Economy and Exchange]].

## 1. Executive conclusion

AI coding agents can produce useful repository changes, but long, stateful, cross-system tasks fail at the boundaries between planning, tool execution, shared state, persistence, visual runtime behavior and verification. A prompt that describes the desired feature is not an adequate implementation contract.

The risk is especially high for Ruined Season's paid copy/trade/death-loss system because it crosses:
- Roblox Developer Product receipts and PurchaseId idempotency;
- versioned player-profile migration and ordered persistence;
- copy inventory, equip reservation, death-loss and recovery;
- two-player invitations, offers and consent;
- PolicyService and regional-price eligibility;
- a multi-profile transfer coordinator;
- shop/Exchange UI, notifications and gameplay HUD;
- mobile, gamepad and keyboard/mouse input;
- Roblox Studio MCP edits and multiplayer playtesting.

The operating rule is therefore: **make each state transition explicit, make the source owner explicit, make every mutation replayable, and make completion depend on independent evidence.** Do not interpret code generation, a successful MCP edit, or an agent's statement that work is finished as proof of correctness.

## 2. What current research says agents commonly struggle with

### 2.1 Tool invocation and action ordering

A 2026 synthesis of 27 benchmark/taxonomy/audit papers covering 19 benchmarks groups agent limitations into six clusters: tool/parameter errors, planning and constraint satisfaction, long-horizon degradation, multi-agent coordination, safety/security under adversarial or underspecified conditions, and measurement validity. It reports that failure modes compound nonlinearly as task length increases. Strong isolated subtasks do not guarantee end-to-end success.

A separate 2026 coding-agent trajectory analysis reports three recurring failure patterns across 3,908 execution trajectories from 18 coding agents: **failure-to-act**, **out-of-order actions**, and **false termination**. The practical translation is that a tool may exist but never be called; dependent steps may be attempted in parallel or in the wrong order; or the agent may report completion before its output has passed the necessary checks.

Ruined Season controls:
- Every Codex phase states its exact inputs, allowed actions, output artifact and exit gate.
- Never run a schema migration before the copy model, compatibility rules and rollback are reviewed.
- Never start UI integration against an unstable server protocol.
- Never mark a workstream complete because an agent wrote a script or says "done".
- A dependent task starts only after the prior artifact is committed and independently inspected.

### 2.2 Repository context and stale assumptions

A 2026 technical monograph on operating reliable coding agents treats task quality, execution environment, retrieval, memory/state management, permissions, verification and observability as a dependency chain. It emphasizes that weakness in one layer can invalidate all later results. It also recommends consolidating accepted requirements and keeping execution observations separately identifiable, rather than relying on a long conversation to preserve authority.

Ruined Season controls:
- Before editing, Codex must inspect the current GitHub branch, open PRs, branch head, Studio place, place/universe identity, Rojo mapping and live DataModel.
- It must read the canonical policy, architecture, copy policy, trade state machine, shop handoff and current source modules.
- It must record which branch/file/line evidence establishes each finding.
- It must stop when source and vault disagree; the vault is policy authority, the game repo is implementation authority, and neither substitutes for inspecting the active Studio place.
- It must write accepted decisions into the canonical spec and keep test output/diff evidence in the execution report.

### 2.3 State-machine and distributed-system reasoning

A trade is not a button handler. It is a state machine that spans two independently persisted player profiles and one durable transfer coordinator. Roblox explicitly warns that trade race conditions can duplicate items if a player leaves while the receiver's save succeeds but the sender's save fails. Roblox recommends validating all data, transaction-like patterns and error/rollback handling.

Roblox DataStore guidance adds constraints that coding agents often omit:
- keep changes that must be atomic together in one key where practical;
- process retries in order per key;
- an unknown write outcome does not prove the write failed;
- use UpdateAsync for writes dependent on current shared data;
- bounded backoff and recovery are required.

Ruined Season controls:
- Use one authoritative state owner for each domain.
- A TransferId and immutable offer fingerprint are required.
- Escrow is required before the one-way commit decision.
- Before commit decision, recovery may release reservations; after commit decision, recovery must complete forward delivery.
- A timeout or disconnect never proves that a mutation did not commit.
- All retries query/reuse the same operation identity rather than creating a new operation.

### 2.4 Unbounded product repeatability versus finite persistence

A common implementation error is to translate “repeatable purchase” into “store one permanent object per copy in one profile table.” Roblox DataStore values have a documented maximum size of 4 MiB per key and per-key read/write throughput quotas. Roblox recommends one or a few keys per player when data fits, splitting into a small number of deterministic keys when access patterns or size limits require it, and keeping values that must change atomically together in the same key. MemoryStore is temporary/ephemeral, not durable inventory storage.

Ruined Season controls:
- Available copies are fungible stacks: compact non-negative AvailableCounts by CosmeticId.
- Materialize a CopyId/ReservationId only for the bounded active set that is equipped, match-reserved or otherwise individually stateful.
- A purchase receipt increments one stack unit and records durable PurchaseId idempotency. Do not store an unbounded CopyId array or raw purchase event history in the main profile.
- Trade moves a bounded quantity of a CosmeticId using TransferId/offer-line idempotency and a durable transfer coordinator.
- Receipt idempotency cannot be sacrificed for storage compactness. Design deterministic receipt-ledger partitioning, rollovers, and an intent/apply/confirm saga if writes span keys. Never assume cross-key atomicity.
- Establish storage warning thresholds and test near the 4 MiB boundary, key throughput throttling, partition rollover, ambiguous writes, replay and recovery before activating repeatable purchases.
- Unlimited in-game repeat purchases means no arbitrary business-rule cap or AlreadyOwned blocker; it does not mean that platform storage is mathematically infinite.

Official references: Roblox [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices), [DataStore limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits), and [MemoryStore](https://create.roblox.com/docs/cloud-services/memory-stores).

### 2.4 Client/server and policy security

Roblox instructs developers to treat client-originated data as untrusted. Remote requests must validate type, structure, permissions, context, quantity, range and rate limits. The Roblox security documentation specifically describes NaN/infinity, malformed tables, remote spam and trading race conditions as risks. Developer Product grants must be processed through ProcessReceipt, not a client purchase-finished event.

Ruined Season controls:
- Clients submit bounded intent only: InviteId, SessionId, OfferRevision, CosmeticId and quantity.
- Server derives real users, friendship, item CopyIds, ownership, policy, price levels and final transfer state.
- Client buttons and timers are presentation only; they do not grant, reserve, transfer or consume a copy.
- Missing policy/price-level responses fail closed for transfers.
- The server validates before and after the five-second countdown.

### 2.5 UI and visual smoothness

AI-generated UI can be syntactically correct while being difficult to use: overlapping frames, unsafe-area clipping, inaccessible touch targets, missing controller focus, inconsistent text scale, stale snapshots, forced modal interruptions, or success animations that run before the server confirms the operation. These failures require inspecting the running experience, not just reading LocalScripts.

Ruined Season controls:
- Implement screens as projections of revisioned server snapshots.
- Use one shared UI design system, not independently styled feature panels.
- Test actual phone/tablet/desktop aspect ratios, touch/gamepad/keyboard input switching and safe areas.
- A pending trade invite never opens or focuses a menu automatically.
- The five-second countdown is synchronized using `Workspace:GetServerTimeNow()` for presentation, while the server alone owns the commit deadline.
- Capture screenshots for static layout and video only where transition timing/synchronization cannot be judged from still images.

### 2.6 False completion and benchmark overconfidence

A 2026 reliability monograph distinguishes a candidate artifact (patch, branch, response or claim) from accepted completion: acceptance should be triggered by independent evidence. OpenAI's 2025 evaluation note also warns that SWE-bench Verified results were affected by benchmark contamination; performance on a known benchmark should not be treated as a guarantee of real-world development ability.

Ruined Season controls:
- The producer cannot be the only verifier for high-risk receipt, inventory, trade, death-loss or UI state transitions.
- Tests must include negative paths, concurrency and recovery, not just happy paths.
- Studio console output, actual two-client playtests, screenshots/video, source diffs and persistent-state assertions are evidence; an explanatory summary is not.
- Report NOT RUN for any test, device, place or platform state not actually verified.

### 2.7 Parallel-agent/swarm failure

Parallel workers can repeat the same shallow diagnosis, conflict on shared files, or produce correct candidate work that the aggregator drops. The 2026 reliability literature cautions that "multi-agent" is not a meaningful label unless delegation occurs, outputs are consumed, conflicts are reconciled and the final result is independently checked.

Ruined Season controls:
- One integration owner edits shared service APIs, profile schema, catalog and trade coordinator.
- Parallel reviewers get non-overlapping read-only audit tasks or isolated branch/file ownership.
- Do not let multiple agents concurrently edit PlayerDataService, MonetizationService, ShopService, the profile schema or the same UI controller.
- Every delegated task returns changed files, source line evidence, tests, unresolved questions and exact commit.
- A verifier must compare the merged behavior against the canonical state machine and retain important dissenting findings rather than majority-voting them away.

## 3. Current Ruined Season source reality — mandatory preflight

The inspected Afterlife game branch is `feature/ruined-season-junction-shop-area-sync` (branch head inspected: `bcfa87a236f6a97bf798f9ee6ca4305e53c44c42`). The relevant shop source still contains a pass-based, Boolean-ownership model:
- `PlayerDataService.lua` stores `OwnedCosmetics[CosmeticId] = true` and equips by CosmeticId.
- `ShopService.lua` is GamePassCatalog/PassId oriented and blocks an already-owned cosmetic.
- `MonetizationService.lua` has one ProcessReceipt owner but also contains GamePass ownership verification.
- `MonetizationCatalog.lua` has `CommerceEnabled = false`, empty DeveloperProducts and empty GamePasses.
- No CopyId inventory, transfer coordinator, invitation inbox, trade offer state machine, countdown or death-loss source implementation was found in that inspected branch.

Therefore this feature is **not a small UI update**. It requires a profile schema migration, service/API changes, a durable transfer state machine and a cross-device UX implementation. Codex must refresh branch heads and inspect Studio before assuming this snapshot is still current.

## 4. Roblox Studio MCP: verified capability and safe operating procedure

Roblox documents a built-in Studio MCP server using stdio. The documentation lists script reading/search, multi-edit, DataModel hierarchy inspection, instance inspection, Luau execution, output inspection, screenshots/video capture, playtesting, player-input simulation, character navigation, asset search/insertion and specialized explore/playtest subagents. Every call targets an explicit `studio_id`; agents should enumerate Studio instances and re-enumerate after a place closes/reopens.

### 4.1 Connection and workspace preflight

1. Use the latest Roblox Studio and a Codex client that supports the local Studio MCP server (Roblox documents Codex CLI quick connect).
2. In Studio: Assistant → Manage MCP Servers → enable **Studio as MCP server**; connect Codex using Quick Connect or the documented local stdio configuration.
3. Confirm the Studio MCP connection indicator is green.
4. Call `list_roblox_studios`; select the exact Studio instance and retain its `studio_id`.
5. Call `get_studio_state` and `search_game_tree`; confirm the intended experience, place, edit/play mode and DataModel paths.
6. Save a versioned local place copy / recovery checkpoint before any destructive edits. Do not edit a live production place as the first target.
7. Read all current shop, monetization, profile, UI, remotes, bootstraps and Rojo mappings. Capture baseline screenshots and console output.
8. Never publish, upload assets or change live Creator Hub settings without separate explicit authorization.

### 4.2 Tool sequence

Use the Studio tools in dependency order:
- **Inspect:** `list_roblox_studios`, `get_studio_state`, `search_game_tree`, `inspect_instance`, `script_search`, `script_grep`, `script_read`.
- **Plan:** write a file/instance ownership matrix, API contract, migration plan, test matrix and rollback route before edits.
- **Edit:** use `multi_edit` on one coherent bounded change; never target stale paths or assume a previous Studio session's studio_id remains valid.
- **Static runtime checks:** use `execute_luau` in the explicit Edit/Server/Client DataModel context as appropriate; inspect full output and errors.
- **Playtest:** use `start_stop_play`; inspect `get_console_output`; capture `screen_capture`; simulate touch-independent keyboard/mouse/gamepad inputs through the supported input tools; use a second client for two-party flows.
- **Motion check:** use short video capture only for countdown synchronization, notification motion, modal transitions, or other timing defects that screenshots cannot reveal.
- **Closeout:** re-read changed scripts, inspect final DataModel hierarchy, capture final screens, and report actual test results and remaining gaps.

### 4.3 Codex permissions and side-effect boundary

MCP can directly edit place DataModels and scripts and execute Luau in Studio. Treat it as a consequential write tool:
- read the target before every edit;
- make the smallest practical edit batch;
- preserve an undo/rollback checkpoint;
- inspect each tool result;
- stop on unexpected hierarchy, branch, place or source mismatch;
- do not assume MCP edits were saved, published or deployed unless the corresponding tool/output proves that operation;
- do not confuse local Studio runtime verification with published live-experience verification.

## 5. Implementation protocol for smooth, stateful features

### Phase 0 — Baseline and authority
- Refresh GitHub branch, PR and source hashes.
- Inspect Studio place and map actual DataModel to Rojo and source paths.
- Establish one owner for every mutable state domain.
- Reconcile conflicts between current source and vault spec before edits.

### Phase 1 — Contracts and invariants
Write the state machine and invariants before code. For trade:
- Available copies are aggregated by CosmeticId; each active CopyId/ReservationId has exactly one owner and one lifecycle state;
- a copy cannot be equipped, match-reserved and trade-escrowed simultaneously;
- one PurchaseId increments one CosmeticId stack unit at most; distinct PurchaseIds for the same ProductId may increment again;
- one TransferId has one immutable offer fingerprint and one terminal commit outcome;
- both confirmations must bind to the same OfferRevision and OfferFingerprint;
- countdown starts only after both confirmations;
- timer completion cannot commit without final server validation;
- transfer recovery moves forward after durable CommitDecided;
- only authoritative death consumes the one match-reserved outfit/Threat copy.

### Phase 2 — Durable copy inventory and schema migration
- Design schema-v3 aggregate AvailableCounts by CosmeticId, bounded active CopyId/ReservationId state, and explicit transfer escrow/consumed state.
- Preserve schema-v2 lease-token, queue, receipt fingerprint, PurchaseId and shutdown guarantees; validate 4 MiB key size and per-key throughput, receipt-ledger partitioning and recovery.
- Provide read/migrate/write/rollback sequencing, version barrier and migration test fixtures.
- Do not overwrite the v1/v2 legacy Boolean set until the migration reconciliation policy is approved and proven.

### Phase 3 — Single-player copy vertical slice
- One Developer Product receipt increments AvailableCounts[CosmeticId] by exactly one; CopyId/ReservationId is created only when a unit enters an active state such as equip or match reservation.
- Same product can grant unlimited distinct copies through distinct PurchaseIds.
- Duplicate PurchaseId returns the prior outcome.
- Equip/unequip by a bounded active CopyId/ReservationId; Available quantity snapshots use compact stacks.
- Reserve a Survivor/Threat copy at MatchId entry; death consumes exactly one; survival returns it; duplicate signals/retries do not double consume.
- Emotes/banners persist through death.

### Phase 4 — Trade protocol without UI
- Implement invite, acceptance, negotiation, offer revision, dual confirmation, countdown, cancellation, escrow, commit and recovery.
- Add PolicyService checks for both parties, friendship validation and Managed Pricing price-level validation where active.
- Fault-inject disconnect, DataStore throttle, unknown write outcome, server shutdown and duplicate callback at every state.
- Prove no item duplication/loss using persistent source/destination inventory snapshots and TransferRecord assertions.

### Phase 5 — Client UI and HUD
- Add non-forcing invite toast and optional Pending inbox.
- Add focused trade panel, clear two-side offers and quantity selection.
- Show ReadyByOne/BothReady, countdown, cancellation, Completing, Completed and RecoveryPending distinctly.
- Subscribe to server snapshots and reject stale revisions.
- Preserve existing HUD priorities and accessibility behavior.

### Phase 6 — Two-client and cross-device Studio QA
- Run two-client Start Server sessions; test same-server invite and trade.
- Add network simulation (start with 50–150 ms inbound and outbound latency) and verify countdown, update order, disconnect/cancel and no duplicate completion.
- Test touch, gamepad, keyboard/mouse, device preferred-input switching, text scaling, safe-area insets, narrow screens and full lobby occupancy.
- Inspect server and both client logs.
- Capture evidence for every required screen and state.

### Phase 7 — Independent verification and release packet
- A separate verifier reviews the code and test evidence against the spec.
- Run static analysis/type/lint/test tooling available in the actual repository.
- Review source diff for accidental edits outside owned paths.
- Validate Studio playtest results separately from published/production checks.
- Record changed files, exact commit, exact Studio place, test steps, expected/actual result, console errors, screenshots/video, failure cases NOT RUN, migration and rollback.
- Keep CommerceEnabled false until the owner approves final price, listing, assets, support and release packet.

## 6. UI/HUD quality gates

- Reuse the canonical [[Design/Client/Ruined Season UI Design System and Screen Concepts]]; no second palette or typography system.
- Use server snapshots and explicit states, not UI-local truth.
- Toasts must not steal focus, auto-open menus, obscure the HUD or interrupt play.
- Pending invite count and list come from server data; dismissing a toast is not Decline.
- Mobile uses a vertical offer layout and thumb-reachable actions; desktop uses two balanced offer columns; gamepad has deterministic focus and visible selection.
- Use `Workspace:GetServerTimeNow()` as the shared time source for the countdown display. The server's own state and final validation remain authoritative.
- Do not rely on hover-only content, color-only statuses, tiny controls, hidden scroll content, unbounded animations or success celebrations before durable completion.
- Capture each screen at its smallest and largest supported viewport; verify text clipping and safe areas.

## 7. Evidence and limitations

This is a focused synthesis, not a claim that all coding agents fail identically or that any prompt/architecture can guarantee zero defects. The research includes different benchmarks, model families, tools and study methods. The evidence quality varies; the implementation protocol translates observed failure classes into concrete controls for this repository.

Research sources:
- Albayaydh, Zhao & Flechais (2026), *Beyond the Leaderboard: A Synthesis of Tool-Use, Planning, and Reasoning Failures in Large Language Model Agents*, arXiv:2607.05775 — https://arxiv.org/abs/2607.05775
- Jarmak (2026), *Engineering Reliable Coding Agents: Evaluating and Operating the System Around the Model*, v1.0.0 — https://arxiv.org/abs/2608.13867
- *SHEPHERD: Pattern-Guided Trajectory Selection for Coding Agents on SWE-Bench*, ICLR 2026 under-review preprint — https://openreview.net/pdf/ae9f449784be4ef39cc2f7f22959d8f48b417e79.pdf
- OpenAI (2025), *Why We No Longer Evaluate SWE-bench Verified* — https://openai.com/index/why-we-no-longer-evaluate-swe-bench-verified/
- Roblox Creator Hub, *Connect to the Roblox Studio MCP server* — https://create.roblox.com/docs/studio/mcp
- Roblox Creator Hub, *Security and cheat mitigation tactics* — https://create.roblox.com/docs/scripting/security/security-tactics
- Roblox Creator Hub, *Securing the client-server boundary* — https://create.roblox.com/docs/scripting/security/client-server-boundary
- Roblox Creator Hub, *Best practices for data stores* — https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- Roblox Creator Hub, *Implement player data and purchasing systems* — https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- Roblox Creator Hub, *PolicyService* — https://create.roblox.com/docs/reference/engine/classes/PolicyService
- Roblox Creator Hub, *Regional pricing* — https://create.roblox.com/docs/production/monetization/regional-pricing
- Roblox Creator Hub, *Workspace:GetServerTimeNow()* — https://create.roblox.com/docs/reference/engine/classes/Workspace
- Roblox Creator Hub, *Gamepad input* — https://create.roblox.com/docs/input/gamepad

**Research conclusion:** the highest-leverage reliability improvement is not a longer prompt. It is the combination of a versioned source-of-truth contract, dependency-ordered edits, explicit single-writer ownership, durable idempotent state, fault-injection tests, MCP runtime inspection and independent evidence-based acceptance.

## Second-pass platform edge-case research and context-loading update — 27 December 2026

The current second-pass findings are consolidated in [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]]. Important new Codex controls: use one deliberately chosen receipt API architecture (ProcessReceipt or BindReceiptHandler); model out-of-order/concurrent receipt callbacks and no timed retry guarantee; respect DataStore 30-request queue caps, 4 MiB key cap, read/write budget and stale GetAsync cache; keep MemoryStore/MessagingService non-authoritative; validate ProximityPrompt/physics signals; query both paid-item policies server-side; use CoreUISafeInsets and TextChatService correctly; inspect script RunContext and cross-channel replication ordering; treat Studio MCP search result caps and changing studio_id as explicit constraints.

The whole-game and copy/trade start prompts now use progressive disclosure rather than requiring every long document to be preloaded for every task, consistent with current OpenAI Codex guidance. See [[Production/Codex Reliability and Whole-Game Implementation/AGENTS.md Starter Draft — AFTERLIFE]] for the concise router pattern.
