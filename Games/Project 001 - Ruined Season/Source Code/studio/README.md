# Ruin Season — Studio Authoring Utilities

**Authority:** canonical vault source. External repository copies are derived export snapshots.

## Scope

This folder contains manual Roblox Studio authoring/validation utilities. These scripts are not runtime-mapped modules and do not belong in production server/client containers.

## Current Agent 06 utilities

- BuildFiveMapLandmarkPrototype.lua — creates map-specific, non-interactive landmark silhouette studies under LandmarkPass_PrototypeOnly.
- BuildFiveThreatPresentationPrototype.lua — creates three embodied-hunter silhouette studies and two environmental-controller presentation studies, without gameplay logic.
- ValidateFiveMapVisualPass.lua — read-only validation of visual, landmark and Threat presentation prototype isolation.
- Agent06VisualPassValidationContract.md — exact validator invariants and non-claims.

## Prerequisites and source reconciliation

The utilities expect the five-map greybox hierarchy and the existing VisualPass_PrototypeOnly folder. The current greybox generator and visual-pass implementation are being maintained in Agent 03's Afterlife branch. Their canonical-vault source synchronization must be coordinated with Agent 03 before this folder is considered a self-contained Studio toolchain.

## Safety

- Run only in Roblox Studio.
- Run only against disposable greybox copies.
- Prototype geometry has CanCollide, CanTouch and CanQuery disabled.
- No generated geometry is gameplay-authoritative.
- Do not copy output into production templates.
- All maps remain RuntimeReady=false.
- A validator pass is not evidence of visual quality, performance, traversal, multiplayer correctness or release readiness.

## Run order (Studio, disposable greybox only)

1. Agent 03: BuildFiveMapGreyboxes.lua.
2. Agent 03: BuildFiveMapVisualPass.lua.
3. Agent 06: BuildFiveMapLandmarkPrototype.lua.
4. Agent 06: BuildFiveThreatPresentationPrototype.lua.
5. Agent 06: ValidateFiveMapVisualPass.lua.

The first two scripts remain maintained in Agent 03's derived Afterlife branch and are not silently copied into this Agent 06 source increment. Agent 03's canonical-vault synchronization/review is still required before this folder is a self-contained toolchain. The Agent 06 scripts are mirrored exactly between this vault branch and the derived Afterlife branch.

**Placement in the run sequence:** execute the Agent 06 builders after step 4 (Agent 03 visual dressing) and before the final visual review. The Agent 03 template installer does not copy these Agent 06 folders into ServerStorage; they remain Workspace-only review studies by design. Re-run the Agent 03 validator/installer according to Agent 03's instructions if you change the underlying greybox content.
