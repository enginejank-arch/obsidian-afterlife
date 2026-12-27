# Project 001 — Decisions and Risks Index

**Scope:** Project 001 — Ruined Season  
**Status:** Navigation and accountability index; not a duplicate decision authority.  
**Rule:** The linked canonical owner-decision and architecture registers own the actual decision text, approval state and risk detail. Update those records first; update this index when authority or navigation changes.

## Canonical decision authorities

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

OD-060, OD-061 and OD-062 are approved and migrated into the canonical project authority. Current owner register status is **0 Pending / 68 Approved / 0 Rejected**.

- OD-060: two-player start (one Survivor + one human-controlled map Threat Controller) on every map, with scaling to larger populations. Exact maximum, role ratio, additional human-controller support and scaling rules remain open parameters; AI takeover and multi-threat play are not implied.
- OD-061: [[Art/Ruined Season Art Direction Bible]] is the adapted governing art authority; historical AFTERLIFE source retained for provenance.
- OD-062: [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]] are the split canonical material records.


## Extra Threat & Map Expansion boundary — 27 December 2026

- [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] is the separate post-V1 register for additional threats and dedicated maps.
- V1 remains the five OD-063 pairings only. The four entries in the expansion register are concepts, not approved content.
- The register is linked from the V1 Map Portfolio and does not add destination cards, map votes, active shop SKUs or runtime MapIds.
- OD-069 remains an unapproved draft proposal and is not part of the 68 approved decisions.

## Current approval and implementation distinction

Owner approvals: **0 Pending / 68 Approved / 0 Rejected**. This is a policy count, not an implementation count. The current canonical source includes the partial OD-065 queue/map tranche and the latest shop integration. It remains incomplete: party subgroups, MessagingService worker, composite match transfer, MatchPlace composition and runtime verification remain open under issues #95 and #96.


## OD-065 implementation progress — 27 December 2026

- The approved 68-decision register is unchanged; this source tranche creates no new owner decision and does not approve OD-069.
- Canonical source branch: `codex/rs-od065-canonical-source-sync-v2`.
- Derived source implementation PR: https://github.com/enginejank-arch/Afterlife/pull/8 (draft).
- The five V1 map identities and separate 1–24 social / 2–12 match capacity are now represented in source. The durable queue repository and two-phase group reservation foundation are present.
- End-to-end matchmaking remains incomplete until the worker, existing-Forming fill, composite transfer writer, dispatch adapter and runtime recovery are implemented and tested. Issue #95 remains open; MatchPlace composition #96 remains separate.
- The Extra Threat & Map Expansion Register remains post-V1 only. Its candidates are not active MapIds, destinations, shop SKUs or V1 dependencies.


## Source implementation synchronization — 27 December 2026

- [Afterlife source PR #10](https://github.com/enginejank-arch/Afterlife/pull/10) contains the matchmaking tranche stacked on the latest shop-area branch.
- [Obsidian source synchronization PR #100](https://github.com/enginejank-arch/obsidian-afterlife/pull/100) carries the source into the canonical vault branch.
- Shop implementation is preserved; no commerce activation or live product approval is implied.
- The matchmaking queue currently treats a whole social lobby as one indivisible group. Party subgroups are not yet implemented, so public matchmaking is not ready.
- Expansion register candidates remain post-V1 and outside the V1 MapCatalog.
