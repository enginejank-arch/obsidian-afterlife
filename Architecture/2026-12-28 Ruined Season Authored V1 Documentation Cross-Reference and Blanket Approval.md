# Ruined Season — Authored V1 Documentation Cross-Reference and Owner Approval Record

**Date:** 28 December 2026  
**Project:** Project 001 — Ruined Season  
**Record type:** Owner design ratification and cross-document reconciliation  
**Authority:** Project Owner; canonical Obsidian vault  
**Scope:** Current authored Ruined Season V1 design, architecture, gameplay, map, art, audio, UI, shop, production and implementation-handoff documentation.

## 1. Owner approval

The Project Owner approves and ratifies **all authored Ruined Season V1 documentation and the design choices expressed in it**, including documents whose headers or individual sections previously said proposed, provisional, draft, pending owner approval, awaiting numerical approval, or design approval required. This applies to the current V1 corpus as it exists in the canonical vault on this date, including authored specifications, design proposals, bibles, handoffs, contracts, architecture documents, production plans and supporting design artifacts.

This is blanket approval of the authored V1 design direction. It removes routine per-document and per-choice approval gates. Codex and implementation agents are authorized to select, complete, reconcile, tune and implement the coherent V1 solution without returning for ordinary owner approval. Where a document leaves a field TBD or offers alternatives rather than a selected value, agents have authority to select the strongest compatible value and document the rationale. A blank/TBD field is not magically a selected value; it is an implementation/design completion task.

This approval is **not** a claim that code is implemented, assets are authored/imported, a map is runtime-ready, tests passed, Studio execution occurred, or the game is launch-ready.

## 2. Corpus covered

The approval covers current Ruined Season V1 authored material in these subject families:

- **Project identity and game design:** current GDD/specification, player fantasy, core loop, match rhythm, replayability, modes, role experience and progression.
- **Five-map portfolio:** shared map contract, all five map specifications, objective graphs, solo-completion requirements, region/spawn plans, resource/shelter concepts, hazard concepts and map manifests.
- **Threat and Survivor design:** Warden, Bellman, Breaker, Tempest and Wildfire identities; abilities, warnings, counterplay, movement/control models, player state, combat, escape and match outcomes.
- **Lobby and social systems:** Junction, map destination presentation, party management, queueing, matchmaking, role assignment, match continuation, results, rewards and return flows.
- **Economy and shop:** Junction Outfitter & Exchange experience, product-family design, catalog/handoff specifications, progression, inventory and monetization experience.
- **Architecture and contracts:** service ownership, APIs, schemas, lifecycle, persistence, idempotency, profile/receipt/reward handling, security, networking and client/server boundaries.
- **Creative production:** Ruined Season Art Direction Bible, five threat bibles, map/environment art, model sheets, materials/damage states, animation, audio, VFX, UI, accessibility and asset specifications.
- **Production and operations:** content pipelines, QA plans, release-readiness criteria, telemetry/analytics, privacy, moderation, incident response and operational handoffs insofar as they define V1 requirements.

The project specification index, design index, architecture index, art/audio/UI/product indexes and traceability matrix remain navigation and evidence authorities for locating the applicable source documents. This record does not assert that every historical, duplicated or unrelated vault file is a current V1 requirement.

## 3. Reconciliation rules and precedence

1. Current explicit owner decisions remain binding. This ratification approves authored design choices but does not silently reverse a specific owner decision unless a supersession is stated below.
2. The current V1 project specification and canonical owner register take precedence over older GDD drafts, archived AFTERLIFE material, historical snapshots, duplicated mirrors and research examples.
3. Specific current V1 contracts take precedence over generic proposals. Where two current authored documents conflict, reconcile the narrowest relevant contract with the owner decision, preserve the more specific invariant, and record the chosen resolution.
4. A design proposal may now be used as approved V1 design direction where it fits V1. It does not automatically turn every optional, alternative, deferred or post-V1 idea into a launch feature.
5. The Extra Threat and Map Expansion Register remains post-V1 / expansion-only. Its candidate concepts are not additional V1 maps or threats.
6. Research documents remain evidence and rationale, not owner policy. Competitor behavior or external research does not override the project's approved design.
7. Legacy/historical content remains preserved for provenance and is not promoted into current requirements merely by this approval.
8. Where authored documents list a value as TBD, the value is still to be selected by the authorized design/engineering agent. No external or factual value may be fabricated.

## 4. Explicit cross-reference resolutions

### 4.1 Match population and role composition

Retain OD-060 and OD-065/066: social Waiting Room 1–24; standard match 2–12; exactly one human Threat Controller and 1–11 Survivors; valid minimum 1 Survivor + 1 controller. Preserve whole-party admission, maximum match size, and server-assigned roles. OD-069 remains binding: no player role choice, request, ticket, opt-in or opt-out.

### 4.2 OD-070 — party member Threat eligibility

OD-070 is explicitly ratified by the Project Owner and supersedes only OD-067's Survivor-only party-role restriction. Party membership remains an atomic admission and continuity unit, but does not disqualify a member from selection as the sole human Threat Controller. If a party member is selected as Threat, the other admitted members are Survivors in the same match. Assign roles against the final authoritative roster. Whole-group admission, 2–12 match capacity and OD-069's no-role-choice rule remain unchanged.

### 4.3 Five maps and two gameplay pillars

The V1 portfolio remains exactly five pairings:
- HollowForest — The Warden — embodied Monster hunter.
- RookeryFairgrounds — The Bellman — embodied Monster hunter.
- AshglassFoundry — The Breaker — embodied Monster hunter.
- ForgottenValley — The Tempest — player-directed Disaster system.
- CinderlineRidge — The Wildfire — player-directed Disaster system.

Keep Monster and Disaster as mechanically distinct controller modes. Stable MapIds and canonical enum identities must be consistent across manifests, catalogs, lobby, matchmaking, runtime, UI and tests. All required objectives must remain solo-completable for 1v1. A manifest/catalog/greybox alone does not establish runtime readiness.

### 4.4 Match outcome, combat, revive and disconnect

The authored match-outcome material is approved as design direction. Where older documents say an outcome threshold, downed/revive policy, grace duration, cooldown lifecycle, reward weights or exact numeric value remains unapproved, Codex is authorized to select and document a coherent V1 policy consistent with explicit owner decisions and fairness/security invariants. Do not treat test-only candidate values as production values without an explicit implementation decision and configuration. Preserve individual escape as distinct from extraction readiness and resolve participants from authoritative snapshots.

### 4.5 Shop and monetization

The authored V1 shop experience and catalog design are approved as product/design direction. Preserve cosmetic-only fairness: no paid gameplay advantage, role selection, detection, damage, movement, objective speed, hazard strength or matchmaking priority. Actual Roblox product/pass IDs, live platform prices, purchase grant behavior, legal clearances and release operations remain external implementation/evidence gates; do not invent them.

### 4.6 Art, audio, UI and accessibility

The current Ruined Season Art Direction Bible, threat bibles, map visual specifications, material mapping, model/animation/audio/VFX/UI and accessibility design documents are approved as creative direction. This does not waive per-asset technical acceptance, rights/provenance checks, import validation, platform performance validation or gameplay-readability testing. Visual/audio concepts must not override authoritative gameplay state or obscure essential counterplay.

## 5. What this approval does not certify

The following remain separate engineering, platform, legal or evidence gates:

- Luau implementation, complete bootstrap/service composition and integration.
- Actual authored Studio map templates, spawn/interaction markers, collision, streaming and controller anchors.
- Build, lint, static checks, automated tests, contract tests, synchronization tests and regression tests.
- Roblox Studio single-client and multi-client tests, simulated latency, DataStore/TeleportService behavior and live cross-server tests.
- RuntimeReady flags and launch configuration.
- Actual Roblox PlaceIds, asset IDs, developer product/game-pass IDs, regional prices and account settings.
- Asset provenance, licensing, permissions, moderation and legal clearance.
- Publication, monetization activation, live telemetry, privacy operations and rollback readiness.

Do not label any such gate complete without its actual evidence. Keep safe fallbacks and typed configuration for unavailable external values and continue independent implementation.

## 6. Codex execution directive

Treat all current authored V1 design documentation as owner-approved. Do not ask for another owner approval for ordinary design, creative, balance, content, architecture or implementation choices within V1. Cross-reference the source documents before changing a contract; reconcile all affected consumers, manifests, runtime catalogs, UI, tests and indexes; preserve historical provenance; and record substantive decisions in the implementation ledger. Continue beyond the first task until the full V1 player journey and all five maps are implemented and genuinely verified.

## 7. Key canonical references reviewed

- Ruined Season Current Specification Index.
- Ruined Season Design Index.
- V1 Map Portfolio and Authoring Standard.
- Five individual V1 map specifications and design-only manifests.
- Ruined Season Art Direction Bible and Material Palette / Damage-State Mapping.
- Five-Map Social Lobby and Matchmaking Architecture.
- Design Reconciliation and Owner Decisions Register.
- Consolidated Owner Decision Brief and Approval Register.
- Match Outcome Implementation Clarification.
- Implementation Traceability and Release Readiness Matrix.
- Shop Experience Design, Shop Catalog Proposal and Shop Codex Handoff.
- Threat ability/counterplay, combat/state/escape, resource/crafting/shelter, client experience, persistence, monetization, audio, animation and VFX handoffs.

**Approval status:** Current authored Ruined Season V1 design corpus — APPROVED.  
**Implementation / verification status:** governed independently by source evidence and release gates.
