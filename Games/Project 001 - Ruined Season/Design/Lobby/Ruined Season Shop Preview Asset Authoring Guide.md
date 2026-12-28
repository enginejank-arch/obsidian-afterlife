# Ruined Season Shop Preview Asset Authoring Guide

**Status:** Implementation contract; no preview assets approved  
**Runtime folder:** `ReplicatedStorage.ShopPreviewAssets`  
**Asset key:** exact stable `CosmeticId`

## Purpose

Define safe, deterministic client-only preview assets for the Junction Outfitter & Exchange. This guide does not approve any cosmetic concept, model, texture, accessory, animation, or sale listing.

## Supported asset forms

Each direct child of `ReplicatedStorage.ShopPreviewAssets` must be named with the exact catalog `CosmeticId`.

### Model — static 3D preview

Use a `Model` for a complete static presentation, including Threat silhouettes, outfit mannequins, profile props, or cosmetics that cannot safely attach to the player's current avatar.

- Include only approved geometry, textures/materials and visual components.
- Include a sensible pivot and nonzero bounding box.
- Do not include scripts, LocalScripts, tools, remotes, prompts, click detectors, gameplay hitboxes or runtime controllers.
- Keep authored scale/bounds reasonable for camera framing.
- Do not imply gameplay capability or power that the cosmetic does not grant.

### Accessory — local Survivor avatar try-on

Use an `Accessory` only for a wearable item intended for a Survivor-compatible avatar. The client clones the local character, requires a Humanoid and Handle Attachment, requires a matching Attachment on the cloned avatar, attaches a cloned Accessory, and renders the result in a local ViewportFrame.

- Catalog entry must explicitly declare `Compatibility.Survivor = true`.
- Handle must be a BasePart and contain the correct named Attachment for supported rig(s).
- The client checks for a matching avatar Attachment, calls `Humanoid:AddAccessory()` on the cloned avatar, and verifies an Accessory Weld. If client-side attachment does not create the expected weld, it attempts `Humanoid:BuildRigFromAttachments()` on the clone and verifies again; otherwise it destroys the preview clone and falls back safely.
- Test every supported rig, including R6/R15 if both are intended.
- Use a clean Handle with correct attachment orientation and bounds.
- No scripts, animation controllers, prompts, click detectors or gameplay logic.
- If character cloning or attachment matching fails, use the image/placeholder fallback; never force attachment.

Accessory try-on is preview-only. It never equips the item or writes inventory/profile state. Full clothing/outfit replacement, Threat rig try-on and emote animation playback are not implemented.

## Client safety boundary

ShopController clones assets into a local `ViewportFrame` / `WorldModel`, removes scripts and interactive descendants, anchors preview geometry, disables collision/touch/query where available, and uses a local camera. Preview assets must never be parented to `Workspace`, attached to the live character, or sent to the server.

## Fallback order

1. Local Model or eligible Accessory keyed by CosmeticId.
2. Approved catalog preview image and AltText.
3. Explicit unavailable placeholder.

A missing asset does not justify exposing a Draft listing or blocking the shop panel.

## Approval packet

Record CosmeticId, display name, owner/provenance/license, asset type, supported rig(s), scale/pivot, compatibility/slot, gameplay-neutrality review, preview image/AltText, localization/accessibility, performance budget, Studio evidence, reviewer and version/hash.

## QA

- [ ] Exact CosmeticId asset key.
- [ ] Catalog item approved for public presentation; Draft remains hidden.
- [ ] No scripts, remotes, prompts, click detectors, tools or gameplay logic.
- [ ] Camera framing works on desktop/mobile.
- [ ] Attachment names/orientation match each supported rig.
- [ ] Missing/incompatible assets fall back safely.
- [ ] Try-on never mutates live character, profile, inventory or equipped state.
- [ ] Close/switch/refresh/respawn clean up preview clones.
- [ ] Preview clone never enters Workspace or replicates.
- [ ] Studio tests cover R6/R15, no character, malformed asset and mobile cases.

## Current state

The runtime folder is mapped but contains no approved Model or Accessory assets. All 18 planning catalog entries remain Draft and hidden. This guide is an authoring contract, not proof of final assets or production QA.


### Runtime attachment verification

The current client implementation validates that the Accessory Handle is a BasePart and that a same-named Attachment exists on the cloned avatar. It calls `Humanoid:AddAccessory()` on the clone, verifies that the accessory is parented to the clone and has an Accessory Weld, and attempts `Humanoid:BuildRigFromAttachments()` if the client-side weld is missing. If a valid weld still cannot be confirmed, the preview clone is destroyed and the image/placeholder fallback is used. This is a defensive runtime path; Studio testing on each approved rig remains mandatory.


## Roblox API references

- [Humanoid:AddAccessory](https://create.roblox.com/docs/reference/engine/classes/Humanoid#AddAccessory) — attachment matching and the client-side weld caveat; the implementation verifies the resulting weld and attempts `BuildRigFromAttachments()` on the clone when necessary.
- [WorldModel](https://create.roblox.com/docs/reference/engine/classes/WorldModel) — local ViewportFrame character/model presentation and lifecycle considerations.

## Owner approval and source artwork update — 2026-12-28

The current owner-approved V1 directive supersedes the older sentence above that all 18 planning entries remain Draft as a design-approval state. Their catalog presentation is approved for production work. The source repository has begun that work in `Art/Shop/V1`: 18 stable CosmeticIds each have an original square icon, landscape thumbnail, description, compatibility record, alt text, provenance statement and content hashes. See the canonical source manifest `Art/Shop/V1/catalog.json`.

These SVGs are source presentation artifacts only. They have not been uploaded to Roblox, inserted into `ReplicatedStorage.ShopPreviewAssets`, or integrated into ShopService snapshots. No Roblox asset/product IDs, sale state, grant definitions or purchase evidence are claimed. Keep the live UI's unavailable fallback until the actual import and runtime integration steps are complete.

The source `runtimeCatalogProjection` mirrors the present `CosmeticCatalog`/`ShopService` shape (`DisplayName`, `Description`, `Category`, `EquipSlot`, `Compatibility`, `ThreatId`, `Status`, and `Preview.ImageAssetId`/`Preview.AltText`). Its image ID is intentionally null and its lifecycle remains Draft. Agent 1 owns server catalog publication; see the source `Art/Shop/V1/catalog.json` for the 18-item handoff.
