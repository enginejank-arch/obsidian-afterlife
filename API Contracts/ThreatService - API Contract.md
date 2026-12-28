# Ruined Season — ThreatService API Contract

**Version:** 1.0  
**Status:** Proposed contract — implementation pending  
**System:** Match Gameplay / Asymmetric Threat  
**Dependencies:** Match context, RoleService, MapLoader, Config, Clock, approved ability definitions

## 1. Purpose and ownership

ThreatService owns the active threat player's map-specific ability state, cooldowns, targeting validation, effect orchestration and threat-side match events.

RoleService owns player role assignment. MatchService owns match phases and victory resolution. ThreatService must never select the threat, change a player's role, award persistent currency, or declare the winner.

## 2. Supported archetypes

- The Forgotten Valley: DisasterController — controls approved environmental disaster systems and escalation abilities.
- The Hollow Forest: Warden — controls a physical monster archetype with movement/attack/ability systems.

The archetypes share the ThreatService lifecycle and security boundary but use separate versioned ability registries. A map cannot load an ability from the other archetype unless explicitly registered and approved.

## 3. Ability definition schema

Each ability definition contains AbilityId, ArchetypeId, DefinitionVersion, DisplayNameKey, DescriptionKey, InputActionKey, CooldownProfile, ActivationPhaseAllowlist, TargetingMode, RangeProfile, ResourceCost, TelegraphProfile, EffectDefinitionId, AnimationProfileId, AudioProfileId, VfxProfileId and optional accessibility settings.

Numeric damage, cooldowns, movement values, range and resource costs remain balance data and are not invented in this contract.

## 4. Server authority and activation

Conceptual operation: RequestAbility(player, abilityId, requestId, clientAimData).

The server validates:
- Player is connected and admitted to this MatchId.
- RoleService confirms this player is the finalized threat.
- Selected map and threat archetype match the ability registry.
- MatchService phase permits activation.
- Ability is unlocked/configured and off cooldown.
- Resource cost and server-owned threat state permit activation.
- Target, raycast, line-of-sight, range and collision are validated server-side.
- RequestId is not a duplicate or stale replay.

Client aim data is a hint for input direction only. The server calculates authoritative targets, hit results, effects and cooldowns. Client-reported hits, damage, status effects or cooldown completion are never authoritative.

## 5. Telegraph and fairness contract

Every high-impact ability must have a readable warning contract:
- Affected area or target warning.
- Telegraph start and end events.
- Consistent audio/visual language.
- Mobile-readable cues and accessibility alternatives.
- Defined counterplay window where the design requires one.
- No hidden unavoidable effect unless explicitly approved by the game design.

Threat cosmetics must preserve hitbox/silhouette readability. Audio/VFX intensity must respect player accessibility settings where feasible.

## 6. Map-specific integration

DisasterController may request approved hazard activation, weather/intensity changes, infrastructure pressure and environmental events through dedicated server-owned map systems. It does not directly mutate map templates or bypass MapLoader ownership.

Warden may request approved movement/combat/ability effects through the validated character and effect systems. It does not directly set survivor outcomes or bypass server combat validation.

Both archetypes receive phase changes from MatchService. Escalation modifies only versioned configuration and cannot rewrite committed objective/reward state.

## 7. API proposal

- ThreatService.new(dependencies)
- Initialize(matchContext, mapContext, roleAssignments)
- GetArchetype(matchId)
- GetAbilitySnapshot(player)
- RequestAbility(player, abilityId, requestId, clientAimData)
- CancelAbility(player, abilityId, requestId, reason)
- ApplyMatchPhase(matchId, phase, phaseRevision)
- GetReadiness(matchId)
- GetThreatSnapshot(matchId)
- DestroyMatch(matchId, reason)
- Destroy()

All client-facing snapshots are sanitized copies. Return tuples and stable reason codes must be finalized before implementation.

## 8. Events and integration

Publish immutable events for AbilityRequested, AbilityRejected, AbilityTelegraphed, AbilityActivated, AbilityResolved and CooldownStarted. Payloads include MatchId, UserId, AbilityId, request ID, phase revision and server timestamp.

Map-specific effect services own the actual environmental or character effect. ObjectiveService may consume validated threat events through its public API. MatchService evaluates any terminal condition from authoritative service state.

## 9. Failure and recovery

A duplicate request returns the original result. A stale phase revision is rejected. If activation outcome becomes uncertain after a possible effect commit, reconcile using the request ID; never apply a second effect because a response timed out. On player departure, MatchService owns the match-level policy while ThreatService releases or freezes that player's ability state.

## 10. Security and performance

- Never trust client damage, hit claims, target UserIds, cooldowns or ability state.
- Validate every remote payload and rate-limit requests.
- Bound active effects, projectiles, hazard updates and replication.
- Prefer server-authoritative effect summaries over replicating internal simulation state.
- Separate cosmetic presentation from gameplay hitboxes.
- Ensure all effects are scoped to MatchId and cleaned on abort/end.

## 11. Future verification requirements

When later authorized: survivor calling threat abilities, wrong-map ability, phase bypass, cooldown replay, duplicate request, forged target, invalid range, occlusion, disconnect during activation, server restart/recovery, overlapping effects, mobile telegraph readability, accessibility cue parity and match cleanup.

No testing or implementation was performed.

## 12. Future ideas register

- Shared threat mastery progression with cosmetic-only rewards.
- Ability telegraph grammar that makes danger readable without revealing hidden strategic information.
- Weather/disaster director profiles for Forgotten Valley.
- Warden sensory modes with counterplay and clear audio signatures.
- Spectator-safe ability timeline.
- Per-device VFX quality profiles.
- Ability authoring schema that validates cooldown, telegraph, animation, audio and effect references together.

## 13. Status

- [x] RoleService/ThreatService ownership split documented.
- [x] Two archetype boundary documented.
- [x] Server-authoritative activation contract proposed.
- [x] Telegraph, accessibility and performance requirements recorded.
- [ ] DisasterController ability catalog authored.
- [ ] Warden ability catalog authored.
- [ ] Combat/effect service dependency contracts reconciled.
- [ ] Balance values approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

Ruined Season — The threat is powerful, readable and answerable.


---

## Map-specific ability catalog proposal — revision 1.1

This is a first content catalog proposal, not an approved balance sheet. Ability IDs are stable candidates; numeric costs, cooldowns, durations, ranges, damage, charges and asset references remain unapproved.

### Shared ability contract

Every ability definition must include:
- AbilityId, ArchetypeId, DefinitionVersion and CatalogVersion.
- DisplayNameKey, DescriptionKey and InputActionKey.
- Activation phase allowlist and role requirement.
- Targeting mode, server range/occlusion profile and affected region constraints.
- Threat resource cost, cooldown profile and concurrency limit.
- Telegraph profile: wind-up, active window, end cue and recovery.
- Counterplay actions and expected survivor information.
- EffectDefinitionId, AnimationProfileId, AudioProfileId, VfxProfileId.
- Accessibility equivalent cues, mobile readability and low-effects behavior.
- Spawn/extraction/objective exclusion tags.
- Cleanup behavior and immutable event schema.

A request is not an activation. Server validation and cost reservation happen before any effect. An effect request ID is stable across retries. If effect outcome is uncertain, query the same request and never apply the effect twice.

### The Forgotten Valley — DisasterController catalog candidates

| AbilityId | Function | Telegraph | Survivor counterplay |
|---|---|---|---|
| FV_PRESSURE_FRONT | Shift a bounded storm-pressure region, increasing environmental difficulty without directly deciding the match | Forecast band, wind direction cue, rising environmental audio | Relocate, use cover, choose an alternate route |
| FV_FLASH_FLOOD | Temporarily make one approved low-lying route hazardous | Visible waterline/flow direction and warning interval | Move to marked high ground, use an approved flood barrier or alternate path |
| FV_GRID_BLACKOUT | Temporarily interrupt a bounded electrical region | Transformer hum, light flicker and clear blackout warning | Use backup lighting, restore a secondary circuit or complete a recovery interaction |
| FV_STRUCTURAL_SHOCK | Create a localized debris/collapse threat in an eligible zone | Structural creak, falling-dust cue and marked danger area | Evacuate the area, reinforce/avoid the structure, use alternate route |

Constraints:
- A hazard cannot permanently remove every path to a required objective or extraction.
- A blackout cannot permanently disable the only power/communications recovery path.
- No instant global damage or unavoidable map-wide wipe.
- The threat receives aggregate activity/pressure cues, not exact hidden survivor positions.
- Hazards must respect spawn protection, objective interaction protection and extraction grace rules.
- Environmental changes are bounded, versioned and reversible.

### The Hollow Forest — Warden catalog candidates

| AbilityId | Function | Telegraph | Survivor counterplay |
|---|---|---|---|
| HF_SCENT_TRACE | Briefly identify a broad recent-trail sector, never a permanent exact player marker | Audible inhale and directional sensory pulse | Break line/route predictability, use decoy/noise diversion or change elevation |
| HF_POUNCE | Short committed gap-close attack with a bounded recovery window | Low stance, directional audio and clear launch tell | Side-step, use hard cover or bait the recovery |
| HF_ROOT_SNARE | Place a visible, limited trap in an eligible region | Ground disturbance and discoverable trap cue | Spot, disarm, route around or trigger from safe distance |
| HF_ECHO_HOWL | Reveal a rough activity sector from recent noise, not exact positions | Audible wind-up and survivor-facing direction cue | Pause noisy actions, create a decoy sound or reposition |
| HF_SHADOW_STEP | Brief reposition/concealment with no attack during the concealment window | Distinct audio signature and environmental distortion | Track cue direction, hold a defensive route and punish the visible recovery |

Constraints:
- No permanent exact-location wallhack.
- Concealment ends before an attack can deal damage; attack wind-up remains readable.
- Traps cannot be placed inside protected spawn/extraction/objective interaction volumes.
- Survivor counterplay cannot require voice chat or a specific paid item.
- Warden silhouette, hitbox and attack tells remain consistent across cosmetics and quality settings.

### Resource and escalation policy

- Use a bounded threat resource budget with visible activation feedback and no hidden unlimited spam.
- Threat resource generation must not increase without bound from repeated survivor mistakes or spawn camping.
- Escalation may unlock a broader ability option or environmental intensity, but it must not silently remove counterplay windows.
- Ability concurrency and overlap rules must be explicit: two control effects cannot stack into a permanent stun/slow lock.
- Cooldowns begin at a documented lifecycle point (accepted activation vs completed effect); this must be consistent across both archetypes.
- An ability is not monetized for competitive advantage. Cosmetics may change presentation only.

### Survivor-side system dependencies

The catalog requires:
- trusted interaction adapter and server-authoritative character state;
- MapHazardService for DisasterController;
- character movement/combat/effect adapter for Warden;
- audio/VFX telegraph registry with accessibility equivalents;
- shelter/environment resistance query where relevant;
- MatchService phase/revision and map-version binding.

No ability should be implemented as direct mutation of ObjectiveService, InventoryService, MapLoader or MatchService private state.


---

## Combat/effect integration and exact request tuples — proposed revision 1.1

RequestAbility(player, abilityId, clientRequestId, clientAimHint) returns status, abilityRequestSnapshotOrNil, serverAbilityRequestIdOrReason. GetAbilityRequestStatus(matchId, abilityRequestId) returns status, originalAbilityResultOrNil, reason. The server generates AbilityRequestId and EffectId; clientRequestId is correlation only.

ThreatService owns ability eligibility, cooldown/resource reservation, telegraph lifecycle and orchestration. It does not directly change health, survivor state, shelter health or objective completion. Effect routing:
- player damage/status -> CombatService;
- shelter damage -> ShelterService;
- objective pressure/availability -> ObjectiveService through an authorized adapter;
- map hazards/lighting/weather -> MapHazardService.

Every effect has a stable ID and canonical fingerprint. Same ID/same payload returns original result; changed payload conflicts. Client aim is a hint only; server derives target, range, occlusion, phase and effect outcome.

The five Hollow Forest and four Forgotten Valley ability candidates in the catalog remain proposed content IDs; numeric costs, ranges, durations, cooldowns and asset references are unapproved.


---

## Exact ability/effect orchestration and domain routing — proposed revision 1.2 — 2026-12-26

Source Research/90 consolidates the effect boundary:
- ThreatService owns authorization, cooldown/resource reservation, telegraph lifecycle and effect orchestration.
- Character health/status/knockback -> CombatService.
- Participant states -> SurvivorStateService.
- Structure health -> ShelterService.ApplyStructureDamage(structureId, effectEnvelope).
- Environmental hazards/water/lighting/weather -> proposed MapHazardService.ApplyHazard.
- Objective graph -> ObjectiveService only; threat cannot directly complete objectives.
- Individual extraction -> EscapeCoordinator.

RequestAbility(player, abilityId, clientRequestId, clientAimHint) -> status, abilityRequestSnapshotOrNil, serverAbilityRequestIdOrReason. Server creates AbilityRequestId/EffectId and derives target/region; client aim is a hint only. Ability lifecycle is Requested -> Validated -> ResourceReserved -> Telegraphing -> EffectCommitted -> Applied/Rejected/Expired/RecoveryPending. All values/cooldowns/ranges remain unapproved.

No MapHazardService source or implementation exists.


---

## Environmental state owner clarification — proposed revision 1.3

MapHazardService is the canonical owner for environmental state (weather, water, temporary route hazards, power/lighting and cleanup). ThreatService orchestrates an ability and calls MapHazardService.ApplyHazard with a versioned/fingerprinted effect envelope. Do not create a second adapter that owns environmental state. A thin translation adapter is permitted only if it does not retain competing hazard state.


---

## Canonical ability request tuple and effect lifecycle — proposed revision 1.4

**Status:** Proposed; owner approval pending.

RequestAbility(player, abilityId, clientRequestId, clientAimHint) -> status, abilityRequestSnapshotOrNil, reason. The snapshot contains server-generated AbilityRequestId and EffectId; the third tuple field is always reason/nil, not a server ID/reason union.

GetAbilityRequestStatus(matchId, abilityRequestId) -> status, originalAbilityResultOrNil, reason.

Shared statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable. ClientAimHint is a hint only; server resolves target/region/range/LOS. Pending/Unavailable preserves ability resource reservation and reconciles the same EffectId. A duplicate effect cannot charge or apply twice.

ThreatService routes character effects to CombatService, environmental effects to MapHazardService and structure effects to ShelterService. It does not mutate those domains directly. See [[../Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]].


## Event and presentation projection contract — proposed follow-on

See [[Match Event and Presentation Delivery - API Contract]] and [[../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

ThreatService owns ability lifecycle facts and emits immutable server events only after the corresponding lifecycle transition commits. Keep AbilityRequestId, EffectId, EventId and CueId separate. Telegraph start is not effect application; the final EffectApplied event is produced by CombatService, MapHazardService or ShelterService after that owner commits. Build distinct safe projections for Threat and Survivors; never serialize full threat state or hidden targets to survivors. Client animation/audio markers are not effect authority.
