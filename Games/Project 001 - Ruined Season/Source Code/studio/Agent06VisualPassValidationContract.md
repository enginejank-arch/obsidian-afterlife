# Agent 06 — Five-Map Visual and Landmark Prototype Safety Validation Contract

**Date:** 2026-12-28  
**Status:** Validator source updated; Studio execution not performed  
**Script:** studio/ValidateFiveMapVisualPass.lua  
**Prerequisite:** Run the greybox generator, visual pass and landmark prototype pass in Roblox Studio.

## Purpose

Protect the boundary between decorative visual greybox dressing and gameplay-authoritative map content. Both visual and landmark passes remain prototype-only and must not silently become production geometry or create hidden interactions.

## Enforced invariants

- Exactly the five V1 MapIds are present, each once.
- Every map has VisualPass_PrototypeOnly, LandmarkPass_PrototypeOnly and ThreatPresentation_PrototypeOnly folders.
- All three folders carry PrototypeOnly=true and RuntimeReady=false.
- Every decorative BasePart carries PrototypeOnly=true and Anchored=true.
- Decorative BaseParts have CanCollide=false, CanTouch=false and CanQuery=false.
- No executable scripts, prompts, click detectors, Sound instances, Humanoids, AnimationControllers or Animators exist in any prototype folder.
- No BasePart name is an exact gameplay-semantic token or combines one with a marker, volume, zone, trigger, anchor, node, target, point, pickup, interactable, interaction, prompt, boundary, route, exit, checkpoint or gate identifier. Descriptive signage names remain permitted.
- Prototype lights have shadows disabled.
- The map model itself remains RuntimeReady=false and has all three prototype status attributes.
- Reports part, light, GUI and transparent-part counts for later review.

## Explicit non-claims

A passing result does not establish visual quality, map-brief compliance, grayscale or phone-scale readability, device performance, collision/traversal/navigation correctness, objective/hazard correctness, approved material values, production asset rights, runtime integration or production readiness. This script has not been executed in Roblox Studio.

No polygon, texture, light-count or memory thresholds are imposed. Those require an approved device baseline and measured evidence.

## Ownership

Agent 06 owns visual-pass isolation and visual readability requirements. Agent 03 owns map manifests, physical map content and MapLoader contracts. Agent 04 owns client presentation and runtime UI. Agent 05 owns gameplay semantics. Agent 07 owns audio semantics and cue assets. Agent 08 reviews evidence only within the active QA authorization boundary.

## Verification record

- Source committed: yes.
- Static source review: performed.
- Roblox Studio execution: not performed.
- Result: not yet verified.

### Static source checks performed

- 17 landmark region IDs and five Threat presentation anchors were matched against the current Agent 03 greybox generator; no missing region names were found.
- All three Agent 06 Studio scripts contain a Studio-only guard. The current default.project.json maps only src/server and src/client; no studio path is mapped into the runtime DataModel.
- Both builders set anchored, non-collidable, non-touchable and non-queryable prototype geometry and keep RuntimeReady=false.
- Validator coverage includes all three prototype folders and map-level status flags; every LandmarkPass and ThreatPresentation Model must carry a non-empty ModelId. All 22 assigned ModelId values were matched against the canonical 3D Model Asset Catalog.
- 132 unique extracted decorative part-name tokens were checked against the compound gameplay-name classifier; no flagged names were found. The classifier self-tests include ThreatSpawnMarker, ObjectiveNode, HazardBoundary, InteractionPrompt and the permitted CampgroundShelterSign.
- These checks are source inspection only. They do not replace Luau compilation, Studio execution or visual review.

### Legacy root-name compatibility

The validator consumes Agent 03's existing Workspace.AfterlifeGreyboxMaps root because that is the current Studio prototype hierarchy. This is a legacy compatibility identifier, not the current game title or a runtime DataModel name. Do not rename it through blind text replacement. If Agent 03 migrates the root to a RuinedSeason name, update the builder, all dependent utilities and place assets together after compatibility review.
