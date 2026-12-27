# Ruined Season — Consolidated Owner Decision Brief and Approval Register

**Date:** 26 December 2026  
**Status:** Current register includes owner-approved OD-063/OD-064; all other decisions retain their recorded approval states  
**Authority:** Only the project owner can approve product policy, numeric balance, scope, monetization, retention and release decisions  
**Execution boundary:** Vault-only documentation. No source implementation, tests, Studio/runtime execution, deployment or playtesting.

## 1. Purpose

This register consolidates owner-only decisions discovered across the P0/P1/P2 design reconciliations. It prevents a proposed default, research inference or contract statement from being mistaken for owner approval.

Every decision has:
- an ID;
- the unresolved question;
- a recommended default where evidence supports one;
- a viable alternative;
- consequences/trade-offs;
- approval status.

No recommended default below is active until explicitly approved.

## 2. P0 — multiplayer, persistence and lifecycle

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-001 | MatchBackend public facade and MatchRecordRepository sole writer | Preserve MatchBackend facade; repository is private single writer | Direct repository access from MatchArrivalService adds a second public path and increases coupling | Pending |
| OD-002 | Phase A durable transfer migration | Extract current store/key/schema behind repository; preserve AFTERLIFE_MatchTransfers_v1 and L_<LobbyId> | Migrate immediately to attempt-index + MatchId records; requires staged multi-key recovery and rollback | Pending |
| OD-003 | Phase B attempt history shape | Defer until Phase A stable; then evaluate immutable MatchId record + LobbyId pointer | Bounded history embedded in LobbyId record; simpler writes but compaction/record-size risk | Pending |
| OD-004 | Full-group launch uncertainty | LaunchUnknown never permits automatic full-group relaunch | Operator/owner recovery action after evidence review | Pending |
| OD-005 | Partial initial roster arrival | Preserve exact arrivals; no reduced-roster start unless explicitly approved | Reduced roster can preserve a round but changes fairness, role count and objective balance | Pending |
| OD-006 | Per-player retry policy | Retry only a player with exact definitive failure for current PlayerTransferAttemptId | Abort whole match; safer but wastes valid arrivals | Pending |
| OD-007 | Lobby record/attempt retention | Preserve unresolved records indefinitely until reconciled; define terminal archive separately | Fixed expiry risks deleting evidence needed for delayed arrival/replay | Pending |
| OD-008 | Profile lease protocol | LeaseToken + LeaseGeneration fencing and one FIFO queue per UserId | JobId-only ownership is simpler but cannot distinguish stale same-server acquisitions | Pending |
| OD-009 | Legacy profile lock migration | Controlled old-writer drain/compatibility barrier before token fencing is authoritative | Mixed-version writers risk stale release/mutation | Pending |
| OD-010 | Lease duration/renewal/queue/retry budgets | Use configurable bounded budgets; do not hardcode until operational envelope is approved | Fixed constants simplify launch but create false safety under platform load | Pending |
| OD-011 | Profile mutation ordering | One per-user FIFO across profile writes, receipts, rewards, renewal, save and release | Independent queues risk reordering and stale cache publication | Pending |
| OD-012 | Disconnected reward delivery | Persist obligation in MatchResultsRepository and apply only on a future valid profile lease | Immediate profile-only grant can lose rewards after PlayerRemoving | Pending |
| OD-013 | Unified result/reward/return aggregate | One MatchResultsRepository aggregate per MatchId: Result + RewardPlan + GrantDeliveryLedger + ReturnLedger | Separate RewardOutboxRepository can scale delivery but adds cross-ledger reconciliation | Pending |
| OD-014 | Reward completion versus return start | Allow return after Result + RewardPlan + ReturnLedger are durable (PlanDurable) | Wait for every reward Applied; simpler player receipt but can strand disconnected users | Pending |
| OD-015 | Return transport boundary | Separate ReturnTransferBackend + ReturnArrivalService, with MatchResultsRepository as ledger | Extend MatchBackend generically; fewer adapters but broader facade responsibility | Pending |
| OD-016 | Return destination | Resolve original lobby if valid; otherwise require explicit approved fallback | New private lobby or public lobby; affects party continuity and privacy | Pending |
| OD-017 | Partial return/party continuity | Per-player durable return states; no silent party merge | Group-only return can simplify party UX but strands late/disconnected players | Pending |
| OD-018 | Shutdown | One ShutdownCoordinator; freeze, drain queues, preserve unknown obligations, release exact lease tokens | Independent BindToClose callbacks can race and exceed shutdown budget | Pending |
| OD-019 | Shutdown deadline/queue limits/retention | Configurable values with headroom below Roblox platform bound | Fixed values need platform/load evidence | Pending |

## 3. P0/P1 — gameplay policies and participant outcomes

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-020 | SurvivorVictoryPolicy | Individual escape recorded separately; team result evaluated from canonical participant snapshot | AtLeastOneEscaped or threshold-based rule; changes objective pacing and fairness | Pending |
| OD-021 | DisconnectPolicy for survivors | Disconnected is not automatically Escaped or Eliminated; preserve Pending until policy/deadline resolves | Immediate elimination; simpler but harsh on network loss | Pending |
| OD-022 | DisconnectPolicy for threat | Explicit grace/pause then approved forfeit outcome; no AI replacement in V1 by default | Immediate survivor victory or AI takeover; materially changes round integrity | Pending |
| OD-023 | Rejoin support | Require new verified MatchReconnect admission and profile lease; terminal states remain terminal | No rejoin in V1; simpler but increases abandonment cost | Pending |
| OD-024 | Downed/revive mechanic | Keep optional/unapproved until full combat and revive state machine is designed | Disable downed/revive; lethal effect goes directly to Eliminated | Pending |
| OD-025 | Threat ability cooldown charge point | One explicit lifecycle point shared by both archetypes | Charge at request/telegraph/effect; each changes exploit and feel | Pending |
| OD-026 | AI threat fallback | Defer from V1 unless owner explicitly adds it | AI fallback increases scope and changes asymmetric role promise | Pending |
| OD-027 | Personal housing scope | Treat persistent personal homes as separate HousingService; defer from match-local shelter V1 unless approved | Include housing in V1; adds persistent plot, permissions, migration and purchase surface | Pending |
| OD-028 | Two-player item transfer | Disable until one atomic two-inventory commit boundary exists | Enable sequential transfer only by accepting duplication/loss risk (not recommended) | Pending |
| OD-029 | Item-use effects | Disable generic ItemUse until every item has an approved effect owner and reservation/replay contract | Allow generic effects; risks arbitrary client-triggered gameplay mutations | Pending |

## 4. P1 — maps, catalogs and balance

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-030 | Forgotten Valley objective graph | Retain current Research/91 candidate chain and parallel route clearing as draft | Reorder/replace objectives; affects map authoring and pacing | Pending |
| OD-031 | Hollow Forest extraction fiction | Choose one clear server-authored extraction mechanism | Vehicle/gate/signal/lift or other; each changes assets, objectives and threat routes | Pending |
| OD-032 | Required objective failure propagation | Required prerequisite failure marks dependents DependencyFailed; optional failures stay isolated | Retryable reset or alternate path; must be explicit in manifest | Pending |
| OD-033 | Objective RequiredPlayers semantics | Current service semantics are distinct contributors over objective lifetime; confirm or revise | Simultaneous contribution changes team coordination and objective timing | Pending |
| OD-034 | ItemId/KitItemId/BuildableId namespace | Separate item, buildable and recipe identifiers with explicit crosswalk | Reuse KIT_* string for both item/buildable; creates ambiguity and catalog collisions | Pending |
| OD-035 | Hollow Forest item candidates | Define ITEM_RESEARCH_SAMPLE, ITEM_NOISE_DECOY, KIT_NOISE_DECOY and KIT_FACILITY_COMPONENT categories/consumers | Remove or defer ambiguous items | Pending |
| OD-036 | Resource/recipe/shelter numeric balance | Keep all quantities, yields, stack/weight, costs, durations, health and protection TBD until authored | Choose initial numbers; requires playability/balance evidence unavailable in design-only phase | Pending |
| OD-037 | MapVersion/catalog migration | Pin every match to exact MapVersion and catalog versions; no hot swap | Allow compatible catalog updates mid-match; higher consistency risk | Pending |
| OD-038 | Map asset hierarchy and streaming budget | Approve only after Roblox project/map templates exist | Choose from written briefs alone; risks wrong scale/performance assumptions | Pending |

## 5. P1 — client, accessibility and communication

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-039 | Match remote protocol version/names | MatchIntent, MatchSnapshot, MatchNotification, MatchStatusRequest/Response; preserve lobby remotes until migration | One combined remote; simpler but less clear event/type boundaries | Pending |
| OD-040 | RequestId/OperationId semantics | Client RequestId is correlation; server generates OperationId | Client-supplied operation identity; increases spoof/replay risk | Pending |
| OD-041 | Ping catalog/recipient policy | Fixed preset pings, voice-independent, role/phase/visibility filtered | Freeform text or unrestricted pings; increases moderation/privacy burden | Pending |
| OD-042 | Downed/revive screen scope | Keep hidden/disabled until OD-024 is approved | Design full downed UX now; risks implying an unapproved mechanic | Pending |
| OD-043 | Device support | Keyboard/mouse, gamepad and touch with one semantic action map | Narrow initial device scope; limits platform reach | Pending |
| OD-044 | Accessibility defaults | Captions/visual equivalents, reduced motion/shake, low effects, text/contrast controls | Opt-in only; risks critical information being inaccessible | Pending |
| OD-045 | Client layout/orientation | Responsive/safe-area aware, dynamic PreferredInput | Fixed layout/orientation; lower adaptation but less coverage | Pending |

## 6. P1 — monetization, analytics and operations

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-046 | Monetization scope | Cosmetics/expression only; no gameplay advantage | Convenience or progression purchases; increases fairness/compliance risk | Pending |
| OD-047 | Paid randomized items | Exclude from V1 | Consider later only with full policy/odds/eligibility controls | Pending |
| OD-048 | Product catalog | Keep empty until actual Creator Hub IDs and approved grants exist | Populate placeholders; not valid for production | Pending |
| OD-049 | Product price/currency/region | Use real platform data and owner approval | Hardcode research prices; risks stale or misleading offers | Pending |
| OD-050 | Receipt callback model | One logical owner and one registration path per server process | Mix ProcessReceipt and BindReceiptHandler without routing governance; duplicate-grant risk | Pending |
| OD-051 | Analytics event/property budget | Low-cardinality server events; no UserId/raw secrets in custom fields | High-cardinality user-level fields; privacy and analytics quality risk | Pending |
| OD-052 | Data retention/deletion | Define per-data-class retention and support/deletion process before launch | Indefinite retention; privacy/compliance risk | Pending |
| OD-053 | Feature kill-switch authority | Owner-approved operational roles, audit trail and safe rollback | Any operator can change catalog/rewards; governance risk | Pending |
| OD-054 | Incident response | Support lookup by sanitized correlation ID/PurchaseId with audited access | No support path; unresolved receipt/reward cases become player harm | Pending |

## 7. P2 — production/release and playtest gate

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-055 | Asset production priority | Gameplay readability first: threat silhouette/telegraph, objective/map identity, then optional cosmetics | Cosmetic-first pipeline delays counterplay/accessibility | Pending |
| OD-056 | Audio rights and accessibility | Original/licensed assets; every critical cue has caption/visual equivalent | Headphone/stereo-only cues; accessibility and fairness risk | Pending |
| OD-057 | Model/animation budgets | Approve after map geometry, rig and device tiers are known | Invent polygon/texture/timing budgets now; likely rework | Pending |
| OD-058 | V1 operational readiness | All G1–G8 release gates complete with evidence | Launch with known missing systems; not a V1 | Pending |
| OD-059 | Human playtest entry | Keep closed until V1 functional, operational, monetized, verified under separate authorization, and owner opens gate | Early human testing; contradicts current directive | Pending |

## 8. Approval recording protocol

For every approved decision, record:
- Decision ID;
- exact approved wording;
- approver identity/role;
- date/time;
- scope/version;
- rationale and alternatives rejected;
- affected contracts/manifests/configs;
- migration/rollback impact;
- whether source implementation is separately authorized.

A decision approval does not automatically authorize implementation, testing, Studio execution, publishing or deployment.

## 9. Current status

- [x] Cross-repository design decisions consolidated.
- [x] Recommended defaults and alternatives recorded.
- [x] Owner-only choices separated from documented contracts.
- [x] Numeric, policy, monetization and release decisions preserved as pending.
- [ ] Owner approval of any decision.
- [ ] OD-060 match size / participant structure / threat count.
- [ ] OD-061 Ruined Season art-direction authority.
- [ ] OD-062 shared material library scope/ownership.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.
- [ ] Human playtest gate explicitly opened.

**No owner decisions were made by this register.**


## 10. Newly identified owner decision — match structure

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-060 | Match size beyond the approved minimum, participant/team structure, larger role distribution and maximum number of player-controlled threats | Minimum 1 Survivor + 1 human controller is approved by OD-064 for every V1 map. Larger population sizes/ratios remain open; do not inherit legacy 5–9 or 8–12 proposals | Larger lobbies change matchmaking, maps, Survivor workload, balance, server composition and production scope; compare only after the 1v1 baseline is validated | Pending |

OD-060 remains open for population sizes and role distributions beyond the minimum. OD-064 approves only the 1 Survivor + 1 human controller floor for every V1 map. It does not approve a maximum population, simultaneous multi-threat matches, AI takeover or source implementation.


**Current decision count:** 62 Pending / 2 Approved / 0 Rejected.

## 11. Newly identified owner decisions — art direction and mixed-scope material library

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-061 | Current Ruined Season art-direction authority | Create and approve a Ruined Season-specific Art Direction Bible with explicit visual principles, approved references, exclusions, accessibility and production constraints. Treat AFTERLIFE v1.0 as historical reference only unless explicitly adopted | Formally adopt/modify the legacy Bible, or keep visual identity unapproved; each choice affects UI, map, character, asset, product and marketing briefs | Pending |
| OD-062 | Ownership and scope of the shared material surface/damage-state library | After owner classification, split reusable portfolio-wide material standards from Ruined Season-specific palettes/mappings; preserve the existing mixed-scope record until then | Declare the whole library generic or Ruined Season-specific; risks either leaking game-specific direction into shared systems or duplicating reusable standards | Pending |

OD-061 and OD-062 are tracking entries only. Neither approves an art direction, adopts the legacy Bible, reclassifies the shared library, or authorizes asset production.

**Current decision count:** 62 Pending / 2 Approved / 0 Rejected.


## 12. Owner-approved V1 map scope and minimum match floor — 2026-12-27

| ID | Approved decision | Exact approved scope | Rationale / boundary | Status |
|---|---|---|---|---|
| OD-063 | V1 map and threat content scope | Five dedicated map/threat combinations: three monster-survival maps (Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker) and two disaster-survival maps (Forgotten Valley/Tempest, Cinderline Ridge/Wildfire). The two pillars must remain mechanically distinct. | Explicit owner confirmation of the five-map proposal. This approves the scope/working roster for V1 design, not final lore, visual art direction, asset rights, coordinates, tuning or implementation. | Approved |
| OD-064 | Minimum match-start composition | Every one of the five V1 map/threat combinations must be capable of starting a match with exactly one Survivor and one human-controlled threat controller (1v1). Required objectives and counterplay must work for one Survivor. | Explicit owner requirement. This is a hard minimum support requirement, not a maximum population or a complete team-size decision. No second Survivor, second threat or AI replacement may be silently required. | Approved |

### OD-063 / OD-064 impact and implementation boundary

- Update Project 001 design navigation and map authoring to represent all five map IDs.
- Set RequiredPlayers=1 for required objective nodes in the design-only map manifests. No simultaneous multi-player objective gate is allowed.
- Retain existing stable Forgotten Valley and Hollow Forest objective IDs unless a versioned migration is approved.
- Add three new map templates, controller archetypes, objective graphs, resource/shelter definitions and accessibility cue inventories.
- Implement a disaster-controller command role and anchor contract separately from an embodied monster spawn. The current MapLoader's ThreatSpawn assumption is not sufficient proof of support.
- Keep larger match size, maximum Survivors, side ratio, multiple simultaneous threats, match duration and population scaling under OD-060 or their respective owner decisions.
- Scope approval does not authorize source-code changes, tests, Roblox Studio execution, human playtesting, monetization, publishing or deployment.

**Updated decision count:** 62 Pending / 2 Approved / 0 Rejected.
