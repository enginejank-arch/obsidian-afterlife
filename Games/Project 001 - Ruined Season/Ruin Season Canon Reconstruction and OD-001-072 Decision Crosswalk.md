# Ruin Season — Canon Reconstruction and Decision Crosswalk (OD-001–OD-072)

**Project:** 001 — Ruin Season  
**Audit date:** 2026-12-28  
**Prepared by:** Agent 02 — Project Canon & Decision Historian  
**Status:** Reconstruction baseline; owner-approved decisions are distinguished from source implementation and verification.  
**Vault snapshot:** `main` @ `50cf87ba245bcf7be000a4894aeb49953682833c`  
**Game source snapshot:** `enginejank-arch/Afterlife` `main` @ `0016b9f2b93fc057196e621238bb911416a5853a`

## Executive determination

The Obsidian vault is the canonical knowledge and source authority. GitHub repositories and pull requests are evidence and synchronization surfaces; open branches do not replace main or prove integration. The current canonical decision register on vault main contains OD-001–OD-069. Subsequent owner approvals are recorded in open draft PRs #107 (OD-070) and #132 (OD-071), and the Project Owner's explicit 2026-12-28 instruction in the current execution conversation establishes OD-072. The current reconstructed owner-decision set is therefore OD-001–OD-072, with OD-070/071 awaiting controlled synchronization into the canonical main register.

**Current title:** Ruin Season. OD-072 is the latest explicit owner instruction and supersedes the earlier title decision DI-DEC-0002 and conflicting current-facing "Ruined Season" labels. The old folder paths, backlinks, historical document titles, repository name "Afterlife", and persistent compatibility identifiers are not to be bulk-renamed. Their migration requires a separate link, asset, source, and data compatibility audit.

**Release status:** NOT READY / NO-GO. Approved design scope, open draft implementation branches, structural checks, and authored tests do not establish a playable, verified, monetized, or releasable V1.

## 1. Authority and evidence model

Apply this order: latest explicit owner instruction; explicit owner-approved decision; current authoritative Project Canon; approved feature specification; verified implementation evidence; earlier documentation; research; agent proposal.

For every subject, preserve three independent axes:

- **Design authority:** what the owner approved or the canon establishes.
- **Implementation status:** what is present in the canonical source branch or a clearly identified PR branch.
- **Verification status:** what tests or runtime evidence actually executed and passed.

An implementation can be present without being approved. An approved requirement can remain unimplemented. An authored or registered test is not an executed test. A draft PR is not merged implementation evidence.

Decision statuses used in this audit: APPROVED, CANONICAL, PROPOSED, EXPERIMENTAL, REJECTED, SUPERSEDED, IMPLEMENTED, UNVERIFIED and BLOCKED. Multiple attributes may apply.

## 2. Reconstructed original vision and evolution

### Original AFTERLIFE concept

The preserved early overview describes a Roblox asymmetric multiplayer survival-horror game. Survivors gather resources, repair infrastructure, build protection/shelter, withstand environmental danger and complete evacuation objectives while facing a player-controlled threat. The initial two experiences were:

- **The Forgotten Valley:** abandoned mountain town, storm/flood disaster, survivor resource gathering, infrastructure repair, defense/shelter and evacuation.
- **The Hollow Forest:** dangerous forest and player-controlled monster; survival, resources and protection, with objectives and victory conditions still requiring definition.

The original required systems included resource collection, shelter/housing, day/night protection, inventory, environmental events, player-controlled threats and multiplayer win/loss conditions. This is historical vision evidence, not a complete current specification.

### Evolution

The project expanded from two initial map concepts into five dedicated V1 map/threat combinations and two mechanically distinct survival pillars. Historical 5–9 and 8–12 participant proposals were preserved, not silently promoted. OD-060 later fixed the match population and role composition. OD-063/064 fixed the five-map scope and 1v1 support floor. OD-065–069 established group-safe matchmaking and role assignment. OD-070 changed one party-role eligibility rule without changing party atomicity. OD-071 approved the match client/remote protocol baseline. OD-072 corrects the current game title.

## 3. Current canon — product and gameplay

### V1 map/threat portfolio

| Map | Threat | Pillar | Scope |
|---|---|---|---|
| Hollow Forest | Warden | Monster survival | APPROVED V1 scope |
| Rookery Fairgrounds | Bellman | Monster survival | APPROVED V1 scope |
| Ashglass Foundry | Breaker | Monster survival | APPROVED V1 scope |
| Forgotten Valley | Tempest | Disaster survival | APPROVED V1 scope |
| Cinderline Ridge | Wildfire | Disaster survival | APPROVED V1 scope |

Monster survival uses an intelligent embodied hunter. Disaster survival uses a player-directed environmental threat. The two pillars must remain mechanically distinct. Each map must support one Survivor against one human-controlled Threat Controller, including required objective completion and counterplay.

The map/threat names and five-map scope are approved. Final lore, geometry, asset rights, coordinates, detailed ability behavior, numerical tuning, map version pins and runtime readiness remain separate work and verification gates. All five are not to be described as production-ready solely because specifications, manifests, greyboxes or source catalog entries exist.

### Matchmaking and roles

- Social Waiting Room: 1–24 members.
- Standard match: 2–12 participants.
- Exactly one human-controlled Threat Controller; 1–11 Survivors.
- Target a full 12-player roster over approximately 30 seconds.
- Start immediately when a valid full 12-player roster is secured.
- At fill-window expiry, start any valid available roster of at least two, including 1v1.
- Queue groups remain indivisible. Fill compatible existing Forming matches before creating new matches; groups that do not fit remain intact and deferred.
- Friends may queue as intact parties of two or three. No automatic party splitting.
- One unified population-first queue; no player role selection, request, ticket, opt-in or opt-out. Server RoleService assigns roles.
- **OD-070 supersession:** any member of an admitted party may be selected as the match's sole Threat Controller during initial match formation; the other members remain Survivors in that same match. Party identity remains atomic for admission and continuity. Active-match public backfill remains Survivor-only under OD-067.
- Post-match continuation is an individual opt-in decision; new matches use fresh role assignment and a new MatchId.

The phrase "lobby minimum one" does not mean a one-player match may start. Social staging and match admission are separate contracts.

### High-level player journey

The intended journey is social lobby/waiting room → party and map selection → unified matchmaking → durable transfer and reserved-server admission → map-specific match and role reveal → explore/gather/repair/craft/shelter/objectives/threat counterplay → individual extraction and match outcome → durable result/reward/return → optional continuation or lobby return.

This is a high-level journey assembled from approved architecture and launch-gate records. It does not freeze exact match duration, phase timers, objective graphs, extraction fiction, balance, or every UX state. Those details must be read from their subject specifications and must not be invented by this index.

### Progression, economy and monetization

- The approved monetization direction is cosmetics and expression, not gameplay advantage.
- Paid randomized items are excluded from V1.
- The complete V1 launch catalog is a launch gate; the existing 18 catalog rows are planning slots, not approved final SKUs.
- Real Creator Hub identifiers, exact grant definitions, asset provenance, compatibility, purchase paths, ownership/equip behavior and recovery must be verified. Do not fabricate IDs or grant payloads.
- Owner clarification permits manually reviewable hardcoded prices; record and review them rather than silently treating research prices as approved.
- Keep live commerce fail-closed until real product configuration and approvals are present.
- Match-local shelters and persistent personal homes are different systems. Do not expand ShelterService into persistent housing without its own scope/architecture.
- Resource quantities, recipes, stack/weight limits, yields, costs, durations, shelter health/protection and other balance values remain TBD where their owner-approved decision explicitly defers numbers.

### Client, accessibility and communication

OD-043 supports keyboard/mouse, gamepad and touch through a semantic action map. OD-044 requires purpose-driven accessibility, not indiscriminate feature additions. OD-045 requires responsive, safe-area-aware layouts and dynamic input awareness. Critical information must not depend exclusively on audio; approved direction includes captions/visual equivalents and reduced motion/shake where appropriate. OD-071 approves the match remote names/directions, versioned envelopes, RequestId/OperationId separation, deduplication/retry semantics, MatchId/MapVersion/revision binding, safe status/reconnect behavior, server-authoritative routing/privacy and lobby-remote compatibility. Per-domain payload details, encoding/retention, numeric/rate limits and reason-code registry remain service-owner work. Generic ItemUse remains disabled until an approved effect owner and contract exist.

## 4. Owner decision crosswalk

The detailed wording, alternatives and rationale for OD-001–OD-069 remain in the Consolidated Owner Decision Brief and Approval Register. This crosswalk is an index, not a replacement.

| ID | Subject | Current classification |
|---|---|---|
| OD-001 | MatchBackend facade and MatchRecordRepository sole writer | APPROVED |
| OD-002 | Phase A durable transfer migration | APPROVED |
| OD-003 | Phase B attempt-history shape | APPROVED |
| OD-004 | Full-group launch uncertainty | APPROVED |
| OD-005 | Partial initial roster arrival | APPROVED |
| OD-006 | Per-player retry policy | APPROVED |
| OD-007 | Lobby record/attempt retention | APPROVED |
| OD-008 | Profile lease protocol | APPROVED |
| OD-009 | Legacy profile-lock migration | APPROVED |
| OD-010 | Lease duration, renewal, queue and retry budgets | APPROVED; values configurable/TBD |
| OD-011 | Profile mutation ordering | APPROVED |
| OD-012 | Disconnected reward delivery | APPROVED |
| OD-013 | Unified result/reward/return aggregate | APPROVED |
| OD-014 | Reward completion versus return start | APPROVED |
| OD-015 | Return transport boundary | APPROVED |
| OD-016 | Return destination | APPROVED |
| OD-017 | Partial return and party continuity | APPROVED |
| OD-018 | Shutdown ownership | APPROVED |
| OD-019 | Shutdown deadline, queue limits and retention | APPROVED; values configurable/TBD |
| OD-020 | Survivor victory policy | APPROVED |
| OD-021 | Survivor disconnect policy | APPROVED |
| OD-022 | Threat disconnect policy | APPROVED |
| OD-023 | Rejoin support | APPROVED |
| OD-024 | Downed/revive mechanic | APPROVED direction; OD-042 later revises V1 inclusion; lifecycle design required |
| OD-025 | Threat ability cooldown charge point | APPROVED |
| OD-026 | AI threat fallback | APPROVED to defer from V1 absent explicit addition |
| OD-027 | Persistent personal housing scope | APPROVED to separate/defer from match-local shelter unless separately approved |
| OD-028 | Two-player item transfer | APPROVED to disable until atomic commit boundary exists |
| OD-029 | Generic item-use effects | APPROVED to disable until effect owner and reservation/replay contract exist |
| OD-030 | Forgotten Valley objective graph | APPROVED direction; candidate chain remains draft |
| OD-031 | Hollow Forest extraction fiction | APPROVED requirement for one clear server-authored mechanism; exact fiction remains design work |
| OD-032 | Required objective failure propagation | APPROVED |
| OD-033 | Objective RequiredPlayers semantics | APPROVED direction; distinct contributors over objective lifetime |
| OD-034 | Item/buildable/recipe identifier namespaces | APPROVED |
| OD-035 | Hollow Forest item candidates | APPROVED categories/consumers; content remains subject to catalog validation |
| OD-036 | Resource/recipe/shelter numerical balance | APPROVED to keep unspecified values TBD until authored |
| OD-037 | MapVersion/catalog migration | APPROVED |
| OD-038 | Map asset hierarchy and streaming budget | APPROVED to defer until real templates/geometry exist |
| OD-039 | Match remote protocol names/versioning | APPROVED; expanded by OD-071 |
| OD-040 | RequestId/OperationId semantics | APPROVED; expanded by OD-071 |
| OD-041 | Ping catalog and recipient policy | APPROVED |
| OD-042 | Downed/revive screen scope | APPROVED clarification; downed/revive included in V1, full lifecycle design required |
| OD-043 | Device support | APPROVED |
| OD-044 | Accessibility defaults | APPROVED with purpose-driven limitation |
| OD-045 | Client layout/orientation | APPROVED |
| OD-046 | Monetization scope | APPROVED |
| OD-047 | Paid randomized items | APPROVED to exclude from V1 |
| OD-048 | Product catalog | APPROVED; complete worthwhile real launch catalog required, no placeholders |
| OD-049 | Product price/currency/region | APPROVED; manually reviewable hardcoded prices permitted by owner clarification |
| OD-050 | Receipt callback model | APPROVED |
| OD-051 | Analytics event/property budget | APPROVED |
| OD-052 | Data retention/deletion | APPROVED direction; per-data-class policy required |
| OD-053 | Feature kill-switch authority | APPROVED |
| OD-054 | Incident response | APPROVED |
| OD-055 | Asset production priority | APPROVED |
| OD-056 | Audio rights/accessibility | APPROVED |
| OD-057 | Model/animation budgets | APPROVED to defer numeric budgets until geometry/rig/device tiers are known |
| OD-058 | V1 operational readiness | APPROVED; all G1–G8 gates require evidence |
| OD-059 | Human playtest entry | APPROVED to keep closed until conditions and separate owner authorization are met |
| OD-060 | Fixed 2–12 roster, exactly one Threat Controller, 1–11 Survivors and ~30-second fill | APPROVED |
| OD-061 | Ruined Season Art Direction Bible | APPROVED historically; current-facing title references are subject to OD-072 |
| OD-062 | Shared material standards versus project mapping | APPROVED historically; current-facing title references are subject to OD-072 |
| OD-063 | Five V1 map/threat pairings across two pillars | APPROVED |
| OD-064 | 1 Survivor + 1 human Threat Controller minimum on every V1 map | APPROVED |
| OD-065 | Whole-group match allocation | APPROVED |
| OD-066 | 1–24 social Waiting Room capacity, separate from match capacity | APPROVED |
| OD-067 | Atomic 2/3-player parties and Survivor-only active backfill | APPROVED; initial Threat eligibility restriction superseded only by OD-070 |
| OD-068 | Per-player post-match continuation/rematch/regroup/return | APPROVED |
| OD-069 | Unified population-first queue and server-assigned roles | APPROVED WITH MODIFICATION |
| OD-070 | Party-independent initial Threat eligibility | APPROVED in owner instruction evidence recorded by open vault PR #107; canonical main synchronization pending |
| OD-071 | Match Client and Remote Protocol baseline | APPROVED in owner approval evidence recorded by open vault PR #132; canonical main synchronization pending |
| OD-072 | Current game title is Ruin Season | APPROVED by the Project Owner's explicit 2026-12-28 instruction; supersedes DI-DEC-0002's Ruined Season title only |

### Approval and implementation counts

- Canonical vault main register snapshot: OD-001–OD-069 (69 entries).
- Additional owner-approved decision evidence: OD-070 and OD-071 in open draft PRs #107 and #132 respectively.
- Latest explicit owner title instruction: OD-072.
- Reconstructed decision total: 72 owner-approved entries; 0 known rejected entries. The main-branch register is not yet synchronized to this total.
- Implementation and verification counts are not implied by the decision count.

## 5. Canonical authority and source map

| Subject | Current authority |
|---|---|
| Project identity and entry point | Project 001 README, current specification index, this OD-072 amendment |
| Original vision and legacy history | AFTERLIFE Legacy overview and initial GDD; historical only |
| Owner decisions | Consolidated Owner Decision Brief and Approval Register, amended by OD-070–OD-072 |
| Decision navigation | Project 001 Decisions and Risks |
| Architecture conflict routing | Ruin Season Architecture Canonical Authority and Conflict Register |
| Game design | Root Game Design and Project Overview authorities, Project 001 design index and subject specifications |
| V1 map scope | V1 Map Portfolio and five map specifications/manifests |
| Client/remote contract | Match Client and Remote Protocol API Contract, with OD-071 |
| Source code | Canonical source snapshot in Obsidian vault Source Code folder |
| Implementation status | Implementation Traceability and Release Readiness Matrix plus dated implementation records |
| Release gate | V1 Release Readiness and Human Playtest Gate Reconciliation |
| Portfolio-wide reusable knowledge | Development Intelligence and Shared Systems; no automatic adoption by the game |

The vault subject crosswalk states that root-level Design, Architecture, API Contracts and Production folders still contain canonical working material pending bounded migrations. Project 001 indexes are navigation, not duplicate specifications. Do not move or consolidate those folders in this pass.

## 6. Implementation and swarm reconciliation

The current Afterlife game repository main snapshot is not the same as the latest multi-agent PR stack. The following open draft PRs are work-in-progress evidence, not merged or verified release state:

| Agent/workstream | Current source PR | Reported scope | Canonical concern |
|---|---|---|---|
| Agent 01 — orchestration/composition | #69 | MatchPlace gameplay runtime factory, exact admission and transfer integration | PR body reports required composition services still nil in bootstrap; readiness gate can fail before admission |
| Agent 02 — threat/match outcome | #66 | Five-map threat runtime, combat, survivor state, outcome/recovery | Its current ResultValidator still enforces OD-067's Survivor-only party rule; conflicts with OD-070 until reconciled |
| Agent 03 — map/content | #79 | Five-map manifests, content identities, map compiler and interaction resolution | Maps remain DesignOnly/RuntimeReady=false; MapVersion and numeric/content approval gates remain |
| Agent 04 — client | #71 | Survivor/Threat client experience and presentation sync | Requires complete Agent 01 composition and server publication; no Studio/device verification claimed |
| Agent 05 — QA | #78 | Pinned QA toolchain, CI, project audits, compilation and test execution | Reported first run includes compile failure and 46 non-passing Lune suites; later run queued; Studio remains external |
| Agent 06 — security | #81 | Movement trust, roster authorization, interaction replay hardening | Requires Agent 01 wiring and approved movement policy; tests registered, not Studio-executed |
| Agent 07 — persistence | #80 | Attempt-fenced transfer, ambiguous writes, reward/return recovery | Open follow-ups include durable replay/discovery, policy and migration/retention decisions; no live-service verification |
| Agent 08 — performance | #73 | Diagnostics, objective dependency indexing and stress harnesses | Studio performance measurements not captured; tests not yet integrated/executed in the described stack |

Related source branches and older draft PRs may be stacked, stale, superseded or incomplete. Do not merge or cherry-pick them independently without checking base/head ancestry and current integration state. A PR description is not proof that its branch is current, merged or executable.

### Confirmed integration contradictions

1. **OD-067/OD-070 role eligibility:** PR #66 still validates premade parties as Survivor-only. OD-070 permits any admitted party member to be selected as the sole Threat Controller in initial role assignment. Update the runtime, ResultValidator, tests, party policy contracts and result schema together. Keep group admission atomic and active-match public backfill Survivor-only.
2. **MatchPlace composition:** PR #69's own description reports required services still nil and the startup coordinator failing before admission. Source presence of the gameplay graph is not successful composition.
3. **Five-map readiness:** PR #79 reports map identity and compiler integration work, but all maps remain DesignOnly and RuntimeReady=false until production content, versioned approvals and physical/Studio validation gates pass.
4. **QA truth:** PR #78 reports actual compile/test non-passes. Preserve those failures; do not relabel authored tests as passed or suppress fake-engine limitations.
5. **OD-070/071 main synchronization:** owner-approved records exist in draft vault PRs #107 and #132, but the canonical main decision register remains OD-001–OD-069. Integrate these as reviewed changes, not as already-merged facts.
6. **Title authority:** old current-facing documents still say Ruined Season. OD-072 changes current title to Ruin Season, but does not authorize destructive path/identifier renames.

## 7. Open questions and blocked parameters

These are unresolved design or implementation details, not invitations for agents to invent owner approval:

- Final phase/match duration and numerical pacing.
- MapVersion and full version-bundle values.
- Map geometry, authored production assets, exact coordinates and asset licensing/provenance.
- Per-map objective details, extraction presentation, threat ability tuning and hazard parameters.
- Resource node quantities, recipes, item weights/stacks, shelter costs/health/protection and progression values.
- Exact disconnect grace/deadline and result-policy parameters where not specified.
- Durable matchmaking reservation/dispatch and restart recovery evidence.
- Profile lease fencing, ordered mutations and staged legacy-writer migration.
- MatchPlace full runtime composition and LobbyPlace return/requeue integration.
- Complete 18-slot launch catalog, real IDs, grant definitions, prices and purchase QA.
- Analytics, privacy, retention, support and kill-switch operational evidence.
- Roblox Studio, device, multiplayer, live DataStore/MessagingService/TeleportService and performance verification.
- Human playtest authorization and G1–G8 release gate completion.

## 8. Minimum documentation changes in this campaign

1. Append OD-070, OD-071 and OD-072 to the owner decision register without deleting the historical 69-entry record.
2. Add this audit/crosswalk as the reconstruction report and link it from Project 001 navigation.
3. Amend current-facing identity policy and project landing/index pages for Ruin Season; preserve legacy paths and historical references.
4. Add OD-070 to decision navigation and explicitly mark the OD-067 exception as superseded only for initial Threat eligibility.
5. Leave implementation traceability and release verdict unchanged until new source commits and executed verification evidence are available.

## 9. Agent 01 handoff

**Immediate P0:** reconcile OD-070 into Agent 02/Agent 01 runtime and all role/result validators; reconcile the Agent 01 bootstrap graph; retain exact roster and map/version fencing.

**P0/P1:** reconcile OD-071 protocol baseline with Agent 04 publication/consumer implementation and Agent 05 test registration. Keep lobby remotes backward compatible.

**Content:** keep five maps blocked from RuntimeReady until physical authored content and map-specific acceptance evidence exist.

**QA:** consume actual current CI artifacts; report compile/test non-passes as failures/blocked, not passes. Do not open human playtest or release gates.

**Governance:** merge OD-070/071 decision records only after reviewing their owner evidence and source ancestry; apply OD-072 as the latest owner title instruction. No creative proposal is promoted to canon by agent discretion.

## 10. Change log

- 2026-12-28 — Initial full-corpus reconstruction from vault main, source main, legacy overview, decision register, subject crosswalk, implementation traceability, and current agent PR descriptions.
- 2026-12-28 — OD-070 and OD-071 recovered from owner-approval evidence in open vault PRs; main synchronization explicitly marked pending.
- 2026-12-28 — OD-072 records the latest explicit owner title instruction, Ruin Season.


## 11. Deep design reconstruction — five V1 map identities and legacy mechanics

This section captures the detail that must survive future summaries. It does not convert proposed map details, ability kits or numeric parameters into owner-approved content.

### 11.1 Hollow Forest — Warden

**Pillar:** Monster survival. **Design identity:** stealth, sensory uncertainty, route discipline and committed pursuit. The Survivor enters a moonlit research forest, discovers access to an abandoned facility, restores its systems and prepares an extraction route while the Warden reads traces of activity.

**Regions:** forest edge, deep woodland, facility exterior/interior, optional underground facility, shelter clearings and extraction corridor. Required regions form a loop, not a dead-end corridor; the extraction corridor needs a second approach or bypass. Optional underground exploration cannot gate completion.

**Required objective chain:** discover facility access → restore facility systems → prepare extraction equipment/route → activate extraction → extraction readiness. Individual escape is separately committed per Survivor. Optional research recovery and safe-route improvement do not gate escape.

**Warden candidate kit:** Scent Trace (coarse temporary trail sector), Pounce (committed gap-close with punishable miss recovery), Root Snare (discoverable/disarmable route trap), Echo Howl (rough recent-activity sector, not exact position), Shadow Step (brief reposition with entry/exit cues). No wallhack, exact persistent tracking or unavoidable spawn attack. AI is not a V1 replacement controller.

### 11.2 Forgotten Valley — Tempest

**Pillar:** Disaster survival. **Design identity:** storm, flood, power and structural pressure. Tempest is a server-authoritative environmental command controller, not a melee monster/avatar. A server-owned ControllerAnchor/command context is required; the old MapLoader ThreatSpawn expectation is a known architecture mismatch.

**Regions:** residential district, civic/emergency district, utility district, flood corridor, mountain evacuation route, high-ground shelter zones and optional underground shelter. Flood pressure must preserve at least one viable route and shelter.

**Required objective graph:** restore power → restore communications; independently clear/repair evacuation route; stage evacuation after communications and route are ready; extraction readiness. One Survivor can complete the branches sequentially. Each player escapes individually.

**Tempest candidate kit:** Pressure Front (bounded storm region), Flash Flood (temporary low-route hazard), Grid Blackout (temporary electrical interruption), Structural Shock (localized collapse/debris). Each needs a warning, response window, recovery/expiry and hard limits. It cannot create unavoidable global damage or remove every route.

### 11.3 Rookery Fairgrounds — Bellman

**Pillar:** Monster survival. **Design identity:** cue verification, sound/mirror misdirection and predictive hunting. The Survivor restores a rescue signal and opens a perimeter exit while distinguishing real danger from deliberate misdirection.

**Regions:** main gate, midway, mirror pavilion, carousel/grandstand, service yard, maintenance tunnel, first-aid pavilion and perimeter gate. Mirror Pavilion must never be the only path to a mandatory interaction; perimeter access must survive optional attraction failure.

**Required objective chain:** find maintenance access → restore essential fairground power → release perimeter gate → activate rescue signal → extraction readiness. One Survivor can complete the chain. Individual escape is separate.

**Bellman candidate kit:** Tolling Bell (temporary broad pressure sector), Mirror Lure (one bounded false cue with a verifiable signature), Ride Reversal (one route segment detour), Showtime (committed short-range attack with visible approach and recovery). False cues may not impersonate trusted objective UI, system messages or player UI.

### 11.4 Ashglass Foundry — Breaker

**Pillar:** Monster survival. **Design identity:** commitment, timing and spatial discipline. Breaker is a physically imposing hunter whose heavy attacks punish predictable routes. Ambient machinery hazards remain static or locally authored map hazards; this is not a second player-directed disaster mode.

**Regions:** receiving yard, furnace hall, casting floor, pump/cooling plant, maintenance tunnel, control loft, shipping bay and break-room shelter. No mandatory precision-jump or character-specific traversal gate.

**Required objective graph:** locate control station → stabilize furnace; independently clear/open shipping route; release shipping gate after both branches; extraction readiness. One Survivor completes the branches sequentially.

**Breaker candidate kit:** Grounding Blow (bounded heavy impact), Ripper Charge (committed line-of-sight rush), Forge Lock (temporary lock of one route segment with an alternate route), Tempered Hide (brief defensive state with explicit cost/cue/expiry). Ambient steam/heat must not stack into unavoidable damage with attacks.

### 11.5 Cinderline Ridge — Wildfire

**Pillar:** Disaster survival. **Design identity:** wind-driven fireline, spot ignition, smoke and vegetation fuel. Wildfire is an environmental controller, not a creature. It is distinct from Tempest's storm/flood/town infrastructure grammar.

**Regions:** ranger station, water tank/creek, north firebreak, quarry, ridge road, lookout, campground shelter and evacuation staging. At least two complete evacuation routes must remain viable; fire/smoke cannot close both or erase all navigation information.

**Required objective graph:** restore water/suppression pump → establish firebreak and clear ridge route; signal evacuation after both branches; extraction readiness. One Survivor can complete the chain sequentially.

**Wildfire candidate kit:** Wind Shift (bounded fire/smoke direction), Spot Fire (localized eligible ignition), Smoke Surge (bounded visibility pressure), Falling Timber (marked eligible tree/limb fall). Fire spread must be bounded and deterministic enough for counterplay; no procedural propagation that can soft-lock the objective graph.

### 11.6 Shared map and objective invariants

- All required objectives are designed for one Survivor and must be sequentially completable.
- Optional objectives do not gate the mandatory extraction chain or provide the only source of a mandatory resource.
- Objective readiness is not the same as individual escape. Escape is a per-player server-authoritative transition.
- Every ability/hazard needs a readable tell, anticipation, active effect, response window, recovery/expiry and cleanup.
- No map may permanently deny every mandatory route, objective or extraction path.
- No voice-chat dependency; critical cues need audio-independent equivalents.
- Candidate resource/buildable/item identifiers must use separate ItemId, KitItemId, BuildableId and RecipeId namespaces.
- All numerical values, map dimensions, spawn coordinates, resource quantities, recipe costs, cooldowns, damage, ranges, durations, MapVersion and asset IDs remain TBD unless separately approved and evidenced.
- Current map specifications explicitly say design-only/not runtime-ready. Their detail is proposed content, not proof of authored Roblox geometry or playable maps.

### 11.7 Lobby and social staging

The five-map social lobby document proposes **The Junction** as a practical emergency coordination and evacuation interchange, not a sixth playable map or a portal dimension. The working name is not a locked lore proper noun. Its proposed player loop is arrive → orient → gather/form a party → browse/select a destination and queue → return with supported party continuity. The five destination bays are equally legible; queue, party and accessibility functions must be reachable through persistent UI, so walking to a physical console is optional. The design favors readable, lightweight social staging over a theme-park plaza. The 1–24 social-lobby contract is approved; the exact environment, dimensions and final visual lock remain design/production work.

### 11.8 Legacy mechanic disposition

| Legacy item | Current treatment |
|---|---|
| Initial 5–9 player count | HISTORICAL / SUPERSEDED by OD-060's 2–12 match rule |
| Later 8–12 player proposal and 10-player target | HISTORICAL / SUPERSEDED by OD-060's fixed 12 maximum and approximately 30-second fill behavior |
| AI threat fallback | OD-026 defers AI replacement from V1 unless owner explicitly adds it |
| One-or-more disaster controllers | SUPERSEDED by OD-060: exactly one human Threat Controller |
| Global shared Blackout on both initial maps | LEGACY PROPOSAL; not established as a shared V1 system. Forgotten Valley's Grid Blackout is a map-specific candidate ability and does not revive the global shared-event rule |
| Day/night cycle and Morning/Evening rhythm | Appears in legacy GDD and proposed MatchService contract; not established as an owner-approved V1 requirement. Treat as PROPOSED/UNVERIFIED until current map specifications and owner decisions explicitly adopt it |
| Persistent personal housing | Separate from match-local shelter; OD-027 defers it from match-local V1 scope unless separately approved |
| Downed/revive | OD-024 was revised by OD-042: V1 downed/revive is included, but full lifecycle/state-machine design and verification remain required |
| Trading/gifting | Not a current approved requirement; ownership-transfer and exploit boundaries remain a separate future decision |
| Freeform pings/voice dependency | OD-041 favors fixed, filtered, voice-independent preset pings |
| Paid gameplay power / randomized paid items | Excluded by OD-046/047 |

The historical GDD and old multiplayer architecture remain preserved as evidence of design evolution. They must not be treated as current requirements where later owner decisions or current subject specifications conflict.

### 11.9 Canonical evidence consulted in this deep pass

- Legacy: Initial Game Design Specification v1.0; Asymmetric Multiplayer Mechanics and Technical Architecture v1.0; Project 001 Early Project Overview.
- Current design: Experience Loop, Match Rhythm and Replayability Proposal; Five-Map Social Lobby Design Document; V1 Map Portfolio; all five map specifications; Extra Threat & Map Expansion Register.
- Current technical: MatchService API Contract; Threat Ability Catalog and Counterplay Handoff; Shop and Monetization Architecture; owner decision register; architecture authority/conflict register; implementation traceability.
- Source/agent evidence: Afterlife main tree and source files; PRs #66, #69, #71, #73, #78, #79, #80 and #81; vault PRs #107, #109 and #132; issues #95 and #105.



---

## 12. Live swarm synchronization audit — 28 December 2026, 10:50 UTC

**Purpose:** supersede stale PR-state and QA summaries earlier in this document. This is a dated evidence update, not a change to owner-approved gameplay policy.

### 12.1 Repository and branch snapshot

- Canonical vault `main`: `84e16e41624750dc9442e9523af37dbfa50cef2c`. The main owner-decision register still contains OD-001–OD-069; OD-070–OD-072 remain unsynchronized into main.
- Game source `main`: `0016b9f2b93fc057196e621238bb911416a5853a`.
- This Agent 02 canon branch: `agent02/canon-reconstruction-od001-072-2026-12-28` @ `2542cb50bd7f300c78085fdf9536e85a2cb8246d`; PR #141 remains open, draft, unmerged and mergeable at the latest inspected snapshot.
- Agent 01 PR #69: open, draft, unmerged; head advanced to `f6c7d6d6051048f984cbdfa2e2ea3cf70debe5be`, base `codex/afterlife-policy-results-port-v1` @ `ea807782fce530dc68b07cc237c0fe8fe1e78ea6`. GitHub currently reports mergeable against that declared base. This does not mean it is integrated into main or runtime-ready.
- Agent 02 source PR #66: open, draft, unmerged; head `042d9e7b014898b72868d262798f80e689df322d`, base `codex/rs-policy-results-stack-on-threat-orchestrator` @ `ca01ed6e5611f99b9d2a692c209f85b6ac41da91`. GitHub currently reports mergeable against its declared base.
- Agent 03 vault PR #145, Agent 05 vault PR #143 and #147 are open draft documentation handoffs based on vault main @ `84e16e41624750dc9442e9523af37dbfa50cef2c`. They are useful evidence and coordination inputs, not merged canon.

### 12.2 QA PR #78 — corrected state and exact evidence

Agent 05 QA PR #78 is **closed and merged** on 28 December 2026 at 10:38 UTC, merge commit `c41ada5a6db84640447ff7e942427553fac403a1`. Its base was the Agent 01 branch `codex/agent1-gameplay-runtime-factory-20261228`, not source main. Therefore the QA tooling and results are present in the Agent 01 integration history but are not a main-branch release certification.

The later integrated workflow run **52278323908** executed on Agent 01 commit `1ffcb5ca5a2ea6a6f9d6ef055357a922671bb17a` and reported:

- Luau parser and bytecode compilation: PASS.
- Rojo builds for Junction, MatchPlace and test projects: PASS.
- Project mapping and registered-test inventory: PASS.
- Advisory lint/format/type diagnostics: completed successfully as advisory jobs.
- Lune sandbox: **36/79 passed, 20 failed, 23 blocked**; the job failed.

The 23 blocked suites are emulator limitations, not passes. The 20 failed suites are real non-passes requiring triage; they must not be relabeled as emulator blocks without evidence. This run is older than the currently observed Agent 01 PR #69 head `f6c7d6d6051048f984cbdfa2e2ea3cf70debe5be`. No current-head QA pass is established.

**Release determination remains NO-GO.** No TestEZ/Roblox Studio, device, multi-client, 1v1/five-map, 12-player, 24-lobby, live DataStore/MessagingService/TeleportService, receipt, performance, publishing or deployment evidence is established by these workflow jobs.

### 12.3 OD-070 — cross-layer source conflict remains P0

Direct inspection of current PR #66 branch `codex/agent2-threat-runtime-match-completion` confirms that `ResultValidator.lua` still rejects any party member whose result role is not Survivor, returning `ThreatRoleCannotJoinPremadeSurvivorParty`. Its comments explicitly cite OD-067's old initial Survivor-only party rule.

This is not an isolated validator defect. Agent 03's PR #145 audit and Agent 05's PR #147 handoff independently identify the need to reconcile:
- PartyService and queue-group eligibility/normalization;
- MatchmakingPolicy and final roster construction;
- RoleService's complete-roster candidate set;
- MatchBackend and party metadata validation;
- immutable result snapshots and ResultValidator;
- PartyContinuityPolicy and post-match requeue behavior;
- affected contracts, fixtures and tests.

Vault PR #109 implements a partial OD-070 queue/role selection correction but explicitly depends on PR #115 for remaining admission pipeline normalization. It does not prove the complete result/continuity path is compliant. The smallest correct implementation unit is a coordinated cross-layer contract change, not a local validator exception. Keep party admission and continuity atomic, allow any member to be the sole Threat Controller only at initial match formation, and preserve Survivor-only active-match public backfill.

### 12.4 MatchPlace composition — P0 remains

The latest inspected Agent 01 `MatchPlaceBootstrap.server.lua` still initializes the following required references to nil and passes them into `MatchPlaceStartupCoordinator` without assigning concrete instances before `Start()`:

- `MatchService`
- `MatchRuntimeService`
- `MatchSnapshotPublisher`
- `MatchResultsService`
- `RewardService`
- `ReturnToHubCoordinator`
- `GameplayRuntimeService`

The coordinator's fail-closed behavior is appropriate; the missing dependency composition is not a successful startup. A GameplayRuntimeFactory module, passing syntax checks, or passing isolated tests does not prove the complete service graph exists. Agent 01 owns this composition and must resolve dependency order, lifecycle ownership and reverse-order cleanup without duplicate service instances.

### 12.5 Agent 03 and Agent 05 design evidence

- **Vault PR #145 — Agent 03 repository integration audit:** reports a larger live branch/PR inventory (96 Afterlife branches / 65 open draft PRs; 100 vault branches / 39 open draft PRs) and a 14-item cross-agent blocker register. These are PR #145's reported inventory counts, not independently re-counted by this Agent 02 pass. It identifies divergent branch histories, duplicate/overlapping runtime families, incomplete dispatch-consumer wiring, enum/controller-mode mismatches, map compiler integration gaps and preservation requirements. No branch should be selected by age or PR number alone; inspect exact ancestry and file-level ownership before any port.
- **Vault PR #147 — Agent 05 five-map objective parity:** specifies the shared solo-completion, optional-objective independence, dedicated per-player EscapeCoordinator ownership, server-authoritative interaction and route-integrity invariants. It reports 30 objective interaction identities (six per map) in parity across YAML, Lua catalog and prototype markers on the cited PR #79 source. This is identity/source parity only; it does not prove 30 physical Studio targets or playable maps.
- All five map manifests remain `MapVersion=TBD`, design-only and `RuntimeReady=false`. Eleven Survivor spawn IDs, two ProtectedVolumes IDs, map-specific controller start identity, six objective interactions and one extraction marker per map are stable identity contracts—not physical geometry or acceptance proof.
- Agent 05's map handoff preserves the two distinct pillars: Warden/Bellman/Breaker are embodied hunters; Tempest/Wildfire are command-only environmental controllers. Numeric ability, objective, resource, shelter, hazard and progression values remain unresolved and must not be filled by creative guesswork.
- Agent 05's earlier PR #143 remains a useful gameplay reconciliation handoff, superseded where PR #147 or later owner decisions provide newer evidence.

### 12.6 Mandatory V1 shop correction

The current Obsidian `00_CODEX_ENTRYPOINT.md`, repository reconciliation record and release checklist establish the **full V1 shop/catalog and end-to-end purchase, ownership, equip and recovery path as mandatory launch scope**. This supersedes older descriptions of commerce as optional, open-ended or disabled as a V1 scope decision.

This does not mean the shop is ready. The known 18 entries remain planning slots/draft catalog records. Each launch SKU still needs a reconciled approved inventory, final assets and provenance, compatibility and grant definition, real Creator Hub product/pass ID, approved pricing, publication validation and tested receipt/grant/ownership/equip/recovery behavior. No placeholder SKU may be exposed, and no platform identifier, price or grant may be fabricated. Live commerce remains fail-closed until real configuration and evidence exist. Cosmetic-only expression and exclusion of paid randomized items remain controlling.

### 12.7 Required next handoffs

1. **Agent 01:** fix the seven-service MatchPlace composition blocker; reconcile OD-070 across admission, role assignment, result validation and continuity; integrate only one coherent result/reward/return aggregate.
2. **Agent 02:** reconcile the OD-070 result/continuity source contract with Agent 01 and preserve the effect undo-journal and Threat lifecycle ownership boundaries; classify current QA failures against exact current source.
3. **Agent 03:** port map/compiler work only after exact branch comparison with the current Agent 01 head; preserve MapVersion and physical-readiness fail-closed gates.
4. **Agent 04:** reconcile OD-071 remote envelopes and client state projections against the current service owners; do not invent per-domain fields.
5. **Agent 05 / Agent 08:** triage the current 20 Lune failures and 23 emulator blocks separately; run the full QA suite against the newest integration head and retain the NO-GO gate until all required evidence exists.
6. **Agent 06 / Agent 07:** preserve security, effect rollback, transfer and durable-result invariants while resolving dependencies against the actual integration spine; do not overwrite divergent branches.
7. **Project Owner:** resolve only genuinely owner-controlled missing values (catalog SKUs/prices/IDs, map versions/content approvals, numeric tuning, release/playtest authorization). Agents may continue non-conflicting design and source reconciliation without inventing these values.

### 12.8 Supersession note

This section supersedes earlier statements in this document that described PR #78 as open/draft or reported the earlier 33/78 and 35/79 QA snapshots as the latest integrated result. The authoritative QA snapshot in this section is run 52278323908 on commit `1ffcb5c`, with 36/79 passed, 20 failed and 23 blocked. It does **not** supersede the source branch's newer head SHA; no current-head QA run is established.


### 12.9 Head refresh — 28 December 2026, 10:54 UTC

A final live re-fetch after the preceding audit shows Agent 01 PR #69 has advanced again to head `f6c7d6d6051048f984cbdfa2e2ea3cf70debe5be`. GitHub reports it mergeable against its declared integration base, but it remains open, draft and unmerged. The latest inspected MatchPlace bootstrap blob is unchanged: the seven required runtime references are still nil and passed to the startup coordinator. QA run #52278323908 remains attached to older commit `1ffcb5ca5a2ea6a6f9d6ef055357a922671bb17a`; no run for `f6c7d6d` was found in this pass. Therefore the latest Agent 01 head remains unverified by that QA run.


### 12.10 Exact OD-070 source-contract trace — 28 December 2026, 10:57 UTC

The source conflict is confirmed at four distinct layers in the current Afterlife PR branches:

| Layer | Current source evidence | OD-070 consequence |
|---|---|---|
| MatchmakingPolicy on PR #69 | Party groups are accepted only when `RoleEligibility == "SurvivorOnly"`; solo groups require `"ControllerOrSurvivor"`. The party validation rejects any other eligibility value. | An admitted party member cannot reach the complete initial Threat candidate set through this policy. |
| PartyContinuityPolicy on PR #69 | Requeue validation rejects a party result participant whose role is not Survivor, returning `PartyContinuitySurvivorsOnly`. | A party member selected as initial Threat would be rejected by post-match continuity unless this is deliberately reconciled with OD-068/070. |
| ResultValidator on PR #66 | Party member result roles are checked and any non-Survivor party participant is rejected with `ThreatRoleCannotJoinPremadeSurvivorParty`. | Immutable result finalization cannot accept the owner-approved party-Threat assignment. |
| ResultBuilderValidatorTest on PR #66 | Test comments and assertions explicitly encode OD-067's original Survivor-only party group behavior. | Tests are stale relative to OD-070 and must be updated with the policy and result contract—not merely deleted or weakened. |

RoleService is server-authoritative and builds assignments from a supplied candidate list. The integration must ensure that the complete final roster, including eligible members of intact parties, is supplied as candidates under the approved fairness policy. Do not infer from RoleService's generic assignment helper that party candidates are already admitted by matchmaking.

Vault PR #109 changes PartyService/MatchmakingPolicy/RoleService and their API contracts/tests to permit ControllerOrSurvivor eligibility for party groups and final-roster candidate selection. Its own description says the remaining MatchmakingQueueRepository, MatchBackend, and unified configuration normalization work is in child PR #115. PR #115 is also open/draft/unmerged. These vault source branches are based on the separate `codex/rs-od065-canonical-source-sync-v3` stack, not on the current Afterlife PR #69 integration ancestry. They are useful implementation references, not safe direct merge candidates. Agent 01/02 must selectively reconcile the contracts and tests against the current source stack.

**Minimum OD-070 acceptance matrix:**
1. Solo group may be selected as Threat or Survivor by RoleService.
2. Any one member of an intact 2- or 3-person party may be the sole Threat at initial formation; all remaining party members are Survivors in the same MatchId.
3. A full 12-player roster composed entirely of intact parties remains valid when exactly one party member is selected as Threat.
4. ResultValidator accepts the immutable party-group snapshot with exactly one party Threat and remaining party Survivors.
5. PartyContinuityPolicy validates each player's party identity/generation/roster without imposing Survivor-only role history on the initial-match Threat member.
6. Active-match public backfill remains Survivor-only under OD-067; OD-070 does not widen backfill.
7. No client role preference, ticket, opt-in/out, party-leader privilege or client-supplied role declaration is introduced.
8. Every invalid roster remains fail-closed: fewer than two participants, no Threat, multiple Threats, more than twelve participants, split party identity or mismatched result group snapshot must be rejected.

This matrix defines the implementation/test target derived from approved OD-070 and unchanged OD-060/065/067/068. It does not supply new fairness weights or numeric policy values.


### 12.11 Current source PR topology refresh — 28 December 2026, 10:59 UTC

A live metadata refresh of the remaining specialist PRs confirms that the source integration is a set of divergent workstreams, not one clean linear stack:

| PR | Current state | Declared base / head relationship | Canonical treatment |
|---:|---|---|---|
| #71 — Agent 04 client | Open, draft, unmerged, mergeable | Base `codex/afterlife-match-snapshot-publisher-v1`; head `bd4c12c` | Reconcile client/publisher contracts against current Agent 01 composition and OD-071. |
| #73 — Agent 08 performance | Closed, not merged | Base main; head `4eb301b` | Not integrated. Preserve branch provenance; do not count as production performance evidence. |
| #74 — Agent 06 interaction security | Open, draft, unmerged, not mergeable | Base Agent 02 Threat branch; head `cdad1d8` | Resolve branch conflict against current Threat/runtime contracts before porting. |
| #75 — Agent 06 snapshot security | Open, draft, unmerged, not mergeable | Base Agent 04 client branch; head `ab50dfe` | Reconcile with current client/publication and roster contracts. |
| #79 — Agent 03 map/content | Open, draft, unmerged, not mergeable | Base Agent 01 at older SHA `ef4c5b0`; head `f0b5c3f` | Must be selectively rebased/ported against current Agent 01 head `f6c7d6d`; no direct merge. |
| #80 — Agent 07 persistence | Open, draft, unmerged, mergeable | Base results/return branch `codex/rs-matchplace-results-return-port`; head `792cfb4` | Preserve as a separate transfer/persistence tranche; reconcile its identity and recovery contracts before integration. |
| #81 — Agent 06 runtime security | Open, draft, unmerged, not mergeable | Base Agent 01 at older SHA `84e195b`; head `f746bce` | Requires conflict resolution and exact current-composition review. |

These metadata states were observed at 10:59 UTC and can change. Mergeable means only that GitHub can currently reconcile the PR with its declared base; it does not prove compatibility with the current Agent 01 head, source main, or another PR stack. Preserve all branch contents until file-level review; do not force-push, rebase shared branches, close, delete or merge on the basis of this table.



### 12.12 Final live-head recheck — 28 December 2026, 11:01 UTC

Agent 01 PR #69 advanced again during this audit to `9175986f976d85c9b298a56f6ee4b3b53198429b`. GitHub currently reports it **not mergeable** against its declared base. The latest branch fetch still resolves `src/match/MatchPlaceBootstrap.server.lua` to blob `1b09b105daf5e86a05bd2fb47905c29f77965f07`; the seven required runtime references remain initialized to nil, and no non-nil construction assignment for those references is present in that bootstrap. The Lune run #52278323908 remains on older commit `1ffcb5c`; it does not validate this head. This update supersedes the earlier 10:54/10:59 PR #69 head and mergeability snapshots above.
