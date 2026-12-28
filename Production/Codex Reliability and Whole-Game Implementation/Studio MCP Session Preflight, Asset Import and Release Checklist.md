# AFTERLIFE — Studio MCP Session Preflight, Asset Import and Release Checklist

**Document ID:** RS-MCP-OPS-001  
**Status:** Operational checklist; no Roblox Studio connection or task execution is asserted by this document.  
**Authority:** [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]], [[Research/Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]] and the current whole-game Codex standard.

## 1. Required session identity before any write

Codex must complete this block from live tools, not from project names, old screenshots or assumptions.

| Field | Required observed value |
|---|---|
| Roblox Studio connected-client indicator | Connected / Not connected |
| Studio instance name | Exact returned name |
| studio_id | Exact current identifier |
| Experience name | Exact value |
| UniverseId | Verified numeric ID |
| Target Place name | Exact value |
| PlaceId | Verified numeric ID |
| Place context | Published / Team Create / Local RBXL / Unpublished |
| Environment | Isolated development / Staging / Production / Unknown |
| Studio play state | Edit / Play / Stopped / Unknown |
| Game owner | Individual / Group and exact owner |
| User's group role | Verified permissions |
| Game repository branch | Exact branch |
| Game repository HEAD | Exact commit SHA |
| Active Rojo project | default.project.json / match.project.json / other verified mapping |
| Rojo tool version | Exact installed version |
| MCP permission profile | Safe / Balanced / Custom / Full |
| Enabled scopes | Exact list |
| Approved upload folders | Exact paths |

If any identity field is unknown or disagrees with the intended task, stop before mutation.

## 2. Read-only discovery order

1. Refresh repository branch and HEAD. Check clean/dirty state and PR dependencies.
2. List all connected Studio sessions; do not assume there is only one.
3. Open/inspect the intended place by exact verified PlaceId or known local file.
4. Re-list Studio sessions after opening/closing any place and reacquire studio_id.
5. Capture DataModel tree, project-specific service/instance paths, PlaceId, UniverseId, Workspace settings and current output.
6. Inspect MCP permissions and the exact target's owner/group role.
7. Inspect the domain contracts and asset ledger.
8. Produce a Source Truth Packet before edits.

No code generation, model insertion, asset upload, source edit, publish, purchase, DataStore mutation or settings change during this phase.

## 3. MCP scope policy

- Use Safe/read-only access for discovery wherever sufficient.
- Use Custom/Balanced with only the exact scopes needed for approved implementation.
- Do not leave Full access enabled as the default.
- Asset upload: enable only asset read/write and approved asset permission scopes for the task; approve only the export folder needed.
- Studio editing: enable instance write only where the task requires it.
- Publishing: enable the required publish/place scope only for an explicitly approved release.
- Money & monetization scopes are separate; do not enable them for asset work.
- Player consequences and Security & credentials scopes are separate; do not enable them for asset work.
- DataStore/MemoryStore access through execute_luau uses real experience stores. Test writes only in an isolated development UniverseId.
- Keep HTTP domain allowlists minimal. Never paste an API key into prompts, GitHub, source files or this checklist. Prefer Studio-managed authorization.

Only the account owner/user can change Studio MCP permissions. Codex must report missing scope and stop; it cannot self-authorize.

## 4. One-asset proof before a batch

For each new asset type/family, process one representative asset first:

1. Verify source ownership, license, rights and exact target owner/group.
2. Confirm asset class and import route: Studio Importer, Animation Editor Publish, Audio Import, or compatible Open Cloud Assets API operation.
3. Generate source/export into a controlled directory. Record hash and revision.
4. Preview in Studio and read every import warning/error.
5. Confirm upload owner and actual returned asset ID(s), including separate dependent IDs such as an Image created by a Decal upload.
6. Wait for moderation and verify experience permission for the development UniverseId.
7. Insert into a disposable development place; check dependencies, Output errors and fallback.
8. Test mesh collision/render LOD, animation rig/replication, audio routing, image/UI crop or applicable type-specific behavior.
9. Update the Asset Rights ledger with exact IDs, permissions, dependency closure and evidence.
10. Only then request authorization for a larger batch.

Do not mass-import hundreds of shop candidates, emotes, images or sound cues before representative proof.

## 5. Select the correct upload route

- New custom Blender/Maya meshes: normally use Studio Importer for preview and validation.
- New texture/UI images: Studio Importer/Asset Manager or a verified supported Assets API path.
- Decals used as textures: capture both Decal ID and generated Image ID; use the Image ID in texture properties.
- Audio: choose a currently documented import path, verify quota and permission; do not assume the Assets API limit matches the Studio import quota.
- Animations: default to Animation Editor Publish and select the correct group Creator for group-owned games. Local Save is not a published asset.
- Models uploaded through Assets API become Packages; track PackageLink, version and children.
- New standalone Mesh content is not a normal Assets API upload route; the Mesh content endpoint only accepts the specified downloaded Asset Delivery format.
- Do not use Open Cloud content update for a file type that is not explicitly supported. Current documentation says content update supports FBX; other listed types are not updateable through that route.

Open Cloud endpoints are beta where documented. Re-check the exact API endpoint and current Creator Hub limits before batch operations.

## 6. Rojo and Studio content safety

- Keep code in Git and Studio-authored maps/terrain/UI in Studio under the proposed partially managed workflow, pending owner approval.
- Do not add entire Workspace or production maps to a Rojo mapping by guess.
- Pin Rojo and related tooling through Rokit.
- Configure servePlaceIds only after the actual PlaceIds are verified.
- Do not use Syncback as continuous sync. It is a one-time snapshot extraction.
- Run Syncback only on a clean disposable branch with narrow mapping and dry-run/list first.
- Keep Terrain and unsupported data outside Syncback scope.
- Review all binary RBXM files in Studio; review all script/config diffs in Git.
- Rebuild from the full project mapping, reopen the rebuilt place and validate that source and Studio content round-trip correctly.

## 7. Save, playtest and publish gates

| Operation | What it proves | What it does not prove |
|---|---|---|
| Git commit | Source/config/contract revision stored | Studio save, run or publish |
| Studio save / save_place | New saved place version and optional note | Player-visible deployment |
| Studio playtest | Behavior in the current test session | Production behavior or publication |
| Asset upload/import | An asset record/ID was created | Moderation, permission, runtime load |
| Moderation approved | Platform review passed | Target experience permission |
| Experience permission | Game can use restricted asset | Correct placement/integration |
| Publish place | A selected place version is released | All players already on new version |
| Version History restore | New version based on prior place state | Automatic live publish |

Before publish:
- Source branch/PR reviewed and approved.
- Place save has descriptive Version History note.
- Staging playtest complete and evidence attached.
- Asset dependencies are permission-complete.
- No production DataStore mutation or purchase test has occurred in the wrong UniverseId.
- Exact PlaceId and UniverseId verified.
- Owner explicitly authorizes live publish and restart consequences.
- Release crosswalk records Git SHA, place version, map/manifest versions, asset IDs/package versions and test evidence.

## 8. End-of-session report

Codex must report:
- exact Studio instance and place targeted;
- branch/commit before and after;
- files/instances/assets modified;
- scopes used and upload folder;
- assets uploaded and actual IDs/owners/moderation/permissions;
- save version and whether a publish occurred;
- tests and exact results;
- unresolved warnings/failures;
- rollback or recovery plan.

Use separate states: Not started, Blocked, Implemented, Saved, Playtested, Published, Verified and Released. Never compress these into a generic “Done”.

## 9. AssetService partial-publish and generated content verification

For a Studio MCP task using AssetService:CreatePlatformContentAsync:
- Verify AssetCreateUpdate capability and the relevant asset:write permission before calling. The creator-tool API is not a game runtime upload mechanism.
- Record one immutable source snapshot hash and caller-generated PublishOperationId before the call.
- A successful result is a version-pinned Content URI, not a claim that the original Studio instance now references the uploaded asset.
- For a model, the API may create nested mesh/image/texture assets before the root. A nested failure/rate limit can leave child assets behind while root creation fails. Replaying the same source can create duplicates.
- The root Content is the only returned Content; inspect the published root to enumerate child dependencies. Update the source DataModel references separately after review.
- Record Output warnings. Some optional derived data may be skipped even though the root call succeeds; essential missing derived data blocks acceptance.
- Use the structured error Code/Message/Reason/RetryAfter/Retryable fields. Do not blindly retry UploadFailed with Retryable=false; backend may have accepted it. Even Retryable=true requires child-asset reconciliation before resubmission.
- For UpdateTarget, verify exact context support: Model/Plugin/Animation Studio only; Mesh/Image unsupported pending platform delivery; Open Cloud Luau tasks currently unsupported for UpdateTarget. Continue using CreateAssetVersionAsync for CI/CD version updates where required by the current docs.
- Keep nested children as individual asset-ledger records and use the root/child version references from the published model.

Detailed rules and test matrix: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9.

## 10. Creator-tool generation and AssetService publish transaction

Roblox Studio MCP currently exposes generate_mesh, generate_material, generate_procedural_model, wait_job_finished, generate_avatar and generate_animation. These are edit-time creator tools. They do not, by themselves, prove approved asset upload, integration or runtime behavior.

### Candidate generation
- Classify the task as static authored content or runtime game behavior. Assistant may create/edit objects in the Studio DataModel at edit-time; runtime behavior requires the correct scripts/services/state ownership and separate Play-mode tests.
- For model generation, capture prompt/tool/version, input reference (if used), selected bounding Part, dimensions, triangle setting, segmentation plan, generated folder/source/output and revision.
- The 10,000 triangle default is a generation setting, not a project budget. Procedural model generation is limited to 50 per rolling 24-hour window. Generated segmentation supports up to eight parts; imported-mesh segmentation is early preview and topology-dependent, up to five part names per run.
- For animation generation, confirm standard R15 rig. Prompt generation is R15-only, <=10 seconds, humanoid-only; Advanced R15, arbitrary custom rigs and environmental Threats are not directly supported. The Studio Beta feature must be enabled. Save to Roblox is the separate publish action.

### CreatePlatformContentAsync call contract
Before call:
- Verify AssetCreateUpdate capability and Studio MCP asset:write scope.
- Select a stable immutable source snapshot and compute its hash.
- Generate a caller-owned PublishOperationId and record expected root and child asset types.
- Confirm target owner/group and intended development creator.

During/after call:
- Call once and capture returned version-pinned Content URI or full Structured Error. Record Code/Message/Reason/RetryAfter/Retryable and all Studio Output warnings.
- Understand that the API copies the object and doesn't rewrite the source DataModel. The API returns only root Content; enumerate the published root's nested dependencies afterwards and create separate ledger rows.
- Nested upload is non-atomic. Children created before a rate limit/failure remain in inventory; the root may not be uploaded. A whole-root retry uploads nested content again and can duplicate child assets.
- UploadFailed.Retryable=false means the backend may have accepted the asset; inspect Creator Inventory before retry. Retryable=true does not prove previous nested uploads were rolled back.
- Essential derived data skipped with warnings blocks acceptance even if root Content exists.
- UpdateTarget for Model/Plugin/Animation is currently Studio-only. Mesh/Image versions are not yet supported. Open Cloud Luau tasks must use CreateAssetVersionAsync for supported CI/CD version updates until UpdateTarget is supported there.
- Reconcile partial uploads and obtain owner approval before any retry or new version.

No API call or generated asset is executed by this checklist.
