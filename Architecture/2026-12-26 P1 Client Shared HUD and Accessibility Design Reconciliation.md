# Ruined Season — P1 Client, Shared Protocol, HUD and Accessibility Design Reconciliation

**Date:** 26 December 2026  
**Status:** Client design synthesis; proposed, owner approval pending  
**Execution boundary:** Vault design/documentation only. No client/shared source implementation, tests, Studio/runtime execution, generated assets or playtesting.

## 1. Current source truth

The source repository is recorded as having no src/client or src/shared tree, no ClientBootstrap, and no integrated client UI/input/camera/audio/animation system. The Vault has extensive client architecture, 17 screen specifications, HUD systems and additional HUD concept packs. These are design artifacts, not source implementation.

The vault-only AudioController prototype is not in the game source repo or Rojo mappings. Its sound IDs remain zero placeholders; its static review records lifecycle, privacy, audio-object compatibility and accessibility work before promotion. It is not tested or runtime-verified.

## 2. Governing client/server contract

The client is a presentation and intent layer, never a second gameplay authority.

- Every screen renders sanitized server-authoritative snapshots bound to MatchId, MapVersion and the relevant revision.
- Client state may own navigation, local input, accessibility preferences, local animation and cached safe snapshots.
- Client submits bounded intent only. Server derives Player identity, role, phase, map version, range/LOS, cost, progress, damage and success.
- Every mutation uses one stable operation identity. A retry of Pending reuses the same identity and semantic payload.
- Accepted, Pending, Rejected, Conflict, Unavailable and completed states remain visually distinct.
- A button press, local animation, predicted effect or TeleportAsync invocation never means the gameplay action succeeded.
- Never expose profile leases, reserved-server credentials, private keys, hidden threat positions or server-only objective conditions.

## 3. Shared protocol requirements

Before client screens can be integrated, define a versioned shared protocol for:
- snapshot envelopes with schema version, MatchId, MapVersion, PhaseRevision and domain revision;
- server-pushed authoritative state updates and bounded client intent requests;
- request correlation IDs separated from server-generated OperationIds;
- stable reason codes and typed result statuses;
- stale snapshot handling and reconnect resynchronization;
- privacy classification for every field;
- capability/version negotiation and compatibility behavior.

A client request ID is correlation only. It is not proof of authority or a canonical transaction identity. The server must derive the exact Player/UserId and generate the mutation identity.

## 4. Screen-by-screen experience map

Continue Research/95's existing 17-screen specification; do not create duplicate screen IDs.

1. Lobby/party — roster, ready state, map vote, queue and transfer recovery.
2. Match loading/admission — AdmissionPending/Admitted, ProfileLoading/Ready, roster barrier and map loading; never show Active before server commit.
3. Role reveal — final server role assignment revision; no client role selection or hidden information leak.
4. Active HUD — phase, role, participant state, objective, contextual prompt and actionable threat warning.
5. Objective board — objective graph version, dependencies, unlocked/active/completed/failed and extraction readiness only.
6. Inventory — authoritative InventoryRevision, item definitions and pending operation states; no client-side item decrement.
7. Crafting — recipe preview, confirmation, server CommitCraft and resolved result; BeginCraft never consumes.
8. Shelter placement — map/zone/footprint legality, BuildableKit and reservation; preview is not placement success.
9. Threat controls — approved role ability catalog, resource/cooldown and effect status; client aim is only a hint.
10. Pings/team communication — server-authorized contextual pings with shape/icon/label and optional captioned audio.
11. Downed/revive — only if approved by the gameplay contract; do not invent timers or mechanics.
12. Final objective/extraction — extraction readiness plus each player's own SurvivorState; teammate escape does not change this player's state.
13. Results — immutable finalized result and participant-complete outcomes.
14. Reward delivery — Earned/PlanDurable/Saving/Applied/Pending/Conflict as supported by the authoritative ledger; pending persists across return/rejoin.
15. Return — ReturnId, attempt ID and per-player destination/arrival state.
16. Recovery overlay — sanitized reason code and same OperationId status for DataStore, transfer, reconnect and return uncertainty.
17. Settings/accessibility — text/UI scale, contrast, captions, reduced motion/shake, low effects, independent audio and input remapping.

## 5. HUD system and hierarchy

The HUD should act as a quiet field instrument. The world carries atmosphere; the interface carries certainty.

Live-match information priority:
1. Immediate actionable threat telegraph.
2. Current role and role-relevant state.
3. Current objective and next valid interaction.
4. Teammate condition/cooperation signals.
5. Match phase/world state.
6. Secondary inventory/status panels.

Persistent UI remains quiet; progressive disclosure reveals details only when actionable. One element should demand dominant attention at a time. No neon cockpit, excessive glow, decorative motion, full-screen notification stacks or hidden-state locator panels.

Shared state grammar:
- Available/ready;
- selected/focused;
- in progress;
- pending/unknown;
- rejected/blocked;
- completed/confirmed;
- unavailable/stale.

Every state includes shape/icon/text; color alone is never sufficient. Pending must never be styled as success.

Existing canonical HUD concepts remain:
- HUD-01 Survivor Field HUD.
- HUD-02 Threat Controller Command HUD.
- HUD-03 Contextual Interaction Reticle.
- HUD-04 Threat and Phase Awareness HUD.
- HUD-05 Team and Rescue HUD.
- HUD-06 Results and Reward Clarity HUD.

The larger HUD-07+ concept library extends lobby readiness, loading, objective dependencies, hazard forecasting, noise/exposure, route memory, inventory clarity, match closure and recovery. Reuse its existing IDs and promote concepts only after the authoritative state contract exists.

## 6. Cross-device and accessibility

All devices use the same semantic action meaning. Presentation changes with PreferredInput and screen space.

Required design support:
- keyboard/mouse, gamepad and touch;
- dynamic input switching and orientation changes;
- safe-area-aware layouts and generous touch targets;
- focus navigation and readable labels;
- text/UI scale and contrast controls;
- captions and visual equivalents for critical audio cues;
- reduced motion/camera shake and low-effects mode;
- independent audio levels and mono/low-volume comprehension;
- no critical meaning dependent solely on color, stereo position, vibration, audio or animation.

Exact target sizes, contrast ratios, font sizes and localization list remain unassigned until approved production/accessibility requirements define them.

## 7. Audio, animation and visual integration

- Visual telegraph, semantic audio cue, caption and HUD state share one event/cue ID.
- Audio and animation are driven by server-confirmed snapshots/events, not local guesses or animation markers.
- Animation communicates anticipation, active effect, outcome and recovery; it never owns gameplay success.
- No mandatory camera shake, strobing, rapid full-screen flash or loud transient peak.
- Audio-muted/reduced-effects users receive equivalent critical information.
- Threat proximity must be privacy-safe; never send exact hidden survivor/threat coordinates merely to drive audio attenuation.
- Before AudioController promotion: reconcile current Roblox audio-object guidance, bus ownership, independent volume/mute, deterministic ducking, cue IDs, caption/visual equivalents, cleanup cancellation and missing-asset behavior.
- Keep audio asset IDs unset until original/licensed assets are approved.

## 8. UI asset and state requirements

Every component needs:
- source snapshot field and revision;
- accepted/pending/rejected/unavailable/stale visuals;
- keyboard/gamepad/touch prompt variants;
- accessibility and localization behavior;
- privacy/fairness boundary;
- performance budget and asset dependencies;
- owner decision state and evidence status.

Required visual families include objective types/states, role/threat silhouettes, participant states, resource/buildable items, interaction affordances, telegraph stages, extraction/return states, result/reward ledger and accessibility focus/disabled states.

## 9. Analytics and UX research

Use the existing HUD/UI measurement plan. Events should distinguish presentation from server outcome:
- hud_viewed;
- objective_prompt_shown;
- interaction_attempted;
- interaction_resolved;
- ability_state_presented;
- hud_accessibility_setting_changed;
- result_reward_state_presented.

Instrument server outcomes with stable operation/event IDs, reason code, latency, map/content version and input type. Do not infer retention from HUD impressions, public CCU, visits, favorites or creator views. D1/D7/D30 require actual cohort definitions and private telemetry.

## 10. Future ideas register

- Shared semantic state-token library for UI, captions, audio and animation.
- Screen-state matrix generated from API contracts.
- Recovery/status component that safely resumes the original operation without creating a new ID.
- Threat telegraph timeline preview connecting ability definition, animation, sound, captions and HUD.
- HUD layout profiles by device and safe area.
- Privacy linter that blocks hidden-state fields from client snapshots.
- Accessibility parity checklist attached to every new ability/objective.
- Localization expansion checker for text and screen-reader labels.

## 11. Next ordered work

1. P1 monetization/progression and analytics/privacy/operations design reconciliation.
2. P2 animation/model/audio/VFX asset specification and production registries.
3. P2 release readiness and human-playtest entry gates.

## 12. Status

- [x] Source client/shared absence recorded.
- [x] Existing 17-screen UX and HUD systems consolidated.
- [x] Snapshot/intent protocol and privacy boundary recorded.
- [x] Cross-device/accessibility and state-feedback rules recorded.
- [x] AudioController static blockers preserved.
- [x] Future ideas registered.
- [ ] Owner approval of screen flow and information hierarchy.
- [ ] Shared remote protocol contract finalized.
- [ ] Client/shared source tree separately authorized.
- [ ] Assets and prototypes separately authorized.
- [ ] Verification separately authorized.

**No client/shared source, tests, Studio/runtime execution, generated assets or playtests were created or performed.**


## Exact remote envelope and screen-state follow-on

See [[2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] and [[../API Contracts/Match Client and Remote Protocol - API Contract]]. RequestId is client correlation; OperationId is server-generated mutation identity. Accepted is not success, Pending/Unavailable reuse the same identity, and every snapshot/notification is bound to MatchId/MapVersion/domain revision. Research/95's 17 screen dependencies remain the canonical screen set.


## Exact remote protocol cross-reference

The client UI/HUD design depends on [[2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] and the updated [[../API Contracts/Match Client and Remote Protocol - API Contract]]. Use its RequestId/OperationId and status semantics across all screens; do not create screen-specific alternate request identity or success behavior.


## Cross-modal presentation, camera and localization research — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

Critical audio must have caption/HUD/visual equivalents; the same semantic cue identity drives every presentation channel. Camera shake/FOV impulses, animation transitions and UI tweens must respect reduced motion. Camera ownership and respawn restoration must be centralized. All labels, captions and transaction text must accommodate PreferredTextSize, long translated strings and supported RTL languages. Translator acquisition must not block bootstrap.
