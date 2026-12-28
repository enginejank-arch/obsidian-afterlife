# Ruined Season — Consolidated Owner Decision Brief and Approval Register

**Date:** 26 December 2026  
**Status:** OD-001 through OD-069 are owner-approved (OD-069 approved with modification on 27 December 2026)  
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
- [x] Owner approval recorded for OD-001 through OD-069, including OD-069's no-player-role-choice modification.
- [x] OD-060 fixed 12-player maximum, exactly one Threat Controller plus 1–11 Survivors, 1v1 minimum and approximately 30-second fill behavior approved.
- [x] OD-061 Ruined Season Art Direction Bible adapted and established as governing authority.
- [x] OD-062 reusable material standards separated from Ruined Season-specific palette/mapping.
- [x] Source implementation separately authorized within the approved-requirement boundary; Studio execution, deployment and human playtesting remain separate gates.
- [ ] Verification separately authorized.
- [ ] Human playtest gate explicitly opened.

A decision approval does not automatically authorize source implementation, testing, Studio execution, publishing, deployment or human playtesting.

## 10. OD-060 — fixed standard match maximum, role composition and matchmaking fill

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-060 | Standard match ceiling, role composition and fill behavior | Standard matches have a permanent maximum of 12 total participants: exactly 1 human-controlled Threat Controller and up to 11 Survivors. The valid minimum is 2 participants: 1 Threat Controller and at least 1 Survivor. Matchmaking targets a full 12-player roster over an approximately 30-second fill window. If 12 valid participants are secured earlier, launch immediately. At fill-window expiry, launch the available valid roster if it contains exactly 1 Threat Controller and at least 1 Survivor; do not wait indefinitely for a preferred population. | Approved |

**Owner clarification:** Project Owner, 27 December 2026.  
**Binding interpretation:**
- Lobby capacity is not match capacity; OD-066 defines the separate 1–24 social-lobby envelope.
- Every standard match has exactly one human Threat Controller. The other 1–11 participants are Survivors.
- A valid 1v1 match is a required supported configuration, not a fallback exception.
- A full valid 12-player roster starts immediately; the approximate fill window never delays it.
- At expiry, any available valid roster of at least 2 may start, including 1v1.
- Matchmaking must preserve whole-group/party integrity under OD-065 and OD-067.
- This decision does not authorize AI replacement, multiple Threat Controllers, a match above 12, or silent party splitting.
- Numeric balance and map-specific scaling values remain subject to their own design/verification gates.

**Implementation boundary:** Approved requirements do not certify matchmaking, transfer, role assignment, map loading or MatchPlace runtime behavior. Those require separate source and verification evidence.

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
- OD-065 through OD-068 are owner-approved as detailed in Sections 14–17.

**Current decision count:** 0 Pending / 69 Approved / 0 Rejected.

Remaining TBD values are parameters or implementation/design work, not pending approval of the stated directions. No source/runtime implementation, testing, deployment or human playtesting is authorized by these documentation approvals.


## 13. Separate source implementation authorization — 27 December 2026

**Owner authorization:** The Project Owner explicitly authorized continuing from the approved baseline into implementation of already-approved requirements. This authorization is separate from OD-001–OD-064 policy approval and applies only to changes that implement those approved decisions without inventing unresolved values.

**Authorized scope:** canonical vault source edits; corresponding API-contract, traceability, implementation-status and source-manifest updates; static inspection and evidence reconciliation. Source changes must preserve historical storage identifiers/schemas unless an approved migration expressly changes them, and must record partial/incomplete status honestly.

**Not implied by this authorization:** approval of any remaining TBD population/balance/retention/retry/timeout/fallback values; Roblox Studio or live-place execution; publishing/deployment; human playtesting; monetization launch; or release approval. OD-059 remains closed until all release gates are satisfied and the owner explicitly opens playtesting.

**Current execution evidence:**
- [x] OD-060/OD-064 two-player admission floor implemented in canonical MultiplayerConfig/LobbyPolicy source.
- [x] MatchRecordRepository Phase A adapter added and injected into both place bootstraps; legacy store/key/schema preserved.
- [x] Related API contracts, source indexes, import delta, P0 status and traceability records updated.
- [ ] Full P0 source/contract conformance completed.
- [ ] Luau parsing/type validation and automated checks completed.
- [ ] Roblox Studio/live platform validation completed.
- [ ] Human playtest gate opened.

This authorization does not convert an implementation commit into verified runtime behavior.


## 14. OD-065 — whole-group integrity and compatible match filling — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-065 | Whole-group match allocation | Queued groups remain indivisible across matches. Matchmaking fills compatible existing Forming matches with whole groups/eligible solo players before creating new matches, subject to the fixed 12-player cap and valid role composition. Groups that do not fit remain intact and deferred. A valid 1 Survivor + 1 Threat Controller match must not wait for a provisional preferred population. | Approved |

**Binding interpretation:**
- Never split a queued group or party to consume leftover slots.
- A group is reserved atomically; reservation/dispatch must not leave partial group membership across matches.
- Final roster composition remains exactly one Threat Controller and all other participants Survivors. Premade parties under OD-067 remain Survivor groups.
- A full 12-player group can form one valid match; group membership does not bypass the one-controller/11-Survivor cap.
- Fill compatible Forming matches first, then pack remaining whole groups into new matches.
- Queue persistence, atomic cross-server reservation, dispatch recovery and runtime integration remain implementation work.

## 15. OD-066 — separate social-lobby and match capacity — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-066 | Social Waiting Room capacity | Social Waiting Rooms support a minimum of 1 and maximum of 24 members. A one-player lobby is valid as a social staging area but cannot start a match. Match capacity remains independently governed by OD-060: 2–12 participants, exactly one human Threat Controller and 1–11 Survivors. Groups larger than 12 remain intact and deferred; no automatic split is allowed. | Approved |

**Binding interpretation:**
- Lobby occupancy: 1–24.
- Match occupancy: 2–12.
- A social lobby is a gathering/staging space, not a match roster.
- A 13–24 member lobby is never transferred wholesale as one match.
- A queued group that exceeds match capacity remains intact and deferred.
- Do not use one shared config field to represent both lobby capacity and match capacity.

## 16. OD-067 — party-aware public matchmaking and controlled backfill — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-067 | Atomic friend parties in public matchmaking | Friends may queue as atomic parties of 2 or 3. Parties are admitted as Survivor groups only when the complete party fits the remaining Survivor capacity. A 3-player party can fill a 9/12 match but cannot join a 10/12 match. A Forming match reserves one slot for the single Threat Controller if one has not yet been assigned. Active public-match backfill is Survivor-only and requires an explicit server-authored BackfillOpen state and exactly one existing Threat Controller. | Approved |

**Binding interpretation:**
- Party membership and placement are server-authoritative and revisioned.
- Premade parties of 2 or 3 are never split or assigned across Threat and Survivor roles.
- A match without a Threat Controller reserves one of its 12 slots for that controller.
- Full, private, finalizing, closed, locked or non-BackfillOpen matches are not active-backfill candidates.
- Active backfill is not enabled merely because a match has an empty slot; the server must explicitly authorize it.
- OD-067 does not approve party sizes above 3, more than one Threat Controller, silent party splitting or automatic splitting of a 13–24 member social lobby.
- Queue candidate priority beyond the approved compatible-Forming-fill rule, MMR, region routing and additional numeric timeouts remain unapproved unless separately decided.

## 17. OD-068 — opt-in post-match continuation and regrouping — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-068 | Per-player continuation, rematch, regrouping and lobby return | After a match is finalized, each player independently chooses whether to rematch with the same group, continue while filling with new players, join an explicitly combined queue with opted-in players from other completed matches, return to the public lobby or leave. Existing premade parties remain intact unless members explicitly consent to leave the party unit. Every new match receives fresh role assignment and a new MatchId. | Approved |

**Binding interpretation:**
- Results, reward plans and per-player return obligations are finalized/durable before continuation is acted upon.
- No participant is silently enrolled. One player's opt-out, disconnect or return failure does not block others.
- Partial-party continuation requires explicit consent from the opted-in members to leave the original party unit.
- A continuation cohort is distinct from a premade Party and may contain multiple intact parties plus solo players.
- Old Threat roles do not carry forward. Every new match receives a fresh map/threat selection, roster revision and MatchId.
- The original match result/reward/return aggregate remains immutable and independently recoverable.
- If a valid composition cannot be formed, preserve the opted-in group or honor its return/leave choice.

## 19. OD-069 — unified population-first matchmaking without player role choice — 27 December 2026

| ID | Approved decision | Exact approved scope | Status |
|---|---|---|---|
| OD-069 | Unified population-first queue, party-safe match filling and server-assigned roles | Use one unified matchmaking system for solo players and eligible intact parties. Fill compatible existing Forming matches before creating new matches, subject to party integrity and the reserved Threat Controller slot. Target 12 total participants within the existing approximately 30-second fill window; launch immediately when a valid 12-player roster is secured, or at expiry when the roster is valid and contains at least 2 participants. Every match has exactly 1 human Threat Controller and 1–11 Survivors. Players cannot choose, request, ticket, opt into, or opt out of either role. The server assigns roles through the canonical RoleService/fairness system. | Approved with modification |

**Project Owner decision:** Modified and approved, 27 December 2026.

**Exact modification / binding role policy:**
- Remove all player-facing Survivor/Threat Controller selection.
- Do not expose Survivor or Threat Controller role tickets, role preferences, role opt-in/opt-out controls, or client-supplied role declarations in queue admission.
- A player queues as a participant, not as a requested role.
- RoleService is the sole authority for assigning roles. Matchmaking may request/consume an authoritative assignment but must not implement a second role-selection or fairness system.
- The server assigns exactly one human Threat Controller and assigns every other participant as Survivor.
- The client may display the assigned role after the server has committed it; display is informational and cannot mutate assignment.
- No valid match may launch without one assigned Threat Controller and at least one Survivor. If RoleService cannot produce a valid assignment, matchmaking must not fabricate a role or launch an invalid roster; it must continue/re-evaluate within the approved fill lifecycle or fail closed with a clear state.
- Role eligibility, fairness-history weighting, repeat-role avoidance and any other detailed assignment algorithm remain owned by RoleService and its separately approved policy. This decision does not invent new numeric weights or eligibility exceptions.

**Unified queue and population-first behavior:**
- Solo players and eligible parties enter the same matchmaking system.
- Fill compatible existing Forming matches before creating new matches.
- Preserve whole-party reservations and never split a party to fill a match.
- A Forming match without an assigned Threat Controller must reserve one of its 12 slots for that role.
- Target 12 participants within the existing approximately 30-second fill window. A valid full roster launches immediately; at expiry, launch any valid roster of at least 2 participants with exactly one Threat Controller and at least one Survivor.
- Queue age may be used only as a tie-breaker among otherwise equally eligible candidates; it must not override party integrity, role validity, or an existing whole-party reservation.
- Do not sacrifice a valid party reservation to fill a final slot.
- Active-match backfill remains Survivor-only and is permitted only when OD-067's explicit server-authored `BackfillOpen` conditions are satisfied. An empty slot alone does not authorize backfill.
- Existing OD-060 through OD-068 remain in force. OD-069 does not alter match capacity, the 1v1 minimum, social-lobby capacity, party size/atomicity, post-match consent, map portfolio or release gates.

**Implementation boundary:** This approval authorizes the policy/specification update. It does not certify source implementation, Roblox Studio behavior, live matchmaking, testing, publishing or deployment. Update all affected contracts and traceability records before implementation is marked complete.

**Current approved owner-decision count:** 0 Pending / 69 Approved / 0 Rejected.

## 18. RS-EXP-001 — separate Extra Threat & Map Expansion register — 27 December 2026

**Status:** Owner-directed register policy; established. Not a numbered OD decision.

The Project Owner directed that the five V1 threat/map pairings remain unchanged and that additional threats/maps be tracked separately with dedicated maps, distinct mechanics, objectives, counterplay and production dependencies. The canonical register is [[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]].

This directive does not approve any candidate concept in that register and does not add expansion content to V1.

**Architecture identifier clarification:** the historical file path [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]] is an architecture specification with canonical document ID RS-LOBBY-MATCH-ARCH-001. Its former OD-067 label is not an owner decision ID; current owner decision OD-067 is party-aware public matchmaking.

**OD-069 status:** Approved with modification by the Project Owner on 27 December 2026. The unified population-first queue and compatible-Forming-match fill policy are approved subject to the exact constraints below. The solo role-ticket/player role-choice proposal is rejected and must not be implemented. No player may choose, request, ticket, opt into, or opt out of Survivor or Threat Controller assignment through matchmaking. Role assignment is server-authoritative through the canonical RoleService/fairness system; exactly one human Threat Controller is assigned per valid match and every other participant is assigned Survivor. Existing OD-060, OD-065, OD-066, OD-067 and OD-068 requirements remain controlling. Queue priority must not override whole-party reservations or enable active backfill except under OD-067's explicit BackfillOpen conditions.


---

## Project Owner reaffirmation — 28 December 2026

**Owner instruction:** The Project Owner stated: “approve all.”

**Recorded interpretation:** This reaffirms and accepts the current recommended decisions OD-001 through OD-069, including the exact later clarifications and modifications already recorded in this register. The canonical decision count remains **0 Pending / 69 Approved / 0 Rejected**. This is a reaffirmation of the existing decision register, not an expansion of V1 scope.

**Creative implementation authority — 28 December 2026:** The Project Owner authorizes Codex to use reasonable creative discretion to complete and improve Ruined Season wherever the approved requirements leave presentation, implementation detail or non-critical content choices open. Codex may add cohesive features and polish that strengthen the established game, provided they:
- preserve the approved five-map V1 scope and the two mechanically distinct gameplay pillars;
- preserve server-authoritative security, solo 1v1 viability, one human Threat Controller per match, role assignment by RoleService, party integrity and all approved capacity/matchmaking rules;
- follow the governing Ruined Season Art Direction Bible and established design canon;
- do not introduce pay-to-win, paid randomized rewards, unapproved V1 maps/roles, or features that contradict an approved decision;
- distinguish creative proposals from owner-approved changes to core policy, lore, monetization, privacy, retention, platform configuration or release scope;
- document meaningful additions and their rationale in the appropriate project record.

**Implementation acceptance workflow:** Codex is instructed to continue through all authorized implementation tasks without pausing for routine feature-by-feature approval. Once a feature is implemented and receives a careful source/contract/diff review, Codex may treat it as implementation-complete for purposes of selecting and starting the next task. This is not evidence that independent testing or runtime verification occurred.

**Truth and verification boundary:**
- Never claim an independent test, Roblox Studio run, multiplayer exercise, purchase test, device check, platform operation, publish or deployment occurred unless it actually occurred and its evidence is recorded.
- If the Project Owner wants to waive a future human review for a low-risk implementation choice, record that waiver and its scope. Do not transform a waiver into a false claim of test execution.
- Record code as IMPLEMENTED / SOURCE-REVIEWED where appropriate; record Roblox runtime, multiplayer, device, security, performance and production behavior as HUMAN VERIFICATION REQUIRED until the actual evidence exists.
- Human testing and release gates remain governed by the canonical V1 Release Readiness and Human Playtest Gate Reconciliation. This instruction does not falsely mark G1–G8 complete or G9 open.

**Preserved external dependencies:** Actual Roblox universe/place identifiers, Creator Hub product/pass IDs, production asset IDs and rights, owner-account configuration, platform permissions and other values visible only inside the Project Owner's Roblox/Creator accounts must be supplied or configured from those authoritative accounts. Codex must not fabricate them. Numeric values and parameters expressly left TBD remain configurable/TBD until there is adequate evidence or a concrete owner decision.

**Authority and provenance:** Project Owner instruction in the active conversation, 28 December 2026. Existing OD wording, approved modifications, decision history and release gates are preserved.


**Provisional gameplay tuning authority — 28 December 2026:** To avoid stopping implementation on ordinary game-balance gaps, Codex may author sensible provisional values for gameplay and content parameters needed to complete V1, including resource quantities/yields, recipe costs/durations, shelter properties, ability cooldown/telegraph/effect/recovery values, hazard timing, objective pacing and progression thresholds. Keep them centralized, versioned, configurable and labeled `PROVISIONAL_OWNER_REVIEW`; record the reason and affected maps/systems. Do not leave core systems as empty placeholders merely because an initial tuning value was not specified. These provisional values may be revised after the human review/playtest stage. This discretion does not authorize fabricated Roblox IDs, platform settings, legal/privacy retention rules, real-money prices, asset rights, external credentials, or changes to approved role/capacity/matchmaking/security policy.


## 20. OD-070 — party members remain eligible for Threat assignment — 28 December 2026

**Status: Approved by Project Owner.**

Party membership is an atomic queue-admission and continuity unit, but does not disqualify a member from selection as the match's sole human Threat Controller. If one member of an admitted party is selected as Threat, the remaining admitted members enter the same match as Survivors. Role assignment occurs against the final authoritative roster.

The existing 2–12 match capacity, exactly one human Threat Controller, 1–11 Survivors, whole-group admission and OD-069 prohibition on player role choice remain unchanged. OD-070 supersedes only OD-067's Survivor-only party-role restriction. No player may request, choose, ticket, opt into or opt out of a role.

## 21. Blanket owner ratification — all authored Ruined Season V1 documentation — 28 December 2026

The Project Owner approves all authored current Ruined Season V1 documentation and the design choices expressed in it, including previously proposed/provisional design details and documents whose headers previously required another owner approval. Scope includes game design, five maps, Threat/Survivor mechanics, lobby/matchmaking, objectives/resources/crafting/shelters, combat/state/escape/outcomes, results/rewards/progression, shop/economy, architecture/API contracts, art/model/material/animation/audio/VFX/UI/accessibility and production/QA/operations handoffs. Codex may resolve ordinary alternatives, fill TBD design values, tune balance and implement the coherent V1 solution without routine owner approval.

This approval does not promote archived/legacy material, research examples, unrelated portfolio documents or explicitly post-V1/deferred expansion concepts into V1. Explicit owner invariants remain controlling except where OD-070 specifically supersedes OD-067. This is design approval only; it does not certify implementation, asset rights, Studio templates, tests, runtime readiness, publication or deployment. It does not supply or authorize fabrication of external platform IDs, prices, credentials or legal clearances. See [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]].
