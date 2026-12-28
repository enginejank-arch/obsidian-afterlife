# Ruined Season — Agent 06 Visual Asset Reconciliation and Production Backlog

**Date:** 2026-12-28  
**Workstream:** Agent 06 — Art Direction and Visual Development  
**Status:** Active production reconciliation; proposals and evidence separated  
**Source of truth:** Obsidian vault for approved art direction and asset decisions; game repository for implementation and integration  
**Branch:** `agent06/visual-asset-reconciliation-rebased-2026-12-28`

## 1. Executive result

The project has a strong written visual foundation but does not yet have a verified production asset set integrated into the Roblox game. The current governing art authority is the Ruined Season Art Direction Bible v1.0 (OD-061). The five-map/two-pillar scope is owner-approved under OD-063; the detailed map content, character appearances, asset briefs and many production values retain their own approval gates.

This work package establishes a cross-referenced asset reconciliation and a practical first production queue. It does not promote briefs to assets, assign fabricated Roblox IDs, claim Studio validation, or override gameplay/runtime authority.

## 2. Evidence reviewed

### Vault
- `Art/Ruined Season Art Direction Bible.md` — governing art direction, OD-061.
- `Art/Ruined Season Material Palette and Damage-State Mapping.md` — Ruined Season material mapping, under OD-062.
- `Art/README - Art and Models.md` — art authority, filing taxonomy and metadata rules.
- `Art/Ruined Season 3D Model Asset Catalog and Build Specifications.md` — proposed model families and acceptance criteria.
- `Art/Threat Bibles/README - Ruined Season Threat Art Bible Index.md` — five threat identity index.
- `Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio.md` — five-map scope and shared map package contract.
- `Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard.md` — animation lifecycle and naming contract.
- `Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation.md` — cross-modal production constraints.
- `Products/Ruined Season Product Authority and Asset Lifecycle Map.md` — canonical asset lifecycle.
- `Products/Generated Asset Packs/README - Generated Asset Packs.md` — written pack inventory and animation concept-source index.
- `Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix.md` — implementation and release gaps.

### Game repository and parallel branches
- `main/README.md` — current source and execution boundary.
- `main/src/server/Services/MapLoader.lua` — runtime map loading contract.
- `agent3/five-map-production-content` — newer map/content workstream; MapLoader revision includes catalog/compiler and strict template validation.
- `codex/agent4-client-experience-completion-2026-12-28` — newer client experience workstream; README lists match client state/controller additions.
- `agent02/canon-reconstruction-od001-072-2026-12-28` — active canon reconstruction workstream.

The workstreams are parallel branches. Their existence does not mean their changes have been merged to main or verified in Roblox Studio.

## 3. Governing visual rules

1. Cinematic stylized survival horror; no generic simulator, neon cyberpunk or arcade treatment.
2. Silhouette and value hierarchy before material micro-detail.
3. Grounded damaged infrastructure, deliberate environmental storytelling and restrained weathering.
4. Practical atmospheric lighting; bloom and particles remain subordinate to gameplay.
5. Map identity must be readable from landmark shapes, architecture and material language, not only hue.
6. Monster threats are embodied physical hunters; Tempest and Wildfire remain environmental controllers.
7. Gameplay-critical geometry, markers, telegraphs and interaction affordances are separate from decorative meshes.
8. Critical cues remain understandable with audio disabled, reduced effects, grayscale/color-vision variation and mobile framing.
9. Cosmetic changes cannot alter apparent reach, hitboxes, attack timing, visibility, role recognition or counterplay.
10. Exact PBR, texture, LOD, dimensions and performance values remain TBD until evidence and responsible approvals exist.

## 4. Asset lifecycle and status vocabulary

Use the canonical lifecycle:

**Idea → Research → Candidate → Specification → Prototype → Owner-approved → Integrated → Verified → Released**

For the operational register below, use these evidence labels:

- **SPECIFIED** — a written brief or contract exists.
- **SOURCE-CONCEPT** — an editable concept source exists (for example, SVG); not a Roblox asset.
- **BINARY-UNVERIFIED** — a binary may exist elsewhere, but no authoritative source/provenance record was found.
- **NOT-FOUND-IN-REVIEWED-SOURCE** — not present in the inspected repository scope.
- **INTEGRATED-UNVERIFIED** — source references suggest integration, but no Studio/runtime evidence was reviewed.
- **VERIFIED** — only when a recorded, reproducible verification artifact exists.
- **RETIRED/SUPERSEDED** — preserve history; do not silently reuse IDs.

Do not collapse these states into a single “done” checkbox.

## 5. Asset register — current evidence

No Roblox asset IDs are assigned by this reconciliation. Existing proposed model IDs in the catalog remain design identifiers, not Roblox IDs.

| Family / scope | Existing evidence | Game-repository evidence | Reconciliation status | Next action |
|---|---|---|---|---|
| Global visual identity | Approved Art Direction Bible v1.0 | No complete in-game visual implementation demonstrated | SPECIFIED | Convert approved rules into reviewable asset briefs |
| Shared material library | Shared surface/damage standards and Ruined Season mapping | No material instances or Roblox material package verified | SPECIFIED | Create controlled material source sheet and swatches |
| Five map identities | V1 portfolio and map-specific briefs | Map runtime content remains in parallel Agent 03 work; main source lacks verified authored maps | SPECIFIED | Reconcile all map packages against MapLoader and manifests |
| Hollow Forest | Forest/outpost, canopy, research and Warden briefs | No verified production map model in main | SPECIFIED | Landmark blockout source and foliage family |
| Rookery Fairgrounds | Fairground identity in V1 scope | No verified production map model in main | SPECIFIED | Dedicated architecture/ride/canvas concept kit |
| Ashglass Foundry | Foundry identity in V1 scope | No verified production map model in main | SPECIFIED | Furnace, gantry, duct and industrial landmark concept kit |
| Forgotten Valley | Flooded settlement, civic infrastructure and evacuation direction | No verified production map model in main | SPECIFIED | Reconcile with existing map manifest and flood-state visuals |
| Cinderline Ridge | Fire-affected ridgeline and evacuation direction | No verified production map model in main | SPECIFIED | Dedicated terrain, firebreak and evacuation landmark kit |
| Warden | Threat art bible and model brief | No verified production rig/model in main | SPECIFIED | Silhouette sheet, base rig brief and telegraph pose sheet |
| Bellman | Threat art bible | No verified production rig/model in main | SPECIFIED | Fairground-separation silhouette and pose sheet |
| Breaker | Threat art bible | No verified production rig/model in main | SPECIFIED | Weight/stance silhouette and committed-attack pose sheet |
| Tempest | Environmental threat bible | No verified production effect package in main | SPECIFIED | Forecast, wind, rain, flood and recovery cue family |
| Wildfire | Environmental threat bible | No verified production effect package in main | SPECIFIED | Ignition, spread, smoke, containment and recovery cue family |
| Survivor identity | Character/visual briefs | No complete client character presentation verified | SPECIFIED | Establish role-neutral silhouette and equipment rules |
| Animation | Wave 1 matrix, registry, timing and interruption references | Agent 04 branch lists client match state/controller; no production clip IDs verified | SPECIFIED | Crosswalk semantic animation keys to actual rig/state contracts |
| UI and HUD | UI design system and client architecture docs | Agent 04 branch includes client state/controller; main baseline lacks production client | SPECIFIED / PARALLEL IMPLEMENTATION | Bind visual tokens to Agent 04 component contracts |
| Critical VFX | Cross-modal cue and hazard specifications | No complete verified VFX asset library | SPECIFIED | Author telegraph shape/state library before decorative effects |
| Audio-linked visual equivalents | Cross-modal cue requirements | Agent 07 owns audio implementation | SPECIFIED | Establish shared semantic cue IDs and caption/HUD mapping |
| Generated asset packs | 56 pack documents indexed; prompts and briefs | No binary pack outputs proven by the pack index | SPECIFIED | Reconcile individual pack IDs to files and provenance |
| Animation SVG studies | 38 linked SVG concept-source studies recorded in lifecycle index | Editable concept sources, not Roblox rig animations | SOURCE-CONCEPT | Validate each file, provenance and conversion needs |
| Roblox meshes/textures | No general verified inventory record found in reviewed scope | No authored map models in current main readiness evidence | NOT-FOUND-IN-REVIEWED-SOURCE | Binary/tree inventory and Studio source handoff |
| Uploaded Roblox assets | No confirmed IDs in reviewed records | No verified asset IDs | NOT-FOUND-IN-REVIEWED-SOURCE | Only record after real upload and ownership verification |

### Evidence caution

The Generated Asset Packs index currently describes 56 pack documents, while an older product lifecycle passage records 54. The index is the newer inventory reference in the reviewed context; reconcile the count against the actual recursive tree before treating either count as a final file-level audit. The 38 SVG figure is an existing index assertion and must be rechecked against the current branch tree before file-by-file promotion.

## 6. Map visual production matrix

### The Hollow Forest — The Warden
- **Primary read:** damp woodland layered around abandoned research infrastructure.
- **Landmark family:** research outpost, relay antenna, stone ring, facility access, extraction preparation equipment.
- **Material language:** damp timber, dark soil, wet stone, stained concrete, oxidized hardware and restrained research-infrastructure paint.
- **Lighting:** broken canopy shafts, low-contrast ambient forest fill, controlled practical facility light.
- **Risk:** foliage density and darkness can hide threat silhouettes and routes.
- **Required variants:** dry/wet surface presentation, facility power states only where defined by approved gameplay, low-effects fog fallback.

### Rookery Fairgrounds — The Bellman
- **Primary read:** abandoned midway with rides, canvas, faded signage and weathered structures.
- **Landmark family:** central ride silhouette, ticket/canopy structures, midway gate, service sheds, stage/performance shell.
- **Material language:** faded painted metal, weathered canvas, damp timber, cracked paving and restrained carnival color remnants.
- **Lighting:** practical ride/service lights only where the design calls for them; no neon arcade palette.
- **Risk:** Bellman silhouette can merge with ride supports, hanging decoration and signage.
- **Required variants:** intact/damaged dressing states that do not imply new traversal or hazard semantics.

### Ashglass Foundry — The Breaker
- **Primary read:** industrial foundry with furnace systems, weathered metal and heavy architecture.
- **Landmark family:** furnace stack, casting hall, gantry, loading bay, cooling/slag route markers.
- **Material language:** soot-darkened steel, oxidized metal, stained concrete, refractory brick, glass and limited hot emissive accents.
- **Lighting:** furnace/practical pools with controlled exposure; preserve readable dark-to-light transitions.
- **Risk:** excessive sparks, smoke and glowing surfaces can obscure attack tells and collision edges.
- **Required variants:** cold/hot visual states only when mapped to authoritative environmental state.

### Forgotten Valley — The Tempest
- **Primary read:** flooded settlement with civic infrastructure, storm and evacuation systems.
- **Landmark family:** water tower, flood gate, ranger station, broken bridge, signal mast, civic/commercial frontage.
- **Material language:** flood-stained timber, oxidized steel, faded municipal paint, wet concrete and sediment marks.
- **Lighting:** overcast storm fill, emergency practicals and readable sheltered interiors.
- **Risk:** reflective water, rain and fog can flatten route depth or hide flood boundaries.
- **Required variants:** dry/wet, rising/flooded, powered/unpowered only where tied to approved map state.

### Cinderline Ridge — The Wildfire
- **Primary read:** fire-affected ridgeline with evacuation infrastructure, smoke and containment routes.
- **Landmark family:** ridge road, evacuation sign/assembly point, firebreak, lookout, utility corridor and safe-route beacon.
- **Material language:** scorched timber, ash-coated soil, weathered concrete, galvanized emergency infrastructure and smoke-softened vegetation.
- **Lighting:** restrained ember sources, warm firelight against cool ambient smoke; avoid full-screen orange wash.
- **Risk:** smoke opacity and flame brightness can conceal routes and overstate safe/unsafe boundaries.
- **Required variants:** unignited, warning, active spread, contained and recovery visuals only when each state is contract-backed.

## 7. Threat presentation matrix

| Threat | Required silhouette | Animation/VFX language | Prohibited implication |
|---|---|---|---|
| Warden | Tall, narrow, controlled asymmetry | deliberate tracking, restrained anticipation, directional attack tell, readable recovery | supernatural teleportation or unapproved reach |
| Bellman | Distinct from ride/sign/canvas silhouettes | staged, rhythmic, misdirection-readable movement; clear attack commitment | decorative bell/ride motion mistaken for attack |
| Breaker | Heavy, broad, top-weighted | planted locomotion, weight transfer, committed wind-up, recovery | instant acceleration or reach not in mechanics |
| Tempest | Environmental system, not humanoid body | forecast fields, wind vectors, water pressure, storm/flood transition | monster body/avatar or unavoidable global damage |
| Wildfire | Environmental system, not humanoid body | ignition fronts, smoke columns, wind/fuel cues, containment feedback | monster body/avatar or visually safe active fire |

All animation markers are presentation-only. Server-authoritative state controls gameplay success, hit windows, damage, objectives, extraction and shelter placement.

## 8. Cross-modal critical cue standard

For every critical event, the owning gameplay contract must supply the authoritative event/state and timing. Agent 06 owns visual shape, value, motion and placement; Agent 07 owns sound/caption handoff; Agent 04 owns client/runtime presentation; Agent 05 owns gameplay meaning and fairness.

Minimum fields per cue:
- stable semantic cue key;
- source service/event and revision;
- map/role applicability;
- warning onset, active state, recovery/expiry and cleanup;
- visual shape, direction, region and intensity;
- audio cue and caption key;
- HUD/interaction equivalent;
- reduced-effects and audio-off fallback;
- color-independent state distinction;
- mobile framing and performance fallback;
- review evidence and owner approval.

No visual cue may independently create damage, objective progress, hazard state or safe-state transitions.

## 9. First production wave

### Wave A — build the visual grammar
1. Shared grayscale/value and silhouette test sheet.
2. Shared map landmark scale/shape sheet.
3. Threat telegraph shape grammar: warning, active, recovery, cancelled/expired.
4. Shared interaction/marker icon and affordance grammar.
5. Shared material/damage-state swatch atlas tied to the approved mapping.
6. UI visual tokens and state examples aligned with Agent 04's component architecture.

### Wave B — map identity prototypes
1. Hollow Forest outpost and canopy cluster.
2. Rookery Fairgrounds central ride silhouette and midway gate.
3. Ashglass Foundry furnace stack and casting hall.
4. Forgotten Valley water tower and flood gate.
5. Cinderline Ridge lookout and evacuation corridor landmark.

### Wave C — character/environment presentation
1. Warden base silhouette and attack/recovery pose sheet.
2. Bellman silhouette separation sheet.
3. Breaker weight/stance sheet.
4. Tempest forecast/wind/flood cue board.
5. Wildfire ignition/spread/smoke/containment cue board.
6. Survivor equipment silhouette and interaction pose sheet.

### Wave D — integration handoff
- Export formats and source locations.
- Asset IDs only after actual upload.
- MapVersion/catalog references from approved manifest.
- Studio hierarchy and naming from Agent 04/Agent 03 contracts.
- LOD/collision/material metadata.
- Runtime consumer and rollback/supersession references.
- Device and readability evidence.

## 10. Production-ready acceptance checklist

An asset is not production-ready until all applicable checks are recorded:

- [ ] Exact source file and stable asset key.
- [ ] Owner-approved brief and design authority.
- [ ] Original creator/source, creation date and rights/license.
- [ ] Editable source and final binary both identified.
- [ ] Dimensions, scale, pivot and orientation documented.
- [ ] Rig/attachment requirements documented where applicable.
- [ ] Collision and interaction ownership documented.
- [ ] Material/texture/shader requirements documented.
- [ ] LOD/streaming and memory/performance class documented.
- [ ] Grayscale and phone-scale readability reviewed.
- [ ] Color-independent meaning verified.
- [ ] Reduced-effects/audio-off fallback reviewed.
- [ ] Gameplay state and server authority mapping reviewed.
- [ ] MapVersion/catalog dependency recorded.
- [ ] Roblox asset ID recorded only after upload.
- [ ] Runtime consumer path recorded only after integration.
- [ ] Verification evidence attached.
- [ ] Retire/rollback path documented.

## 11. Collaboration and parallel work handoff

- **Agent 01:** coordinate dependency order, owner questions and production blockers.
- **Agent 02:** maintain approval and provenance; do not convert this work package into canon without explicit decision.
- **Agent 03:** supply map manifests, template hierarchy, asset file inventory and branch integration status.
- **Agent 04:** supply UI component contracts, client state identifiers, streaming/LOD and runtime asset hierarchy.
- **Agent 05:** supply authoritative threat state, attack timing, hazard telegraphs, interaction affordances and map visibility requirements.
- **Agent 07:** supply audio cue IDs, captions and cross-modal parity mapping.
- **Agent 08:** define static review evidence and later authorized verification; do not treat this document as execution permission.

## 12. Open risks

1. Main and active branches may diverge; all integration must be based on exact commit/branch and not assumed merge state.
2. Map and client work can progress faster than authored binary art; placeholder visuals must remain explicitly labeled.
3. Asset names and design IDs may collide with older AFTERLIFE compatibility records; preserve provenance and do not silently rename.
4. Generated imagery may contain unlicensed, derivative or inconsistent content; provenance and rights review precede production promotion.
5. Dense foliage, weather, fire, smoke, water and transparent materials can exceed mobile budgets.
6. Telegraphed threats may be visually attractive but mechanically misleading unless linked to approved state/timing.
7. A map can be visually complete but still fail its runtime package contract (spawn, objective, resource, shelter, hazard and extraction structures).
8. Exact device targets, LOD budgets, polygon/texture budgets and material values remain unresolved.
9. The 56-versus-54 written-pack count and 38-SVG claim need current-tree reconciliation.
10. No Roblox Studio execution or human playtest evidence is established by this work package.

## 13. Decisions and permissions

This work package is a production planning and asset-reconciliation artifact. The user has requested Agent 06 to proceed with creative development and implementation. That request is recorded as task direction, not as a retroactive modification of canonical owner decisions or other agents' design-only restrictions.

Before any asset is promoted to approved production or integrated runtime state, retain the relevant project approval and evidence. No external publishing, Roblox upload, live deployment, destructive repository cleanup, or gameplay-authority changes are performed by this document.

## 14. Current completion state

- [x] Current art authority identified.
- [x] Core lifecycle and asset truth rules reconciled.
- [x] Five-map visual identity matrix established from approved scope and current briefs.
- [x] Threat visual responsibility matrix established.
- [x] Cross-modal cue handoff defined.
- [x] First production wave prioritized.
- [x] Integration and acceptance checklist established.
- [ ] File-by-file recursive inventory of every current branch completed.
- [ ] Every existing SVG individually checked for source and rights.
- [ ] Every binary file in both repositories individually inventoried.
- [ ] Exact five map dossiers reconciled against the latest Agent 03 branch.
- [ ] Agent 04 UI implementation reconciled against visual token specs.
- [ ] Individual asset IDs/provenance records created for real assets.
- [ ] Approved source assets authored.
- [ ] Roblox imports and runtime integration.
- [ ] Authorized Studio/mobile verification.

**No claim of production completion, Roblox upload, runtime integration, Studio verification or release is made.**


## 15. Parallel-branch source reconciliation — 2026-12-28

The Agent 03 five-map branch was inspected at commit `ca054e7ed66be531f47ec0c1a49591f4e1f938f5` (branch head at time of inspection). It contains five design-only YAML map manifests, the shared catalog manifest, map authoring contracts, Studio greybox and visual-pass scripts, and source-level map validation assets.

### Newly verified source artifacts

| Artifact | Branch/path | Status |
|---|---|---|
| Five map YAML manifests | `Design/Maps/{HollowForest,ForgottenValley,RookeryFairgrounds,AshglassFoundry,CinderlineRidge}.manifest.yaml` | Present; design/runtime contract source, not physical map assets |
| Greybox generator | `studio/BuildFiveMapGreyboxes.lua` | Present; Studio-only prototype generator |
| Visual dressing pass | `studio/BuildFiveMapVisualPass.lua` | Present; deterministic, asset-free, prototype-only dressing |
| Greybox validator | `studio/ValidateFiveMapGreyboxes.lua` | Present; source only, not executed |
| Five-map validation report | `Design/FiveMapProductionContentValidationReport.md` | Present; explicitly reports no physical production maps and no Studio validation |
| Runtime content crosswalk | `Design/FiveMapRuntimeContentCrosswalk.md` | Present; resource/shelter/buildable identity discrepancies remain |

The visual pass uses map-specific candidate palettes and creates signs, lamps, trees, pipes, tanks, stalls, mirrors, gauges, boulders and related set dressing. It creates a `VisualPass_PrototypeOnly` folder and marks the map `RuntimeReady=false`. Its parts are non-collidable, non-touchable and non-queryable. These are positive prototype-isolation properties, not proof of production quality.

The visual-pass palette values are implementation candidates only. They must not be treated as approved final color/PBR values; the governing art bible leaves exact numeric values to later review.

### Agent 06 implementation added on a separate branch

A separate branch, `agent06/five-map-visual-safety-rebased-2026-12-28`, was created from Agent 03's inspected branch head. It adds:

- `studio/ValidateFiveMapVisualPass.lua` — read-only Studio validator for five-map coverage, prototype flags, no gameplay physics/query, no prompts/click detectors/scripts/sounds, and no gameplay-like marker names in decorative folders. It reports counts but does not impose unapproved performance thresholds.
- `Design/Agent06VisualPassValidationContract.md` — ownership, enforced invariants and explicit non-claims.

This validator has not been run in Roblox Studio. It does not change the existing greybox or visual pass, create production assets, or promote any map.

### Agent 04 client presentation reconciliation

The Agent 04 branch `codex/agent4-client-experience-completion-2026-12-28` contains a client theme and reusable UI primitives under `prototypes/client/ui`, plus a match client controller/state path and an Agent 04 audit. The theme uses dark navy/charcoal surfaces, muted teal, amber, muted danger red, moonlight-neutral text and a focus color. This aligns broadly with the Art Direction Bible's UI palette.

The theme values are code implementation candidates, not final design tokens approved by Agent 06. Agent 04 owns runtime behavior; Agent 06 owns visual review and should provide a non-breaking token/contrast/readability crosswalk rather than fork or duplicate client screens.

### Corrected implementation statement

Earlier statements that there were no visual-pass scripts must be read as “no verified production map assets or Studio execution.” The Agent 03 branch does contain prototype authoring scripts. No physical production environments in `ServerStorage/AfterlifeMaps` were verified, and the Agent 03 report explicitly says no map is RuntimeReady.



## Implementation addendum — 28 December 2026

### Studio prototype source authored

Canonical source mirrors now exist under [[Games/Project 001 - Ruined Season/Source Code/studio/README]]:
- BuildFiveMapLandmarkPrototype.lua — 17 map-specific landmark assemblies / 72 static Parts, including the Forgotten Valley floodgate control house aligned to ENV3D-FV-001.
- BuildFiveThreatPresentationPrototype.lua — five static presentation assemblies / 42 Parts: Warden, Bellman, Breaker, Tempest and Wildfire.
- ValidateFiveMapVisualPass.lua — read-only validation of visual, landmark and Threat presentation prototype isolation.
- Agent06VisualPassValidationContract.md — explicit invariants and non-claims.

All three scripts have matching Git blob hashes in the canonical vault and derived Afterlife branch. They are manual Studio-only utilities and are not runtime-mapped. All decorative parts are anchored, non-collidable, non-touchable and non-queryable. The validator also rejects executable code, prompts, click detectors, sounds, Humanoids and animation controllers. Gameplay-name detection is compound-aware so descriptive signage such as a campground shelter sign does not produce a false positive.

### Source-level region reconciliation

All 17 landmark region IDs and five Threat presentation anchors were checked against Agent 03's current BuildFiveMapGreyboxes.lua. All exist. RegionVolume is generated at the authored region center plus 22 studs; Agent 06 builders use the matching inverse offset. This is source-level evidence only. Studio execution and visual placement review remain outstanding.

### Animation SVG source audit

All 38 SVG files and all 13 pack notes were individually fetched. The 38 unique AF_V_ANIM references map one-to-one to the indexed files. Each SVG has a root and viewBox; no embedded scripts or external HTTP(S) hrefs were found. The SHA inventory and pack-note mapping are recorded in [[Art/Production/2026-12-28 Agent06 Animation SVG Source Inventory.csv]]. This does not establish rights, visual quality, rig compatibility, Roblox import or runtime use.

### Review and integration status

- Vault documentation/source PR: [GitHub PR #148](https://github.com/enginejank-arch/obsidian-afterlife/pull/148) — draft, unmerged.
- Derived Studio prototype PR: [GitHub PR #96](https://github.com/enginejank-arch/Afterlife/pull/96) — draft, unmerged, rebuilt on the latest Agent 03 base. PR #90 was closed as superseded. Agent 03 review and Studio/QA compile evidence remain pending.
- Earlier PR 84 was closed as superseded by PR 90; no work was merged or lost.
- Agent 03, Agent 04, Agent 05, Agent 07 and Agent 08 handoffs have been posted to their relevant review threads.
- No Roblox Studio execution, asset upload, human playtest, runtime integration or release verification has been performed.

All 5 maps remain RuntimeReady=false. New silhouettes remain prototypes, not owner-approved final concepts.

### Generated Asset Packs count reconciliation

The current canonical index records 99 Markdown files under Generated Asset Packs: 56 canonical pack documents (43 root-level briefs + 13 nested animation-prototype notes), 40 former-title compatibility stubs and three navigation/index documents. Earlier 54-pack / 41-root-brief / 95-Markdown figures are historical snapshots, not the current count. The 38 SVGs are concept-source studies within the animation note set, not additional pack documents or finished Roblox assets. The current Product Authority and Asset Lifecycle Map and semantic authority audit now record the corrected 56/99 count.

### Model catalog identity reconciliation

The prototype-to-catalog crosswalk is recorded in [[Art/Production/2026-12-28 Agent06 Landmark and Threat Prototype to Model Catalog Crosswalk]]. The Forgotten Valley floodgate prototype now uses the existing design ID VAL_Landmark_FloodGate and maps to generated brief ENV3D-FV-001; OBJ_VAL_FloodGateControl remains a separate objective prop. Rookery, Ashglass and Cinderline landmark IDs, plus additional Forest/Valley/Threat IDs, are explicitly proposed and remain unapproved pending catalog-owner review.

### Prototype asset provenance

The [[Art/Production/2026-12-28 Agent06 Prototype Asset Provenance Register]] records all 22 ModelIds, source files, tool/date/version, dependencies, rights boundary, 72 landmark Parts and 40 Threat presentation Parts. No binary deliverable, Roblox upload or runtime consumer exists; all entries remain Proposed / PrototypeOnly.

### Material and damage-state alignment

The [[Art/Production/2026-12-28 Agent06 Material and Damage-State Prototype Crosswalk]] maps all five map families and Threat presentation materials to OD-062's approved semantic material/damage-state system. Prototype RGB and Roblox Enum.Material values remain placeholders; no PBR, texture or final damage-state implementation is claimed.

### Agent 07 cross-modal cue alignment

The [[Art/Production/2026-12-28 Agent06 Cross-Modal Visual Equivalents for Agent07 81-Cue Catalog]] records all 81 cue definitions, 21 AbilityId entries and 30 phase-to-cue mappings from Agent 07's draft branch. It maps ambience, embodied hunter, environmental Controller and shared gameplay/match cues to visual equivalents while preserving the authoritative event, recipient, timing and footprint boundaries.
