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

## Risk domains to monitor

| Risk domain | Canonical source | Current treatment |
|---|---|---|
| Transfer uncertainty, partial arrival and recovery | [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] | Proposed recovery semantics; source/contract gaps remain |
| Durable match record ownership | [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] | One proposed MatchBackend facade and one repository writer; owner approval pending |
| Profile lease, rewards and shutdown | [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] | Proposed lifecycle; implementation incomplete |
| Gameplay transactions and trusted interactions | [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] | Proposed atomic transaction model; gameplay modules missing |
| Match results and individual return | [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] | Proposed immutable result and per-player recovery; modules missing |
| Threat, combat, survivor state and escape | [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] | Design/contract work; source modules missing |
| Maps, catalogs and authored content | [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] | Draft manifests; authored runtime maps/assets incomplete |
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
