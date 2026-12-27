# Ruined Season — Consolidated Owner Decision Brief and Approval Register

**Date:** 26 December 2026  
**Status:** OD-001 through OD-069 are owner-approved, with explicitly bounded unresolved parameters recorded in the relevant decisions  
**Authority:** Only the project owner can approve product policy, numeric balance, scope, monetization, retention and release decisions  
**Original execution boundary:** Vault-only documentation. On 27 December 2026, the Project Owner separately authorized implementation of already-approved requirements through the active execution instruction. This does not approve unresolved numeric/product parameters or alter release/playtest gates.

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
| OD-001 | MatchBackend public facade and MatchRecordRepository sole writer | Preserve MatchBackend facade; repository is private single writer | Direct repository access from MatchArrivalService adds a second public path and increases coupling | Approved |
| OD-002 | Phase A durable transfer migration | Extract current store/key/schema behind repository; preserve AFTERLIFE_MatchTransfers_v1 and L_<LobbyId> | Migrate immediately to attempt-index + MatchId records; requires staged multi-key recovery and rollback | Approved |
| OD-003 | Phase B attempt history shape | Defer until Phase A stable; then evaluate immutable MatchId record + LobbyId pointer | Bounded history embedded in LobbyId record; simpler writes but compaction/record-size risk | Approved |
| OD-004 | Full-group launch uncertainty | LaunchUnknown never permits automatic full-group relaunch | Operator/owner recovery action after evidence review | Approved |
| OD-005 | Partial initial roster arrival | Preserve exact arrivals; no reduced-roster start unless explicitly approved | Reduced roster can preserve a round but changes fairness, role count and objective balance | Approved |
| OD-006 | Per-player retry policy | Retry only a player with exact definitive failure for current PlayerTransferAttemptId | Abort whole match; safer but wastes valid arrivals | Approved |
| OD-007 | Lobby record/attempt retention | Preserve unresolved records indefinitely until reconciled; define terminal archive separately | Fixed expiry risks deleting evidence needed for delayed arrival/replay | Approved |
| OD-008 | Profile lease protocol | LeaseToken + LeaseGeneration fencing and one FIFO queue per UserId | JobId-only ownership is simpler but cannot distinguish stale same-server acquisitions | Approved |
| OD-009 | Legacy profile lock migration | Controlled old-writer drain/compatibility barrier before token fencing is authoritative | Mixed-version writers risk stale release/mutation | Approved |
| OD-010 | Lease duration/renewal/queue/retry budgets | Use configurable bounded budgets; do not hardcode until operational envelope is approved | Fixed constants simplify launch but create false safety under platform load | Approved |
| OD-011 | Profile mutation ordering | One per-user FIFO across profile writes, receipts, rewards, renewal, save and release | Independent queues risk reordering and stale cache publication | Approved |
| OD-012 | Disconnected reward delivery | Persist obligation in MatchResultsRepository and apply only on a future valid profile lease | Immediate profile-only grant can lose rewards after PlayerRemoving | Approved |
| OD-013 | Unified result/reward/return aggregate | One MatchResultsRepository aggregate per MatchId: Result + RewardPlan + GrantDeliveryLedger + ReturnLedger | Separate RewardOutboxRepository can scale delivery but adds cross-ledger reconciliation | Approved |
| OD-014 | Reward completion versus return start | Allow return after Result + RewardPlan + ReturnLedger are durable (PlanDurable) | Wait for every reward Applied; simpler player receipt but can strand disconnected users | Approved |
| OD-015 | Return transport boundary | Separate ReturnTransferBackend + ReturnArrivalService, with MatchResultsRepository as ledger | Extend MatchBackend generically; fewer adapters but broader facade responsibility | Approved |
| OD-016 | Return destination | Resolve original lobby if valid; otherwise require explicit approved fallback | New private lobby or public lobby; affects party continuity and privacy | Approved |
| OD-017 | Partial return/party continuity | Per-player durable return states; no silent party merge | Group-only return can simplify party UX but strands late/disconnected players | Approved |
| OD-018 | Shutdown | One ShutdownCoordinator; freeze, drain queues, preserve unknown obligations, release exact lease tokens | Independent BindToClose callbacks can race and exceed shutdown budget | Approved |
| OD-019 | Shutdown deadline/queue limits/retention | Configurable values with headroom below Roblox platform bound | Fixed values need platform/load evidence | Approved |

## 3. P0/P1 — gameplay policies and participant outcomes

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-020 | SurvivorVictoryPolicy | Individual escape recorded separately; team result evaluated from canonical participant snapshot | AtLeastOneEscaped or threshold-based rule; changes objective pacing and fairness | Approved |
| OD-021 | DisconnectPolicy for survivors | Disconnected is not automatically Escaped or Eliminated; preserve Pending until policy/deadline resolves | Immediate elimination; simpler but harsh on network loss | Approved |
| OD-022 | DisconnectPolicy for threat | Explicit grace/pause then approved forfeit outcome; no AI replacement in V1 by default | Immediate survivor victory or AI takeover; materially changes round integrity | Approved |
| OD-023 | Rejoin support | Require new verified MatchReconnect admission and profile lease; terminal states remain terminal | No rejoin in V1; simpler but increases abandonment cost | Approved |
| OD-024 | Downed/revive mechanic | Keep optional/unapproved until full combat and revive state machine is designed | Disable downed/revive; lethal effect goes directly to Eliminated | Approved |
| OD-025 | Threat ability cooldown charge point | One explicit lifecycle point shared by both archetypes | Charge at request/telegraph/effect; each changes exploit and feel | Approved |
| OD-026 | AI threat fallback | Defer from V1 unless owner explicitly adds it | AI fallback increases scope and changes asymmetric role promise | Approved |
| OD-027 | Personal housing scope | Treat persistent personal homes as separate HousingService; defer from match-local shelter V1 unless approved | Include housing in V1; adds persistent plot, permissions, migration and purchase surface | Approved |
| OD-028 | Two-player item transfer | Disable until one atomic two-inventory commit boundary exists | Enable sequential transfer only by accepting duplication/loss risk (not recommended) | Approved |
| OD-029 | Item-use effects | Disable generic ItemUse until every item has an approved effect owner and reservation/replay contract | Allow generic effects; risks arbitrary client-triggered gameplay mutations | Approved |

## 4. P1 — maps, catalogs and balance

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-030 | Forgotten Valley objective graph | Retain current Research/91 candidate chain and parallel route clearing as draft | Reorder/replace objectives; affects map authoring and pacing | Approved |
| OD-031 | Hollow Forest extraction fiction | Choose one clear server-authored extraction mechanism | Vehicle/gate/signal/lift or other; each changes assets, objectives and threat routes | Approved |
| OD-032 | Required objective failure propagation | Required prerequisite failure marks dependents DependencyFailed; optional failures stay isolated | Retryable reset or alternate path; must be explicit in manifest | Approved |
| OD-033 | Objective RequiredPlayers semantics | Current service semantics are distinct contributors over objective lifetime; confirm or revise | Simultaneous contribution changes team coordination and objective timing | Approved |
| OD-034 | ItemId/KitItemId/BuildableId namespace | Separate item, buildable and recipe identifiers with explicit crosswalk | Reuse KIT_* string for both item/buildable; creates ambiguity and catalog collisions | Approved |
| OD-035 | Hollow Forest item candidates | Define ITEM_RESEARCH_SAMPLE, ITEM_NOISE_DECOY, KIT_NOISE_DECOY and KIT_FACILITY_COMPONENT categories/consumers | Remove or defer ambiguous items | Approved |
| OD-036 | Resource/recipe/shelter numeric balance | Keep all quantities, yields, stack/weight, costs, durations, health and protection TBD until authored | Choose initial numbers; requires playability/balance evidence unavailable in design-only phase | Approved |
| OD-037 | MapVersion/catalog migration | Pin every match to exact MapVersion and catalog versions; no hot swap | Allow compatible catalog updates mid-match; higher consistency risk | Approved |
| OD-038 | Map asset hierarchy and streaming budget | Approve only after Roblox project/map templates exist | Choose from written briefs alone; risks wrong scale/performance assumptions | Approved |

## 5. P1 — client, accessibility and communication

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-039 | Match remote protocol version/names | MatchIntent, MatchSnapshot, MatchNotification, MatchStatusRequest/Response; preserve lobby remotes until migration | One combined remote; simpler but less clear event/type boundaries | Approved |
| OD-040 | RequestId/OperationId semantics | Client RequestId is correlation; server generates OperationId | Client-supplied operation identity; increases spoof/replay risk | Approved |
| OD-041 | Ping catalog/recipient policy | Fixed preset pings, voice-independent, role/phase/visibility filtered | Freeform text or unrestricted pings; increases moderation/privacy burden | Approved |
| OD-042 | Downed/revive screen scope | Keep hidden/disabled until OD-024 is approved | Design full downed UX now; risks implying an unapproved mechanic | Approved |
| OD-043 | Device support | Keyboard/mouse, gamepad and touch with one semantic action map | Narrow initial device scope; limits platform reach | Approved |
| OD-044 | Accessibility defaults | Captions/visual equivalents, reduced motion/shake, low effects, text/contrast controls | Opt-in only; risks critical information being inaccessible | Approved |
| OD-045 | Client layout/orientation | Responsive/safe-area aware, dynamic PreferredInput | Fixed layout/orientation; lower adaptation but less coverage | Approved |

## 6. P1 — monetization, analytics and operations

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-046 | Monetization scope | Cosmetics/expression only; no gameplay advantage | Convenience or progression purchases; increases fairness/compliance risk | Approved |
| OD-047 | Paid randomized items | Exclude from V1 | Consider later only with full policy/odds/eligibility controls | Approved |
| OD-048 | Product catalog | Keep empty until actual Creator Hub IDs and approved grants exist | Populate placeholders; not valid for production | Approved |
| OD-049 | Product price/currency/region | Use real platform data and owner approval | Hardcode research prices; risks stale or misleading offers | Approved |
| OD-050 | Receipt callback model | One logical owner and one registration path per server process | Mix ProcessReceipt and BindReceiptHandler without routing governance; duplicate-grant risk | Approved |
| OD-051 | Analytics event/property budget | Low-cardinality server events; no UserId/raw secrets in custom fields | High-cardinality user-level fields; privacy and analytics quality risk | Approved |
| OD-052 | Data retention/deletion | Define per-data-class retention and support/deletion process before launch | Indefinite retention; privacy/compliance risk | Approved |
| OD-053 | Feature kill-switch authority | Owner-approved operational roles, audit trail and safe rollback | Any operator can change catalog/rewards; governance risk | Approved |
| OD-054 | Incident response | Support lookup by sanitized correlation ID/PurchaseId with audited access | No support path; unresolved receipt/reward cases become player harm | Approved |

## 7. P2 — production/release and playtest gate

| ID | Decision required | Recommended default (proposal only) | Alternative / consequence | Status |
|---|---|---|---|---|
| OD-055 | Asset production priority | Gameplay readability first: threat silhouette/telegraph, objective/map identity, then optional cosmetics | Cosmetic-first pipeline delays counterplay/accessibility | Approved |
| OD-056 | Audio rights and accessibility | Original/licensed assets; every critical cue has caption/visual equivalent | Headphone/stereo-only cues; accessibility and fairness risk | Approved |
| OD-057 | Model/animation budgets | Approve after map geometry, rig and device tiers are known | Invent polygon/texture/timing budgets now; likely rework | Approved |
| OD-058 | V1 operational readiness | All G1–G8 release gates complete with evidence | Launch with known missing systems; not a V1 | Approved |
| OD-059 | Human playtest entry | Keep closed until V1 functional, operational, monetized, verified under separate authorization, and owner opens gate | Early human testing; contradicts current directive | Approved |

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
- [x] Numeric and implementation parameters that remain unspecified are explicitly marked TBD.
- [x] Owner approval recorded for OD-001 through OD-064.
- [x] OD-060 two-player minimum and scale-up direction approved; exact population envelope remains a documented parameter to resolve.
- [x] OD-061 Ruined Season Art Direction Bible adapted and established as governing authority.
- [x] OD-062 reusable material standards separated from Ruined Season-specific palette/mapping.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.
- [ ] Human playtest gate explicitly opened.

A decision approval does not automatically authorize source implementation, testing, Studio execution, publishing, deployment or human playtesting.

## 10. OD-060 — approved minimum composition and population scaling

| ID | Approved decision | Exact approved scope | Remaining parameters | Status |
|---|---|---|---|---|
| OD-060 | Minimum match start and scale-up | Every V1 map must support a match starting with exactly two players: one Survivor and one human-controlled Threat Controller representing that map's monster or disaster. Matches must scale up to support more players. | Maximum population, Survivor-to-controller ratio, whether additional human Threat Controllers are supported, and exact scaling/balance rules remain unspecified and must be reconciled before being treated as requirements. No AI takeover or multi-threat requirement is implied. | Approved |

**Owner approval:** Project Owner, 27 December 2026.  
**Supersession:** This replaces the earlier recommendation to defer larger match sizes. It does not approve the historical 5–9 or 8–12 roster proposals as limits or targets.  
**Implementation boundary:** Documentation approval only; no matchmaking, runtime, map, objective or balance implementation is authorized by this decision alone.

## 11. OD-061 / OD-062 — approved art-direction and material-library migration

### OD-061 — Ruined Season Art Direction Bible

| ID | Approved decision | Exact approved scope | Remaining parameters | Status |
|---|---|---|---|---|
| OD-061 | Adapt the historical AFTERLIFE Art Direction Bible into the governing Ruined Season Art Direction Bible | Preserve useful foundational principles and provenance; revise project identity, map/Threat coverage, visual pillars, accessibility, readability, originality and production constraints for Ruined Season. The adapted Ruined Season Bible is the current governing art-direction authority. | Per-asset concepts, exact palette values, references, numeric budgets, rights reviews and production approvals remain governed by their own gates. | Approved |

**Owner approval:** Project Owner, 27 December 2026.  
**Canonical document:** [[Art/Ruined Season Art Direction Bible]].  
**Historical source:** [[Games/Project 001 - AFTERLIFE/Legacy/Art Direction Bible v1.0]] remains preserved as provenance, not a competing current authority.

### OD-062 — reusable and game-specific material standards

| ID | Approved decision | Exact approved scope | Remaining parameters | Status |
|---|---|---|---|---|
| OD-062 | Separate portfolio-wide reusable material standards from Ruined Season-specific palettes and mappings | Retain the existing mixed-scope source for provenance/compatibility; establish a shared reusable standards document and a Ruined Season-specific material palette/damage-state mapping. | Other games adopt or adapt the shared standard independently. Exact numeric material values and per-asset assignments remain TBD. | Approved |

**Owner approval:** Project Owner, 27 December 2026.  
**Canonical documents:** [[Shared Systems/Material Surface and Damage-State Standards]] and [[Art/Ruined Season Material Palette and Damage-State Mapping]].  
**Historical mixed-scope path:** [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]] is retained as a migration/compatibility index.

### Migration boundary

These decisions approve documentation authority and classification. They do not create/import art assets, textures, meshes, scripts, Roblox instances or runtime behavior. Existing individual asset briefs remain proposals unless separately approved.

## 12. Owner-approved V1 map scope and minimum match floor — 2026-12-27

| ID | Approved decision | Exact approved scope | Rationale / boundary | Status |
|---|---|---|---|---|
| OD-063 | V1 map and threat content scope | Five dedicated map/threat combinations: three monster-survival maps (Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker) and two disaster-survival maps (Forgotten Valley/Tempest, Cinderline Ridge/Wildfire). The two pillars must remain mechanically distinct. | Explicit owner confirmation of the five-map proposal. This approves the scope/working roster for V1 design, not final lore, asset rights, coordinates, tuning or implementation. | Approved |
| OD-064 | Minimum match-start composition | Every one of the five V1 map/threat combinations must be capable of starting a match with exactly one Survivor and one human-controlled Threat Controller (1v1). Required objectives and counterplay must work for one Survivor. | Explicit owner requirement. This is a hard minimum support requirement, not a maximum population or complete team-size decision. | Approved |

### OD-063 / OD-064 impact and implementation boundary

- Represent all five map IDs in Project 001 design navigation and map authoring.
- Required objective nodes must be completable by one Survivor; no simultaneous multi-player objective gate is allowed.
- Retain stable Forgotten Valley and Hollow Forest objective IDs unless a versioned migration is approved.
- The three added maps require their own map templates, controller archetypes, objective graphs, resource/shelter definitions and accessibility cue inventories.
- Disaster-controller command/anchor architecture remains distinct from an embodied monster spawn.
- OD-060 governs scale-up direction; its maximum population, ratios and additional-controller rules remain TBD.
- Scope approval does not authorize source-code changes, tests, Roblox Studio execution, human playtesting, monetization, publishing or deployment.

## 13. Consolidated owner approval record — 27 December 2026

The Project Owner explicitly approved OD-001 through OD-059 during the sequential owner-decision review on 27 December 2026. The recommended defaults were approved, with later owner clarifications incorporated into the applicable decisions:
- OD-024 was revised by OD-042 to include the V1 downed/revive system, with full lifecycle design still required.
- OD-044 was narrowed to purpose-driven accessibility features; do not add features without a demonstrated need.
- OD-048 requires a worthwhile populated V1 product catalog using real Creator Hub product IDs and approved grant definitions.
- OD-049 permits hardcoded prices, provided they remain manually reviewable and maintainable.
- OD-051 covers full-release analytics, including monetization and operational signals, with privacy/data minimization.
- OD-060 through OD-062 are approved as detailed in Sections 10–11.
- OD-063 and OD-064 remain approved as detailed above.

**Current decision count:** 0 Pending / 68 Approved / 0 Rejected.

Remaining TBD values are parameters or implementation/design work, not pending approval of the stated directions. No source/runtime implementation, testing, deployment or human playtesting is authorized by these documentation approvals.


## 13. Separate source implementation authorization — 27 December 2026

**Owner authorization:** The Project Owner explicitly authorized continuing from the approved baseline into implementation of already-approved requirements. This authorization is separate from OD-001–OD-064 policy approval and applies only to changes that implement those approved decisions without inventing unresolved values.

**Authorized scope:** canonical vault source edits; corresponding API-contract, traceability, implementation-status and source-manifest updates; static inspection and evidence reconciliation. Source changes must preserve historical storage identifiers/schemas unless an approved migration expressly changes them, and must record partial/incomplete status honestly.

**Not implied by this authorization:** approval of any remaining TBD population/balance/retention/retry/timeout/fallback values; Roblox Studio or live-place execution; publishing/deployment; human playtesting; monetization launch; or release approval. OD-059 remains closed until all release gates are satisfied and the owner explicitly opens playtesting.

**Current execution evidence:**
- [x] OD-060/OD-064/OD-065/OD-066 lobby and match population rules implemented in canonical MultiplayerConfig, LobbyPolicy, MatchService and RoleService source.
- [x] MatchRecordRepository Phase A adapter added and injected into both place bootstraps; legacy store/key/schema preserved.
- [x] Related API contracts, source indexes, import delta, P0 status and traceability records updated.
- [ ] Full P0 source/contract conformance completed.
- [ ] Luau parsing/type validation and automated checks completed.
- [ ] Roblox Studio/live platform validation completed.
- [ ] Human playtest gate opened.

This authorization does not convert an implementation commit into verified runtime behavior.


## 14. OD-065 — separate waiting-room lobby population from match admission — 27 December 2026

| ID | Decision | Owner-approved requirement | Status |
|---|---|---|---|
| OD-065 | Lobby occupancy, social waiting-room purpose and match-start floor | A lobby is a social waiting-room hub where players group with friends and meet random players before starting public matches together. A lobby may contain a minimum of 1 player and a maximum of 24 players. Match start is a separate gate and requires at least 2 total players: one Monster or Disaster threat controller and at least one Survivor. A single-player lobby is valid but cannot start a match. | Approved |

### Binding interpretation

- **Lobby minimum:** 1 player. This is an occupancy/creation rule, not a match-start rule.
- **Lobby maximum:** 24 players.
- **Match minimum:** 2 total players.
- **Minimum role composition:** one human-controlled Monster or Disaster controller plus at least one human Survivor.
- **One-player lobby:** valid as a social waiting room; match start is rejected until another eligible player is present.
- **Match maximum:** 24 for the current lobby-originated roster, inherited from the approved 24-player lobby ceiling. No direct-match admission beyond the originating lobby roster is authorized by this decision.
- **Scale-up:** match populations above 2 may be supported within the 24-player ceiling. Exact role ratios and any additional human threat-controller policy remain separate design constraints; do not invent role-balance rules.

### Supersession and implementation

OD-065 supersedes all prior statements that treated the two-player match minimum as the lobby minimum, or treated the provisional 12-player technical ceiling as the lobby maximum. It does not remove OD-060/OD-064's 1 Survivor + 1 human-controlled Threat Controller minimum composition.

The canonical source must use distinct configuration fields for lobby occupancy and match admission. LobbyPolicy validates capacities from 1 through 24 and separately rejects match starts below 2. MatchService and RoleService validate against match-specific bounds.

**Current decision count:** 0 Pending / 65 Approved / 0 Rejected.


## 15. OD-066 — match maximum and fixed role composition — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-066 | Match roster ceiling and role composition | A match has a minimum of 2 and a maximum of 12 total players. The maximum composition is exactly 1 human-controlled Monster or Disaster threat controller plus 11 Survivors. Every match has exactly one threat controller; all other players are Survivors. A lobby remains independently capped at 24 players. | Approved |

### Binding interpretation

- Lobby occupancy remains minimum 1, maximum 24.
- Match admission remains minimum 2, maximum 12.
- At 2 players: 1 threat controller + 1 Survivor.
- At 12 players: 1 threat controller + 11 Survivors.
- For every valid match size from 2 through 12: exactly one threat controller; remaining players are Survivors.
- The threat is the map's Monster or Disaster controller, not both.
- A lobby may contain up to 24 players, but no single match may include more than 12. A 13–24-player lobby must not be transferred as one match roster; any grouping/splitting flow requires separate product/UX and implementation validation and must not be invented here.

### Supersession

OD-066 supersedes OD-065's inferred 24-player match maximum and any statement that match maximum is inherited directly from lobby capacity. OD-065 remains authoritative for the 1–24 social lobby envelope and the 2-player match-start floor.

**Current decision count:** 0 Pending / 66 Approved / 0 Rejected.


---

## 16. OD-067 — atomic friend parties and public-match fill/backfill — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-067 | Party-aware public matchmaking | Players may queue with friends as an atomic party of 2 or 3. Parties are never silently split. A party may fill a Public match only when the entire party fits within its remaining Survivor capacity. A three-player party may join a 9/12 match and fill it to 12/12; it may not join a match with only two slots. Public matches below 12 may accept complete parties while the server marks them joinable/backfill-open. Match population remains 2–12 with exactly one Threat Controller and all other players Survivors. | Approved |

### Binding interpretation

- Party sizes 2 and 3 are supported V1 premade groups.
- Party membership and placement are server-authoritative and revisioned.
- Parties are placed together as Survivor groups; a party is not split across Threat and Survivor roles.
- A Threat Controller is selected from a solo-eligible queue or is already assigned to the target match.
- A forming match without a Threat Controller reserves one of its 12 slots for that controller.
- A public match at 9/12 can accept a 3-player party and become 12/12. A public match at 10/12 cannot accept that party; it remains intact in queue.
- Active-match backfill is permitted only when the authoritative match phase explicitly enables BackfillOpen. Active backfill is Survivor-only and requires exactly one existing Threat Controller.
- A match that is full, private, finalizing, closed, locked or not explicitly backfill-open is not a candidate.
- Queue candidate priority, numeric timeouts, MMR, region routing and phase cutoffs are not approved by OD-067 and must not be invented.
- The global queue/placement authority must be durable and cross-server. LobbyService's process-local lobby state is not a global matchmaking queue.

### Supersession and compatibility

OD-067 resolves the earlier OD-066 open statement that no automatic party grouping behavior was implied: party-aware placement is now approved within the exact 2/3-player and 12-player constraints. It does not authorize automatic splitting of 13–24 player Waiting Room lobbies, party sizes above 3, or more than one Threat Controller.

## 17. OD-068 — opt-in post-match continuation and regrouping — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-068 | Per-player continuation, rematch, regrouping and lobby return | After a match is finalized, each player may opt into a rematch with the same group, continue while filling with new players, join an explicitly combined queue with opted-in players from other completed matches, return to the public lobby, or leave. Players from completed matches may be recombined into a new valid 2–12 player match; e.g. five and three opted-in participants may form an eight-player Survivor cohort plus one separately selected solo Threat Controller. Existing premade parties remain intact unless their members explicitly agree to leave that party unit. Every new match receives fresh role assignment and a new MatchId. | Approved |

### Binding interpretation

- The original match result, reward plan and per-player return obligations are finalized/durable before continuation is acted upon.
- Every participant's choice is recorded independently; no player is silently enrolled.
- One player's opt-out, disconnect, return failure or teleport failure does not block other players.
- Existing premade parties remain atomic. A party continues as one unit only when all members opt in. A partial opt-in can proceed only after the opted-in member(s) explicitly consent to leave the party unit; otherwise the party does not continue as a partial group.
- A continuation cohort is distinct from a premade Party and may contain multiple intact parties plus solo players.
- A five-player opted-in cohort and a three-player opted-in cohort may form eight Survivor participants. A separate solo Threat Controller must be assigned for the new match.
- Old Threat roles do not carry forward. Every new match gets a fresh map/threat selection, role assignment, roster revision and MatchId.
- If a valid composition cannot be formed, keep the opted-in group queued or honor its return-to-lobby/leave choice.
- A new match is not a continuation of the old result aggregate. The original MatchResultsRepository record and its reward/return obligations remain immutable and independently recoverable.

### Supersession and compatibility

OD-068 authorizes explicit opt-in regrouping across completed matches while preserving OD-013–OD-017's rule that parties are not silently merged or dissolved. It does not authorize automatic continuation, silent party dissolution, result reuse, or role inheritance.

**Current decision count:** 0 Pending / 68 Approved / 0 Rejected.


---

## 18. OD-069 — unified social-lobby queue, solo public queue and population-first matchmaking — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-069 | One public matchmaking flow from social lobby and post-match requeue | Players may join friends in a public Waiting Room, invite friends, meet random players and explicitly form 2- or 3-player parties. From the lobby, a player may queue solo as Survivor or Threat Controller, or queue with a complete party as Survivors. Solo Survivors and complete parties may be filled with random solo Survivors. The same global queue is used by post-match Play Again/Requeue without requiring a return to the public lobby. Matchmaking must prefer safe active public-match backfill, then compatible forming public matches, then assemble a new match only when exactly one solo Threat Controller and at least one Survivor unit are available. No empty/invalid match is created. | Approved |

### Binding interpretation

- The Waiting Room is a social lobby, not a mandatory queue staging server. Lobby membership and queue tickets are separate state.
- Lobby occupancy remains 1–24; match occupancy remains 2–12 with exactly one Threat Controller and 1–11 Survivors.
- Players explicitly queue as solo individuals or as a complete party. Lobby occupants are not silently enqueued.
- A solo may queue as Survivor or Threat Controller. Premade parties of 2 or 3 are Survivor-only and remain atomic.
- Solo Survivor tickets and complete parties can be combined to fill a public match with random players. Random fill never creates party membership or splits a party.
- A 13–24-player lobby is not automatically transferred or split into multiple matches; each solo/party unit queues independently.
- The single global matchmaking pipeline serves lobby queue and post-match requeue. Results → Requeue does not require a lobby transition.
- Candidate priority is: (1) existing active Public match with explicit safe BackfillOpen=true and one existing Threat, Survivor-only; (2) compatible Forming/Open/Preparing Public match, reserving one slot for a missing Threat; (3) new match assembly only with one solo Threat and at least one Survivor ticket/group.
- Within each candidate tier, preserve the authoritative candidate-provider order. No MMR, skill, region, map weighting, paid priority, queue timeout, phase cutoff or retry number is approved by this decision.
- A new match is never created for a lone Survivor ticket or lone Threat ticket. Unmatched tickets remain queued or may cancel.
- The match may start at the approved 1 Threat + 1 Survivor floor; it must not wait for a full roster. Any staging countdown remains separately configured.
- OD-067 atomic party rules and OD-068 individual continuation/party-consent rules remain fully in force.
- Active backfill is optional and must remain disabled until phase safety, objective accounting, private-state privacy, server-authored snapshot and atomic admission are implemented and verified. The core match must never depend on late join.

### Supersession and compatibility

OD-069 makes explicit the social lobby and solo public-queue entry already described by OD-065 and the party/continuation mechanics of OD-067/OD-068. It does not change lobby/match capacities, party size, one-Threat composition, or authorize automatic lobby splitting. It resolves the population-selection direction without approving numeric fairness, MMR, timeout, region or retry parameters.

**Current decision count:** 0 Pending / 69 Approved / 0 Rejected.
