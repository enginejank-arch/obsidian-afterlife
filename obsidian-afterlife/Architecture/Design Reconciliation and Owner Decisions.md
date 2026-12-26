# AFTERLIFE — Design Reconciliation and Owner Decisions Register

**Date:** 2026-12-26  
**Status:** Working design register — approved decisions distinguished from proposals  
**Purpose:** Prevent older drafts, new contracts and owner-only decisions from silently contradicting one another.

---

## 1. Canonical decisions to carry forward

The latest Project Dashboard, Multiplayer Foundation Architecture and Asymmetric Multiplayer Specification are the current authority for the following:

- Match size: minimum 8, preferred 10, maximum 12.
- Exactly one player-controlled threat and 7–11 survivors.
- Two maps share one match foundation.
- The Forgotten Valley uses the player-controlled DisasterController.
- The Hollow Forest uses the directly controlled Warden.
- Server-authoritative role assignment, gameplay state, objectives, resources, damage, inventory and rewards.
- MatchService is the sole match phase and winner owner.
- Public and private matchmaking, map voting and return continuity belong to the shared lobby/match architecture.

### Older draft conflicts

The earlier Game Design Document at 02 - Game Design/Untitled.md contains an initial 5–9 player proposal and language that permits one or more disaster controllers. Those statements conflict with the later 8–12 / exactly-one-threat architecture and should be treated as superseded for current design work. Preserve the original history; update its wording only through a deliberate document revision.

## 2. Decisions still open and requiring owner approval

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

Crafting and shelter construction need an all-or-nothing multi-item operation. See [[InventoryService Atomic Transactions - Contract Addendum]]. The main InventoryService contract and all consumers still require reconciliation.

### 3.4 Map content manifests

See [[Map Manifest and Objective Graph Design]]. The first-pass objective chains are proposals. Exact markers, graph edges, map assets and balance values remain unapproved.

## 4. Proposed V1 scope discipline

A proposed scope filter, not an owner-approved feature list:
- Prioritize one reliable shared multiplayer loop and two distinct map experiences.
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

- [x] 8–12 player / one-threat architecture conflict identified and canonicalized to the newer approved architecture.
- [x] Match shelters distinguished from persistent personal housing.
- [x] Owner-only policy decisions listed.
- [x] V1 scope risks and future ideas recorded.
- [ ] Legacy GDD wording reconciled in a deliberate revision.
- [ ] Persistent HousingService scope approved or explicitly deferred.
- [ ] Owner decisions resolved.
- [ ] Implementation and verification authorized.

No source code, tests, Studio execution or deployment were performed.
