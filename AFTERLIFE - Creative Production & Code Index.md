# AFTERLIFE — Creative Production & Code Index

**Updated:** 2026-12-26  
**Purpose:** One expandable filing system for ideas, specifications, code prototypes, generated assets, and production-ready candidates.  
**Authority:** This index organizes material; it does not approve designs, integrations, purchases, or releases.

## 1. The six production domains

| Domain | What belongs here | Canonical home |
|---|---|---|
| Audio & sound | Sound ideas, cue language, soundscape design, audio specs, audio code | [[Research/00 - Deep Research Navigation]] · [[Audio/AFTERLIFE Audio Controller Prototype Review]] · `Code/Audio/` |
| UI & HUD | Screen concepts, HUD systems, interaction patterns, UI code | [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]] · [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] · `Code/Client/UI/` |
| Animation | Motion language, storyboards, timing, state transitions, animation prototypes | [[Research/AFTERLIFE Animation Idea Library and Production Blueprint]] · [[Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard]] · [[Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 001 - Gameplay Readability]] |
| 3D models | Character, creature, prop, equipment, landmark, environment model briefs | [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]] · [[Products/README - Products]] |
| Visual assets | VFX, icons, textures, decals, maps, diagrams, generated visual packs | [[Products/README - Products]] · [[Research/00 - Deep Research Navigation]] |
| Product & experience systems | Candidate portfolios, cosmetic packages, validation and telemetry | [[Products/README - Products]] · [[Research/2026-12-26 AFTERLIFE Evidence-to-Product Intelligence System]] |

## 2. Material lifecycle — never collapse these states

1. **Idea** — raw concept; preserve it even when low priority.
2. **Research** — evidence, reference, heuristic score, or hypothesis.
3. **Candidate** — selected for further consideration; not approved.
4. **Specification** — requirements, dependencies, constraints, and acceptance criteria.
5. **Prototype** — authored code or a visual/motion/audio mock; not integrated or tested unless explicitly recorded.
6. **Owner-approved** — human decision is recorded with date and scope.
7. **Integrated** — present in the game source repository; source presence is not runtime proof.
8. **Verified** — verification method and evidence are recorded.
9. **Released** — published/deployed state and version are recorded.

A document may link to later stages, but its status must not be silently promoted. Research rankings are heuristic unless measured evidence is cited.

## 3. Repository boundary

- **Vault repository:** `enginejank-arch/obsidian-afterlife`. Stores design, research, contracts, registers, and vault-only prototypes.
- **Game source repository:** `enginejank-arch/Afterlife`. Stores actual game-source Luau and project files.
- Never treat a vault prototype as integrated game source.
- Never copy a prototype into the source repository merely because it exists here.
- Source implementation, Studio/runtime execution, testing, publishing, deployment, and human playtesting remain separate gated activities. Follow the current owner-approved project boundary and readiness register.

## 4. Code filing standard

All executable code prototypes authored for the vault belong under `Code/`, grouped by runtime responsibility:

- `Code/Audio/` — sound catalogs, soundscape manifests, audio directors, cue schedulers, audio controllers.
- `Code/Client/UI/` — theme, reusable UI components, screen compositions, navigation/router code.
- `Code/Client/HUD/` — HUD controllers, widgets, view-model adapters, accessibility presentation.
- `Code/Client/Animation/` — presentation-side animation controllers and state-to-animation adapters.
- `Code/Shared/` — pure shared types, constants, schemas, and deterministic helpers only when genuinely shared.
- `Code/Tools/` — offline authoring, validation, conversion, and content-pipeline utilities.
- `Code/Experiments/` — isolated prototypes that do not yet have a stable subsystem home.

Keep design explanation in `Design/`, `Architecture/`, or `Research/`; do not bury long prose inside source files. Every code prototype gets a short header stating purpose, intended execution side, dependencies, authority boundary, current status, and promotion blockers. Do not add fake asset IDs, credentials, PlaceIds, or claims of execution.

## 5. Asset and specification filing

- Research banks and raw inspiration stay in `Research/`.
- Evergreen visual, audio, animation, and model specifications stay in their subject design/catalog folders.
- Dated production batches and generated-asset briefs stay in `Products/Generated Asset Packs/`.
- Animation prototype source/artifacts stay in its dedicated animation prototype folder until a canonical asset registry promotes them.
- Actual binary deliverables must be clearly distinguished from written briefs and concept-only source.
- Do not file a concept brief as a finished asset.

## 6. Stable identity and naming

Use a stable domain prefix and sequential identifier for new authored items; never recycle an ID:

- `AUD-CUE-###` audio cue / soundscape element
- `UI-SCR-###` screen or UI component
- `HUD-###` HUD concept or widget
- `ANIM-###` animation / motion sequence
- `MOD-###` 3D model family or asset
- `VIS-###` visual/VFX asset
- `SYS-###` cross-domain system or workflow

Use descriptive filenames and preserve existing IDs. Dated batches use `YYYY-MM-DD`. Do not rename historical files until all Obsidian links and external references have been checked.

## 7. Required metadata for every new production item

Record:
- **ID and title**
- **Domain / subdomain**
- **Status** from the lifecycle above
- **Priority** (P0/P1/P2 or unranked; explain the basis)
- **Owner decision** (approved / pending / rejected / not requested)
- **Player purpose** and intended experience outcome
- **Dependencies** and authoritative source of state
- **Accessibility, privacy, fairness, and performance constraints**
- **Asset/source links** and provenance / license status
- **Acceptance criteria**
- **Promotion blockers** and next owner decision
- **Change history** and related items

Use `Unknown` or `TBD` instead of guessing. Record rejected ideas with rationale; never delete them.

## 8. Cross-linking and change control

- Each subject folder has one README/index that links to canonical documents.
- The central [[AFTERLIFE - Unified Knowledge Map]] owns authority and project-truth relationships.
- The [[AFTERLIFE - Project Dashboard]] owns current phase, priority, and readiness summaries.
- This index owns production taxonomy, filing rules, and cross-domain discovery.
- A new item must be linked from its subject index and this index when it materially expands the catalog.
- Add dated appendices for new evidence; do not rewrite historical research as if it had always been known.
- Record owner accept/reject decisions in [[Architecture/Design Reconciliation and Owner Decisions]].

## 9. Subject indexes and templates

- [[Audio/README - Audio Design]] and [[Code/Audio/README - Audio Code]] — audio design and executable prototypes.
- [[Design/Client/README - Client Experience]] and [[Code/Client/UI/README - UI Code]] — UI/HUD specifications and screen code.
- [[Code/Client/HUD/README - HUD Code]] — reserved HUD implementation section.
- [[Code/Client/Animation/README - Client Animation Code]] — reserved client animation implementation section.
- [[Art/README - Art and Models]] — model families and visual production.
- [[Products/Generated Asset Packs/README - Generated Asset Packs]] — generated briefs, asset batches and animation prototypes.
- [[Templates/Production Item Template]] — repeatable metadata and acceptance checklist for every new production item.

## 10. Current filing queue

- Reconcile legacy code files currently outside `Code/` with their canonical copies; check all internal links and require paths before retiring duplicates.
- Complete the client UI/HUD code filing under `Code/Client/`.
- Add dedicated HUD, animation, model, and visual asset registries as those domains gain authored prototypes.
- Keep the audio prototype review and all promotion blockers linked from the audio index.
- Update folder READMEs whenever new batches or code files are added.

## Related navigation

- [[00 - Vault Home]]
- [[AFTERLIFE - Project Dashboard]]
- [[AFTERLIFE - Unified Knowledge Map]]
- [[Products/README - Products]]
- [[Research/00 - Deep Research Navigation]]
- [[Architecture/README - Architecture]]


## P2 production reconciliation — 26 December 2026
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] — cross-domain production order for gameplay readability, map identity, models, animation, audio and VFX; maintains strict idea/spec/prototype/integrated/verified status distinctions.


## P2 cross-modal asset dependency matrix — 26 December 2026
- [[Architecture/2026-12-26 P2 Cross-Modal Asset Dependency and Production Matrix]] — maps authoritative gameplay events to existing model/visual/animation/VFX/audio/HUD/accessibility IDs and production gates. No new asset IDs assigned.
