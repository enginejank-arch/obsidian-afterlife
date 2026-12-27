# Project 001 — Ruined Season

**Portfolio:** Development Intelligence Game Portfolio  
**Project ID:** 001  
**Goal ID:** 001  
**Status:** Active project; V1 is not yet a functional, operational or monetized release  
**Platform:** Roblox  
**Former title:** Afterlife (historical provenance only)

## Purpose
This is the canonical landing page for Ruined Season. The game is one independent project inside a larger multi-game portfolio. Its design, mechanics, code, assets, requirements, risks and decisions remain game-scoped.

## Read in order
1. [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
2. [[Development Intelligence/Portfolio Dashboard]] — portfolio dashboard and current project status
3. [[Development Intelligence/Portfolio Knowledge Map]] — portfolio-wide authority and navigation
4. [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]] — maps project subject authorities and controlled migration
5. [[Architecture/README - Architecture]]
6. [[API Contracts/README - API Contracts]]
7. [[Games/Project 001 - Ruined Season/Source Code/README]]
8. [[Development Intelligence/Deep Research - Ruined Season Project Audit]]

## Subject indexes
- [[Games/Project 001 - Ruined Season/Design/README - Project 001 Design Index]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] — five-map V1 scope, shared map requirements and individual map specifications
- [[Games/Project 001 - Ruined Season/Architecture/README - Project 001 Architecture Index]]
- [[Games/Project 001 - Ruined Season/API Contracts/README - Project 001 API Contract Index]]
- [[Games/Project 001 - Ruined Season/Research/README - Project 001 Research Index]]
- [[Games/Project 001 - Ruined Season/Production/README - Production Index]]

## Project boundary
V1 content scope (OD-063) comprises five dedicated map/threat combinations: The Hollow Forest/Warden, Rookery Fairgrounds/Bellman and Ashglass Foundry/Breaker (monster survival); The Forgotten Valley/Tempest and Cinderline Ridge/Wildfire (disaster survival). Every map must support a match beginning with one Survivor and one human-controlled controller (OD-064). Larger match populations remain unresolved. See [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] for the current shared map contract. The project also covers the waiting room/lobby, resources, inventory, crafting, shelter, objectives, combat, individual escape, match results, rewards, progression, monetization, UI/HUD, audio, animation, art and operations.

## Source code
The canonical source is [[Games/Project 001 - Ruined Season/Source Code/README]]. Runtime code and prototypes are separate. External repositories are derived export/sync targets, not authorities over the vault. Imported code is a static snapshot until tests and runtime evidence are recorded.

## Portfolio learning
Ruined Season may contribute lessons to [[Development Intelligence/Transferability and Lessons Library]], but each lesson must have provenance and a transferability classification. Other games do not inherit Ruined Season mechanics, requirements, architecture or platform assumptions automatically.

## Research and positioning
- [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]]
- [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]]

## Implementation status
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] — source coverage, architecture gaps and release gates.
- [[Development Intelligence/Deep Research - Ruined Season Project Audit]] — static source, platform and research audit.

## Project registers
- [[Games/Project 001 - Ruined Season/Adopted Shared Systems]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]


## Master project organization

- [[Architecture/Pure Obsidian Vault Intelligence Memory and Ruined Season Master Organization Map]] — portfolio and project filing rules, authority hierarchy, preservation rules and completion criteria.
- [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]] — controlling map of each subject's current authority and staged migration state.
- Root-level subject domains still contain canonical working material for some areas. Migrate only in bounded, validated waves; do not copy or move a subject merely to make the folder look complete.

## Latest deep research and design expansion

- [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]] — portfolio and Ruined Season research synthesis.
- [[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Expansion Portfolio Proposal]] — creative expansion proposal, not approved specification.
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Operating System and Research Standards]] — portfolio intelligence capture, evidence and reuse rules.


## Visual direction authority

- [[Art/Ruined Season Art Direction Bible]] — governing Ruined Season visual identity and art-production constraints (OD-061, approved 27 December 2026).
- [[Art/Ruined Season Material Palette and Damage-State Mapping]] — five-map material and surface mapping.
- [[Shared Systems/Material Surface and Damage-State Standards]] — reusable portfolio-wide material standards.


## Multiplayer social and continuation requirements

- [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]] — owner-approved OD-067/OD-068 party queue, public-match fill/backfill and post-match continuation design.
- [[API Contracts/PartyService - API Contract]] — party membership and placement freeze.
- [[API Contracts/PartyMatchmakingService - API Contract]] — durable cross-server queue and atomic match placement.
- [[API Contracts/MatchContinuationService - API Contract]] — per-player rematch and regrouping choices.
