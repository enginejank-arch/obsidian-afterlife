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

## Owner delegation — autonomous V1 creative and technical completion (28 December 2026)

The Project Owner's latest instruction grants Codex full creative and technical authority to complete Ruin Season V1. This is a standing implementation delegation through project completion, not approval limited to one ticket or map.

Within the established V1 scope, Codex is authorized to independently choose, design, author, tune, implement, revise and integrate:
- map content, authored Studio templates, map versions and runtime dependencies;
- objective progression, resource yields and respawn behavior, crafting quantities and durations, shelter limits and protection values;
- threat abilities, costs, cooldowns, durations, telegraphs and counterplay;
- match pacing, interaction ranges/cooldowns, hazard tuning, progression/reward tuning and ordinary economy balance;
- architecture, schemas, APIs, adapters, runtime composition, UI/UX, audiovisual presentation and production tooling;
- missing features or refinements needed to make the complete V1 experience cohesive, playable and launch-ready.

**Precedence:** this newer owner delegation supersedes earlier wording in this register and its linked design documents that would require another owner approval for ordinary in-scope creative, numerical-balance, map-authoring or implementation choices. Existing approved decisions remain the baseline where coherent. If a contradiction or missing choice must be resolved to complete V1, Codex selects the strongest coherent solution, reconciles every affected consumer, records the rationale and proceeds without requesting approval.

Codex must still preserve evidence integrity and external boundaries. This delegation does not invent or authorize fabricated Roblox PlaceIds, Creator Hub asset/product IDs, actual platform prices, credentials, legal/IP clearances, account-controlled actions, policy exceptions, or claims that Studio execution, playtesting, publication or deployment occurred when it did not. Build complete typed configuration and safe fallback paths around unavailable external values, isolate only the exact external action, and continue all independent work. Runtime readiness and release claims still require the relevant real validation evidence.

This delegation authorizes implementation and design decisions; it does not itself certify that any feature, asset, map, test, Studio template or release gate is complete.


## Owner ratification — current authored V1 design corpus (28 December 2026)

The Project Owner hereby approves and ratifies the design choices, intended player-facing behaviors, creative direction, mechanics, map concepts, authored content specifications, system architecture, UX direction, audiovisual direction, and proposed numerical tuning values documented in the **current Ruin Season V1 design corpus** in this vault as of this date. This is blanket design approval for the current authored V1 work; Codex and implementation agents do not need separate approval for each document, system, map, ability, recipe, objective, UI flow, progression element, shop concept, audio/visual concept, or ordinary balance value already documented or reasonably required to complete those designs.

This ratification includes the current V1 five-map portfolio and map dossiers/manifests; the two gameplay pillars and threat designs; lobby, party, matchmaking and post-match flows; objectives, resources, crafting and match shelters; player state, combat, escape, results, rewards, progression and persistence; shop and monetization experience design; UI/accessibility; art, model, animation, audio, VFX and material specifications; and the supporting architecture, API contracts, implementation handoffs and production plans. Where an authored document labels a choice as proposed, provisional, placeholder or design-only solely because owner approval was previously missing, that approval dependency is now removed for in-scope V1 design decisions. Such content is approved as design direction, not as evidence of implementation or runtime readiness.

**Specific OD-070 ratification:** party membership remains an atomic queue-admission and continuity unit, but does not disqualify any party member from selection as the match's sole human Threat Controller. If one party member is assigned Threat, the other admitted party members enter the same match as Survivors. Role assignment is performed against the final authoritative roster. Existing 2–12 capacity, exactly one human Threat Controller, 1–11 Survivors, whole-group admission and OD-069's prohibition on player role choice remain in force. This supersedes only OD-067's Survivor-only party-role restriction.

**Precedence and scope:** this ratification supersedes older wording throughout current V1 documents that says ordinary authored design choices, creative concepts or numerical tuning require another owner approval. Preserve historical documents and provenance, but do not treat archived/legacy material, explicitly post-V1 expansion proposals, or ideas marked as deferred/out of V1 as newly adopted launch scope merely because they exist in the vault. Where current V1 documents conflict, reconcile them against the latest explicit owner decisions and this ratification; preserve the more specific approved constraints and record the selected resolution.

**External and evidence boundaries remain unchanged:** this is design approval, not a claim that implementation, automated tests, Roblox Studio validation, multiplayer playtesting, security review, asset licensing, publication or deployment has occurred. It does not fabricate or supply actual Roblox PlaceIds, Creator Hub asset/product IDs, platform prices, credentials, legal/IP clearances or account-controlled settings. Those exact external facts/actions and all verification gates still require real values and evidence. Continue all implementation and validation work that does not depend on them.



## Final blanket owner ratification — all authored Ruined Season V1 documentation — 2026-12-28

The Project Owner approves and ratifies all authored Ruined Season V1 documentation and the design choices expressed in it, including current specifications, proposals, provisional design sections, map dossiers/manifests, threat and Survivor designs, lobby/matchmaking, objective/resource/crafting/shelter systems, combat/state/escape/outcomes, results/rewards/progression, shop/economy, architecture/API contracts, art/model/material/animation/audio/VFX/UI/accessibility and production/QA/operations handoffs. Any routine owner-approval dependency stated in those current V1 documents is removed. Codex may select and complete TBD values, reconcile alternatives, tune balance and implement the coherent V1 solution without another approval request.

This does not promote archived/legacy material, research examples, explicitly post-V1/deferred expansion concepts or unrelated portfolio documents into V1 scope. Explicit owner decisions and specific invariants remain controlling except where this addendum explicitly supersedes them. OD-070 is ratified: party membership remains atomic for admission/continuity but a party member may be selected as the sole human Threat Controller; remaining admitted members play as Survivors in that match. Preserve OD-069's prohibition on player role choice, the 2–12 match cap and exactly one Threat Controller.

This is design approval only. It does not certify implementation, assets, Studio templates, tests, runtime readiness, publication, platform IDs/prices, licensing or deployment. Keep all evidence and external-value boundaries intact. The detailed cross-reference and precedence record is [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]].

