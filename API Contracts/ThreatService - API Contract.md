# AFTERLIFE — ThreatService API Contract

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

AFTERLIFE — The threat is powerful, readable and answerable.
