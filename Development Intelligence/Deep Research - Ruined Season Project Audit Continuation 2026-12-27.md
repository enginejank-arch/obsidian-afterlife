# Deep Research Continuation — Ruined Season Project Audit

**Review date:** 2026-12-27 (UTC)  
**Project:** Project 001 — Ruined Season  
**Authority:** Obsidian vault is the single source of truth.  
**Repository role:** `enginejank-arch/obsidian-afterlife` / `main` is the designated vault synchronization/version-control surface, not a competing authority.  
**Review type:** Parallel, static/documentary research and source-to-contract reconciliation.  
**Execution boundary:** No game source was edited or executed. No tests, Roblox Studio sessions, live experience inspection, playtests, publishing, monetization changes or deployment were performed.

## 1. Executive assessment

Ruined Season has a substantial body of design, architecture, research, contracts, prototype code and production planning. It does **not** have a verified functional, operational or monetized V1.

The strongest product concept is two asymmetric survival-horror modes sharing a multiplayer foundation:

- **The Forgotten Valley:** survivors contend with a player-controlled environmental-disaster threat, initially framed around storm/flood pressure. The candidate survivor loop combines resource collection, infrastructure repair, defenses/shelter and evacuation objectives.
- **The Hollow Forest:** survivors contend with a player-controlled creature, the Warden. The candidate loop combines exploration, material/equipment collection, shelter protection and escape objectives.

This remains a differentiation hypothesis, not a validated market advantage. On 27 December 2026, OD-063 approved five map/threat combinations across two distinct pillars and OD-064 approved one Survivor + one human controller as the minimum supported match start on every map. Larger population, role ratios beyond the minimum, maximum threat count, exact timing and numerical balance remain unresolved. The current owner register has **62 Pending / 2 Approved / 0 Rejected**.

The immediate project risk is not a lack of ideas. It is the gap between the breadth of the proposed experience and the currently integrated runtime: profile persistence, transfer ownership, MatchPlace composition, durable outcomes/rewards, trusted interactions, gameplay transactions, map content, production client/shared code and release verification remain incomplete.

## 2. Authority, identity and evidence boundary

The current root-level vault records identify the game as **Ruined Season**; **Afterlife** is retained for historical provenance and compatibility identifiers. The owner-directed naming policy states that GitHub is a synchronization/version-control channel and that canonical executable source belongs inside the game's Obsidian vault Source Code folder.

The accessible ChatGPT Library subset remains incomplete and exposes older records using “Ruin Season”. Workboard finding SA-058 records that the accessible Library subset is not a full live-vault export and cannot certify local-only Obsidian state. SA-078 separately confirms the current Ruined Season title authority. SA-083 tracks art-direction and mixed-scope material-library owner decisions. Accordingly:

- Use the current root-level vault authority records as the working synchronized representation.
- Do not let the older partial Library copy overrule the vault.
- Do not claim that this repository inspection proves local `.obsidian` settings, plugins, canvases, ignored/untracked files, attachments or sync exclusions were inspected.
- Preserve historical paths, compatibility stubs, source hashes and old records until an explicit disposition exists.

Key authorities:
- [[00 - Vault Home]]
- [[Development Intelligence/Official Project Rename and Development Intelligence Policy]]
- [[Games/Project 001 - Ruined Season/README - Project 001]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]

## 3. Owner-decision and release status

Historical review-time status only: the current consolidated owner register now records OD-001 through OD-064 as approved. Research recommendations remain non-authoritative unless explicitly approved by the owner.

High-impact pending groups include:

1. Larger match size and participant/team structure beyond the minimum (OD-060). OD-064 now approves a minimum of one Survivor + one human controller for every V1 map. Historical 5–9 and 8–12 proposals remain unapproved alternatives for larger populations; OD-063/064 do not select a maximum roster or additional threat count.
2. Art-direction authority for Ruined Season (OD-061). The historical AFTERLIFE v1.0 Art Direction Bible is not automatically current Ruined Season approval.
3. Scope and ownership of the mixed reusable/game-specific material surface/damage-state library (OD-062).
4. Profile lease fencing, persistence ordering, migration compatibility, durable transfer/result/reward/return ownership and shutdown.
5. Disconnect, rejoin, individual escape, AI fallback, downed/revive and outcome policy.
6. Map objective structure, item/resource/buildable identity, numerical balance, catalog versioning and map asset budgets.
7. Device support, accessibility defaults, client protocol, layout and communication.
8. Monetization scope, receipt ownership, product IDs/prices/grants, analytics/privacy/retention, operations, release and playtest authorization.

The current V1 gate document states that V1 is not functional, operational or monetized. Human playtesting is blocked until G1–G8 are complete, required verification is recorded under separate authorization, and the owner explicitly opens G9.

## 4. Product and design findings

### 4.1 Shared match arc

The documented candidate flow is:

Waiting Room → lobby → map vote → roster/readiness lock → reserved MatchPlace transfer → destination admission → role/map setup → preparation → active match → escalation/final objective → immutable result → reward/return → rematch or hub.

This flow is a useful system map, not proof that the experience currently runs end-to-end.

### 4.2 Mode-specific differentiation

The two-mode structure should be tested as two distinct player promises, not treated as two cosmetic map skins.

- Forgotten Valley's threat is environmental and systemic. Its counterplay should be legible through warnings, route choice, shelter, infrastructure and objective timing.
- Hollow Forest's threat is embodied and tactical. Its counterplay should be legible through sensory limits, pursuit, traps, concealment, routes and escape decisions.

The candidate DisasterController and Warden ability catalogs require bounded effects, readable telegraphs, response windows, recovery states and equivalent accessibility information. No ability kit, numeric range, cooldown, damage or resource budget is approved.

### 4.3 Scope and vertical-slice recommendation

Do not expand both maps, a large ability catalog, persistent housing, day/night, Blackout, progression and monetization simultaneously. The project should first prove one complete, small match loop with one map, a finite objective graph, one resource/crafting/shelter transaction chain, one threat kit, one escape/result path and accessible client feedback. Then validate whether the second mode reuses the foundation without erasing its distinct threat fantasy.

This is a sequencing recommendation, not an owner-approved scope reduction.

## 5. Static runtime and architecture findings

The vault source inventory records **21 runtime Lua/Luau files** (19 service modules and two place bootstraps), **36 prototype modules** (28 audio and eight UI), plus three JSON project/catalog files and support documentation. The Import Manifest records matching original-import and current-vault hashes for 57/57 Lua/Luau files and 3/3 JSON files. Hash integrity establishes source preservation, not runtime correctness.

The current source/contract review identifies the following high-impact gaps:

| Area | Static source fact | Project consequence |
|---|---|---|
| MatchPlace composition | `MatchPlaceBootstrap.server.lua` starts backend, profile, admission and monetization services, but does not construct/start the complete gameplay graph or `MatchRuntimeService`. | Roster admission does not prove a playable match starts. Consumer/startup ordering and bounded failure handling remain incomplete. |
| Profile persistence | `PlayerDataService.lua` persists JobId + expiry, not a unique durable per-acquisition LeaseToken/LeaseGeneration; `RenewSession` checks JobId but not ExpiresAt; `LoadProfile` and owned-write paths capture `now` before the UpdateAsync/retry path; no per-UserId FIFO spans writes/retries/cache/release. | Stale same-server ownership, lease-expiry races, unordered retries, uncertain writes and release/shutdown recovery remain critical design risks. |
| Durable transfer | Phase A `MatchRecordRepository.lua` now owns `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and GetAsync/UpdateAsync; MatchBackend delegates reads/writes. | Transform callbacks remain in MatchBackend; exact attempt identity, retry/revision/unknown recovery and restart reconciliation remain open. Preserve the current store/key/schema and do not introduce a second writer. |
| Vote lifecycle | `MapVoteService` and its delayed finalizer are keyed by LobbyId without VoteId/VoteRevision. `FinalizeVote` checks the current state's `EndsAt`, preventing an old callback from finalizing a replacement vote early. | An old callback can still invoke finalization on a later, already-expired vote generation. This is a P2 strict-generation-isolation/source-contract mismatch, not a reproduced premature-finalization defect (SA-086). |
| Results and rewards | `RewardService` consumes a mutable match snapshot and requires an active profile session; RewardPolicy and durable immutable-result/grant/return records are not composed. | A disconnect or transient profile failure can strand results/rewards; result persistence, grant fingerprints, retry/acknowledgment and departed-player recovery remain incomplete. |
| Objective trust | `ObjectiveService.UpdateProgress` accepts a progress request but does not itself prove a legitimate world interaction, range/line-of-sight, current map/graph version or match phase. | A trusted server-side interaction adapter is required before client-triggered world actions can safely affect objectives. |
| Gameplay transactions | InventoryService, ResourceService, CraftingService and ShelterService runtime modules are absent from the reviewed `src/` tree. | Resource claims, item mutations, craft commits, structure placement and compensation remain contract/design work. |
| Threat/combat/escape | ThreatService, combat/survivor state and complete escape/outcome modules are absent or incomplete. | Core match loop is not implemented as a complete game. |
| Maps and client | Authored runtime map templates/manifests and production `src/client` / `src/shared` layers are absent in the reviewed baseline. | MapLoader's existence does not provide playable maps; UI prototypes do not provide a production client. |
| Shutdown | A single ShutdownCoordinator is proposed but absent; bootstraps register independent cleanup paths. | Persistence drain, lease release and durable obligations are not coordinated as one verified lifecycle. |
| Monetization | Receipt primitives exist; the catalog is intentionally empty and actual product IDs/grants are not approved. | No live monetization or operational purchase flow is established. |

The exact source/contract record remains the [[API Contracts/Ruined Season API Contract Inventory and Reconciliation Ledger]]. The 41 canonical contract/addendum documents have a document-level index; exact method/constructor/caller/tuple/state/retry/failure/source crosswalk work remains open.

### Required dependency order

1. Resolve owner choices governing persistence and transfer migration before schema or source changes.
2. Specify and authorize the per-user lease-fencing and ordered mutation migration, including mixed-version compatibility and recovery from unknown writes.
3. Establish one durable transfer writer and stable attempt/arrival identity.
4. Define the immutable match result and one grant/return ledger authority; retain departed participants until obligations are durable.
5. Compose the full MatchPlace dependency graph, including pre-start departure handling and one bounded shutdown path.
6. Add the trusted interaction adapter and atomic inventory transaction boundary.
7. Build version-pinned map manifests and one complete vertical slice.
8. Complete the production client/shared layer, accessibility and device/network behavior.
9. Only then perform separately authorized unit, integration, fault-injection, Studio and multiplayer verification.

## 6. Map, objective and transaction design

OD-063 approves the five-map V1 content roster, while exact objective graphs, tuning and authored assets remain proposals pending review/validation. The existing Forgotten Valley and Hollow Forest graphs are the first two candidate graph specifications; the three additional maps have new design-only graphs. The MapLoader contract expects server-authored map templates with survivor spawns, controller context, objective definitions, resource spawns and shelter zones. A future match should pin MapId, MapVersion and ObjectiveGraphVersion so an active match cannot silently change meaning after a content update.

The proposed trusted interaction flow should resolve objective/marker identity from server-owned map context; validate roster, role, phase, target, server-observed distance, line of sight, cooldown and required inventory; use a stable server-generated operation identity; commit any cost through the atomic inventory boundary; and only then publish the result.

The proposed inventory envelope is:

`ApplyInventoryTransaction(player, operationId, expectedRevision, inputs, outputs, sourceService, relatedContext)`

Resource collection, crafting, shelter placement/repair and objective costs should share one transaction owner. An uncertain transaction outcome must be reconciled using the same logical operation identity; it must not be treated as a definitive failure and refunded blindly.

## 7. Market and research assessment

### 7.1 Category and positioning

1-vs-all survival horror is already an established Roblox structure. The current competitor study identifies Forsaken and Violence District as direct structural comparators, and Monster in the Mansion as an announced/previewed adjacent title in the dated research snapshot. Their existence means “one monster versus survivors completing objectives” is not sufficient differentiation.

The strongest candidate distinction is the contrast between an environmental-disaster controller and the Warden, paired with cooperative preparation, resource/shelter decisions, readable counterplay and individual escape. Each is a hypothesis requiring direct player comprehension and fairness testing.

### 7.2 Platform signals are not forecasts

Roblox's 2026 Replay, published 15 December 2026, says horror was the platform's seventh-most-searched query in 2026, up 24% year over year. This supports category visibility, not Ruined Season demand, likely CCU, acquisition cost or revenue. Search windows and platform population denominators must be retained with any reused figure.

GameAnalytics' 2026 report covers 500+ titles with at least 1M monthly active users during August 2025–July 2026. Its median D1/D7/D30 values are 10.3% / 1.6% / 0.5%. This is a selected sample of large, established experiences, not a target or prediction for a new game. Ruined Season has no verified first-party retention cohorts, mode preference, first-session funnel, fairness, completion, rematch, monetization or acquisition measurements.

### 7.3 Research next steps

When an authorized playable build exists, measure the two modes separately: expectation-to-reality match, role/mode comprehension, first meaningful action, threat-readability, objective stalls, counterplay opportunities, escape outcomes, match completion, rematch intent and party continuity. Segment only where sample size and privacy permit by role, mode, device/input, party size, experience level and acquisition source.

Do not use competitor server sizes, platform search rank or large-game retention medians as Ruined Season population or performance requirements.

## 8. Production, art, audio and rights

The current Products authority map records 54 generated-pack documents plus an index, 40 former-path compatibility stubs, 13 animation prototype pack notes and 38 linked SVG concept-source studies. All 38 SVG references are represented once in the reviewed tree. These artifacts are prompts, briefs or editable concepts—not proof of licensed final assets, rigged Roblox animations, uploaded asset IDs or runtime integration.

No tracked license/notice/credits manifest was located in the documented rights surface check (SA-080). This does not prove every asset is unlicensed; it means rights and attribution are not certified. For each production asset, record origin, creator, license/usage rights, source and final binary paths, editability, import ID, runtime consumer, project owner, accessibility equivalent and acceptance evidence.

At the time of this dated review, OD-061/OD-062 had not yet been approved. Their later approvals establish [[Art/Ruined Season Art Direction Bible]] and the OD-062 split authorities; see the final owner-decision correction below.

## 9. Fresh external technical checks

The current Roblox Creator Hub guidance independently supports the vault's existing direction:

- DataStore best practices say to process retries in order per key; an older retry can overwrite a newer state. They recommend bounded exponential backoff with jitter for transient errors and explain that a failed response may leave the final write outcome unknown.
- Roblox's security guidance says all client-triggered state-changing inputs must be validated server-side. ProximityPrompt/ClickDetector activation alone is not proof of valid range or permission.
- Roblox teleport documentation says teleport data is visible to the client and unencrypted; secure currency, inventory and admission state must be validated from server-side persistence, not trusted from teleport payloads.

Sources (accessed 2026-12-27):
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/security-tactics
- https://create.roblox.com/docs/projects/teleport

These external sources corroborate engineering constraints; they do not approve a particular Ruined Season design or implementation.

## 10. Current audit disposition

| Workstream | Current evidence / state | Remaining gate |
|---|---|---|
| Project identity and authority | Current root vault authorities identify Ruined Season; accessible Library subset remains incomplete (SA-058 visibility boundary; current title confirmed by SA-078). | Verify local Obsidian root/sync and reconcile any local-only canonical records. |
| Root/nested mirror | 357 path pairs have dispositions; 3 exact raw matches, 354 raw-different, zero unclassified. | Preserve history; do not treat pair classification as semantic completeness. |
| Owner decisions | OD-001–OD-064: 62 Pending / 2 Approved / 0 Rejected. OD-063/064 approve five-map content scope and the 1v1 minimum floor. | OD-060 and all other pending decisions still require their own owner approvals. |
| API/contracts | 41 canonical contracts, 5 compatibility stubs; document-level index is complete. | Complete per-method/constructor/caller/tuple/invariant/retry/source crosswalk. |
| Research | Research document-level dispositions and targeted source spot-checks exist. | Complete claim-level provenance, freshness, denominator, uniqueness and evidence-grade review. |
| Products/assets | 54 pack notes and 38 SVG concept files inventoried. | Per-asset source/binary/rights/import/runtime/approval ledger and complete rights/credits review. |
| Navigation/metadata | Many targeted path checks and corrections exist. | Full root-wide links, anchors, Markdown destinations, embeds, aliases, frontmatter and attachment scan. |
| Live Obsidian state | Not exposed by the connected Library or Git tree. | Direct local/live inventory of settings, plugins, canvases, ignored files and attachments. |
| Runtime/release | Static code only; significant P0/P1 gaps remain. | Owner-approved implementation, complete systems, verification ladder and explicit release authority. |

## 11. Execution record and non-actions

This continuation used parallel research lanes across governance/authority, design/competitive positioning, API/source alignment, production/assets and current Roblox platform documentation. It is a documentary audit, not an autonomous-agent deployment.

No source implementation, owner decision, asset approval, policy value, test, playtest, Studio run, publishing, deployment or release status was changed. Historical records, compatibility identifiers and the nested mirror remain preserved.

**Overall status: ACTIVE — PROJECT AUDIT AND V1 READINESS REVIEW NOT COMPLETE.**

Next authoritative route: [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]], with this continuation as the current project research supplement.


## 11. Owner scope update — 2026-12-27

This research continuation originally reported a 62-Pending decision register before the owner approved OD-063/OD-064. The current status is **62 Pending / 2 Approved / 0 Rejected**.

- OD-063 approves the five-map V1 roster: Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker, Forgotten Valley/Tempest and Cinderline Ridge/Wildfire.
- OD-064 requires every map to start with one Survivor and one human-controlled controller and to keep every required objective/counterplay path viable for one Survivor.
- At the time of this historical section, OD-060 remained pending. Its subsequent approval requires scale-up beyond the 1+1 floor; exact maximum and role distribution remain TBD.

See [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]], [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]] and the canonical owner register. The five-map specs are design-only; source/runtime support remains incomplete.


## Owner-decision and art-authority correction — 27 December 2026

The earlier pending-state summary is a historical snapshot and is superseded by the owner approvals recorded in the canonical register. Current Project 001 status is **0 Pending / 64 Approved / 0 Rejected**.

- OD-060: approved two-player minimum (one Survivor + one human-controlled Threat Controller) with scale-up to larger player populations. Maximum population, role ratio, additional human-controller policy and scaling rules remain unspecified.
- OD-061: approved adaptation of the historical AFTERLIFE Art Direction Bible into [[Art/Ruined Season Art Direction Bible]].
- OD-062: approved separation of [[Shared Systems/Material Surface and Damage-State Standards]] from [[Art/Ruined Season Material Palette and Damage-State Mapping]].

Earlier 5–9 and 8–12 match proposals remain unapproved historical alternatives. These approvals do not authorize source implementation, testing, asset production or release.


## Final owner-decision state — 27 December 2026

The earlier statements in this research continuation that OD-060/OD-061/OD-062 were pending are historical snapshots and are superseded. The current owner register records **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves a two-player 1+1 start floor and scale-up; OD-061 approves the adapted Ruined Season Art Direction Bible; OD-062 approves the split between reusable material standards and Ruined Season-specific mapping. Exact scaling parameters and implementation work remain outstanding. No approval implies runtime completion or playtest authorization.


## 2026-12-27 follow-up — five-map audio and implementation-branch reconciliation

A static comparison was completed between the game's current default branch and `implementation/five-map-runtime-registration`, then cross-referenced against all five map specifications, all five map manifests, the Threat art bibles, objective service and hazard/effect catalogs.

Key correction to project status reporting:
- The current game `main` MapLoader still recognizes only ForgottenValley and HollowForest.
- A separate feature branch contains five-map MapCatalog, loader, monster/disaster controllers, effect catalogs and MapHazardService. This is partial source work, not a merged or Studio-verified runtime.
- All five entries in that branch's MapCatalog remain RuntimeReady=false with version fields TBD; its loader fails closed on that status. The five YAML manifests are design-only and complete map templates are not yet verified.
- Ability IDs in authored manifests do not yet have a complete explicit mapping to the source effect catalogs. Warden, Bellman, Breaker, Tempest and Wildfire each have specific mismatches or unimplemented abilities.
- ObjectiveService.ObjectiveChanged and MapHazardService.HazardChanged are server-internal BindableEvents. Current event copies lack stable revisions/EventIds; hazard clear events omit the transition reason. A sanitized, recipient-aware audio bridge is still required.

The detailed findings and five per-map cue ledgers are in [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]]. The audio design bible, Codex audio prompt, five map specifications, five Threat bibles, map portfolio, MapLoader API contract and five-map implementation backlog now cross-reference that document.

This was a documentary/static-source pass. No Roblox Studio was connected or executed; no map templates, client UI, audio assets, imported IDs, audio wiring, runtime tests, listening QA, merge or deployment were performed.


## Follow-up source audit — newer ThreatService and five-map manifest cross-reference integrity

The GitHub source landscape now contains newer draft PR work beyond the prior PR #14 effect-controller comparison.

**PR #40 Threat orchestration:** PR #40 on `codex/rs-threat-service` adds a 21-entry ThreatAbilityCatalog and server-authoritative ThreatService above PR #37 CombatService, PR #36 SurvivorStateService and PR #35 manifest-compiler integration. The catalog matches the 21 stable ability IDs, but all entries remain DesignOnly/NumericTuningApproved=false. AudioProfileId and other profiles are TBD; EffectDefinitionId uses the generated EFFECT_<AbilityId> placeholder. ThreatService requires an injected AbilityRuntime (six methods) that is not delivered by PR #40. It does not publish a client audio event stream or per-request EventId/RequestRevision. EffectCommitted is set before CommitEffect resolves and must be treated as uncertain, not success. The catalog also hardcodes Active-only activation, and EffectRoute=Shelter for Structural Shock/Falling Timber needs owner resolution.

**PR #21 manifest integrity:** PR #21 on `codex/rs-three-map-manifest-authoring` is a separate, divergent draft stack. Its Rookery manifest maps all six ObjectivePoints to RF_FIND_MAINTENANCE_ACCESS / RF_MAINTENANCE_TUNNEL; its Ashglass manifest maps all six to AF_LOCATE_CONTROL_STATION / AF_CONTROL_LOFT; its Cinderline manifest maps all six to CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK. Their own interaction definitions and the greybox generator's objectiveRegions table show distinct required and optional objectives/regions. Ashglass also places the extraction marker in AF_BREAK_ROOM_SHELTER while its map spec/generator use AF_SHIPPING_BAY. These are data integrity blockers: if consumed, the wrong objective may receive progress and the wrong ObjectiveId sound/caption may play.

The PR #21 and PR #40 branches are not an integrated source head; the inspected compare was diverged (176 ahead / 76 behind). No single-branch runtime inference is valid until a deliberate port/rebase or integration stack establishes exact source provenance.

Detailed documents:
- [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]]
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]

This pass was static source/PR review and vault documentation. No game source was modified, no PR review/comment was submitted, no manifest defect was patched in the game repository, no Studio code was run, no tests were executed, no audio assets were imported and no map was promoted to RuntimeReady.


## Additional compiler finding — PR21 ObjectivePoint data is not represented in the PR40 code projection

A further source cross-check found that the PR #40 branch's MapManifestCatalog code projection includes objective nodes and their dependency graph, but not the richer PR #21 YAML Interactions and ObjectivePoints records. The PR #40 MapManifestCompiler compiles Objectives, HazardZones, Resources, ShelterZones, ThreatAbilities, ProtectedVolumes, SurvivorSpawnCandidates and extraction marker IDs; its compiled output does not contain ObjectivePoints or InteractionDefinitions.

Therefore:
- Correcting PR #21 YAML ObjectivePoint rows is necessary but insufficient.
- PR #21 YAML static validation cannot establish that the PR #35/40 code-side compiler has the same point-to-objective/region information.
- Runtime ObjectiveInteractionAdapter cannot safely depend on a compiled point/interaction crosswalk that is absent from the compiled manifest.
- Objective audio must not rely on the YAML point data until a single lossless authoring-to-runtime projection carries those same stable IDs.

The current implementation gate must require a versioned compiled ObjectivePoint/InteractionDefinition collection and strict point-ID, objective-ID, interaction-ID, region-ID, optional/required and extraction-region validations. Include a deterministic crosswalk/hash in MatchContext and use that exact same compiled version for ObjectiveService interaction validation and client audio event selection.

Detailed register: [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]] and [[Production/Ruined Season Audio Production/Threat Runtime Audio Integration and Ability Profile Audit]].

No game source has been patched, no PR review was submitted, and no Studio/compiler test was run during this audit.
