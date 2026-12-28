# 101 - AFTERLIFE Three-Simulation Readiness and Independent Playtester Acceptance Review

**Date:** 2026-12-27  
**Repositories reviewed:** `enginejank-arch/Afterlife` and `enginejank-arch/obsidian-afterlife`  
**Review type:** Static source and design review; simulated engineering/QA/playtester perspectives only.  
**Execution truth:** No Roblox Studio session or Roblox Studio MCP tool is available in this environment. The six live places were not inspected or modified. No code was executed, no tests or human playtests were run, and no visual/audio assets were auditioned. This document is not a claim of implementation completion.

## Executive decision

**NO-GO: AFTERLIFE cannot currently satisfy the independent playtester.** The available evidence describes a substantial design and partial server foundation, not an operational game. A playtester cannot meaningfully score the actual looks, sounds or feel of a build that has not been assembled and run.

The current project policy recorded in the source repository is design/research-only until the readiness gates and owner approvals are complete. This review preserves that boundary: it documents the implementation gap and does not silently promote prototypes or invent missing product IDs, PlaceIds, balance values or assets.

## Simulation 1 — Codex as systems architect

**Question:** Can the experience be assembled safely from the current repository and the stated six-place topology?

**Result: FAIL — architecture is only partially ready.**

Evidence from the current `main` source:
- The repository README identifies a partial server-side multiplayer foundation, not a production V1.
- `default.project.json` maps only the server source tree. There is no integrated client/shared source mapping.
- `MatchPlaceBootstrap.server.lua` constructs backend, arrival, profile-session and monetization services, then starts arrival admission. It does not compose `MatchRuntimeService`, `MatchService`, `RoleService`, `MapLoader`, `ObjectiveService`, or the gameplay dependency graph.
- `MatchRuntimeService.lua` exists but is not started by the current MatchPlace bootstrap.
- `MatchService.lua` and `MapLoader.lua` currently whitelist only `ForgottenValley` and `HollowForest`; the five-map design/catalog and six-place topology are not proven to match this runtime.
- `MapLoader` expects authored `ServerStorage/AfterlifeMaps` models with SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. The required runtime map assets are not present.
- PlaceId configuration still uses zero sentinels; the README states production startup is blocked until real Creator Hub IDs are supplied.
- Persistent profile/transfer/reward contracts still have documented ownership, lease-fencing, ordered-write, outbox, return-ledger and recovery gaps.

**Architectural acceptance conditions**
1. Inspect the actual six place IDs and place hierarchy in Roblox Studio; record which places are published, connected and intended for each responsibility.
2. Resolve the authoritative topology. Do not assume six places means six maps. Reconcile LobbyPlace, shared reserved MatchPlace, any staging/other place, and the five map environments.
3. Compose the full MatchPlace runtime in dependency order, including roster admission, profile readiness, fair role assignment, map load, objective/gameplay services, phase runtime, results, rewards and return.
4. Resolve the current two-map source whitelist against the approved five-map catalog and any actual Studio places.
5. Complete persistence, teleport, partial-arrival, shutdown and recovery ownership before declaring operational readiness.

## Simulation 2 — Codex as implementation and QA engineer

**Question:** Can the codebase currently deliver one complete match without missing services, assets or integration?

**Result: FAIL — several required layers are absent or unintegrated.**

### Existing foundation (static presence is not runtime verification)
- Lobby lifecycle, map voting, transfer/admission and role-history primitives.
- Profile persistence/session and monetization receipt primitives.
- Objective, map-loader, match-phase and reward orchestration modules.
- A MatchRuntimeService module and separate MatchPlace bootstrap.
- The repository reports two recently committed modules, `ObjectiveInteractionAdapter.lua` and `InventoryService.lua`, as unintegrated/untested in the prior baseline. Their presence alone does not complete the gameplay transaction graph.

### Required implementation work

**A. Match lifecycle and platform integration**
- Start and own MatchRuntimeService from MatchPlaceBootstrap.
- Construct all required dependencies with explicit ownership and deterministic startup/shutdown order.
- Supply real LobbyPlaceId/MatchPlaceId and production Creator Hub configuration.
- Finish durable matchmaking, attempt-correlated teleport recovery, partial roster handling, pre-start abort and trusted return-to-lobby flow.
- Implement immutable match results, per-player reward obligations and return ledger.

**B. Core survival gameplay**
- Inventory and item ownership; resource nodes and gathering; recipes/crafting; shelter construction/repair/damage; survivor conditions; trusted world-interaction adapter.
- Combat and damage resolution; Threat/Warden abilities; disaster/environmental hazards; telegraphs and counterplay; individual escape/extraction.
- Server-authoritative validation, idempotency, cooldowns, range/line-of-sight checks and anti-exploit boundaries for every interaction.

**C. Map content**
- Author and integrate all approved map models, not just manifest drafts.
- Compile and validate versioned manifests, objective dependency graphs, resource/shelter regions, interaction registries, spawns and extraction markers.
- Add unique encounter pacing, navigation landmarks, route choices, environmental storytelling and map-specific threat counterplay.
- Confirm that the map count and place topology agree across source, vault and Studio.

**D. Client experience**
- Add client/shared Rojo mappings and bootstraps.
- Implement the 17 specified screens and the server snapshot/intent protocol.
- Complete survivor/threat HUDs, lobby, matchmaking, map vote, inventory, crafting, shelter, objective, threat, extraction, results, progression, store and settings flows.
- Implement keyboard, touch and gamepad parity, camera behavior, responsive layouts, captions, readable state grammar and accessibility.

**E. Progression and economy**
- Implement approved XP, levels, currencies, daily/weekly quests, reward tables and persistence.
- Connect cosmetic inventory/equip ownership and shop flows.
- Keep gameplay power separate from cosmetics.
- Implement the approved earned-currency vs Robux price model only after exact owner-approved catalog, grant and product identifiers exist.
- Complete receipt idempotency, purchase recovery, pass ownership semantics and support/refund operations. Product catalogs are intentionally empty; do not fabricate IDs or grants.

**F. Audio, visuals and animation**
- Produce actual original/licensed assets from the existing visual/audio briefs.
- Integrate the HUD design system and asset pack through client source, not just vault briefs.
- Replace or revise the vault-only AudioController prototype after its static risks are addressed: modern audio routing, deterministic overlapping ducking, privacy-safe threat proximity, finite input validation, polyphony, cleanup and caption/visual equivalents.
- Create and integrate animation rigs/clips, movement state transitions, hit reactions, threat wind-ups/releases, objective interactions, disaster escalation and escape sequences.
- Tune lighting, atmosphere, materials, silhouettes, VFX, particles, post-processing and mobile performance for each map.

**G. Operations and safety**
- Implement approved analytics, feature flags, kill switches, incident/support/refund runbooks, privacy controls and moderation/safety requirements.
- Complete content maturity rating and ensure critical information is never audio-only or color-only.

### Verification required after authorized implementation
The current project directive says no automated test suite or test-first workflow is to be added and reserves human playtesting until a complete, operational, monetized V1 exists. Therefore this review does not claim tests or playtests. When the owner changes that execution boundary, verification still needs to cover service contracts, transfer/recovery, profile concurrency, receipt retries, role fairness, objective progression, map validation, cross-device UI, performance, exploit resistance and complete match outcomes.

## Simulation 3 — Independent playtester: looks, sounds and feel

**Question:** If a player joined now, would the experience feel polished and complete?

**Result: NOT ACCEPTABLE / NOT SCORABLE AS A LIVE BUILD.** There is no verified running build available in this review. The scores below are readiness confidence scores for the evidence currently present, not subjective ratings of an unseen game.

| Dimension | Evidence-based readiness | Reason |
|---|---:|---|
| Looks | 1/10 readiness | HUD and asset briefs exist, but no integrated client, map models, environment art or verified VFX/animation assets. |
| Sounds | 0/10 readiness | AudioController is a vault-only prototype; no integrated audio assets or playback verification. |
| Feel | 1/10 readiness | Some server primitives exist, but no complete client interaction loop, movement/camera feel, combat, threat abilities or playable match. |
| Match completeness | 1/10 readiness | Lobby and transfer foundation exists; the complete match runtime, maps, objectives, escape, results and return loop are not integrated. |
| Production confidence | 0/10 readiness | No Studio inspection, runtime validation, operational PlaceIds or end-to-end evidence. |

These are not player satisfaction scores. A real player score requires a running build and observed play sessions.

### Playtester acceptance rubric for the eventual build

**Looks**
- Distinct, memorable map identity; strong landmark readability and navigation.
- Consistent art direction across lobby, maps, HUD, threats, items and results.
- Clear silhouettes and threat telegraphs at mobile resolution.
- High-quality lighting, materials, VFX and animation without obscuring gameplay.
- Consistent frame pacing and acceptable streaming/performance on low-end devices.

**Sounds**
- Original/licensed ambience and spatial sound with distinct map identities.
- Threat proximity, attack wind-up/release, objective, hazard and extraction cues that are readable but not unfair.
- Dynamic mix that avoids masking dialogue/cues or abruptly restoring ambience during overlapping critical events.
- Captions and visual equivalents for all gameplay-critical audio.
- User controls for volume, categories and reduced-audio accessibility.

**Feel**
- Responsive movement, camera and interaction with consistent interruption/recovery.
- Clear server-confirmed feedback for every action; no fake success while an action is pending.
- Useful teamwork and meaningful resource/shelter decisions.
- Threat abilities feel powerful, legible and counterable rather than arbitrary.
- Fair role assignment and pacing; players cannot choose Survivor or Threat Controller.
- Objectives create pressure and route choices; escaping feels earned and understandable.
- Matchmaking, reconnect/disconnect handling, results, rewards and return are reliable.
- No pay-to-win advantage; progression and cosmetic economy are understandable and fair.

**Playtester pass rule:** no critical blocker in any category; all core loops complete; accessibility and mobile/controller parity accepted; performance acceptable; at least one complete match can be played from lobby entry through results and return without operator intervention. Numeric satisfaction targets must be approved before playtest rather than invented here.

## Priority order to reach the acceptance state

1. **Unblock Studio inspection:** establish the six actual places, IDs, published state and intended roles. This is impossible to verify from the current session.
2. **Resolve architecture/topology:** one authoritative place map, five-map catalog, bootstrap boundaries and deployment plan.
3. **Close P0 persistence and match lifecycle:** profile lease fencing, ordered persistence, durable matchmaking/transfer recovery, roster-loss abort, immutable results, reward outbox and return ledger.
4. **Complete server gameplay:** inventory/resources/crafting/shelters/survivor state/combat/threat/hazards/escape and trusted interaction.
5. **Build and validate all map environments:** authored models, compiled manifests, objective/resource/shelter/extraction content and encounter beats.
6. **Implement client/shared experience:** bootstraps, remote protocol, 17 screens, HUD, input, camera, animation and accessibility.
7. **Create and integrate art/audio/VFX:** approved original assets, soundscape, cue/caption system, animation and polish.
8. **Implement progression/economy/monetization:** approved rules, catalog, receipts, cosmetic ownership and support/recovery.
9. **Complete operations/safety/compliance:** analytics, kill switches, privacy, incident response and content maturity.
10. **Only after owner authorization:** execute the agreed verification plan and open human playtesting when the V1 gate is met.

## Decision record

- **Implementation now:** blocked by unavailable Roblox Studio MCP/live place access and the repository's recorded design-only execution boundary. This review does not claim that implementation occurred.
- **GitHub:** this review is recorded on a dedicated feature branch; it is not merged into `main`.
- **Obsidian vault:** mirror this document under `Vault/Research` on the matching feature branch so the project record and source repository stay aligned.
- **Playtest:** not approved/eligible yet. The independent playtester simulation fails on missing runnable content, not on subjective dislike.
- **Next hard dependency:** obtain actual six-place Studio inspection and reconcile the topology before writing place-specific bootstrap/configuration code.

**Final verdict:** The project has useful specifications and partial server infrastructure, but it is not close enough to a playable, polished V1 to pass the independent playtester today. The largest remaining work is runtime composition, gameplay systems, map assets, the entire client experience, audiovisual production, progression/economy, and operational verification.
