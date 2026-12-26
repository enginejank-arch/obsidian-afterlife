# AFTERLIFE Roblox Creator Research Catalog and Cross-Repository Coverage Map

Date: 2026-12-26  
Status: Research index and evidence-quality guide  
Repositories: enginejank-arch/Afterlife (main) and enginejank-arch/obsidian-afterlife (research/phase-1-foundation)

## 1. Purpose

This page prevents duplicated research and gives the Obsidian vault a single map of Roblox coding, animation, design, UI/HUD, audio, VFX, and mechanics material already authored in the game repository. It distinguishes official platform references, project-specific production bibles, static source audits, and large idea banks.

## 2. Current game repository checkpoint

Latest observed game main: fae4bcc9d73f7430225e8618cb3d889e950fb9b0.  
Tracked file inventory: 73 total; 49 Research documents; 19 server service modules; 2 server bootstraps; 2 Rojo mappings; client source files: 0; shared source files: 0.

The current source tree still contains no tracked client/shared source, GUI/HUD, input controller, animation presentation controller, camera controller, or audio presentation controller. Both Rojo mappings are server-only. This is a repository observation, not proof that unpublished Studio assets do not exist.

## 3. Project-specific production documents already in the game repository

| Game repository document | Coverage | Vault companion |
|---|---|---|
| Research/33 — Roblox Engineering, Animation, UI, Audio and Gameplay Field Guide | Broad Creator Hub overview across coding, server/client, persistence, security, animation, UI, audio, mechanics, performance | Research/72 and the descriptive-path engineering, animation, UI/HUD, and gameplay references |
| Research/34 — AFTERLIFE Project Audit Current State and Decision Backlog | Source truth, current gaps, implementation sequence and owner decisions | Dashboard, Research/69–70 |
| Research/35 — AFTERLIFE Client Architecture UI and HUD Production Bible | Client/server boundary, lobby/Survivor/Threat screens, component contracts, remotes/snapshots, accessibility/device coverage | Research/71 and 74 |
| Research/36 — AFTERLIFE Animation Audio and Visual Effects Production Bible | Rig/asset pipeline, naming, priority matrix, markers, IK, audio map, VFX/lighting and quality gates | Research/73 |
| Research/37 — AFTERLIFE Gameplay Mechanics and System Contracts Specification | Existing backend contracts, mechanic design card, system boundaries, maps, fairness/counterplay, owner decisions | Research/75 and Research/57–62 |
| Research/38 — AFTERLIFE Code Audit Risk Register and Verification Plan | Static risks, integration gaps, verification plan, status vocabulary | Research/69–70 and evidence ledger |
| Research/AFTERLIFE - Roblox Production Engineering Deep Reference and Implementation Playbook | Animator replication ownership, track layering, input abstraction, ScreenGui safe areas, streaming, replication budgets, Rojo source-of-truth choices | Research/72–74 |
| Research/AFTERLIFE - Core Server Source Audit Pass 1 | Static review of 19 core services and both bootstraps; MatchPlace composition and trusted adapter gaps | Research/22, 33, 66, 69–70 |

## 4. Large design idea banks

- Research/23 — 1,000 Visually Appealing Roblox Design Ideas (blob a2b09abd5dc92c4057f4c044b8a1e391a5bad55c). It contains research-grounded visual principles, 1,000 prompt-style treatments, a production scorecard, and a workflow.
- Research/24 — 1,000 Audibly Appealing Roblox Sound Design Ideas (blob 9e47e5806cfeae02b6341960a19965bc46f5da5b). It contains research-grounded audio principles, 1,000 prompt-style cue ideas, a sound scorecard, and audio production/QA guidance.

These are idea banks, not 2,000 approved or validated assets. They require deduplication, map/role relevance tagging, accessibility review, performance/production-cost review, and owner selection before any asset work. A prompt count is not evidence of quality or originality.

## 5. Official Roblox platform research mapped into the vault

- Luau, strict typing, module ownership, remote security, network ownership, streaming, and performance: Research/72.
- Animation Editor, Animator/AnimationTrack, priorities/blending, marker events, IK, camera, audio objects, asset permissions: Research/73.
- UI layout, safe areas/thumb zones, semantic input, screen state, HUD hierarchy, accessibility, localization: Research/74.
- Core loops, onboarding, social design, map readability, telegraphs/counterplay, game feel: Research/75.
- Journey-to-remote/HUD mapping: Research/71.

Official Creator Docs blob SHAs are recorded in Research/72–75 to make the source revision explicit.

## 6. Existing vault architecture that should not be duplicated

- Research/54 — client experience, remote protocol, server-authoritative UI.
- Research/57 — map-specific Threat Controller and competitive fairness.
- Research/58 — Survivor inventory, resource, crafting, shelter.
- Research/60 — security, exploit prevention, trust boundaries.
- Research/61 — lobby-to-match player journey.
- Research/62 — map-specific objective graph, escape, victory.
- Research/63 — progression, achievement, retention.
- Research/68 — data ownership and persistence topology.
- Research/69–70 — traceability and evidence matrix.

Research/71–73 plus the descriptive-path engineering, animation, UI/HUD, and gameplay references are supplements and coverage bridges, not replacements for those domain contracts.

## 7. Remaining real gaps

1. No client/shared source mapping or client controllers are tracked.
2. No authored UI/HUD, screen components, input bindings, or accessibility settings exist in source.
3. No approved animation, audio, VFX, camera, or map asset registry is populated with verified IDs and permissions.
4. No actual map templates, full objective definitions, or trusted world interaction adapters are tracked.
5. No complete MatchPlace runtime composition is integrated.
6. No owner-approved Survivor/Threat action kits, exact movement model, objective outcomes, reward policy, or phase policy are complete.
7. The Input Action System source page captured in this research contains a BetaAlert; do not make it a hard dependency without rechecking current status.
8. Production QA checklists and verification plans are future gates, not authorization to test under the current owner instruction.

## 8. Evidence labels

- Official platform fact: directly documented by Roblox Creator Docs; source revision recorded.
- Project source fact: verified in the current GitHub tree or exact source file.
- Designed: documented proposal, not implemented.
- Source-authored: module exists in Git.
- Integrated: constructed and wired into the owning runtime.
- Configured: required Creator Hub/place/product configuration exists.
- Operationally observed: verified by authorized runtime evidence.
- Unverified: no such evidence is claimed.

## 9. Next design sequence

1. Maintain one requirement-to-source map across game Research/33–42 and vault Research/71–73 plus descriptive-path engineering, animation, UI/HUD, and gameplay references.
2. Resolve client protocol and UI screen owners before client source is authorized.
3. Resolve gameplay/participant/phase contracts before animation, VFX, and HUD states are frozen.
4. Approve one minimal visual/audio style system and deduplicate the 1,000-item idea banks into tagged shortlists.
5. Create an asset manifest with ownership/permission/revision/fallback fields.
6. Keep all implementation and verification gates closed until explicit authorization.

## 10. Explicit non-actions

No gameplay source code, Rojo mapping, UI, HUD, animation, audio, VFX, map assets, or mechanics were implemented. No tests, Studio, runtime simulation, visual validation, publishing, deployment, monetization setup, or human playtesting occurred.


## Wave 53 numbered-document reconciliation

The live vault already contained the canonical Wave 53 numbered documents Research/71 (Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint) and Research/72 (Client Surface and Remote Traceability Matrix). Those source-specific documents were retained as canonical. The supplemental Luau engineering reference is stored at a descriptive path to avoid a duplicate Research/72 number. the descriptive-path animation, UI/HUD, and gameplay references remain the animation/audio, UI/HUD/input, and gameplay mechanics references. A shorter duplicate draft of Research/71 and the colliding numbered Luau draft were removed during this reconciliation.


## Wave 54 — Lobby/vote projection research

The live vault also contains Wave 54 Research/73, which records exact LobbyService and MapVoteService snapshot projections, source-observed LobbyRequest/Notification behavior, the missing VoteRevision/push event, mixed clock domains, and NoVotes finalization. See API Contracts/AFTERLIFE Lobby Snapshot and Map Vote Projection Contract. Research/73 is a numbered Wave 54 source review; the supplemental animation, UI/HUD, and gameplay references therefore use descriptive paths rather than colliding numbered filenames.


## Wave 55 vault research and current game repository reconciliation

Vault Research/74–79 now contains: eight-year trend intelligence; retention metrics/playbook; a 1,000-entry visual prompt bank; a separate 1,000-entry audio prompt bank; late-2026 visual/audio/creator/retention signals; and AFTERLIFE-specific trend-to-design prioritization.

The game repository separately contains Research/39–47: trend timeline, Top 50 ranks 41–50, retention signals, visual/audio evidence quality, master competitive refresh, normalized creator funnel, and cohort measurement playbook. Research/44 has two distinct files sharing the same numeric prefix; link by full title.

The two vault prompt banks (1,000 visual / 1,000 audio) are not assumed identical to game Research/23–24 (1,030 visual / 1,020 audio). Deduplicate before combining; all remain prompts/hypotheses, not validated winners. Latest game main checkpoint `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6` has 81 files, 57 Research docs, 19 services, and no tracked client/shared source.


## Idea-bank count provenance and deduplication rule

Three distinct inventories now exist and must not be collapsed by raw count:
- Vault Research/76 and Research/77: 1,000 numbered visual prompts and 1,000 numbered audio prompts each, mirrored in this vault branch.
- Game repository Research/23 and Research/24: latest expanded content/audit reports 1,030 visual and 1,020 audio prompts.
- Some older Research/00 and Research/34 historical passages and file paths still say 1,000 each. Later current-evidence sections and the updated Research/34 continuation report 1,030/1,020. Treat those older 1,000 references as historical checkpoints, not the latest count.

Do not add these counts together or assume numbering equality means identical content. A future curation pass should normalize text, cluster semantic near-duplicates, preserve each source ID, retain source/evidence tags, and produce one canonical entry only after manual review. No deduplication run or effectiveness claim is made here.
