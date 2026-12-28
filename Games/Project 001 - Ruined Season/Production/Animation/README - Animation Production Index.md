# Ruined Season — Animation Production Index

**Scope:** Project 001 animation specifications, naming, asset handoff and eventual integration evidence.  
**Status:** Two original Warden attack-anticipation candidates were published and tested on a generated R15 rig; both failed hand/face readability review. A generated and dressed Warden R15 candidate is saved in the Hollow Forest place as a non-runtime Studio artifact. The model still needs a production pass and animation redo.

## Canonical specification

- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]] — proposed identity, naming, handoff and validation standard. It does not authorize asset IDs, upload, implementation or runtime integration.
- `D:/Downloads/ruined season/ruined season/Art/Threats/Warden/animations.json` — source-side record for the Warden Studio model, both reviewed animation candidates and their rejection evidence.
- Hollow Forest saved place version 13 contains `ServerStorage.RuinSeasonArtCandidates.Warden Candidate` with the original generated R15 model and seven non-collidable silhouette dressing parts. The model is candidate-only and has no verified cross-place asset ID.

## Concept source library

- [[Products/Generated Asset Packs/Animation Prototypes/README - Animation Prototype Library]] — 13 pack documents and 38 editable SVG motion studies.
- [[Products/README - Products]] — product/asset lifecycle authority.
- [[Games/Project 001 - Ruined Season/Production/README - Production Index]] — cross-discipline production index.

## Lifecycle and evidence requirements

Track each selected clip through concept, owner approval, rig/authoring, review, rights/provenance, import, runtime integration, accessibility/performance validation and release. Record stable identity, owning rig/character, animation priority/state, cancellation/interruption behavior, source file, asset ID, owner, dependencies and acceptance evidence. The two Warden clips have published IDs and KeyframeSequences, were played on the Studio candidate rig, and failed visual review because their sampled poses bring a hand across the face. Neither is integrated.

**Boundary:** Animation is presentation. It does not own movement, combat, interaction, objective progress, escape, damage, rewards or match outcomes.

## Warden and Bellman generated candidates — 2026-12-28

The AvatarGen jobs recorded in source provenance have completed. Hollow Forest Team Create v15 contains `ServerStorage.RuinSeasonArtCandidates.Warden Field Pursuer R02`; Rookery Fairgrounds Team Create v12 contains `ServerStorage.RuinSeasonArtCandidates.Bellman Midway Toll R01`. Both are original R15+ AvatarGen candidates with Studio-authored primitive silhouette dressing. Warden's seven added parts widen the hood/mantle/cloak silhouette. Bellman's five added brass/dark-enamel cylinder parts form the R01 dressing. A further original Studio mesh-generated bell housing was fitted to an R02 Bellman clone and saved to Rookery Team Create v13; its published asset ID is recorded as `119374205620752` in the source Bellman registry.

Both models are candidate-only with `RuntimeReady=false` and `ProductionReady=false`; AvatarGen returned no numeric persistent asset ID for either. No candidate was imported into a runtime map or threat service. The source `Art/Threats/Warden/animations.json` and `Art/Threats/Bellman/animations.json` hold prompts, job IDs, place versions, dressing revisions and review limitations. The old model path/version statements in the section above refer to the earlier Warden candidate checkpoint and are historical.
