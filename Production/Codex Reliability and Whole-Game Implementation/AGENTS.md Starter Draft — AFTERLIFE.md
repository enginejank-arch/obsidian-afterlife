# AFTERLIFE — AGENTS.md Starter Draft

**Status:** Vault-controlled draft. Copy into the game repository only after owner approval of the test-workflow conflict and a clean source-branch review. This is intentionally a concise router, not the full project specification.

## Project identity
AFTERLIFE / Ruined Season is a Roblox asymmetric survival-horror experience. Preserve the approved five-map roster and Threat identities. Do not invent balance numbers, asset IDs, PlaceIds, product IDs, mechanics or policy decisions.

## Repository and Studio safety
- Before edits, confirm repository, branch, HEAD SHA, working tree and relevant open PR dependencies. Never overwrite user changes.
- Before Studio MCP writes, call list_roblox_studios and verify the exact studio_id, universe/game identity, PlaceId, place purpose and DataModel. Re-enumerate after a place closes/reopens.
- Keep production publishing, Creator Hub changes, live data migration, commerce activation and destructive DataModel edits behind explicit approval.
- Prefer the smallest complete patch. Do not reformat unrelated files or create duplicate services/screens.
- One writer owns each shared file at a time. Coordinate changes to PlayerDataService, shared types, remotes, catalog/manifest compilers, bootstraps, result repositories and transaction coordinators.

## Authority and invariants
- Owner-approved decisions and the canonical vault contracts govern intended behavior; source and Studio prove what is actually implemented.
- If source, PRs, Studio or vault conflict, record the conflict and stop behavior-changing edits until reconciled.
- Server owns gameplay, economy, inventory, prices, receipts, role, match state, objectives, damage, escape, results, rewards and transfers. Clients send intents and render authoritative snapshots.
- Every durable mutation needs stable operation identity, idempotency, validation and recovery.
- DataStore is durable truth; MemoryStore is temporary; MessagingService notifications are best effort.
- Never assume two player-profile keys commit atomically.
- UI never reports transaction/gameplay success before server acknowledgement.
- Never claim code generation, a commit, MCP edit or screenshot alone proves completion.

## Documentation router — load only what the task touches
- Repository/PR/Studio integration: read the Source Truth Packet, branch/PR snapshot and source-reconciliation section of the Codex reliability standard.
- Persistence, receipts, rewards, trades: read the relevant profile/receipt/transfer contract and second-pass Roblox edge-case research.
- Lobby/matchmaking/teleport: read the lobby, queue, MatchBackend and MatchPlace composition contracts.
- Maps/objectives/Threat/combat: read the canonical map manifest, selected map, objective, combat and Threat contracts.
- Client/UI/HUD/input: read the remote protocol, screen-state, UI design and accessibility contracts.
- Models/animation/audio/VFX: read the exact asset family, registry, rig/event ownership and selected map/role production brief.
- Analytics/operations/compliance: read the event dictionary, privacy, content maturity and incident runbook.
Do not preload every candidate brief or research document for an unrelated task. Preserve relevant hard requirements by loading the corresponding authoritative contract.

## Roblox-specific traps
- Verify current Creator Hub API signatures. ProcessReceipt and BindReceiptHandler are distinct receipt APIs with different return enums and handler precedence.
- ProcessReceipt can be retried across servers, concurrently, and out of purchase order. NotProcessedYet has no simple timed redelivery guarantee.
- UpdateAsync callbacks must not yield and may be retried. Failed writes can have unknown outcomes. Preserve per-key ordering and operation fingerprints.
- ProximityPrompt, ClickDetector, Touched and client-owned physics are not proof of valid interaction/damage.
- Workspace instances can stream out on clients; resolve stable IDs and handle stream lifecycle.
- PolicyService eligibility for both trade participants is queried from the server; a client can query only its local player.
- Default DataStore GetAsync has a four-second cache; immediate verification may require DataStoreGetOptions.UseCache=false. Unknown write outcomes still require idempotent operation identity.
- Property/attribute replication is not ordered relative to RemoteEvents; use versioned snapshots/revisions.
- Inspect Script/LocalScript/ModuleScript type, parent and Script.RunContext before moving or creating scripts.
- Interactive ScreenGui uses CoreUISafeInsets unless an intentional validated exception applies.
- Player-to-player chat under 60 seconds must use TextChatService. Do not build custom rapid chat over ordinary remotes.
- BindToClose callbacks run in parallel with a 30-second platform deadline; Afterlife uses one coordinator for deterministic ordered drain.

## Execution and reporting
- Use the active phase task packet: goal, context, allowed files, constraints, dependencies, done criteria and rollback plan.
- Run relevant checks and tests available in the approved environment. Never claim a test ran without command/output and exit status.
- Report separate states: specified, authored, static checked, automated tested, Studio verified, published verified.
- Stop and report if a policy, numeric value, API signature, asset, PlaceId, migration, source ownership or transfer outcome is uncertain.
- Finish the requested workstream's acceptance criteria and evidence; do not stop at the first code generation pass.

## Performance and future communication
- Measure frame-time consistency with MicroProfiler and script CPU with Script Profiler in both Client and Server; average FPS alone is insufficient.
- Preload only essential loading/start-area assets; never preload the entire Workspace/five maps. Use streaming/on-demand for noncritical content and bounded loading fallback.
- Keep first-60-second join API calls lean without bypassing required profile/policy gates.
- Test AutomaticSize/layout constraints with long content, large text and all target devices.
- Pings are not chat. For future preset chat phrases, use Roblox Quick Words; for conversation, use TextChatService/platform-integrated chat. Re-check May 2027 requirements before release.

- For matchmaking, treat MemoryStoreQueue as duplicate-capable and expiry-bound; use QueueEntryId + QueueGeneration and reconcile canonical lobby membership.
- For group teleport, handle TeleportInitFailed once per failed Player with its fifth retry-ready TeleportOptions. Preserve reserved match routing and never relaunch successful arrivals.
- For NPC Threat animation, server-create Animator and server-play tracks; cache LoadAnimation results. Marker events are presentation only.
- Inspect Workspace streaming properties in Studio; they are not Luau runtime configuration. Atomic does not guarantee late-added descendants arrive atomically.

## Asset permission and mesh safety
- Keep StableDesignId separate from RobloxAssetId. Audit owner, source rights, moderation, exact asset type, all child dependencies and target UniverseId permission.
- Asset Privacy applies only to newly created Images, Decals and Meshes; other types use separate permission workflows. Restricted game grants are permanent: test in development universe and seek explicit approval before production grant.
- Inspect Creator Store child scripts/dependencies before insertion; disable unreviewed scripts.
- Never assign MeshPart.MeshId from Luau; use imported asset or documented AssetService APIs with failure handling.
- Render mesh is not collision truth. Inspect collision fidelity in Studio; test routes/cover/doors using actual player rig. Precise collision is costly and not exact.
- No asset ID/upload/permission/runtime success may be claimed without evidence.

- For every Roblox asset and dependency, use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] to track exact IDs, rights, moderation, permissions, UniverseId, runtime load and release approvals. The template is not evidence that assets exist.

- Classify mesh asset type before applying limits: 20,000 triangles is a general Mesh ceiling; avatar bodies/accessories use separate specifications. Keep it as a platform maximum, not an optimization target.
- Animation Editor Save is local KeyframeSequence data; only cloud Publish supplies the runtime asset ID. Select the group Creator for group-owned game assets.
- One FBX mesh/model export has one animation track. Track each clip separately.
- Record package owner/version/PackageLink/AutoUpdate/dependencies. Review changed package children before promotion; never archive referenced assets.

## Studio MCP and source delivery
- Before any Studio write, verify studio_id, PlaceId, UniverseId, place mode, repo branch/commit, Rojo mapping and MCP scopes using live read-only tools. Re-list after a place switch.
- save_place does not publish. Record saved Version History version separately from playtest and release.
- Use least-privilege MCP scopes and approved upload folders. DataStore/MemoryStore writes go to real game stores; use a separate development UniverseId.
- Follow the Studio MCP Session Preflight checklist and Open Cloud Assets API route matrix. Do not batch-import without a representative asset proof.
- Prefer the proposed partially managed split (Git code/config; Studio authored maps/terrain/UI/packages) until owner approves otherwise. Rojo Syncback is one-time and destructive; use a scoped disposable branch, dry-run and round-trip.

- AssetService:CreatePlatformContentAsync is a creator-tool operation with AssetCreateUpdate, not ordinary live-game upload code. Verify asset:write scope in Studio MCP.
- Preserve returned version-pinned Content URI. Publishing nested model assets does not rewrite the original DataModel. Update references separately.
- Nested publishing is non-atomic; child assets can remain after failure and replay can duplicate them. Track publish operation ID/source hash and reconcile inventory/Output before retry. Never blind-retry UploadFailed or RateLimited.
- Distinguish edit-time Assistant instance edits from runtime behavior requiring scripts/services.
- generate_animation is standard R15 humanoid-only up to 10 seconds; no custom/Advanced R15 or environmental Threat rig assumption.

- For AssetService:CreatePlatformContentAsync, use a unique publish operation ID and source hash; nested children can remain after root failure, so reconcile before retry. Preserve root Content URI; original DataModel references remain unchanged until a separate reviewed update.
- Review Studio Output for skipped derived-data warnings even when the root call succeeds. AudioTextToSpeech is not the authored audio import route.
- Record AI generation prompt/tool/input/parameters/source/output in the asset ledger. R15 animation generation supports standard humanoid rigs only; never map it to Tempest/Wildfire.
