# Project 001 — Decisions and Risks Index

**Scope:** Project 001 — Ruin Season (legacy folder paths retained)  
**Status:** Navigation and accountability index; not a duplicate decision authority.  
**Rule:** The linked canonical owner-decision and architecture registers own the actual decision text, approval state and risk detail. Update those records first; update this index when authority or navigation changes.

## Canonical decision authorities

- [[Games/Project 001 - Ruined Season/Ruin Season Canon Reconstruction and OD-001-072 Decision Crosswalk]] — current reconstruction and full OD-001–OD-072 index.

0. [[Games/Project 001 - Ruined Season/Project 001 Subject Authority Crosswalk]] — scope and current authority map for every project domain.


1. [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] — consolidated owner-only questions, alternatives and approval state.
2. [[Architecture/Design Reconciliation and Owner Decisions]] — canonical decision history and unresolved design choices.
3. [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] — controlling proposed architecture per domain and explicit supersession/conflict routing.
4. [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] — source-to-contract traceability and implementation gaps.
5. [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] — ordered V1 release gates and playtest entry boundary.
6. [[Development Intelligence/Portfolio Dashboard]] — current high-level project status and priority sequence.

## Newly recorded V1 scope decisions
- OD-063 approves the five-map/two-pillar V1 content scope.
- OD-064 requires every V1 map to start and complete from one Survivor + one human controller (1v1).
- OD-065 preserves whole-group integrity and fills compatible Forming matches with whole groups first.
- OD-066 separates the 1–24 social Waiting Room from the 2–12 match roster.
- OD-067 approves intact 2- or 3-player Survivor parties and explicitly gated Survivor-only active backfill.
- OD-068 approves per-player opt-in post-match continuation and regrouping with fresh roles and MatchIds.
- OD-060 fixes standard matches at 2–12 participants: exactly one human Threat Controller and 1–11 Survivors. Matchmaking targets 12 over an approximately 30-second fill window, starts a valid full roster immediately, and starts any valid roster of at least 2 at expiry, including 1v1.
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] is the canonical V1 map authoring entry point.

## Risk domains to monitor

| Risk domain | Canonical source | Current treatment |
|---|---|---|
| Transfer uncertainty, partial arrival and recovery | [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] | Proposed recovery semantics; source/contract gaps remain |
| Durable match record ownership | [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] | One proposed MatchBackend facade and one repository writer; owner approval pending |
| Profile lease, rewards and shutdown | [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] | Proposed lifecycle; implementation incomplete |
| Gameplay transactions and trusted interactions | [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] | Proposed atomic transaction model; gameplay modules missing |
| Match results and individual return | [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] | Proposed immutable result and per-player recovery; modules missing |
| Threat, combat, survivor state and escape | [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] | Design/contract work; source modules missing |
| Maps, catalogs and authored content | [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] · [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] | Five-map specs and design-only manifests created; only two map IDs currently recognized by source; map assets/compiler/runtime integration incomplete |
| Client, HUD and accessibility | [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] | Design-only; client/shared runtime tree missing |
| Monetization, analytics, privacy and operations | [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]] | Proposed; empty catalogs and no approved live IDs |
| Release readiness | [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] | V1 not functional, operational or monetized; human playtest remains blocked |

## Portfolio decision memory

- [[Development Intelligence/Portfolio Decision Ledger]] records portfolio-wide accepted/denied decisions and links project-specific decision authorities without duplicating them.
- [[Development Intelligence/Transferability and Lessons Library]] records lessons extracted from decisions with explicit transferability labels.

## Update protocol

- Do not duplicate decision wording or approval state here.
- Record new questions, alternatives and explicit approvals in the consolidated owner-decision register.
- Record architectural conflicts in the architecture authority/conflict register.
- Record implementation facts in the cross-repository source-of-truth register with repository, branch, commit and source paths.
- Update the dashboard only when the canonical evidence changes.
- Keep proposed, owner-approved, committed, runtime-verified and released states distinct.

## Change history

| Date | Change | Authority |
|---|---|---|
| 2026-12-26 | Initial navigation index; consolidates links to existing decision and risk authorities without duplicating their contents | Existing architecture and portfolio governance records |


## Owner decision status update — 27 December 2026

OD-060 through OD-069 are owner-approved and recorded in the canonical project authority. Current owner register status is **0 Pending / 69 Approved / 0 Rejected**.

- OD-060: standard matches contain 2–12 participants: exactly one human Threat Controller and 1–11 Survivors. The valid minimum is 1v1; target 12 players within the approximately 30-second fill window, launch a valid full roster immediately, and launch any valid roster of at least two at expiry. AI takeover and multiple Threat Controllers are not permitted.
- OD-061: [[Art/Ruined Season Art Direction Bible]] is the adapted governing art authority; historical AFTERLIFE source retained for provenance.
- OD-062: [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]] are the split canonical material records.


## Extra Threat & Map Expansion boundary — 27 December 2026

- [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] is the separate post-V1 register for additional threats and dedicated maps.
- V1 remains the five OD-063 pairings only. The four entries in the expansion register are concepts, not approved content.
- The register is linked from the V1 Map Portfolio and does not add destination cards, map votes, active shop SKUs or runtime MapIds.
- OD-069 is approved with modification and is part of the 69 approved decisions. Players cannot choose/request either role; RoleService assigns one Threat Controller and the remaining players as Survivors.

## Current approval and implementation distinction

Owner approvals: **0 Pending / 69 Approved / 0 Rejected**. This is a policy count, not an implementation count. The canonical main source remains behind the latest lobby/match contract in several areas; see the current implementation traceability addendum and open issues #95 and #96.


## Owner-approved amendments — 28 December 2026
- **OD-070:** any member of an intact admitted party may be selected as the sole Threat Controller during initial role assignment; OD-067 active-match Survivor-only backfill remains.
- **OD-071:** Match Client and Remote Protocol baseline approved; per-domain payload/rate details remain unresolved.
- **OD-072:** current title is **Ruin Season**, superseding earlier Ruined Season current-title references. Preserve historical paths/identifiers until a separate migration is approved.

The consolidated register's original OD-001–OD-069 record is preserved; the latest amendments are appended there. The reconstructed owner-decision total is 72 approved, but OD-070/071 source PRs and this amendment remain unmerged until reviewed.
