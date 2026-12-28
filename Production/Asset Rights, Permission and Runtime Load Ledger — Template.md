# AFTERLIFE — Asset Rights, Permission and Runtime Load Ledger

**Document ID:** RS-ASSET-GOV-001  
**Status:** Reusable template; no live asset or permission records are asserted by this template.  
**Authority:** [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19 and [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]].

## 1. Purpose and mandatory rule

Use one ledger record per actual Roblox asset and separate dependency records for every child asset. This is the shared handoff between art, audio, animation, map production, Codex, Studio integration and release review.

The ledger prevents these identities/states from being conflated:
- Design key vs actual Roblox asset ID.
- Source file vs imported/uploaded asset.
- Imported vs moderated.
- Uploader/collaborator access vs target-experience permission.
- Root model permission vs all dependency permissions.
- Development UniverseId permission vs production UniverseId permission.
- Editor preview vs runtime load.
- Runtime load vs gameplay/visual QA.
- Technical acceptance vs owner/release approval.

**Do not insert an unverified Roblox asset ID into production source. Do not grant a Restricted asset to a production UniverseId during exploratory work. A game-level Restricted asset permission grant is permanent.**

## 2. Asset record — copy one block per asset

```yaml
asset_record_id: TBD
stable_design_id: TBD              # e.g. MOD-003 / RS-WARDEN-... / AUD-CUE-...
roblox_asset_id: null               # Actual numeric ID only after upload/import is confirmed
asset_type: TBD                     # Mesh | Image | Decal | Texture | Animation | Audio | Model | MeshPart | Package | Video | Font | Other
display_name: TBD
owning_game: AFTERLIFE / Ruined Season
map_or_domain: TBD
role_or_context: TBD

source:
  source_file_path: TBD
  source_revision: TBD
  source_hash: null
  authored_tool: TBD
  author_or_uploader: TBD
  source_creator_url_or_reference: TBD
  created_at: TBD
  source_uri_scheme: TBD            # Do not convert without validation

rights:
  owner_type: TBD                   # Individual | Group | ThirdParty
  owner_id: TBD
  source_creator: TBD
  rights_basis: TBD                 # Original | Commission | Licensed | CreatorStoreUse | Other
  license_or_permission_evidence: []
  derivative_or_restriction_notes: []
  approved_for_this_experience: false

roblox_state:
  upload_status: not_uploaded       # not_uploaded | uploaded | import_failed
  moderation_status: not_submitted  # not_submitted | pending | approved | rejected | removed | unknown
  asset_privacy_mode: not_applicable # restricted | open_use | not_applicable | unknown
  permission_workflow: TBD          # Asset Privacy applies only to new Images/Decals/Meshes; other types use their own workflow
  collaborator_permission_status: unknown
  experience_permission_status: unknown
  permitted_universe_ids: []
  permission_evidence: []
  production_permission_granted: false
  production_permission_approval: TBD
  permission_grant_date: null
  permission_granted_by: TBD

dependencies:
  dependency_asset_record_ids: []
  dependency_roblox_asset_ids: []
  dependency_permission_complete: false
  embedded_scripts_present: unknown
  embedded_scripts_review: not_reviewed
  unreviewed_scripts_disabled: false
  restricted_third_party_dependencies: unknown
  dependency_provenance_complete: false

import:
  import_status: not_started
  transcode_status: not_applicable
  imported_asset_version: null
  asset_manager_or_creator_hub_evidence: []
  studio_instance_id: TBD
  studio_place_id: TBD
  universe_id: TBD

runtime:
  referenced_by_source_path: TBD
  source_uri: TBD
  runtime_context: TBD              # Server | OwningPlayerClient | PresentationClient | SharedAsset | NotApplicable
  load_test_status: not_tested
  output_diagnostics: []
  client_server_test_places: []
  fallback_asset_or_behavior: TBD
  fallback_test_status: not_tested

geometry:                           # Mesh / MeshPart / Model only
  render_fidelity: not_applicable
  collision_fidelity: not_applicable
  collision_precision: not_applicable
  collision_proxy_design_id: null
  can_collide_policy: not_applicable
  can_touch_policy: not_applicable
  can_query_policy: not_applicable
  traversal_test_status: not_tested
  lod_test_status: not_tested

animation:                          # Animation / rigged character only
  rig_family: not_applicable
  animator_owner: not_applicable
  animator_creation_context: not_applicable
  track_start_context: not_applicable
  rig_generation: not_applicable
  marker_gameplay_authority: none
  replication_test_status: not_tested

audio:                              # Audio only
  duration_seconds: null
  source_format: not_applicable
  source_size_bytes: null
  sample_rate_hz: null
  channel_layout: not_applicable
  audio_privacy_permission: not_applicable
  caption_or_visual_equivalent: not_applicable
  playback_test_status: not_tested

review:
  visual_quality_status: not_reviewed
  performance_status: not_tested
  accessibility_status: not_tested
  rights_review_status: not_reviewed
  owner_approval_status: pending
  integration_approval_status: pending
  release_approval_status: pending
  reviewer: TBD
  review_date: TBD
  evidence_links: []
  known_issues: []
  release_notes: []
```

## 3. Lifecycle gates

Use these separate transitions. Do not skip stages or rewrite the history.

| Gate | Meaning | Required evidence |
|---|---|---|
| G0 Design key | A brief/candidate exists | Canonical design spec and stable design key |
| G1 Source ready | Editable source exists | Source file/path/hash, rights provenance, author |
| G2 Imported/uploaded | Roblox has an asset record | Actual asset ID/type, upload/import version |
| G3 Moderated | Platform has accepted the asset | Creator Dashboard moderation state |
| G4 Dependency complete | Every child asset is traceable | Dependency graph and each asset's owner/rights |
| G5 Development permission | Dev universe can load it | Correct owner/group/asset permission evidence |
| G6 Development runtime verified | Actual experience can load it | Studio/isolated published dev test, Output, client/server evidence |
| G7 Technical QA | Quality and fallback pass | Visual, audio, animation, geometry, device, streaming and performance evidence |
| G8 Owner accepted | Owner accepts final asset | Explicit review decision and recorded revision |
| G9 Production permission | Production universe may access it | Separate explicit owner approval; document irreversible grant |
| G10 Integrated/verified | Live source/Studio path references the approved asset | Diff, place, runtime logs, acceptance evidence |
| G11 Released | Included in approved release | Release/build identifier and gate sign-off |

A permission grant may be technically necessary before G6, but the grant target must be an isolated development UniverseId until G9. Do not grant production access in order to perform G6.

## 4. Asset Privacy and experience permission checklist

For every asset record:
- Confirm exact asset type before applying Asset Privacy guidance.
- Asset Privacy creation defaults apply only to newly created Images, Decals and Meshes. It is not retroactive.
- Audio, Animations, Models, MeshParts, Packages and Videos have distinct privacy/permission workflows.
- For asset types governed by Asset Privacy, Open Use is irreversible; never select it merely to simplify a permission error. Other asset types use their own permission workflows.
- Restricted game-level permission grants are permanent and cannot be revoked.
- Collaborator permission to insert or edit is not the same as game-level permission to load at runtime.
- Grant only the intended target UniverseId(s). Confirm if Waiting Room and MatchPlace share a UniverseId; do not infer it from display names or PlaceIds.
- Confirm all dependencies individually. A mesh can still fail because a referenced image/SurfaceAppearance texture is Restricted without an experience grant.
- Creator Store assets may contain scripts. Inspect them and disable unreviewed scripts. Review all child asset permissions and rights before using or repackaging.
- For third-party assets, record exact source/creator and permitted scope. “Available in Creator Store” is not blanket permission to redistribute source files or include restricted dependencies in another asset for sale.

## 5. Type-specific technical checks

### Mesh / MeshPart / Model
- Keep render geometry, collision proxy, interaction attachments and server gameplay geometry separate.
- Inspect CollisionFidelity in Studio visualization. Box, Hull, Default, PreciseConvexDecomposition and Tunable trade precision/performance; PreciseConvexDecomposition is not a 1:1 visual match and has the highest compute cost.
- Test actual traversal, doorway width, steps, cover, shelter entry, objective access and extraction routes using the player rig.
- Record RenderFidelity; Automatic LOD can change detail with camera distance. Confirm Threat silhouettes, landmark callouts and hazard boundaries stay readable.
- Do not set MeshPart.MeshId from Luau; it is not script-writable. Use imported Studio assets or documented AssetService creation/ApplyMesh APIs with pcall/fallback when appropriate.
- Check CanCollide/CanTouch/CanQuery and physics ownership. Decorative geometry must not accidentally block paths or fire gameplay interactions.

### Animation
- Confirm rig compatibility and asset ownership/permissions separately from Animator replication behavior.
- Animator must be server-created and replicated. Non-player Threat rigs require server-loaded/server-started tracks.
- Record source rig and rig generation, track reuse policy and runtime test context.
- Markers are presentation-only; no marker controls hit windows, damage, objectives, escape or rewards.

### Audio
- Audio privacy is separate from Asset Privacy.
- Confirm legal rights, upload constraints, transcode, moderation and exact experience permission.
- Missing/denied audio needs silent/caption/visual fallback and must not block match progression.
- Test on the actual runtime owner and target clients; a local editor preview is not enough.

### Images / Decals / UI textures
- Verify Image/Decal asset type, owner, privacy state, dependency image and exact experience grant.
- Check crop/scale/contrast and fallback for load denial.
- Do not bake critical instructions into an image without accessible UI text.

## 6. Import and verification evidence

Each record must link:
- source file, revision and hash;
- Creator Dashboard asset details and permission page;
- dependency asset list and each dependency record;
- moderation/upload confirmation;
- target development UniverseId permission evidence;
- Studio instance ID and place ID used for the test;
- Output errors/warnings;
- client/server runtime test result;
- screenshots/video for geometry, animation or audio behavior where it adds evidence;
- target device, LOD and streaming condition;
- fallback result when asset denied/missing;
- owner review and release approvals.

No credentials, access codes, private keys, session tokens or purchase data belong in this ledger.

## 7. Current AFTERLIFE status boundary

At the current inspected source snapshot:
- model, animation and audio vault documents are primarily briefs, manifests, prototypes and cue registries;
- the game repository main tree contains design manifests and audio/animation prototypes but no evidenced production imported asset library;
- asset IDs, upload/moderation, permission grants, production runtime loads and release approvals must be individually proven;
- no asset permission grant is authorized by this template.

Refresh the actual GitHub branch, Studio target and Creator Dashboard records before converting this template into live asset rows.

## 8. Mesh export, rig and animation publishing precision

For a general Mesh asset, record:
- TriangleCount for each individual mesh. Roblox's generic modeling specification caps an individual general mesh at 20,000 triangles. Avatar body/accessory classes have their own separate budgets; identify the asset class before applying a limit. The 20,000 figure is a platform ceiling, not AFTERLIFE's preferred visual/performance target.
- GeometryValidation: watertight, no exposed holes/backfaces, non-zero thickness/volume, N-gon review, normals, UV/material state and import warnings.
- RigTransformValidation where skinned: frozen bone/joint transforms, scale 1/1/1, rotation 0/0/0, root joint at 0/0/0, max four bone/joint influences per vertex, and no Root-joint weights.
- AssetClass must state GameOnlyModel/MeshPart, InGameAccessory, AvatarMarketplaceBody, AvatarMarketplaceAccessory or another verified class. Do not assume all cosmetic outfits use avatar Marketplace rules.

For Animation assets, record separate editor and cloud states:
- editor_save_state: not_saved | saved_local_KeyframeSequence | failed
- cloud_publish_state: not_published | pending | published | rejected
- creator_field: individual_or_group_owner
- asset_id: null until cloud Publish succeeds and the returned ID is verified
- If the target is a group-owned game, Animation Editor publication must select the target group as Creator.
- Local Save stores work as KeyframeSequence under ServerStorage/AnimSaves; it is not the published animation asset used by production source.
- One FBX mesh/model export can carry only one animation track. Multiple clips require separate exports and individual asset records.

For Packages, record package owner, version, AutoUpdate state, PackageLink, source package ID, child asset dependencies and whether the local copy has been modified (which disables AutoUpdate). Any package update requires a reviewed child diff and affected-map regression tests.

## Delivery route and version provenance fields

For every asset record, add:
- upload_route: StudioImporter | AssetManager | CreatorDashboard | AnimationEditorPublish | OpenCloudAssetsAPI | OtherVerified
- upload_api_endpoint_or_tool: null until the exact route is confirmed
- api_version_or_beta_status: not_applicable | stable | beta | unknown
- upload_account_context: Individual | Group | GameOwnerViaStudioMCP | OtherVerified
- upload_batch_id: null
- upload_request_sequence: null
- upload_folder_approval: not_applicable | pending | approved
- returned_operation_id: null
- moderation_poll_history: []
- source_git_commit: null
- studio_place_version_before_after: []
- asset_version_history_id: null
- asset_update_supported_by_route: unknown

Do not assume that a route which supports new-asset creation also supports content update. The current Assets API does not support content update for audio, images/decals, meshes or video; the documented content update currently supports FBX model content. Verify the current endpoint before creating an update job.

## 9. Studio Luau AssetService publication and partial-upload reconciliation

Use this section when publishing through AssetService:CreatePlatformContentAsync from Studio MCP, Assistant, a permitted plugin or another documented creator-tool context. Do not use it for an ordinary runtime game script.

Add these fields to the relevant asset operation record:
```yaml
publish_api: AssetService.CreatePlatformContentAsync
publish_context: StudioMCP | StudioAssistant | StudioPlugin | OpenCloudLuauTask | OtherVerified
asset_create_update_capability: verified | denied | unknown
asset_write_scope: verified | denied | unknown
publish_operation_id: null        # Caller-generated, unique for one immutable source snapshot
publish_attempt_id: null
source_snapshot_hash: null
root_asset_type: TBD
root_asset_id: null
root_asset_content_uri: null      # Exact version-pinned Content URI returned
root_asset_version: null
update_target_asset_id: null
update_target_context_support: not_applicable | verified | unsupported | unknown
nested_asset_records: []
nested_asset_publish_complete: unknown
derived_data_warnings: []
structured_error_code: null
structured_error_message: null
structured_error_reason: null
structured_error_retry_after_seconds: null
structured_error_retryable: unknown
partial_upload_possible: false
partial_upload_reconciliation_status: not_required
automatic_retry_permitted: false
retry_approval_record: null
original_datamodel_references_updated: false
published_root_reopened_and_inspected: false
```

### Non-atomic publishing rules

- CreatePlatformContentAsync publishes nested EditableMesh/EditableImage/opaque content before the root model. If a nested upload fails or a rate limit is reached, the root may not be created while earlier child assets remain in the creator's inventory.
- Retrying the whole source model republishes nested content. Do not assume retries are idempotent or that child asset uploads are rolled back.
- The method returns only the root Content URI; do not assume it returns a complete nested asset ID list. Inspect the published root/dependency closure and populate one row per child.
- It operates on a copy. It does not rewrite the original Studio DataModel's local EditableMesh/EditableImage references. Update those references as a separate reviewed change after validating exact returned child/root Content URIs.
- Some derived data may be skipped with Output warnings while the root still uploads. Essential skipped data blocks acceptance.
- A Content URI is version-pinned; preserve the exact URI in the ledger. Do not replace it with an unversioned asset ID without a documented decision.
- UpdateTarget for Model/Plugin/Animation is Studio-only in the current matrix. Mesh/Image UpdateTarget is not yet supported. UpdateTarget in Open Cloud Luau tasks is currently UnsupportedContext; CI/CD versioning uses the documented legacy CreateAssetVersionAsync route until the platform limitation changes.
- UpdateTarget on the root can still publish nested assets as new assets rather than update their existing child versions.

### Retry safety

The structured Error Code/Message may include Reason, RetryAfter or Retryable:
- NotAllowed/Prompted: wait for a new user-initiated action; no automatic prompt loop.
- RateLimited: respect RetryAfter if present, but reconcile any previously created nested assets before repeating the root operation.
- UploadFailed/Retryable=false: backend may have accepted the upload. Do not retry until Creator Inventory/asset state is reconciled.
- UploadFailed/Retryable=true: the root request may not have been accepted, but earlier nested children may still exist. Reconcile them before resubmitting the entire object.
- Wrong capability or argument types may produce string errors before a structured API error. Record exact error and correct the scope/schema, do not bypass it.

No undocumented idempotency key is assumed. Use a unique caller-generated operation ID and immutable source hash, capture the exact result/error, enumerate any already-created assets and explicitly approve any reattempt.

## 10. AI-generated asset provenance and reproducibility fields

For generated meshes, materials, procedural models, avatars, animations or reference-based artwork, add a generation record separate from the uploaded Roblox asset record:

- generation_record_id: null
- generation_tool: TBD (Studio Assistant, Studio MCP generate_mesh/generate_material/generate_procedural_model/generate_avatar/generate_animation, or external tool)
- generation_tool_version: TBD
- generation_feature_status: TBD (stable, beta, preview, unknown)
- generation_date and generation_context: TBD
- generation_prompt_exact and generation_prompt_revision: TBD
- reference_input_path/hash and reference_input_rights: null/TBD
- selected_bounding_part_path, bounding_part_size and transform: null/TBD
- requested_triangle_limit and actual_triangle_count: null
- procedural_parameters: empty until recorded
- procedural_generator_source_path/hash: null
- generated_folder_path: null
- segmentation_plan and preview_selection_evidence: empty until recorded
- generated_output_path/hash: null
- manual_edit_source_path/hash: null
- rejected_generation_variants: empty list
- generation_quota_window_observed: null

For a generated R15 animation also record rig target, duration, source R6 AnimationId (if converted), clip-editor revision, key-pose edits, Save-to-Roblox result, actual cloud AnimationId and rig-compatibility evidence.

For a procedural model, preserve generator module/source and parameter schema separately from generated output. A GeneratedFolder location is not an asset ID, package or production approval.

A prompt or reference image can contain protected/third-party material. Verify rights for the reference image before generation and preserve its provenance; generated output does not erase rights obligations from the input.
