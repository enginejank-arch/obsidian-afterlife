# Ruined Season — P2 Cross-Modal Asset Dependency and Production Matrix

**Date:** 26 December 2026  
**Status:** Production dependency design; proposed, owner approval pending  
**Authority:** Creative Production & Code Index, V-01–V-08, A-01–A-04, MOD-001–MOD-009, W1 animation matrix, HUD/UI systems and map/content contracts  
**Execution boundary:** Vault-only design. No binary assets, Roblox instances, rigs, meshes, textures, audio files, source code, tests or Studio/runtime execution.

## 1. Purpose

This matrix connects authoritative gameplay events to the visual, model, animation, VFX, audio, HUD and accessibility assets required to communicate them. It prevents assets from being produced as disconnected decoration and prevents presentation from becoming gameplay authority.

Reuse existing IDs and canonical registries:
- Visual/product specs: V-01–V-08.
- Audio/product specs: A-01–A-04.
- Model catalog: MOD-001–MOD-009.
- Animation timing/transition studies: W1-FV-01, W1-HF-01/02, W1-SV-01, W1-OB-01, W1-EX-01.
- HUD concepts: HUD-01–HUD-62.
- Audio cue naming: next available AUD-CUE-### from the canonical registry.
- UI screen identities: Research/95's 17-screen list.

No new production IDs are assigned here. W1 labels are specification references, not imported Roblox animation IDs.

## 2. Cross-modal dependency matrix

| Gameplay event/state | Authoritative owner and identity | Model/visual dependencies | Animation/VFX dependencies | Audio/HUD/accessibility dependencies |
|---|---|---|---|---|
| Map load and mode identity | MapLoader + MapId/MapVersion | MOD-001 Forgotten Valley landmark kit; MOD-002 Hollow Forest canopy/outpost; V-01 | Ambient motion only after map context is ready | A-02 sonic identity; lobby/loading screen; map name/route overview |
| Threat role reveal | RoleService + role revision | MOD-003 Warden silhouette; survivor identity modules; V-02 | Role reveal/idle pose; no ability state inferred | Role reveal screen; captions/visual state; no hidden roster data |
| Threat ability wind-up | ThreatService + AbilityRequestId/EffectId | V-03 telegraph grammar; map-specific hazard/creature silhouette | W1-HF-01/02 Warden lunge/sweep; W1-FV-01 disaster warning; ability-specific VFX | A-01 threat warning; HUD-04; visual direction/shape/text equivalent |
| Environmental hazard active | MapHazardService + HazardId/MapVersion | MOD-007 environment/story cluster; MOD-008 route framing; hazard state visuals | W1-FV-01 bounded environmental motion; effect visuals only | A-01/A-02; HUD hazard forecast/phase; captions and low-effects mode |
| Character damage/status | CombatService + EffectId | Character condition variants; MOD-003 silhouette remains readable | W1-SV-01 survivor condition locomotion; restrained impact VFX | A-01/A-04 feedback; HUD participant state; no forced camera shake |
| Shelter damage/repair | ShelterService + StructureId/StructureRevision | MOD-004 shelter kit; material/damage-state library | Repair/impact transitions; no animation marker commits damage | A-03/A-04; HUD shelter explanation and repair status |
| Resource collection | ResourceService + CollectionOperationId/NodeGeneration | MOD-005 resource node/pickup kit | W1-OB-01 interaction state; pickup/collection VFX | A-03/A-04; inventory/resource HUD; Pending/Rejected status receipt |
| Crafting | CraftingService + CraftOperationId/RecipeVersion | MOD-006 objective/buildable prop family; station model | W1-OB-01; craft animation is presentation only | A-04 accepted/pending/complete cue; inventory/crafting screen; no success cue before commit |
| Shelter placement | ShelterService + PlacementRequestId/ReservationId | MOD-004 structure kit and approved placement silhouette | Placement preview/commit transition; VFX only after structure commit | A-04; shelter preview/commit HUD; accessibility target and obstruction feedback |
| Objective progress | ObjectiveService + ObjectiveId/DomainRevision | MOD-006 objective props; map landmark assets | W1-OB-01 interaction state | A-04; objective board/HUD; dependency/failure text |
| Individual escape | EscapeCoordinator + EscapeOperationId; SurvivorStateService ParticipantRevision | MOD-008 route framing; extraction marker; role silhouette | W1-EX-01 individual escape interaction | A-01/A-04; extraction-ready + personal escaped state; caption/visual equivalent |
| Participant down/revive (conditional) | CombatService + SurvivorStateService + ReviveOperationId | Character condition model only if approved | W1-SV-01 conditional state family | HUD condition/rescue; A-04; disabled if downed/revive policy not approved |
| Match finalization | MatchService + ResultId/ResultFingerprint | V-05 phase transitions; V-08 results/reward presentation | Result transition; no animation decides winner | A-04; results screen; participant outcomes separately shown |
| Reward delivery | MatchResultsRepository GrantId/PayloadFingerprint + PlayerDataService profile revision | Cosmetic preview only after grant applied | Reward reveal is presentation only | HUD-06/reward screen; Earned/PlanDurable/Saving/Applied/Pending distinction |
| Return to hub | MatchResultsRepository ReturnId/ReturnAttemptId | Lobby/social space V-07 | Return transition after authoritative destination confirmation | Return/reconnect screen; Pending/Arrived state; no false success |

## 3. Cross-modal cue contract

Every critical cue uses one semantic event identity across:
- server event/state;
- animation state;
- VFX/material state;
- audio cue ID;
- caption/localized text;
- HUD/visual equivalent;
- telemetry event.

The event ID is not an asset ID. Each asset reference points to the event and version. The cue contract defines:
- meaning and player action it supports;
- authoritative source and revision;
- priority and lifetime;
- map/role/device applicability;
- audio-off/reduced-motion alternative;
- privacy classification;
- failure/fallback behavior;
- asset lifecycle status.

A visual/audio/animation asset cannot signal success before the server owner commits the corresponding operation.

## 4. Map-specific production mapping

### The Forgotten Valley
- MOD-001 skyline/landmark kit → V-01 → A-02 map identity.
- DisasterController hazard IDs FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK → V-03 + W1-FV-01 + A-01 + HUD-04.
- Objective IDs FV_RESTORE_POWER, FV_RESTORE_COMMS, FV_CLEAR_EVAC_ROUTE, FV_STAGE_EVACUATION, FV_FINAL_EVAC → MOD-006 + W1-OB-01 + V-04 + A-04.
- Shelter zones FV_SHELTER_RESIDENTIAL/HIGH_GROUND → MOD-004 + ShelterService state grammar.
- Individual extraction marker FV_EXTRACTION_MARKER_01 → W1-EX-01 + V-04/HUD escape state + A-04.

### The Hollow Forest
- MOD-002 canopy/outpost kit → V-01 → A-02 map identity.
- Warden abilities HF_SCENT_TRACE, HF_POUNCE, HF_ROOT_SNARE, HF_ECHO_HOWL, HF_SHADOW_STEP → V-02/V-03 + W1-HF-01/02 + A-01 + HUD threat awareness.
- Objective IDs HF_DISCOVER_ACCESS, HF_RESTORE_FACILITY, HF_PREPARE_EXTRACTION, HF_ACTIVATE_EXTRACTION, HF_FINAL_ESCAPE → MOD-006 + W1-OB-01 + V-04 + A-04.
- Shelter zones HF_SHELTER_FOREST_EDGE/CLEARING → MOD-004 + ShelterService state grammar.
- Individual extraction marker HF_EXTRACTION_MARKER_01 → W1-EX-01 + HUD escape state + A-04.

## 5. Production gates by dependency

1. Gameplay state/API contract approved.
2. Map manifest/catalog reference approved and versioned.
3. Event/cue contract approved with accessibility equivalent.
4. Model/rig/material brief approved.
5. Animation state/interruption/replication brief approved.
6. Audio cue/source/priority/caption brief approved.
7. HUD/UI state mapping approved.
8. Performance/mobile/streaming budget approved.
9. Original/licensed provenance recorded.
10. Prototype review and owner approval.
11. Integration under separate authorization.
12. Verification/release evidence under separately authorized phase.

Do not produce a final asset before its gameplay state and map/content dependency are stable. Do not mark a prototype integrated or verified without source/runtime evidence.

## 6. Current registry state

- V-01–V-08 and A-01–A-04 are product/specification concepts, not integrated assets.
- MOD-001–MOD-009 are written model-family briefs, not meshes.
- W1-FV/HF/SV/OB/EX are animation specification references; rig and asset IDs remain TBD.
- Animation Prototype Pack 001 contains editable vector studies, not Roblox animation clips.
- AudioController prototype is Vault-only; sound IDs are zero placeholders; static lifecycle/accessibility issues remain.
- HUD-01–HUD-62 are design concepts; no client HUD source exists.
- Source repo has no src/client/src/shared, authored map templates or binary map assets.

## 7. Future ideas

- Asset dependency graph generated from MapManifestCompiler and service contracts.
- Cross-modal cue linter that blocks a critical threat ability without visual/audio/caption/HUD parity.
- Asset version manifest bound to MapVersion/ContentRevision/AbilityCatalogVersion.
- Model/LOD/texture budget validator by device tier.
- Animation interruption preview with authoritative state overlay.
- Audio privacy/fatigue and ducking timeline review.
- Post-match asset/event provenance packet for support and rollback.

## 8. Owner decisions still open

- Approve which asset families enter production first.
- Final rigs, character proportions and role roster.
- Final map geometry, dimensions, coordinates and marker hierarchy.
- Device tiers, polygon/texture/animation/audio budgets.
- Exact ability timing, damage/effect values and critical cue list.
- Audio provenance/licensing and localization scope.
- Whether conditional downed/revive animations are needed.
- Cosmetic asset scope and monetization approval.

## 9. Status

- [x] Existing IDs and registries reused; no duplicate IDs created.
- [x] Gameplay state → model/visual/animation/VFX/audio/HUD dependency matrix created.
- [x] Map-specific dependencies mapped to current candidate IDs.
- [x] Cross-modal cue and accessibility parity contract defined.
- [x] Asset lifecycle and source/production boundary preserved.
- [ ] Owner approval of production families and device budgets.
- [ ] Final content/catalog values and map assets approved.
- [ ] Binary assets/rigs/audio/animations created under separate authorization.
- [ ] Source integration and verification separately authorized.

No binary assets, source code, tests or uploads were created.


## Presentation synchronization and asset loading addendum — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

Extend the cross-modal asset contract with a shared CueId/EventId, audience/visibility class, authoritative source event, localization key, caption/visual equivalent, audio graph/asset, animation marker/track, VFX, expiry/cancel policy and reduced-motion/low-effects alternative. Keep gameplay authority on the server. Asset loading is staged: critical first-spawn/UI assets only, optional shop/profile previews on demand, explicit failed-asset fallback and no blocking of client input.


## EventId-to-CueId source contract — 27 December 2026

See [[../API Contracts/Match Event and Presentation Delivery - API Contract]] and [[../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

The matrix now depends on a formal three-layer boundary: committed server-only DomainEvent; safe per-recipient MatchNotification projection; persistent MatchSnapshot. Bind one EventId to one committed occurrence and one or more role-filtered CueIds. Include MatchId, MapVersion, PhaseRevision and aggregate DomainRevision where applicable. Each CueId resolves to existing HUD/caption/audio/animation/VFX registries and reduced-effects treatment; do not invent new CueIds in the event contract. Required cross-domain consumers use idempotent outbox delivery; transient client cues are not durable outbox entries.
