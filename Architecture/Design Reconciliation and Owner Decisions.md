# Ruined Season — Design Reconciliation and Owner Decisions Register

**Date:** 2026-12-27  
**Status:** Working design register — OD-001 through OD-069 approved (OD-069 modified); OD-060 population is fixed at 2–12  
**Purpose:** Prevent older drafts, new contracts and owner-only decisions from silently contradicting one another.

---

## 1. Historical match-structure proposals — OD-060 approves two-player floor and scale-up

The vault contains conflicting historical match-structure proposals. They are preserved as research/design inputs, not current approved scope:

- `Games/Project 001 - AFTERLIFE/Legacy/Multiplayer Foundation Architecture v1.1.md` labels 8–12 players and one player-controlled threat as an approved historical design direction. It is stored under the AFTERLIFE Legacy path and is not sufficient evidence of current Ruined Season owner approval.
- `02 - Game Design/README - Game Design.md` explicitly states that the early 5–9 and 8–12 player proposals are both historical and neither is silently promoted to current approved scope.
- `Development Intelligence/Portfolio Dashboard.md` also records both player-count proposals as unresolved.
- The current Project 001 owner decision register records OD-001–OD-059 as Pending, with no approved decision establishing match size, participant structure or threat count.

**Historical status before OD-060/OD-064 owner confirmation (superseded):** the previous two-map and 5–9 / 8–12 player proposals were historical options, not current approved policy. This paragraph records the historical conflict; it is superseded for V1 minimum composition by OD-064 below. Larger population limits/ratios remain open under OD-060. Preserve all legacy specifications and their provenance.

## 2. Parameters and implementation work still open after owner approvals

Do not invent these values or silently promote a proposal to approved scope.

### Lobby and transfer policy
- Empty Open lobby behavior confirmation.
- Closed lobby record retention.
- Notification queue shutdown behavior.
- Partial initial roster: wait policy, reduced-roster start eligibility, failed-player recovery and source-lobby release.
- Partial return: fallback destination, late return handling and private-party continuity.
- Durable match/transfer record retention and archival.

### Match and map design
- Final match duration and phase timings.
- Final Forgotten Valley objective dependencies and evacuation threshold.
- Hollow Forest's exact extraction mechanism and final objective graph.
- Exact resource quantities, node counts and respawn values.
- Shelter limits, health, protection and repair values.
- Blackout event frequency and recovery rules.
- Whether AI threat fallback is in V1 or deferred.
- Actual PlaceIds, asset hierarchy, spawn coordinates and secure-place settings.

### Monetization and operations
- V1 product catalog, product IDs, Robux prices and release cadence.
- Refund, purchase support and catalog rollback policy.
- Private-server monetization scope.
- Profile, receipt, reward and match record retention.
- Analytics event retention, privacy class and operator access.

## 3. Architectural gaps discovered

### 3.1 Personal homes are not the same as match shelters

The Game Design Document calls for two housing systems:
- Temporary match shelters, built and destroyed within a match.
- Persistent personal homes, decorated and upgraded between matches.

The new ShelterService contract covers only match-local structures. A separate persistent housing design is required if personal homes remain in V1. It must define ownership, plot allocation, saved layout schema, asset allowlist, decoration catalog, permissions, migration, backup/rollback and optional monetization boundaries. Do not stretch ShelterService into owning persistent homes.

### 3.2 Persistent profile and purchase ownership

PlayerDataService is proposed as the single profile owner. EconomyService, ReceiptHandler, RewardService and RoleService still need exact API/Bootstrap reconciliation. Receipt and match reward idempotency namespaces remain separate.

### 3.3 Inventory transaction boundary

Crafting and shelter construction need an all-or-nothing multi-item operation. See [[API Contracts/InventoryService Atomic Transactions - Contract Addendum]]. The main InventoryService contract and all consumers still require reconciliation.

### 3.4 Map content manifests

See [[Architecture/Map Manifest and Objective Graph Design]]. The first-pass objective chains are proposals. Exact markers, graph edges, map assets and balance values remain unapproved.

## 4. Proposed V1 scope discipline

A proposed scope filter, not an owner-approved feature list:
- Prioritize one reliable shared multiplayer foundation and five dedicated map experiences across two mechanically distinct survival pillars.
- Keep the initial cosmetic economy separate from match power.
- Defer persistent personal housing if its storage, permissions and content pipeline cannot be designed without threatening the core match foundation.
- Defer AI threat fallback unless it is explicitly selected as a launch requirement.
- Keep Blackout as a configurable event proposal until its fairness and recovery rules are approved.
- Avoid adding trading/gifting until item provenance, ownership transfer and exploit boundaries are fully specified.

## 5. Future ideas register

- Persistent personal-home layout presets with server-owned asset catalogs.
- Shared party home as a social hub extension.
- Seasonal environmental events with reversible manifest configuration.
- Match incident timeline connecting lobby, transfer, admission, result, reward and return.
- Player-facing privacy controls for post-match summaries.
- A content governance manifest linking every map release to assets, localization, tuning and rollback references.
- A service dependency map generated from contract metadata once implementation is authorized.

## 6. Status

- [x] 8–12 / one-threat proposal reclassified as historical; larger population policy remains pending under OD-060.
- [x] OD-063 approves five dedicated V1 map/threat combinations across monster and disaster survival.
- [x] OD-064 approves one Survivor + one human controller as the minimum supported start on every V1 map.
- [x] Match shelters distinguished from persistent personal housing.
- [x] Owner-only policy decisions listed.
- [x] V1 scope risks and future ideas recorded.
- [ ] Legacy GDD wording reconciled in a deliberate revision.
- [ ] Persistent HousingService scope approved or explicitly deferred.
- [ ] Owner decisions resolved.
- [ ] Implementation and verification authorized.

No source code, tests, Studio execution or deployment were performed.


---

## Owner confirmation addendum — V1 scope and solo match floor — 2026-12-27

Owner-approved entries are recorded in [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]:

- **OD-063 Approved:** five dedicated V1 map/threat combinations split into three monster-survival maps (Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker) and two player-controlled disaster maps (Forgotten Valley/Tempest, Cinderline Ridge/Wildfire).
- **OD-064 Approved:** every map must support a match beginning with exactly one Survivor and one human-controlled threat controller. Required objectives and counterplay must work for one Survivor.

The historical 5–9 and 8–12 population proposals remain unapproved. OD-060 approves the exact two-player start floor and scale-up direction; maximum population, role distribution, additional controller count and the scaling curve remain TBD parameters. OD-060 does not approve a maximum roster, AI takeover, simultaneous multi-threat match, match timer or numerical balance.

The five individual map specifications and design-only manifests are indexed at [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]. Documentation scope approval does not authorize code implementation, runtime testing, Studio execution, human playtesting, publishing or deployment.


## Owner approval reconciliation — 27 December 2026

OD-001 through OD-064 are now approved in the canonical owner register. The earlier heading “Decisions still open and requiring owner approval” describes the original review-time backlog and is not current approval status; retain it as historical context. Remaining unresolved values are parameters and implementation/design tasks, not pending owner approval of the approved directions.

- OD-060: start every V1 map with exactly one Survivor and one human-controlled Threat Controller (two players), then scale to larger populations. Maximum population, Survivor/controller ratio, additional human-controller support and scaling rules remain to be specified. No AI takeover or multi-threat requirement is implied.
- OD-061: [[Art/Ruined Season Art Direction Bible]] is the governing visual authority, adapted from the preserved historical AFTERLIFE Bible.
- OD-062: reusable standards and Ruined Season-specific material palette/mapping are separated into [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]].


---

## Current owner-decision correction — 27 December 2026

This addendum supersedes the earlier open-population wording above. The previous text remains as historical context, not current policy.

- **OD-060 Approved and resolved:** standard matches are 2–12 participants, exactly one human Threat Controller and 1–11 Survivors. Matchmaking targets 12 over an approximately 30-second fill window; start a valid full roster immediately, or start any valid roster of at least 2 at expiry, including 1v1.
- **OD-065 Approved:** whole queued groups remain indivisible; compatible Forming matches are filled with whole groups before creating new matches.
- **OD-066 Approved:** social Waiting Rooms support 1–24 members, separately from the 2–12 match cap. A one-player lobby is valid but cannot start a match. Groups larger than 12 remain intact and deferred.
- **OD-067 Approved:** premade parties of 2 or 3 queue as intact Survivor groups; the complete party must fit. Active backfill is Survivor-only and requires explicit server-authored BackfillOpen state and exactly one existing Threat Controller.
- **OD-068 Approved:** per-player opt-in post-match rematch, continuation, combined queue, public-lobby return or leave; preserve intact parties unless explicit consent to leave; new MatchId and fresh role assignment.
- **Current approved count:** 0 Pending / 69 Approved / 0 Rejected.
- **OD-069 Approved with modification:** unified population-first queue; no player role choice, role ticket, role preference or role opt-in/opt-out. RoleService alone assigns exactly one human Threat Controller; all other match participants are Survivors. See the canonical consolidated approval register and RS-LOBBY-MATCH-ARCH-001 for binding scope.

The separate [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] is established under owner direction. It is a post-V1 register; its candidate concepts remain proposals.

No owner decision or architecture document certifies implementation. Current source and runtime status remains governed by the implementation traceability matrix and open implementation issues.


---

## OD-071 — Match Client and Remote Protocol baseline — 2026-12-28

**Status: APPROVED by owner.**

Approve the existing [[API Contracts/Match Client and Remote Protocol - API Contract]] as the implementation baseline for the Survivor/client experience, including its exact identity/status/snapshot reconciliation (revision 1.1) and Ping/ItemUse route-readiness clarification (revision 1.2), as clarified in [[2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]].

Approval covers:
- MatchIntent, MatchSnapshot, MatchNotification, MatchStatusRequest and MatchStatusResponse names and directions.
- Versioned intent, response, snapshot and notification envelope semantics.
- Client RequestId correlation vs server-generated OperationId, stable retries, duplicate handling and status distinctions.
- MatchId/MapVersion/PhaseRevision/domain-revision binding, stale-data rejection and safe reconnect/status recovery.
- Server-authoritative routing, privacy boundaries and forbidden client setters.
- Existing LobbyRequest/LobbyNotification compatibility; no lobby protocol migration.
- Ping only when its owning service is composed, ready and enabled by pinned policy; generic ItemUse disabled until an approved owner/effect contract exists.

**Explicitly not approved by implication:** guessed domain payload schemas, exact RequestId encoding/retention, numerical or rate limits, final reason-code registries, or unapproved domain mechanics. Those require canonical service-owner agreement and versioned contract updates. This decision does not itself create remotes, publish server snapshots, change Rojo mappings, or reassign ownership of shared services.

**Implementation rule:** client UI may render only safe server-confirmed snapshots/events and submit bounded intents. Accepted/Pending/Unavailable are not success. No client action may set authoritative gameplay state.
