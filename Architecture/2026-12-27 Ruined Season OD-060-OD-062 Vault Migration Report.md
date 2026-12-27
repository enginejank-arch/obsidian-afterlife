# Ruined Season — OD-060–OD-062 Vault Migration Report

**Date:** 27 December 2026  
**Status:** Documentation migration completed for the approved owner decisions and current art/material authorities.  
**Authority:** Owner-approved Project 001 decision register; GitHub repository is the authorized direct vault delivery path under DI-DEC-0001.  
**Canonical project:** Ruined Season (Project 001)

## 1. Owner decisions reconciled

The canonical owner register now records **0 Pending / 64 Approved / 0 Rejected**.

- **OD-060 — Approved:** every V1 map supports a match starting with exactly one Survivor and one human-controlled Threat Controller (two players); matches must scale up to support more players. Maximum population, Survivor/controller ratio, additional human-controller policy and exact scaling/balance rules remain unspecified. No AI takeover or multi-threat requirement is implied.
- **OD-061 — Approved:** adapt the historical AFTERLIFE Art Direction Bible into the governing Ruined Season Art Direction Bible, preserving useful foundations and provenance while revising game-specific direction.
- **OD-062 — Approved:** separate reusable portfolio-wide material standards from Ruined Season-specific material palettes and mappings.

OD-001 through OD-059 and OD-063/OD-064 remain recorded as approved in the consolidated register. Later clarifications to OD-024/042, OD-044, OD-048, OD-049 and OD-051 are preserved in the register.

## 2. Canonical documents created

- [[Art/Ruined Season Art Direction Bible]] — v1.0 governing art authority; covers the five V1 map/Threat identities, the monster/disaster pillar distinction, Survivor/Threat readability, lighting, UI, audio-visual cues, accessibility, originality and technical-art boundaries.
- [[Shared Systems/Material Surface and Damage-State Standards]] — reusable portfolio-wide material-family vocabulary, surface treatments, damage-state presentation and non-color state semantics.
- [[Art/Ruined Season Material Palette and Damage-State Mapping]] — Ruined Season-specific material assignments for The Forgotten Valley/Tempest, The Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker and Cinderline Ridge/Wildfire.
- [[Art/Archive/AFTERLIFE Shared Material Surface and Damage-State Library - Original Mixed-Scope Snapshot]] — complete original 16,158-character source snapshot preserved before the split.

## 3. Preserved legacy records

- [[Games/Project 001 - AFTERLIFE/Legacy/Art Direction Bible v1.0]] remains preserved with a historical-source notice and a link to the new governing Bible.
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]] remains at its original path as a migration/provenance index. The complete original mixed-scope content is retained in the archive snapshot.
- [[03 - Architecture/Untitled 1]] now points to the current Ruined Season Bible while retaining the legacy source link.

## 4. Updated indexes and dependent documentation

The migration updated:
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]
- [[Development Intelligence/Portfolio Decision Ledger]]
- [[Development Intelligence/Portfolio Dashboard]]
- [[Art/README - Art and Models]]
- [[Shared Systems/README - Shared Systems Registry]]
- [[Games/Project 001 - Ruined Season/README - Project 001]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Architecture/Design Reconciliation and Owner Decisions]]
- [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[API Contracts/LobbyService - API Contract]]
- [[API Contracts/MultiplayerConfig - API Contract]]
- targeted current Ruined Season UI, visual, product and generated asset briefs now cite the governing Bible or split material authorities.

Historical review-time counts and pending-state findings remain where needed as dated snapshots, with current amendments explicitly superseding them. Historical/nested mirror records are retained for provenance rather than bulk-rewritten.

## 5. Static verification performed

- Re-fetched the canonical owner register after writes: 64 decision rows; 64 Approved, 0 Pending, 0 Rejected.
- Confirmed OD-060 text contains both the two-player start floor and scale-up requirement.
- Confirmed OD-061 and OD-062 point to the new canonical records.
- Confirmed the Art Bible includes all five V1 map/Threat identities and both survival pillars.
- Confirmed the reusable standards document contains no Ruined Season-specific map palette assignments.
- Confirmed the Ruined Season mapping covers all five maps.
- Confirmed the original mixed-scope material library is preserved in a separate snapshot and the old path now indexes the split records.
- Re-fetched the key indexes, owner register, new documents and legacy records after updates.

This is static document verification only. It is not a full-vault recursive link/anchor/attachment audit.

## 6. Remaining unresolved parameters and execution gates

- OD-060: maximum player population, Survivor/controller ratio, additional human Threat Controller support and exact scaling/balance curve.
- OD-061: per-asset concepts, final references, exact palette values, rights reviews and asset-level approval.
- OD-062: numeric color/PBR values, texture resolutions, shader settings, LODs, per-asset assignments and performance budgets.
- Actual meshes, textures, rigs, animations, audio and Roblox assets have not been produced/imported by this migration.
- Runtime code has not been changed. The audited source baseline still has the legacy 8-player admission minimum and two-map runtime allowlists; OD-060/OD-064 are not yet runtime-supported.
- No tests, Roblox Studio execution, multiplayer playtests, deployment, publishing or release verification were performed.
- V1 remains incomplete and human playtesting remains closed.

**Completion statement:** The approved OD-060–OD-062 documentation and art/material authority migration is complete for the canonical records and targeted current dependencies. Full-corpus historical-reference cleanup and all implementation/verification gates remain separate work.
