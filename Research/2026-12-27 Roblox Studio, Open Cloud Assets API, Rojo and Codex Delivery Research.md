# AFTERLIFE — Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research

**Date:** 27 December 2026  
**Document ID:** RS-ROBLOX-DELIVERY-001  
**Status:** Platform research and proposed AFTERLIFE delivery contract. No Studio connection, asset upload, place publish, permission change or source-code mutation occurred during this pass.

## 1. Executive findings

Separate four systems and their authority:
1. **GitHub:** Luau source, project mappings, toolchain, contracts, PR review and build/release ledgers.
2. **Roblox Studio / Team Create / Creator Dashboard:** place DataModels and, under a partially managed workflow, maps, terrain, authored UI and packages.
3. **Roblox Assets API / Studio Importer:** actual asset upload/import, moderation, asset versions and runtime permission.
4. **Codex + Roblox Studio MCP:** privileged local connection into Studio for DataModel inspection, script editing, Luau execution, playtests, screenshots, saves and (when separately permitted) publishing/Open Cloud actions.

A Git commit is not a Studio save. A Studio save is not a publish. An uploaded asset is not proof that the game can load it. An MCP call is not proof of a successful player-visible result.

## 2. Current AFTERLIFE source facts

Fresh read-only inspection of enginejank-arch/Afterlife main:
- Main SHA: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708.
- default.project.json maps src/server into ServerScriptService.Afterlife.
- match.project.json maps src/server/Services and the MatchPlace bootstrap into server-side MatchPlace containers.
- No committed src/client or src/shared tree appeared in the inspected main snapshot.
- Main README describes an initial server-side foundation, not a complete or production-ready V1. Actual map assets were not present in that inspected source baseline.

These observations apply only to the inspected Git tree. They do not prove what exists in unpublished Studio places or Creator Dashboard inventories. Codex must refresh repository refs and inspect the actual Studio DataModel before implementation.

## 3. Recommended ownership model: partially managed (proposal only)

Roblox documents Studio-native, partially managed and fully managed workflows:
- Studio-native: Studio place is source of truth for everything.
- Partially managed: Git is source of truth for code; Roblox places are source of truth for models, terrain and UI.
- Fully managed: Git is source of truth for the entire game; CI builds and publishes the places.

Roblox describes partially managed as a good fit for multi-programmer, multi-place projects and says most teams do not need fully managed Rojo complexity.

**Recommended AFTERLIFE starting point:** partially managed, pending owner approval and actual Studio inspection.

| Domain | Candidate source of truth | Required evidence |
|---|---|---|
| Luau code | GitHub game repository | Branch, commit SHA, source path, PR |
| Rojo mappings/toolchain | GitHub game repository | Mapping revision and pinned tool versions |
| Domain contracts/Codex instructions | GitHub-backed Afterlife vault | Canonical path and revision |
| Map geometry/terrain/layout | Roblox Studio place / Team Create | Place version, MapId/MapVersion, model/package versions |
| Authored UI layouts | Roblox Studio place unless explicitly file-managed | Place version, UI contract and captures |
| Reusable authored models | Roblox Packages | Package owner, ID/version, PackageLink and AutoUpdate |
| Editable Blender/audio/SVG sources | Controlled production source storage | File hash, revision, rights, ledger link |
| Roblox uploaded assets | Roblox asset records | Asset ID, owner, moderation, permission and version |
| Deployment | Roblox published place version | Place/Universe IDs, Version History entry and publish notes |

Do not change project mappings to include Workspace or complete place content until source ownership and actual DataModel paths are inspected and approved.

## 4. Roblox Studio MCP: Codex connection and operating contract

Roblox Studio has a built-in MCP server that communicates with external AI clients over local stdio. Roblox currently lists Codex CLI among Quick Connect clients.

The documented tools include:
- list_roblox_studios, open_place, close_place, get_studio_state;
- search_game_tree, inspect_instance, script_read, script_search, script_grep, multi_edit;
- execute_luau, get_console_output, screen_capture, start_stop_play;
- navigation and player-input simulation;
- asset search/insertion and asset generation;
- save_place.

save_place creates a saved place version (or writes a local place file) and can attach a Version History note, but **never publishes**.

### 4.1 Connection procedure

1. Update Roblox Studio and install/update Codex CLI.
2. In Studio: Assistant → … → Manage MCP Servers → enable “Enable Studio as MCP server”.
3. Use Quick Connect to enable Codex CLI when available. Otherwise use the JSON or CLI configuration shown by the current Studio setup panel.
4. Confirm Studio displays a connected-client indicator.
5. In Codex, perform a read-only list_roblox_studios call and record the exact studio_id, place ID, play state and target.
6. Do not write until the exact intended Studio session and place are verified.

Every Studio MCP operation includes studio_id. Re-list sessions after closing/reopening because the Studio instance ID can change. One Studio instance has only one place open; opening another may close the current place. A connected client can read or modify any place the Studio user can open, not merely the currently open place. Connect only a trusted client.

**Connection truth:** A vault prompt or local MCP config is not proof of connection. Verify using the Studio connected-client indicator and a real read-only tool call.

### 4.2 Save and publish are separate

- save_place saves a new place version and may attach a Version History note.
- It does not publish and does not make changes visible to players.
- Publishing is a separate action requiring the appropriate scope and explicit release authorization.
- Version History can search/filter versions, record collaborators, add save/publish notes and restore a prior version.
- Restoring a prior version creates a new version; it does not automatically publish. Replacing a live public version requires publishing the restored version and restarting servers where applicable.

Every implementation report must separately state Git commit, Studio save/version, playtest status, published version and player-visible production status.

## 5. Open Cloud through Studio MCP: security and permissions

Studio MCP can invoke Open Cloud without placing an API key in the MCP client. Studio manages authorization; the external client does not see the credential. Permissions are per game and per person. Each collaborator configures their own access.

Current documented controls:
- Access levels include Safe, Balanced, Full access and Custom. Full includes high-risk operations such as Robux-impacting actions, player consequences, security/credentials and live publishing.
- Publish & manage assets permissions cover asset upload/status, sharing, Creator Store listings, place publishing and thumbnails.
- Uploads are restricted to folders explicitly approved in MCP Permissions. A client cannot move an arbitrary file into an approved folder to bypass this restriction.
- Only the user can change MCP permissions. The client cannot enable a scope for itself.
- Studio MCP permissions are separate from Game Settings → Security → Enable Studio Access to API Services.
- DataStoreService and MemoryStoreService invoked through execute_luau use the live stores for the open experience. Use a separate development experience/UniverseId for persistence tests.
- HTTP requests need Connect to the internet and an explicit allowed-domain list.
- Some endpoints may reject the Studio MCP token even when the relevant scope is enabled; the client must report the error, not bypass it.

### 5.1 AFTERLIFE scope policy

- Default to read-only/low-risk discovery.
- Enable asset read/write only for an owner-approved upload task and approved export folder.
- Do not keep Full access enabled as a standing default.
- Do not enable monetization, player-consequence, security/credential, production data-write or live-publish scopes for ordinary asset research.
- Enable live place-publish scope only in an approved release task after staging verification.
- Record game, person, target Studio session, enabled scopes, approved upload folders and task purpose.
- Revoke task-only scopes when the work ends.

## 6. Choose the correct asset ingestion path

### 6.1 Studio Importer — default for newly authored custom assets

Use Studio Importer when it provides the needed preview and validation:
- Meshes: FBX, OBJ or glTF.
- Images: PNG, JPG/JPEG, GIF, TGA or BMP where supported.
- Audio: OGG, MP3, FLAC or WAV.
- Video: MP4/MOV within platform requirements.
- Supported 3D imports can include PBR textures, multiple mesh objects/hierarchies, rigging, skinning, animation data and avatar components.

Importer surfaces warnings/errors and provides a preview before import. For imported models, Copy Asset ID returns the Model asset ID. A Decal import can create a separate Image asset; texture properties such as Decal.ColorMapContent require the Image asset ID, not the decal container ID.

Do not blindly enable immediate “Upload To Roblox” on every exploratory import. Use the documented preview/local workflow where the task needs iteration without creating duplicate assets.

### 6.2 Open Cloud Assets API — only when the exact type is supported

The Open Cloud Assets API supports new asset creation, metadata updates, version inspection/rollback, checking operations and some content-version updates. The endpoints are currently documented as beta and may change.

Current content-upload rules:
- The usage guide's overview says one asset per create/update content request, up to 20 MB. Its Video row separately lists a 3.75 GB ceiling, so the same page contains an apparent overall-size contradiction for video. Do not rely on the 3.75 GB figure for an API upload until the exact endpoint and request limits are verified; for non-video content, use the 20 MB stated cap unless the current endpoint documentation says otherwise.
- Audio: MP3/OGG/WAV/FLAC; up to 7 minutes; Open Cloud Assets API quota currently says 100 uploads/month if ID-verified and 10/month if unverified; content update is unavailable.
- Image/Decal: PNG/JPEG/BMP/TGA and under 8000×8000. Upload as Image when a texture Image ID is needed. Decal upload also creates a separate Image asset; content update is unavailable.
- Mesh: content endpoint accepts only model/x-file-mesh-data downloaded from the Asset Delivery API. Use Studio Importer for new custom meshes. Content update is unavailable.
- Model: FBX, glTF, GLB, RBXM or RBXMX. Custom models become a Model container with MeshParts and are uploaded as packages. RBXM/RBXMX edited outside Studio may fail or not function.
- Animation: RBXM/RBXMX. Externally edited files may fail or not function. Animation Editor Publish is the default pipeline unless the exact Open Cloud file route is verified.
- Video: MP4/MOV, up to five minutes, 4096×2160, 3.75 GB and 20 uploads/day for 13+ ID-verified users; content update unavailable.
- Asset content updates currently support FBX files and create a new version. Metadata updates are separate and do not use the same content-upload limits.

### 6.3 Audio quota distinction — separate paths

Do not conflate two different documented quota schedules:
- The Roblox Audio Assets page documents Studio/Asset Manager/Creator Dashboard imports at 2,000 free audio assets per 30 days if ID-verified and 100 per 30 days if unverified.
- The Open Cloud Assets API usage guide separately documents 100 audio uploads/month if ID-verified and 10/month if unverified.

The two official pages conflict about the quota for Open Cloud uploads: the Audio Assets page lists 2,000/100 per 30 days and says its import options include Open Cloud, while the Assets API guide's Audio row lists 100/10 per month. These figures may reflect different endpoints, account/verification states or documentation lag; current documentation does not reconcile the difference. Do not present either as a universal quota or plan a large batch around the higher figure. Confirm the actual quota shown for the exact upload route/account or run a small approved upload test before estimating the production audio batch. This is a live documentation conflict and must remain flagged until Roblox clarifies it.

### 6.4 Asset ownership and identifiers

- Direct Open Cloud Create Asset requests include a creationContext creator: user ID or group ID. Record the owner chosen.
- Studio MCP asset uploads are documented as owned by the game's owner; group-owned experience uploads go to the group.
- Models uploaded through the Assets API become packages. Track Package ID, version, PackageLink and child dependencies.
- Keep Image ID, Decal ID, Model ID, Package ID, Animation ID, semantic AnimationKey and AudioKey in distinct fields.
- Upload creation is a persistent action; it does not prove moderation, runtime permission, placement, integration or release.

## 7. GitHub, Rojo and Studio source synchronization

Roblox describes partially managed as a good fit for multi-programmer/multi-place teams: Git owns code; Studio owns authored models, terrain and UI; Team Create and Packages support content authoring; Version History supports place rollback. Fully managed Rojo adds substantial model/asset/merge/CI complexity.

### 7.1 Existing AFTERLIFE mappings

Current main has:
- default.project.json: src/server → ServerScriptService.Afterlife.
- match.project.json: server services plus MatchPlace bootstrap → server-side MatchPlace containers.

No client/shared source tree appeared in the inspected main. Do not invent client/shared mappings or map asset paths. Define those only after inspecting Studio and approving client architecture.

### 7.2 Pin toolchain and protect target place

- Pin Rojo and other CLI tools with Rokit/per-project configuration.
- Once exact PlaceIds are verified, set Rojo servePlaceIds for each project file to prevent live sync to the wrong place.
- Set placeId and gameId only from verified experience values.
- Never fill current zero PlaceId sentinels with guessed IDs.
- Review every project mapping change in a PR.

### 7.3 Rojo Syncback is a dangerous one-time snapshot

Rojo Syncback is not continuous two-way sync. It imports a saved Studio place/model snapshot and may rewrite/create/delete repository files. A stale snapshot can overwrite newer source.

Mandatory process:
1. Save a Studio snapshot and record the Git commit/branch the place was based on.
2. Keep snapshots/builds outside tracked source or explicitly ignored.
3. Use a narrowly scoped Syncback mapping for one model/region/UI subtree.
4. Run Syncback with dry-run/list and inspect every proposed path.
5. Apply only on a clean disposable branch; stage and inspect status, diff statistics and all text diffs.
6. Review binary RBXM files in Studio; Git cannot provide useful instance-level diffs for them.
7. Keep Terrain and unsupported binary data outside Syncback unless the exact pinned tool can round-trip it.
8. Rebuild using the full production project mapping; open the rebuilt place in Studio and inspect scripts, models and references.
9. Run smoke/regression checks, create a second snapshot and dry-run it. Investigate recurring changes.
10. Merge only through a reviewed PR with a content/binary reviewer.

Never run broad Syncback unattended against main or a production branch.

### 7.4 Release crosswalk

Every release candidate binds:
- game repo branch and exact commit;
- Rojo mappings and pinned toolchain versions;
- verified UniverseId and per-place PlaceIds;
- Studio Version History save/published versions and notes for each place;
- MapId/MapVersion, manifest/content/catalog digests and package versions;
- asset registry revision and exact RobloxAssetIds/dependency versions;
- Studio MCP session ID, target place, enabled scopes and approved upload folder;
- build artifact hash, test report, Output logs, profiler evidence and owner approval.

A release is not reproducible if these records are not cross-linked. Never infer the active Studio place version from the Git commit.

## 8. Codex implementation protocol

1. Discover exact Git branch/SHA, map IDs, group owner, Studio sessions, target DataModel, asset registry and MCP permissions. No writes.
2. Confirm each domain's source-of-truth location so Git and Studio do not become competing writers.
3. Import one representative asset in development; inspect previews, warnings, rights and permission before scaling.
4. Record actual returned asset IDs and complete dependency closure.
5. Insert/integrate in a development place; save a Version History note; do not publish.
6. Verify runtime load, permissions, collision/LOD/streaming, animation/audio, Output logs, client/server behavior and fallbacks.
7. Commit source/config/registry updates in Git and review by PR.
8. Stage in an isolated development experience; test cross-place behavior and live-like dependencies.
9. Release only after explicit owner approval; enable only required production publish scope; record Version History notes and release crosswalk; publish and verify.
10. Roll back only under an approved recovery plan. Place Version History restore does not itself publish.

## 9. Codex failure modes to prevent

- Stale Studio snapshot overwrites newer Git source.
- Broad Syncback rewrites/deletes unrelated instances.
- Importer uploads duplicates during exploratory asset iteration.
- Assets API is used for a content type or update operation it does not support.
- Studio audio-import quota is confused with the separate Open Cloud Assets API quota.
- Decal ID is used where Image ID is required.
- Model upload becomes a Package but PackageLink/version/dependencies are not recorded.
- Wrong user/group creator ownership blocks access or prevents future handoff.
- Full MCP access becomes a default and exposes unnecessary live publish/monetization/data-write operations.
- save_place is reported as publishing.
- Rojo live sync targets the wrong PlaceId because servePlaceIds is unset.
- Stale studio_id is reused after a place/session switch.
- API keys are pasted into Git, prompts or project configuration.

## 10. Official references

- [Compare file-based workflows](https://create.roblox.com/docs/projects/file-based-workflows)
- [Rojo overview](https://create.roblox.com/docs/projects/rojo)
- [Rojo Syncback](https://create.roblox.com/docs/projects/rojo/syncback)
- [Rojo project format](https://rojo.space/docs/v7/project-format/)
- [Connect to Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp)
- [Use Open Cloud with Studio MCP](https://create.roblox.com/docs/studio/mcp-open-cloud)
- [Open Cloud Assets API](https://create.roblox.com/docs/cloud/guides/usage-assets)
- [Studio Importer](https://create.roblox.com/docs/studio/importer)
- [Audio Assets](https://create.roblox.com/docs/audio/assets)
- [Version History](https://create.roblox.com/docs/projects/version-history)
- [Packages](https://create.roblox.com/docs/projects/assets/packages)
- [Rokit](https://github.com/rojo-rbx/rokit)

**Status:** Research and proposed process only. No Studio MCP connection, permissions grant, asset import/upload, Rojo Syncback, place save/publish, asset update, DataStore write or deployment was performed.
