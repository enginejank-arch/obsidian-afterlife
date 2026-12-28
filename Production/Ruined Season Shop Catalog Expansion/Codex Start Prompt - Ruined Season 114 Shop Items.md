# Codex Start Prompt — Ruined Season 114 Shop Items

You are implementing the Ruined Season shop in the actual Roblox experience through the connected Roblox Studio MCP. This prompt is an execution entry point, not permission to guess or bypass approval gates.

## Context loading — progressive disclosure

Do not load the entire vault for every task. Keep the repository's short root instructions and source-of-truth map in view, then load the references needed for the active phase.

**Initial shop orientation and reconciliation:**
1. [[114-SKU Item Implementation Bible and Codex Manifest]]
2. [[Roblox SKU Placeholder Reconciliation and Proposed Prices]]
3. [[Shop Extension Concepts — Nine Proposed Items]]
4. [[Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]]
5. [[Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]

**Load when the phase touches that system:**
- UI/screens/HUD: [[Ruined Season UI Design System and Screen Concepts]] and [[Ruined Season Shop Experience Design]].
- Catalog/monetization: [[Ruined Season Shop and Monetization Architecture]].
- Inventory/death-loss/gifting/trading: [[Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] and [[Friend Trade and Gift UX State Machine]].
- A specific cosmetic/emote/banner: that candidate's canonical entry plus only its matching family design brief, modeling pack and Codex asset prompt pack.
- Match/maps/Threats: the relevant map, Threat, objective and match-runtime contracts for the current implementation slice.

Before editing, state which references were loaded and why. Do not omit a hard invariant when the active task touches its domain.

## Mandatory first phase — no code edits
- Inspect connected Studio instances and retain the correct current studio_id; reacquire it after closing/reopening a place.
- Record exact universe/place identity, environment, source repo/branch/commit, and Rojo/source-sync mapping before any write. Studio MCP can access any place the connected account can open; use an isolated test place.
- Inspect the exact place/universe, DataModel, Rojo mapping, source repository, active branch and latest PR.
- Verify current source state; do not assume GitHub main or a vault branch equals the running place.
- Reconcile 114 ProductIds against Creator Hub. Owner intends Developer Products; each must actually resolve to a Developer Product in the correct experience. Stop any mismatch.
- Produce a 114-row report: ProductId, source key, candidate ID, category, proposed display name/price, verified Creator Hub name/type/experience, owner selection, source design brief, actual asset readiness, grant class and blockers.
- Resolve source-key anomalies 10/104 missing, key 69 literal ##, key 1 literal source alias name without inventing IDs.

## Implementation order
A. Establish typed catalog and copy-aware inventory contracts, one authoritative ProductId-to-versioned-grant map, schema migration and validator.
B. Build receipt idempotency and repeatable one-copy grants.
C. Build asset pipeline and representative proof items for five families: Survivor outfit, character Threat, environmental Threat, emote, static banner.
D. Build match reservation, authoritative death consumption, survival return and crash recovery.
E. Build eligible friend gifts/trades with durable escrow/TransferId, passive invites, optional Pending inbox, mutual agreement, server-owned five-second countdown and final policy/price-level validation.
F. Build shop, item detail/preview, inventory, loadout, Exchange, gift, trade, pending, error/recovery states and clean HUD integration.
G. Batch remaining selected concepts only after representative family proof passes. Nine extension concepts remain disabled until owner selection.

## Per-item execution
For every SKU, read the canonical visual brief. Do not invent a new design or rename candidate IDs. Create an asset manifest, source asset, runtime export, thumbnail/icon, preview, provenance, versioned grant definition and QA evidence. Tempest/Wildfire are environmental presentations, not character skins. Banners are static 2D art. Emotes are lobby-only animations. Survivor outfits and Threat cosmetics are cosmetic-only character/environment presentation.

## UI quality contract
Use one coherent design system and existing project architecture. Shop, item detail, preview, inventory, equipped/reserved/available copy states, purchase pending/success/recovery, passive trade invite toast, optional Exchange inbox, two-sided offer, revision reset, both-ready, five-second countdown, completing, completed, cancelled, denied and recovery-pending states must all be authored. No forced menu opening on incoming invites. Support touch/gamepad/keyboard, CoreUISafeInsets for important interactive UI, size/aspect/text constraints, PreferredTextSize, focus management, reduced motion and readable HUD layering. Do not treat UIScale as the whole responsive strategy. Never put a blocking trade modal over an active match.

## Hard safety gates
- Client submits intent; server validates every purchase grant, copy mutation, equip, reservation, death result, gift and trade.
- Select either the supported ProcessReceipt or BindReceiptHandler architecture only after inspecting engine support and existing registrations. Ensure exactly one grant owner per ProductId, correct filtered-handler precedence/fallback, and durable PurchaseId idempotency.
- DataStore owns durable inventory, receipt history, escrow and recovery obligations. MemoryStore is temporary coordination only. Keep atomic profile mutations together where practical; use UpdateAsync for read-modify-write and ordered retries.
- Treat RemoteEvent delivery ordering as transport behavior, not transaction serialization. Use request IDs, revisions, server-owned state machines and idempotent transitions; never use unreliable remotes for critical ownership state.
- Studio MCP writes require verified studio_id, universe/place identity and isolated environment; publishing and production data changes remain separate approval gates.
- Unique ProcessReceipt PurchaseId grants exactly one copy; replay grants none; new receipt grants another copy.
- One exact reserved outfit/Threat copy is consumed only on authoritative death; stored duplicates remain. Emotes/banners persist.
- Paid item transfers require friendship and server-queried PolicyService eligibility for both users; clients cannot query a non-local player. If Managed Pricing is enabled, fetch price levels at join and re-fetch at final confirmation: gift sender level >= recipient; item-for-item trade requires equal levels. Fail closed on any missing/error result.
- No direct uncoordinated two-profile trade writes. Durable escrow, TransferId, idempotent delivery and crash recovery required.
- Never hard-code live price; use platform price APIs.
- No pay-to-win, paid random rewards, fake scarcity, misleading discounts or purchase pressure.
- Keep CommerceEnabled=false and active catalog empty until every release gate passes and owner explicitly authorizes enablement.

## Quality gates
Run Luau/static checks, catalog schema validation, duplicate ID validation, grant completeness, purchase replay/fault injection, data migration rollback, inventory concurrency, match death/survival, two-client transfer and disconnect tests, price/policy denial tests, UI visual review, mobile/gamepad/accessibility checks, five-map visual checks, MicroProfiler frame-time/network captures, low-end device profiling, repeated lifecycle cleanup checks and performance profiling. Independent verification must review the diff and evidence. Do not claim implementation complete based on authored files alone. Report exact blockers, test logs, Studio screenshots and commit/PR links.

Begin with reconnaissance and the 114-row reconciliation report. Do not modify production data or enable commerce during this first pass.


## Mandatory interpretation and reliability references
- [[Production/Ruined Season Shop Catalog Expansion/Item-by-Item Design Detail Addendum - 105 Selected Concepts]] — mandatory candidate-level art direction for every selected item. Do not substitute generic family output.
- [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]] — mandatory failure-mode controls, phase gates, scenario tests and evidence requirements.
- [[Production/Ruined Season Shop Catalog Expansion/Shop Extension Concepts - Nine Proposed Items]] — nine proposals only; remain disabled pending owner selection.

Before any asset batch, demonstrate a vertical slice and independent review for all five asset families. No bulk generation based only on item names. Treat every unknown numeric spec, rig, UI breakpoint, API or asset ID as a discovery task or blocker, never a guess.


## Current Codex context strategy
- Follow progressive disclosure: keep standing instructions concise, load only phase-relevant references, and avoid duplicating the same requirements in prompts and AGENTS.md.
- Revisit instruction files when Codex/model/tool behavior changes. Remove stale or contradictory scaffolding without weakening hard project invariants.
- Define completion for each phase and require runtime inspection/fixes when the task includes implementation; do not stop at a first patch if validation remains incomplete.

## Additional mandatory platform research
- Follow [[Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]] for exact MCP target verification, DataStore/MemoryStore boundaries, receipt API choice, remote concurrency, safe-area/UI constraints, TeleportAsync, and measurable performance evidence.
- A successful MCP call or a passing unit test is not sufficient. Verify observed player outcomes, runtime logs, screenshots, and profiler evidence.

## Roblox asset rights, permission and runtime-acceptance gate — mandatory

Use [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19, [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and the exact asset-family registry before producing/importing any candidate.

For each candidate and all dependent assets, preserve:
- internal CandidateId / stable design key separately from RobloxAssetId;
- source file/path/hash/revision and editable source;
- exact Roblox AssetType, owner/group, creator, legal rights/provenance and moderation state;
- privacy/access mode and exact target UniverseId permission;
- dependent mesh/texture/SurfaceAppearance/decal/animation/audio/model/package IDs;
- import/version, runtime load, client/server execution context, Output result, fallback and device QA evidence.

Asset Privacy only changes default access for newly created Images, Decals and Meshes. Audio, animations, models, MeshParts, packages and video have separate permission workflows. A collaborator's ability to insert an asset is not enough; the actual game must have access. Restricted game-level permission is permanent and cannot be revoked. Validate in a development universe; never grant the production UniverseId during exploratory work.

Inspect every Creator Store model's embedded scripts and dependencies. Disable unreviewed scripts. Verify third-party rights and reject unauthorized Restricted dependencies. For meshes, keep render geometry separate from collision proxies, inspect CollisionFidelity in Studio, test with the actual rig, and profile before choosing PreciseConvexDecomposition. MeshPart.MeshId is not writable from scripts; use an imported Studio asset or documented AssetService path with error/fallback handling.

A file, generated preview, import, asset ID, moderated asset, permission grant, runtime integration and production acceptance are different states. Do not claim one from another. Missing/denied assets must fall back cleanly and never be presented as uploaded or ready.

### Mesh, animation and package build rules

Before producing a model, outfit, rig, animation or reusable package, classify the exact Roblox asset class and load [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §21 plus [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

- The 20,000-triangle ceiling is for each general Mesh; avatar body/accessory classes have separate budgets. Do not treat 20,000 as a target or apply it as an avatar-item approval limit.
- Rigged mesh exports must meet current transform/root/influence constraints. Separate every animation clip as its own export if using FBX; one FBX mesh/model export contains one animation track.
- Animation Editor Save is local KeyframeSequence data. Use Export/Publish for cloud asset ID; select the group Creator for group-owned game assets.
- Packages require owner, version, PackageLink, AutoUpdate and dependency records. Do not update across maps without child diff and regression.
- Do not archive referenced assets. Migrate and verify all dependencies first.
- Use the asset ledger; never invent asset IDs or claim publish/runtime proof from local editor state.

## Studio MCP, asset upload and release scope — mandatory preflight

Before any asset build/import/Studio edit, use [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

- Verify exact Studio session, PlaceId, UniverseId, Git branch/commit, source mapping and owner/group before writing.
- Use least-privilege MCP permissions and only a task-specific approved upload folder; never default to Full access.
- Choose Importer/Animation Editor/Audio Import/Open Cloud API by exact asset type. The Open Cloud Assets API is not a universal upload/update route; content types and updates are restricted and its endpoints are beta.
- Perform one representative item proof before batch production. Confirm actual asset IDs, moderation, rights, all dependencies, permission, runtime load and fallback before scaling to 114 items.
- Keep save, playtest, publish and sale approval separate. A Studio save is not published, an uploaded cosmetic is not sale-approved, and CommerceEnabled=false remains the source-code guard until the separate commercial gates close.
- Roblox's Audio Assets and Open Cloud Assets API pages currently publish conflicting audio import quotas. Verify the exact route/account before planning the audio asset batch.

## Studio AI candidate generation and non-atomic publish controls

For model/mesh/emote/animation assets, use [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9.

Generate one proof in development before batching. The 10,000 triangle value is only a generate_mesh default; procedural model quota is 50 per rolling 24 hours; segmentation is up to eight parts. Generated assets remain candidates and must be checked against actual map/rig contracts, collision, LOD, accessibility and permissions.

Animation generation is standard R15 humanoid only, up to 10 seconds. Verify rig class and manually inspect the result. No R15 generated motion for environmental Threats. Save to Roblox is the asset publication step; do not register a preview as an AnimationId.

AssetService:CreatePlatformContentAsync publishes a copy and does not update the original Studio DataModel. It can leave partial nested assets if the root upload fails; retry can create duplicates. Record operation ID/source hash, reconcile nested IDs and warnings before any retry.
