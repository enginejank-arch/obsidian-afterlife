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
