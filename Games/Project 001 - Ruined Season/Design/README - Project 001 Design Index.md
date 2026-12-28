# Ruined Season — Design Index

**Scope:** Project 001 player experience, modes, systems, interaction, pacing, outcomes and progression.  
**Authority:** approved owner decisions and current Project 001 game-design specifications. This page is navigation only.

## Current subject authorities
- [[02 - Game Design/README - Game Design]] — Project 001 game-design entry point.
- [[01 - Project Overview/README - Project Overview]] — original Project 001 overview subject index.
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]] — current project specification navigation.
- [[Games/Project 001 - Ruined Season/Decisions and Risks]] — canonical project decision navigation.
- [[Architecture/Design Reconciliation and Owner Decisions]] — unresolved owner choices and approval status.
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] — design-to-source implementation gaps.

## Game identity and V1 modes
OD-063 approves five dedicated map/threat combinations across two mechanically distinct survival pillars. OD-064 requires every combination to support one Survivor against one human-controlled controller.

**Monster survival — intelligent embodied hunters**
- The Hollow Forest — The Warden: sensory pursuit, tracking inference and traps.
- Rookery Fairgrounds — The Bellman: sound/mirror misdirection and predictive hunting.
- Ashglass Foundry — The Breaker: committed heavy attacks and spatial pressure.

**Disaster survival — player-directed environmental systems**
- The Forgotten Valley — The Tempest: storm, flood, power and structural pressure.
- Cinderline Ridge — The Wildfire: wind, fireline, smoke and localized ignition.

[[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] owns the shared V1 map contract, five individual map specifications and design-only manifests. The detailed mechanics remain proposals until greybox validation; map scope and minimum 1v1 support are approved. [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] is the separate post-V1 register and does not add V1 maps.

## Design authority boundary
Player counts, match duration, win conditions, survivor escape, disconnect/rejoin, threat abilities, objective graph, economy and progression values are governed by current canonical specifications and owner decisions. Do not infer approval from older proposals, competitor examples or research.

Current research:
- [[Development Intelligence/Deep Research - Ruined Season Five-Map V1 Scope Expansion 2026-12-27]]
- [[Research/2026-12-26 Ruined Season Asymmetric Horror Competitive Landscape]]
- [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]]

## Migration note
The root-level Game Design and Project Overview subject documents remain canonical until their controlled migration wave is complete. This project index avoids duplicate specifications.


## Proposed experience design
- [[Games/Project 001 - Ruined Season/Design/Experience Loop, Match Rhythm and Replayability Proposal]] — match journey, decision rhythm, Survivor/controller decision economies, map encounter grammar, optional objectives, replayability and validation questions. Proposed only; exact win conditions, player counts, durations, progression and economy remain with their canonical authorities.
- [[Development Intelligence/Future Game Design and Production Blueprint]] — portfolio-wide design and production method; not a Project 001 requirement.

## Experience expansion proposal

- [[Games/Project 001 - Ruined Season/Design/Ruined Season Experience Expansion Portfolio Proposal]] — proposed player journey, distinct five-map threat grammar, controller fairness, solo-valid objectives, replayability, progression, social/creator affordances, accessibility and test hypotheses. Proposal only; owner decisions remain controlling.
- [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]] — supporting market, design, telemetry and technical-readiness synthesis.


## Approved multiplayer and expansion boundary — 27 December 2026

- OD-060: 2–12 standard match participants, exactly one human Threat Controller and 1–11 Survivors; approximately 30-second fill with immediate full-roster launch and valid underfilled start at expiry.
- OD-065/066: whole-group integrity; 1–24 social Waiting Room separate from 2–12 match capacity.
- OD-067/068: intact parties of 2 or 3, explicitly gated Survivor-only active backfill, and opt-in post-match continuation.
- V1 remains the five OD-063 map/threat pairings. Additional threats/maps are tracked only in [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] and remain proposals.

## Threat and disaster art bibles
See [[Art/Threat Bibles/README - Ruined Season Threat Art Bible Index]] for the five individual production bibles. Each identity bible is linked directly from its owning map specification; environmental Threats remain non-creature disaster systems.


## Progression and quest design — OD-072/OD-073

- [[Design/Progression/README - Progression Design]] — CareerLevel, XP, Prestige, Salvage and quest navigation.
- [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] — economy/progression owner specification.
- [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]] — daily, weekly and long-contract rules.
- [[Design/Client/Ruined Season Progression HUD, Quest Board and Dual-Route Shop UI]] — client-facing progression and quest presentation.
